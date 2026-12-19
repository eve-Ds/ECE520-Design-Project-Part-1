# ECE520-Design-Project-Part-1

## Overview
Students will design and verify a general-purpose SPI master in Verilog. The design will operate in SPI Mode 3 (CPOL = 1, CPHA = 1) and supports configurable clock division and 16-bit full-duplex transfers. 

## Design Summary
Four submodules were created, each with its testbenches. Each module was developed and tested individually to verify that it produced the expected outputs.

## Verification and Results
A testbench was created and simulated for each submodule. I compared the simulation results to the given design requirements. 

<img width="1388" height="393" alt="image" src="https://github.com/user-attachments/assets/9333d540-6d5c-401e-bfca-2cab74f52449" />
The spi_clk_div simulation shows when the reset is released clk_div changes to 0 and the fall_en and rise_en pule alternately. When clk_div = 0, they pulse on snsecutive sys_clk cycles. 

<img width="1421" height="837" alt="image" src="https://github.com/user-attachments/assets/800c718b-99af-43ca-8462-22eb73d280f8" />
The testbench for the spi_shift_reg asserted reset for 5 clock cycles and verifies that mosi=0 and rx_data = 0 after release. It also loaded in the tx_data and applied alternating fall_en/rise_en pulse pairs. 

<img width="1393" height="551" alt="image" src="https://github.com/user-attachments/assets/5bafe294-950a-416b-b14a-a397525c81b2" />
The simulation for the chip select verifies the module. 

<img width="692.5" height="335" alt="image" src="https://github.com/user-attachments/assets/37832a84-f8f2-422e-bc8c-0b2faf4395b2" />
The FSM simulation shows a transfer when start is asserted and spi_en is enabled. While it is transferring, busy is high and the sclk edge enables the bit counter. 

<img width="1397" height="828" alt="image" src="https://github.com/user-attachments/assets/4f191de3-33e9-42d0-8b79-0a285b6c68e4" />
The testbench for the spi master verified the complete integrated spi_master module. 



