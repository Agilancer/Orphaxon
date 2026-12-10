## A beetle the size of a cart. What he fires glances off the plate it carries before it; behind that it is soft. It comes at
## him head down, and does not stop until something stops it.
class_name Beetle
extends Foe

enum { WALK, PAW, RUSH, DAZED }

var state := WALK
var _t := 0.0
var _way := 1.0


static func at(w: World, r: Room, p: Vector2, way := 1.0) -> Beetle:
	var c := Beetle.new()
	c.hp = 14
	c.bite = 24
	c.half = Vector2(1.05, 0.66)
	c.mid = Vector2(0, 0.68)
	c.chill = 6.0
	c._way = signf(way)
	Foe.put(c, w, r, p)
	c.model("beetle")
	c.anim.play("walk")
	return c


func hit(shot: Shot) -> void:
	var ahead := shot.vel.x * _way < -2.0
	if ahead and state != DAZED and frozen <= 0.0 and not shot.charged and not shot is Missile and shot.kind != Beam.PLASMA:
		# off the plate and away
		Shot.impact(room, shot.position, shot.vel.normalized(), shot.kind)
		if shot.kind == Beam.ICE:
			cold += shot.power * 0.5
			if cold >= chill:
				freeze(ICE_LASTS)
		if state == WALK:
			_paw()
		return
	super(shot)


func _paw() -> void:
	state = PAW
	_t = 0.0


func tick(delta: float) -> void:
	_t += delta
	var him := world.player.global_position
	var d := him.x - position.x
	match state:
		WALK:
			pace.x = 1.3 * _way
			go_on_foot(delta)
			if blocked:
				_way = -_way
			anim.speed_scale = 1.0
			if absf(d) < 10.0 and absf(him.y - position.y) < 2.2 and _t > 0.8 and sees(centre(), him + Vector3(0, 1, 0)):
				_way = signf(d)
				_paw()
		PAW:
			pace.x = 0.0
			go_on_foot(delta)
			anim.speed_scale = 0.0
			body.position.x = -_way * 0.35 * sin(minf(1.0, _t / 0.6) * PI * 0.5) + 0.04 * sin(_t * 60.0)
			body.rotation.z = -_way * 0.10
			if fmod(_t, 0.2) < delta:
				Art.burst(room, position + Vector3(-_way * 0.8, 0.1, 0.4), Color(0.34, 0.29, 0.25), 6, 3.0, 0.07, 0.4)
			if _t > 0.65:
				state = RUSH
				_t = 0.0
		RUSH:
			body.position.x = 0.0
			pace.x = 11.5 * _way
			go_on_foot(delta, false)
			anim.speed_scale = 4.0
			if blocked and _t > 0.05:
				state = DAZED
				_t = 0.0
				world._shake = maxf(world._shake, 0.3)
				Art.burst(room, position + Vector3(_way * 1.1, 0.9, 0.4), Color(0.4, 0.36, 0.33), 18, 7.0, 0.1, 0.6)
			elif _t > 1.7:
				state = WALK
				_t = 0.0
		DAZED:
			pace.x = -_way * maxf(0.0, 2.5 - _t * 6.0)
			go_on_foot(delta)
			anim.speed_scale = 0.4
			body.rotation.z = lerp_angle(body.rotation.z, _way * 0.42, 1.0 - exp(-delta * 9.0))
			body.position.y = 0.2
			if _t > 1.7:
				body.position.y = 0.0
				state = WALK
				_t = 0.0
	if state != DAZED and state != PAW:
		body.rotation.z = lerp_angle(body.rotation.z, 0.0, 1.0 - exp(-delta * 9.0))
	head_for(_way, 1.0 - exp(-delta * 10.0))
	if state != DAZED:
		touch()
