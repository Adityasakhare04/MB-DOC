module soil_m (
    input  wire clk50,     // 50 MHz system clock
    input  wire dout,       // ADC data out
    output wire adc_sck,    // ADC clock
    output wire adc_cs_n,   // ADC chip select (active low)
    output wire din,        // ADC data in (channel select)
    output reg  [6:0] moisture_percent  // 0–100 %
);

    // ===== ADC calibration values (adjust after testing) =====
    parameter DRY_ADC = 12'd3400;
    parameter WET_ADC = 12'd1200;

    // ===== Clock divider for ADC =====
    reg [3:0] clk_div = 0;
    always @(posedge clk50)
        clk_div <= clk_div + 1;

    assign adc_sck = clk_div[3];  // ~3.125 MHz

    // ===== ADC control & data =====
    reg [3:0] bit_cnt = 0;
    reg [11:0] adc_data = 0;
    reg adc_cs = 1'b1;

    assign adc_cs_n = adc_cs;
    assign din = 1'b0;  // channel 0 selected

    // ===== ADC read sequence =====
    always @(negedge adc_sck) begin
        bit_cnt <= bit_cnt + 1;

        if (bit_cnt == 0)
            adc_cs <= 1'b0;   // start conversion

        if (bit_cnt == 15)
            adc_cs <= 1'b1;   // end conversion
    end

    always @(posedge adc_sck) begin
        // ADC outputs valid data from bit 4 to 15
        if (bit_cnt >= 4 && bit_cnt <= 15)
            adc_data[15 - bit_cnt] <= dout;
    end

    // ===== Moisture calculation =====
    always @(posedge adc_sck) begin
        if (bit_cnt == 15) begin
            if (adc_data >= DRY_ADC)
                moisture_percent <= 7'd0;     // completely dry
            else if (adc_data <= WET_ADC)
                moisture_percent <= 7'd100;   // fully wet
            else
                moisture_percent <= 
                    ((DRY_ADC - adc_data) * 100) / (DRY_ADC - WET_ADC);
        end
    end

endmodule
