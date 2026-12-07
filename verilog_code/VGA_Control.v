`timescale 1ns / 1ps



module VGA_Control(
    input wire clk,
    input wire rst,
    output reg [9:0] x,
    output reg [9:0] y,
    output wire vidOn,
    output wire hsync,
    output wire vsync
    );
    
    wire tick;
    
    clock_div #(.maxCount(4)) c(.clk(clk), .rst(rst), .tick(tick));
    
    always @(posedge clk) begin
        if (rst) begin
            x <= 10'd0;
            y <= 10'd0;
        end else if (tick) begin
            if (x == 799) begin
                x <= 10'd0;
                y <= (y == 524) ? 10'd0 : y + 1'b1;
            end else
                x <= x + 1'b1;
        end
    end
    
    // 640x480 @ 60 Hz, active-low syncs
    assign hsync = ~((x >= 656) && (x < 752));
    assign vsync = ~((y >= 490) && (y < 492));
    
    wire visible = (x < 640) && (y < 480);
    assign vidOn = visible;
    
    
endmodule

