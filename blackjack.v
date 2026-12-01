module blackjack(CLOCK_50, KEY, PS2_CLK, PS2_DAT, HEX0, HEX1, LEDR, dealerCards, playerCards, dealerCount, playerCount, VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK);
   input CLOCK_50;             // DE-series 50 MHz clock signal
   input wire [3:0] KEY;       // DE-series pushbuttons
	
	// PS2 Controller
	inout PS2_CLK;
	inout PS2_DAT; 
	
	// DE-series HEX displays
	output wire [6:0] HEX0;     
	output wire [6:0] HEX1;
	
	// LEDR
	output reg [9:0] LEDR;
	
	// keyboard inputs
	wire [7:0] keyCode;
	
	// bet amount
	reg [7:0] betAmount = 8'b1;
	// balance 
	reg [10:0] balance = 11'd200;
	
	
	// shuffling
	wire [5:0] currCard;
	wire foundCard;
	reg [51:0] usedCards = 52'b0;
	reg findCard = 1'b0;

	reg [5:0] dealerCard0;
	reg [5:0] dealerCard1;
	reg [5:0] dealerCard2;
	reg [5:0] dealerCard3;
	reg [5:0] dealerCard4;
	reg [5:0] dealerCard5;
	reg [5:0] dealerCard6;

	reg [5:0] playerCard0;
	reg [5:0] playerCard1;
	reg [5:0] playerCard2;
	reg [5:0] playerCard3;
	reg [5:0] playerCard4; 
	reg [5:0] playerCard5;
	reg [5:0] playerCard6;

	reg gameStart = 1'b0; 
	reg dealingDealer = 1'b0; 
	
	//Physical VGA outputs 
	output wire [7:0] VGA_R;
	output wire [7:0] VGA_G;
	output wire [7:0] VGA_B;
	output wire VGA_HS;
	output wire VGA_VS;
	output wire VGA_BLANK_N;
	output wire VGA_SYNC_N;
	output wire VGA_CLK;
	
	output wire [41:0] dealerCards; 
	output wire [41:0] playerCards; 
	output reg [2:0] dealerCount; 
	output reg [2:0] playerCount; 
	
	parameter RESOLUTION = "320x240";
	parameter COLOR_DEPTH = 9;

	//Internal VGA signals
	wire [8:0] x;
	wire [7:0] y;
	wire [8:0] color;
	wire write;

	//VGA adapter
	vga_adapter VGA (.resetn(KEY[0]), .clock(CLOCK_50), .color(color), .x(x), .y(y), .write(write), .VGA_R(VGA_R), .VGA_G(VGA_G), .VGA_B(VGA_B), .VGA_HS(VGA_HS), .VGA_VS(VGA_VS), .VGA_BLANK_N(VGA_BLANK_N), .VGA_SYNC_N(VGA_SYNC_N), .VGA_CLK(VGA_CLK));

	defparam VGA.RESOLUTION = RESOLUTION;
	defparam VGA.COLOR_DEPTH = COLOR_DEPTH;

	assign dealerCards = {dealerCard6, dealerCard5, dealerCard4, dealerCard3, dealerCard2, dealerCard1, dealerCard0};

	assign playerCards = {playerCard6, playerCard5, playerCard4, playerCard3, playerCard2, playerCard1, playerCard0}; 
		
	// get keyboard inputs
	keyboard_decoder keyboardTest (CLOCK_50, KEY, PS2_CLK, PS2_DAT, keyCode);
	
	// display bet amount
	bet_display b_display (betAmount, HEX0, HEX1);
	
	// getting a random card
	shuffle randomCard(CLOCK_50, usedCards, currCard, findCard, foundCard, KEY[0]);
	
	// FSM for PLAYER_TURN
	localparam shuffle_IDLE = 2'b00, shuffle_SEARCH = 2'b01, shuffle_FOUND = 2'b10;
	reg [1:0] shuffle_state = shuffle_IDLE;
	reg [2:0] playerAces = 0;
	
	// FSM for game
	localparam SETBET = 2'b00, PLAYER_TURN = 2'b01, COMPUTER_TURN = 2'b10, FINISH = 2'b11;
	reg [1:0] game_state = SETBET;
	reg [6:0] playerTotal = 7'b0;
	
	// FSM for COMPUTER_TURN
	localparam COMPUTER_IDLE = 2'b00, COMPUTER_SEARCH = 2'b01, COMPUTER_FOUND = 2'b10, WAIT = 2'b11;
	reg [1:0] computer_state = COMPUTER_IDLE;
	reg [25:0] waitCounter = 26'b0;
	reg [6:0] computerTotal = 7'b0;
	reg [2:0] computerAces = 0;
	parameter WAIT_TIME = 26'd49999999;
	
	// FSM for FINISH
	localparam DETERMINE_WINNER = 2'b00, ANNOUNCE_WINNER = 2'b01, PLAY_AGAIN = 2'b10;
	reg [1:0] finish_state = DETERMINE_WINNER;
	localparam PLAYER_WINNER = 2'b00, COMPUTER_WINNER = 2'b01, TIE = 2'b10;
	reg [1:0] winner;
	
	wire showWinner; 
	assign showWinner = (game_state == FINISH && finish_state == PLAY_AGAIN);
	
	//Blackjack display 
	blackjackDisplay display (.CLOCK_50(CLOCK_50), .resetn(KEY[0]), .x(x), .y(y), .color(color), .write(write), .dealerCards(dealerCards), .playerCards(playerCards), .dealerCount(dealerCount), .playerCount(playerCount), .betAmount(betAmount), .balance(balance), .dealerTotal(computerTotal), .playerTotal(playerTotal), .winner(winner), .showWinner(showWinner));
	
	// game logic
	always @(posedge CLOCK_50) begin

		if(~KEY[0]) begin // reset everything
			usedCards <= 52'b0;
			findCard <= 1'b0;
			betAmount <= 8'b1;
			balance <= 11'd200;
			shuffle_state <= shuffle_IDLE;
			finish_state <= DETERMINE_WINNER;
			computer_state <= COMPUTER_IDLE;
			game_state <= SETBET;
			playerTotal <= 0;
			computerTotal <= 0;
			waitCounter <= 0;
			playerAces <= 0;
			computerAces <= 0;

			dealerCount <= 3'd0; 
			playerCount <= 3'd0; 

			dealerCard0 <= 6'b0;
			dealerCard1 <= 6'b0;
			dealerCard2 <= 6'b0;
			dealerCard3 <= 6'b0;
			dealerCard4 <= 6'b0;
			dealerCard5 <= 6'b0;
			dealerCard6 <= 6'b0;

			playerCard0 <= 6'b0;
			playerCard1 <= 6'b0;
			playerCard2 <= 6'b0;
			playerCard3 <= 6'b0;
			playerCard4 <= 6'b0;
			playerCard5 <= 6'b0;
			playerCard6 <= 6'b0;

			gameStart <= 1'b0; 
			dealingDealer <= 1'b0; 

		end else begin

			case(game_state)
				SETBET: begin
					if(keyCode == 8'h1C) begin // A - add
						if(betAmount < 8'd99 & betAmount < balance) betAmount <= betAmount + 1'b1;
					end else if(keyCode == 8'h1B) begin // S - subtract
						if(betAmount > 8'd1) betAmount <= betAmount - 1'b1;
					end else if(keyCode == 8'h29) begin // Space - Max bet!!!
						if(balance >= 99) betAmount <= 99;
						else betAmount <= balance;
					end else if(keyCode == 8'h5A) begin // Enter - confirm bet
						game_state <= PLAYER_TURN;
					end
				end

				PLAYER_TURN: begin
									case(shuffle_state) 
										shuffle_IDLE:	if(keyCode == 8'h33 && playerCount < 3'd7) begin
																if(!gameStart) 
																	dealingDealer <= 1'b1; 
																else 
																	dealingDealer <= 1'b0; 
																findCard <= 1'b1;
																shuffle_state <= shuffle_SEARCH;
															end else if(keyCode == 8'h12 & playerCount > 1) // player stands, so player turn ends and is now computer turn
																game_state <= COMPUTER_TURN;
															else if (playerTotal > 21) begin // player busts
																if(playerAces > 0) begin
																	playerTotal <= playerTotal - 7'd10;
																	playerAces <= playerAces - 1'b1;
																end else
																	game_state <= FINISH; 
															end
										shuffle_SEARCH:	if(foundCard & ~findCard) begin // ~findCard delays it by 1 cycle so currCard can update properly
																	shuffle_state <= shuffle_FOUND;
																end else begin
																	findCard <= 1'b0;
																	shuffle_state <= shuffle_SEARCH;
																end
										shuffle_FOUND: begin
																usedCards[currCard] <= 1'b1;
																if(dealingDealer) begin
																	dealerCard0 <= currCard;
																	if(currCard < 4) 
																		computerAces <= computerAces + 1'b1;
																	if(currCard / 4 == 0) // aces are 11
																		computerTotal <= computerTotal + 7'd11;
																	else if(currCard / 4 >= 10) // royals are 10
																		computerTotal <= computerTotal + 7'd10;
																	else // value of card
																		computerTotal <= computerTotal + currCard / 4 + 7'd1;
																	dealerCount <= 3'd1; 
																	gameStart <= 1'b1; 
																	dealingDealer <= 1'b0; 
																	findCard <= 1'b1; 
																	shuffle_state <= shuffle_SEARCH; 
																end else begin 
																	case(playerCount)
																		3'd0: playerCard0 <= currCard;
																		3'd1: playerCard1 <= currCard;
																		3'd2: playerCard2 <= currCard;
																		3'd3: playerCard3 <= currCard;
																		3'd4: playerCard4 <= currCard;
																		3'd5: playerCard5 <= currCard;
																		3'd6: playerCard6 <= currCard;
																	endcase
																	if(currCard < 4)
																		playerAces <= playerAces + 1'b1;
																	if(currCard / 4 == 0) // aces are 11
																		playerTotal <= playerTotal + 7'd11;
																	else if(currCard / 4 >= 10) // royals are 10
																		playerTotal <= playerTotal + 7'd10;
																	else // value of card
																		playerTotal <= playerTotal + currCard / 4 + 7'd1;
																	playerCount <= playerCount + 1'b1; 
																	shuffle_state <= shuffle_IDLE;
																end
															end
															
										default: shuffle_state <= shuffle_IDLE;
									endcase
								end
				COMPUTER_TURN: begin
										case(computer_state)
											COMPUTER_IDLE: begin // dealer cannot hit above 16 and busts if above 21, other wise we get a card
																	if(computerTotal > 21) begin
																		if(computerAces > 0) begin
																			computerTotal <= computerTotal - 7'd10;
																			computerAces <= computerAces - 1'b1;
																		end else
																			game_state <= FINISH; 
																	end else if(computerTotal > 16)
																		game_state <= FINISH;
																	else if(dealerCount < 7) begin
																		findCard <= 1'b1;
																		computer_state <= COMPUTER_SEARCH;
																	end else
																		game_state <= FINISH;
																end
											COMPUTER_SEARCH:	begin
																		if(foundCard & ~findCard) begin // ~findCard delays it by 1 cycle so currCard can update properly
																			computer_state <= COMPUTER_FOUND;
																		end else begin
																			findCard <= 1'b0;
																			computer_state <= COMPUTER_SEARCH;
																		end
																	end
											COMPUTER_FOUND:	begin
																		usedCards[currCard] <= 1'b1;
																		if(currCard < 4)
																			computerAces <= computerAces + 1'b1;
																		case(dealerCount)
																			3'd0: dealerCard0 <= currCard;
																			3'd1: dealerCard1 <= currCard;
																			3'd2: dealerCard2 <= currCard;
																			3'd3: dealerCard3 <= currCard;
																			3'd4: dealerCard4 <= currCard;
																			3'd5: dealerCard5 <= currCard;
																			3'd6: dealerCard6 <= currCard;
																		endcase
																		if(currCard / 4 == 0) // aces are 11
																			computerTotal <= computerTotal + 7'd11;
																		else if(currCard / 4 >= 10) // royals are 10
																			computerTotal <= computerTotal + 7'd10;
																		else // value of card
																			computerTotal <= computerTotal + currCard / 4 + 7'd1;
																		waitCounter <= 0;
																		dealerCount <= dealerCount + 1;
																		computer_state <= WAIT;
																	end
											WAIT:	begin // wait 1s before getting another card
														waitCounter <= waitCounter + 26'b1;
														if(waitCounter == WAIT_TIME)
															computer_state <= COMPUTER_IDLE;
													end
										endcase
									end
				FINISH:	begin
								case(finish_state)
									DETERMINE_WINNER:	begin
																if(playerTotal > 21) // player busts
																	winner <= COMPUTER_WINNER;
																else if(computerTotal > 21) // computer busts
																	winner <= PLAYER_WINNER;
																else if(playerTotal > computerTotal) // player total is larger
																	winner <= PLAYER_WINNER;
																else if(computerTotal > playerTotal) // computer total is larger
																	winner <= COMPUTER_WINNER;
																else // tie
																	winner <= TIE;
																finish_state <= ANNOUNCE_WINNER;
															end
									ANNOUNCE_WINNER:	begin
																if(winner == TIE) 
																	; // print on screen no one wins
																else if(winner == COMPUTER_WINNER) begin
																	balance <= balance - betAmount;
																	// print on screen computer wins
																end else begin

																	balance <= balance + betAmount;
																	// print on you win or something
																end
																finish_state <= PLAY_AGAIN;
															end
									PLAY_AGAIN:	begin
														if(keyCode == 8'h2D) begin
															if(balance == 0)
																; // display like you are garbage or something bc how tf u losing lmao
															else if(balance > 999)
																; // display you beat the house or something
															else begin
																// reset FSMs
																shuffle_state <= shuffle_IDLE;
																finish_state <= DETERMINE_WINNER;
																computer_state <= COMPUTER_IDLE;
																game_state <= SETBET;
																
																// reset values EXCEPT balance
																playerTotal <= 7'b0;
																computerTotal <= 7'b0;
																usedCards <= 52'b0;
																findCard <= 1'b0;
																betAmount <= 8'b1;
																dealerCount <= 3'd0; 
																playerCount <= 3'd0; 
																waitCounter <= 0;
																playerAces <= 0;
																computerAces <= 0;

																dealerCard0 <= 6'b0;
																dealerCard1 <= 6'b0;
																dealerCard2 <= 6'b0;
																dealerCard3 <= 6'b0;
																dealerCard4 <= 6'b0;
																dealerCard5 <= 6'b0;
																dealerCard6 <= 6'b0;

																playerCard0 <= 6'b0;
																playerCard1 <= 6'b0;
																playerCard2 <= 6'b0;
																playerCard3 <= 6'b0;
																playerCard4 <= 6'b0;
																playerCard5 <= 6'b0;
																playerCard6 <= 6'b0;

																gameStart <= 1'b0; 
																dealingDealer <= 1'b0; 
															end
														end
													end
								endcase
							end
			endcase
		end
		LEDR[9:0] <= 4'b0000;
	end

endmodule