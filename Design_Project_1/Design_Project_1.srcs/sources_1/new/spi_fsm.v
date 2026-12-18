`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/17/2026 06:30:16 PM
// Design Name: 
// Module Name: spi_fsm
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


module spi_fsm(
    input wire sys_clk,
    input wire sys_rst_n,
    input wire spi_en,
    input wire start,
    input wire fall_en, 
    input wire rise_en,
    output reg sclk,
    output reg clk_div_en, 
    output reg load,
    output reg latch_rx,
    output reg assert_cs,
    output reg deassert_cs,
    output reg busy,
    output reg done 
    );
    
    localparam IDLE = 2'b00;
    localparam TRANSFER = 2'b01;
    localparam DONE = 2'b10;
    
    reg [1:0] state;
    reg [4:0] bit_count;
    
    always @(posedge sys_clk) begin
    //check if reset is active
        if(!sys_rst_n) begin
        //In IDLE state
            state       <= IDLE;
            bit_count   <= 5'd0;

            sclk        <= 1'b1;
            clk_div_en  <= 1'b0;
            load        <= 1'b0;
            latch_rx    <= 1'b0;
            assert_cs   <= 1'b0;
            deassert_cs <= 1'b0;
            busy        <= 1'b0;
            done        <= 1'b0;
        end
        
        else begin 
               load <= 1'b0;
               latch_rx <= 1'b0;
               assert_cs <= 1'b0;
               deassert_cs <= 1'b0;
               done <= 1'b0;
               
               case (state) 
                 
               //IDLE STATE until start signal is asserted while spi_en = 1
               IDLE: begin 
                sclk <= 1'b1;
                clk_div_en <= 1'b0;
                busy <= 1'b0;
                bit_count <= 5'd0;
                
                if (start && spi_en) begin
                    state <= TRANSFER;
                    //transistioning states 
                    busy  <= 1'b1;
                    clk_div_en <= 1'b1;
                    
                    //high for one clock cycle
                    load <= 1'b1;
                    assert_cs <= 1'b1;
                    bit_count <= 5'd0;
                    end
                  end
                  
             //TRANSFER State
                TRANSFER: begin
                //clk divider runs freely 
                busy <= 1'b1;
                clk_div_en <= 1'b1;
                
                //falling edge
                if (fall_en) begin
                    sclk <= 1'b0;
                end
                
                //rising edge
                if(rise_en) begin
                    sclk <= 1'b1;
                    
                    //16th rise_en pulse latch_rx is asserted and transistions to DONE state
                    if (bit_count == 5'd15)begin
                        bit_count <= 5'd16;
                        latch_rx <= 1'b1;
                        clk_div_en <= 1'b0;
                        state <= DONE;
                    end
                    else begin
                        bit_count <= bit_count + 5'd1;
                    end
                  end
                end
                
                //DONE State
                DONE:begin
                    sclk <= 1'b1;
                    busy <= 1'b1;
                    clk_div_en <= 1'b0;
                    done <= 1'b1;
                    deassert_cs <= 1'b1;
                    
                    //loops back
                    state <= IDLE;
                 end
                 
                 default: begin
                    state <= IDLE;
                    bit_count <= 5'd0;
                    sclk <= 1'b1;
                    clk_div_en <= 1'b0;
                    busy <= 1'b0;
                  end
                endcase
               end
              end
    
endmodule
