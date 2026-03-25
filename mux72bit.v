`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    21:53:16 03/06/2026 
// Design Name: 
// Module Name:    mux72bit 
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
module mux72bit(
    input [71:0] A,
    input [71:0] B,
	 input [71:0] C,
    input [71:0] D,
    input [1:0]Select,
    output [71:0] R
	 
    );
assign R=(Select[1]&Select[0]&D)|(Select[1]&~Select[0]&C)|(~Select[1]&Select[0]&B)|(~Select[1]&~Select[0]&A);

endmodule
