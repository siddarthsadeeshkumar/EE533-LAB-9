`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    00:30:44 03/20/2026 
// Design Name: 
// Module Name:    int_fma_element_gpu 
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
module int_fma_element_gpu(
    input  [63:0] pe_result,
    input  [63:0] add_data,
    input  int_fma,
    output [63:0] fma_out
);

int_fma_element int_fma_lane0(
    .pe_result(pe_result[15:0]),
    .add_data(add_data[15:0]),
    .int_fma(int_fma),
    .fma_out(fma_out[15:0])
);

int_fma_element int_fma_lane1(
    .pe_result(pe_result[31:16]),
    .add_data(add_data[31:16]),
    .int_fma(int_fma),
    .fma_out(fma_out[31:16])
);

int_fma_element int_fma_lane2(
    .pe_result(pe_result[47:32]),
    .add_data(add_data[47:32]),
    .int_fma(int_fma),
    .fma_out(fma_out[47:32])
);

int_fma_element int_fma_lane3(
    .pe_result(pe_result[63:48]),
    .add_data(add_data[63:48]),
    .int_fma(int_fma),
    .fma_out(fma_out[63:48])
);

endmodule
