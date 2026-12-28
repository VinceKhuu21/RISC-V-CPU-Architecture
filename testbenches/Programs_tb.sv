`timescale 1ns/1ps

module Programs_tb;
    logic clk, rst;
    integer expected;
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
        #1000000;
        $fatal(1, "Simulation timeout");
    end

    always #5 clk = ~clk;
        // Reset CPU, then set the source register.
    task automatic setup();
        @(negedge clk);
        rst = 1'b1;

        @(posedge clk);
        #1;

        @(negedge clk);
        rst = 1'b0;
    endtask
    
    initial begin
        setup();

        wait(dut.trap === 1'b1);
        #1;

        $display("Program terminated");
        $display("PC = %h", dut.pcAdd);
        $display("Trap cause = %d", dut.trap_cause);
        $display("Return value = %d",
                dut.Registers.registers[10]);

        if (dut.trap_cause !== 32'd11)
            $fatal(1, "Unexpected trap");

        //$value$plusargs looks for a command line arguemnet EXPECTED, stores into expected
        //If found, then compare register 10 to it, if not found just finish
        if ($value$plusargs("EXPECTED=%d", expected)) begin

            if (dut.Registers.registers[10] !== expected)
                $fatal(1, "FAIL: expected=%0d actual=%0d",
                    expected, dut.Registers.registers[10]);

            $display("PASS: expected=%0d", expected);
        end
        $finish;
    end


endmodule
