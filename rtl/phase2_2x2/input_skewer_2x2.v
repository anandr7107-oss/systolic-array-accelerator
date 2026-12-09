module input_skewer_2x2 #(
    parameter DATA_WIDTH = 8
)(
    input  wire                  clk,
    input  wire                  rst,
    input  wire [DATA_WIDTH-1:0] in_0,
    input  wire [DATA_WIDTH-1:0] in_1,
    output wire [DATA_WIDTH-1:0] out_0,
    output reg  [DATA_WIDTH-1:0] out_1
);
    // Lane 0 passes straight through (0-cycle delay)
    assign out_0 = in_0;

    // Lane 1 passes through 1 flip-flop (1-cycle delay)
    always @(posedge clk) begin
        if (rst)
            out_1 <= {DATA_WIDTH{1'b0}};
        else
            out_1 <= in_1;
    end
endmodule