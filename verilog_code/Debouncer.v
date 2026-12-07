`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/26/2026 08:44:27 PM
// Design Name: 
// Module Name: Debouncer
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


module Debouncer#(
parameter CLKfreq = 1000000
)(
input clk,
input rst,
input button,

output reg dbButton,
output wire pulse
    );
reg btsync0, btsync1;
always @(posedge clk) begin
    if (rst) begin
        btsync0 <= 0;
        btsync1 <= 0;
    end else begin
        btsync0 <= button;
        btsync1 <= btsync0;
end end

 reg [31:0] counter;
 always @(posedge clk) begin
    if (rst) begin
        dbButton <= 0;
        counter <=32'h00000000;
    end else begin
        if (btsync1) begin
        if (counter >= 32'd1_000_000) begin
            dbButton <= 1'b1;
        end else begin
            counter <= counter + 32'd1;
        end
     end else begin
        counter <= 32'd0;
        dbButton <= 1'b0;
     end    
     end
end

reg prev;
always @(posedge clk) begin
    if(rst)
        prev <= 1'b0;
    else
        prev <= dbButton;
    end
assign pulse = dbButton & ~prev;
endmodule