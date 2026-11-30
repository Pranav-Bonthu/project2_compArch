// alu_control uses the instruction's own bits: { funct7[5], funct3 }.
// For R-type, pass { instr[30], instr[14:12] } straight in.
// For I-type ALU ops, use { 1'b0, funct3 }, except srai which needs { instr[30], funct3 }.
// For loads, stores, jumps, auipc, lui, and address math, use ALU_ADD.
//
// The eq / lt / ltu outputs are for branches:
//   beq  -> eq
//   bne  -> !eq
//   blt  -> lt
//   bge  -> !lt
//   bltu -> ltu
//   bgeu -> !ltu

// Ports: two 32-bit inputs, a 4-bit operation select, the 32-bit result, and three branch flags.
module alu (
    input  logic [31:0] src_a,          // rs1
    input  logic [31:0] src_b,          // rs2 or imm
    input  logic [3:0]  alu_control,    // Operation select 
    output logic [31:0] alu_result,     // Result from ALU
    output logic        eq,
    output logic        lt,
    output logic        ltu
);

    // op codes
    localparam logic [3:0] ALU_ADD  = 4'b0000;
    localparam logic [3:0] ALU_SUB  = 4'b1000;
    localparam logic [3:0] ALU_SLL  = 4'b0001;
    localparam logic [3:0] ALU_SLT  = 4'b0010;
    localparam logic [3:0] ALU_SLTU = 4'b0011;
    localparam logic [3:0] ALU_XOR  = 4'b0100;
    localparam logic [3:0] ALU_SRL  = 4'b0101;
    localparam logic [3:0] ALU_SRA  = 4'b1101;
    localparam logic [3:0] ALU_OR   = 4'b0110;
    localparam logic [3:0] ALU_AND  = 4'b0111;

    // shift amount, only bottom 5 bits
    logic [4:0] shamt;

    assign shamt = src_b[4:0];

    // branch flags
    assign eq = (src_a == src_b);
    assign lt = ($signed(src_a) < $signed(src_b));
    assign ltu = (src_a < src_b);

    // pick result from alu_control
    always_comb begin
        case (alu_control)
            // also used for address math
            ALU_ADD: begin
                alu_result = src_a + src_b;
            end
            ALU_SUB: begin
                alu_result = src_a - src_b;
            end
            ALU_SLL: begin
                alu_result = src_a << shamt;
            end
            ALU_SLT: begin
                alu_result = {31'b0, lt};
            end
            ALU_SLTU: begin
                alu_result = {31'b0, ltu};
            end
            ALU_XOR: begin
                alu_result = src_a ^ src_b;
            end
            ALU_SRL: begin
                alu_result = src_a >> shamt;
            end
            // keeps the sign bit
            ALU_SRA: begin
                alu_result = $unsigned($signed(src_a) >>> shamt);
            end
            ALU_OR: begin
                alu_result = src_a | src_b;
            end
            ALU_AND: begin
                alu_result = src_a & src_b;
            end
            // unused codes, avoids a latch
            default: begin
                alu_result = 32'b0;
            end
        endcase
    end

endmodule
