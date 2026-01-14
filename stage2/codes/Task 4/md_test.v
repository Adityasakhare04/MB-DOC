module md_test (
    input  wire clk50,     // 50 MHz clock

    output reg IN1,
    output reg IN2,
    output reg IN3,
    output reg IN4,
    output wire ENA,
    output wire ENB
);

reg pwm_speed;
    reg [7:0] cnt = 0;
    localparam [7:0] DUTY = 8'd50; 

    always @(posedge clk50) begin
        cnt <= cnt + 1;
        pwm_speed <= (cnt < DUTY);
    end
    
//    assign move = (servo)? move_2:move_1;
    // EN pins get PWM only when moving
    assign ENA = pwm_speed;
    assign ENB = pwm_speed;
// 1 second = 50,000,000 clock cycles
localparam MAX_COUNT = 50_000_000;

reg [25:0] counter = 0;
reg [2:0] state = 0;

always @(posedge clk50) begin
    if(counter == MAX_COUNT-1) begin
        counter <= 0;
        state <= state + 1;
        if(state == 5)
            state <= 0;
    end
    else begin
        counter <= counter + 1;
    end
end

// State Machine Output
always @(*) begin
    case(state)

        3'd0: begin
            // FORWARD
            IN1 = 1; IN2 = 0;
            IN3 = 1; IN4 = 0;
        end

        3'd1: begin
            // REVERSE
            IN1 = 0; IN2 = 1;
            IN3 = 0; IN4 = 1;
        end

        3'd2: begin
            // LEFT TURN
            IN1 = 0; IN2 = 0;
            IN3 = 1; IN4 = 0;
        end

        3'd3: begin
            // RIGHT TURN
            IN1 = 1; IN2 = 0;
            IN3 = 0; IN4 = 0;
        end

        3'd4: begin
            // U TURN (Spin)
            IN1 = 1; IN2 = 0;
            IN3 = 0; IN4 = 1;
        end

        default: begin
            // STOP
            IN1 = 0; IN2 = 0;
            IN3 = 0; IN4 = 0;
        end
    endcase
end

endmodule
