Snake Game
Alyssa Lee, Trevor Weisz, Harley Vuong, Sam Sherman
Video link: https://drive.google.com/file/d/146ZGYu9kcxtfARbMoYBFzKBJHGMzF2dv/view?usp=sharing
Video Title: FPGA Snake Game 

Description: 
The project is an FPGA-based Snake game developed using Verilog HDL. 
Players control a snake to collect food, increase their score and length,
and avoid obstacles and collisions. The game features three maps, each with a 
different layout that open by switches. The game is displayed on a 
VGA monitor with buttons used for player controls and seven-segment displays 
used to show high score and current score.

How to run: 
1. Connect the FPGA development board to the computer.
2. Open the project using Vivado software.
3. Compile and synthesize the Verilog source files.
4. Synthesize, implement and generate the bitstream
  from the Snake_Top source file.
6. Program the FPGA board.
7. Connect the board to a VGA monitor.
8. Press the central button to begin playing and use
  the directional buttons to control the snake. Change
  map by using the 2 far most right switches.
  Map 1: 00, map 2: 01, map 3: 10

Code overview: 
1. Debouncer: Filters button signals to prevent unintended multiple
  inputs caused by mechanical button bouncing.
3. clock_div: Divides the FPGA system clock to control snake
  movement speed and game timing. Divide the 100 MHz clock by 12.5 M
  to get gameTick of 8 moves/sec.  
5. seven_seg: Converts the score and high score information into signals
  for the seven-segment display
7. maps: Defines and stores three different obstacle layouts. One with no obstacle,
  one with 4 blocks at 4 corner, one with rectangular walls with small entrance
  at the corners.
9. renderer: Determines the color and appearance of each game object,
  including the snake, food, obstacles, and background.
11. main_game: Handles the main game logic, including snake movement,
  food generation and collection, collision detection, and scoring.
13. VGA_Control: Generates VGA synchronization signals and pixel
  coordinates to display the game on the monitor.
15. Snake_top: The top-level module that connects all submodules and
  manages communication between the FPGA inputs, game logic, and display outputs
