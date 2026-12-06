DISCLAIMER: We do not want to get academic offenses, so do NOT copy our work. If anyone decides to submit this work as your own, Sowran and I are not liable for any repercussions.

# Blackjack on the DE1-SoC

A one-player blackjack game written in Verilog for the Terasic DE1-SoC (Cyclone V) FPGA, made for ECE241. You play against the dealer with a PS/2 keyboard, and the table is drawn on a VGA monitor.

![Betting screen](media/photo1.jpg)

| Dealt hand | Max bet |
|---|---|
| ![Hand in play](media/photo2.jpg) | ![Another hand](media/photo3.jpg) |

**Demo video:** [media/demo.mp4](media/demo.mp4)

## How to play

| Key | Action |
|---|---|
| `A` / `S` | Raise / lower the bet (1–99, never more than your balance) |
| `Space` (while betting) | Max bet: 99, or your whole balance if it's less |
| `Enter` | Confirm the bet |
| `Space` (your turn) | Hit (the first hit also deals the dealer's card) |
| `Left Shift` | Stand (after at least 1 card) |
| `Space` (after the result) | Play again |
| `KEY0` | Reset everything |

- You start with a balance of 200. A win adds your bet, a loss subtracts it, and a tie changes nothing.
- Aces count as 11, or 1 if 11 would bust.
- The dealer draws until reaching 17 or more, waiting one second between cards.
- Each hand can hold up to 7 cards.
- The game ends when your balance reaches 0, or when it goes over 999 (you beat the house).
- The current bet is also shown on `HEX1`/`HEX0`.

## Hardware

- DE1-SoC board
- PS/2 keyboard
- VGA monitor (320×240, 9-bit colour)

## Building

1. Open `blackjack.qpf` in Quartus Prime 18.1 Lite.
2. Compile (top-level entity: `blackjack`).
3. Program `output_files/blackjack.sof` onto the 5CSEMA5 device with the Programmer in JTAG mode.

## Project layout

| Path | Contents |
|---|---|
| `blackjack.v` | Top level: game state machine (bet → player turn → dealer turn → finish) |
| `keyboard/` | PS/2 controller and scan-code decoder |
| `LSFR/` | LFSR random number generator and card shuffler |
| `Display/` | VGA adapter, card/text renderer, card image ROMs |
| `blackjack_card_mif_files/` | Card images as memory initialization files |
| `7segment/` | Bet display on the HEX digits |
| `sim/`, `tb/` | DESim simulation setup and testbench |
| `ModelSim/` | ModelSim testbenches from earlier milestones |
