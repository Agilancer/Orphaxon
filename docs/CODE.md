# The code

Plain JavaScript modules. No libraries, no build. `game/index.html` loads `game/src/main.js`.

## `game/src/`: the game

| File | What it is |
|---|---|
| `engine.js` | The screen (640 x 360, whole pixels), a clock of 60 steps a second, pictures, light, keys, gamepad, thumbs |
| `rooms.js` | The rooms as grids: `carve`, `rock`, `plat`, `pool`, `door`, `foe`, `item`, `thing`. Tiles: 0 air, 1 solid, 2 thin floor, 3 hurts |
| `world.js` | The room he is in: what is solid, the camera, shots, sparks, doors, gates, presses, drops, light, drawing |
| `player.js` | The hero. **Every number in it was chosen by hand and tested. Change one at a time** |
| `foes.js` | Gnawl, Lumen, Haulback, Threnody |
| `heir.js` | The Heir, which moves as he does and plans with a jump map |
| `plan.js` | **Made by a tool.** The world as the game reads it: areas, rooms, doors, finds, bosses |
| `build.js` | Makes a room's grid from the plan: floors, climbs, doors, foes, finds. The same every time |
| `big.js` | Paints a big room in the browser, 128 px at a time, from the area's set |
| `locks.js` | What each lock is, what opens it, and what it says |
| `beasts.js` | The 28 new foes: one table of numbers, six ways to behave |
| `lords.js` | The nine new bosses |
| `gore.js` | Blood, gibs, stains |
| `ui.js` | Letters, bars, map, menus, cards |
| `audio.js` | Every sound and all the music |
| `main.js` | Title, play, pause, map, saves. In a page, `window.__O` is the handle the checks use |

## `game/art/`: the painters

| File | What it is |
|---|---|
| `px.mjs` | A picture in memory, noise, dither, PNG in and out |
| `pal.mjs` | The ramps, the light. **Every colour in the game** |
| `vol.mjs` | Solid forms cut into steps of a ramp: `ball`, `tube`, `loft`, `plate` |
| `man.mjs` | A body from where its hands and feet are |
| `kit.mjs` | Rock, plates, pipes, cable, girders, nerve, mushrooms |
| `hero.mjs heir.mjs gnawl.mjs lumen.mjs haulback.mjs threnody.mjs` | One figure each |
| `ship.mjs` | The ship |
| `dead.mjs` | The people in the queue. `stander(n)` gives a different person for each n |
| `gore.mjs` | Gibs in eight turns, splashes |
| `things.mjs` | Shots, sparks, finds, doors, icons, the title. Also carries ship and gore |
| `rooms.mjs` | The rooms. `port()` windows, `torn()` holes, `stood()` and `laid()` for people. `TH.<theme>` paints one room |
| `smear.mjs` | The blade's arc |

## How a step goes

`main.js` calls the hero's `step()`, then `stepWorld()`: shots, blood, doors, foes, things picked up. Then `drawWorld()`: far, mid, back, **blood on the wall**, veil, doors, ship or save,
footing, **blood on the floor and gibs**, foes, hero, shots, sparks, **blood in the air**, front, dark with lights cut out, then `hud()`.

A foe is a class with one method for each state (`s_idle`, `s_gather`, …). `go('name')` changes state and `this.n` counts steps in it. `show(clip, frame)` picks the picture. `hurt()` answers a
hit; return `false` to turn it away. `die()` starts the end. A boss then runs `afterlife()` until it sets `gone`.

## To add

- **A room:** `rooms.js`, then a painter in `art/rooms.mjs`, then its name in `tools/bake.mjs`, `VEIL` and `DARK` in `world.js`, a song in `audio.js`, its place in `PLACE` in `ui.js`.
- **A foe:** the end of [art/ENEMIES.md](art/ENEMIES.md).
- **A find:** a flag, a card in `CARD` in `ui.js`, an icon in `things.mjs`, then what it does in `player.js`.

## Going from five rooms to 143

**Done,** on 27 December 2026, by making the rooms from the plan (`plan.js`, `build.js`, `big.js`). What follows is what was planned before; where it differs, the code is right.

Measured, so nobody has to guess: the five rooms are 23 screens and 0.6 MB of pictures. The whole world at that rate is about **20 MB**, loaded a room at a time, and
painting it all takes a few minutes. So rooms can go on being baked whole. **The size is not a problem.** Baking everything again and again is: each full bake adds up to 20 MB to
the history. Bake only what changed.

What does have to change, in this order:

1. **Rooms as data,** one file to an area, with a check that sizes and doors agree with `design/world.mjs`. `rooms.js` holds five by hand and would not be readable with 143. The shape is below.
2. **Finds as a list.** `missile` and `coils` are flags by name now. The plan has twelve, and each needs a card, an icon, a lock and a rule.
3. **Doors that ask for any find,** in floors and ceilings as well as walls. Today a door is in a side wall, and is open or red.
4. **Saves.** `orphaxon-2` holds room, flags and strength. Add rooms seen, finds, tins, pins, dead bosses, and a version number.
5. **The map screen,** from `design/world.mjs`, with locks marked. Today it is drawn from tiles for five rooms placed by hand.
6. **Loading ahead.** Fetch the rooms next door while he is in this one, so that no door waits.
7. **New ground.** The engine has four tiles: air, rock, thin, hurts. The plan needs six more things, each with a test in `moves.mjs`:

| | What it does | First needed |
|---|---|---|
| Slope | Up or down one tile in two, and one in five for the *Tamar*. Until then a slope is a stair of single tiles | Tamar, Rendery |
| Two floors to one room | A room holds a second set of rows, and a flag says which is in use. When she rolls, five rooms change | T2, T3, T7, T8, T10 |
| Belt | Moves whatever stands on it, at a speed the room can change | Rendery; the Press Line |
| Ice | He takes four tiles to stop | The Quiet |
| Deep fluid | Stops him at the waist. With Ballast he walks in and through it | Low Water |
| Moving floor | A cap, a ladle, a crate. Carries him, and never crushes him against rock | The Lung |

### A room, as data

*A proposal. Nothing reads this yet.*

```js
// game/rooms/lung.mjs
export default {
  L2: {
    size: [4, 2],                       // screens; must agree with design/world.mjs
    theme: 'garden',
    rows: ['####…', '#...…'],           // one letter to a tile: # rock, . air, = thin, ~ hurts, / \\ slope, > < belt, * ice, w deep
    doors: { L1: ['r', 37], L3: ['l', 37], L13: ['up', 60] },   // which wall, and the tile where the sill is
    foes:  [['lumen', 58, 12]],
    finds: [['cell', 44, 8]],
    things: [['cap', 30, 34, { rise: 3, beat: 0 }]],
  },
};
```

The check to write with it: every room in the plan is there, at the right size; every door in the plan is there and no others; sills agree on both sides; every find is where the plan says.

## Traps

- `python`, `serve` and Pages all cache. If a change does not show, reload without the cache.
- A new clip needs a bake, or nothing is drawn and nothing complains.
- `W.grid` is this visit's copy of a room's tiles. `W.r.g` is the original. The ship's deck is written into the copy.
- The folder's name starts with `!` and has spaces. Quote it.
- `.git` is 1.7 GB, from the old game. Do not measure or search it.
- **Merging to `main` publishes.** GitHub Pages serves it at once.
