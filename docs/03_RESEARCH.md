# What was read, and what it changed

Twenty-nine sources were opened and read before the world was drawn. This page says how much of each was read, because a list
that hides that is worth nothing. "Whole" means all of it. "Part" says which part. Nothing here is quoted; it is what we took.

## 1. The rules that came out of it

Numbers in brackets point to the list below. A rule with a **✔** is checked by `design/solve.mjs` every time it runs.

1. **Design what he does first, then the place he does it in.** The order of keys and locks is one drawing and the map is
   another. Make the first, then fold it into the second. [4, 8]
2. **Show the lock before the key.** A thing you could not pass is a goal; a key with no lock in mind is only an item. [4, 10, 23]
3. **A key opens many locks, and is good for something else too.** ✔ each of the twelve is used in at least three areas, and each
   changes a fight. [4, 10, 18, 23]
4. **Coming back has to change what the room means.** Backtracking works when the old room is read again with new eyes. It fails
   when it is a corridor walked twice. [1, 14]
5. **Prove it can be finished, and that nobody can be stuck.** ✔ from every state a player can reach. [5, 7]
6. **Three things make finding your way hard: where to go, how to get there, and doing it.** Never turn all three up in one
   place. A hard climb goes to somewhere obvious. A puzzle of where to go has easy jumps. [3]
7. **Bosses sit at the ends of branches, saves sit near the hubs.** ✔ distance from every room to a save. Nobody should repeat
   more than about seven screens after dying, which is why boss doors are retry points. [2, 19]
8. **Each area teaches one thing about finding your way,** and only that. [21]
9. **Teach with the room.** A safe place to try, a place where failing costs little, then a place where it does not. [16, 17]
10. **The map shows where you have been, not where to go.** A line drawn to the next goal stops people learning the place. [13]
11. **Do not lead by the nose with doors that shut behind you.** The commonest complaint about Dread is that its world is quietly
    a corridor, because its lifts and one-way drops carry you to the next thing. Ours has seven drops before the end that
    cannot be climbed at once. Four can be climbed later with a jump. The other three lead round to a way back. [24, 25, 26]
12. **Let the route branch early and stay branched.** ✔ after the third boss there are, on average, between two and four to choose
    from until the last two. [1, 3]
13. **A hunter works because the rules are plain:** where it hunts, how you know, how you get away. [24]
14. **One creature that is a dread is worth ten that are targets.** Give the player both and know which is which. [15]
15. **A number that goes down is a story.** Metroid II counts what is left, and the acid falls as you kill. Our ten roots let go
    one at a time, in view. [27]
16. **A fight has a shape:** a build-up, a first look, a plain phase, a turn, a last push, and time to feel it afterwards. [20]
17. **Some secrets should be knowledge.** A few finds can be had from the first minute by someone who knows how. [11]
18. **Guide softly:** light, a sound, a creature that goes the right way. Words last. [12, 16]

Rule 1's warning in practice: thirteen of fourteen testers in [1] felt the return visits were worth it, yet only seven of the
fourteen could tell the main way from the optional one. So our main doors and our optional ones must **look** different. Main doors
are lit from above. Optional ones never are.

## 2. The list

### Papers, theses and journals

| | Source | Read |
|---|---|---|
| 1 | Tang and Shi, 2026. *Designing Multi-Mode Player Abilities to Enhance Backtracking in Metroidvania Levels.* MSc thesis, Chalmers. [link](https://odr.chalmers.se/server/api/core/bitstreams/8525149d-438e-4256-aa12-6ef74f4c45ae/content) | Part: findings and conclusion |
| 2 | Bao and others, 2026. *Functional node layout in Metroidvania game worlds.* PLOS ONE 21(7). [link](https://journals.plos.org/plosone/article?id=10.1371%2Fjournal.pone.0354705) | Part: first half. Its numbers were not checked |
| 3 | Hoek and Zagal, 2025. *Analyzing the Challenge of Navigation through the Metroid Series.* DiGRA. [link](https://dl.digra.org/index.php/dl/article/view/2448) | A substantial part |
| 4 | Dormans, 2011. *Level Design as Model Transformation.* [link](https://www.pcgworkshop.com/archive/dormans2011design.pdf) | Part: introduction, locks and keys |
| 5 | Cooper and Bazzaz, 2025. *A Constraint-Based Graph Grammar Approach.* CEUR 4090. [link](https://ceur-ws.org/Vol-4090/short5.pdf) | Short paper, most of it |
| 6 | Gutierrez and Schrum, 2020. *Generative Adversarial Network Rooms in Generative Graph Grammar Dungeons for The Legend of Zelda.* arXiv 2001.05065 | Part: the opening |
| 7 | Viana, Pereira and Toledo, 2022. arXiv 2202.09301, on dungeons with barrier missions | Part: introduction, conclusion |
| 8 | Vijayakumar and Mathew, 2024. *On Graph Grammars and Games.* arXiv 2403.07607 | Part: introduction |
| 9 | Gutiérrez Rodríguez, Cotta and Fernández Leiva, 2018. *An Evolutionary Approach to Metroidvania Videogame Design.* [link](https://sci2s.ugr.es/caepia18/proceedings/docs/CAEPIA2018_paper_246.pdf) | Part: first half |
| 10 | Lange-Nielsen, 2011. *The Power-up Experience.* DiGRA. [link](https://dl.digra.org/index.php/dl/article/download/574/574/571) | A substantial part |
| 11 | Pan and Cheng, 2025. *Understanding the paradox of MetroidBrainias: Animal Well.* DiGRA | Nearly whole |
| 12 | Tempini, 2019. *Guiding with a Soft Touch.* Press Start 5(2). [link](https://press-start.gla.ac.uk/press-start/article/download/129/92/846) | Part: the first section |
| 13 | Khan and Rahman, 2017. *Rethinking the Mini-map.* IJHCI | Part: abstract, introduction, conclusion |
| 14 | Gazzard, 2011. *Unlocking the Gameworld.* Game Studies 11(1). [link](https://gamestudies.org/1101/articles/gazzard_alison) | Whole |
| 15 | Keogh and Jayemanne, 2018. *"Game Over, Man. Game Over".* Arts 7(3), 43 | Part |

### Essays by people who make or study these games

| | Source | Read |
|---|---|---|
| 16 | Bille, 2012. *The Invisible Hand of Super Metroid.* Game Developer | About half in full, the rest in summary |
| 17 | cxong, 2019. A write-up of Khalifa and others, *Level Design Patterns in 2D Games* | Whole. It is a second-hand account of the paper |
| 18 | Bycer, 2017. *The Foundation of Metroidvania Design* | Whole |
| 19 | Yarwood, 2019. *How Blasphemous' level design iterates on the Metroidvania formula* | Whole |
| 20 | Stout, 2010. *Boss Battle Design and Structure* | Whole |
| 21 | Barzan, 2015. *Economy and Thematic Structure: Symphony of the Night* | Whole |
| 22 | Dinh, 2019. *Designing Recompile* | Whole |
| 23 | Strahl, 2015. *Staples of Game Design II: The Key* | Whole |
| 24 | Anthony, 2021. *Examining the EMMI Zones of Metroid Dread* | Whole |
| 25 | Asmiroth, 2022. *Metroid Dread Redux.* Leo's Life | Whole |
| 26 | Schlitter, 2022. *Pixelblog 38: Metroid Study* | Whole |
| 27 | Kalata, 2017. *Metroid II: Return of Samus.* Hardcore Gaming 101 | Whole |

### On grimdark

| | Source | Read |
|---|---|---|
| 28 | *Grimdark.* Wikipedia | Part |
| 29 | Bugler, 2022. An essay on grimdark. Literary Hub | Whole |

**Looked for and not read,** because the site refused, timed out or the file was too large: Arnott's *Mapping Metroid*; *A Framework
for Metroidvania Games*; Stalnaker, 2020; the Uppsala thesis on visual cues; Mark Brown's *Boss Keys* on Dread and Super Metroid,
of which only short summaries were found; the UC Santa Cruz dissertation on Super Metroid. They would be worth getting.

## 3. What comes from each Metroid

This part leans on knowing the games, as well as on the sources above. **We take how a thing works and never how it looks.**
Super Metroid and Dread weigh the same, and more than the rest together.

| Game | What we take | Where it is here | What we leave |
|---|---|---|---|
| **Super Metroid** | A quiet landing in the rain with nothing to fight. The ship as home. Rooms that teach with no words. A world stacked in depth around shafts. Items that turn up in rooms you thought were finished | The Pad, the Queue, the Long Drop as the spine, the empty walk before every boss | Its slow, floaty fall; hidden blocks with no sign at all |
| **Metroid Dread** | How fast and close he moves. The counter. Areas threaded through each other by many short links. The hunter with marked zones. Bosses who are learned, and are fair | The movement; the Heir in four marked zones; 21 doors that cross between areas | Being carried to the next item. Hunt zones that all look alike |
| **Metroid II** | A count of what is left, and a world that opens as it falls | The ten roots at the Collar | Sameness from room to room |
| **Metroid** (NES) | Being nowhere, alone, with no help. Black space that is allowed to be black | The Tamar before the power is on; the Stump | Repeated rooms; starting at thirty energy |
| **Metroid Fusion** | Something with your own face, that you cannot fight yet. An area that changes after you leave it | The Heir; the Loom, which mends | Being told where to go by a computer |
| **Zero Mission** | An early game that flows, and shortcuts left in for people who are good | The two-door choice at First Landing; finds that skilled players take early | The last act without weapons |
