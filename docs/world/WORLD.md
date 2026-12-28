# The world

Selkirk, a mine under a dead rock. Twelve areas round one shaft.

![The whole world](map.png)

[The map as a picture](map.png) · [as SVG, for zooming](map.svg) · [how it opens, step by step](route.png) · [which find opens what](keys.png)

One square is one screen, 640 x 360. The map is a section: up is up. It is drawn from `design/world.mjs` and is always right if
you redraw it. The tables on this page and the next two are written from the same file by `design/docs.mjs`.

## Shape

- **A spine.** The Long Drop runs from under the ship to the last landing, 21 screens. Everything hangs off it.
- **Two sides.** West is wet, soft and alive: the Lung, Low Water, the Loom. East is hard, hot and bright: the Works, the Rendery, the Glare.
- **Two ends of the surface.** The Quiet to the far west, the *Tamar* to the far east. Both can be seen from the start and reached late.
- **Two loops outside the spine.** West: surface, Quiet, down through a frozen fall to the Lung, down to Low Water, down a drain to the
  Loom, back to the shaft at the Last Landing. East: surface, *Tamar*, down through her keel to the Flue or straight down through her reactor to the Rendery, a slide to the Glare, back to the
  shaft at the Third Landing. A player who only uses the shaft is doing it the long way.
- **A loop inside each area,** so that the way out of a boss is not the way in. The solver checks it. The Long Drop has none, because the other loops go through it, and the Stump has none, because there
  is only one way.
- **Dead ends** are save rooms, map rooms and places with something in them. There is no other kind.
- **It gets warmer as you go down,** and less like something people built.

<!-- counts -->
| Area | Rooms | Screens | Cells | Rounds | Tins | Saves |
|---|---|---|---|---|---|---|
| 1. Berth Nine | 12 | 63 | 1 | 2 | 2 | 2 |
| 2. The Long Drop | 13 | 57 | 2 | 3 | 2 | 2 |
| 3. The Lung | 13 | 58 | 1 | 3 | 2 | 2 |
| 4. The Works | 13 | 56 | 1 | 2 | 2 | 1 |
| 5. The Tamar | 12 | 49 | 1 | 2 | 2 | 1 |
| 6. The Quiet | 12 | 52 | 1 | 2 | 2 | 1 |
| 7. Low Water | 13 | 77 | 1 | 2 | 2 | 2 |
| 8. The Rendery | 12 | 51 | 1 | 2 | 2 | 2 |
| 9. The Glare | 12 | 76 | 1 | 2 | 2 | 1 |
| 10. The Loom | 12 | 73 | 1 | 2 | 2 | 2 |
| 11. The Creche | 12 | 63 | 1 | 2 | 2 | 1 |
| 12. The Stump | 7 | 49 | 0 | 0 | 2 | 1 |
| **All** | 143 | 724 | 12 | 24 | 24 | 18 |
<!-- end -->

## How a first game is likely to go

![How it opens](route.png)

<!-- route -->
| Step | What he gets |
|---|---|
| First light | Marrow Rounds |
| Two doors | Spring Greaves; Threnody dead, so Unstring |
| Back up | Magpie dead, so Cord Lash; Haulback dead, so Cinder Lining; Plumb dead, so Reactor Coils |
| The world opens | Echo; Manifest dead; Lance; Numb dead, so Stillshot; Undertow dead, so Ballast |
| The far rooms | Glut dead, so Clot; Afterimage dead, so Overrun; Selvedge dead, so Shear |
| The end of the line | The Heir dead; The Orphan dead |
<!-- end -->

**1. First light.** The ship comes down. There is nothing to fight. To the left a line of people is standing on numbers, and they do not
turn round. Straight up is a nest. Up the tower is a gap he cannot jump. Down is a lift. It breaks, and he falls past two lit doors: a chair, and a map room with a secret in
its roof. At the First Landing there are two doors, one breathing and one red. The red one does not open. In the garden, in a dead hand, are
the Marrow Rounds.

**2. Two doors.** Now two things will open, and the player chooses: the red door to the Works, for the Spring Greaves, or the bower at the end of the
Lung, for Threnody and Unstring. Either first.

**3. Back up.** With the Greaves he can climb out. With Unstring he can get past the Choke, down. So up to Magpie, across to Haulback, down to
Plumb, in any order. By now he has six finds and most of the upper world is open.

**4. The world opens.** Lash to the *Tamar*. Lining to the Quiet. Low Water from two sides. In the middle of the game there are between one and six bosses he could go to next, four on
average.

**5. The far rooms.** Glut, Afterimage, Selvedge. Every find is now something he uses without thinking. The Overrun goes through the west wall of
the Shift End and into the Drop; the Shear cuts straight from the Loom to the shaft; Clot opens the hidden rooms in the Creche, the Glare and the Stump.

**6. The end of the line.** Eight roots gone, and the Collar lets him through. The Creche. The Heir. The white stair. The Orphan. Then up.

It can be done many other ways. The solver finds 247 different sets of bosses that can be dead at some point in a game.

## The way out

When the Orphan lets go, the mine starts to close, and he has everything. He climbs the whole of the Long Drop, 21 screens and more,
against a clock, past every door he has opened. He fell the top six of them in the first five minutes, and now he can fly up all of it. This is
the reward for all the backtracking. It should take a good player ninety seconds, and be given a hundred and fifty. If he left Plumb alive, the Choke is still plugged, and he goes through it as a cord with the clock running.

**Then the pad.** The clock on the screen changes. It says twenty-four hours. There is no hurry now. The people in the line can let go of what they
were holding. They cannot get to the ship by themselves, and number 55 cannot walk, so nothing moves until he puts his arm under her and picks her
up. Then the rest come. Every tin he found is a name on the list. The ship has eighteen seats, and he makes the trips.

## The story under it

[story/STORY.md](../../story/STORY.md) was written for the older 3D game and is still the truth about what happened: 212 people, 54 taken up, 158
left, the pilot's hand, the promise of forty minutes, the lie. Read it. This game uses the same past and the same rules about the dead. What
is different here:

| In the old story | Here |
|---|---|
| He is sent to certify the site empty | The same |
| One long base with a line in it | Twelve areas. The line runs through the upper ones |
| Three grown animals below Level Four | Ten bosses the nerve has rooted in, then the Heir and the Orphan |
| Walkers who lead him by the hand toward the lighter | They stand. *To decide with the owner:* whether some walk |
| The clock at the end is a joke on other games: there is no hurry | Both. First there is a hurry. Then there is none |
| Nothing about anywhere else | One room, The Others, that ties it to Velscour. **Not signed off yet** |

How much is told: a line of words on finding a thing, a stencil, a note, a boss's one line. No cutscenes with talk in them. About sixty
short texts in the whole game. A player who reads none of them still gets it from the queue, the hand and the ship.

## Changing the world

1. Edit `design/world.mjs`. Nowhere else.
2. `node design/solve.mjs`. It must say **SOUND**. It takes about five seconds.
3. `node design/map.mjs`, which takes half a minute.
4. `node design/docs.mjs`.
5. Read the area's page again and fix the words.
