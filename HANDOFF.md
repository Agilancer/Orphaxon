# Handoff

Where Orphaxon stands, and what to do next. Keep this page true. Change it in the same commit as the work.

**27 December 2026.** Branch `world-and-style`. `main` is what is live at https://agilancer.github.io/Orphaxon/.

## Built and working

- **The game,** end to end, in five rooms: Berth Nine, the Long Drop, the Lung, the Works, the Creche. Keyboard, gamepad, touch. About fifteen minutes.
- **The hero,** painted again: dark violet plate, thin gold edge, a burning teal slit, a snapped blade, a two-tined cannon, rags and cords.
- **The ship,** *Small Mercy*, facing us. He starts on its back, and it is where he saves. The hatch opens.
- **Blood and gibs** for all four foes and the Heir. Stains stay when he comes back.
- **The people in the queue,** in all five rooms.
- **All five rooms gone over** for the new style: no church windows, duller caps, a darker sky, ash.
- **A fault fixed that was there before:** dying bosses stayed solid white, so nobody could see them die.

## Planned and proved, not built

The rooms (143 in the plan, on 724 screens), nine bosses, 28 foes, ten finds, the map screen, the hunts, the escape and the ending. The world is in `design/world.mjs` and the solver says it is sound.
Everything in [docs/](docs/) that is not marked built is a plan.

The present five rooms were made before the plan and do not fit its sizes or doors. They stay until theirs replace them.

## What to do next, in this order

The owner's order: **one full pass over every area first, quickly and cheaply, then polish.** One quick critic round to an area, major faults only. What is not fixed goes in "Not fixed yet" below, under its area, before the next area is begun.
An area without its notes is not done.

1. **Make room for a big world.** The changes in [docs/CODE.md](docs/CODE.md), "Going from five rooms to 143". Keep the old game playing until the new one can replace it.
2. **Every area, once:** its rooms to the plan's sizes and doors, its foes, its finds, its boss. Playable and fun before pretty. `reach.mjs` passes on each.
3. **Polish,** area by area, from the notes, with the full critic rounds.

## Waiting on the owner

1. **The tie to Velscour** (the nerve is a length of something begun there, long ago, meant kindly). New, and not agreed.
2. **The story of Selkirk** from [story/STORY.md](story/STORY.md) as the backbone of this game. Used here because it is good and it is theirs. Not agreed for this game.
3. **Whether some of the people in the line should walk,** as in the old story, or all stand.
4. **The ship's name,** *Small Mercy*.
5. **Merging to `main`,** which puts all this on the public page.

## Not fixed yet

By area. Take a line out when it is done.

**Everywhere**
- *(world)* If he can jump at the Overrun's 6 px a step he covers about 18 tiles, or 34 with the Coils, and passes Lash gaps of 24. End the run at the lip, or teach the solver that way across.
- `phone.mjs` fails its frame times on a busy computer, and did for the game before this work too (run in turn with it, four times: the two are alike). It has **not** passed since: the computer was never idle. Nobody has tried it on a real phone.
- There is no setting to turn blood off.
- No foe shows whether it can be countered. The glint in [docs/art/ENEMIES.md](docs/art/ENEMIES.md) is not made.
- The thread's run along the floor lies two pixels under the soles, so the footing hides it. Raise it (`game/art/dead.mjs`, the `2.2`).

**The hero**
- The first frame of the counter is a solid gold cone on his fist.
- His rags close up into one cape in some poses. Shorten the dark one, or open the gap by two or three pixels.

**Berth Nine**
- *(world)* It is three screens from the crane arm to the Apron's floor. Say whether the whole underside is open or only a gap at tile 25.
- The first visit is two walks out and back.
- The first hint can lie over the planet.
- The lamps at the corners of the ship's grille are plain dots.

**The Long Drop**
- *(world)* D11's pack does not need the Overrun: a throw goes 9 up and the Coils reach 9.94. Put it behind a three-arrow plate in the roof, within 9 of the slab.
- *(world)* D6 needs plain ledges of 3 to 4 tiles up to High Street. Someone without the Coils must be able to climb out.
- The save pod is still the old one: clean, purple, no chair.

**The Lung**
- *(world)* L3, L6 and L10 are marked "hunts" and should be marked "seen".
- The broken rock behind the acid pool is a regular zigzag. Make two or three of the points different.

**The Works**
- *(world)* W7: nothing says what fills the 40 tiles west of the yard. The Overrun has to get through it.
- *(world)* The Tap Hole's way up needs the Lining as well as a jump. ITEMS_AND_LOCKS says only the jump.
- Haulback is 60 px high, no taller than the hero, and looks like a large dog. It is to be 96.
- The nerve stops at the floor line with a plain cut end. Give it a torn hole in the plate.

**The Tamar**
- *(world)* T8 needs three floors, not two: leaning, flat, leaning the other way. Lift him clear when it changes.

**The Creche**
- The Heir beats a plain player eight times in eight in `fights.mjs`. It did before. Nobody has tested it with people.

**The Quiet**
- *(world)* Numb: the cold goes forward only. Drop a new block from the wall each time it walks into it, so they cannot run out.
- *(world)* Q7: the 40 tiles west of the arena are solid rock. Q4: put the floor at 17, so that a door fits over the ledge.

**Low Water**
- *(world)* Undertow: gaps of 8 are just past a plain jump (7.65). Make them 6. Say which house has two fronts, and keep the throat open when all are spent.
- *(world)* He goes down the Drain with Ballast, not up it, as ITEMS_AND_LOCKS says.

**The Glare**
- *(world)* Afterimage: a lamp should also catch an echo that walks in while it is lit.

**The Quiet, the Rendery, the Glare**
- On paper each opens with a corridor, a hub and a shaft, as other areas do. What he does in the first room has to tell them apart.

## What the critics said

Two rounds on the pictures and the documents, three on the world.

- **The veteran: approved,** documents and pictures.
- **The young designer: approved,** documents and pictures. Both left small things, which are in the list above, open.
- **The world designer: approved,** in the third round.
- **The composition specialist: approved,** in the third round, if the second half of the Glut fight was corrected. It was, as they wrote it: fixed, not reviewed. Their notes for the builders are above, marked *(world)*.
