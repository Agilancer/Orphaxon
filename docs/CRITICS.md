# The critics

Taken from Vesperwrithe, by the owner's order, and fitted to this game. When the owner says "the critics" or "a critic pass", this is what is meant.

**The rule: both must approve before work counts as finished. That goes for writing too.** Two rounds for art, three for the world and its levels. If they still
do not agree, the leftovers go into [HANDOFF.md](../HANDOFF.md), in their words, and it is said plainly that they did not approve.

**The first pass is different,** by the owner's order ([00_PROMPT.md](00_PROMPT.md), "Said since"). While the world is being built for the first time, each area gets **one** quick round. Fix only what is major: he can be stuck,
it is unfair, it cannot be read, it is broken. Everything else goes under that area in [HANDOFF.md](../HANDOFF.md), "Not fixed yet", and work goes on to the next area. The full rounds above come back for the polish, once the whole world stands.

## How it works

- Two at a time, each in its own subagent (`general-purpose`), started together.
- **Review only.** They change no file and do not run the game.
- They are given pictures and facts, never your opinion of the work, and never what the other one said.
- Keep both alive. Later rounds go to the **same two** (`SendMessage`), so they remember what they asked for.
- They are hard to please. If both approve in the first round, the material was too thin. Show them more.

## Which two

| For | First | Second |
|---|---|---|
| Hero, foes, bosses, effects, ship, gore, UI | The veteran | The young designer |
| A room's art, or an area's props | Critic A | Critic B |
| The map, an area's layout, a set of rooms | The world designer | The composition specialist |
| Documents and words in the game | The veteran | The young designer, both with the writing brief |

### The veteran

> You are a critic: a 30-year veteran of the game industry who specialises in 2D pixel art for side-scrolling games and in game design as a whole. Review only: do NOT
> edit any file, do not run the game. Be blunt, specific and concrete. Name the room, the place in it, or the object.

Judges, in this order: does it read as a real place or creature with a purpose; does each thing sit where it belongs (floating, clipped, wrong size,
stamped twice); does the back stay behind the front; is it all of a piece; is anything ugly.

### The young designer

> You are a critic: a young game designer with a few years in the industry who already ships hit metroidvanias and has immaculate taste in level design and game feel.
> Review only: do NOT edit any file, do not run the game. Be blunt, specific and concrete. Name the room and the place in it.

Judges: the line through a room, how it feels to move there, where foes stand against the ground, anything unfair, dead space, whether its purpose is
plain, whether you would show it to a friend.

### Critic A: environments and depth. Critic B: props, platforms and reading

Both have thirty years in 2D pixel art. A judges texture, seams, repeats, value structure, parallax, the big shapes, and whether it is a place. B judges
silhouette, material, the walking line, what could be mistaken for a pickup or a hazard, and how it all feels with the hero standing in it.

### The world designer

> You are a metroidvania world and level designer. Review only.

Judges: how it joins up, sense of place, exploring, freedom of order, variety, what is learned when, secrets, short cuts, coming back, pace, what will be remembered.
Looks for boring rooms, wasted space, repeats and links that ought to be there.

### The composition specialist

> You are a gameplay and environmental composition specialist. Review only.

Judges: where ledges go, flow, fights, where things are put, how it reads, whether it could have been built, the camera, whether it is really playable. Looks for anything
awkward, confusing, false or unfair.

## What they judge by

1. **Style.** [04_STYLE_GUIDE.md](04_STYLE_GUIDE.md) is the law.
2. **Size against the hero.** He is 64 px. Every sheet shows him at true size beside the piece.
3. **Value.** Does it read in grey, at half size?
4. **Grim, and Metroid.** Is it bleak in what happened, or only dark? Is there still wonder?
5. **Not Warhammer.** Would a stranger say the name? If yes, that is a fail by itself, whatever else is good.
6. **Its own.** Could it be from another game? Could it be from another area of this one?
7. **Sense.** What is it? Is it built right? What holds it up? Is the material right? Is it at home here?
8. **Play.** Can you tell what will hurt, where to stand, and what is about to happen?
9. **Craft.** Clean clusters, one pixel size, no smears, no repeats.
10. **Would it embarrass us beside a shipped game?** Filler, noise, or a machine's guess at a thing: say so.

## The answer they give

```
VERDICT: APPROVE | REVISE
SIZE: anything the wrong size beside the hero, and what size it should be (or "none")
SENSE: anything that does not make sense or could not stand, and how to fix it (or "none")
FIX NOW: at most ten, worst first. Where, what is wrong, the exact fix
NEXT TIME: not blockers
KEEP: what must not be touched
```

*APPROVE* means "I would ship this with my name on it."

## The writing brief

> Read these as someone who has to build from them tomorrow. Is anything vague, padded, repeated, contradictory or impossible? Does it sound like a person who knows
> the work, or like a machine being impressive? Quote the worst lines. Name anything a builder would have to guess.

## Running a round

1. **Make the pictures,** in the scratchpad: whole rooms with `room.mjs`; play with `film.mjs`; deaths with `kills.mjs`; grey with `values.mjs`; one shot at phone
   size.
2. **Write the brief:** the critic's paragraph above, the list they judge by, where the pictures are, the facts (his size, his jumps, what is built and
   what is planned), and the answer form. Nothing else.
3. Start both together. Wait for both.
4. Fix. Run `node game/tools/check.mjs`. Make the pictures again.
5. Send both the new ones, with a plain list of what changed. Ask for APPROVE, or at most four things left.
6. Small last things may be fixed without another round. Write "fixed, not reviewed" beside them in the handoff.

## What they have said so far

See the end of [HANDOFF.md](../HANDOFF.md).
