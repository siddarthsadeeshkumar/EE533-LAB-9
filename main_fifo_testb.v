`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer:
//
// Create Date:   23:37:34 03/08/2026
// Design Name:   maincode_fifo
// Module Name:   C:/Documents and Settings/student/EE533_lab8_fifo1/main_fifo_testb.v
// Project Name:  EE533_lab8_fifo1
// Target Device:  
// Tool versions:  
// Description: 
//
// Verilog Test Fixture created by ISE for module: maincode_fifo
//
// Dependencies:
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
////////////////////////////////////////////////////////////////////////////////

module main_fifo_testb;

	// Inputs
	reg rst;
	reg clk;
	reg [71:0] fifoinput;
	reg [1:0] ctrl_netfpga;
	reg [8:0] addressB;
	reg [7:0] imem_addrb;
	reg [31:0] instruction;
	reg imem_web;
	reg pc_enable;
	// Outputs
	wire [71:0] fifo_out;
	wire [31:0]pc_out;
	wire [31:0]instruction_out;

	// Instantiate the Unit Under Test (UUT)
	maincode_fifo uut (
		.rst(rst), 
		.clk(clk), 
		.fifoinput(fifoinput), 
		.fifo_out(fifo_out), 
		.ctrl_netfpga(ctrl_netfpga), 
		.addressB(addressB), 
		.imem_addrb(imem_addrb), 
		.instruction(instruction), 
		.imem_web(imem_web),
		.pc_enable(pc_enable),
		.pc_out(pc_out),
		.instruction_out(instruction_out)
	);
always #5 clk=~clk;
	initial begin
		// Initialize Inputs
		rst = 1;
		clk = 0;
		fifoinput = 0;
		ctrl_netfpga = 0;
		addressB = 0;
		imem_addrb = 0;
		instruction = 0;
		imem_web = 0;
		pc_enable=0;
		#10
		rst=0;
		imem_web=1;
		imem_addrb=8'h00;
		instruction=32'he3a04002;
		#10
		imem_addrb=8'h01;
		instruction=32'he3a05003;
		#10
		imem_addrb=8'h02;
		instruction=32'he3a06004;
		#10
		imem_addrb=8'h03;
		instruction=32'he320f000;
		#10
		imem_addrb=8'h04;
		instruction=32'he320f000;
		#10
		imem_addrb=8'h05;
		instruction=32'he320f000;
		#10
		imem_addrb=8'h06;
		instruction=32'he50b4034;
		#10
		imem_addrb=8'h07;
		instruction=32'he50b5030;
		#10
		imem_addrb=8'h08;
		instruction=32'he50b602c;
		imem_web=0;
		// Wait 100 ns for global reset to finish
		#100;
		// Add stimulus here
		pc_enable=1;
		#100
		addressB=9'h0;
		#10
		addressB=9'h1;
		#10
		addressB=9'h2;
		#100
		ctrl_netfpga=2'b10;
		fifoinput=72'd10;
		#10
		fifoinput=72'd11;
		#10
		fifoinput=72'd12;
		#100
		ctrl_netfpga=2'b01;
		#100
		ctrl_netfpga=2'b00;
	end
      
endmodule

