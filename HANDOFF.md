# Handoff

Where Orphaxon stands, and what to do next. Keep this page true. Change it in the same commit as the work.

**27 December 2026.** Branch `first-pass`, on top of `world-and-style`. `main` is what is live at https://agilancer.github.io/Orphaxon/.

## Built and working

The whole game, once over: **a first pass, not a finished game.** Nobody has played it from start to end by hand.

- **The world.** Twelve areas, 143 rooms, 166 ways between them, on the plan's sizes and doors. The rooms are made from the plan by `game/src/build.js`, the same every time, and painted piece by piece as he walks.
- **Twelve bosses.** Threnody, Haulback and the Heir as before. The other nine are simple first versions with three attacks each. Afterimage copies what he did two seconds ago.
- **Thirty foes**: the Gnawl and the Lumen as before, and 28 new.
- **Every find:** rounds, Unstring, greaves, coils, lining, lash, lance, stillshot, ballast, clot, overrun, shear, echo, the cord's other end; 64 cells, packs, tins and the rest, lying where the plan puts them.
- **Locks** for each of them, with a sign on the lock and a line that says what is missing.
- **The map screen,** a small map in the corner, map desks, saves, the ending on the ship.
- **The hero, the ship, blood and gibs,** and the people in the queue.

The five rooms of the older game are still in `rooms.js`. Only the tests use them.

## Planned, not built

The hunts, the escape with a clock on it, the older self's voice, doors that change after a boss, moving ground in the boss rooms (plates that stay up as steps, roofs that sink, blocks of ice), the last two parts of the Orphan as drawn (it stays a man; its hand is not a thing of its own).

Everything in [docs/](docs/) that is not named above is a plan.

## What to do next, in this order

1. **Play it through by hand** and write down where it is dull, unfair or unclear. No test here can say that.
2. **Polish,** area by area, from the notes below, with the full critic rounds.
3. The planned things above.

## Waiting on the owner

1. **The tie to Velscour** (the nerve is a length of something begun there, long ago, meant kindly). New, and not agreed.
2. **The story of Selkirk** from [story/STORY.md](story/STORY.md) as the backbone of this game. Used here because it is good and it is theirs. Not agreed for this game.
3. **Whether some of the people in the line should walk,** as in the old story, or all stand.
4. **The ship's name,** *Small Mercy*.
5. **Merging to `main`,** which puts all this on the public page.

## Not fixed yet

By area. Take a line out when it is done.

**Everywhere**
- No person has fought the nine new bosses or the 28 new foes. Tests show that each attacks, can hit and can be killed, not that it is fair or fun.
- Combat rooms have long flat floors with one step in them. Vary the line, in the Long Drop, the Glare and the Stump first.
- The rooms are laid out by rule. The first room of each area and every place a find is first needed should be drawn by hand.
- New foes have two frames to a tell and two to an attack. They want more, and their own deaths.
- Some areas share songs or have a simple one.
- Painting new pieces of a room still drops a frame now and then at a quarter of this computer's speed. Not tried on a real phone.
- The Unstring card says how, but nothing shows him the first time where to use it.
- *(world)* If he can jump at the Overrun's 6 px a step he covers about 18 tiles, or 34 with the Coils, and passes Lash gaps of 24. End the run at the lip, or teach the solver that way across.
- `phone.mjs` fails its frame times on a busy computer, and did for the game before this work too (run in turn with it, four times: the two are alike). It has **not** passed since: the computer was never idle. Nobody has tried it on a real phone.
- There is no setting to turn blood off.
- No foe shows whether it can be countered. The glint in [docs/art/ENEMIES.md](docs/art/ENEMIES.md) is not made.
- The thread's run along the floor lies two pixels under the soles, so the footing hides it. Raise it (`game/art/dead.mjs`, the `2.2`).

**The hero**
- The first frame of the counter is a solid gold cone on his fist.
- His rags close up into one cape in some poses. Shorten the dark one, or open the gap by two or three pixels.

**Berth Nine**
- The band of floor rock is flat and the same all along. Vary the gantries.
- Magpie's plates should stay stuck in the ground as cover and as steps.
- *(world)* It is three screens from the crane arm to the Apron's floor. Say whether the whole underside is open or only a gap at tile 25.
- The first visit is two walks out and back.
- The first hint can lie over the planet.
- The lamps at the corners of the ship's grille are plain dots.

**The Long Drop**
- D4 and D8 look almost alike. Give the area more depth downward.
- Plumb should open the well further down in its second half.
- *(world)* D11's pack does not need the Overrun: a throw goes 9 up and the Coils reach 9.94. Put it behind a three-arrow plate in the roof, within 9 of the slab.
- *(world)* D6 needs plain ledges of 3 to 4 tiles up to High Street. Someone without the Coils must be able to climb out.
- The save pod is still the old one: clean, purple, no chair.

**The Lung**
- The red ledges float with nothing holding them.
- *(world)* L3, L6 and L10 are marked "hunts" and should be marked "seen".
- The broken rock behind the acid pool is a regular zigzag. Make two or three of the points different.

**The Works**
- The furnace mouths are all one stamp.
- *(world)* W7: nothing says what fills the 40 tiles west of the yard. The Overrun has to get through it.
- *(world)* The Tap Hole's way up needs the Lining as well as a jump. ITEMS_AND_LOCKS says only the jump.
- Haulback is 60 px high, no taller than the hero, and looks like a large dog. It is to be 96.
- The nerve stops at the floor line with a plain cut end. Give it a torn hole in the plate.

**The Tamar**
- Shares riveted panels with the Long Drop. Show a tilted hull and its ribs.
- The bunk on the wall looks like a ledge. Lift the floor's edge one more step.
- The Manifest does not tip the ship while he fights it.
- *(world)* T8 needs three floors, not two: leaning, flat, leaning the other way. Lift him clear when it changes.

**The Creche**
- The red drips are evenly stamped. The tanks need something to stand on.
- The Heir beats a plain player eight times in eight in `fights.mjs`. It did before. Nobody has tested it with people.

**The Quiet**
- Shares its slab rock with the Glare. Give it its own stone.
- Q3: the framed panel has shapes in it that look like ledges.
- Numb has no ice blocks to stand on.
- *(world)* Numb: the cold goes forward only. Drop a new block from the wall each time it walks into it, so they cannot run out.
- *(world)* Q7: the 40 tiles west of the arena are solid rock. Q4: put the floor at 17, so that a door fits over the ledge.

**Low Water**
- The brick is too regular; the holes and windows look stuck on. More water.
- The Undertow comes up through solid street. The four roofs are not made.
- *(world)* Undertow: gaps of 8 are just past a plain jump (7.65). Make them 6. Say which house has two fronts, and keep the throat open when all are spent.
- *(world)* He goes down the Drain with Ballast, not up it, as ITEMS_AND_LOCKS says.

**The Glare**
- The wall slabs are as strong as the footing. Less contrast.
- White foes on pale stone are weak, and look like the flash of a hit. Darken them inside.
- Panes do not yet step out of the glass.
- *(world)* Afterimage: a lamp should also catch an echo that walks in while it is lit.

**Those three together**
- On paper each opens with a corridor, a hub and a shaft, as other areas do. What he does in the first room has to tell them apart.

**The Rendery**

- The wall is a busy grid. Flatten it and add large shapes.
- The hanging green lamps look like thin ledges. Give them hoods or brackets.
- The Glut's feeding pulls him along but there is no belt under him, and no burning drum to feed it.

**The Loom**

- The wall is loud and even. Add calm patches.
- Selvedge does not hold him or sew. It hits and throws him.

**The Stump**

- The back is empty and flat. It needs a far layer.
- The Orphan is one figure through all three parts.

## What the critics said

**On the first pass of the whole world:** one round on still pictures and the words, major faults only. Both critics first said no: the Tamar too dark to read, the Glut half off the screen, a doubled card, lock words that did not help, a lock sign that looked like "????", and orange discs in the Stump that could have been anything. All were fixed, and **both then approved.** Neither has seen it move. What they left for later is in the lists above.

**On the plan before it:**

Two rounds on the pictures and the documents, three on the world.

- **The veteran: approved,** documents and pictures.
- **The young designer: approved,** documents and pictures. Both left small things, which are in the list above, open.
- **The world designer: approved,** in the third round.
- **The composition specialist: approved,** in the third round, if the second half of the Glut fight was corrected. It was, as they wrote it: fixed, not reviewed. Their notes for the builders are above, marked *(world)*.
