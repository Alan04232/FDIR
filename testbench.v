
`timescale 1ns / 1ps

module testbench;

    parameter CLKS_PER_BIT = 10416;
    parameter BIT_PERIOD = CLKS_PER_BIT * 10;

    reg clk = 0;
    reg rst = 1;
    reg uart_rx_pin = 1;

    wire uart_tx_pin;
    wire led;

    integer errors = 0;

    // 100 MHz clock
    always #5 clk = ~clk;

    main #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) dut (
        .clk(clk),
        .rst(rst),
        .uart_rx_pin(uart_rx_pin),
        .uart_tx_pin(uart_tx_pin),
        .led(led)
    );

    // Simulate ESP32 UART transmission
    task send_byte;
        input [7:0] data;
        integer i;

        begin
            uart_rx_pin = 0;
            #(BIT_PERIOD);

            for (i = 0; i < 8; i = i + 1) begin
                uart_rx_pin = data[i];
                #(BIT_PERIOD);
            end

            uart_rx_pin = 1;
            #(BIT_PERIOD);
        end
    endtask

    // Receive and verify FPGA transmission
    task check_byte;
        input [7:0] expected;
        reg [7:0] received;
        integer i;

        begin
            @(negedge uart_tx_pin);

            #(BIT_PERIOD + BIT_PERIOD/2);

            for (i = 0; i < 8; i = i + 1) begin
                received[i] = uart_tx_pin;
                #(BIT_PERIOD);
            end

            if (received == expected &&
                uart_tx_pin == 1) begin

                $display("PASS: Received %c", received);

            end else begin
                errors = errors + 1;
                $display("FAIL: Expected %h, Received %h",
                         expected, received);
            end
        end
    endtask

    initial begin

        $dumpfile("uart_echo.vcd");
        $dumpvars(0, testbench);

        #100;
        @(negedge clk);
        rst = 0;
        #100;

        fork

            begin
                send_byte("H");
                send_byte("E");
                send_byte("L");
                send_byte("L");
                send_byte("O");
            end

            begin
                check_byte("H");
                check_byte("E");
                check_byte("L");
                check_byte("L");
                check_byte("O");
            end

        join

        #(BIT_PERIOD * 2);

        if (errors == 0)
            $display("UART ECHO TEST PASSED");
        else
            $display("UART ECHO TEST FAILED");

        $finish;
    end

    // Simulation timeout
    initial begin
        #20000000;
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule
