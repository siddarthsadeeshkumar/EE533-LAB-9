module processing_element
(
    input [15:0] a,
    input [15:0] b,
	 input [1:0] peOp,
	 input start,
	 input [2:0] opcode,
	 input imm,
	 input shft_type,
    output wire [15:0] pe_out,
	 output reg mask_lane
);

reg [15:0] result;

wire [15:0] relu_result;
assign relu_result = ($signed(a) < 0) ? 16'b0 : a;

wire [15:0] sub_result = a - b;


always @(*) begin
        result = 16'b0;  
		  mask_lane = 1'b1;
        if (start) begin
            if (peOp == 2'b00) begin
                case (opcode)
                    // and 
                    3'b000: result = a&b; 
                    // xor
                    3'b001: result = a^b;
                    // or
                    3'b010: result = a|b;                               
                    // sub 
                    3'b011: result = a-b;
                    // add
                    3'b100: result = a+b;         
                    // cmp - mask only
                    3'b101: begin
										result = a; 
										mask_lane = (a == b) ? 1'b1 : 1'b0; 
									end
                    // mov or lsl
                    3'b110: result = imm? b : (shft_type == 1'b0)? b << a : b >> a;
						  // relu
						  3'b111: result = relu_result;
                endcase
            end 
           
            else if (peOp == 2'b11) result = a*b;
        end
end 
		  
assign pe_out = result;

endmodule