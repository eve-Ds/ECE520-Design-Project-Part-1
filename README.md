# ECE520-Design-Project-Part-1

## Overview
Students will design and verify a general-purpose SPI master in Verilog. The design will operate in SPI Mode 3 and support configurable clock division and 16-bit full-duplex transfers. 

## Design Summary
Four submodules were created, each with its testbenches. Each module was developed and tested individually to verify that it produced the expected outputs.

## Verification and Results
A testbench was created and simulated for each submodule. I compared the simulation results to the given design requirements. 

<img width="1388" height="393.5" alt="image" src="https://github.com/user-attachments/assets/9333d540-6d5c-401e-bfca-2cab74f52449" />
The spi_clk_div simulation shows when the reset is released clk_div changes to 0 and the fall_en and rise_en pule alternately. When clk_div = 0, they pulse on snsecutive sys_clk cycles. 

<img width="1385" height="670" alt="image" src="https://github.com/user-attachments/assets/37832a84-f8f2-422e-bc8c-0b2faf4395b2" />
The FSM simulation shows a transfer when start is asserted and spi_en is enabled. While it is transferring, busy is high and the sclk edge enables the bit counter. 

<img width="2824" height="1738" alt="Screenshot 2026-12-17 005024" src="https://github.com/user-attachments/assets/0cfe20f3-f81d-4c2e-8b87-1322f1280c42" />


