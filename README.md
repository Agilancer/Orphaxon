# Orphaxon

A 2D action game in a browser, after Super Metroid and Metroid Dread. A pilot goes back down a dead mine to find the people he promised to come back for. The engine, the art
and the sound were all written for it. There is nothing to install and no build step.

**Play it:** https://agilancer.github.io/Orphaxon/. On a phone, hold it sideways. There is a lot of blood.

![He lands](docs/pictures/berth.png)

**On your own machine,** with Node:

```
node game/tools/serve.mjs
```

then open http://localhost:8123. The controls are in [game/README.md](game/README.md).

## How far along it is

Five rooms, four foes and a rival can be played now. The full game is planned: twelve areas, twelve bosses, 143 rooms. The plan is drawn, and proved by a program that it can be finished.

[![The planned world](docs/world/map.png)](docs/world/WORLD.md)

## What is where

| | |
|---|---|
| [HANDOFF.md](HANDOFF.md) | Where it stands, and what comes next |
| [CLAUDE.md](CLAUDE.md) | The way in for whoever builds the next part, and the list of all the documents |
| `docs/` | The style guide, the directives, the world, the research, the tools |
| `design/` | The world as data, the program that proves it, and the one that draws it |
| `game/` | The game, what paints it, and its checks |
| `story/` | What happened at the mine |
| `docs/tripo/` | Prompts from an earlier 3D version. Not used |
| `play/` | Sends the old address on to the game |

The 3D version, made in Godot, is in this repository's history up to `20c844f`.
