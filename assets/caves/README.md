# The cave tunnel

`tunnel.glb` is one long piece of cave, seen from the side: three cave models fused into a single mesh with no
seams, at the hero's scale and in one colour scheme. Its left and right ends are flat faces of the same shape, so
it can be set against other pieces to build the side-scrolling world. The test area uses it as the way into the
white room.

| | |
|---|---|
| Length | 85.7 m |
| Height of the rock | about 12 m: from 3.2 m below the floor to 8 m above it at the ends (3.7 below and 8.7 above at most) |
| The cave's mouth (floor to ceiling) | 3.0 to 6.4 m; 4.6 m at both ends |
| Triangles | about 119 000 |
| Pictures | three colour pictures (4096 px in the file) and their surface relief (2048 px). The game takes them in at half those sizes, GPU-compressed: at the game's distance the full size shows no more, and it keeps the browser build small. The limit is `process/size_limit` in each picture's `.import` file. |

The hero is 1.78 m tall, so the mouth is two to nearly four of him high.

## How it is laid out

In Godot, with the tunnel's node at the origin:

- It runs from x = 0 to its length. The camera looks at it from +Z. The line the hero walks is z = 0.
- **Left and right ends.** Each is a flat face (every point of it on x = 0, or on x = the length), and from the
  camera's side both have the same cross-section, so the tunnel's right end fits its own left end, or any other
  piece made to the same shape:
  - floor at y = 0, ceiling at y = 4.6
  - the rock's underside at y = -3.2 and its top at y = 8
  - the floor rock's face toward the camera at z = 1.3 and the ceiling rock's at z = 0.9
  - the cave's back wall 1.7 m behind the walking line (z = -1.7)
  - plain rock: the rock's common colour, with any lamp's light on it turned well down

  Behind the back wall, out of sight, the rock's rear outline is whatever each model had; it is not matched.
- **One colour scheme.** The three models' rock is brought to one colour and brightness. Their lamps, amber in some
  places and blue in others as modelled, are all turned to blue (`LAMP` in the script; `"amber"` gives the other).
- **Fused.** Where one model runs into the next (27.5 to 30.9 m and 57.1 to 60.5 m along; `joins` in
  `caves.json`) they overlap at a shared cross-section. Each model's rock tapers away inside the other's; where
  the two rocks are alike, one is laid onto the other so a single surface runs on; and the whole is joined by a
  union. It is one closed surface: no cut face, no gap, nothing hidden inside, and nothing stretched to make the
  models meet.
- **Top and underside.** The rock keeps its own uneven outline above and below. Toward its upper outline it fades
  into the dark (over the top 1.6 m), so in the game the cave lies in darkness above and the model's edge is never
  seen; under the floor the camera sees rock all the way down, and nothing is darkened. The last few metres at
  each end do not fade: there the rock is level at y = 8 and y = -3.2, for the pieces that stand against it.
- A dark backing closes it behind, so nothing shows through where the cave runs deep.

To place it: put the node where the tunnel starts, with its y at the floor's height. `scripts/level.gd`
(`_build_caves`) does this, and draws the wall's mass above y = 8 and below y = -3.2 beside the room.

## What is solid: `caves.json`

`caves.json` holds the tunnel's length and the heights of its floor and of its ceiling every 0.34 m along the
walking line, from x = 0 to its length, in metres from its floor datum:

```json
"tunnel": {"width": 85.66, "bottom": -3.65, "top": 8.7, "front": 4.18, "back": 9.0,
           "floor": [0.0, ...], "ceiling": [4.6, ...]}
```

`bottom`, `top`, `front` and `back` are how far the rock reaches (down, up, toward the camera, away from it).
The file also gives the rock's colour (`rock`), the backing's (`dark`), the lamps' colour (`lamp`), the
cross-section of an end (`edge`) and where the models meet (`joins`). The game builds its collision and its "is
this point inside rock" test from the heights, not from the mesh.

## Making it again, or making more

`tools/blender/cave_tunnel.py`, run in Blender (it was run through Blender MCP), makes all of this from the models
in `source/`:

```python
G = {}; exec(open(r"F:/ORPHAXON/tools/blender/cave_tunnel.py", encoding="utf-8").read(), G); G["build_all"]()
```

For each model it welds the mesh, brings it down to its triangle budget, cuts its ends flat, scales it to the hero
(34 m to a model unit), puts the walking line on z = 0, brings both ends to the shared cross-section, and tapers
the ends that will lie inside a neighbour. Then it matches the pictures' colours, stands the models end to end
overlapping, fuses them, adds the backing, and writes the GLB and the profile. It prints a check of the result:
one connected solid, no open edge, flat at both ends.

`PIECES` in the script lists the models in their order along the tunnel. To make a different tunnel (other models,
another order, a longer run), change that list and `NAME` and run `build_all()`: every tunnel made this way has the
same ends, so they fit one another.

`tools/tunnel_walk.gd` photographs the tunnel in the game every few metres along it, for looking it over.

`source/` holds the models as they were given; Godot ignores that folder and it is left out of the build.
