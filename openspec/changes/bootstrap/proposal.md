# Proposal: BREAK-8 Virtual Console Bootstrap (HaxeFlixel Edition)

## Objective
Establish the primary visual interface and core execution runtime for the BREAK-8 virtual breakdance console. It must show a working 256x256 pixel virtual workspace, render a procedural B-boy/B-girl character, play a BPM-synchronized procedural PCM beat, and display a routine choreographer interface, all built using HaxeFlixel and upscaled to 640x640 window.

## User Persona & Experience
The user loads the page and is presented with a retro-futuristic virtual console.
- **Dancer Viewport (Left):** The top-left area is a scaled-up pixelated screen where a skeletal character (B-boy/B-girl) stands on cardboard, illuminated by a neon stage light.
- **Kinematics Readout (Left):** Real-time debug values (Velocity, Angle, Balance, Stability) print in a neat readout panel below the screen.
- **Routine Editor (Right):** A vertical deck of moves (IDLE, WINDMILL, FLARE, HEADSPIN, FREEZE). The active move is highlighted in yellow.
- **Rhythm Track (Bottom):** A bar scrolling beat notes from right-to-left at 120 BPM. The player must time key presses (Z, X, arrows) to the target circle to execute moves and maintain stability.

## Implementation Seams
1. **Engine (HaxeFlixel):** FlxGame running at 256x256, compiled to HTML5 and served by Vite/Lime.
2. **Kinematics (Haxe):** Procedural calculations for torso, head, and limbs based on movement physics vectors.
3. **Sound System (OpenFL PCM):** Procedural kick/snare audio streams synthesized on-beat via dynamic SampleDataEvents.
