
`timescale 1ns / 1ps

module displayTestbench ();

    parameter CLOCK_PERIOD = 20;

    reg CLOCK_50;
    reg resetn;

    reg [5:0] dealerCard;
    reg [29:0] playerCards;
    reg [2:0] dealerCount;
    reg [2:0] playerCount;

    wire [7:0] x;
    wire [6:0] y;
    wire [8:0] color;
    wire write;

    initial begin
        CLOCK_50 = 1'b0;
    end

    always begin : Clock_Generator
        #(CLOCK_PERIOD / 2)
        CLOCK_50 = ~CLOCK_50;
    end

    //Tests
    initial begin

        //Initialize inputs
        resetn = 1'b0;
        dealerCard = 6'd0;
        playerCards = 30'd0;
        dealerCount = 3'd0;
        playerCount = 3'd0;

        //Release reset
        #40;
        resetn = 1'b1;

        //Empty screen 
        #400000;

        //Display dealer's first card
        dealerCard = 6'd8;
        dealerCount = 3'd1;
        #400000;

        //Display player's first card
        playerCards[5:0] = 6'd12;
        playerCount = 3'd1;
        #400000;

        //Display player's second card
        playerCards[11:6] = 6'd20;
        playerCount = 3'd2;
        #400000;

        //Display all five player cards
        playerCards[17:12] = 6'd28;
        playerCards[23:18] = 6'd36;
        playerCards[29:24] = 6'd44;
        playerCount = 3'd5;
        #400000;

        //Reset display
        resetn = 1'b0;
        dealerCount = 3'd0;
        playerCount = 3'd0;
        dealerCard = 6'd0;
        playerCards = 30'd0;

        #40;
        resetn = 1'b1;

        #400000;

    end

    //Instantiate Blackjack display
    blackjackDisplay U1 (
        .CLOCK_50(CLOCK_50),
        .resetn(resetn),
        .x(x),
        .y(y),
        .color(color),
        .write(write),
        .dealerCard(dealerCard),
        .playerCards(playerCards),
        .dealerCount(dealerCount),
        .playerCount(playerCount));

endmodule
