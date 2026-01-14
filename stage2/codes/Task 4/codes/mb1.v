// Copyright (C) 2020  Intel Corporation. All rights reserved.
// Your use of Intel Corporation's design tools, logic functions 
// and other software and tools, and any partner logic 
// functions, and any output files from any of the foregoing 
// (including device programming or simulation files), and any 
// associated documentation or information are expressly subject 
// to the terms and conditions of the Intel Program License 
// Subscription Agreement, the Intel Quartus Prime License Agreement,
// the Intel FPGA IP License Agreement, or other applicable license
// agreement, including, without limitation, that your use is for
// the sole purpose of programming logic devices manufactured by
// Intel and sold by Intel or its authorized distributors.  Please
// refer to the applicable agreement for further details, at
// https://fpgasoftware.intel.com/eula.

// PROGRAM		"Quartus Prime"
// VERSION		"Version 20.1.0 Build 711 06/05/2020 SJ Lite Edition"
// CREATED		"Mon Dec 29 07:00:02 2025"

module mb1(
	clk,
	rst,
	left,
	mid,
	right,
	in1,
	in2,
	in3,
	in4,
	ena,
	enb,
	trigL,
	trigM,
	trigR
);


input wire	clk;
input wire	rst;
input wire	left;
input wire	mid;
input wire	right;
output wire	in1;
output wire	in2;
output wire	in3;
output wire	in4;
output wire	ena;
output wire	enb;
output wire	trigL;
output wire	trigM;
output wire	trigR;

wire	[2:0] SYNTHESIZED_WIRE_0;
wire	SYNTHESIZED_WIRE_1;
wire	SYNTHESIZED_WIRE_2;
wire	SYNTHESIZED_WIRE_3;





md	b2v_inst(
	.clk(clk),
	.move(SYNTHESIZED_WIRE_0),
	.in_1(in1),
	.in_2(in2),
	.in_3(in3),
	.in_4(in4),
	.en_a(ena),
	.en_b(enb));


t2c_maze_explorer	b2v_inst1(
	.clk(clk),
	.rst_n(rst),
	.left(SYNTHESIZED_WIRE_1),
	.mid(SYNTHESIZED_WIRE_2),
	.right(SYNTHESIZED_WIRE_3),
	.move(SYNTHESIZED_WIRE_0));


ultrasonic_main	b2v_inst2(
	.clk_50M(clk),
	.reset_n(rst),
	.echo_left(left),
	.echo_mid(mid),
	.echo_right(right),
	.trig_left(trigL),
	.trig_mid(trigM),
	.trig_right(trigR),
	.op_left(SYNTHESIZED_WIRE_1),
	.op_mid(SYNTHESIZED_WIRE_2),
	.op_right(SYNTHESIZED_WIRE_3)
	
	
	);


endmodule
