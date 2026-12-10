## It has no legs and wants none. It sits where it grew, on a floor or under a ceiling, draws itself down, and spits at what
## it hears.
class_name Spitter
extends Foe

var up := 1.0                         # 1 on a floor, -1 under a ceiling
var _t := 0.0
var _coil := -1.0
var _wait := 1.0
var _way := 1.0


static func at(w: World, r: Room, p: Vector2, over := false) -> Spitter:
	var c := Spitter.new()
	c.up = -1.0 if over else 1.0
	c.hp = 7
	c.bite = 14
	c.half = Vector2(0.6, 0.85)
	c.mid = Vector2(0, 0.9 * c.up)
	c.chill = 4.0
	c._t = randf() * 5.0
	Foe.put(c, w, r, p)
	c.shape("spitter/spitter", 0.95)
	c.body.rotation.z = PI if over else 0.0
	c.hide_.set_shader_parameter("breathe", 0.035)
	return c


func tick(delta: float) -> void:
	_t += delta
	hide_.set_shader_parameter("clock", _t)
	var him := world.player.global_position + Vector3(0, 1.0, 0)
	var d := him.x - position.x
	if d != 0.0:
		_way = signf(d)
	var c := body.get_child(0) as Node3D
	c.rotation.y = lerp_angle(c.rotation.y, _way * up * 0.95, 1.0 - exp(-delta * 5.0))
	if _coil >= 0.0:
		_coil += delta
		hide_.set_shader_parameter("coil", minf(1.0, _coil / 0.5))
		if _coil >= 0.5:
			_coil = -1.0
			_wait = 1.9
			var m := Vector2(position.x + _way * 0.5, position.y + up * 1.45)
			var t := clampf(absf(d) / 9.0, 0.45, 1.2)
			Peril.throw(world, room, "acid", m, Peril.lob(m, Vector2(him.x, him.y - 0.4), t, 16.0), 16.0, 14)
			Art.burst(room, Vector3(m.x, m.y, 0.4), Color(0.60, 0.85, 0.10), 8, 4.0, 0.06, 0.35)
			var tw := create_tween()
			tw.tween_method(func(v: float) -> void: hide_.set_shader_parameter("coil", v), -0.7, 0.0, 0.3)
	else:
		_wait -= delta
		if _wait <= 0.0 and absf(d) < 12.0 and absf(him.y - position.y) < 8.0 and sees(centre() + Vector3(0, up * 0.5, 0), him):
			_coil = 0.0
	touch()


func fall(_dir: Vector2) -> void:
	var tw := create_tween()
	tw.tween_property(body, "scale", Vector3(1.5, 0.08, 1.3), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(body, "scale", Vector3.ONE * 0.01, 0.2)
	tw.tween_callback(queue_free)
