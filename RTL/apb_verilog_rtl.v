`timescale 1ns / 1ps

module APB_slave_wait#(parameter cnt_w=4)
(
input PCLK, PRESETn,PSEL,
input PWRITE,PENABLE,
input [31:0]PWDATA, PADDR,
input[3:0]PSTRB,
output reg[31:0]PRDATA,
output  reg PREADY,
output reg PSLVERR 
    );
 
 localparam [cnt_w-1:0] wait_states = 3;
 reg [31:0]reg0,reg1;
 reg[cnt_w-1:0]count;
 //wait state logic
always @(posedge PCLK or negedge PRESETn) begin
if(!PRESETn)begin
PREADY<=1'b0;
count<=wait_states-1; //hold the wait cycles
end
else if(PSEL &&PENABLE&&PREADY)begin //trasnfer completed,so reset back evertyhing
PREADY<=1'b0;
count<=wait_states-1;
end
else if(PSEL&&PENABLE)begin //access phase
 if( count==0)begin
PREADY<=1'b1;
end //{cnt_w{1'b0}}
else if(count!=0) begin
PREADY<=1'b0;
count<=count-1'b1;
end
end
else begin//setup phase
PREADY<=1'b0;
count<=wait_states-1;
end
end
 
 //write with strobe logic
 always@(posedge PCLK or negedge PRESETn)begin
 if(!PRESETn)begin
 reg0<=32'h00;
 reg1<=32'h00;
 end
 else begin
 if(PSEL &&PENABLE&&PREADY)begin
 if(PWRITE) //when  wait states
 case(PADDR[7:0])
 8'h00: begin
 if(PSTRB[0]) reg0[7:0]<=PWDATA[7:0];
 if(PSTRB[1]) reg0[15:8]<=PWDATA[15:8];
 if(PSTRB[2]) reg0[23:16]<=PWDATA[23:16];
 if(PSTRB[3]) reg0[31:24]<=PWDATA[31:24];
 end
 8'h04: begin
 if(PSTRB[0]) reg1[7:0]<=PWDATA[7:0];
 if(PSTRB[1]) reg1[15:8]<=PWDATA[15:8];
 if(PSTRB[2]) reg1[23:16]<=PWDATA[23:16];
 if(PSTRB[3]) reg1[31:24]<=PWDATA[31:24];
 end
 
 default: ;
 endcase
 end
 end
 end
 
 //read and error logic
 wire addr_valid   = (PADDR[7:0] == 8'h00) || (PADDR[7:0] == 8'h04);
 
 always@(posedge PCLK or negedge PRESETn)begin
 if(!PRESETn)begin
 PSLVERR<=1'b0;
 PRDATA<=32'h00;
 end
 else begin
 PSLVERR <= 1'b0; //pslverr cleared back to 0 after an error transfer
 if(PSEL&&PENABLE &&PREADY)begin
 PSLVERR<= ~addr_valid;
 if(!PWRITE)begin
 case(PADDR[7:0])
8'h00:PRDATA<=reg0;
8'h04:PRDATA<=reg1;
 default: begin
 PRDATA<=32'h00;
 end
 endcase
 end
 end
 end
 end
endmodule
