`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    16:46:04 03/19/2026 
// Design Name: 
// Module Name:    bf16_ex3 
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
module bf16_ex3(
    input  [63:0] input1,
    input  [63:0] input2,
    output [3:0] sub,
    output [3:0] sign1,
    output [3:0] sign2,
    output [31:0]  exp_max,
    output [31:0]  sig1_aligned,
    output [31:0]  sig2_aligned
);

bfloat16_add_stage1 bf16_a1_lane0(
    .input1(input1[15:0]),
    .input2(input2[15:0]),
    .sub(sub[0]),
    .sign1(sign1[0]),
    .sign2(sign2[0]),
    .exp_max(exp_max[7:0]),
    .sig1_aligned(sig1_aligned[7:0]),
    .sig2_aligned(sig2_aligned[7:0])
);

bfloat16_add_stage1 bf16_a1_lane1(
    .input1(input1[31:16]),
    .input2(input2[31:16]),
    .sub(sub[1]),
    .sign1(sign1[1]),
    .sign2(sign2[1]),
    .exp_max(exp_max[15:8]),
    .sig1_aligned(sig1_aligned[15:8]),
    .sig2_aligned(sig2_aligned[15:8])
);

bfloat16_add_stage1 bf16_a1_lane2(
    .input1(input1[47:32]),
    .input2(input2[47:32]),
    .sub(sub[2]),
    .sign1(sign1[2]),
    .sign2(sign2[2]),
    .exp_max(exp_max[23:16]),
    .sig1_aligned(sig1_aligned[23:16]),
    .sig2_aligned(sig2_aligned[23:16])
);

bfloat16_add_stage1 bf16_a1_lane3(
    .input1(input1[63:48]),
    .input2(input2[63:48]),
    .sub(sub[3]),
    .sign1(sign1[3]),
    .sign2(sign2[3]),
    .exp_max(exp_max[31:24]),
    .sig1_aligned(sig1_aligned[31:24]),
    .sig2_aligned(sig2_aligned[31:24])
);


endmodule
