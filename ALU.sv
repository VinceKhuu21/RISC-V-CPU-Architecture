`timescale 1ns/1ps

module ALU(
    input [31:0] a, b,
    //101-111 are unused
    input [3:0] control,
    //000 add
    //001 sub
    //010 and
    //011 or
    //100 signed


    output [31:0] out,
    output zero,
    output alu_last_bit
);
    wire [31:0] arithRes, signRes;

    mux32_4way mux4(a+b, a-b, a&b, a|b, control[1:0], arithRes);
    assign signRes = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
    mux32 muxZ(arithRes, signRes, control[2], out);
    assign zero = (out == 32'd0);
    assign alu_last_bit = out[0];
    
endmodule
