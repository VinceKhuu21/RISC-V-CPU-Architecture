 `timescale 1ns/1ps

module Cpu (
    input logic clk, rst
  

);
    logic[31:0]instruction;
    //PC
    //Decide next PC based off jump, default is +4
    //Needs a mux/some selector for +4/new address(loaded)

    logic [31:0] pc_next;

    logic [31:0] pc_second_add;

    wire [31:0] extended_immediate;

    //Control
    wire reg_write;
    wire mem_write;
    wire pc_source;
    wire [1:0]second_add_source;
    wire [1:0] write_back_source;
    //+4 or load 2nd add?
    
    //This should be 32 bits
   /*
    mux PC_Sel(
        .a(pc + 4),
        .b(pc_second_add),
        .sel(pc_source),
        .out(pc_next)
    ); */
    logic [31:0] pcAdd;
    always_comb begin : PC_select
        case (pc_source)
            0: pc_next = pcAdd + 4;
            1: pc_next = pc_second_add;
            default: pc_next = 0;
        endcase
    end

    //2nd add decoder


    //PC
    program_counter PC(
        .clk(clk),
        .reset(rst),
        .next_pc(pc_next),
        .pc(pcAdd)
    );

    //Get instruction from instruction memory
    InstructionMemory InstMem(
        .address(pcAdd),
        .instruction(instruction)
    );

    wire zero, alu_last;
    wire [2:0] imm_source;
    wire [3:0] alu_ctrl;
    wire alu_source;
    logic [3:0] byte_enable;
    logic load_unsigned;

    Control Control(
        .op(instruction[6:0]),
        .funct3(instruction[14:12]),
        .funct7(instruction[31:25]),

        //Branch
        .pc_source(pc_source),
        .second_add_source(second_add_source),

        //Alu stuff
        .alu_zero(zero),
        .alu_last_bit(alu_last),

        //Alu operation
        .alu_control(alu_ctrl),
        .alu_source(alu_source),
        //not sure where imm source is driven yet
        .imm_source(imm_source),
        .write_back_source(write_back_source),

        .reg_write(reg_write),
        .mem_write(mem_write)

    );

    //Reg file
    logic [4:0] reg1;
    assign reg1 = instruction[19:15];

    logic [4:0] reg2;
    assign reg2 = instruction[24:20];

    logic [4:0] dest_reg;
    assign dest_reg = instruction[11:7];
    
    wire [31:0] read1;
    wire [31:0] read2;
    
    logic [31:0] write_data;
    //logic w_valid;

    Registers Registers(

        .clk(clk),
        .rst(rst),

        .add1(reg1),
        .add2(reg2),
        .add3(dest_reg),
        //.enable(w_valid & reg_write),
        .enable(reg_write),
        .writeData(write_data),
        
        .read1(read1),
        .read2(read2)
    );
      wire [31:0] ALU_Out;
    load_store_decoder LS_Decoder (
        .alu_result_address(ALU_Out),
        .f3(instruction[14:12]),
        .reg_read(read2),
        .is_store(mem_write),
        .byte_enable(byte_enable),
        .load_unsigned(load_unsigned)
    );

    //Sign extender for immediates

    SignExtender SignE(
        .raw_src(instruction[31:7]),
        .imm_source(imm_source),
        .immediate(extended_immediate)
    );

    wire [31:0] src_B;
    
    mux32 ALU_srcB(
        .a(read2),
        .b(extended_immediate),
        //ALU source(from controldecode)
        .sel(alu_source),
        .out(src_B)
    );

    always_comb begin : second_add_select
        case (second_add_source)
            2'b00 : pc_second_add = pcAdd + extended_immediate;
            2'b01 : pc_second_add = extended_immediate;
            //JALR
            2'b10 : pc_second_add = (read1 + extended_immediate) & 32'hFFFFFFFE;
            default : pc_second_add = 32'd0;
        endcase
    end

    

    ALU ALU(

        .a(read1),
        .b(src_B),
        .control(alu_ctrl),
        .out(ALU_Out),

        .zero(zero),
        .alu_last_bit(alu_last)

    );

    //Data mem maybe
    logic [31:0] read_data;
    DataMemory Data_Memory(
        .clk(clk),
         .rst_n(~rst),
        .write_enable(mem_write),
       //Not sure
        .address(ALU_Out),
        //WRite from 2nd reg
        .write_data(read2),
        
        .read_data(read_data),
        .byte_enable(byte_enable),
        .load_unsigned(load_unsigned)

    );

    //Figure out 4way mux later for more instructions
    
        
    always_comb begin
        case(write_back_source)
            2'b00: write_data = ALU_Out;
            2'b01: write_data = read_data;
            2'b10: write_data = pcAdd + 32'd4;
            2'b11: write_data = pc_second_add;
            default: write_data = 32'd0;
        endcase
    end
endmodule
