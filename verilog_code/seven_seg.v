`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/26/2026 08:54:53 PM
// Design Name: 
// Module Name: seven_seg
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


module seven_seg(
input clk,
input rst,
input div_clk,
input [3:0] digit0,
input [3:0] digit1,
input [3:0] digit2,
input [3:0] digit3,
input  [3:0] digit4,
input  [3:0] digit5,
input  [3:0] digit6,
input  [3:0] digit7,

output reg [7:0] an,
output reg [6:0] seg
    );
reg [2:0] lit;
always @(posedge clk) begin
    if (rst)
        lit <= 3'd0;
    else if (div_clk)
        lit <= lit +1'b1;
end

localparam nil = 4'd15;
           
reg [3:0] sel;
always @(*) begin
    case (lit)
        3'd0: begin an = 8'b11111110; sel = digit0; end
        3'd1: begin an = 8'b11111101; sel = digit1; end
        3'd2: begin an = 8'b11111011; sel = digit2; end
        3'd3: begin an = 8'b11110111; sel = digit3; end
        3'd4: begin an = 8'b11101111; sel = digit4; end
        3'd5: begin an = 8'b11011111; sel = digit5; end
        3'd6: begin an = 8'b10111111; sel = digit6; end
        3'd7: begin an = 8'b01111111; sel = digit7; end
        default: begin an = 8'b11111111; sel = 4'd15; end
endcase
end

reg [6:0] dig;
always @(*) begin
    case (sel)
            4'd0: dig = 7'b0111111;
            4'd1: dig = 7'b0000110;
            4'd2: dig = 7'b1011011;
            4'd3: dig = 7'b1001111;
            4'd4: dig = 7'b1100110;
            4'd5: dig = 7'b1101101;
            4'd6: dig = 7'b1111101;
            4'd7: dig = 7'b0000111;
            4'd8: dig = 7'b1111111;
            4'd9: dig = 7'b1101111;
            default: dig = 7'b0000000;  
endcase 
seg = ~ dig;

end


endmodule
