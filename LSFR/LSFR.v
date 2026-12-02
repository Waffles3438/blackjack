module LSFR(clk, number, resetn);

	input clk, resetn;
	
	output [5:0] number;

	wire [16:0] seed = 17'd69420; // funny number
	reg [16:0] Q = 17'd69420; // has an initial condition, so we don't have to press KEY[0] to start generating random numbers
	
	// D flip flops
	always @(posedge clk) begin
		if(~resetn) 
			Q <= seed;
		else
			Q <= {Q[15:0], Q[16] ^ Q[13]}; 
	end

	assign number = Q[5:0] ^ {Q[6], Q[9], Q[4], Q[2], Q[0], Q[10]} ^ {Q[1], Q[12], Q[16], Q[0],  Q[3], Q[13]}; // xor it to make it more random

endmodule