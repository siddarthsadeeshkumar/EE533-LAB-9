`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    02:04:52 03/07/2026 
// Design Name: 
// Module Name:    readwrite_ptr 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module readwrite_ptr(rst,clk,wrptr,rdptr,writecond,readcond);
input rst;
input clk;
output reg [8:0]wrptr;
output reg [8:0]rdptr;
input writecond;
input readcond;
wire [8:0] wrptr_next;
wire [8:0] rdptr_next;
wire fifo_empty;
wire fifo_full;
always@(posedge clk)
begin
if(rst)
begin
wrptr<=9'h000;
rdptr<=9'h000;
end
if(writecond)
begin
wrptr<=wrptr_next;
end
if(readcond)
begin
rdptr<=rdptr_next;
end
end
assign fifo_empty=(wrptr==rdptr);
assign fifo_full=(((wrptr+1)-rdptr)==0);
assign wrptr_next=(fifo_full)?wrptr:wrptr+1;
assign rdptr_next=(fifo_empty)?rdptr:rdptr+1;
endmodule
