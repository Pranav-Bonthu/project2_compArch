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

// runs rv32i_test.s
module rv32i_check_tb;

    logic clk = 0;
    logic reset = 1;
    logic led;
    logic red;
    logic green;
    logic blue;

    cpu #(.IMEM_INIT("rv32i_tests/rv32i_test")) u_cpu (
        .clk    (clk),
        .reset  (reset),
        .led    (led),
        .red    (red),
        .green  (green),
        .blue   (blue)
    );

    always #41.667 clk = ~clk;

    initial begin
        repeat (4) @(posedge clk);
        reset = 0;
        repeat (600) @(posedge clk);

        if (u_cpu.u_rf.registers[1] == 32'hFEDCBA98)  // lui, addi
            $display("x1 = %h PASSED", u_cpu.u_rf.registers[1]);
        else
            $display("x1 = %h FAILED", u_cpu.u_rf.registers[1]);
        if (u_cpu.u_rf.registers[2] == 32'h0FEDCBA9)  // srli
            $display("x2 = %h PASSED", u_cpu.u_rf.registers[2]);
        else
            $display("x2 = %h FAILED", u_cpu.u_rf.registers[2]);
        if (u_cpu.u_rf.registers[3] == 32'hFFEDCBA9)  // srai
            $display("x3 = %h PASSED", u_cpu.u_rf.registers[3]);
        else
            $display("x3 = %h FAILED", u_cpu.u_rf.registers[3]);
        if (u_cpu.u_rf.registers[4] == 32'h00123456)  // xori
            $display("x4 = %h PASSED", u_cpu.u_rf.registers[4]);
        else
            $display("x4 = %h FAILED", u_cpu.u_rf.registers[4]);
        if (u_cpu.u_rf.registers[5] == 32'h00000002)  // addi
            $display("x5 = %h PASSED", u_cpu.u_rf.registers[5]);
        else
            $display("x5 = %h FAILED", u_cpu.u_rf.registers[5]);

        if (u_cpu.u_rf.registers[6] == 32'h00123458)  // add
            $display("x6 = %h PASSED", u_cpu.u_rf.registers[6]);
        else
            $display("x6 = %h FAILED", u_cpu.u_rf.registers[6]);
        if (u_cpu.u_rf.registers[7] == 32'h00000002)  // sub
            $display("x7 = %h PASSED", u_cpu.u_rf.registers[7]);
        else
            $display("x7 = %h FAILED", u_cpu.u_rf.registers[7]);
        if (u_cpu.u_rf.registers[8] == 32'h0048D158)  // sll
            $display("x8 = %h PASSED", u_cpu.u_rf.registers[8]);
        else
            $display("x8 = %h FAILED", u_cpu.u_rf.registers[8]);
        if (u_cpu.u_rf.registers[9] == 32'h0048D15F)  // ori
            $display("x9 = %h PASSED", u_cpu.u_rf.registers[9]);
        else
            $display("x9 = %h FAILED", u_cpu.u_rf.registers[9]);
        if (u_cpu.u_rf.registers[10] == 32'h12346028)  // auipc
            $display("x10 = %h PASSED", u_cpu.u_rf.registers[10]);
        else
            $display("x10 = %h FAILED", u_cpu.u_rf.registers[10]);
        if (u_cpu.u_rf.registers[11] == 32'h00000001)  // slt
            $display("x11 = %h PASSED", u_cpu.u_rf.registers[11]);
        else
            $display("x11 = %h FAILED", u_cpu.u_rf.registers[11]);
        if (u_cpu.u_rf.registers[12] == 32'h00000000)  // sltu
            $display("x12 = %h PASSED", u_cpu.u_rf.registers[12]);
        else
            $display("x12 = %h FAILED", u_cpu.u_rf.registers[12]);

        if (u_cpu.u_rf.registers[13] == 32'h00001038)  // jal
            $display("x13 = %h PASSED", u_cpu.u_rf.registers[13]);
        else
            $display("x13 = %h FAILED", u_cpu.u_rf.registers[13]);
        if (u_cpu.u_rf.registers[14] == 32'h00001060)  // jalr
            $display("x14 = %h PASSED", u_cpu.u_rf.registers[14]);
        else
            $display("x14 = %h FAILED", u_cpu.u_rf.registers[14]);
        if (u_cpu.u_rf.registers[15] == 32'h00000000)  // beq loop
            $display("x15 = %h PASSED", u_cpu.u_rf.registers[15]);
        else
            $display("x15 = %h FAILED", u_cpu.u_rf.registers[15]);
        if (u_cpu.u_rf.registers[16] == 32'h00001048)  // jal
            $display("x16 = %h PASSED", u_cpu.u_rf.registers[16]);
        else
            $display("x16 = %h FAILED", u_cpu.u_rf.registers[16]);
        if (u_cpu.u_rf.registers[17] == 32'h000000C0)  // blt, bltu
            $display("x17 = %h PASSED", u_cpu.u_rf.registers[17]);
        else
            $display("x17 = %h FAILED", u_cpu.u_rf.registers[17]);

        if (u_cpu.u_rf.registers[18] == 32'hC0C0C0C0)  // lw
            $display("x18 = %h PASSED", u_cpu.u_rf.registers[18]);
        else
            $display("x18 = %h FAILED", u_cpu.u_rf.registers[18]);
        $display("x19 = %h (timer)", u_cpu.u_rf.registers[19]);
        if (u_cpu.u_rf.registers[20] == 32'hFFFFC0C0)  // lh
            $display("x20 = %h PASSED", u_cpu.u_rf.registers[20]);
        else
            $display("x20 = %h FAILED", u_cpu.u_rf.registers[20]);
        if (u_cpu.u_rf.registers[21] == 32'h0000C0C0)  // lhu
            $display("x21 = %h PASSED", u_cpu.u_rf.registers[21]);
        else
            $display("x21 = %h FAILED", u_cpu.u_rf.registers[21]);
        if (u_cpu.u_rf.registers[22] == 32'hFFFFFFC0)  // lb
            $display("x22 = %h PASSED", u_cpu.u_rf.registers[22]);
        else
            $display("x22 = %h FAILED", u_cpu.u_rf.registers[22]);
        if (u_cpu.u_rf.registers[23] == 32'h000000C0)  // lbu
            $display("x23 = %h PASSED", u_cpu.u_rf.registers[23]);
        else
            $display("x23 = %h FAILED", u_cpu.u_rf.registers[23]);
        if (u_cpu.u_mem.leds == 32'hC0C0C0C0)  // sb x4
            $display("leds = %h PASSED", u_cpu.u_mem.leds);
        else
            $display("leds = %h FAILED", u_cpu.u_mem.leds);

        $finish;
    end

endmodule
