# Tools

## The rule

**Every tool used to make this game is copied into this repository, with instructions here, in the same commit as the work it was used for.**

That means scripts, one-off measuring programs that turned out to be useful, prompts given to a generator, and settings. If a picture, a sound or a number in the game
came from something that is not here, that is a fault: put it here. If a tool cannot be copied (a paid service, a large program), write down its name, its version, what it
was asked for, and what it cost.

When you make a throwaway script and use it twice, it is not a throwaway. Give it a name, a comment at the top that says how to run it, and a row on this page.

## What you need

| | For |
|---|---|
| Node 20 or later | everything |
| Google Chrome, and Playwright (`npm i -g playwright`) | the checks, the maps and any tool that opens the game |

Nothing else. No build step and no packages in the repository. Run every command from the top of the repository.

## Play it

```
node game/tools/serve.mjs
```

Then open http://localhost:8123.

## Check it

```
node game/tools/check.mjs
```

Runs everything below. About two minutes. `--quick` leaves out the last two, which need the machine to themselves.

| Tool | What it proves | Alone |
|---|---|---|
| `design/solve.mjs` | The world can be finished, everything can be got, nobody can be stuck | 5 s |
| `design/docs.mjs --check` | The tables in the documents match the world | 1 s |
| `game/tools/reach.mjs` | Every door and item in the built rooms can be stood at | 30 s |
| `game/tools/moves.mjs` | His moves, by the keys | 30 s |
| `game/tools/fights.mjs [kind] [--good]` | Each foe against a plain player, or a careful one: what it did, how often it hit, how long it took. Fails if an attack is never used | 60 s |
| `game/tools/through.mjs` | The game from first door to last word, on real saves | 30 s |
| `game/tools/live.mjs` | On the real clock with sound: sixty a second, every sound plays, nothing too loud | 20 s |
| `game/tools/phone.mjs [folder]` | Thumbs on glass, and how long a frame takes at a quarter of this machine's speed | 20 s |

**About `phone.mjs`.** Its frame times are only true when the computer is doing nothing else. On a busy one the *original* game fails it too, by anything from
5 to 62 ms. To ask "did I make it slower", use `pace.mjs`.

| Also | What it is for |
|---|---|
| `game/tools/rig.mjs` | Not run by itself. It opens the game in a hidden Chrome with its clock in our hands: `open()`, `start(flags)`, `room(id, x, y)`, `step(n, keys)`, `shot(file)`. Every test above is built on it, and a new one should be |
| `game/tools/jumps.mjs [speed ...]` | How high and how far he really gets. The locks in the world stand on it |
| `game/tools/pace.mjs <other game folder> [--profile]` | Is this slower than another copy? Counts processor time, so a busy computer does not spoil it. One minute |

## See it

| Tool | What you get |
|---|---|
| `game/tools/film.mjs <out.png> <room> <x> <y> [--every=10] [--skip=60] [--n=8] [--flags=missile,coils] [--keys="right:30,fire:4"] [--bot]` | A strip of stills from the running game. The best way to judge movement |
| `game/tools/kills.mjs <folder> [kind ...]` | Each foe as it comes apart, and what is left |
| `game/tools/values.mjs <in.png> [out.png]` | How dark a picture is, and a copy in grey at full and half size |
| `game/tools/look.mjs <painter> <out.png> <scale> name,name` | Poses side by side. Painters: `hero heir gnawl lumen haulback threnody` |
| `game/tools/room.mjs <id> <folder>` | A room painted whole, layers together |
| `game/tools/sheet.mjs <out.png> <scale>` | All the small things |
| `node game/art/ship.mjs <out.png> <scale>` | The ship |
| `game/tools/pictures.mjs [palette hero ship gore dead rooms]` | The pictures in `docs/pictures`, made again |

## Paint it

```
node game/tools/bake.mjs hero berth
```

Paints what is named into `game/assets/`. With no name, everything. Names: `hero heir gnawl lumen haulback threnody things berth shaft garden works creche`. Each runs as its own process;
the longest is about 25 seconds. The painters are in `game/art/`: see [CODE.md](CODE.md).

**Bake after any change in `game/art/`, and commit the pictures with the code.** If you change a ramp in `pal.mjs`, bake everything.

## Design it

| Tool | What it does |
|---|---|
| `design/world.mjs` | The world as data. Change it here and nowhere else |
| `design/solve.mjs [--json]` | Proves it, and says how open it is |
| `design/map.mjs [map\|route\|keys]` | Draws `docs/world/`. The three can run at the same time |
| `design/docs.mjs` | Fills the tables in `docs/world/*.md` |

## Tools of the old game

The first Orphaxon was a 3D game in Godot, with models made in Tripo. It was thrown away. Its prompts are in [tripo/](tripo/), its code is in this repository's history up to `20c844f`.
**None of it is used now. Do not bring it back.**

## Paid generators

None was used for anything in this game. If one is ever wanted: the owner has to say yes to **each** call first, after being told the tool, its settings and what it is likely to
cost. Then the prompt and the settings go in the repository.
