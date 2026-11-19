if {[file exists work]} { vdel -lib work -all }
vlib work

# compile
vlog testbench.v
vlog ../../tb/PS2_keyboard.v
vlog ../../blackjack.v
vlog ../../keyboard/*.v
vlog ../../7segment/*.v

# simulate
vsim testbench

# waves, in the order the data flows
delete wave *

add wave -divider "Testbench inputs"
add wave /testbench/CLOCK_50
add wave /testbench/KEY
add wave /testbench/key_action
add wave -radix hex /testbench/scan_code

add wave -divider "Fake keyboard"
add wave -radix unsigned /testbench/KB/FIFO_depth
add wave /testbench/ps2_clk
add wave /testbench/ps2_dat

add wave -divider "PS2_Controller output"
add wave /testbench/DUT/keyboardTest/ps2_key_pressed
add wave -radix hex /testbench/DUT/keyboardTest/ps2_key_data

add wave -divider "Keyboard decoder"
add wave /testbench/DUT/keyboardTest/release_key_detected
add wave -radix hex /testbench/DUT/keyboardTest/last_data_received
add wave -radix unsigned /testbench/DUT/counter

add wave -divider "7-segment"
add wave -radix unsigned /testbench/DUT/b_display/tens_digit
add wave -radix unsigned /testbench/DUT/b_display/ones_digit
add wave /testbench/HEX1
add wave /testbench/HEX0

run -all