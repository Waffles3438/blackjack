
module top (CLOCK_50, SW, KEY, HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, LEDR, VGA_X, VGA_Y, VGA_COLOR, plot);

    input wire CLOCK_50;
    input wire [9:0] SW;
    input wire [3:0] KEY;

    output wire [6:0] HEX0, HEX1, HEX2;
    output wire [6:0] HEX3, HEX4, HEX5;

    output wire [9:0] LEDR;

    output wire [9:0] VGA_X;
    output wire [8:0] VGA_Y;
    output wire [23:0] VGA_COLOR;
    output wire plot;

    // VGA resolution
    parameter RESOLUTION = "160x120";
    parameter COLOR_DEPTH = 9;

    // VGA coordinate bitwidth
    parameter n = (RESOLUTION == "640x480") ? 10 : ((RESOLUTION == "320x240") ? 9 : 8);

    // Internal VGA signals
    wire [7:0] x;
    wire [6:0] y;
    wire [8:0] color;
    wire write;

    wire [n-1:0] adapter_x;
    wire [n-2:0] adapter_y;
    wire VGA_SYNC;

    // Unused HEX displays and LEDs
    assign HEX0 = 7'b1111111;
    assign HEX1 = 7'b1111111;
    assign HEX2 = 7'b1111111;
    assign HEX3 = 7'b1111111;
    assign HEX4 = 7'b1111111;
    assign HEX5 = 7'b1111111;

    assign LEDR = 10'b0;

    // Extend coordinates to top-level output widths
    assign VGA_X = {{(10-n){1'b0}}, adapter_x};
    assign VGA_Y = {{(10-n){1'b0}}, adapter_y};

    // Blackjack display module
    blackjackDisplay U1 (.CLOCK_50(CLOCK_50), .resetn(KEY[0]), .x(x), .y(y), .color(color), .write(write));

    // VGA adapter
    vga_adapter VGA (.resetn(KEY[0]), .clock(CLOCK_50), .color(color), .x(x), .y(y), .write(write), .VGA_X(adapter_x), .VGA_Y(adapter_y), .VGA_COLOR(VGA_COLOR), .VGA_SYNC(VGA_SYNC), .plot(plot));

    defparam VGA.RESOLUTION = RESOLUTION;
    defparam VGA.COLOR_DEPTH = COLOR_DEPTH;

endmodule
