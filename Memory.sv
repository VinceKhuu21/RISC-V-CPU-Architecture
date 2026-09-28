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
        memory[0] = 32'b0000000011001001010010000100011;

    end
    //Memory is byte addressable
    //Each array holds 4 bytes so you need to divide byte addressable address by 4 to 
    //Get the correct array index
    //>>2 divids by since down 2^2 places
    assign instruction = memory[address >> 2];

endmodule

//Same thing as above but if it was clocked

module DataMemory (
    input  logic        clk,
   
    input  logic        write_enable,
    input  logic [31:0] address,
    input  logic [31:0] write_data,
   
    output logic [31:0] read_data
);

    logic [31:0] memory [0:63];
    initial begin
        memory[2] = 32'd4;
    end

    //Read byte addressable address in the array
    assign read_data = memory[address >> 2];

    //Clock it so on next clock rise edge it will put in the new data into the memory address
    always @(posedge clk) begin
        if (write_enable)
            memory[address >> 2] <= write_data;
    end

endmodule
