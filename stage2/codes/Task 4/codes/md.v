module md(
    input  wire        clk,
    input  wire [2:0]  move,

    input  wire [15:0] dist_left,
	 input  wire [15:0] dist_mid,
    input  wire [15:0] dist_right,


    output reg  in_1,
    output reg  in_2,
    output reg  in_3,
    output reg  in_4,
	 
    output wire en_a,   // Left motor PWM
    output wire en_b    // Right motor PWM
);

    // =====================================================
    // PWM GENERATOR
    // =====================================================
    reg [7:0] pwm_cnt = 8'd0;
    always @(posedge clk)
        pwm_cnt <= pwm_cnt + 1'b1;

    localparam [7:0] BASE_DUTY_l = 8'd150;
    localparam [7:0] BASE_DUTY_r = 8'd150;
    // =====================================================
    // PID REGISTERS
    // =====================================================
    reg signed [16:0] error;
    reg signed [16:0] prev_error;
    reg signed [17:0] derivative;
    reg signed [31:0] integral;
    reg signed [31:0] correction;

    // PID GAINS
    localparam signed [7:0] KP = 8'sd2;
    localparam signed [7:0] KI = 8'sd0;
    localparam signed [7:0] KD = 8'sd1;
	 wire pid_enable;
//	 reg hard_stop,hard_stop1;
	 assign pid_enable = ((move == 3'b001) && (dist_left  < 16'd160) &&(dist_right < 16'd160))?1:0;
	 
//always@(posedge clk)	 begin
//    hard_stop = ((move == 3'b001) && (dist_mid < 30))?1:0;
//end
    // =====================================================
    // PID CALCULATION (FORWARD ONLY)
    // =====================================================
    always @(posedge clk) begin
    if (pid_enable) begin
        // Current error
        error <= $signed(dist_left) - $signed(dist_right);

        // Integral with clamp
        if ((integral + error) > 32'sd200000)
            integral <= 32'sd200000;
        else if ((integral + error) < -32'sd200000)
            integral <= -32'sd200000;
        else
            integral <= integral + error;

        // Derivative
        derivative <= error - prev_error;
        prev_error <= error;

        correction <= (KP * error) +
                      (KI * integral) +
                      (KD * derivative);
    end
    else begin
        error       <= 0;
        prev_error  <= 0;
        derivative  <= 0;
        integral    <= 0;
        correction  <= 0;
    end
end

    // =====================================================
    // DEAD BAND + SATURATION
    // =====================================================
    reg signed [15:0] corr_limited;

    always @(*) begin
        if (error > -17'sd50 && error < 17'sd50)
            corr_limited = 0;
        else if (correction > 32'sd80)
            corr_limited = 16'sd80;
        else if (correction < -32'sd80)
            corr_limited = -16'sd80;
        else
            corr_limited = correction[15:0];
    end

    // =====================================================
    // SPEED CONTROL
    // =====================================================
    reg signed [9:0] duty_l_s;
    reg signed [9:0] duty_r_s;

    always @(*) begin
        duty_l_s = BASE_DUTY_l;
        duty_r_s = BASE_DUTY_r;

       if (pid_enable) begin
				 if (corr_limited > 0)
					  duty_r_s = BASE_DUTY_r - corr_limited;
				 else if (corr_limited < 0)
					  duty_l_s = BASE_DUTY_l + corr_limited;
			end

    end

    // =====================================================
    // DUTY CLAMPING
    // =====================================================
    wire [7:0] duty_left  =
        (duty_l_s < 0)   ? 8'd0   :
        (duty_l_s > 255) ? 8'd255 :
                           duty_l_s[7:0];

    wire [7:0] duty_right =
        (duty_r_s < 0)   ? 8'd0   :
        (duty_r_s > 255) ? 8'd255 :
                           duty_r_s[7:0];

    // =====================================================
    // PWM OUTPUTS (FIXED)
    // =====================================================
assign en_a = (move == 3'b000)? 0:(pwm_cnt < duty_right);
assign en_b = (move == 3'b000)? 0:(pwm_cnt < duty_left);

    // =====================================================
    // MOTOR DIRECTION LOGIC
    // =====================================================
    always @(*) begin
//	 hard_stop1 = hard_stop;
//	 
//if (hard_stop1)begin 
//		in_1 = 0; in_2 = 0;
//		in_3 = 0; in_4 = 0;
//		hard_stop1 = 0;
//end else begin
        case (move)
            3'b001,3'b101: begin   // FORWARD
                in_1 = 1; in_2 = 0;
                in_3 = 1; in_4 = 0;
            end

            3'b010: begin   // LEFT
                in_1 = 0; in_2 = 0;
                in_3 = 1; in_4 = 0;
            end

            3'b011: begin   // RIGHT
                in_1 = 1; in_2 = 0;
                in_3 = 0; in_4 = 0;
            end

            3'b100: begin   // U-TURN
                in_1 = 0; in_2 = 1;
                in_3 = 1; in_4 = 0;
            end
				3'b000: begin
				   in_1 = 0; in_2 = 0;
					in_3 = 0; in_4 = 0;
				end
        endcase
    end
//	 end

endmodule
