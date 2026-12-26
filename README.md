# Orphaxon

A 2D action game after Metroid that runs in a browser: five rooms, five enemies, two bosses among them and a rival who moves the way you do. The engine, the art and the sound were all written for it. There is nothing to install and no build step.

**Play it:** https://agilancer.github.io/Orphaxon/. On a phone, hold it sideways.

**On your own machine**, with Node:

```
node game/tools/serve.mjs
```

then open http://localhost:8123.

The controls, how it is made and how to check it are in [game/README.md](game/README.md).

| | |
|---|---|
| `game/` | the game, the scripts that paint it, and its checks |
| `play/` | sends the old address on to the new game |
| `story/` | the story and script written for the earlier 3D game |
| `docs/tripo/` | the prompts behind that game's models |

The earlier game, in 3D and made in Godot, is in this repository's history: its last commit is `20c844f`.
