## It hangs in the damp air and goes where the air goes. Near it the hair stands up: then there is a moment to get away. Some
## of them do nothing but rise and sink in a shaft, and one that is frozen will bear a man.
class_name Drifter
extends Foe

const REACH := 2.7

var rise := Vector2.ZERO              # it goes up and down between these two heights, and nowhere else (0, 0: it roams)
var _t := 0.0
var _spark := -1.0
var _rest := 0.0
var _vel := Vector2.ZERO
var _light: OmniLight3D


static func at(w: World, r: Room, p: Vector2, between := Vector2.ZERO) -> Drifter:
	var c := Drifter.new()
	c.hp = 5
	c.bite = 18
	c.half = Vector2(0.75, 0.62)
	c.mid = Vector2(0, 0.35)
	c.chill = 2.0
	c.rise = between
	c._t = p.x * 1.7 + p.y
	Foe.put(c, w, r, p)
	c.shape("drifter/drifter", 0.9)
	c.hide_.set_shader_parameter("breathe", 0.06)
	c.hide_.set_shader_parameter("sway", 0.35)
	c.hide_.set_shader_parameter("hang", 0.6)
	var l := OmniLight3D.new()
	l.light_color = Color(0.55, 0.80, 1.0)
	l.light_energy = 1.0
	l.omni_range = 4.5
	l.position = Vector3(0, 0.2, 0.7)
	c.add_child(l)
	c._light = l
	return c


func tick(delta: float) -> void:
	_t += delta
	hide_.set_shader_parameter("clock", _t)
	var him := world.player.global_position + Vector3(0, 1.0, 0)
	var to := Vector2(him.x - position.x, him.y - position.y)
	if rise != Vector2.ZERO:
		position.y = lerpf(rise.x, rise.y, 0.5 - 0.5 * cos(_t * 0.75))
	else:
		var want := Vector2(sin(_t * 0.6), cos(_t * 0.9)) * 0.5
		if to.length() < 9.0 and _spark < 0.0 and _rest <= 0.0:
			want += to.normalized() * 1.7
		_vel = _vel.lerp(want, 1.0 - exp(-delta * 1.8))
		for axis in 2:
			var q := position
			q[axis] += _vel[axis] * delta
			if room.solid_at(q + Vector3(signf(_vel.x) * 0.7 if axis == 0 else 0.0, signf(_vel.y) * 0.9 if axis == 1 else 0.0, 0.0)):
				_vel[axis] *= -0.6
			else:
				position[axis] = q[axis]
	_rest -= delta
	if _spark >= 0.0:
		_spark += delta
		var k := minf(1.0, _spark / 0.7)
		hide_.set_shader_parameter("glow", 1.8 + 7.0 * k * (0.6 + 0.4 * sin(_t * 60.0)))
		_light.light_energy = 1.0 + 3.0 * k
		if _spark >= 0.7:
			_spark = -1.0
			_rest = 2.4
			hide_.set_shader_parameter("glow", 1.8)
			_light.light_energy = 1.0
			Shot.ring(room, position + Vector3(0, 0.3, 0.3), PI * 0.5, 0.5, REACH * 2.0, 0.28, 0.9, Beam.ICE)
			Shot.ring(room, position + Vector3(0, 0.3, 0.3), 0.0, 0.5, REACH * 2.0, 0.28, 0.9, Beam.ICE)
			Art.burst(room, position + Vector3(0, 0.3, 0.4), Color(0.6, 0.85, 1.0), 26, 10.0, 0.06, 0.35)
			if to.length() < REACH:
				world.player.hurt(bite, position)
	elif _rest <= 0.0 and to.length() < 2.3 and rise == Vector2.ZERO:
		_spark = 0.0
	touch()
