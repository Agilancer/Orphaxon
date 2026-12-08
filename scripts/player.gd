## The diver. Runs, jumps (the longer the button is held, the higher), crouches, aims in eight directions and fires;
## with what he finds he charges shots, jumps again in the air and surges forward.
## He moves in the plane z = 0. His origin is at his feet.
class_name Player
extends CharacterBody3D

const RUN := 8.0
const ACC := 85.0
const ACC_AIR := 55.0
const JUMP_V := 19.0                  # a jump of a little over four tiles
const JUMP2_V := 17.0
const GRAV := 42.0
const GRAV_FALL := 54.0
const FALL_MAX := 27.0
const COYOTE := 0.1                   # seconds after walking off an edge in which a jump still takes
const BUFFER := 0.12                  # seconds before landing in which a jump pressed is remembered
const DASH_V := 23.0
const DASH_T := 0.17
const DASH_CD := 0.55
const FIRE_GAP := 0.14
const CHARGE_T := 0.7
const HURT_T := 1.1
const R := 0.36
const TALL := 1.7
const LOW := 1.0

var facing := 1
var aim := Vector2.RIGHT
var hp := 100.0
var hp_max := 100.0
var controls := true
var crouching := false
var dead := false
var charge := 0.0
var model: HeroModel
var lamp: OmniLight3D
var _shape: CapsuleShape3D
var _col: CollisionShape3D
var _coyote := 0.0
var _buffer := 0.0
var _air_jumps := 0
var _cut := false
var _dash := 0.0
var _dash_cd := 0.0
var _fire_cd := 0.0
var _hurt := 0.0
var _knock := 0.0
var _was_floor := true
var _charged_note := false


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
	model = HeroModel.new()
	add_child(model)
	lamp = OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.86, 0.66)
	lamp.light_energy = 1.3
	lamp.omni_range = 9.0
	lamp.omni_attenuation = 1.2
	lamp.position = Vector3(0, 1.3, 1.6)
	add_child(lamp)


func has(what: String) -> bool:
	return Game.inst.state.abilities.has(what)


## Where his body's middle is (what a blow or a pickup measures to).
func middle() -> Vector3:
	return global_position + Vector3(0, (LOW if crouching else TALL) * 0.5, 0)


## Stands him at a spot, still, for a new room or a new life.
func place(at: Vector3, face := 0) -> void:
	global_position = Vector3(at.x, at.y, 0.0)
	velocity = Vector3.ZERO
	if face != 0:
		facing = face
	_dash = 0.0
	_knock = 0.0
	charge = 0.0
	_set_crouch(false)
	model.snap(facing)


func revive() -> void:
	dead = false
	hp = hp_max
	_hurt = 0.0
	model.visible = true
	set_physics_process(true)


func _set_crouch(on: bool) -> void:
	if on == crouching:
		return
	if not on:
		# room to stand?
		var lv := Game.inst.level
		if lv and (lv.solid_at(global_position + Vector3(-R * 0.8, TALL - 0.1, 0)) or lv.solid_at(global_position + Vector3(R * 0.8, TALL - 0.1, 0))):
			return
	crouching = on
	_shape.height = LOW if on else TALL
	_col.position.y = _shape.height * 0.5


func _physics_process(delta: float) -> void:
	if dead:
		return
	var lv := Game.inst.level
	var ix := 0.0
	var iy := 0.0
	var can := controls and _knock <= 0.0
	if can:
		ix = Input.get_axis("move_left", "move_right")
		iy = Input.get_axis("move_down", "move_up")
	var dx := signf(ix) if absf(ix) > 0.3 else 0.0
	var up := iy > 0.45
	var down := iy < -0.45
	var on_floor := is_on_floor()
	_fire_cd -= delta
	_dash_cd -= delta
	_hurt = maxf(0.0, _hurt - delta)
	_knock = maxf(0.0, _knock - delta)
	_buffer = maxf(0.0, _buffer - delta)
	_coyote = COYOTE if on_floor else maxf(0.0, _coyote - delta)
	if on_floor:
		_air_jumps = 0
		if not _was_floor:
			Sfx.play("land", -12.0)
			model.land()
	_was_floor = on_floor

	if dx != 0.0 and _dash <= 0.0:
		facing = int(dx)
	_set_crouch(on_floor and down and dx == 0.0 and can)

	# the aim: up, up and ahead, ahead, and in the air down and down ahead
	if up:
		aim = Vector2(dx, 1.0).normalized() if dx != 0.0 else Vector2.UP
	elif down and not on_floor:
		aim = Vector2(dx, -1.0).normalized() if dx != 0.0 else Vector2.DOWN
	else:
		aim = Vector2(facing, 0.0)

	# the surge
	if can and has("surge") and Input.is_action_just_pressed("dash") and _dash_cd <= 0.0 and not crouching:
		_dash = DASH_T
		_dash_cd = DASH_CD
		Sfx.play("dash", -6.0)
		Art.burst(get_parent(), middle(), Art.CYAN, 8, 4.0, 0.1, 0.3)
	if _dash > 0.0:
		_dash -= delta
		velocity = Vector3(facing * DASH_V, 0.0, 0.0)
	else:
		var target := 0.0 if crouching else dx * RUN
		if _knock <= 0.0:
			velocity.x = move_toward(velocity.x, target, (ACC if on_floor else ACC_AIR) * delta)
		# jumping
		if can and Input.is_action_just_pressed("jump"):
			_buffer = BUFFER
		if _buffer > 0.0:
			if _coyote > 0.0:
				_jump(JUMP_V)
				Sfx.play("jump", -9.0)
			elif has("jets") and _air_jumps < 1:
				_air_jumps += 1
				_jump(JUMP2_V)
				Sfx.play("jets", -7.0)
				Art.burst(get_parent(), global_position + Vector3(0, 0.2, 0), Art.AMBER, 10, 5.0, 0.1, 0.35)
		if velocity.y > 0.0 and not _cut and not Input.is_action_pressed("jump") and _knock <= 0.0:
			velocity.y *= 0.45
			_cut = true
		velocity.y -= (GRAV if velocity.y > 0.0 else GRAV_FALL) * delta
		velocity.y = maxf(velocity.y, -FALL_MAX)
	velocity.z = 0.0
	move_and_slide()
	global_position.z = 0.0

	# spikes underfoot
	if lv and _hurt <= 0.0:
		for ox in [-R * 0.7, 0.0, R * 0.7]:
			if lv.spike_at(global_position + Vector3(ox, 0.25, 0)):
				hurt(18.0, global_position.x - facing, true)
				break

	_shooting(can)

	# out through a door
	if lv and controls:
		if global_position.x < 0.12 or global_position.x > lv.w - 0.12:
			var side := -1 if global_position.x < 1.0 else 1
			var d := lv.door_on(side, global_position.y)
			if not d.is_empty() and d.to_room != "":
				Game.inst.leave(d)
			else:
				global_position.x = clampf(global_position.x, 0.4, lv.w - 0.4)


func _jump(v: float) -> void:
	velocity.y = v
	_buffer = 0.0
	_coyote = 0.0
	_cut = false
	_set_crouch(false)
	model.jump()


func _shooting(can: bool) -> void:
	if not can:
		charge = 0.0
		return
	var held := Input.is_action_pressed("shoot")
	if has("breaker"):
		if Input.is_action_just_pressed("shoot") and _fire_cd <= 0.0:
			_fire(false)
		if held:
			charge += get_physics_process_delta_time()
			if charge >= CHARGE_T and not _charged_note:
				_charged_note = true
				Sfx.play("charged", -10.0)
		else:
			if charge >= CHARGE_T:
				_fire(true)
			charge = 0.0
			_charged_note = false
	elif held and _fire_cd <= 0.0:
		_fire(false)


func muzzle() -> Vector3:
	return global_position + Vector3(0, 0.72 if crouching else 1.18, 0) + Vector3(aim.x, aim.y, 0) * 0.9


func _fire(big: bool) -> void:
	_fire_cd = FIRE_GAP
	var lv := Game.inst.level
	if lv == null:
		return
	Shot.fire(lv, muzzle(), aim, 30.0 if not big else 24.0, 5.0 if big else 1.0, false, big)
	Sfx.play("blast" if big else "shot", -6.0 if big else -10.0, randf_range(0.96, 1.05))
	model.kick()
	if big:
		Game.inst.shake(0.12)


func hurt(dmg: float, from_x: float, bounce := false) -> void:
	if _hurt > 0.0 or dead or Game.inst.mode != Game.Mode.PLAY:
		return
	hp -= dmg
	_hurt = HURT_T
	_knock = 0.22
	_dash = 0.0
	charge = 0.0
	velocity = Vector3(signf(global_position.x - from_x) * 6.5, 13.0 if bounce else 9.0, 0.0)
	_cut = true
	Sfx.play("hurt", -4.0)
	Game.inst.shake(0.3)
	Art.burst(get_parent(), middle(), Art.RED, 10, 5.0, 0.1, 0.35)
	if hp <= 0.0:
		hp = 0.0
		dead = true
		model.visible = false
		Art.burst(get_parent(), middle(), Art.AMBER, 28, 9.0, 0.16, 0.9)
		Sfx.play("death")
		Game.inst.player_died()


func heal(amount: float) -> void:
	hp = minf(hp_max, hp + amount)


func _process(delta: float) -> void:
	if dead:
		return
	model.blink = _hurt > 0.0
	model.pose(delta, {"vx": velocity.x, "vy": velocity.y, "floor": is_on_floor(), "crouch": crouching, "aim": aim,
		"facing": facing, "charge": clampf(charge / CHARGE_T, 0.0, 1.0) if has("breaker") else 0.0, "dash": _dash > 0.0})
