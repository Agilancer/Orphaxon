## A blasting charge fired from the cannon: slower to start than a bolt and faster to finish, and it does what six of them
## do. Doors and blocks under blasting plate answer to nothing else.
class_name Missile
extends Shot

const FAST := 34.0
const MIGHT := 10

var _smoke := 0.0


static func fire_one(lv: Stage, mouth: Vector3, dir: Vector2) -> Missile:
	var s := Missile.new()
	s.level = lv
	dir = dir.normalized()
	s.kind = Beam.PLASMA
	s.power = MIGHT
	s.radius = 0.3
	s.life = 1.6
	s.vel = dir * 11.0
	s.position = Vector3(mouth.x, mouth.y, 0.0) + Vector3(dir.x, dir.y, 0.0) * 0.3
	s.rotation.z = dir.angle()
	s._vis = Node3D.new()
	s._vis.position.z = mouth.z
	s.add_child(s._vis)
	var steel := Art.mat("missile", Color(0.62, 0.63, 0.60), 0.35, 0.8)
	var red := Art.mat("missile_red", Color(0.62, 0.10, 0.04), 0.45, 0.3)
	Art.part(s._vis, Art.capsule(0.11, 0.62), steel, Vector3.ZERO, Vector3(0, 0, 90))
	Art.part(s._vis, Art.sphere(0.115, 16), red, Vector3(0.2, 0, 0))
	for i in 3:
		Art.part(s._vis, Art.box(Vector3(0.2, 0.36, 0.02)), red, Vector3(-0.22, 0, 0), Vector3(60.0 * i, 0, 0))
	s._star = Art.joint(s._vis, Vector3(-0.42, 0, 0.05))
	Art.part(s._star, Art.quad(Vector2(0.9, 0.34)), Art.soft(Color(1.0, 0.75, 0.35, 0.95), false), Vector3(-0.15, 0, 0))
	Art.part(s._star, Art.quad(Vector2(1.6, 1.0)), Art.soft(Color(1.0, 0.45, 0.12, 0.45), false), Vector3(-0.1, 0, -0.1))
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.6, 0.25)
	lamp.light_energy = 1.6
	lamp.omni_range = 5.0
	lamp.position = Vector3(-0.4, 0, 0.9)
	s.add_child(lamp)
	lv.add_child(s)
	return s


func _physics_process(delta: float) -> void:
	life -= delta
	if life <= 0.0:
		_burst(Vector2.RIGHT)
		return
	_age += delta
	_vis.position.z = lerpf(_vis.position.z, 0.0, 1.0 - exp(-delta * 9.0))
	_star.scale = Vector3(1.0 + 0.3 * sin(_age * 90.0), 1.0, 1.0)
	vel = vel.normalized() * minf(FAST, vel.length() + 90.0 * delta)
	_smoke -= delta
	if _smoke <= 0.0:
		_smoke = 0.03
		var m := Art.soft(Color(0.55, 0.52, 0.5, 0.38), false)
		var q := Art.part(level, Art.quad(Vector2(0.7, 0.7)), m, position + Vector3(0, 0, -0.1) - Vector3(vel.x, vel.y, 0).normalized() * 0.5)
		var tw := q.create_tween()
		tw.tween_property(q, "scale", Vector3.ONE * 1.9, 0.5)
		tw.parallel().tween_property(m, "albedo_color:a", 0.0, 0.5)
		tw.tween_callback(q.queue_free)
	var steps := maxi(1, ceili(vel.length() * delta / 0.3))
	var step := Vector3(vel.x, vel.y, 0.0) * delta / steps
	for i in steps:
		position += step
		if level.strike(self):
			_burst(vel.normalized())
			return
		if level.solid_at(position):
			position -= step
			level.struck_solid(position, vel.normalized(), power)
			_burst(vel.normalized())
			return


func _burst(dir: Vector2) -> void:
	Shot.impact(level, position, dir, Beam.PLASMA)
	Shot.flash(level, position + Vector3(0, 0, 0.5), 1.1, 0.0, Beam.PLASMA)
	Art.burst(level, position + Vector3(0, 0, 0.4), Color(0.4, 0.36, 0.33), 22, 8.0, 0.09, 0.6)
	var w := Game.inst as World
	if w != null:
		w._shake = maxf(w._shake, 0.22)
	queue_free()
