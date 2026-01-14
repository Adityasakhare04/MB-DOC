module encoder_channel_A( input pulse_M1,
                          input pulse_M2,
							     input clk_50MHz,
								  output reg [11:0] enc_a_M1,
								  output reg [11:0] enc_a_M2 );


reg        sync_pulse_M1;
reg [10:0] final_pulse_M1;
    
reg        sync_pulse_M2;
reg [10:0] final_pulse_M2; 
 
always@(posedge clk_50MHz) begin // for the synchronization of enable signals
      sync_pulse_M1  <= pulse_M1;
      final_pulse_M1 <= sync_pulse_M1;
		
      sync_pulse_M2  <= pulse_M2;
      final_pulse_M2 <= sync_pulse_M2;		
end

always@(posedge clk_50MHz) begin
      
     enc_a_M1 <= final_pulse_M1;
	  enc_a_M2 <= final_pulse_M2;  

end
endmodule