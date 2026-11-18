
module blackjackDisplay (CLOCK_50, resetn, x, y, color, write); 
    
    input wire CLOCK_50;
    input wire resetn;

    output reg [7:0] x;
    output reg [6:0] y;
    output reg [8:0] color;
    output wire write;

    //Screen dimensions: 160 x 120
    parameter screenWidth  = 160;
    parameter screenHeight = 120;

    //9-bit RGB colours
    parameter GREEN = 9'b000111000;
    parameter WHITE = 9'b111111111;

    // Continuously draw the current pixel
    assign write = resetn;

    always @(*) begin
        color = GREEN;

        //Dealer card 1
        if (x >= 35 && x < 60 &&
            y >= 12 && y < 52)
            color = WHITE;

        //Dealer card 2
        else if (x >= 70 && x < 95 &&
                 y >= 12 && y < 52)
            color = WHITE;

        //Player card 1
        else if (x >= 35 && x < 60 &&
                 y >= 68 && y < 108)
            color = WHITE;

        //Player card 2
        else if (x >= 70 && x < 95 &&
                 y >= 68 && y < 108)
            color = WHITE;
    end

    //Scan through the entire screen
    always @(posedge CLOCK_50) begin

        if (!resetn) begin
            x <= 0;
            y <= 0;
        end

        else begin
            if (x == screenWidth - 1) begin
                x <= 0;
                if (y == screenHeight - 1)
                    y <= 0;
                else
                    y <= y + 1'b1;
            end

            else begin
                x <= x + 1'b1;
            end
        end
    end

endmodule
