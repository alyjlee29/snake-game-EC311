`timescale 1ns / 1ps


module clock_div #(
    parameter maxCount = 100_000)(
    input clk,
    input rst,
    output reg tick
        );
    reg [$clog2(maxCount)-1:0] counter;   // sizes itself to maxCount
    always @(posedge clk) begin
        if (rst) begin
            tick <=0;
            counter <=0;
        end else if (counter == maxCount -1) begin
            counter <= 0;
            tick <= 1'b1;
       end else begin
         counter <= counter +1;
         tick <= 0;
         end end     
endmodule
