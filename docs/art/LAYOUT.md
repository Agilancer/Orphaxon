# Layout: rooms, routes and what goes where

The map is in [../world/](../world/). This is how to turn one of its rooms into something to play.

## What he can do

Sixty steps a second. Tiles are 16 px. The first five rows are read from the code or measured in the running game. The last four are targets for
finds not built yet.

| | Number | In tiles |
|---|---|---|
| Body | 14 x 52, 34 crouched, 30 in a low gap | just over 3 high |
| Run | 2.55 px a step | about 9.5 tiles a second |
| Jump, held | leaves the ground at 7; pulled back at 0.26 rising and 0.44 falling | **5 up** (5.67 measured), 7 across (7.65) |
| Second jump (Coils) | leaves at 6.1 | **9 up** in all (9.94, timed perfectly) |
| High jump (Greaves) | leaves at **8.6** | **9 up** (9.15, tried in the game). With the Coils, 13 (13.31) |
| Unstrung | half his run | fits **1** |
| Lash | reach 9 tiles, swing 7 | |
| Overrun | 6 px a step after two screens of clear run | |

Also: 6 steps of grace after walking off an edge, a jump pressed 7 steps early still counts, slide passes under 2 tiles, an air dash once
between landings, drop through thin floors with down and jump, wall kick with the Coils.

**So a lock is a lock.** A ledge that says "come back" is **6 to 9** tiles. Never 5 and a half. One that needs both is **11 to 13**. Not 10: a perfect
double jump reaches 9.94, and a lock that holds by one pixel is not a lock. Build an
ordinary climb in steps of 3 or 4, never 5: five is his limit and feels like a mistake.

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
10. **Forty seconds to three minutes.** If it takes less, it is a corridor: shorten it. If more, cut it in two.

## An area

Every area has: a first room that says what it is; a hub; a shaft; a save near the hub; a map room off to one side; one quiet room; an
empty walk of at least half a screen before the boss; a loop that brings him back to the hub by another way; one thing he cannot do
yet, in plain view; and one link to a neighbour he did not expect.

**One idea about finding your way,** and it is different in each:

| | |
|---|---|
| Berth Nine | It is all on one level, with everything out of reach above |
| Long Drop | Down is easy |
| Lung | Everything opens off one stem |
| Works | Follow the ore |
| Tamar | It is a ship. If you know where the bridge is, you know where the engine is |
| Quiet | The straight way is loud |
| Low Water | The same street twice |
| Rendery | You are being carried |
| Glare | Shadow is the path |
| Loom | It is not as you left it |
| Creche | Which one of these is different? |
| Stump | There is only one way |

## Backtracking that is not walking twice

When he comes back through a room, at least two of these are true:

- He now crosses it in half the time.
- He takes a different line through it, higher or lower.
- Something in it has changed: water down, power on, a body moved, blood where he left it.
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

## Saves and retries

Seventeen saves. A boss door saves for you, quietly, for that fight only. Nobody walks more than about seven screens to get back to
where they died. The longest walk in the plan is 20 screens, to The Quilt, which is a quiet room with nothing to die to.

## The Heir, hunting

It hunts in the Stem, Gill Hall and Drip Stair; in the Tamar's gangway, crew deck and bridge; in Stairwell B, High Street and the Rooftops; and
in four rooms of the Loom. On the map these have a dotted red edge. Everywhere else he is safe from it.

1. **The room tells you first.** The music drops to one note. Something is wet on the floor. The door behind stays open.
2. **It hears.** Shots, landings, doors. It goes to where the sound was.
3. **It sees along a line,** as far as a screen, and not through things. When it sees you, you hear it breathe in.
4. **It cannot be killed** until the Nursery. Shots knock it back. A counter puts it down for four seconds.
5. **It is as quick as you are.** You get away by going where it has not learned to: it can only do what you had when it last saw you.
6. **Leaving the zone ends it.** It stops at the edge and watches. That is worse.
7. **If it catches you,** there is one chance to counter, a short one. Miss, and you die, and start at the door of the zone.
8. **Never the same twice.** In the Lung it is seen before it hunts. In the Tamar it is dark. In Low Water it can come from below. In the Loom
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
