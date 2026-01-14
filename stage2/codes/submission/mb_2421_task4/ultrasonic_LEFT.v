/*
Module HC_SR04 Ultrasonic Sensor

This module will detect objects present in front of the range, and give the distance in mm.

Input:  clk_50M - 50 MHz clock
        reset   - reset input signal (Use negative reset)
        echo_rx - receive echo from the sensor

Output: trig    - trigger sensor for the sensor
        op     -  output signal to indicate object is present.
        distance_out - distance in mm, if object is present.
*/

// module Declaration
module ultrasonic_LEFT(
    input clk_50M, reset, echo_rx,
    output reg trig,
    output op,
    output wire [15:0] distance_out
);

initial begin
    trig = 0;
end
//////////////////DO NOT MAKE ANY CHANGES ABOVE THIS LINE //////////////////

parameter ST_IDLE = 2'd0,
          ST_TRIG = 2'd1,
          ST_ECHO = 2'd2;

reg [1:0]  state = ST_IDLE;
reg [16:0] counter = 0;
reg [19:0] wait_cnt = 0;
reg op_r = 0;
reg [15:0] distance_r = 0;
reg first_trig = 0;


assign op = op_r;
assign distance_out = distance_r;

localparam TRIG_PULSE = 500,SETTLE_DELAY = 50,INTER_TRIG = 600553;     

always @(posedge clk_50M or negedge reset) begin
    if (!reset) begin
        state      <= ST_IDLE;
        trig       <= 1'b0;
        counter    <= 0;
        wait_cnt   <= 0;
        op_r       <= 0;
        distance_r <= 0;
        first_trig <= 0;
    end else begin
        // Inter-trigger delay handling
        if (first_trig) begin
            if (wait_cnt < INTER_TRIG) begin
                wait_cnt <= wait_cnt + 1;
            end else begin
                wait_cnt <= 0;// start next trigger
					 op_r <= 0;	 
                state    <= ST_TRIG;
            end
        end
			
        case (state)
            ST_IDLE: begin
                if (counter < SETTLE_DELAY) // 1us delay
                    counter <= counter + 1;
                else begin
                    counter    <= 0;
                    state      <= ST_TRIG;
                    first_trig <= 1;
                end
            end

            ST_TRIG: begin
                trig <= 1'b1;
					
                if (counter < TRIG_PULSE) // generating 10us trig pulse
                    counter <= counter + 1;
                else begin
                    trig       <= 1'b0;
                    counter    <= 0;
						   
                    state      <= ST_ECHO;
                end
            end

            ST_ECHO: begin
                if (echo_rx)
                    counter <= counter + 1;  // counting echo high time
                else if (counter != 0) begin
                    distance_r <= (counter + (295/2)) / 295;          
                    op_r <= (((counter + (295/2)) / 295) < 70) ? 1'b1 : 1'b0; 
                    counter    <= 0; 
                end
            end

            default: state <= ST_IDLE;
        endcase
    end
end

//////////////////DO NOT MAKE ANY CHANGES BELOW THIS LINE //////////////////

endmodule