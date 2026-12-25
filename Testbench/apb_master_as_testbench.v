`timescale 1ns / 1ps

module APB_tb_asMASTER_wait(

    );
 reg  PCLK, PRESETn,PSEL,PWRITE,PENABLE;
 reg[31:0]PWDATA, PADDR;
 reg[3:0]PSTRB;
 wire[31:0]PRDATA;
 wire PREADY, PSLVERR;
 
 
 APB_slave_wait#() dut(PCLK, PRESETn,PSEL,PWRITE,PENABLE,PWDATA, PADDR,PSTRB,PRDATA,PREADY,PSLVERR);
 
 initial begin
 PCLK=0;
 forever #5 PCLK=~PCLK;
 end
 
 
 //apb write task
 task apb_write(input[31:0]addr,wdata,input[3:0]strb, output slverr);
 begin 
          //setup phase
       @(negedge PCLK)
        PSEL<=1'b1;
        PENABLE<=1'b0;
        PWRITE <=1'b1;
        PADDR<=addr;
        PWDATA<=wdata;
        PSTRB<=strb;
        
        //access phase
        @(negedge PCLK)
       PENABLE<=1'b1;
       
       // wait for pready
       @(posedge PCLK)
       while(!PREADY) begin
        @(posedge PCLK) ;
       end
        
    //PSLVERR and return to idle at same neg edge    
    @(negedge PCLK)
    slverr=PSLVERR;
    PSEL<=1'b0;
    PENABLE<=1'b0;
    PSTRB<=4'b0000;
    PWRITE<=1'b0;
    PWDATA<=32'h00;
    
    if (slverr)
       $display("time=%0t APB WRITE ERROR:   addr=0x%08h data=0x%08h strb=4'b%04b",   $time, addr, wdata, strb);
           else
      $display("time=%0t APB WRITE SUCCESS: addr=0x%08h data=0x%08h strb=4'b%04b", $time, addr, wdata, strb);
      
    end
    endtask
    
  task apb_read(input[31:0]addr, output[31:0]rdata, output slverr);
  begin
  
  //setup phase
  @(negedge PCLK)
         PSEL<=1'b1;
         PENABLE<=1'b0;
         PWRITE <=1'b0;
         PADDR<=addr;
         PWDATA<=32'h00;
         PSTRB<=4'b00;
         
     //access phase
     @(negedge PCLK)
     PENABLE<=1'b1;
     
     //wait for pready
     @(posedge PCLK) while(!PREADY) begin @(posedge PCLK); end
     
     //PSLVERR and return to idel at same neg edge
     @(negedge PCLK)
     rdata=PRDATA;
     slverr=PSLVERR;
     PSEL<=1'b0;
     PENABLE<=1'b0;
      
  
        if (slverr)
           $display("time=%0t APB READ ERROR:   addr=0x%08h data=0x%08h ",   $time, addr, rdata);
               else
          $display("time=%0t APB READ SUCCESS: addr=0x%08h data=0x%08h ", $time, addr, rdata);
          
        end
        endtask
    
    //self checking testbench
reg[31:0]read_data;
reg err;


task check_data;
input [31:0] expected;
begin
    if (read_data !== expected)
        $display("FAIL: Expected=%h Actual=%h",
                  expected, read_data);
    else
        $display("PASS: Data=%h", read_data);
end
endtask

initial begin
PSEL = 0;
PENABLE = 0;
PWRITE = 0;
PADDR = 0;
PWDATA = 0;
PSTRB = 0;
PRESETn = 0;

repeat(2)@(negedge PCLK)
 PRESETn=1;
 
 
 //full apb write reg0
 apb_write(32'h00000000, 32'hA1B1C1D1,4'b1111,err);
 apb_read(32'h00000000,read_data,err);
 check_data(32'hA1B1C1D1);
 
// byte strobe sparse write at byte 1 and 2 reg0
 apb_write(32'h00000000, 32'h9999BBDD, 4'b0110, err);
 apb_read(32'h00000000, read_data, err);
 check_data(32'hA199BBD1); 
 
  // full 32 bit write and read for reg1
     apb_write(32'h00000004, 32'hABCDEFD1, 4'b1111,err);
     apb_read(32'h00000004, read_data, err);
     check_data(32'hABCDEFD1); 
     
     //write invalid address
     apb_write(32'h00000018,32'h11BBDDFF, 4'b0011,err);
     if(err!==1'b1)
     $display("FAIL: Expected PSLVERR");
         else
     $display("PASS: PSLVERR asserted");
     
     // read invalid address
     apb_read(32'h00000012,read_data,err);
     if(err!==1'b1)
     $display("FAIL: Expected PSLVERR");
     else
     $display("PASS: PSLVERR asserted");
     
     repeat(3) @(posedge PCLK)
     $finish;
     end
      
endmodule
