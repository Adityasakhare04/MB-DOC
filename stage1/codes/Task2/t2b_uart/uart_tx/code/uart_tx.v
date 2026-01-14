// MazeSolver Bot: Task 2B - UART Transmitter
/*
Instructions
-------------------
Students are not allowed to make any changes in the Module declaration.

This file is used to generate UART Tx data packet to transmit the messages based on the input data.

Recommended Quartus Version : 20.1
The submitted project file must be 20.1 compatible as the evaluation will be done on Quartus Prime Lite 20.1.

Warning: The error due to compatibility will not be entertained.
-------------------
*/

/*
Module UART Transmitter

Input:  clk_3125 - 3125 KHz clock
        parity_type - even(0)/odd(1) parity type
        tx_start - signal to start the communication.
        data    - 8-bit data line to transmit

Output: tx      - UART Transmission Line
        tx_done - message transmitted flag


        Baudrate : 115200 bps
*/

// module declaration
module uart_tx(
    input clk_3125,
    input parity_type,tx_start,
    input [7:0] data,
    output reg tx, tx_done
);

initial begin
    tx = 1'b1;
    tx_done = 1'b0;
end
//////////////////DO NOT MAKE ANY CHANGES ABOVE THIS LINE//////////////////
 
localparam IDLE = 3'b000,START_BIT = 3'b001,DATA_BITS = 3'b010,PARITY_BIT = 3'b011,STOP_BIT = 3'b100;

reg [2:0] state = IDLE;
reg [2:0] bit_index = 0;
reg [4:0] clk_count = 0;

always @(posedge clk_3125) begin
    case (state)
        IDLE: begin
            tx_done <= 0;
				tx <= 1;
		  if (tx_start) begin
					 tx <= 0;
					 bit_index <= 0;
					 clk_count <= 0;
                state <= START_BIT;
            end
        end
        START_BIT: begin
            tx <= 0; 
				clk_count <= clk_count + 1;
            if (clk_count == 25) begin
                clk_count <= 0;
                state <= DATA_BITS;
            end
        end
        DATA_BITS: begin
            tx <= data[7 - bit_index];
				clk_count <= clk_count + 1;
            if (clk_count == 26) begin
                clk_count <= 0;
                bit_index <= bit_index + 1;
                state <= (bit_index == 7) ? PARITY_BIT : DATA_BITS;
            end
        end
        PARITY_BIT: begin
            tx <= (^data);
				clk_count <= clk_count + 1;
            if (clk_count == 26)begin
                clk_count <= 0;
                state <= STOP_BIT;
            end
        end
        STOP_BIT: begin
					tx <= 1;
					clk_count <= clk_count + 1;
            if (clk_count == 26)begin
                tx_done <= 1;
					 clk_count <= 0;
                state <= IDLE;
            end
        end
        default: state <= IDLE;
    endcase
end

//////////////////DO NOT MAKE ANY CHANGES BELOW THIS LINE//////////////////

endmodule

