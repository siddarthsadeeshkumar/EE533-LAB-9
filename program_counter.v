module program_counter #(
    parameter WIDTH = 32
)
(
    input clk,
    input reset,
    input branch,
	 input pc_enable,
    input [WIDTH-1:0] branch_addr,
    output [WIDTH-1:0] pc_next,
    output reg [WIDTH-1:0] pc,
	 output reg [WIDTH-1:0] pc_prev
);

//wire [WIDTH-1:0] inst_next;
always @(posedge clk) begin
    if(reset) begin
    // Reset the program counter to 0
        pc <= {WIDTH{1'b0}};
		  pc_prev <= {WIDTH{1'b0}};
	 end
    else if(pc_enable) begin
		  pc_prev <= pc;
        pc <= pc_next;
    end
    
end
//assign inst_next = pc + 4;
assign pc_next = (pc + 4);

endmodule

