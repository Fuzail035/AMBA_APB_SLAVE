`timescale 1ns / 1ps

module APB_slave_wait #(parameter cnt_w = 4)
(
    input             PCLK, PRESETn, PSEL,
    input             PWRITE, PENABLE,
    input      [31:0] PWDATA, PADDR,
    input      [3:0]  PSTRB,
    output reg [31:0] PRDATA,
    output reg        PREADY,
    output reg        PSLVERR
);
    localparam [cnt_w-1:0] wait_states = 3;   // must be at least 1
    reg [31:0]      reg0, reg1;
    reg [cnt_w-1:0] count;

    // Only the lower 8 bits are getting decoded, so 0x100 aliases to reg0, 0x204 aliases to reg1
    wire addr_valid = (PADDR[7:0] == 8'h00) || (PADDR[7:0] == 8'h04);

    // Wait-state logic
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            PREADY <= 1'b0;
            count  <= wait_states - 1'b1;
        end
        else if (PSEL && PENABLE && !PREADY) begin   // waiting in ACCESS
            if (count == 0) PREADY <= 1'b1;
            else            count  <= count - 1'b1;
        end
        else begin                                   // idle, setup or completion
            PREADY <= 1'b0;
            count  <= wait_states - 1'b1;
        end
    end

    // Write with byte strobes
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            reg0 <= 32'h0;
            reg1 <= 32'h0;
        end
        else if (PSEL && PENABLE && PREADY && PWRITE) begin
            case (PADDR[7:0])
                8'h00: begin
                    if (PSTRB[0]) reg0[7:0]   <= PWDATA[7:0];
                    if (PSTRB[1]) reg0[15:8]  <= PWDATA[15:8];
                    if (PSTRB[2]) reg0[23:16] <= PWDATA[23:16];
                    if (PSTRB[3]) reg0[31:24] <= PWDATA[31:24];
                end
                8'h04: begin
                    if (PSTRB[0]) reg1[7:0]   <= PWDATA[7:0];
                    if (PSTRB[1]) reg1[15:8]  <= PWDATA[15:8];
                    if (PSTRB[2]) reg1[23:16] <= PWDATA[23:16];
                    if (PSTRB[3]) reg1[31:24] <= PWDATA[31:24];
                end
                default: ;
            endcase
        end
    end

    // Read data and error: valid in the completing ACCESS cycle
    always @(*) begin
        PSLVERR = PSEL && PENABLE && PREADY && !addr_valid;
        PRDATA  = 32'h0;
        if (PSEL && !PWRITE) begin
            case (PADDR[7:0])
                8'h00: PRDATA = reg0;
                8'h04: PRDATA = reg1;
                default: PRDATA = 32'h0;
            endcase
        end
    end
endmodule
