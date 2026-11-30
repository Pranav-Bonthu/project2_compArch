// Top-level module connecting CPU to FPGA board

`include "memory.sv"
`include "alu.sv"
`include "branch_jump.sv"
`include "immediate_generator.sv"
`include "instruction_reg.sv"
`include "pc.sv"
`include "register_file.sv"
`include "load_store.sv"
`include "fsm.sv"
`include "cpu.sv"

module top (
    input  logic clk,
    output logic LED, RGB_R, RGB_G, RGB_B   // Board LED outputs
);

    // Counter to hold CPU in reset at start
    logic [3:0] reset_counter = 4'd0;  
    logic reset;
    
    // Keep reset until all 4 counter bits become 1
    assign reset = ~&reset_counter;

    // While reset=1, the counter increases by 1 on each rising edge
    // Makes sure the CPU starts at the first instruction
    always_ff @(posedge clk) 
        if (reset) 
            reset_counter <= reset_counter + 1;

    // Internal signals for CPU's LED outputs
    logic led, red, green, blue;

    // Instantiate the CPU and load test program
    cpu #(.IMEM_INIT("rv32i_tests/rv32i_test")) u_cpu (
        .clk, .reset, .led, .red, .green, .blue
    );

    // Invert CPU signals to match active low on board
    assign LED   = ~led;
    assign RGB_R = ~red;
    assign RGB_G = ~green;
    assign RGB_B = ~blue;
endmodule
