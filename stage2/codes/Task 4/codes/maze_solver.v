// Task 2C - MazeSolver Bot

module maze_solver (
    input clk,
    input rst_n,
    input left, mid, right, 
    output reg [2:0] move_1
);

/*

| cmd | move_1  | meaning   |
|-----|-------|-----------|
| 000 | 0     | STOP      |
| 001 | 1     | FORWARD   |
| 010 | 2     | LEFT      |
| 011 | 3     | RIGHT     | 
| 100 | 4     | U_TURN    |

START POS   : 4,8
EXIT POS    : 4,0
DEADENDS    : 9

*/
//////////////////DO NOT MAKE ANY CHANGES ABOVE THIS LINE //////////////////

localparam  STOP    = 3'd0,
            FORWARD = 3'd1,
            LEFT    = 3'd2,
            RIGHT   = 3'd3,
            U_TURN  = 3'd4;

localparam IDLE               = 3'd0,
           SENSE              = 3'd1,     
           UPDATE_COORDINATES = 3'd2;

reg [1:0] state;
reg [1:0] dir;
reg [1:0] visited [0:8][0:8];
reg [3:0] curr_x, curr_y;
reg [3:0] next_left_x, next_left_y;
reg [3:0] next_mid_x, next_mid_y;
reg [3:0] next_right_x, next_right_y;
reg goal_reached;
reg all_visited;
reg unvisited[0:8][0:8];
reg[3:0] i, j;
wire junction = ((!left + !mid + !right) > 1);

initial begin
    curr_x <= 4;
    curr_y <= 8;
    dir <= 2'b00;
    goal_reached <= 0;
    all_visited <= 0;
    for (i = 0; i < 9; i = i + 1) begin
            for (j = 0; j < 9; j = j + 1)
                visited[i][j] = 0;
    end
end

task lfr_move; // lfr priority
if (!left && visited[next_left_x][next_left_y] == 0 && (next_left_x>=0 && next_left_y>=0 && next_left_x<9 && next_left_y<9)) begin
    move_1 <= LEFT;
    dir <= dir - 1;
end
else if (!mid && visited[next_mid_x][next_mid_y] == 0 && (next_mid_x>=0 && next_mid_y>=0 && next_mid_x<9 && next_mid_y<9)) begin
    move_1 <= FORWARD;
end
else if (!right && visited[next_right_x][next_right_y] == 0 && (next_right_x>=0 && next_right_y>=0 && next_right_x<9 && next_right_y<9)) begin
    move_1 <= RIGHT;
    dir <= dir + 1;
end
else if (!left && visited[next_left_x][next_left_y] == 1 && (next_left_x>=0 && next_left_y>=0 && next_left_x<9 && next_left_y<9)) begin
    move_1 <= LEFT;
    dir <= dir - 1;
end
else if (!mid && visited[next_mid_x][next_mid_y] == 1 && (next_mid_x>=0 && next_mid_y>=0 && next_mid_x<9 && next_mid_y<9)) begin
    move_1 <= FORWARD;
end
else if (!right && visited[next_right_x][next_right_y] == 1 && (next_right_x>=0 && next_right_y>=0 && next_right_x<9 && next_right_y<9)) begin
    move_1 <= RIGHT;
    dir <= dir + 1;
end
else begin
    move_1 <= U_TURN;
    dir  <= dir + 2'd2;
    visited[curr_x][curr_y] <= 2;
end
endtask

task rfl_move; //rfl priority
if (!right && visited[next_right_x][next_right_y] == 0 && (next_right_x>=0 && next_right_y>=0 && next_right_x<9 && next_right_y<9)) begin
    move_1 <= RIGHT;
    dir <= dir + 1;
end
else if (!mid && visited[next_mid_x][next_mid_y] == 0 && (next_mid_x>=0 && next_mid_y>=0 && next_mid_x<9 && next_mid_y<9)) begin
    move_1 <= FORWARD;
end
else if (!left && visited[next_left_x][next_left_y] == 0 && (next_left_x>=0 && next_left_y>=0 && next_left_x<9 && next_left_y<9)) begin
    move_1 <= LEFT;
    dir <= dir - 1;
end
else if (!right && visited[next_right_x][next_right_y] == 1 && (next_right_x>=0 && next_right_y>=0 && next_right_x<9 && next_right_y<9)) begin
    move_1 <= RIGHT;
    dir <= dir + 1;
end
else if (!mid && visited[next_mid_x][next_mid_y] == 1 && (next_mid_x>=0 && next_mid_y>=0 && next_mid_x<9 && next_mid_y<9)) begin
    move_1 <= FORWARD;
end
else if (!left && visited[next_left_x][next_left_y] == 1 && (next_left_x>=0 && next_left_y>=0 && next_left_x<9 && next_left_y<9)) begin
    move_1 <= LEFT;
    dir <= dir - 1;
end
else begin
    move_1 <= U_TURN;
    dir  <= dir + 2'd2;
    visited[curr_x][curr_y] <= 2;
end
endtask

task flr_move; // priority flr
if (!mid && visited[next_mid_x][next_mid_y] == 0 && (next_mid_x>=0 && next_mid_y>=0 && next_mid_x<9 && next_mid_y<9)) begin
    move_1 <= FORWARD;
end
else if (!left && visited[next_left_x][next_left_y] == 0 && (next_left_x>=0 && next_left_y>=0 && next_left_x<9 && next_left_y<9)) begin
    move_1 <= LEFT;
    dir <= dir - 1;
end
else if (!right && visited[next_right_x][next_right_y] == 0 && (next_right_x>=0 && next_right_y>=0 && next_right_x<9 && next_right_y<9)) begin
    move_1 <= RIGHT;
    dir <= dir + 1;
end
else if (!mid && visited[next_mid_x][next_mid_y] == 1 && (next_mid_x>=0 && next_mid_y>=0 && next_mid_x<9 && next_mid_y<9)) begin
    move_1 <= FORWARD;
end
else if (!left && visited[next_left_x][next_left_y] == 1 && (next_left_x>=0 && next_left_y>=0 && next_left_x<9 && next_left_y<9)) begin
    move_1 <= LEFT;
    dir <= dir - 1;
end
else if (!right && visited[next_right_x][next_right_y] == 1 && (next_right_x>=0 && next_right_y>=0 && next_right_x<9 && next_right_y<9)) begin
    move_1 <= RIGHT;
    dir <= dir + 1;
end
else begin
    move_1 <= U_TURN;
    dir  <= dir + 2'd2;
    visited[curr_x][curr_y] <= 2;
end
endtask

always @(*) begin
    case (dir)
        2'b00: begin // North
            next_left_x  = curr_x - 1;
            next_left_y  = curr_y;
            next_mid_x   = curr_x;
            next_mid_y   = curr_y - 1 ;
            next_right_x = curr_x + 1;
            next_right_y = curr_y;
        end
        2'b01: begin // East
            next_left_x  = curr_x;
            next_left_y  = curr_y - 1;
            next_mid_x   = curr_x + 1;
            next_mid_y   = curr_y;
            next_right_x = curr_x;
            next_right_y = curr_y + 1;
        end
        2'b10: begin // South
            next_left_x  = curr_x + 1;
            next_left_y  = curr_y;
            next_mid_x   = curr_x;
            next_mid_y   = curr_y + 1;
            next_right_x = curr_x - 1;
            next_right_y = curr_y;
        end
        2'b11: begin // West
            next_left_x  = curr_x;
            next_left_y  = curr_y + 1;
            next_mid_x   = curr_x - 1;
            next_mid_y   = curr_y;
            next_right_x = curr_x;
            next_right_y = curr_y - 1;
        end
    endcase
end

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        for (i = 0; i < 9; i = i + 1)begin
            for (j = 0; j < 9; j = j + 1)
                visited[i][j] = 0;
        end
        move_1 <= STOP;
        state <= IDLE;
    end
    else begin
        case (state)
            IDLE: begin
                curr_x <= 4;
                curr_y <= 8;
                dir <= 2'b00;
                goal_reached <= 0;
                all_visited <= 0;
                if (!left || !mid || !right)
                    state <= SENSE;
            end

            SENSE: begin
                if (goal_reached) begin                          // checking unvisited cell of entire maze
                    all_visited = 1;
                    for (i = 0; i < 9; i = i + 1) begin
                        for (j = 0; j < 9; j = j + 1) begin
                            if (visited[i][j] == 0) begin
                                unvisited[i][j] <= 1;            //stores unvisited coordinates
                                all_visited = 0;
                            end
                        end
                    end
                end
                if (curr_x == 4 && curr_y == 0) begin            //approached goal first time
                    visited[curr_x][curr_y] <= 1;
                    goal_reached <= 1;

                    if (!all_visited) begin                      //Goal reached, but maze not fully explored
                        lfr_move();
                        state <= UPDATE_COORDINATES;
                    end
                    else begin                                   //Goal reached and maze fully explored
                        lfr_move();
                    end
                end
                else if (curr_x == 2 && curr_y == 6 && visited[2][6]==0)begin
                    visited[2][6] <= 1;
                    flr_move();
                    state <= UPDATE_COORDINATES;
                end
                else if (curr_x == 2 && curr_y == 6 && visited[2][6]==1)begin
                    visited[2][6] <= 1;
                    rfl_move();
                    state <= UPDATE_COORDINATES;
                end
                else if (curr_x == 4 && curr_y == 6 && visited[4][6]==0)begin
                    visited[4][6] <= 1;
                    flr_move();
                    state <= UPDATE_COORDINATES;
                end
                else if (curr_x == 4 && curr_y == 6 && visited[4][6]==1)begin
                    visited[4][6] <= 1;
                    rfl_move();
                    state <= UPDATE_COORDINATES;
                end
                else begin
                    if (junction) 
                        visited[curr_x][curr_y] <= 1;
                    else if (unvisited[curr_x][curr_y] == 1) begin  // marks only unvisited after goal reached
                        if (visited[curr_x][curr_y] == 0)
                            visited[curr_x][curr_y] <=1;
                        else
                            visited[curr_x][curr_y] <=2; 
                    end
                    else if (!goal_reached)begin
                        if(visited[curr_x][curr_y] < 2)
                            visited[curr_x][curr_y] <= visited[curr_x][curr_y] + 1;
                        else
                            visited[curr_x][curr_y] <= 2;
                    end
                    
                    lfr_move();
                    state <= UPDATE_COORDINATES;
                end
            end

            UPDATE_COORDINATES: begin
                case (dir)
                    2'b00: if (curr_y >=0) curr_y <= curr_y - 1;
                    2'b01: if (curr_x < 9) curr_x <= curr_x + 1;
                    2'b10: if (curr_y < 9) curr_y <= curr_y + 1;
                    2'b11: if (curr_x >=0) curr_x <= curr_x - 1;
                endcase
                state <= SENSE;
            end

            default: move_1 <= STOP;
        endcase
    end
end
//////////////////DO NOT MAKE ANY CHANGES BELOW THIS LINE //////////////////

endmodule