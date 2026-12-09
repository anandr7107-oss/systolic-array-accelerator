module systolic_array_nxn #(
    parameter N          = 4,
    parameter DATA_WIDTH = 8,
    parameter ACC_WIDTH  = 24
)(
    input  wire                     clk,
    input  wire                     rst,
    input  wire                     clear,
    input  wire [N*DATA_WIDTH-1:0]  a_skewed_in,
    input  wire [N*DATA_WIDTH-1:0]  b_skewed_in,
    output wire [N*N*ACC_WIDTH-1:0] c_flat_out
);
    wire [DATA_WIDTH-1:0] a_bus [0:N-1][0:N];
    wire [DATA_WIDTH-1:0] b_bus [0:N][0:N-1];

    genvar r, c;
    generate
        for (r = 0; r < N; r = r + 1) begin : EDGE_A
            assign a_bus[r][0] = a_skewed_in[r*DATA_WIDTH +: DATA_WIDTH];
        end
        for (c = 0; c < N; c = c + 1) begin : EDGE_B
            assign b_bus[0][c] = b_skewed_in[c*DATA_WIDTH +: DATA_WIDTH];
        end

        for (r = 0; r < N; r = r + 1) begin : ROW
            for (c = 0; c < N; c = c + 1) begin : COL
                pe #(
                    .DATA_WIDTH(DATA_WIDTH),
                    .ACC_WIDTH(ACC_WIDTH)
                ) u_pe (
                    .clk   (clk),
                    .rst   (rst),
                    .clear (clear),
                    .a_in  (a_bus[r][c]),
                    .b_in  (b_bus[r][c]),
                    .a_out (a_bus[r][c+1]),
                    .b_out (b_bus[r+1][c]),
                    .acc   (c_flat_out[(r*N + c)*ACC_WIDTH +: ACC_WIDTH])
                );
            end
        end
    endgenerate
endmodule