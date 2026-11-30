// Load/store unit for the multicycle RV32I CPU (lb, lh, lw, lbu, lhu, sb, sh, sw).
// memory.sv already does byte/halfword selection and sign extension from funct3,
// so this module only sequences the access and selects the register write-back data.
//
// Timing (memory.sv reads take one clock):
//   load:  S_EXECUTE (alu_out <= rs1 + imm) -> LS_READ (address on bus) -> LS_WB (rd <= loaded data)
//   store: S_EXECUTE (alu_out <= rs1 + imm) -> LS_WRITE (mem[alu_out] <= rs2)
//
// Hookup:
//   cpu.sv: memory .funct3(funct3), .dmem_wren(dmem_wren), .dmem_address(alu_out),
//           .dmem_data_in(rd2), .dmem_data_out(dmem_data_out);
//           register file .wd3(result), .we3(reg_write | ls_reg_write);
//           PC advances on (pc_write | mem_done).
//   fsm.sv: loads/stores go S_DECODE -> S_EXECUTE -> a wait state that returns to S_FETCH when mem_done.

module load_store (
    input  logic        clk,
    input  logic        reset,
    input  logic        start,          // Start signal from FSM, connect to alu_out_write (high only in S_EXECUTE)
    input  logic [6:0]  op,             // Instruction opcode
    input  logic [31:0] alu_out,        // Memory address from ALU
    input  logic [31:0] dmem_data_out,  // Data from memory.sv

    // Control signals for data memory and register file
    output logic        dmem_wren,      // To memory.sv
    output logic        ls_reg_write,   // Write loaded data to rd
    output logic        mem_done,       // Access finished: advance PC, return to fetch
    output logic [31:0] result          // To register file wd3
);

    // Load/store opcodes
    localparam logic [6:0] OP_LOAD  = 7'b0000011;
    localparam logic [6:0] OP_STORE = 7'b0100011;

    // Load/store states
    typedef enum logic [1:0] {
        LS_IDLE  = 2'd0,                // Wait for load/store instruction
        LS_READ  = 2'd1,                // Read data from memory, alu_out drives data memory address
        LS_WB    = 2'd2,                // Write loaded data (rd) to register file, dmem_data_out valid
        LS_WRITE = 2'd3                 // Write register data (rs2) to memory
    } ls_state_t;

    ls_state_t ls_state;

    // Update load/store state
    always_ff @(posedge clk) begin
        if (reset)
            ls_state <= LS_IDLE;
        else if (start && (op == OP_LOAD))
            ls_state <= LS_READ;
        else if (start && (op == OP_STORE))
            ls_state <= LS_WRITE;
        else if (ls_state == LS_READ)
            ls_state <= LS_WB;
        else
            ls_state <= LS_IDLE;
    end

    // Control signals from current state
    assign dmem_wren      = (ls_state == LS_WRITE);
    assign ls_reg_write   = (ls_state == LS_WB);
    assign mem_done       = (ls_state == LS_WB) || (ls_state == LS_WRITE);
    
    // Select data for register write-back
    assign result = ls_reg_write ? dmem_data_out : alu_out;

endmodule
