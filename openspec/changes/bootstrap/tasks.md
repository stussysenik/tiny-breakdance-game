# Tasks: BREAK-8 Virtual Console Bootstrap (Fennel + LÖVE2D Edition)

- [x] Task 1: Design System & Core Layout (Albers light-theme coordinates, 256x256 upscaled to 640x640)
- [x] Task 2: BPM-Synchronized Audio Beat Engine (procedural LÖVE SoundData kick/snare sweeps)
- [x] Task 3: Procedural Skeletal Kinematics Engine (trigonometric windmill/flare/freeze physics in `src/kin.fnl`)
- [x] Task 4: Pixelated Renderer (`src/body.fnl` — skeleton lines, head, cardboard, spotlights)
- [x] Task 5: Central Game Loop & Routine Choreographer State Machine (`src/play.fnl` — score, combo, ratings)
- [x] Task 6: Keybindings & Event Handlers (Z/X/Arrows, Up/Down cards, R to reset)
- [x] Task 7: Fennel/LÖVE smoke validation (`BREAK8_SMOKE=1 love .` → `SMOKE OK`, exit 0)
- [x] Task 9: Fun Wave (D6, Crash-inspired) — pose springs, crowd roar/applause PCM, character read (headband/chain/sneakers/flow trail), FLOW meter, note ramp + roar every 10 combo, applause streaks, freeze-pose bonus, dust puffs, PERFECT punch. Smoke green, commit `7a2b33c`.
- [ ] Task 8: Manual visual audit of the Albers theme, rhythm feel, and new character/juice layer (user plays `love .`)
- [x] Task 10: Glory Wave (D7) — chunky GBA-style pixel character (6u active hoodie, 4u cobalt legs, 7px terra shoes, ink outlines, headband, chain, blink/X/freeze eyes, sweat, speed lines, flow aura), 1024 crisp pipeline (nearest/rough, f24/f28/f32/f64, 4x txt), kid loop (1.3s revive at 60 balance, miss drain 6, hit +12, windows 0.075/0.155/0.24, HIT Z! cue <60px, PERFECT sparkles+ring), title attract mode (3s deck cycle), go-over screen. Pixel gate verified via Quartz captures + color probes; fixed windmill balance dt regression (kin.fnl:54). Smoke green, commit pending.
