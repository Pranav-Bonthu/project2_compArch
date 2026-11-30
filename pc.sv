// 32-bit PC that stores address of current instruction.

module program_counter(
    input logic clk,
    input logic reset,
    input logic pc_write,       // Tells PC when to write
    input logic [31:0] pc_next, // Address of next instruction

    // Current instruction address
    // It is not one of the 32 registers, it's a separate one
    // Each instruction is 32 bits, each instruction address is 32 bits
    output logic [31:0] pc      
);

    // Update PC
    always_ff @(posedge clk) begin
        if (reset)
            pc <=  32'h0000_1000;   // Starting instruction address
        else if (pc_write)
            pc <= pc_next;          // Load next instruction address
    end
endmodule
