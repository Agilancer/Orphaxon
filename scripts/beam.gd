## The kinds of bolt his cannon fires, and how each looks and behaves. A head for it is picked up once and kept; he fires
## one kind at a time, and the armour round the cannon is the colour of the head that is on.
##   plain   one bolt
##   three   three at once, spreading
##   ice     freezes what it strikes: a frozen animal is something to stand on
##   plasma  goes through whatever it strikes and on to the next
##   wave    goes through walls
class_name Beam
extends RefCounted

enum { PLAIN, THREE, ICE, PLASMA, WAVE }

const KEYS := ["plain", "three", "ice", "plasma", "wave"]
const NAMES := ["ARC BEAM", "TRI-SHOT", "ICE BEAM", "PLASMA BEAM", "WAVE BEAM"]
const POWER := [1, 1, 2, 3, 3]         # what one bolt does

## hot: the middle of the bolt; mid and rim: its body and its edge; glow: its light; arm: the armour of the cannon
const LOOKS := [
	{"hot": Color(0.94, 1.0, 0.95), "mid": Color(0.10, 0.95, 0.50), "rim": Color(0.0, 0.42, 0.26), "glow": Color(0.25, 1.0, 0.55), "spark": Color(0.05, 0.9, 0.5), "arm": Color(0, 0, 0, 0)},
	{"hot": Color(0.99, 1.0, 0.86), "mid": Color(0.62, 0.96, 0.10), "rim": Color(0.16, 0.42, 0.0), "glow": Color(0.70, 1.0, 0.25), "spark": Color(0.60, 0.95, 0.10), "arm": Color(0.16, 0.50, 0.07)},
	{"hot": Color(0.94, 0.99, 1.0), "mid": Color(0.30, 0.78, 1.0), "rim": Color(0.02, 0.26, 0.62), "glow": Color(0.45, 0.85, 1.0), "spark": Color(0.45, 0.85, 1.0), "arm": Color(0.10, 0.42, 0.85)},
	{"hot": Color(1.0, 0.97, 0.82), "mid": Color(1.0, 0.42, 0.08), "rim": Color(0.55, 0.06, 0.0), "glow": Color(1.0, 0.50, 0.18), "spark": Color(1.0, 0.45, 0.10), "arm": Color(0.78, 0.13, 0.03)},
	{"hot": Color(1.0, 0.93, 1.0), "mid": Color(0.76, 0.32, 1.0), "rim": Color(0.26, 0.02, 0.55), "glow": Color(0.78, 0.45, 1.0), "spark": Color(0.75, 0.40, 1.0), "arm": Color(0.42, 0.12, 0.72)},
]


static func look(kind: int) -> Dictionary:
	return LOOKS[kind]


static func key_of(which: String) -> int:
	return KEYS.find(which)
