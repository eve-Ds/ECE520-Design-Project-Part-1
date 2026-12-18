`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/17/2026 06:09:49 PM
// Design Name: 
// Module Name: tb_spi_cs_ctrl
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


module tb_spi_cs_ctrl();
    reg sys_clk;
    reg sys_rst_n; 
    reg assert_cs;
    reg deassert_cs;
    wire cs_n; //driven to 1 (deasserted) on reset
    
    spi_cs_ctrl dut (
        .sys_clk     (sys_clk),
        .sys_rst_n   (sys_rst_n),
        .assert_cs   (assert_cs),
        .deassert_cs (deassert_cs),
        .cs_n        (cs_n)
    );
    
    initial sys_clk = 1'b0;
    always #10 sys_clk = ~sys_clk;
    
    initial begin
        sys_rst_n   = 1'b0;
        assert_cs   = 1'b0;
        deassert_cs = 1'b0;
        //Test 1: Assert reset for 5 clk sycles, verify cs+n =1 after release
        repeat (5) begin
            @(posedge sys_clk);
            #1;
            
            if(cs_n !== 1'b1)
                $display("Test 1 FAIL cs_n != 1 during reset.");
            else 
                $display("Test 1 PASS cs_n = 1 during reset.");
            end
            
            //Release reset
            sys_rst_n = 1'b1;
            @(posedge sys_clk);
            #1;
            
            if (cs_n == 1'b1)
                $display("Test 1 PASS cs_n = 1 after release.");
            else 
                $display("Test 1 FAIL cs_n != 1 after release.");
            
            //Test 2: Pulse assert_cs for one clock cycle, cs_n = 1 and holds high
            assert_cs = 1'b1;
            
            @(posedge sys_clk);
            #1; 
            
            assert_cs = 1'b0;
            
            if(cs_n === 1'b0)
                $display("Test 2 PASS cs_n asserted low.");
            else 
                $display("Test 2 FAIL cs_n did not go low.");
                
             repeat(3) begin
                @(posedge sys_clk);
                #1;
                
                if(cs_n !== 1'b0)
                    $display("Test 2 FAIL cs_n did not hold low");
                end
           // Test 3: deassert_cs for one clock cycle, verify cs_n 
           //returns to 1 in the following clk cycle and holds high 
           deassert_cs = 1'b1;
           
           @(posedge sys_clk);
           #1; 
           
           deassert_cs = 1'b0;
           
           if(cs_n === 1'b1)
                $display("Test 3 PASS cs_n deasserted high.");
           else 
            $display("Test 3 FAIL cs_n did not go high.");
            
            repeat(3) begin
                @(posedge sys_clk);
                #1;

                if (cs_n !== 1'b1)
                    $display("Test 3 FAIL: cs_n did not hold high");
                end
            //deassert_cs should have priority 
            assert_cs = 1'b1;
            deassert_cs = 1'b1;
            
            @(posedge sys_clk);
            #1; 
            assert_cs = 1'b0;
            deassert_cs = 1'b0;
            
            if (cs_n === 1'b1)
                $display("Test PASS deassert_cs has priority.");
            else 
                $display("Test FAIL deassert_Cs does not have priority.");
            $finish;
            end
endmodule
