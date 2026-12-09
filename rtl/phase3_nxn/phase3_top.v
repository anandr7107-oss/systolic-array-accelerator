module phase3_top #(
    parameter N          = 16,
    parameter DATA_WIDTH = 8,
    parameter ACC_WIDTH  = 24
)(
    input  wire                     clk,
    input  wire                     rst,
    input  wire                     start,
    output wire                     done,
    output wire [N*N*ACC_WIDTH-1:0] c_flat_out
);
    wire clear, feed_zero;
    wire [7:0] mem_addr;
    wire [N*DATA_WIDTH-1:0] raw_a, raw_b;
    wire [N*DATA_WIDTH-1:0] skew_a, skew_b;

    systolic_controller_nxn #(.N(N)) u_ctrl (
        .clk       (clk),
        .rst       (rst),
        .start     (start),
        .clear     (clear),
        .feed_zero (feed_zero),
        .mem_addr  (mem_addr),
        .done      (done)
    );

    matrix_bram_nxn #(
        .N(N),
        .DATA_WIDTH(DATA_WIDTH)
    ) u_bram (
        .clk         (clk),
        .addr        (mem_addr),
        .feed_zero   (feed_zero),
        .a_slice_out (raw_a),
        .b_slice_out (raw_b)
    );

    input_skewer_nxn #(
        .N(N),
        .DATA_WIDTH(DATA_WIDTH)
    ) u_skew_a (
        .clk        (clk),
        .rst        (rst),
        .flat_in    (raw_a),
        .skewed_out (skew_a)
    );

    input_skewer_nxn #(
        .N(N),
        .DATA_WIDTH(DATA_WIDTH)
    ) u_skew_b (
        .clk        (clk),
        .rst        (rst),
        .flat_in    (raw_b),
        .skewed_out (skew_b)
    );

    systolic_array_nxn #(
        .N(N),
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) u_array (
        .clk         (clk),
        .rst         (rst),
        .clear       (clear),
        .a_skewed_in (skew_a),
        .b_skewed_in (skew_b),
        .c_flat_out  (c_flat_out)
    );
endmodule