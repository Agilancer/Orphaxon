# The style guide

The law for everything seen or heard. The files in [art/](art/) go into each part; where one of them disagrees with this page,
this page wins.

## In one breath

A cold, wet, worked-out mine, drawn in hard-edged pixels with thick dark lines and very few bright spots. People built it,
something grew through it, and nobody has cleaned up. The hero is the one saturated thing in it.

## 1. How it is drawn

- **True pixels.** The game is 640 x 360 and scales by whole numbers. One pixel is one size everywhere. Nothing is rotated or
  scaled as a bitmap once painted. A gib that turns is painted at eight angles.
- **Hard steps, no gradients.** Form is made of three or four flat steps of one ramp with clean edges between. Dither only in fog,
  sky and the glow of a light.
- **Real forms.** Figures and props are solid shapes in `art/vol.mjs`, lit once and cut into steps. That is why a thing holds
  together as it turns. Do not paint figures flat.
- **Dark outline, tinted.** `INK` is `#0b0814`, a purple black. Outline what can be touched. Do not outline the far picture.
- **One light, from the upper right, a little in front.** `LIGHT` in `art/pal.mjs`. Everything is painted under it; the live
  lights are laid over the top.
- **Side-on.** Everything agrees with the hero's view. The one exception is the ship, which faces us.

## 2. Colour

Every picture is painted from the ramps in `game/art/pal.mjs` and nothing else. The swatches are in
[pictures/palette.png](pictures/palette.png). To add a colour, add a ramp, dark to light, seven steps, whose shadows lean to plum
or night blue.

Ramps have six to nine steps. **Step numbers on every page are for a ramp of seven:** 0 is the darkest and 6 the lightest. On a longer or shorter one, keep the place and not the number.

**Shares of the screen**

| Share | What | From the ramp |
|---|---|---|
| 75 to 87% | dark: the back, the far rock, the space around | steps 0 to 2 |
| 11 to 20% | middle: footing, foes, props | steps 2 to 4 |
| 2 to 5% | light: edges he can stand on, faces of things that matter | steps 4 to 6 |
| Under 1% | burning: his visor, a live eye, a lamp, a find | the top step of a light ramp: `visor`, `gold`, `ember`, `glow` |

Measure it: `node game/tools/values.mjs picture.png grey.png`. Past 88% dark, a room is too dark, however good it looks in a dark
room on a good screen. The Creche was at 93 and had to be lifted. The Glare and the Stump are the other way up.

**Colours that mean something.** They mean it everywhere, and are not used for decoration.

| Colour | Means |
|---|---|
| Violet and gold | Him, his ship, and what was made for him |
| Teal, burning | His sight, his strength, somewhere safe. The gills in the Lung are lit teal and mean nothing: keep them dimmer than he is |
| Red, wet | Blood. Living nerve. A door that needs Marrow Rounds |
| Gold on a nerve | A ganglion: it can be caught with the Lash. The bands along an ordinary nerve are dull bone, never gold |
| Acid green | It will hurt you, and it came out of an animal |
| Orange, burning | It will hurt you, and it is heat |
| White, in any amount | The Glare and the Stump. Elsewhere white is small and brief: the hit flash, a Stillshot, the lamp on the Night Desk, clean tile in the Wash House |
| Pink | Alive, and wants you closer: a Lumen, its puffs, whatever it is dangling |

## 3. Values: how it stays readable while dark

This is where dark games fail. Check it on every picture, in grey.

1. The top edge of anything he can stand on is **at least two steps lighter** than what is behind it.
2. The back wall is **two or three steps darker** than the footing, and has less contrast in it.
3. No thing in the back is as light as the lightest part of a foe.
4. He can be found in half a second in a screenshot shrunk to 320 wide. So can every foe.
5. A shot aimed at him is the brightest moving thing on the screen, with a dark edge round it.
6. Blood **and gibs** that have come to rest are **dark** (steps 0 to 2). They are bright only in the air. Otherwise a fight paints out its own floor.

The Glare and the Stump turn this over: the back is light and the footing is dark. Rules 1, 4 and 5 still hold.

## 4. Shape

| Who | Shape | Why |
|---|---|---|
| Him | Swept back, thin at the waist, sharp at the ends, one arm heavy | Fast, damaged, aimed |
| What people built | Boxes with the corners cut off, bolted, stencilled, stained below every bolt | Bought from a catalogue, then patched |
| The nerve | Long tapering curves, banded, always going toward power | It is looking for something |
| Animals from the dark | Round backs, low, many legs or none | They lived here first |
| What the nerve made | Almost right: one joint too many, a hand where there is no need of one | It learned people by touch |
| Rock | Broken slabs that lie along one direction in each area | It was cut |

**Size.** He is 64 px, four tiles. A door is 64 px of opening. A rail is at 34. A chair seat is at 16. A lamp hangs at 110 or more.
A person is about 58. The smallest foe comes to his knee. A boss is between one and a half and six times his height. Four are not,
and the reasons are in [art/BOSSES.md](art/BOSSES.md).

## 5. Menace, on a dial

Borrowed from the Vesperwrithe directive. Set it before drawing. Do not turn everything up.

| | How it stands | Eyes | Speed | What it does with the body | The one wrong thing |
|---|---|---|---|---|---|
| **0** the lost | Upright, waiting | Closed, or not looking | Still | Holds on to something | They are still in line |
| **1** the animal | Low, turned to food | Small, dark | Quick, in bursts | Eats, hides, runs | It is a little too big |
| **2** the changed | Leaning, caught mid-job | Hidden or missing | Slow, then not | Does its old work | A part of it is not its own |
| **3** the made | Tall, still, facing you | None, or one | Slow, and does not stop | Copies you | It knows your shape |

One wrong thing each. Two is a cartoon.

## 6. Wear

Nothing is new. For anything built, in this order: what it was for; what hands did to it (polished where it was held); what
water did (stains run **down** from bolts, seams and corners); what the nerve did (it goes in at a cable, never at random); what
someone did about it (tape, wire, a note).

## 7. Words on screen

Plain and tired, the way people on a shift talk. Short. No exclamation marks, no lore dumps, no jokes about the dead. Names of
places are what a worker would call them: Wash House, Lift Head, Number 14. A boss gets one line and it is never a threat.

## 8. Sent back before

Things that have been wrong in this project, so you need not do them again.

- Pointed church windows (see [02_GRIMDARK.md](02_GRIMDARK.md)).
- Too much gold on the hero. Gold is a **thin worn edge**, never a panel. A big gold crest looked like a unicorn.
- Light, flat purple on the hero. He read as a jumpsuit. The plate is dark, with hard small lights.
- Pink mushrooms. They looked like a toy. They are the colour of a bruise now.
- Intakes on the ship that were closed at the front, so nothing burned in them.
- A splash of blood painted on open sky. Blood needs something behind it to land on.
- Shell gibs that looked like eggs. A broken thing has a bitten edge.
- A dying boss left solid white by the hit flash, so nobody saw it die.

## 9. Done means

- [ ] It is built from the ramps, at true pixel size, lit from the upper right.
- [ ] It passes the six value rules, looked at in grey and at half size.
- [ ] It sits beside the hero at true size and the size makes sense.
- [ ] Someone can say what it is without being told.
- [ ] It has one thing wrong with it, on purpose, and only one.
- [ ] Nobody says Warhammer. Nobody says "mushroom kingdom" either.
- [ ] It has been looked at **in the running game**, moving, and not only as a still.
- [ ] Both critics have passed it ([CRITICS.md](CRITICS.md)).
