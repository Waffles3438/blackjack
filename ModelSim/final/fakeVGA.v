module blackjackDisplay(input CLOCK_50, resetn, output [7:0] x, output [6:0] y, output [8:0] color, output write,
                        input [5:0] dealerCard, input [29:0] playerCards, input [2:0] dealerCount, playerCount);
endmodule

module vga_adapter(input resetn, clock, input [8:0] color, input [7:0] x, input [6:0] y, input write,
                   output [7:0] VGA_R, VGA_G, VGA_B, output VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK);
    parameter RESOLUTION = "160x120";
    parameter COLOR_DEPTH = 9;
endmodule