`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    16:51:26 03/19/2026 
// Design Name: 
// Module Name:    bf16_ex4 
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
module bf16_ex4(
    input  [63:0] input1,
    input  [63:0] input2,
	 input start,
    input [3:0] sub_ex4,
    input [3:0] sign1_ex4,
    input [3:0]sign2_ex4,
    input  [31:0]  exp_max_ex4,
    input  [31:0]  sig1_aligned_ex4,
    input  [31:0]  sig2_aligned_ex4,
    output [63:0] bfloat_result
);

wire [63:0] bf_result;
assign bfloat_result = (start)? bf_result : 64'b0;
 
bfloat16_add_stage2 bf16_a2_lane0(
    .input1(input1[15:0]),
    .input2(input2[15:0]),
    .sub(sub_ex4[0]),
    .sign1(sign1_ex4[0]),
    .sign2(sign2_ex4[0]),
    .exp_max(exp_max_ex4[7:0]),
    .sig1_aligned(sig1_aligned_ex4[7:0]),
    .sig2_aligned(sig2_aligned_ex4[7:0]),
    .result(bf_result[15:0])
);

bfloat16_add_stage2 bf16_a2_lane1(
    .input1(input1[31:16]),
    .input2(input2[31:16]),
    .sub(sub_ex4[1]),
    .sign1(sign1_ex4[1]),
    .sign2(sign2_ex4[1]),
    .exp_max(exp_max_ex4[15:8]),
    .sig1_aligned(sig1_aligned_ex4[15:8]),
    .sig2_aligned(sig2_aligned_ex4[15:8]),
    .result(bf_result[31:16])
);

bfloat16_add_stage2 bf16_a2_lane2(
    .input1(input1[47:32]),
    .input2(input2[47:32]),
    .sub(sub_ex4[2]),
    .sign1(sign1_ex4[2]),
    .sign2(sign2_ex4[2]),
    .exp_max(exp_max_ex4[23:16]),
    .sig1_aligned(sig1_aligned_ex4[23:16]),
    .sig2_aligned(sig2_aligned_ex4[23:16]),
    .result(bf_result[47:32])
);

bfloat16_add_stage2 bf16_a2_lane3(
    .input1(input1[63:48]),
    .input2(input2[63:48]),
    .sub(sub_ex4[3]),
    .sign1(sign1_ex4[3]),
    .sign2(sign2_ex4[3]),
    .exp_max(exp_max_ex4[31:24]),
    .sig1_aligned(sig1_aligned_ex4[31:24]),
    .sig2_aligned(sig2_aligned_ex4[31:24]),
    .result(bf_result[63:48])
);



endmodule
