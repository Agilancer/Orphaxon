# Orphaxon, the browser game

Five rooms, five foes and a hero, drawn in 2D and run by an engine written for this game. No Godot, no libraries, no
build step, no downloaded art or sound.

Play it: `node tools/serve.mjs`, then open http://localhost:8123. Any static web host will also do: it needs
`index.html`, `src/` and `assets/`.

| | Keyboard | Gamepad |
|---|---|---|
| Run and aim | Arrows or WASD | Stick |
| Jump | Space, K, Z | A |
| Fire, hold to charge | J, X | X, right bumper |
| Slide, air dash | L, C, Shift | B, right trigger |
| Blade, counter | U, F | Y |
| Missile | I, V | Left bumper |
| Stand and aim | Q | Left trigger |
| Map, pause | M, Esc | View, Menu |

On a phone, hold it sideways: the left thumb runs and aims, the right has the buttons.

## The rest

How the code is laid out is in [../docs/CODE.md](../docs/CODE.md). Every tool, and every check, is in [../docs/TOOLS.md](../docs/TOOLS.md). How it should look is in
[../docs/04_STYLE_GUIDE.md](../docs/04_STYLE_GUIDE.md).

```
node game/tools/check.mjs      every check, from the top of the repository
```
