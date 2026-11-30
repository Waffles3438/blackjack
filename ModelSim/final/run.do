quit -sim
if {[file exists work]} { vdel -lib work -all }
vlib work

vlog ../../blackjack.v ../../keyboard/*.v ../../7segment/*.v ../../LSFR/LSFR.v ../../LSFR/shuffle.v
vlog ../../tb/PS2_keyboard.v fakeVGA.v testbench.v

vsim testbench

onerror {resume}
quietly WaveActivateNextPane {} 0
delete wave *
add wave -noupdate -divider {Testbench inputs}
add wave -noupdate /testbench/CLOCK_50
add wave -noupdate /testbench/KEY
add wave -noupdate /testbench/key_action
add wave -noupdate -radix hexadecimal /testbench/scan_code
add wave -noupdate -divider {Keyboard decoder}
add wave -noupdate /testbench/DUT/keyboardTest/release_key_detected
add wave -noupdate -radix hexadecimal /testbench/DUT/keyboardTest/last_data_received
add wave -noupdate -radix hexadecimal /testbench/DUT/keyCode
add wave -noupdate -divider {Game state: 00 SETBET, 01 PLAYER_TURN, 10 COMPUTER_TURN, 11 FINISH}
add wave -noupdate -radix binary /testbench/DUT/game_state
add wave -noupdate -divider {Player turn: 00 IDLE, 01 SEARCH, 10 FOUND}
add wave -noupdate -radix binary /testbench/DUT/shuffle_state
add wave -noupdate -divider {Computer turn: 00 IDLE, 01 SEARCH, 10 FOUND, 11 WAIT}
add wave -noupdate -radix binary /testbench/DUT/computer_state
add wave -noupdate -radix unsigned /testbench/DUT/waitCounter
add wave -noupdate -divider {Finish: 00 DETERMINE, 01 ANNOUNCE, 10 PLAY_AGAIN}
add wave -noupdate -radix binary /testbench/DUT/finish_state
add wave -noupdate -divider {Winner: 00 PLAYER, 01 COMPUTER, 10 TIE}
add wave -noupdate -radix binary /testbench/DUT/winner
add wave -noupdate -divider {Money}
add wave -noupdate -radix unsigned /testbench/DUT/betAmount
add wave -noupdate -radix unsigned /testbench/DUT/balance
add wave -noupdate -divider {Player}
add wave -noupdate -radix unsigned /testbench/DUT/playerTotal
add wave -noupdate -radix unsigned /testbench/DUT/playerCount
add wave -noupdate -radix unsigned /testbench/DUT/playerAces
add wave -noupdate -radix unsigned /testbench/DUT/playerCard0
add wave -noupdate -radix unsigned /testbench/DUT/playerCard1
add wave -noupdate -radix unsigned /testbench/DUT/playerCard2
add wave -noupdate -radix unsigned /testbench/DUT/playerCard3
add wave -noupdate -radix unsigned /testbench/DUT/playerCard4
add wave -noupdate -divider {Dealer}
add wave -noupdate -radix unsigned /testbench/DUT/computerTotal
add wave -noupdate -radix unsigned /testbench/DUT/dealerCount
add wave -noupdate -radix unsigned /testbench/DUT/computerAces
add wave -noupdate -radix unsigned /testbench/DUT/dealerCard0
add wave -noupdate -radix unsigned /testbench/DUT/dealerCard1
add wave -noupdate -radix unsigned /testbench/DUT/dealerCard2
add wave -noupdate -radix unsigned /testbench/DUT/dealerCard3
add wave -noupdate -radix unsigned /testbench/DUT/dealerCard4
add wave -noupdate /testbench/DUT/gameStart
add wave -noupdate /testbench/DUT/dealingDealer
add wave -noupdate -divider {Random number gen}
add wave -noupdate /testbench/DUT/findCard
add wave -noupdate /testbench/DUT/foundCard
add wave -noupdate -radix unsigned /testbench/DUT/currCard
add wave -noupdate -radix unsigned /testbench/DUT/randomCard/number
add wave -noupdate /testbench/DUT/usedCards
add wave -noupdate -divider {LEDs}
add wave -noupdate -radix unsigned /testbench/LEDR
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {6490 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 308
configure wave -valuecolwidth 55
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update

run -all
wave zoom full
