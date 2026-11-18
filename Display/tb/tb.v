// Copyright (c) 2020 FPGAcademy
// Please see license at https://github.com/fpgacademy/DESim

`timescale 1ns / 1ns
`default_nettype none

// This testbench is designed to hide the details of using the VPI code

module tb();

    reg CLOCK_50 = 0;       // DE-series 50 MHz clock
    reg [3:0] KEY = 0;      // DE-series pushbutton keys (written by the DESim GUI)
    reg [9:0] SW = 0;       // DE-series SW switches
    wire [47:0] HEX;        // HEX displays (six ports)
    wire [9:0] LEDR;        // DE-series LEDs

    reg key_action = 0;
    reg [7:0] scan_code = 0;
    wire [2:0] ps2_lock_control;
    wire ps2_clk;
    wire ps2_dat;

    wire [7:0] VGA_X;       // "VGA" column
    wire [6:0] VGA_Y;       // "VGA" row
    wire [23:0] VGA_COLOR;  // "VGA pixel"
    wire plot;              // "Pixel" is drawn when this is pulsed
    wire [31:0] GPIO;       // DE-series 40-pin header

    initial $sim_fpga(CLOCK_50, SW, KEY, LEDR, HEX, key_action, scan_code, 
                      ps2_lock_control, VGA_X, VGA_Y, VGA_COLOR, plot, GPIO);

    // DE-series HEX0, HEX1, ... ports
    wire [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;

    // create the 50 MHz clock signal
    always #10
        CLOCK_50 <= ~CLOCK_50;

    // connect the single HEX port on "sim_fpga" to the six DE-series HEX ports
    assign HEX[47:40] = {1'b0, HEX0};
    assign HEX[39:32] = {1'b0, HEX1};
    assign HEX[31:24] = {1'b0, HEX2};
    assign HEX[23:16] = {1'b0, HEX3};
    assign HEX[15: 8] = {1'b0, HEX4};
    assign HEX[ 7: 0] = {1'b0, HEX5};

    // the key action should only be active for one cycle.
	// It is set by the VPI, and is unset here.
    always @(posedge CLOCK_50) begin
        if (key_action == 1'b1) begin
            key_action <= 1'b0;
        end
    end

    // HEX2-HEX5 are not used by the design; keep them blank (active-low, all segments off)
    assign HEX2 = 7'b1111111;
    assign HEX3 = 7'b1111111;
    assign HEX4 = 7'b1111111;
    assign HEX5 = 7'b1111111;

    // Automatic reset, so KEY0 doesn't have to be pressed before typing.
    // The DESim GUI reports KEY = 0000 ("all pressed") until a button is first
    // clicked, which would hold the active-low reset forever. So:
    //   1. hold KEY low for the first 100 ns  -> power-on reset pulse
    //   2. then show all keys released (1111) until the GUI sends a real value
    //   3. after that, pass the GUI's KEY value through unchanged
    reg por_done = 1'b0;
    initial #100 por_done = 1'b1;

    reg gui_keys_valid = 1'b0;
    always @(KEY)
        if (KEY != 4'b0000)
            gui_keys_valid = 1'b1;

    wire [3:0] KEY_DUT = !por_done      ? 4'b0000 :
                         gui_keys_valid ? KEY     : 4'b1111;

    blackjack DUT (.CLOCK_50(CLOCK_50), .SW(SW), .KEY(KEY_DUT), .PS2_CLK(ps2_clk), .PS2_DAT(ps2_dat), .HEX0(HEX0), .HEX1(HEX1));

    PS2_keyboard KeyBoard (CLOCK_50, KEY_DUT[0], key_action, scan_code, ps2_clk, ps2_dat);

endmodule
