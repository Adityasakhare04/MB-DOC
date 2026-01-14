module ultrasonic_main (
    input        clk_50M,
    input        reset_n,          

    input        echo_left,
    input        echo_mid,
    input        echo_right,

    output       trig_left,
    output       trig_mid,
    output       trig_right,

    output       op_left,
    output       op_mid,
    output       op_right,

    output [15:0] dist_left,
    output [15:0] dist_mid,
    output [15:0] dist_right
);

    ultrasonic u_left (
        .clk_50M      (clk_50M),
        .reset        (reset_n),
        .echo_rx      (echo_left),
        .trig         (trig_left),
        .op           (op_left),
        .distance_out (dist_left)
    );

    ultrasonic u_mid (
        .clk_50M      (clk_50M),
        .reset        (reset_n),
        .echo_rx      (echo_mid),
        .trig         (trig_mid),
        .op           (op_mid),
        .distance_out (dist_mid)
    );

    ultrasonic u_right (
        .clk_50M      (clk_50M),
        .reset        (reset_n),
        .echo_rx      (echo_right),
        .trig         (trig_right),
        .op           (op_right),
        .distance_out (dist_right)
    );

endmodule
