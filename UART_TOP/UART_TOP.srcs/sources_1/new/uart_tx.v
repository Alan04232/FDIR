`timescale 1ns / 1ps

module uart_tx #(
    parameter CLK_FREQ  = 100_000_000,  // 100 MHz FPGA clock
    parameter BAUD_RATE = 9600
)(
    input        clk,
    input        rst,

    input        tx_start,       // Start transmission
    input  [7:0]  tx_data,        // 8-bit data

    output reg   tx,              // UART TX output
    output reg   tx_busy          // 1 while transmitting
);

    // Number of clock cycles for one UART bit
    localparam CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    // Counters
    reg [13:0] baud_count;
    reg [3:0]  bit_index;

    // 10-bit UART frame
    // [9] = Stop bit
    // [8:1] = 8 data bits
    // [0] = Start bit
    reg [9:0] tx_frame;


    always @(posedge clk) begin

        // Reset
        if (rst) begin
            tx        <= 1'b1;
            tx_busy   <= 1'b0;
            baud_count <= 14'd0;
            bit_index  <= 4'd0;
            tx_frame   <= 10'b1111111111;
        end

        // Normal operation
        else begin

            // --------------------------------
            // Start a new transmission
            // --------------------------------
            if (tx_start && !tx_busy) begin

                // UART frame:
                // Stop + Data + Start
                //
                // Example:
                // tx_data = 01000001
                //
                // frame = 1 01000001 0

                tx_frame <= {1'b1, tx_data, 1'b0};

                tx_busy <= 1'b1;

                baud_count <= 14'd0;
                bit_index  <= 4'd0;

                // Start bit
                tx <= 1'b0;
            end


            // --------------------------------
            // Transmission is in progress
            // --------------------------------
            else if (tx_busy) begin

                // Wait for one UART bit time
                if (baud_count == CLKS_PER_BIT - 1) begin

                    baud_count <= 14'd0;

                    // More bits remaining
                    if (bit_index < 9) begin

                        bit_index <= bit_index + 1'b1;

                        // Send next bit
                        tx <= tx_frame[bit_index + 1'b1];

                    end

                    // Last bit finished
                    else begin

                        bit_index <= 4'd0;
                        tx_busy   <= 1'b0;

                        // UART idle state
                        tx <= 1'b1;
                    end
                end

                else begin
                    baud_count <= baud_count + 1'b1;
                end
            end

            // --------------------------------
            // UART idle
            // --------------------------------
            else begin
                tx <= 1'b1;
            end
        end
    end

endmodule