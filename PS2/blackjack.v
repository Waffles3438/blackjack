module blackjack(CLOCK_50, SW, KEY, PS2_CLK, PS2_DAT, HEX0, HEX1);
   input CLOCK_50;             // DE-series 50 MHz clock signal
   input wire [9:0] SW;        // DE-series switches
   input wire [3:0] KEY;       // DE-series pushbuttons
	
	// PS2 Controller
	inout	PS2_CLK;
	inout PS2_DAT; 
	
	output wire [6:0] HEX0;     // DE-series HEX displays
	output wire [6:0] HEX1;
	
	wire [7:0] counter;
		 
	keyboard_decoder keyboardTest (CLOCK_50, KEY, PS2_CLK, PS2_DAT, counter);
	bet_display b_display (counter, HEX0, HEX1);

endmodule