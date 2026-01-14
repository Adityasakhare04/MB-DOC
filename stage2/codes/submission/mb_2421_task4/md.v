module md(
    input  wire        clk,
    input  wire [2:0]  move,
    output reg  in_1,
    output reg  in_2,
    output reg  in_3,
    output reg  in_4 
);

    always @(*) begin
        case (move)
            3'b001, 3'b101: begin // FORWARD
                in_1 = 1; in_2 = 0;
                in_3 = 1; in_4 = 0;
            end

            3'b010: begin // LEFT
                in_1 = 0; in_2 = 0;
                in_3 = 1; in_4 = 0;
            end

            3'b011: begin // RIGHT
                in_1 = 1; in_2 = 0;
                in_3 = 0; in_4 = 0;
            end

            3'b100: begin // U-TURN
                in_1 = 0; in_2 = 1;
                in_3 = 1; in_4 = 0;
            end

            default: begin // STOP
                in_1 = 0; in_2 = 0;
                in_3 = 0; in_4 = 0;
            end
        endcase
    end

endmodule