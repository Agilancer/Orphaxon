# Blood and gibs

**Built.** `game/src/gore.js` runs it, `game/art/gore.mjs` paints it. Pictures: [../pictures/gore.png](../pictures/gore.png).

The owner asked for lots of it. So: nothing in this game just disappears. It comes apart, the parts land, and what it leaves stays.

## What it is for

Three things, in this order. It tells the player the shot landed. It makes a kill feel like one. And when he comes back, the
room remembers: the last eight rooms he was in keep their stains.

## How it works

| | What happens |
|---|---|
| **A hit** | 5 to 26 drops, thrown the way the shot was going. A heavy hit throws some back at him as well, and often marks the wall |
| **A kill** | The body breaks into 5 px squares of its own picture; 9 to 11 gibs come out of a small foe; 54 drops of blood; a splash on the wall behind |
| **A boss dying** | It bleeds all through its death, gives 12 or so gibs when it drops and about 30 more at the end, and leaves up to four splashes |
| **He is hurt** | He bleeds red, more for a harder hit |
| **Gibs** | Turn in the air in eight steps, trail blood, bounce, slide, leave a mark where they land. Once still, they go two steps darker (`gibd_`), so a floor of them does not hide the next foe. They lie there until he leaves the room |
| **Stains** | Spread along a floor, run down a wall. They stay when he leaves and comes back. After eight more rooms the oldest is wiped |
| **Splashes** | Only where something is behind to catch them. Never on open sky |

## Kinds of gib

`meat`, `bone`, `rib`, `gut`, `shell`, `wing`, `plate`. Eight angles each. What a creature gives is in `MEAT` at the top of
`src/gore.js`:

```
gnawl: [11, ['meat', 'shell', 'gut', 'shell', 'bone', 'meat'], 4.4, 1]
        how many, what, in turn                                how hard  splashes on the wall
```

**To make:** `cloth`, `ice` (breaks when it lands), `glass`, `thread`, `helmet`, `hand` (opens when it lands), `fat`.

## Colour

Everything bleeds the same red. A thing may be teal or violet outside, and it is red in the middle. The acid flash of a Gnawl and the pink of a
Lumen are its insides burning, and go in half a second. The blood is what is left.

In the air, blood and gibs are bright (`blood` 2 to 4). When it lands it is dark (1 to 2), with a black edge (0). Dark, it does not fight with the floor.

## By area

| | |
|---|---|
| The Quiet | Blood freezes where it lands, and steams first. Frozen parts break |
| Low Water, underwater | It hangs in a cloud and drifts. Gibs sink slowly |
| The Works | It smokes on hot floors and goes brown |
| The Glare | On white stone. It is the reddest thing in the game |
| The Loom | It runs along the thread |
| The Stump | There is none, until his own |

## Limits

- **The queue is never gibbed.** Shots pass over the dead. The people are not a source of fun.
- No gore on anything that is not an enemy, a boss or him.
- At most 640 drops, 110 gibs. A phone has to run it. Old ones go first.
- An option in the pause menu to turn gibs and stains off. *To make.*

## Checking it

`node game/tools/film.mjs out.png works 90 32 --bot --skip=200` and look at the floor. Can you still see where to stand? Can you still see
the shot coming at you? If not, there is too much, and it goes down.
