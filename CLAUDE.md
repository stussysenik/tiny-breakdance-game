# BREAK-8 — Working Agreement

## Session Start (mandatory)
- **Read `DOCS/BREAKDANCE.mdx` first** — the single live source of truth: thesis, canon, console specifications, move grammar, and open gates.
- Review `tasks/lessons.md` (if any) and `DOCS/DECISIONS.md` statuses before proposing anything.
- **`DOCS/FACTORY.md` is the operating manual** — roles, the loop, the records, and how the verification gates run.

## The BREAK-8 Platform Law
BREAK-8 is a virtual console (like Pico-8) specialized in depicting the physics, style, and flow of breakdancing powermoves (windmills, flares, headspins, airtracks).
- **The Engine is a Compiler:** Instead of pure frame-by-frame sprite editing, BREAK-8 compiles a movement deck (a sequence of choreographed poses, speeds, and transitions) into active pixel-art kinematics.
- **The 60/30/10 Proportions:** 60% of the screen is the virtual screen showing the B-boy/B-girl executing moves, 30% is the interactive routine code and deck editor, and 10% is the beat alignment and status bar.
- **High-Fidelity Motion:** Every movement is keyframe-interpolated with custom easing (springs or linear curves) aligned to the current music BPM.

## Strict-TS Pipeline
- **Types:** Never use `any` or bypass the TypeScript compiler. Use explicit, strict type definitions for the game state, sprite structures, and physics vectors.
- **Formatters:** ESLint, Prettier, and Husky must run automatically on commits.
- **Performance:** Frame loop must render under 16ms (60 FPS) with zero frame drops. Interactive updates must respond in under 50ms.

## Naming Convention & Lexicon
- **Lexicon Words (~50 words):** `move`, `spin`, `pose`, `mill`, `flare`, `halo`, `freeze`, `track`, `rhythm`, `beat`, `sprite`, `tick`, `deck`, `flow`, `score`, `angle`, `speed`, `joint`.
- **IDs:** Single word, lowercase, no type suffix: `mill` (not `windmill_move`), `spd` (not `speed_value`), `boy` (not `character_sprite`).
- **Kinds:** 2-4 char abbreviation: `pos` (pose), `spr` (sprite), `btn` (button), `txt` (text).
- **Actions:** Short imperative verbs: `spin`, `snap`, `loop`, `play`, `halt`.

## Face Law
- **Retro-Street Aesthetic:** The visual interface must look like a premium retro-gaming development tool (think Pico-8 meets modern cyberpunk).
- **No Placeholders:** If a sprite or character is needed, it must be fully generated or drawn using procedurally loaded pixel assets.
- **Neutral Chrome:** Chrome text is strictly:
  1. **Noun** — e.g., `Deck`, `Routine`, `Editor`.
  2. **Value** — e.g., `120 BPM`, `180°/s`, `Score: 840`.
  3. **Command** — e.g., `Play`, `Add Pose`, `Export`.
- Avoid second person, instructional text, or explanatory prose on screen. Let the visual design and responsive feedback do the talking.

## Context Budget & Loss Function
- **Context Ceiling:** 150k tokens is the absolute maximum context depth. Keep diffs localized and surgical.
- **Session Loss Function:** Optimize `L = (tokens * attempts) / units_landed_green`. Focus on first-pass correctness by thoroughly reviewing specifications before implementing.
- **Handoff:** End sessions at clean checklist boundaries. If close to the limit, write a handoff summary to `tasks/NOTES.md`.
