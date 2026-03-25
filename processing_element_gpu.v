module processing_element_gpu(
    input [63:0] a,
    input [63:0] b,
    input [1:0] peOp,
    input start,
    input [2:0] opcode,
	 input imm,
    input shft_type,
    output reg [63:0] pe_out,
	 output [3:0] mask_out,
	 output reg is_cmp
);

wire [63:0] dp_out;

processing_element pe_inst0(
    .a(a[15:0]),
    .b(b[15:0]),
    .peOp(peOp),
    .start(start),
    .opcode(opcode),
	 .imm(imm),
    .shft_type(shft_type),
    .pe_out(dp_out[15:0]),
	 .mask_lane(mask_out[0])
);

processing_element pe_inst1(
    .a(a[31:16]),
    .b(b[31:16]),
    .peOp(peOp),
    .start(start),
    .opcode(opcode),
	 .imm(imm),
    .shft_type(shft_type),
    .pe_out(dp_out[31:16]),
	 .mask_lane(mask_out[1])
);

processing_element pe_inst2(
    .a(a[47:32]),
    .b(b[47:32]),
    .peOp(peOp),
    .start(start),
    .opcode(opcode),
	 .imm(imm),
    .shft_type(shft_type),
    .pe_out(dp_out[47:32]),
	 .mask_lane(mask_out[2])
);

processing_element pe_inst3(
    .a(a[63:48]),
    .b(b[63:48]),
    .peOp(peOp),
    .start(start),
    .opcode(opcode),
	 .imm(imm),
    .shft_type(shft_type),
    .pe_out(dp_out[63:48]),
	 .mask_lane(mask_out[3])
);

// Load/Store or Arithmetic output mux
reg [63:0] offset_addr;

always @(*) begin
    offset_addr = 64'b0;
    pe_out      = 64'b0;
	 is_cmp = 1'b0;

    if (start) begin
		  if (peOp == 2'b00) begin
				if(opcode == 3'b101) is_cmp = 1'b1;
		  end
        if (peOp == 2'b01) begin // load or store
            // U bit: add or subtract offset
            if (opcode[2]) offset_addr = a + b;
				else offset_addr = a - b;
            pe_out = offset_addr;       // pre-index: effective address
        end
        else begin
            pe_out = dp_out;
        end
    end
end


endmodule