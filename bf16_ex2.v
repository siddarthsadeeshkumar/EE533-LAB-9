`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    16:40:33 03/19/2026 
// Design Name: 
// Module Name:    bf16_ex2 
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
module bf16_ex2(
    input [63:0] result_decode_ex2,
    input [3:0] done_ex2,
    input [3:0] result_sign_ex2,
    input [39:0] result_exp_ex2,
    input [63:0] product_ex2,
    output [63:0] mult_result
);
	 

bfloat16_mult_stage2 bf16_m2_lane0(
    .result_decode(result_decode_ex2[15:0]),
    .done(done_ex2[0]),
    .result_sign(result_sign_ex2[0]),
    .result_exp(result_exp_ex2[9:0]),
    .product(product_ex2[15:0]),
    .result(mult_result[15:0])
);

bfloat16_mult_stage2 bf16_m2_lane1(
    .result_decode(result_decode_ex2[31:16]),
    .done(done_ex2[1]),
    .result_sign(result_sign_ex2[1]),
    .result_exp(result_exp_ex2[19:10]),
    .product(product_ex2[31:16]),
    .result(mult_result[31:16])
);

bfloat16_mult_stage2 bf16_m2_lane2(
    .result_decode(result_decode_ex2[47:32]),
    .done(done_ex2[2]),
    .result_sign(result_sign_ex2[2]),
    .result_exp(result_exp_ex2[29:20]),
    .product(product_ex2[47:32]),
    .result(mult_result[47:32])
);

bfloat16_mult_stage2 bf16_m2_lane3(
    .result_decode(result_decode_ex2[63:48]),
    .done(done_ex2[3]),
    .result_sign(result_sign_ex2[3]),
    .result_exp(result_exp_ex2[39:30]),
    .product(product_ex2[63:48]),
    .result(mult_result[63:48])
);


endmodule
