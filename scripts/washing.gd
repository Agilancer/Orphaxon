## Washing: it hangs in the air about a lamp like a sheet on a line. It is blind, and goes to light; the light it likes
## best is a shot. Once it has noticed him it comes down at him in long dives, and climbs again.
class_name Washing
extends Foe

const UP := 3.2                       # metres above him it climbs to

var home := Vector2.ZERO
var vel := Vector2.ZERO
var woken := false
var _t := 0.0
var _dive := -1.0
var _wait := 0.0
var _goal := Vector2.ZERO
var _wings: Array = []
var _face := 1.0


static func at(w: World, r: Room, p: Vector2) -> Washing:
	var c := Washing.new()
	c.home = p
	c.hp = 3
	c.bite = 16
	c.half = Vector2(0.62, 0.38)
	c.mid = Vector2.ZERO
	c._t = randf() * 9.0
	Foe.put(c, w, r, p)
	c.model("flyer", 0.85)
	for s in [["bone_6", "bone_7", "bone_8", 1.0], ["bone_9", "bone_10", "bone_11", -1.0]]:
		c._wings.append([c.skel.find_bone(s[0]), c.skel.find_bone(s[1]), c.skel.find_bone(s[2]), s[3]])
	return c


func hit(shot: Shot) -> void:
	super(shot)
	woken = true
	vel += shot.vel.normalized() * 3.0


func tick(delta: float) -> void:
	_t += delta
	var p := Vector2(position.x, position.y)
	var him := Vector2(world.player.global_position.x, world.player.global_position.y + 1.0)
	var far := p.distance_to(him)
	if not woken:
		# round its lamp; what wakes it is a shot's light, or someone right under it
		var goal := home + Vector2(sin(_t * 0.7) * 0.9, sin(_t * 1.1) * 0.35)
		vel = vel.lerp((goal - p) * 2.0, 1.0 - exp(-delta * 3.0))
		if far < 3.2 or (far < 11.0 and world.since_shot < 0.2):
			woken = sees(position, Vector3(him.x, him.y, 0.0))
			_wait = 0.35
	elif _dive >= 0.0:
		_dive += delta
		var a := (_goal - p).normalized() * 9.5
		vel = vel.lerp(a, 1.0 - exp(-delta * 3.2))
		if p.distance_to(_goal) < 0.8 or _dive > 1.1:
			_dive = -1.0
			_wait = randf_range(0.7, 1.2)
	else:
		_wait -= delta
		var side := signf(p.x - him.x) if absf(p.x - him.x) > 0.3 else 1.0
		var goal := Vector2(him.x + side * 2.8, him.y + UP + sin(_t * 2.0) * 0.4)
		vel = vel.lerp((goal - p).limit_length(1.6) * 3.2, 1.0 - exp(-delta * 2.6))
		if _wait <= 0.0 and far < 6.5 and sees(position, Vector3(him.x, him.y, 0.0)):
			_dive = 0.0
			_goal = him + (him - p).normalized() * 1.6          # past him: it does not stop at him
	# it slides along what is solid
	var q := p + Vector2(vel.x * delta, 0.0)
	if room.solid_at(Vector3(q.x + signf(vel.x) * 0.5, q.y, 0.0)):
		vel.x *= -0.4
		q.x = p.x
	q.y += vel.y * delta
	if room.solid_at(Vector3(q.x, q.y + signf(vel.y) * 0.42, 0.0)):
		vel.y *= -0.4
		q.y = p.y
	position = Vector3(q.x, q.y, 0.0)
	touch()


func _process(delta: float) -> void:
	super(delta)
	if dead:
		return
	if absf(vel.x) > 0.5:
		_face = lerpf(_face, signf(vel.x), 1.0 - exp(-delta * 5.0))
	body.rotation.y = _face * 1.05
	body.rotation.z = clampf(-vel.x * 0.05, -0.5, 0.5)
	body.rotation.x = clampf(-vel.y * 0.04, -0.4, 0.4)
	var rate := 3.2 if not woken else (4.0 if _dive >= 0.0 else 9.0)
	var wide := 0.28 if not woken else (0.25 if _dive >= 0.0 else 0.5)
	for w in _wings:
		for i in 3:
			rig.turns[w[i]] = [[Vector3.RIGHT, w[3] * (wide * sin(_t * rate - i * 0.8) + (0.1 if i == 0 else 0.0))]]
