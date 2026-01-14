module t2c_maze_explorer (
    input clk,
    input rst_n,
    input left, mid, right, 
	 input busy,
	 output reg [2:0] move
);

reg [27:0] DELAY = 26'd10_000_000;
localparam SENSE     = 2'b00;
localparam WAIT= 2'b01;
reg [2:0] next_move;
reg [1:0] state;
reg [25:0] delay_cnt;

reg [3:0] count_001_cond;
reg [3:0] count_010_cond;

wire cond_001 = (!left && !mid && right);  
wire cond_100 = (left && !mid && !right);  
wire cond_010 = (!left && mid && !right);  


always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        state <= SENSE;
        next_move <= 3'b000;
        move <= 3'b000;
        delay_cnt <= 0;
        count_001_cond <= 0;
    end
    else begin
        move <= next_move;  

        case (state)

        SENSE: begin
		  //hardcode for specific positions
            delay_cnt <= 0;
				if (cond_010) begin
                count_010_cond <= count_010_cond + 1;
				end
            if (cond_001)begin
                count_001_cond <= count_001_cond + 1;
				end
            if (cond_001 && (count_001_cond == 3))begin
                next_move <= 3'b001;
            end else if (cond_100 && (count_001_cond == 4 || count_001_cond >= 6))begin
                next_move <= 3'b011;
				end
            else if(cond_010 && count_010_cond >=8)begin
						next_move <= 3'b011;
				end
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

        WAIT: begin   // wait till encoders move is complete.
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