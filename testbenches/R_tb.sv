`timescale 1ns/1ps

module R_tb;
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
        rst = 1'b1;

    end
    
    // Flip the clock every 5 ns:
    // rising edges at 5, 15, 25, 35...
    always #5 clk = ~clk;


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
        $dumpfile("R_tb.vcd");
        $dumpvars(0, R_tb);

        @(posedge clk);
        #1;
        @(negedge clk);
        rst = 0;
        
        dut.Registers.registers[1] = 2;
        dut.Registers.registers[2] = 1;
       

        check_result("ADD",  32'h00000003);
        check_result("SUB",  32'hFFFFFFFF);
        check_result("XOR",  32'h00000003);
        check_result("AND",  32'h00000000);
        check_result("SLL",  32'h00000004);
        check_result("SRL",  32'h00000000);
        check_result("SRA",  32'h00000000);
        check_result("SLT",  32'h00000001);
        check_result("SLTU", 32'h00000001);
        check_result("OR",   32'h00000003);
        $finish;
    end


    
endmodule
