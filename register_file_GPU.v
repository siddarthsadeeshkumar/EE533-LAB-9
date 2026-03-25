// Register File: The GPU core should address 2 or more registers (at least 64-bit wide). The
// registers may be shared with an AI-acceleration module for maximum matrix and/or vector
// operations. Each instruction specifies the data type, and the execution unit processes all 4
// packed elements in parallel within a single clock cycle. 

module register_file_GPU(
    input clk,
    input rst,
    input [3:0]  r1addr,
    input [3:0]  r2addr,
    input [3:0]  r3addr,
    input wena,
    input [3:0]  waddr,
    input [63:0] wdata,
    input [3:0]  mask,        // per-lane write enable
    output [63:0] r1data,
    output [63:0] r2data,
    output [63:0] r3data
);

reg [63:0] rf [15:0];

always @(posedge clk) begin
    if (rst) begin
        rf[0]<= 64'd0;
        rf[1]<= 64'd0;
        rf[2]<= 64'd0;
        rf[3]<= 64'd0;
        rf[4]<= 64'd0;
        rf[5]<= 64'd0;
        rf[6]<= 64'd0;
        rf[7]<= 64'd0;
        rf[8]<= 64'd0;
        rf[9]<= 64'd0;
        rf[10]<= 64'd0;
        rf[11]<= 64'd0;
        rf[12]<= 64'd0;
        rf[13]<= 64'd0;   
        rf[14]<= 64'd0;  
		  rf[15]<= 64'h0003_0002_0001_0000;

    end
    else begin
        // writeback ? only if wena and not writing to threadID (r15)
        if (wena && (waddr != 4'b1111 || waddr != 4'b0000)) begin
            if (mask[0]) rf[waddr][15:0]  <= wdata[15:0];
            if (mask[1]) rf[waddr][31:16] <= wdata[31:16];
            if (mask[2]) rf[waddr][47:32] <= wdata[47:32];
            if (mask[3]) rf[waddr][63:48] <= wdata[63:48];
        end
    end
end

assign r1data = rf[r1addr];
assign r2data = rf[r2addr];
assign r3data = rf[r3addr];

endmodule
