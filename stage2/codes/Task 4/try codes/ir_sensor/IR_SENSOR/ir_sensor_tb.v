`timescale 1ns/1ps

module ir_sensor_tb;

    // DUT signals
    reg  clk_50MHz;
    reg  ir_reciver;
    wire s_out;

    // Instantiate DUT
    ir_sensor dut (
        .clk_50MHz (clk_50MHz),
        .ir_reciver(ir_reciver),
        .s_out     (s_out)
    );

    // -------------------------------
    // Clock generation (50 MHz)
    // Period = 20 ns
    // -------------------------------
    always #10 clk_50MHz = ~clk_50MHz;

    // -------------------------------
    // Test sequence
    // -------------------------------
    initial begin
        // Initialize
        clk_50MHz  = 0;
        ir_reciver = 0;

        $display("TIME\tIR\tS_OUT");
        $monitor("%0t\t%b\t%b", $time, ir_reciver, s_out);

        // --------------------------------
        // 1) No object (stable LOW)
        // --------------------------------
        #200;

        // --------------------------------
        // 2) Noise / glitch (should be ignored)
        // --------------------------------
        ir_reciver = 1;
        #200;              // very short pulse
        ir_reciver = 0;
        #500;

        // --------------------------------
        // 3) Object detected (stable HIGH)
        // wait > 50000 cycles
        // 50000 cycles × 20ns = 1ms
        // --------------------------------
        ir_reciver = 1;
        #1_100_000;        // slightly more than 1ms

        // --------------------------------
        // 4) Another small glitch (ignored)
        // --------------------------------
        ir_reciver = 0;
        #300;
        ir_reciver = 1;
        #300;

        // --------------------------------
        // 5) Object removed (stable LOW)
        // --------------------------------
        ir_reciver = 0;
        #1_100_000;

        // --------------------------------
        // End simulation
        // --------------------------------
        $display("Simulation finished");
        $stop;
    end

endmodule
