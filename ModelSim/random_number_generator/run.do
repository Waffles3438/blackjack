quit -sim
if {[file exists work]} { vdel -lib work -all }
vlib work

vlog ../../blackjack.v ../../keyboard/*.v ../../7segment/*.v ../../LSFR/LSFR.v ../../LSFR/shuffle.v
vlog ../../tb/PS2_keyboard.v testbench.v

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
add wave -noupdate -radix unsigned /testbench/DUT/counter
add wave -noupdate -divider {Random number gen}
add wave -noupdate -radix binary /testbench/DUT/shuffle_state
add wave -noupdate /testbench/DUT/randomCard/findCard
add wave -noupdate /testbench/DUT/randomCard/usedCards
add wave -noupdate /testbench/DUT/randomCard/foundCard
add wave -noupdate -radix unsigned /testbench/DUT/randomCard/currCard
add wave -noupdate -radix unsigned /testbench/DUT/randomCard/number
add wave -noupdate -divider {Game state}
add wave -noupdate -radix binary /testbench/DUT/game_state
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
