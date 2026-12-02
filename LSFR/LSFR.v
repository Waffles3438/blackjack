module LSFR(clk, number, resetn);

	input clk, resetn;
	
	output [5:0] number;

	wire [15:0] seed = 16'b6969696969696969;
	reg [15:0] Q = 16'b6969696969696969; // has an initial condition, so we don't have to press KEY[0] to start generating random numbers
	
	// D flip flops
	always @(posedge clk) begin
		Q <= {Q[14:0], Q[15] ^ Q[14] ^ Q[12] ^ Q[3]}; 
	end
	
	assign number = Q[5:0] ^ {Q[9], Q[13], Q[7], Q[15], Q[10], Q[12]} ^ {Q[8], Q[11], Q[14], Q[6],  Q[15], Q[9]}; // xor it to make it more random

endmodule