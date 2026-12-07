`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/29/2026 02:07:10 AM
// Design Name: 
// Module Name: maps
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


module maps(
 input  wire [1:0] map,
    input  wire [5:0] x,
    input  wire [4:0] y,
    output reg        wall
);
    always @* begin
        case (map)
            2'd1: wall = ((x >= 8  && x <= 11) || (x >= 28 && x <= 31)) &&
                         ((y >= 5  && y <= 8)  || (y >= 21 && y <= 24));

            2'd2: wall = ((y == 7 || y == 22) && x >= 6 && x <= 33) ||
                         ((x == 4 || x == 35) && y >= 10 && y <= 19);

            default: wall = 1'b0;
        endcase
    end
endmodule
