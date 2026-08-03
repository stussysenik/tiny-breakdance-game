# Spec: BREAK-8 Virtual Console Bootstrap (Fennel + LÖVE2D Edition)

## 1. UI Layout (The 256x256 Viewport)
The coordinate layout is strictly divided into three sections on a 256x256 pixel grid, preventing size-shifting:
1. **Left Work Column (Margins: x=6 to x=154):**
   - Viewport: `x=6`, `y=6`, `width=148`, `height=138`. Houses the B-boy/B-girl stage, cardboard floor at `y=95`, and spotlight lines.
   - Debugger: `x=6`, `y=148`, `width=148`, `height=74`. Displays current state, speed, balance, and stability text metrics.
2. **Right Editor Column (Margins: x=158 to x=250):**
   - Routine Deck: `x=158`, `y=6`, `width=92`, `height=216`. Houses the card selections and highlighted active move index.
3. **Rhythm Tracker Row (Margins: x=6 to x=250):**
   - Beat bar: `x=6`, `y=226`, `width=244`, `height=24`. Houses scrolling note nodes moving left towards the target threshold at `x=40`.

## 2. Procedural Animation Specifications (Fennel)
Joints are derived by `src/kin.fnl` on every frame (pure functions; state in, state out):
- **Hips Base:** Bobbing up/down at $y = 75 + \sin(\omega t) \cdot 1.5$ during Idle.
- **Windmill:** Rotates about the Z-axis: $\theta = \omega_{rot} \cdot t$. Hips oscillate left/right and up/down. Legs spread in wide V-shape.
- **Thomas Flare:** Hips swing in a horizontal ellipse: $x = 77 + R_x \cos(\omega t)$, $y = 76 + R_y \sin(\omega t)$. Legs swing in offset phases. Hands alternate ground contact based on swing phase.
- **Freeze (Stab):** Hips locked, body tilted 45 degrees ($torsoAngle = -135^\circ$), left arm supporting body.

## 3. Dynamic PCM Synthesizer (LÖVE SoundData)
The audio engine resides in `src/beat.fnl` ticking at 120 BPM:
- **Kick Drum:** PCM buffer generating 150ms sine wave sweeping from 140Hz down to 45Hz on beats 1 & 3.
- **Snare Drum:** PCM buffer generating 100ms white noise sweep with quadratic volume decay on beats 2 & 4.
- **Accuracy Check:** Button presses are rated by calculating the time offset from the nearest beat trigger: Perfect ($\le 60\text{ms}$), Good ($\le 140\text{ms}$), OK ($\le 220\text{ms}$), else Miss.

## 4. Key Input Bindings
- **Arrow Keys (Left/Right):** Adjust balance leaning.
- **Arrow Keys (Up/Down):** Select the target card in the Routine Deck.
- **Z Key:** Adds rotational torque/velocity.
- **X Key:** Initiates freeze stab.
- **R Key:** Resets game state, score, and combo multiplier.
