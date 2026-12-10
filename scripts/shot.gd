## A bolt from the arm cannon: plasma. It has to read against white walls and in the dark of the caves alike, so its
## body has a dark rim round bright colour round a white-hot middle (bolt.gdshader), and what goes with it is colour
## laid over what is behind (green on white, light on the dark):
##   - two ribbons of energy wound round its path, turning, that uncoil out of the cannon behind it (helix.gdshader)
##   - a star of light at its nose, and a glow round it
##   - sparks it sheds, which fall away behind, and rings it leaves in the air as it passes
##   - a lamp that travels with it and lights the rock and the walls it passes
## It leaves the cannon's mouth, flies straight, stops at a wall and knocks a sphere it meets. Also here: the flash
## at the cannon's mouth, the burst where a bolt strikes metal, and what a bolt does to a wall.
class_name Shot
extends Node3D

const GLOW := Color(0.25, 1.0, 0.55)      # the plain bolt's light: brighter and a little yellower than its body (the others': Beam)
const WAKE := 2.8                         # metres of wake behind it, once it has flown that far
const NOSE := 0.42                        # metres from its middle to its front: it starts this far out of the cannon
const RING_EVERY := 0.065                 # seconds between the rings it leaves

static var _helix: ArrayMesh
static var _bolt_mats := {}
static var _helix_mats := {}

var level: Stage
var power := 1                            # what it does to what it strikes: 1, or a charged bolt's
var kind := Beam.PLAIN
var charged := false
var foes := false                         # thrown by something that is not him: it strikes him and nothing else
var passed := []                          # what a bolt that goes through things has struck already
var low := false                          # fired ducking: the only kind that can strike someone lying on the floor
var vel := Vector2.ZERO
var life := 0.9
var radius := 0.2
var _vis: Node3D                          # what is drawn: it starts at the cannon's depth and comes onto the plane of play
var _wake: MeshInstance3D
var _streak: MeshInstance3D
var _star: Node3D
var _gone := 0.0
var _age := 0.0
var _ring := 0.02


## A bolt leaving the cannon's mouth at `mouth` (its depth toward the camera is kept for the look of it; play is
## on the plane z = 0) along dir.
static func fire(lv: Stage, mouth: Vector3, dir: Vector2, speed: float, charge := 1, beam := Beam.PLAIN) -> Shot:
	var s := Shot.new()
	s.level = lv
	s.kind = beam
	s.power = Beam.POWER[beam]
	var lk := Beam.look(beam)
	var glow: Color = lk.glow
	dir = dir.normalized()
	s.vel = dir * speed
	s.position = Vector3(mouth.x, mouth.y, 0.0) + Vector3(dir.x, dir.y, 0.0) * NOSE
	s.rotation.z = dir.angle()
	s._vis = Node3D.new()
	s._vis.position.z = mouth.z
	s.add_child(s._vis)
	if not _helix_mats.has(beam):
		var hm := ShaderMaterial.new()
		hm.shader = load("res://shaders/helix.gdshader")
		hm.set_shader_parameter("reach", WAKE)
		hm.set_shader_parameter("hot", (lk.hot as Color).lerp(glow, 0.12))
		hm.set_shader_parameter("cool", (lk.mid as Color).darkened(0.35))
		_helix_mats[beam] = hm
	# behind everything: the glow round it, and a streak of light down the middle of its wake
	Art.part(s._vis, Art.quad(Vector2(2.6, 1.5)), Art.soft(Color(glow, 0.5), false), Vector3(-0.15, 0, -0.3))
	s._streak = Art.part(s._vis, Art.quad(Vector2(1.0, 0.24)), _streak_mat(Color(glow.lerp(Color.WHITE, 0.45), 0.85)), Vector3(0, 0, -0.28))
	# the wake: two ribbons wound round its path
	s._wake = Art.part(s._vis, _helix_mesh(), _helix_mats[beam], Vector3(-0.3, 0, 0))
	# the body, and the star at its nose
	Art.part(s._vis, Art.sphere(1.0, 20), plasma(beam), Vector3.ZERO, Vector3.ZERO, Vector3(0.56, 0.15, 0.15))
	s._star = Art.joint(s._vis, Vector3(0.3, 0, 0.2))
	var flare := Art.soft(Color(lk.hot, 0.95), false)
	Art.part(s._star, Art.quad(Vector2(1.5, 0.2)), flare)
	Art.part(s._star, Art.quad(Vector2(0.2, 0.95)), flare)
	Art.part(s._star, Art.quad(Vector2(0.5, 0.5)), Art.soft(Color(1, 1, 1, 0.9), false))
	# sparks shed behind it, left in the air where they were shed
	var sp := CPUParticles3D.new()
	sp.local_coords = false
	sp.amount = 26
	sp.lifetime = 0.34
	sp.direction = Vector3(-1, 0, 0)
	sp.spread = 38.0
	sp.flatness = 0.9
	sp.initial_velocity_min = 2.0
	sp.initial_velocity_max = 9.0
	sp.gravity = Vector3(0, -7.0, 0)
	sp.damping_min = 3.0
	sp.damping_max = 6.0
	sp.scale_amount_min = 0.5
	sp.scale_amount_max = 1.0
	sp.scale_amount_curve = _shrink()
	sp.mesh = Art.sphere(0.05, 6)
	sp.material_override = Art.glow("bolt_spark%d" % beam, lk.spark, 1.0)
	sp.position = Vector3(-0.35, 0, 0.1)
	sp.rotation_degrees = Vector3(90, 0, 0)      # the spread lies in the plane of play
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s._vis.add_child(sp)
	if not TouchPad.on_phone():
		# a lamp that goes with it (a phone is spared the cost)
		var lamp := OmniLight3D.new()
		lamp.light_color = glow
		lamp.light_energy = 1.4 if beam != Beam.THREE else 0.65                  # there are three of those at once
		lamp.omni_range = 5.0
		lamp.omni_attenuation = 1.3
		lamp.shadow_enabled = false
		lamp.position = Vector3(0, 0, 0.9)
		s.add_child(lamp)
	if charge > 1:
		s.power = charge * Beam.POWER[beam]
		s.charged = true
		s.radius = 0.42
		s._vis.scale = Vector3.ONE * 1.9
	s._lay_wake()
	lv.add_child(s)
	return s


## The bolt's own look (bolt.gdshader): white-hot through the middle, green round it, a dark rim. The sparks at the
## cannon's mouth and where a bolt strikes are made of it too.
static func plasma(beam := Beam.PLAIN) -> ShaderMaterial:
	if not _bolt_mats.has(beam):
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/bolt.gdshader")
		for part in ["hot", "mid", "rim"]:
			m.set_shader_parameter(part, Beam.look(beam)[part])
		_bolt_mats[beam] = m
	return _bolt_mats[beam]


static func _shrink() -> Curve:
	var c := Curve.new()
	c.add_point(Vector2(0.0, 1.0))
	c.add_point(Vector2(1.0, 0.0))
	return c


## The streak's look: bright at the bolt, fading to nothing at its tail and at its edges (half of the round patch).
static func _streak_mat(col: Color) -> StandardMaterial3D:
	var m := Art.soft(col, false)
	m.uv1_scale = Vector3(-0.5, 1.0, 1.0)
	m.uv1_offset = Vector3(1.0, 0.0, 0.0)
	return m


## The wake's mesh: two strips of points, each knowing only how far along the wake it is, which side of its ribbon
## and which ribbon; helix.gdshader winds them.
static func _helix_mesh() -> ArrayMesh:
	if _helix != null:
		return _helix
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 56
	for strand in 2:
		for i in n:
			var t0 := float(i) / n
			var t1 := float(i + 1) / n
			for c in [[t0, -1.0], [t1, -1.0], [t1, 1.0], [t0, -1.0], [t1, 1.0], [t0, 1.0]]:
				st.set_color(Color(float(strand), 0, 0))
				st.set_uv(Vector2(c[0], c[1]))
				st.add_vertex(Vector3(-c[0] * WAKE, c[1] * 0.3, 0.0))
	_helix = st.commit()
	_helix.custom_aabb = AABB(Vector3(-WAKE, -0.4, -0.4), Vector3(WAKE, 0.8, 0.8))
	return _helix


## The wake uncoils from the cannon: it reaches back toward where the bolt was fired, no further than it has flown.
func _lay_wake() -> void:
	var length := clampf(_gone, 0.02, WAKE)
	_wake.scale.x = length / WAKE
	_streak.scale.x = length
	_streak.position.x = -0.4 - length * 0.5


## A ring of light left standing in the air, across the line `angle`, widening and fading. Seen from the side it
## would be a mere line, so it stands a little turned toward the camera.
static func ring(parent: Node3D, at: Vector3, angle: float, from: float, to: float, time: float, alpha := 0.85, beam := Beam.PLAIN) -> void:
	var r := Node3D.new()
	r.position = at
	r.rotation.z = angle
	parent.add_child(r)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(Beam.look(beam).spark, alpha)
	Art.keep("ring", m)
	var hoop := Art.part(r, Art.torus(0.86, 1.0), m, Vector3.ZERO, Vector3(0, 38, 90))
	hoop.scale = Vector3.ONE * from
	var tw := r.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(hoop, "scale", Vector3.ONE * to, time).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(m, "albedo_color:a", 0.0, time)
	tw.tween_callback(r.queue_free)


## A spray of sparks thrown along `angle`, falling away.
static func spray(parent: Node3D, at: Vector3, angle: float, count: int, spread: float, speed: float, life_s: float, beam := Beam.PLAIN) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = count
	p.lifetime = life_s
	p.direction = Vector3(1, 0, 0)
	p.spread = spread
	p.flatness = 0.85
	p.initial_velocity_min = speed * 0.35
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, -14.0, 0)
	p.damping_min = 2.0
	p.damping_max = 5.0
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.0
	p.scale_amount_curve = _shrink()
	p.mesh = Art.sphere(0.06, 6)
	p.material_override = Art.glow("bolt_spark%d" % beam, Beam.look(beam).spark, 1.0)
	p.position = at
	p.rotation = Vector3(0, 0, angle)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(p)
	# the spread lies in the plane of play: turned about the line of fire
	p.rotate_object_local(Vector3.RIGHT, PI * 0.5)
	p.emitting = true
	p.get_tree().create_timer(life_s + 0.3).timeout.connect(p.queue_free)


## The flash at the cannon's mouth, riding with whoever fired (`at` is in parent's own space): a pointed spark of
## the bolt's colour with a white-hot middle, a flare of light along the barrel and across it, a ring thrown off
## the mouth, sparks spat forward, and a blink of light on him and on what is round him.
static func muzzle_flash(parent: Node3D, at: Vector3, angle: float, beam := Beam.PLAIN) -> void:
	var lk := Beam.look(beam)
	var less := 0.6 if beam == Beam.THREE else 1.0      # three bolts light the place enough by themselves
	var f := Node3D.new()
	f.position = at
	f.rotation.z = angle
	parent.add_child(f)
	var spark := Node3D.new()
	spark.position = Vector3(0.12, 0, 0.05)
	f.add_child(spark)
	Art.part(spark, Art.sphere(1.0, 16), plasma(beam), Vector3.ZERO, Vector3.ZERO, Vector3(0.5, 0.16, 0.12))
	Art.part(spark, Art.sphere(1.0, 16), plasma(beam), Vector3(0, 0, 0.02), Vector3.ZERO, Vector3(0.14, 0.34, 0.12))
	var glow := Art.soft(Color(lk.glow, 0.75 * less * less), false)
	var flare := Art.soft(Color((lk.glow as Color).lerp(Color.WHITE, 0.6), 0.95), false)
	Art.part(f, Art.quad(Vector2(2.1, 2.1)), glow, Vector3(0.1, 0, 0.0))
	Art.part(f, Art.quad(Vector2(3.0, 0.42)), flare, Vector3(0.85, 0, 0.03))        # along the barrel, ahead of it
	Art.part(f, Art.quad(Vector2(0.34, 1.7)), flare, Vector3(0.08, 0, 0.03))        # and across its mouth
	var lamp := OmniLight3D.new()
	lamp.light_color = lk.glow
	lamp.light_energy = 2.0 * less
	lamp.omni_range = 5.0
	lamp.omni_attenuation = 1.2
	lamp.shadow_enabled = false
	lamp.position = Vector3(0.3, 0.1, 1.0)
	f.add_child(lamp)
	spark.scale = Vector3.ONE * 0.6
	var tw := f.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(spark, "scale", Vector3.ONE, 0.03)
	tw.tween_property(spark, "scale", Vector3.ONE * 0.05, 0.06)
	tw.parallel().tween_property(glow, "albedo_color:a", 0.0, 0.07)
	tw.parallel().tween_property(flare, "albedo_color:a", 0.0, 0.07)
	tw.parallel().tween_property(lamp, "light_energy", 0.0, 0.07)
	tw.tween_interval(0.12)                  # the ring and the sparks outlast it
	tw.tween_callback(f.queue_free)
	ring(f, Vector3(0.1, 0, 0.05), 0.0, 0.12, 0.62, 0.16, 0.85, beam)
	spray(f, Vector3(0.15, 0, 0.05), 0.0, 9, 24.0, 11.0, 0.2, beam)


## A burst of light that is gone in three frames, where a bolt strikes metal: a pointed spark along the given angle,
## white-hot in its middle, with a glow round it and a ring thrown off it.
static func flash(lv: Node3D, at: Vector3, size: float, angle := 0.0, beam := Beam.PLAIN) -> void:
	var f := Node3D.new()
	f.position = at
	f.rotation.z = angle
	var spark := Node3D.new()
	f.add_child(spark)
	Art.part(spark, Art.sphere(1.0, 16), plasma(beam), Vector3.ZERO, Vector3.ZERO, Vector3(1.7, 0.55, 0.4))
	Art.part(spark, Art.sphere(1.0, 16), plasma(beam), Vector3(0, 0, 0.05), Vector3.ZERO, Vector3(0.45, 1.1, 0.4))
	var glow := Art.soft(Color(Beam.look(beam).glow, 0.7), false)
	Art.part(f, Art.quad(Vector2(5.0, 5.0) * size), glow, Vector3(0, 0, 0.1))
	spark.scale = Vector3.ONE * size * 0.6
	lv.add_child(f)
	var tw := f.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(spark, "scale", Vector3.ONE * size, 0.03)
	tw.tween_property(spark, "scale", Vector3.ONE * 0.01, 0.05)
	tw.parallel().tween_property(glow, "albedo_color:a", 0.0, 0.06)
	tw.tween_interval(0.15)
	tw.tween_callback(f.queue_free)
	ring(f, Vector3.ZERO, 0.0, 0.3 * size, 1.9 * size, 0.18, 0.85, beam)


## What a bolt does to a wall: it bursts. A white-hot middle and a ring spreading from it, spikes of light thrown
## out all round, a splash of light on the wall, sparks that fall away, and a glow that lingers a moment.
static func impact(lv: Stage, at: Vector3, dir := Vector2.RIGHT, beam := Beam.PLAIN) -> void:
	var lk := Beam.look(beam)
	var shine: Color = lk.glow
	var r := Node3D.new()
	r.position = at + Vector3(0, 0, 0.5)
	lv.add_child(r)
	var mark := Node3D.new()
	r.add_child(mark)
	var hoop := Art.part(mark, Art.torus(0.8, 1.0), Art.glow("ring%d" % beam, (lk.mid as Color).darkened(0.3), 1.0), Vector3.ZERO, Vector3(90, 0, 0))
	Art.part(mark, Art.sphere(0.5, 14), Art.glow("flash_core%d" % beam, lk.hot, 1.0), Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.3))
	# spikes of light all round, longest back along the way the bolt came
	var spikes := Node3D.new()
	r.add_child(spikes)
	var spike := Art.soft(Color(shine.lerp(Color.WHITE, 0.62), 0.95), false)
	var back := (-dir).angle()
	for i in 7:
		var a := back + (i - 3) * 0.62 + randf_range(-0.12, 0.12)
		var length := 2.6 - absf(i - 3) * 0.42 + randf_range(-0.2, 0.2)
		var q := Art.part(spikes, Art.quad(Vector2(length, 0.2)), spike, Vector3(cos(a), sin(a), 0) * length * 0.42, Vector3(0, 0, rad_to_deg(a)))
		q.position.z = 0.02
	var glow := Art.soft(Color(shine, 0.85), false)
	Art.part(r, Art.quad(Vector2(4.2, 4.2)), glow, Vector3(0, 0, 0.05))
	var ember := Art.soft(Color(shine, 0.55), false)
	Art.part(r, Art.quad(Vector2(1.3, 1.3)), ember, Vector3(0, 0, 0.04))
	var lamp := OmniLight3D.new()
	lamp.light_color = shine
	lamp.light_energy = 2.6
	lamp.omni_range = 5.5
	lamp.omni_attenuation = 1.2
	lamp.shadow_enabled = false
	lamp.position = Vector3(0, 0, 0.7)
	r.add_child(lamp)
	mark.scale = Vector3.ONE * 0.15
	spikes.scale = Vector3.ONE * 0.25
	var tw := r.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(mark, "scale", Vector3.ONE * 0.8, 0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_property(hoop, "scale", Vector3(1, 0.15, 1), 0.15)
	tw.parallel().tween_property(spikes, "scale", Vector3.ONE, 0.09).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(spike, "albedo_color:a", 0.0, 0.14)
	tw.parallel().tween_property(glow, "albedo_color:a", 0.0, 0.16)
	tw.parallel().tween_property(lamp, "light_energy", 0.0, 0.16)
	tw.tween_callback(mark.queue_free)
	tw.tween_property(ember, "albedo_color:a", 0.0, 0.3)           # the glow that lingers
	tw.tween_callback(r.queue_free)
	spray(lv, at + Vector3(0, 0, 0.5), back, 18, 75.0, 10.0, 0.42, beam)


## Everything about a bolt moves on the game's clock, and is drawn smoothly between its ticks.
func _physics_process(delta: float) -> void:
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	_age += delta
	# from the cannon's depth onto the plane of play; the star at its nose alive
	_vis.position.z = lerpf(_vis.position.z, 0.0, 1.0 - exp(-delta * 9.0))
	var k := 1.0 + 0.22 * sin(_age * 75.0)
	_star.scale = Vector3(k, 2.0 - k, 1.0)
	_star.rotation.z = 0.12 * sin(_age * 41.0)
	# the rings it leaves in the air
	_ring -= delta
	if _ring <= 0.0 and _gone > 0.5:
		_ring = RING_EVERY
		ring(level, position + Vector3(0, 0, _vis.position.z), rotation.z, 0.1, 0.42, 0.24, 0.7, kind)
	var steps := maxi(1, ceili(vel.length() * delta / 0.3))
	var step := Vector3(vel.x, vel.y, 0.0) * delta / steps
	for i in steps:
		position += step
		_gone += step.length()
		if _strikes():
			queue_free()
			return
		if kind != Beam.WAVE and level.solid_at(position):
			impact(level, position - step, vel.normalized(), kind)
			level.struck_solid(position, vel.normalized(), power)
			queue_free()
			return
	_lay_wake()


## Whether it has struck something and is spent. Plasma is not: it goes on, and strikes each thing once.
func _strikes() -> bool:
	if kind != Beam.PLASMA:
		return level.strike(self)
	for t in level.targets.duplicate():
		if is_instance_valid(t) and not passed.has(t) and t.struck(self):
			passed.append(t)
			if t is Thing:
				return true                 # a door or a block stops it
	return false
