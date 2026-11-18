module keyboard_decoder(CLOCK_50, KEY, PS2_CLK, PS2_DAT, counter);

	input CLOCK_50;
	input [3:0] KEY;
	
	inout	PS2_CLK;
	inout PS2_DAT;
	
	// counter for 7 seg display
	output reg [7:0] counter = 8'b0;
	
	// Internal Wires
	wire [7:0] ps2_key_data;
	wire ps2_key_pressed;
	reg release_key_detected = 1'b0;

	// Internal Registers
	reg [7:0] last_data_received;

	// keyboard inputs
	always @(posedge CLOCK_50) begin
		if (KEY[0] == 1'b0) begin
			release_key_detected <= 1'b0;
			last_data_received <= 8'b0;
		end else if (ps2_key_pressed) begin
			if(ps2_key_data == 8'hF0) begin // if release keycode is detected
				release_key_detected <= 1'b1;
			end else if(ps2_key_data != 8'hF0 & release_key_detected) begin // ignoring the keycode after releasing key
				release_key_detected <= 1'b0;
			end else if(ps2_key_data != 8'hF0 & !release_key_detected) begin // only if release key isnt detected and the keycode isnt release do we read
				last_data_received <= ps2_key_data;
			end
		end else if(!ps2_key_pressed) begin // ps2_key_pressed is only high for 1 cycle when a key is pressed
			last_data_received <= 8'b0;
		end
	end
	
	// incrementing counter
	always @(posedge CLOCK_50) begin
		if (KEY[0] == 1'b0)
			counter <= 8'h00;
		if(last_data_received == 8'h1C) begin // A -> add
			if(counter < 8'd99) counter <= counter + 1'b1;
		end else if(last_data_received == 8'h1B) begin // S -> subtract
			if(counter > 8'd1) counter <= counter - 1'b1;
		end
	end

	PS2_Controller PS2 (
	// Inputs
	.CLOCK_50 (CLOCK_50),
	.reset (~KEY[0]),

	// Bidirectionals
	.PS2_CLK (PS2_CLK),
 	.PS2_DAT (PS2_DAT),

	// Outputs
	.received_data (ps2_key_data),
	.received_data_en	(ps2_key_pressed)
	);

endmodule