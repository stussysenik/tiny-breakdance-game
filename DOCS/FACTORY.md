# The Factory

How BREAK-8 is built. Read this to operate the system, audit it, or pick it up cold.

`CLAUDE.md` is the law — what must be true. This file is the mechanism — how the law is executed and verified.

## The records

Six files carry the whole story. Each answers a different question, and they interlock.

| Record | Answers | Written by |
|---|---|---|
| `DOCS/BREAKDANCE.mdx` | What are we building and why (engine specs, console specs) | teacher, from user direction |
| `DOCS/DECISIONS.md` | Who decided what, when, at what confidence | any role; **only the user** promotes to `agreed` |
| `DOCS/READINGS.md` | What evidence a claim rests on (breakdance mechanics, physics, retro specs) | scholar |
| `openspec/changes/*/` | What exactly gets built (specs, tasks, proposal) | teacher |
| `tasks/state.json` | Where the build stands right now | every pass |
| `tasks/session.log` | What happened, in order | every pass |

Plus git: one commit per completed unit, and the diff is the proof.

## The roles

- **Scholar:** Reads breakdance biomechanics literature, powermove physics videos, or game engine specs. Writes takeaways to `DOCS/READINGS.md`.
- **Teacher:** Designs components, movement grammars, and console specifications. Cites readings and writes proposals/specs under `openspec/changes/`.
- **Student:** Implements the approved spec in strict TypeScript. Halts on ambiguity.
- **User:** Evaluates aesthetic polish, game physics "feel", sprite rendering, and pricing/brand. Promotes decisions to `agreed` in `DOCS/DECISIONS.md`.

## Gates

A gate is a script that exits non-zero, proving that a specific feature behaves according to its specifications.
- **Visual review is never self-certified:** The game screen, pixel art, and ease-of-use are reviewed by the user. An agent may serve the interface, but the user gives the final visual green light.
