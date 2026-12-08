`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: renderer  (graphics upgrade)
//
// Picks the 12-bit color of every pixel. Purely combinational.
//
//   * Detailed 16x16 sprites: snake body (rounded scales), snake head with
//     eyes and a flicking tongue that face the direction of travel, apple
//     with highlight / stem / leaf, stone-brick walls.
//   * Checkerboard background, tinted by state (blue Idle, teal Play,
//     red Gameover).
//   * "SNAKE" title with drop shadow on the Idle screen.
//   * "GAME OVER" banner that flashes on the Gameover screen; the snake
//     turns gray and the head gets X eyes.
//
// The sprite and font tables below were generated from ASCII art.
//////////////////////////////////////////////////////////////////////////////////


module renderer(
input wire vidOn,          //from VGA_Control - pixel is visible
input wire [9:0] x,
input wire [9:0] y,
input wire inSnake,
input wire inHead,         //head square
input wire inFood,         //apple square
input wire inWall,         //wall square
input wire [1:0] state,
input wire [1:0] headDir,  //direction the head faces (main_game lastDir)
input wire blink,          //slow on/off, ~1.5 Hz: flashes GAME OVER
input wire flick,          //short pulses: tongue flicks out
output reg [11:0] rgb      //4 red, 4 green, 4 blue
);

localparam Idle = 2'd0, Play = 2'd1, Gameover = 2'd2;
localparam up = 2'd0, down = 2'd1, left = 2'd2, right = 2'd3;

// ---------------------------------------------------------------- tables
// body_px: 16x16, 3-bit palette index per pixel (column 0 = LSBs)
//   ................
//   ..oooooooooooo..
//   .ollllllllllllo.
//   .olbbbbbbbbbbdo.
//   .olbbsbbbbsbbdo.
//   .olbsssbbsssbdo.
//   .olbbsbbbbsbbdo.
//   .olbbbbbbbbbbdo.
//   .olbbbbbbbbbbdo.
//   .olbbbbssbbbbdo.
//   .olbbbssssbbbdo.
//   .olbbbbssbbbbdo.
//   .olbbbbbbbbbbdo.
//   .oddddddddddddo.
//   ..oooooooooooo..
//   ................
function [2:0] body_px;
    input [3:0] r, c;
    reg [47:0] row;
    begin
        case (r)
            4'd0 : row = 48'h000000000000;
            4'd1 : row = 48'h009249249240;
            4'd2 : row = 48'h052492492488;
            4'd3 : row = 48'h0636DB6DB688;
            4'd4 : row = 48'h06375B6EB688;
            4'd5 : row = 48'h063B6B76D688;
            4'd6 : row = 48'h06375B6EB688;
            4'd7 : row = 48'h0636DB6DB688;
            4'd8 : row = 48'h0636DB6DB688;
            4'd9 : row = 48'h0636DDADB688;
            4'd10: row = 48'h0636EDB5B688;
            4'd11: row = 48'h0636DDADB688;
            4'd12: row = 48'h0636DB6DB688;
            4'd13: row = 48'h064924924908;
            4'd14: row = 48'h009249249240;
            4'd15: row = 48'h000000000000;
        endcase
        body_px = row[c*3 +: 3];
    end
endfunction

// apple_px: 16x16, 3-bit palette index per pixel (column 0 = LSBs)
//   ................
//   ........B.ggg...
//   ........BgGGg...
//   ........B.gg....
//   ....RRRR.RRRR...
//   ...RRRRRRRRRRR..
//   ..RHHRRRRRRRRRR.
//   ..RHRRRRRRRRRRR.
//   ..RHRRRRRRRRRDR.
//   ..RRRRRRRRRRRDR.
//   ..RRRRRRRRRRDDR.
//   ...RRRRRRRRRDD..
//   ....RRRRRRDDD...
//   .....RRR.DDD....
//   ................
//   ................
function [2:0] apple_px;
    input [3:0] r, c;
    reg [47:0] row;
    begin
        case (r)
            4'd0 : row = 48'h000000000000;
            4'd1 : row = 48'h005B46000000;
            4'd2 : row = 48'h00592E000000;
            4'd3 : row = 48'h000B46000000;
            4'd4 : row = 48'h001248249000;
            4'd5 : row = 48'h009249249200;
            4'd6 : row = 48'h04924924A440;
            4'd7 : row = 48'h049249249440;
            4'd8 : row = 48'h059249249440;
            4'd9 : row = 48'h059249249240;
            4'd10: row = 48'h05B249249240;
            4'd11: row = 48'h01B249249200;
            4'd12: row = 48'h0036C9249000;
            4'd13: row = 48'h0006D8248000;
            4'd14: row = 48'h000000000000;
            4'd15: row = 48'h000000000000;
        endcase
        apple_px = row[c*3 +: 3];
    end
endfunction

// wall_px: 16x16, 2-bit palette index per pixel (column 0 = LSBs)
//   hhhhhhhmhhhhhhhm
//   hbbbbbsmhbbbbbsm
//   hbbbbbsmhbbbbbsm
//   hbbbbbsmhbbbbbsm
//   hbbbbbsmhbbbbbsm
//   hbbbbbsmhbbbbbsm
//   hssssssmhssssssm
//   mmmmmmmmmmmmmmmm
//   hhhmhhhhhhhmhhhh
//   bbsmhbbbbbsmhbbb
//   bbsmhbbbbbsmhbbb
//   bbsmhbbbbbsmhbbb
//   bbsmhbbbbbsmhbbb
//   bbsmhbbbbbsmhbbb
//   sssmhssssssmhsss
//   mmmmmmmmmmmmmmmm
function [1:0] wall_px;
    input [3:0] r, c;
    reg [31:0] row;
    begin
        case (r)
            4'd0 : row = 32'h2AAA2AAA;
            4'd1 : row = 32'h35563556;
            4'd2 : row = 32'h35563556;
            4'd3 : row = 32'h35563556;
            4'd4 : row = 32'h35563556;
            4'd5 : row = 32'h35563556;
            4'd6 : row = 32'h3FFE3FFE;
            4'd7 : row = 32'h00000000;
            4'd8 : row = 32'hAA2AAA2A;
            4'd9 : row = 32'h56355635;
            4'd10: row = 32'h56355635;
            4'd11: row = 32'h56355635;
            4'd12: row = 32'h56355635;
            4'd13: row = 32'h56355635;
            4'd14: row = 32'hFE3FFE3F;
            4'd15: row = 32'h00000000;
        endcase
        wall_px = row[c*2 +: 2];
    end
endfunction

// font_row: 5x7 font. bit 4 = leftmost pixel.
// codes: 0=' ', 1='A', 2='E', 3='G', 4='K', 5='M', 6='N', 7='O', 8='R', 9='S', 10='V'
function [4:0] font_row;
    input [3:0] ch;
    input [2:0] r;
    begin
        case ({ch, r})
            {4'd1, 3'd0}: font_row = 5'b01110;   // A
            {4'd1, 3'd1}: font_row = 5'b10001;   // A
            {4'd1, 3'd2}: font_row = 5'b10001;   // A
            {4'd1, 3'd3}: font_row = 5'b11111;   // A
            {4'd1, 3'd4}: font_row = 5'b10001;   // A
            {4'd1, 3'd5}: font_row = 5'b10001;   // A
            {4'd1, 3'd6}: font_row = 5'b10001;   // A
            {4'd2, 3'd0}: font_row = 5'b11111;   // E
            {4'd2, 3'd1}: font_row = 5'b10000;   // E
            {4'd2, 3'd2}: font_row = 5'b10000;   // E
            {4'd2, 3'd3}: font_row = 5'b11110;   // E
            {4'd2, 3'd4}: font_row = 5'b10000;   // E
            {4'd2, 3'd5}: font_row = 5'b10000;   // E
            {4'd2, 3'd6}: font_row = 5'b11111;   // E
            {4'd3, 3'd0}: font_row = 5'b01110;   // G
            {4'd3, 3'd1}: font_row = 5'b10001;   // G
            {4'd3, 3'd2}: font_row = 5'b10000;   // G
            {4'd3, 3'd3}: font_row = 5'b10111;   // G
            {4'd3, 3'd4}: font_row = 5'b10001;   // G
            {4'd3, 3'd5}: font_row = 5'b10001;   // G
            {4'd3, 3'd6}: font_row = 5'b01111;   // G
            {4'd4, 3'd0}: font_row = 5'b10001;   // K
            {4'd4, 3'd1}: font_row = 5'b10010;   // K
            {4'd4, 3'd2}: font_row = 5'b10100;   // K
            {4'd4, 3'd3}: font_row = 5'b11000;   // K
            {4'd4, 3'd4}: font_row = 5'b10100;   // K
            {4'd4, 3'd5}: font_row = 5'b10010;   // K
            {4'd4, 3'd6}: font_row = 5'b10001;   // K
            {4'd5, 3'd0}: font_row = 5'b10001;   // M
            {4'd5, 3'd1}: font_row = 5'b11011;   // M
            {4'd5, 3'd2}: font_row = 5'b10101;   // M
            {4'd5, 3'd3}: font_row = 5'b10101;   // M
            {4'd5, 3'd4}: font_row = 5'b10001;   // M
            {4'd5, 3'd5}: font_row = 5'b10001;   // M
            {4'd5, 3'd6}: font_row = 5'b10001;   // M
            {4'd6, 3'd0}: font_row = 5'b10001;   // N
            {4'd6, 3'd1}: font_row = 5'b11001;   // N
            {4'd6, 3'd2}: font_row = 5'b10101;   // N
            {4'd6, 3'd3}: font_row = 5'b10011;   // N
            {4'd6, 3'd4}: font_row = 5'b10001;   // N
            {4'd6, 3'd5}: font_row = 5'b10001;   // N
            {4'd6, 3'd6}: font_row = 5'b10001;   // N
            {4'd7, 3'd0}: font_row = 5'b01110;   // O
            {4'd7, 3'd1}: font_row = 5'b10001;   // O
            {4'd7, 3'd2}: font_row = 5'b10001;   // O
            {4'd7, 3'd3}: font_row = 5'b10001;   // O
            {4'd7, 3'd4}: font_row = 5'b10001;   // O
            {4'd7, 3'd5}: font_row = 5'b10001;   // O
            {4'd7, 3'd6}: font_row = 5'b01110;   // O
            {4'd8, 3'd0}: font_row = 5'b11110;   // R
            {4'd8, 3'd1}: font_row = 5'b10001;   // R
            {4'd8, 3'd2}: font_row = 5'b10001;   // R
            {4'd8, 3'd3}: font_row = 5'b11110;   // R
            {4'd8, 3'd4}: font_row = 5'b10100;   // R
            {4'd8, 3'd5}: font_row = 5'b10010;   // R
            {4'd8, 3'd6}: font_row = 5'b10001;   // R
            {4'd9, 3'd0}: font_row = 5'b01111;   // S
            {4'd9, 3'd1}: font_row = 5'b10000;   // S
            {4'd9, 3'd2}: font_row = 5'b10000;   // S
            {4'd9, 3'd3}: font_row = 5'b01110;   // S
            {4'd9, 3'd4}: font_row = 5'b00001;   // S
            {4'd9, 3'd5}: font_row = 5'b00001;   // S
            {4'd9, 3'd6}: font_row = 5'b11110;   // S
            {4'd10, 3'd0}: font_row = 5'b10001;   // V
            {4'd10, 3'd1}: font_row = 5'b10001;   // V
            {4'd10, 3'd2}: font_row = 5'b10001;   // V
            {4'd10, 3'd3}: font_row = 5'b10001;   // V
            {4'd10, 3'd4}: font_row = 5'b10001;   // V
            {4'd10, 3'd5}: font_row = 5'b01010;   // V
            {4'd10, 3'd6}: font_row = 5'b00100;   // V
            default: font_row = 5'b00000;
        endcase
    end
endfunction

// char_at: which letter is at position idx of the string
//   mode 0 = "SNAKE", mode 1 = "GAME OVER"
function [3:0] char_at;
    input mode;
    input [3:0] idx;
    begin
        case ({mode, idx})
            {1'b0, 4'd0}: char_at = 4'd9;   // 'S'
            {1'b0, 4'd1}: char_at = 4'd6;   // 'N'
            {1'b0, 4'd2}: char_at = 4'd1;   // 'A'
            {1'b0, 4'd3}: char_at = 4'd4;   // 'K'
            {1'b0, 4'd4}: char_at = 4'd2;   // 'E'
            {1'b1, 4'd0}: char_at = 4'd3;   // 'G'
            {1'b1, 4'd1}: char_at = 4'd1;   // 'A'
            {1'b1, 4'd2}: char_at = 4'd5;   // 'M'
            {1'b1, 4'd3}: char_at = 4'd2;   // 'E'
            {1'b1, 4'd4}: char_at = 4'd0;   // ' '
            {1'b1, 4'd5}: char_at = 4'd7;   // 'O'
            {1'b1, 4'd6}: char_at = 4'd10;   // 'V'
            {1'b1, 4'd7}: char_at = 4'd2;   // 'E'
            {1'b1, 4'd8}: char_at = 4'd8;   // 'R'
            default: char_at = 4'd0;
        endcase
    end
endfunction

// text_on: is pixel (px, py) part of a letter?  Letters are the 5x7 font
// scaled x8 (40x56 px) on a 48 px pitch.
function text_on;
    input [9:0] px, py;
    input mode;                 // 0 = "SNAKE", 1 = "GAME OVER"
    reg [9:0] x0, y0, w, dx, dy;
    reg [3:0] idx, ch;
    reg [5:0] inCh;
    reg [2:0] col, row;
    reg [4:0] bits;
    begin
        x0 = mode ? 10'd108 : 10'd204;
        y0 = mode ? 10'd208 : 10'd40;
        w  = mode ? 10'd432 : 10'd240;
        text_on = 1'b0;
        if (px >= x0 && px < x0 + w && py >= y0 && py < y0 + 10'd56) begin
            dx   = px - x0;
            dy   = py - y0;
            idx  = dx / 48;
            inCh = dx - idx * 48;
            col  = inCh >> 3;
            row  = dy >> 3;
            ch   = char_at(mode, idx);
            bits = font_row(ch, row);
            if (col < 3'd5)
                text_on = bits[4 - col];
        end
    end
endfunction

// ---------------------------------------------------------------- colors
// background checkerboard (two shades per state)
localparam [11:0] bgIdle0 = 12'h013, bgIdle1 = 12'h024;
localparam [11:0] bgPlay0 = 12'h122, bgPlay1 = 12'h233;
localparam [11:0] bgOver0 = 12'h200, bgOver1 = 12'h300;

localparam [11:0] eyeWhite = 12'hFFF, pupil = 12'h000, tongueRed = 12'hF24;
localparam [11:0] titleFill = 12'h5F5, titleShadow = 12'h000;
localparam [11:0] overFill  = 12'hFF2,  overShadow  = 12'h620;
localparam [11:0] panelFill = 12'h100, panelEdge   = 12'hF44;

// palette lookups (index 0 = transparent, never used)
function [11:0] body_color;   // snake body: green alive, gray when dead
    input [2:0] i;
    input isDead;
    case ({isDead, i})
        {1'b0, 3'd1}: body_color = 12'h040;
        {1'b0, 3'd2}: body_color = 12'h6E6;
        {1'b0, 3'd3}: body_color = 12'h0B0;
        {1'b0, 3'd4}: body_color = 12'h070;
        {1'b0, 3'd5}: body_color = 12'h090;
        {1'b1, 3'd1}: body_color = 12'h222;
        {1'b1, 3'd2}: body_color = 12'h8A8;
        {1'b1, 3'd3}: body_color = 12'h575;
        {1'b1, 3'd4}: body_color = 12'h343;
        {1'b1, 3'd5}: body_color = 12'h464;
        default: body_color = 12'h000;
    endcase
endfunction

function [11:0] head_color;   // head: yellow-green alive, orange when dead
    input [2:0] i;
    input isDead;
    case ({isDead, i})
        {1'b0, 3'd1}: head_color = 12'h250;
        {1'b0, 3'd2}: head_color = 12'hEFA;
        {1'b0, 3'd3}: head_color = 12'h8E2;
        {1'b0, 3'd4}: head_color = 12'h5A0;
        {1'b0, 3'd5}: head_color = 12'h7C1;
        {1'b1, 3'd1}: head_color = 12'h520;
        {1'b1, 3'd2}: head_color = 12'hFC8;
        {1'b1, 3'd3}: head_color = 12'hF80;
        {1'b1, 3'd4}: head_color = 12'hC50;
        {1'b1, 3'd5}: head_color = 12'hE60;
        default: head_color = 12'h000;
    endcase
endfunction

function [11:0] apple_color;
    input [2:0] i;
    case (i)
        3'd1: apple_color = 12'hE22;
        3'd2: apple_color = 12'hFCC;
        3'd3: apple_color = 12'h900;
        3'd4: apple_color = 12'h3D3;
        3'd5: apple_color = 12'h181;
        3'd6: apple_color = 12'h630;
        default: apple_color = 12'h000;
    endcase
endfunction

function [11:0] wall_color;
    input [1:0] i;
    case (i)
        2'd0: wall_color = 12'h223;
        2'd1: wall_color = 12'h569;
        2'd2: wall_color = 12'h8AC;
        2'd3: wall_color = 12'h346;
    endcase
endfunction

// ---------------------------------------------------------------- per-pixel signals
wire [3:0] cx = x[3:0];          // pixel position inside its 16x16 cell
wire [3:0] cy = y[3:0];
wire dead = (state == Gameover);

wire [2:0] bodyIdx  = body_px(cy, cx);
wire [2:0] appleIdx = apple_px(cy, cx);
wire [1:0] wallIdx  = wall_px(cy, cx);

// Head-local coordinates: u = distance toward the front, v = across.
// Rotating the coordinates lets one eye/tongue layout face all 4 ways.
reg [3:0] u, v;
always @(*) begin
    case (headDir)
        right:   begin u = cx;        v = cy; end
        left:    begin u = 4'd15 - cx; v = cy; end
        down:    begin u = cy;        v = cx; end
        default: begin u = 4'd15 - cy; v = cx; end   // up
    endcase
end

wire eyeA = (u >= 4'd8) && (u <= 4'd11) && (v >= 4'd2)  && (v <= 4'd5);
wire eyeB = (u >= 4'd8) && (u <= 4'd11) && (v >= 4'd10) && (v <= 4'd13);
wire [3:0] du = u - 4'd8;
wire [3:0] dv = eyeA ? (v - 4'd2) : (v - 4'd10);
wire pupilOn = (du >= 4'd2) && (dv == 4'd1 || dv == 4'd2);   // looks forward
wire xEyeOn  = (du == dv) || (du + dv == 4'd3);               // X eyes when dead
wire tongueOn = (state == Play) && flick &&
                ( ((u == 4'd13 || u == 4'd14) && (v == 4'd7 || v == 4'd8)) ||
                  ((u == 4'd15) && (v == 4'd6 || v == 4'd9)) );

// text and Gameover panel
wire titleOn     = (state == Idle) && text_on(x, y, 1'b0);
wire titleShadOn = (state == Idle) && text_on(x - 10'd4, y - 10'd4, 1'b0);
wire inPanel   = dead && (x >= 10'd92) && (x < 10'd548) && (y >= 10'd192) && (y < 10'd280);
wire panelEdgeOn = (x < 10'd95) || (x >= 10'd545) ||
                   (y < 10'd195) || (y >= 10'd277);
wire overOn     = blink && text_on(x, y, 1'b1);
wire overShadOn = blink && text_on(x - 10'd4, y - 10'd4, 1'b1);

wire checker = x[4] ^ y[4];

// ---------------------------------------------------------------- priority
always @(*) begin
    if (!vidOn)
        rgb = 12'h000;                                    // black outside visible area
    else if (inPanel)                                     // GAME OVER banner
        rgb = panelEdgeOn ? panelEdge :
              overOn      ? overFill  :
              overShadOn  ? overShadow : panelFill;
    else if (titleOn)                                     // SNAKE title
        rgb = titleFill;
    else if (titleShadOn)
        rgb = titleShadow;
    else if (inHead && (eyeA || eyeB))                    // eyes
        rgb = dead ? (xEyeOn ? pupil : eyeWhite) : (pupilOn ? pupil : eyeWhite);
    else if (inHead && tongueOn)                          // tongue
        rgb = tongueRed;
    else if (inHead && bodyIdx != 3'd0)                   // head
        rgb = head_color(bodyIdx, dead);
    else if (inSnake && bodyIdx != 3'd0)                  // body
        rgb = body_color(bodyIdx, dead);
    else if (inFood && appleIdx != 3'd0)                  // apple
        rgb = apple_color(appleIdx);
    else if (inWall)                                      // bricks
        rgb = wall_color(wallIdx);
    else case (state)                                     // checkerboard
        Idle:     rgb = checker ? bgIdle1 : bgIdle0;
        Gameover: rgb = checker ? bgOver1 : bgOver0;
        default:  rgb = checker ? bgPlay1 : bgPlay0;
    endcase
end
endmodule
