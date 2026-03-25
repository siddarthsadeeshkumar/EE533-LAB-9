module program_counter_GPU #(
    parameter WIDTH = 32
)
(
    input clk,
    input reset,
    input branch,
    input [WIDTH-1:0] branch_addr,
    output [WIDTH-1:0] pc_next,
    output reg [WIDTH-1:0] pc
);



always @(posedge clk) begin
    if(reset) begin
        pc <= {WIDTH{1'b0}};
	 end
    else begin
        pc <= pc_next;
    end
    
end
//assign inst_next = pc + 4;
assign pc_next = (branch) ? branch_addr : (pc + 4);

endmodule

