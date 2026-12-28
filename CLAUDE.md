# Orphaxon

A 2D action game in a browser, after Super Metroid and Metroid Dread. Own engine, plain JavaScript, every picture and sound made by code.

## Start here

1. [HANDOFF.md](HANDOFF.md): what is built, what is not, what to do next.
2. [docs/01_VISION.md](docs/01_VISION.md): what it has to be, and how big.
3. [docs/04_STYLE_GUIDE.md](docs/04_STYLE_GUIDE.md): the law for how it looks.
4. Then only the page for what you are about to do.

## The documents

| | |
|---|---|
| [docs/00_PROMPT.md](docs/00_PROMPT.md) | What the owner asked for, word for word. It wins every argument |
| [docs/01_VISION.md](docs/01_VISION.md) | Pillars, size, the tie to Velscour |
| [docs/02_GRIMDARK.md](docs/02_GRIMDARK.md) | What grimdark means here, and what is never to look like Warhammer |
| [docs/03_RESEARCH.md](docs/03_RESEARCH.md) | What was read, the rules that came of it, what each Metroid gave |
| [docs/04_STYLE_GUIDE.md](docs/04_STYLE_GUIDE.md) | Drawing, colour, value, shape, menace, wear, words |
| **docs/art/** | [HERO](docs/art/HERO.md) · [SHIP](docs/art/SHIP.md) · [ENEMIES](docs/art/ENEMIES.md) · [BOSSES](docs/art/BOSSES.md) · [ENVIRONMENTS](docs/art/ENVIRONMENTS.md) · [LAYOUT](docs/art/LAYOUT.md) · [EFFECTS](docs/art/EFFECTS.md) · [GORE](docs/art/GORE.md) · [ANIMATION](docs/art/ANIMATION.md) · [UI](docs/art/UI.md) · [AUDIO](docs/art/AUDIO.md) |
| **docs/world/** | [WORLD](docs/world/WORLD.md) with the map · [AREAS](docs/world/AREAS.md), room by room · [ITEMS_AND_LOCKS](docs/world/ITEMS_AND_LOCKS.md) |
| [docs/CRITICS.md](docs/CRITICS.md) | The critics, and how to run a round |
| [docs/TOOLS.md](docs/TOOLS.md) | Every tool, and the rule that every tool goes in here |
| [docs/CODE.md](docs/CODE.md) | How the code is laid out, and what must change to carry the whole world |
| [story/STORY.md](story/STORY.md) | What happened at Selkirk. Written for the older game; still true |

## Rules

- **Both critics must approve,** pictures and writing alike, before anything counts as finished. **On the first pass** each area gets one quick round, major faults only; the rest is noted in HANDOFF.md, "Not fixed yet".
- **Nothing may look like Warhammer.** No pointed arches, no skull ornaments, no robes, no huge round shoulders.
- **No Godot.** No libraries. No downloaded art or sound.
- **Never use a paid generator** without the owner's yes to that one call, with its settings and likely cost told first.
- **Copy every tool you use into the repository,** with instructions in [docs/TOOLS.md](docs/TOOLS.md).
- **The dead in the queue are not enemies.** They are never shot, broken or counted.
- **Do not call a plan a fact.** If it is not in the game, say it is planned.
- **`main` is live.** Work on a branch and open a pull request. The owner merges.
- **Phones are a real target.**

## Commands

From the top of the repository:

```
node game/tools/serve.mjs            play, at http://localhost:8123
node game/tools/check.mjs            every check, about five minutes
node game/tools/bake.mjs <names>     paint what you changed, then commit the pictures too
node design/solve.mjs                prove the world after changing design/world.mjs,
node game/tools/plan.mjs             then hand it to the game,
node game/tools/ways.mjs             and walk every room
```

Needs Node, Chrome, and Playwright installed globally.
