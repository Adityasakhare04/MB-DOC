module find_cpr(
    input  wire clk50,

    // encoder inputs
    input  wire ENC_A,
    input  wire ENC_B,

    // control button
    input  wire btn,           // press to START, press to STOP

    output reg [31:0] cpr_value = 0,
    output reg done = 0
);

//////////////////////
// Sync Encoder Inputs
//////////////////////
reg A1,A2,B1,B2;

always @(posedge clk50) begin
    A1 <= ENC_A;  A2 <= A1;
    B1 <= ENC_B;  B2 <= B1;
end

wire A = A2;
wire B = B2;

//////////////////////
// Button Debounce + Edge
//////////////////////
reg btn1,btn2;
always @(posedge clk50) begin
    btn1 <= btn;
    btn2 <= btn1;
end

wire btn_rise = (btn1 & ~btn2);

//////////////////////
// Encoder + Control
//////////////////////
reg [1:0] prev = 0;
wire [1:0] curr = {A,B};

reg measuring = 0;
reg [31:0] pulse_count = 0;

always @(posedge clk50) begin
    
    // ---------- Button Press ----------
    if(btn_rise) begin
        if(!measuring) begin
            measuring   <= 1;
            done        <= 0;
            pulse_count <= 0;
            prev        <= curr;
        end
        else begin
            measuring   <= 0;
            done        <= 1;
            cpr_value   <= pulse_count;
        end
    end
    
    // ---------- Counting Encoder ----------
    if(measuring) begin
        if(curr != prev) begin
            pulse_count <= pulse_count + 1;
            prev <= curr;
        end
    end

end

endmodule
