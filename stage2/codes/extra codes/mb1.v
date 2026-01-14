// Task 2C - MazeSolver Bot

module t2c_maze_explorer (
    input clk,
    input rst_n,
    input left, mid, right, // 0 - no wall, 1 - wall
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

// FSM states
localparam SENSE     = 3'b000;
localparam MOVE_TURN = 3'b001;
localparam TURN_FWD  = 3'b010;
localparam NULL      = 3'b011;
localparam MOV_FWD = 3'b100;
reg [2:0] state;
reg [2:0] next_move;

// delays
parameter DELAY = 26'd25_000_000;
parameter TURN_DELAY = 26'd28_000_000;   // ~0.5 sec (adjust)
parameter FWD_DELAY  = 26'd25_000_000;   // ~1 sec (adjust)
parameter MOV_DELAY = 26'd38_000_000;

reg [25:0] delay_cnt;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        state      <= SENSE;
        move       <= 3'b000;
        next_move  <= 3'b000;
        delay_cnt  <= 26'd0;
    end
    else begin
        case(state)

        // ---------------- SENSE PHASE ----------------
SENSE: begin
    delay_cnt <= 0;

    case ({left, mid, right})
        3'b000: begin
            next_move  <= 3'b000;   // STOP
            state <= MOVE_TURN;
        end

        3'b001,
        3'b010,
        3'b011: begin
            next_move  <= 3'b010;   // LEFT
            state <= MOVE_TURN;
        end

        3'b100,
        3'b101: begin 
            state <= MOV_FWD;
        end

        3'b110: begin
            next_move  <= 3'b011;   // RIGHT
            state <= MOVE_TURN;
        end

        3'b111: begin
            next_move  <= 3'b100;   // U-TURN
            state <= MOVE_TURN;
        end

        default: begin
            next_move  <= 3'b000;
            state <= MOVE_TURN;
        end
    endcase
end
        // ---------------- TURN PHASE ----------------
        MOVE_TURN: begin
            move <= next_move;   // LEFT / RIGHT / UTURN

            if(delay_cnt >= TURN_DELAY) begin
                delay_cnt <= 0;
                state <= TURN_FWD;     // after turn → forward
            end
            else
                delay_cnt <= delay_cnt + 1;
        end

        // ---------------- FORWARD PHASE ----------------
        TURN_FWD: begin
            if(next_move != 3'b000)
                move <= 3'b001;   // always forward after turn

            if(delay_cnt >= FWD_DELAY) begin
                delay_cnt <= 0;
                state <= NULL;   // go back to sensing
            end
            else
                delay_cnt <= delay_cnt + 1;
        end
		  MOV_FWD :begin
				move <= 3'b001;   // always forward after turn
            if(delay_cnt >= MOV_DELAY) begin
                delay_cnt <= 0;
                state <= NULL;   // go back to sensing
            end
            else
                delay_cnt <= delay_cnt + 1;
        end
       NULL: begin
		 if(delay_cnt == DELAY) begin 
		 delay_cnt <=0;
		 state <= SENSE;
		 end
		 else begin
		 delay_cnt <= delay_cnt + 1;
		 move <= 3'b000;
		 state <= NULL;
		 end
		 end
        endcase
    end
end

//////////////////DO NOT MAKE ANY CHANGES BELOW THIS LINE //////////////////

endmodule
