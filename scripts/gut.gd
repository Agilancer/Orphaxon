## A young one of what the notice calls the gut: in the floor, not seen. The floor shakes, and then it is through it.
class_name Gut
extends Foe

enum { UNDER, SHAKE, OUT }

var state := UNDER
var from := 0.0                       # the stretch of floor that is its own
var to := 0.0
var _t := 0.0
var _wait := 0.0
var _dust := 0.0


static func at(w: World, r: Room, x0: float, x1: float, y: float) -> Gut:
	var c := Gut.new()
	c.from = x0
	c.to = x1
	c.hp = 10
	c.bite = 24
	c.half = Vector2(0.5, 1.2)
	c.mid = Vector2(0, 1.2)
	c.chill = 5.0
	Foe.put(c, w, r, Vector2(x0, y))
	c.model("burrower")
	c.visible = false
	return c


func _reaches(at_: Vector3, r: float) -> bool:
	return state == OUT and super(at_, r)


func tick(delta: float) -> void:
	_t += delta
	var him := world.player.global_position
	match state:
		UNDER:
			_wait -= delta
			if _wait <= 0.0 and him.x > from and him.x < to and him.y - position.y < 1.2 and him.y - position.y > -0.5:
				state = SHAKE
				_t = 0.0
				position.x = clampf(him.x + world.player.velocity.x * 0.3, from + 0.6, to - 0.6)
		SHAKE:
			_dust -= delta
			world._shake = maxf(world._shake, 0.06)
			if _dust <= 0.0:
				_dust = 0.06
				Art.burst(room, position + Vector3(randf_range(-0.6, 0.6), 0.1, 0.4), Color(0.36, 0.30, 0.26), 5, 3.5, 0.08, 0.4)
			if _t > 0.6:
				state = OUT
				_t = 0.0
				visible = true
				hp = maxf(hp, 1.0)
				body.get_child(0).rotation.y = signf(him.x - position.x) * 1.15 if him.x != position.x else 1.15
				anim.play("burst")
				anim.speed_scale = 1.25
				Art.burst(room, position + Vector3(0, 0.2, 0.4), Color(0.36, 0.30, 0.26), 30, 8.0, 0.12, 0.7)
		OUT:
			var k := _t / 2.24
			half.y = 1.35 if k > 0.12 and k < 0.8 else 0.3
			mid.y = half.y
			if k > 0.1 and k < 0.82:
				touch()
			if k >= 1.0:
				visible = false
				state = UNDER
				_wait = 1.4


func freeze(seconds: float) -> void:
	super(seconds)
	anim.speed_scale = 0.0


func thaw() -> void:
	super()
	if anim != null:
		anim.speed_scale = 1.25
