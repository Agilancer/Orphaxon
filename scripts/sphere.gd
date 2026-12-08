## A polished metal sphere hanging in the air: something to shoot. A bolt knocks it away and makes it ring; it
## swings back to where it hangs and settles.
class_name Sphere
extends Node3D

const R := 0.6

var level: Level
var radius := R
var _home := Vector3.ZERO
var _vel := Vector3.ZERO
var _ball: MeshInstance3D
var _mat: StandardMaterial3D
var _flash := 0.0
var _spin := Vector3.ZERO


func setup(lv: Level, at: Vector3) -> void:
	level = lv
	position = at
	_home = at
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = Color(0.86, 0.88, 0.92)
	_mat.metallic = 1.0
	_mat.roughness = 0.14
	_mat.emission_enabled = true
	_mat.emission = Color(0.5, 0.9, 1.0)
	_mat.emission_energy_multiplier = 0.0
	_ball = Art.part(self, Art.sphere(R, 32), _mat)
	# a band round it, so its turning shows
	Art.part(_ball, Art.torus(R * 0.96, R * 1.03), Art.mat("sphere_band", Color(0.25, 0.27, 0.32), 0.35, 1.0))


func centre() -> Vector3:
	return global_position


## Struck by a bolt travelling along dir.
func hit(dir: Vector2) -> void:
	_vel += Vector3(dir.x, dir.y, 0.0) * 9.0
	_spin = Vector3(randf_range(-1, 1), randf_range(-1, 1), -dir.x * 3.0) * 4.0
	_flash = 1.0
	Art.burst(level, global_position + Vector3(0, 0, R), Color(0.6, 0.95, 1.0), 10, 6.0, 0.07, 0.3)


func _physics_process(delta: float) -> void:
	_flash = maxf(0.0, _flash - delta * 4.0)
	_mat.emission_energy_multiplier = _flash * 1.6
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
