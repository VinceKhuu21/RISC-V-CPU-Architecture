
`timescale 1ns/1ps

module register32_tb;

    logic        clk;
    logic        reset;
    logic        enable;
    logic [31:0] d;
    logic [31:0] q;

    register32 dut (
        .clk,
        .reset,
        .enable,
        .d,
        .q
    );

    // Start clock at 0
    initial begin
        clk = 1'b0;
    end

    // Flip the clock every 5 ns:
    // rising edges at 5, 15, 25, 35...
    always #5 clk = ~clk;

    initial begin
        $dumpfile("register32_tb.vcd");
        $dumpvars(0, register32_tb);

        // Initial input values
        reset  = 1'b1;
        enable = 1'b0;
        d      = 32'b0;

        // Test 1: reset should clear q
        @(posedge clk);
        #1;

        if (q !== 32'b0)
            $fatal(1, "FAIL reset: q=%h", q);
        else
            $display("PASS reset: q=%h", q);

        // Change inputs at the falling edge so they are
        // stable before the next rising edge
        @(negedge clk);
        reset  = 1'b0;
        enable = 1'b1;
        d      = 32'h1234_5678;

        // Test 2: enable should load d
        @(posedge clk);
        #1;

        if (q !== 32'h1234_5678)
            $fatal(1, "FAIL load: q=%h", q);
        else
            $display("PASS load: q=%h", q);

        // Disable writing and change d
        @(negedge clk);
        enable = 1'b0;
        d      = 32'hDEAD_BEEF;

        // Test 3: q should retain its previous value
        @(posedge clk);
        #1;

        if (q !== 32'h1234_5678)
            $fatal(1, "FAIL hold: q=%h", q);
        else
            $display("PASS hold: q=%h", q);

        // Enable writing again
        @(negedge clk);
        enable = 1'b1;
        d      = 32'hDEAD_BEEF;

        // Test 4: q should load the new d
        @(posedge clk);
        #1;

        if (q !== 32'hDEAD_BEEF)
            $fatal(1, "FAIL second load: q=%h", q);
        else
            $display("PASS second load: q=%h", q);

        // Assert reset and enable simultaneously
        @(negedge clk);
        reset  = 1'b1;
        enable = 1'b1;
        d      = 32'hFFFF_FFFF;

        // Test 5: reset should have priority over enable
        @(posedge clk);
        #1;

        if (q !== 32'b0)
            $fatal(1, "FAIL reset priority: q=%h", q);
        else
            $display("PASS reset priority: q=%h", q);

        $display("ALL REGISTER TESTS PASSED");
        $finish;
    end

endmodule
