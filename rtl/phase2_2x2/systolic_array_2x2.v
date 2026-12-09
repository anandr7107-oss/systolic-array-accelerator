`timescale 1ns / 1ps

module systolic_array_2x2 #(
    parameter DATA_WIDTH = 8,
    parameter ACC_WIDTH  = 24
)(
    input  wire                  clk,
    input  wire                  rst,
    input  wire                  clear,
    input  wire [DATA_WIDTH-1:0] a0, a1,   
    input  wire [DATA_WIDTH-1:0] b0, b1,   
    output wire [ACC_WIDTH-1:0]  c00, c01, 
    output wire [ACC_WIDTH-1:0]  c10, c11 
);


    wire [DATA_WIDTH-1:0] a00_to_01, a10_to_11;
    wire [DATA_WIDTH-1:0] b00_to_10, b01_to_11;

  
    wire [DATA_WIDTH-1:0] unused_a01, unused_a11;
    wire [DATA_WIDTH-1:0] unused_b10, unused_b11;


    pe #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) PE00 (
        .clk(clk),
        .rst(rst),
        .clear(clear),
        .a_in(a0),
        .b_in(b0),
        .a_out(a00_to_01),
        .b_out(b00_to_10),
        .acc(c00)
    );

    pe #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) PE01 (
        .clk(clk),
        .rst(rst),
        .clear(clear),
        .a_in(a00_to_01),
        .b_in(b1),
        .a_out(unused_a01),
        .b_out(b01_to_11),
        .acc(c01)
    );

    pe #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) PE10 (
        .clk(clk),
        .rst(rst),
        .clear(clear),
        .a_in(a1),
        .b_in(b00_to_10),
        .a_out(a10_to_11),
        .b_out(unused_b10),
        .acc(c10)
    );
    pe #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) PE11 (
        .clk(clk),
        .rst(rst),
        .clear(clear),
        .a_in(a10_to_11),
        .b_in(b01_to_11),
        .a_out(unused_a11),
        .b_out(unused_b11),
        .acc(c11)
    );

endmodule