# Animation

Sixty steps a second in the game. Pictures change every 2 to 8 steps. **Poses first, frames second.** A good pose held is better than a
soft one that moves.

## Five parts to every action

| | Steps | What happens |
|---|---|---|
| **Gather** | 14 to 30 for a foe, 2 to 4 for him | The outline changes. This is the tell |
| **Hold** | 4 to 10 for a foe, 0 for him | It stops, at the furthest point. The player decides here |
| **Cut** | 2 to 4 | The move. One smear frame, at most two |
| **Follow** | 6 to 12 | It goes too far. Weight, cloth and cord catch up |
| **Settle** | 10 to 40 | It gets its balance back. **This is the opening** |

**Bosses are slower to read, so give more.** Gather 24 to 45, and an opening of at least 30, most of them 50 or more. The number for each attack is in [BOSSES.md](BOSSES.md).

His gather is almost nothing, because the player already decided. A foe's is long, because the player has to.

## Weight

- Heavy things start late and stop late. Haulback takes 24 steps to turn round.
- Something lands every time: a foot, a tail, a drip. Dust, a thud, a one-pixel dip.
- A thing that is hurt moves **away from where the hit came from**.
- The nerve moves the way a plant would if you filmed it for a day: slowly, all along its length, toward you.

## How each kind moves

| | |
|---|---|
| **Him** | Crisp. Every action can be broken out of by jump or slide, except being hurt |
| **Animals** | In bursts. Still, still, quick |
| **The changed** | They do their old job. The movement is right, and there is nothing to do it to |
| **The made** | Smooth, and slightly too slow. Its feet do not quite match the ground. It never blinks |
| **The queue** | They do not move. One in twenty sways, by one pixel, every eleven seconds |

## Numbers in the game now

| | Frames |
|---|---|
| Him | idle 8, run 12 in each of four aims, spin 8, slide 3, melee 10, death 11 |
| Gnawl | crawl 8, coil 5, roll 8, spit 8, flip 4 |
| Lumen | hover 10, coil 6, dive 3, charge 6 |
| Haulback | walk 10, roar 8, slam 10, swipe 8, hurl 9, stun 6, death 9 |
| Threnody | walk 10, cut 9, rake 9, wave 11, death 9 |
| The Heir | all of his, and heal 8, lunge 10, taunt 8, reel 4 |

Aim for: a small foe 25 to 45 frames in all, a middle one 45 to 70, a boss 80 to 140.

## Checking it

`film.mjs` gives a strip from the real game. Look at three things: is each frame of the gather **different in outline**; does the cut
read when it is one frame among eight; is there a moment at the end where you would dare to hit it.

Blood, gibs, cords and rags are not animated by hand. They are thrown and they fall. Leave them so.
