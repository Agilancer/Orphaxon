## A dog, as the safety office has it: shy. It keeps its distance and will not let him out of its sight; a shot, or a man
## who comes at it, and it springs.
class_name Stalker
extends Foe

enum { WATCH, CROUCH, LEAP, REST }

const WALK := 2.3
const NEAR := 4.6

var state := WATCH
var _t := 0.0
var _way := 1.0
var _eyes: OmniLight3D


static func at(w: World, r: Room, p: Vector2, way := 1.0) -> Stalker:
	var c := Stalker.new()
	c.hp = 9
	c.bite = 22
	c.half = Vector2(0.95, 0.62)
	c.mid = Vector2(0, 0.68)
	c.chill = 5.0
	c._way = way
	Foe.put(c, w, r, p)
	c.model("stalker")
	c.anim.play("walk")
	var l := OmniLight3D.new()
	l.light_color = Color(0.85, 1.0, 0.35)
	l.light_energy = 0.5
	l.omni_range = 2.2
	l.position = Vector3(0, 1.1, 0.8)
	c.add_child(l)
	c._eyes = l
	return c


func hit(shot: Shot) -> void:
	super(shot)
	if not dead and state == WATCH:
		_crouch()


func _crouch() -> void:
	state = CROUCH
	_t = 0.0


func tick(delta: float) -> void:
	_t += delta
	var him := world.player.global_position
	var d := him.x - position.x
	var far := absf(d)
	var level_ := absf(him.y - position.y) < 4.5
	match state:
		WATCH:
			if d != 0.0:
				_way = signf(d)
			var see := far < 13.0 and level_ and sees(centre(), him + Vector3(0, 1, 0))
			var want := 0.0
			if see:
				# it walks with him, no nearer than it likes and no farther than it can see
				want = WALK if far > 8.5 else (-WALK if far < 6.5 else 0.0)
				if far < NEAR or (world.since_shot < 0.25 and _t > 0.6):
					_crouch()
			else:
				want = WALK * 0.6 * signf(sin(_t * 0.7 + position.x))
				_way = signf(want) if want != 0.0 else _way
				pace.x = want
				go_on_foot(delta)
				anim.speed_scale = 0.8
				head_for(_way, 1.0 - exp(-delta * 7.0))
				touch()
				return
			pace.x = want * _way
			go_on_foot(delta)
			if blocked and want < 0.0 and far < 5.5:
				_crouch()                                  # nowhere left to back away to
			anim.speed_scale = (1.3 if want > 0.0 else -1.1) if want != 0.0 and not blocked else 0.15
		CROUCH:
			pace.x = 0.0
			go_on_foot(delta)
			anim.speed_scale = 0.0
			_way = signf(d) if d != 0.0 else _way
			body.scale = body.scale.lerp(Vector3(1.06, 0.72, 1.0), 1.0 - exp(-delta * 14.0))
			_eyes.light_energy = 0.5 + 2.6 * minf(1.0, _t / 0.45)
			if _t > 0.5:
				state = LEAP
				_t = 0.0
				# at where he will be, as far as it can jump
				var v := Peril.lob(Vector2(position.x, position.y), Vector2(him.x + world.player.velocity.x * 0.25, him.y + 0.2), 0.52, 40.0)
				pace = Vector2(clampf(v.x, -15.0, 15.0), clampf(v.y, 8.0, 17.0))
				if absf(pace.x) < 5.0:
					pace.x = 5.0 * _way
		LEAP:
			body.scale = body.scale.lerp(Vector3(0.95, 1.1, 1.0), 1.0 - exp(-delta * 18.0))
			anim.speed_scale = 2.2
			go_on_foot(delta, false)
			if grounded and _t > 0.1:
				state = REST
				_t = 0.0
		REST:
			body.scale = body.scale.lerp(Vector3.ONE, 1.0 - exp(-delta * 10.0))
			_eyes.light_energy = move_toward(_eyes.light_energy, 0.5, delta * 5.0)
			pace.x = move_toward(pace.x, 0.0, delta * 30.0)
			go_on_foot(delta)
			anim.speed_scale = 0.2
			if _t > 0.75:
				state = WATCH
				_t = 0.0
	head_for(_way, 1.0 - exp(-delta * 10.0))
	touch()
