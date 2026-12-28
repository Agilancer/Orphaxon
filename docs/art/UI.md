# What is laid over the picture

The screen belongs to the game. Everything here is small, in a corner, and quiet.

## In play

| | Where | How |
|---|---|---|
| Energy | Top left | A number and a bar in ten pieces. Teal; red for what was just lost. A cell is a small block above the bar |
| Rounds | Under it | A shell and a number. Not shown until he has them |
| Small map | Top right | The room, him, doors, saves |
| Boss | Bottom, middle | Name, a thin red bar with a mark at each turn. The Heir's has two |
| A line of words | Top, middle, at y 66 | One at a time. A gold stroke at its left. Never low down: on a phone the thumbs are there. It waits for a place name to go first |
| Place name | High in the middle, once, on first arrival | Gold, fades in two seconds |

At a quarter of his strength the number turns red and his breath can be heard. No flashing screen edge.

## Letters

One face, five pixels wide, drawn in `game/src/ui.js`, with a dark edge. Sizes are whole multiples. Sentence case. Gold for what matters,
pale violet for the rest. On a phone everything is one size bigger.

## Colour

Panels are `#1a1030` with a violet line. Gold is chosen, teal is his health, red is what he has lost, and a boss's health. Nothing else.

## The map

The most used screen in the game. It has to answer three questions: where am I, where have I not been, and what stopped me.

- Shows rooms he has walked through, in the area's colour. A map room fills in the outline of the rest in grey.
- **Marks each lock he has met with its sign,** the same one as on the wall. When he gains what opens it, those marks light up, once.
- Marks finds he has seen and not reached.
- Eight pins of his own.
- No line to the next goal, ever.
- One piece of help beyond that. After ten minutes with no new room, find or dead boss, a lamp comes on on the map at the nearest place where there is one. It says where and never why. It can
  be turned off.

Built: rooms, doors, saves, him, finds not taken. **To make:** the rest.

## When he finds something

Everything stops. The room goes dark but for the thing and him. A card gives its name, one line on what it is, and which button. Four
seconds. Then the way out makes him use it.

## Menus

Go on, map, settings, leave. Settings: sound, music, shake, blood, hold or press to aim, buttons. *Shake, blood, aim and buttons are to
make.*

## Words

See the style guide, part 7. *Not yet*, when he dies. *Restored. If you fall, you wake here*, at a save.

## On a phone

Left thumb makes a stick wherever it lands. Right thumb has jump, fire, slide, blade, and rounds. No button is less than 44 px across
on glass. Nothing important is under a thumb. `phone.mjs` checks it.
