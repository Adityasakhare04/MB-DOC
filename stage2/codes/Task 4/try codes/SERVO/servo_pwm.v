module servo_pwm (
    input  wire        clk_50KHz,
    input  wire [1:0]  angle_sel,   
    output reg         pwm_out
);

    reg [9:0] counter;             
    reg [9:0] pulse_width;          

    localparam DEG_0   = 2'b00;
    localparam DEG_90  = 2'b01;
    localparam DEG_180 = 2'b10;

    always @(*) begin
        case (angle_sel)
            DEG_0:   pulse_width = 10'd50;   
            DEG_90:  pulse_width = 10'd75;   
            DEG_180: pulse_width = 10'd100;  
            default: pulse_width = 10'd75;
        endcase
    end

    always @(posedge clk_50KHz) begin
        if (counter == 10'd999)
            counter <= 10'd0;
        else
            counter <= counter + 1'b1;
    
        if (counter < pulse_width)
            pwm_out <= 1'b1;
        else
            pwm_out <= 1'b0;
    end

endmodule
