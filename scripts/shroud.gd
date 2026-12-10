## Washing, as the notice has it, and the largest sheet on the line. It sleeps folded under the ceiling. Awake it drops frost
## from its wings, comes down across the room at him, and when it has been hurt enough shuts itself up and bolts slide off.
class_name Shroud
extends Boss

enum { OPEN, GLIDE, LIFT, SWOOP, GATHER, SHUT }

const ASLEEP_FOLD := 0.6             # drawn in, and its face and ribs still to be seen

var _v := Vector2.ZERO
var _fold := ASLEEP_FOLD
var _hurt := 0.0                      # what it has taken since it last shut itself up
var _n := 0
var _drop := 0.0
var _from := Vector2.ZERO
var _low := Vector2.ZERO
var _plan := 0
var _clock := 0.0
var _face := 0.0
var _top := 0.0
var _light: OmniLight3D


func make() -> void:
	most = 110.0
	bite = 24
	half = Vector2(1.25, 1.1)
	mid = Vector2.ZERO
	_top = position.y
	shape("shroud/shroud")
	hide_.set_shader_parameter("fold", ASLEEP_FOLD)
	_light = OmniLight3D.new()
	_light.light_color = Color(0.7, 0.88, 1.0)
	_light.light_energy = 1.2
	_light.omni_range = 9.0
	_light.position.z = 2.2
	add_child(_light)


func asleep(_delta: float) -> void:
	_clock += _delta
	hide_.set_shader_parameter("clock", _clock * 0.3)
	body.rotation.z = 0.06 * sin(_clock * 0.8)


func rouse() -> void:
	world._shake = 0.5


func turned() -> void:
	world.hud.hint("", 0.0)
	to_(SHUT)
	_hurt = 0.0


func fight(delta: float) -> void:
	_clock += delta
	var him := Vector2(world.player.global_position.x, world.player.global_position.y + 1.0)
	var p := Vector2(position.x, position.y)
	var want := 0.0
	var flap := 0.34
	match st:
		OPEN:
			flap = 0.5
			_fly(p + Vector2(0, -0.6), 3.0, delta)
			if t > 1.2:
				to_(GLIDE)
		GLIDE:
			var mid_x := room.w * 0.5
			var wide := room.w * 0.5 - 5.0
			var rate := 0.95 if late else 0.75
			_fly(Vector2(mid_x + wide * sin(_clock * rate), _top - 1.2 + 1.3 * sin(_clock * rate * 2.0)), 4.2, delta)
			_drop -= delta
			if _drop <= 0.0 and t > 0.4:
				_drop = 0.42 if late else 0.6
				Peril.throw(world, room, "frost", p + Vector2(randf_range(-1.5, 1.5), -0.8), Vector2(_v.x * 0.15, -1.0), 7.0, 14)
			if t > 4.2:
				_plan += 1
				to_(LIFT if _plan % 2 == 1 else GATHER)
				_n = 0
		LIFT:
			# up to the corner farther from him, and a breath before it comes
			flap = 0.6
			var side := -1.0 if him.x > room.w * 0.5 else 1.0
			_fly(Vector2(room.w * 0.5 + side * (room.w * 0.5 - 5.0), _top - 0.4), 5.0, delta)
			if t > (0.85 if late else 1.15):
				_from = p
				_low = Vector2(him.x, him.y - 0.2)
				dir = signf(_low.x - _from.x) if _low.x != _from.x else 1.0
				Shot.ring(room, position + Vector3(0, 0, 0.6), 0.0, 0.6, 4.0, 0.3, 0.9, Beam.ICE)
				to_(SWOOP)
		SWOOP:
			flap = 0.08
			var go := 1.15 if late else 1.4
			var k := t / go
			# down to where he was, and up again as far beyond
			var x := _from.x + (_low.x - _from.x) * 2.0 * k
			var y := _low.y + (_from.y - _low.y) * pow(absf(2.0 * k - 1.0), 2.0)
			var q := Vector2(clampf(x, 3.5, room.w - 3.5), y)
			_v = (q - p) / maxf(delta, 0.001)
			position = Vector3(q.x, q.y, 0.0)
			if k >= 1.0:
				_n += 1
				_v = _v.limit_length(8.0)
				to_(LIFT if late and _n < 2 else GLIDE)
		GATHER:
			want = 0.35
			_fly(Vector2(room.w * 0.5, _floor() + 6.2), 4.0, delta)
			var rounds := 3 if late else 2
			hide_.set_shader_parameter("glow", 1.6 + 5.0 * clampf((fmod(t, 0.9)) / 0.9, 0.0, 1.0))
			if t > 0.9 * (_n + 1):
				_n += 1
				var a := (him - p).angle()
				for i in 5:
					Peril.throw(world, room, "frost", p + Vector2(0, -0.4), Vector2.from_angle(a + (i - 2) * 0.26) * 9.5, 0.0, 14, 1.1)
				if _n >= rounds:
					hide_.set_shader_parameter("glow", 1.6)
					to_(GLIDE)
		SHUT:
			want = 1.0
			flap = 0.0
			_fly(Vector2(p.x, _floor() + 5.4), 2.0, delta)
			if t > 1.5:
				for i in 10:
					Peril.throw(world, room, "frost", p, Vector2.from_angle(TAU * i / 10.0 + 0.2) * 8.0, 0.0, 14)
				Shot.ring(room, position + Vector3(0, 0, 0.6), 0.0, 0.6, 6.0, 0.35, 0.9, Beam.ICE)
				_hurt = 0.0
				to_(GLIDE)
	_fold = lerpf(_fold, want, 1.0 - exp(-delta * 5.0))
	hide_.set_shader_parameter("clock", _clock)
	hide_.set_shader_parameter("fold", _fold)
	hide_.set_shader_parameter("flap", flap * (1.0 - _fold))
	_face = lerpf(_face, clampf(_v.x * 0.07, -0.8, 0.8), 1.0 - exp(-delta * 4.0))
	body.rotation = Vector3(clampf(-_v.y * 0.03, -0.5, 0.5), _face, clampf(-_v.x * 0.02, -0.35, 0.35))
	if st != OPEN:
		hurts(Rect2(position.x - half.x, position.y - half.y, half.x * 2.0, half.y * 2.0))


func _floor() -> float:
	return reward_at.y


func _fly(to: Vector2, quick: float, delta: float) -> void:
	var p := Vector2(position.x, position.y)
	_v = _v.lerp((to - p) * quick * 0.6, 1.0 - exp(-delta * 4.0)).limit_length(15.0)
	position += Vector3(_v.x, _v.y, 0.0) * delta


func struck(shot: Shot) -> bool:
	if dead or not fighting:
		return false
	var d := shot.position - position
	var body_ := absf(d.x) < half.x + shot.radius and absf(d.y) < half.y + shot.radius
	var wing := _fold < 0.5 and absf(d.x) < 3.4 + shot.radius and absf(d.y - absf(d.x) * 0.1) < 0.45 + shot.radius
	if not body_ and not wing:
		return false
	if st == SHUT and t > 0.2 and not shot is Missile:
		glance(shot)
		return true
	var share := (1.0 if body_ else 0.5) * (0.5 if shot.kind == Beam.ICE else 1.0)        # it is no stranger to the cold
	_hurt += shot.power * share
	wound(shot, share)
	if not dead and _hurt > 24.0 and (st == GLIDE or st == GATHER):
		_hurt = 0.0
		hide_.set_shader_parameter("glow", 1.6)
		to_(SHUT)
	return true
