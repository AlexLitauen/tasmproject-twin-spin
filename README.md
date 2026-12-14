# TwinSpin — 1-Player Survival Pong (x86 Assembly)

A 16-bit x86 Assembly arcade game written for MS-DOS / DOSBox using TASM syntax. Instead of playing against an AI opponent, the player simultaneously controls **both** the left and right paddles to keep the ball in play as long as possible across 3 lives.

## Screenshots

| Title Screen | Difficulty Selection |
| :---: | :---: |
| ![Title Screen](screenshots/menu.png) | ![Difficulty Selection](screenshots/difficulty.png) |
| **Gameplay** | **Game Over** |
| ![Gameplay](screenshots/gameplay.png) | ![Game Over](screenshots/gameover.png) |

## Features & Controls

* **Dual-Paddle Survival Gameplay:** Control both paddles simultaneously (`W` / `S`) to bounce the ball back and forth and build up your streak.
* **4 Difficulty Modes:** `Easy`, `Medium`, `Hard`, and `Impossible` (selected via `W`/`A`/`S`/`D` + `Enter`), scaling ball speed and paddle size.
* **Game Flow & Scoring:** Animated bouncing ASCII-art title screen, color-coded `3-2-1-GO!` countdown, live score and session high-score tracking, 3-heart life counter, and instant restart (`R` to play again, `Esc` to exit).

## Low-Level Implementation Highlights

* **Direct BIOS Video Services (`INT 10h`):** Cursor positioning (`AH=02h`), cursor hiding (`AH=01h`), and full-screen clearing / background color attributes via video window scrolling (`AH=06h`).
* **Non-Blocking Keyboard Polling (`INT 21h`):** Direct console I/O (`AH=06h`, `DL=0FFh`) so the game loop renders continuously without blocking on input.
* **Hardware Timer Synchronization (`INT 1Ah`):** Frame pacing and countdown delays driven by BIOS system clock ticks (`AH=00h`).
* **CP437 / ASCII Graphics:** Renders paddles (`Û`), ball (`þ`), heart life indicators, court dividers, and multi-line ASCII banners directly in text-mode video memory.

## How to Build & Run

### Option 1: Assemble & Run via Turbo Shell (`ts`) + TASM
Place `TWINSPIN.ASM` into your DOSBox workspace containing TASM/TLINK and the `ts` environment, then mount the directory and launch the IDE:

```text
mount x: C:\path\to\tasm_directory
x:
ts
```

Inside the `ts` IDE, open `TWINSPIN.ASM`, assemble, link, and execute.

### Option 2: Command-Line Build in DOSBox (TASM + TLINK)
If building directly from the DOSBox prompt without `ts`:

```text
mount x: C:\path\to\tasm_directory
x:
tasm TWINSPIN.ASM
tlink TWINSPIN.OBJ
TWINSPIN.EXE
```