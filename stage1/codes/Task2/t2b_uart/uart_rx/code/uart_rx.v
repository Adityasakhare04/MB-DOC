
module uart_rx(
    input clk_3125,
    input rx,
    output reg [7:0] rx_msg,
    output reg rx_parity,
    output reg rx_complete
    );

initial begin
    rx_msg = 8'b0;
    rx_parity = 1'b0;
    rx_complete = 1'b0;
end
//////////////////DO NOT MAKE ANY CHANGES ABOVE THIS LINE//////////////////


localparam cpb = 28, IDLE = 3'b000,START = 3'b001, READ_BIT = 3'b010,PARTIY_BIT = 3'b011,STOP = 3'b100;

reg [2:0] state;      
reg [5:0] cnt;      
reg [2:0] bit_index;
reg [7:0] r_rx_msg;
reg r_rx_parity = 0;

initial begin
    rx_msg = 0;
	rx_parity = 0;
    rx_complete = 0;
    state = IDLE;
    cnt = 64;
    bit_index = 0;
end

always@(posedge clk_3125)
begin
    case(state)
        IDLE:begin
                rx_complete <= 0; 
                if(rx == 0) begin
                    state <= START;
                end
                else begin
                    state <= IDLE;
                end
        end
        START:begin
                if(cnt == (cpb/2)-1)    begin 
                    if(rx == 0)     begin
                        state <= READ_BIT;
                        cnt <= 0;
                    end
                    else    begin
                        state <= IDLE;
                        cnt <= 0;
                    end
                end
                else    begin
                    cnt <= cnt + 1;
                    state <= START;
                end
        end
        READ_BIT:begin
                    if(cnt == cpb-1)   begin
                        cnt <= 0;
                        r_rx_msg <= {r_rx_msg[7:0],rx }; 

                        if(bit_index == 7)     begin
                            bit_index <= 0;
                            state <= PARTIY_BIT;
                        end
                        else    begin
                            bit_index <= bit_index + 1;
                            state <= READ_BIT;
                        end
                    end
                    else    begin
                        cnt <= cnt + 1;
                    end
        end
        PARTIY_BIT: begin
                    if(cnt == cpb-1) begin
                        cnt <= 0;
        
                    
                    r_rx_parity <= rx;

                    if((^r_rx_msg) == rx) begin
                        
                        state <= STOP;
                    end
                    else begin
                        r_rx_msg <= 8'h3F; 
                        state <= STOP;
                    end
                    end
                    else begin
                        cnt <= cnt + 1;
                    end
        end
        STOP:begin
            if(cnt == (cpb-1)+3)   begin
                cnt <= 1;
                
                rx_msg <= r_rx_msg;
                state <= IDLE;
                rx_complete <= 1;   
                rx_parity <= r_rx_parity; 
            end
            else cnt <= cnt + 1;
        end


    endcase

end

//////////////////DO NOT MAKE ANY CHANGES BELOW THIS LINE//////////////////

endmodule
