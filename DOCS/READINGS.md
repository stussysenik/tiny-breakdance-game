# Readings

This file tracks the readings and research compiled by the Scholar. Each entry contains a source, a mechanism-level takeaway, and a spec-impact line.

## R1 — Pico-8 Virtual Console Constraints
- **Source:** Lexaloffle PICO-8 Manual (https://www.lexaloffle.com/pico-8.php?page=faq)
- **Takeaway:** PICO-8 runs on a 128x128 pixel display with a 16-color palette. The standard loop runs at 30fps, with a 60fps high-performance mode. Two primary action buttons (Z/X or C/V) and directional arrow keys.
- **Spec-Impact:** The BREAK-8 emulator will use a logical coordinate setup inside our main game workbench layout. Input mapping will use Arrow keys + Z/X keys.

## R2 — Biomechanics of the Windmill
- **Source:** Breakdance Tutorial: How to Windmill (World B-boy Series)
- **Takeaway:** The windmill requires transitioning from a stab position (balancing on the elbow/forearm in the side) to rolling onto the upper back and shoulders, then kicking the legs in a wide V-shape to generate torque, before returning to the stab. Legs must never touch the ground; rotation speed is inversely proportional to leg spread (conservation of angular momentum).
- **Spec-Impact:** The procedural sprite rendering must represent a character skeleton with independent joint angles (hip, knees, spine, arms). The physics/kinematics engine must model rotational inertia and leg kick timings.

## R3 — Biomechanics of the Flare (Thomas Flare)
- **Source:** Gymnastics Circle / Flare Mechanics Analysis
- **Takeaway:** The flare relies on circular swing path of the hips and legs. The body rests on alternating hands. Hips must stay high above the ground. The lead leg swings wide and high, followed by the trail leg.
- **Spec-Impact:** The routine engine must track hand placement states (left hand down, right hand down, air-bound) and hip height coordinate, failing the move (crash state) if hip height drops below threshold.

## R4 — HaxeFlixel 2D Engine Framework
- **Source:** HaxeFlixel Documentation & Architecture (https://haxeflixel.com/documentation/)
- **Takeaway:** HaxeFlixel builds on OpenFL/Lime, providing rendering, sound, input, and state management. The engine handles rendering upscaling via camera zoom, text layout, and utility canvas rendering.
- **Spec-Impact:** We compile our game to HTML5 using Haxe/Lime. The core rendering camera is locked to 256x256 pixels, automatically upscaled to 640x640 on execution.
