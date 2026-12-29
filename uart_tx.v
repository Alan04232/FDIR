
module uart_tx #(
    parameter CLKS_PER_BIT = 10416
)(
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] tx_data,
    input  wire       tx_start,
    output reg        tx,
    output reg        tx_busy
);

    localparam IDLE  = 2'd0;
    localparam START = 2'd1;
    localparam DATA  = 2'd2;
    localparam STOP  = 2'd3;

    reg [1:0]  state;
    reg [31:0] clk_count;
    reg [2:0]  bit_index;
    reg [7:0]  tx_buffer;

    always @(posedge clk) begin
        if (rst) begin
            state     <= IDLE;
            clk_count <= 0;
            bit_index <= 0;
            tx_buffer <= 0;
            tx        <= 1;
            tx_busy   <= 0;
        end else begin

            case (state)

                IDLE: begin
                    tx        <= 1;
                    tx_busy   <= 0;
                    clk_count <= 0;
                    bit_index <= 0;

                    if (tx_start) begin
                        tx_buffer <= tx_data;
                        tx_busy   <= 1;
                        tx        <= 0;
                        state     <= START;
                    end
                end

                START: begin
                    if (clk_count ==
                        CLKS_PER_BIT - 1) begin

                        clk_count <= 0;
                        tx <= tx_buffer[0];
                        state <= DATA;

                    end else
                        clk_count <= clk_count + 1;
                end

                DATA: begin
                    if (clk_count ==
                        CLKS_PER_BIT - 1) begin

                        clk_count <= 0;

                        if (bit_index == 7) begin
                            tx <= 1;
                            state <= STOP;
                        end else begin
                            bit_index <= bit_index + 1;
                            tx <= tx_buffer[bit_index + 1];
                        end

                    end else
                        clk_count <= clk_count + 1;
                end

                STOP: begin
                    if (clk_count ==
                        CLKS_PER_BIT - 1) begin

                        clk_count <= 0;
                        tx_busy <= 0;
                        state <= IDLE;

                    end else
                        clk_count <= clk_count + 1;
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule
