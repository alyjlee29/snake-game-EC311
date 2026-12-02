`timescale 1ns / 1ps

module Snake_Top(
    // Clock Stuff
    input wire clk,
    input wire rst,
    
    // Controls
    input wire upB,
    input wire downB,
    input wire leftB,
    input wire rightB,
    input wire centerB,
    
    // Map
    input wire [1:0] mapSelect,
    
    // VGA outputs
    output wire [3:0] VGA_R,
    output wire [3:0] VGA_G,
    output wire [3:0] VGA_B,
    output wire VGA_HS,
    output wire VGA_VS,
    
    // Seven-segment display
    output wire [7:0] an,
    output wire [6:0] seg
    );
    
    
    
    //Instantiate 7-Segment 
    
    wire div_clk;      // Digit-scanning clock enable
    wire [3:0] digit0, digit1, digit2, digit3;
    wire [3:0] digit4, digit5, digit6, digit7;
    // 1 kHz digit-scanning tick (100 MHz / 100,000)
    clock_div #(.maxCount(100_000)) scanDiv(.clk(clk), .rst(rst), .tick(div_clk));
    
    // Split score into decimal digits
    wire [6:0] score;
    assign digit0 = score % 10;    // ones
    assign digit1 = score / 10;    // tens
    
    // 15 = blank
    assign digit2 = 4'd15;
    assign digit3 = 4'd15;
    assign digit4 = 4'd15;
    assign digit5 = 4'd15;
    assign digit6 = 4'd15;
    assign digit7 = 4'd15;
    
    seven_seg SS(
        .clk(clk),
        .rst(rst),
        .div_clk(div_clk),
        .digit0(digit0),
        .digit1(digit1),
        .digit2(digit2),
        .digit3(digit3),
        .digit4(digit4),
        .digit5(digit5),
        .digit6(digit6),
        .digit7(digit7),
        .an(an),
        .seg(seg)
    );
    
    
    
    // Debounced buttons
    
    wire upDB, downDB, leftDB, rightDB;
    wire centerPulse;
    
    Debouncer db_up     (.clk(clk), .rst(rst), .button(upB),     .dbButton(upDB),    .pulse());
    Debouncer db_down   (.clk(clk), .rst(rst), .button(downB),   .dbButton(downDB),  .pulse());
    Debouncer db_left   (.clk(clk), .rst(rst), .button(leftB),   .dbButton(leftDB),  .pulse());
    Debouncer db_right  (.clk(clk), .rst(rst), .button(rightB),  .dbButton(rightDB), .pulse());
    Debouncer db_center (.clk(clk), .rst(rst), .button(centerB), .dbButton(),        .pulse(centerPulse));
    
    
    
    // Clock Divider for Game Movement
    
    wire gameTick;
    clock_div #(.maxCount(12_500_000)) cDiv(.clk(clk), .rst(rst), .tick(gameTick));
    
    
    
    // VGA Control (first, so x and y are declared before use)
    
    wire vidOn;
    wire [9:0] x, y;
    VGA_Control VGA(
        .clk(clk), .rst(rst),
        .x(x), .y(y), .vidOn(vidOn),
        .vsync(VGA_VS), .hsync(VGA_HS)
    );
    
    
    
    // Main Game
    
    wire inSnake, inHead, inFood, inWall;
    wire [1:0] state;
    
    main_game MG(
        .clk(clk), .rst(rst), .tick(gameTick),
        .upB(upDB), .downB(downDB), .leftB(leftDB), .rightB(rightDB),
        .centerB(centerPulse),
        .mapSelect(mapSelect),
        .qx(x[9:4]), .qy(y[8:4]),
        .qsnake(inSnake), .qhead(inHead), .qfood(inFood), .qwall(inWall),
        .map(),
        .state(state),
        .score(score)
    );
    
    // Renderer
    wire [11:0] rgb;
    
    renderer Rend(
        .vidOn(vidOn), .x(x), .y(y),
        .inSnake(inSnake), .inHead(inHead), .inFood(inFood), .inWall(inWall),
        .state(state), .rgb(rgb)
    );
    
    assign {VGA_R, VGA_G, VGA_B} = rgb;
    
endmodule