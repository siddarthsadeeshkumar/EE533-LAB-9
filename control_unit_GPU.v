// Control Unit: The control unit manages the fetch-decode-execute cycle using a single
// program counter. The control unit fetches one instruction per cycle, decodes, execute, and
// writes back the result

module control_unit_GPU(
    input [31:0] instruction,
    output reg regDst,
    output reg [1:0] peOp,
    output reg peSrc,
    output reg branch,
    output reg memWrite,
    output reg regWrite,
    output reg memtoReg,
	 output  imm_load_acc,
	 output  tensor_en,
	 output  load_tensor,
	 output  bfloat_en,
	 output  int_en,
	 output  bf_add,
	 output  bf_mul,
	 output  bf_fma,
	 output bf_relu,
	 output  int_fma,
	 output [2:0] opcode,
	 output [3:0] rn,
	 output [3:0] rd,
	 output [3:0] rs,
	 output [3:0] rm,
	 output [15:0] op2,
	 output shftype,
	 output [3:0] shftamt
);

wire instype = instruction[31]; // 0-Vector, 1-tensor
wire datatype = instruction[30]; 
wire [1:0] op = instruction[29:28]; 
assign imm_load_acc = instruction[27];
assign  opcode = instruction[26:24];
assign rn = instruction[23:20];
assign  rd = instruction[19:16];
assign  op2 = instruction[15:0]; 
assign  rs = op2[15:12];
assign rm = op2[3:0];

assign shftype = imm_load_acc? 1'b0: op2[4];
assign shftamt = op2[8:5];

assign tensor_en = instype&datatype;
assign load_tensor = instype&!datatype;
assign bfloat_en = !instype&!datatype;
assign int_en = !instype&datatype;

assign bf_add = ({bfloat_en,op,opcode} == 6'b100100)? 1'b1 : 1'b0;
assign bf_relu = ({bfloat_en,op,opcode} == 6'b100111)? 1'b1 : 1'b0;
assign bf_mul = ({bfloat_en,op,imm_load_acc} == 4'b1110) ? 1'b1: 1'b0;
assign bf_fma = ({bfloat_en,op,imm_load_acc} == 4'b1111) ? 1'b1: 1'b0;
assign int_fma = ({int_en,op,imm_load_acc} == 4'b1111) ? 1'b1:1'b0;

always @(*) begin
    regDst   = 0;
    peOp     = 2'b00;
    peSrc    = 0;
    branch   = 0;
    memWrite = 0;
    regWrite = 0;
    memtoReg = 0;
    case(op) 
        2'b00: begin // data processing
            regDst = 1;
            peOp = 2'b00;
            peSrc = imm_load_acc;
            branch = 0;
            memWrite = 0;
            regWrite = 1;
            memtoReg = 0;
        end
        2'b01: begin // load/ store 
            regDst = imm_load_acc; // load = 1; str = 0
            peOp = 2'b01;
            peSrc = 1;
            branch = 0;
            memWrite = ~imm_load_acc;
            regWrite = imm_load_acc;
            memtoReg = imm_load_acc; //X
        end
		  
		  2'b11: begin // bf
				regDst = 1;
            peOp = 2'b11;
            peSrc = 0; //
            branch = 0;
            memWrite = 0;
            regWrite = 1;
            memtoReg = 0;
				end
	
    endcase
//    if (({type,immediate} == 3'b101) && (link == 0)) begin //branch
//        regDst = 0; //X
//        peOp = 2'b01;
//        peSrc = 0;
//        branch = 1;
//        memWrite = 0;
//        regWrite = 0;
//        memtoReg = 0; //X
//		  accOn = 0;
//    end
end

endmodule
