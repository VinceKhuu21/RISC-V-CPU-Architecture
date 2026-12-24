`timescale 1ns/1ps

module ADDI_tb;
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


    initial begin
        clk = 1'b0;
        rst = 1'b1;
    end

    // Flip the clock every 5 ns:
    // rising edges at 5, 15, 25, 35...
    always #5 clk = ~clk;
    always @(posedge clk) begin
    if (!rst && trap)
        $fatal(1, "Unexpected trap: cause=%d PC=%h",
               trap_cause, trap_pc);
    end
    initial begin
        $dumpfile("ADDI_tb.vcd");
        $dumpvars(0, ADDI_tb);

        @(posedge clk);
        $display("%h", dut.Registers.registers[9]);
        #1;

        @(negedge clk);

        #1;

$display("pc=%h inst=%h rs1=%h imm=%h alu=%h",
         dut.pcAdd, dut.instruction, dut.read1,
         dut.extended_immediate, dut.ALU_Out);

$display("rd=%d wb_sel=%b write_data=%h enable=%b",
         dut.dest_reg, dut.write_back_source,
         dut.write_data, dut.Registers.enable);
        @(posedge clk);
        #1;


        @(negedge clk);
        rst = 0;
        //dut.Registers.registers[9] = 32'd12;
        $display( "%h", dut.pcAdd);
        $display("%h", dut.Registers.registers[9]);
        #1;
        //Dont check variables on next posedge since next cycle the PC is now at PC+4 so input is diff
        
        @(posedge clk);
        #1;
        $display("rst=%b pc=%h mem0=%h inst=%h",
         rst,
         dut.pcAdd,
         dut.InstMem.memory[0],
         dut.instruction);
        $display("inst=%h rd=%d alu=%h wb_sel=%b wb=%h reg_write=%b",
         dut.instruction,
         dut.dest_reg,
         dut.ALU_Out,
         dut.write_back_source,
         dut.write_data,
         dut.reg_write);
         $display("x9=%h", dut.Registers.registers[9]);
        $finish;
    end



endmodule
