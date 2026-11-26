module blackjack(CLOCK_50, KEY, PS2_CLK, PS2_DAT, HEX0, HEX1, LEDR, dealerCard, playerCards, dealerCount, playerCount, VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK);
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
	
	//Physical VGA outputs 
	output wire [7:0] VGA_R;
   	output wire [7:0] VGA_G;
   	output wire [7:0] VGA_B;
   	output wire VGA_HS;
   	output wire VGA_VS;
   	output wire VGA_BLANK_N;
   	output wire VGA_SYNC_N;
   	output wire VGA_CLK;
	
	output wire [5:0] dealerCard; 
	output wire [29:0] playerCards; 
	output reg [2:0] dealerCount; 
	output reg [2:0] playerCount; 
	
	// keyboard inputs
	wire [7:0] keyCode;
	
	// bet amount
	reg [7:0] counter = 8'b1;
	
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

	reg [5:0] playerCard0;
	reg [5:0] playerCard1;
	reg [5:0] playerCard2;
	reg [5:0] playerCard3;
	reg [5:0] playerCard4; 

	reg gameStart = 1'b0; 
	reg dealingDealer = 1'b0; 
	
	parameter RESOLUTION = "160x120";
   parameter COLOR_DEPTH = 9;

   //Internal VGA signals
   wire [7:0] x;
   wire [6:0] y;
   wire [8:0] color;
   wire write;

	assign dealerCard = dealerCard0;

	assign playerCards = {playerCard4, playerCard3, playerCard2, playerCard1, playerCard0}; 
		
	// get keyboard inputs
	keyboard_decoder keyboardTest (CLOCK_50, KEY, PS2_CLK, PS2_DAT, keyCode);
	
	// display bet amount
	bet_display b_display (counter, HEX0, HEX1);
	
	// getting a random card
	shuffle randomCard(CLOCK_50, usedCards, currCard, findCard, foundCard, KEY[0]);
	
	// FSM for shuffling
	localparam shuffle_IDLE = 2'b00, shuffle_SEARCH = 2'b01, shuffle_FOUND = 2'b10;
	reg [1:0] curr = shuffle_IDLE;
	
	// FSM for game
	localparam SETBET = 2'b00, PLAYER_TURN = 2'b01, COMPUTER_TURN = 2'b10, FINISH = 2'b11;
	reg [1:0] game_state = SETBET;
	
	// game logic
	always @(posedge CLOCK_50) begin

		if(~KEY[0]) begin // reset everything
			usedCards <= 52'b0;
			findCard <= 1'b0;
			counter <= 8'b1;
			curr <= shuffle_IDLE;
			game_state <= SETBET;

			dealerCount <= 3'd0; 
			playerCount <= 3'd0; 

			dealerCard0 <= 6'b0;
			dealerCard1 <= 6'b0;
			dealerCard2 <= 6'b0;
			dealerCard3 <= 6'b0;
			dealerCard4 <= 6'b0;

			playerCard0 <= 6'b0;
			playerCard1 <= 6'b0;
			playerCard2 <= 6'b0;
			playerCard3 <= 6'b0;
			playerCard4 <= 6'b0;

			gameStart <= 1'b0; 
			dealingDealer <= 1'b0; 
			LEDR[5:0] <= 6'b0; 

		end else begin

			case(game_state)

				SETBET: begin
					if(keyCode == 8'h1C) begin // A - add
						if(counter < 8'd99) counter <= counter + 1'b1;
					end else if(keyCode == 8'h1B) begin // S - subtract
						if(counter > 8'd1) counter <= counter - 1'b1;
					end else if(keyCode == 8'h5A) begin // Enter - confirm bet
						game_state <= PLAYER_TURN;
					end
				end

				PLAYER_TURN: begin
					if(keyCode == 8'h12) begin // Shift - stand
						// Player stands
					end else begin

					case(curr) 
						shuffle_IDLE: if(keyCode == 8'h33 && playerCount < 3'd5) begin
										if(!gameStart) 
											dealingDealer <= 1'b1; 
										else 
											dealingDealer <= 1'b0; 

											findCard <= 1'b1;
											curr <= shuffle_SEARCH;
										end

						shuffle_SEARCH: if(foundCard & ~findCard) begin // ~findCard delays it by 1 cycle so currCard can update properly
											curr <= shuffle_FOUND;
										end else begin
											findCard <= 1'b0;
											curr <= shuffle_SEARCH;
										end

						shuffle_FOUND: begin
										usedCards[currCard] <= 1'b1;

										if(dealingDealer) begin
											dealerCard0 <= currCard; 
											dealerCount <= 3'd1; 
											gameStart <= 1'b1; 
											dealingDealer <= 1'b0; 
											findCard <= 1'b1; 
											curr <= shuffle_SEARCH; 

										end else begin 
											case(playerCount)
												3'd0: playerCard0 <= currCard;
												3'd1: playerCard1 <= currCard;
												3'd2: playerCard2 <= currCard;
												3'd3: playerCard3 <= currCard;
												3'd4: playerCard4 <= currCard;
											endcase

											playerCount <= playerCount + 1'b1; 
												LEDR[5:0] <= currCard;
												curr <= shuffle_IDLE;
											end
										end

						default: curr <= shuffle_IDLE;
					endcase
				end
			end
		endcase

		if (usedCards == {52{1'b1}}) usedCards <= 52'b0; // reset list
		end
		LEDR[9:6] <= 4'b0000;
	end
	
	//Blackjack display 
   blackjackDisplay display (.CLOCK_50(CLOCK_50), .resetn(KEY[0]), .x(x), .y(y), .color(color), .write(write), .dealerCard(dealerCard), .playerCards(playerCards), .dealerCount(dealerCount), .playerCount(playerCount));

   //VGA adapter
   vga_adapter VGA (.resetn(KEY[0]), .clock(CLOCK_50), .color(color), .x(x), .y(y), .write(write), .VGA_R(VGA_R), .VGA_G(VGA_G), .VGA_B(VGA_B), .VGA_HS(VGA_HS), .VGA_VS(VGA_VS), .VGA_BLANK_N(VGA_BLANK_N), .VGA_SYNC_N(VGA_SYNC_N), .VGA_CLK(VGA_CLK));

   defparam VGA.RESOLUTION = RESOLUTION;
   defparam VGA.COLOR_DEPTH = COLOR_DEPTH;

endmodule