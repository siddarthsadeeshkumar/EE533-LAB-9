`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    00:27:20 03/20/2026 
// Design Name: 
// Module Name:    int_fma_element 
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
module int_fma_element(
		input [15:0] pe_result,
		input [15:0] add_data,
		input int_fma,
		output reg [15:0] fma_out
    );
	 
always @(*) begin
	if(int_fma) fma_out = pe_result + add_data;
	else fma_out = pe_result;
end

endmodule
