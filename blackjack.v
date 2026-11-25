module blackjack(CLOCK_50, KEY, PS2_CLK, PS2_DAT, HEX0, HEX1, LEDR);
   input CLOCK_50;             // DE-series 50 MHz clock signal
   input wire [3:0] KEY;       // DE-series pushbuttons
	
	// PS2 Controller
	inout	PS2_CLK;
	inout PS2_DAT; 
	
	// DE-series HEX displays
	output wire [6:0] HEX0;     
	output wire [6:0] HEX1;
	
	// LEDR
	output reg [9:0] LEDR;
	
	// keyboard inputs
	wire [7:0] keyCode;
	
	// bet amount
	reg [7:0] counter = 8'b1;
	
	// shuffling
	wire [5:0] currCard;
	wire foundCard;
	reg [51:0] usedCards;
	reg findCard = 1'b0;
		
	// get keyboard inputs
	keyboard_decoder keyboardTest (CLOCK_50, KEY, PS2_CLK, PS2_DAT, keyCode);
	
	// display bet amount
	bet_display b_display (counter, HEX0, HEX1);
	
	// getting a random card
	shuffle randomCard(CLOCK_50, usedCards, currCard, findCard, foundCard, KEY[0]);
	
	// FSM for shuffling
	localparam shuffle_IDLE = 2'b00, shuffle_SEARCH = 2'b01, shuffle_FOUND = 2'b10;
	reg [1:0] shuffle_state = shuffle_IDLE;
	
	// FSM for game
	localparam SETBET = 2'b00, PLAYER_TURN = 2'b01, COMPUTER_TURN = 2'b10, FINISH = 2'b11;
	reg [1:0] game_state = SETBET;
	
	// game logic
	always @(posedge CLOCK_50) begin
	
		case(game_state)
			SETBET:			if(keyCode == 8'h1C) begin // A - add
									if(counter < 8'd99) counter <= counter + 1'b1;
								end else if(keyCode == 8'h1B) begin // S - subtract
									if(counter > 8'd1) counter <= counter - 1'b1;
								end else if(keyCode == 8'h5A) begin // set bet, go to PLAYER_TURN state
									game_state <= PLAYER_TURN;
								end
			PLAYER_TURN:	case(shuffle_state) 
									shuffle_IDLE: 		if(keyCode == 8'h33) begin
																findCard <= 1'b1;
																shuffle_state <= shuffle_SEARCH;
															end else if(keyCode == 8'h12) begin 
																game_state <= COMPUTER_TURN; // stand -> go to next game state (COMPUTER_TURN)
															end
									shuffle_SEARCH:	if(foundCard & ~findCard) begin // ~findCard delays it by 1 cycle so currCard can update properly
																shuffle_state <= shuffle_FOUND;
															end else begin
																findCard <= 1'b0;
																shuffle_state <= shuffle_SEARCH;
															end
									shuffle_FOUND:		begin
																LEDR[5:0] <= currCard;
																shuffle_state <= shuffle_IDLE;
																usedCards[currCard] <= 1;
															end
									default: shuffle_state <= shuffle_IDLE;
								endcase
			COMPUTER_TURN: ; // something
			FINISH: ; // SOMETHING
		endcase

	
		if(~KEY[0]) begin // reset everything
			usedCards <= 52'b0;
			findCard <= 1'b0;
			counter <= 8'b1;
			shuffle_state <= shuffle_IDLE;
			game_state <= SETBET;
			LEDR[5:0] <= 5'b0;
		end else if (usedCards == {52{1'b1}}) usedCards <= 52'b0; // reset list
		
		LEDR[9:6] <= 4'b0000;
		
	end

endmodule