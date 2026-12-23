`timescale 1ns/1ps

module Control(
    
    //Why is it logic instead just input?
    //Probably cause it changes sequentially once a clock is on
    input  logic [6:0] op,
    input  logic [2:0] funct3,
    input  logic  [6:0] funct7,
    //For ecall and ebreak
    input logic eBit,

    input  logic       alu_zero,
    input  logic       alu_last_bit,

    output logic [3:0] alu_control,
    output logic [2:0] imm_source,
   
    output logic       mem_write,
    output logic       reg_write,

    output logic       alu_source,
    output logic [1:0] write_back_source,

    output logic trap,
    output logic [31:0] trap_cause,
   
   //Branch
    output logic       pc_source,
    output logic [1:0] second_add_source
 
);

logic [1:0] alu_op_decode;
logic branch;
logic jump;
logic is_store;

import Map_pkg::*;

always_comb begin
        
    //Defaults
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
    is_store = 1'b0;

    trap = 1'b0;
    trap_cause = 32'd0;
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
            is_store = 0;
            //No B/J
            branch = 0;
            jump = 0;

        end
        OPCODE_S: begin
            reg_write = 0;
            mem_write = 1;
            
            imm_source = 3'b001;

            //write back dont matter for S
            is_store = 1;
            alu_op_decode = 00;
            alu_source = 1;

            //No B/J
            branch = 0;
            jump = 0;
            
        end

        OPCODE_B: begin
            reg_write = 0;
            mem_write = 0;
            imm_source = 3'b010;
            //alu_op_decode
            alu_op_decode = ALU_OP_BRANCH;
            alu_source = 0;
            is_store = 0;
            branch = 1;
            jump = 0;
            second_add_source = 00;

        end

        OPCODE_U_LUI:begin
            imm_source = 3'b100;
            mem_write = 0;
            reg_write = 1;
            write_back_source = 2'b11;
            branch = 0;
            jump = 0;
            second_add_source = 2'b01;
        end

        OPCODE_U_AUIPC:begin
            imm_source = 3'b100;
            mem_write = 0;
            reg_write = 1;
            write_back_source = 2'b11;
            branch = 0;
            jump = 0;
            second_add_source = 2'b00;
        end

        OPCODE_JAL:begin
            branch = 0;
            jump = 1;
            write_back_source = 2'b10;
            imm_source = 3'b011;
            mem_write = 0;
            reg_write = 1;
            second_add_source = 2'b00;
        end

        OPCODE_JALR:begin
            branch = 0; 
            jump = 1;
            write_back_source = 2'b10;
            imm_source = 3'b000;
            mem_write = 0;
            reg_write = 1;
            second_add_source = 2'b10;
        end

        OPCODE_FENCE:begin
            case (funct3)
                3'b000: begin // FENCE(this cpu doesnt have the issue that fence solves, which is why nothing)
                    //Mem executes in order

                    //For future ref, fence is basically a pause in the PC when
                    //A signal doesnt line up, like say we run sw 1 and sw 2(this is a flag for cpu 2 )
                    //if sw1 stores something that takes 10 cycles, but sw 2 lets cpu 2 run, then cpu 2 looks at sw1 
                    //while it has wrong data
                    //Therefore on a cpu that has store buffers or when mem needs multicycles
                    /*
                    //put this in the PC, and give it this fence signal
                    if (is_fence && memory_busy)
                        pc_next = pcAdd;
                    else
                        pc_next = pcAdd + 4;
                 
                    */
                end
                default: begin
                   //$display("Unsupported FENCE instruction");
                end
            endcase
        end
        OPCODE_E:begin
            case(eBit)
            0:begin
                            //Ecall
                trap = 1'b1;
                trap_cause = 32'd11;
            end

            1:begin
                  //Ebreak
                trap = 1'b1;
                trap_cause = 32'd3;
            end

            default:begin
                //invalid
                trap = 1'b1;
                trap_cause = 32'd2;
            end
          
            endcase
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
    logic assert_branch;
    always_comb begin : branch_decoder
        case(funct3)
            //Sub to check if 0 or not(equal), ALU control for 0
            F3_BEQ: assert_branch = alu_zero;

            F3_BNE: assert_branch = ~alu_zero;
            //Less/greater than signed
            F3_BGEU, F3_BGE: assert_branch = ~alu_last_bit;
            //Less/greater than unsigned
            F3_BLTU, F3_BLT: assert_branch = alu_last_bit;
            default: assert_branch = 0;
        endcase
    end
    assign pc_source = (assert_branch && branch)|| jump;
    
endmodule

module load_store_decoder (
    input logic [31:0] alu_result_address,
    input logic [2:0] f3,
    input logic [31:0] reg_read,
    input logic is_store,
    output logic [3:0] byte_enable,
    //output logic [31:0] data,
    output logic load_unsigned
);

always @(*) begin
    import Map_pkg::*;
    load_unsigned = 0;
    case(is_store)
        0:
            case(f3)
                F3_LB: begin
                    byte_enable = byte_mask(alu_result_address[1:0]);
                end
                F3_LH: begin
                    case(alu_result_address[1:0])
                        //Handle misasligned 01s
                        2'b00: byte_enable = 4'b0011;
                        
                        2'b10:byte_enable = 4'b1100;
                        default: byte_enable = 4'b0000;
                    endcase
                end
                F3_LW: begin
                    byte_enable = (alu_result_address[1:0] == 2'b00)
                  ? 4'b1111
                  : 4'b0000;
                end

                F3_LBU: begin
                    byte_enable = byte_mask(alu_result_address[1:0]);
                    load_unsigned = 1;
                end

                F3_LHU: begin
                    case(alu_result_address[1:0])
                        //Handle misasligned 01s
                        2'b00: byte_enable = 4'b0011;
                        
                        2'b10:byte_enable = 4'b1100;
                        default: byte_enable = 4'b0000;
                    endcase
                    load_unsigned = 1;
                end
                
                default:byte_enable = 4'b0000;
            endcase
        1:
            case(f3)
                F3_SB: begin
                    byte_enable = byte_mask(alu_result_address[1:0]);
                end
                F3_SH: begin
                     case(alu_result_address[1:0])
                        //Handle misasligned 01s
                        2'b00: byte_enable = 4'b0011;
                        
                        2'b10:byte_enable = 4'b1100;
                        default: byte_enable = 4'b0000;
                    endcase                   
                end
                F3_SW: begin
                    byte_enable = (alu_result_address[1:0] == 2'b00)
                    ? 4'b1111
                     : 4'b0000;
                end
                default:byte_enable = 4'b0000;
            endcase
            default: begin
                byte_enable = 4'b0000;
                load_unsigned = 1'b0;
            end 
    endcase

end

function automatic logic [3:0] byte_mask(
    input logic [1:0] offset
);
    case (offset)
        2'b00: byte_mask = 4'b0001;
        2'b01: byte_mask = 4'b0010;
        2'b10: byte_mask = 4'b0100;
        2'b11: byte_mask = 4'b1000;
        default: byte_mask = 4'b0000;
    endcase
endfunction



endmodule

