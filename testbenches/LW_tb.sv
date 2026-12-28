`timescale 1ns/1ps

module LW_tb;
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
        $dumpfile("LW.vcd");
        $dumpvars(0, LW_tb);

        @(posedge clk);
        #1;

        @(negedge clk);
        rst = 1;

        @(posedge clk);
        #1;

        $display( "%h", dut.pcAdd);

        @(negedge clk);
        rst = 0;
        dut.Registers.registers[9] = 32'd12;

        #1;
        //Dont check variables on next posedge since next cycle the PC is now at PC+4 so input is diff
        $display("pc=%h instruction=%h", dut.pcAdd, dut.instruction);
        $display("base=%h immediate=%h", dut.read1, dut.extended_immediate);
        $display("alu_b=%h address=%h", dut.src_B, dut.ALU_Out);
        
        $display("memory=%h writeback=%h enable=%b",
         dut.read_data, dut.write_data, dut.reg_write);

        $display("rs1=%d x9=%h read1=%h",
         dut.reg1,
         dut.Registers.registers[9],
         dut.read1);

        $display("port add1=%d internal x9=%h port read1=%h CPU read1=%h",
         dut.Registers.add1,
         dut.Registers.registers[9],
         dut.Registers.read1,
         dut.read1);
        @(posedge clk);
        #1;
        $display("%b", dut.Registers.registers[6] !== 0);
        $display("%b", dut.Registers.registers[6]);
        $finish;
    end



endmodule
