# Orphaxon

A 3D side-scrolling metroidvania after Metroid Dread, made in Godot 4.7. Two hundred and twelve people lived at Selkirk, a mine under a dead rock. There was one small ship, and everyone had a number. Eleven years later the pilot comes back, and they are still standing in the queue.

Two parts can be played: **the line**, five rooms from the landing pad to the last door, and **Level Four**, eight rooms under it with four large animals. There are several ways through.

**Going on with the work? Read [HANDOFF.md](HANDOFF.md) first.**

## Play it

**On a phone, or in any browser:** https://agilancer.github.io/Orphaxon/. This is the whole game with smaller pictures and controls for the thumbs. It fetches about 130 MB at the start and 46 MB more at the lift to Level Four. Hold a phone on its side.

**The full game, for PC, with every picture at 8K:** get this repository and Godot 4.7.2, then

```
godot --path . --import
godot --path .
```

The first import takes about twelve minutes and fills `.godot/` with 28 GB, because every picture is 8192 × 8192. The game wants a graphics card with 8 GB or more, and takes about a minute to read an area in.

The PC game never uses the smaller pictures. They are made from the 8K ones by `python tools/phone_build.py <godot>`, in a folder of their own; HANDOFF.md says how.

## Controls

| | Keys | Gamepad | Touch |
|---|---|---|---|
| Move | A D or left/right | stick or d-pad | left thumb: a stick appears where it lands |
| Aim up | W or up (with a direction: 45° up) | up | push the stick up |
| Duck, aim down | S or down; with a direction, 45° down | down | pull the stick down |
| Jump | Space, K or Z | A | JUMP |
| Down through a gallery | down and jump | the same | the same |
| Shoot; hold to charge, once he can | J or X | X or RB | SHOOT |
| Missile | V or I | LB | MISSILE |
| Change weapon | Q or C, or 1 to 5 | RT | WEAPON |
| Dash | Shift or L | B or LT | DASH |
| Use, read, take | E or Enter | Y | the button that appears |
| Map | M or Tab | Back | the small map |

Hold jump longer to jump higher. A jump made while moving is a somersault; firing or aiming opens it out. With the double-jump boots, jump once more in the air. With the climbing glove, lean on a wall to hold it and jump to kick off.

## What he finds

Double-jump boots, a dash harness, a climbing glove, a blast vest, missiles, energy tanks, a charged shot, and four heads for the cannon: tri-shot, ice, plasma and wave. His right forearm is the cannon, and takes the colour of the head that is on it. What the ice head freezes will bear his weight.

The order is the player's. Two branches of Level Four are open from the lift, the third needs the boots and then either the ice head or the glove, and the last door needs three heads and does not mind which comes first.

## The hero

`assets/hero/source/orphaxon.glb` is the model as it was made. `assets/hero/hero.glb` is what the game loads: the same model at full detail (every point and its full-size picture kept), with the right hand's rig removed, its rig put right, and a new set of animations.

- **The rig.** The model's right forearm is an arm cannon, but its automatic rig gave it a hand and twenty finger bones inside the cannon, which bent it. Those 21 bones are gone and everything they moved belongs to the forearm, so the cannon is one rigid piece.
- **The animations.** The stock clips are replaced by fifteen made for a side-on game, after the way the heroes of Super Metroid and Metroid Fusion move: a forward-weighted stance with the cannon carried level, a leaning sprint after Metroid Fusion's (a long stride with a real airborne phase, the heel kicking up, the knee driving through, both arms pumping) whose feet stay where they land, a knee-tuck jump, a tight forward somersault, a kneel, a firing pose with the off hand flat on the cannon, five aims (ahead, 45° up, straight up, 45° down, straight down) and a recoil on each shot.
- **How they combine.** Two clips play at once: one for the hips and legs (`stand`, `run`, `jump`, `fall`, `air_down`, `land`, `duck`) and one for the chest, head and arms (`ready` and `ready_run` between shots; `aim_fwd`, `aim_dup`, `aim_up`, `aim_ddown`, `aim_down` when firing or aiming), so he can run, jump or kneel while aiming any way. `spin` takes the whole body. The run is driven by the ground he covers. A shot takes its pose at once; the bolt starts at the cannon's mouth as the skeleton has it that frame, and while he fires his chest is turned by whatever the cannon is off the line of his aim, so the barrel lies along the bolt's path even at the sprint's lean.

`tools/blender/hero_anims.py` does all of it by code, run through Blender MCP: `from_source()` imports the source model, stands its skeleton upright (`straighten`), removes the hand rig, makes every separate piece of armour follow one bone so that no plate bends, with the shoulder plates on bones of their own (`rigid_plates`, `pauldrons`), lays the forearm bone along the cannon's barrel (`cannon_bone`, which also prints where the cannon's mouth is, for `MOUTH` in `scripts/hero.gd`), poses and keys every clip, and exports `hero.glb`. To change a pose, edit it there and run that again.

## Where things are

| | |
|---|---|
| `scripts/` | the game; each file begins by saying what it is |
| `tools/levels/` | the rooms, as they are written; `python tools/levels/build.py` makes `levels/*.txt` from them |
| `assets/kit/` | 249 pieces on 54 sheets that the rooms are built from, and the monsters; its README lists them all |
| `story/` | the story and every word the game shows. It gives everything away |
| `tools/` | the tests, the photographs, the Blender scripts that made the kit |
| `docs/tripo/` | what the models were generated from |

## Test

`bash tools/play.sh` plays the game from beginning to end by pressing its buttons, and says what passed. `bash tools/look.sh four,road` photographs rooms. HANDOFF.md lists the rest.

The game steps its physics 60 times a second and draws as often as the screen does; what is drawn is carried smoothly between the steps, and the camera follows where the hero is drawn.

The old test area, a tunnel of caves and a white room, is still there for judging the hero's movement: `scenes/test_area.tscn`.
