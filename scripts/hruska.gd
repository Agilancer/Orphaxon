## Hruska, number 212, a loader, who asked for the last place because somebody has to shut the door. He still has his back
## against it. He does not hurt anyone: a man with no number who comes past the end of the line is picked up, carried
## back, set down on STAND HERE and left. The noise brings the animals, and he goes for those too.
## Put down three times, the third time he stays sitting, and his hand comes off the door.
class_name Hruska
extends Foe

enum { GUARD, COME, CARRY, BACK, DOWN, SWAT, SAT }

const PACE := 2.5
const ROUND := [12, 14, 16]           # what it takes each time
const LIES := [3.2, 4.6]              # seconds he stays down, the first two times

var state := GUARD
var home := 0.0                       # in front of the door
var mark := 0.0                       # STAND HERE
var line := 0.0                       # past this, one is out of the line
var round_ := 0
var _clock := 0.0
var _yaw := -1.1
var _prey: Foe
var _busy := 0.0
var _hits := 0


static func at(w: World, r: Room, p: Vector2, mark_x: float, line_x: float) -> Hruska:
	var c := Hruska.new()
	c.home = p.x
	c.mark = mark_x
	c.line = line_x
	c.hp = ROUND[0]
	c.drops = false
	c.half = Vector2(0.62, 1.15)
	c.mid = Vector2(0.0, 1.2)
	Foe.put(c, w, r, p)
	c.model("brute", 1.06)
	c.anim.play("walk")
	c.anim.seek(0.55, true)
	c.anim.speed_scale = 0.0
	return c


## As he is when somebody comes back later: sitting by the open door.
func sit() -> void:
	state = SAT
	round_ = 3
	anim.play("downed")
	anim.speed_scale = 0.5
	position.x = home - 0.6


func _reaches(at_: Vector3, r: float) -> bool:
	if state == DOWN or state == SAT:
		var d := at_ - global_position
		return absf(d.x) < 0.95 + r and d.y > -0.2 and d.y < 1.12 + r * 0.5
	return super(at_, r)


func hit(shot: Shot) -> void:
	Shot.flash(room, shot.position + Vector3(0, 0, 0.5), 0.35, shot.vel.angle())
	if state == DOWN:
		return
	if state == SAT:
		# the same choice as with all of them: ducked down beside him, and meant
		if shot.low and _clock > 1.0 and absf(world.player.global_position.x - global_position.x) < 2.4:
			_hits += shot.power
			flash()
			if _hits >= 3:
				world.killed(self)
				_go()
		return
	flash()
	hp -= shot.power
	world.hruska_hit()
	if hp <= 0:
		if state == CARRY:
			_put_down()
		round_ += 1
		_clock = 0.0
		anim.speed_scale = 0.8
		anim.play("downed", 0.35)
		if round_ >= 3:
			state = SAT
			world.hruska_sat(self)
		else:
			state = DOWN
			hp = ROUND[round_]


var number := 212
func _go() -> void:
	dead = true
	room.targets.erase(self)
	anim.speed_scale = 0.0
	Art.burst(room, global_position + Vector3(0, 0.6, 0.4), Color(0.5, 0.5, 0.46), 34, 3.4, 0.06, 1.0)
	var tw := create_tween()
	tw.tween_property(body, "scale", Vector3(1.0, 0.02, 1.0), 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(queue_free)


func _walk(x: float, pace: float, delta: float) -> bool:
	var d := x - position.x
	position.x += clampf(d, -pace * delta, pace * delta)
	anim.speed_scale = pace / 1.76
	if anim.current_animation != "walk":
		anim.play("walk", 0.25)
	if absf(d) > 0.05:
		_face(d, delta)
	return absf(d) < 0.08


func _face(d: float, delta: float) -> void:
	_yaw = lerpf(_yaw, 1.3 if d > 0.0 else -1.3, 1.0 - exp(-delta * 6.0))


func _stand(delta: float) -> void:
	if anim.current_animation != "walk":
		anim.play("walk", 0.3)
	anim.speed_scale = lerpf(anim.speed_scale, 0.0, 1.0 - exp(-delta * 8.0))
	_yaw = lerpf(_yaw, -1.05, 1.0 - exp(-delta * 3.0))


func tick(delta: float) -> void:
	_clock += delta
	var p := world.player
	var dx := p.global_position.x - position.x
	var quick := 1.0 - 0.14 * round_                                # each time he is a little slower
	match state:
		GUARD:
			_stand(delta)
			_look_for_prey()
			if p.global_position.x > line and not p.carried:
				state = COME
		COME:
			_look_for_prey()
			_walk(p.global_position.x, PACE * 1.15 * quick, delta)
			if absf(dx) < 1.15 and p.global_position.y < position.y + 1.9 and not p.carried:
				p.let_go()
				p.carried = true
				state = CARRY
				_clock = 0.0
			elif p.global_position.x < line - 1.5:
				state = BACK
		CARRY:
			if _walk(mark + 0.8, PACE * 1.4, delta) or _clock > 7.0:
				_put_down()
				state = BACK
				_clock = 0.0
			else:
				var front := signf(sin(_yaw))
				p.global_position = Vector3(position.x + front * 0.75, position.y + lerpf(0.0, 0.95, minf(1.0, _clock / 0.35)), 0.0)
				p.facing = -int(front) if front != 0.0 else 1
		BACK:
			_look_for_prey()
			if _walk(home, PACE * quick, delta):
				state = GUARD
			elif _clock > 1.2 and p.global_position.x > line and absf(dx) < 5.0:
				state = COME
		SWAT:
			_busy += delta
			if is_instance_valid(_prey) and not _prey.dead:
				_face(_prey.position.x - position.x, delta)
				if _busy > 0.55:
					_prey.drops = true
					_prey.hp = 0
					_prey.die(Vector2(signf(_prey.position.x - position.x), 0.4))
			# whoever else is in the way of that arm is pushed, not struck
			if _busy > 0.5 and _busy < 0.7 and absf(dx) < 1.9 and p.is_on_floor() and not p.carried:
				p.velocity = Vector3(signf(dx) * 11.0, 7.0, 0.0)
			if _busy > 1.25:
				state = BACK
				_clock = 0.0
		DOWN:
			if _clock > LIES[round_ - 1]:
				state = BACK
				_clock = 0.0
				anim.play("walk", 0.8)
		SAT:
			pass


func _put_down() -> void:
	var p := world.player
	p.carried = false
	p.place(Vector3(position.x - 0.7 if position.x - 0.7 > mark - 1.0 else mark, position.y + 0.05, 0.0))
	p.facing = 1


func _look_for_prey() -> void:
	for t in room.targets:
		if t is Foe and not (t is Walker) and t != self and not t.dead:
			var d: Vector3 = t.centre() - centre()
			if absf(d.x) < 1.9 and absf(d.y) < 1.8:
				_prey = t
				_busy = 0.0
				state = SWAT
				anim.play("slash", 0.15)
				anim.speed_scale = 2.4
				return


func _process(delta: float) -> void:
	super(delta)
	if dead:
		return
	body.rotation.y = _yaw
	var p := world.player.global_position
	var d := p.x - global_position.x
	var to := clampf(wrapf((PI * 0.5 if d > 0.0 else -PI * 0.5) - _yaw, -PI, PI), -0.9, 0.9)
	rig.look = rig.look.lerp(Vector2(to if state == GUARD else 0.0, 0.0), 1.0 - exp(-delta * 2.0))
	# his hand on the door, until it is not
	rig.reach = lerpf(rig.reach, 1.0 if state == CARRY else 0.0, 1.0 - exp(-delta * 7.0))
	rig.reach_up = -0.1
