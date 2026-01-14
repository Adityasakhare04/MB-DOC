module encoders (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        enc_a,
    input  wire        enc_b,
    input  wire [2:0]  move_ip,
    output reg  [2:0]  move_op,
    output reg  [11:0] enca_cnt,
    output reg  [11:0] encb_cnt,
	 output reg busy
);

    // =========================================
    // Encoder Synchronization
    // =========================================
    reg enc_a_d, enc_a_dd;
    reg enc_b_d, enc_b_dd;
	 
    wire enc_a_pulse = enc_a_dd & ~enc_a_d;
    wire enc_b_pulse = enc_b_dd & ~enc_b_d;	
	
    always @(posedge clk) begin
        enc_a_dd <= enc_a_d;
        enc_a_d  <= enc_a;
        enc_b_dd <= enc_b_d;
        enc_b_d  <= enc_b;
    end

    // =========================================
    // Parameters
    // =========================================
    parameter FORWARD_CNT = 11'd1220;
    parameter LEFT_CNT    = 11'd730;
	 parameter RIGHT_CNT   = 11'd730;
	 parameter U_CNT       = 11'd820;
	 parameter FWD_T_CNT   = 11'd730;
    // =========================================
    // Main Control Logic
    // =========================================



always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        move_op  <= 3'b000;
        enca_cnt <= 0;
        encb_cnt <= 0;
        busy     <= 1'b0;
    end else begin

        // ===============================
        // IDLE STATE – Accept new command
        // ===============================
        if (!busy) begin
            move_op <= 3'b000;
            enca_cnt <= 0;
            encb_cnt <= 0;

            if (move_ip != 3'b000) begin
                move_op <= move_ip;   // latch command ONCE
                busy    <= 1'b1;
            end
        end

        // ===============================
        // BUSY STATE – Execute motion
        // ===============================
        else begin
            case (move_op)

                // -------- FORWARD --------
                3'b001: begin
                    if (enc_a_pulse) enca_cnt <= enca_cnt + 1;
                    if (enc_b_pulse) encb_cnt <= encb_cnt + 1;

                    if (enca_cnt >= FORWARD_CNT &&
                        encb_cnt >= FORWARD_CNT) begin
                        busy    <= 1'b0;
                        move_op <= 3'b000;
                    end
                end

                // -------- LEFT --------
                3'b010: begin
                   if (enc_a_pulse) enca_cnt <= enca_cnt + 1;
						 if (enc_b_pulse) encb_cnt <= encb_cnt + 1;
							  // -------- TURN PHASE --------
							  if (enca_cnt >= LEFT_CNT || encb_cnt >= LEFT_CNT) begin
									move_op <= 3'b101;
							  end
                end

                // -------- RIGHT --------
                3'b011: begin
                   if (enc_a_pulse) enca_cnt <= enca_cnt + 1;
						 if (enc_b_pulse) encb_cnt <= encb_cnt + 1;

							  // -------- TURN PHASE --------
							  if (enca_cnt >= RIGHT_CNT || encb_cnt >= RIGHT_CNT) begin
									
									move_op <= 3'b101;  // switch to forward
							  end
						
                end

                // -------- U-TURN --------
                3'b100: begin
                   if (enc_a_pulse) enca_cnt <= enca_cnt + 1;
						 if (enc_b_pulse) encb_cnt <= encb_cnt + 1;

						
							  // -------- TURN PHASE --------
							  if (enca_cnt >= U_CNT && encb_cnt >= U_CNT) begin
									enca_cnt <= 0;
									encb_cnt <= 0;
									move_op <= 3'b101;  // switch to forward
							  end     
					 end

                // -------- TURN + FORWARD --------
                3'b101: begin
                    if (enc_a_pulse) enca_cnt <= enca_cnt + 1;
                    if (enc_b_pulse) encb_cnt <= encb_cnt + 1;

                    if (enca_cnt >= FWD_T_CNT &&
                        encb_cnt >= FWD_T_CNT) begin
                        busy    <= 1'b0;
                        move_op <= 3'b000;
                    end
                end

                default: begin
                    busy    <= 1'b0;
                    move_op <= 3'b000;
                end
            endcase
        end
    end
end

endmodule