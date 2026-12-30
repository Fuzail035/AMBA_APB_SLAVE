`timescale 1ns / 1ps

module APB_tb_asMASTER_wait;
    reg         PCLK, PRESETn, PSEL, PWRITE, PENABLE;
    reg  [31:0] PWDATA, PADDR;
    reg  [3:0]  PSTRB;
    wire [31:0] PRDATA;
    wire        PREADY, PSLVERR;

    reg [31:0] read_data;
    reg        err;
    integer    fails = 0;

    APB_slave_wait dut(PCLK, PRESETn, PSEL, PWRITE, PENABLE, PWDATA, PADDR, PSTRB, PRDATA, PREADY, PSLVERR);

    initial begin
        PCLK = 0;
        forever #5 PCLK = ~PCLK;
    end

    // one APB transfer; samples on the completing rising edge
    task apb_transfer(input write, input [31:0] addr, wdata, input [3:0] strb,
                      output [31:0] rdata, output slverr);
    begin
        @(negedge PCLK);                 // SETUP
        PSEL <= 1; PENABLE <= 0; PWRITE <= write;
        PADDR <= addr; PWDATA <= wdata; PSTRB <= strb;
        @(negedge PCLK);                 // ACCESS
        PENABLE <= 1;
        @(posedge PCLK);
        while (!PREADY) @(posedge PCLK);
        rdata  = PRDATA;
        slverr = PSLVERR;
        @(negedge PCLK);                 // IDLE
        PSEL <= 0; PENABLE <= 0; PWRITE <= 0; PSTRB <= 0;
    end
    endtask

    task apb_write(input [31:0] addr, wdata, input [3:0] strb, output slverr);
        reg [31:0] unused;
        apb_transfer(1'b1, addr, wdata, strb, unused, slverr);
    endtask

    task apb_read(input [31:0] addr, output [31:0] rdata, output slverr);
        apb_transfer(1'b0, addr, 32'h0, 4'b0000, rdata, slverr);
    endtask

    task check(input [31:0] expected, input expected_err);
        if (read_data !== expected || err !== expected_err) begin
            fails = fails + 1;
            $display("FAIL: data=%h (exp %h) err=%b (exp %b)",
                     read_data, expected, err, expected_err);
        end
        else $display("PASS: data=%h err=%b", read_data, err);
    endtask

    initial begin                        // timeout if PREADY never comes
        #5000 $display("FAIL: timeout");
        $finish;
    end

    initial begin
        PSEL = 0; PENABLE = 0; PWRITE = 0; PADDR = 0; PWDATA = 0; PSTRB = 0;
        PRESETn = 0;
        repeat (2) @(negedge PCLK);
        PRESETn = 1;

        apb_write(32'h000, 32'hA1B1C1D1, 4'b1111, err);
        apb_read (32'h000, read_data, err);  check(32'hA1B1C1D1, 0);

        apb_write(32'h000, 32'h9999BBDD, 4'b0110, err);
        apb_read (32'h000, read_data, err);  check(32'hA199BBD1, 0);

        apb_write(32'h004, 32'hABCDEFD1, 4'b1111, err);
        apb_read (32'h004, read_data, err);  check(32'hABCDEFD1, 0);

        apb_write(32'h018, 32'h11BBDDFF, 4'b1111, err);   // invalid write
        read_data = 0;                       check(32'h0, 1);

        apb_write(32'h100, 32'hFFFFFFFF, 4'b1111, err);   // aliases to reg0
        read_data = 0;                       check(32'h0, 0);

        apb_read (32'h012, read_data, err);  check(32'h0, 1);
        apb_read (32'h000, read_data, err);  check(32'hFFFFFFFF, 0);
        apb_read (32'h004, read_data, err);  check(32'hABCDEFD1, 0);

        $display("Failures: %0d", fails);
        $finish;
    end
endmodule
