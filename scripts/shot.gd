## A bolt from the arm cannon, made to show against white: a saturated green body with a white-hot core and a tail.
## It flies straight, stops at a wall, and knocks a sphere it meets. Also the flash at the cannon's mouth and the
## ring where a bolt lands.
class_name Shot
extends Node3D

const COL := Color(0.0, 0.62, 0.36)
const HOT := Color(0.92, 1.0, 0.94)

var level: Level
var vel := Vector2.ZERO
var life := 0.9
var radius := 0.2


static func fire(lv: Level, at: Vector3, dir: Vector2, speed: float) -> Shot:
	var s := Shot.new()
	s.level = lv
	s.vel = dir.normalized() * speed
	s.position = Vector3(at.x, at.y, 0.0)
	s.rotation.z = dir.angle()
	var body := Art.glow("shot", COL, 1.0)
	Art.part(s, Art.capsule(0.13, 0.72), body, Vector3.ZERO, Vector3(0, 0, 90))
	Art.part(s, Art.cyl(0.0, 0.12, 0.9, 10), body, Vector3(-0.72, 0, 0), Vector3(0, 0, 90))          # the tail, to a point
	Art.part(s, Art.capsule(0.06, 0.6), Art.glow("shot_core", HOT, 1.0), Vector3(0.06, 0, 0.14), Vector3(0, 0, 90))   # the core, in front
	lv.add_child(s)
	flash(lv, s.position + Vector3(dir.x, dir.y, 0) * 0.25 + Vector3(0, 0, 0.2), 0.4, dir.angle())
	return s


## A burst of light that is gone in three frames: at the cannon's mouth, and where a bolt strikes metal.
## It is a pointed spark along the given angle, white-hot in its middle.
static func flash(lv: Level, at: Vector3, size: float, angle := 0.0) -> void:
	var f := Node3D.new()
	f.position = at
	f.rotation.z = angle
	Art.part(f, Art.sphere(1.0, 10), Art.glow("flash", COL, 1.0), Vector3.ZERO, Vector3.ZERO, Vector3(1.7, 0.55, 0.3))
	Art.part(f, Art.sphere(1.0, 10), Art.glow("flash", COL, 1.0), Vector3.ZERO, Vector3.ZERO, Vector3(0.45, 1.1, 0.3))
	Art.part(f, Art.sphere(1.0, 10), Art.glow("flash_core", HOT, 1.0), Vector3(0.1, 0, 0.2), Vector3.ZERO, Vector3(1.1, 0.3, 0.3))
	f.scale = Vector3.ONE * size * 0.6
	lv.add_child(f)
	var tw := f.create_tween()
	tw.tween_property(f, "scale", Vector3.ONE * size, 0.03)
	tw.tween_property(f, "scale", Vector3.ONE * 0.01, 0.05)
	tw.tween_callback(f.queue_free)


## The mark of a bolt on a wall: a ring spreading and thinning, and a scatter of sparks in the bolt's colour.
static func impact(lv: Level, at: Vector3) -> void:
	var r := Node3D.new()
	r.position = at + Vector3(0, 0, 0.5)
	var ring := Art.part(r, Art.torus(0.8, 1.0), Art.glow("ring", COL, 1.0), Vector3.ZERO, Vector3(90, 0, 0))
	Art.part(r, Art.sphere(0.5, 10), Art.glow("flash_core", HOT, 1.0), Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.3))
	r.scale = Vector3.ONE * 0.15
	lv.add_child(r)
	var tw := r.create_tween()
	tw.tween_property(r, "scale", Vector3.ONE * 0.75, 0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_property(ring, "scale", Vector3(1, 0.15, 1), 0.15)
	tw.tween_callback(r.queue_free)
	Art.burst(lv, at + Vector3(0, 0, 0.5), COL, 11, 7.5, 0.15, 0.34)


func _physics_process(delta: float) -> void:
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	var steps := maxi(1, ceili(vel.length() * delta / 0.3))
	var step := Vector3(vel.x, vel.y, 0.0) * delta / steps
	for i in steps:
		position += step
		if level.solid_at(position):
			impact(level, position - step)
			queue_free()
			return
		for s in level.spheres:
			var to: Vector3 = position - s.centre()
			if to.length() < radius + s.radius:
				s.hit(vel.normalized(), s.centre() + to.normalized() * s.radius)
				queue_free()
				return
