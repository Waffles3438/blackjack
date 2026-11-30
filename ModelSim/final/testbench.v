`timescale 1ns / 1ns
`default_nettype none

module testbench ( );

	parameter CLOCK_PERIOD = 20;
  localparam key_A = 8'h1C, key_S = 8'h1B, key_ENTER = 8'h5A, key_SHIFT = 8'h12, key_R = 8'h2D, key_H = 8'h33;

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

	// simulate a press
	task press(input [7:0] code);
    begin
        #6000 key_action <= 1'b1; scan_code = code;    // initial press code
        #20   key_action <= 1'b0;
        #80   key_action <= 1'b1; scan_code = 8'hF0;   // release code
        #20   key_action <= 1'b0;
        #80   key_action <= 1'b1; scan_code = code;    // key again after release
        #20   key_action <= 1'b0;
    end
	endtask

	initial begin
		KEY <= 4'hF; key_action <= 1'b0; scan_code <= 8'h00;
		#20 KEY[0] <= 1'b0; // reset
		#20 KEY[0] <= 1'b1; // done reset

		// balance 200
		press(key_A); // betAmount: 1
		press(key_A); // betAmount: 2
		press(key_S); // betAmount: 1
		press(key_H); // does nothing since we are still in SETBET
		press(key_R); // does nothing since we are still in SETBET
		press(key_SHIFT); // does nothing since we are still in SETBET
		press(key_ENTER); // next state, PLAYER_TURN
		press(key_A);	// does nothing since we are in PLAYER_TURN
		press(key_S); // does nothing since we are in PLAYER_TURN
		press(key_R); // does nothing since we are in PLAYER_TURN
		press(key_ENTER); // does nothing since we are in PLAYER_TURN
		press(key_SHIFT); // does nothing since there are no cards on the table yet
		press(key_H); // get first card for both player and computer
		press(key_H); // get 2nd card for player, computer does not get a card
		press(key_SHIFT); // stands, next state, COMPUTER_TURN
		press(key_A);	// does nothing since its COMPUTER_TURN
		press(key_S); // does nothing since its COMPUTER_TURN
		press(key_R); // does nothing since its COMPUTER_TURN
		press(key_ENTER); // does nothing since its COMPUTER_TURN
		press(key_SHIFT); // does nothing since its COMPUTER_TURN

    #20000 $stop;
	end // initial

  blackjack #(.WAIT_TIME(26'd100)) DUT (.CLOCK_50(CLOCK_50), .KEY(KEY),
                  .PS2_CLK(ps2_clk), .PS2_DAT(ps2_dat),
                  .HEX0(HEX0), .HEX1(HEX1), .LEDR(LEDR));

  PS2_keyboard KB (.Clock(CLOCK_50), .Resetn(KEY[0]),
                    .key_action(key_action), .scan_code(scan_code),
                    .ps2_clk(ps2_clk), .ps2_dat(ps2_dat));
	

endmodule