## A lamp: one of the animals, hung from the ceiling by its feet, with a light of its own under it. The lamps of the
## place flicker, and these do not. It lets go over whoever walks beneath, and after that it hunts on foot.
class_name Lamp
extends Foe

const SPEED := 4.6

var hanging := true
var vel := Vector2.ZERO
var _t := 0.0
var _wake := -1.0
var _land := 0.0
var _light: OmniLight3D
var _bulb: MeshInstance3D
var _legs: Array = []
var _gait := 0.0


## `p` is where it hangs: a point on the underside of the ceiling.
static func at(w: World, r: Room, p: Vector2) -> Lamp:
	var c := Lamp.new()
	c.hp = 5
	c.bite = 20
	c.half = Vector2(0.45, 0.45)
	c.mid = Vector2(0, -0.45)
	c._t = randf() * 9.0
	Foe.put(c, w, r, p)
	c.model("dropper", 0.95)
	c.body.rotation.z = PI
	c.body.get_child(0).rotation.y = 0.5
	for i in c.skel.get_bone_count():
		var nm := c.skel.get_bone_name(i)
		if nm.contains("Limb_0") or nm.contains("Limb_1") or nm.contains("Limb_2") or nm == "bone_31" or nm == "bone_33":
			var o := c.skel.get_bone_global_rest(i).origin
			c._legs.append([i, 1.0 if o.z >= 0.0 else -1.0, i * 1.7, nm.contains("Limb_0") or nm.begins_with("bone")])
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.74, 0.42)
	l.light_energy = 1.5
	l.omni_range = 5.5
	l.omni_attenuation = 1.1
	l.position = Vector3(0, -1.15, 0.5)
	c.add_child(l)
	c._light = l
	c._bulb = Art.part(c, Art.quad(Vector2(1.5, 1.5)), Art.soft(Color(1.0, 0.72, 0.4, 0.75)), Vector3(0, -1.0, 0.55))
	return c


func hit(shot: Shot) -> void:
	super(shot)
	if hanging and not dead and _wake < 0.0:
		_wake = 0.0


func tick(delta: float) -> void:
	_t += delta
	var him := world.player.global_position
	if hanging:
		if _wake < 0.0:
			if absf(him.x - position.x) < 1.6 and him.y < position.y and position.y - him.y < 10.0 and sees(centre(), him + Vector3(0, 1, 0)):
				_wake = 0.0
			return
		_wake += delta
		position.x += sin(_t * 60.0) * 0.015                       # it lets go one foot at a time
		_light.light_energy = 1.5 * (1.0 - _wake / 0.3)
		if _wake >= 0.3:
			hanging = false
			_light.visible = false
			_bulb.visible = false
			mid = Vector2(0, 0.45)
			position.y -= 0.9
			vel = Vector2.ZERO
		return
	body.rotation.z = lerp_angle(body.rotation.z, 0.0, 1.0 - exp(-delta * 12.0))
	_land -= delta
	var feet := Vector3(position.x, position.y - 0.05, 0.0)
	var down := room.solid_at(feet)
	if down and vel.y <= 0.0:
		if vel.y < -6.0:
			_land = 0.45
			Shot.ring(room, position + Vector3(0, 0.1, 0.3), PI * 0.5, 0.4, 1.6, 0.2, 0.3)
		vel.y = 0.0
		while room.solid_at(Vector3(position.x, position.y, 0.0)):
			position.y += 0.02
		var dir := signf(him.x - position.x)
		if _land <= 0.0:
			vel.x = move_toward(vel.x, dir * SPEED, 16.0 * delta)
			if absf(him.x - position.x) < 3.4 and absf(him.x - position.x) > 1.2 and sin(_t * 2.3) > 0.8:
				vel = Vector2(dir * 6.5, 9.0)                       # a jump at him
		else:
			vel.x = 0.0
	else:
		vel.y = maxf(vel.y - 34.0 * delta, -20.0)
	var x := position.x + vel.x * delta
	if room.solid_at(Vector3(x + signf(vel.x) * 0.45, position.y + 0.4, 0.0)):
		if down:
			vel.y = 11.0                                            # something in its way: over it
		x = position.x
	position = Vector3(x, position.y + vel.y * delta, 0.0)
	touch()


func _process(delta: float) -> void:
	super(delta)
	if dead:
		return
	var run := 0.0 if hanging else clampf(absf(vel.x) / SPEED, 0.15, 1.0)
	_gait += delta * (2.0 if hanging else 22.0 * run)
	for l in _legs:
		var a: float = 0.06 * sin(_t * 1.6 + l[2]) if hanging else 0.42 * run * sin(_gait + l[2])
		if not hanging and vel.y != 0.0:
			a = 0.5
		rig.turns[l[0]] = [[Vector3.RIGHT if l[3] else Vector3.BACK, a * l[1]]]
	if not hanging:
		var c := body.get_child(0) as Node3D
		c.rotation.y = lerp_angle(c.rotation.y, signf(vel.x) * 1.1 if vel.x != 0.0 else 0.0, 1.0 - exp(-delta * 8.0))
