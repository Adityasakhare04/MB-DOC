module encoders(input en_a,
                input en_b,
                input clk_50MHz,
                output reg [4:0] pos_count );

reg previous_a;
reg previous_b;
reg current_a;
reg current_b;
reg sync_ena;
reg final_synca;    
reg sync_enb;
reg final_syncb;


initial begin
    pos_count  = 0;
    previous_a = 0;
    previous_b = 0;
    current_a  = 0;
    current_b  = 0;
end

always@(posedge clk_50MHz) begin // for the synchronization of enable signals
      sync_ena <= en_a;
      final_synca <= sync_ena;
      sync_enb <= en_b;
      final_syncb <= sync_enb;
end

always@(posedge clk_50MHz) begin

        current_a  <= final_synca;
        current_b  <= final_syncb;
        
        if ({previous_a, previous_b} == 2'b00) begin
            if ({current_a, current_b} == 2'b01)
                pos_count <= pos_count + 1;
            else if ({current_a, current_b} == 2'b10)
                pos_count <= pos_count - 1;
        end
        else if ({previous_a, previous_b} == 2'b01) begin
            if ({current_a, current_b} == 2'b11)
                pos_count <= pos_count + 1;
            else if ({current_a, current_b} == 2'b00)
                pos_count <= pos_count - 1;
        end
        else if ({previous_a, previous_b} == 2'b11) begin
            if ({current_a, current_b} == 2'b10)
                pos_count <= pos_count + 1;
            else if ({current_a, current_b} == 2'b01)
                pos_count <= pos_count - 1;
        end
        else if ({previous_a, previous_b} == 2'b10) begin
            if ({current_a, current_b} == 2'b00)
                pos_count <= pos_count + 1;
            else if ({current_a, current_b} == 2'b11)
                pos_count <= pos_count - 1;
        end
        default : begin
            pos_count <= pos_count;
        end

        previous_a <= current_a;
        previous_b <= current_b;
end
endmodule