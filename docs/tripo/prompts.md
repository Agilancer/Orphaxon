# Kit sheets: what was sent to Tripo

This is round 1. The second round (20 more sheets and four more creatures) is in `prompts-round-2.md`.

Every sheet: Tripo HD v3.5 (`v3.5-20261108`), texture `extreme` (8K), PBR on, delight on. About 65 credits each
(reference estimate, not a live charge). Enemies are single objects, followed by rigging and animations.

Shared negative prompt (props):
`people, characters, creatures, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together`

Props style line:
`a worn industrial sci-fi research base, off-white and gunmetal grey armoured panels, hazard-yellow trim, grime, scratches and scuffed paint, small blue indicator lights, a used-future look`

Infestation style line (sheets 08, 09 and the enemies):
`a horrific alien biological infestation: glossy wet flesh in dark purple-black and bruised crimson, pale bone-like ridges, thick veins, slime strands, sickly yellow-green bioluminescent glow`

| # | Sheet | Idempotency key | Task | Model |
|---|---|---|---|---|
| 01 | Doors | orphaxon-sheet01-doors-v1 | 01a2590a-2cc4-7de2-b2fe-f3dd2446b336 | 01a2590c-696f-76e0-ba75-178328d9c8e9 |
| 02 | Stations | orphaxon-sheet02-stations-v1 | 01a25b61-55de-750e-8334-0c539851a9cb | 01a25b64-23ed-734d-aeb7-6e1d72a96c5c |
| 03 | Pickups and blocks | orphaxon-sheet03-pickups-v1 | 01a25b64-a4b6-7ba1-a54a-69bd897c391b | 01a25b67-a14b-7d39-8f77-c6477021e6c3 |
| 04 | Base structure | orphaxon-sheet04-structure-v1 | 01a25b6c-7c92-7f27-9892-8101597fed8d | 01a25b6f-6b6f-79ce-aecb-988e87b4d91c |
| 05 | Pipes, cables and lights | orphaxon-sheet05-pipes-lights-v1 | 01a25b6f-c4a5-793a-868c-94c13fe923d3 | 01a25b72-a67b-7d84-8c17-b2ec099bcd50 |
| 06 | Wreckage | orphaxon-sheet06-wreckage-v1 | 01a25b72-e5ca-780e-8318-d1bfd91cfc95 | 01a25b75-ef00-7c13-91aa-9040d26d0a63 |
| 07 | Dead crew | orphaxon-sheet07-dead-crew-v1 | 01a25b77-0051-7894-9d46-b60c68096d8d | 01a25b79-f62a-7554-ae15-9dec67e7d174 |
| 08 | Infestation, walls and ceilings | orphaxon-sheet08-infestation-walls-v1 | 01a25b7a-6e32-784c-b321-27e4c083ff63 | 01a25b7d-6ae4-77cf-a0c5-99161a6cd5d1 |
| 09 | Infestation, floors and nests | orphaxon-sheet09-infestation-floor-v1 | 01a25b7d-def3-719e-a83c-8dbcd150a2ad | 01a25b81-341d-7f16-80ba-fa9cafd66526 |
| 10 | Cave rock | orphaxon-sheet10-cave-rock-v1 | 01a25b82-4b5f-74ef-b1ed-7d4e3b8795bd | 01a25b85-46de-7dff-95d1-e042435a520f |
| 11 | Cave life | orphaxon-sheet11-cave-life-v1 | 01a25b85-dc85-7555-818e-d7cf5f7fe65f | 01a25b88-abe2-7154-ae28-242bbd12358e |
| 12 | Surface rock | orphaxon-sheet12-surface-rock-v1 | 01a25b89-7713-72c9-b569-25f5fe39242c | 01a25b8c-1555-717d-95df-ca0d8e883174 |
| 13 | Base exterior | orphaxon-sheet13-base-exterior-v1 | 01a25b8d-1161-740b-a907-b759543e6898 | 01a25b8f-d951-7741-9dd6-3add80b81644 |
| 14 | Gunship | orphaxon-14-gunship-v1 | 01a25b90-80ad-7859-856a-a2ae09165e65 | 01a25b93-17d7-7946-86fb-cdfd12789b67 |
| 15 | Crawler (face_limit 40000) | orphaxon-15-crawler-v1 | 01a25b93-f66a-74f5-8eff-a5bfad6394db | 01a25b96-004c-743a-8c55-024535a96582 |
| 16 | Ceiling dropper (face_limit 40000) | orphaxon-16-dropper-v1 | 01a25b97-6ab3-737e-84a7-c230a272cf17 | 01a25b9a-5c9f-74dc-a36c-d8cecc87370b |
| 17 | Flyer (face_limit 40000) | orphaxon-17-flyer-v1 | 01a25b9a-8f0e-71eb-99a0-cad6418904bf | 01a25b9d-c0ca-7de4-888c-4f2a03e6ee8f |
| 18 | Husk (face_limit 40000) | orphaxon-18-husk-v1 | 01a25b9e-c6cf-7a40-a7f8-f716ccfdecea | 01a25ba1-462d-7304-b8dd-e694b98f99ee |

## Rigs and animations

| Creature | Step | Idempotency key | Task | Result model |
|---|---|---|---|---|
| Crawler | rig, hexapod | orphaxon-15-crawler-rig-v1 | 01a25ba2-354e-7c2b-9d30-89e9f980b8ad | 01a25ba2-aac1-7f3e-b9a6-a70407729a4d |
| Crawler | walk (preset:hexapod:walk) | orphaxon-15-crawler-walk-v1 | 01a25ba3-e6f9-7538-b03c-2bcd3ebbcb6c | clip `anims/15 Crawler - walk.glb` |
| Dropper | rig, octopod | orphaxon-16-dropper-rig-v1 | 01a25ba4-cc02-70a6-8918-268f821cfbb4 | 01a25ba5-4017-75f5-a90d-56030840f5b1 |
| Flyer | rig, avian | orphaxon-17-flyer-rig-v1 | 01a25ba5-c65e-707a-b598-a7b54e206d73 | 01a25ba6-41b5-74fd-ad3e-7c4c4613c7bf |
| Husk | rig, biped | orphaxon-18-husk-rig-v1 | 01a25ba6-6c53-7211-8964-54ea156ba63f | 01a25ba6-d7ab-7848-8add-a5f7b538a567 |
| Husk | walk (preset:biped:walk) | orphaxon-18-husk-walk-v1 | 01a25ba7-16b4-740c-bc64-d39737c0750c | clip `anims/18 Husk - walk.glb` |
| Husk | idle (preset:biped:idle) | orphaxon-18-husk-idle-v1 | 01a25ba7-9387-7d16-942a-7d4c4f6b3ce6 | clip `anims/18 Husk - idle.glb` |
| Husk | hurt (preset:biped:hurt) | orphaxon-18-husk-hurt-v1 | 01a25ba8-0f46-7a7b-85c9-be89461abc1f | clip `anims/18 Husk - hurt.glb` |

## Downloads (exports)

Tripo stopped returning `model_url` for every model on 2026-12-09 from about 15:20 UTC (the doors still had one at 04:28 UTC),
so sheets 02 to 18 were fetched with `tripo_export_model` to GLB. That uses the export quota, not credits: 17 exports in all.
Exported sheets face +Y in Blender, so `process_sheet.py` turns them 180 degrees (FLIP=1). Exported rigged enemies face +X.

| File | Export task | Export id | Source model |
|---|---|---|---|
| 02_stations.glb | 01a25ba9-a407-7275-8a91-a9a0b041d59e | 01a25baa-3766-74fa-91e1-f82a5831ceb2 | 01a25b64-23ed-734d-aeb7-6e1d72a96c5c |
| 03_pickups.glb | 01a25baa-d7e7-76b4-bccb-2c11a193ee57 | 01a25bab-43f8-7160-bd19-07fc573b3794 | 01a25b67-a14b-7d39-8f77-c6477021e6c3 |
| 04_structure.glb | 01a25bab-bcf5-72d7-a702-3010d3120a6a | 01a25bac-534d-7068-a63f-3db6c02143fa | 01a25b6f-6b6f-79ce-aecb-988e87b4d91c |
| 05_pipes_lights.glb | 01a25bac-7a2f-7540-aa66-79c17060f88e | 01a25bac-cfe7-7c84-beaf-e49b2c23686e | 01a25b72-a67b-7d84-8c17-b2ec099bcd50 |
| 06_wreckage.glb | 01a25bac-df52-71f9-b4b1-48eef5749973 | 01a25bad-6a6f-77aa-90b1-ba2e88202e03 | 01a25b75-ef00-7c13-91aa-9040d26d0a63 |
| 07_dead_crew.glb | 01a25bad-9a0f-7dab-be30-95f26dba753c | 01a25bae-184a-7844-97fc-27d29d49905a | 01a25b79-f62a-7554-ae15-9dec67e7d174 |
| 08_infestation_walls.glb | 01a25bae-4e8f-7159-80cf-6e7cf2d5742f | 01a25bae-ca6a-7b1d-869f-b28d29e843ea | 01a25b7d-6ae4-77cf-a0c5-99161a6cd5d1 |
| 09_infestation_floors.glb | 01a25baf-08c8-7585-94b0-4d8c059279fb | 01a25baf-784d-7f27-9b72-b4b80b330e39 | 01a25b81-341d-7f16-80ba-fa9cafd66526 |
| 10_cave_rock.glb | 01a25baf-c652-72e8-9930-5beeb341605e | 01a25bb0-4ca8-778b-b268-3c3a561f5a99 | 01a25b85-46de-7dff-95d1-e042435a520f |
| 11_cave_life.glb | 01a25bb0-91c7-746b-ae11-99f2c10f8b63 | 01a25bb0-f078-77a5-8cfa-c9d41fbacefb | 01a25b88-abe2-7154-ae28-242bbd12358e |
| 12_surface_rock.glb | 01a25bb1-460f-7c48-b9f3-926cb39e8e2f | 01a25bb1-f0b2-72a8-ab39-7b2b2a0a74b7 | 01a25b8c-1555-717d-95df-ca0d8e883174 |
| 13_base_exterior.glb | 01a25bb2-00c1-72db-bb5d-b428dc56e79e | 01a25bb2-7dc4-7ef2-a136-c5377a94524b | 01a25b8f-d951-7741-9dd6-3add80b81644 |
| 14_gunship.glb | 01a25bb2-b4fc-77f1-b933-3d79927a6e56 | 01a25bb3-289c-7dd9-8268-17ba25722e7a | 01a25b93-17d7-7946-86fb-cdfd12789b67 |
| 15_crawler.glb | 01a25ba8-c29e-7cbd-8909-a4996a99f0b4 | 01a25ba9-1974-75d8-890f-07c640e5a549 | 01a25ba2-aac1-7f3e-b9a6-a70407729a4d |
| 16_dropper_rigged.glb | 01a25bb3-9fc8-7532-af76-8f33a0e68095 | 01a25bb4-073c-7862-9f73-1030b83203be | 01a25ba5-4017-75f5-a90d-56030840f5b1 |
| 17_flyer_rigged.glb | 01a25bb4-4e79-71b8-959d-c86dc3c20f94 | 01a25bb4-825f-7eed-9fd7-c27b84f513fc | 01a25ba6-41b5-74fd-ad3e-7c4c4613c7bf |
| 18_husk_rigged_walk_idle_hurt.glb | 01a25bb5-c919-7ba2-876e-cf99b3d69660 | 01a25bb6-5a47-7d52-bc6a-2cef1f9675bf | 01a25ba6-d7ab-7848-8add-a5f7b538a567 |

## Full prompts

Verbatim, as sent. Every sheet used family `hd`, model_version `v3.5-20261108`, texture on, texture_quality `extreme`, PBR on, delight on;
the enemies (15 to 18) also had face_limit 40000.

### `orphaxon-sheet01-doors-v1`

A game asset kit sheet of seven separate sci-fi door pieces, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing forward, no floor. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey armoured panels, hazard-yellow trim, grime, scratches and scuffed paint, small blue indicator lights, a used-future look. The pieces: 1) a thick armoured bulkhead door frame with rounded corners, about twice a person's height, with an empty open doorway in its middle; 2) a hatch door shield made to fit that frame: a domed armoured cover with a glowing blue energy ring around its edge; 3) the same hatch shield with a glowing red ring and heavier armour plates; 4) the same hatch shield with a glowing green ring and a heavy lock clamp across it; 5) a massive heavy blast door, wide and tall, made of interlocking steel slabs with yellow and black hazard stripes along its edges; 6) an airlock door with a small round viewport window and a pressure wheel; 7) a small square ventilation grate cover with a bolt at each corner.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, base, pedestal, scene, diorama, pieces touching, pieces merged together`

### `orphaxon-sheet02-stations-v1`

A game asset kit sheet of five separate sci-fi station machines, arranged side by side in one neat row with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing forward, no floor. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey armoured panels, hazard-yellow trim, grime, scratches and scuffed paint, small blue indicator lights, a used-future look. The pieces: 1) a save station: a round armoured floor pad with a glowing blue ring in its top surface, with two tall curved pylons rising from either side of the pad and arching over it, about twice a person's height; 2) a map terminal: a standing console on a thick pedestal with a wide angled screen and a round holographic projector dish on top; 3) a recharge station: a tall upright booth open at the front, with glowing energy emitter coils on its inner side walls and a cable bundle running out of its back; 4) an elevator lift: a thick round lift platform disc mounted on top of a short heavy mechanical column with glowing guide lights around its rim; 5) an upgrade pedestal: a waist-high armoured pedestal with three clamp arms on top that would hold a small object, with a glowing blue ring at its base.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together`

### `orphaxon-sheet03-pickups-v1`

A game asset kit sheet of six separate sci-fi pickup items and blocks, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing forward, no floor. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey armoured panels, hazard-yellow trim, grime, scratches and scuffed paint, small blue indicator lights, a used-future look. The pieces: 1) an upgrade capsule: an upright armoured canister with a thick glass window band around its middle showing a glowing blue energy core inside, with heavy end caps; 2) an energy tank: a compact rounded armoured cell with a glowing blue liquid window on its front and connector prongs on top; 3) an ammo expansion: a squat armoured box-shaped magazine pack with a row of three glowing orange rounds visible through slots; 4) a small energy pickup: a glowing blue sphere held inside a ring-shaped metal cage; 5) a breakable block: a solid one-metre cube of cracked armoured concrete with chipped corners and exposed rebar; 6) a reinforced breakable block: a heavy armoured metal cube with bolted plates and a glowing round weak spot in the centre of its front face.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together`

### `orphaxon-sheet04-structure-v1`

A game asset kit sheet of six separate sci-fi building structure pieces, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing forward, no floor. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey armoured panels, hazard-yellow trim, grime, scratches and scuffed paint, small blue indicator lights, a used-future look. The pieces: 1) a tall square support pillar with a wide armoured foot and a matching capital, with recessed light strips running up its sides; 2) a long horizontal ceiling truss girder made of steel beams with diagonal cross bracing; 3) a wall bulkhead rib: a thick armoured arch-shaped structural frame segment, like the ribs that line a corridor; 4) a square heavy metal floor grate panel with a diamond grid pattern and bolted edges; 5) a straight catwalk railing section with two posts, a top rail and a mid rail, with hazard-yellow paint on the posts; 6) a tall flat wall panel section with recessed vents, pipes running behind slats and a small control box.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together`

### `orphaxon-sheet05-pipes-lights-v1`

A game asset kit sheet of six separate sci-fi pipes, cables and light fixtures, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete and facing forward, no floor. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey armoured panels, hazard-yellow trim, grime, scratches and scuffed paint, small blue indicator lights, a used-future look. The pieces: 1) a long straight horizontal run of three parallel thick pipes held together by bolted clamps; 2) an L-shaped thick pipe elbow with a big round valve wheel and a pressure gauge; 3) a bundle of thick black power cables hanging down in sagging loops from a metal mounting bracket; 4) a wall-mounted caged work lamp with a glowing warm white bulb behind a protective grille; 5) a long rectangular ceiling strip light fixture with a glowing white panel on its underside; 6) a rotating emergency beacon light: a red glass dome on a heavy armoured base.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together`

### `orphaxon-sheet06-wreckage-v1`

A game asset kit sheet of six separate pieces of sci-fi wreckage and debris, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete and shown from the front, no floor. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey armoured panels, hazard-yellow trim, grime, scratches and scuffed paint, small blue indicator lights, a used-future look, now wrecked, scorched and abandoned. The pieces: 1) a large fallen ceiling slab, cracked through and broken at one end, with bent rebar and torn cables sticking out; 2) a torn-off wall panel, bent and buckled outward, with a ragged burnt hole punched through it; 3) a heap of rubble: broken concrete chunks, twisted metal plates and loose bolts; 4) a dented cargo crate lying on its side with its lid hanging open; 5) a collapsed steel girder bent sharply in the middle; 6) a broken ceiling light fixture dangling from torn wires, its housing cracked and scorched.

Negative: `people, characters, creatures, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together`

### `orphaxon-sheet07-dead-crew-v1`

A game asset kit sheet of six separate props for a horror sci-fi game: lifeless fallen crew members of an abandoned research base, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, no floor. The crew wear bulky off-white and gunmetal grey sci-fi work suits with hazard-yellow trim and small blue indicator lights, torn, scorched and stained with dark dried blood, faces hidden behind cracked dark helmet visors. The pieces: 1) a dead crewman slumped in a sitting pose, back straight as if leaning against a wall, legs out in front, head fallen to one side; 2) a dead crewman lying face down, one arm stretched forward as if reaching; 3) a dead crewman lying on his back, arms spread, his suit torn open across the chest; 4) a dead crewman curled on his side; 5) a cracked sci-fi helmet with a shattered visor, lying on its own; 6) a dropped bulky sci-fi assault rifle with a scuffed stock and a blue power cell.

Negative: `standing figures, living people, monsters, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together`

### `orphaxon-sheet08-infestation-walls-v1`

A game asset kit sheet of six separate pieces of alien infestation growth that spreads over walls and ceilings, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete and shown from the front, no floor. Shared style for every piece: a horrific alien biological infestation: glossy wet flesh in dark purple-black and bruised crimson, pale bone-like ridges, thick veins, slime strands, sickly yellow-green bioluminescent glow. The pieces: 1) a wide flat crust of hardened glossy organic resin, like a patch spreading across a wall, with veins and small glowing nodules; 2) a hanging cluster of dripping fleshy growths with long slime strands, as if hanging from a ceiling; 3) a bundle of long writhing tendrils spreading out from a single knotted root; 4) a stretched veined membrane in a rough oval frame of ribbed flesh, like a skin grown over a doorway, faintly glowing from behind; 5) a branching network of thick pulsing veins, flat, like roots creeping over a wall; 6) a large bulbous glowing pod hanging from a fleshy stalk.

Negative: `people, characters, creatures, animals, faces, eyes, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together`

### `orphaxon-sheet09-infestation-floor-v1`

A game asset kit sheet of six separate pieces of alien infestation that grows on floors, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing forward, no floor. Shared style for every piece: a horrific alien biological infestation: glossy wet flesh in dark purple-black and bruised crimson, pale bone-like ridges, thick veins, slime strands, sickly yellow-green bioluminescent glow. The pieces: 1) a cluster of large translucent egg sacs on a fleshy root mass, dark shapes curled inside, faintly glowing; 2) a big nest mound of hardened resin and flesh with a dark hollow opening at its front; 3) a human body cocooned upright in glossy dark resin, only the outline of a helmet and one hand showing through; 4) a pile of picked-clean bones and broken ribs half sunk in slime; 5) a cluster of spore pods on tall thin stalks, their bulbous tips glowing yellow-green; 6) a single huge egg split open and empty, its torn shell curling outward and dripping slime.

Negative: `living creatures, monsters, animals, faces, text, letters, logos, ground plane, floor, base, scene, diorama, pieces touching, pieces merged together`

### `orphaxon-sheet10-cave-rock-v1`

A game asset kit sheet of six separate cave rock formations, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing forward, no floor. Shared style for every piece: dark charcoal-grey alien cave rock with a faint violet-brown tint, rough fractured surfaces with sharp edges and layered cracks, dust in the crevices, a few thin faintly glowing blue mineral veins. The pieces: 1) a cluster of long sharp stalactites hanging point-down from a chunk of ceiling rock; 2) a cluster of stalagmites of different heights rising from a rock base; 3) a large rounded boulder, cracked across; 4) a wide flat-topped rock ledge, much wider than tall, with a level top surface to stand on and a rough jagged underside; 5) a tall natural rock column, narrow in the middle and wider at both ends, like a stalactite and stalagmite grown together; 6) a scattered pile of small broken rocks and gravel.

Negative: `people, characters, creatures, plants, buildings, text, letters, logos, ground plane, floor, scene, diorama, pieces touching, pieces merged together`

### `orphaxon-sheet11-cave-life-v1`

A game asset kit sheet of six separate pieces of alien cave life, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing forward, no floor. Shared style for every piece: strange bioluminescent life in a dark alien cave, growing from small chunks of dark charcoal-grey rock, glowing in cold cyan-blue and pale teal with a few touches of soft violet. The pieces: 1) a cluster of sharp glowing blue crystals of different sizes growing out of a rock chunk; 2) a single tall crystal spire, faceted and glowing from inside, with smaller crystals around its foot; 3) a clump of tall thin alien mushrooms with glowing translucent caps; 4) a bracket fungus: layered shelf-like glowing fungus growing out of the side of a rock chunk; 5) an alien plant with long drooping fronds ending in small glowing bulbs; 6) a curtain of long tangled hanging roots dangling from a chunk of ceiling rock, with tiny glowing tips.

Negative: `people, characters, creatures, animals, buildings, text, letters, logos, ground plane, floor, scene, diorama, pieces touching, pieces merged together`

### `orphaxon-sheet12-surface-rock-v1`

A game asset kit sheet of six separate alien surface rock formations for the landscape of a barren rocky alien world, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing forward, no floor. Shared style for every piece: dusty rust-red and slate-grey alien rock in wind-eroded horizontal layers of strata, sharp fractured edges, fine dust settled on every upward surface, harsh and barren, no plants. The pieces: 1) a tall wide cliff face section with layered strata and a flat top, like a slice of a canyon wall; 2) a thin tall jagged rock spire, leaning slightly; 3) a natural rock arch with a wide opening; 4) a flat-topped mesa, wider than tall, with steep layered sides; 5) a jagged rock outcrop with broken angular slabs; 6) a cluster of tall sharp rock shards leaning outward from a common base.

Negative: `people, characters, creatures, plants, trees, grass, buildings, text, letters, logos, ground plane, floor, scene, diorama, pieces touching, pieces merged together`

### `orphaxon-sheet13-base-exterior-v1`

A game asset kit sheet of six separate exterior structures of a sci-fi research outpost on a barren rocky alien world, arranged side by side in two neat rows with wide clear gaps between them so that no piece touches another, every piece complete, upright and facing forward, no floor. Shared style for every piece: a worn industrial sci-fi research base, off-white and gunmetal grey armoured panels, hazard-yellow trim, grime, scratches and scuffed paint, small blue indicator lights, a used-future look, weathered by red dust storms. The pieces: 1) a fortified base entrance: a heavy armoured gateway with a large closed door, built into a block of dusty rust-red rock; 2) a tall communications antenna mast with a lattice tower, a radar dish and blinking red lights at its top; 3) a round landing pad platform on short thick support struts, with yellow hazard markings around its rim and landing lights; 4) a habitat dome module: a low armoured dome with ribbed panels and a small round window; 5) a tall floodlight tower with a bank of square lamps on a lattice mast; 6) a short enclosed corridor tube that connects two modules, on support legs, with a row of small windows.

Negative: `people, characters, creatures, vehicles, text, letters, logos, ground plane, floor, scene, diorama, pieces touching, pieces merged together`

### `orphaxon-14-gunship-v1`

A single compact armoured one-pilot gunship for a sci-fi exploration game, landed and resting on three thick hydraulic landing legs, seen from the side. A wedge-shaped heavy hull with a large dark tinted glass cockpit canopy at the front, a boarding hatch on the top of the hull behind the canopy, two short angled stub wings each carrying a heavy cylindrical engine pod with glowing blue exhaust vents at the back, a small chin-mounted cannon turret under the nose, sensor antennas on the tail. Worn industrial sci-fi style: off-white and gunmetal grey armour plates with hazard-yellow trim and markings, small blue indicator lights, panel lines, scorch marks around the engines, scratches, dust and scuffed paint, a used-future look. Complete model, whole ship visible.

Negative: `people, characters, pilot, creatures, text, letters, logos, ground plane, floor, landing pad, base, scene, diorama, multiple ships`

### `orphaxon-15-crawler-v1`

A single horrific alien crawler monster for a sci-fi horror game, a game character standing in a neutral pose. A low flat armoured body about the size of a large dog, with six long jointed insect-like legs spread wide and evenly, three on each side, each ending in a hooked claw, perfectly symmetric left and right. A wedge-shaped head with a cluster of small glowing eyes and a pair of large serrated mandibles, a segmented tail section ending in a short spike. Style: a horrific alien biological infestation: glossy wet chitin in dark purple-black and bruised crimson, pale bone-like ridges along its back, thick veins between the plates, slime strands, sickly yellow-green bioluminescent glow in its eyes and in spots along its sides. Complete creature, whole body visible.

Negative: `people, humans, text, letters, logos, ground plane, floor, base, pedestal, scene, diorama, multiple creatures, extra legs, asymmetric legs`

### `orphaxon-16-dropper-v1`

A single horrific alien ceiling-dropper monster for a sci-fi horror game, a game character standing in a neutral pose. A swollen round bulbous body like a fleshy sac, with a wide gaping circular maw full of hooked teeth on its front, and eight long thin jointed spider-like legs spread out evenly in a ring around the body, four on each side, each ending in a sharp hook, perfectly symmetric left and right. Style: a horrific alien biological infestation: glossy wet flesh in dark purple-black and bruised crimson, pale bone-like ridges on the legs, thick veins across the body, slime strands dripping from the maw, sickly yellow-green bioluminescent glow inside the maw and in pustules on its back. Complete creature, whole body visible.

Negative: `people, humans, text, letters, logos, ground plane, floor, base, pedestal, scene, diorama, multiple creatures, wings, asymmetric legs`

### `orphaxon-17-flyer-v1`

A single horrific alien flying monster for a sci-fi horror game, a game character in a neutral pose with its two large wings spread fully open to the sides, perfectly symmetric left and right. A thin wiry body with a long whip-like tail, two large leathery membrane wings stretched between long bony finger-like struts, two short legs tucked under the body ending in hooked talons, an eyeless elongated head with a jaw split open into three parts full of needle teeth. Style: a horrific alien biological infestation: glossy wet flesh in dark purple-black and bruised crimson, thin translucent wing membranes with visible veins, pale bone-like ridges along the wing struts and spine, slime strands, sickly yellow-green bioluminescent glow inside the mouth and along the wing veins. Complete creature, whole body visible.

Negative: `people, humans, feathers, bird, text, letters, logos, ground plane, floor, base, pedestal, scene, diorama, multiple creatures, folded wings, asymmetric wings`

### `orphaxon-18-husk-v1`

A single horrific infected human crewman turned into a zombie-like husk monster for a sci-fi horror game, a game character standing upright in a T-pose with both arms held straight out to the sides, legs slightly apart, full body. He still wears a torn bulky off-white and gunmetal grey sci-fi work suit with hazard-yellow trim and small blue indicator lights, stained with dark dried blood. His helmet visor is cracked open and alien growths burst out of it where the face should be. Alien tendrils and fleshy growths spread over the suit from the chest and shoulders, his left forearm has mutated into a long curved bony blade-claw. Infestation style: glossy wet flesh in dark purple-black and bruised crimson, pale bone-like ridges, thick veins, slime strands, sickly yellow-green bioluminescent glow in pustules on the growths. Complete character, whole body visible.

Negative: `text, letters, logos, ground plane, floor, base, pedestal, scene, diorama, multiple characters, weapon in hand, gun`

## What came back

Pieces are numbered as in each `NN Name - front.png` (top row first, left to right); sizes are in `NN Name.json`.
Sheets are still at Tripo's unit scale (about 1 m across the whole sheet), not yet at game scale.

| # | Sheet | Pieces | Notes |
|---|---|---|---|
| 01 | Doors | 6 of 7 | 1 red hatch, 2 blue hatch, 3 frame, 4 vent cover, 5 airlock, 6 blast door. The green hatch never appeared. |
| 02 | Stations | 6 for 5 | 1 save station, 2 map terminal, 3 recharge booth, 4 second booth (bonus), 5 lift, 6 upgrade pedestal. |
| 03 | Pickups and blocks | 5 of 6 | 1 upgrade capsule, 2 energy tank, 3 ammo pack, 4 breakable block, 5 reinforced block with the energy orb fused on top. |
| 04 | Structure | 6 | 1 pillar, 2 floor grate, 3 bulkhead rib, 4 railing (small), 5 truss girder, 6 wall panel. |
| 05 | Pipes and lights | 6 | 1 triple pipe run, 2 elbow with valve and gauge, 3 cable bundle and caged lamp as one piece, 4 strip light, 5 bonus pipe elbow, 6 red beacon. |
| 06 | Wreckage | 6 | 1 fallen slab, 2 torn wall panel, 3 rubble heap, 4 open crate, 5 bent girder, 6 broken light. |
| 07 | Dead crew | 7 for 6 | 1 sitting, 2 face down, 3 on back (modelled standing; lay it down), 4 slumped, 5 and 7 helmets, 6 rifle. |
| 08 | Infestation walls | 6 | All six; glow is weak, boost emission in the engine. |
| 09 | Infestation floors | 5 of 6 | 1 egg sacs and nest mound fused, 2 cocoon, 3 bones, 4 spore pods, 5 split egg. |
| 10 | Cave rock | 8 for 6 | 1 stalactites, 2 stalagmites, 3 boulder, 4 and 5 columns, 6 loose rock, 7 ledge, 8 rubble. |
| 11 | Cave life | 6 | All six. |
| 12 | Surface rock | 6 | All six. |
| 13 | Base exterior | 6 | 1 antenna mast, 2 landing pad, 3 entrance in rock (blobby rock), 4 floodlight tower, 5 corridor tube (seen end on), 6 dome. |
| 14 | Gunship | 1 | 1.68 M triangles; reduce before use. |

Enemies (`enemies/`, previews in `enemies/previews/`):

| # | Enemy | Rig | Animations | Notes |
|---|---|---|---|---|
| 15 | Crawler | hexapod, 84 bones, 6 leg chains | walk (broken) | Rest pose is clean. The hexapod walk tips the body up and stretches the tail and back spines into blades on every frame. Domed head and exposed ribs read close to a well-known film alien. |
| 16 | Dropper | octopod, 76 bones, 8 leg chains | none | Clean. Octopod has only a walk preset. |
| 17 | Flyer | avian, 75 bones, wing bones on both sides | none | No avian presets exist. Same domed head as the crawler. |
| 18 | Husk | biped, 78 bones | walk, idle, hurt | Clean, T-pose at rest, walk checked. Left forearm is a claw hand, not the blade asked for. |


## Re-do of the crawler and flyer (v2)

Made 2026-12-09 because both v1 heads read close to a well-known film alien and the v1 crawler walk was broken.
Same settings as v1 (HD v3.5, `extreme` 8K texture, PBR, delight, face_limit 40000). About 65 credits each, 130 in all
(reference estimate). Both came back with faults. The crawler was repaired and the flyer was made again: see
"Finishing the crawler and flyer (v3)" below for the versions to use.

| # | Model | Idempotency key | Task | Model id |
|---|---|---|---|---|
| 15 | Crawler v2 | orphaxon-15-crawler-v2 | 01a25bbe-d6dc-7031-81b8-61d14bdc0734 | 01a25bc1-d852-7d5d-ba0a-b0991e462c80 |
| 17 | Flyer v2 | orphaxon-17-flyer-v2 | 01a25bc2-9f4e-7737-b423-c8a99888939c | 01a25bc5-67b7-722c-8f8c-03dcdc83a759 |

Plain mesh exports (2 more from the export quota, 19 at that point):

| File | Export task | Export id |
|---|---|---|
| `enemies/15 Crawler v2 (mesh only).glb` | 01a25bc5-d1ec-76ff-97df-0ee9357e560a | 01a25bc6-4706-71c8-a8d5-00b5b010a16f |
| `enemies/17 Flyer v2 (mesh only).glb` | 01a25bc6-7003-78a2-ac6c-fb4e68788c87 | 01a25bc6-980a-778f-b40c-479e627ab25c |

| # | What came back |
|---|---|
| 15 v2 | An armoured bug with a segmented back and a small head; no longer like the film alien. Seven legs, not six: five on the ground and two raised, 4 on the +Y side and 3 on the -Y side. The extra one is the rear leg near x -0.19, y +0.38. Body rears up instead of lying low and flat, and it has a stubby tail. 39,782 triangles. |
| 17 v2 | Failed. Still a long curved skull and bare ribs, closer to the film alien than v1, with human-like arms. Both outer wing edges are cut off flat. 38,458 triangles. |

### v2 prompts

#### `orphaxon-15-crawler-v2`

A single horrific alien crawler monster for a sci-fi horror game, a game character standing in a neutral pose. A very low, wide and flat body shaped like a giant tick or woodlouse, much wider than it is tall, about the size of a large dog, covered in overlapping armoured carapace plates. Six long jointed insect-like legs splayed out wide to the sides, three on each side, evenly spaced, each ending in a hooked claw, perfectly symmetric left and right. A short, broad, flat wedge-shaped head sunk low into the front of the body, with a cluster of six small glowing eyes on top and a pair of large serrated mandibles at the front. A short blunt rear end with no tail. Style: a horrific alien biological infestation: glossy wet chitin in dark purple-black and bruised crimson, pale bone-like ridges along the edges of the carapace plates, thick veins in the gaps between the plates, slime strands, sickly yellow-green bioluminescent glow in its eyes and in spots along its sides. Complete creature, whole body visible.

Negative: `people, humans, text, letters, logos, ground plane, floor, base, pedestal, scene, diorama, multiple creatures, extra legs, asymmetric legs, tail, long elongated head, domed skull, head crest, exposed ribcage, exposed ribs, humanoid torso, upright stance, standing tall, xenomorph, biomechanical, spikes on back`

#### `orphaxon-17-flyer-v2`

A single horrific alien flying monster for a sci-fi horror game, a game character in a neutral pose with its two large wings spread fully open to the sides, perfectly symmetric left and right. A lean compact body covered in overlapping chitin plates, with a long whip-like segmented tail ending in a fleshy barbed tip, two large leathery membrane wings stretched between long bony finger-like struts, two short legs tucked under the body ending in hooked talons. A small flat eyeless head shaped like a broad arrowhead, set low between the shoulders, with a jaw split open into three parts full of needle teeth. Style: a horrific alien biological infestation: glossy wet flesh in dark purple-black and bruised crimson, thin translucent wing membranes with visible veins, pale bone-like ridges along the wing struts, slime strands, sickly yellow-green bioluminescent glow inside the mouth and along the wing veins. Complete creature, whole body visible.

Negative: `people, humans, feathers, bird, beak, text, letters, logos, ground plane, floor, base, pedestal, scene, diorama, multiple creatures, folded wings, asymmetric wings, long elongated head, domed skull, head crest, exposed ribcage, exposed ribs, humanoid torso, xenomorph, biomechanical`

## Finishing the crawler and flyer (v3)

Made 2026-12-09. **Use these two files in the game:**

- `enemies/15 Crawler v2 (rigged, walk).glb`
- `enemies/17 Flyer v3 (rigged).glb`

| Step | Idempotency key | Task | Result | Credits (estimate) |
|---|---|---|---|---|
| Crawler: import of the repaired mesh | orphaxon-15-crawler-v2-sixleg-import-v1 | 01a25bd5-10a0-7402-ae27-5c7aef4a6b90 | model 01a25bd5-467b-722e-bd8d-5a2f64958ce1 | 0 |
| Crawler: hexapod rig | orphaxon-15-crawler-v2-rig | 01a25bd6-1e76-721b-912b-f1390ac4b482 | model 01a25bd6-b722-75dd-baae-9e7b9aaa9085 | 20 |
| Flyer v3: new model | orphaxon-17-flyer-v3 | 01a25bd2-0c07-7967-ac31-1cc4859a136d | model 01a25bd4-85e0-70bf-8117-aa3dceec23f8 | 65 |
| Flyer v3: avian rig | orphaxon-17-flyer-v3-rig | 01a25bd7-1bea-78f3-8905-4f47b0082201 | model 01a25bd7-b820-7d31-9bd9-c126c2f42b21 | 20 |

About 105 credits here. With the 130 for the v2 models, the whole re-do came to about 235. The Tripo walk (about 10) was not bought.

Exports (3 more from the export quota, 22 in all):

| File | Export task | Export id |
|---|---|---|
| `enemies/17 Flyer v3 (mesh only).glb` | 01a25bd5-9d24-739d-bd34-f835348ff0ad | 01a25bd5-edb9-79dc-85fc-05b93289ac59 |
| crawler rig, source of `enemies/15 Crawler v2 (rigged, walk).glb` | 01a25bd7-c455-7a8f-a3ff-ed0216c8bbb0 | 01a25bd8-0015-70bd-8133-2a4376a7df24 |
| flyer rig, source of `enemies/17 Flyer v3 (rigged).glb` | 01a25bd8-3f74-7949-92fd-3c968f3395a8 | 01a25bd8-7175-7207-9ffa-19595eecfeb6 |

### Crawler notes

- Repaired in Blender: the unpaired rear leg and the tail stub were cut off and capped (`enemies/15 Crawler v2 (six legs).glb`).
  It now has four walking legs and two raised claws, 38,306 triangles.
- Tripo's rig moves all six limbs but is labelled back to front: it took the head for a pair of legs and the rear for the head.
  A Tripo preset walk would probably have driven the head as legs, so the walk was animated in Blender instead.
- Bones renamed: `leg_front_L/R_n`, `leg_rear_L/R_n`, `claw_L/R_n`, `head_n`, `jaw`, `rear_n`. The creature faces +X in Blender and L is its left (+Y).
- One clip, `walk`: 0.867 s loop at 30 fps, walks in place. To stop the feet sliding, move it at 0.34 units per second
  at the file's own size (1.0 unit across the legs, 0.9 tall). Scale that speed with the model.
- Still differs from the prompt: the body rears up instead of lying low and flat.

### Flyer notes

- 38,422 triangles, 34 bones, no animation clip. Wings: `bone_6` to `bone_8` (left, +Y) and `bone_9` to `bone_11` (right).
  Tail: `bone_2`, `bone_3`. A test bend up and down stretched nothing badly.
- Differs from the prompt: one horn instead of two.

### Godot and compressed files

Tripo's GLB exports use `EXT_meshopt_compression` and `KHR_mesh_quantization`. Godot 4.7.2 refuses to open those files (tested on the flyer and the husk).
The two files above were re-saved through Blender without the compression and were tested in Godot 4.7.2.
The other Tripo downloads still have it: `16 Dropper (rigged).glb`, `18 Husk (rigged, walk idle hurt).glb`, the v1 crawler and flyer,
the `(mesh only)` files and the `(meshopt)` sheets. Import one into Blender and export it as GLB to use it in Godot.

### v3 prompt

#### `orphaxon-17-flyer-v3`

A single alien flying creature for a sci-fi horror game, shaped like a giant manta ray crossed with a moth, gliding level with its two wings spread fully open to the sides, perfectly symmetric left and right. A thick flat diamond-shaped body, wider than it is long, with no neck. Two broad fleshy triangular wings like the fins of a manta ray grow smoothly out of the sides of the body, thick at the root and thin at the edge, each one tapering to a single rounded point. The head is simply the wide blunt front edge of the body: a broad horizontal slit mouth lined with small teeth, a curled fleshy horn lobe on each side of the mouth, and a row of small glowing eyes along the front edge. Two short stubby legs with hooked claws hang underneath. A short thin tail like the tail of a stingray. Style: a horrific alien biological infestation: glossy wet leathery skin in dark purple-black on top and bruised crimson underneath, thick raised veins spreading across the wings, clusters of pustules along the back, slime strands, sickly yellow-green bioluminescent glow in the eyes, the mouth and the wing veins. Complete creature, whole body and both complete wing tips visible with empty space around them.

Negative: `people, humans, humanoid, arms, hands, torso, neck, skull, long head, domed head, head crest, skeleton, ribs, ribcage, bones, xenomorph, biomechanical, dragon, bat, bird, feathers, beak, standing upright, text, letters, logos, ground plane, floor, base, pedestal, scene, diorama, multiple creatures, folded wings, asymmetric wings, cropped wings, cut off wing tips`
