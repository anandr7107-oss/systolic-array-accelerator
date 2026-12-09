module matrix_bram_2x2 #(
    parameter DATA_WIDTH = 8
)(
    input  wire                  clk,
    input  wire                  addr,      // 0 = first slice, 1 = second slice
    input  wire                  feed_zero, // 1 = output zeros during flush cycles
    output reg  [DATA_WIDTH-1:0] a0_out,
    output reg  [DATA_WIDTH-1:0] a1_out,
    output reg  [DATA_WIDTH-1:0] b0_out,
    output reg  [DATA_WIDTH-1:0] b1_out
);
    // Synthesizes into on-chip memory storing 2 slices of 16 bits each
    (* ram_style = "block" *) reg [2*DATA_WIDTH-1:0] mem_a [0:1];
    (* ram_style = "block" *) reg [2*DATA_WIDTH-1:0] mem_b [0:1];

    initial begin
        // Matrix A columns: Slice 0 = {A10=3, A00=1}, Slice 1 = {A11=4, A01=2}
        mem_a[0] = {8'd3, 8'd1};
        mem_a[1] = {8'd4, 8'd2};

        // Matrix B rows:    Slice 0 = {B01=6, B00=5}, Slice 1 = {B11=8, B10=7}
        mem_b[0] = {8'd6, 8'd5};
        mem_b[1] = {8'd8, 8'd7};
    end

    always @(posedge clk) begin
        if (feed_zero) begin
            a0_out <= 8'd0;
            a1_out <= 8'd0;
            b0_out <= 8'd0;
            b1_out <= 8'd0;
        end else begin
            {a1_out, a0_out} <= mem_a[addr];
            {b1_out, b0_out} <= mem_b[addr];
        end
    end
endmodule