## The hero. He runs, jumps (the longer the button is held, the higher; a jump made while moving is a somersault),
## ducks, aims the arm cannon five ways and fires it.
##   up              aims straight up                up + a direction      aims 45 up, running or in the air
##   down, standing  ducks                           down + a direction    aims 45 down
##   down, in the air  aims straight down
## He moves in the plane z = 0. His origin is at his feet.
class_name Player
extends CharacterBody3D

const RUN := 8.2
const ACC := 85.0
const ACC_AIR := 55.0
const JUMP_V := 19.0                  # a jump of a little over four tiles
const GRAV := 42.0
const GRAV_FALL := 54.0
const FALL_MAX := 27.0
const COYOTE := 0.1                   # seconds after walking off an edge in which a jump still takes
const BUFFER := 0.12                  # seconds before landing in which a jump pressed is remembered
const FIRE_GAP := 0.15
const SHOT_SPEED := 30.0
const R := 0.38
const TALL := 1.85
const LOW := 1.15

var facing := 1
var aim := Vector2.RIGHT
var ducking := false
var spinning := false
var hero: Hero
var lamp: OmniLight3D                 # his own light (Game turns it up in the tunnel)
var _shape: CapsuleShape3D
var _col: CollisionShape3D
var _coyote := 0.0
var _buffer := 0.0
var _cut := false
var _fire_cd := 0.0
var _was_floor := true
var _land := 0.0
var _firing := 0.0                    # seconds the firing pose is held after a shot
var _shot_aim := Vector2.RIGHT        # his aim when the shot now leaving was fired


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	axis_lock_linear_z = true
	floor_snap_length = 0.25
	_shape = CapsuleShape3D.new()
	_shape.radius = R
	_shape.height = TALL
	_col = CollisionShape3D.new()
	_col.shape = _shape
	_col.position.y = TALL * 0.5
	add_child(_col)
	hero = Hero.new()
	add_child(hero)
	hero.fired.connect(_on_fired)
	# his armour is dark: a light of his own (layer 2: it falls on him and nothing else), toward the camera and
	# above, brings out its plates
	lamp = OmniLight3D.new()
	lamp.light_energy = 5.0
	lamp.omni_range = 8.0
	lamp.omni_attenuation = 0.8
	lamp.light_cull_mask = 2
	lamp.position = Vector3(0.9, 2.3, 3.4)
	add_child(lamp)


func place(at: Vector3) -> void:
	global_position = Vector3(at.x, at.y, 0.0)
	velocity = Vector3.ZERO
	reset_physics_interpolation()         # put there, not slid there


func _set_duck(on: bool) -> void:
	if on == ducking:
		return
	if not on:
		var lv := Game.inst.level
		if lv.solid_at(global_position + Vector3(-R * 0.8, TALL - 0.1, 0)) or lv.solid_at(global_position + Vector3(R * 0.8, TALL - 0.1, 0)):
			return                          # no room to stand
	ducking = on
	_shape.height = LOW if on else TALL
	_col.position.y = _shape.height * 0.5


func _physics_process(delta: float) -> void:
	var ix := Input.get_axis("move_left", "move_right")
	var iy := Input.get_axis("move_down", "move_up")
	var dx := signf(ix) if absf(ix) > 0.3 else 0.0
	var up := iy > 0.45
	var down := iy < -0.45
	var on_floor := is_on_floor()
	_fire_cd -= delta
	_firing = maxf(0.0, _firing - delta)
	_land = maxf(0.0, _land - delta)
	_buffer = maxf(0.0, _buffer - delta)
	_coyote = COYOTE if on_floor else maxf(0.0, _coyote - delta)
	if on_floor and not _was_floor:
		spinning = false
		_land = 0.16
	_was_floor = on_floor

	if dx != 0.0:
		facing = int(dx)
	_set_duck(on_floor and down and dx == 0.0)

	# where the cannon points
	if up:
		aim = Vector2(dx, 1.0).normalized() if dx != 0.0 else Vector2(0.0, 1.0)
	elif down and dx != 0.0:
		aim = Vector2(dx, -1.0).normalized()
	elif down and not on_floor:
		aim = Vector2(0.0, -1.0)
	else:
		aim = Vector2(facing, 0.0)
	# aiming anywhere but ahead opens the somersault out
	if spinning and (up or down):
		spinning = false

	var target := 0.0 if ducking else dx * RUN
	velocity.x = move_toward(velocity.x, target, (ACC if on_floor else ACC_AIR) * delta)
	if Input.is_action_just_pressed("jump"):
		_buffer = BUFFER
	if _buffer > 0.0 and _coyote > 0.0:
		velocity.y = JUMP_V
		_buffer = 0.0
		_coyote = 0.0
		_cut = false
		_set_duck(false)
		spinning = dx != 0.0 and not up and not down       # a jump made on the move is a somersault
	if velocity.y > 0.0 and not _cut and not Input.is_action_pressed("jump"):
		velocity.y *= 0.45
		_cut = true
	velocity.y -= (GRAV if velocity.y > 0.0 else GRAV_FALL) * delta
	velocity.y = maxf(velocity.y, -FALL_MAX)
	velocity.z = 0.0
	move_and_slide()
	global_position.z = 0.0

	# a sphere he runs or jumps into is carried ahead of him: it is kept at his surface, so no part of him is ever
	# inside one
	var lv := Game.inst.level
	var lo := global_position.y + R
	var hi := global_position.y + _shape.height - R
	for sp in lv.spheres:
		var c: Vector3 = sp.centre()
		var q := Vector3(global_position.x, clampf(c.y, lo, hi), 0.0)      # the nearest point of his middle line
		var to := c - q
		var reach: float = sp.radius + R + 0.05
		if to.length() < reach:
			var dir := to.normalized() if to.length() > 0.02 else Vector3(facing, 0.0, 0.0)
			sp.shove(q, dir, reach, velocity, facing)

	if Input.is_action_pressed("shoot") and _fire_cd <= 0.0:
		_fire()


func _fire() -> void:
	_fire_cd = FIRE_GAP
	spinning = false                      # firing opens the somersault out
	hero.set_spin(false)
	_firing = 0.7
	hero.snap(facing)                     # a shot does not wait for him to come round: he faces the way it goes
	hero.set_aim(_aim_clip(), true)       # and is in the firing pose at once
	hero.set_aim_angle(atan2(aim.y, absf(aim.x)))
	_shot_aim = aim
	hero.shoot()                          # the bolt leaves from the cannon's mouth as it is drawn: _on_fired


## The bolt, from the cannon's mouth and along his aim. The flash at the mouth rides with him.
func _on_fired(mouth: Vector3) -> void:
	var lv := Game.inst.level
	var dir := Vector3(_shot_aim.x, _shot_aim.y, 0.0)
	var from := Vector3(mouth.x, mouth.y, 0.0)
	if lv.solid_at(from) or lv.solid_at(from + dir * 0.4):
		# hard against a wall: from inside his reach
		from = global_position + Vector3(0, (0.75 if ducking else 1.2), 0) + dir * 0.45
		mouth = Vector3(from.x, from.y, mouth.z)
	Shot.fire(lv, mouth, _shot_aim, SHOT_SPEED)
	Shot.muzzle_flash(self, get_global_transform_interpolated().affine_inverse() * mouth, _shot_aim.angle())


func _process(delta: float) -> void:
	var on_floor := is_on_floor()
	hero.facing = facing
	hero.set_spin(spinning)
	var speed := absf(velocity.x)
	var base := "stand"
	if ducking:
		base = "duck"
	elif not on_floor:
		# aiming straight down in the air his legs are drawn back, out from under the cannon
		base = "air_down" if aim.y < -0.9 else ("jump" if velocity.y > 0.0 else "fall")
	elif speed > 0.6:
		base = "run"
	elif _land > 0.0:
		base = "land"
	hero.set_base(base)
	hero.run(speed if base == "run" else 0.0, delta)
	var clip := _aim_clip()
	if clip == "ready" and base == "run":
		clip = "ready_run"
	hero.set_aim(clip)
	hero.set_aim_angle(atan2(aim.y, absf(aim.x)))


## The upper body's clip: the firing pose along the aim, or, aiming ahead with no shot lately, the cannon at rest.
func _aim_clip() -> String:
	if aim.y > 0.9:
		return "aim_up"
	if aim.y > 0.3:
		return "aim_dup"
	if aim.y < -0.9:
		return "aim_down"
	if aim.y < -0.3:
		return "aim_ddown"
	return "aim_fwd" if _firing > 0.0 else "ready"
