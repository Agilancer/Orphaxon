# Orphaxon

A 3D side-scrolling action platformer of exploration, made in Godot 4.7. A salvage diver comes down alone inside a dead machine-moon whose nerves still fire, and finds a way deeper by what he picks up on the way.

Play it in a browser, on a desktop or a phone: https://agilancer.github.io/Orphaxon/

This is the first build: eight rooms, three kinds of creature, three abilities and one keeper.

## Run

Open the folder in Godot 4.7 and press Play, or:

```
godot --path .
```

## Controls

| | Keys | Gamepad | Touch |
|---|---|---|---|
| Move, aim | WASD or arrows | stick or d-pad | left thumb: a stick appears where it lands |
| Jump | Space (or K, Z) | A | JUMP |
| Shoot | J or X | X or RB | SHOOT |
| Dash (once found) | L, Shift or C | B or LB | DASH |
| Pause | Esc or P | Start | the small button under the energy bar |

Hold jump longer to jump higher. Hold up to aim up, up and a direction to aim between them; in the air, down aims down. On the ground, down crouches.

## What is in it

- **The diver.** Runs, jumps, crouches, aims eight ways and fires. He finds the **Breaker Coil** (hold shoot to charge; a charged bolt shatters cracked stone), the **Vault Jets** (a second jump in the air) and the **Surge Drive** (a dash).
- **Rooms.** The Landing, Conduit Run, Marrow Well, Breaker Vault, Cracked Gallery, Jet Shrine, a Haven to save in, and the Ganglion Chamber. The map in the corner fills in as he goes. What he can reach depends on what he carries: the gallery's wall needs the coil, the top of the well needs the jets.
- **Creatures.** Crawlers that walk their floor, drifters that come at him, spitters rooted where they grew, and the Ganglion, which keeps the chamber at the top of the well.
- **Saving.** Standing on a Haven's pedestal keeps the run and restores his energy. Dying wakes him at the last Haven.

## How it is made

Play is in the plane z = 0 of a 3D scene, seen by a long-lensed camera from the side. Everything is built in code from simple solids, so the project has no model, texture or audio files yet.

- `levels/*.txt` are the rooms: a short header (name, place on the map, where each door leads), then rows of characters, one a metre tile. `scripts/level.gd` lists what each character means, and turns a map into one mesh, a few collision boxes, doors, hazards and inhabitants.
- `scripts/player.gd` is the diver's movement and weapon, `scripts/hero_model.gd` his body and how it moves.
- `scripts/enemy.gd` is every creature, `scripts/shot.gd` every bolt, `scripts/pickup.gd` everything he can take.
- `scripts/game.gd` owns the run, the passage between rooms, the camera and saving. `scripts/hud.gd` is the interface, `scripts/touch.gd` the touch controls.
- `scripts/sfx.gd` makes every sound and the music by arithmetic at start-up.
- `shaders/block.gdshader` rules the stone into blocks and lights its nerves, `shaders/backdrop.gdshader` is the hollow behind the rooms.

It uses the Compatibility renderer everywhere, so a desktop, a browser and a phone show the same picture. A room is about a hundred things to draw and ten thousand triangles.

## Adding a room

Write `levels/<id>.txt` (copy one that exists), give it a `cell:` on the map that no other room covers (a screen of the map is 24 by 14 tiles), and link a door to it from a neighbour with `door N: <id> <its door>` in both files. A door is a digit in the left or right edge column at the foot of an opening three tiles tall.

A step he must jump up to cannot be straight overhead: he needs open air beside it to rise past its edge. A plain jump clears four tiles, a jump with the jets about seven.

## Testing

`tools/play_test.gd` plays the game and checks what it sees: running, jumping, firing, a door, every room, each ability where it matters, saving, the keeper, dying and waking. It also photographs every room.

```
godot --path . --script res://tools/play_test.gd -- --mute --out=<dir>
```

Add `--touch --w=1600 --h=720` to run it at a phone's shape with the touch controls showing.

## The browser build

`play/` holds the browser build that GitHub Pages serves; the root `index.html` sends visitors there. To rebuild it after a change:

```
python tools/web_build.py <godot console exe>
```
