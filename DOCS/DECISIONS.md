# Decisions

This file tracks the status of architectural and creative decisions for the BREAK-8 project.
Only the user promotes a decision from `proposed` to `agreed`.

| ID | Title | Status | Date | Rationale / Confidence |
|---|---|---|---|---|
| D1 | Technical Stack: Haxe + HaxeFlixel + OpenFL | agreed | 2026-08-03 | Fast 2D cross-platform game framework with direct hardware scaling, native asset packing, and robust HTML5 target support. Confidence: 1.0 |
| D2 | Custom Procedural Joint Canvas | agreed | 2026-08-03 | Draw procedural bones dynamically onto a custom `FlxSprite` utilizing `FlxSpriteUtil` to provide fluid, high-velocity kinematics for windmills, headspins, flares, and freezes at 60 FPS. Confidence: 0.95 |
| D3 | Rhythmic Core & Dynamic PCM Synthesis | agreed | 2026-08-03 | A beat tracker scrolling at 120 BPM. Inputs (Z/X/arrows) are assessed for timing. Dynamic kick/snare PCM waves are synthesized in real-time via OpenFL SampleDataEvents. Confidence: 0.95 |
| D4 | Josef Albers Color System & Retro Zoom | agreed | 2026-08-03 | Warm light-theme color-interaction palette (Sand background, Cobalt targets, Cadmium active status, Terracotta notes/crashes, Charcoal lines). Logical 256x256 workspace upscaled to 640x640. Confidence: 1.0 |
