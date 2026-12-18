`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/17/2026 01:30:23 PM
// Design Name: 
// Module Name: tb_spi_clk_div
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


module tb_spi_clk_div();
    reg sys_clk;       //50 MHz
    reg sys_rst_n;     //Active-low synchronous reset
    reg [7:0] clk_div; //8 bit 
    reg en;    
    
    wire fall_en;          
    wire rise_en;
    
    spi_clk_div dut(
        .sys_clk (sys_clk),
        .sys_rst_n(sys_rst_n),
        .clk_div(clk_div),
        .en (en),
        .fall_en (fall_en),
        .rise_en (rise_en)
    );
    
    initial sys_clk = 1'b0;
    always #10 sys_clk = ~sys_clk;
    
    initial begin
        sys_rst_n = 1'b0;
        clk_div = 8'd2;
        en = 1'b0;
        
//Test Case 1: Assert sys_rst_n = 0 for 5 clock cycles 
        repeat (5) begin @(posedge sys_clk);
        #1;
        
        if (fall_en !== 1'b0 || rise_en !== 1'b0)
            $display("Test 1: fall_en and rise_en were not cleared");
        else 
            $display(" Test 1: Passed fall_en and rise_en were cleared.");
        end 
        //Release reset
        sys_rst_n = 1'b1;
        
        //check if fall_en and rise_en are both 0 immediatley after reset
        @(posedge sys_clk);
        #1;
        if (fall_en !== 1'b0 || rise_en !== 1'b0)
            $display("Test 1: FAIL: Did not reset");
        else
            $display(" Test 1 PASS: fall_en and rise_en remain 0 after reset is released");
      
      // Test Case 2: set clk_div to 2 and assert en-1 
      //clk_div +1 = 3 clk cycles
      en = 1'b1;
      //no pulse first 2 cycles
      repeat (2) begin
        @(posedge sys_clk);
        #1;
        
        if (fall_en || rise_en)
            $display("Test 2: FAIL: pulse did not match time.");
       end
        
        @(posedge sys_clk);
        #1;
        
        if (fall_en == 1'b1 && rise_en == 1'b0)
            $display("Test 2: PASS: First pulse fall_en");
        else 
            $display("Test 2: FAIL: First pulse is not fall_en");
        
        //next pulse rise_en
        repeat(2) begin 
         @(posedge sys_clk);
            #1;
            
            if (fall_en || rise_en)
                $display("Test 2: FAIL incorrect spacing.");
            end
            //Second pulse rise_en
            @(posedge sys_clk);
            #1;
            if (fall_en == 1'b0 && rise_en == 1'b1)
                $display("Test 2: PASS Second pulse is rise_en.");
            else 
                $display("Test 2: Fail Second pulse is not rise_en.");
          
      //Test 3: Transistion the en sgnal from 1 to 0
      //all output pulses are suppressed and the counter is held at zero 
      en = 1'b0;
      @(posedge sys_clk);
      #1;
      
      if(fall_en == 1'b0 && rise_en == 1'b0)
        $display("Test 3: PASS output pulses are suppressed and the counter is held at zero.");
      else
        $display("Test 3: FAIL output pulse occured when disabled.");
        
      //Counter is held at zero
      if (dut.counter === 8'd0)
        $display("Test 3: PASS counter cleared.");
      else 
        $display("Test 3: FAIL counter did not clear.");
      
      //Test Case 4: clk_div = 0 and verify taht there is a pulse
      //on every sys_clk cycle
      clk_div = 8'd0;
      en = 1'b1;
      
      //first pulse fall_en
        @(posedge sys_clk);
        #1;
        
        if (fall_en == 1'b1 && rise_en == 1'b0)
            $display("Test 4: PASS: first pulse is fall_en.");
        else 
            $display("Test 4: FAIL: first pulse is not fall_en.");

        @(posedge sys_clk);
        #1;
        
        if (fall_en == 1'b0 && rise_en == 1'b1)
            $display("Test 4: PASS: Second pulse is rise_en");
        else 
            $display("Test 4: FAIL: Second pulse is not rise_en");
        
        @(posedge sys_clk);
        #1;
        
        if (fall_en == 1'b1 && rise_en == 1'b0)
            $display("Test 4: PASS third pulse is fall_en.");
        else 
            $display("Test 4: Fail third pulse is not fall_en.");
        $finish;
        end
           
endmodule
