# Decisions

This file tracks the status of architectural and creative decisions for the BREAK-8 project.
Only the user promotes a decision from `proposed` to `agreed`.

| ID | Title | Status | Date | Rationale / Confidence |
|---|---|---|---|---|
| D1 | Technical Stack: Haxe + HaxeFlixel + OpenFL | agreed | 2026-08-03 | Fast 2D cross-platform game framework with direct hardware scaling, native asset packing, and robust HTML5 target support. Confidence: 1.0 |
| D2 | Custom Procedural Joint Canvas | agreed | 2026-08-03 | Draw procedural bones dynamically onto a custom `FlxSprite` utilizing `FlxSpriteUtil` to provide fluid, high-velocity kinematics for windmills, headspins, flares, and freezes at 60 FPS. Confidence: 0.95 |
| D3 | Rhythmic Core & Dynamic PCM Synthesis | agreed | 2026-08-03 | A beat tracker scrolling at 120 BPM. Inputs (Z/X/arrows) are assessed for timing. Dynamic kick/snare PCM waves are synthesized in real-time via OpenFL SampleDataEvents. Confidence: 0.95 |
| D4 | Josef Albers Color System & Retro Zoom | agreed | 2026-08-03 | Warm light-theme color-interaction palette (Sand background, Cobalt targets, Cadmium active status, Terracotta notes/crashes, Charcoal lines). Logical 256x256 workspace upscaled to 640x640. Confidence: 1.0 |
| D5 | Engine Pivot: Fennel + LÖVE2D (supersedes D1) | agreed | 2026-08-03 | Goal is a *finishing habit*: LÖVE2D runs with `love .` (no build chain), Fennel is the Lisp the user loves and drops in as one vendored `fennel.lua`. HaxeFlixel prototype preserved on branch `haxe-flixel`. Distribution-first: desktop/itch.io; mobile later via community builds. Defold rejected: verified Fennel-in-Defold friction (no hot reload, forced-return bugs in GUI scripts, AOT Makefile layer) contradicts the zero-ceremony goal. Web tooling (Vite/husky/eslint/prettier) removed — not a web project. Confidence: 1.0 |
| D6 | Fun-Wave Design Doctrine (Crash-inspired) | agreed | 2026-08-03 | Inspired by Naughty Dog's Crash Bandicoot (Alex Nichol breakdown): (1) flat untextured shapes for readability, (2) vertex-level hand-posed animation with exaggerated silhouette — BREAK-8 already animates limb tables per move, now eased via persistent pose springs, (3) secondary motion as character voice (headband, gold chain, sneakers, dust puffs, cobalt flow trail), (4) reward loops that escalate (FLOW meter, note ramp every 10 combo, crowd roar/applause PCM, freeze-pose on-beat bonus, PERFECT punch scale). Fun is a design constraint, not polish. Confidence: 1.0 |
