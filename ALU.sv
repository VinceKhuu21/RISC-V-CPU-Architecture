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


    output logic [31:0] out,
    output zero,
    output alu_last_bit
);
    wire [31:0] arithRes, signRes;
    import Map_pkg::*;

    //Dictates how mcuh src 1 shifts, 4:0 since 32 places
    wire [4:0] shiftAmount = b[4:0];

    always_comb begin
        case (control)
        //Add
        ALU_ADD : out = a + b;
        //Sub
        ALU_SUB : out = a - b;
        //And
        ALU_AND: out = a&b;
        //Or
        ALU_OR: out = a | b;
        //SLT a<b
        ALU_SLT: out = {31'b0, $signed(a) < $signed(b)};
        //SLTU a<b
        ALU_SLTU: out = {31'b0, a < b};
        //Xor
        ALU_XOR: out = a ^ b;
        //SLL
        ALU_SLL: out = a << shiftAmount;
        //SRL
        ALU_SRL: out = a >> shiftAmount;
        //SRA
        ALU_SRA: out = $signed(a) >>> shiftAmount;
        default: out = 32'd0;
        endcase
    end
    /*
    mux32_4way mux4(a+b, a-b, a&b, a|b, control[1:0], arithRes);
    assign signRes = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
    mux32 muxZ(arithRes, signRes, control[2], out);
    assign zero = (out == 32'd0);
    assign alu_last_bit = out[0];
    */
    
endmodule
