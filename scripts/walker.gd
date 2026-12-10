## One of the people in the line. They are dead and do not know it. The rules they keep are in story/STORY.md, and the
## story is only fair as long as the game keeps them too:
##   they never hurt him; one that reaches him takes his left hand and leads him toward the lighter, and he can pull free
##   the called ones (56 to 72) walk to the pad, the others stand on their numbers and turn their heads
##   a bolt knocks one down and cannot kill it; only a shot fired ducking, into one already on the floor, does that
##   they are never in the way, they leave nothing but their tin, and they never come back
class_name Walker
extends Foe

enum { STAND, WALK, HOLD, DOWN }

const PACE := 1.21
const REACH := 0.95
const ASLEEP := 5.5                   # seconds one lies before it gets up

var number := 56
var called := false
var lying := false                    # on a bunk, or the floor: not knocked there
var state := STAND
var stop_x := 0.0                     # a called one walks this far, and then stands on its number
var wake := INF                       # it sets out when he is as near as this
var _down := 0.0
var _cool := 0.0
var _near := 0.0
var _yaw := -1.0
var _t := 0.0


static func at(w: World, r: Room, p: Vector2, n: int, call_x := INF) -> Walker:
	var c := Walker.new()
	c.number = n
	c.called = call_x != INF
	c.stop_x = call_x
	c.hp = 1
	c.drops = false
	c.half = Vector2(0.34, 0.9)
	c.mid = Vector2(0.0, 0.92)
	c._t = n * 0.77
	Foe.put(c, w, r, p)
	c.model("husk", 0.92 + 0.11 * absf(sin(n * 5.13)))
	c.state = WALK if c.called and p.x > call_x + 0.3 else STAND
	c.anim.play("walk" if c.state == WALK else "idle")
	c.anim.seek(fmod(n * 1.37, 2.2))
	c.anim.speed_scale = 1.0 if c.state == WALK else 0.55
	c.body.rotation.y = c._yaw
	return c


func _reaches(at_: Vector3, r: float) -> bool:
	if state == DOWN:
		var d := at_ - global_position
		return absf(d.x) < 0.75 + r and d.y > -0.2 and d.y < 1.02 + r * 0.5
	return super(at_, r)


func hit(shot: Shot) -> void:
	if state == DOWN:
		# it is only finished by someone who has stopped, ducked and meant it
		if shot.low and _down > 0.5 and absf(world.player.global_position.x - global_position.x) < 2.4:
			Shot.flash(room, shot.position + Vector3(0, 0, 0.5), 0.35, shot.vel.angle())
			die(shot.vel.normalized())
		else:
			_down = minf(_down, 0.3)
			Shot.flash(room, shot.position + Vector3(0, 0, 0.5), 0.25, shot.vel.angle())
		return
	if state == HOLD:
		world.player.let_go()
	flash()
	Shot.flash(room, shot.position + Vector3(0, 0, 0.5), 0.35, shot.vel.angle())
	state = DOWN
	_down = 0.0
	anim.play("downed", 0.28)
	anim.speed_scale = 0.6
	show_number()


## Its number, in the paint of the floor, for two seconds.
func show_number() -> void:
	var mi := Paint.number(number, Vector3(0, 1.9, 0.6), Color(0.95, 0.94, 0.9), 0.75)
	mi.rotation = Vector3(PI * 0.5, 0, 0)
	var m := mi.material_override.duplicate() as StandardMaterial3D
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.no_depth_test = true
	mi.material_override = m
	add_child(mi)
	var tw := mi.create_tween()
	tw.tween_interval(1.6)
	tw.tween_property(m, "albedo_color:a", 0.0, 0.5)
	tw.tween_callback(mi.queue_free)


func die(dir: Vector2) -> void:
	dead = true
	room.targets.erase(self)
	world.killed(self)
	anim.speed_scale = 0.0
	Art.burst(room, global_position + Vector3(0, 0.5, 0.3), Color(0.5, 0.5, 0.46), 26, 3.0, 0.05, 0.9)
	var tw := create_tween()
	tw.tween_property(body, "scale", Vector3(1.0, 0.02, 1.0), 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(queue_free)
	var _unused := dir


func lost_hand() -> void:
	if state == HOLD:
		_cool = 2.6
		state = WALK if called and position.x > stop_x + 0.3 else STAND
		anim.play("walk" if state == WALK else "idle", 0.3)


func tick(delta: float) -> void:
	_t += delta
	_cool = maxf(0.0, _cool - delta)
	var p := world.player
	var dx := p.global_position.x - position.x
	var level := absf(p.global_position.y - position.y) < 1.1
	if state == DOWN:
		_down += delta
		if _down > ASLEEP and not lying:
			state = WALK if called and position.x > stop_x + 0.3 else STAND
			_cool = 1.0
			anim.play("walk" if state == WALK else "idle", 0.7)
			anim.speed_scale = 1.0 if state == WALK else 0.55
		return
	if state == HOLD:
		if not level or absf(dx) > 1.7:
			p.let_go()
			return
		if called:
			var x := p.global_position.x - 0.72
			position.x = move_toward(position.x, x, 2.6 * delta)
			if position.x <= stop_x:
				p.let_go()
		_floor()
		return
	# someone within reach: at once if it was coming for him, after a while if he only stands too near
	var could := level and p.held == null and not p.carried and _cool <= 0.0 and p.is_on_floor() and absf(dx) < REACH
	_near = _near + delta if could and (state == WALK or absf(p.velocity.x) < 1.0) else 0.0
	if _near > (0.1 if state == WALK else 0.9):
		_near = 0.0
		state = HOLD
		anim.play("walk" if called else "idle", 0.25)
		p.take_hand(self, -PACE if called else 0.0)
		return
	if state == WALK:
		if wake != INF:
			if absf(dx) > wake:
				anim.speed_scale = 0.0
				return
			wake = INF
			anim.speed_scale = 1.0
		position.x -= PACE * delta
		if position.x < 0.5:
			world.gone_home(self)
			return
		if position.x <= stop_x:
			position.x = stop_x
			state = STAND
			anim.play("idle", 0.4)
			anim.speed_scale = 0.55
		_floor()


func _floor() -> void:
	for i in 12:
		if room.solid_at(position + Vector3(0, 0.02, 0)):
			position.y += 0.03
		elif not room.solid_at(position - Vector3(0, 0.04, 0)):
			position.y -= 0.03
		else:
			return


func _process(delta: float) -> void:
	super(delta)
	if dead:
		return
	var p := world.player.global_position
	var dx := p.x - global_position.x
	var close := clampf(1.0 - (absf(dx) - 1.2) / 5.0, 0.0, 1.0) if absf(p.y - global_position.y) < 3.0 else 0.0
	var want := -1.0
	if state == WALK or state == HOLD:
		want = -1.35
	_yaw = lerpf(_yaw, want, 1.0 - exp(-delta * 4.0))
	body.rotation.y = _yaw
	# the head turns after him; the hand comes up, open, as it did at the door
	var to := clampf(wrapf((PI * 0.5 if dx > 0.0 else -PI * 0.5) - _yaw, -PI, PI), -1.15, 1.15)
	var on := 0.0 if state == DOWN else close
	rig.look = rig.look.lerp(Vector2(to * on, 0.0), 1.0 - exp(-delta * 2.2))
	var hand := 0.0
	if state == WALK:
		hand = 0.55 + 0.45 * close
	elif state == STAND:
		hand = smoothstep(0.55, 0.9, close)
	elif state == HOLD:
		hand = 1.0
	rig.reach = lerpf(rig.reach, hand, 1.0 - exp(-delta * 3.0))
	rig.reach_up = -0.12 + 0.04 * sin(_t * 1.3)
