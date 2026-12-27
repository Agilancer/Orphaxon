# Layout: rooms, routes and what goes where

The map is in [../world/](../world/). This is how to turn one of its rooms into something to play.

## What he can do

Sixty steps a second. Tiles are 16 px. The first five rows are read from the code or measured in the running game. The last four are targets for
finds not built yet.

| | Number | In tiles |
|---|---|---|
| Body | 14 x 52, 34 crouched, 30 in a low gap | just over 3 high |
| Run | 2.55 px a step | about 9.5 tiles a second; a screen in 4.2 seconds |
| Jump, held | leaves the ground at 7; pulled back at 0.26 rising and 0.44 falling | **5 up** (5.67 measured), **7 across** (7.65) |
| Air dash, once between landings | 14 steps | with a jump, **13 across** (13.35) |
| Second jump (Coils) | leaves at 6.1 | **9 up** in all (9.94, timed perfectly); with the dash, **19 across** (19.17) |
| High jump (Greaves) | leaves at **8.6** | **9 up** (9.04, tried in the game). With the Coils, 13 (13.31) |
| Wall kick (Coils) | between two walls | the walls 4 or 5 tiles apart |
| Unstrung | half his run | fits **1** |
| Lash | reach 9 tiles, swing 7 | |
| Overrun | 6 px a step after two screens of clear run. Crouch to keep it, for four seconds; it goes through one door with him | |

Also: 6 steps of grace after walking off an edge, a jump pressed 7 steps early still counts, slide passes under 2 tiles, drop through thin floors with down
and jump. `node game/tools/jumps.mjs` measures the numbers in brackets again.

## Locks, in tiles

A lock that holds by a pixel is not a lock. So each stands at least one whole tile from what he can do without the find, and one whole tile inside what he can do
with it.

| Lock | Build it | Because |
|---|---|---|
| Ledge, Greaves or Coils | **7 or 8** up, never 6 or 9 | one jump is 5.67, a high jump 9.04 |
| Ledge, both | **11 or 12** up, never 10 or 13 | a double jump is 9.94, both are 13.31 |
| Bare shaft, Coils | smooth walls **5 apart**, at least 11 high, nothing to stand on | wider and he cannot kick across |
| Gap, Lash | at least **24** across, a ganglion every 7 | 19.17 without the Greaves |
| Crack, Unstring | **1** high, 3 long or more | he needs 2 to slide |
| Hot or cold | longer than 4 seconds at a run: **40 tiles** or more | without the Lining he has 4 seconds |
| Ordinary climb | steps of **3 or 4**, never 5 | five is his limit and feels like a mistake |

## The screen, the doors and the thumbs

- **The view is 40 x 22.5 tiles.** His feet are 15 tiles down it, so he sees 15 above them and 7 below. A thing 16 tiles overhead is not in view. If it
  has to be seen, paint it in the far layer.
- **Doors in side walls** are 4 tiles high. The sill is on the floor line of both rooms, and floor lines are at tile 18 of each screen, counted from its top, unless both rooms
  agree on something else. `at` in the data says which screen the door is on.
- **Doors in floors** are 4 wide, with a thin ledge beside them to climb back to.
- **Ceilings.** A full jump needs **10 clear tiles** over the floor. Under that he bangs his head, which is a thing to do on purpose.
- **Fights** need at least 28 tiles of floor with no step over 3.
- **A boss is fought in its arena,** not its room. The sizes are in [BOSSES.md](BOSSES.md). The door shuts behind him at the arena's edge. The rest of the room is the empty walk before it. The arena is
  no more than 60 wide, because two things more than about 90 apart cannot both be on the screen. Undertow is the exception and is always under him.
- **Thumbs.** On a phone the buttons cover the lower right, from x 474 to 624 and y 232 to 351, and the stick the lower left, from x 48 to 124 and y 244 to 320. That is
  everything below his feet on both sides. No tell may be only there. Hints go at the top.
- **Slopes.** The engine has none: a tile is air, solid, thin, or hurts. Until it has, a slope is a stair of single tiles, which he runs down without a jump. See [CODE.md](../CODE.md).

## A room

1. **One purpose.** Teach, test, rest, frighten, show, reward, or join. Write it down first.
2. **A safe pocket at each door,** ten tiles with nothing in it and nothing that can reach it.
3. **See, then do.** From the door he can see the thing that matters.
4. **A line for good players.** Someone who knows the room can cross it without stopping. Find that line and leave it open.
5. **Two heights at least,** and a reason to use both.
6. **A wrong turn pays.** Something is at the end of it, if only a view or a name.
7. **Ledges are architecture:** beams, pipes, shelves, roofs, caps. Not a ladder of floating planks.
8. **No two jumps the same in a row.**
9. **Teach, try, twist, test:** a thing is met safely, then with a cost, then changed, then with something else going on.
10. **Fifteen to ninety seconds** the first time through, and a third of that later. Save rooms, map rooms and joins may be less. If more, cut it in two.

## An area

Every area has: a first room that says what it is; a hub; a save near the hub; a map room off to one side; one quiet room; a loop, so that the way out of the boss is
not the way in; one thing he cannot do yet, in plain view; at least one thing hidden; and one link to a neighbour he did not expect. The solver checks the loops. The Long Drop
has none inside it because it is what the others loop through, and the Stump has none because there is only one way.

**How each area begins must not be the same.** Corridor, hub, shaft is one shape. It is used in the Lung and the Works. The Tamar begins with a leap, the Quiet with silence, Low Water
with a stair going under, the Glare blind, the Loom with a wall of thread, the Creche with a door that knows him.

**One idea about finding your way,** and it is different in each:

| | |
|---|---|
| Berth Nine | It is all on one level, with everything out of reach above |
| Long Drop | Down is easy |
| Lung | Everything opens off one stem |
| Works | Follow the ore |
| Tamar | It is a ship. If you know where the bridge is, you know where the engine is. Then she rolls |
| Quiet | The straight way is loud |
| Low Water | The same street twice: the Rooftops and the Deep End are two rooms, one over the other, with the same shopfronts at the same x |
| Rendery | You are being carried |
| Glare | Shadow is the path |
| Loom | It is not as you left it |
| Creche | Which one of these is different? |
| Stump | There is only one way |

## Backtracking that is not walking twice

When he comes back through a room, at least two of these are true:

- He now crosses it in half the time.
- He takes a different line through it, higher or lower.
- Something in it has changed: water down, the ship rolled, a body moved, blood where he left it.
- What stopped him is now the way.
- It opens a short cut, so he will not have to do it a third time.

## Main ways and side ways must not look alike

Tested in the research: half the players could not tell. So:

| | Main way | Side way |
|---|---|---|
| Light | A lamp over it | None |
| Floor | Worn, clear | Littered |
| The queue | Points at it | Does not |
| Lock | Large, central | Small, off to one side |

No arrows. No glowing trail.

## The numbers behind each area's idea

First guesses, so that a builder has something to change. An idea has to work in at least three rooms of its area.

| Area | The rule | In |
|---|---|---|
| Lung | The breath: 2 seconds in, 2 held, 2 out, 2 empty. Caps rise 3 tiles on the way in. Coughs empty on the way out | L1, L2, L3, L4, L9, and Threnody's grass |
| Works | The press: a count of four at 40 steps to the count, down on four. 26 steps in the Press Line | W2, W5, W7 (one press over the yard), W10 (stones sink on two) |
| Tamar | The lean: ten-tile slopes of 4 down and one step of 4 up, 20 tiles to a bay. Loose things slide 1.5 px a step downhill. When she rolls, down is the other way | T2, T3, T7, T8, T10 |
| Quiet | Noise: a shot is heard 20 tiles away, a full charge 30, a landing from over 5 tiles 10, a door 12, a crouched walk 0. The first sound in range turns a Sleeper's head, the second wakes it | Q2, Q3, Q5, Q6 |
| Low Water | Two streets, one over the other. On the roofs a bow wave follows him 1 second behind. Below, everything he does is at three quarters speed for others and full speed for him | S2, S3, S6, S7, S9 |
| Rendery | The belt: 1.25 px a step, half his run. 2.2 when Glut feeds | R1, R2, R4, R8, R10 |
| Glare | Light: 3 points every 10 steps he stands in it. Shade is any solid thing between him and it | G2, G3, G4, G6, G7 |
| Loom | Threads: red in N8 drops a frame in N4; black in N7 drops a beam into N2; white in N3 drops the curtain in N5. Each is mended when he has been two rooms away for a minute, and never quite the same | N2, N3, N4, N7, N8 |
| Creche | Five bays, one thing wrong in each: see C2 in [AREAS.md](../world/AREAS.md). Later the same five bays are C4, C7 and C10 seen from other floors | C2, C4, C7, C10 |

## Saves and retries

Eighteen saves. A boss door saves for that fight, quietly. The longest walks from a save are to The Quilt (20 screens, nothing to die to), the Canopy (17, the same) and Selvedge's and
Manifest's doors (16), which save by themselves. Anywhere he can die outside a boss room is within 12.

**The Nerve Line** joins six of them: Under the Pad, the Bellows, the Lamp Room, the Bone Store, the Pump House, the Dye Vat. With Unstring he stands on the plate, holds down, comes apart, and picks
any station he has already stood at. It takes four seconds. The solver ignores it, because it only ever takes him where he has been.

## The Heir, hunting

It hunts in the Stem, Gill Hall and Drip Stair; in the Tamar's gangway, crew deck and bridge; in Stairwell B, High Street and the Rooftops; and
in four rooms of the Loom. On the map these have a dotted red edge. Everywhere else he is safe from it.

1. **The room tells you first.** The music drops to one note. Something is wet on the floor. The door behind stays open.
2. **It hears.** Shots, landings, doors. It goes to where the sound was.
3. **It sees along a line,** as far as a screen, and not through things. When it sees you, you hear it breathe in.
4. **It cannot be killed** until the Nursery. Shots knock it back. A counter puts it down for four seconds.
5. **It is as quick as you are, and one find behind.** You get away through a door that needs what you found last. Every zone has two such doors, except in the Lung.
6. **Leaving the zone ends it.** It stops at the edge and watches. That is worse.
7. **If it catches you,** there is one chance to counter, a short one. Miss, and you die, and start at the door of the zone.
8. **Where each begins and ends.** It begins when he crosses the middle of the zone's first room and ends when he leaves the zone. It starts again only after another boss has died. The safe pockets at doors are not safe from it.
9. **Never the same twice.** In the Lung it only stands there: the hunt is the walk back past where it was. It never comes into the Stem while he is climbing. In the Tamar it is dark. In Low Water it can come from below. In the Loom
   it has been there before you, and mended things.

## Where to put foes

Two or three kinds to a room. They stand where their job is, or where it is warm. One is always seen before it can act. The hardest
place to stand is never also the darkest. Never two things that need opposite answers at once, until the last third of the game.

## Before calling a room finished

- [ ] `node game/tools/reach.mjs` passes. `node design/solve.mjs` says SOUND.
- [ ] Its size and doors match `design/world.mjs`.
- [ ] Someone who has not seen it can say what it was for.
- [ ] You ran it ten times and are not bored.
- [ ] You crossed it on a phone.
