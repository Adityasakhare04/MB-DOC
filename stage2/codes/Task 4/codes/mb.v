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
// CREATED		"Wed Dec 24 18:56:26 2025"

module mb(
	clk,
	rst,
	echo_left,
	echo_mid,
	echo_right,
	in_1,
	in_2,
	in_3,
	in_4,
	en_a,
	en_b,
	trig_left,
	trig_mid,
	trig_right
);


input wire	clk;
input wire	rst;
input wire	echo_left;
input wire	echo_mid;
input wire	echo_right;
output wire	in_1;
output wire	in_2;
output wire	in_3;
output wire	in_4;
output wire	en_a;
output wire	en_b;
output wire	trig_left;
output wire	trig_mid;
output wire	trig_right;

wire	SYNTHESIZED_WIRE_0;
wire	SYNTHESIZED_WIRE_1;
wire	SYNTHESIZED_WIRE_2;
wire	[2:0] SYNTHESIZED_WIRE_3;





maze_solver	b2v_inst1(
	.clk(clk),
	.rst_n(rst),
	.left(SYNTHESIZED_WIRE_0),
	.mid(SYNTHESIZED_WIRE_1),
	.right(SYNTHESIZED_WIRE_2),
	.move_1(SYNTHESIZED_WIRE_3));


md	b2v_inst2(
	.clk(clk),
	.move(SYNTHESIZED_WIRE_3),
	.in_1(in_1),
	.in_2(in_2),
	.in_3(in_3),
	.in_4(in_4),
	.en_a(en_a),
	.en_b(en_b));


ultrasonic_main	b2v_inst5(
	.clk_50M(clk),
	.reset_n(rst),
	.echo_left(echo_left),
	.echo_mid(echo_mid),
	.echo_right(echo_right),
	.trig_left(trig_left),
	.trig_mid(trig_mid),
	.trig_right(trig_right),
	.op_left(SYNTHESIZED_WIRE_0),
	.op_mid(SYNTHESIZED_WIRE_1),
	.op_right(SYNTHESIZED_WIRE_2)
	
	
	);


endmodule
