`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    21:50:41 03/06/2026 
// Design Name: 
// Module Name:    mux8bit 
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
module mux8bit(
    input [8:0] A,
    input [8:0] B,
	 input [8:0] C,
	 input [8:0] D,
    input [1:0]Select,
    output [8:0] R
    );
assign R=(Select[1]&Select[0]&D)|(Select[1]&~Select[0]&C)|(~Select[1]&Select[0]&B)|(~Select[1]&~Select[0]&A);
endmodule
