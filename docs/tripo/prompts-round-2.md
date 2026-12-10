# Round 2: what was sent to Tripo, and what came of it

Generated on 2026-12-09, approved by the user beforehand as one plan (`plan-round-2.md`). Every model: `tripo_text_to_model`, HD v3.5 (`v3.5-20261108`),
texture on at `extreme` (8K), PBR on, delight on; the creatures also `face_limit` 40000. Credits are estimates from the
reference rules: 24 models at 65 = 1,560, three rigs at 20 = 60, seven ready-made moves at 10 = 70: **about 1,690**. The
downloads were made with `tripo_export_model` (GLB), which uses the export quota, not credits.

The files are `NN Name (meshopt).glb` here and `enemies/NN Name (rigged).glb`; `tools/blender/kit.py` and `kit_enemies.py`
make `assets/kit` from them.

| # | Sheet | Pieces made of it (`assets/kit/<sheet>`) | Idempotency key | Task | Model | Export |
|---|---|---|---|---|---|---|
| 19 | Walls and windows | `walls_windows`: window_wall, window_wall_b, wall_plates, wall_recess, wall_pipes, floor_kerb, wall_machinery | orphaxon-sheet19-walls-windows-v1 | 01a25c6a-b425-7d6d-b6d1-89d13128e7ae | 01a25c6d-647b-7770-bbca-8bde9fca145d | 01a25c70-13cb-755c-ae14-e09f8185b825 |
| 20 | Stairs and catwalks | `stairs_catwalks`: support_leg, ramp, catwalk, ladder, floor_plate, stairs, catwalk_short | orphaxon-sheet20-stairs-catwalks-v1 | 01a25c6f-e63e-774a-a412-7e6b612e82ea | 01a25c72-59af-775e-8ee4-b82638ab29e4 | 01a25c75-06f8-755e-a49d-6ae7f89b731b |
| 21 | Doors 2 | `doors_2`: hatch_green, hatch_yellow, hangar_door, roll_shutter, glass_door, keypad_door | orphaxon-sheet21-doors2-v1 | 01a25c6f-eea0-7934-8a73-f661860294ca | 01a25c72-72fa-7532-a23a-4cc7aa159f97 | 01a25c75-009b-7b0b-9979-2d44444368bd |
| 22 | Hazards | `hazards`: shock_coil, lift_platform, shock_coil_small, laser_gate, steam_engine, big_fan | orphaxon-sheet22-hazards-v1 | 01a25c70-4518-7af2-95d5-fb1aaa5fea26 | 01a25c73-22b3-72e5-ac50-2755b7898aee | 01a25c75-657d-733e-bc00-eb2ea7ddbc24 |
| 23 | Pickups 2 | `pickups_2`: energy_orb, missile_pack, health_cell, key_card, data_tablet, upgrade_module | orphaxon-sheet23-pickups2-v1 | 01a25c70-4789-709f-8d01-b301443130cf | 01a25c72-a5cb-75e4-b089-5f8bce58f8f6 | 01a25c75-0d6c-79a3-bbc2-327e26ed9a32 |
| 24 | Security machines | `security`: hover_drone, radar_turret, wall_turret, sentry_robot, sentry_gun, broken_drone, camera | orphaxon-sheet24-security-v1 | 01a25c70-49f2-7d76-9e19-c51aba4e1fcb | 01a25c72-d6d4-766f-9fc7-f027005df9d4 | 01a25c75-42a1-743d-bc1e-86900716c7a8 |
| 25 | Lab | `lab`: specimen_tank, specimen_tank_broken, robot_arm, sample_fridge, sample_fridge_narrow, body_scanner, work_bench | orphaxon-sheet25-lab-v1 | 01a25c74-736b-715c-93f2-29474a17659d | 01a25c77-4cb6-7c5f-8b58-e9a0a953d82a | 01a25c7e-9b54-77eb-856d-d935a6b8e2c4 |
| 26 | Medical bay | `medical`: healing_pod, exam_bed, monitor_stand, injector, medicine_cabinet, folding_chair | orphaxon-sheet26-medical-v1 | 01a25c74-762c-7e7b-9c5a-2c9be1647ed3 | 01a25c77-4010-74b8-b253-716eeb060a78 | 01a25c80-d901-7d7b-bf4c-4156bb53d237 |
| 27 | Crew quarters | `crew_quarters`: bunk_bed, kitchen_counter, shower, corner_sofa, desk | orphaxon-sheet27-quarters-v1 | 01a25c74-7d3d-7bca-a85d-9e5eefc1359b | 01a25c78-365c-7a3b-b0ad-a529a73c6ff5 | 01a25c7e-88ae-7e1b-af6d-aad677304c6e |
| 28 | Reactor | `reactor`: reactor_core, coolant_pump, turbine, generator, power_coupling, fuel_rods, breaker_box, switch_box | orphaxon-sheet28-reactor-v1 | 01a25c74-7f9c-7ccc-9432-02e0421a9303 | 01a25c77-5cb6-75d5-9974-3ac3019125d6 | 01a25c7e-6111-7898-8a78-57c35a1ca904 |
| 29 | Cargo bay | `cargo`: cargo_container, crate_stack, fork_loader, barrels, crane_hook, conveyor | orphaxon-sheet29-cargo-v1 | 01a25c74-81d6-72ce-be49-feae786b0466 | 01a25c77-2e50-7161-afc4-7f8ee5d486ed | 01a25c7e-8344-7017-9976-aafb1d9d56de |
| 30 | Control room | `control_room`: wall_screen, hologram_table, server_rack, radio_desk, dish, command_chair | orphaxon-sheet30-control-v1 | 01a25c7d-7983-707a-889a-cc17d0fd4400 | 01a25c80-b412-7b27-85ed-24398688d0f3 | 01a25c82-c79d-73d5-945f-4b361b511b62 |
| 31 | Greenhouse | `greenhouse`: water_tank, plant_wall, hanging_planter, plant_wall_overgrown, seed_cabinet, grow_lamp | orphaxon-sheet31-greenhouse-v1 | 01a25c7d-7be8-75ad-b840-579753c13757 | 01a25c80-8842-7326-b2d9-caddb927adff | 01a25c82-a43f-7f36-98ba-2e909cc658d6 |
| 32 | Clutter | `clutter`: toolbox, fire_extinguisher, gas_bottles, warning_barrier, work_lamp, waste_bin | orphaxon-sheet32-clutter-v1 | 01a25c7d-7e51-75c0-b61f-384934e36d8b | 01a25c80-d7e2-7745-9597-68e7bccbba51 | 01a25c82-adaf-73d1-ae6f-60a765b0f1d8 |
| 33 | Mine | `mine`: drill_rig, ore_cart, mine_track, mine_support, mine_support_ore, lamp_post | orphaxon-sheet33-mine-v1 | 01a25c7d-80b8-7572-8106-3925219c031d | 01a25c80-8450-7146-ba76-f00655a8cf64 | 01a25c82-8c55-70ac-9041-9ec19bb2216a |
| 34 | Vehicles | `vehicles`: rover, rover_roof_rack, crane_truck, rover_wreck, truck_cab, rover_rusty, trailer | orphaxon-sheet34-vehicles-v1 | 01a25c7d-832e-7c33-a235-609882534fd1 | 01a25c81-1626-7a6a-ade9-3ea961b43b3b | 01a25c82-cd25-76c5-869c-f47c1f7da202 |
| 35 | Infestation 2 | `infestation_growths`: flesh_barrier, tentacle, overgrown_pillar, overgrown_pillar_b, overgrown_console, floor_growth | orphaxon-sheet35-infestation3-v1 | 01a25c7e-0003-73f3-aa2f-8f253548f5a3 | 01a25c80-cb82-72fc-bbf9-964228f13165 | 01a25c82-9e75-74a9-bf25-fd9d07d8ddef |
| 36 | Alien ruins | `ruins`: ruin_door, altar, statue, carved_wall, carved_pillar, broken_wall, carved_stone | orphaxon-sheet36-ruins-v1 | 01a25c7e-028b-7381-bdb3-82f5ecdaa370 | 01a25c80-e6fe-7e09-bdb1-8950789de5ce | 01a25c82-bc2d-7e07-bd0e-9ea3d5a7e78d |
| 37 | Lava caves | `lava`: lava_rock, lava_vent, lava_slab, lava_ledge, basalt_columns, obsidian, lava_crust, lava_crust_b | orphaxon-sheet37-lava-v1 | 01a25c7e-04ec-7ee2-80a3-12526431639b | 01a25c80-f66b-71b3-b829-89293487af9f | 01a25c82-bc87-7179-ad68-c51cdafacc92 |
| 38 | Flooded caves | `flooded_cave`: coral, water_plants, slime_rock, hanging_moss, giant_shell, pool_edge | orphaxon-sheet38-flooded-v1 | 01a25c7e-075e-77ab-9285-79c7f15ae602 | 01a25c81-7be2-7c4b-bfc5-bd7f35052eac | 01a25c82-a694-7ea2-acb4-1eed6b24ef36 |
| 39 | Leaper | `enemies/leaper` | orphaxon-39-leaper-v1 | 01a25c80-4f64-799b-9ae0-2b87d872c3de | 01a25c83-07ab-7b3a-a5a8-0afebee0ddcb | 01a25c8b-4e5a-72e5-8805-0cb71b1a2da4 |
| 40 | Burrower | `enemies/burrower` | orphaxon-40-burrower-v1 | 01a25c80-51e0-7ed7-9de0-0b938b373be8 | 01a25c82-daae-7c84-a5b6-567dfa6e2a15 | 01a25c88-09f6-72cb-8c5a-10e59813ecbb |
| 41 | Brute | `enemies/brute` | orphaxon-41-brute-v1 | 01a25c80-5461-790e-b5cd-454cd8a876e0 | 01a25c82-978d-72a4-8fc9-b0ff616b6df4 | 01a25c8b-7540-7625-a6a0-ed04b6c6fd3d |
| 42 | Boss | `enemies/boss` | orphaxon-42-boss-v1 | 01a25c80-56ed-7bff-958d-4ccb62f638e7 | 01a25c82-c213-789e-bb6f-01b9be8e8740 | 01a25c8b-5950-70cc-8266-2ab71d1cefbe |

## Rigs and moves

| Step | Idempotency key | Task | Result |
|---|---|---|---|
| Leaper: rig, quadruped | orphaxon-39-leaper-rig-v1 | 01a25c87-c2fb-7e69-9253-cc0c29f39d4c | model 01a25c88-93ca-7be7-b75b-cd8ece51cf21 |
| Brute: rig, biped | orphaxon-41-brute-rig-v1 | 01a25c87-c452-7c95-9e92-b1018a191fb8 | model 01a25c88-1b71-7a73-86d9-36eded932146 |
| Boss: rig, biped | orphaxon-42-boss-rig-v1 | 01a25c87-c566-70e6-89a7-245985d7607d | model 01a25c88-388c-718d-8b9f-4ca00a88bdc6 |
| Leaper: `preset:quadruped:walk` | orphaxon-39-leaper-walk-v1 | 01a25c88-fd8c-770b-898a-c9ad9ca6cd17 | in the rigged file |
| Brute: `preset:biped:walk` | orphaxon-41-brute-walk-v1 | 01a25c88-fe94-785a-8aa1-0c6d21079b3d | in the rigged file |
| Brute: `preset:biped:slash` | orphaxon-41-brute-slash-v1 | 01a25c88-ffd4-76fa-b705-9d2dbe214945 | in the rigged file |
| Brute: `preset:biped:hurt` | orphaxon-41-brute-hurt-v1 | 01a25c89-00d1-7214-b951-47e7a3cabeec | in the rigged file |
| Boss: `preset:biped:walk` | orphaxon-42-boss-walk-v1 | 01a25c89-020c-7460-a91b-5243272eed98 | in the rigged file |
| Boss: `preset:biped:slash` | orphaxon-42-boss-slash-v1 | 01a25c89-0308-77c7-a937-7da2474f0192 | in the rigged file |
| Boss: `preset:biped:hurt` | orphaxon-42-boss-hurt-v1 | 01a25c89-043e-7759-a10c-74cd10473243 | in the rigged file |

## What came out otherwise than asked

- **Burrower**: came bent double with a mouth at both ends, so it was not rigged by Tripo (30 credits not spent). `tools/blender/kit_burrower.py`
  straightens it, cuts off the second head, shapes a tail, and gives it bones and three moves of its own.
- **Leaper**: some toes were tied to the wrong foot's bones and tore in its walk. `kit_enemies.py` mends that.
- **`preset:biped:hurt`** is not a flinch: the figure sits on the ground, wounded, for 13.8 s. It is called `downed` in the kit.
- **Walls**: no corner and no ceiling panel; two windows instead of one. **Stairs**: no catwalk corner, a second catwalk instead. **Doors 2**: no separate door control.
- **Hazards**: no crusher; two coils, one of them grown into the lift platform's sheet place (they come apart cleanly).
- **Security**: no ceiling turret as such (a radar turret and a sentry gun came); the camera had grown onto the broken drone and is cut off it.
- **Lab**: two sample fridges. **Medical**: an injector instead of the surgery arm, a folding chair instead of the stretcher.
- **Crew quarters**: no table with benches. **Mine**: the ore pile lies in the second support frame. **Vehicles**: seven instead of four.
- **Greenhouse**: upright plant walls instead of a planter bed. **Infestation 2**: two severed heads came in place of the wall mouth;
  they are left out of the kit (`leave=` in `kit_pieces.py`). **Flooded caves**: one blank pebble, left out.

## Full prompts

Verbatim, as sent.

### `orphaxon-sheet19-walls-windows-v1`

A game asset kit sheet of six separate sci-fi building wall pieces, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing straight forward, no floor. Every piece is precisely machine-made: perfectly flat level surfaces, straight vertical and horizontal edges, square right-angled corners, no bending, no warping, no tilt. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey armoured panels, hazard-yellow trim, grime, scratches and scuffed paint, small blue indicator lights, a used-future look. The pieces: 1) a wide rectangular wall section with one large rectangular window of dark thick glass in a heavy riveted frame; 2) a tall plain rectangular wall section of large flat armoured panels with thin seams; 3) an L-shaped outer corner wall section, two flat walls meeting at a right angle; 4) a tall rectangular wall section with a row of straight vertical pipes and a valve mounted on its front; 5) a square flat ceiling panel with a recessed square light in its middle; 6) a long low straight floor-edge kerb block with a hazard-yellow stripe.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together, curved walls, bent, warped, crooked, leaning`

### `orphaxon-sheet20-stairs-catwalks-v1`

A game asset kit sheet of six separate sci-fi industrial walkway pieces, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and level, no floor. Every piece is precisely machine-made: perfectly flat level surfaces, straight vertical and horizontal edges, square right-angled corners, no bending, no warping, no tilt. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey armoured panels, hazard-yellow trim, grime, scratches and scuffed paint, small blue indicator lights, a used-future look. The pieces: 1) a straight flight of eight metal stairs with solid side beams, seen from the side; 2) a tall straight wall ladder with two rails and evenly spaced rungs; 3) a straight sloping loading ramp with a ribbed surface and solid sides; 4) a long straight catwalk section: a flat metal walkway deck on two side beams, without railings; 5) a square catwalk platform with a flat grated deck and a thick edge beam; 6) a tall straight square support leg with a wide foot plate and a flat top plate.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together, bent, warped, crooked, leaning, spiral stairs`

### `orphaxon-sheet21-doors2-v1`

A game asset kit sheet of six separate sci-fi doors and door parts, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing straight forward, no floor. Every piece is precisely machine-made: perfectly flat level surfaces, straight vertical and horizontal edges, square right-angled corners, no bending, no warping, no tilt. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey armoured panels, hazard-yellow trim, grime, scratches and scuffed paint, a used-future look. The pieces: 1) a thick octagonal hatch shield of gunmetal armour with one bright glowing green ring around its middle; 2) a thick octagonal hatch shield of gunmetal armour with one bright glowing yellow ring around its middle; 3) a very wide heavy hangar door of horizontal armoured segments in a thick rectangular frame; 4) a rectangular roll-up metal shutter with horizontal slats in a straight frame; 5) a tall rectangular sliding glass door with a dark metal frame and one cracked pane; 6) a small wall-mounted door control box with a blue screen and a hand scanner.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together, bent, warped, crooked, leaning`

### `orphaxon-sheet22-hazards-v1`

A game asset kit sheet of six separate sci-fi hazard machines and moving parts for a platform game, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing straight forward, no floor. Every piece is precisely machine-made: perfectly flat level surfaces, straight vertical and horizontal edges, square right-angled corners, no bending, no warping, no tilt. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey armoured panels, hazard-yellow trim, grime, scratches and scuffed paint, small blue indicator lights, a used-future look. The pieces: 1) a wide flat rectangular hovering platform with a level top and two glowing blue thrusters underneath; 2) a heavy vertical crusher: a square hydraulic piston with a massive flat block of steel at its lower end, striped yellow and black; 3) a tall straight laser gate post with a vertical row of red glowing emitters; 4) an electric shock coil: a short column of copper rings with a round metal top; 5) a square wall steam vent with slats and a short pipe nozzle; 6) a big round ventilation fan with six blades in a thick square frame.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together, bent, warped, crooked, leaning, smoke, lightning, laser beams`

### `orphaxon-sheet23-pickups2-v1`

A game asset kit sheet of six separate small collectable pickup items for a sci-fi action game, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing straight forward, no floor. Every piece is precisely machine-made, with clean straight edges and exact shapes. Shared style for every piece: worn industrial sci-fi hardware, off-white and gunmetal grey armoured casing, hazard-yellow trim, scratches and scuffed paint, a used-future look. The pieces: 1) a perfectly round glowing cyan energy orb held inside two thin crossed metal rings; 2) a missile pack: three short stubby missiles with red tips side by side in a square metal rack; 3) a small capsule of glowing green health gel with metal caps at both ends; 4) a thick rectangular security key card with a glowing blue stripe and a metal edge; 5) a rugged flat data tablet with a dark cracked screen and rubber corners; 6) a hexagonal upgrade module: a thick metal hexagon with a bright glowing orange core in its middle.

Negative: `people, characters, creatures, hands, text, letters, logos, ground plane, floor, base, pedestal, scene, diorama, pieces touching, pieces merged together, bent, warped, crooked`

### `orphaxon-sheet24-security-v1`

A game asset kit sheet of six separate security machines of an abandoned sci-fi research base, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing straight forward, no floor. Every piece is precisely machine-made, symmetric left and right, with clean straight edges. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey armoured panels, hazard-yellow trim, grime, scratches and scuffed paint, one glowing red sensor eye, a used-future look. The pieces: 1) a round armoured hovering security drone with a single red eye, two small side thrusters and a short gun barrel underneath; 2) a ceiling gun turret: a round mount at its top with a twin-barrelled gun hanging below; 3) a wall gun turret: a square armoured mounting plate with a short thick cannon; 4) a squat four-legged sentry robot with a boxy armoured body and a red eye slit; 5) a security camera on a short angled wall bracket; 6) a destroyed security drone, split open with torn plating and hanging wires.

Negative: `people, humans, alien creatures, text, letters, logos, ground plane, floor, base, pedestal, scene, diorama, pieces touching, pieces merged together, warped, crooked`

### `orphaxon-sheet25-lab-v1`

A game asset kit sheet of six separate pieces of sci-fi research laboratory equipment, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing straight forward, no floor. Every piece is precisely machine-made: perfectly flat level surfaces, straight vertical and horizontal edges, square right-angled corners, no bending, no warping, no tilt. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey armoured panels, hazard-yellow trim, grime, scratches and scuffed paint, small blue indicator lights, a used-future look. The pieces: 1) a tall upright cylindrical specimen tank of glass filled with glowing cyan liquid, with a heavy round metal foot and cap; 2) the same tall specimen tank smashed open and empty, with jagged broken glass around its rim; 3) a jointed industrial robot arm on a square mount, ending in a three-fingered gripper; 4) a long rectangular laboratory work bench with a level top, drawers and a microscope; 5) a tall rectangular sample refrigerator with a glass door and racks of small vials inside; 6) an upright ring-shaped body scanner on a flat rectangular bed.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together, bent, warped, crooked, leaning`

### `orphaxon-sheet26-medical-v1`

A game asset kit sheet of six separate pieces of sci-fi medical bay equipment, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and level, no floor. Every piece is precisely machine-made: perfectly flat level surfaces, straight vertical and horizontal edges, square right-angled corners, no bending, no warping, no tilt. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey armoured panels, hazard-yellow trim, grime, dried dark stains, scratches and scuffed paint, small blue indicator lights, a used-future look. The pieces: 1) a closed horizontal healing pod with a long curved glass lid and a heavy rectangular metal body; 2) a flat examination bed with a padded top and side rails; 3) a multi-armed surgery machine hanging from a round ceiling mount, with lamps and thin tools; 4) a tall medical monitor stand with a square screen and a drip bag; 5) a wall-mounted rectangular medicine cabinet with two glass doors and bottles inside; 6) a simple folding stretcher with a stained canvas and straight metal poles.

Negative: `people, patients, bodies, characters, creatures, text, letters, logos, red cross, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together, bent, warped, crooked, leaning`

### `orphaxon-sheet27-quarters-v1`

A game asset kit sheet of six separate pieces of furniture from the crew quarters of a sci-fi research base, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing straight forward, no floor. Every piece is precisely machine-made: perfectly flat level surfaces, straight vertical and horizontal edges, square right-angled corners, no bending, no warping, no tilt. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey panels, hazard-yellow trim, grime, scratches and scuffed paint, small blue indicator lights, a used-future look. The pieces: 1) a two-level bunk bed in a rectangular metal frame with rumpled grey blankets; 2) a long rectangular mess table with a bench fixed along each side; 3) a compact kitchen unit with a sink, a small oven and wall cupboards above; 4) an upright rectangular shower cabin with a frosted glass door; 5) a desk with a lamp and a small screen, and a metal chair pushed in under it; 6) a three-seat bench sofa with square worn dark cushions.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, base, scene, diorama, room, walls, pieces touching, pieces merged together, bent, warped, crooked, leaning`

### `orphaxon-sheet28-reactor-v1`

A game asset kit sheet of six separate machines from the reactor hall of a sci-fi research base, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing straight forward, no floor. Every piece is precisely machine-made: perfectly flat level surfaces, straight vertical and horizontal edges, square right-angled corners, true round cylinders, no bending, no warping, no tilt. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey armoured panels, hazard-yellow trim, grime, scratches and scuffed paint, small blue indicator lights, a used-future look. The pieces: 1) a tall reactor core: a vertical glowing cyan energy column held between two massive round metal rings with four straight support struts; 2) a coolant pump with a round motor housing and two thick pipe connections; 3) a large horizontal turbine generator on a rectangular mounting frame; 4) a power coupling: a thick upright metal post with a glowing cyan plug socket; 5) a rectangular rack holding six upright glowing fuel rods; 6) a tall rectangular breaker box with one large red lever and rows of switches.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, scene, diorama, pieces touching, pieces merged together, bent, warped, crooked, leaning, lightning, smoke`

### `orphaxon-sheet29-cargo-v1`

A game asset kit sheet of six separate props from the cargo bay of a sci-fi research base, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing straight forward, no floor. Every piece is precisely machine-made: perfectly flat level surfaces, straight vertical and horizontal edges, square right-angled corners, no bending, no warping, no tilt. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey armoured panels, hazard-yellow trim, grime, scratches and scuffed paint, small blue indicator lights, a used-future look. The pieces: 1) a large long rectangular cargo container with ribbed sides and closed double doors; 2) a neat stack of three closed square supply crates; 3) a group of four upright round barrels strapped together; 4) a small electric fork loader with two lifting forks and an empty driver's seat; 5) a heavy crane hook block hanging from a short straight cable; 6) a straight conveyor belt section with rollers on two pairs of legs.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together, bent, warped, crooked, leaning`

### `orphaxon-sheet30-control-v1`

A game asset kit sheet of six separate pieces from the control room of a sci-fi research base, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing straight forward, no floor. Every piece is precisely machine-made: perfectly flat level surfaces, straight vertical and horizontal edges, square right-angled corners, no bending, no warping, no tilt. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey armoured panels, hazard-yellow trim, grime, scratches and scuffed paint, small blue indicator lights, a used-future look. The pieces: 1) a large octagonal hologram table with a glowing blue glass top and a thick centre column; 2) a tall rectangular server rack full of computer units with rows of tiny blue lights; 3) a very wide rectangular wall screen made of six joined monitors in a thick frame; 4) a desk with radio equipment, dials and a microphone; 5) a satellite dish on a short sturdy post; 6) a heavy command chair with a high back and control panels on its armrests.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together, bent, warped, crooked, leaning`

### `orphaxon-sheet31-greenhouse-v1`

A game asset kit sheet of six separate pieces from the greenhouse of a sci-fi research base, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing straight forward, no floor. The man-made parts are precisely machine-made: flat level surfaces, straight vertical and horizontal edges, square right-angled corners, no warping, no tilt. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey metal, hazard-yellow trim, grime, scratches and scuffed paint, small blue indicator lights, a used-future look. The pieces: 1) a long rectangular metal planter bed with rows of small leafy green plants in dark soil; 2) the same long planter bed wildly overgrown with thick tangled dark vines spilling over its edges; 3) a long rectangular grow lamp with glowing violet tubes, hanging from two short straight rods; 4) a tall round water tank on four legs with a tap and a gauge; 5) a round hanging planter basket with trailing plants; 6) a rectangular seed cabinet with many small square drawers.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together, warped, crooked, leaning`

### `orphaxon-sheet32-clutter-v1`

A game asset kit sheet of six separate small props lying about in an abandoned sci-fi research base, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing straight forward, no floor. Every piece is precisely machine-made: flat level surfaces, straight edges, square right-angled corners, true round cylinders, no bending, no warping, no tilt. Shared style for every piece: worn industrial sci-fi equipment, off-white, gunmetal grey and hazard-yellow metal, grime, scratches and scuffed paint, a used-future look. The pieces: 1) a rectangular metal toolbox with a handle, its lid open and tools inside; 2) a red fire extinguisher with a black hose; 3) a pair of tall gas bottles strapped in a small two-wheeled trolley; 4) a folding warning barrier with yellow and black diagonal stripes and two feet; 5) a work lamp: a square floodlight on a three-legged stand; 6) a square waste bin with a half-open lid and crumpled rubbish inside.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together, bent, warped, crooked`

### `orphaxon-sheet33-mine-v1`

A game asset kit sheet of six separate pieces from an underground mine on an alien world, run by a sci-fi research base, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and level, no floor. The man-made parts are precisely machine-made: flat level surfaces, straight vertical and horizontal edges, square right-angled corners, no bending, no warping, no tilt. Shared style for every piece: worn heavy industrial sci-fi mining equipment, off-white and gunmetal grey steel, hazard-yellow trim, thick rock dust, scratches and scuffed paint, a used-future look. The pieces: 1) a heavy rock drilling machine with a large cone-shaped drill head on caterpillar tracks; 2) a rectangular ore cart on four wheels, filled with rocks holding glowing blue crystals; 3) a straight section of mine railway track with two rails on metal sleepers; 4) a square tunnel support frame of two upright steel posts and a straight beam across the top; 5) a heap of broken dark rock with glowing blue crystals in it; 6) a tall straight lamp post with a caged work light.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, base, scene, diorama, tunnel walls, pieces touching, pieces merged together, bent, warped, crooked, leaning`

### `orphaxon-sheet34-vehicles-v1`

A game asset kit sheet of four separate ground vehicles of a sci-fi research base on a barren rocky alien world, arranged in two neat rows of two with wide clear gaps between them so that no vehicle touches another, every vehicle complete, level and seen from the side, no floor. Every vehicle is precisely machine-made, symmetric left and right, with clean straight edges and true round wheels, no bending, no warping, no tilt. Shared style for every vehicle: worn industrial sci-fi machinery, off-white and gunmetal grey armoured panels, hazard-yellow trim, red dust, scratches and scuffed paint, small blue indicator lights, a used-future look. The vehicles: 1) a six-wheeled armoured exploration rover with a closed cabin, dark windows and a roof rack; 2) a heavy drilling truck on caterpillar tracks with a tall folded drill mast on its back; 3) the wreck of a six-wheeled rover, burnt and torn open, with two wheels missing; 4) a flat four-wheeled cargo trailer with low side rails.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together, warped, crooked, flying vehicles`

### `orphaxon-sheet35-infestation3-v1`

A game asset kit sheet of six separate pieces of alien infestation that has taken over a research base, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete and shown from the front, no floor. Shared style for every piece: a horrific alien biological infestation: glossy wet flesh in dark purple-black and bruised crimson, pale bone-like ridges, thick veins, slime strands, sickly yellow-green bioluminescent glow. The pieces: 1) a tall thick barrier of knotted flesh and sinew, as wide as a doorway, with a tightly puckered opening in its middle; 2) a large round mouth growing on a wall, ringed with inward-pointing teeth; 3) a single thick tapering tentacle rising upright from a fleshy root, its tip curling over; 4) a straight square off-white and gunmetal metal support pillar wrapped in thick creeping flesh and veins; 5) an off-white and gunmetal computer console half swallowed by fleshy growths, its blue screen still lit; 6) a low wide patch of creeping flesh with small glowing pustules, flat like a carpet.

Negative: `people, characters, animals, text, letters, logos, ground plane, floor, scene, diorama, pieces touching, pieces merged together`

### `orphaxon-sheet36-ruins-v1`

A game asset kit sheet of six separate pieces of the ruins of a long-dead alien civilisation found deep in caves, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing straight forward, no floor. The stonework is precisely cut: flat faces, straight vertical and horizontal edges, no leaning, no warping, only its edges chipped by age. Shared style for every piece: ancient smooth dark blue-grey stone with inlaid bands of tarnished bronze, angular geometric carvings, thin glowing turquoise lines, dust and a little moss. The pieces: 1) a monumental square gateway with a wide stepped lintel; 2) a tall seated statue of a slender alien being with a long narrow mask-like head and four arms, its hands held open as if offering something; 3) a low square altar with a shallow bowl of turquoise light in its top; 4) a tall square pillar covered in geometric carvings; 5) a broken section of carved stone wall with a jagged upper edge; 6) an upright standing stone slab covered in rows of carved geometric patterns.

Negative: `living creatures, people, humans, birds, bird head, wings, egyptian, text, letters, logos, ground plane, floor, scene, diorama, pieces touching, pieces merged together, crooked, leaning`

### `orphaxon-sheet37-lava-v1`

A game asset kit sheet of six separate pieces of volcanic cave rock from an alien world, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete and shown from the front, no floor. Shared style for every piece: rough black and dark grey volcanic rock, sharp broken edges, deep cracks glowing bright orange with molten lava inside, realistic. The pieces: 1) a large boulder split by wide glowing lava cracks; 2) a short rocky volcanic vent cone with a glowing opening at its top; 3) a wide rock ledge with a flat top and lava dripping from its underside; 4) a cluster of tall upright six-sided basalt columns of different heights; 5) a group of sharp shiny black obsidian shards pointing upward; 6) a wide low slab of cooled cracked lava crust with glowing seams.

Negative: `people, characters, creatures, buildings, machines, text, letters, logos, ground plane, floor, base, scene, diorama, smoke, fire, pieces touching, pieces merged together`

### `orphaxon-sheet38-flooded-v1`

A game asset kit sheet of six separate natural pieces from flooded caves on an alien world, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete and shown from the front, no floor. Shared style for every piece: wet dark slate-coloured rock and strange alien water life in deep teal, violet and pale pink, slick wet surfaces, soft bioluminescent spots, realistic. The pieces: 1) a branching growth of alien coral on a small rock; 2) a cluster of tall ribbon-like water plants rising straight up from a small rock; 3) a rounded boulder covered in dripping dark green slime and small glowing polyps; 4) a hanging curtain of long wet moss from a narrow strip of rock; 5) a huge empty spiral shell, cracked open; 6) a wide low rock with a smooth water-worn edge and a few small shells and polyps on it.

Negative: `people, characters, fish, animals, water surface, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together`

### `orphaxon-39-leaper-v1`

A single horrific four-legged alien predator for a sci-fi horror game, a game character standing still and level on all four legs in a neutral pose, perfectly symmetric left and right. A lean muscular body the size of a lion, the back held horizontal. Exactly four legs, straight beneath the body, clearly separated from each other and from the body: two slim front legs and two very powerful hind legs like those of a frog or a hare, made for leaping, every foot flat on the ground with three hooked claws. A broad flat toad-like head held forward on a short neck, with a very wide closed mouth of needle teeth and two pairs of small glowing yellow-green eyes. No tail. Style: a horrific alien biological infestation: glossy wet skin in dark purple-black and bruised crimson, pale bone-like ridges along the back, thick veins, sickly yellow-green bioluminescent glow. Complete creature, whole body visible.

Negative: `people, humans, text, letters, logos, ground plane, floor, base, pedestal, scene, diorama, multiple creatures, extra legs, six legs, arms, wings, tail, long elongated head, domed skull, xenomorph, biomechanical, exposed ribcage, standing upright, jumping, crossed legs`

### `orphaxon-40-burrower-v1`

A single horrific giant alien burrowing worm for a sci-fi horror game, a game character lying stretched out in one long perfectly straight horizontal line in a neutral pose, perfectly symmetric left and right. A thick round legless segmented body, about six times as long as it is thick, tapering to a blunt point at the tail. Each segment is covered by an overlapping ring of heavy armoured plates with short backward-pointing spines. The front end is a round open mouth with four thick petal-like jaws spread apart, lined with rows of hooked teeth and glowing yellow-green inside. No eyes, no legs, no arms. Style: a horrific alien biological infestation: glossy wet flesh in dark purple-black and bruised crimson between pale bone-coloured plates, thick veins, slime. Complete creature, whole body visible.

Negative: `people, humans, text, letters, logos, ground plane, floor, base, pedestal, scene, diorama, multiple creatures, legs, arms, wings, coiled, curled, bent body, standing upright, snake head, dragon`

### `orphaxon-41-brute-v1`

A single huge infected human brute for a sci-fi horror game, a game character standing upright in a T-pose with both arms held straight out to the sides, legs slightly apart, full body. A massively swollen, very broad-shouldered figure with a small head sunk between its shoulders, wearing the burst remains of a heavy off-white and gunmetal grey industrial loader suit with hazard-yellow trim, its armour plates split open by bulging mutated muscle. Both arms are thick and the same length, ending in large heavy hands with thick clawed fingers; the right forearm is encrusted with a thick shield-like growth of pale bone. The helmet visor is shattered and glowing yellow-green eyes show inside. Infestation style: glossy wet flesh in dark purple-black and bruised crimson, pale bone-like ridges, thick veins, yellow-green glowing pustules on the back and shoulders. Complete character, whole body visible.

Negative: `text, letters, logos, ground plane, floor, base, pedestal, scene, diorama, multiple characters, weapon in hand, gun, extra arms, extra legs, tail, wings, crouching, arms down`

### `orphaxon-42-boss-v1`

A single colossal alien boss monster for a sci-fi horror game, a game character standing upright on two thick legs in a T-pose with both arms held straight out to the sides, legs slightly apart, full body, perfectly symmetric left and right. A towering hulking body with a heavy armoured shell over its shoulders and back like that of a giant crab, a deep chest with one large round glowing yellow-green core set in its middle, two long thick arms ending in massive blunt three-clawed hands, two thick pillar-like legs with broad feet. A small low armoured head between the shoulders with a vertical split jaw and a row of four glowing yellow-green eyes. Style: a horrific alien biological infestation: glossy wet flesh in dark purple-black and bruised crimson under thick pale bone-coloured armour plates, thick veins, slime strands, sickly yellow-green bioluminescent glow. Complete creature, whole body visible.

Negative: `people, humans, text, letters, logos, ground plane, floor, base, pedestal, scene, diorama, multiple creatures, extra arms, extra legs, tail, wings, long elongated head, domed skull, xenomorph, biomechanical, weapon, crouching, arms down`
