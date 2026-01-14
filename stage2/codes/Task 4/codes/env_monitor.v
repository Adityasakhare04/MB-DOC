module env_monitor(
    input  wire clk50,         // 50 MHz system clock
    input  wire reset,         // system reset
    input  wire ir_sensor,     // IR sensor trigger
    input  wire adc_dout,      // ADC data out (soil moisture)
    inout  wire dht_sensor,    // DHT sensor data line
    output wire adc_sck,       // ADC clock
    output wire adc_cs_n,      // ADC chip select
    output wire adc_din,       // ADC data in
    output reg [6:0] moisture_percent,  // soil moisture %
    output reg [7:0] T_integral,
    output reg [7:0] T_decimal,
    output reg [7:0] RH_integral,
    output reg [7:0] RH_decimal,
    output reg data_valid
);

    // Trigger flag for measurement
    reg measure_flag;

    // IR-triggered measurement logic
    always @(posedge clk50 or negedge reset) begin
        if (!reset)
            measure_flag <= 0;
        else if (ir_sensor)
            measure_flag <= 1;  // start measurement when IR triggers
        else if (data_valid) 
            measure_flag <= 0;  // reset after measurement done
    end

    // ===== Soil moisture ADC module =====
    wire [6:0] adc_moisture;
    soil_m soil_inst (
        .clk50(clk50),
        .dout(adc_dout),
        .adc_sck(adc_sck),
        .adc_cs_n(adc_cs_n),
        .din(adc_din),
        .moisture_percent(adc_moisture)
    );

    // ===== DHT sensor module =====
    wire dht_data_valid;
    wire [7:0] T_int, T_dec, RH_int, RH_dec;
    t2a_dht dht_inst (
        .clk_50M(clk50),
        .reset(reset),
        .sensor(dht_sensor),
        .T_integral(T_int),
        .T_decimal(T_dec),
        .RH_integral(RH_int),
        .RH_decimal(RH_dec),
        .Checksum(),
        .data_valid(dht_data_valid)
    );

    // ===== Measurement capture logic =====
    always @(posedge clk50 or negedge reset) begin
        if (!reset) begin
            moisture_percent <= 0;
            T_integral <= 0;
            T_decimal <= 0;
            RH_integral <= 0;
            RH_decimal <= 0;
            data_valid <= 0;
        end else if (measure_flag) begin
            // Capture moisture from ADC
            moisture_percent <= adc_moisture;

            // Capture DHT readings
            if (dht_data_valid) begin
                T_integral <= T_int;
                T_decimal <= T_dec;
                RH_integral <= RH_int;
                RH_decimal <= RH_dec;
                data_valid <= 1; // measurement complete
            end
        end else begin
            data_valid <= 0;
        end
    end

endmodule
