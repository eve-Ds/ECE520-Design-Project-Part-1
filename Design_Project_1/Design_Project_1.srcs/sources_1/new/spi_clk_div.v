`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/17/2026 01:12:41 PM
// Design Name: 
// Module Name: spi_clk_div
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

// positive edge triggered

module spi_clk_div(
    input wire sys_clk,       //50 MHz
    input wire sys_rst_n,     //Active-low synchronous reset
    input wire [7:0] clk_div, //8 bit 
    input wire en,    
    output reg fall_en,          
    output reg rise_en
    );
    
    reg [7:0] counter;
    reg phase;
    
    always @(posedge sys_clk) begin
        if (!sys_rst_n || !en) begin
            counter <= 8'd0;
            phase <= 1'b0;
            fall_en <= 1'b0;
            rise_en <= 1'b0;
         end
    else begin 
        if (counter >= clk_div) begin
            counter <= 8'd0;
            phase <= ~phase;
            fall_en <= ~phase;
            rise_en <= phase;
         end
    else begin 
        counter <= counter + 8'd1;
        fall_en <= 1'b0;
        rise_en <= 1'b0;
     end
   end
  end   
endmodule
