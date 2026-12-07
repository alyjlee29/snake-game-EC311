`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/29/2026 03:51:31 PM
// Design Name: 
// Module Name: renderer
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


module renderer(
input wire vidOn, //from vga sync - means pixel is visible
input wire [9:0] x,
input wire [9:0] y,
input wire inSnake,
input wire inHead, //head square
input wire inFood, //apple square
input wire inWall, //walls square
input wire [1:0] state,
output reg [11:0] rgb //4 red, 4green, 4blue
);

localparam Idle = 2'd0, Play = 2'd1, Gameover = 2'd2;
wire gridLines = (x[3:0] == 4'd0) || (y[3:0] == 4'd0);

always @(*) begin
    if (!vidOn)
        rgb = 12'h000; //black outside game area
    else if (inHead && !gridLines)
        rgb = (state == Gameover) ? 12'hF80 : 12'hAF0; //green snake while playing, orange after crash
    else if (inSnake && !gridLines)
        rgb = 12'h0B0;
    else if (inFood && !gridLines)
        rgb = 12'hF22;
    else if (inWall)
        rgb = gridLines ? 12'h456 : 12'h79B;
    else if (gridLines)
        rgb = 12'h222;
    else case (state)
        Idle: rgb = 12'h013;
        Gameover: rgb = 12'h300;
        default: rgb = 12'h111;
    endcase
end
endmodule
