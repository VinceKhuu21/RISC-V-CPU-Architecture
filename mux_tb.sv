`timescale 1ns/1ps

module mux_tb;
    // Inputs we will change during the simulation
    reg a, b, sel;

    // Output driven by the mux
    wire out;

    integer unsigned i;

    // Connect our test signals to the mux
    mux dut (
        .a(a),
        .b(b),
        .sel(sel),
        .out(out)
    );

    initial begin
        // Save signals for GTKWave
        $dumpfile("mux_tb.vcd");
        $dumpvars(0, mux_tb);

        // Try all 8 combinations of the three input bits
        for (i = 0; i < 8; i = i + 1) begin
            {sel, a, b} = i[2:0];
            #10;

            if (out !== (sel ? b : a))
                $display("FAIL: sel=%b a=%b b=%b out=%b",
                         sel, a, b, out);
            else
                $display("PASS: sel=%b a=%b b=%b out=%b",
                         sel, a, b, out);
        end

        $finish;
    end
endmodule
