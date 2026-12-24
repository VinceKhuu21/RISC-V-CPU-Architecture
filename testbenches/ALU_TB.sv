`timescale 1ns/1ps

module ALU_TB;

    reg [31:0] a, b;
    reg [3:0] sel;

    wire [31:0] out;
    wire zero;
    logic last_bit;
    ALU dut(
        .a(a),
        .b(b),
        .control(sel),
        .out(out),
        .zero(zero),
        .alu_last_bit(last_bit)
    );

    initial begin
        $dumpfile("ALU_TB.vcd");
        $dumpvars(0, ALU_TB);

        check(3'b000, 32'd5, 32'd3, 32'd8); 
        check(3'b001, 32'd5, 32'd3, 32'd2); 
        
        check(3'b010, 32'd5, 32'd3, 32'd1);
        //And checks the numbers given as decimals as binary base2. Check 
        //Every one and output 0001 when it sees both #s have XXX1
        //A=0101, B=0011
        //So or is 7
        check(3'b011, 32'd5, 32'd3, 32'd7); 

    
        check(3'b100, 32'd5, 32'd3, 32'd0); 
        if(last_bit == 0)
            $display("Last bit = %b", last_bit);
        
        $finish;
    end






        //Learnt how to make a task(basically a func tbh)
    task automatic check(
        input [3:0] tSel,
        input [31:0] tA, tB, expected
    );
        a = tA;
        b = tB;
        sel = tSel;

        #1;
        
        if(out !== expected || zero !== (expected ==32'd0))
                    $error("tSel=%b a=%h b=%h expected=%h out=%h zero=%b",
                tSel, a, b, expected, out, zero);
    endtask



endmodule


