`timescale 1ns/1ps


module SignExtender(
    //Raw source is 25 bits since 7 is gone to OP Code
    //Immediate is still 12 bits max but theres 25 bits of possible space
    input  logic [24:0] raw_src,
    //How to extract the immediate bits from the source
    input  logic [2:0]  imm_source,
    //Self explantory
    output logic [31:0] immediate

    //Need to sign extend immediate since alu uses 32 bits for arithmatic
);
    //Usually use always_comb since its more modern, but icarus verilog sends weird stuff in compiler if I use always_comb sooo
    always @(*) begin
        
        //Select where the I bits are found
        //Decoder pretty much
        case(imm_source)
            //I type
            3'b000 : immediate = {{20{raw_src[24]}}, raw_src[24:13]};
        
            //S Type
            3'b001 : immediate = {{20{raw_src[24]}}, raw_src[24:18], raw_src[4:0]};
    
            //B Type
            //Only needs 19 extended, the instruction's 12|10:5 is put into the 20 rawsrc 24
            //Then a 0 is put in the end since branch offsets are always multiples of 2
            //Not sure why yet
            3'b010 : immediate = {{20{raw_src[24]}}, raw_src[0], raw_src[23:18], raw_src[4:1], 1'b0 };

            //U Type
            //LUI & AUIPC, shift intermediate left by 12 and replace with 0
            3'b100 : immediate = {raw_src[24:5],12'b000000000000};

            //J Type
            //Only needs 11 extended
            3'b011 : immediate = {{12{raw_src[24]}}, raw_src[12:5], raw_src[13], raw_src[23:14], 1'b0};

            default: immediate = 32'd0;
        endcase
    end

endmodule
