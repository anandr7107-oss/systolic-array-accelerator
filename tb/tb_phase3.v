`timescale 1ns / 1ps

module tb_phase3;
    parameter N          = 4;
    parameter DATA_WIDTH = 8;
    parameter ACC_WIDTH  = 24;

    reg clk, rst, start;
    wire done;
    wire [N*N*ACC_WIDTH-1:0] c_flat_out;

    // Unpacked 2D view for clean waveform inspection
    wire [ACC_WIDTH-1:0] C [0:N-1][0:N-1];
    genvar r, c;
    generate
        for (r = 0; r < N; r = r + 1) begin : UNPACK_R
            for (c = 0; c < N; c = c + 1) begin : UNPACK_C
                assign C[r][c] = c_flat_out[(r*N + c)*ACC_WIDTH +: ACC_WIDTH];
            end
        end
    endgenerate

    phase3_top #(
        .N(N),
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) dut (
        .clk        (clk),
        .rst        (rst),
        .start      (start),
        .done       (done),
        .c_flat_out (c_flat_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        rst = 1; start = 0;
        #20;
        rst = 0;
        #10;

        start = 1;
        #10;
        start = 0;

        wait (done == 1'b1);
        #10;
        $display("Row 0: %0d  %0d  %0d  %0d", C[0][0], C[0][1], C[0][2], C[0][3]);
        $display("Row 1: %0d  %0d  %0d  %0d", C[1][0], C[1][1], C[1][2], C[1][3]);
        $display("Row 2: %0d  %0d  %0d  %0d", C[2][0], C[2][1], C[2][2], C[2][3]);
        $display("Row 3: %0d  %0d  %0d  %0d", C[3][0], C[3][1], C[3][2], C[3][3]);
        #20;
        $finish;
    end
endmodule