module top (CLOCK_50, SW, KEY, HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, LEDR, VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK);

    input wire CLOCK_50;
    input wire [9:0] SW;
    input wire [3:0] KEY;

    output wire [6:0] HEX0, HEX1, HEX2;
    output wire [6:0] HEX3, HEX4, HEX5;

    output wire [9:0] LEDR;

    //Physical VGA outputs 
    output wire [7:0] VGA_R;
    output wire [7:0] VGA_G;
    output wire [7:0] VGA_B;
    output wire VGA_HS;
    output wire VGA_VS;
    output wire VGA_BLANK_N;
    output wire VGA_SYNC_N;
    output wire VGA_CLK;

    parameter RESOLUTION = "160x120";
    parameter COLOR_DEPTH = 9;

    //Internal VGA signals
    wire [7:0] x;
    wire [6:0] y;
    wire [8:0] color;
    wire write;

    //Unused HEX displays and LEDs
    assign HEX0 = 7'b1111111;
    assign HEX1 = 7'b1111111;
    assign HEX2 = 7'b1111111;
    assign HEX3 = 7'b1111111;
    assign HEX4 = 7'b1111111;
    assign HEX5 = 7'b1111111;

    assign LEDR = 10'b0;

    //Blackjack display 
    blackjackDisplay U1 (.CLOCK_50(CLOCK_50), .resetn(KEY[0]), .x(x), .y(y), .color(color), .write(write));

    //VGA adapter
    vga_adapter VGA (.resetn(KEY[0]), .clock(CLOCK_50), .color(color), .x(x), .y(y), .write(write), .VGA_R(VGA_R), .VGA_G(VGA_G), .VGA_B(VGA_B), .VGA_HS(VGA_HS), .VGA_VS(VGA_VS), .VGA_BLANK_N(VGA_BLANK_N), .VGA_SYNC_N(VGA_SYNC_N), .VGA_CLK(VGA_CLK));

    defparam VGA.RESOLUTION = RESOLUTION;
    defparam VGA.COLOR_DEPTH = COLOR_DEPTH;

endmodule
