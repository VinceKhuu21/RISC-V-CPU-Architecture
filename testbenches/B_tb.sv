`timescale 1ns/1ps

module B_tb;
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

    task automatic setup(input logic [31:0] source_value);
        @(negedge clk);
        rst = 1'b1;

        @(posedge clk);
        #1;

        @(negedge clk);
        rst = 1'b0;
        dut.Registers.registers[1] = source_value;
        dut.Registers.registers[2] = 32'd0;
        $display("Hi= %b", dut.pc_next);
        //dut.Data_Memory.memory[25] = 32'h123480FF;
    endtask

    // Each call waits for one instruction to execute.
    task automatic check_result(
        input string instruction_name,
        input logic [31:0] expected
    );
        /*
        #1;
        $display("PC_next = %d", dut.pc_next);
        if (dut.pc_next !== expected)
            
            $fatal(1, "Incorrect next PC");
        */
        @(posedge clk);
        #1;
        $display("PC_add = %d", dut.pcAdd);
        if (dut.pcAdd !== expected)
            $display(1, "Incorrect PC update from %s: expected=%d actual=%d",
                instruction_name, expected, dut.pcAdd);
        else
            $display("Passed %s", instruction_name);
        
    endtask

    initial begin
        rst = 1'b1;

        $dumpfile("B_tb.vcd");
        $dumpvars(0, B_tb);


        setup(32'h00000000);
        $display("PC_add: %d", dut.pcAdd);
       
        check_result("BEQ: " /* string */, 	32'd8 /* logic[31:0] */);
        @(negedge clk);
        dut.Registers.registers[2] = 32'd1;

        check_result("BNE: " /* string */, 	32'd16 /* logic[31:0] */);
        @(negedge clk);
        dut.Registers.registers[1] = 32'd0;
        dut.Registers.registers[2] = 32'd1;
        check_result("BLT: " /* string */, 	32'd24 /* logic[31:0] */);

        check_result("BLTU: " /* string */, 	32'd32 /* logic[31:0] */);
        @(negedge clk);
        dut.Registers.registers[1] = 32'd1;
        dut.Registers.registers[2] = 32'd1;  
        check_result("BGE: " /* string */, 	32'd40 /* logic[31:0] */);
        check_result("BGEU: " /* string */, 	32'd48 /* logic[31:0] */);

        $finish;
    end

endmodule
