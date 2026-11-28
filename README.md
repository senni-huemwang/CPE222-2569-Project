# Flappy Pigeon : Voice & Arrowpad & Accelerometer FPGA Game
### CPE 222: Digital Electronics and Logic Design

A retro pixel-art **Flappy Pigeon** arcade game implemented in **Pure Verilog-2001** on the **Digilent Nexys A7-100T** FPGA, featuring dual game modes (**Classic** & **Attack**), voice/gyro hardware controls, USB-HID keyboard arrowpad support, multi-phase bosses, and an 800×600 @ 60Hz VGA display.

> **Project Status:** Feature-complete pre-polish build. All core gameplay, input modes, boss phases, and bonus mechanics are implemented; remaining work is UI refinement and minor function polishing.

---

## Game Description
Control a pixel-art Pigeon across two game modes:
- **Classic Mode (`SW[0] = 0`):** Fly through endless LFSR-randomized pipes using your voice (with adjustable voice sensitivity for your room environment), keyboard, or pushbutton.
- **Attack Mode (`SW[0] = 1`):** Side-scrolling space shooter where you blast through waves of **NOT-gate Rockets**, collect power-up buffs, defeat **multi-phase Bosses** (each with a unique outfit and escalating bullet patterns), and collect `F-L-A-P-Z-Y` letters to trigger **`FLAPZY TIME!`** a bonus round where you move around the screen with Accelerometer to collect scattered `Buff_TA` cards.

---

## Hardware, Language & Tools
| Category | Details |
| :--- | :--- |
| **FPGA Board** | Digilent **Nexys A7-100T** (`xc7a100tcsg324-1`) |
| **HDL Language** | **Verilog-2001** (Pure RTL + Inferred BRAM via `$readmemh`, 80 MHz MMCM) |
| **EDA & Simulation** | **Xilinx Vivado 2024.2** (Synthesis, Implementation, Bitstream, XSim) |
| **Display Output** | **VGA 800×600 @ 60Hz** (12-bit RGB444, 40 MHz pixel enable) |
| **Audio Input** | Onboard **PDM Microphone (`MP34DT01`)** with DC-offset removal & adjustable threshold |
| **Motion Input** | Onboard **3-Axis Accelerometer (`ADXL362` SPI)** for 2D tilt control in `FLAPZY TIME!` |
| **Keyboard Input** | **USB-HID Port** via onboard PIC24 PS/2 bridge (`PS2_CLK`, `PS2_DATA`) |
| **Other Peripherals** | 16-LED Mic VU Meter, 8-digit 7-Segment Display, RGB `LED16`, 3.5mm PWM Audio Out |
| **Asset Scripts** | PowerShell & Python (`Pillow`) scripts for converting images to `.mem` RGB444 ROMs |

---

## Key Features & Screens
1. **5-Screen UI Flow:** `HOME` → `SELECT INPUT` → `MODE SELECT` → `TUTORIAL` → `PLAY` (`PAUSE` / `GAMEOVER`)
2. **Dual Input Selection (`ST_INPUT`, `SW[8]`):**
   - **1. Board (Voice + Gyro):** Voice threshold control via PDM Mic + Accelerometer tilt in `FLAPZY TIME!`.
   - **2. Keyboard Arrowpad:** USB keyboard `Arrow Keys` / `WASD` for movement + `Space` / `Enter` to shoot/confirm.
3. **Classic Mode (`SW[0] = 0`):**
   - Real-time voice meter bar with adjustable threshold (`SW[3:1]`) to match ambient noise.
   - Selectable flight mode (`SW[4]` continuous hold vs. edge-triggered flap) and pipe gap/speed (`SW[6:5]`).
4. **Attack Mode (`SW[0] = 1`):**
   - **NOT-gate Rocket Waves:** 8-slot enemy waves with phase-scaled vertical speed and firing rate.
   - **Multi-Phase Bosses:** 4+ phases with distinct outfits (Student Uniform → Engineering Workshop Shirt → Graduation Gown → Black Suit & Sunglasses), a full-body gold frame, HP bar, hit-blink, 24 enemy bullet slots, and a 6.5s Boss Victory knockdown animation (`Finish! PHASE X`).
   - **Buff System:** `TRIPLE SHOT` (Pink), `RAPID FIRE` (Yellow), `SHIELD` (Green), and `Heart` (+1 HP), with active buff name and timer bar on the top HUD.
   - **`FLAPZY TIME!` Bonus Mode:** Collecting `F-L-A-P-Z-Y` capsules triggers a 4-second rainbow intro (`FLAPZY TIME!`) followed by 10 seconds of scattered white-framed `Buff_TA` cards across 10 screen zones.

---

## Inputs & Board Controls

### Input Mode 1: Board (Voice + Gyro) — `SW[8] = 0`
| Input | Function |
| :--- | :--- |
| **Onboard Mic (`MP34DT01`)** | Speak / hum / blow above threshold to fly up |
| **Tilt Board (`ADXL362`)** | Move in 2D (Up/Down/Left/Right) during `FLAPZY TIME!` |
| **`BTNC`** | Confirm menu screen / Start & Restart game |
| **`BTNU`** | Backup fly button |
| **`BTNR`** | Shoot bullets (Attack Mode) |

### Input Mode 2: Keyboard Arrowpad — `SW[8] = 1`
| Key | Function |
| :--- | :--- |
| **`Arrow Keys` / `W A S D`** | Fly (`Up`) in Classic; full 2D movement in Attack & `FLAPZY TIME!` |
| **`Space` / `Enter`** | Confirm menu screen / Shoot bullets (Attack Mode) |

### Switches & System Controls
| Switch / Button | Function |
| :--- | :--- |
| `SW[0]` | Game Mode: `0` = Classic, `1` = Attack |
| `SW[3:1]` | Voice Sensitivity (`SW1` Sensitive, `SW2` Normal, `SW3` Chaos) |
| `SW[4]` | Classic flight mode: `0` = Hold to rise, `1` = Edge-triggered flap |
| `SW[6:5]` | Pipe gap / scroll speed (`00` = Wide/Slow, `01` = Medium, `10`/`11` = Narrow/Fast) |
| `SW[7]` | `1` = Disable mic trigger |
| `SW[8]` | Input Mode: `0` = Board (Voice + Gyro), `1` = Keyboard Arrowpad |
| `SW[13]` | Cheat: Trigger `FLAPZY TIME!` immediately |
| `SW[14]` | Cheat: Kill all enemies & Boss in scene (also Audio Mute) |
| `SW[15]` | Pause / Resume game |
| `CPU_RESETN` | Full system reset |

---

## Folder Structure
- `rtl/` — Verilog-2001 modules (`top.v`, `game_engine.v`, `vga_renderer.v`, `vga_sync.v`, `pdm_mic.v`, `acl_driver.v`, `ps2_kbd.v`, `audio_sfx.v`, `seven_seg_ctrl.v`, `bin2bcd.v`, `debounce.v`, and sprite/font ROMs)
- `mem/` — RGB444 `.mem` sprite & background initialization files
- `image/` — Source pixel-art / reference images (`BirdPlayer.png`, `Boss_TA2.jpg`, `Buff_TA.jpg`, `HomePage.png`, etc.)
- `constraints/` — `Nexys-A7-100T-FlappyPigeon.xdc`
- `tb/` — `tb_flappy_pigeon.v` (XSim behavioral testbench, 6 self-checks)
- `scripts/` — Vivado Tcl scripts (`update_and_sim.tcl`, `build_and_program.tcl`) and asset converters
- `vivado_proj_v4/` — Vivado 2024.2 project (`FlappyPigeon.xpr`)
- `FlappyPigeon.bit` — Pre-built bitstream for Nexys A7-100T

---

## Quick Simulation & Build (Vivado 2024.2)
```powershell
# Run Behavioral Simulation (XSim)
& "C:\Xilinx\Vivado\2024.2\bin\vivado.bat" -mode batch -source "scripts\update_and_sim.tcl" -nojournal -nolog

# Synthesize, Implement, Generate Bitstream & Flash Nexys A7-100T
& "C:\Xilinx\Vivado\2024.2\bin\vivado.bat" -mode batch -source "scripts\build_and_program.tcl" -nojournal -nolog
```
