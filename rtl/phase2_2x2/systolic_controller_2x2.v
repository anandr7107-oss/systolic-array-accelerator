module systolic_controller_2x2 (
    input  wire clk,
    input  wire rst,
    input  wire start,
    output reg  clear,
    output reg  feed_zero,
    output reg  mem_addr,
    output reg  done
);
    localparam IDLE = 2'b00,
               RUN  = 2'b01,
               DONE = 2'b10;

    reg [1:0] state;
    reg [2:0] cycle_cnt;

    always @(posedge clk) begin
        if (rst) begin
            state     <= IDLE;
            clear     <= 1'b1;
            feed_zero <= 1'b1;
            mem_addr  <= 1'b0;
            cycle_cnt <= 3'd0;
            done      <= 1'b0;
        end else begin
            case (state)
                IDLE: begin
                    clear     <= 1'b1;
                    feed_zero <= 1'b1;
                    mem_addr  <= 1'b0;
                    cycle_cnt <= 3'd0;
                    done      <= 1'b0;
                    if (start) begin
                        clear     <= 1'b0;
                        feed_zero <= 1'b0; // Enable BRAM read for addr 0
                        mem_addr  <= 1'b0;
                        state     <= RUN;
                    end
                end

                RUN: begin
                    clear <= 1'b0;
                    // Cycle 0: addr 0 is being read -> set up addr 1 for next tick
                    if (cycle_cnt == 3'd0) begin
                        mem_addr  <= 1'b1;
                        feed_zero <= 1'b0;
                    end else begin
                        // Cycles 1..4: addr 1 already read -> feed zeros to flush wave
                        feed_zero <= 1'b1;
                    end

                    // 1 BRAM read latency + 4 active array cycles = 5 cycles total
                    if (cycle_cnt == 3'd4) begin
                        state <= DONE;
                        done  <= 1'b1;
                    end else begin
                        cycle_cnt <= cycle_cnt + 3'd1;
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