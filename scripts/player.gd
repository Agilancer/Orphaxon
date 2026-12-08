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
const TALL := 1.75
const LOW := 1.15

var facing := 1
var aim := Vector2.RIGHT
var ducking := false
var spinning := false
var hero: Hero
var _shape: CapsuleShape3D
var _col: CollisionShape3D
var _coyote := 0.0
var _buffer := 0.0
var _cut := false
var _fire_cd := 0.0
var _was_floor := true
var _land := 0.0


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
	# his armour is dark: a light of his own, toward the camera, brings out its plates
	var lamp := OmniLight3D.new()
	lamp.light_energy = 2.2
	lamp.omni_range = 7.0
	lamp.omni_attenuation = 1.1
	lamp.position = Vector3(0.6, 1.5, 3.2)
	add_child(lamp)


func place(at: Vector3) -> void:
	global_position = Vector3(at.x, at.y, 0.0)
	velocity = Vector3.ZERO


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

	if Input.is_action_pressed("shoot") and _fire_cd <= 0.0:
		_fire()


func _fire() -> void:
	_fire_cd = FIRE_GAP
	spinning = false                      # firing opens the somersault out
	hero.set_spin(false)
	hero.recoil()
	# from the cannon's mouth, but never from inside a wall he is standing against
	var chest := global_position + Vector3(0, (0.75 if ducking else 1.2), 0)
	var from := hero.muzzle()
	from.z = 0.0
	var lv := Game.inst.level
	if lv.solid_at(from) or from.distance_to(chest) > 1.6:
		from = chest + Vector3(aim.x, aim.y, 0) * 0.5
	Shot.fire(lv, from, aim, SHOT_SPEED)


func _process(_delta: float) -> void:
	var on_floor := is_on_floor()
	hero.facing = facing
	hero.set_spin(spinning)
	var speed := absf(velocity.x)
	var base := "stand"
	if ducking:
		base = "duck"
	elif not on_floor:
		base = "jump" if velocity.y > 0.0 else "fall"
	elif speed > 0.6:
		base = "run"
	elif _land > 0.0:
		base = "land"
	hero.set_base(base)
	hero.run_rate(clampf(speed / RUN, 0.5, 1.2) * 1.15)
	var a := "aim_fwd"
	if aim.y > 0.9:
		a = "aim_up"
	elif aim.y > 0.3:
		a = "aim_dup"
	elif aim.y < -0.9:
		a = "aim_down"
	elif aim.y < -0.3:
		a = "aim_ddown"
	hero.set_aim(a)
