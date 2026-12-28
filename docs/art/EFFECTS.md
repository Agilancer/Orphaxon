# Effects: light, air, fluids, weapons, screen

Effects are pixels too. No soft circles, no blur, no alpha haze that is not dithered. If an effect hides a shot or an edge, it goes.

## Light

Three things make the light in a room, in `game/src/world.js`.

| | What it is | Now |
|---|---|---|
| `VEIL` | A flat dark over everything **behind** the footing. It pushes the wall back | 0.10 to 0.26 |
| `DARK` | A dark over the whole picture that lamps cut holes in | 0.24 to 0.34 |
| `light(x, y, r, colour, a)` | A glow in dithered rings, hard-edged. Colours: `gold ember teal pink red violet acid` | |

- **Every light has a thing it comes from.** A lamp, a gill, a visor, a fire. Never a glow in mid-air.
- Lamps are small and few. One main lamp on a screen, two at most.
- **He carries his own:** a weak teal one at the visor and the reactor. In the Tamar it is nearly all there is, so `DARK` is 0.85.
- Lights breathe by about a tenth. Only broken ones flicker, and only one to a room.
- The Glare: `DARK` is 0. Shade is painted in the footing and moved by the beam.

## Air

One kind of mote to an area, at three depths, slow, never more than about 50 on screen. Set as `air:` in the room painter.

`ash` Berth · `dust` Drop, Tamar · `spore` Lung · `ember` Works · `mote` Creche · *to make:* `snow` Quiet · `mist` Low Water · `steam`
Rendery · `glint` Glare · `lint` Loom · nothing in the Stump

Air can tell the player something. In the Lung it moves with the breath. In the Drop it rises, so you know there is something warm below. In
the Quiet it **stops** when a Listener is listening.

## Fluids

Drawn as a flat body with a lit skin two pixels thick and a slow, uneven wave. Built: acid, lava. To make:

| | Skin | Body | He |
|---|---|---|---|
| Black water | one pale line, broken | nearly opaque, `water` 0 to 1 | wades to the waist; deeper needs Ballast |
| Blood | dark red, thick, slow wave | opaque | the same, and comes out red to where it reached |
| Fat | cream, no wave, wrinkles | opaque | slides on it |
| Slag | crust with orange cracks | bright | burns |

Everything that goes in makes a ring and a column of six to ten drops. Everything that comes out drips for a second.

## His weapons

Violet, gold and teal. Foes' shots are red, green, orange or pink and have a **dark edge**, so the two are never confused.

| | Looks like | Status |
|---|---|---|
| Plain shot | A short gold dart, bright head, torn tail | built |
| Charged | The same, twice the size, and the tines glow first. A hum that rises | built |
| Marrow Round | A shell with fins, smoke in puffs, a hard orange burst | built |
| Blade and counter | One crescent, two frames, then a stop | built |
| Cord Lash | The violet cord from his nape, thrown over the shoulder, with a gold hook. It goes tight, and sings | to make |
| Lance | A thin teal line, there all at once, that fades from the near end. What it goes through is lit from inside for a moment | to make |
| Stillshot | A white dart. Where it lands, colour drains out to `frost`, in five steps, and comes back over the last second | to make |
| Clot | A dark red lump that swells three times, then bursts wet | to make |
| Overrun | The **room's** loose things lift toward him as he goes by, and his outline goes gold. No speed lines | to make |
| Shear | A wheel of three crescents, violet edge, no trail | to make |
| Unstring | He comes apart into the two cords from the head down in nine frames, and is a bright line with a gold end. Rags stay behind and catch up | to make |

## Hits, stops and shakes

| | Stop | Shake |
|---|---|---|
| Plain shot lands | 0 | 0 |
| Charged or a round | 3 to 4 frames | 2 |
| Kill | 2 | 1 |
| Counter | 9, then half a second at slow speed | 7 |
| Boss turn | 12 | 8 |
| Boss dead | 20 | 14, falling |

The hit flash is white and lasts two frames. Two. It has to **stop when the thing is dead**.
Shake is in the settings, from none to full. *To make.*

## Set effects, one to an area (all to make)

- **Lung:** the breath. Eight seconds. Grass, caps, motes, the light under the gills and the music all move together.
- **Tamar:** when she rolls, everything loose slides to the other side, bay after bay from the hold to the lock, each with its own crash. It takes twelve seconds and he can hear it go past him.
- **Quiet:** a ring runs out along the ground from any noise he makes. It is how he learns what is loud.
- **Low Water:** below the surface foes and falling things move at three quarters of their speed, his cords float up, and sound goes dull. With Ballast he moves as he does on land.
- **Glare:** entering it whites out the screen for two seconds, then his visor shuts and the picture comes back, darker than before.
- **Loom:** cut a thread and the light runs away down it, off the edge of the screen. Something moves over there.
- **Stump:** none, until the hand closes.
- **Escape:** the doors he opened are still open. Each one he passes goes dark behind him.
