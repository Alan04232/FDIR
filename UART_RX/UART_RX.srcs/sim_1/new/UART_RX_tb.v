`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.09.2026 09:38:25
// Design Name: 
// Module Name: UART_RX_tb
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

module uart_rx_tb;

    // --------------------------------
    // Parameters
    // --------------------------------
    parameter CLK_FREQ  = 100_000_000;
    parameter BAUD_RATE = 9600;

    // --------------------------------
    // Testbench signals
    // --------------------------------
    reg clk;
    reg rst;
    reg rx;

    wire [7:0] rx_data;
    wire       rx_valid;


    // --------------------------------
    // Instantiate UART RX
    // --------------------------------
    uart_rx #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) uut (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .rx_data(rx_data),
        .rx_valid(rx_valid)
    );


    // --------------------------------
    // Generate 100 MHz clock
    // 10 ns period
    // --------------------------------
    always #5 clk = ~clk;


    // --------------------------------
    // UART bit task
    // --------------------------------
    task uart_bit;
        input bit_value;

        begin
            rx = bit_value;

            // 9600 baud
            // Bit time = 1 / 9600
            // ≈ 104.167 us
            #104167;
        end
    endtask


    // --------------------------------
    // Send one UART byte
    // 8N1
    // --------------------------------
    task send_uart_byte;
        input [7:0] data;

        begin

            // Start bit
            uart_bit(1'b0);

            // Data bits - LSB first
            uart_bit(data[0]);
            uart_bit(data[1]);
            uart_bit(data[2]);
            uart_bit(data[3]);
            uart_bit(data[4]);
            uart_bit(data[5]);
            uart_bit(data[6]);
            uart_bit(data[7]);

            // Stop bit
            uart_bit(1'b1);

            // Return to idle
            rx = 1'b1;
        end
    endtask


    // --------------------------------
    // Test
    // --------------------------------
    initial begin

        // Initial values
        clk = 1'b0;
        rst = 1'b1;
        rx  = 1'b1;       // UART idle = HIGH

        // Reset
        #100;

        rst = 1'b0;

        // Wait
        #1000;

        // Send ASCII 'A'
        // 0x41 = 01000001
        send_uart_byte(8'h41);

        // Wait for RX to finish
        #200000;

        // Send another byte
        // 0x55 = 01010101
        send_uart_byte(8'h55);

        #200000;

        // Finish simulation
        $finish;
    end


    // --------------------------------
    // Monitor received data
    // --------------------------------
    always @(posedge clk) begin

        if (rx_valid) begin

            $display(
                "Time = %0t ns | RX Data = %h | ASCII = %c",
                $time,
                rx_data,
                rx_data
            );

        end

    end

endmodule
