`timescale 1ns/1ps

module I_LOAD_tb;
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
        $display("hi");
        $dumpfile("I_LOAD_tb.vcd");
        $dumpvars(0, I_LOAD_tb);

        // Uses the nine instructions already placed in memory[0:8].
        setup(32'h00000000);
        check_result("LB: " /* string */, 	32'hFFFFFFFF /* logic[31:0] */);
        check_result("LH: " /* string */, 	32'hFFFF80FF /* logic[31:0] */);
        check_result("LW: " /* string */, 	32'h123480FF /* logic[31:0] */);
        check_result("LBU: " /* string */, 	32'h000000FF /* logic[31:0] */);
        check_result("LHU: " /* string */, 	32'h000080FF /* logic[31:0] */);


        //setup(32'h00000000); // -8


  
        $finish;
    end

endmodule
