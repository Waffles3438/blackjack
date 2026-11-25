module LSFR(clk, number, resetn);

	input clk, resetn;
	
	output [5:0] number;

	wire [5:0] seed = 6'b000001;
	reg [5:0] Q = 6'b000001; // has an initial condition, so we don't have to press KEY[0] to start generating random numbers
	
	// D flip flops
	always @(posedge clk) begin
		if(~resetn) 
			Q <= seed;
		else
			Q <= {Q[4:0], Q[5] ^ Q[4]};
	end
	
	assign number = Q;

endmodule