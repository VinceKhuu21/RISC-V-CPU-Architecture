`timescale 1ns/1ps
module InstructionMemory(

    input logic [31:0] address,
    output logic [31:0] instruction
);
    //64 addresses & instructs for now
    logic[31:0] memory [0:63];

    initial begin
        //Fill unused
        for (int i = 0; i < 64; i++)
            memory[i] = 32'h00000000;
        //Test addi 
        //Immediate = 5
        //rs1 = 0, rd = 1, opcode = 0010011, funct3 = 000(add)
        //memory[0] = 32'b00000000010100000000000010010011;
        
        //lw x6, -4(x9)
        //memory[0] = 32'b11111111110001001010001100000011;
        
        //sw rs2, offset(rs1)
        //sw x6, 8(x9)
        //Type S, 
        //Imm = 0000000, rs2 = 00110, rs1 = 01001, f3 = 010, imm2 = 01000, op = 0100011 
        //memory[0] = 32'b0000000011001001010010000100011;
        
        //addi x9, x0, 100
        //imm = 000001100100, rs1 = 00000, f3 = 000, rd = 01001, op = 0010011
        /*
        //rs1 = x1, rs2 = x2, rd = x3
        //Rtype testing
        //Add
        memory[0] = 32'b0000000_00001_00010_000_00011_0110011;
        //Sub
        memory[1] = 32'b0100000_00001_00010_000_00011_0110011;
        //Xor
        memory[2] = 32'b0000000_00001_00010_100_00011_0110011;
        //and
        memory[3] = 32'b0000000_00001_00010_111_00011_0110011;
        //sll
        memory[4] = 32'b0000000_00001_00010_001_00011_0110011;
        //srl
        memory[5] = 32'b0000000_00001_00010_101_00011_0110011;
        //sra
        memory[6] = 32'b0100000_00001_00010_101_00011_0110011;
        //slt
        memory[7] = 32'b0000000_00001_00010_010_00011_0110011;
        //sltu
        memory[8] = 32'b0000000_00001_00010_011_00011_0110011;
        // or x1, x2, x3
        memory[9] = 32'b0000000_00001_00010_110_00011_0110011;
        */
        /*
        //I_ALU Type testing
        // I-type: imm[11:0] | rs1 | funct3 | rd | opcode

        // addi x3, x2, 2
        memory[0] = 32'b000000000010_00010_000_00011_0010011;

        // andi x3, x2, 2
        memory[1] = 32'b000000000010_00010_111_00011_0010011;

        // ori x3, x2, 2
        memory[2] = 32'b000000000010_00010_110_00011_0010011;

        // xori x3, x2, 2
        memory[3] = 32'b000000000010_00010_100_00011_0010011;

        // slti x3, x2, 2
        memory[4] = 32'b000000000010_00010_010_00011_0010011;

        // sltiu x3, x2, 2
        memory[5] = 32'b000000000010_00010_011_00011_0010011;


        // Shifts: funct7 | shamt | rs1 | funct3 | rd | opcode

        // slli x3, x2, 2
        memory[6] = 32'b0000000_00010_00010_001_00011_0010011;

        // srli x3, x2, 2
        memory[7] = 32'b0000000_00010_00010_101_00011_0010011;

        // srai x3, x2, 2
        memory[8] = 32'b0100000_00010_00010_101_00011_0010011;
        */
       /*
        //lb rd = x3, rs1 = x2, i = 100
        memory[0] = 32'b000001100100_00010_000_00011_0000011;

        // lh x3, 100(x2): load 16 bits, sign-extend
        memory[1] = 32'b000001100100_00010_001_00011_0000011;

        // lw x3, 100(x2): load 32 bits
        memory[2] = 32'b000001100100_00010_010_00011_0000011;

        // lbu x3, 100(x2): load 8 bits, zero-extend
        memory[3] = 32'b000001100100_00010_100_00011_0000011;

        // lhu x3, 100(x2): load 16 bits, zero-extend
        memory[4] = 32'b000001100100_00010_101_00011_0000011;
        */
        // sb x3, 101(x2)
        /*
        memory[0] = 32'b0000011_00011_00010_000_00101_0100011;

        // sh x3, 102(x2)
        memory[1] = 32'b0000011_00011_00010_001_00110_0100011;

        // sw x3, 100(x2)
        memory[2] = 32'b0000011_00011_00010_010_00100_0100011;
        */
        /*
        //Branch
        //BEQ R1 R2, imm = 8
        memory[0] = 32'b0000000_00010_00001_000_0100_0_1100011;
        //BNE
        memory[2] = 32'b0000000_00010_00001_001_0100_0_1100011;
        //BLT
        memory[4] = 32'b0000000_00010_00001_100_0100_0_1100011;
        //BLTU
        memory[6] = 32'b0000000_00010_00001_110_0100_0_1100011;
        //BGE
        memory[8] = 32'b0000000_00010_00001_101_0100_0_1100011;
        //BGEU
        memory[10] = 32'b0000000_00010_00001_111_0100_0_1100011;
        */
        //lui  x3, 1048575
        memory[0] = 32'b11111111111111111111_00011_0110111;
        // addi x3, x3, 2
        memory[1] = 32'b000000000010_00011_000_00011_0010011;

        //AUIPC x3, 1
        memory[2] = 32'b00000000000000000001_00011_0010111;

        //JAL x1, 8
        memory[3] = 32'b0_0000000100_0_00000000_00001_1101111;
        //JALR x1, 8(x2)
        memory[5] = 32'b000000001000_00010_000_00001_1100111;

    end
    //Memory is byte addressable
    //Each array holds 4 bytes so you need to divide byte addressable address by 4 to 
    //Get the correct array index
    //>>2 divids by since down 2^2 places
    assign instruction = memory[address >> 2];

endmodule


module DataMemory (
    input  logic        clk, 
        input  logic     rst_n,
   
    input  logic        write_enable,
    input  logic [31:0] address,
    input  logic [31:0] write_data,
    input logic [3:0] byte_enable,
    input logic load_unsigned,
   
    output logic [31:0] read_data
);



    logic [31:0] memory [0:127];


    //Read byte addressable address in the array
logic [31:0] word_data;
assign word_data = memory[address >> 2];
//assign read_data = word_data;

always @(*) begin
    read_data = 32'b0;
    //LW
    case (byte_enable)
        4'b0001: begin
            read_data = load_unsigned
                ? {24'b0, word_data[7:0]}
                : {{24{word_data[7]}}, word_data[7:0]};
        end

        4'b0010: begin
            read_data = load_unsigned
                ? {24'b0, word_data[15:8]}
                : {{24{word_data[15]}}, word_data[15:8]};
        end

        4'b0100: begin
            read_data = load_unsigned
                ? {24'b0, word_data[23:16]}
                : {{24{word_data[23]}}, word_data[23:16]};
        end

        4'b1000: begin
            read_data = load_unsigned
                ? {24'b0, word_data[31:24]}
                : {{24{word_data[31]}}, word_data[31:24]};
        end

        4'b0011: begin
            read_data = load_unsigned
                ? {16'b0, word_data[15:0]}
                : {{16{word_data[15]}}, word_data[15:0]};
        end

        4'b1100: begin
            read_data = load_unsigned
                ? {16'b0, word_data[31:16]}
                : {{16{word_data[31]}}, word_data[31:16]};
        end

        4'b1111: begin
            read_data = word_data;
        end

        default: read_data = 32'b0;
    endcase
end

    //Clock it so on next clock rise edge it will put in the new data into the memory address
    always @(posedge clk) begin
        if (rst_n == 1'b0) begin
            for (int i = 0; i < 127; i++) begin
                 memory[i] <= 32'b0;
            end 
        end else if (write_enable) begin
            case (byte_enable)
                // SB: write the low byte into the selected position
                4'b0001: memory[address >> 2][7:0]   <= write_data[7:0];
                4'b0010: memory[address >> 2][15:8]  <= write_data[7:0];
                4'b0100: memory[address >> 2][23:16] <= write_data[7:0];
                4'b1000: memory[address >> 2][31:24] <= write_data[7:0];

                // SH: write the low halfword
                4'b0011: memory[address >> 2][15:0]  <= write_data[15:0];
                4'b1100: memory[address >> 2][31:16] <= write_data[15:0];

                // SW: write the entire word
                4'b1111: memory[address >> 2] <= write_data;

                default: begin
                    // No write
                end
            endcase

        end
    end
    

endmodule
