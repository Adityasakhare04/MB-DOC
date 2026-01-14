// Task 2C - MazeSolver Bot

module t2c_maze_explorer (
    input clk,
    input rst_n,
    input left, mid, right, // 0 - no wall, 1 - wall
	 input busy,
	 output reg [2:0] move
);

/*
| cmd | move  | meaning   |
|-----|-------|-----------|
| 000 | 0     | STOP      |
| 001 | 1     | FORWARD   |
| 010 | 2     | LEFT      |
| 011 | 3     | RIGHT     | 
| 100 | 4     | U_TURN    |
*/

//////////////////DO NOT MAKE ANY CHANGES ABOVE THIS LINE //////////////////
parameter DELAY = 26'd50_000_000;
localparam SENSE     = 2'b00;
localparam WAIT= 2'b01;
reg [2:0] next_move;
reg [1:0] state;
reg [25:0] delay_cnt;

reg [3:0] count_001_cond;
wire cond_001 = (!left && !mid && right);  
wire cond_100 = (left && !mid && !right);  

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        state <= SENSE;
        next_move <= 3'b000;
        move <= 3'b000;
        delay_cnt <= 0;
        count_001_cond <= 0;
    end
    else begin
        move <= next_move;   // move holds value automatically

        case (state)

        SENSE: begin
            delay_cnt <= 0;

            if (cond_001)
                count_001_cond <= count_001_cond + 1;

            if (cond_001 && (count_001_cond == 3 || count_001_cond == 5))
                next_move <= 3'b001;      // FORWARD
            else if (cond_100 && (count_001_cond == 3 || count_001_cond == 5))
                next_move <= 3'b011;      // RIGHT
            else begin
                case ({left, mid, right})
                    3'b000: next_move <= 3'b000;
                    3'b001,
                    3'b010,
                    3'b011: next_move <= 3'b010;
                    3'b100,
                    3'b101: next_move <= 3'b001;
                    3'b110: next_move <= 3'b011;
                    3'b111: next_move <= 3'b100;
                endcase
            end

            state <= WAIT;
        end

        WAIT: begin
            // DO NOT touch next_move here
				if (!busy)begin
					if (delay_cnt >= DELAY) begin
						 delay_cnt <= 0;
						 state <= SENSE;
					end else begin
						 delay_cnt <= delay_cnt + 1;
						 next_move <= 3'b000;
					end
				end else begin
					state <= WAIT;
				end
        end

        endcase
    end
end

//////////////////DO NOT MAKE ANY CHANGES BELOW THIS LINE //////////////////

endmodule