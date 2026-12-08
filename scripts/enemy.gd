## What lives in the moon: growths of its old nerve-works. Each is a few solids moved by code, asks the room's map
## where it may go, and measures its own distance to the diver; none is a physics body.
##   crawler   walks its floor and turns at walls, edges and spikes
##   drifter   hangs in the air and comes at him when he is near
##   spitter   rooted; spits a slow bolt at him
##   ganglion  the keeper of the chamber
class_name Enemy
extends Node3D

var kind := "crawler"
var level: Level
var hp := 3.0
var hp_max := 3.0
var radius := 0.5
var touch := 14.0
var alive := true
var _body: Node3D
var _mat: StandardMaterial3D
var _parts: Array[Node3D] = []
var _flash := 0.0
var _t := 0.0
var _dir := -1
var _vel := Vector2.ZERO
var _home := Vector3.ZERO
var _cd := 1.0
var _mid := 0.4
var _state := 0
var _pulse := 0.0


func setup(what: String, lv: Level, at: Vector3) -> void:
	kind = what
	level = lv
	position = at
	_body = Art.joint(self)
	var eye := Art.glow("foe_eye", Art.VIOLET, 2.6)
	match kind:
		"crawler":
			hp = 3.0
			radius = 0.52
			_mid = 0.36
			_mat = Art.own(Color(0.2, 0.3, 0.36), 0.4, 0.5)
			Art.part(_body, Art.sphere(0.46, 12), _mat, Vector3(0, 0.36, 0), Vector3.ZERO, Vector3(1.25, 0.72, 0.95))
			Art.part(_body, Art.box(Vector3(0.5, 0.08, 0.7)), Art.mat("foe_plate", Color(0.42, 0.46, 0.5), 0.3, 0.8), Vector3(-0.05, 0.62, 0))
			Art.part(_body, Art.sphere(0.1, 8), eye, Vector3(0.5, 0.34, 0.16))
			Art.part(_body, Art.sphere(0.1, 8), eye, Vector3(0.5, 0.34, -0.16))
			for i in 6:
				var z := 0.36 if i % 2 == 0 else -0.36
				var leg := Art.joint(_body, Vector3(-0.35 + 0.35 * (i / 2), 0.26, z))
				Art.part(leg, Art.capsule(0.045, 0.34), Art.mat("foe_leg", Color(0.08, 0.09, 0.11), 0.6), Vector3(0, -0.13, signf(z) * 0.06), Vector3(signf(z) * 20.0, 0, 0))
				_parts.append(leg)
			# settle onto the floor under it
			for k in 12:
				if level.solid_at(position + Vector3(0, -0.4, 0)):
					break
				position.y -= 1.0
		"drifter":
			hp = 2.0
			radius = 0.46
			_mid = 0.0
			touch = 12.0
			position += Vector3(0, 0.5, 0)
			_mat = Art.own(Color(0.3, 0.2, 0.4), 0.35, 0.4)
			Art.part(_body, Art.sphere(0.32, 12), _mat)
			Art.part(_body, Art.sphere(0.14, 8), eye, Vector3(0, 0, 0.26))
			var spin := Art.joint(_body)
			for i in 3:
				var fin := Art.joint(spin)
				fin.rotation.z = TAU * i / 3.0
				Art.part(fin, Art.box(Vector3(0.1, 0.42, 0.04)), Art.mat("foe_plate", Color(0.42, 0.46, 0.5), 0.3, 0.8), Vector3(0, 0.5, 0))
				Art.part(fin, Art.sphere(0.05, 6), eye, Vector3(0, 0.72, 0))
			_parts.append(spin)
		"spitter":
			hp = 4.0
			radius = 0.55
			_mid = 0.6
			touch = 10.0
			_cd = 1.2
			_mat = Art.own(Color(0.34, 0.22, 0.3), 0.5, 0.2)
			Art.part(_body, Art.cyl(0.16, 0.34, 0.5, 8), Art.mat("foe_leg", Color(0.08, 0.09, 0.11), 0.6), Vector3(0, 0.25, 0))
			var bulb := Art.joint(_body, Vector3(0, 0.66, 0))
			Art.part(bulb, Art.sphere(0.42, 12), _mat, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 0.9, 1.0))
			Art.part(bulb, Art.sphere(0.17, 8), eye, Vector3(0, 0.12, 0.3))
			for i in 5:
				var a := TAU * i / 5.0
				Art.part(bulb, Art.cyl(0.0, 0.05, 0.3, 5), Art.mat("foe_plate", Color(0.42, 0.46, 0.5), 0.3, 0.8), Vector3(cos(a) * 0.32, 0.3, sin(a) * 0.32), Vector3(sin(a) * 30.0, 0, -cos(a) * 30.0))
			_parts.append(bulb)
		"ganglion":
			hp = 70.0
			radius = 1.45
			_mid = 0.0
			touch = 20.0
			_cd = 2.0
			position += Vector3(0, 0.5, 0)
			_mat = Art.own(Color(0.22, 0.12, 0.3), 0.35, 0.3)
			Art.part(_body, Art.sphere(1.25, 20), _mat, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 0.92, 0.9))
			Art.part(_body, Art.sphere(0.5, 14), eye, Vector3(0, 0.0, 0.86))
			Art.part(_body, Art.sphere(0.24, 10), Art.glow("foe_pupil", Color(1, 0.9, 1), 3.2), Vector3(0, 0.0, 1.22))
			for i in 2:
				var ring := Art.joint(_body)
				ring.rotation = Vector3(0.5 + i * 1.1, 0.3 * i, 0)
				Art.part(ring, Art.torus(1.55 + i * 0.25, 1.68 + i * 0.25), Art.mat("foe_plate", Color(0.42, 0.46, 0.5), 0.3, 0.8))
				for k in 4:
					var a := TAU * k / 4.0
					Art.part(ring, Art.sphere(0.12, 6), eye, Vector3(cos(a), 0, sin(a)) * (1.62 + i * 0.25))
				_parts.append(ring)
			for i in 5:
				var x := -0.8 + 0.4 * i
				Art.part(_body, Art.cyl(0.07, 0.02, 1.3, 6), Art.mat("foe_leg", Color(0.08, 0.09, 0.11), 0.6), Vector3(x, -1.5 - 0.2 * absf(x), 0))
	hp_max = hp
	_home = position


func centre() -> Vector3:
	return global_position + Vector3(0, _mid, 0)


func _physics_process(delta: float) -> void:
	if not alive:
		return
	_t += delta
	_flash = maxf(0.0, _flash - delta * 6.0)
	_mat.emission_energy_multiplier = _flash * 2.5
	_pulse = maxf(0.0, _pulse - delta * 3.0)
	var p: Player = Game.inst.player
	var seen := p != null and not p.dead and Game.inst.mode == Game.Mode.PLAY
	var to := (p.middle() - centre()) if seen else Vector3.ZERO
	match kind:
		"crawler":
			var nx := position.x + _dir * 1.7 * delta
			var ahead := Vector3(nx + _dir * 0.6, position.y + 0.4, 0)
			var below := Vector3(nx + _dir * 0.6, position.y - 0.4, 0)
			if level.solid_at(ahead) or level.spike_at(ahead) or not level.solid_at(below):
				_dir = -_dir
			else:
				position.x = nx
			_body.rotation.y = lerp_angle(_body.rotation.y, 0.0 if _dir > 0 else PI, 1.0 - exp(-delta * 10.0))
			for i in _parts.size():
				_parts[i].rotation.z = sin(_t * 13.0 + i * 1.9) * 0.55
		"drifter":
			var want := Vector2.ZERO
			if seen and to.length() < 9.5:
				want = Vector2(to.x, to.y).normalized() * 4.3
			else:
				var back := _home + Vector3(0, sin(_t * 1.5) * 0.6, 0) - position
				want = (Vector2(back.x, back.y) * 1.5).limit_length(2.5)
			_vel = _vel.move_toward(want, delta * 7.0)
			var nx := position.x + _vel.x * delta
			if level.solid_at(Vector3(nx + signf(_vel.x) * 0.45, position.y, 0)):
				_vel.x = -_vel.x * 0.6
			else:
				position.x = nx
			var ny := position.y + _vel.y * delta
			if level.solid_at(Vector3(position.x, ny + signf(_vel.y) * 0.45, 0)):
				_vel.y = -_vel.y * 0.6
			else:
				position.y = ny
			_parts[0].rotation.z += delta * (3.0 + _vel.length() * 1.5)
			_body.rotation.z = -_vel.x * 0.06
		"spitter":
			_cd -= delta
			if seen and to.length() < 15.0 and _cd <= 0.0:
				_cd = 2.4
				_pulse = 1.0
				Shot.fire(level, centre() + Vector3(0, 0.3, 0), Vector2(to.x, to.y - 0.3), 7.5, 12.0, true, false)
				Sfx.play("spit", -10.0)
			var swell := 1.0 + 0.06 * sin(_t * 3.0) + 0.25 * _pulse + 0.18 * clampf(1.0 - _cd, 0.0, 1.0)
			_parts[0].scale = Vector3(swell, 2.0 - swell, swell)
		"ganglion":
			var rage := hp < hp_max * 0.5
			var goal := Vector3(level.w * 0.5 + sin(_t * (0.9 if rage else 0.6)) * (level.w * 0.5 - 5.5), _home.y + sin(_t * 1.3) * 1.3, 0)
			position = position.lerp(goal, 1.0 - exp(-delta * 2.0))
			_parts[0].rotation.y += delta * 1.6
			_parts[1].rotation.x += delta * 1.1
			_body.scale = Vector3.ONE * (1.0 + 0.03 * sin(_t * 4.0) + 0.08 * _pulse)
			_cd -= delta
			if seen and _cd <= 0.0 and level._sealed:
				_state = (_state + 1) % 3
				_pulse = 1.0
				Sfx.play("spit", -5.0, 0.7)
				match _state:
					0:
						var n := 12 if rage else 9
						for i in n:
							Shot.fire(level, centre(), Vector2.from_angle(TAU * i / n + _t), 6.0, 14.0, true, false)
					1:
						var base := Vector2(to.x, to.y).angle()
						for i in (5 if rage else 3):
							var k := i - (2 if rage else 1)
							Shot.fire(level, centre(), Vector2.from_angle(base + k * 0.2), 8.5, 14.0, true, false)
					2:
						for i in (7 if rage else 5):
							Shot.fire(level, centre(), Vector2.from_angle(-PI * 0.5 + (i - (3 if rage else 2)) * 0.32), 5.5, 14.0, true, false)
				_cd = 1.6 if rage else 2.3
	if seen and centre().distance_to(p.middle()) < radius + 0.4:
		p.hurt(touch, centre().x)


func hit(dmg: float, at: Vector3) -> void:
	if not alive:
		return
	hp -= dmg
	_flash = 1.0
	Sfx.play("hit", -9.0, randf_range(0.9, 1.1))
	if hp <= 0.0:
		_die()


func _die() -> void:
	alive = false
	level.enemies.erase(self)
	var c := centre()
	if kind == "ganglion":
		for i in 7:
			Art.burst(level, c + Vector3(randf_range(-1.2, 1.2), randf_range(-1.0, 1.0), 0.5), Art.VIOLET if i % 2 == 0 else Art.AMBER, 22, 11.0, 0.2, 1.0)
		Sfx.play("death")
		Game.inst.shake(0.9)
		Game.inst.boss_down(c)
	else:
		Art.burst(level, c + Vector3(0, 0, 0.5), Art.VIOLET, 16, 7.0, 0.13, 0.55)
		Sfx.play("boom", -6.0)
		Game.inst.shake(0.15)
		if randf() < 0.4:
			var o := Pickup.new()
			o.setup("orb", "", c)
			level.add_child(o)
	queue_free()
