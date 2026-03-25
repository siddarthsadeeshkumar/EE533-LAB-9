`timescale 1ns / 1ps
module pipeline_datapath(
    input wire clk,
    input wire rst,
    output [31:0] pc_out, 
	input [63:0]memorydataA_out,
	output [63:0] memorydataA_in,
	output [8:0]addressA,
	output [1:0]ctrl_processor,
	output [31:0]instruction_out,
	input pc_enable,
	input [31:0]instruction_write,
	input [7:0]imem_addrb,
	input imem_web
);
//============================================================================
//  PC, ALU, and Instruction memory
//============================================================================
wire [31:0] pc;
wire [31:0] pc_next;
wire [31:0] pc_prev;
reg branch_stage3;
reg [31:0]branch_addr_stage3;
wire [31:0]branch_addr;
wire branch_taken;
program_counter pc_inst(.clk(clk),.reset(rst),.branch(branch_taken),.branch_addr(branch_addr),.pc_next(pc_next),.pc(pc), .pc_prev(pc_prev),.pc_enable(pc_enable));
assign pc_out = pc;

wire [31:0] instruction_stage2;

//imem imem1 (
//    .clk(clk),                    // Clock
//    .addr(pc[9:2]),               // Address from PC (9 bits for 512 depth)
//    .dout(instruction_stage2)
//);
imem2 imem(.clka(clk),.clkb(clk),.addra(pc[9:2]),.douta(instruction_stage2),.addrb(imem_addrb),.dinb(instruction_write),.web(imem_web),.doutb(instruction_out));
//============================================================================
//  PIPELINE DELAY REGISTER 1 (Stage 1 to 2)
//============================================================================
reg [31:0] pc_next_stage2;

always @(posedge clk) begin
    if (rst||branch_taken) begin
    //WAS 31'b0, changed to 32
	 pc_next_stage2<=32'b0;
    end else begin
        // Stage 2: After instruction decode
		  pc_next_stage2<=pc_next;
    end
end
////============================================================================
//  Control Unit Stage 2
//============================================================================
//
//
// control  unit 
// instruction fields
wire [3:0] inst_cond = instruction_stage2[31:28]; //Condtion Bits
// opcode is bits 27-20
wire [7:0] inst_cu = instruction_stage2[27:20]; //Opcode Bits
// register addresses
wire [3:0] wreg_addr_stage2 = instruction_stage2[15:12];
// reg1 is bits 15-12, reg2 is bits 3-0
wire [3:0] reg1_addr_stage2 = instruction_stage2[19:16];
// reg2_addr_stage2 is bits 3-0

//wire regDst;
//wire[7:0] inst27_20;
wire [1:0] aluOp;
wire aluSrc;
wire branch;
wire memWrite;
wire regWrite;
wire memtoReg;
wire [4:0] cmd;
wire regDst;

control_unit cu_inst(
    .inst27_20(inst_cu),
    .regDst(regDst),
    .aluOp(aluOp),
    .aluSrc(aluSrc),
    .branch(branch),
    .memWrite(memWrite),
    .regWrite(regWrite),
    .memtoReg(memtoReg),
    .cmd(cmd)
);

wire [3:0] reg2_addr_stage2 = (regDst == 1) ? instruction_stage2[3:0] : instruction_stage2[15:12];



//============================================================================
// REGISTER FILE
//============================================================================

wire [63:0] reg1_data;  // Data read from register 1
wire [63:0] reg2_data;  // Data read from register 2 
reg [3:0] wreg_addr_stage5;
//reg [63:0] dmem_read_data_stage5;
//reg wregen_stage5;
//reg [3:0] nzcv_flags_cond;
reg [3:0] nzcv_flags_ALU; 
wire [3:0] nzcv_flags_reg;
reg condition_met;
assign nzcv_flags_reg = nzcv_flags_ALU; // Update the registered NZCV flags with the latest ALU output flags at the end of each cycle
always@(*)
case(inst_cond)
    //NCZV
    4'b0000: condition_met = (nzcv_flags_ALU[2]==1'b1)?1:0; // EQ: Z=1
    4'b0001: condition_met = (nzcv_flags_ALU[2]==1'b0)?1:0; // NE: Z=0
    4'b0010: condition_met = (nzcv_flags_ALU[1]==1'b1)?1:0; // CS/HS: C=1
    4'b0011: condition_met = (nzcv_flags_ALU[1]==1'b0)?1:0; // CC/LO: C=0
    4'b0100: condition_met = (nzcv_flags_ALU[0]==1'b1)?1:0; // MI: N=1
    4'b0101: condition_met = (nzcv_flags_ALU[0]==1'b0)?1:0; // PL: N=0
    4'b0110: condition_met = (nzcv_flags_ALU[3]==1'b1)?1:0; // VS: V=1
    4'b0111: condition_met = (nzcv_flags_ALU[3]==1'b0)?1:0; // VC: V=0
    4'b1000: condition_met = (nzcv_flags_ALU[1]==1'b1 && nzcv_flags_ALU[2]==1'b0)?1:0; // HI: C=1 and Z=0  
    4'b1001: condition_met = (nzcv_flags_ALU[1]==1'b0 || nzcv_flags_ALU[2]==1'b1)?1:0; // LS: C=0 or Z=1 
    4'b1010: condition_met = (nzcv_flags_ALU[0]==nzcv_flags_ALU[3])?1:0; // GE: N==V 
    4'b1011: condition_met = (nzcv_flags_ALU[0]!=nzcv_flags_ALU[3])?1:0; // LT: N!=V 
    4'b1100: condition_met = ((nzcv_flags_ALU[2]==1'b0) && (nzcv_flags_ALU[3]==nzcv_flags_ALU[0]))?1:0; // GT: Z=0 and N=V ****************
    4'b1101: condition_met = ((nzcv_flags_ALU[2]==1'b1) || (nzcv_flags_ALU[3]!=nzcv_flags_ALU[0]))?1:0; // LE: Z=1 or N!=V ****************
    4'b1110: condition_met = 1'b1; // AL (1110): always
    4'b1111: condition_met = 1'b0; // NV (1111): never
endcase
wire [1:0] type_stage2 = instruction_stage2[27:26];
wire [4:0] shft_amt = instruction_stage2[11:7];
wire [31:0] se_offset;
//If type is 2'b10 (B, BL), sign extend the 24-bit offset and shift left by 2, else sign extend the 12-bit offset and shift left by 2
assign se_offset = (type_stage2 == 2'b10) ?
						 {6'b0, instruction_stage2[23:0], 2'b0}:
						 {20'b0, instruction_stage2[11:0]};

assign branch_addr = pc_prev + 32'd8 + se_offset;
//was 32, changed to 64
// condition code evaluation against stored NZCV flags: [0]=N [1]=C [2]=Z [3]=V
/*wire condition_met =
//    (inst_cond == 4'b0000) ?  nzcv_flags[2]                                       :  // EQ: Z=1
//    (inst_cond == 4'b0001) ? ~nzcv_flags[2]                                       :  // NE: Z=0
    //N == V for GE and N != V for LT are used to determine whether the branch should be taken for signed comparisons, N==V means both numbers are positive or both numbers are negative, N!=V means one number is positive and the other number is negative
    (inst_cond == 4'b1010) ? (nzcv_flags[0] == nzcv_flags[3])                     :  // GE: N==V
    (inst_cond == 4'b1011) ? (nzcv_flags[0] != nzcv_flags[3])                     :  // LT: N!=V
    (inst_cond == 4'b1100) ? (~nzcv_flags[2] && (nzcv_flags[0]==nzcv_flags[3]))   :  // GT: Z=0 and N==V
    (inst_cond == 4'b1101) ? ( nzcv_flags[2] || (nzcv_flags[0]!=nzcv_flags[3]))   :  // LE: Z=1 or N!=V
    (inst_cond == 4'b1110) ? 1'b1 : 1'b0;                                                   // AL (1110): always
*/
assign branch_taken = branch && condition_met;
reg regWrite_stage5;
// declare wdata stage5 and waddr stage 5
wire [63:0] wData_stage5;
// reg1, reg2, wdata addr not decoded 

register_file regfile (
    .clk(clk),
    .rst(rst),                      // ? FIXED: Now matches register_file port
    .r0addr(reg1_addr_stage2),             // ? FIXED: 3-bit address
    .r1addr(reg2_addr_stage2),             // ? FIXED: 3-bit address
    .waddr(wreg_addr_stage5),       // ? FIXED: 3-bit address (delayed!)
    .wdata(wData_stage5),              // Write data (from memory)
    .wena(regWrite_stage5),          // Write enable (delayed!)
	 .pc(pc),
    .r0data(reg1_data),             // Read data 0
    .r1data(reg2_data)              // Read data 1
);



wire [63:0] reg1_data_update;

assign reg1_data_update = (cmd[4:1] == 4'b1101) ? {59'b0,shft_amt}: reg1_data;
//============================================================================
//  PIPELINE DELAY REGISTER 2 (Stage 2 to 3) ( To dummy)
//============================================================================

reg [3:0] wreg_addr_stage3; 
reg [63:0]reg1_data_stage3;
reg [63:0]reg2_data_stage3;
reg [31:0]se_offset_stage3;
reg [3:0] nzcv_flags_stage3;
// control signals 
//reg regDst_stage3;
reg [1:0] aluOp_stage3;
reg aluSrc_stage3;
reg memWrite_stage3;
reg memtoReg_stage3;
reg regWrite_stage3;
reg [4:0] cmd_stage3;

// inst

always @(posedge clk) begin
    if (rst) begin
        wreg_addr_stage3 <= 4'b0;
        reg1_data_stage3 <= 64'b0;
        reg2_data_stage3 <= 64'b0;
        branch_addr_stage3<=32'b0;
        se_offset_stage3<=32'b0;
        nzcv_flags_stage3 <= 4'b0;
        //regDst_stage3 <= 0;
        aluOp_stage3 <= 2'b0;
        aluSrc_stage3 <= 0;
        branch_stage3 <= 0;
        memWrite_stage3 <= 0;
        memtoReg_stage3 <= 0;
        regWrite_stage3 <= 0;
        cmd_stage3 <= 5'b0;
    end 
    else if (branch_stage3) begin                          
        wreg_addr_stage3 <= 4'b0;
        reg1_data_stage3 <= 64'b0;
        reg2_data_stage3 <= 64'b0;
        //branch_addr_stage3<=32'b0;
        se_offset_stage3<=32'b0;
        nzcv_flags_stage3 <= 4'b0;
        //regDst_stage3 <= 0;
        aluOp_stage3 <= 2'b0;
        aluSrc_stage3 <= 0;
        branch_stage3 <= 0;
        memWrite_stage3 <= 0;
        memtoReg_stage3 <= 0;
        regWrite_stage3 <= 0;
        cmd_stage3 <= 5'b0;
    end
    else begin
        wreg_addr_stage3 <= wreg_addr_stage2;
        reg1_data_stage3 <= reg1_data_update;
        reg2_data_stage3 <= reg2_data;
        branch_stage3<=branch_taken;
        branch_addr_stage3<=branch_addr;
        se_offset_stage3<=se_offset;
        //regDst_stage3 <= regDst;
        aluOp_stage3 <= aluOp;
        aluSrc_stage3 <= aluSrc;
        memWrite_stage3 <= memWrite;
        memtoReg_stage3 <= memtoReg;
        regWrite_stage3 <= regWrite;
        cmd_stage3 <= cmd;
        nzcv_flags_stage3 <= nzcv_flags_reg;
    end
end
//============================================================================
//  Execution Stage - Stage 3
//============================================================================
wire [63:0]ALU_leg1 = reg1_data_stage3;
// if aluSrc is 1, ALU_leg2 is the sign-extended offset, else ALU_leg2 is reg2 data
wire [63:0]ALU_leg2 = aluSrc_stage3?({32'b0,se_offset_stage3}):(reg2_data_stage3);

wire [3:0]flagout;
// stored NZCV flags register: [0]=N [1]=C [2]=Z [3]=V, updated by S-bit instructions

wire [63:0] aludata;
// A_next is the post-indexed base register writeback address for LDR/STR
wire [63:0] alu_base_writeback;
//A-next = branch_addr_stage3 if branch, else A-next = A

ALU alu(.opcode_initial(cmd_stage3),.A(ALU_leg1),.B(ALU_leg2),.ALU_op(aluOp_stage3),.A_next(alu_base_writeback),.result(aludata),.flag_in(nzcv_flags_stage3),.flag_out(flagout));

// update NZCV flags on posedge when S-bit is set
  // For instructions that update flags (S-bit set), we latch the output flags from the ALU into the nzcv_flags register. This allows subsequent instructions to evaluate conditions based on these flags.
always@(*)
begin
if (rst) nzcv_flags_ALU <= 4'b0;
if(cmd_stage3[0])
nzcv_flags_ALU<=flagout;
end
//============================================================================
//  PIPELINE DELAY REGISTER 3 (Stage 3 to 4)
//============================================================================

reg [3:0] wreg_addr_stage4; 
reg [63:0]reg1_data_stage4;
reg [63:0]reg2_data_stage4;
reg [63:0] aludata_stage4;
reg memWrite_stage4;
reg memtoReg_stage4;
reg regWrite_stage4;

always @(posedge clk) begin
    if (rst) begin
        wreg_addr_stage4 <= 4'b0;
	    reg1_data_stage4 <= 64'b0;
	    reg2_data_stage4 <= 64'b0;

    // control signals
        memWrite_stage4 <= 0;
        memtoReg_stage4 <= 0;
        regWrite_stage4 <= 0;

    // alu data
        aludata_stage4 <= 64'b0;
    end else begin
        wreg_addr_stage4 <= wreg_addr_stage3;
	    reg1_data_stage4 <= reg1_data_stage3;
	    reg2_data_stage4 <= reg2_data_stage3;

    // control signals
        memWrite_stage4 <= memWrite_stage3;
        memtoReg_stage4 <= memtoReg_stage3;
        regWrite_stage4 <= regWrite_stage3;

    // alu
        aludata_stage4 <= aludata;
    end
end

//============================================================================
// DATA MEMORY (DMEM)
//============================================================================
wire [63:0] dmemData;
assign addressA=aludata_stage4[10:2]; //address A
assign ctrl_processor={memWrite_stage4,memtoReg_stage4}; //wea and rea
assign memorydataA_in=reg2_data_stage4;
//dmem dmem1 (
//    .clka(clk),                     // Port A clock
//    .wea(memWrite_stage4),           // Write enable (delayed!)
//    .addra(aludata_stage4[10:2]),         // Address from Register 1 (8 bits for 256 depth)
//    .dina(reg2_data_stage4),               // Write data from Register 2
//    .douta(dmemData),         // Read data output
//    
//    // Port B - not used, tie off to prevent warnings
//    .clkb(clk),
//    //.web(1'b0),
//    .addrb(addressB),
//    //.dinb(64'b0),
//    .doutb(memorydata)                        // Leave unconnected
//);
assign dmemData=memorydataA_out;

//============================================================================
//  PIPELINE DELAY REGISTER 4 (Stage 4 to 5)
//============================================================================
reg [63:0] dmemData_stage5;
reg [63:0] aludata_stage5;
reg memtoReg_stage5;
always @(posedge clk) begin               //************change to negedge if needed
    if (rst) begin
        wreg_addr_stage5 <= 4'b0;
        memtoReg_stage5 <= 0;
        regWrite_stage5 <= 0;
        aludata_stage5 <= 64'b0;

    end else begin
        wreg_addr_stage5 <= wreg_addr_stage4;
        memtoReg_stage5 <= memtoReg_stage4;
        regWrite_stage5 <= regWrite_stage4;
        aludata_stage5 <= aludata_stage4;
    end
end

//============================================================================
// 7. WRITEBACK - Memory output to Register File
//============================================================================
assign wData_stage5 =(memtoReg_stage5)?(dmemData):(aludata_stage5);
endmodule
