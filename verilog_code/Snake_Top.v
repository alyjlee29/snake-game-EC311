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
    
     // Score from main_game (declared here so it can be used below)
    wire [6:0] score;
    
    // High score: kept until rst, survives restarts
    reg [6:0] highScore = 7'd0;
    always @(posedge clk) begin
        if (rst)
            highScore <= 7'd0;
        else if (score > highScore)
            highScore <= score;
    end
    
    // Show both scores x10: tens digit -> hundreds place, ones digit -> tens place,
    // last digit always 0. Each apple adds 2 to score, so 20 points per apple.
    localparam blank = 4'd15;
    wire [3:0] scoreHund = score / 10;
    wire [3:0] scoreTens = score % 10;
    wire [3:0] highHund  = highScore / 10;
    wire [3:0] highTens  = highScore % 10;
    
    // Layout:  AN7 AN6 AN5 | AN4 AN3 | AN2 AN1 AN0
    //          high score  |  blank  | score
    assign digit0 = 4'd0;                                                     // score ones
    assign digit1 = (scoreHund == 0 && scoreTens == 0) ? blank : scoreTens;  // score tens
    assign digit2 = (scoreHund == 0) ? blank : scoreHund;                    // score hundreds
    assign digit3 = blank;
    assign digit4 = blank;
    assign digit5 = 4'd0;                                                     // high score ones
    assign digit6 = (highHund == 0 && highTens == 0) ? blank : highTens;     // high score tens
    assign digit7 = (highHund == 0) ? blank : highHund; 
    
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
    wire [1:0] headDir;   // NEW (graphics): which way the head faces
    
    main_game MG(
        .clk(clk), .rst(rst), .tick(gameTick),
        .upB(upDB), .downB(downDB), .leftB(leftDB), .rightB(rightDB),
        .centerB(centerPulse),
        .mapSelect(mapSelect),
        .qx(x[9:4]), .qy(y[8:4]),
        .qsnake(inSnake), .qhead(inHead), .qfood(inFood), .qwall(inWall),
        .map(),
        .state(state),
        .score(score),
        .headDir(headDir)
    );
    
    
    
    // Animation timer (NEW, graphics)
    // A free-running counter; its upper bits make slow on/off signals.
    //   blink: bit 25 -> on 0.34 s, off 0.34 s (~1.5 Hz) - flashes GAME OVER
    //   flick: on when bits 24 and 23 are both 1 -> 84 ms out of every 335 ms - tongue
    
    reg [25:0] animCount = 26'd0;
    always @(posedge clk)
        animCount <= animCount + 1'b1;
    wire blink = animCount[25];
    wire flick = animCount[24] & animCount[23];
    
    // Renderer
    wire [11:0] rgb;
    
    renderer Rend(
        .vidOn(vidOn), .x(x), .y(y),
        .inSnake(inSnake), .inHead(inHead), .inFood(inFood), .inWall(inWall),
        .state(state),
        .headDir(headDir), .blink(blink), .flick(flick),   // NEW (graphics)
        .rgb(rgb)
    );
    
    assign {VGA_R, VGA_G, VGA_B} = rgb;
    
endmodule