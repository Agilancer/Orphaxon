## Where the lamps come from. It carries its young under it in a row of lanterns, and they are the only soft thing about it:
## he has to get beneath. It stamps, it lets down young ones that are ready, and it goes up into the dark of the roof and comes
## down where he is standing. Each time a fifth of it is gone a lantern goes out.
class_name Lampmother
extends Boss

enum { RISE, WALK, REAR, SLAM, LAY, CROUCH, AWAY, DROP, STUCK }

var _clock := 0.0
var _next := 0
var _legs: Array = []
var _glow: OmniLight3D
var _lit := 5
var _mats: Array[BaseMaterial3D] = []
var _shadow: MeshInstance3D
var _ground := 0.0
var _laid := 0


func make() -> void:
	most = 130.0
	bite = 24
	half = Vector2(2.2, 2.2)
	mid = Vector2(0, 2.4)
	_ground = position.y
	model("lampmother")
	anim.play("walk")
	anim.speed_scale = 0.0
	body.get_child(0).rotation.y = 0.5
	for m in _meshes:
		var own := m.get_active_material(0).duplicate() as BaseMaterial3D
		m.material_override = own
		_mats.append(own)
	_glow = OmniLight3D.new()
	_glow.light_color = Color(1.0, 0.72, 0.36)
	_glow.light_energy = 2.4
	_glow.omni_range = 9.0
	_glow.position = Vector3(0, 1.5, 1.6)
	add_child(_glow)
	var sm := Art.soft(Color(0, 0, 0, 0.75), false)
	_shadow = Art.part(self, Art.quad(Vector2(6.0, 1.6)), sm, Vector3.ZERO, Vector3(-90, 0, 0))
	_shadow.top_level = true
	_shadow.visible = false


func asleep(delta: float) -> void:
	_clock += delta
	body.position.y = -0.75 + 0.04 * sin(_clock * 1.2)


func rouse() -> void:
	world._shake = 0.8
	_shut_lights()


func _shut_lights() -> void:
	for m in _mats:
		m.emission_energy_multiplier = 2.4 * (0.25 + 0.75 * _lit / 5.0)
	_glow.light_energy = 0.8 + 1.9 * _lit / 5.0


func fight(delta: float) -> void:
	_clock += delta
	var him := world.player.global_position
	var d := him.x - position.x
	var turn := 1.0 - exp(-delta * 3.0)
	if d != 0.0 and st == WALK:
		dir = signf(d)
	head_for(dir, turn, 0.75)
	match st:
		RISE:
			body.position.y = lerpf(-0.75, 0.0, minf(1.0, t / 0.9))
			if t > 1.2:
				to_(WALK)
		WALK:
			var go := 3.4 if late else 2.5
			if absf(d) > 1.0:
				position.x += dir * go * delta
			position.x = clampf(position.x, 5.0, room.w - 5.0)
			anim.speed_scale = 1.5 if late else 1.1
			_feet()
			if t > (1.5 if late else 2.1):
				_next += 1
				match _next % 4:
					1, 3: to_(REAR)
					2: to_(LAY)
					0: to_(CROUCH)
		REAR:
			anim.speed_scale = 0.2
			body.rotation.z = lerp_angle(body.rotation.z, dir * 0.3, 1.0 - exp(-delta * 6.0))
			body.position.y = 0.7 * minf(1.0, t / 0.6)
			if t > (0.6 if late else 0.8):
				to_(SLAM)
		SLAM:
			body.rotation.z = lerp_angle(body.rotation.z, 0.0, 1.0 - exp(-delta * 26.0))
			body.position.y = maxf(0.0, 0.7 - t * 9.0)
			if t - delta <= 0.08 and t > 0.08:
				waves(Vector2(position.x + dir * 1.8, _ground), 12.0 if late else 9.5)
			if t < 0.2:
				hurts(Rect2(position.x + (0.6 if dir > 0.0 else -3.2), _ground, 2.6, 2.4))
			if t > 0.7:
				to_(WALK)
		LAY:
			anim.speed_scale = 0.0
			body.position.y = -0.25 * sin(minf(1.0, t) * PI)
			if _laid == 0 and t > 0.55:
				_laid = 1
				var alive := 0
				for x in room.targets:
					if x is Lamp:
						alive += 1
				for i in (mini(2, 3 - alive)):
					var l := Lamp.at(world, room, Vector2(position.x + (i * 2 - 1) * 0.9, _ground + 2.6))
					l.hp = 2
					l.chill = 2.0
					l._wake = 0.28
			if t > 1.2:
				_laid = 0
				to_(WALK)
		CROUCH:
			anim.speed_scale = 0.0
			body.position.y = -0.95 * minf(1.0, t / 0.45)
			if t > 0.6:
				dust(Vector2(position.x, _ground), 30, 8.0)
				to_(AWAY)
		AWAY:
			body.position.y = -0.95 + t * 34.0
			_shadow.visible = t > 0.4
			if t > 0.4:
				position.x = move_toward(position.x, clampf(him.x, 5.0, room.w - 5.0), delta * (13.0 if late else 9.5))
			_shadow.global_position = Vector3(position.x, _ground + 0.06, 0.3)
			_shadow.scale = Vector3.ONE * (0.4 + 0.6 * minf(1.0, t / 1.5))
			if t > (1.25 if late else 1.6):
				to_(DROP)
		DROP:
			body.position.y = maxf(0.0, 16.0 - t * 46.0)
			if body.position.y < 3.0:
				hurts(Rect2(position.x - 2.2, _ground + body.position.y, 4.4, 3.8), 30)
			if body.position.y <= 0.0:
				_shadow.visible = false
				waves(Vector2(position.x - 1.5, _ground))
				to_(STUCK)
		STUCK:
			# it has come down hard, and its legs are spread: the lanterns are in reach
			anim.speed_scale = 0.0
			body.position.y = -0.3 * exp(-t * 2.0)
			if t > (1.5 if late else 2.1):
				to_(WALK)


## Its feet are iron-hard and go up and down; between them there is room for a man.
func _feet() -> void:
	for x: float in [-2.35, 2.35]:
		hurts(Rect2(position.x + x - 0.25, _ground, 0.5, 1.3), 16)


func struck(shot: Shot) -> bool:
	if dead or not fighting or st == AWAY or (st == DROP and body.position.y > 4.0):
		return false
	var d := Vector2(shot.position.x - position.x, shot.position.y - _ground - body.position.y)
	var r := shot.radius
	if absf(d.x) < 1.5 + r and absf(d.y - 1.75) < 0.75 + r:
		wound(shot)
		if not dead and hp <= most * (_lit - 1) / 5.0 and _lit > 1:
			_lit -= 1
			_shut_lights()
			Art.burst(room, Vector3(position.x + randf_range(-1.0, 1.0), _ground + 1.7, 0.8), Color(1.0, 0.72, 0.3), 34, 8.0, 0.1, 0.8)
			Shot.ring(room, Vector3(position.x, _ground + 1.7, 0.6), 0.0, 0.5, 3.4, 0.3, 0.9, Beam.PLASMA)
		return true
	if absf(d.x) < 1.9 + r and absf(d.y - 3.5) < 1.1 + r:
		if shot is Missile or shot.charged:
			wound(shot, 0.3)
		else:
			glance(shot)
		return true
	return false


func _process(delta: float) -> void:
	super(delta)
	if dead:
		_glow.light_energy = maxf(0.0, _glow.light_energy - delta * 1.5)
