# The prompt this was built from

Kept word for word, as the owner typed it. If a document here and this page disagree, this page wins.

> Connect to the Orphaxon repo.  Build out a style guide for the game and art/style directive for every aspect of the game, player/enemy assets, environmental assets, environmental effects, environmental layout, etc.  I want this game to be big, but not too big like Vesperwrithe.  Just the right amount of game to make it seem long but not too long.  Make sure it has classic metroid/metroidvania non-linear level layouts, where there are areas you have to backtrack to and use Double Jump or High Jump boots to reach.  Go on the internet and read 20 scholorly articles/journals/essays on how to make metroid style/metroidvania games before starting work on this.  I want there to be 12 bosses total in the game, each with their own unique area and enviroments that are unique to this alien world.  Get inspiration from the SNES Metroid game, the original Gameboy Metroid 2, Metroid on the NES, Metroid Fusion on the GBA, Metroid Zero Mission, and the absolute most inspiration from Metroid Dread, especially the level/world layout.  Make sure to go look at the vesperwrithe repo and look at the art directive layout there, and steal the critics from there.  Make sure all the documentation is well laid out, and give me all the .md files I'd need to give to another version of claude to continue building this game out.  Make sure to rebuild the space ship, have it facing the camera like Super Metroid's ship does.  Super Metroid should be the equal to Metroid Dread as inspiration as well.  Make everything unique to this game.  I want the game to be a bit gloomier and grimdark, but still have that metroid vibe.  This is a futuristic Sci-Fi game, but it's still technically in the velscour universe (make sure there's lots of blood and gibs when killing guys).  Keep the overall color scheme and what not of the main character, just make him look significantly cooler and make sure he, and everything else that's already been created, fit the new grim-dark metroid style guides.  Be sure to research what grimdark means as well.  NOT WARHAMMER LIKE.  DO NOT MAKE IT LOOK WARHAMMER RELATED AT ALL.  Start by drawing out a rough map of the world and the different areas, what items will be picked up where, where specific items are needed to backtrack and access new areas in the non-linear gameplay/map style.  Show me the map, make sure it's on the repo, along with all the documentation.  Make sure it's documented that all tools used to make the game be copied to the repo as well with documentation on how to use said tools.  Make sure this initial prompt is saved somewhere on the repo.  Let me know if you have any questions.

## Said since

2026-12-27, about building the game:

> When you go to build out the game, start by doing a full single pass on every area with just 1 quick critic iteration fixing major issues before going on to the next.

> Be sure to leave notes on things that didn't get fixed for each area so you can come back and fix them later on.

> But hurry and go quickly as to use the least amount of compute possible while still building out a fun a playable game at this point.

## Where each part of it went

| Asked for | Where it is |
|---|---|
| Style guide | [04_STYLE_GUIDE.md](04_STYLE_GUIDE.md) |
| A directive for every aspect of the game | [art/](art/), one file to an aspect |
| Big, but not Vesperwrithe | [01_VISION.md](01_VISION.md), with the count |
| Non-linear, backtracking, high jump and double jump | [world/ITEMS_AND_LOCKS.md](world/ITEMS_AND_LOCKS.md), proved by `design/solve.mjs` |
| Twenty articles read first | [03_RESEARCH.md](03_RESEARCH.md), with how much of each was read |
| Twelve bosses, twelve areas | [art/BOSSES.md](art/BOSSES.md), [world/AREAS.md](world/AREAS.md) |
| What came from each Metroid | [03_RESEARCH.md](03_RESEARCH.md), part 3 |
| The critics from Vesperwrithe | [CRITICS.md](CRITICS.md) |
| The ship, facing the camera | [art/SHIP.md](art/SHIP.md); built, in the game |
| What grimdark means, and no Warhammer | [02_GRIMDARK.md](02_GRIMDARK.md) |
| The hero in his own colours, much cooler | [art/HERO.md](art/HERO.md); built, in the game |
| Blood and gibs | [art/GORE.md](art/GORE.md); built, in the game |
| The map | [world/map.png](world/map.png), [world/route.png](world/route.png), [world/keys.png](world/keys.png) |
| Tools copied in and explained | [TOOLS.md](TOOLS.md) |
| Files for the next Claude | [../CLAUDE.md](../CLAUDE.md) and [../HANDOFF.md](../HANDOFF.md) |
