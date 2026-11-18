
`timescale 1ns / 1ps

module testbench ( );

    parameter CLOCK_PERIOD = 20;
    parameter RESOLUTION = "160x120";

    parameter n = (RESOLUTION == "640x480") ? 10 : ((RESOLUTION == "320x240") ? 9 : 8);

    reg CLOCK_50;
    reg [9:0] SW;
    reg [3:0] KEY;

    wire [9:0] LEDR;

    wire [6:0] HEX2, HEX1, HEX0;
    wire [6:0] HEX5, HEX4, HEX3;

    wire [n-1:0] VGA_X;
    wire [n-2:0] VGA_Y;
    wire [23:0] VGA_COLOR;
    wire plot;

    // Clock initialization
    initial begin
        CLOCK_50 <= 1'b0;
    end

    // Clock generator
    always @(*) begin : Clock_Generator
        #(CLOCK_PERIOD / 2)
        CLOCK_50 <= ~CLOCK_50;
    end

    // Simulation sequence
    initial begin

        // Initialize inputs
        KEY <= 4'b1110;
        SW <= 10'b0;

        // Release reset
        #20 KEY[0] <= 1'b1;

        // Allow the Blackjack display to run
    end

    // Instantiate Blackjack top module
    top U1 (CLOCK_50, SW, KEY, HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, LEDR, VGA_X, VGA_Y, VGA_COLOR, plot
);

    defparam U1.RESOLUTION = RESOLUTION;

endmodule
