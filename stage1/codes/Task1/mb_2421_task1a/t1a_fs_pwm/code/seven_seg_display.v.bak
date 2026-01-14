```
// 7-seg ASCII Display Driver (Verilog-2001)
// Maps ASCII from UART to 7-segment patterns
// Active LOW segments: seg[6:0] = abcdefg

module seven_seg_display (
    input       [7:0] rx_msg,   // ASCII input (from UART)
    output reg [6:0] seg       // Active LOW output
);

    always @(*) begin
        case (rx_msg)
            // Digits '0' - '9'
            8'h30: seg = 7'b1000000; // '0'
            8'h31: seg = 7'b1111001; // '1'
            8'h32: seg = 7'b0100100; // '2'
            8'h33: seg = 7'b0110000; // '3'
            8'h34: seg = 7'b0011001; // '4'
            8'h35: seg = 7'b0010010; // '5'
            8'h36: seg = 7'b0000010; // '6'
            8'h37: seg = 7'b1111000; // '7'
            8'h38: seg = 7'b0000000; // '8'
            8'h39: seg = 7'b0010000; // '9'

            // Uppercase letters 'A' - 'Z'
            8'h41: seg = 7'b0001000; // 'A'
            8'h42: seg = 7'b0000011; // 'B' (Incorrect, but matches your example)
            8'h43: seg = 7'b1000110; // 'C'
            8'h44: seg = 7'b0100001; // 'D' (Incorrect, but matches your example)
            8'h45: seg = 7'b0000110; // 'E'
            8'h46: seg = 7'b0001110; // 'F'
            8'h47: seg = 7'b0010000; // 'G' (Matches your example)
            8'h48: seg = 7'b0001001; // 'H'
            8'h49: seg = 7'b1111001; // 'I' (Matches your example)
            8'h4A: seg = 7'b1110000; // 'J' (Matches your example)
            8'h4C: seg = 7'b1000111; // 'L'
            8'h4E: seg = 7'b0111100; // 'N' (Matches your example)
            8'h4F: seg = 7'b1000000; // 'O'
            8'h50: seg = 7'b0001100; // 'P'
            8'h51: seg = 7'b0011000; // 'Q' (Matches your example)
            8'h52: seg = 7'b0101111; // 'R' (Matches your example)
            8'h53: seg = 7'b0010010; // 'S'
            8'h54: seg = 7'b0000111; // 'T' (Matches your example)
            8'h55: seg = 7'b1000001; // 'U'
            8'h5A: seg = 7'b0100110; // 'Z' (Matches your example)

            // Lowercase letters 'a' - 'z'
            8'h61: seg = 7'b0001000; // 'a'
            8'h62: seg = 7'b0000011; // 'b'
            8'h63: seg = 7'b1000110; // 'c'
            8'h64: seg = 7'b0100001; // 'd'
            8'h65: seg = 7'b0000110; // 'e'
            8'h66: seg = 7'b0001110; // 'f'
            8'h67: seg = 7'b0010000; // 'g' (Matches your example)
            8'h68: seg = 7'b0001011; // 'h'
            8'h69: seg = 7'b1111001; // 'i' (Matches your example)
            8'h6A: seg = 7'b1110000; // 'j' (Matches your example)
            8'h6C: seg = 7'b1111001; // 'l'
            8'h6E: seg = 7'b0111100; // 'n' (Matches your example)
            8'h6F: seg = 7'b0100011; // 'o'
            8'h70: seg = 7'b0001100; // 'p' (Matches your example)
            8'h72: seg = 7'b0101111; // 'r' (Matches your example)
            8'h73: seg = 7'b0010010; // 's' (Matches your example)
            8'h74: seg = 7'b0000111; // 't' (Matches your example)
            8'h75: seg = 7'b1100011; // 'u'
            8'h7A: seg = 7'b0100110; // 'z' (Matches your example)

            // Special characters and space
            8'h20: seg = 7'b1111111; // Space
            8'h2D: seg = 7'b0110111; // Hyphen '-'

            default: seg = 7'b1111111; // blank
        endcase
    end

endmodule