`timescale 1ns/1ps

module S_tb;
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
            $display("Simulation started");
    forever begin
        #1;
        $display("time=%0t clk=%b rst=%b", $time, clk, rst);
    end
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
        dut.Registers.registers[2] = 32'd0;
        dut.Data_Memory.memory[25] = 32'h123480FF;
    endtask

    // Each call waits for one instruction to execute.
    task automatic check_result(
        input string instruction_name,
        input logic [31:0] expected
    );
        @(posedge clk);
        #1;

        if (dut.Data_Memory.memory[25] !== expected) begin
            $fatal(1, "%s: expected=%h actual=%h",
                   instruction_name,
                   expected,
                   dut.Data_Memory.memory[25]);
        end

        $display("PASS %s: x3=%h",
                 instruction_name,
                 dut.Data_Memory.memory[25]);
    endtask

    initial begin
        rst = 1'b1;
        $display("hi");
        $dumpfile("S_tb.vcd");
        $dumpvars(0, S_tb);

        // Uses the nine instructions already placed in memory[0:8].
        setup(32'h00000000);
        dut.Registers.registers[2] = 32'd0;
dut.Registers.registers[3] = 32'hA1B2C3D4;
dut.Data_Memory.memory[25] = 32'h12345678;
        check_result("SB: " /* string */, 	32'h1234D478 /* logic[31:0] */);
        check_result("SH: " /* string */, 	32'hC3D4D478 /* logic[31:0] */);
        check_result("SW: " /* string */, 	32'hA1B2C3D4 /* logic[31:0] */);


        //setup(32'h00000000); // -8


  
        $finish;
    end

endmodule
