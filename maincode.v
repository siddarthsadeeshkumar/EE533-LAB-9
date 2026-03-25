`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    16:47:39 03/07/2026 
// Design Name: 
// Module Name:    maincode 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module maincode_fifo(rst,clk,fifoinput,fifo_out,ctrl_netfpga,addressB,imem_addrb,instruction,imem_web,pc_enable,pc_out,instruction_out);
input rst,clk;
input [71:0]fifoinput;
output [71:0]fifo_out;
input [1:0]ctrl_netfpga;
input [8:0]addressB;
input [7:0]imem_addrb;
input [31:0]instruction;
input imem_web;
input pc_enable;
output [31:0] pc_out;
output [31:0]instruction_out;
wire [8:0]mem_address_CPU;
wire [8:0]mem_address_GPU;
wire [1:0]ctrl_cpu;
wire [1:0]ctrl_gpu;
wire [71:0] din,din2;
wire [8:0]wrptr,rdptr;
wire [71:0]fifo_actual;
wire writecond,readcond;
wire [1:0]select;
wire wea;
wire [71:0]douta;
wire [63:0]mem_data_CPU;
wire [63:0]mem_data_GPU;
wire [8:0]addra,addrb;
wire [63:0]result_final;
wire start_final;

pipeline_datapath pd1(.clk(clk),.rst(rst),.pc_out(pc_out),.ctrl_processor(ctrl_cpu),.memorydataA_out(douta[63:0]),.memorydataA_in(mem_data_CPU),.addressA(mem_address_CPU),.imem_addrb(imem_addrb),.instruction_write(instruction),.imem_web(imem_web),.pc_enable(pc_enable),.instruction_out(instruction_out));
simd_core sc1(.clk(clk),.rst(rst),.memorydataA_out(douta[63:0]),.memorydataA_in(mem_data_GPU),.addressA(mem_address_GPU),.ctrl_processor(ctrl_gpu),.result_final(result_final),.start_final(start_final));
control c1(.fifo_input(fifoinput),.ctrl_cpu(ctrl_cpu),.ctrl_netfpga(ctrl_netfpga),.ctrl_gpu(ctrl_gpu),.writecond(writecond),.readcond(readcond),.wena(wea),.fifo_actual(fifo_actual),.select(select));

readwrite_ptr r1(.rst(rst),.clk(clk),.wrptr(wrptr),.rdptr(rdptr),.writecond(writecond),.readcond(readcond));
mux8bit m1(.A(wrptr),.B(mem_address_CPU),.C(mem_address_GPU),.D(9'b0),.Select(select),.R(addra));
mux72bit m2(.A(fifo_actual),.B({8'b0,mem_data_CPU}),.C({8'b0,mem_data_GPU}),.D(72'b0),.Select(select),.R(din));
mux8bit m3(.A(rdptr),.B(addressB),.C(addressB),.D(9'b0),.Select(select),.R(addrb));

fifo_mem2 mem(.addra(addra),.addrb(addrb),.clka(clk),.clkb(clk),.dina(din),.wea(wea),.douta(douta),.doutb(fifo_out));

endmodule
