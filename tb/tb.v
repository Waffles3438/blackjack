// Copyright (c) 2020 FPGAcademy
// Please see license at https://github.com/fpgacademy/DESim

`timescale 1ns / 1ns
`default_nettype none

// This testbench is designed to hide the details of using the VPI code

module tb();

    reg CLOCK_50 = 0;       // DE-series 50 MHz clock
    reg [3:0] KEY = 0;      // DE-series pushbutton keys (written by the DESim GUI)
    reg [9:0] SW = 0;       // DE-series SW switches

    // The GUI leaves KEY at 0 (all "pressed", i.e. reset held) until a button is
    // first clicked. To avoid needing a KEY0 press at startup, the testbench
    // applies its own short reset, then shows the design all keys released
    // until the GUI reports a released key (any KEY bit = 1).
    reg por_done = 0;           // power-on reset finished
    reg gui_keys_live = 0;      // GUI has sent real KEY values
    initial #100 por_done = 1;
    always @(KEY)
        if (|KEY) gui_keys_live = 1;

    wire [3:0] KEY_dut = !por_done     ? 4'b1110 :   // startup: KEY0 held for reset
                         gui_keys_live ? KEY     :   // normal: follow the GUI
                                         4'b1111;    // before first click: all released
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

    blackjack DUT (.CLOCK_50(CLOCK_50), .KEY(KEY_dut), .PS2_CLK(ps2_clk), .PS2_DAT(ps2_dat), .HEX0(HEX0), .HEX1(HEX1), .LEDR(LEDR));

    PS2_keyboard KeyBoard (CLOCK_50, KEY_dut[0],key_action, scan_code, ps2_clk, ps2_dat);

endmodule
