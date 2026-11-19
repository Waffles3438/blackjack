module decoder(CLOCK_50, KEY, PS2_CLK, PS2_DAT, LEDR);

	input CLOCK_50;
	input [3:0] KEY;
	
	inout	PS2_CLK;
	inout PS2_DAT;
	
	// display on LEDs
	output reg [9:0] LEDR;
	
	// Internal Wires
	wire [7:0] ps2_key_data;
	wire ps2_key_pressed;
	reg pressed = 1'b1;

	// Internal Registers
	reg [7:0] last_data_received;

	always @(posedge CLOCK_50)
	begin
		if (KEY[0] == 1'b0)
			last_data_received <= 8'h00;
		else if (ps2_key_pressed) begin
			if(ps2_key_data == 8'hF0) begin
				pressed <= 1'b0;
				last_data_received <= 8'h00;
			end else if(ps2_key_data != 8'hF0 & ~pressed)
				pressed <= 1'b1;
			else begin
				last_data_received <= ps2_key_data;
				pressed <= 1'b1;
			end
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
	
	always @(*) begin
		
		LEDR[8] <= 1'b0;
		if(last_data_received == 8'h1C) LEDR[7:0] <= 8'b11111111;
		else if(last_data_received == 8'h32) LEDR[7:0] <= 8'b01111111;
		else LEDR[7:0] <= 8'b00000000;
		LEDR[9] = ps2_key_pressed;
	
	end

endmodule