# Handoff: where Orphaxon stands, and how to go on

Written for someone (a person, or Claude on another account) who has the repository and nothing else. Read this first, then `story/STORY.md`. `README.md` is the short version for players and visitors.

**Contents:** [What it is](#what-it-is) · [Rules the owner has set](#rules-the-owner-has-set) · [Set it up](#set-it-up) · [What is done](#what-is-done) · [The way through the game](#the-way-through-the-game) · [How the code is laid out](#how-the-code-is-laid-out) · [The rooms](#the-rooms) · [The asset kit](#the-asset-kit) · [Story and text](#story-and-text) · [The critics](#the-critics) · [Testing](#testing) · [The public site](#the-public-site) · [What is not done](#what-is-not-done) · [Traps](#traps)

## What it is

A 3D side-scroller after Metroid Dread, in **Godot 4.7.2** with the Compatibility (OpenGL) renderer. A man with a cannon for a right forearm walks through Selkirk, a mining base on a dead rock, eleven years after everyone in it died. The dead are still standing in the queue for the ship he never brought back. Play is in the plane z = 0; the rooms are 3D, seen straight from the side.

The player can finish two parts: **the line** (five rooms on and under the surface) and **Level Four** (eight rooms, four bosses). The story for the rest is written; its rooms are not built.

## Rules the owner has set

These came from the project's owner and still hold.

1. **Ask before spending credits.** Before any call that costs credits (Tripo, Meshy, Blender MCP `generate_3d` and the like) say which tool, its main options (model version, texture on/off and quality, geometry quality, face limit) and the estimated cost, and wait for a yes. One yes covers one call or one plan. Costs are estimates, because Tripo MCP shows no balance. Looking things up is free. Exporting a model uses an export quota, not credits.
2. **About 20,000 credits were set aside for the whole game.** Estimated so far, from the reference prices: round 1 about 1,500 (14 sheets and four monsters, with a re-do), round 2 about 1,690, round 3 about 2,175 of an approved 3,000: **about 5,400 in all**. None of these are read from a bill; the owner can see the true balance in Tripo Studio. Put several objects in one generation and cut them apart; that is how the kit was made.
3. **8K textures on everything**, and everything that should be straight or flat must be: no warped panels, no leaning doors.
4. **Doors stand square to the walls and upright.** The camera looks straight ahead and slides the picture instead of tilting, so that every upright is vertical on the screen (`World._place_cam`). Do not tilt the camera.
5. **Backgrounds must make sense.** Each thing in a room needs a reason to be there. One large object to a room, the rest quiet.
6. **Levels are designed fresh from the kit.** The old cave tunnel (`assets/caves`) and white room (`levels/test_area.txt`) are for reference only.
7. **It is a proper metroidvania:** not one corridor. The double jump must be needed to go on along some path, and the player must have choices about the order.
8. **All work goes before two critics**, writing too, and is reworked until both approve. See [The critics](#the-critics).
9. **The writing must sound like a serious author,** not like generated text. The rules for it are at the end of `story/STORY.md`.

## Set it up

1. Clone. The repository is about 1.6 GB, nearly all of it 8K pictures in `assets/kit`.
2. Get Godot 4.7.2 (with its web export templates if you will rebuild the browser page), Python 3 with Pillow, and a bash (Git Bash on Windows). Blender is needed only to make kit pieces or the hero's animations. The scripts in `tools/` look for `C:/Godot/Godot_v4.7.2-stable_win64_console.exe`; set the variable `GODOT` if yours is elsewhere.
3. Import once: `bash tools/import.sh`. **This takes about twelve minutes and fills `.godot/` with 28 GB.** It prints nothing meanwhile; nothing is wrong. (Tried on a fresh clone on 9 December 2026: it imported, and the game ran from it.)
4. Run it: `godot --path .` (it opens on the title screen).

The game wants a graphics card with **8 GB or more**: Level Four holds about 7.3 GB of pictures. Entering an area reads them in, which takes 45 to 60 seconds from a cold start. That is the price of rule 3; see [What is not done](#what-is-not-done).

**What is not in the repository:** `!@ TRIPO MODELS/` (2.2 GB), the models as Tripo made them. It is on the owner's computer and in the owner's Tripo account. You need it only to rebuild a piece of the kit from its source. The prompts, settings and keys of every generation are in `docs/tripo/`; rounds 1 and 2 have the task and model numbers too, round 3 only the keys (`orphaxon-50-tram-v1` and so on), by which Tripo finds the task.

## What is done

- **Title screen** with the logo, over the live first room; *Continue* when there is a saved game.
- **Thirteen rooms**, each with one large background object: launch tower and dish, round airlock gate, tram, water tanks and turning fan, freight crane, a beast's skeleton, drill rig, boring machine, cold store, hanging hive, reactor core.
- **Four bosses:** the Gut (borer), Washing (shroud), Lamps (lamp mother) and No Number (titan), each with one clear weak point. And **Hruska** at the end of the line, who is a fight without being an enemy.
- **Animals:** crab, washing, lamp, dog (stalker), beetle, spitter, drifter, the young gut. And the **walkers**, the dead in the queue, who never hurt him; their rules are in `STORY.md`.
- **Upgrades:** charged shot, double-jump boots, missiles, tri-shot, ice beam, plasma beam, wave beam, dash harness, climbing glove, blast vest, energy tanks. The cannon forearm changes colour with the weapon (`Hero`), green, blue, orange, violet.
- **Map** of both areas, save stations, energy, pickups, keyboard, controller and touch.
- **All the writing for the whole game**, approved by both critics, though only parts 1 and 2 are used so far.

## The way through the game

Nothing here is meant to lock the player in: every room he can enter he can leave with what he had when he came. If you change a door, go through them all again with that question. (It went wrong once: the tunnel out of the rest room was open to anybody, and the red door behind it shut for good on a man who had not been to the suit booth. Both its doors are red now.)

```
 THE LINE
   pad ── gate ═(galleries, up)═ hall ──[flesh: charged shot]── back ── Hruska ── lift
            ║                     ║  the boots, beyond the hole                      │
   [rubble: charged shot]     the hole, down                                         │
            ║                     ║                                                  │
            ╚══(tunnel, red)══ rest: charged shot, map, save                         │
                                  ╚═ back up the shaft only with the BOOTS           │
                                                                                     │
 LEVEL FOUR: the lift stops in `four`, and four doors lead out of it                 ▼
   a  road      open         missiles; the glove on a ledge that wants the BOOTS; tri-shot on
                             another that wants the BOOTS, or a running jump and a DASH
        └ face  green door: tri-shot OR a missile ........ boss: the Gut ........ PLASMA
   b  store     open         dash harness behind plates that want a charged shot
        └ freezer ........................................ boss: Washing ........ ICE
   c  hanging   its ledge is 5 m up: BOOTS. Then up the shaft by ICE (freeze the
                drifters and stand on them) OR by the GLOVE (climb the right wall)
        └ roost .......................................... boss: Lamps .......... WAVE
   d  power     its ledge is 6 m up: BOOTS. The door has three lamps and wants
                PLASMA, ICE and WAVE, one shot of each, in any order .... boss: No Number
```

So:

- **The double jump is needed** for doors c and d (a single jump is 4.3 m, the second takes him to about 7.7 m), for the glove, and to climb back out of the rest room. A player who walks past the boots can still go down and do the road and the cold store, find the high ledges out of reach, and come back up for them.
- **The order is free.** The Gut, Washing and Lamps can be fought in any order: Lamps comes first for somebody who takes the glove from the road and goes straight up. Only No Number is always last.
- **What is frozen bears his weight, so the ice head could do instead of the boots.** For that reason nothing flies in `four` and nothing crawls on its two high ledges. Keep it so.
- `tools/rooms_test.gd`, sections `locks` and `glove`, tries doors c and d, the shaft, the hanging wall, the green door and the three-lamp door both without the key and with it. The plates before the dash harness and the tri-shot's ledge are not tried without theirs.

If you add a lock: show it before its key, give at least one branch a second key, and add it to those tests from both sides.

## How the code is laid out

About 8,800 lines of GDScript in `scripts/`. Every file begins with a comment saying what it is.

| What | Where |
|---|---|
| The game: areas, rooms, doors between them, camera, light, saving, bosses' rewards | `world.gd` (extends `game.gd`, which has the buttons and what the test area shares) |
| A room read from its file; its look; what is solid | `room.gd` (extends `stage.gd`), `bays.gd` (straight walls), `rock.gd` (rock as one mesh), `paint.gd` (numbers and signs) |
| Taking pieces from the kit | `kit.gd` (`Kit.piece("doors/blast_door")`), materials and simple shapes in `art.gd` |
| The man | `player.gd` (moving, jumping, shooting, dash, wall), `hero.gd` (model, clips, forearm colour) |
| What he fires | `beam.gd` (the kinds and their looks), `shot.gd`, `missile.gd` |
| Doors, blocks, pickups, things to use, voices | `thing.gd` |
| Animals | `foe.gd` (the base: hurt, freeze, thaw, drop) and one file each; `rig.gd` moves bones by code; `peril.gd` is what they throw |
| Bosses | `boss.gd` (the base) with `borer.gd`, `shroud.gd`, `lampmother.gd`, `titan.gd`; `hruska.gd` is apart |
| The people in the line | `walker.gd` |
| Screen, map, pages, hints | `hud.gd`; the words come through `story.gd` from `story/script.md` |
| Title, touch | `title.gd`, `touch.gd` |
| Phones only | `packs.gd` (fetches an area's pictures when he gets there; `Packs.light()` says whether this is the light copy), `pace.gd` (draws smaller or larger so that it keeps up) |
| The old test area | `level.gd`, `sphere.gd`, `test_area.gd`, `scenes/test_area.tscn` |

**Areas.** `World.AREAS` says which rooms are in memory together: `top` and `four`. The lift swaps them. A new area needs a line there and a way in: `use lift … to=room,x,y` reads the other area in while the screen is dark. An ordinary `exit` goes only to rooms of the same area. The sheets an area needs are worked out from its room files.

**Saving.** `World.fresh()` is the whole saved game: a flat dictionary. Doors opened are `opened["room/door"]`, and each lamp of the three-lamp door is `opened["four/d:ice"]` and so on; blocks are in `broken`, pickups in `taken`, bosses in `bosses`, walkers let by in `walkers`, walkers killed in `killed`.

## The rooms

**Edit `tools/levels/upper.py` and `lower.py`, then run `python tools/levels/build.py`.** It writes `levels/*.txt`, which the game reads. Never edit the `.txt` files: the next build overwrites them. The `*_rock.res` files beside them are rock shapes kept from the last run; the game makes them anew when a room's map changes (if you change `rock.gd`, raise `VERSION` in it).

In the sources, `M(w,h,fill).box(x0,y0,x1,y1,tile)` draws the map in metres, y up. `G(m,x0,x1,y,"…")` makes a gallery (one can jump up through it; down + jump goes down). `at(piece,xs,y,z,more)` repeats a piece. `frames` and `rails` are mine timbers and track.

How things **look** (`p` pieces, `bays`, `gallery`, `beam`, `haze`, `floor`, `num`, `sign`, `omni`, `spot`, `solid`, `ramp` …) is listed at the top of `scripts/room.gd`. What **happens** in a room is read by `World`:

| Line | Meaning |
|---|---|
| `mapat x y` | where the room lies on the map; keep it true to the doors |
| `exit l\|r y0 y1 room x y` | a way out in a side wall, and where he comes in. `exit u\|d x0 x1 room x y` through ceiling or floor; `hop=21` carries him up out of a hole |
| `door id x y l\|r kind` | a hatch. Kinds: `blue` any shot, `red` charged or missile, `missile`, `three` tri-shot or missile, `ice`, `plasma`, `wave`, and `seal`, which wants those last three in any order. Opened once, a door stays blue |
| `block id x y piece w= h= s= hard=1 flesh=1` | can be shot away; `hard` wants a charged shot or missile |
| `pick kind id x y` | `tank`, `missiles`, or an upgrade: `boots three ice plasma wave dash claw plate` |
| `use read\|save\|map\|booth\|lift\|end x y text=id reach= up= to=room,x,y after=boss` | something to stand at and use |
| `voice id x y rx= ry= every= paper=1` | words that show as he passes |
| `crab stalker beetle x y way=` · `washing lamp x y` · `spitter x y over=1` · `drifter x y lo= hi=` · `gut x0 x1 y` | the animals |
| `boss which x y reward= rx= ry= tin= wake=` | `borer shroud lampmother titan`; the doors shut while it lives |
| `hruska x y mark line` · `vent x y` | Hruska, where he sets a man down, and the line he guards; and where the crabs come from while he is up |
| `mark kind x y` | shown on the map and nowhere else |
| `walker n on` or `walker n x y call= wake= z= lying=1` | one of the dead, by number |

Heights to design by: he is 1.78 m, a jump is 4.3 m, with the boots about 7.7 m, he runs 8.2 m/s. A door's opening is 3 m. Give a landing ledge 3 m of air above it, or he bumps his head before he is over the edge.

To look at a room: `bash tools/look.sh four,road` (or `four:47:18` for a place in it; `--gear=boots,ice --beam=2`, `--dead=borer` to see a room after its boss). Pictures go to `build/looks/`.

## The asset kit

`assets/kit/` has 249 pieces on 54 sheets: every piece with its size and where it rests is in `assets/kit/README.md`. **Look there before generating anything;** many sheets are hardly used yet: lab, medical, greenhouse, control room, security, reactor, hazards, lava, flooded cave, ruins, doors 2, vehicles. The monsters `leaper` and `boss` are rigged and not in the game. (The others go by the names the story gives them: `crawler` is the crab, `flyer` washing, `dropper` the lamp, `burrower` the young gut, `brute` Hruska, `husk` the dead; see `World.BEASTS`.)

The way from Tripo to the game: generate (HD v3.5, texture `extreme`, PBR, about 65 credits a sheet) → export GLB → `kit_survey.py` (takes it apart) → describe the pieces in `kit_pieces.py` → `kit.py` (straightens, cuts down, bakes, 8K) → `kit_list.py` → `bash tools/import.sh` → `tools/kit_look.gd` to see it. Monsters go through `kit_enemies.py`. Blender scripts are in `tools/blender/`, run through Blender or the Blender MCP; `hero_anims.py` and `cave_tunnel.py` have the project's folder (`F:/ORPHAXON`) written in them near the end, which you may have to change.

`assets/paint` (numbers, signs) is made by `tools/paint_signs.py`; `outside.png`, the view through the windows, by `tools/paint_outside.gd`.

## Story and text

- `story/STORY.md`: what happened, who knew it, when the player learns it, the rules the dead keep, and how it is to be written. **It spoils everything.** It is the authority when something in a room is in doubt.
- `story/script.md`: every word the game shows, under `## id` headings. The rooms call them by id. Only the prompts on the buttons (`hud.gd`) and the words *End of part two* (`lower.py`, the `use end` line) are elsewhere.
- Two things to keep: nothing before Level Six may show a giant man in a suit or a hand held out. That rules out such a look for the fourth boss, and it keeps the kit's bronze statue (`memorial`) out of the rooms. And nothing before `call_148` may connect the handshake with the sickness.

## The critics

The owner's standing way of reviewing: two separate reviewers who see the work itself, not your opinion of it, and who must **both** approve.

1. **The veteran:** thirty years in the industry; modelling, textures, game design as a whole.
2. **The young hit-maker:** a few years in, already making hits, immaculate taste in design and play.

With Claude, start each as its own fresh agent, give it the pictures and files by path, say what you want judged, ask for a plain APPROVED or NOT APPROVED with the faults that decide it, fix those, and go back to the same agent. New text goes to them too.

**Where their verdicts stand (9 December 2026):**

- *The writing:* approved by both.
- *The rooms, models, bosses and the way through:* both said NOT APPROVED, each naming what had to change, and each said that with those changes made it is approved and need not come back to them. The changes were made as they asked:
  - the bronze statue was taken off the pad (veteran): a giant in a spacesuit with his hand held out gave away Level Six in the first minute;
  - what lies behind the last door cannot be seen until it opens (young one);
  - numbers 70 to 72 were painted both on the pad and in the gate; the gate now begins at 73 (young one);
  - Washing sleeps with its wings half drawn in, so that its face and ribs show (young one).
- They judged pictures, room files and test runs. **Neither has played it, and neither says it is fair or fun in the hand.** What they said can wait is in [What is not done](#what-is-not-done).

## Testing

Those that play or photograph open a window and press the game's buttons: run one at a time, and leave the machine alone meanwhile. A `tools/*.gd` without a shell script of its own is started like this:

```
godot --path . --resolution 1600x900 --script res://tools/gear_look.gd -- --out=build/gear
```

| | |
|---|---|
| `bash tools/play.sh [--from=road] [--to=store]` | plays the whole game and prints PASS or FAIL, photographs to `build/plays/`. About fifteen minutes for all of it. `--to` stops before the section it names. Sections, in order: `pad gate hall rest gate2 hall2 back four road face store freezer hanging roost power locks glove harm tanks touch` |
| `bash tools/look.sh rooms…` | photographs rooms |
| `bash tools/check.sh` | parses every script |
| `node tools/light/phone_test.mjs build/phone build/pics [script.mjs]` | opens the phone build in a Chrome of its own, set up as a phone on its side, and plays the opening by touch. Its head lists the switches: `AT=store:35:3` begins there, `DESK=1` is a PC's browser instead, `FORM=etc2` shows the pictures real phones get, `CHIP=` picks a weaker graphics chip |
| `tools/gear_look.gd` | every weapon in his hand, and both maps |
| `tools/title_test.gd` | the title screen, saving and continuing |
| `tools/kit_look.gd` | every piece of the kit beside the hero |
| `tools/smooth_test.gd`, `input_test.gd`, `demo_test.gd`, `shot_sheets.gd`, `anim_sheets.gd`, `tunnel_walk.gd` | the hero's movement and animation, in the old test area |
| `python tools/contact.py "build/looks/x/*.png" out.png 4 640` | many pictures in one |

The bot cannot be hurt while it plays (except in the section `harm`), so the tests prove that the way is open, **not that the difficulty is right**. Nobody has yet played it through by hand with that question in mind. A failed boss fight is not always a fault in the game: the bot aims crudely and gives up after 150 seconds (`slay` in `rooms_test.gd`), and the Gut chooses its moves by chance. Run that section again before you look for a fault.

## The public site

https://agilancer.github.io/Orphaxon/ serves `play/` from `main`. Since 10 December 2026 that is **the whole game in its light copy**, for phones and browsers. Who comes with a PC is told on the title that the 8K game is in this repository. `_config.yml` keeps everything but `play/` out of the published site, because Pages allows 1 GB; if you add a folder to the root, add it there too. It is built by the script below. (`tools/web_build.py` is older: it would put the old test area there again.) GitHub takes no file over 100 MB.

### The game on phones

The owner wants the whole game to be playable on a phone, in the browser, with the 8K originals left alone. So there are two copies of the pictures: the 8K ones in `assets/`, for the desktop, and light ones that are made from them and never kept in git.

```
python tools/phone_build.py <godot> [--web-only]
```

makes a light copy of the project in `build/phone_src` and the page in `build/phone` (about a minute; the first time, longer). `--web-only` leaves the pictures as they were, for when only scripts changed. To publish, copy what is in `build/phone` over `play/` and bring it to `main`. Each time that can add some 250 MB to the repository for good, so do not do it for trifles.

| | Size |
|---|---|
| the page, the engine, rooms, scripts | 67 MB, less on the way because Pages packs it |
| the line's pictures and shapes (`top_*.zip`) | 63 MB, fetched at the start |
| Level Four's (`four_*.zip`) | 46 MB, fetched at the lift |
| on the graphics chip | about 190 MB of pictures and 70 MB of shapes, against 7,300 MB on the desktop |

Each area's file is there twice, `etc2` for phones and `s3tc` for computers; a visitor fetches one of them.

What is different in the light copy, and why:

- **Pictures** are made as large as each piece can appear on a phone's screen, and no larger. Pieces no room uses are left out (`tools/light/light_mesh.gd`), and shapes lose the detail too fine to see.
- **Ground, rock and walls** have shaders of their own (`tools/light/shaders`). They read their noise from pictures made beforehand (`noise_make.gd`), where the desktop works it out for every point. This alone doubled the speed on a weak chip. Change the desktop's `ground` or `rock` shader and you must change these too.
- **The size of the picture** follows the speed (`pace.gd`): between 440 and 1080 points high. It changes the whole canvas. Godot's own 3D scaling crashed AMD's driver on Windows in nearly half of the starts.
- **Every room and monster is drawn once behind the dark** when an area arrives (`World.warm`). Without that the game stood still for two seconds the first time he ran.
- **`tools/light/early.js`** runs before the engine and leaves out shader variants the game never uses, which took loading from 36 s to 11 s. If the console ever says that one of them is wanted, take it off the list there.
- **Words** are larger (`Hud.sz`), a long page turns at a paragraph, and the spoken line is at the top, clear of the thumbs.

Two traps. A shape with bones must not be packed (`ARRAY_FLAG_COMPRESS_ATTRIBUTES`), or the monster comes out torn. And nothing the game needs may be called inside an `assert`: exported games leave those lines out, and the story once went missing that way.

Measured on 10 December 2026 in a Chrome set up as a phone, all thirteen rooms: 52 to 88 frames a second on the small graphics chip inside a desktop processor, 83 to 132 on an RX 9070 XT, and no crash in ten starts. **It has not been on a real phone yet.** Try that first, an iPhone as well: Safari has been tried by nobody, and it gives a page less memory than Chrome does.

## What is not done

In the order I would take it:

1. **Play it by hand** for difficulty: damage, boss health, how much the animals drop. The bot needs about 95 seconds for the Gut, 46 for Lamps and 103 for No Number and, since its health was raised, about 90 for Washing with the plain shot. A boss's health and touch are in its file's `make()`; what its blows do is beside each blow.
2. **A loop between the branches.** The best place: the lamp room's floor (`roost`, about x 28 to 31) lies over the Face on the map. Make a shaft down into `face` (its map would grow from 17 to 27 high), closed until the lamp mother is dead. With the glove it would then be a second way to both. Bosses shut doors, not holes, so `World.shut` must learn to close `u` and `d` exits first.
3. **The phone version on real phones**: see [The game on phones](#the-game-on-phones). It is built, published and tested in a browser, but at the time of writing no phone had run it. The same light copy would also serve weak desktops, if the owner wants that (rule 3).
4. **Parts 3 to 9**, whose text is written in `script.md`: the house, the ward, the workings, power, Signals, Level Six, and the pad again with its clock. `STORY.md` says what must be learned where. The kit already has the lab, medical, quarters, greenhouse and control-room pieces for them.
5. **Sound.** There is none at all, no music and no effects. `STORY.md` relies on it in places (the speaker, the calls).
6. An ending that uses `certificate` (the figures always come to 212); now the game stops after the fourth boss with *End of part two*.
7. **A pause menu.** There is no way to pause, change the sound or quit from inside the game.

Smaller things the critics noticed. (Already done since: he shows as an outline where a boss covers him, `behind.gdshader`; the Gut has a light along its edge, `rim.gdshader`; the rules board fits the picture; signs, tins, the weapon's name and the map's letters are brighter or larger; Washing has 190 health instead of 110. Neither critic has seen these.)

- Washing has a skull and ribs and looks like a wraith, not like the sheet on the sign; the veteran calls it the weakest design of the four.
- The view through the gate's windows is visibly mirrored down the middle.
- Going back up for missed boots costs two loadings of an area (45 to 60 seconds from cold). Time it, and consider keeping more in memory.

## Traps

- **The hero's colours:** his armour is so dark that the white shine of a light on it is stronger than its purple, and he turns grey. So his lamp (`player.gd`) has no shine and his armour hardly any (`hero.gd`). If he is hard to see, strengthen the edge light behind him (`_rim` in `world.gd`), not the lamp.
- The saved game is `user://selkirk.save` (on Windows under `%APPDATA%/Godot/app_userdata/`). The tests keep their own and leave it alone.
- **Godot and GDScript:** give a type to every value taken from an untyped expression (`var x: float = …`), or the script does not parse. Never name a function after one of the engine's.
- Kill leftover Godot windows before a test; two at once run out of graphics memory.
- Pictures a test takes after a failure are a frame late: the next step may already have changed the room.
- A door he arrives by is open when he arrives, and shuts when he is 4.5 m away.
- Keep `.gitattributes`. Without its rule for line ends, git on Windows reports some 340 files as changed after every import.
- The plain walls and floors are drawn by a shader (`shaders/`), sharp at any distance, rather than from an 8K picture.
