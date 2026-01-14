module mi_indicator(
	input ir,
	input left,mid,right,
	output reg servo
);

always@(*)begin
	if (!ir) begin
		servo = 1'b0;
	end
	else if ({left,mid,right} == 3'b111) begin
		servo = 1'b1;
	end
end
endmodule