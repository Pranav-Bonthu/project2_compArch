// commands to run gtkwave
// iverilog -g2012 -I .. -o blink_tb.vvp blink_tb.sv
// vvp blink_tb.vvp
// gtkwave blink.vcd blink.gtkw
`timescale 1ns/1ps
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

module blink_tb;

    logic clk = 0;
    logic reset = 1;
    logic led;
    logic red;
    logic green;
    logic blue;

    cpu #(.IMEM_INIT("blink")) u_cpu (
        .clk    (clk),
        .reset  (reset),
        .led    (led),
        .red    (red),
        .green  (green),
        .blue   (blue)
    );

    // 12 MHz clock
    always #41.667 clk = ~clk;

    initial begin
        $dumpfile("blink.vcd");
        // only LED signals, keeps the file small
        $dumpvars(0, red);
        $dumpvars(0, green);
        $dumpvars(0, blue);
        $dumpvars(0, led);
        $dumpvars(0, u_cpu.u_mem.leds);
        $dumpvars(0, u_cpu.u_mem.millis);
        repeat (16) @(posedge clk);
        reset = 0;
        #3200ms;    // 1 cycle
        $finish;
    end

endmodule
