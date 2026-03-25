`timescale 1ns / 1ps

module simd_core_tb;

reg        clk;
reg        rst;
reg  [8:0] addressB;
wire [63:0] memorydata;
wire [63:0] writeback_stuff;
wire [31:0] debug_pc;
wire [31:0] debug_instruction;
wire [63:0] result_final;
wire start_final;

simd_core uut (
    .clk            (clk),
    .rst            (rst),
    .addressB       (addressB),
    .memorydata     (memorydata),
    .writeback_stuff(writeback_stuff),
    .debug_pc       (debug_pc),
    .debug_instruction(debug_instruction),
	 .result_final(result_final),
	 .start_final(start_final)
);

initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

initial begin
    rst      = 1;
    addressB = 9'h000;
    #10;
    rst = 0;
    #2000;
    $finish;
end

// PC and instruction
always @(posedge clk) begin
    $display("t=%0t | PC=%h | instr=%h",
        $time,
        uut.pc,
        uut.instruction_stage2
    );
end

// mask pipeline ? using your actual signal names
always @(posedge clk) begin
    $display("t=%0t | is_cmp_pe=%b | mask_out_pe=%b | mask_reg=%b | mask_reg_ex2=%b | mask_reg_ex3=%b | mask_reg_ex4=%b | mask_reg_stage4=%b | mask_reg_stage5=%b",
        $time,
        uut.is_cmp_pe,
        uut.mask_out_pe,
        uut.mask_reg,
        uut.mask_reg_ex2,
        uut.mask_reg_ex3,
        uut.mask_reg_ex4,
        uut.mask_reg_stage4,
        uut.mask_reg_stage5
    );
end


// PE inputs and outputs
always @(posedge clk) begin
    $display("t=%0t | pe_leg1=%h | pe_leg2=%h | pe_out=%h | is_cmp=%b | mask_out=%b",
        $time,
        uut.pe_leg1,
        uut.pe_leg2,
        uut.pe_out_data,
        uut.is_cmp_pe,
        uut.mask_out_pe
    );
end

// register file writes
always @(posedge clk) begin
    if (uut.reg_file.wena) begin
        $display("t=%0t | REGWRITE: r%0d <= %h | mask=%b",
            $time,
            uut.reg_file.waddr,
            uut.reg_file.wdata,
            uut.reg_file.mask
        );
    end
end

// key register values
always @(posedge clk) begin
    $display("t=%0t | r3=%h | r8=%h | r15=%h",
        $time,
        uut.reg_file.rf[3],
        uut.reg_file.rf[8],
        uut.reg_file.rf[15]
    );
end

// control signals
always @(posedge clk) begin
    $display("t=%0t | is_movi=%b | peOp=%b | imm_load_acc=%b | opcode=%b | rn=%b | rd=%b",
        $time,
        uut.is_movi,
        uut.peOp,
        uut.imm_load_acc,
        uut.opcode,
        uut.rn,
        uut.rd
    );
end

// writeback
always @(posedge clk) begin
    $display("t=%0t | wData=%h | regWrite=%b | waddr=r%0d | memtoReg=%b",
        $time,
        uut.wData_stage5,
        uut.regWrite_stage5,
        uut.wreg_addr_stage5,
        uut.memtoReg_stage5
    );
end

///debug
always @(posedge clk) begin
    $display("t=%0t | bf_add_ex3=%b | bf_ex3_data1=%h | bf_ex3_data2=%h | sub=%b | exp_max=%h | sig1=%h | sig2=%h | bfloat_result=%h",
        $time,
        uut.bf_add_ex3,
        uut.bf_ex3_data1,
        uut.bf_ex3_data2,
        uut.sub,
        uut.exp_max,
        uut.sig1_aligned,
        uut.sig2_aligned,
        uut.bfloat_result
    );
end
//

initial begin
    $dumpfile("simd_core_tb.vcd");
    $dumpvars(0, simd_core_tb);
end



initial begin
    #20000;
    $display("WATCHDOG: timeout at 20000 ns");
    $finish;
end

endmodule
