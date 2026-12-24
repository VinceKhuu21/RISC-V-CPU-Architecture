`timescale 1ns/1ps

module SW_tb;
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
    end

    // Flip the clock every 5 ns:
    // rising edges at 5, 15, 25, 35...
    always #5 clk = ~clk;

    initial begin
        $dumpfile("SW.vcd");
        $dumpvars(0, SW_tb);

        @(posedge clk);
        #1;

        @(negedge clk);
        rst = 1;

        @(posedge clk);
        #1;
        //Check initial address
        $display( "%h", dut.pcAdd);

        @(negedge clk);
        rst = 0;
        dut.Registers.registers[6] = 32'd15;
        dut.Registers.registers[9] = 32'd100;

        #1;
        //Dont check variables on next posedge since next cycle the PC is now at PC+4 so input is diff
        //check if put in

        @(posedge clk);
        #1;
        $display("%b", dut.Data_Memory.memory[27]);
        $finish;
    end



endmodule
