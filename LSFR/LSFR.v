module LSFR(clk, number, resetn);

	input clk, resetn;
	
	output [5:0] number;

	wire [5:0] seed = 6'b000001;
	wire [5:0] Q;
	wire [5:0] temp;
	
	D_FF one (clk, resetn ? seed[0] : Q[5] ^ Q[4], Q[0], temp[0]);
	D_FF two (clk, resetn ? seed[1] : Q[0], Q[1], temp[1]);
	D_FF three (clk, resetn ? seed[2] : Q[1], Q[2], temp[2]);
	D_FF four (clk, resetn ? seed[3] : Q[2], Q[3], temp[3]);
	D_FF five (clk, resetn ? seed[4] : Q[3], Q[4], temp[4]);
	D_FF six (clk, resetn ? seed[5] : Q[4], Q[5], temp[5]);
	
	assign number = Q;

endmodule