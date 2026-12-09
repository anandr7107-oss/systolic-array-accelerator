module matrix_bram_nxn #(
    parameter N          = 4,
    parameter DATA_WIDTH = 8
)(
    input  wire                    clk,
    input  wire [7:0]              addr,
    input  wire                    feed_zero,
    output reg  [N*DATA_WIDTH-1:0] a_slice_out,
    output reg  [N*DATA_WIDTH-1:0] b_slice_out
);
    (* ram_style = "block" *) reg [N*DATA_WIDTH-1:0] mem_a [0:N-1];
    (* ram_style = "block" *) reg [N*DATA_WIDTH-1:0] mem_b [0:N-1];

    integer idx;
    initial begin
        // Default zero initialization for any N
        for (idx = 0; idx < N; idx = idx + 1) begin
            mem_a[idx] = {(N*DATA_WIDTH){1'b0}};
            mem_b[idx] = {(N*DATA_WIDTH){1'b0}};
        end

        // 4x4 verification test vectors (packed MSB-to-LSB as {lane N-1 ... lane 0})
        if (N == 4 && DATA_WIDTH == 8) begin
            // Columns of A: slice k = {A[3][k], A[2][k], A[1][k], A[0][k]}
            mem_a[0] = {8'd13, 8'd9,  8'd5, 8'd1};
            mem_a[1] = {8'd14, 8'd10, 8'd6, 8'd2};
            mem_a[2] = {8'd15, 8'd11, 8'd7, 8'd3};
            mem_a[3] = {8'd16, 8'd12, 8'd8, 8'd4};

            // Rows of B: slice k = {B[k][3], B[k][2], B[k][1], B[k][0]}
            mem_b[0] = {8'd1, 8'd2, 8'd0, 8'd1};
            mem_b[1] = {8'd2, 8'd1, 8'd1, 8'd0};
            mem_b[2] = {8'd1, 8'd0, 8'd1, 8'd2};
            mem_b[3] = {8'd0, 8'd1, 8'd2, 8'd1};
        end
    end

    always @(posedge clk) begin
        if (feed_zero || addr >= N) begin
            a_slice_out <= {(N*DATA_WIDTH){1'b0}};
            b_slice_out <= {(N*DATA_WIDTH){1'b0}};
        end else begin
            a_slice_out <= mem_a[addr];
            b_slice_out <= mem_b[addr];
        end
    end
endmodule