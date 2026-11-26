`timescale 1ns / 1ns
`default_nettype none

module testbench ( );

	parameter CLOCK_PERIOD = 20;
  localparam key_a = 8'h1C, key_s = 8'h1B, key_enter = 8'h5A, key_shift = 8'h12;

  reg CLOCK_50 = 0;
  reg [3:0] KEY;
  wire [0:6] HEX1, HEX0;
  wire [9:0] LEDR;

  reg key_action = 0;
  reg [7:0] scan_code = 0;
  wire [2:0] ps2_lock_control;
  wire ps2_clk;
  wire ps2_dat;

	initial begin
    CLOCK_50 <= 1'b0;
	end // initial
	always @ (*)
	begin : Clock_Generator
		#((CLOCK_PERIOD) / 2) CLOCK_50 <= ~CLOCK_50;
	end

	initial begin
		KEY <= 4'hF; key_action <= 1'b0; scan_code <= 8'h00;
		#20 KEY[0] <= 1'b0; // reset
		#20 KEY[0] <= 1'b1; // done reset

    // press a
		#6000 key_action <= 1'b1; scan_code = 8'h1C;      // a key
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'hF0;      // release
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'h1C;      // a key
		#20 key_action <= 1'b0;

    // press a
		#6000 key_action <= 1'b1; scan_code = 8'h1C;      // a key
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'hF0;      // release
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'h1C;      // a key
		#20 key_action <= 1'b0;

    // press a
		#6000 key_action <= 1'b1; scan_code = 8'h1C;      // a key
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'hF0;      // release
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'h1C;      // a key
		#20 key_action <= 1'b0;

    // press s
		#6000 key_action <= 1'b1; scan_code = 8'h1B;      // s key
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'hF0;      // release
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'h1B;      // s key
		#20 key_action <= 1'b0;

    // press h, should do nothing
		#6000 key_action <= 1'b1; scan_code = 8'h33;      // h key
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'hF0;      // release
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'h33;      // h key
		#20 key_action <= 1'b0;

    // press enter, game_state should go to player turn
		#6000 key_action <= 1'b1; scan_code = 8'h5A;      // enter key
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'hF0;      // release
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'h5A;      // enter key
		#20 key_action <= 1'b0;

    // press a, should do nothing
		#6000 key_action <= 1'b1; scan_code = 8'h1C;      // a key
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'hF0;      // release
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'h1C;      // a key
		#20 key_action <= 1'b0;

    // press s, should do nothing
		#6000 key_action <= 1'b1; scan_code = 8'h1B;      //s key
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'hF0;      // release
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'h1B;      // s key
		#20 key_action <= 1'b0;

    // press h
		#6000 key_action <= 1'b1; scan_code = 8'h33;      // h key
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'hF0;      // release
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'h33;      // h key
		#20 key_action <= 1'b0;

    // press shift should go to game state (computer turn)
		#6000 key_action <= 1'b1; scan_code = 8'h12;      // shift key
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'hF0;      // release
    #20 key_action <= 1'b0;
		#80 key_action <= 1'b1; scan_code = 8'h12;      // shift key
		#20 key_action <= 1'b0;

    #20000 $stop;
	end // initial

  blackjack DUT (.CLOCK_50(CLOCK_50), .KEY(KEY),
                  .PS2_CLK(ps2_clk), .PS2_DAT(ps2_dat),
                  .HEX0(HEX0), .HEX1(HEX1), .LEDR(LEDR));

  PS2_keyboard KB (.Clock(CLOCK_50), .Resetn(KEY[0]),
                    .key_action(key_action), .scan_code(scan_code),
                    .ps2_clk(ps2_clk), .ps2_dat(ps2_dat));
	

endmodule