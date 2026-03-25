`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    16:34:06 03/19/2026 
// Design Name: 
// Module Name:    bf16_ex1 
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

module bf16_ex1(
    input  [63:0] a,
    input  [63:0] b,
    input start,
    output [3:0] done,
    output [63:0] result_decode,
    output [3:0] result_sign,
    output [39:0]  result_exp,
    output [63:0] product
);


bfloat16_mult_stage1 bf16_m1_lane0(
    .a(a[15:0]),
    .b(b[15:0]),
    .start(start),
    .done(done[0]),
    .result_decode(result_decode[15:0]),
    .result_sign_r(result_sign[0]),
    .result_exp(result_exp[9:0]),
    .product(product[15:0])
);

bfloat16_mult_stage1 bf16_m1_lane1(
    .a(a[31:16]),
    .b(b[31:16]),
    .start(start),
    .done(done[1]),
    .result_decode(result_decode[31:16]),
    .result_sign_r(result_sign[1]),
    .result_exp(result_exp[19:10]),
    .product(product[31:16])
);

bfloat16_mult_stage1 bf16_m1_lane2(
    .a(a[47:32]),
    .b(b[47:32]),
    .start(start),
    .done(done[2]),
    .result_decode(result_decode[47:32]),
    .result_sign_r(result_sign[2]),
    .result_exp(result_exp[29:20]),
    .product(product[47:32])
);

bfloat16_mult_stage1 bf16_m1_lane3(
    .a(a[63:48]),
    .b(b[63:48]),
    .start(start),
    .done(done[3]),
    .result_decode(result_decode[63:48]),
    .result_sign_r(result_sign[3]),
    .result_exp(result_exp[39:30]),
    .product(product[63:48])
);

endmodule
