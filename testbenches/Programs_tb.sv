`timescale 1ns/1ps

module Programs_tb;
    import Map_pkg::*;
    
    logic clk, rst;
    integer expected;
    logic trap;
    logic [31:0] trap_cause;
    logic [31:0] trap_pc;

    // Performance counters
    integer cycles;
    integer instructions;
    integer loads;
    integer stores;
    integer branches;
    integer branches_taken;
    integer jumps;
    integer alu_ops;
    integer upper_immediate;
    integer other_ops;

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
        $display("TRAP_CAUSE=%0d", dut.trap_cause);
        // Performance statistics
        $display("CYCLES=%0d", cycles);
        $display("INSTRUCTIONS=%0d", instructions);
        $display("LOADS=%0d", loads);
        $display("STORES=%0d", stores);
        $display("BRANCHES=%0d", branches);
        $display("BRANCHES_TAKEN=%0d", branches_taken);
        $display("JUMPS=%0d", jumps);
        $display("ALU_OPS=%0d", alu_ops);
        $display("UPPER_IMMEDIATE=%0d", upper_immediate);
        $display("OTHER_OPS=%0d", other_ops);
        $display("RETURN_VALUE=%0d",
         $signed(dut.Registers.registers[10]));
        

        if (dut.trap_cause !== 32'd11)
            $fatal(1, "Unexpected trap");

        //$value$plusargs looks for a command line arguemnet EXPECTED, stores into expected
        //If found, then compare register 10 to it, if not found just finish
        if ($value$plusargs("EXPECTED=%d", expected)) begin

            if (dut.Registers.registers[10] !== expected)
                $fatal(1, "FAIL: expected=%0d actual=%0d",
                    expected, dut.Registers.registers[10]);

          $display("STATUS=PASS");
        end
        $finish;
    end

        always @(posedge clk) begin
        if (rst) begin
            cycles <= 0;
            instructions <= 0;
            loads <= 0;
            stores <= 0;
            branches <= 0;
            branches_taken <= 0;
            jumps <= 0;
            alu_ops <= 0;
            upper_immediate <= 0;
            other_ops <= 0;
        end

        else if (!trap) begin
            cycles <= cycles + 1;
            instructions <= instructions + 1;

            case (dut.instruction[6:0])

                // Load instructions
                OPCODE_I_LOAD: begin
                    loads <= loads + 1;
                end

                // Store instructions
                OPCODE_S: begin
                    stores <= stores + 1;
                end

                // Conditional branches
                OPCODE_B: begin
                    branches <= branches + 1;

                    if (dut.pc_source)
                        branches_taken <= branches_taken + 1;
                end

                // Unconditional jumps
                OPCODE_JAL,
                OPCODE_JALR: begin
                    jumps <= jumps + 1;
                end

                // Register and immediate arithmetic
                OPCODE_R,
                OPCODE_I_ALU: begin
                    alu_ops <= alu_ops + 1;
                end

                // Upper immediate instructions
                OPCODE_U_LUI,
                OPCODE_U_AUIPC: begin
                    upper_immediate <= upper_immediate + 1;
                end

                // Remaining instructions, such as FENCE
                default: begin
                    other_ops <= other_ops + 1;
                end

            endcase
        end
    end

endmodule
