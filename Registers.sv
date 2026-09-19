`timescale 1ns/1ps

module Registers(

    //Basic
    input logic clk, rst,


    //Read
    //2^5=32 registers needed
    input logic [4:0] add1, add2,
    output logic [31:0] read1, read2,

    //Write
    input logic enable,
    input logic [4:0] add3,
    input logic [31:0] writeData
);

    reg[31:0] registers[0:31];
    
    //x0 is always 0 for some reason
    //This wont work since it procedurally assings
    //assign registers[0] = 32'b0;

    always_ff @(posedge clk) begin
      
        if (rst) begin
            for (int i = 0; i<32; i++)begin
                registers[i] <= 32'd0;
            end
       
        end else if (enable && add3 !== 0) begin
            registers[add3] <= writeData;
        end
    end

    //Read
    //Make sure x0 = 0
    assign read1 = (add1 == 5'd0) ? 32'd0 : registers[add1];
    assign read2 = (add2 == 5'd0) ? 32'd0 : registers[add2];



endmodule
