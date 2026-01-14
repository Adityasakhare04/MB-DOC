// alu_decoder.v - Optimized ALU decoder for FPGA

module alu_decoder (
    input            opb5,
    input [2:0]      funct3,
    input            funct7b5,
    input [1:0]      ALUOp,
    output reg [3:0] ALUControl
);

always @(*) begin
    casez ({ALUOp, funct3, funct7b5, opb5})
        // -------------------
        // ALUOp = 00/01 (add/sub)
        // -------------------
        7'b00?????: ALUControl = 4'b0000;   // ADD (e.g. LW, SW)
        7'b01?????: ALUControl = 4'b0001;   // SUB (e.g. BEQ)

        // -------------------
        // R-type / I-type
        // -------------------
        7'b10_000_1_1: ALUControl = 4'b0001; // SUB (R-type with funct7=1,opb5=1)
        7'b10_000_?? : ALUControl = 4'b0000; // ADD/ADDI
        7'b10_001_?? : ALUControl = 4'b0100; // SLL
        7'b10_010_?? : ALUControl = 4'b0101; // SLT
        7'b10_011_?? : ALUControl = 4'b0110; // SLTU
        7'b10_100_?? : ALUControl = 4'b0111; // XOR
        7'b10_110_?? : ALUControl = 4'b0011; // OR
        7'b10_111_?? : ALUControl = 4'b0010; // AND

        // shift right variations
        7'b10_101_1_1: ALUControl = 4'b1000; // SRA
        7'b10_101_1_0: ALUControl = 4'b1001; // SRAI
        7'b10_101_0_?: ALUControl = 4'b1010; // SRL/SRLI

        default:       ALUControl = 4'b0000; // safe default (ADD)
    endcase
end

endmodule
