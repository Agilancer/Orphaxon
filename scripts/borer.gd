## The gut, full grown: twelve metres of it, as wide as a door. It goes through the room from wall to wall, at the height of
## his head or of his knees, and comes up through the floor to look for him. Its rings turn a bolt; its mouth does not.
class_name Borer
extends Boss

enum { WAIT, AIM, RUSH, SHAKE, RISE, REAR, SINK }

const LONG := 12.0
const THICK := 1.15                   # from its middle line to its skin
const OUT := 5.6                      # how far it stands out of the floor

var low := true                       # which of the two heights it comes at
var _turns := 0
var _spine: Array[int] = []
var _mouth: Node3D
var _at := Vector2.ZERO
var _spat := 0
var _dust := 0.0
var _clock := 0.0


func make() -> void:
	most = 90.0
	bite = 26
	half = Vector2(1.2, 2.6)
	mid = Vector2(0, 2.6)
	model("borer")
	for i in 16:
		_spine.append(skel.find_bone("spine_%02d" % (i + 1)))
	visible = false
	var edge := ShaderMaterial.new()
	edge.shader = load("res://shaders/rim.gdshader")
	_edge = edge
	for m in _meshes:
		m.material_overlay = edge
	_mouth = Node3D.new()
	add_child(_mouth)
	Art.part(_mouth, Art.quad(Vector2(3.4, 3.4)), Art.soft(Color(1.0, 0.5, 0.2, 0.5)), Vector3(0, 0, 0.5))
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.55, 0.25)
	l.light_energy = 2.4
	l.omni_range = 7.0
	l.position.z = 1.4
	_mouth.add_child(l)
	_mouth.visible = false


func rouse() -> void:
	world._shake = 1.0
	_turns = 0


func _floor() -> float:
	return position.y


func _next() -> void:
	_turns += 1
	if _turns % 3 == 0:
		to_(SHAKE)
	else:
		dir = -1.0 if world.player.global_position.x > room.w * 0.5 else 1.0    # from the far side, so that he has time
		low = randf() < 0.5
		to_(AIM)


func fight(delta: float) -> void:
	_clock += delta
	var him := world.player.global_position
	_dust -= delta
	match st:
		WAIT:
			visible = false
			if t > (0.5 if late else 0.9):
				_next()
		AIM:
			# dust and light from the wall it is behind, at the height it will come
			var y := _floor() + (THICK if low else 3.35)
			var x := 2.2 if dir > 0.0 else room.w - 2.2
			_mouth.visible = true
			_mouth.global_position = Vector3(x, y, 0.3)
			_mouth.scale = Vector3.ONE * (0.3 + minf(1.0, t / 0.9))
			world._shake = maxf(world._shake, 0.08)
			if _dust <= 0.0:
				_dust = 0.05
				Art.burst(room, Vector3(x + dir * 0.3, y + randf_range(-1.0, 1.0), 0.5), Color(0.36, 0.30, 0.26), 6, 5.0, 0.09, 0.45)
			if t > (0.75 if late else 1.0):
				_at = Vector2(-LONG * 0.5 - 1.0 if dir > 0.0 else room.w + LONG * 0.5 + 1.0, y)
				visible = true
				to_(RUSH)
		RUSH:
			_at.x += dir * (30.0 if late else 25.0) * delta
			_lie(_at, Vector2(dir, 0.0))
			world._shake = maxf(world._shake, 0.14)
			_bend(0.05)
			hurts(Rect2(_at.x - LONG * 0.5 + 0.6, _at.y - THICK + 0.2, LONG - 1.2, THICK * 2.0 - 0.4))
			if (dir > 0.0 and _at.x > room.w + LONG * 0.5 + 1.0) or (dir < 0.0 and _at.x < -LONG * 0.5 - 1.0):
				_mouth.visible = false
				if late and _turns % 3 == 1 and not _twice:
					_twice = true
					dir = -dir
					low = not low
					to_(AIM)
				else:
					_twice = false
					to_(WAIT)
		SHAKE:
			if t < 0.05:
				_at = Vector2(clampf(him.x, 6.0, room.w - 6.0), _floor())
			if t < 0.55:
				_at.x = move_toward(_at.x, clampf(him.x, 6.0, room.w - 6.0), delta * 7.0)
			world._shake = maxf(world._shake, 0.12)
			if _dust <= 0.0:
				_dust = 0.04
				dust(_at + Vector2(randf_range(-1.1, 1.1), 0.1), 5, 5.0)
			if t > (0.85 if late else 1.1):
				visible = true
				dir = 1.0 if him.x > _at.x else -1.0
				dust(_at + Vector2(0, 0.3), 46, 11.0)
				_spat = 0
				to_(RISE)
		RISE:
			var k := ease(minf(1.0, t / 0.32), 0.4)
			_stand(k * OUT)
			hurts(Rect2(_at.x - THICK + 0.1, _at.y, THICK * 2.0 - 0.2, k * OUT))
			if t > 0.32:
				to_(REAR)
		REAR:
			_stand(OUT)
			_mouth.visible = true
			_mouth.scale = Vector3.ONE * (0.8 + 0.15 * sin(t * 9.0))
			hurts(Rect2(_at.x - THICK + 0.25, _at.y, THICK * 2.0 - 0.5, OUT - 1.4))
			var shots := 5 if late else 3
			if _spat < shots and t > 0.75 + _spat * 0.5:
				_spat += 1
				var m := Vector2(_mouth.global_position.x, _mouth.global_position.y)
				var to := Vector2(him.x + world.player.velocity.x * 0.3, him.y + 0.5)
				Peril.throw(world, room, "stone", m, Peril.lob(m, to, 0.85, 24.0), 24.0, 18)
				dust(m, 8, 5.0)
			if t > (3.9 if late else 3.4):
				_mouth.visible = false
				to_(SINK)
		SINK:
			_stand(OUT * (1.0 - t / 0.45))
			if t > 0.45:
				dust(_at + Vector2(0, 0.2), 24, 6.0)
				to_(WAIT)


var _twice := false


## Laid straight through the air, its middle at `p` and its mouth along `way`.
func _lie(p: Vector2, way: Vector2) -> void:
	body.global_position = Vector3(p.x, p.y, 0.0)
	body.basis = Basis(Vector3.UP, PI * 0.5 * way.x)
	_mouth.global_position = Vector3(p.x + way.x * LONG * 0.5, p.y, 0.4)
	half = Vector2(LONG * 0.5, THICK)
	mid = Vector2(p.x, p.y) - Vector2(position.x, position.y)


## Standing in the floor with `out` metres of it above, leaning toward him.
func _stand(out: float) -> void:
	body.global_position = Vector3(_at.x, _at.y + out - LONG * 0.5, 0.0)
	body.basis = Basis(Vector3.RIGHT, -PI * 0.5)
	var lean := clampf((out / OUT - 0.5) * 2.0, 0.0, 1.0)
	var bend := -dir * (0.13 + 0.05 * sin(_clock * 1.7)) * lean
	rig.turns.clear()
	for i in 16:
		if i >= 9:
			rig.turns[_spine[i]] = [[Vector3.UP, -bend + 0.02 * sin(_clock * 3.1 - i * 0.7)]]
	# where its mouth has come to
	var a := PI * 0.5
	var p := Vector2(_at.x, _at.y + out - LONG * 7.0 / 16.0)
	for i in range(9, 16):
		a += bend
		p += Vector2.from_angle(a) * LONG / 16.0
	_mouth.global_position = Vector3(p.x, p.y, 0.7)
	half = Vector2(THICK, maxf(0.2, out * 0.5))
	mid = Vector2(_at.x, _at.y + out * 0.5) - Vector2(position.x, position.y)


func _bend(much: float) -> void:
	rig.turns.clear()
	for i in range(2, 16):
		rig.turns[_spine[i]] = [[Vector3.RIGHT, much * sin(_clock * 14.0 - i * 0.8)]]


func struck(shot: Shot) -> bool:
	if dead or not visible:
		return false
	var m := Vector2(_mouth.global_position.x, _mouth.global_position.y)
	var s := Vector2(shot.position.x, shot.position.y)
	if (st == REAR or st == RISE or st == RUSH) and s.distance_to(m) < 1.35 + shot.radius:
		wound(shot, 1.0)
		return true
	if not _reaches(shot.position, shot.radius):
		return false
	if shot is Missile or shot.charged:
		wound(shot, 0.34)                               # something that heavy is felt through the rings
	else:
		glance(shot)
	return true


func centre() -> Vector3:
	return Vector3(position.x + mid.x, position.y + mid.y, 0.0)


func going() -> void:
	_mouth.visible = false
	super()
