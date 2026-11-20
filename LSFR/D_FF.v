module D_FF(clk, D, Q, Qn); 
	input clk, D; 
	output Q, Qn; 
	
	wire S_g, R_g, S, R, SS, SR; 
	
	assign S_g = ~(D & ~clk); 
	assign R_g = ~(~D & ~clk); 
	assign S = ~(S_g & R); 
	assign R = ~(R_g & S); 
	
	assign SS = ~(S & clk);
	assign SR = ~(R & clk);
	assign Q = ~(Qn & SS);
	assign Qn = ~(Q & SR);
	
endmodule 