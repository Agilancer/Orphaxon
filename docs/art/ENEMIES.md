# Enemies

Thirty kinds: two or three to an area. Two are built (Gnawl and Lumen). The rest are designed here and not made.

## What every one of them needs

1. **A reason to be there.** It lived here, it was changed here, or it was made here. Say which before drawing.
2. **A silhouette of its own.** Put all thirty in a row in black. No two should be mistaken.
3. **One wrong thing** (style guide, part 5).
4. **One question it asks the player,** in a word or two: *stay off the floor*, *turn round*, *be quiet*.
5. **A tell you can read at arm's length on a phone:** a gather of 14 to 30 frames that changes its outline, and a sound.
6. **A counter answer.** What happens if he counters it, and whether it can be countered at all. A thing that cannot must show it: no
   glint at the gather. The glint is a gold cross of five pixels, for four steps, at the part that will hit him, on the last steps of the gather. *To make.*
7. **A way it comes apart.** Which gibs and how many ([GORE.md](GORE.md)). Everything bleeds red, whatever colour it is outside.

**Learning them.** A new kind is met alone, in a room with nowhere worse to be, then in a pair, then with others. Two or three kinds to
a room. Never more than six bodies on a screen at once, except the Failures, whose whole point is that there are too many.

**How hard they hit** is out of 99 at the start. Energy cells add 100. Small: 8 to 12. Middle: 14 to 20. Big or slow: 24 to 34. Nothing small ever
takes more than a third.

**The queue is not here,** because the dead in the queue are not enemies. They stand. Shots pass over them. See
[02_GRIMDARK.md](../02_GRIMDARK.md).

## The list

*Dial* is the menace dial. *Health* is in the game's own points: a plain shot does 4, a full charge 16, a Marrow Round 22. So a Gnawl
takes four quick shots or one held one. The figures for the 28 not made yet are first guesses. `fights.mjs` settles them.

### Berth Nine

| | Dial | What it is | What it does | What it asks | Answer | Health | Comes apart as |
|---|---|---|---|---|---|---|---|
| **Gnawl** *built* | 1 | A spined dome on short legs. It was a cave louse, and small | Walks on any surface. Coils and rolls; drops from ceilings; spits | Look up | Counter the roll and it lands on its back, open | 14 | shell, meat, gut |
| **Rivet** | 1 | A bird's worth of plate and wire. Magpie's young | Dives for whatever has just dropped, takes it, and leaves | Pick things up quickly | A shot makes it drop what it stole | 4 | plate, wire, a little meat |
| **Tarp** | 2 | A stiff sheet of canvas on the ground with something under it | Lies flat until he is past, then folds round his legs from behind | Turn round | Slide through before it closes | 22 | cloth, long bones |

### The Long Drop

| | Dial | What it is | What it does | What it asks | Answer | Health | Comes apart as |
|---|---|---|---|---|---|---|---|
| **Latch** | 2 | A body bent into a hook, holding a cage | Lets go as he passes below, then climbs back up its own cord | Do not stand under things | Shoot the cord while it climbs | 16 | rib, meat, cord |
| **Plummet** | 1 | A fat bell of flesh on a line | Drops the length of a landing and hits like a weight; winds back slowly | Learn the count | Stand on it as it goes up. It carries him | 40 | meat, gut, a lot |

### The Lung

| | Dial | What it is | What it does | What it asks | Answer | Health | Comes apart as |
|---|---|---|---|---|---|---|---|
| **Lumen** *built* | 1 | A pale thing like a moth and a lantern, hanging | Drifts, drops puffs, dives and sticks in the ground; charges at a light | Keep the space above you clear | Counter the dive | 18 | wing, meat, gut |
| **Cough** | 1 | A sack in the wall that swells with the breath in | On the breath out it throws a cloud that stays | Move with the breath | Shoot it while it is full: it bursts on others | 10 | gut, dust |
| **Usher** | 2 | A person held upright by fungus, standing behind a curtain of gill | Opens the curtain with both hands and comes through | Look before you walk | Counter the reach. Its arms come off and it keeps coming | 40 | rib, shelf fungus, meat |

### The Works

| | Dial | What it is | What it does | What it asks | Answer | Health | Comes apart as |
|---|---|---|---|---|---|---|---|
| **Clinker** | 1 | A Gnawl that has been through the furnace and wears it | Walks the belt; its crust turns shots | Hit it from underneath | Marrow Rounds, or let a press do it | 14 under the crust | crust, plate, meat |
| **Stoker** | 2 | Big, slow, a furnace door where the belly was | Opens the door, throws what is inside, shuts it | Wait for the door | Shoot in through the door | 90 | plate, ember, meat |
| **Tally** | 2 | A time clock on a rail with an arm still working it | Follows and punches a card. On the third punch it rings, and things come | Do it quietly, or quickly | Break it first | 12 | plate, one hand |

### The Tamar

| | Dial | What it is | What it does | What it asks | Answer | Health | Comes apart as |
|---|---|---|---|---|---|---|---|
| **Draught** | 3 | Long and thin, flat to the floor. Only its edge shows in lamp light | Slides downhill at his feet. The ship leans, so it always comes from one side | Know which way is down | Jump, and shoot behind you | 18 | long bones, skin |
| **Bunk** | 2 | A bed on the wall, made up, with someone still in it | Folds out when he is under it and holds on | Look at what is made up and what is not | Five presses of the blade, or Unstring | 36 | rib, cloth, meat |
| **Stowage** | 2 | A cargo net with arms through it, on a trolley rail | Slides downhill as the ship leans and fills the way like a door. What touches it is held | Get past, or bring it down | Shoot the hook it hangs by, or slide under as it swings away | 50 | many small pieces, many hands |

### The Quiet

| | Dial | What it is | What it does | What it asks | Answer | Health | Comes apart as |
|---|---|---|---|---|---|---|---|
| **Sleeper** | 2 | Someone standing in snow, frozen into a coat of it | Nothing, until there is noise. Then it runs, and it is fast | Be quiet | Stillshot, and stand on it | 16 | ice, bone, dark meat |
| **Rime** | 1 | A long icicle with legs folded round it | Falls when he makes a noise under it | Fire where you mean to | Make it fall early | 8 | ice, gut |
| **Listener** | 3 | Tall, no face, one plate of ear the size of a door | Turns to the last sound. When it is sure, it calls, and everything wakes | Throw a sound the other way | Shoot a wall behind it, then walk past | 70 | shell, rib, gut |

### Low Water

| | Dial | What it is | What it does | What it asks | Answer | Health | Comes apart as |
|---|---|---|---|---|---|---|---|
| **Wader** | 2 | A body with legs four times too long, standing in the street | Steps over roofs. Each foot comes down where he was | Keep moving | Cut one leg and it falls across the gap. That makes a bridge | 60 | long bones, meat |
| **Cordling** | 1 | A yard of cut nerve that has learned to swim | Comes straight at anything with a current, him most of all | Stop firing | Let it bite the ground. It earths, and dies | 4 | gut |
| **Slick** | 3 | A skin on the water | Stands up out of it, in the shape of the last thing that went under | Watch the surface | Stillshot on the water before it is up | 30 | water, blood, not much else |

### The Rendery

| | Dial | What it is | What it does | What it asks | Answer | Health | Comes apart as |
|---|---|---|---|---|---|---|---|
| **Hook** | 2 | A trunk on a meat hook, going round | Swings as it passes and grabs | Time the rail | Lash the hook and the rail stops | 26 | rib, gut |
| **Tallow** | 1 | A slow hill of fat | Leaves a trail he slides on. Splits when shot. Burns well | Do not shoot it everywhere | Fire, or drop it down the drain | 80 | fat, bone, very little blood |
| **Flenser** | 2 | A thin worker with two long blades for hands and an apron | Backs away, always. Darts when he turns his back | Face it | Counter: the only one that can be countered twice | 44 | bone, blade, apron, meat |

### The Glare

| | Dial | What it is | What it does | What it asks | Answer | Health | Comes apart as |
|---|---|---|---|---|---|---|---|
| **Pane** | 3 | A body gone to glass | Cannot be seen while still. Its edges show when it moves, and its shadow always does | Watch the floor | Any heavy hit breaks it completely | 40, or one heavy hit | glass, and then a great deal of red |
| **Squint** | 2 | An eye grown over a lamp bracket | Holds a beam where it last saw him and walks it after him | Use the shade | Turn a mirror | 20 | eye, glass |

### The Loom

| | Dial | What it is | What it does | What it asks | Answer | Health | Comes apart as |
|---|---|---|---|---|---|---|---|
| **Heddle** | 3 | Eight straight legs in a frame and a face sewn on | Goes up and down with the frames, and is a floor half the time | Know when it is safe | Stand on it. Shoot down | 50 | thread, bone, face |
| **Bobbin** | 1 | A roll of thread with a person in the middle | Rolls, and leaves a line across the room at shin height | Mind where it has been | Cut the line and it springs back | 28 | thread, meat |
| **Baster** | 3 | Small, quick, one long needle | Does not fight. Sews others back together, behind you | Kill it first | Drag it in with the Lash | 10 | thread, one hand |

### The Creche

| | Dial | What it is | What it does | What it asks | Answer | Health | Comes apart as |
|---|---|---|---|---|---|---|---|
| **Failure** | 3 | A copy of him that did not work. Three sorts: no arms; back to front; only the top half | They have the helmet. They come on anyway, eight or ten at once | Do not get tired | Overrun goes through all of them | 8 | rib, meat, a helmet |
| **Attendant** | 3 | Tall, soft, bent at the waist, in what was a white coat | Picks up what he has killed and puts it back in a pod. It never touches him | Stop it, or do not | It does not defend itself | 80 | cloth, long bones, milk-pale gut |

### The Stump

**Nothing.** There are no enemies in the last area until the Orphan. That is the most frightening thing left to do.

## Blood in the numbers

Gnawl throws 11 pieces, Lumen 9. A small foe throws 6 to 11, a middle one 12 to 18, a big one 20 or more. See [GORE.md](GORE.md) for how.

## Making one

1. Fill in its row above if it has changed.
2. Paint it in `game/art/<name>.mjs`. Copy the shape of `gnawl.mjs`: forms, then poses, then `render`.
3. Add it to the list in `game/tools/bake.mjs`, and bake.
4. Write its class in `game/src/foes.js`: one method to a state (`s_idle`, `s_gather`, `s_strike`, `s_settle`).
5. Add its gibs to `MEAT` in `game/src/gore.js`.
6. Put it in a room, alone. Run `node game/tools/fights.mjs <name>`. It fails if the foe never uses an attack.
7. Show both critics a strip from `film.mjs`, not a still.
