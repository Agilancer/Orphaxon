# The hero

**Built.** `game/art/hero.mjs` paints him, `game/src/player.js` moves him. Picture: [../pictures/hero.png](../pictures/hero.png).

His name is Lunn. The game does not say so until late. He flew the lighter. His right hand is gone, and the cannon is where it was.

## What he is

Lean, dark and damaged. He should look dangerous standing still. He is the last working thing in the mine and he knows it.

| Part | What it is |
|---|---|
| Head | A closed helm, long front to back. A narrow **burning teal slit** under a brow that comes down to a point. Two blades swept back; the near upper one is **snapped** |
| Shoulders | Layered plates that lie along the arm, with one short blade. Never round, never wider than half his height |
| Chest | A narrow case around the reactor, with light running down the breastbone |
| Waist | Thin. Dark weave shows. This is what makes him look fast |
| Legs | Long shins, a pointed cap over each knee, small feet |
| Right arm | The cannon: flat-sided, ending in **two tines** with teal light between them. The blade is drawn off the tines |
| Left arm | A working hand in a dark glove, no plate on it. It is the only hand he has, and he uses it |
| Back | Two cords from the nape, always moving: a long one, violet and gold, and a short one that was cut, dark with a gold end; two **torn rags**, dark and heavier. No pack |

## Colour

The same as he has always been, by the owner's order: **violet plate, gold edge, teal light.** What changed is how much of each.

| | Ramp | How much |
|---|---|---|
| Plate | `violet` 0 to 4 | about 60%, mostly steps 1 to 3 |
| Weave | `suit` 0 to 3 | about 25% |
| Edge | `gold` 2 to 5 | about 8%, one or two pixels wide, only where a plate would be rubbed |
| Light | `visor` 3 to 5 | about 3%: slit, reactor, tines |
| Rags, cord | `suit` 0 to 2, `violet`, `gold` | the rest |

Suits change nothing about the ramps. The Cinder Lining adds a dull ember seam along the ribs. Ballast adds a dark collar and
heavier boots. Do not make a rainbow of suits.

## How he moves

The numbers are in [LAYOUT.md](LAYOUT.md). The feel: he leans into a run, his feet land hard, and he stops in four frames. Every pose
must read as a black shape. If a pose does not read, change the pose and not the shading.

- **Idle:** weight on the back leg, cannon low, chest moving. *To make:* after eight seconds he looks at the hand that is not there.
- **Run:** long low stride, head still, cords straight back.
- **Jump:** knees up, cannon out for balance. The second jump throws light off the boots.
- **Long fall:** *to make:* arms open, rags up, after five tiles.
- **Counter:** the cannon arm comes over, and gold light runs off the tines in one crescent. Two frames, everything else still. The game stops
  for nine steps, then runs slow for half a second.
- **Hurt:** he folds toward the hit and **bleeds red**. He is a man in there.
- **Death:** eleven frames, and he bleeds a great deal.

## When adding a pose

1. Write the pose in `art/hero.mjs` by where hands and feet are; `solve()` in `art/man.mjs` finds the joints.
2. Look at it with `node game/tools/look.mjs`.
3. Bake with `node game/tools/bake.mjs hero`.
4. Run `node game/tools/moves.mjs`. The body box is 14 x 52 and must not change with the picture.

## Never

Round shoulders. A cape. Both blades whole. Gold panels. A visible face before the end. A second eye slit. A heroic fist.
