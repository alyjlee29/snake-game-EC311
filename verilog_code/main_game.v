`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/26/2026 09:17:13 PM
// Design Name: 
// Module Name: main_game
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


module main_game#(parameter lenMax = 64, parameter width = 40, parameter height = 30)(
input wire clk,
input wire rst, 
input wire tick,
input wire upB,
input wire downB,
input wire leftB,
input wire rightB,
input wire centerB,
input wire [1:0] mapSelect,

//renderer stuff
input wire [5:0] qx,
input wire [4:0] qy,
output wire qhead,
output wire qfood,
output wire qwall,
output reg qsnake,

output reg [1:0] map,
output reg [1:0] state,
output wire [6:0] score,
output wire [1:0] headDir   // NEW (graphics): direction the head faces, for the eyes
);

//declerations
localparam Idle = 2'd0, Play = 2'd1, Gameover = 2'd2;
localparam up = 2'd0, down = 2'd1, left = 2'd2, right = 2'd3;
localparam startLength = 3;

reg [5:0] xBody [0:63];
reg [4:0] yBody [0:63];
reg [6:0] length;
reg [1:0] dir;
reg [1:0] lastDir;
reg [5:0] foodX;
reg [4:0] foodY;
reg foodSearch;
reg [2:0] growLeft;

reg [15:0] lsfr = 16'hACE1;
wire lsfr_fb = lsfr[15]^lsfr[13]^lsfr[12]^lsfr[10];

//checking the snakes head on each tick for walls - for every tick of the clock, the next location of the snakes head is checked. If the snakes head hits a wall, the hitwall variable is set to 1. Otherwise, the snakes head is moved one space either forward or backward on the xy-plane of the grid
reg [5:0] headX;
reg [4:0] headY;
reg wallHit;

always @(*) begin
    headX = xBody[0];
    headY = yBody[0];
    wallHit = 0;
    case (dir)
        up:    if (yBody[0] == 0) wallHit = 1; else headY = yBody[0]-1;
        down:  if (yBody[0] == 29) wallHit = 1; else headY = yBody[0]+1;
        left:  if (xBody[0] == 0) wallHit = 1; else headX = xBody[0]-1;
        right: if (xBody[0] == 39) wallHit = 1; else headX = xBody[0]+1;   // FIX: was yBody[0] == 39        
    endcase 
end   

//map stuff - makes sure the snakes head and the food are differentiated from the walls, and the walls exisgt
wire inWall, foodWall;
maps map_head (.map(map), .x(headX), .y(headY), .wall(inWall));   // FIX: was .x(nx), .y(ny)
maps map_food (.map(map), .x(lsfr[5:0]), .y(lsfr[10:6]), .wall(foodWall));
maps map_check (.map(map), .x(qx), .y(qy), .wall(qwall));   // FIX: was .wall(qWall)
//this line lets the snake eat teh apple when the head next square is the apple
wire eat = !foodSearch && (headX == foodX) && (headY == foodY);

//Self-Collission - compare the new head location with every body segment on each tick, to see if the head collided with itself        
integer k;
// this line basically says when the snake is eating at this clock tick, the tail doesnt move out of the wal if the head is 1 away from hitting the tail
wire [2:0] growTot = growLeft + (eat ? 2:0);
wire grows = (growTot !=0) && (length <64);
wire [6:0] lenChk = grows ? length : length -1;
reg hitSelf;
always @(*) begin
    hitSelf = 0;
    for (k=0; k<64; k= k+1)
        if( k<lenChk && xBody[k] == headX && yBody[k] == headY)
            hitSelf = 1;
end

// food pick - picking a square by random using lsfr to place a new apple in a square thats not a wall or the snake
wire [5:0] candX = lsfr[5:0];
wire [4:0] candY = lsfr[10:6];
reg candSnake;
always @(*) begin
    candSnake = 0;
    for (k=0; k<64; k = k+1)
        if (k < length && xBody[k] == candX && yBody[k] == candY)   // FIX: removed stray ';'
            candSnake = 1;
end
wire goodCand = (candX < 40) && (candY <30) && candSnake ==0 && foodWall == 0;

//New-Game Setup - intializes a callable task for the setup of a newgame, to be used in reset and restart states
task NewGame;
begin
    for (k=0; k<64; k = k+1) begin
        xBody[k] <= 6'd0;
        yBody[k] <= 5'd0;
    end
    //initializes the starting area of the snake and first apple as the same every time;
    xBody[0] <= 6'd20;  yBody[0] <= 5'd15;
    xBody[1] <= 6'd19;  yBody[1] <= 5'd15;
    xBody[2] <= 6'd18;  yBody[2] <= 5'd15; 
    length <= startLength;
    lastDir <= right;
    dir <= right;
    foodX <= 6'd25;
    foodY <= 5'd15;
    foodSearch <= 0;
    growLeft <= 0;
end endtask

//main game 
always @(posedge clk) begin
    lsfr <= {lsfr[14:0], lsfr_fb};
    
    if (rst) begin
    //start of game area
        NewGame;   // FIX: was newGame
        map <= mapSelect;
        state <= Idle;
    end else begin
    //making it impossible to tunr more than 90 degrees
        if (upB && lastDir != down) dir <= up;
        else if (downB && lastDir != up) dir <= down;
        else if (leftB && lastDir != right) dir <= left;
        else if (rightB && lastDir != left) dir <= right;
    //picking the next rnadom food spawn
    if (foodSearch && goodCand) begin
        foodX <= candX;
        foodY <= candY;
        foodSearch <= 0;
    end
    
    // STATE MACHINE
    case (state)
        Idle: begin
            map <= mapSelect; //map pick
            if (centerB) state <= Play;
        end
        Play: if (tick) begin
            if (wallHit || inWall || hitSelf) begin
                state <= Gameover;
            end else begin
                for (k = 63; k > 0; k = k-1) begin
                    xBody[k] <= xBody[k-1];
                    yBody[k] <= yBody[k-1];
                end
                xBody[0] <= headX;
                yBody[0] <= headY;
                lastDir <= dir;
                if (grows) begin
                    length <= length +1;
                    growLeft <= growTot -1;
                end else begin
                    growLeft <= 0;
                end
                if (eat) foodSearch <= 1;
            end
        end
        Gameover: if (centerB) begin
            NewGame;   // FIX: was newGame
            map <= mapSelect;
            state <= Play;         
        end
        default: state <= Idle;
    endcase end 
end

//renderer 
always @(*) begin
    qsnake = 0;
    for (k = 0; k<64; k = k+1)
        if (k<length && xBody[k] == qx && yBody[k] == qy)
            qsnake = 1;
end
assign qhead = (xBody[0] == qx) && (yBody[0] == qy);   // FIX: was xBody[k], yBody[k]
assign qfood = !foodSearch && (foodX == qx) && (foodY == qy);




assign score = length - startLength;
assign headDir = lastDir;   // NEW (graphics): last direction actually moved
endmodule