## The hero. He runs, jumps (the longer the button is held, the higher; a jump made while moving is a somersault),
## ducks, aims the arm cannon five ways and fires it.
##   up              aims straight up                up + a direction      aims 45 up, running or in the air
##   down, standing  ducks                           down + a direction    aims 45 down
##   down, in the air  aims straight down
## He moves in the plane z = 0. His origin is at his feet.
##
## In the game itself (World) he can also be hurt, be taken by the hand, be picked up and put down, and, once he has been
## to the suit booth, hold a shot back to charge it. What else he can do is what he has found (`gear`): boots that jump
## again in the air, a harness that throws him along level, a glove that holds on to walls, heads for the cannon (Beam),
## charges to fire from it.
class_name Player
extends CharacterBody3D

signal hurt_by(amount: int)
signal beam_changed
signal out_of(what: String)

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
const CHARGE := 0.85                  # seconds the button is held for a charged shot
const CHARGED := 4                    # what one does, against an ordinary bolt's 1
const JUMP_AGAIN := 17.0              # the second jump, in the air
const DASH := 25.0                    # metres a second, level, with the harness
const DASH_T := 0.17                  # seconds of it
const DASH_GAP := 0.45                # seconds until the next
const SLIDE := 3.2                    # how fast he slides down a wall he holds on to
const FAN := 0.16                     # radians between the three bolts of the three-way head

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
var can_charge := false
var charge := 0.0                     # seconds the button has been held
var safe := 0.0                       # seconds in which nothing hurts him, after something has
var held: Node3D                      # whoever has him by the hand
var hand_pull := 0.0                  # the way they are going, metres a second
var carried := false                  # off his feet, in somebody's arms: they say where he is
var _tug := 0.0                       # how long he has been pulling away
var _power := 1
var _orb: Node3D                      # the light gathering at the cannon's mouth
var _orb_kind := -1
var gear := {}                        # what he has found: "boots", "dash", "claw", "plate" and the cannon's heads
var beam := Beam.PLAIN
var missiles := 0
var missiles_most := 0
var dashing := 0.0
var _dash_cd := 0.0
var _dash_dir := 1
var _again := false                   # the jump in the air is still to be had
var _wall := 0                        # the side of him a wall is on that he holds
var _sink := 0.0                       # seconds in which galleries do not hold him
var _through := {}                     # the galleries he passes through now
var _rocket := false                  # the shot now leaving is a missile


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
	# above, brings out its plates. It must not shine on them: the armour is so dark that the white of the shine would
	# be stronger than the purple, and he would look grey
	lamp = OmniLight3D.new()
	lamp.light_energy = 12.0
	lamp.light_color = Color(0.94, 0.85, 1.0)
	lamp.light_specular = 0.0
	lamp.omni_range = 8.0
	lamp.omni_attenuation = 0.8
	lamp.light_cull_mask = 2
	lamp.position = Vector3(0.9, 2.3, 3.4)
	add_child(lamp)


func place(at: Vector3) -> void:
	global_position = Vector3(at.x, at.y, 0.0)
	velocity = Vector3.ZERO
	reset_physics_interpolation()         # put there, not slid there


## What he has, as the saved game has it.
func outfit(state: Dictionary) -> void:
	can_charge = state.charge
	gear = state.gear
	missiles = state.missiles
	missiles_most = state.missiles_most
	set_beam(state.beam)


func set_beam(k: int) -> void:
	if k != Beam.PLAIN and not gear.has(Beam.KEYS[k]):
		k = Beam.PLAIN
	beam = k
	charge = 0.0
	hero.set_arm(Beam.look(k).arm, Beam.look(k).glow)
	beam_changed.emit()


## The next head he has, round to the plain one again.
func next_beam(by := 1) -> void:
	for i in range(1, Beam.KEYS.size()):
		var k := posmod(beam + i * by, Beam.KEYS.size())
		if k == Beam.PLAIN or gear.has(Beam.KEYS[k]):
			if k != beam:
				set_beam(k)
			return


## Something has hurt him: he is thrown back, and for a moment nothing else can.
func hurt(amount: int, from: Vector3) -> void:
	if safe > 0.0 or carried or not Game.inst.playing:
		return
	safe = 1.3
	dashing = 0.0
	let_go()
	spinning = false
	_set_duck(false)
	velocity = Vector3(9.0 if global_position.x >= from.x else -9.0, 9.0, 0.0)
	_cut = true
	hurt_by.emit(amount)


func take_hand(who: Node3D, pull: float) -> void:
	held = who
	hand_pull = pull
	_tug = 0.0


func let_go() -> void:
	var who := held
	held = null
	if is_instance_valid(who) and who.has_method("lost_hand"):
		who.lost_hand()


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
	var playing := Game.inst.playing
	safe = maxf(0.0, safe - delta)
	if carried:
		velocity = Vector3.ZERO
		spinning = false
		charge = 0.0
		return
	var ix := Input.get_axis("move_left", "move_right") if playing else 0.0
	var iy := Input.get_axis("move_down", "move_up") if playing else 0.0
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

	if on_floor:
		_again = true
	_dash_cd -= delta
	if playing:
		_heads()
		if gear.has("dash") and Input.is_action_just_pressed("dash") and _dash_cd <= 0.0 and held == null:
			_start_dash(dx)
	if dx != 0.0 and dashing <= 0.0:
		facing = int(dx)
	_set_duck(on_floor and down and dx == 0.0 and dashing <= 0.0)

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
	if held != null:
		# they have his left hand, and walk: he goes with them, until he pulls the other way
		if dx != 0.0 and dx != signf(hand_pull):
			_tug += delta
			target = dx * 0.5
			if _tug > 0.22:
				let_go()
		else:
			_tug = 0.0
			target = hand_pull
	velocity.x = move_toward(velocity.x, target, (ACC if on_floor else ACC_AIR) * delta)
	if playing and Input.is_action_just_pressed("jump"):
		_buffer = BUFFER
		if held != null:
			let_go()
	_sink = maxf(0.0, _sink - delta)
	if _buffer > 0.0 and on_floor and down and _on_deck():
		_sink = 0.22                                       # down through the gallery he stands on
		_buffer = 0.0
		_coyote = 0.0
		_again = true
	if _buffer > 0.0 and _coyote > 0.0:
		velocity.y = JUMP_V
		_buffer = 0.0
		_coyote = 0.0
		_cut = false
		_set_duck(false)
		spinning = dx != 0.0 and not up and not down       # a jump made on the move is a somersault
	elif _buffer > 0.0 and _wall != 0:
		# off the wall he holds
		velocity = Vector3(-_wall * RUN * 1.05, JUMP_V * 0.94, 0.0)
		facing = -_wall
		_wall = 0
		_buffer = 0.0
		_cut = false
		spinning = true
		_kick_off(Vector3(-facing * 0.35, 0.9, 0.0), PI * 0.5 * (1.0 - facing))
	elif _buffer > 0.0 and _again and gear.has("boots") and not on_floor and held == null:
		velocity.y = JUMP_AGAIN
		_again = false
		_buffer = 0.0
		_cut = false
		dashing = 0.0
		spinning = not up and not down
		hero.set_spin(false)                               # the somersault begins again
		_kick_off(Vector3.ZERO, -PI * 0.5)
	if velocity.y > 0.0 and not _cut and not Input.is_action_pressed("jump"):
		velocity.y *= 0.45
		_cut = true
	velocity.y -= (GRAV if velocity.y > 0.0 else GRAV_FALL) * delta
	velocity.y = maxf(velocity.y, -FALL_MAX)
	velocity.z = 0.0
	# with the glove he holds on to a wall he presses against, and slides
	_wall = 0
	if gear.has("claw") and not on_floor and dx != 0.0 and is_on_wall() and velocity.y < 2.0 and get_wall_normal().x * dx < -0.5:
		_wall = int(dx)
		_again = true
		spinning = false
		velocity.y = maxf(velocity.y, -SLIDE)
	if dashing > 0.0:
		dashing -= delta
		velocity = Vector3(_dash_dir * DASH, 0.0, 0.0)
		if dashing <= 0.0 or is_on_wall():
			dashing = 0.0
			velocity.x = _dash_dir * RUN
		_streak()
	_decks()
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

	if playing and Input.is_action_just_pressed("missile") and missiles_most > 0 and _fire_cd <= 0.0:
		if missiles > 0:
			missiles -= 1
			_rocket = true
			_fire()
			_fire_cd = 0.32
		else:
			out_of.emit("missiles")
	if can_charge:
		_charging(delta, playing)
	elif playing and Input.is_action_pressed("shoot") and _fire_cd <= 0.0:
		_fire()


## The galleries hold him only from above.
func _decks() -> void:
	var r := Game.inst.level as Room
	if r == null:
		return
	for d in r.decks:
		var open: bool = _sink > 0.0 or global_position.y < float(d.get_meta("top")) - 0.07
		if open != _through.has(d):
			if open:
				add_collision_exception_with(d)
				_through[d] = true
			else:
				remove_collision_exception_with(d)
				_through.erase(d)


func _on_deck() -> bool:
	for i in get_slide_collision_count():
		var c := get_slide_collision(i).get_collider() as Node
		if c != null and c.has_meta("top"):
			return true
	return false


## With the charge shot: a press fires at once, holding on gathers light at the cannon's mouth, and letting go when it
## is full sends that.
func _charging(delta: float, playing: bool) -> void:
	var on := playing and Input.is_action_pressed("shoot")
	if on and Input.is_action_just_pressed("shoot") and _fire_cd <= 0.0:
		_fire()
	if on:
		charge += delta
		if charge > 0.25:
			_firing = maxf(_firing, 0.2)
	else:
		if playing and charge >= CHARGE:
			_fire(CHARGED)
		charge = 0.0


## Changing the head: the next one, or one by its number.
func _heads() -> void:
	if Input.is_action_just_pressed("beam"):
		next_beam()
	for k in Beam.KEYS.size():
		if Input.is_action_just_pressed("beam_%d" % (k + 1)) and k != beam and (k == Beam.PLAIN or gear.has(Beam.KEYS[k])):
			set_beam(k)


func _start_dash(dx: float) -> void:
	_dash_dir = int(dx) if dx != 0.0 else facing
	facing = _dash_dir
	dashing = DASH_T
	_dash_cd = DASH_T + DASH_GAP
	_cut = true
	spinning = false
	_set_duck(false)
	safe = maxf(safe, DASH_T)
	Shot.ring(get_parent(), global_position + Vector3(0, 1.0, 0.2), 0.0, 0.5, 2.0, 0.25, 0.8, Beam.ICE)


## A little light left behind him where he has been.
func _streak() -> void:
	var m := Art.soft(Color(0.55, 0.88, 1.0, 0.5), false)
	var q := Art.part(get_parent(), Art.quad(Vector2(1.5, 2.1)), m, global_position + Vector3(0, 0.95, -0.25))
	var tw := q.create_tween()
	tw.tween_property(m, "albedo_color:a", 0.0, 0.22)
	tw.tween_callback(q.queue_free)


func _kick_off(at: Vector3, angle: float) -> void:
	Shot.ring(get_parent(), global_position + at + Vector3(0, 0.05, 0.2), angle, 0.3, 1.5, 0.24, 0.9, Beam.ICE)
	Shot.spray(get_parent(), global_position + at + Vector3(0, 0.1, 0.2), angle, 12, 50.0, 7.0, 0.3, Beam.ICE)


func _fire(power := 1) -> void:
	_fire_cd = FIRE_GAP
	_power = power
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
	var here := get_global_transform_interpolated().affine_inverse() * mouth
	if _rocket:
		_rocket = false
		Missile.fire_one(lv, mouth, _shot_aim).low = ducking
		Shot.muzzle_flash(self, here, _shot_aim.angle(), Beam.PLASMA)
		return
	for i in ([-1, 0, 1] if beam == Beam.THREE else [0]):
		var s := Shot.fire(lv, mouth, _shot_aim.rotated(i * FAN), SHOT_SPEED, _power, beam)
		s.low = ducking
	Shot.muzzle_flash(self, here, _shot_aim.angle(), beam)


func _process(delta: float) -> void:
	hero.visible = safe <= 0.0 or carried or fmod(safe, 0.14) < 0.09
	_glow_charge()
	var on_floor := is_on_floor() or carried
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


func _glow_charge() -> void:
	var k := clampf((charge - 0.2) / (CHARGE - 0.2), 0.0, 1.0) if can_charge else 0.0
	if k <= 0.0:
		if _orb != null:
			_orb.visible = false
		return
	if _orb_kind != beam and _orb != null:
		_orb.queue_free()
		_orb = null
	if _orb == null:
		_orb_kind = beam
		var glow: Color = Beam.look(beam).glow
		_orb = Node3D.new()
		_orb.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(_orb)
		Art.part(_orb, Art.sphere(0.5, 16), Shot.plasma(beam), Vector3.ZERO, Vector3.ZERO, Vector3(0.34, 0.34, 0.2))
		Art.part(_orb, Art.quad(Vector2(1.5, 1.5)), Art.soft(Color(glow, 0.7), false), Vector3(0, 0, -0.1))
		var l := OmniLight3D.new()
		l.light_color = glow
		l.light_energy = 1.6
		l.omni_range = 4.0
		l.position.z = 0.6
		_orb.add_child(l)
	_orb.visible = true
	var full := k >= 1.0
	var t := Time.get_ticks_msec() * 0.001
	_orb.scale = Vector3.ONE * (0.25 + 0.75 * k + (0.14 * sin(t * 38.0) if full else 0.0))
	_orb.global_position = hero.muzzle()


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
