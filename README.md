# Orphaxon

A 3D side-scrolling action platformer, made in Godot 4.7. This build is its **test area**: the hero in a long white hallway that opens into a large white room with platforms and metal spheres to shoot.

Play it in a browser, on a desktop or a phone: https://agilancer.github.io/Orphaxon/

## Controls

| | Keys | Gamepad | Touch |
|---|---|---|---|
| Move | A D or left/right | stick or d-pad | left thumb: a stick appears where it lands |
| Aim up | W or up (with a direction: 45° up) | up | push the stick up |
| Duck | S or down, standing still | down | pull the stick down |
| Aim down | S or down in the air; with a direction, 45° down | down | pull the stick down |
| Jump | Space (or K, Z) | A | JUMP |
| Shoot | J or X | X or RB | SHOOT |

Hold jump longer to jump higher. A jump made while moving is a somersault; firing or aiming opens it out.

## The hero

`assets/hero/source/armored_warrior.glb` is the model as it was made. `assets/hero/hero.glb` is what the game loads: the same model with the right hand's rig removed and a new set of animations.

- **The rig.** The model's right forearm is an arm cannon, but its automatic rig gave it a hand and twenty finger bones inside the cannon, which bent it. Those 21 bones are gone and everything they moved belongs to the forearm, so the cannon is one rigid piece.
- **The animations.** The stock clips are replaced by twelve made for a side-on game, after the way the heroes of Super Metroid and Metroid Fusion move: a stance with the cannon held level and the off hand steadying it, a long-striding run with the cannon kept steady, a knee-tuck jump, a tight forward somersault, a kneel, five aims (ahead, 45° up, straight up, 45° down, straight down) and a recoil on each shot.
- **How they combine.** Two clips play at once: one for the hips and legs (`stand`, `run`, `jump`, `fall`, `land`, `duck`) and one for the chest, head and arms (`aim_fwd`, `aim_dup`, `aim_up`, `aim_ddown`, `aim_down`), so he can run, jump or kneel while aiming any way. `spin` takes the whole body.

`tools/blender/hero_anims.py` does all of it by code, run through Blender MCP: `from_source()` imports the source model, removes the hand rig, poses and keys every clip, and exports `hero.glb`. To change a pose, edit it there and run that again.

## The test area

`levels/test_area.txt` is the map: rows of characters, one a metre tile (`#` wall, `=` platform, `.` open, `P` where he starts, `O` a sphere). `scripts/level.gd` turns it into one mesh, a few collision boxes and the spheres.

- `scripts/player.gd`: movement, aiming and firing. `scripts/hero.gd`: the model and how its clips are blended.
- `scripts/shot.gd`: a bolt. `scripts/sphere.gd`: a sphere, knocked by a bolt and swinging back to where it hangs.
- `scripts/touch.gd`: the touch controls. `scripts/game.gd`: the room's light, the camera, and putting it together.

It uses the Compatibility renderer everywhere, so a desktop, a browser and a phone show the same picture.

## Run and test

```
godot --path .
godot --path . --script res://tools/demo_test.gd -- --out=<dir>
```

The test plays the area and checks what it sees (running, both jumps, ducking, the five aims, firing, knocking a sphere, standing on a platform), photographing each. Add `--touch --w=1600 --h=720` for a phone's shape with the touch controls showing.

## The browser build

`play/` holds the browser build that GitHub Pages serves; the root `index.html` sends visitors there. To rebuild it after a change:

```
python tools/web_build.py <godot console exe>
```
