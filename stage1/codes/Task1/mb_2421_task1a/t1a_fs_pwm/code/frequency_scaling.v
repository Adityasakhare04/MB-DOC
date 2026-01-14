
module frequency_scaling (
    input clk_50M,
    output reg clk_3125KHz
);

initial begin
    clk_3125KHz = 0;
end
//////////////////DO NOT MAKE ANY CHANGES ABOVE THIS LINE //////////////////

reg [2:0] counter = 0;
always @ (posedge clk_50M) begin
if (counter == 3'd8) begin
	clk_3125KHz = ~clk_3125KHz;
	counter = 3'd1;
end 
else begin	
	counter = counter + 3'd1; 
end
end

//////////////////DO NOT MAKE ANY CHANGES BELOW THIS LINE //////////////////

endmodule
