
module simd_core(
    input clk,
    input rst,        
input [63:0]memorydataA_out,
	output [63:0] memorydataA_in,
	output [8:0]addressA,
	output [1:0]ctrl_processor,
	 output [63:0] result_final,
	 output start_final

);

//--------------- IF STAGE -------------------

wire [31:0] instruction_stage2;
wire [31:0] pc;
wire [31:0] branch_addr;
wire branch_taken = 0;
wire [31:0] pc_next;


program_counter_GPU prog_count(.clk(clk), .reset(rst), .branch(branch_taken), .branch_addr(branch_addr), .pc_next(pc_next), .pc(pc));

imem imem1 (
    .clk(clk),
    .addr(pc[9:2]),
    .dout(instruction_stage2)
);

assign debug_pc = pc;
assign debug_instruction = instruction_stage2;

//-------------------------------- ID STAGE ---------------------------------

reg [31:0] pc_next_stage2;

// control unit outputs
wire regDst;
wire [1:0] peOp; // ex1
wire peSrc; // peSrc
wire branch; // not used rn
wire memWrite; // until wb
wire regWrite; // until wb
wire memtoReg; // until wb
wire imm_load_acc;    
wire tensor_en; // until ex1
wire load_tensor; // until ex1
wire bfloat_en; //until ex4
wire int_en; // until ex1
wire bf_add;//until ex3
wire bf_mul;//until ex1
wire bf_fma;//until ex3
wire bf_relu;
wire int_fma; //until ex2
wire [2:0] opcode; // until ex1
wire [3:0] rn;
wire [3:0] rd;
wire [3:0] rs;
wire [3:0] rm;
wire [15:0] op2;
wire shftype; // until ex1
wire [3:0] shftamt;

// control unit
control_unit_GPU cu_inst(
    .instruction(instruction_stage2),
    .regDst(regDst),
    .peOp(peOp),
    .peSrc(peSrc),
    .branch(branch),
    .memWrite(memWrite),
    .regWrite(regWrite),
    .memtoReg(memtoReg),
    .imm_load_acc(imm_load_acc),// not reqd, peSrc is present
    .tensor_en(tensor_en),
    .load_tensor(load_tensor),
    .bfloat_en(bfloat_en),
    .int_en(int_en),
    .bf_add(bf_add),
    .bf_mul(bf_mul),
    .bf_fma(bf_fma),
	 .bf_relu(bf_relu),
    .int_fma(int_fma),
    .opcode(opcode),
    .rn(rn),
    .rd(rd),
    .rs(rs),
    .rm(rm),
    .op2(op2),
    .shftype(shftype),
    .shftamt(shftamt)
);


reg [3:0] mask_reg;
wire [3:0] mask_out_pe;
wire is_cmp_pe;

wire is_movi = ({peOp, imm_load_acc, opcode} == 6'b001110);

always @(posedge clk) begin
	if(rst)
		mask_reg <= 4'b1111;
	else if (is_movi)
		mask_reg <= rn;
	else if (is_cmp_pe)
		mask_reg <= mask_out_pe;
	else 
		mask_reg <= 4'b1111;
end

// register file

wire [3:0] wreg_addr_stage2 = rd;
wire [3:0] reg1_addr_stage2 = rn;
wire [3:0] reg2_addr_stage2 = (regDst == 1) ? rm : rd;
wire [3:0] reg3_addr_stage2 = rs;


wire [63:0] reg1_data_stage2;
wire [63:0] reg2_data_stage2;
wire [63:0] reg3_data_stage2;

reg regWrite_stage5;
wire [63:0] wData_stage5;
reg [3:0] wreg_addr_stage5; 

reg [3:0] mask_reg_stage5;


register_file_GPU reg_file(
    .clk(clk),
    .rst(rst),
    .r1addr(reg1_addr_stage2),
    .r2addr(reg2_addr_stage2),
	 .r3addr(reg3_addr_stage2),
    .wena(regWrite_stage5),
    .waddr(wreg_addr_stage5),
	 .mask(mask_reg_stage5),
    .wdata(wData_stage5),
    .r1data(reg1_data_stage2),
    .r2data(reg2_data_stage2),
	 .r3data(reg3_data_stage2)
);

// MOV/LSL/RSL
wire [63:0] reg1_data_update;
assign reg1_data_update = (opcode == 3'b110 && peOp == 2'b00 && imm_load_acc == 1'b0) ?
    {{11{1'b0}},shftamt,{11{1'b0}},shftamt,{11{1'b0}},shftamt,{11{1'b0}},shftamt} : reg1_data_stage2;
	 

wire [31:0] se_offset; // have to change 

// did not include branch
assign se_offset = {16'b0,op2};
						 

// ID to EX pipeline registers

reg [3:0] wreg_addr_stage3;
reg [63:0] reg1_data_stage3;
reg [63:0] reg2_data_stage3;
reg [63:0] reg3_data_stage3;
reg [31:0] se_offset_stage3;

// control signal registers
reg [1:0] peOp_stage3;
reg imm_load_acc_stage3;
reg peSrc_stage3;
reg memWrite_stage3;
reg memtoReg_stage3;
reg regWrite_stage3;
reg tensor_en_ex1; 
reg load_tensor_ex1; 
reg bfloat_en_ex1;
reg int_en_ex1;
reg bf_add_ex1;
reg bf_mul_ex1;
reg bf_fma_ex1;
reg bf_relu_ex1;
reg int_fma_ex1;
reg [2:0] opcode_stage3; 
reg shftype_stage3; 
reg [3:0] mask_ex1;

always @(posedge clk) begin
	if (rst) begin
		wreg_addr_stage3 <= 4'b0;
		reg1_data_stage3 <= 64'b0;
		reg2_data_stage3 <= 64'b0;
		reg3_data_stage3 <= 64'b0;
		se_offset_stage3 <= 32'b0;
		imm_load_acc_stage3 <= 1'b0;
		
		peOp_stage3 <= 2'b0;
		peSrc_stage3 <= 0;
		memWrite_stage3 <= 0;
		memtoReg_stage3 <= 0;
		regWrite_stage3 <= 0;
		tensor_en_ex1 <= 0;
		load_tensor_ex1 <= 0;
		bfloat_en_ex1 <= 0;
		int_en_ex1 <= 0;
		bf_add_ex1 <= 0;
		bf_mul_ex1 <= 0;
		bf_fma_ex1 <= 0;
		bf_relu_ex1 <= 0;
		int_fma_ex1 <= 0;
		opcode_stage3 <= 3'b0;
		shftype_stage3 <= 0;
		mask_ex1 <= 4'b1111;
	end
	else begin
		wreg_addr_stage3 <= wreg_addr_stage2;
		reg1_data_stage3 <= reg1_data_update;
		reg2_data_stage3 <= reg2_data_stage2;
		reg3_data_stage3 <= reg3_data_stage2;
		se_offset_stage3 <= se_offset;
		imm_load_acc_stage3 <= imm_load_acc;
		
		peOp_stage3 <= peOp;
		peSrc_stage3 <= peSrc;
		memWrite_stage3 <= memWrite;
		memtoReg_stage3 <= memtoReg;
		regWrite_stage3 <= regWrite;
		tensor_en_ex1 <= tensor_en;
		load_tensor_ex1 <= load_tensor;
		bfloat_en_ex1 <= bfloat_en;
		int_en_ex1 <= int_en;
		bf_add_ex1 <= bf_add;
		bf_mul_ex1 <= bf_mul;
		bf_fma_ex1 <= bf_fma;
		bf_relu_ex1 <= bf_relu;
		int_fma_ex1 <= int_fma;
		opcode_stage3 <= opcode;
		shftype_stage3 <= shftype;
	end
end


//---------------- EX1 STAGE --------------------

// processing element 

wire [63:0] pe_leg1 = reg1_data_stage3;
wire [15:0] imm_lane = se_offset_stage3[15:0];
wire [63:0] pe_leg2 = peSrc_stage3 ? {imm_lane, imm_lane, imm_lane, imm_lane} 
                                   : reg2_data_stage3;
											  
// if peSrc is 1(immediate value), pe_leg2 is the sign-extended offset, else pe_leg2 is reg2 data

wire [63:0] pe_out_data;

processing_element_gpu pe_inst(
    .a(pe_leg1),
    .b(pe_leg2),
	 .peOp(peOp_stage3),
	 .start(int_en_ex1),
    .opcode(opcode_stage3),
	 .imm(imm_load_acc_stage3),
	 .shft_type(shftype_stage3),
    .pe_out(pe_out_data),
	 .mask_out(mask_out_pe),
	 .is_cmp(is_cmp_pe)
);



// EX1 to EX2 stage regs

// pe stage regs
reg [63:0] pe_out_data_ex2;
reg [3:0] wreg_addr_stage_ex2;
reg [63:0] reg1_data_stage_ex2;
reg [63:0] reg2_data_stage_ex2;
reg [63:0] reg3_data_stage_ex2;
reg memWrite_stage_ex2;
reg memtoReg_stage_ex2;
reg regWrite_stage_ex2;
reg int_fma_ex2;
reg int_en_ex2;
reg bf_add_ex2;
reg bf_fma_ex2;
reg bf_mul_ex2;
reg bf_relu_ex2;
reg load_tensor_stage3;

reg [3:0] mask_reg_ex2;

always @(posedge clk) begin 
	if(rst) begin
	load_tensor_stage3<=1'b0;
		pe_out_data_ex2 <= 64'b0;
		reg1_data_stage_ex2 <= 64'b0;
		reg2_data_stage_ex2 <= 64'b0;
		reg3_data_stage_ex2 <= 64'b0;
		wreg_addr_stage_ex2 <= 4'b0;
		memWrite_stage_ex2 <= 0;
		memtoReg_stage_ex2 <= 0;
		regWrite_stage_ex2 <= 0;
		
		int_fma_ex2 <= 1'b0;
		int_en_ex2 <= 1'b0;
		bf_add_ex2 <= 1'b0;
		bf_fma_ex2 <= 1'b0;
		bf_mul_ex2 <= 1'b0;
		bf_relu_ex2 <= 1'b0;
		
		mask_reg_ex2 <= 4'b1111;
		
		end
	else begin
		pe_out_data_ex2 <= pe_out_data;
		reg1_data_stage_ex2 <= reg1_data_stage3;
		reg2_data_stage_ex2 <= reg2_data_stage3;
		reg3_data_stage_ex2 <= reg3_data_stage3;
		wreg_addr_stage_ex2 <= wreg_addr_stage3;
		memWrite_stage_ex2 <= memWrite_stage3;
		memtoReg_stage_ex2 <= memtoReg_stage3;
		regWrite_stage_ex2 <= regWrite_stage3;
		load_tensor_stage3<=load_tensor_ex1;
		int_fma_ex2 <= int_fma_ex1;
		int_en_ex2 <= int_en_ex1;
		bf_add_ex2 <= bf_add_ex1;
		bf_fma_ex2 <= bf_fma_ex1;
		bf_mul_ex2 <= bf_mul_ex1;
		bf_relu_ex2 <= bf_relu_ex1;
		
		mask_reg_ex2 <= mask_reg;
		
	end
		
end

// bfloat16 ex1 
wire [3:0] done;
wire [63:0] result_decode;
wire [3:0] result_sign;
wire [39:0] result_exp;
wire [63:0] product;
wire bf_ex1_en = (bf_mul_ex1 | bf_fma_ex1)? 1'b1 : 1'b0;

bf16_ex1 bfex1(
    .a(reg1_data_stage3),
    .b(reg2_data_stage3),
    .start(bf_ex1_en),
    .done(done),
    .result_decode(result_decode),
    .result_sign(result_sign),
    .result_exp(result_exp),
    .product(product)
);

//bfloat stage regs
reg [3:0] done_ex2;
reg [63:0] result_decode_ex2;
reg [3:0] result_sign_ex2;
reg [39:0] result_exp_ex2;
reg [63:0] product_ex2;


always @(posedge clk) begin
    if (rst) begin
        result_exp_ex2 <= 40'b0;
        product_ex2 <= 64'b0;
        done_ex2 <= 4'hF;
        result_decode_ex2 <= 64'b0;
        result_sign_ex2 <= 4'b0;
    end
    else begin
        result_exp_ex2 <= result_exp;
        product_ex2 <= product;
        done_ex2 <= done;
        result_decode_ex2 <= result_decode;
        result_sign_ex2 <= result_sign;
    end
end

// tensor ex1
reg [2:0] address_A;
reg  [2:0] address_B;
reg [1:0] address_C;
wire tensor_start = tensor_en_ex1;
wire [15:0] doutC;

always @(posedge clk) begin
	if(rst) begin
		address_A <= 3'b000;
		address_B <= 3'b100;
		address_C <= 2'b00;
	end
	else begin 
		if (load_tensor_stage3) begin
        address_A <= (address_A == 3'b011) ? 3'b000 : address_A + 1;
        address_B <= (address_B == 3'b111) ? 3'b100 : address_B + 1;
		  address_C <= (address_C == 2'b11)  ? 2'b00  : address_C + 1;
    end
	end
end

//tensor_top tensor_inst(
//    .addressA(address_A),
//    .addressB(address_B),
//    .dinA(reg1_data_stage3),
//    .dinB(reg2_data_stage3),
//    .wenA(load_tensor_stage3),
//    .wenB(load_tensor_stage3),
//    .start(tensor_start),
//    .clk(clk),
//    .rst(rst),
//    .doutC(doutC)
//);

top_upper_tensor mac(.clk(clk),.rst(rst),.addressA(address_A),.addressB(address_B),.addressC(address_C),.dinA(reg1_data_stage3),.dinB(reg2_data_stage3),.dinC(reg3_data_stage3),
.wenA(load_tensor_ex1),.wenB(load_tensor_ex1),.wenC(load_tensor_ex1),.start(tensor_start),.result_final(result_final),.start_final(start_final));
// tensor stage regs


// ------------------ EX2 STAGE --------------------

// pe ex2
wire [63:0] fma_out;
int_fma_element_gpu fma_ex2(
    .pe_result(pe_out_data_ex2),
    .add_data(reg3_data_stage_ex2),
    .int_fma(int_fma_ex2),
    .fma_out(fma_out)
);
// pe ex2 to ex3 pipeline
reg [63:0] fma_out_ex3;
reg [3:0] wreg_addr_stage_ex3; 
reg [63:0] reg1_data_stage_ex3;
reg [63:0] reg2_data_stage_ex3;
reg [63:0] reg3_data_stage_ex3;
reg memWrite_stage_ex3;
reg memtoReg_stage_ex3;
reg regWrite_stage_ex3;
reg int_en_ex3;
reg bf_add_ex3;
reg bf_fma_ex3;
reg bf_mul_ex3;
reg bf_relu_ex3;

reg [3:0] mask_reg_ex3;


always @(posedge clk) begin
    if (rst) begin
       wreg_addr_stage_ex3 <= 4'b0;
		 reg1_data_stage_ex3 <= 64'b0;
		 reg2_data_stage_ex3 <= 64'b0;
		 reg3_data_stage_ex3 <= 64'b0;
    // control signals
        memWrite_stage_ex3 <= 0;
        memtoReg_stage_ex3 <= 0;
        regWrite_stage_ex3 <= 0;
    // alu data
        fma_out_ex3 <= 64'b0;
		  int_en_ex3 <= 1'b0;
		  bf_add_ex3 <= 1'b0;
		  bf_fma_ex3 <= 1'b0;
		  bf_mul_ex3 <= 1'b0;
		  bf_relu_ex3 <= 1'b0;
		  
		  mask_reg_ex3 <= 4'b1111;
    end else begin
       wreg_addr_stage_ex3 <= wreg_addr_stage_ex2;
		 reg1_data_stage_ex3 <= reg1_data_stage_ex2;
		 reg2_data_stage_ex3 <= reg2_data_stage_ex2;
		 reg3_data_stage_ex3 <= reg3_data_stage_ex2;
    // control signals
        memWrite_stage_ex3 <= memWrite_stage_ex2;
        memtoReg_stage_ex3 <= memtoReg_stage_ex2;
        regWrite_stage_ex3 <= regWrite_stage_ex2;
    // alu
        fma_out_ex3 <= fma_out;
		  int_en_ex3 <= int_en_ex2;
		  bf_add_ex3 <= bf_add_ex2;
		  bf_fma_ex3 <= bf_fma_ex2;
		  bf_mul_ex3 <= bf_mul_ex2;
		  bf_relu_ex3 <= bf_relu_ex2;
		  
		  mask_reg_ex3 <= mask_reg_ex2;
    end
end


// bfloat16 ex2 
wire [63:0] mult_result;
bf16_ex2 bfex2(
    .result_decode_ex2(result_decode_ex2),
    .done_ex2(done_ex2),
    .result_sign_ex2(result_sign_ex2),
    .result_exp_ex2(result_exp_ex2),
    .product_ex2(product_ex2),
    .mult_result(mult_result)
);

reg [63:0] result_decode_ex3;
reg [63:0] mult_result_ex3;
reg [3:0] done_ex3;

always @(posedge clk) begin
	if(rst) begin
		result_decode_ex3 <= 64'b0;
		mult_result_ex3 <= 64'b0;
		done_ex3 <= 4'hF;
	end
	else begin 
		result_decode_ex3 <= result_decode_ex2;
		mult_result_ex3 <= mult_result;
		done_ex3 <= done_ex2;
	end
end


// -------------------- EX3 STAGE -------------------------- 

// pe ex3 to ex4 pipeline
reg [63:0] fma_out_ex4;
reg [3:0] wreg_addr_stage_ex4; 
reg [63:0] reg1_data_stage_ex4;
reg [63:0] reg2_data_stage_ex4;

reg memWrite_stage_ex4;
reg memtoReg_stage_ex4;
reg regWrite_stage_ex4;
reg int_en_ex4;
reg bf_add_ex4;
reg bf_fma_ex4;
reg bf_mul_ex4;
reg bf_relu_ex4;



reg [3:0] mask_reg_ex4;

always @(posedge clk) begin
    if (rst) begin
       wreg_addr_stage_ex4 <= 4'b0;
		 reg1_data_stage_ex4 <= 64'b0;
		 reg2_data_stage_ex4 <= 64'b0;
    // control signals
        memWrite_stage_ex4 <= 0;
        memtoReg_stage_ex4 <= 0;
        regWrite_stage_ex4 <= 0;
    // alu data
        fma_out_ex4 <= 64'b0;
		  int_en_ex4 <= 1'b0;
		  bf_add_ex4 <= 1'b0;
		  bf_fma_ex4 <= 1'b0;
		  bf_mul_ex4 <= 1'b0;
		  bf_relu_ex4 <= 1'b0;
		  
		  mask_reg_ex4 <= 4'b1111;
		  
    end else begin
       wreg_addr_stage_ex4 <= wreg_addr_stage_ex3;
		 reg1_data_stage_ex4 <= reg1_data_stage_ex3;
		 reg2_data_stage_ex4 <= reg2_data_stage_ex3;
    // control signals
        memWrite_stage_ex4 <= memWrite_stage_ex3;
        memtoReg_stage_ex4 <= memtoReg_stage_ex3;
        regWrite_stage_ex4 <= regWrite_stage_ex3;
    // alu
        fma_out_ex4 <= fma_out_ex3;
		  int_en_ex4 <= int_en_ex3;
		  bf_add_ex4 <= bf_add_ex3;
		  bf_fma_ex4 <= bf_fma_ex3;
		  bf_mul_ex4 <= bf_mul_ex3;
		  bf_relu_ex4 <= bf_relu_ex3;
		  
		  mask_reg_ex4 <= mask_reg_ex3;
    end
end

// bfloat ex3
wire [3:0] sub;
wire [3:0] sign1;
wire [3:0] sign2;
wire [31:0] exp_max;
wire [31:0] sig1_aligned;
wire [31:0] sig2_aligned;

wire [63:0] bf_ex3_data1 = (bf_add_ex3 | bf_relu_ex3)? reg1_data_stage_ex3 : (bf_fma_ex3)?  mult_result_ex3 : 64'b0;
wire [63:0] bf_ex3_data2 = (bf_add_ex3)? reg2_data_stage_ex3 : (bf_fma_ex3)?  reg3_data_stage_ex3 : 64'b0;

bf16_ex3 bfex3(
    .input1(bf_ex3_data1),
    .input2(bf_ex3_data2),
    .sub(sub),
    .sign1(sign1),
    .sign2(sign2),
    .exp_max(exp_max),
    .sig1_aligned(sig1_aligned),
    .sig2_aligned(sig2_aligned)
);


// bfloat ex3 pipeline
reg [63:0] bf_ex3_data1_ex4; 
reg [63:0] bf_ex3_data2_ex4;
reg [63:0] mult_result_ex4;

reg [3:0]  sub_ex4;
reg [3:0]  sign1_ex4;
reg [3:0]  sign2_ex4;
reg [31:0] exp_max_ex4;
reg [31:0] sig1_aligned_ex4;
reg [31:0] sig2_aligned_ex4;

always @(posedge clk) begin
    if (rst) begin
        bf_ex3_data1_ex4     <= 64'b0;
        bf_ex3_data2_ex4 <= 64'b0;
		  
		  mult_result_ex4 <= 64'b0;

        sub_ex4             <= 4'b0;
        sign1_ex4           <= 4'b0;
        sign2_ex4           <= 4'b0;
        exp_max_ex4         <= 32'b0;
        sig1_aligned_ex4    <= 32'b0;
        sig2_aligned_ex4    <= 32'b0;
    end
    else begin
        bf_ex3_data1_ex4     <= bf_ex3_data1;
        bf_ex3_data2_ex4 <= bf_ex3_data2;
		  
		  mult_result_ex4 <= mult_result_ex3;
        sub_ex4             <= sub;
        sign1_ex4           <= sign1;
        sign2_ex4           <= sign2;
        exp_max_ex4         <= exp_max;
        sig1_aligned_ex4    <= sig1_aligned;
        sig2_aligned_ex4    <= sig2_aligned;
    end
end


// ----------------------- EX4 STAGE ---------------------------


// bfloat ex4

wire [63:0] bfloat_result;
wire bf_ex4_en = bf_add_ex4 | bf_fma_ex4;

bf16_ex4 bfex4(
    .input1(bf_ex3_data1_ex4),
    .input2(bf_ex3_data2_ex4),
	 .start(bf_ex4_en),
    .sub_ex4(sub_ex4),
    .sign1_ex4(sign1_ex4),
    .sign2_ex4(sign2_ex4),
    .exp_max_ex4(exp_max_ex4),
    .sig1_aligned_ex4(sig1_aligned_ex4),
    .sig2_aligned_ex4(sig2_aligned_ex4),
    .bfloat_result(bfloat_result)
);


wire [63:0] relu_out;
assign relu_out[15:0]  = bf_ex3_data1_ex4[15]  ? 16'b0 : bf_ex3_data1_ex4[15:0];
assign relu_out[31:16] = bf_ex3_data1_ex4[31]  ? 16'b0 : bf_ex3_data1_ex4[31:16];
assign relu_out[47:32] = bf_ex3_data1_ex4[47]  ? 16'b0 : bf_ex3_data1_ex4[47:32];
assign relu_out[63:48] = bf_ex3_data1_ex4[63]  ? 16'b0 : bf_ex3_data1_ex4[63:48];

wire [63:0] ex_data_out = int_en_ex4  ? fma_out_ex4  :
								  bf_ex4_en   ? bfloat_result  :
                          bf_relu_ex4 ? relu_out  :
                          bf_mul_ex4   ? mult_result_ex4 : 64'b0;
						  					  
// pe ex4 to stage4 pipeline
reg [3:0] wreg_addr_stage4; 
reg [63:0] reg2_data_stage4;
reg memWrite_stage4;
reg memtoReg_stage4;
reg regWrite_stage4;
reg [63:0] ex_data_out_stage4;

reg [3:0] mask_reg_stage4;


always @(posedge clk) begin
    if (rst) begin
       wreg_addr_stage4 <= 4'b0;
		 reg2_data_stage4 <= 64'b0;
    // control signals
        memWrite_stage4 <= 0;
        memtoReg_stage4 <= 0;
        regWrite_stage4 <= 0;
    // alu data
        ex_data_out_stage4 <= 64'b0;
		  
		  mask_reg_stage4 <= 4'b1111;
		  
    end else begin
       wreg_addr_stage4 <= wreg_addr_stage_ex4;
		 reg2_data_stage4 <= reg2_data_stage_ex4;
    // control signals
        memWrite_stage4 <= memWrite_stage_ex4;
        memtoReg_stage4 <= memtoReg_stage_ex4;
        regWrite_stage4 <= regWrite_stage_ex4;
    // alu
        ex_data_out_stage4 <= ex_data_out;
		  
		  mask_reg_stage4 <= mask_reg_ex4;
    end
end

// ------------------------ MEM -------------------------
// data memory 
//wire [63:0] dmemData;
//
//dmem dmem1 (
//    .clka(clk),                     
//    .wea(memWrite_stage4),           
//    .addra(ex_data_out_stage4[10:2]),         
//    .dina(reg2_data_stage4),               
//    .douta(dmemData),         
//    
//    // Port B - not used, tie off to prevent warnings
//    .clkb(clk),
//    //.web(1'b0),
//    .addrb(addressB),
//    //.dinb(64'b0),
//    .doutb(memorydata)                 
//);
wire [63:0] dmemData;
assign addressA=ex_data_out_stage4[10:2]; //address A
assign ctrl_processor={memWrite_stage4,memtoReg_stage4}; //wea and rea
assign memorydataA_in=reg2_data_stage4;
assign dmemData=memorydataA_out;

// pipeline 
reg [63:0]reg1_data_stage5;
reg [63:0]reg2_data_stage5;
reg [63:0] ex_data_out_stage5;
reg memtoReg_stage5;


always @(posedge clk) begin               
    if (rst) begin
        wreg_addr_stage5 <= 4'b0;
		  reg2_data_stage5 <= 64'b0;
        memtoReg_stage5 <= 0;
        regWrite_stage5 <= 0;
        ex_data_out_stage5 <= 64'b0;
		  
		  mask_reg_stage5 <= 4'b1111;

    end else begin
        wreg_addr_stage5 <= wreg_addr_stage4;
		  reg2_data_stage5 <= reg2_data_stage4;
        memtoReg_stage5 <= memtoReg_stage4;
        regWrite_stage5 <= regWrite_stage4;
        ex_data_out_stage5 <= ex_data_out_stage4;
		  
		  mask_reg_stage5 <= mask_reg_stage4;
    end
end

// -------------------------- WB --------------------------------- 
assign wData_stage5 = (memtoReg_stage5) ? dmemData : ex_data_out_stage5;
assign writeback_stuff = wData_stage5;

endmodule