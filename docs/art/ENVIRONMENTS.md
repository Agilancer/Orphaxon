# Environments, props and what they are made of

Twelve areas. Each is one place with one trade, and each could be told from any other **from a single screen in grey**. Five rooms are
built, in Berth Nine, the Long Drop, the Lung, the Works and the Creche.

## The layers

`game/art/rooms.mjs` paints five, back to front. Keep to them.

| Layer | Slides at | What goes in it | Lightest step |
|---|---|---|---|
| `far` | 0.18 | Sky, distance, one great shape | 3, except a sun or a fire |
| `mid` | 0.45 | The next building, a cavern wall, girders. Drawn no smaller than life, or a door in it could not let him through | 3 |
| `back` | 1 | The wall of the room itself, and everything standing against it: pipes, windows, the people, big props | 4, small areas |
| `tiles` | 1 | The footing. It is exactly where the grid says, to the pixel | 6 on the top edge |
| `front` | 1 | A few dark things nearer than him: a cable, grass to the shin. Never over a fight | 2 |

## Rules for every room

1. **Decide what the room was for.** Then put in the thing that did it, at the right size, and only then dress it.
2. **One big thing in a room.** The rest helps you see it.
3. **A wall is built.** Rock lies along a slant, plates are bolted in courses, tile breaks at the grout. Nothing is a flat texture.
4. **Nothing floats.** A ledge is held by a bracket, a chain, a root or the wall. A lamp has a cable, and the cable goes somewhere.
5. **Openings** are pressed frames with their corners off, slab doors, or torn holes. No arches that come to a point.
6. **Repeat nothing within two screens.** Turn it, break it, or leave it out.
7. **The nerve goes in where there was power.** Follow a cable and you find it. It is thickest near the bottom of the world.
8. **The queue is everywhere,** thinning out as you go down. Never on one screen with a Sleeper or an Usher: a player must not have to ask which of the still people is a foe. Where they are in one area, the queue has its back to us and no outline, and the foe has its face to us and one. People stopped where the line stopped moving. See `stander()` in
   `game/art/dead.mjs`; no two are the same. Under the Collar there are none.
9. **Main doors have a lamp over them. Optional ones do not.**
10. **Leave a third of the wall empty.** Dark, quiet wall is what makes the rest of it worth looking at.

---

## 1. Berth Nine · the surface

*You are shown what you cannot reach.*

| | |
|---|---|
| Was | A landing pad and the yard round it |
| Shape | Long level lines, thin towers, one huge ring in the sky |
| Made of | Cold slate, frost on every top edge, gantry steel |
| Ramps | `slate`, `dusk`, `iron`; `gold` in lamps; `violet` only in the ship |
| Light | A low sun behind the planet, almost gone. Red lamps on the masts |
| Air | Ash, falling slowly to the left |
| Big things | The ship. The ringed planet. Magpie's nest overhead. The *Tamar*, leaning, at the right edge |
| Props | Floor numbers, 55 to 212. Gantry. Fallen containers. Pipe ends. Salt, grown up in grey spikes. A handrail worn bright in one place |
| Sound | Wind on wire. The ship ticking as it cools |
| Never | Bright purple dusk. Plants |

## 2. The Long Drop · the shaft

*You fall it first and climb it later.*

| | |
|---|---|
| Was | The main lift |
| Shape | Straight up and down. The room is taller than the eye |
| Made of | Bolted plate, stained rust below each bolt; cages; chain |
| Ramps | `iron`, `slate`, `rust`; nerve in `sinew` and `bone`; `gold` only on a ganglion |
| Light | One lamp a landing. Below the Collar the nerve is the only light |
| Air | Dust going **up** |
| Big things | The great nerve down the middle, as thick as he is tall by the bottom. Ten roots across the Collar |
| Props | Cages, some shut from inside. Pressed windows with bent bars. A fan. Depth in metres on the wall. At the foot, the ones who walked off |
| Sound | Cable under load. Each landing has its own hum, lower as you go down |
| Never | The same landing twice. It is the hub and must be learned by sight |

## 3. The Lung · the garden

*It breathes, and everything in it moves with the breath.*

| | |
|---|---|
| Was | Where the air was made, with plants |
| Shape | Round caps on long stems, soft slopes, hanging rags of moss |
| Made of | Wet dark stone, shelf fungus the colour of a bruise, gills lit teal |
| Ramps | `deep`, `moss`, `fung`, `glow` |
| Light | From under the caps, upward |
| Air | Spores, rising on the breath out |
| Big things | The Bellows: a room with ribs. Threnody's caps |
| Props | People with caps growing out of them. Seed trays with dates. Hoses. Pressed leaves, then pressed hands |
| Sound | One breath, eight seconds, always. The music keeps to it |
| Never | Pink. Cute. A spotted red cap |

## 4. The Works · the foundry

*The machines are still on shift.*

| | |
|---|---|
| Was | Smelting and casting |
| Shape | Heavy squares, big wheels, things that come down |
| Made of | Black brick, scaled iron, slag set like glass |
| Ramps | `basalt`, `rust`, `ember`; `iron` where hands went |
| Light | From below, orange, moving |
| Air | Sparks, rising |
| Big things | The press line. A ladle the size of a house. A chimney with a ship through the top of it |
| Props | Time cards. Hazard stripes worn grey in the middle. Gloves. Boots in a row, one pair gone |
| Sound | A press, on a count of four. It can be heard two rooms off |
| Never | Brass cogs. A machine that could not work |

## 5. The Tamar · the wreck

*A ship lying twelve degrees over. Kill what hangs in her hold and she rolls the other way.*

| | |
|---|---|
| Was | The hauler that was to take everyone home |
| Shape | Everything square, and everything **painted** leaning 12 degrees. The room itself is level tiles and steps: see [LAYOUT.md](LAYOUT.md) |
| Made of | Painted steel the green of old hospitals, chipped; padded walls; labels |
| Ramps | New: `hull` (`#08100f #12201e #203431 #344c46 #52705f #7f9c86 #b8ccb4`), `iron`, `bone` |
| Light | None but his lamp and his shots, before and after. When she has rolled, grey light from outside comes in at the torn lock, a third of the way along the Gangway |
| Air | Dust that hangs along the real vertical, so you can see the ship is wrong |
| Big things | A corridor the length of the ship. Hold Four. The bridge with everyone at their station |
| Props | Bunks on the wall, made. Cups slid into one corner. Eighteen-drawer racks. A letter with no name on it |
| Sound | Metal settling. A knock that is answered |
| Never | Alarms. Red strobes. Text screens that explain things |

## 6. The Quiet · the ice

*Noise wakes it.*

| | |
|---|---|
| Was | They cut the frozen air out in blocks and sold it back |
| Shape | Clean flat planes, saw cuts, tall thin hangings |
| Made of | Blue air-ice, clear at the edge and black inside, snow that has been walked in once |
| Ramps | New: `frost` (`#0a1020 #14223a #223c58 #3c6078 #6c94a2 #aacad0 #e6f6f4`), `slate` |
| Light | A cold white from the ice itself. His breath catches it |
| Air | Snow, straight down, very slow. It stops when something is listening |
| Big things | The field of standing sleepers. The saw face, cut in steps. Numb leaning on its wall |
| Props | Headphones on a chair. A stove. Rows of people who lay down to be out of the way, with their boots beside them |
| Sound | **No music.** His own feet and breath. Everything he does is loud |
| Never | Pretty blue. Penguins, crystals, aurora |

## 7. Low Water · the drowned street

*Crossed twice: over the roofs, then along the bottom.*

| | |
|---|---|
| Was | Family housing, four floors |
| Shape | Fronts of buildings, doors in rows, roof lines |
| Made of | Cheap concrete, tile, wallpaper, all of it wet; black water |
| Ramps | New: `water` (`#030c12 #06202a #0b3a44 #17595c #347f78 #6fae9c #b8dcc4`), `basalt`, one `gold` window |
| Light | Two or three windows still lit. Below the surface, green, from above |
| Air | Drip. Mist to the knee over the water |
| Big things | The street from the roofs, and the same street from underneath |
| Props | Washing on a line. Tables laid. A school map in crayon. The dead below, in line, hair standing up |
| Sound | Drip and slap. Underwater, everything is dull but his heart |
| Never | Coral, fish, treasure |

## 8. The Rendery · the works nobody talks about

*Everything flows one way, and you are on the belt.*

| | |
|---|---|
| Was | It boiled animals down for fat and feed. Then, for a time, other things |
| Shape | Low ceilings, slopes, drains. Everything leans to the hopper |
| Made of | White tile gone yellow, grease, stainless steel rubbed dull |
| Ramps | New: `tallow` (`#140d08 #2c1f12 #4a3820 #705a34 #9c8450 #c8b480 #ece0b8`), `sinew`, `iron` |
| Light | Flat, greenish white, flickering, from tubes |
| Air | Steam that sticks |
| Big things | The belt. Four vats with lids that lift. The rail of hooks. The hopper |
| Props | A weighbridge that weighs him. A ledger of weights, no names. Aprons on pegs. A clean white wash room |
| Sound | The belt, everywhere, all the time. In the Wash House it stops |
| Never | A joke. This room is as bad as it looks |

## 9. The Glare · the light

*The one bright place, and the light is what hurts.*

| | |
|---|---|
| Was | A quarry in a seam of clear stone that carries light down from the surface |
| Shape | Huge smooth blocks, straight beams, hard shadows |
| Made of | Clear stone, white dust, cut steps |
| Ramps | New: `glare` (`#2a3036 #56626a #8a9a9c #b8c8c2 #dce8dc #f4faec #ffffff`), black for shade |
| Light | Far too much. Black shadow with a hard edge is the floor plan |
| Air | Dust in beams |
| Big things | Pillars of light. One eye the size of a room |
| Props | Tarpaulin. Smoked goggles. Blocks with somebody inside, all facing the same way |
| Sound | A high thin ring. In the shade it stops |
| Never | Crystals in colours. Rainbows |

## 10. The Loom · what mends

*Cut a thread and something moves a room away.*

| | |
|---|---|
| Was | Nothing. No person built this |
| Shape | Straight lines under tension, thousands, and a few soft hanging sacks |
| Made of | Thread: pale, pink, red. Bone for the frames |
| Ramps | New: `thread` (`#1a0a14 #381826 #623040 #925060 #bf8086 #e2b6b0 #fae8dc`), `bone`, `sinew` |
| Light | Comes along the threads. Touch one and the light runs away down it |
| Air | Lint |
| Big things | The first tries at a person, near the door; better ones further in. The Quilt |
| Props | Frames, spindles, cards with holes in them that are the map of the mine |
| Sound | A shuttle, a long way off, getting faster when he cuts |
| Never | Spider webs. Spiders. Cloth banners |

## 11. The Creche · what it makes

*The same ward again and again, with one thing changed.*

| | |
|---|---|
| Was | The mine's hospital. Now a place for making one man |
| Shape | Rows: bays, glass, pods, hooks. Even spacing, which is what is wrong with it |
| Made of | Dark bone-coloured stone, glass, red fluid, enamel |
| Ramps | `bone`, `blood`, `sinew`, a little `iron` |
| Light | Red, from inside the pods. White on the desk |
| Air | Motes that move together |
| Big things | The hole where the nerve came in. Forty of his own suit on hooks |
| Props | Pods, each with something nearly him. A log of attempts. A ceiling with stars painted on |
| Sound | Forty hearts, not quite together |
| Never | Babies, toys, prams. It copies one grown man |

## 12. The Stump · the end of it

*White, silent, nothing in it. Then everything.*

| | |
|---|---|
| Was | Level Six. Where they cut |
| Shape | Almost none. One long curve |
| Made of | Something smooth, pale and slightly warm |
| Ramps | New: `pith` (`#3a3448 #6a6278 #9a92a6 #c4bcc8 #e2dce2 #f6f2f2 #ffffff`), then all of the rest at once |
| Light | From everywhere. He is the only thing that throws a shadow |
| Air | Nothing |
| Big things | The nerve, wider than the screen. The drill, still in it. The hand |
| Props | His own lamp. A hard hat with folded numbers in it |
| Sound | Nothing at all until the Orphan moves |
| Never | A throne. A heart. A face at the door |

---

## Things that turn up everywhere

| Prop | Looks like | Size |
|---|---|---|
| Save | The purple stasis pod, gold frame, teal glass. One chair near it (*the chair is to make*) | 94 high |
| Nerve Line station, *to make* | A loop of nerve worn smooth, a hand rail someone welded on | 64 high |
| Door | Gold bands of light between two posts, lamp above if it is a main way | 64 high |
| Red door | The same, with a red skin grown over it that beats | 64 |
| Boss door, *to make* | Two tiles thicker, no lamp, scraped at the bottom | 80 |
| Tin, *to make* | A flat tobacco tin with a name scratched in it. Beside someone, or where they were | 8 x 6 |
| Energy cell | A gold-capped jar of teal | 22 |
| Rounds | Three shells in a violet clip | 26 |

Tins are always **with** a body or in the place someone left. Never in a chest, never on a plinth.

## Making a room

1. Find its row in [../world/AREAS.md](../world/AREAS.md). Write one line on what it was for.
2. Lay the grid in `game/src/rooms.js`. Play it bare. Run `node game/tools/reach.mjs`. Do not paint until it is fun.
3. Paint it in `game/art/rooms.mjs`: far, mid, back, then the footing, then a few things in front.
4. Look at it whole: `node game/tools/room.mjs <id> <folder>`. Then in grey. Then at half size.
5. Bake: `node game/tools/bake.mjs <id>`.
6. Light it: a `VEIL` and a `DARK` in `game/src/world.js`, then lamps.
7. Walk it, slowly, then as fast as you can.
