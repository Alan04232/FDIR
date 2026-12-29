
## 100 MHz system clock
set_property PACKAGE_PIN E3 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 -name sys_clk [get_ports clk]

## Reset button BTN0
set_property PACKAGE_PIN D9 [get_ports rst]
set_property IOSTANDARD LVCMOS33 [get_ports rst]

## UART RX - Pmod JA1
set_property PACKAGE_PIN G13 [get_ports uart_rx_pin]
set_property IOSTANDARD LVCMOS33 [get_ports uart_rx_pin]

## UART TX - Pmod JA2
set_property PACKAGE_PIN B11 [get_ports uart_tx_pin]
set_property IOSTANDARD LVCMOS33 [get_ports uart_tx_pin]

## Onboard LED
set_property PACKAGE_PIN H5 [get_ports led]
set_property IOSTANDARD LVCMOS33 [get_ports led]
