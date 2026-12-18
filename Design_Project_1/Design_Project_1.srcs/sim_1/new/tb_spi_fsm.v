`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/17/2026 07:25:59 PM
// Design Name: 
// Module Name: tb_spi_fsm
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


module tb_spi_fsm();
    reg sys_clk;
    reg sys_rst_n;
    reg spi_en;
    reg start;
    reg fall_en; 
    reg rise_en;
    
    wire sclk;
    wire clk_div_en; 
    wire load;
    wire latch_rx;
    wire assert_cs;
    wire deassert_cs;
    wire busy;
    wire done; 
    
    integer i;
    
    spi_fsm dut (
        .sys_clk    (sys_clk),
        .sys_rst_n  (sys_rst_n),
        .spi_en     (spi_en),
        .start      (start),
        .fall_en    (fall_en),
        .rise_en    (rise_en),
        
        .sclk       (sclk),
        .clk_div_en (clk_div_en),
        .load       (load),
        .latch_rx   (latch_rx),
        .assert_cs  (assert_cs),
        .deassert_cs(deassert_cs),
        .busy       (busy),
        .done       (done)
    );
    
    initial sys_clk = 1'b0;
    always #10 sys_clk = ~sys_clk;
    
    initial begin
        sys_rst_n = 1'b0;
        spi_en    = 1'b0;
        start     = 1'b0;
        fall_en   = 1'b0;
        rise_en   = 1'b0;
        
   //TEST case 1: assert for 5 clock cycles 
    repeat(5) begin
        @(posedge sys_clk);
        #1;
        
        if(sclk !== 1'b1 || busy !== 1'b0 || done !== 1'b0)
            $display("Test 1 FAIL reset outputs incorrect");
        else
            $display("Test 1 PASS reset outputs correct");
        end
        
        //release 
        sys_rst_n = 1'b1;
        
        @(posedge sys_clk);
        #1;
        
        if(sclk === 1'b1 && busy === 1'b0 && done === 1'b0)
           $display("Test 1 PASS reset correct");
        else
            $display("Test 1 FAIL reset outputs incorrect");
        
        // TEST Case 2: spi_en = 1 and assert the start signal for one clock cycle
        spi_en = 1'b1;
        start  = 1'b1;

        @(posedge sys_clk);
        #1;

        start = 1'b0;

        if (busy === 1'b1)
            $display("Test 2 PASS busy asserted");
        else
            $display("Test 2 FAIL busy not asserted");

        if (load === 1'b1)
            $display("Test 2 PASS load asserted");
        else
            $display("Test 2 FAIL load not asserted");

        if (assert_cs === 1'b1)
            $display("Test 2 PASS assert_cs asserted");
        else
            $display("Test 2 FAIL assert_cs not asserted");

        if (clk_div_en === 1'b1)
            $display("Test 2 PASS clock divider enabled");
        else
            $display("Test 2 FAIL clock divider not enabled");

        // load and assert_cs should be one cycle pulses
        @(posedge sys_clk);
        #1;

        if (load === 1'b0 && assert_cs === 1'b0)
            $display("Test 2 PASS: load and assert_cs are one-cycle pulses");
        else
            $display("Test 2 FAIL: load or assert_cs lasted too long");
        
        //Test Case 3: check if FSM enters DONE state after 16 rise_en
        for (i = 0; i < 16; i = i + 1) begin
            fall_en = 1'b1;
            rise_en = 1'b0;
            
            @(posedge sys_clk);
            #1;
            
            if (sclk === 1'b0)
                $display("TEST 3 Pulse %0d PASS sclk went low", i + 1);
            else
                $display("TEST 3 Pulse %0d FAIL sclk did not go low", i + 1);
            fall_en = 1'b0;
            
            rise_en = 1'b1;
            
            @(posedge sys_clk);
            #1;
            
            if (sclk === 1'b1)
                $display("Pulse %0d PASS sclk went high", i +1);
            else 
                $display("Pulse %0d FAIL sclk did not go high", i + 1);
            
            if(i < 15) begin
                if (latch_rx === 1'b0)
                    $display("Pulse %0d PASS latch_rx remains low", i + 1);
                else
                    $display("Pulse %0d FAIL latch_rx asserted too early", i + 1);
                end
                else begin
                    if (latch_rx === 1'b1)
                        $display("Pulse 16 pass latch_rx asserted");
                     else
                        $display("Pulse 16 FAIL: latch_rx was not asserted");
                   end
                   
                rise_en = 1'b0;
               end
               
//DONE state
        @(posedge sys_clk);
            #1;
            
        if (done === 1'b1)
            $display("Test 3 PASS: done asserted");
        else
            $display("Test 3 FAIL: done not asserted");

        if (deassert_cs === 1'b1)
            $display("Test 3 PASS: deassert_cs asserted");
        else
            $display("Test 3 FAIL: deassert_cs not asserted");

        if (sclk === 1'b1)
            $display("Test 3 PASS: sclk is high in DONE");
        else
            $display("Test 3 FAIL: sclk is not high in DONE");
        if (latch_rx === 1'b0)
            $display("Test 3 PASS: latch_rx was a one-cycle pulse");
        else
            $display("Test 3 FAIL: latch_rx lasted too long");

        // The FSM returns to IDLE on the next clock cycle
        @(posedge sys_clk);
        #1;

        if (busy === 1'b0)
            $display("Test 3 PASS: busy deasserted after DONE");
        else
            $display("Test 3 FAIL: busy did not deassert");

        if (done === 1'b0 && deassert_cs === 1'b0)
            $display("Test 3 PASS: done is one-cycle pulse");
        else
            $display("Test 3 FAIL: done lasted too long");
                    
// Test Case 4: start signal while busy signal is high
        start = 1'b1;
        spi_en = 1'b1;
        
        @(posedge sys_clk);
        #1;
        
        start = 1'b0;
        
        if (busy === 1'b1)
            $display("Test 4 PASS transfer started normally.");
        else 
            $display("Test 4 FAIL transfer did not start.");
            
        //assert start while busy
        start = 1'b1;
        
        @(posedge sys_clk);
        #1;
        start = 1'b0;
        
        if (busy === 1'b1 && load === 1'b0 && assert_cs === 1'b0)
            $display("Test 4 PASS start request ignored while busy.");
        else 
            $display("Test 4 FAIL transfer started while busy");
            
        for (i = 0; i < 16; i = i+1) begin
            fall_en = 1'b1;
            rise_en = 1'b0;
            
            @(posedge sys_clk);
            #1;
            fall_en = 1'b0;
            rise_en = 1'b1;
            
            @(posedge sys_clk);
            #1;
            rise_en = 1'b0;
          end
          
          //DONE state 
          @(posedge sys_clk);
          #1;
          if (done === 1'b1 && deassert_cs === 1'b1 && sclk === 1'b1)
            $display("Test Pass transfer complete.");
          else 
            $display("Test FAIL transfer not complete.");
            
          @(posedge sys_clk);
          #1;
          
          if(busy === 1'b0 && done === 1'b0 && deassert_cs === 1'b0 &&
            load === 1'b0 && assert_cs === 1'b0)
                $display("Test 4 Pass no transfer was queued");
          else 
                $display("Test 4 FAIL second transger was queued.");
        $finish;
       end
endmodule
