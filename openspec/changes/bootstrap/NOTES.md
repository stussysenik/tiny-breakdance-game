# Notes — Bootstrap Change

## Objective
Implement a functional virtual console platform (BREAK-8) for portraying breakdancing powermoves by 2026-08-04.

## Technical Details & Architecture
- **Web Audio:** Kick drum synthesis (sweep sine) + Snare noise burst (white noise buffer + bandpass filter).
- **Procedural Kinematics:** Joint positions are updated using sine/cosine offsets under a frame-driven delta time, keeping execution lightweight.
- **Rendering:** All lines are drawn procedurally using Bresenham's algorithm in a custom 128x128 pixel buffer, then written to ImageData. This ensures true 128x128 grid-aligned pixelation.

## Verification & Falsifiers (Planned)
- **Falsifier 1 (Rhythm sync):** Intentionally offset the player's button press window from the beat ticks. The score multiplier should break and the console status bar must display `FAIL: OFF-BEAT`.
- **Falsifier 2 (Joint bounds):** Set joint angles past physical constraints (e.g., knee bending backwards). The physics engine must enter the `CRASH` state and disable input.

## 2026-08-03 — Engine Pivot (Session 3)
Main line moved from HaxeFlixel to **Fennel + LÖVE2D** (decision D5). The HaxeFlixel prototype is preserved on the `haxe-flixel` branch. Fennel port lives in `src/*.fnl` + `game.fnl`; verified via `BREAK8_SMOKE=1 love .` → `SMOKE OK`. Web tooling (Vite/husky/eslint) deleted. Falsifiers now target the Fennel port: run `BREAK8_SMOKE=1 love .`, then manual play audit (`love .`).
