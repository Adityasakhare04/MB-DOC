module ir_sensor(
    input  clk_50MHz,
    input  ir_reciver,
    output reg s_out
);

    parameter OBJECT_REMOVED  = 1'b0,
              OBJECT_DETECTED = 1'b1;

    reg state;
    reg sync_ir;
    reg final_sync_ir;

    reg [15:0] counter;

    always @(posedge clk_50MHz) begin // 2_D_FF
        sync_ir       <= ir_reciver;
        final_sync_ir <= sync_ir;// for the sync the ir_reciver (ir_reciver is Async)
    end
	 
    always @(posedge clk_50MHz) begin
        case (state)
        OBJECT_REMOVED: begin
            s_out <= 0;

            if (final_sync_ir) begin
             if (counter == 16'd49999) begin
                    state   <= OBJECT_DETECTED;
                    counter <= 0;
             end else begin
                    counter <= counter + 1;
             end
            end else begin
                counter <= 0;
            end
        end

        OBJECT_DETECTED: begin
            s_out <= 1;

            if (!final_sync_ir) begin
                if (counter == 16'd49999) begin
                    state   <= OBJECT_REMOVED;
                    counter <= 0;
                end else begin
                    counter <= counter + 1;
                end
            end else begin
                counter <= 0;
            end
        end

        default: begin
            state   <= OBJECT_REMOVED;
            s_out   <= 0;
            counter <= 0;
        end

        endcase
    end

endmodule
