# FPGA Pong

A real-time two-player Pong game implemented in VHDL on a Xilinx Spartan-3E FPGA, driving a 640x480 VGA display at 60 Hz with no frame buffer.

## How It Works

**VGA signal generation** - The 50 MHz board clock is divided by 2 to produce a 25 MHz pixel clock. Two counters scan the 800x525 raster frame (HD=640, HFP=16, HSP=96, HBP=48 / VD=480, VFP=10, VSP=2, VBP=33). H_sync and V_sync go low during their respective sync pulse windows. A `Video_On` flag gates RGB output to the active 640x480 region; blanking pixels output black.

**RGB output** - R_OUT, G_OUT, B_OUT are each 8 bits. All colors are full-scale: green field, white border, red paddle 1, blue paddle 2, yellow ball, red ball during a goal pause.

**Ball physics** - Ball velocity is an integer pair (x_velocity, y_velocity), each always +1 or -1, producing strict 45-degree diagonal motion. Position updates every 3 ms (150,000 pixel clock cycles via `ball_delay_counter`). Horizontal wall hits invert `ball_y_velocity`; vertical wall hits invert `ball_x_velocity`. A goal opening runs from y=160 to y=320 on each side; when the ball passes through, velocity freezes for 20 update ticks (`pause_delay`) then the ball resets to center (320, 240) and relaunches.

**Player control** - Four switches: SW0 (Player 1 direction) + SW1 (Player 1 ready) and SW2 (Player 2 ready) + SW3 (Player 2 direction). Input is sampled every 6 ms (`input_delay_counter` at 300,000 cycles). READY must be held to enable movement; releasing it snaps the paddle back to y=240. Motion is clamped to y in [80, 400].

## Key Implementation Details

- Pixel clock: `counter mod 2` toggles `Pixel_Clk` on each 50 MHz rising edge.
- Five independent `process(Pixel_Clk)` blocks handle: H/V counters, H_sync, V_sync, Video_On, pixel drawing, ball physics, and paddle input.
- Drawing is a priority-encoded if/elsif chain over (x, y) evaluated every pixel clock; no frame buffer is used.
- Collision detection is purely combinational: paddle hits check `ball_y` against `player_y +/- 50` and `ball_x` against the paddle x-span in a single conditional expression, inverting x_velocity on contact.
- Goal scoring: `pause_counter` increments each ball-update tick after a goal; at `pause_delay` (20 ticks) the ball resets.
- Xilinx ChipScope ILA captures 48 bits per cycle: pixel clock, H/V counters (10 bits each), H_sync, V_sync, Video_On, R/G/B (8 bits each) for in-circuit debugging.

## Module Hierarchy

pong (pong.vhd) -- top-level: VGA timing, game logic, RGB mux
├── icon (ipcore_dir/icon.vhd) -- Xilinx ChipScope ICON controller
└── ila (ipcore_dir/ila.vhd) -- 48-bit integrated logic analyzer

## Demo

![Gameplay](screenshot/gameplay.jpg)

## Tools

VHDL - Xilinx ISE 13.4 - Xilinx Spartan-3E FPGA
