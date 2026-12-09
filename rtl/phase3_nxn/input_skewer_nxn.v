module input_skewer_nxn #(
    parameter N          = 4,
    parameter DATA_WIDTH = 8
)(
    input  wire                    clk,
    input  wire                    rst,
    input  wire [N*DATA_WIDTH-1:0] flat_in,
    output wire [N*DATA_WIDTH-1:0] skewed_out
);
    genvar r;
    generate
        for (r = 0; r < N; r = r + 1) begin : LANE
            wire [DATA_WIDTH-1:0] din = flat_in[r*DATA_WIDTH +: DATA_WIDTH];

            if (r == 0) begin : NO_DELAY
                assign skewed_out[0 +: DATA_WIDTH] = din;
            end else begin : SHIFT_PIPE
                reg [DATA_WIDTH-1:0] pipe [0:r-1];
                integer i;
                always @(posedge clk) begin
                    if (rst) begin
                        for (i = 0; i < r; i = i + 1)
                            pipe[i] <= {DATA_WIDTH{1'b0}};
                    end else begin
                        pipe[0] <= din;
                        for (i = 1; i < r; i = i + 1)
                            pipe[i] <= pipe[i-1];
                    end
                end
                assign skewed_out[r*DATA_WIDTH +: DATA_WIDTH] = pipe[r-1];
            end
        end
    endgenerate
endmodule