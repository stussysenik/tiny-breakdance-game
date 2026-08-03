# Session Log — 2026-08-03 (Session 2)

## Intent
Refine the BREAK-8 project architecture via the Pocock "idea-refine" framework, pivot the engine to HaxeFlixel per user request, build the game mechanics (BboyKinematics, BeatEngine, DancerSprite, PlayState, Main) in Haxe, configure a dual Haxe-Vite developer toolchain, and compile the game successfully to HTML5.

## Research & Context
- Consulted `idea-refine` skill (`SKILL.md`, `frameworks.md`, `refinement-criteria.md`).
- Researched OpenFL PCM audio buffer synthesis (`SampleDataEvent`) for chiptune drum beats.
- Evaluated HaxeFlixel camera scaling (logical 256x256 scaled to 640x640 window) and `FlxSpriteUtil` canvas graphics APIs.

## Plan
1. Run "idea-refine" convergent alignment with the user, selecting HaxeFlixel + Albers color palette.
2. Setup HaxeFlixel configurations (`Project.xml`, `assets/placeholder.txt`, `source/ColorPalette.hx`).
3. Implement core engines in Haxe:
   - `BboyKinematics.hx` (windmill, flare, headspin, freeze procedural skeletons)
   - `BeatEngine.hx` (120 BPM clock, PCM kick/snare generation, tap timing evaluation)
   - `DancerSprite.hx` (Clears canvas, draws joints, cardboard mat, spotlights)
   - `PlayState.hx` (Inputs, score tracking, vertical card menus, scrolling rhythm note queues)
   - `Main.hx` (FlxGame entry)
4. Configure Vite (`vite.config.js`) to serve Haxe's `export/html5/bin` output.
5. Verify HTML5 build compiles cleanly.

## Execution Summary
- All Haxe files successfully created in `source/`.
- Fixed minor Haxe compiler error: changed segment limits from `inline var` to `static inline var` in `BboyKinematics.hx`.
- Compilation with `lime build html5` completes with exit code 0.
- Vite and package.json updated to automate Haxe compilation on `npm run dev` and `npm run build`.
- All spec documents (`BREAKDANCE.mdx`, `DECISIONS.md`, `READINGS.md`, `proposal.md`, `spec.md`, `tasks.md`, `tasks/state.json`) updated to align with the HaxeFlixel system.

---

# Session Log — 2026-08-03 (Session 3) — Engine Pivot

## Intent
Resolve the engine question honestly and lock the finishing-habit stack. Answer: Fennel + LÖVE2D. Preserve the HaxeFlixel prototype on a branch, port the working design into Fennel, verify with a smoke gate, update the entire doc substrate.

## Research & Context
- Re-read DOCS/BREAKDANCE.mdx, all `source/*.hx` (faithful port targets), conf/boot mechanics of LÖVE 11.5.
- Verified Fennel-in-Defold friction via the Defold forum (no hot reload, forced-return bugs in GUI scripts, AOT Makefile layer) → Defold rejected for the ceremony it adds; LÖVE2D + Fennel chosen (D5).
- Root-caused the LÖVE `require("main")` loop: LÖVE boots by requiring `main`, so the Fennel entry is named `game.fnl` (canonical convention).

## Execution Summary
- Committed HaxeFlixel state, created `haxe-flixel` branch (commit 279aa3b).
- Vendored `fennel.lua` 1.6.1 (MIT) from fennel-lang.org/downloads.
- Deleted dead web/Haxe tooling (Vite, husky, eslint, prettier, package.json, Project.xml, source/).
- Ported 1:1: `src/palette.fnl` (Albers tokens), `src/kin.fnl` (state machine + 15-joint projection, pure), `src/beat.fnl` (120 BPM + PCM kick/snare), `src/body.fnl` (renderer), `src/play.fnl` (console UI, deck, notes, score), `game.fnl` (love callbacks + smoke mode).
- Fixed iteratively via compile probes: Fennel needs explicit shallow copy, `_` default in `match`, locals before use, Lua 1-based indexing for the deck; `1/60` literal rejected (use `(/ 1 60)`).
- Gate: `BREAK8_SMOKE=1 love .` → `SMOKE OK`, exit 0.
- Docs aligned: BREAKDANCE.mdx (Fennel edition + habit rules), DECISIONS.md (D5), spec/tasks/NOTES.md, state.json (wave 2), session logs.

---

# Session Log — 2026-08-03 (Session 4) — Fun Wave

## Intent
User: "Crash Bandicoot is next level but we're inspired heavily." Make BREAK-8 genuinely fun and super playable — motion juice, character read, escalating reward loop — as one batched pass, then verify once and package the context (150k = handoff point).

## Research & Context
- Crash Bandicoot breakdown patterns (Alex Nichol video + RetroReversing): flat untextured shapes for readability, vertex-level hand-posed animation (Naughty Dog moved vertices, not bones — BREAK-8 already hand-poses limb tables), exaggerated silhouette, secondary motion as character voice, pre-calculated fixed camera rail (our static 256x256 stage).

## Execution Summary
- `src/kin.fnl`: pose-blend springs — `new` carries `:dt`/`:pose`; `update` copies `:pose` (fix: copy table lacked it → blend re-seeded every frame, no smoothing); `copy-out` + `blend` lerp stored joints toward targets each frame; `joints` returns `(blend b out)`.
- `src/beat.fnl`: PCM crowd `roar` (noise swell) + `applause` (pulsed noise), pcall-guarded, exported as `play-roar`/`play-applause`.
- `src/body.fnl`: headband + tail (active), gold chain nodes at neck, paper/terra sneakers, cobalt energy aura at neck when flow > 40, fading cobalt motion trail on head.
- `src/play.fnl`: FLOW meter (15 PERFECT / 8 good, decays 6/s, bar UI in bottom panel), note ramp — extra note + crowd roar every 10 combo, applause every 5-streak PERFECT, freeze-pose PERFECT bonus (+50, "FREEZE!+50"), dust puffs on powermove entry/landing, PERFECT punch scale (1.08 pop around stage center).
- Bugs fixed under smoke: Fennel 1.6.1 has no `cond` special → `when`; `joints` fn left unclosed by blend edit (`(blend b out)))` — surfaced by paren-depth scan.
- Gate: `BREAK8_SMOKE=1 love .` → `SMOKE OK`, exit 0. Commit `7a2b33c`.
- Context discipline: no premature runs; exactly one smoke run per batch; 150k ≈ write `tasks/NOTES.md` handoff.
