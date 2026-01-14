module serv (
    input  clk,          
    input  servo,                   
    output reg servo1_ctrl,
    output reg servo2_ctrl,
    output reg [2:0] move_2
);

    localparam IDLE          = 3'd0,
               SERVO1_OPEN   = 3'd1,
               SERVO2_OPEN   = 3'd2,
               SERVO2_CLOSE  = 3'd3,
               SERVO1_CLOSE  = 3'd4,
               UTURN = 3'd5;

    reg [2:0] state = IDLE;

    localparam PWM_PERIOD = 1_000_000;   
    localparam OPEN_PW    = 60_000;    
    localparam CLOSE_PW   = 50_000;    

    reg [19:0] pwm_cnt = 0;

    always @(posedge clk) begin
        if (pwm_cnt < PWM_PERIOD - 1)
            pwm_cnt <= pwm_cnt + 1;
        else
            pwm_cnt <= 0;
    end

    localparam STEP_DELAY = 50_000_000; 
    reg [25:0] delay_cnt = 0;

    wire delay_done = (delay_cnt >= STEP_DELAY);

    always @(posedge clk) begin
        if (state == IDLE)
            delay_cnt <= 0;
        else if (!delay_done)
            delay_cnt <= delay_cnt + 1;
        else
            delay_cnt <= 0;
    end

    always @(posedge clk) begin
        if (!servo) begin
            state <= IDLE;
        end else begin
            case (state)

                IDLE: begin
                        move_2 <=0;
                        state <= SERVO1_OPEN;
                end

                SERVO1_OPEN: begin
                    servo1_ctrl = (pwm_cnt < OPEN_PW);
                    move_2 <= 3'b000;
                    if (delay_done)
                        state <= SERVO2_OPEN;
                end

                SERVO2_OPEN: begin
                    servo2_ctrl = (pwm_cnt < OPEN_PW);
                    move_2 = 3'b000;
                    if (delay_done)
                        state <= SERVO2_CLOSE;
                end

                SERVO2_CLOSE: begin
                    servo2_ctrl = (pwm_cnt < CLOSE_PW);
                    move_2 = 3'b000;
                    if (delay_done)
                        state <= SERVO1_CLOSE;
                end

                SERVO1_CLOSE: begin
                    servo1_ctrl = (pwm_cnt < CLOSE_PW);
                    move_2 = 3'b000;
                    if (delay_done)
                        state <= UTURN;
                end
                
                UTURN : begin
                    move_2 = 3'b111;
                    if (delay_done)
                        state <= IDLE;
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule
