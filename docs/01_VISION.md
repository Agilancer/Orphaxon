# What Orphaxon is

A man in a wrecked suit goes back down a dead mine to find the people he promised to come back for. It is a side-on
action game in a browser, in the line of Super Metroid and Metroid Dread: one connected world, twelve areas, twelve bosses,
and a map that keeps folding back on itself as he learns to move.

## Five things it has to be

1. **He moves well before anything else is good.** Running, jumping, sliding, countering and shooting feel right in an
   empty room. If a room is dull with nothing in it, the room is wrong.
2. **You see it before you can reach it.** Every item is met first as a thing in the way. The second time you pass, you
   have the answer, and the room means something else.
3. **The world is a place.** It was dug, plumbed, lived in and left. Every room had a use, and you can tell what it was.
4. **It is grim, and it is not cruel for fun.** Bad things were done here by ordinary people under orders. The game shows it
   and does not wink. See [02_GRIMDARK.md](02_GRIMDARK.md).
5. **It looks like nothing else.** Not like Metroid with the names changed, and not like Warhammer at all.

## How big

Big enough to get lost in, small enough to finish. These numbers come out of `design/solve.mjs`, except the hours.

| | |
|---|---|
| Areas | 12, one boss each |
| Rooms | 143, on 724 screens (a screen is 640 x 360) |
| Doors | 166, of which 23 cross from one area to another |
| Finds that open the way | 12, and 2 that only help |
| Energy cells | 12: one in every area but the Stump, and two in the Drop |
| Packs of rounds | 24, two an area on average |
| Tins (a name, someone to take home) | 24, two an area |
| Places to save | 18, with a retry at every boss door |
| First play | About 7 to 9 hours. A target. One critic walked the plan on paper and made it 6½ to 8 |
| Everything found | About 12 hours, also a target |
| Shortest way through the locks | 11 finds and 10 bosses |

For scale: Super Metroid and Dread each take most people about that long. Vesperwrithe is several times larger and is meant to
be. **Do not add an area.** If something new is wanted, it replaces something.

A room should take 15 to 90 seconds the first time. An area should take 30 to 45 minutes, counting the return.

## What it is made of

- 640 x 360, tiles of 16, hero 64 px tall, 60 steps a second.
- Plain JavaScript. No engine, no libraries, no build step. **Do not use Godot.** An older 3D version was made in it and
  thrown away.
- Every picture is painted by code from fixed colour ramps. Every sound is made in code. Nothing is downloaded.
- It has to play on a phone held sideways. That is a real target, not a courtesy.

## Where it stands

Built: five rooms, four foes, a rival, the hero, the ship, the gore, all in the new style. Planned and proved: 143 rooms, which will replace those five.
[HANDOFF.md](../HANDOFF.md) says exactly which is which. Never describe the plan as if it were the game.

## The Velscour tie

It is the same universe as Vesperwrithe, a very long way off and a long time later. The nerve under the mine is a length of
something that began in Velscour: someone there once wanted that nobody should have to die, and spread it as far as it would
go. He meant it kindly. That is all the game ever says about it, once, in one room (The Others, in the Stump). No castles, no
vampires, no names from the other game. Someone who has played both will know. Someone who has not will miss nothing.

*This tie is new, and the owner has not signed it off yet. Ask before building on it.*
