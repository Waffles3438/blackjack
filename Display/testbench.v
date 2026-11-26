`timescale 1ns / 1ps

module testbench ( );

    parameter CLOCK_PERIOD = 20;
    parameter RESOLUTION = "160x120";

    reg CLOCK_50;
    reg [9:0] SW;
    reg [3:0] KEY;

    wire [9:0] LEDR;

    wire [6:0] HEX2, HEX1, HEX0;
    wire [6:0] HEX5, HEX4, HEX3;

    wire [7:0] VGA_R;
    wire [7:0] VGA_G;
    wire [7:0] VGA_B;
    wire VGA_HS;
    wire VGA_VS;
    wire VGA_BLANK_N;
    wire VGA_SYNC_N;
    wire VGA_CLK;

    //Initialize the clock 
    initial begin
        CLOCK_50 <= 1'b0;
    end

    always begin : Clock_Generator
        #(CLOCK_PERIOD / 2)
        CLOCK_50 <= ~CLOCK_50;
    end

    initial begin

        //Initialize inputs, dont use switch but set to 0 so not random values  
        KEY <= 4'b1110;
        SW <= 10'b0;

        //Release reset
        #20 KEY[0] <= 1'b1;

    end

    //Instantiate Blackjack top module
     top U1 (.CLOCK_50(CLOCK_50), .SW(SW), .KEY(KEY), .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3), .HEX4(HEX4), .HEX5(HEX5), .LEDR(LEDR), .VGA_R(VGA_R), .VGA_G(VGA_G), .VGA_B(VGA_B), .VGA_HS(VGA_HS), .VGA_VS(VGA_VS), .VGA_BLANK_N(VGA_BLANK_N), .VGA_SYNC_N(VGA_SYNC_N), .VGA_CLK(VGA_CLK));


    defparam U1.RESOLUTION = RESOLUTION;

endmodule
