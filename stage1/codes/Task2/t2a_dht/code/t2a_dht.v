
module t2a_dht(
    input clk_50M,
    input reset,
    inout sensor,
    output reg [7:0] T_integral,
    output reg [7:0] RH_integral,
    output reg [7:0] T_decimal,
    output reg [7:0] RH_decimal,
    output reg [7:0] Checksum,
    output reg data_valid
);

    initial begin
        T_integral = 0;
        RH_integral = 0;
        T_decimal = 0;
        RH_decimal = 0;
        Checksum = 0;
        data_valid = 0;
    end
//////////////////DO NOT MAKE ANY CHANGES ABOVE THIS LINE //////////////////
    
localparam START = 0,WAIT_LOW  = 1,WAIT_HIGH = 2,REC   = 3,DELAY = 4,DONE  = 5;

reg [2:0] state = START;
reg [19:0] cnt = 0;
reg [5:0]  bit_index = 0;
reg [39:0] data_reg = 0;
reg drive_enable,drive_value;   

assign sensor = drive_enable ? drive_value : 1'bz;

wire sensor_in = sensor;

always @(posedge clk_50M or negedge reset) begin
	if (!reset) begin
		cnt         <= 0;
      bit_index   <= 0;
      data_reg    <= 0;
      data_valid  <= 0; 
		drive_enable <= 0;
		drive_value  <= 0;
      state       <= START;
    end else begin
		data_valid <= 0;    
			case (state)
				
				START: begin
					cnt <= cnt + 1;
                    if (cnt < 900000) begin
//						$display("cnt value 18ms state: %0d",cnt);
						drive_enable <= 1;
						drive_value  <= 0;
                    end 
                    else if (cnt < 902000) begin
//						  $display("cnt value 40us state: %0d",cnt);
                        drive_enable <= 1;
                        drive_value  <= 1;
                    end 
                    else begin
                        drive_enable <= 0;
                        cnt <= 0;
								
                        state <= WAIT_LOW;
//								$display("Completed START state");
                    end
               end

				WAIT_LOW: begin
                 if (!sensor_in)begin
							cnt<= cnt+1;
					  end 
					  if(cnt ==4000)begin
//							$display("cnt value low state: %0d",cnt);
							cnt <=0;
							state <= WAIT_HIGH;
//							$display("Completed Waitlow state");

					  end else begin
					  state <=WAIT_LOW;
					 end
					 end
				WAIT_HIGH: begin
				
                 if (sensor_in)begin
							cnt<= cnt+1;
					  end
					  if(cnt ==4000)begin
//					  $display("cnt value high state: %0d",cnt);
//					  $display("Completed Waithigh state");
							cnt<=0;
							state <= REC;
					  end else begin
					  state <=WAIT_HIGH;
					 end
                end

                REC: begin
					 if (sensor_in)
							  cnt <= cnt + 1;
						 
						 else if (cnt > 0) begin
							  data_reg[39 - bit_index] <= (cnt > 1300) ? 1'b1 : 1'b0;
							  bit_index <= bit_index + 1;
							  cnt <= 0;
//							  $display("bit index: %0d",bit_index);
							  if (bit_index == 39)begin
									state <= DELAY;
//									$display("Completed REC state");
							  end else begin 
									state <= REC;
							 end
						 end 
						 
					end

					DELAY : begin
						cnt<=cnt+1;
						if (cnt == 1)begin
							cnt<=0;
							state <= DONE;
						end	
					end
					
                DONE: begin
						if ((data_reg[23:16] + data_reg[15:8] + data_reg[39:32] + data_reg[31:24]) == data_reg[7:0]) begin
							data_valid <=  1'b1;
                    RH_integral <= data_reg[39:32];
                    RH_decimal  <= data_reg[31:24];
                    T_integral  <= data_reg[23:16];
                    T_decimal   <= data_reg[15:8];
                    Checksum    <= data_reg[7:0];
                    cnt <= 0;
                    bit_index <= 0;
                    data_reg <= 0;
//						  $display("Completed DONE state");
						  state <= START;
						  end
                end
                default:state <= START;
            endcase
        end
    end
//////////////////DO NOT MAKE ANY CHANGES BELOW THIS LINE //////////////////
  
endmodule
