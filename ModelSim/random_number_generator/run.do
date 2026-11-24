onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -divider {Testbench inputs}
add wave -noupdate /testbench/CLOCK_50
add wave -noupdate /testbench/KEY
add wave -noupdate /testbench/key_action
add wave -noupdate -radix hexadecimal /testbench/scan_code
add wave -noupdate -divider {Fake keyboard}
add wave -noupdate -radix unsigned /testbench/KB/FIFO_depth
add wave -noupdate /testbench/ps2_clk
add wave -noupdate /testbench/ps2_dat
add wave -noupdate -divider {PS2_Controller output}
add wave -noupdate /testbench/DUT/keyboardTest/ps2_key_pressed
add wave -noupdate -radix hexadecimal /testbench/DUT/keyboardTest/ps2_key_data
add wave -noupdate -divider {Keyboard decoder}
add wave -noupdate /testbench/DUT/keyboardTest/release_key_detected
add wave -noupdate -radix hexadecimal /testbench/DUT/keyboardTest/last_data_received
add wave -noupdate -radix unsigned /testbench/DUT/counter
add wave -noupdate -divider {Random number gen}
add wave -noupdate -radix binary /testbench/DUT/curr
add wave -noupdate /testbench/DUT/randomCard/clk
add wave -noupdate /testbench/DUT/randomCard/resetn
add wave -noupdate /testbench/DUT/randomCard/findCard
add wave -noupdate /testbench/DUT/randomCard/usedCards
add wave -noupdate /testbench/DUT/randomCard/foundCard
add wave -noupdate -radix unsigned /testbench/DUT/randomCard/currCard
add wave -noupdate -radix unsigned /testbench/DUT/randomCard/number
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
WaveRestoreZoom {0 ns} {22344 ns}
