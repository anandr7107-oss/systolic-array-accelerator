`timescale 1ns / 1ps

module tb_phase2;
    reg clk, rst, start;
    wire done;
    wire [23:0] c00, c01, c10, c11;

    phase2_top dut (
        .clk   (clk),
        .rst   (rst),
        .start (start),
        .done  (done),
        .c00   (c00),
        .c01   (c01),
        .c10   (c10),
        .c11   (c11)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        rst = 1; start = 0;
        #20;
        rst = 0;
        #10;

        // Single pulse to start autonomous execution
        start = 1;
        #10;
        start = 0;

        // Wait until the FSM raises done
        wait (done == 1'b1);
        #30;
        $finish;
    end
endmodule