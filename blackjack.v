module blackjack(CLOCK_50, SW, KEY, LEDR, PS2_CLK, PS2_DAT);
   input CLOCK_50;             // DE-series 50 MHz clock signal
   input wire [9:0] SW;        // DE-series switches
   input wire [3:0] KEY;       // DE-series pushbuttons
	
	// PS2 Controller
	inout	PS2_CLK;
	inout PS2_DAT; 

   output wire [9:0] LEDR;     // DE-series LEDs   
	 
	decoder keyboardTest (CLOCK_50, KEY, PS2_CLK, PS2_DAT, LEDR);

endmodule