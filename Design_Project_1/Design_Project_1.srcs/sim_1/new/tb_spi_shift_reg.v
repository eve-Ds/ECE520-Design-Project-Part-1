`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/17/2026 04:20:20 PM
// Design Name: 
// Module Name: tb_spi_shift_reg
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


module tb_spi_shift_reg();
    reg sys_clk;
    reg sys_rst_n;
    reg fall_en;
    reg rise_en;
    reg load;
    reg [15:0] tx_data;
    reg  miso;
    reg latch_rx;
    reg [15:0] expected_tx_data;
    
    wire mosi;
    wire [15:0] rx_data;
    
    integer i;
    
    spi_shift_reg dut(
        .sys_clk  (sys_clk),
        .sys_rst_n(sys_rst_n),
        .fall_en  (fall_en),
        .rise_en  (rise_en),
        .load     (load),
        .latch_rx (latch_rx),
        .tx_data (tx_data),
        .miso    (miso),
        .mosi    (mosi),
        .rx_data (rx_data) 
    );
    integer i;
    
    initial sys_clk = 1'b0;
    always #10 sys_clk = ~sys_clk;
    
    initial begin
        expected_tx_data = 16'hA5C3;
        sys_rst_n = 1'b0;
        fall_en   = 1'b0;
        rise_en   = 1'b0;
        load      = 1'b0;
        latch_rx  = 1'b0;
        tx_data   = 16'h0000;
        miso      = 1'b0;
        
// Test case 1: Assert reset for 5 clock cycles
    repeat(5) begin
        @(posedge sys_clk);
        #1;
        
        if (mosi !== 1'b0 || rx_data !== 16'h0000)
            $display("Test 1: FAIL did not reset.");
        else
            $display("Test 1: PASS mosi = 0 and rx_data = 0x0000 after release");
        end
        
        sys_rst_n = 1'b1; //release reset
        //check values after release
        @(posedge sys_clk);
        #1;
        
        if (mosi == 1'b0 && rx_data === 16'h0000)
            $display("Test 1: PASS outputs remain 0 after release.");
        else
            $display("Test 1: FAIL incorrect output");
            
//Test Case 2: Load tx_data by asserting load for one clk cycle
        //apply 16 alternating fall_en/rise_en pulse pairs
       
        //Loading tx_data
        tx_data = 16'hA5C3;
        load = 1'b1;
        @(posedge sys_clk);
        #1
        load = 1'b0;
        //apply 16 alternating fall_en/rise_en pulse pairs 
        //0xA5C3 is 1010_0101_1100_0011
        
        for (i = 0; i<16; i = i +1) begin
            //falling-edge
            fall_en = 1'b1;
            rise_en = 1'b0;
            
            @(posedge sys_clk);
            #1;
            
            //verify that the value of mosi at each rise_en pulse matches the bits, MSB first
             if (mosi !== expected_tx_data[15-i])
                $display("Test 2 FAIL: MOSI bit %0d is incorrect", i);
            else
                $display("Test 2 PASS: MOSI bit %0d = %b",i, mosi);

            // Rising-edge event
            fall_en = 1'b0;
            rise_en = 1'b1;

            // First 8 MISO bits are 1
            // Last 8 MISO bits are 0
            if (i < 8)
                miso = 1'b1;
            else
                miso = 1'b0;

            @(posedge sys_clk);
            #1;

            // MOSI hold its value during rise_en
            if (mosi !== expected_tx_data[15-i])
                $display("Test 2 FAIL: MOSI changed during rise_en");

            rise_en = 1'b0;
        end
        //Test 3: miso = 1 on first 8 rise_en pulses and miso = 0 on remanining
        // 8 rise_en pulses. Asser latch_rx and verify that rx_data = 0xFF00
        latch_rx = 1'b1;

        @(posedge sys_clk);
        #1;

        latch_rx = 1'b0;

        if (rx_data === 16'hFF00)
            $display("Test 3 PASS: rx_data = 0x%h", rx_data);
        else
            $display("Test 3 FAIL: rx_data = 0x%h, expected 0xFF00", rx_data);
        $finish;

    end
endmodule
