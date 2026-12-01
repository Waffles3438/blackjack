module blackjackDisplay (CLOCK_50, resetn, x, y, color, write, dealerCards, playerCards, dealerCount, playerCount, betAmount, balance, dealerTotal, playerTotal, winner, showWinner); 
    
   input wire CLOCK_50;
   input wire resetn;
	input wire [41:0] dealerCards;
	input wire [41:0] playerCards;
	input wire [2:0] dealerCount; 
	input wire [2:0] playerCount; 
	input wire [7:0] betAmount; 
	input wire [10:0] balance; 
	input wire [6:0] dealerTotal;
	input wire [6:0] playerTotal;
	input wire [1:0] winner;
	input wire showWinner;

   output reg [8:0] x;
   output reg [7:0] y;
	
	reg [8:0] scanX; 
	reg [7:0] scanY; 
	
   output reg [8:0] color;
	output wire write;
	
	reg [9:0] romAddress;
	reg [5:0] selectedCard;
	reg [3:0] selectedRank;
	reg inCard;

	reg [3:0] selectedRankDelayed;
	reg inCardDelayed;
	
	reg [3:0] betTens;
	reg [3:0] betOnes;

	reg [3:0] balanceThousands;
	reg [3:0] balanceHundreds;
	reg [3:0] balanceTens;
	reg [3:0] balanceOnes;
	
	reg [3:0] dealerHundreds;
	reg [3:0] dealerTens;
	reg [3:0] dealerOnes;

	reg [3:0] playerHundreds;
	reg [3:0] playerTens;
	reg [3:0] playerOnes;

	reg [3:0] charIndex;
	reg [3:0] selectedDigit;
	reg [2:0] textRow;
	reg [2:0] textCol;

	reg [34:0] selectedBitmap;
	
	reg [7:0] selectedChar;

	reg textPixel;
	reg textPixelDelayed;
	reg textActive;

	//Screen dimensions: 320 x 240
   parameter screenWidth  = 320;
   parameter screenHeight = 240;
								
   //9-bit RGB colours
   parameter GREEN = 9'b000011001;

   //Continuously draw the current pixel
   assign write = resetn;
	
	function [34:0] digitBitmap;
		input [3:0] digit;
		begin
			case (digit)
				4'd0: digitBitmap = 35'b11111_10001_10001_10001_10001_10001_11111;
            4'd1: digitBitmap = 35'b00100_01100_00100_00100_00100_00100_01110;
            4'd2: digitBitmap = 35'b11110_00001_00001_01110_10000_10000_11111;
            4'd3: digitBitmap = 35'b11110_00001_00001_01110_00001_00001_11110;
            4'd4: digitBitmap = 35'b10010_10010_10010_11111_00010_00010_00010;
            4'd5: digitBitmap = 35'b11111_10000_10000_11110_00001_00001_11110;
            4'd6: digitBitmap = 35'b01111_10000_10000_11110_10001_10001_01110;
            4'd7: digitBitmap = 35'b11111_00001_00010_00100_01000_01000_01000;
            4'd8: digitBitmap = 35'b01110_10001_10001_01110_10001_10001_01110;
            4'd9: digitBitmap = 35'b01110_10001_10001_01111_00001_00001_11110;
            default: digitBitmap = 35'b00000_00000_00000_00000_00000_00000_00000;
			endcase
		end
	endfunction
	
	function [34:0] characterBitmap;
		input [7:0] character;
		begin
			case (character)

				//B
				8'h42: characterBitmap = 35'b11110_10001_10001_11110_10001_10001_11110;
            //E
            8'h45: characterBitmap = 35'b11111_10000_10000_11110_10000_10000_11111;
            //T
            8'h54: characterBitmap = 35'b11111_00100_00100_00100_00100_00100_00100;
            //A
            8'h41: characterBitmap = 35'b01110_10001_10001_11111_10001_10001_10001;
            //L
            8'h4C: characterBitmap = 35'b10000_10000_10000_10000_10000_10000_11111;
            //N
            8'h4E: characterBitmap = 35'b10001_11001_11001_10101_10011_10011_10001;
            //C
            8'h43: characterBitmap = 35'b01111_10000_10000_10000_10000_10000_01111;
            //:
            8'h3A: characterBitmap = 35'b00000_00100_00100_00000_00100_00100_00000;
				// D
            8'h44: characterBitmap = 35'b11110_10001_10001_10001_10001_10001_11110;
            // P
            8'h50: characterBitmap = 35'b11110_10001_10001_11110_10000_10000_10000;
            // R
            8'h52: characterBitmap = 35'b11110_10001_10001_11110_10100_10010_10001;
            // O
            8'h4F: characterBitmap = 35'b01110_10001_10001_10001_10001_10001_01110;
            // I
            8'h49: characterBitmap = 35'b01110_00100_00100_00100_00100_00100_01110;
            // W
            8'h57: characterBitmap = 35'b10001_10001_10001_10101_10101_11011_10001;
            // S
            8'h53: characterBitmap = 35'b01111_10000_10000_01110_00001_00001_11110;
            // Y
            8'h59: characterBitmap = 35'b10001_10001_01010_00100_00100_00100_00100;
            // !
            8'h21: characterBitmap = 35'b00100_00100_00100_00100_00100_00000_00100;
				
            default: characterBitmap = 35'd0;

			endcase
		end
	endfunction
	
	function [7:0] headingCharacter;
		input [1:0] heading;
		input [3:0] index;

		begin
			case (heading)

				// DEALER
            2'd0: begin
					case (index)
						0: headingCharacter = 8'h44; // D
                  1: headingCharacter = 8'h45; // E
                  2: headingCharacter = 8'h41; // A
                  3: headingCharacter = 8'h4C; // L
                  4: headingCharacter = 8'h45; // E
                  5: headingCharacter = 8'h52; // R
						default: headingCharacter = 8'd0;
               endcase
            end

            // TOTAL:
            2'd1: begin
               case (index)
                  0: headingCharacter = 8'h54; // T
                  1: headingCharacter = 8'h4F; // O
						2: headingCharacter = 8'h54; // T
                  3: headingCharacter = 8'h41; // A
                  4: headingCharacter = 8'h4C; // L
                  5: headingCharacter = 8'h3A; // :
                  default: headingCharacter = 8'd0;
					endcase
            end

            // PLAYER
            2'd2: begin
					case (index)
						0: headingCharacter = 8'h50; // P
                  1: headingCharacter = 8'h4C; // L
                  2: headingCharacter = 8'h41; // A
                  3: headingCharacter = 8'h59; // Y
                  4: headingCharacter = 8'h45; // E
                  5: headingCharacter = 8'h52; // R
                  default: headingCharacter = 8'd0;
					endcase
            end

            default: headingCharacter = 8'd0;

			endcase
		end
	endfunction
	
	
	
	always @(*) begin

		// Convert bet amount into two decimal digits
		betTens = betAmount / 10;
		betOnes = betAmount % 10;

		 // Convert balance into four decimal digits
		 balanceThousands = balance / 1000;
		 balanceHundreds = (balance / 100) % 10;
		 balanceTens = (balance / 10) % 10;
		 balanceOnes = balance % 10;

		 // Convert dealer total into three decimal digits
		 dealerHundreds = dealerTotal / 100;
		 dealerTens = (dealerTotal / 10) % 10;
		 dealerOnes = dealerTotal % 10;

		 // Convert player total into three decimal digits
		 playerHundreds = playerTotal / 100;
		 playerTens = (playerTotal / 10) % 10;
		 playerOnes = playerTotal % 10;

		 // Default values
		 selectedDigit = 4'd0;
		 selectedChar = 8'd0;
		 selectedBitmap = 35'd0;
		 textRow = 3'd0;
		 textCol = 3'd0;
		 charIndex = 4'd0;
		 textActive = 1'b0;
		 textPixel = 1'b0;

		 // BET AND BALANCE
		 if (scanY >= 8 && scanY < 22) begin

			textRow = (scanY - 8) / 2;

			// BET LABEL
			if (scanX >= 8 && scanX < 56) begin
				charIndex = (scanX - 8) / 12;

            if (((scanX - 8) % 12) < 10) begin
					textCol = ((scanX - 8) % 12) / 2;

               case (charIndex)
						0: selectedChar = 8'h42; // B
                  1: selectedChar = 8'h45; // E
						2: selectedChar = 8'h54; // T
                  3: selectedChar = 8'h3A; // :
                  default: selectedChar = 8'd0;
               endcase

               selectedBitmap = characterBitmap(selectedChar);
               textActive = 1'b1;
				end
			end

			// BET TENS
			else if (scanX >= 62 && scanX < 72) begin
				selectedDigit = betTens;
            textCol = (scanX - 62) / 2;
            selectedBitmap = digitBitmap(selectedDigit);
            textActive = 1'b1;
			end

			// BET ONES
			else if (scanX >= 74 && scanX < 84) begin
            selectedDigit = betOnes;
            textCol = (scanX - 74) / 2;
            selectedBitmap = digitBitmap(selectedDigit);
            textActive = 1'b1;
			end

			// BALANCE LABEL
			else if (scanX >= 164 && scanX < 260) begin
            charIndex = (scanX - 164) / 12;

            if (((scanX - 164) % 12) < 10) begin
					textCol = ((scanX - 164) % 12) / 2;

               case (charIndex)
						0: selectedChar = 8'h42; // B
                  1: selectedChar = 8'h41; // A
                  2: selectedChar = 8'h4C; // L
                  3: selectedChar = 8'h41; // A
                  4: selectedChar = 8'h4E; // N
                  5: selectedChar = 8'h43; // C
                  6: selectedChar = 8'h45; // E
                  7: selectedChar = 8'h3A; // :
                  default: selectedChar = 8'd0;
					endcase

               selectedBitmap = characterBitmap(selectedChar);
               textActive = 1'b1;
				end
			end

			// BALANCE DIGITS
			else if (scanX >= 266 && scanX < 276) begin
            selectedDigit = balanceThousands;
            textCol = (scanX - 266) / 2;
            selectedBitmap = digitBitmap(selectedDigit);
            textActive = 1'b1;
			end

			else if (scanX >= 278 && scanX < 288) begin
            selectedDigit = balanceHundreds;
            textCol = (scanX - 278) / 2;
            selectedBitmap = digitBitmap(selectedDigit);
            textActive = 1'b1;
			end

			else if (scanX >= 290 && scanX < 300) begin
            selectedDigit = balanceTens;
            textCol = (scanX - 290) / 2;
            selectedBitmap = digitBitmap(selectedDigit);
            textActive = 1'b1;
			end

			else if (scanX >= 302 && scanX < 312) begin
            selectedDigit = balanceOnes;
            textCol = (scanX - 302) / 2;
            selectedBitmap = digitBitmap(selectedDigit);
            textActive = 1'b1;
			end
		end

		// DEALER HEADING AND TOTAL
		else if (scanY >= 52 && scanY < 66) begin

			textRow = (scanY - 52) / 2;

			// DEALER heading
			if (scanX >= 8 && scanX < 80) begin
				charIndex = (scanX - 8) / 12;

            if (((scanX - 8) % 12) < 10) begin
                textCol = ((scanX - 8) % 12) / 2;
                selectedChar = headingCharacter(2'd0, charIndex);
                selectedBitmap = characterBitmap(selectedChar);
                textActive = 1'b1;
            end
			end

			// TOTAL heading
			else if (scanX >= 190 && scanX < 262) begin
            charIndex = (scanX - 190) / 12;

            if (((scanX - 190) % 12) < 10) begin
					textCol = ((scanX - 190) % 12) / 2;
               selectedChar = headingCharacter(2'd1, charIndex);
               selectedBitmap = characterBitmap(selectedChar);
               textActive = 1'b1;
				end
			end

			// Dealer hundreds
			else if (scanX >= 274 && scanX < 284) begin
				selectedDigit = dealerHundreds;
            textCol = (scanX - 274) / 2;
            selectedBitmap = digitBitmap(selectedDigit);
            textActive = 1'b1;
			end

			// Dealer tens
			else if (scanX >= 286 && scanX < 296) begin
            selectedDigit = dealerTens;
            textCol = (scanX - 286) / 2;
            selectedBitmap = digitBitmap(selectedDigit);
            textActive = 1'b1;
			end

			// Dealer ones
			else if (scanX >= 298 && scanX < 308) begin
            selectedDigit = dealerOnes;
            textCol = (scanX - 298) / 2;
            selectedBitmap = digitBitmap(selectedDigit);
            textActive = 1'b1;
			end
		end

		// PLAYER HEADING AND TOTAL
		else if (scanY >= 135 && scanY < 149) begin

			textRow = (scanY - 135) / 2;

			// PLAYER heading
			if (scanX >= 8 && scanX < 80) begin
				charIndex = (scanX - 8) / 12;

            if (((scanX - 8) % 12) < 10) begin
					textCol = ((scanX - 8) % 12) / 2;
               selectedChar = headingCharacter(2'd2, charIndex);
               selectedBitmap = characterBitmap(selectedChar);
               textActive = 1'b1;
            end
			end

			// TOTAL heading
			else if (scanX >= 190 && scanX < 262) begin
				charIndex = (scanX - 190) / 12;

            if (((scanX - 190) % 12) < 10) begin
					textCol = ((scanX - 190) % 12) / 2;
               selectedChar = headingCharacter(2'd1, charIndex);
               selectedBitmap = characterBitmap(selectedChar);
               textActive = 1'b1;
            end
			end

			// Player hundreds
			else if (scanX >= 274 && scanX < 284) begin
            selectedDigit = playerHundreds;
            textCol = (scanX - 274) / 2;
            selectedBitmap = digitBitmap(selectedDigit);
            textActive = 1'b1;
			end

			// Player tens
			else if (scanX >= 286 && scanX < 296) begin
            selectedDigit = playerTens;
            textCol = (scanX - 286) / 2;
            selectedBitmap = digitBitmap(selectedDigit);
            textActive = 1'b1;
			end

			// Player ones
			else if (scanX >= 298 && scanX < 308) begin
            selectedDigit = playerOnes;
            textCol = (scanX - 298) / 2;
            selectedBitmap = digitBitmap(selectedDigit);
            textActive = 1'b1;
			end
		end

		// WINNER MESSAGE
		else if (showWinner && scanY >= 215 && scanY < 229) begin

			textRow = (scanY - 215) / 2;

			// PLAYER WINS! or DEALER WINS!
			if (winner == 2'b00 || winner == 2'b01) begin

				if (scanX >= 88 && scanX < 232) begin

					charIndex = (scanX - 88) / 12;

               if (((scanX - 88) % 12) < 10) begin
						textCol = ((scanX - 88) % 12) / 2;

                  case (winner)

							// PLAYER WINS!
                     2'b00: begin
								case (charIndex)
									0: selectedChar = 8'h50; // P
                           1: selectedChar = 8'h4C; // L
                           2: selectedChar = 8'h41; // A
                           3: selectedChar = 8'h59; // Y
									4: selectedChar = 8'h45; // E
                           5: selectedChar = 8'h52; // R
                           6: selectedChar = 8'h00; // space
                           7: selectedChar = 8'h57; // W
                           8: selectedChar = 8'h49; // I
                           9: selectedChar = 8'h4E; // N
                           10: selectedChar = 8'h53; // S
                           11: selectedChar = 8'h21; // !
                           default: selectedChar = 8'h00;
								endcase
							end

							// DEALER WINS!
                     2'b01: begin
								case (charIndex)
									0: selectedChar = 8'h44; // D
                           1: selectedChar = 8'h45; // E
                           2: selectedChar = 8'h41; // A
                           3: selectedChar = 8'h4C; // L
                           4: selectedChar = 8'h45; // E
                           5: selectedChar = 8'h52; // R
                           6: selectedChar = 8'h00; // space
                           7: selectedChar = 8'h57; // W
                           8: selectedChar = 8'h49; // I
                           9: selectedChar = 8'h4E; // N
									10: selectedChar = 8'h53; // S
									11: selectedChar = 8'h21; // !
									default: selectedChar = 8'h00;
								endcase
							end
						endcase

						selectedBitmap = characterBitmap(selectedChar);
						textActive = 1'b1;
					end
				end
			end

			// TIE!
			else if (winner == 2'b10 && scanX >= 136 && scanX < 184) begin

				charIndex = (scanX - 136) / 12;

            if (((scanX - 136) % 12) < 10) begin
					textCol = ((scanX - 136) % 12) / 2;

               case (charIndex)
						0: selectedChar = 8'h54; // T
						1: selectedChar = 8'h49; // I
                  2: selectedChar = 8'h45; // E
                  3: selectedChar = 8'h21; // !
                  default: selectedChar = 8'h00;
					endcase

               selectedBitmap = characterBitmap(selectedChar);
               textActive = 1'b1;
				end
			end
		end

		// Determine whether the current bitmap pixel is on
		if (textActive)
      textPixel = selectedBitmap[34 - (textRow * 5 + textCol)];
	end

   //Determine which card the current pixel belongs to
	always @(*) begin

		romAddress = 10'd0;
		selectedCard = 6'd0;
		selectedRank = 4'd0;
		inCard = 1'b0;

		//Dealer card 1 
		if (dealerCount > 0 && scanX >= 65 && scanX < 90 && scanY >= 85 && scanY < 125) begin

			selectedCard = dealerCards[5:0];
			romAddress = (scanY - 85) * 25 + (scanX - 65);
			inCard = 1'b1;
		end
		
      //Dealer card 2
      else if (dealerCount > 1 && scanX >= 92 && scanX < 117 && scanY >= 85 && scanY < 125) begin
			selectedCard = dealerCards[11:6];
         romAddress = (scanY - 85) * 25 + (scanX - 92);
         inCard = 1'b1;
      end

      //Dealer card 3
      else if (dealerCount > 2 && scanX >= 119 && scanX < 144 && scanY >= 85 && scanY < 125) begin
         selectedCard = dealerCards[17:12];
         romAddress = (scanY - 85) * 25 + (scanX - 119);
         inCard = 1'b1;
      end

      //Dealer card 4
      else if (dealerCount > 3 && scanX >= 146 && scanX < 171 && scanY >= 85 && scanY < 125) begin
			selectedCard = dealerCards[23:18];
         romAddress = (scanY - 85) * 25 + (scanX - 146);
         inCard = 1'b1;
      end

      // Dealer card 5
      else if (dealerCount > 4 && scanX >= 173 && scanX < 198 && scanY >= 85 && scanY < 125) begin
			selectedCard = dealerCards[29:24];
         romAddress = (scanY - 85) * 25 + (scanX - 173);
         inCard = 1'b1;
		end

      // Dealer card 6
      else if (dealerCount > 5 && scanX >= 200 && scanX < 225 && scanY >= 85 && scanY < 125) begin
			selectedCard = dealerCards[35:30];
         romAddress = (scanY - 85) * 25 + (scanX - 200);
         inCard = 1'b1;
		end

      // Dealer card 7
      else if (dealerCount > 6 && scanX >= 227 && scanX < 252 && scanY >= 85 && scanY < 125) begin
			selectedCard = dealerCards[41:36];
         romAddress = (scanY - 85) * 25 + (scanX - 227);
         inCard = 1'b1;
		end

		//Player card 1
		else if (playerCount > 0 && scanX >= 65 && scanX < 90 && scanY >= 160 && scanY < 200) begin

			selectedCard = playerCards[5:0];
			romAddress = (scanY - 160) * 25 + (scanX - 65);
			inCard = 1'b1;
		end

		//Player card 2
		else if (playerCount > 1 && scanX >= 92 && scanX < 117 && scanY >= 160 && scanY < 200) begin
			selectedCard = playerCards[11:6];
			romAddress = (scanY - 160) * 25 + (scanX - 92);
			inCard = 1'b1;
		end

		//Player card 3
		else if (playerCount > 2 && scanX >= 119 && scanX < 144 && scanY >= 160 && scanY < 200) begin

			selectedCard = playerCards[17:12];
			romAddress = (scanY - 160) * 25 + (scanX - 119);
			inCard = 1'b1;
		end

		//Player card 4
		else if (playerCount > 3 && scanX >= 146 && scanX < 171 && scanY >= 160 && scanY < 200) begin

			selectedCard = playerCards[23:18];
			romAddress = (scanY - 160) * 25 + (scanX - 146);
			inCard = 1'b1;
		end	

		//Player card 5
		else if (playerCount > 4 && scanX >= 173 && scanX < 198 && scanY >= 160 && scanY < 200) begin

			selectedCard = playerCards[29:24];
			romAddress = (scanY - 160) * 25 + (scanX - 173);
			inCard = 1'b1;
		end

		//Player card 6
		else if (playerCount > 5 && scanX >= 200 && scanX < 225 && scanY >= 160 && scanY < 200) begin

			selectedCard = playerCards[35:30];
			romAddress = (scanY - 160) * 25 + (scanX - 200);
			inCard = 1'b1;
		end

		//Player card 7
		else if (playerCount > 6 && scanX >= 227 && scanX < 252 && scanY >= 160 && scanY < 200) begin

			selectedCard = playerCards[41:36];
			romAddress = (scanY - 160) * 25 + (scanX - 227);
			inCard = 1'b1;
		end

		selectedRank = selectedCard / 4;

	end
	
	//Register the ROM selection 
	always @(posedge CLOCK_50) begin
		if (!resetn) begin
			selectedRankDelayed <= 4'd0;
			inCardDelayed <= 1'b0;
			textPixelDelayed <= 1'b0;
		end
		else begin
			selectedRankDelayed <= selectedRank;
			inCardDelayed <= inCard;
			textPixelDelayed <= textPixel;
		end
	end
	
	always @(*) begin

		color = GREEN;

		if (textPixelDelayed) begin
        color = 9'b111111111;
		end
		
		else if (inCardDelayed) begin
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
