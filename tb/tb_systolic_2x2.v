`timescale 1ns / 1ps

module tb_systolic_2x2;

    reg         clk;
    reg         rst;
    reg         clear;
    reg  [7:0]  a0, a1;
    reg  [7:0]  b0, b1;
    wire [23:0] c00, c01, c10, c11;

    // Instantiate the 2x2 Systolic Array
    systolic_array_2x2 #(
        .DATA_WIDTH(8),
        .ACC_WIDTH(24)
    ) uut (
        .clk(clk),
        .rst(rst),
        .clear(clear),
        .a0(a0),
        .a1(a1),
        .b0(b0),
        .b1(b1),
        .c00(c00),
        .c01(c01),
        .c10(c10),
        .c11(c11)
    );

    // Generate 100 MHz clock (10 ns period)
    always #5 clk = ~clk;

    initial begin
        // Initialize inputs
        clk   = 1'b0;
        rst   = 1'b1;
        clear = 1'b0;
        a0    = 8'd0;
        a1    = 8'd0;
        b0    = 8'd0;
        b1    = 8'd0;

        // Hold reset for 2 clock cycles
        #20;
        rst = 1'b0;

        // Cycle 1: Feed A[0][0]=1 and B[0][0]=5 (Row 1 and Col 1 delayed by 1 cycle)
        @(negedge clk);
        a0 = 8'd1; a1 = 8'd0;
        b0 = 8'd5; b1 = 8'd0;

        // Cycle 2: Feed A[0][1]=2, A[1][0]=3, B[1][0]=7, B[0][1]=6
        @(negedge clk);
        a0 = 8'd2; a1 = 8'd3;
        b0 = 8'd7; b1 = 8'd6;

        // Cycle 3: Feed A[1][1]=4 and B[1][1]=8 (Row 0 and Col 0 finish)
        @(negedge clk);
        a0 = 8'd0; a1 = 8'd4;
        b0 = 8'd0; b1 = 8'd8;

        // Cycle 4: Flush with zeros so PE11 completes its final MAC
        @(negedge clk);
        a0 = 8'd0; a1 = 8'd0;
        b0 = 8'd0; b1 = 8'd0;

        // Wait 3 extra clock cycles to observe stable output values
        #30;
        $display("=========================================");
        $display("Systolic Array 2x2 Multiplication Result:");
        $display("C[0][0] = %0d (Expected: 19)", c00);
        $display("C[0][1] = %0d (Expected: 22)", c01);
        $display("C[1][0] = %0d (Expected: 43)", c10);
        $display("C[1][1] = %0d (Expected: 50)", c11);
        $display("=========================================");
        $finish;
    end

endmodule