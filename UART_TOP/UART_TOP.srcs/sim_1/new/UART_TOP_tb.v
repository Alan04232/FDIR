`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.09.2026 10:17:13
// Design Name: 
// Module Name: UART_TOP_tb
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

module uart_top_tb;

    // --------------------------------
    // Parameters
    // --------------------------------
    parameter CLK_FREQ  = 12_000_000;
    parameter BAUD_RATE = 9600;

    // UART bit time
    // 1 / 9600 = 104.167 us
    parameter BIT_TIME = 104167;


    // --------------------------------
    // Testbench signals
    // --------------------------------
    reg clk;
    reg rx;

    wire tx;


    // --------------------------------
    // Instantiate TOP module
    // --------------------------------
    uart_top #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) uut (
        .clk(clk),
        .rx(rx),
        .tx(tx)
    );


    // --------------------------------
    // 12 MHz clock
    // Period = 83.333 ns
    // --------------------------------
    initial begin
        clk = 1'b0;
        forever #41.666 clk = ~clk;
    end


    // --------------------------------
    // Send one UART bit
    // --------------------------------
    task uart_bit;
        input bit_value;

        begin
            rx = bit_value;
            #(BIT_TIME);
        end

    endtask


    // --------------------------------
    // Send one UART byte
    // 8N1 format
    // --------------------------------
    task send_uart_byte;
        input [7:0] data;

        begin

            // START BIT
            uart_bit(1'b0);

            // DATA BITS
            // UART sends LSB first
            uart_bit(data[0]);
            uart_bit(data[1]);
            uart_bit(data[2]);
            uart_bit(data[3]);
            uart_bit(data[4]);
            uart_bit(data[5]);
            uart_bit(data[6]);
            uart_bit(data[7]);

            // STOP BIT
            uart_bit(1'b1);

            // IDLE
            rx = 1'b1;

        end
    endtask


    // --------------------------------
    // Test sequence
    // --------------------------------
    initial begin

        // UART idle state
        rx = 1'b1;

        // Wait before transmission
        #1000;

        // --------------------------------
        // Send 'A'
        // 0x41 = 01000001
        // --------------------------------
        $display("Sending A...");
        send_uart_byte(8'h41);

        // Wait for echo
        #(BIT_TIME * 2);


        // --------------------------------
        // Send 'B'
        // 0x42 = 01000010
        // --------------------------------
        $display("Sending B...");
        send_uart_byte(8'h42);

        #(BIT_TIME * 2);


        // --------------------------------
        // Send '5'
        // 0x35 = 00110101
        // --------------------------------
        $display("Sending 5...");
        send_uart_byte(8'h35);

        #(BIT_TIME * 2);


        // --------------------------------
        // End simulation
        // --------------------------------
        $display("Simulation finished.");

        #100000;

        $finish;

    end


    // --------------------------------
    // Monitor TX output
    // --------------------------------
    initial begin

        $monitor(
            "Time = %0t ns | RX = %b | TX = %b",
            $time,
            rx,
            tx
        );

    end

endmodule