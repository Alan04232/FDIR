
module uart_rx #(
    parameter CLKS_PER_BIT = 10416
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       rx,
    output reg  [7:0] rx_data,
    output reg        rx_done
);

    localparam IDLE  = 2'd0;
    localparam START = 2'd1;
    localparam DATA  = 2'd2;
    localparam STOP  = 2'd3;

    reg [1:0]  state;
    reg [31:0] clk_count;
    reg [2:0]  bit_index;
    reg [7:0]  rx_buffer;

    // Synchronize asynchronous UART input
    (* ASYNC_REG = "TRUE" *) reg rx_meta;
    (* ASYNC_REG = "TRUE" *) reg rx_sync;

    always @(posedge clk) begin
        if (rst) begin
            rx_meta <= 1'b1;
            rx_sync <= 1'b1;
        end else begin
            rx_meta <= rx;
            rx_sync <= rx_meta;
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            state     <= IDLE;
            clk_count <= 0;
            bit_index <= 0;
            rx_buffer <= 0;
            rx_data   <= 0;
            rx_done   <= 0;
        end else begin
            rx_done <= 0;

            case (state)

                IDLE: begin
                    clk_count <= 0;
                    bit_index <= 0;

                    if (rx_sync == 0)
                        state <= START;
                end

                START: begin
                    // Check middle of start bit
                    if (clk_count ==
                        (CLKS_PER_BIT / 2) - 1) begin

                        clk_count <= 0;

                        if (rx_sync == 0)
                            state <= DATA;
                        else
                            state <= IDLE;

                    end else
                        clk_count <= clk_count + 1;
                end

                DATA: begin
                    if (clk_count ==
                        CLKS_PER_BIT - 1) begin

                        clk_count <= 0;

                        rx_buffer[bit_index] <= rx_sync;

                        if (bit_index == 7) begin
                            bit_index <= 0;
                            state <= STOP;
                        end else
                            bit_index <= bit_index + 1;

                    end else
                        clk_count <= clk_count + 1;
                end

                STOP: begin
                    if (clk_count ==
                        CLKS_PER_BIT - 1) begin

                        clk_count <= 0;

                        // Accept only a valid stop bit
                        if (rx_sync == 1) begin
                            rx_data <= rx_buffer;
                            rx_done <= 1;
                        end

                        state <= IDLE;

                    end else
                        clk_count <= clk_count + 1;
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule
