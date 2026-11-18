module bet_display(counter, HEX0, HEX1);

	input [7:0] counter;
	output [6:0] HEX0, HEX1;
	
	wire [3:0] tens_digit = counter / 10;
	wire [3:0] ones_digit = counter % 10;
	
	hex_decoder tens (tens_digit, HEX1);
	hex_decoder ones (ones_digit, HEX0);

endmodule