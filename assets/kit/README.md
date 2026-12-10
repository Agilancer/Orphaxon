# The asset kit

Everything the world of Orphaxon is built from: the base, its machines and its wreckage, the infestation, the caves, and
the monsters. It was generated with Tripo (what was asked for is in `docs/tripo`; the sheets as they came are in
`!@ TRIPO MODELS/Kit` on the owner's computer, not in the repository), then straightened, cut down, named and brought to the hero's scale in Blender.

## Using it in Godot

Each folder is one sheet: `<sheet>.gltf` with its shape (`.bin`) and pictures beside it. All pieces of a sheet share one
material, so a room that takes its pieces from a few sheets stays cheap to draw.

- **One metre is one metre.** The hero is 1.78 m tall.
- **A piece is a node of its sheet, under its own name**, standing at the sheet's origin. Take the one you need:

  ```gdscript
  var sheet := preload("res://assets/kit/doors/doors.gltf").instantiate()
  var door := sheet.get_node("blast_door")
  sheet.remove_child(door)
  door.owner = null
  sheet.free()
  add_child(door)
  ```
- **Pieces face the camera** (+Z). Enemies do too: turn them 90° about y to walk along the level.
- **A piece's origin is where it rests**: `floor` the middle of its foot, `ceiling` the middle of its top, `wall` the middle
  of its back, `top` the middle of the surface one stands on, level with it, `middle` its own middle (pickups).
- The `.json` beside each sheet has every piece's size, its box (`low`, `high`) and its triangles, for placing pieces and
  making collision boxes by code.
- Screens, lamps and eyes glow through a picture of their own (`_glow.jpg`).

The walks stay on the spot; move the enemy yourself, at the speed in the table if its feet are not to slide. `downed` is
a figure that sits on the ground, wounded. The burrower's `burst` begins and ends under the ground at its origin: put that
where the hole is.

## What it costs

Every picture is 8192 × 8192. Packed for the graphics card, one sheet takes up to about 250 MB of its memory at full
size, so a room can hold only so many sheets at once, and **many phones cannot load pictures of this size at all**. The kit
is left out of the browser build (`export_presets.cfg`) until a room uses it. To make a lighter version, set
`process/size_limit` in the pictures' `.import` files (2048 takes a sixteenth of the memory) and let Godot import them
again; nothing needs to be made anew.

The first time Godot opens the project with the kit in it, it needs about ten minutes to import the pictures, and its
cache (`.godot/`, not part of the repository) grows to about 18 GB.

## Making it

`tools/blender/kit_pieces.py` says what each piece is called, how it is turned, how big it is and where it rests.

| Script | What it does |
|---|---|
| `tools/blender/kit_survey.py` | takes a new sheet apart, measures how its pieces should be turned, and draws them |
| `tools/blender/kit.py` | makes the sheets |
| `tools/blender/straighten.py` | makes what should be straight and flat so, for `kit.py`; `rails.py` mends what that leaves crooked: long thin parts, feet and wheels that do not stand level, tops that slope |
| `tools/blender/kit_enemies.py` | makes the enemies; `kit_burrower.py` makes the burrower's body and moves for it |
| `tools/blender/kit_queue.py` | runs them in an open Blender a step at a time |
| `tools/blender/kit_list.py` | writes the lists below |
| `tools/kit_look.gd` | stands every piece beside the hero in Godot, checks it and photographs it |

A sheet takes 2 to 6 minutes and about 6 GB of memory.

<!-- list: made by tools/blender/kit_list.py -->

249 pieces on 54 sheets, 3,362,977 triangles in all.

### enemies

| Enemy | Wide × high × deep, m | Bones | Triangles | Moves (seconds; ↻ goes round) | Its walk's speed, m/s |
|---|---|---|---|---|---|
| `beetle` | 1.3 × 1.4 × 1.1 | 16 | 39,832 | `walk` 2.6 ↻ |  |
| `borer` | 2.9 × 2.6 × 12.0 | 17 | 89,999 | none: move its bones |  |
| `boss` | 4.8 × 4.2 × 2.4 | 78 | 38,712 | `downed` 13.8 ↻, `slash` 6.6, `walk` 2.3 ↻ | 3.33 |
| `brute` | 2.7 × 2.5 × 0.89 | 78 | 39,634 | `downed` 13.8 ↻, `slash` 6.6, `walk` 2.3 ↻ | 1.76 |
| `burrower` | 1.2 × 1.2 × 4.4 | 17 | 40,852 | `burst` 2.8, `idle` 2.4 ↻, `slither` 1.2 ↻ |  |
| `crawler` | 1.4 × 1.3 × 1.0 | 51 | 38,306 | `walk` 0.9 ↻ |  |
| `dropper` | 1.2 × 1.1 × 0.87 | 76 | 39,378 | none: move its bones |  |
| `flyer` | 2.2 × 1.5 × 1.4 | 34 | 38,422 | none: move its bones |  |
| `husk` | 1.8 × 1.9 × 0.50 | 78 | 39,866 | `downed` 13.8 ↻, `idle` 15.3 ↻, `walk` 2.3 ↻ | 1.21 |
| `lampmother` | 4.9 × 4.8 × 4.6 | 77 | 78,504 | `walk` 2.6 ↻ |  |
| `leaper` | 1.7 × 1.5 × 1.4 | 69 | 39,252 | `walk` 2.6 ↻ |  |
| `stalker` | 1.4 × 1.4 × 1.6 | 86 | 39,252 | `walk` 2.6 ↻ |  |
| `titan` | 4.4 × 5.2 × 1.8 | 78 | 77,330 | `idle` 15.3 ↻, `slash` 6.6, `throw` 3.8, `walk` 2.3 ↻ | 3.13 |

### doors

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `hatch_red` | 2.4 × 2.6 × 1.1 | wall | 9,000 |
| `hatch_blue` | 2.4 × 2.6 × 1.0 | wall | 9,000 |
| `door_frame` | 2.7 × 3.4 × 1.0 | floor | 14,000 |
| `vent_cover` | 0.91 × 0.90 × 0.41 | wall | 3,500 |
| `airlock_door` | 2.2 × 3.4 × 0.81 | floor | 14,000 |
| `blast_door` | 3.6 × 4.2 × 1.4 | floor | 16,000 |

### stations

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `save_station` | 4.4 × 3.0 × 4.8 | floor | 13,998 |
| `map_terminal` | 1.2 × 2.2 × 1.4 | floor | 12,000 |
| `recharge_booth` | 2.4 × 3.0 × 2.6 | floor | 18,000 |
| `suit_booth` | 2.5 × 3.0 × 2.2 | floor | 16,000 |
| `lift` | 2.6 × 2.9 × 2.7 | floor | 12,000 |
| `upgrade_pedestal` | 1.0 × 1.7 × 1.0 | floor | 10,000 |

### pickups

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `upgrade_capsule` | 0.48 × 0.90 × 0.48 | middle | 6,000 |
| `energy_tank` | 0.47 × 0.70 × 0.36 | middle | 5,998 |
| `ammo_pack` | 0.50 × 0.60 × 0.30 | middle | 6,000 |
| `breakable_block` | 1.0 × 1.0 × 1.0 | floor | 4,000 |
| `reinforced_block` | 1.0 × 1.1 × 1.1 | floor | 7,000 |

### structure

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `pillar` | 1.8 × 4.6 × 1.8 | floor | 12,000 |
| `floor_grate` | 2.0 × 0.28 × 1.9 | top | 6,000 |
| `wall_rib` | 1.4 × 4.4 × 0.79 | floor | 12,000 |
| `railing` | 2.4 × 0.9 × 0.63 | floor | 6,000 |
| `truss_girder` | 6.0 × 1.2 × 1.3 | ceiling | 14,000 |
| `wall_panel` | 1.5 × 3.2 × 0.66 | floor | 10,000 |

### pipes_lights

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `pipe_run` | 4.0 × 0.58 × 0.60 | wall | 8,000 |
| `pipe_valve` | 1.8 × 1.4 × 0.61 | wall | 11,999 |
| `cable_lamp` | 1.3 × 1.4 × 0.43 | wall | 12,000 |
| `strip_light` | 2.0 × 0.31 × 0.28 | ceiling | 5,000 |
| `pipe_elbow` | 2.8 × 0.62 × 0.50 | wall | 8,000 |
| `beacon` | 0.26 × 0.40 × 0.25 | floor | 5,000 |

### wreckage

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `fallen_slab` | 2.2 × 0.59 × 1.4 | floor | 8,000 |
| `torn_panel` | 1.7 × 2.0 × 0.81 | floor | 8,999 |
| `rubble_heap` | 2.4 × 1.9 × 2.5 | floor | 12,000 |
| `open_crate` | 1.1 × 1.3 × 1.5 | floor | 12,000 |
| `bent_girder` | 3.2 × 1.9 × 0.93 | floor | 7,000 |
| `broken_light` | 0.49 × 0.90 × 0.56 | ceiling | 7,000 |

### dead_crew

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `crew_sitting` | 0.93 × 1.4 × 1.1 | floor | 16,000 |
| `crew_face_down` | 1.9 × 0.53 × 1.0 | floor | 16,000 |
| `crew_on_back` | 1.8 × 0.72 × 1.2 | floor | 16,000 |
| `crew_crumpled` | 1.8 × 0.60 × 1.1 | floor | 15,999 |
| `helmet_cracked` | 0.36 × 0.34 × 0.42 | floor | 5,000 |
| `rifle` | 0.9 × 0.10 × 0.40 | floor | 6,000 |
| `helmet_open` | 0.38 × 0.36 × 0.58 | floor | 5,000 |

### infestation_walls

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `wall_crust` | 1.8 × 2.4 × 0.59 | wall | 10,000 |
| `ceiling_growth` | 0.90 × 1.8 × 0.88 | ceiling | 10,000 |
| `tendrils` | 1.6 × 2.2 × 1.2 | ceiling | 14,000 |
| `membrane` | 2.1 × 3.2 × 0.80 | wall | 10,000 |
| `wall_veins` | 1.8 × 2.4 × 0.67 | wall | 12,000 |
| `hanging_pod` | 0.85 × 1.6 × 0.77 | ceiling | 9,000 |

### infestation_floors

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `egg_sacs` | 1.2 × 1.9 × 1.4 | floor | 12,000 |
| `nest_mound` | 2.8 × 1.7 × 2.8 | floor | 12,000 |
| `cocoon` | 1.1 × 2.1 × 0.9 | floor | 12,000 |
| `bones` | 1.8 × 0.86 × 1.8 | floor | 14,000 |
| `spore_pods` | 1.2 × 1.6 × 0.78 | floor | 10,000 |
| `split_egg` | 1.1 × 1.4 × 1.0 | floor | 10,000 |

### cave_rock

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `stalactites` | 1.8 × 2.4 × 1.8 | ceiling | 9,000 |
| `stalagmites` | 1.6 × 2.2 × 1.4 | floor | 9,000 |
| `boulder` | 1.1 × 1.8 × 1.1 | floor | 6,000 |
| `column` | 2.5 × 4.6 × 2.8 | floor | 9,000 |
| `column_thin` | 1.9 × 4.6 × 2.0 | floor | 9,000 |
| `loose_rock` | 0.70 × 0.33 × 0.67 | floor | 1,500 |
| `ledge` | 3.2 × 1.7 × 2.3 | top | 9,000 |
| `rubble` | 2.2 × 0.85 × 1.6 | floor | 7,000 |

### cave_life

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `crystals` | 1.1 × 1.6 × 1.1 | floor | 8,000 |
| `crystal_spire` | 1.5 × 2.4 × 1.4 | floor | 8,000 |
| `mushrooms` | 1.0 × 1.5 × 1.0 | floor | 10,000 |
| `shelf_fungus` | 1.0 × 1.5 × 1.0 | floor | 11,000 |
| `frond_plant` | 0.82 × 1.4 × 0.79 | floor | 11,000 |
| `hanging_roots` | 1.3 × 2.4 × 1.2 | ceiling | 12,000 |

### surface_rock

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `cliff` | 7.5 × 9.0 × 6.9 | floor | 14,000 |
| `rock_spire` | 6.8 × 10.0 × 6.8 | floor | 12,000 |
| `rock_arch` | 8.0 × 8.0 × 7.1 | floor | 14,000 |
| `mesa` | 7.6 × 8.0 × 6.7 | floor | 14,000 |
| `outcrop` | 3.1 × 4.0 × 3.0 | floor | 12,000 |
| `rock_shards` | 4.0 × 4.5 × 3.2 | floor | 12,000 |

### base_exterior

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `antenna_mast` | 3.7 × 14.0 × 3.7 | floor | 14,000 |
| `landing_pad` | 14.0 × 3.7 × 13.7 | floor | 18,000 |
| `base_entrance` | 10.0 × 5.5 × 10.9 | floor | 22,000 |
| `floodlight_tower` | 2.3 × 9.0 × 2.5 | floor | 13,999 |
| `corridor_tube` | 9.0 × 3.8 × 3.5 | floor | 16,000 |
| `dome` | 13.3 × 6.0 × 14.5 | floor | 18,000 |

### gunship

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `gunship` | 12.0 × 4.8 × 7.9 | floor | 60,000 |

### walls_windows

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `window_wall` | 3.4 × 3.2 × 0.70 | floor | 11,000 |
| `window_wall_b` | 3.4 × 3.2 × 0.67 | floor | 11,000 |
| `wall_plates` | 2.2 × 3.2 × 0.53 | floor | 10,000 |
| `wall_recess` | 2.6 × 3.2 × 0.54 | floor | 10,000 |
| `wall_pipes` | 0.78 × 3.2 × 0.45 | floor | 10,000 |
| `floor_kerb` | 3.2 × 0.51 × 0.90 | floor | 9,000 |
| `wall_machinery` | 1.2 × 1.5 × 0.43 | wall | 7,000 |

### stairs_catwalks

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `support_leg` | 2.0 × 3.0 × 2.2 | floor | 10,000 |
| `ramp` | 3.7 × 2.4 × 1.3 | floor | 10,000 |
| `catwalk` | 4.0 × 0.62 × 0.9 | top | 11,997 |
| `ladder` | 0.81 × 3.2 × 0.16 | floor | 5,000 |
| `floor_plate` | 2.0 × 0.38 × 2.5 | top | 7,000 |
| `stairs` | 3.0 × 2.4 × 1.4 | floor | 14,000 |
| `catwalk_short` | 3.0 × 0.56 × 1.2 | top | 10,000 |

### doors_2

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `hatch_green` | 1.8 × 2.6 × 0.63 | wall | 9,000 |
| `hatch_yellow` | 1.8 × 2.6 × 0.66 | wall | 9,000 |
| `hangar_door` | 3.6 × 4.6 × 1.0 | floor | 14,000 |
| `roll_shutter` | 2.7 × 3.4 × 0.82 | floor | 14,000 |
| `glass_door` | 1.8 × 3.0 × 0.47 | floor | 11,000 |
| `keypad_door` | 1.4 × 2.6 × 0.41 | floor | 8,000 |

### hazards

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `shock_coil` | 0.64 × 1.6 × 0.70 | floor | 9,000 |
| `lift_platform` | 3.0 × 2.9 × 2.9 | top | 13,999 |
| `shock_coil_small` | 0.48 × 1.1 × 0.47 | floor | 7,000 |
| `laser_gate` | 2.0 × 3.4 × 1.4 | floor | 13,000 |
| `steam_engine` | 2.0 × 1.2 × 1.0 | floor | 13,000 |
| `big_fan` | 1.8 × 1.5 × 0.89 | wall | 11,000 |

### pickups_2

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `energy_orb` | 0.49 × 0.60 × 0.31 | middle | 6,999 |
| `missile_pack` | 0.52 × 0.60 × 0.26 | middle | 8,000 |
| `health_cell` | 0.39 × 0.50 × 0.19 | middle | 7,000 |
| `key_card` | 0.33 × 0.42 × 0.15 | middle | 5,000 |
| `data_tablet` | 0.34 × 0.42 × 0.20 | middle | 5,000 |
| `upgrade_module` | 0.54 × 0.60 × 0.30 | middle | 7,000 |

### security

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `hover_drone` | 1.0 × 0.81 × 0.67 | middle | 11,998 |
| `radar_turret` | 1.4 × 1.7 × 1.4 | floor | 13,000 |
| `wall_turret` | 0.90 × 0.90 × 1.2 | wall | 9,000 |
| `sentry_robot` | 1.0 × 1.6 × 1.3 | floor | 14,999 |
| `sentry_gun` | 0.84 × 1.6 × 1.1 | floor | 14,000 |
| `broken_drone` | 0.90 × 0.84 × 1.2 | middle | 11,006 |
| `camera` | 0.20 × 0.50 × 0.76 | wall | 6,010 |

### lab

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `specimen_tank` | 1.4 × 2.6 × 1.4 | floor | 11,000 |
| `specimen_tank_broken` | 1.4 × 2.6 × 1.5 | floor | 11,999 |
| `robot_arm` | 2.3 × 1.9 × 1.1 | floor | 12,000 |
| `sample_fridge` | 1.0 × 2.2 × 0.9 | floor | 11,998 |
| `sample_fridge_narrow` | 0.74 × 2.1 × 0.84 | floor | 11,000 |
| `body_scanner` | 2.4 × 1.6 × 1.1 | floor | 12,000 |
| `work_bench` | 2.4 × 1.2 × 1.0 | floor | 13,000 |

### medical

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `healing_pod` | 2.4 × 1.0 × 0.86 | floor | 14,000 |
| `exam_bed` | 2.2 × 0.78 × 0.76 | floor | 13,999 |
| `monitor_stand` | 0.74 × 1.7 × 0.68 | floor | 12,998 |
| `injector` | 0.37 × 0.90 × 0.37 | ceiling | 5,000 |
| `medicine_cabinet` | 1.4 × 2.1 × 0.68 | floor | 12,000 |
| `folding_chair` | 0.57 × 1.2 × 0.85 | floor | 13,000 |

### crew_quarters

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `bunk_bed` | 2.1 × 1.8 × 1.1 | floor | 18,000 |
| `kitchen_counter` | 2.6 × 1.4 × 1.2 | floor | 11,000 |
| `shower` | 1.3 × 2.3 × 1.3 | floor | 12,000 |
| `corner_sofa` | 2.7 × 1.0 × 1.6 | floor | 12,000 |
| `desk` | 2.0 × 1.6 × 1.5 | floor | 16,000 |

### reactor

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `reactor_core` | 2.5 × 4.6 × 2.4 | floor | 18,000 |
| `coolant_pump` | 2.3 × 1.7 × 2.5 | floor | 13,000 |
| `turbine` | 4.2 × 1.3 × 1.5 | floor | 17,000 |
| `generator` | 2.2 × 1.2 × 1.4 | floor | 14,000 |
| `power_coupling` | 1.0 × 1.8 × 1.4 | floor | 9,000 |
| `fuel_rods` | 1.9 × 2.0 × 1.4 | floor | 13,000 |
| `breaker_box` | 0.86 × 1.9 × 0.80 | floor | 8,000 |
| `switch_box` | 0.73 × 1.9 × 0.76 | floor | 8,000 |

### cargo

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `cargo_container` | 5.0 × 2.3 × 2.0 | floor | 14,000 |
| `crate_stack` | 2.4 × 2.7 × 2.5 | floor | 15,000 |
| `fork_loader` | 2.9 × 2.2 × 1.3 | floor | 16,000 |
| `barrels` | 2.0 × 2.0 × 1.1 | floor | 11,000 |
| `crane_hook` | 1.1 × 2.4 × 0.68 | ceiling | 5,000 |
| `conveyor` | 5.0 × 0.81 × 1.0 | floor | 13,998 |

### control_room

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `wall_screen` | 4.0 × 1.9 × 0.53 | wall | 11,000 |
| `hologram_table` | 2.6 × 0.76 × 2.5 | floor | 13,000 |
| `server_rack` | 1.1 × 2.4 × 1.0 | floor | 13,000 |
| `radio_desk` | 2.0 × 1.4 × 1.1 | floor | 13,000 |
| `dish` | 1.4 × 2.2 × 1.2 | floor | 8,000 |
| `command_chair` | 0.94 × 1.5 × 1.0 | floor | 12,000 |

### greenhouse

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `water_tank` | 2.1 × 2.6 × 2.8 | floor | 11,000 |
| `plant_wall` | 1.3 × 2.2 × 0.92 | floor | 14,000 |
| `hanging_planter` | 1.1 × 1.5 × 1.1 | ceiling | 18,000 |
| `plant_wall_overgrown` | 1.3 × 2.2 × 0.84 | floor | 18,000 |
| `seed_cabinet` | 1.6 × 1.6 × 0.93 | floor | 8,000 |
| `grow_lamp` | 1.2 × 2.2 × 1.3 | floor | 11,998 |

### clutter

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `toolbox` | 0.60 × 0.62 × 0.67 | floor | 11,000 |
| `fire_extinguisher` | 0.24 × 0.60 × 0.17 | floor | 5,000 |
| `gas_bottles` | 1.0 × 1.5 × 0.65 | floor | 12,000 |
| `warning_barrier` | 1.2 × 1.1 × 0.68 | floor | 6,000 |
| `work_lamp` | 1.1 × 1.7 × 1.0 | floor | 7,000 |
| `waste_bin` | 0.79 × 1.1 × 0.70 | floor | 9,000 |

### mine

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `drill_rig` | 2.6 × 4.3 × 2.5 | floor | 20,000 |
| `ore_cart` | 1.7 × 1.8 × 1.3 | floor | 14,000 |
| `mine_track` | 3.0 × 0.32 × 0.78 | floor | 10,000 |
| `mine_support` | 3.6 × 3.7 × 1.9 | floor | 12,000 |
| `mine_support_ore` | 4.4 × 3.4 × 2.7 | floor | 14,000 |
| `lamp_post` | 0.71 × 3.0 × 0.71 | floor | 4,000 |

### vehicles

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `rover` | 5.6 × 2.5 × 3.1 | floor | 20,000 |
| `rover_roof_rack` | 5.6 × 2.4 × 3.2 | floor | 19,999 |
| `crane_truck` | 6.4 × 5.0 × 3.4 | floor | 24,000 |
| `rover_wreck` | 5.4 × 2.2 × 2.9 | floor | 20,000 |
| `truck_cab` | 3.2 × 2.8 × 2.7 | floor | 14,000 |
| `rover_rusty` | 5.4 × 2.3 × 2.7 | floor | 18,000 |
| `trailer` | 4.8 × 1.7 × 1.9 | floor | 12,000 |

### infestation_growths

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `flesh_barrier` | 5.2 × 3.4 × 3.5 | floor | 18,000 |
| `tentacle` | 1.9 × 2.8 × 1.5 | floor | 9,000 |
| `overgrown_pillar` | 2.5 × 3.2 × 2.7 | floor | 12,000 |
| `overgrown_pillar_b` | 1.9 × 3.2 × 2.0 | floor | 11,000 |
| `overgrown_console` | 1.6 × 1.5 × 1.6 | floor | 14,000 |
| `floor_growth` | 3.2 × 0.53 × 2.1 | floor | 16,000 |

### ruins

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `ruin_door` | 1.8 × 4.6 × 0.88 | floor | 13,000 |
| `altar` | 1.4 × 1.3 × 1.4 | floor | 8,000 |
| `statue` | 1.4 × 3.6 × 1.4 | floor | 14,000 |
| `carved_wall` | 3.2 × 2.3 × 1.1 | floor | 12,000 |
| `carved_pillar` | 1.4 × 4.6 × 1.1 | floor | 11,999 |
| `broken_wall` | 3.2 × 2.7 × 1.0 | floor | 10,000 |
| `carved_stone` | 1.1 × 3.0 × 0.78 | floor | 10,999 |

### lava

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `lava_rock` | 3.0 × 1.9 × 2.7 | floor | 11,000 |
| `lava_vent` | 2.6 × 1.5 × 2.4 | floor | 10,000 |
| `lava_slab` | 2.8 × 0.92 × 2.4 | top | 10,000 |
| `lava_ledge` | 3.0 × 1.2 × 2.8 | top | 10,000 |
| `basalt_columns` | 6.5 × 2.4 × 4.9 | floor | 9,000 |
| `obsidian` | 3.7 × 1.9 × 2.7 | floor | 9,000 |
| `lava_crust` | 3.0 × 0.9 × 2.5 | floor | 11,000 |
| `lava_crust_b` | 3.0 × 1.0 × 2.8 | floor | 11,000 |

### flooded_cave

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `coral` | 2.3 × 1.3 × 2.1 | floor | 15,000 |
| `water_plants` | 2.5 × 1.6 × 2.3 | floor | 16,000 |
| `slime_rock` | 2.4 × 1.3 × 2.1 | floor | 14,000 |
| `hanging_moss` | 2.6 × 1.8 × 0.75 | ceiling | 14,999 |
| `giant_shell` | 1.4 × 1.3 × 1.1 | floor | 11,000 |
| `pool_edge` | 3.2 × 1.2 × 2.8 | floor | 12,000 |

### doorways

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `doorway` | 2.9 × 3.4 × 2.1 | floor | 13,998 |
| `cover_plates` | 2.8 × 2.7 × 1.9 | wall | 10,000 |
| `cover_barred` | 2.7 × 2.7 × 1.9 | wall | 10,000 |
| `cover_net` | 2.7 × 2.7 × 2.1 | wall | 13,998 |
| `cover_net_b` | 3.2 × 2.7 × 2.0 | wall | 14,000 |
| `leaf` | 2.7 × 3.0 × 1.3 | floor | 8,000 |

### tram

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `tram` | 15.0 × 4.1 × 2.7 | floor | 46,000 |

### airlock_gate

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `airlock_gate` | 9.6 × 8.6 × 1.9 | floor | 46,000 |

### giant_fan

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `housing` | 7.0 × 6.6 × 4.5 | wall | 24,000 |
| `rotor` | 5.5 × 5.6 × 2.5 | middle | 16,000 |

### memorial

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `memorial` | 2.6 × 7.4 × 2.0 | floor | 40,000 |

### water_tanks

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `water_tanks` | 9.6 × 9.4 × 3.3 | floor | 45,999 |

### freight_crane

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `freight_crane` | 15.9 × 14.0 × 8.0 | floor | 46,000 |

### launch_tower

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `launch_tower` | 12.6 × 30.0 × 8.9 | floor | 46,000 |

### radio_dish

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `radio_dish` | 14.1 × 17.0 × 13.2 | floor | 46,000 |

### beast_skeleton

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `beast_skeleton` | 24.0 × 6.0 × 9.0 | floor | 60,000 |

### cold_store

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `cold_store` | 11.0 × 8.2 × 3.6 | floor | 46,000 |

### reactor_core

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `reactor_core` | 9.2 × 11.0 × 9.2 | floor | 49,999 |

### boring_machine

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `boring_machine` | 17.0 × 8.3 × 6.8 | floor | 50,000 |

### hanging_hive

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `hanging_hive` | 6.5 × 7.5 × 6.5 | ceiling | 46,000 |

### upgrades_worn

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `boot` | 0.20 × 0.72 × 0.36 | floor | 9,000 |
| `boot_b` | 0.19 × 0.72 × 0.35 | floor | 9,000 |
| `dash_unit` | 0.24 × 0.85 × 0.35 | middle | 9,000 |
| `chest_plate` | 0.57 × 0.85 × 0.61 | middle | 10,000 |
| `claw` | 0.27 × 0.85 × 0.34 | middle | 10,000 |
| `visor` | 0.36 × 0.60 × 0.45 | middle | 8,000 |

### upgrades_beams

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `head_three` | 0.23 × 1.1 × 0.22 | middle | 9,999 |
| `head_ice` | 0.23 × 1.1 × 0.24 | middle | 14,000 |
| `head_plasma` | 0.22 × 1.1 × 0.22 | middle | 10,000 |
| `head_wave` | 0.23 × 1.1 × 0.23 | middle | 11,000 |
| `head_charge` | 0.22 × 1.1 × 0.20 | middle | 10,000 |

### upgrades_supplies

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `charges` | 0.29 × 0.9 × 0.30 | middle | 12,000 |
| `big_charge` | 0.24 × 0.9 × 0.22 | middle | 9,000 |
| `air_tank` | 0.27 × 0.90 × 0.25 | middle | 9,000 |
| `shield` | 0.65 × 0.75 × 0.35 | middle | 9,000 |
| `map_case` | 0.45 × 0.60 × 0.30 | middle | 8,000 |

### spitter

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `spitter` | 1.0 × 1.9 × 0.89 | floor | 26,000 |

### drifter

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `drifter` | 1.8 × 2.3 × 1.7 | middle | 25,998 |

### shroud

| Piece | Wide × high × deep, m | Rests on | Triangles |
|---|---|---|---|
| `shroud` | 7.6 × 6.2 × 2.2 | middle | 48,000 |

<!-- end of list -->
