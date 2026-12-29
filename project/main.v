
module main #(
    parameter CLKS_PER_BIT = 10416
)(
    input  wire clk,
    input  wire rst,
    input  wire uart_rx_pin,
    output wire uart_tx_pin,
    output wire led
);

    wire [7:0] rx_data;
    wire rx_done;
    wire tx_busy;

    reg [7:0] tx_data;
    reg tx_start;

    reg [7:0] pending_data;
    reg pending_valid;

    // UART receiver instance
    uart_rx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) receiver (
        .clk(clk),
        .rst(rst),
        .rx(uart_rx_pin),
        .rx_data(rx_data),
        .rx_done(rx_done)
    );

    // UART transmitter instance
    uart_tx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) transmitter (
        .clk(clk),
        .rst(rst),
        .tx_data(tx_data),
        .tx_start(tx_start),
        .tx(uart_tx_pin),
        .tx_busy(tx_busy)
    );

    // UART echo controller
    always @(posedge clk) begin
        if (rst) begin
            tx_data       <= 0;
            tx_start      <= 0;
            pending_data  <= 0;
            pending_valid <= 0;
        end else begin
            tx_start <= 0;

            if (pending_valid &&
                !tx_busy && !tx_start) begin

                tx_data       <= pending_data;
                tx_start      <= 1;
                pending_valid <= 0;
            end

            if (rx_done) begin
                pending_data  <= rx_data;
                pending_valid <= 1;
            end
        end
    end

    // LED indicates UART transmission
    assign led = tx_busy;

endmodule
