## Not on the notice. It has the outline of a man, and a mouth where a man has his belly. Its hide turns everything. When the
## mouth is open the whole room goes toward it, and then, and only then, there is something to hit.
class_name Titan
extends Boss

const MOUTH := 3.0                    # how high its middle is

enum { WAKE, WALK, SLASH, THROW, MAW, FED, REST }

var _clock := 0.0
var _next := 0
var _since := 0                       # blows since the mouth was last open: it never goes long without
var _ground := 0.0
var _threw := false
var _maw: Node3D
var _inside: Array[BaseMaterial3D] = []
var _hot_at := 1.0
var _air := 0.0
var _ring := 0.0


func make() -> void:
	most = 170.0
	bite = 28
	half = Vector2(1.3, 2.5)
	mid = Vector2(0, 2.5)
	_ground = position.y
	model("titan")
	anim.play("idle")
	anim.speed_scale = 0.35
	_maw = Node3D.new()
	_maw.position = Vector3(0, MOUTH, 1.5)
	add_child(_maw)
	Art.part(_maw, Art.quad(Vector2(4.6, 6.0)), Art.soft(Color(1.0, 0.45, 0.14, 0.5)), Vector3.ZERO)
	Art.part(_maw, Art.quad(Vector2(1.5, 3.6)), Art.soft(Color(1.0, 0.86, 0.55, 0.9)), Vector3(0, 0, 0.05))
	# its inside is dark till the mouth is open
	for m in _meshes:
		for i in m.mesh.get_surface_count():
			var skin := m.get_active_material(i)
			if skin is BaseMaterial3D and (skin as BaseMaterial3D).emission_enabled:
				skin = skin.duplicate()
				m.set_surface_override_material(i, skin)
				_inside.append(skin)
				_hot_at = (skin as BaseMaterial3D).emission_energy_multiplier
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.6, 0.28)
	l.light_energy = 4.0
	l.omni_range = 10.0
	l.position.z = 1.5
	_maw.add_child(l)
	_maw.scale = Vector3.ONE * 0.01
	dir = -1.0
	head_for(dir, 1.0, 1.0)


func rouse() -> void:
	world._shake = 1.2


func turned() -> void:
	world._shake = 1.0


func _play(clip: String, speed := 1.0, blend := 0.2) -> void:
	if anim.current_animation != clip or clip == "slash" or clip == "throw":
		anim.play(clip, blend)
		if clip == "slash" or clip == "throw":
			anim.seek(0.0)
	anim.speed_scale = speed


func fight(delta: float) -> void:
	_clock += delta
	var him := world.player.global_position
	var d := him.x - position.x
	var far := absf(d)
	if d != 0.0 and (st == WALK or st == REST or (st == THROW and not _threw)):
		dir = signf(d)
	head_for(dir, 1.0 - exp(-delta * 5.0), 1.0 if st != MAW else 0.55)
	var open := 0.0
	match st:
		WAKE:
			_play("idle", 0.6)
			if t > 1.6:
				to_(WALK)
		WALK:
			var go := 3.3 if late else 2.4
			_play("walk", 1.25 if late else 0.95)
			position.x = clampf(position.x + dir * go * delta, 3.5, room.w - 3.5)
			hurts(Rect2(position.x - 0.9, _ground, 1.8, 4.0))
			if far < 3.9 and absf(him.y - _ground) < 3.0 and t > 0.35:
				_play("slash", 1.15 if late else 0.95, 0.1)
				_since += 1
				to_(SLASH)
			elif t > (1.5 if late else 2.2) and far > 6.0:
				_next += 1
				_since += 1
				if _since >= 3:
					to_(MAW)
				else:
					_threw = false
					_play("throw", 1.3 if late else 1.1, 0.15)
					to_(THROW)
			elif t > 4.5:
				to_(MAW)
		SLASH:
			var long := anim.get_animation("slash").length / anim.speed_scale
			var k := t / long
			if k > 0.28 and k < 0.52:
				hurts(Rect2(position.x + (0.4 if dir > 0.0 else -4.3), _ground + 0.4, 3.9, 3.0))
				if k - delta / long <= 0.4 and k > 0.4:
					world._shake = maxf(world._shake, 0.3)
			if k >= 0.95:
				to_(MAW if _since >= 2 else REST)
		THROW:
			var long := anim.get_animation("throw").length / anim.speed_scale
			if not _threw and t > long * 0.52:
				_threw = true
				var m := Vector2(position.x + dir * 1.4, _ground + 4.6)
				for i in (3 if late else 1):
					var to := Vector2(him.x + world.player.velocity.x * 0.35 + (i - (1 if late else 0)) * 3.4, him.y + 0.4)
					Peril.throw(world, room, "stone", m, Peril.lob(m, to, 0.95, 22.0), 22.0, 22, 1.7)
				dust(m, 12, 6.0)
			if t >= long * 0.95:
				to_(REST)
		MAW:
			_since = 0
			_play("idle", 1.4)
			open = clampf(t / 0.5, 0.0, 1.0)
			if t > 0.6:
				# everything in the room goes toward it
				var p := world.player
				var pull := -signf(him.x - position.x) * (7.0 if late else 5.6) * clampf(1.4 - far / 26.0, 0.35, 1.0)
				if p.dashing <= 0.0 and p.safe <= 1.0 and not p.carried:
					p.move_and_collide(Vector3(pull * delta, 0.0, 0.0))
				_air -= delta
				if _air <= 0.0:
					_air = 0.03
					_grit()
				_ring -= delta
				if _ring <= 0.0:
					_ring = 0.26
					Shot.ring(room, _maw.global_position, 0.0, 4.2, 0.4, 0.5, 0.7, Beam.PLASMA)
				if far < 1.7 and absf(him.y - _ground) < 3.6 and p.safe <= 0.0:
					p.hurt(34, position + Vector3(0, 2.0, 0))
					to_(REST)
			if t > 3.2:
				to_(REST)
		FED:
			# it has swallowed a charge
			_play("idle", 3.0)
			open = 0.8
			body.position.x = 0.07 * sin(t * 70.0)
			if t > 1.6:
				body.position.x = 0.0
				to_(REST)
		REST:
			_play("idle", 1.0)
			hurts(Rect2(position.x - 0.8, _ground, 1.6, 3.6))
			if t > (0.45 if late else 0.9):
				to_(WALK)
	_maw.scale = _maw.scale.lerp(Vector3.ONE * maxf(0.01, open), 1.0 - exp(-delta * 8.0))
	_maw.position.x = dir * 0.35
	for m in _inside:
		m.emission_energy_multiplier = _hot_at * (0.12 + 1.9 * _maw.scale.x)


## Dust and grit drawn in from all over the room.
func _grit() -> void:
	var a := randf() * TAU
	var from := Vector3(_maw.global_position.x + cos(a) * randf_range(6.0, 13.0), clampf(_maw.global_position.y + sin(a) * 6.0, _ground + 0.2, 99.0), 0.5)
	var q := Art.part(room, Art.quad(Vector2(0.9, 0.07)), Art.soft(Color(0.9, 0.78, 0.6, 0.65), false), from)
	var to := _maw.global_position
	q.rotation.z = atan2(to.y - from.y, to.x - from.x)
	var tw := q.create_tween()
	tw.tween_property(q, "position", Vector3(to.x, to.y, 0.6), 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(q.queue_free)


func struck(shot: Shot) -> bool:
	if dead or not fighting:
		return false
	var d := Vector2(shot.position.x - position.x, shot.position.y - _ground)
	var r := shot.radius
	if absf(d.x) > 1.25 + r or d.y < -0.1 or d.y > 5.0 + r:
		return false
	var soft := (st == MAW and t > 0.35) or st == FED
	if soft and absf(d.y - 2.65) < 1.55 + r:
		if shot is Missile and st == MAW:
			wound(shot, 1.8)
			if not dead:
				Shot.flash(room, _maw.global_position, 1.8, 0.0, Beam.PLASMA)
				world._shake = 0.7
				to_(FED)
		else:
			wound(shot, 1.25 if st == FED else 1.0)
	elif shot is Missile or shot.charged:
		wound(shot, 0.2)
	else:
		glance(shot)
	return true


func going() -> void:
	_play("idle", 0.15)
	_maw.scale = Vector3.ONE
	super()
