module motor( input clk_50KHz ,
              input [2:0]Dir,
               output reg A1,A2,B1,B2);
					
		
parameter  ForWard    = 3'b000,
           BackWard   = 3'b001,
			  Right_Turn = 3'b010,
			  Left_Turn  = 3'b100,
			  Stop       = 3'b101;
reg [2:0]current_state;
			  
always@(posedge clk_50KHz) begin
        
current_state <= Dir;
		  
   case(current_state)
      3'b000:begin 
	      	A1 <= 1'b1;
		      A2 <= 1'b0;
		      B1 <= 1'b1;
		      B2 <= 1'b0;
		 end
		3'b001:begin
	         A1 <= 1'b0;
			   A2 <= 1'b1;
			   B1 <= 1'b0;
			   B2 <= 1'b1;
		end
	  3'b010:begin
	         A1 <= 1'b1;
			   A2 <= 1'b0;
			   B1 <= 1'b0;
			   B2 <= 1'b0;
		end
	  3'b100:begin
	         A1 <= 1'b0;
		      A2 <= 1'b0;
		      B1 <= 1'b1;
		      B2 <= 1'b0;
		end
     3'b101:begin
	         A1 <= 1'b0;
		      A2 <= 1'b0;
		      B1 <= 1'b0;
		      B2 <= 1'b0;
		end
    endcase		
	end
			  
endmodule					
					

