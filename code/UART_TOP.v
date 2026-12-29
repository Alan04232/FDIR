//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.09.2026 10:14:03
// Design Name: 
// Module Name: UART_TOP
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns / 1ps

module uart_top #(
    parameter CLK_FREQ  = 12_000_000,  // Arty S7-25 clock
    parameter BAUD_RATE = 9600
)(
    input  wire       clk,
    input  wire       rx,
    output wire       tx
);

    // -----------------------------
    // RX signals
    // -----------------------------
    wire [7:0] rx_data;
    wire       rx_valid;


    // -----------------------------
    // TX signals
    // -----------------------------
    reg  [7:0] tx_data;
    reg        tx_start;
    wire       tx_busy;


    // -----------------------------
    // UART RX
    // -----------------------------
    uart_rx #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) uart_rx_inst (
        .clk(clk),
        .rst(1'b0),
        .rx(rx),
        .rx_data(rx_data),
        .rx_valid(rx_valid)
    );


    // -----------------------------
    // UART TX
    // -----------------------------
    uart_tx #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) uart_tx_inst (
        .clk(clk),
        .rst(1'b0),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy)
    );


    // -----------------------------
    // UART ECHO LOGIC
    // -----------------------------
    always @(posedge clk) begin

        // Default
        tx_start <= 1'b0;

        // When RX receives a byte
        if (rx_valid && !tx_busy) begin

            // Copy received data to TX
            tx_data <= rx_data;

            // Start transmission
            tx_start <= 1'b1;

        end

    end

endmodule
