module blackjackDisplay (CLOCK_50, resetn, x, y, color, write, dealerCard, playerCards, dealerCount, playerCount); 
    
   input wire CLOCK_50;
   input wire resetn;
	input wire [5:0] dealerCard; 
	input wire [29:0] playerCards; 
	input wire [2:0] dealerCount; 
	input wire [2:0] playerCount; 

   output reg [7:0] x;
   output reg [6:0] y;
	
	reg [7:0] scanX; 
	reg [6:0] scanY; 
	
   output reg [8:0] color;
	output wire write;
	
	reg [9:0] romAddress;
	reg [5:0] selectedCard;
	reg [3:0] selectedRank;
	reg inCard;

	reg [3:0] selectedRankDelayed;
	reg inCardDelayed;
	

	//Screen dimensions: 160 x 120
   parameter screenWidth  = 160;
   parameter screenHeight = 120;
								
   //9-bit RGB colours
   parameter GREEN = 9'b000011001;

   //Continuously draw the current pixel
   assign write = resetn;

   //Determine which card the current pixel belongs to
	always @(*) begin

		romAddress = 10'd0;
		selectedCard = 6'd0;
		selectedRank = 4'd0;
		inCard = 1'b0;

		//Dealer card
		if (dealerCount > 0 && scanX >= 5 && scanX < 30 && scanY >= 5 && scanY < 45) begin

			selectedCard = dealerCard;
			romAddress = (scanY - 5) * 25 + (scanX - 5);
			inCard = 1'b1;
		end

		//Player card 1
		else if (playerCount > 0 && scanX >= 5 && scanX < 30 && scanY >= 65 && scanY < 105) begin

			selectedCard = playerCards[5:0];
			romAddress = (scanY - 65) * 25 + (scanX - 5);
			inCard = 1'b1;
		end

		//Player card 2
		else if (playerCount > 1 && scanX >= 32 && scanX < 57 && scanY >= 65 && scanY < 105) begin

			selectedCard = playerCards[11:6];
			romAddress = (scanY - 65) * 25 + (scanX - 32);
			inCard = 1'b1;
		end

		//Player card 3
		else if (playerCount > 2 && scanX >= 59 && scanX < 84 && scanY >= 65 && scanY < 105) begin

			selectedCard = playerCards[17:12];
			romAddress = (scanY - 65) * 25 + (scanX - 59);
			inCard = 1'b1;
		end

		//Player card 4
		else if (playerCount > 3 && scanX >= 86 && scanX < 111 && scanY >= 65 && scanY < 105) begin

			selectedCard = playerCards[23:18];
			romAddress = (scanY - 65) * 25 + (scanX - 86);
			inCard = 1'b1;
		end	

		//Player card 5
		else if (playerCount > 4 && scanX >= 113 && scanX < 138 && scanY >= 65 && scanY < 105) begin

			selectedCard = playerCards[29:24];
			romAddress = (scanY - 65) * 25 + (scanX - 113);
			inCard = 1'b1;
		end

		selectedRank = selectedCard / 4;

	end
	
	//Register the ROM selection 
	always @(posedge CLOCK_50) begin
		if (!resetn) begin
			selectedRankDelayed <= 4'd0;
			inCardDelayed <= 1'b0;
		end
		else begin
			selectedRankDelayed <= selectedRank;
			inCardDelayed <= inCard;
		end
	end
	
	always @(*) begin

		color = GREEN;

		if (inCardDelayed) begin
			case (selectedRankDelayed)
				4'd0:  color = aceColor;
            4'd1:  color = twoColor;
            4'd2:  color = threeColor;
            4'd3:  color = fourColor;
            4'd4:  color = fiveColor;
            4'd5:  color = sixColor;
            4'd6:  color = sevenColor;
            4'd7:  color = eightColor;
            4'd8:  color = nineColor;
            4'd9:  color = tenColor;
            4'd10: color = jackColor;
            4'd11: color = queenColor;
            4'd12: color = kingColor;
            default: color = GREEN;
			endcase
		end

	end
	 
	wire [8:0] aceColor;
	wire [8:0] twoColor;
	wire [8:0] threeColor;
	wire [8:0] fourColor;
	wire [8:0] fiveColor;
	wire [8:0] sixColor;
	wire [8:0] sevenColor;
	wire [8:0] eightColor;
	wire [8:0] nineColor;
	wire [8:0] tenColor;
	wire [8:0] jackColor;
	wire [8:0] queenColor;
	wire [8:0] kingColor;
	
	ace aceROM(.clock(CLOCK_50), .address(romAddress), .q(aceColor));
	two twoROM(.clock(CLOCK_50), .address(romAddress), .q(twoColor));
	three threeROM(.clock(CLOCK_50), .address(romAddress), .q(threeColor));
	four fourROM(.clock(CLOCK_50), .address(romAddress), .q(fourColor));
	five fiveROM(.clock(CLOCK_50), .address(romAddress), .q(fiveColor));
	six sixROM(.clock(CLOCK_50), .address(romAddress), .q(sixColor));
	seven sevenROM(.clock(CLOCK_50), .address(romAddress), .q(sevenColor));
	eight eightROM(.clock(CLOCK_50), .address(romAddress), .q(eightColor));
	nine nineROM(.clock(CLOCK_50), .address(romAddress), .q(nineColor));
	ten tenROM(.clock(CLOCK_50), .address(romAddress), .q(tenColor));
	jack jackROM(.clock(CLOCK_50), .address(romAddress), .q(jackColor));
	queen queenROM(.clock(CLOCK_50), .address(romAddress), .q(queenColor));
	king kingROM(.clock(CLOCK_50), .address(romAddress), .q(kingColor));

    // Scan coordinates and delay VGA output coordinates by one clock
	always @(posedge CLOCK_50) begin
		if (!resetn) begin
			scanX <= 0;
			scanY <= 0;
			x <= 0;
			y <= 0;
		end else begin
			// Send the previous scan coordinates to the VGA adapter
			x <= scanX;
			y <= scanY;

			// Advance the scanning coordinates
			if (scanX == screenWidth - 1) begin
					scanX <= 0;

					if (scanY == screenHeight - 1)
						scanY <= 0;
					else
						scanY <= scanY + 1'b1;
			end else begin
					scanX <= scanX + 1'b1;
			end
		end
	end

endmodule
