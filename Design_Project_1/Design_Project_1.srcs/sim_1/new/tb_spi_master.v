`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/17/2026 11:08:19 PM
// Design Name: 
// Module Name: tb_spi_master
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


module tb_spi_master();
    reg sys_clk;
    reg sys_rst_n;
    reg spi_en;
    reg [7:0] clk_div;
    reg start;
    reg [15:0] tx_data;
    reg miso;
    
    wire cs_n;
    wire sclk;
    wire mosi;
    wire [15:0] rx_data;
    wire busy;
    wire done;
    
    reg [15:0] expected_rx;
    integer errors; //to see how many errors 
    integer bit_index;
    
    spi_master dut (
        .sys_clk  (sys_clk),
        .sys_rst_n(sys_rst_n),
        .spi_en   (spi_en),
        .clk_div  (clk_div),
        .start    (start),
        .tx_data  (tx_data),
        .miso     (miso),
        .cs_n     (cs_n),
        .sclk     (sclk),
        .mosi     (mosi),
        .rx_data  (rx_data),
        .busy     (busy),
        .done     (done)
    );
    
    initial sys_clk = 1'b0;
    always #10 sys_clk = ~sys_clk;
    initial begin

        errors     = 0;
        sys_rst_n  = 1'b0;
        spi_en     = 1'b0;
        clk_div    = 8'd2;
        start      = 1'b0;
        tx_data    = 16'h0000;
        miso       = 1'b0;
        expected_rx = 16'h1940;

        // Test 1: Assert reset for 5 clk cycles
        repeat (5) begin
            @(posedge sys_clk);
            #1;

            if (cs_n !== 1'b1 || sclk !== 1'b1 || busy !== 1'b0 || mosi !== 1'b0) begin
                $display("Test 1 FAIL: reset outputs incorrect");
                errors = errors + 1;
            end
        end

        // Release reset
        sys_rst_n = 1'b1;

        @(posedge sys_clk);
        #1;
        if (cs_n === 1'b1 && sclk === 1'b1 && busy === 1'b0 && mosi === 1'b0)
            $display("Test 1 PASS: reset successful");
        else begin
            $display("Test 1 FAIL: outputs incorrect after reset");
            errors = errors + 1;
        end
// Test 2
        spi_en  = 1'b1;
        tx_data = 16'hA5C3;
        start = 1'b1;

        @(posedge sys_clk);
        #1;
        start = 1'b0;

        if (busy === 1'b1)
            $display("Test 2 PASS: busy asserted.");
        else begin
            $display("Test 2 FAIL: busy did not assert.");
            errors = errors + 1;
        end

        //verify cs_n asserts before first SCLK falling edge
        @(posedge sys_clk);
        #1;

        if (cs_n === 1'b0)
            $display("Test 2 PASS: cs_n asserted before SCLK.");
        else begin
            $display("Test 2 FAIL: cs_n did not assert.");
            errors = errors + 1;
        end
//Test 3
 //obesrve a complete 16-bit transfer
        for (bit_index = 15; bit_index >= 0; bit_index = bit_index - 1) begin
            // MOSI changes on falling SCLK edge
            @(negedge sclk);
            #1;

            if (mosi !== tx_data[bit_index]) begin
                $display("Test 2 FAIL: MOSI bit %0d incorrect", bit_index);
                errors = errors + 1;
            end
            
            else
                $display("Test 2 PASS: MOSI bit %0d = %b",bit_index, mosi);

            // PMOD changes MISO on falling edge
            miso = expected_rx[bit_index];

            @(posedge sclk);
            #1;

            if (mosi !== tx_data[bit_index]) begin
                $display("Test 2 FAIL: MOSI changed before sampling");
                errors = errors + 1;
            end
        end

        // After done pulses, verify that rx_data = 16'h1940
        wait (done === 1'b1);
        #1;

        if (rx_data === expected_rx)
            $display("Test 3 PASS: rx_data = 0x%h", rx_data);
        else begin
            $display("Test 3 FAIL: rx_data = 0x%h", rx_data);
            errors = errors + 1;
        end

        // Return to IDLE
        @(posedge sys_clk);
        #1;

        if (busy === 1'b0 && cs_n === 1'b1 && sclk === 1'b1)
            $display("Test 3 PASS: transfer completed");
        else begin
            $display("Test 3 FAIL: transfer did not return to IDLE");
            errors = errors + 1;
        end

// Test 4: assert the start signal while busy is high
        tx_data = 16'hA5C3;
        start   = 1'b1;

        @(posedge sys_clk);
        #1;
        start = 1'b0;
        @(posedge sys_clk);
        #1;

        if (busy === 1'b1 && cs_n === 1'b0)
            $display("Test 4 PASS: second transfer started normally");
        else begin
            $display("Test 4 FAIL: second transfer did not start");
            errors = errors + 1;
        end

        // Assert another start while already busy to ensure no second transfer begins
        start = 1'b1;

        @(posedge sys_clk);
        #1;

        start = 1'b0;

        if (busy === 1'b1 && cs_n === 1'b0)
            $display("Test 4 PASS: start request ignored while busy");
        else begin
            $display("Test 4 FAIL: transfer was affected while busy");
            errors = errors + 1;
        end

        // Complete the original transfer
        for (bit_index = 15; bit_index >= 0; bit_index = bit_index - 1) begin
            @(negedge sclk);
            #1;

            miso = expected_rx[bit_index];

            @(posedge sclk);
            #1;
        end

        wait (done === 1'b1);
        #1;

        if (done === 1'b1)
            $display("Test 4 PASS: original transfer completed");
        else begin
            $display("Test 4 FAIL: original transfer did not complete");
            errors = errors + 1;
        end

        @(posedge sys_clk);
        #1;

        if (busy === 1'b0 && cs_n === 1'b1)
            $display("Test 4 PASS: no second transfer was queued");
        else begin
            $display("Test 4 FAIL: second transfer was queued");
            errors = errors + 1;
        end
// Test 5: two back-to-back transfers with an idle period of at least 5 clk cycles
        repeat (5) begin
            @(posedge sys_clk);
            #1;

            if (cs_n !== 1'b1 || sclk !== 1'b1 || busy !== 1'b0) begin
                $display("Test 5 FAIL: outputs incorrect during idle");
                errors = errors + 1;
            end
        end

        $display("Test 5 PASS: idle period was at least 5 cycles");

        // Start another transfer after idle period
        tx_data = 16'hA5C3;
        start   = 1'b1;

        @(posedge sys_clk);
        #1;

        start = 1'b0;

        for (bit_index = 15; bit_index >= 0; bit_index = bit_index - 1) begin

            @(negedge sclk);
            #1;

            miso = expected_rx[bit_index];

            @(posedge sclk);
            #1;
        end

        wait (done === 1'b1);
        #1;

        @(posedge sys_clk);
        #1;

        if (busy === 1'b0 && cs_n === 1'b1)
            $display("Test 5 PASS: second transfer completed");
        else begin
            $display("Test 5 FAIL: second transfer did not complete");
            errors = errors + 1;
        end

//Test 6: deassert spi_en=0 and pulse start 

        spi_en = 1'b0;
        start  = 1'b1;

        @(posedge sys_clk);
        #1;

        start = 1'b0;

        if (busy === 1'b0 && cs_n === 1'b1 && sclk === 1'b1) begin

            $display("Test 6 PASS: transfer did not start");
        end
        else begin
            $display("Test 6 FAIL: transfer started with spi_en = 0");
            errors = errors + 1;
        end


        if (errors == 0)
            $display("SPI MASTER TESTS PASSED");
        else
            $display("SPI MASTER TESTS FAILED: %0d error(s)", errors);

        $finish;

    end
    
endmodule
