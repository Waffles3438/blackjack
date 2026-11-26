module shuffle(clk, usedCards, currCard, findCard, foundCard, resetn);
	
	input clk;
	input resetn;
	input findCard;
	input [51:0] usedCards;
	
	output reg foundCard = 1'b1;
	output reg [5:0] currCard;
	
	
	wire [5:0] number;
	
	LSFR randCard(clk, number, resetn);
	
	// find a card
	always @(posedge clk) begin
		
		if(findCard) begin
			foundCard <= 1'b0;
		end else if(number >= 6'd1 && number <= 6'd52 && ~usedCards[number - 1'b1] && ~foundCard) begin
			currCard <= number - 1'b1;
			foundCard <= 1'b1;
		end
	end
	
endmodule