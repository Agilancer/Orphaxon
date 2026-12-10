## What is in a room and is not alive: hatches, blocks that can be broken, what can be picked up, what can be read or
## used. World makes them from a room's file (Room.things).
class_name Thing
extends Node3D

var world: World
var room: Room
var key := ""                         # its name in the saved game: "room/id"


static func put(t: Thing, w: World, r: Room, at: Vector3, id: String) -> Thing:
	t.world = w
	t.room = r
	t.position = at
	t.key = "%s/%s" % [r.id, id]
	r.add_child(t)
	return t


func struck(_shot: Shot) -> bool:
	return false


## A doorway in a side wall: a frame he walks through, and a domed hatch over it, shut until it is shot. The wall runs
## away from the camera, so both stand square across his way and are seen from their edge, the dome bulging into the
## room. Blue answers to any shot. The others each want one thing, once, and are blue after that: red a charged shot or
## a missile, and the rest the cannon's head of their own colour. One, "seal", has three lamps and wants three heads, in
## whatever order they are found: each lights its own and is remembered, and the third opens it.
class Hatch extends Thing:
	const TALL := 2.6
	const OPENING := 3.0              # how high the opening in the wall is
	const DEEP := 1.0                 # the frame, along his way
	const KINDS := {                  # what covers it, how that is turned and sized, and the colour of its light
		"blue": ["doors/hatch_blue", 1.0, Color(0.35, 0.80, 1.0)],
		"red": ["doors/hatch_red", 1.0, Color(1.0, 0.25, 0.22)],
		"missile": ["doorways/cover_plates", 0.96, Color(1.0, 0.72, 0.30)],
		"three": ["doorways/cover_barred", 0.96, Color(0.35, 1.0, 0.42)],
		"plasma": ["doorways/cover_plates", 0.96, Color(1.0, 0.40, 0.08)],
		"ice": ["doorways/cover_net", 0.96, Color(0.50, 0.84, 1.0)],
		"wave": ["doorways/cover_net_b", 0.96, Color(0.72, 0.36, 1.0)],
		"seal": ["doorways/cover_plates", 0.96, Color(0.92, 0.88, 0.78)],
	}
	const LAMPS := ["ice", "plasma", "wave"]                  # of the sealed one, from the top down
	var kind := "blue"
	var left := true                  # which wall it is in
	var open := false
	var locked := false               # nothing opens it: something in the room is still alive
	var rect := Rect2()
	var _vis: Node3D
	var _piece: Node3D
	var _light: OmniLight3D
	var _ring: MeshInstance3D
	var _lamps: Node3D
	var _tw: Tween

	func build(x: float, y: float, on_left: bool, what: String) -> void:
		left = on_left
		kind = what
		var into := 1.0 if on_left else -1.0                  # the way out of the wall, into the room
		rect = Rect2(x + (0.3 if on_left else -1.0), y, 0.7, OPENING)
		var frame := Kit.piece("doors/door_frame")
		var b := frame.mesh.get_aabb()
		frame.rotation_degrees.y = 90.0 * into
		frame.scale = Vector3(1.0, OPENING / b.size.y, DEEP / b.size.z)
		frame.position = Vector3(-0.2 * into, 0.0, 0.0) - frame.basis * Vector3(b.get_center().x, 0.0, b.get_center().z)
		add_child(frame)
		_vis = Node3D.new()
		_vis.position = Vector3(0.28 * into, OPENING * 0.5, 0.0)
		add_child(_vis)
		_light = OmniLight3D.new()
		_light.omni_range = 4.5
		_light.light_energy = 1.3
		_light.position = Vector3(1.7 * into, TALL * 0.5, 0.9)
		add_child(_light)
		_dress()
		room.add_solid(rect)
		room.targets.append(self)

	## The shot that opens it.
	func answers(shot: Shot) -> bool:
		if locked:
			return false
		match kind:
			"blue": return true
			"red": return shot.power >= 4 or shot is Missile
			"missile": return shot is Missile
			"three": return shot.kind == Beam.THREE or shot is Missile
			"plasma": return shot.kind == Beam.PLASMA and not shot is Missile
			"ice": return shot.kind == Beam.ICE and not shot is Missile
			"wave": return shot.kind == Beam.WAVE and not shot is Missile
			"seal": return lacks().is_empty()
		return false

	## Which of its three lamps are still dark.
	func lacks() -> Array:
		return LAMPS.filter(func(l: String) -> bool: return not world.state.opened.has(key + ":" + l))

	## A shot on the sealed door: lights the lamp of its colour. What it still wants is said only of heads he has.
	func _light_one(shot: Shot) -> void:
		var k: String = Beam.KEYS[shot.kind]
		if not shot is Missile and k in lacks():
			world.state.opened[key + ":" + k] = true
			Shot.flash(room, shot.position + Vector3(0, 0, 0.5), 0.9, 0.0, shot.kind)
			_dress()
			return
		Shot.impact(room, shot.position, shot.vel.normalized(), shot.kind)
		var has := lacks().filter(func(l: String) -> bool: return world.player.gear.has(l))
		world.hud.hint("locked_" + str(has[0] if not has.is_empty() else lacks()[0]))

	func _dress() -> void:
		if _piece != null:
			_piece.queue_free()
		var k: Array = KINDS[kind]
		_piece = Node3D.new()
		_piece.rotation_degrees.y = 90.0 if left else -90.0
		_vis.add_child(_piece)
		var m := Kit.piece(k[0])
		var b := m.mesh.get_aabb()
		m.scale = Vector3.ONE * (TALL * k[1] / b.size.y)
		if (k[0] as String).begins_with("doorways/"):
			m.scale.z *= 0.62                                # they are deep: half of one would stand in the wall
			m.position.z = -0.1
		_piece.add_child(m)
		# the rim of the dome is lit in its colour, so that one knows it from its edge as well as from its face
		var t := TorusMesh.new()
		t.inner_radius = TALL * 0.5 - 0.05
		t.outer_radius = TALL * 0.5 + 0.05
		t.rings = 40
		t.ring_segments = 8
		_ring = Art.part(_piece, t, Art.glow("hatch_" + ("shut" if locked else kind), _colour(), 1.5), Vector3(0, 0, 0.10), Vector3(90, 0, 0))
		_light.light_color = _colour()
		if _lamps != null:
			_lamps.queue_free()
			_lamps = null
		if kind != "seal":
			return
		# three lamps, one over another, on the side of the door that faces the camera
		_ring.visible = false
		_lamps = Node3D.new()
		_vis.add_child(_lamps)
		var dark := lacks()
		for i in 3:
			var c: Color = KINDS[LAMPS[i]][2]
			var on: bool = not LAMPS[i] in dark
			var at := Vector3(0.16 if left else -0.16, 0.86 - 0.86 * i, TALL * 0.5 - 0.06)
			Art.part(_lamps, Art.box(Vector3(0.30, 0.74, 0.10)), Art.mat("seal_case", Color(0.16, 0.16, 0.18), 0.5, 0.6), at - Vector3(0, 0, 0.05))
			Art.part(_lamps, Art.box(Vector3(0.17, 0.60, 0.08)), Art.glow("seal_%s_%s" % [LAMPS[i], on], c if on else c.darkened(0.62), 2.2 if on else 0.7), at + Vector3(0, 0, 0.03))
			if on:
				Art.part(_lamps, Art.quad(Vector2(1.3, 1.5)), Art.soft(Color(c, 0.5), false), at + Vector3(0, 0, 0.12))

	func _colour() -> Color:
		return Color(0.55, 0.10, 0.08) if locked else KINDS[kind][2]

	func lock(on: bool) -> void:
		if locked == on:
			return
		locked = on
		if on:
			swing(false)
		_dress()

	func struck(shot: Shot) -> bool:
		if open:
			return false
		var d := shot.position - (global_position + Vector3(0.65 if left else -0.65, 1.5, 0))
		if absf(d.x) > 0.6 + shot.radius or absf(d.y) > 1.55:
			return false
		if kind == "seal" and not locked and not lacks().is_empty():
			_light_one(shot)
			if not lacks().is_empty():
				return true
		if not answers(shot):
			Shot.impact(room, shot.position, shot.vel.normalized(), shot.kind)
			if not locked:
				world.hud.hint("locked_" + kind)
			return true
		if kind != "blue":
			kind = "blue"
			world.state.opened[key] = true
			_dress()
		Shot.flash(room, shot.position + Vector3(0, 0, 0.5), 0.7, 0.0, shot.kind)
		swing(true)
		return true

	func swing(to_open: bool, at_once := false) -> void:
		if open == to_open and not at_once:
			return
		open = to_open
		room.open_solid(rect, to_open)
		# it folds back flat into its frame
		if _tw != null:
			_tw.kill()
		if at_once:
			_vis.visible = not to_open
			_vis.scale.x = 1.0
			return
		_vis.visible = true
		_tw = create_tween()
		_tw.tween_property(_vis, "scale:x", 0.03 if to_open else 1.0, 0.16).from(1.0 if to_open else 0.03) \
			.set_ease(Tween.EASE_IN if to_open else Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		if to_open:
			_tw.tween_callback(_vis.hide)

	func _physics_process(_d: float) -> void:
		if open and absf(world.player.global_position.x - global_position.x) > 4.5:
			swing(false)


## A block, or anything else that stands in the way until it is broken.
class Block extends Thing:
	var hard := false
	var flesh := false
	var rect := Rect2()
	var _vis: Node3D

	func build(piece: String, size: Vector2, needs_charge: bool, scl := 1.0, ry := 0.0) -> void:
		hard = needs_charge
		rect = Rect2(position.x - size.x * 0.5, position.y, size.x, size.y)
		_vis = Node3D.new()
		add_child(_vis)
		var m := Kit.piece(piece)
		m.scale = Vector3.ONE * scl
		m.rotation_degrees.y = ry
		_vis.add_child(m)
		room.add_solid(rect)
		room.targets.append(self)

	func struck(shot: Shot) -> bool:
		var r := rect.grow(shot.radius)
		if not r.has_point(Vector2(shot.position.x, shot.position.y)):
			return false
		if hard and shot.power < 4:
			Shot.impact(room, shot.position, shot.vel.normalized(), shot.kind)
			_shiver()
			return true
		smash()
		return true

	func _shiver() -> void:
		var tw := _vis.create_tween()
		for i in 3:
			tw.tween_property(_vis, "position:x", 0.05, 0.03)
			tw.tween_property(_vis, "position:x", -0.05, 0.03)
		tw.tween_property(_vis, "position:x", 0.0, 0.03)

	func smash() -> void:
		world.state.broken[key] = true
		room.gone_for.append(key)
		room.targets.erase(self)
		room.open_solid(rect, true)
		var c := Vector3(rect.get_center().x, rect.get_center().y, 0.4)
		Shot.impact(room, c, Vector2.RIGHT)
		Art.burst(room, c, Color(0.5, 0.1, 0.35) if flesh else Color(0.45, 0.44, 0.42), 40 if flesh else 22, 8.0, 0.12 if flesh else 0.09, 0.8)
		if flesh:
			var tw := _vis.create_tween()
			tw.tween_property(_vis, "scale", Vector3(1.1, 0.05, 1.1), 0.45).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			tw.tween_callback(queue_free)
		else:
			queue_free()


## Something to pick up. What is small he takes by walking into it. What somebody wore, or fitted to a cannon, stands
## where it was left, and he has to mean it: a button takes it.
class Pickup extends Thing:
	const PIECES := {                 # the piece of the kit, how large, its light, and whether it stays
		"energy": ["pickups_2/health_cell", 0.8, Color(0.5, 1.0, 0.7), false],
		"shells": ["pickups_2/missile_pack", 0.8, Color(1.0, 0.7, 0.4), false],
		"tank": ["pickups/energy_tank", 1.0, Color(0.4, 0.85, 1.0), true],
		"missiles": ["upgrades_supplies/charges", 0.95, Color(1.0, 0.62, 0.35), true],
		"boots": ["upgrades_worn/boot", 0.8, Color(1.0, 0.86, 0.6), true],
		"dash": ["upgrades_worn/dash_unit", 1.45, Color(0.5, 0.85, 1.0), true],
		"plate": ["upgrades_worn/chest_plate", 1.35, Color(1.0, 0.8, 0.5), true],
		"claw": ["upgrades_worn/claw", 1.5, Color(1.0, 0.8, 0.5), true],
		"three": ["upgrades_beams/head_three", 1.7, Color(0.30, 1.0, 0.40), true],
		"ice": ["upgrades_beams/head_ice", 1.7, Color(0.45, 0.80, 1.0), true],
		"plasma": ["upgrades_beams/head_plasma", 1.7, Color(1.0, 0.42, 0.12), true],
		"wave": ["upgrades_beams/head_wave", 1.7, Color(0.72, 0.36, 1.0), true],
	}
	const BY_HAND := ["boots", "dash", "plate", "claw", "three", "ice", "plasma", "wave"]
	var what := ""
	var life := INF
	var by_hand := false
	var _t := 0.0
	var _vis: Node3D
	var _glow: MeshInstance3D

	static func sheet_of(kind: String) -> String:
		return (PIECES[kind][0] as String).get_base_dir()

	func build(kind: String) -> void:
		what = kind
		by_hand = kind in BY_HAND
		_vis = Node3D.new()
		add_child(_vis)
		var p: Array = PIECES[kind]
		if kind == "boots":
			for i in 2:                                      # side by side, toes to the front, as one leaves them
				var m := Kit.piece(["upgrades_worn/boot", "upgrades_worn/boot_b"][i], false)
				m.scale = Vector3.ONE * p[1]
				m.position = Vector3(-0.12 + 0.24 * i, 0.0, 0.0)
				m.rotation_degrees.y = 24.0
				_vis.add_child(m)
		else:
			var m := Kit.piece(p[0], false)
			m.scale = Vector3.ONE * p[1]
			_vis.add_child(m)
		if not p[3]:
			life = 9.0
		if by_hand and kind != "boots":
			_vis.position.y = 0.95
		var l := OmniLight3D.new()
		l.light_color = p[2]
		l.light_energy = 2.6 if by_hand else (1.4 if p[3] else 0.5)
		l.omni_range = 4.5 if by_hand else (3.5 if p[3] else 1.8)
		l.position = Vector3(0, 0.5 if by_hand else 0.0, 0.8)
		add_child(l)
		if by_hand:
			# a ring of its own light on the ground, as what one is given has in every room
			var hoop := Art.part(self, Art.torus(0.62, 0.68), Art.glow("prize_" + kind, p[2], 1.6), Vector3(0, 0.03, 0), Vector3.ZERO, Vector3(1, 0.3, 1))
			hoop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_glow = Art.part(self, Art.quad(Vector2(2.9, 2.9)), Art.soft(Color(p[2], 0.36), false), Vector3(0, 0.45 if kind == "boots" else 0.95, -0.35))

	func near() -> bool:
		var d := world.player.global_position - global_position
		return by_hand and is_visible_in_tree() and absf(d.x) < 1.0 and d.y > -0.6 and d.y < 1.6 and world.player.is_on_floor()

	func _physics_process(delta: float) -> void:
		_t += delta
		if by_hand:
			if what != "boots":
				_vis.rotation.y = _t * 0.7
				_vis.position.y = 0.95 + 0.05 * sin(_t * 1.6)
			_glow.scale = Vector3.ONE * (0.9 + 0.12 * sin(_t * 2.1))
			return
		_vis.rotation.y = _t * 1.6
		_vis.position.y = 0.1 * sin(_t * 2.4)
		life -= delta
		if life < 2.0:
			_vis.visible = fmod(life, 0.2) > 0.08
		if life <= 0.0:
			queue_free()
			return
		var d := world.player.global_position + Vector3(0, 0.9, 0) - global_position
		if absf(d.x) < 0.75 and absf(d.y) < 1.25:
			world.take(self)
			queue_free()


## Something to read or use: a small light over it, and, when he is beside it, the button to press.
class Spot extends Thing:
	var kind := "read"                # read, save, map, booth, lift, end
	var to_room := ""                 # where the lift goes
	var to_at := Vector2.ZERO
	var after := ""                   # the great animal that has to be dead first
	var texts: PackedStringArray
	var wide := 1.2
	var ready_ := true
	var _mark: MeshInstance3D
	var _t := 0.0

	func build(k: String, ids: PackedStringArray, reach: float, up := 1.6) -> void:
		kind = k
		texts = ids
		wide = reach
		_mark = Art.part(self, Art.quad(Vector2(0.5, 0.5)), Art.soft(Color(1.0, 0.82, 0.5, 0.9)), Vector3(0, up, 0.5))
		_mark.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

	func near() -> bool:
		var d := world.player.global_position - global_position
		return ready_ and (after == "" or world.state.bosses.has(after)) and is_visible_in_tree() and absf(d.x) < wide and d.y > -0.6 and d.y < 1.6 and world.player.is_on_floor()

	func _process(delta: float) -> void:
		_t += delta
		_mark.visible = ready_ and kind == "read"
		var known: bool = kind == "read" and texts.size() > 0 and world.state.read.has(texts[0])
		_mark.scale = Vector3.ONE * ((0.45 if known else 0.9) + 0.15 * sin(_t * 3.0))


## Words that come by themselves when he is near: a voice, or something seen in passing.
class Voice extends Thing:
	var text := ""
	var reach := Vector2(4, 3)
	var every := INF                  # seconds until it is said again
	var _wait := 0.35

	## A scrap of paper on the floor, held down by whatever was to hand.
	func paper() -> void:
		var m := Art.mat("paper", Color(0.78, 0.75, 0.66), 0.9)
		Art.part(self, Art.box(Vector3(0.26, 0.006, 0.19)), m, Vector3(0.0, 0.06, 0.55), Vector3(0, 17, 0))
		var ink := Art.mat("ink", Color(0.12, 0.12, 0.16), 0.9)
		for i in 3:
			Art.part(self, Art.box(Vector3(0.17 - 0.04 * (i % 2), 0.002, 0.012)), ink, Vector3(-0.01, 0.065, 0.50 + i * 0.045), Vector3(0, 17, 0))
		var bolt := Art.mat("bolt_iron", Color(0.25, 0.24, 0.23), 0.5, 0.8)
		Art.part(self, Art.cyl(0.05, 0.05, 0.09, 6), bolt, Vector3(0.09, 0.1, 0.5))

	func _physics_process(delta: float) -> void:
		var d := world.player.global_position - global_position
		if not Game.inst.playing or absf(d.x) > reach.x or absf(d.y) > reach.y:
			return
		_wait -= delta
		if _wait <= 0.0 and not world.hud.speaking():
			_wait = every
			world.hud.say(text)
			world.state.read[text] = true
			if every == INF:
				set_physics_process(false)
