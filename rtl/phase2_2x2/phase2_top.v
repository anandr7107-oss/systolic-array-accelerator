module phase2_top #(
    parameter DATA_WIDTH = 8,
    parameter ACC_WIDTH  = 24
)(
    input  wire                  clk,
    input  wire                  rst,
    input  wire                  start,
    output wire                  done,
    output wire [ACC_WIDTH-1:0]  c00, c01, c10, c11
);
    wire clear, feed_zero, mem_addr;
    wire [DATA_WIDTH-1:0] raw_a0, raw_a1, raw_b0, raw_b1;
    wire [DATA_WIDTH-1:0] skew_a0, skew_a1, skew_b0, skew_b1;

    systolic_controller_2x2 u_ctrl (
        .clk       (clk),
        .rst       (rst),
        .start     (start),
        .clear     (clear),
        .feed_zero (feed_zero),
        .mem_addr  (mem_addr),
        .done      (done)
    );

    matrix_bram_2x2 #(.DATA_WIDTH(DATA_WIDTH)) u_bram (
        .clk       (clk),
        .addr      (mem_addr),
        .feed_zero (feed_zero),
        .a0_out    (raw_a0),
        .a1_out    (raw_a1),
        .b0_out    (raw_b0),
        .b1_out    (raw_b1)
    );

    input_skewer_2x2 #(.DATA_WIDTH(DATA_WIDTH)) u_skew_a (
        .clk   (clk),
        .rst   (rst),
        .in_0  (raw_a0),
        .in_1  (raw_a1),
        .out_0 (skew_a0),
        .out_1 (skew_a1)
    );

    input_skewer_2x2 #(.DATA_WIDTH(DATA_WIDTH)) u_skew_b (
        .clk   (clk),
        .rst   (rst),
        .in_0  (raw_b0),
        .in_1  (raw_b1),
        .out_0 (skew_b0),
        .out_1 (skew_b1)
    );

    // Your existing Phase 1 module!
    systolic_array_2x2 #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) u_array (
        .clk   (clk),
        .rst   (rst),
        .clear (clear),
        .a0    (skew_a0),
        .a1    (skew_a1),
        .b0    (skew_b0),
        .b1    (skew_b1),
        .c00   (c00),
        .c01   (c01),
        .c10   (c10),
        .c11   (c11)
    );
endmodule