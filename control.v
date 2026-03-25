`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    15:09:08 03/07/2026 
// Design Name: 
// Module Name:    control 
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
module control(fifo_input,ctrl_cpu,ctrl_gpu,ctrl_netfpga,writecond,readcond,fifo_actual,wena,select);                                                                           
input [71:0]fifo_input;
input [1:0]ctrl_cpu; //1 is write and 0 is read
input [1:0]ctrl_gpu; //1 is write and 0 is read
input [1:0]ctrl_netfpga; //1 is write and 0 is read
output writecond,readcond;
output [71:0]fifo_actual;
output wena;
output [1:0]select;

assign select[0]=(~(|ctrl_netfpga))&((|ctrl_cpu))&(~(|ctrl_gpu));
assign select[1]=(~(|ctrl_netfpga))&(~(|ctrl_cpu))&((|ctrl_gpu));
assign wena=ctrl_cpu[1]|ctrl_netfpga[1]|ctrl_gpu[1];
assign writecond=ctrl_netfpga[1];
assign readcond=ctrl_netfpga[0];
assign fifo_actual=fifo_input; ///need to change

endmodule
