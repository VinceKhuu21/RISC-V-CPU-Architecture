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

    /*
    typedef enum logic [1:0] {  
        ALU_OP_LOAD_STORE     = 2'b00,
        ALU_OP_BRANCHES       = 2'b01,
        ALU_OP_MATH           = 2'b10
    } alu_op;
    */

    localparam logic [3:0]
        ALU_ADD = 4'b0000,
        ALU_SUB = 4'b0001,
        ALU_AND = 4'b0010,
        ALU_OR = 4'b0011,
        ALU_SLL = 4'b0100,
        ALU_SLT = 4'b0101,
        ALU_SRL = 4'b0110,
        ALU_SLTU = 4'b0111,
        ALU_XOR = 4'b1000,
        ALU_SRA = 4'b1001;
    
    localparam logic [3:0]
        F3_ADD = 3'b000,
        //Use F7 for subs
        F3_SLL = 3'b001,
        F3_SLT = 3'b010,
        F3_SLTU = 3'b011,
        F3_XOR = 3'b100,
        F3_SRL = 3'b101,
        F3_OR = 3'b110,
        F3_AND = 3'b111;

    localparam logic [1:0]
        ALU_OP_LS = 2'b00,
        ALU_OP_BRANCH = 2'b01,
        ALU_OP_MATH = 2'b10;
    
    localparam logic [6:0]
        //F7_ADD = 7'b0000000,
        F7_SUB = 7'b0100000,
        //F7_SRA = 7'b0100000,
        F7_SRL = 7'b0000000;
    
    //Branches F3
    localparam logic [2:0]
        F3_BEQ  = 3'b000,
        F3_BNE  = 3'b001,
        F3_BLT  = 3'b100,
        F3_BGE  = 3'b101,
        F3_BLTU  = 3'b110,
        F3_BGEU  = 3'b111;
  
    localparam logic [2:0]
        F3_LB = 3'b000,
        F3_LH = 3'b001,
        F3_LW = 3'b010,
        F3_LBU = 3'b100,
        F3_LHU = 3'b101;

    localparam logic[2:0]
        F3_SB = 3'b000,
        F3_SH = 3'b001,
        F3_SW = 3'b010;

endpackage
