// The world of Orphaxon as data: twelve areas, their rooms, doors, locks and finds.
// One cell is one screen (640x360, 40x22.5 tiles). x runs right, y runs down.
// design/solve.mjs proves this can be finished; design/map.mjs draws it. Change it here and nowhere else.

export const AREAS = {}, ROOMS = {}, DOORS = [], FINDS = [];
let A = null;
const area = (id, o) => { A = id; AREAS[id] = { id, rooms: [], ...o }; };
const room = (id, name, x, y, w, h, what, o = {}) => { ROOMS[id] = { id, area: A, name, x, y, w, h, what, ...o }; AREAS[A].rooms.push(id); };
// need: what it takes to go from a to b. back: what it takes to come from b to a (the same, unless given).
const door = (a, b, need = '', o = {}) => DOORS.push({ a, b, need, back: o.back ?? need, note: o.note || '', at: o.at, hidden: o.hidden || 0 });
// hidden: nothing shows that it is there until the Echo is used, or he is curious. A door can be hidden too.
const find = (id, where, need = '', note = '', o = {}) => FINDS.push({ id, where, need, note, hidden: o.hidden || 0 }), HID = { hidden: 1 };

// ---------------------------------------------------------------- what he can carry
// lock: the look of the thing it opens, always the same wherever it is met. uses: what else it is for.
export const KEYS = {
  rounds:    { name: 'Marrow Rounds',   lock: 'a red skin over a door, or cracked bone', uses: 'the heavy shot: breaks plate, opens a boss that is braced' },
  unstring:  { name: 'Unstring',        lock: 'a hairline with light in it, one tile high', uses: 'he lets go of his shape and goes through as the cord: gets under, gets out of a hold, rides the Nerve Line' },
  greaves:   { name: 'Spring Greaves',  lock: 'a ledge of 7 or 8 tiles', uses: 'the high jump: over a charge, up to a weak point' },
  coils:     { name: 'Reactor Coils',   lock: 'a ledge of 7 or 8 tiles, or a bare shaft', uses: 'the second jump and the wall kick: stays off the floor' },
  lining:    { name: 'Cinder Lining',   lock: 'air that shakes with heat, or smokes with cold', uses: 'takes a third off fire and frost. It holds heat: a minute and a half of it in the cold, filled again at anything hot, and it melts a door of ice in one touch' },
  lash:      { name: 'Cord Lash',       lock: 'a gold ganglion over a gap', uses: 'the cord thrown: swings, pulls shields off, drags the small ones onto the blade' },
  lance:     { name: 'Lance',           lock: 'an eye behind plate or glass', uses: 'the cannon goes through things: walls, shields, one body into the next' },
  stillshot: { name: 'Stillshot',       lock: 'a fall of water, blood or thread', uses: 'stops a thing dead for five seconds: a step to stand on, and it breaks when cut' },
  ballast:   { name: 'Ballast',         lock: 'deep fluid', uses: 'he walks on the bottom as if it were air; heavier landings' },
  clot:      { name: 'Clot',            lock: 'a brown scab in a floor or wall', uses: 'dropped while unstrung, it swells and bursts' },
  overrun:   { name: 'Overrun',         lock: 'a wall marked with three worn arrows', uses: 'a run that does not stop: through walls, over floors that fall, through anything soft. When he pulls up, the run goes on standing where he left it, for four seconds, as a picture of him. Stepping back into it throws him the way he is moving' },
  shear:     { name: 'Shear',           lock: 'a knot of nerve as thick as a man', uses: 'the second jump becomes a wheel of blades' },
};
export const EXTRAS = { echo: { name: 'Echo', uses: 'a pulse that shows hollow stone and hidden doors for three seconds' }, twin: { name: 'The Other End', uses: 'the cut cord joined again: everything he has, at once, until the end' } };
// locks that are made of others
// torn: the plug in the Drop, passed as a cord until Plumb dies and its line pulls the plug out
export const WORDS = { ledge: 'greaves|coils', tall: 'greaves&coils', torn: 'unstring|boss:plumb' };
export const ROOTS_NEEDED = 8; // of ten: any two may be left alive

export const BOSSES = {
  threnody: { name: 'Threnody',   room: 'L7',  root: 1, gives: 'unstring',  line: 'It has kept the Lung a long time.', arena: [48, 22, 'the west end; the rest is the high grass he walks through first', 0] },
  haulback: { name: 'Haulback',   room: 'W7',  root: 1, gives: 'lining',    line: 'Nobody told it the shift ended.', arena: [44, 22, 'the yard between two walls it can hit; east of it, two empty screens of gate', 40] },
  magpie:   { name: 'Magpie',     room: 'B6',  root: 1, gives: 'lash',      line: 'It took the part you need to leave.', arena: [52, 40, 'the bowl; the rest is rim', 64] },
  plumb:    { name: 'Plumb',      room: 'D5',  root: 1, gives: 'coils',     line: 'They lowered it to find the bottom.', arena: [36, 64, 'a well 36 wide with rock on both sides of it; it narrows to a shaft 5 wide at the bottom', 22] },
  manifest: { name: 'Manifest',   room: 'T8',  root: 1, gives: 'roll',     line: 'Everyone aboard is accounted for.', arena: [48, 40, 'the far end of the hold: three bays of 16', 100] },
  numb:     { name: 'Numb',       room: 'Q7',  root: 1, gives: 'stillshot', line: 'It stopped feeling it years ago.', arena: [60, 30, 'the ice in front of the wall, with three blocks of it standing', 40] },
  undertow: { name: 'Undertow',   room: 'S6',  root: 1, gives: 'ballast',   line: 'The water was never the trouble.', arena: [120, 40, 'four roofs over 120 tiles; it is 100 long', 60] },
  glut:     { name: 'Glut',       room: 'R8',  root: 1, gives: 'clot',      line: 'It has been fed every day for eleven years.', arena: [48, 30, 'the belt; it fills the 24 tiles west of this, and comes out into it', 24] },
  afterimage: { name: 'Afterimage', room: 'G7', root: 1, gives: 'overrun',  line: 'It is where you were.', arena: [40, 22, 'one screen exactly, so both of them are always seen; then two and a half screens of bare floor to the wall', 60] },
  selvedge: { name: 'Selvedge',   room: 'N5',  root: 1, gives: 'shear',     line: 'It only wants to put you back together.', arena: [52, 40, 'the web; 36 after it pulls the room in', 90] },
  heir:     { name: 'The Heir',   room: 'C9',  root: 0, gives: 'twin',      line: 'They made another one of you.', arena: [48, 40, 'the nursery floor and two galleries', 70] },
  orphan:   { name: 'The Orphan', room: 'O5',  root: 0, gives: 'end',       line: 'It has been holding on for someone.', arena: [38, 22, 'white, with no edge that can be seen; one screen, held still. The rest is the walk up to it', 121] },
};

// The way a first game is expected to go. It is one of many; solve.mjs checks that it works.
export const ROUTE = [['First light', ['rounds']], ['Two doors', ['greaves', 'boss:threnody']], ['Back up', ['boss:magpie', 'boss:haulback', 'boss:plumb']], ['The world opens', ['echo', 'boss:manifest', 'lance', 'boss:numb', 'boss:undertow']], ['The far rooms', ['boss:glut', 'boss:afterimage', 'boss:selvedge']], ['The end of the line', ['boss:heir', 'boss:orphan']]];

// ================================================================ 1. BERTH NINE
area('berth', { n: 1, name: 'Berth Nine', col: '#7d6a9c', boss: 'magpie', idea: 'You are shown what you cannot reach.' });
room('B1', 'The Pad', 21, 2, 3, 3, 'The ship, facing you. It is where he saves, heals and ends. She comes down past the nest, close enough to see something look up; then it is out of sight, straight overhead.', { save: 1, start: 1, hub: 1 });
room('B2', 'The Apron', 24, 2, 3, 3, 'Flat and open under a crane arm too high to reach. One crawler alone. Teaches the shot on something slow.');
room('B3', 'Lift Head', 24, 5, 4, 1, 'A long low gallery under the apron, and a cage at the end of it. It goes down and does not come back up. The one way out until he can jump.');
room('B4', 'Gantry Foot', 27, 1, 1, 4, 'A tower climbed from ledges just too far apart. He will try it, fail, and remember it.');
room('B5', 'Gantry Walk', 24, 1, 3, 1, 'Back over his own start, along the crane arm, with stolen metal hung off it.');
room('B6', "Magpie's Nest", 20, 0, 4, 2, 'Magpie. A nest of hull plate, built over the pad so it could watch who lands.', { boss: 'magpie' });
room('B7', 'The Queue', 17, 4, 4, 1, 'Numbers painted on the floor, and the people still on them. Nothing here fights. He has to walk through.', { quiet: 1 });
room('B8', 'Dispatch', 17, 3, 1, 1, 'The list of names, and the map.', { map: 1 });
room('B9', 'West Cut', 14, 3, 3, 2, 'Frost creeps in at the left edge. A ledge too high, with cold light behind it.');
room('B10', 'East Apron', 28, 4, 3, 1, 'Wreckage gets bigger the further he goes. The first pack of three.');
room('B11', 'The Ravine', 31, 3, 3, 3, 'The Tamar lies across the far side, whole and dark. Gold knots hang over the gap, and he has nothing to throw.');
room('B12', 'Under the Pad', 21, 5, 3, 1, 'Below the landing plate: a crawl, the ship ticking overhead, somebody who hid here.', { line: 1, save: 1 });
door('B1', 'B2', '', { at: 4 }); door('B1', 'B7', '', { at: 4 }); door('B4', 'B3', '', { at: 27, note: 'a hatch at the foot of the tower, so he has seen the tower first' }); door('B2', 'B4', '', { at: 4 }); door('B5', 'B2', '', { back: 'none', at: 25, note: 'he falls off the arm, and lands where he began' }); door('B4', 'B5', 'ledge', { back: '', note: 'the tower' }); door('B5', 'B6', '', { note: 'boss door' }); door('B6', 'B1', 'lash', { at: 22, note: 'down through the hole it tore, from knot to knot' });
door('B7', 'B8'); door('B7', 'B9'); door('B4', 'B10'); door('B10', 'B11'); door('B3', 'B12', 'unstring');
find('cell', 'B12'); find('pack', 'B10', 'unstring', 'inside a fallen pipe'); find('pack', 'B9', 'rounds', 'behind cracked bone by the frost'); find('tin', 'B7'); find('tin', 'B11', 'overrun', 'far lip, after a run across the falling span');

// ================================================================ 2. THE LONG DROP
area('drop', { n: 2, name: 'The Long Drop', col: '#5b7090', boss: 'plumb', idea: 'You fall it first and climb it later.' });
room('D1', 'Drop Head', 23, 6, 2, 3, 'The cage gives way and he goes down past doors he can see and cannot stop at.');
room('D2', 'First Landing', 23, 9, 2, 3, 'The first choice: a door that breathes on the left, a red door on the right.', { hub: 1 });
room('D3', 'The Choke', 23, 12, 2, 1, 'The shaft is plugged with nerve, wall to wall. Light shows through one crack. It comes out when Plumb does.');
room('D4', 'Second Landing', 23, 13, 2, 4, 'Cages on chains, some still full. Below, a stretch with no footing at all.', { hub: 1 });
room('D5', 'The Weight', 25, 12, 2, 3, 'Plumb. A well with a thing on a line in it, and the line keeps paying out.', { boss: 'plumb' });
room('D6', 'Third Landing', 23, 17, 2, 4, 'Wet from the left, white from the right. Three areas meet here.', { hub: 1 });
room('D7', 'The Collar', 23, 21, 2, 2, 'Ten roots close over the way down, and run on to the ward door below. They let go one at a time as their bosses die.');
room('D8', 'Last Landing', 23, 23, 2, 4, 'No lamps. The nerve is lit from inside now, and it is warm.', { hub: 1 });
room('D9', 'Winch House', 25, 7, 1, 1, 'A chair, a kettle, a door that locks.', { save: 1 });
room('D10', 'Survey', 22, 7, 1, 1, 'A section of the whole mine drawn on one long sheet. The bottom is blank.', { map: 1 });
room('D11', 'Counterweight', 25, 17, 1, 4, 'The second shaft. A slab the size of a house goes up as he goes down.');
room('D13', 'Lamp Room', 22, 20, 1, 1, 'Two hundred and twelve lamps on hooks, each with a name. One is still lit.', { save: 1, line: 1 });
room('D12', 'Cage Nine', 21, 6, 2, 1, 'A cage stopped between floors with its gate shut from the inside.');
door('B3', 'D1', '', { back: 'ledge', note: 'the cage falls; no way back up without a jump' }); door('D1', 'D2'); door('D1', 'D9'); door('D1', 'D10'); door('D1', 'D12', 'lance', { back: '', note: 'the catch is an eye behind plate' });
door('D2', 'D3', 'torn'); door('D3', 'D4', 'torn'); door('D4', 'D5', '', { back: 'coils', note: 'boss door, over the well; the way back is a bare shaft' }); door('D4', 'D6', '', { back: 'coils', note: 'a bare drop; wall kicks to come back' }); door('D6', 'D7'); door('D6', 'D11'); door('D7', 'D8', 'roots', { back: '', note: 'the roots lean down: they let him up and not down' }); door('D6', 'D13', '', { at: 20 });
find('cell', 'D12'); find('pack', 'D4', 'tall', 'on top of the highest cage'); find('pack', 'D11', 'overrun', 'a kept run, let go straight up from the top of the slab'); find('pack', 'D2', 'shear', 'behind a knot beside the first door he ever chose'); find('tin', 'D3'); find('tin', 'D8', 'clot', 'behind a scab nobody would notice', HID); find('cell', 'D10', '', 'above the one roof plate with no dust on it', HID);

// ================================================================ 3. THE LUNG
area('lung', { n: 3, name: 'The Lung', col: '#5c8a48', boss: 'threnody', idea: 'It breathes, and everything in it moves with the breath.' });
room('L1', 'Breathing Door', 20, 10, 3, 1, 'Air goes in past him, stops, and comes out warm. The grass shows which.');
room('L2', 'The Garden', 16, 9, 4, 2, 'The caps lift on the breath in and sink on the breath out. One Lumen, high up, alone.', { hub: 1 });
room('L3', 'The Stem', 15, 9, 1, 6, 'The upright. Every room here opens off it.', { hub: 1, hunt: 1 });
room('L4', 'Spore Loft', 12, 9, 3, 1, 'Pale dust that coughs when it is stepped on. Crawlers above and below at once.');
room('L5', 'The Aid Post', 10, 9, 2, 2, 'The Marrow Rounds, in a hand that has to be opened. The door out is red.');
room('L6', 'Gill Hall', 16, 11, 4, 1, 'Curtains of gill to push through. Something stands behind the fourth.', { hunt: 1 });
room('L7', "Threnody's Bower", 11, 12, 4, 2, 'Threnody. Tall caps, high grass, and a long quiet before it unfolds.', { boss: 'threnody' });
room('L8', 'Dry Cupboard', 20, 11, 1, 1, 'The only dry room. Somebody lived in it for a while.', { save: 1 });
room('L9', 'The Bellows', 7, 9, 3, 3, 'The room that does the breathing. Ribs open and shut on an eight second count.', { line: 1, save: 1 });
room('L10', 'Drip Stair', 16, 14, 3, 1, 'The garden drains here. Black water at the bottom, with a street in it.', { hunt: 1 });
room('L11', 'Herbarium', 13, 11, 2, 1, 'Pressed leaves with dates on them, then pressed hands. The map.', { map: 1 });
room('L12', 'Root Cellar', 12, 14, 3, 1, 'Everything the garden has eaten, sorted.');
room('L13', 'The Canopy', 16, 8, 4, 1, 'Above the caps, out of the air. A clear view back down the way he came.');
door('D2', 'L1', '', { at: 10 }); door('L1', 'L2'); door('L2', 'L3', '', { at: 10 }); door('L3', 'L4', '', { at: 9 }); door('L4', 'L5', '', { at: 9 }); door('L3', 'L6', '', { at: 11 }); door('L6', 'L8'); door('L3', 'L7', 'rounds', { at: 13, note: 'boss door' }); door('L5', 'L9', 'rounds', { at: 10 }); door('L3', 'L10', '', { at: 14 }); door('L3', 'L11', '', { at: 11 }); door('L3', 'L12', 'unstring', { at: 14 }); door('L2', 'L13', 'tall', { back: '' });
find('rounds', 'L5'); find('cell', 'L13'); find('pack', 'L9', 'lash', 'between two ribs'); find('pack', 'L3', 'shear', 'a knot at the foot of the stem'); find('pack', 'L6', 'stillshot', 'stop the gill curtain half open'); find('tin', 'L12'); find('tin', 'L8', 'rounds', 'a cracked tile behind the stove', HID); door('L7', 'L12', 'unstring', { at: 12, note: 'the crack at the foot of the wall: how he leaves' });

// ================================================================ 4. THE WORKS
area('works', { n: 4, name: 'The Works', col: '#b0592c', boss: 'haulback', idea: 'The machines are still on shift. Learn the count.' });
room('W1', 'Ore Gate', 25, 10, 2, 1, 'Heat comes under the door before he opens it.');
room('W2', 'Casting Floor', 27, 9, 4, 2, 'Presses falling in a row on a slow count, and nothing else, until he has it.', { hub: 1 });
room('W3', 'Ladle Shaft', 31, 8, 1, 6, 'Ladles go up full and come down empty. They will carry him.', { hub: 1 });
room('W4', 'Line Store', 28, 8, 3, 1, 'The Spring Greaves, on the feet of number 201. The floor drops: the only way out is to jump it.');
room('W5', 'Press Line', 27, 11, 4, 1, 'The same presses, faster, with crawlers riding the belt.');
room('W6', 'Shift Bell', 26, 11, 1, 1, 'The bell still rings for a change of shift.', { save: 1 });
room('W7', 'Shift End', 27, 12, 4, 2, 'Haulback. A yard with walls he can make it run into.', { boss: 'haulback' });
room('W8', 'Time Office', 32, 8, 1, 1, 'Cards in a rack. The last column is all one hand.', { map: 1 });
room('W9', 'Hot Side', 32, 10, 4, 1, 'The air shakes. It is seventeen seconds long, and without the Lining he has four.', { heat: 1 });
room('W10', 'Slag Bank', 32, 12, 3, 2, 'A lake of it, and stones that go under when stood on.', { heat: 1 });
room('W11', 'The Flue', 36, 8, 2, 3, 'A chimney with a ship through the top of it.');
room('W12', 'Quench Tank', 32, 9, 3, 1, 'Cold, black, still. Behind it, one lamp somebody kept filling.');
room('W13', 'Tap Hole', 28, 14, 4, 1, 'Where the melt was let out. It ran down and set like glass, and it is still hot.', { heat: 1 });
door('D2', 'W1', 'rounds', { at: 10 }); door('W1', 'W2', '', { at: 10 }); door('W2', 'W3', '', { at: 10 }); door('W3', 'W4', '', { back: 'greaves', at: 8, note: 'the floor drops behind him' }); door('W3', 'W5', '', { at: 11 }); door('W5', 'W6'); door('W3', 'W7', 'unstring', { at: 13, note: 'boss door, through a crack' }); door('W3', 'W8', '', { at: 8 }); door('W3', 'W9', 'lining', { at: 10 }); door('W3', 'W10', 'lining', { at: 12 }); door('W9', 'W11', 'lining', { at: 10 }); door('W9', 'W12', 'unstring', { at: 33 }); door('W7', 'W13', 'lining', { at: 28, note: 'the tap hole Haulback cracked: how he leaves' }); door('W7', 'D5', 'overrun', { at: 13, note: 'the wall it never broke. He does, and it stays broken' }); door('W3', 'W13', 'lining', { back: 'ledge' });
find('greaves', 'W4'); find('cell', 'W12'); find('pack', 'W10', 'lash', 'over the lake'); find('pack', 'W2', 'ledge', 'on the top beam'); find('tin', 'W13'); find('tin', 'W5', 'unstring', 'under the skirt of the belt', HID);

// ================================================================ 5. THE TAMAR
area('tamar', { n: 5, name: 'The Tamar', col: '#7f918c', boss: 'manifest', idea: 'A ship lying twelve degrees over. Kill what hangs in her hold and she rolls the other way.' });
room('T1', 'Torn Lock', 34, 4, 2, 1, 'Every line in the room leans. His lamp is the only light.');
room('T2', 'The Long Gangway', 36, 4, 5, 1, 'A corridor the length of the ship, in ten bays. Loose things slide when he lands.', { hub: 1, dark: 1, hunt: 1 });
room('T3', 'Crew Deck', 36, 2, 3, 2, 'Bunks three high, and the blankets hang away from them. They are made.', { dark: 1, hunt: 1 });
room('T4', "The Mate's Cabin", 35, 3, 1, 1, 'Dry, square, and a letter on the desk with no name on it.', { save: 1 });
room('T5', 'The Bridge', 39, 1, 3, 2, 'Everyone is at their station. The map.', { map: 1, dark: 1, hunt: 1 });
room('T6', 'Cold Stores', 36, 5, 3, 1, 'Racks of eighteen, three deep. The Echo is in the last drawer.', { dark: 1 });
room('T7', 'Engine Well', 41, 3, 1, 4, 'A lift shaft with the lift jammed in it at a slant.', { hub: 1, dark: 1 });
room('T8', 'Hold Four', 42, 3, 4, 2, 'Manifest. A cargo net the width of the hold, with the crew in it.', { boss: 'manifest' });
room('T9', 'Reactor', 42, 5, 3, 2, 'The Lance: the arc cutter off the hull crane. When she rolls, the crane slides off it.');
room('T10', 'Keel Crawl', 37, 6, 4, 1, 'Between the skins of the ship. Someone went this way with a lamp and stopped.');
room('T11', 'Broken Keel', 37, 7, 1, 1, 'A hole, and warm air coming up.');
room('T12', 'Hull Walk', 42, 2, 3, 1, 'Outside, on the plating, in the ash wind. The hatch is under a heap of lockers until she rolls.');
door('B11', 'T1', 'lash', { at: 4 }); door('T1', 'T2'); door('T2', 'T3', '', { at: 37 }); door('T3', 'T4', '', { at: 3 }); door('T3', 'T5', '', { at: 2 }); door('T2', 'T6', '', { at: 37 }); door('T2', 'T7', '', { at: 4 }); door('T7', 'T8', '', { at: 4, note: 'boss door' }); door('T8', 'T9', 'roll', { at: 42 + 2, note: 'a hatch under the cargo, clear when she rolls: how he leaves' }); door('T7', 'T9', 'roll', { at: 5, note: 'the lift is jammed against it until she rolls' }); door('T7', 'T10', 'unstring', { at: 6 }); door('T10', 'T11', '', { at: 37 }); door('T5', 'T12', 'roll', { at: 2 }); door('T6', 'T10', 'unstring', { at: 37, hidden: 1, note: 'a hollow floor: the first thing the Echo shows' }); door('T9', 'R3', 'lance', { at: 44, note: 'cut down through the hull' });
door('T11', 'W11', '', { back: 'coils', note: 'a chimney: a drop, or a climb by kicking' });
find('lance', 'T9'); find('echo', 'T6'); find('cell', 'T12', 'ledge'); find('pack', 'T10', 'clot', 'between the skins', HID); find('pack', 'T7', 'coils', 'top of the well'); find('tin', 'T3'); find('tin', 'T5', 'lance', 'in the chart safe');

// ================================================================ 6. THE QUIET
area('quiet', { n: 6, name: 'The Quiet', col: '#8fb0c6', boss: 'numb', idea: 'Noise wakes it. You can cross most of it without a fight, if you can bear to.' });
room('Q1', 'Frost Line', 11, 3, 3, 1, 'The music thins out and stops. His breath shows.');
room('Q2', 'The Still Field', 7, 2, 4, 2, 'Twenty of them standing in the snow, asleep. Each shot turns some heads.', { hub: 1, cold: 1 });
room('Q3', 'Breath Shaft', 6, 2, 1, 5, 'A shaft hung with ice. Ice falls where he makes a noise.', { hub: 1, cold: 1 });
room('Q4', 'Listening Post', 4, 2, 2, 1, 'Headphones on a chair. The map.', { map: 1 });
room('Q5', 'The Sleepers', 3, 3, 3, 2, 'They lay down in rows, to be out of the way.', { cold: 1 });
room('Q6', 'Black Ice', 7, 5, 3, 1, 'No grip and a long view. Everything that starts moving here keeps moving.', { cold: 1 });
room('Q7', 'The Deaf Ground', 3, 5, 3, 2, 'Numb. It does not hear, it does not hurt, and it is between him and the wall.', { boss: 'numb' });
room('Q8', 'Warm Room', 7, 4, 1, 1, 'A stove, still going. Nobody should have been able to do that.', { save: 1 });
room('Q9', 'Meltwater', 7, 6, 2, 3, 'The one place it thaws. It goes down into green light.', { cold: 1 });
room('Q10', 'The Cairn', 2, 2, 2, 1, 'Stones piled by hand over something, a long time before there was a mine.');
room('Q11', 'Air Mine', 10, 4, 3, 2, 'They cut the air out in blocks and sold it back. The cuts are white and square and go a long way in.', { cold: 1 });
room('Q12', 'East Face', 10, 1, 4, 1, 'Up out of the cold, over the pad. He can see the ship from here.');
door('B9', 'Q1', 'ledge', { back: '', at: 3 }); door('Q1', 'Q2', 'lining', { at: 3 }); door('Q2', 'Q3', '', { at: 3 }); door('Q3', 'Q4', '', { at: 2 }); door('Q3', 'Q5', '', { at: 4 }); door('Q3', 'Q6', '', { at: 5 }); door('Q3', 'Q7', '', { back: 'stillshot', at: 6, note: 'boss door; its last breath freezes a fall across it' }); door('Q7', 'Q5', 'stillshot', { at: 4, note: 'up the fall' }); door('Q3', 'Q8', '', { at: 4 }); door('Q3', 'Q9', '', { at: 6 }); door('Q4', 'Q10', 'tall'); door('Q6', 'Q11', 'overrun', { at: 5 }); door('Q2', 'Q12', 'tall', { back: '', at: 10 });
door('Q9', 'L9', 'stillshot', { at: 8, note: 'stop the fall and climb it, or go down through it' });
find('cell', 'Q10'); find('pack', 'Q11'); find('pack', 'Q6', 'stillshot', 'a sleeper stopped in the air is a step'); find('tin', 'Q5', '', 'under the only bed that is not made', HID); find('tin', 'Q12');

// ================================================================ 7. LOW WATER
area('water', { n: 7, name: 'Low Water', col: '#23797c', boss: 'undertow', idea: 'A drowned street, crossed twice: once over the roofs, once along the bottom.' });
room('S1', 'Stairwell B', 17, 15, 1, 3, 'Family housing. The water starts at the third floor.', { hub: 1, hunt: 1 });
room('S2', 'High Street', 18, 17, 5, 1, 'Shopfronts to the waist in it. The dead stand below, hair up, in line.', { hunt: 1 });
room('S3', 'The Rooftops', 12, 16, 5, 2, 'Roof to roof over black water. Something keeps pace beneath.', { hub: 1, hunt: 1 });
room('S4', 'The Laundry', 16, 15, 1, 1, 'Sheets still on the line.', { save: 1 });
room('S5', 'The Schoolroom', 18, 16, 2, 1, 'A map of the mine in crayon. It is quite accurate, and has one room more than his.', { map: 1 });
room('S6', 'The Basin', 7, 16, 5, 2, 'Undertow. Four roofs of two-floor houses, and fewer each time it turns over.', { boss: 'undertow' });
room('S7', 'The Deep End', 12, 18, 5, 2, 'The street he crossed, from underneath. They turn to look up as he goes by.', { deep: 1, hub: 1 });
room('S8', 'Pump House', 17, 18, 3, 2, 'The pumps were stopped by hand, from inside.', { deep: 1, line: 1, save: 1 });
room('S9', 'The Flats', 8, 18, 4, 2, 'Four flats with the walls out between them and the tables laid.', { deep: 1 });
room('S10', 'The Drain', 13, 20, 2, 3, 'All the water in the place goes down here, and thread comes up.', { deep: 1 });
room('S11', 'Back Stairs', 20, 18, 3, 2, 'The short way back to the shaft.', { deep: 1 });
room('S12', 'Number 14', 5, 17, 2, 1, 'A flat above the waterline with the door nailed from the inside.');
room('S13', 'The Cistern', 15, 20, 4, 2, 'A fall as wide as the room, and a ledge behind it.', { deep: 1 });
door('L10', 'S1', 'lash', { back: '', note: 'a hatch: from above it has to be hooked open with the Lash, from below he pushes it, and it stays open' }); door('S1', 'S2', '', { at: 17 }); door('S2', 'D6'); door('S1', 'S3', '', { at: 16 }); door('S1', 'S4', '', { at: 15 }); door('S1', 'S5', '', { at: 16 }); door('S3', 'S6', '', { at: 17, note: 'boss door' }); door('S6', 'S9', 'ballast', { at: 10, note: 'along the bottom: how he leaves' }); door('S3', 'S7', 'ballast', { at: 14 }); door('S7', 'S8', 'ballast', { at: 19 }); door('S7', 'S9', 'ballast', { at: 19 }); door('S7', 'S10', 'ballast', { at: 14 }); door('S8', 'S11', 'ballast', { at: 19 }); door('S11', 'D6', 'ballast', { at: 19 }); door('S6', 'S12', 'unstring&ballast', { at: 17 }); door('S10', 'S13', 'stillshot', { at: 21 });
find('cell', 'S9'); find('pack', 'S13'); find('pack', 'S3', 'tall', 'on the water tower'); find('tin', 'S12'); find('tin', 'S8', 'lance', 'in the valve wheel', HID);

// ================================================================ 8. THE RENDERY
area('rendery', { n: 8, name: 'The Rendery', col: '#a88a3e', boss: 'glut', idea: 'Everything flows one way, and you are on the belt.' });
room('R1', 'Intake', 38, 10, 2, 1, 'A weighbridge. It weighs him.');
room('R2', 'The Belt', 40, 10, 4, 1, 'It runs left to right, with him: quick in, and a fight to get back out.', { hub: 1 });
room('R3', 'Drain Shaft', 44, 7, 1, 8, 'Fat on the walls. He slides unless he keeps moving.', { hub: 1 });
room('R4', 'Vat Row', 40, 8, 4, 2, 'Lids that lift when they boil. The ones in the last vat are not dead.');
room('R5', 'The Rail', 45, 9, 3, 1, 'Hooks going round on a chain, at the height of a man.');
room('R6', 'Wash House', 45, 11, 1, 1, 'White tile, a drain, cold water. It is the cleanest room in the game.', { save: 1 });
room('R7', 'Weigh Office', 45, 13, 1, 1, 'A ledger of weights. No names.', { map: 1 });
room('R8', 'The Hopper', 40, 12, 4, 2, 'Glut. It fills the far end, and this belt runs right to left, into it.', { boss: 'glut' });
room('R9', 'Settling Tank', 40, 11, 4, 1, 'A tank as long as the belt. The lid is a foot of fat; what does not float is on the bottom.', { deep: 1 });
room('R10', 'The Chute', 44, 15, 2, 2, 'Out with the waste. A long slide toward a white light.');
room('R11', 'Cold Locker', 46, 11, 2, 2, 'Hung, tagged, and turning a little.');
room('R12', 'Bone Store', 38, 11, 2, 2, 'Swept into corners by size.', { line: 1, save: 1 });
door('W11', 'R1', '', { at: 10 }); door('R1', 'R2'); door('R2', 'R3', '', { at: 10 }); door('R3', 'R4', '', { at: 9 }); door('R3', 'R5', 'lash', { at: 9 }); door('R3', 'R6', '', { at: 11 }); door('R3', 'R7', '', { at: 13 }); door('R3', 'R8', '', { at: 13, note: 'boss door' }); door('R8', 'R12', 'clot', { at: 12, note: 'the scab behind it: how he leaves' }); door('R3', 'R9', 'ballast', { at: 11 }); door('R3', 'R10', '', { back: 'none', at: 44, note: 'a slide, one way' }); door('R6', 'R11', 'clot'); door('R1', 'R12', 'unstring', { at: 38 });
find('cell', 'R9'); find('pack', 'R11'); find('pack', 'R4', 'lining', 'in the steam over the last vat'); find('tin', 'R5'); find('tin', 'R12', '', 'behind the wall of ribs', HID);

// ================================================================ 9. THE GLARE
area('glare', { n: 9, name: 'The Glare', col: '#c9ddd2', boss: 'afterimage', idea: 'The one bright place, and the light is what hurts.' });
room('G1', 'Blind Corner', 26, 18, 3, 1, 'It gets lighter until he cannot see. Then his visor closes, and he can.');
room('G2', 'The White Hall', 29, 17, 5, 2, 'Beams stand in it like pillars. Shade is the floor plan.', { hub: 1 });
room('G3', 'Prism Well', 34, 15, 1, 6, 'One beam comes down it. What he turns up here moves the light below.', { hub: 1 });
room('G4', 'Quarry Face', 29, 15, 5, 2, 'Cut blocks, some with somebody inside, all facing the same way.');
room('G5', 'The Shade', 35, 19, 1, 1, 'A tarpaulin, a bucket, a chair with its back to it.', { save: 1 });
room('G6', 'Long Light', 35, 16, 5, 1, 'A beam sweeps the length of it. Move between, or lose skin.');
room('G7', 'The Dark Room', 35, 17, 5, 2, 'Afterimage. The light goes out, and what he did two seconds ago is still there.', { boss: 'afterimage' });
room('G8', 'Lapidary', 35, 15, 1, 1, 'Lenses ground by somebody going blind. The map.', { map: 1 });
room('G9', 'Glass Stair', 40, 15, 4, 3, 'Steps that ring, and break, in that order.');
room('G10', 'The Furnace Glass', 29, 19, 4, 1, 'Where the melt from above went in and stopped, with what it was carrying.');
room('G11', 'The Run', 26, 20, 8, 1, 'Eight screens dead straight, and three worn arrows on the wall at the end.');
room('G12', 'The Lens', 35, 20, 3, 2, 'One perfect eye the size of a room, and something pressed against the other side.');
door('D11', 'G1', '', { at: 18 }); door('G1', 'G2', '', { at: 18 }); door('G2', 'G3', '', { at: 17 }); door('G3', 'G4', '', { at: 16 }); door('G3', 'G5', '', { at: 19 }); door('G3', 'G6', '', { at: 16 }); door('G3', 'G7', 'lash|coils', { at: 18, note: 'boss door, across the open well' }); door('G3', 'G8', '', { at: 15 }); door('G6', 'G9', '', { at: 16 }); door('G7', 'G9', 'overrun', { at: 17, note: 'through the wall: how he leaves' }); door('R10', 'G9', '', { back: 'none', at: 15, note: 'the bottom of the slide' }); door('G2', 'G10', 'clot', { at: 30 }); door('G3', 'G11', '', { at: 20 }); door('G11', 'D11', 'overrun', { at: 20 }); door('G3', 'G12', 'lance', { at: 20 });
door('W13', 'G4', '', { back: 'lining&ledge', at: 31, note: 'down the run of glass; hot, coming back up' });
find('cell', 'G10', 'lining', 'still hot after eleven years'); find('pack', 'G12'); find('pack', 'G9', 'overrun', 'cross before it finishes breaking'); find('tin', 'G4', 'lance', 'inside a block'); find('tin', 'G11', '', 'in the hand of the last one who ran at that wall');

// ================================================================ 10. THE LOOM
area('loom', { n: 10, name: 'The Loom', col: '#b8697c', boss: 'selvedge', idea: 'Cut a thread and something moves a room away. Leave, and it is mended.' });
room('N1', 'The Fall', 20, 22, 3, 1, 'Thread coming down like water, fast enough to take a hand off.');
room('N2', 'Warp Shaft', 19, 22, 1, 6, 'The threads run top to bottom here. He climbs them; they notice.', { hub: 1 });
room('N3', 'The Pattern Room', 14, 24, 5, 2, 'It has been trying to make a person. The early ones are near the door.', { hunt: 1, hub: 1 });
room('N4', 'The Heddles', 12, 23, 7, 1, 'Frames rise and fall in turn, and the floor is whichever are up.', { hunt: 1 });
room('N5', 'The Frame', 9, 24, 5, 2, 'Selvedge. The room is its web, and it mends the room as he breaks it.', { boss: 'selvedge' });
room('N6', 'Spindle', 20, 25, 1, 1, 'Quiet, wound tight, safe.', { save: 1 });
room('N7', 'Card Room', 20, 27, 2, 1, 'The pattern for the mine, punched in cards. The map.', { map: 1 });
room('N8', 'Bobbins', 14, 26, 5, 1, 'They turn when he passes. Each has a number on it that he has seen on a floor.', { hunt: 1 });
room('N9', 'Offcuts', 9, 26, 5, 2, 'What did not fit: sleeves, hands, a row of caps. It is as deep as his chest.');
room('N10', 'Dye Vat', 15, 27, 4, 2, 'Red, mostly. A great nerve goes through the middle of it.', { line: 1, save: 1 });
room('N11', 'The Quilt', 5, 24, 4, 2, 'Everyone it could reach, joined edge to edge, and breathing.', { quiet: 1 });
room('N12', 'Loose End', 20, 24, 3, 1, 'A knot between him and the shaft.');
door('D7', 'N1', 'stillshot', { at: 22 }); door('N1', 'N2', '', { at: 22 }); door('N2', 'N4', '', { at: 23 }); door('S10', 'N4', 'ballast', { at: 13 }); door('N2', 'N3', '', { at: 25 }); door('N3', 'N5', 'lash', { at: 25, note: 'boss door' }); door('N2', 'N6', '', { at: 25 }); door('N2', 'N7', '', { at: 27 }); door('N2', 'N8', '', { at: 26 }); door('N8', 'N9', 'clot', { at: 26 }); door('N2', 'N10', '', { at: 27 }); door('N5', 'N11', 'shear', { note: 'opens when Selvedge is dead', at: 25 }); door('N2', 'N12', 'shear', { at: 24 }); door('N12', 'D8', '', { at: 24 }); door('N5', 'N9', 'shear', { at: 12, note: 'the knot in the floor: how he leaves' });
find('cell', 'N9'); find('pack', 'N11'); find('pack', 'N10', 'ballast', 'at the bottom of the red'); find('tin', 'N4', 'overrun', 'run the frames before they drop'); find('tin', 'N8', 'shear', 'wound into the last one', HID);

// ================================================================ 11. THE CRECHE
area('creche', { n: 11, name: 'The Creche', col: '#a82c36', boss: 'heir', idea: 'The same ward again and again, with one thing changed.' });
room('C1', 'Ward Door', 25, 24, 2, 1, 'It opens for his hand. It has his hand on file.');
room('C2', 'The Long Ward', 27, 24, 5, 1, 'Five bays, each the same, each further along.', { hub: 1 });
room('C3', 'Cord Shaft', 32, 22, 1, 6, 'All the cords go up together. So does he.', { hub: 1 });
room('C4', 'First Cradles', 27, 22, 5, 2, 'What it made before it had seen a man stand up.');
room('C5', 'Night Desk', 33, 22, 1, 1, 'A log of attempts. The map.', { map: 1 });
room('C6', 'Failures', 33, 23, 4, 2, 'They have the helmet. They come on anyway.');
room('C7', 'The Fitting Room', 27, 25, 5, 1, 'His own suit, forty times, and the last hook is empty.');
room('C8', 'Night Light', 33, 25, 1, 1, 'Somebody painted stars on the ceiling. Nobody was ever going to see them.', { save: 1 });
room('C9', 'The Nursery', 33, 26, 5, 2, 'The Heir. Nowhere left for it to go, and it has everything he has.', { boss: 'heir' });
room('C10', 'The Dormitory', 27, 26, 5, 2, 'All asleep. All him.', { quiet: 1 });
room('C11', 'The Stair Down', 35, 28, 1, 3, 'It is very clean, and it goes down a long way.');
room('C12', 'Number One', 37, 24, 2, 1, 'The first it tried to keep. She has been looked after.');
door('D8', 'C1', 'roots', { back: '', at: 24, note: 'the same ten roots; the Loom lets him see this door early and no more' }); door('C1', 'C2'); door('C2', 'C3', '', { at: 24 }); door('C2', 'C7', '', { back: 'none', at: 31, note: 'the bay whose floor is skin' }); door('C3', 'C4', '', { at: 23 }); door('C3', 'C5', '', { at: 22 }); door('C3', 'C6', '', { at: 24 }); door('C3', 'C7', '', { at: 25 }); door('C3', 'C8', '', { at: 25 }); door('C3', 'C9', 'shear', { at: 27, note: 'boss door, knotted shut' }); door('C3', 'C10', 'unstring', { at: 26 }); door('C9', 'C11', 'twin', { note: 'opens when the Heir is dead', at: 35 }); door('C6', 'C12', 'clot', { at: 24 });
find('cell', 'C10'); find('pack', 'C7', 'lance', 'behind the mirror', HID); find('pack', 'C4', 'tall'); find('tin', 'C12'); find('tin', 'C6', 'overrun');

// ================================================================ 12. THE STUMP
area('stump', { n: 12, name: 'The Stump', col: '#cdbfe6', boss: 'orphan', idea: 'White, silent, nothing in it. Then everything.' });
room('O1', 'The White Stair', 33, 31, 3, 1, 'No enemies, no music. His own boots.', { quiet: 1 });
room('O2', 'The Nerve Walk', 28, 31, 5, 2, 'He walks along it, in the light, and it moves a little under him.', { quiet: 1 });
room('O3', 'Last Light', 30, 30, 1, 1, 'His own lamp, from the ship. He did not bring it.', { save: 1 });
room('O4', 'Where They Cut', 25, 30, 3, 3, 'A drill the size of a house, stopped a metre in.');
room('O5', 'The Hand', 20, 30, 5, 3, 'The Orphan. The end of the nerve, and what it made to hold on with.', { boss: 'orphan' });
room('O6', 'The Way Up', 23, 27, 2, 3, 'Straight up. Then the whole of the Drop, against the clock, past every door he has opened.');
room('O7', 'The Others', 28, 33, 5, 1, 'There were other rocks. There were other mines.', { quiet: 1 });
door('C11', 'O1', '', { at: 35 }); door('O1', 'O2', '', { at: 31 }); door('O2', 'O3', '', { at: 30 }); door('O2', 'O4', '', { at: 31 }); door('O4', 'O5', '', { at: 31, note: 'boss door' }); door('O5', 'O6', 'end', { back: 'none', at: 23 }); door('O6', 'D8', 'end', { back: 'none', at: 23 }); door('O2', 'O7', 'clot', { at: 30 });
find('tin', 'O4'); find('tin', 'O7');
