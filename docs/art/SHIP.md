# The ship: *Small Mercy*

**Built.** `game/art/ship.mjs` paints it. It is set down by `.thing('ship', 17.5, 28)` in `game/src/rooms.js`, and drawn live by
`game/src/world.js`. Picture: [../pictures/ship.png](../pictures/ship.png).

A lighter with eighteen seats. It made three trips and was meant to make twelve. It is home, and it is also the thing he did.

## How it is seen

**Straight on, facing us,** the way Super Metroid's does it, and like nothing in Super Metroid to look at. It crouches. From the front
it has a face: a brow, two slanted panes for eyes, a grille for a mouth. It should look as if it is waiting, not smiling.

| Part | What it is |
|---|---|
| Size | 250 x 132 px, about four men wide and two high. The deck is 80 px up, five tiles, which a held jump clears |
| Hull | Violet, darker below, stained in streaks from every seam |
| Brow | One long gold line, thin, chipped, coming to a shallow V |
| Panes | Teal, lit from inside. Dark until its heart is back |
| Engines | Two round cowls with slats, and fire low behind the slats |
| Blades | Two, swept up and out. **The right one is snapped at half its length.** The lower pair are the legs |
| Legs | Two, thin, bent, on flat feet |
| Number | **18**, stencilled small in the middle of the brow |
| Hands | Dark red marks along the lower hull, at the height of a person's hand. Nobody explains them |

## What it does

- **Save and heal:** he stands on its back for less than half a second. The hatch opens, teal light comes up.
- **Frames:** `ship.0-3` idle, engines breathing; `shipo.0-4` hatch opening; `shipd.0` dead, no lights, for the start of the full game.
- **In the full game** it will not fly at the start: Magpie has taken its heart. When Magpie dies the lights come on, and from then
  on it can be seen lit from the Gantry and from the East Face, far off. That is a landmark, so keep the sky behind it plain.
- **The end:** he brings the last of them to it. See [../world/WORLD.md](../world/WORLD.md).

## Still to make

The landing (it comes down over four seconds with the pad lights swinging), the leaving, the ship seen small from far away, and
the inside, which is one room with eighteen seats and is only seen at the end.

## Never

Round and yellow. A smile. Clean. Side-on, except very small in the distance.
