`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.09.2026 09:17:48
// Design Name: 
// Module Name: UART_RX
// Project Name: final year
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

module uart_rx #(
    parameter CLK_FREQ  = 100_000_000,  // 100 MHz FPGA clock
    parameter BAUD_RATE = 9600
)(
    input        clk,
    input        rst,

    input        rx,             // UART RX input

    output reg [7:0] rx_data,    // Received 8-bit data
    output reg       rx_valid    // 1 for one clock when data is received
);

    // Number of FPGA clock cycles for one UART bit
    localparam CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    // Counters
    reg [13:0] baud_count;
    reg [3:0]  bit_index;

    // Receiver states
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;

    // Temporary data storage
    reg [7:0] rx_buffer;


    always @(posedge clk) begin

        // --------------------------------
        // Reset
        // --------------------------------
        if (rst) begin
            rx_data   <= 8'd0;
            rx_valid  <= 1'b0;

            baud_count <= 14'd0;
            bit_index  <= 4'd0;

            rx_buffer <= 8'd0;

            state <= IDLE;
        end

        else begin

            // rx_valid should normally be 0
            rx_valid <= 1'b0;

            // --------------------------------
            // IDLE
            // --------------------------------
            if (state == IDLE) begin

                baud_count <= 14'd0;
                bit_index  <= 4'd0;

                // Start bit detected
                if (rx == 1'b0) begin
                    state <= START;
                end
            end


            // --------------------------------
            // START BIT
            // --------------------------------
            else if (state == START) begin

                // Wait half bit time
                if (baud_count == (CLKS_PER_BIT / 2) - 1) begin

                    baud_count <= 14'd0;

                    // Check whether RX is still LOW
                    if (rx == 1'b0) begin
                        state <= DATA;
                    end
                    else begin
                        // False start bit
                        state <= IDLE;
                    end
                end

                else begin
                    baud_count <= baud_count + 1'b1;
                end
            end


            // --------------------------------
            // DATA BITS
            // --------------------------------
            else if (state == DATA) begin

                // Wait one complete bit time
                if (baud_count == CLKS_PER_BIT - 1) begin

                    baud_count <= 14'd0;

                    // Store received bit
                    rx_buffer[bit_index] <= rx;

                    // 8 data bits received
                    if (bit_index == 7) begin
                        bit_index <= 4'd0;
                        state <= STOP;
                    end

                    else begin
                        bit_index <= bit_index + 1'b1;
                    end
                end

                else begin
                    baud_count <= baud_count + 1'b1;
                end
            end


            // --------------------------------
            // STOP BIT
            // --------------------------------
            else if (state == STOP) begin

                if (baud_count == CLKS_PER_BIT - 1) begin

                    baud_count <= 14'd0;

                    // Stop bit should be HIGH
                    if (rx == 1'b1) begin

                        // Data received successfully
                        rx_data  <= rx_buffer;
                        rx_valid <= 1'b1;
                    end

                    state <= IDLE;
                end

                else begin
                    baud_count <= baud_count + 1'b1;
                end
            end

        end
    end

endmodule