module quadrature_decoder (
    input  wire clk,
    input  wire rst_n,
    input  wire enc_a,
    input  wire enc_b,
    output reg signed [31:0] position
);

    reg enc_a_d;
    reg enc_b_d;

    // Synchronize inputs
    always @(posedge clk) begin
        enc_a_d <= enc_a;
        enc_b_d <= enc_b;
    end

    // Quadrature decoding
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            position <= 32'sd0;
        end else begin
            case ({enc_a_d, enc_b_d, enc_a, enc_b})

                // Forward
                4'b0011,
                4'b0110,
                4'b1100,
                4'b1001: position <= position + 1;

                // Backward
                4'b0001,
                4'b0010,
                4'b0100,
                4'b1000: position <= position - 1;

                default: position <= position;

            endcase
        end
    end

endmodule
