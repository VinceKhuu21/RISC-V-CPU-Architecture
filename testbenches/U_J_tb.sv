`timescale 1ns/1ps

module U_J_tb;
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
        if (dut.Registers.registers[3] !== expected)
            $display(1, "Incorrect value from %s: expected=%d actual=%d",
                instruction_name, expected, dut.Registers.registers[2]);
        else
            $display("Passed %s", instruction_name);
        
    endtask

    initial begin
        rst = 1'b1;

        //$dumpfile("B_tb.vcd");
        $dumpvars(0, U_J_tb);
        setup(32'h00000000);

        //Wait one clock cycle so addi does its thing
        check_result("LUI: ",  32'hFFFFF000/* logic[31:0] */);
        $display(1, " actual=%d",
             dut.Registers.registers[3]);
        check_result("ADDI",  32'hFFFFF002);     

        check_result("AUIPC", 32'h00001008);

        //Check JALR and JAL
        @(posedge clk);
        #1;

        if (dut.Registers.registers[1] !== 32'd16 ||
            dut.pcAdd !== 32'd20)
            $fatal(1, "JAL failed");
        else
            $display("JAL passed");

        @(posedge clk);
        #1;

        if (dut.Registers.registers[1] !== 32'd24 ||
            dut.pcAdd !== 32'd8)
            $fatal(1, "JALR failed");
        else
            $display("JALR passed");


        $finish;
    end

endmodule
