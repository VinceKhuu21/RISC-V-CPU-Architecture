//Named variables and values mapped to names for convience
//Studied off of holy core's on github

//Based off https://www.cs.sfu.ca/~ashriram/Courses/CS295/assets/notebooks/RISCV/RISCV_GREEN_CARD.pdf
//For the mapping

`timescale 1ns/1ps

package Map_pkg;

    //Type def enum is basically stores a variety of named constants that
    //Have the same bit specs & data types
    //Enum makes these a constant number
    localparam logic [6:0]
        //Arithmetic with two registers
        OPCODE_R = 7'b0110011,
        //Arithmetic with intermediate and register
        OPCODE_I_ALU = 7'b0010011, 
        //Load memory into a register
        OPCODE_I_LOAD = 7'b0000011,
       
        //Write into memory
        OPCODE_S = 7'b0100011,
        //Branch(manipulate the PC)
        OPCODE_B = 7'b1100011,
       
        //Sign extend an intermediate to upper bits i think
        OPCODE_U_LUI = 7'b0110111,
        //Calcullate PC relative to a register 
        OPCODE_U_AUIPC = 7'b0010111,

        //Unconditional Jump, PC relative
        OPCODE_JAL = 7'b1101111, 
        //Unconditional Jump, Register relative
        OPCODE_JALR = 7'b1100111;

   
    typedef enum logic [1:0] {  
        ALU_OP_LOAD_STORE     = 2'b00,
        ALU_OP_BRANCHES       = 2'b01,
        ALU_OP_MATH           = 2'b10
    } alu_op;


endpackage
