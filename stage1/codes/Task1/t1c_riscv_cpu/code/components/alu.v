module alu #(parameter WIDTH = 32) (
    input  [WIDTH-1:0] a, b,       
    input  [3:0] alu_ctrl,         
    output reg [WIDTH-1:0] alu_out,
    output zero                   
);

always @(*) begin
    case (alu_ctrl)
        4'b000: alu_out = a + b;                 // ADD
        4'b001: alu_out = a - b;                 // SUB
        4'b010: alu_out = a & b;                 // AND
        4'b011: alu_out = a | b;                 // OR
        4'b111: alu_out = a ^ b;                 // XOR
        4'b100: alu_out = a << b[4:0];           // SLL
        4'b101: alu_out = ($signed(a) < $signed(b)) ? 1 : 0;  // SLT
        4'b110: alu_out = (a < b) ? 1 : 0;       // SLTU
        4'b1000, 4'b1001: alu_out = $signed(a) >>> b[4:0];    // SRA/SRAI
        4'b1010: alu_out = a >> b[4:0];          // SRL
        default: alu_out = 0;
    endcase
end

assign zero = (alu_out == 0);

endmodule
