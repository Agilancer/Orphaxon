## A polished metal sphere hanging in the air: something to shoot. A bolt knocks it away and makes it ring, with a
## white-hot flash where it struck; it swings back to where it hangs and settles. His body carries one ahead of it.
class_name Sphere
extends Node3D

const R := 0.6

var level: Stage
var radius := R
var _home := Vector3.ZERO
var _vel := Vector3.ZERO
var _ball: MeshInstance3D
var _spin := Vector3.ZERO
var _squash := 0.0
var _squash_dir := Vector3.RIGHT


func setup(lv: Stage, at: Vector3) -> void:
	level = lv
	position = at
	_home = at
	# chrome: nearly black of itself, all of its look mirrored from the room (Game's sky: bright above, a dark band
	# at the floor), with a bright rim
	var m := Art.mat("sphere", Color(0.62, 0.64, 0.68), 0.07, 1.0)
	m.rim_enabled = true
	m.rim = 0.5
	m.rim_tint = 0.2
	_ball = Art.part(self, Art.sphere(R, 32), m)
	_ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	# a band round it, so its turning shows
	Art.part(_ball, Art.torus(R * 0.965, R * 1.025), Art.mat("sphere_band", Color(0.1, 0.11, 0.13), 0.3, 1.0))


func centre() -> Vector3:
	return global_position


## Struck by a bolt travelling along dir, at a point on its skin.
func hit(dir: Vector2, at: Vector3) -> void:
	_vel += Vector3(dir.x, dir.y, 0.0) * 9.0
	_spin = Vector3(randf_range(-1, 1), randf_range(-1, 1), -dir.x * 3.0) * 4.0
	_squash = 1.0
	_squash_dir = Vector3(dir.x, dir.y, 0.0).normalized()
	Shot.flash(level, at + Vector3(0, 0, 0.3), 0.5, dir.angle())
	Shot.spray(level, at + Vector3(0, 0, 0.3), (-dir).angle(), 12, 70.0, 8.0, 0.34)


## Carried ahead of his body: from the point `from` of him it is put `reach` away along dir, and given his speed that
## way. With a wall or ceiling behind it, it slips out to his side instead.
func shove(from: Vector3, dir: Vector3, reach: float, vel: Vector3, facing: int) -> void:
	var at := from + dir * reach
	if level.solid_at(at + dir * R):
		var side := signf(dir.x) if absf(dir.x) > 0.15 else float(facing)
		if level.solid_at(Vector3(from.x + side * (reach + R), position.y, 0.0)):
			side = -side
		dir = Vector3(side, 0.0, 0.0)
		at = Vector3(from.x + side * reach, position.y, 0.0)
	position = Vector3(at.x, at.y, 0.0)
	var along := maxf(maxf(_vel.dot(dir), vel.dot(dir) + 1.0), 3.0)
	_vel += dir * (along - _vel.dot(dir))


func _physics_process(delta: float) -> void:
	# a spring back to where it hangs
	_vel += (_home - position) * 16.0 * delta
	_vel *= exp(-delta * 1.6)
	var next := position + _vel * delta
	# it rebounds from walls
	if level.solid_at(Vector3(next.x + signf(_vel.x) * R, position.y, 0)):
		_vel.x = -_vel.x * 0.7
		next.x = position.x
	if level.solid_at(Vector3(position.x, next.y + signf(_vel.y) * R, 0)):
		_vel.y = -_vel.y * 0.7
		next.y = position.y
	position = Vector3(next.x, next.y, 0.0)
	_spin *= exp(-delta * 1.2)
	_ball.rotation += _spin * delta
	# a blink of flattening along the blow
	_squash = maxf(0.0, _squash - delta * 9.0)
	scale = Vector3.ONE - _squash_dir.abs() * 0.1 * _squash + (Vector3.ONE - _squash_dir.abs()) * 0.04 * _squash
