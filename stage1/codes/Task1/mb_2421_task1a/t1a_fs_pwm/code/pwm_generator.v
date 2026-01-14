
module pwm_generator(
    input clk_3125KHz,
    input [3:0] duty_cycle,
    output reg clk_195KHz, pwm_signal
);

initial begin
    clk_195KHz = 0; pwm_signal = 1;
end
//////////////////DO NOT MAKE ANY CHANGES ABOVE THIS LINE //////////////////

reg [3:0] counter = 0;
reg [3:0] pwm = 0;
always @(posedge clk_3125KHz) begin
if (counter == 4'd0)begin
clk_195KHz = ~clk_195KHz;
end 
if (pwm >= 4'd15) begin
	pwm <= 4'd0;
end else begin
	pwm <= pwm + 4'd1;
end
if (pwm < duty_cycle) begin
	pwm_signal <= 1;
end else begin
	pwm_signal <= 0;
end
if (counter == 4'd8) begin
	clk_195KHz = ~clk_195KHz;
	counter = 4'd1;
end else begin
	counter = counter + 4'd1;
end
end

//////////////////DO NOT MAKE ANY CHANGES BELOW THIS LINE //////////////////

endmodule

