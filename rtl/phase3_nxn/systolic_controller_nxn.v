module systolic_controller_nxn #(
    parameter N = 4
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    output reg        clear,
    output reg        feed_zero,
    output reg  [7:0] mem_addr,
    output reg        done
);
    localparam IDLE = 2'b00,
               RUN  = 2'b01,
               DONE = 2'b10;

    // 1 cycle BRAM read latency + (3*N - 2) active array cycles = 3*N - 1 cycles
    localparam [7:0] TOTAL_RUN_CYCLES = 3*N - 1;

    reg [1:0] state;
    reg [7:0] cycle_cnt;

    always @(posedge clk) begin
        if (rst) begin
            state     <= IDLE;
            clear     <= 1'b1;
            feed_zero <= 1'b1;
            mem_addr  <= 8'd0;
            cycle_cnt <= 8'd0;
            done      <= 1'b0;
        end else begin
            case (state)
                IDLE: begin
                    clear     <= 1'b1;
                    feed_zero <= 1'b1;
                    mem_addr  <= 8'd0;
                    cycle_cnt <= 8'd0;
                    done      <= 1'b0;
                    if (start) begin
                        clear     <= 1'b0;
                        feed_zero <= 1'b0; // Enable BRAM read for addr 0
                        mem_addr  <= 8'd0;
                        state     <= RUN;
                    end
                end

                RUN: begin
                    clear <= 1'b0;
                    if (cycle_cnt < N - 1) begin
                        mem_addr  <= cycle_cnt + 8'd1;
                        feed_zero <= 1'b0;
                    end else begin
                        feed_zero <= 1'b1;
                    end

                    if (cycle_cnt == TOTAL_RUN_CYCLES - 1) begin
                        state <= DONE;
                        done  <= 1'b1;
                    end else begin
                        cycle_cnt <= cycle_cnt + 8'd1;
                    end
                end

                DONE: begin
                    feed_zero <= 1'b1;
                    done      <= 1'b1;
                    if (!start)
                        state <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule 