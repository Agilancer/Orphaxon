# Orphaxon

A 3D side-scrolling action platformer, made in Godot 4.7. This build is its **test area**: the hero in a tunnel of caves that opens into a large white room with platforms and metal spheres to shoot.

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

Keys, a controller and touch all work on a desktop and on a phone. The touch controls show from the start on a phone and at the first touch on a desktop's touch screen; they step aside while a controller is in use, and the next touch brings them back.

## The hero

`assets/hero/source/orphaxon.glb` is the model as it was made. `assets/hero/hero.glb` is what the game loads: the same model at full detail (every point and its full-size picture kept), with the right hand's rig removed, its rig put right, and a new set of animations.

- **The rig.** The model's right forearm is an arm cannon, but its automatic rig gave it a hand and twenty finger bones inside the cannon, which bent it. Those 21 bones are gone and everything they moved belongs to the forearm, so the cannon is one rigid piece.
- **The animations.** The stock clips are replaced by fifteen made for a side-on game, after the way the heroes of Super Metroid and Metroid Fusion move: a forward-weighted stance with the cannon carried level, a leaning sprint after Metroid Fusion's (a long stride with a real airborne phase, the heel kicking up, the knee driving through, both arms pumping) whose feet stay where they land, a knee-tuck jump, a tight forward somersault, a kneel, a firing pose with the off hand flat on the cannon, five aims (ahead, 45° up, straight up, 45° down, straight down) and a recoil on each shot.
- **How they combine.** Two clips play at once: one for the hips and legs (`stand`, `run`, `jump`, `fall`, `air_down`, `land`, `duck`) and one for the chest, head and arms (`ready` and `ready_run` between shots; `aim_fwd`, `aim_dup`, `aim_up`, `aim_ddown`, `aim_down` when firing or aiming), so he can run, jump or kneel while aiming any way. `spin` takes the whole body. The run is driven by the ground he covers. A shot takes its pose at once; the bolt starts at the cannon's mouth as the skeleton has it that frame, and while he fires his chest is turned by whatever the cannon is off the line of his aim, so the barrel lies along the bolt's path even at the sprint's lean.

`tools/blender/hero_anims.py` does all of it by code, run through Blender MCP: `from_source()` imports the source model, stands its skeleton upright (`straighten`), removes the hand rig, makes every separate piece of armour follow one bone so that no plate bends, with the shoulder plates on bones of their own (`rigid_plates`, `pauldrons`), lays the forearm bone along the cannon's barrel (`cannon_bone`, which also prints where the cannon's mouth is, for `MOUTH` in `scripts/hero.gd`), poses and keys every clip, and exports `hero.glb`. To change a pose, edit it there and run that again.

## The test area

The tunnel is one long piece of cave (`assets/caves`, below), ending at a doorway in the white room's wall. The room is drawn from `levels/test_area.txt`: rows of characters, one a metre tile (`#` wall, `=` platform, `.` open, `O` a sphere). `scripts/level.gd` builds both: the tunnel and what is solid in it from its profile, the room as one mesh, a few collision boxes and the spheres.

- `scripts/player.gd`: movement, aiming and firing. `scripts/hero.gd`: the model and how its clips are blended.
- `scripts/shot.gd`: a bolt of plasma (`shaders/bolt.gdshader`) with a double helix of energy wound behind it (`shaders/helix.gdshader`), the sparks and rings it sheds, the flash at the cannon's mouth and the burst where it lands; it is made to read on white walls and in the dark of the caves alike. `scripts/sphere.gd`: a sphere, knocked by a bolt, carried ahead of his body, and swinging back to where it hangs.
- `scripts/touch.gd`: the touch controls. `scripts/game.gd`: the light, the camera, and putting it together.

It uses the Compatibility renderer everywhere, so a desktop, a browser and a phone show the same picture.

## The cave tunnel

`assets/caves/tunnel.glb` is three cave models fused into one long tunnel with no seams: seen from the side, at the hero's scale, in one colour scheme (one rock, and every lamp the same blue). Its left and right ends are flat faces with the same cross-section, so it can be set against other pieces to build the side-scrolling world; above, its rock fades into the dark. `assets/caves/README.md` says how it is laid out, what `caves.json` holds (the heights of its floor and ceiling, which the game's collision is built from), and how to make more; `tools/blender/cave_tunnel.py` makes it.

## Run and test

```
godot --path .
godot --path . --script res://tools/demo_test.gd -- --out=<dir>
```

The test plays the area and checks what it sees (running, both jumps, ducking, the five aims, firing, the run through the whole tunnel, knocking a sphere and never passing through one, standing on a platform), photographing each. Add `--touch --w=1600 --h=720` for a phone's shape with the touch controls showing.

The game steps its physics 60 times a second and draws as often as the screen does; what is drawn is carried smoothly between the steps (`physics/common/physics_interpolation`), and the camera follows where the hero is drawn. `tools/smooth_test.gd` measures it: it runs him at 60, 75, 90, 120 and 144 frames a second and checks that he moves evenly across the screen in every one.

`tools/input_test.gd` plays through a controller's stick, d-pad and buttons and through fingers on the touch pad (run it plain, and with `--touch --w=1600 --h=720`). `tools/shot_sheets.gd` plays the game close up and photographs the run and every kind of shot frame by frame. `tools/anim_sheets.gd` photographs every clip and combination as strips of frames (`-- --out=<dir>`, and `--only=05,09` for some of them).

## The browser build

`play/` holds the browser build that GitHub Pages serves; the root `index.html` sends visitors there. To rebuild it after a change:

```
python tools/web_build.py <godot console exe>
```
