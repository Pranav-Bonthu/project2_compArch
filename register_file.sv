// 32-register file with CPU's general purpose registers.
// Takes 2 read values, sends to ALU for the operation, ALU sends result here.

module register_file(
    input logic clk,
    input logic [4:0] a1 ,      // Address of 1st register to read
    input logic [4:0] a2,       // Address of 2nd register to read
    input logic [4:0] a3,       // Address of register to write (rd)

    input logic [31:0] wd3,     // Data to write to destination register
    input logic we3,            // Enable write to register file

    output logic [31:0] rd1,    // Data from 1st source register
    output logic [31:0] rd2     // Data from 2nd source register
);

    // 32 32-bit registers 
    logic [31:0] registers[0:31]; 
    integer i;

    // Initialize registers to 0 when CPU starts
    initial begin
        for(i = 0; i < 32 ; i = i + 1)
            registers[i] = 32'b0;
    end

    // Write data to destination register
    always_ff @(posedge clk)
        if (we3 && a3 != 5'd0) begin
            registers[a3] <= wd3;
    end
    
    // If rs1 address is 0, assign 32 bits of zero to rs1 data, otherwise take the address data from the register.
    assign rd1 = (a1 == 5'd0) ? 32'd0 : registers[a1];
    
    // Same for rs2
    assign rd2 = (a2 == 5'd0) ? 32'd0 : registers[a2];

endmodule
