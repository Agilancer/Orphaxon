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

Do one step, check it, show it to the critics, commit it, then the next.

1. **Make room for a big world.** The seven changes in [docs/CODE.md](docs/CODE.md), "Going from five rooms to 143". Keep the five rooms playing the whole time.
2. **Berth Nine and the top of the Long Drop, all of it,** to the plan: B1 to B12, D1 to D3, D9, D10. No boss. This proves the whole way of working. Do not start anything else until it is good.
3. **The Lung, all of it.** Marrow Rounds, Threnody with Unstring, the breath. After this the first hour is real.
4. **The Works.** Spring Greaves, Haulback with the Lining.
5. **Magpie and Plumb.** Now every early find works, and the first loop closes.
6. **The *Tamar*, the Quiet, Low Water,** in any order. The first hunt comes with the *Tamar*. In the Lung it only stands and is gone.
7. **The Rendery, the Glare, the Loom.**
8. **The Creche, the Stump, the way out, the pad.**
9. Tins, names, map pins, settings, sound for every area.

For each area: rooms as bare grids first, played and passed by `reach.mjs`. Then the world critics. Then paint. Then foes. Then the boss. Then the art critics.

## Waiting on the owner

1. **The tie to Velscour** (the nerve is a length of something begun there, long ago, meant kindly). New, and not agreed.
2. **The story of Selkirk** from [story/STORY.md](story/STORY.md) as the backbone of this game. Used here because it is good and it is theirs. Not agreed for this game.
3. **Whether some of the people in the line should walk,** as in the old story, or all stand.
4. **The ship's name,** *Small Mercy*.
5. **Merging to `main`,** which puts all this on the public page.

## Known faults

- `phone.mjs` fails its frame times on a busy computer, and did for the game before this work too. It has **not** passed since: the computer was never idle. `pace.mjs`, which counts processor time and
  is steady, says the blood and ash cost 0.05 to 0.10 ms a frame on this machine (berth 0.41 to 0.51, creche 0.87 to 0.92). Small, but it is not nothing. Nobody has tried it on a real phone.
- The Heir beats a plain player eight times in eight in `fights.mjs`. It did before. It is the last boss of the present game and meant to be hard, but nobody has tested it with people.
- There is no setting to turn blood off.
- The save pod in the Drop is still the old one: clean, purple, no chair.
- Haulback is 60 px high, no taller than the hero, and looks like a large dog. It is to be 96 when the Works is rebuilt.
- No foe shows whether it can be countered. The glint in [docs/art/ENEMIES.md](docs/art/ENEMIES.md) is not made.

## What the critics said

*(filled in below as each round ends)*
