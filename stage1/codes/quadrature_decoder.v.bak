module quadrature_decoder (
    input  wire clk,
    input  wire rst_n,

    input  wire enc_a,
    input  wire enc_b,

    output reg signed [31:0] position
);

    reg a_d, b_d;

    always @(posedge clk) begin
        a_d <= enc_a;
        b_d <= enc_b;
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            position <= 0;
        end else begin
            case ({a_d, b_d, enc_a, enc_b})
                4'b0011,
                4'b0110,
                4'b1100,
                4'b1001: position <= position + 1;

                4'b0001,
                4'b0010,
                4'b0100,
                4'b1000: position <= position - 1;
            endcase
        end
    end

endmodule
