`timescale 1ns/1ps

module program_counter(
    input logic reset, clk,
    input [31:0] next_pc,
    output logic [31:0] pc
);
    always_ff @(posedge clk) begin
        if (reset)
            pc <= 32'b0;
       // else if(load)
         //   pc <= next_pc;
        //Load is handled by cpu choosing where to branch
        else
            pc <= next_pc;
    end
endmodule


module nand_gate(
    input wire a,
    input wire b,
    output wire out
);
    nand(out, a, b);
endmodule

module mux(
    input a, b, sel,
    output out
);
    assign out = sel ? b : a;
endmodule

module mux32(
    input [31:0] a, b,
    input sel,
    output [31:0] out

);

    assign out = sel ? b : a;
endmodule

module mux32_4way(
    input[31:0] a, b, c, d,
    input[1:0] sel,
    output[31:0] out
);
    wire[31:0] lower;
    wire[31:0] higher;

    mux32 mux_L(a, b, sel[0], lower);
    mux32 mux_H(c, d, sel[0], higher);
    mux32 mux_F(lower, higher, sel[1], out);
    
endmodule

module register32(
    input logic clk, reset, enable,
    input logic [31:0] d,
    output logic [31:0] q    
);

    always_ff @(posedge clk) begin
        if (reset) begin
            q <= 32'b0;
        end else if (enable) begin
            q <= d;
        end
    end
endmodule


module dux(
    output logic a, b,
    input logic in, sel
);

always_comb begin
    if(sel == 1'b0) begin
        a = in;
        b = 1'b0;
    end else begin
        a = 1'b0;   
        b = in;
    end

end

endmodule

