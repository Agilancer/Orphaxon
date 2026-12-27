# Sound and music

All made in code, in `game/src/audio.js`. No recordings, and nothing downloaded.

## What it should be like

Empty places have a sound. The mine hums. Music is mostly one low note with something small and human a long way above it. When it is
time to fight, a pulse comes in **under** what was already there.

**Leave holes.** A third of any track is almost nothing. Super Metroid is quiet more often than people remember.

## By area

| | Floor of it | Over that | In a fight |
|---|---|---|---|
| Berth Nine | Wind, low | Four slow notes, falling. They are his | Pulse, once in two seconds |
| Long Drop | Cable under load, lower with every landing | The same four, slower | |
| The Lung | **One breath, eight seconds** | Held notes that swell with it | The breath gets shorter |
| The Works | A press, on four | Iron struck, not in tune | The press speeds up |
| The Tamar | Hull settling | A knock, and an answer | The answer comes first |
| The Quiet | **Nothing.** His breath | Nothing | Only the thing itself |
| Low Water | Drip, slap | A tune someone sang in the shower, two notes missing | It goes under water |
| The Rendery | Belt | Tubes humming, slightly apart | Belt, faster |
| The Glare | A thin high ring | Nothing in the shade | The ring drops |
| The Loom | Shuttle | A lullaby shape, played by something that has not understood it | It keeps up with him |
| The Creche | Forty hearts | His four notes, played back wrong | They all come together |
| The Stump | Nothing at all | Nothing | Every one of the above |

**His four notes** are the game's tune, and turn up whole just once, at the end, on the pad. Low Water and the Loom each have a scrap of someone else's, with notes missing. Nothing else has a tune.

## Things that must be heard

1. **Every gather has a sound,** and each foe's is its own. Play with your eyes shut and you should know what is about to happen, and from
   which side.
2. A hit on flesh is wet and short. On plate it rings. If it rings, it did nothing.
3. A kill is a crack, then a wet fall, then small landings. Big things keep landing for a while.
4. The counter is the loudest thing he can do.
5. A root letting go: one very low note, felt more than heard, then dust. Ten times in the game.
6. A save: a chair, a breath out.

## Never

Choirs. Latin. An organ. Church bells. Big drums under a brass section. Guitars. A jingle for finding things: use one chord, and hold it.

## Rules

Nothing louder than 0.9 with everything playing; `live.mjs` measures. Every sound has a place (left to right). Music drops by a third when
someone breathes in to attack. A sound that can come often has at least three shapes, chosen in turn.
