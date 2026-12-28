`timescale 1ns/1ps

module I_ALU_tb;
    logic clk, rst;

    logic trap;
    logic [31:0] trap_cause;
    logic [31:0] trap_pc;

    Cpu dut(
        .clk(clk),
        .rst(rst),
        .trap(trap),
        .trap_cause(trap_cause),
        .trap_pc(trap_pc)
    );
    always @(posedge clk) begin
        if (!rst && trap)
            $fatal(1, "Unexpected trap: cause=%d PC=%h",
                trap_cause, trap_pc);
    end
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end
    
    // Reset CPU, then set the source register.
    task automatic setup(input logic [31:0] source_value);
        @(negedge clk);
        rst = 1'b1;

        @(posedge clk);
        #1;

        @(negedge clk);
        rst = 1'b0;
        dut.Registers.registers[2] = source_value;
    endtask

    // Each call waits for one instruction to execute.
    task automatic check_result(
        input string instruction_name,
        input logic [31:0] expected
    );
        @(posedge clk);
        #1;

        if (dut.Registers.registers[3] !== expected) begin
            $fatal(1, "%s: expected=%h actual=%h",
                   instruction_name,
                   expected,
                   dut.Registers.registers[3]);
        end

        $display("PASS %s: x3=%h",
                 instruction_name,
                 dut.Registers.registers[3]);
    endtask

    initial begin
        rst = 1'b1;
        $dumpfile("I_ALU_tb.vcd");
        $dumpvars(0, I_ALU_tb);

        // Uses the nine instructions already placed in memory[0:8].
        setup(32'd1);

        check_result("ADDI positive",  32'h00000003);
        check_result("ANDI positive",  32'h00000000);
        check_result("ORI positive",   32'h00000003);
        check_result("XORI positive",  32'h00000003);
        check_result("SLTI positive",  32'h00000001);
        check_result("SLTIU positive", 32'h00000001);
        check_result("SLLI positive",  32'h00000004);
        check_result("SRLI positive",  32'h00000000);
        check_result("SRAI positive",  32'h00000000);

        setup(32'hFFFFFFF8); // -8

        check_result("ADDI negative",  32'hFFFFFFFA);
        check_result("ANDI negative",  32'h00000000);
        check_result("ORI negative",   32'hFFFFFFFA);
        check_result("XORI negative",  32'hFFFFFFFA);
        check_result("SLTI negative",  32'h00000001);
        check_result("SLTIU negative", 32'h00000000);
        check_result("SLLI negative",  32'hFFFFFFE0);
        check_result("SRLI negative",  32'h3FFFFFFE);
        check_result("SRAI negative",  32'hFFFFFFFE);

        $display("All 18 immediate ALU checks passed.");
        $finish;
    end

endmodule
