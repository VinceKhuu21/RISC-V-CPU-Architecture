`timescale 1ns/1ps

module Control(
    
    //Why is it logic instead just input?
    //Probably cause it changes sequentially once a clock is on
    input  logic [6:0] op,
    input  logic [2:0] funct3,
    input  logic  [6:0] funct7,
    
    input  logic       alu_zero,
    input  logic       alu_last_bit,

    output logic [3:0] alu_control,
    output logic [2:0] imm_source,
   
    output logic       mem_write,
    output logic       reg_write,

    output logic       alu_source,
    output logic [1:0] write_back_source,
   
   //Branch
    output logic       pc_source,
    output logic [1:0] second_add_source
 
);

logic [1:0] alu_op_decode;
logic branch;
logic jump;

import Map_pkg::*;

always_comb begin
        
    //test
    pc_source = 0;
    

    //Default

    //self explanatory
    reg_write = 1'b0;
    mem_write = 1'b0;

    //00 = add
    //01 = branch compare
    //10 = Decode arithmatic
    alu_op_decode = 2'b00;
    //Intermediate
    alu_source = 1'b0;
    //Source
    imm_source = 3'b000;

    write_back_source = 2'b00;
    second_add_source = 2'b00;

    //Self explanatory
    branch = 1'b0;
    jump = 1'b0;

    case(op)
        OPCODE_R : begin
            reg_write = 1;
            mem_write = 0;
            alu_op_decode = 2'b10;
            alu_source = 0;


            write_back_source = 2'b00;
            //No B/J
            branch = 0;
            jump = 0;

        end
        OPCODE_I_ALU : begin

            imm_source = 3'b000;
            alu_source = 1'b1;
            mem_write = 0;

            //Regwrite and valid
            reg_write = 1;
            mem_write = 0;
            
            alu_op_decode = 2'b10;

            write_back_source = 00;
            branch = 0;
            jump = 0;
            
            
        end
        OPCODE_I_LOAD: begin
            reg_write = 1;
            mem_write = 0;
            imm_source = 000;

            alu_op_decode = 00;
            alu_source = 1; //send mux to imm

            write_back_source = 01; //Read mem back to reg

            //No B/J
            branch = 0;
            jump = 0;

        end
        OPCODE_S: begin
            reg_write = 0;
            mem_write = 1;
            
            imm_source = 3'b001;

            alu_op_decode = 00;
            alu_source = 1;

            //No B/J
            branch = 0;
            jump = 0;
            
        end

        default: jump = 0;
        endcase
    end
    


//ALU Decoder
    always_comb begin
        //Differentiate between arithmatic, L/S, Branching
        case (alu_op_decode)
            default: alu_control = ALU_ADD;
            ALU_OP_LS: begin
               alu_control = ALU_ADD; 
            end
            ALU_OP_BRANCH: begin
                case(funct3)
                    //Sub to check if 0 or not(equal), ALU control for 0
                    F3_BEQ, F3_BNE: alu_control = ALU_SUB;
                    //Less/greater than signed
                    F3_BLT, F3_BGE: alu_control = ALU_SLT;
                    //Less/greater than unsigned
                    F3_BLTU, F3_BGEU: alu_control = ALU_SLTU;
                endcase


            end
            ALU_OP_MATH:begin
                
                case(funct3)
                    default: alu_control = ALU_ADD;
                    //F7 picks between ADD/SUB
                    F3_ADD : begin
                        if((funct7 == F7_SUB) && (op == OPCODE_R)) begin
                            alu_control = ALU_SUB;
                        end else begin
                            alu_control = ALU_ADD;
                        end
                    end
                    F3_AND: alu_control = ALU_AND;
                    F3_SLL: alu_control = ALU_SLL;
                    F3_SLT: alu_control = ALU_SLT;
                    F3_SLTU: alu_control = ALU_SLTU;
                    F3_XOR: alu_control = ALU_XOR;
                    //F7 Picks between SRL/SRA
                    F3_SRL: begin
                        if(funct7 == F7_SRL) begin
                            alu_control = ALU_SRL;
                        end else begin
                            alu_control = ALU_SRA;
                        end
                    end
                    F3_OR:  alu_control = ALU_OR;
                    
                endcase
            end

            
            
            
        endcase

    end

//Load decoder soon

module load_store_decoder (
    input logic [31:0] alu_result_address,
    input logic [2:0] f3,
    input logic [31:0] reg_read,
    output logic [3:0] byte_enable,
    output logic [31:0] data
);

assign byte_enable = 4'b1111;

endmodule
