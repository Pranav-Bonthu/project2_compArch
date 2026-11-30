// Load/store unit for all RV32I loads and stores

module load_store (
    input  logic        clk,
    input  logic        reset,
    input  logic        start,          // From alu_out_write, high in S_EXECUTE
    input  logic [6:0]  op,             // Instruction opcode
    input  logic [31:0] alu_out,        // Memory address from ALU
    input  logic [31:0] dmem_data_out,  // Data from memory.sv

    // Control signals for data memory and register file
    output logic        dmem_wren,      // To memory.sv
    output logic        ls_reg_write,   // Write loaded data to rd
    output logic        mem_done,       // Access done, go back to fetch
    output logic [31:0] result          // Load data or alu_out
);

    // Load/store opcodes
    localparam logic [6:0] OP_LOAD  = 7'b0000011;
    localparam logic [6:0] OP_STORE = 7'b0100011;

    // Load/store states
    typedef enum logic [1:0] {
        LS_IDLE  = 2'd0,                // Wait for load/store instruction
        LS_READ  = 2'd1,                // Send address to data memory
        LS_WB    = 2'd2,                // Data ready, write to rd
        LS_WRITE = 2'd3                 // Write rs2 to memory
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
