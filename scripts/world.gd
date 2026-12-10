## The game: the rooms of Selkirk, the man walking through them, and what has been done there. Rooms are built once, from
## their files in levels/, while the title is up; only the one he is in is in the tree. What has been changed for good is
## in `state`, which is also what a saving station writes down.
class_name World
extends Game

const AREAS := {                        # what is in memory together: the lift goes from one to the other
	"top": ["pad", "gate", "hall", "rest", "back"],
	"four": ["four", "road", "face", "store", "freezer", "hanging", "roost", "power"],
}
const ALWAYS := ["doors", "pickups", "pickups_2"]
const BEASTS := {"walker": "enemies/husk", "crab": "enemies/crawler", "washing": "enemies/flyer", "lamp": "enemies/dropper", "hruska": "enemies/brute",
	"stalker": "enemies/stalker", "beetle": "enemies/beetle", "gut": "enemies/burrower", "spitter": "spitter", "drifter": "drifter",
	"boss borer": "enemies/borer", "boss shroud": "shroud", "boss lampmother": "enemies/lampmother", "boss titan": "enemies/titan"}
const COVERS := {"three": "doorways", "missile": "doorways", "plasma": "doorways", "ice": "doorways", "wave": "doorways", "seal": "doorways"}
static var SAVE := "user://selkirk.save"      # the tests keep theirs elsewhere
const LENS := 23.0                    # a long lens: what stands square to the view looks so, across the whole picture
const PITCH := 0.115                  # the camera looks down on the floors by this much, so what is painted there can be read
const LAND_PITCH := 0.075             # out of doors, where there is a sky to see

var rooms := {}
var area := "top"
static var sheets_now: Array = []     # what is being brought in
var state := {}
var hud: Hud
var since_shot := 9.0
var busy := false                     # going from one room to another, or ending
var deaf := 0.0                       # seconds in which he takes no orders: the press that closed a page is not for him
var _env: Environment
var _dark_sky: Sky
var _night: Sky
var _sun: DirectionalLight3D
var _shine: DirectionalLight3D
var _rim: DirectionalLight3D
var _fill: DirectionalLight3D
var _cam_at := Vector2.ZERO
var _view := 10.0
var _floor_y := 0.0
var _lead := 1.0
var _pitch := PITCH
var _contact: MeshInstance3D
var _contact_mat: StandardMaterial3D
var _snap := {}                       # as it was when he last saved
var _spots: Array = []
var _vent := 0.0
var _hruska: Hruska
var _shake := 0.0


static func fresh() -> Dictionary:
	return {"room": "pad", "x": 23.4, "y": 7.2, "energy": 99, "tanks": 0, "charge": false, "mapped": false, "read": {}, "opened": {},
		"broken": {}, "taken": {}, "seen": {}, "walkers": {}, "killed": {}, "tins": [], "hruska": "", "time": 0.0,
		"gear": {}, "beam": 0, "missiles": 0, "missiles_most": 0, "bosses": {}}


static func area_of(id: String) -> String:
	for a: String in AREAS:
		if id in AREAS[a]:
			return a
	return "top"



static func has_save() -> bool:
	return FileAccess.file_exists(SAVE)


## Every sheet of the kit an area's rooms use, read out of their files.
static func sheets(which := "top") -> Array:
	var got := {}
	for s in ALWAYS:
		got[s] = true
	var re := RegEx.create_from_string("\\b([a-z0-9_]+)/[a-z0-9_]+")
	var said := RegEx.create_from_string("(?m)^(door|pick|boss|[a-z]+) (.*)$")
	for id: String in AREAS[which]:
		var t := FileAccess.get_file_as_string("res://levels/%s.txt" % id)
		for m in re.search_all(t):
			if ResourceLoader.exists(Kit.path_of(m.get_string(1))):
				got[m.get_string(1)] = true
		for m in said.search_all(t):
			var word := m.get_string(1)
			var more := m.get_string(2).split(" ", false)
			if word == "boss":
				word = "boss " + more[0]
				if more[0] == "lampmother":
					got["enemies/dropper"] = true
				for k in more:
					if k.begins_with("reward="):
						got[Thing.Pickup.sheet_of(k.substr(7))] = true
			elif word == "pick" and Thing.Pickup.PIECES.has(more[0]):
				got[Thing.Pickup.sheet_of(more[0])] = true
			elif word == "door" and COVERS.has(more[4]):
				got[COVERS[more[4]]] = true
			if BEASTS.has(word):
				got[BEASTS[word]] = true
	return got.keys()


func _ready() -> void:
	_setup_input()
	state = fresh()
	_lights()
	cam = Camera3D.new()
	cam.fov = LENS
	cam.near = 1.0
	cam.far = 300.0
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(cam)
	cam.make_current()
	hud = Hud.new(self)
	for id: String in AREAS[area]:
		if not rooms.has(id):
			build(id)
	add_child(hud)
	player = Player.new()
	player.name = "Player"
	add_child(player)
	player.hurt_by.connect(_hurt)
	player.out_of.connect(func(_what: String) -> void: hud.hint("out", 1.4))
	_foot_dark()
	var ui := CanvasLayer.new()
	ui.layer = 10
	add_child(ui)
	ui.add_child(TouchPad.new())
	_go_to(state.room, Vector2(state.x, state.y))
	# the looks of a shot are made ready now, out of sight, so that the first one does not stop the game
	var hidden := Vector3(player.position.x, player.position.y - 40.0, -30.0)
	Shot.fire(level, hidden, Vector2.RIGHT, 0.1).life = 0.15
	Shot.muzzle_flash(level, hidden, 0.0)
	Shot.flash(level, hidden, 0.5)
	Shot.impact(level, hidden)
	for k in range(1, Beam.KEYS.size()):
		Shot.fire(level, hidden + Vector3(0, -2.0 * k, 0), Vector2.RIGHT, 0.1, 1, k).life = 0.15


func build(id: String) -> void:
	var r := Room.read(id)
	rooms[id] = r
	_furnish(r)
	if Pace.plain:
		Pace.dim(r)


func _lights() -> void:
	var we := WorldEnvironment.new()
	_env = Environment.new()
	_env.background_mode = Environment.BG_COLOR
	_env.background_color = Hud.DARK
	_dark_sky = Sky.new()
	var sm := ProceduralSkyMaterial.new()                  # only to be mirrored in metal
	sm.sky_top_color = Color(0.46, 0.50, 0.56)
	sm.sky_horizon_color = Color(0.24, 0.26, 0.30)
	sm.ground_horizon_color = Color(0.15, 0.14, 0.13)
	sm.ground_bottom_color = Color(0.09, 0.085, 0.08)
	sm.sun_angle_max = 0.0
	_dark_sky.sky_material = sm
	_dark_sky.radiance_size = Sky.RADIANCE_SIZE_128
	_night = Sky.new()
	var nm := ShaderMaterial.new()
	nm.shader = load("res://shaders/night.gdshader")
	_night.sky_material = nm
	_night.radiance_size = Sky.RADIANCE_SIZE_128
	_env.sky = _dark_sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.tonemap_exposure = 1.25
	_env.tonemap_white = 1.6
	_env.glow_enabled = true
	_env.glow_intensity = 0.55
	_env.glow_bloom = 0.04
	_env.glow_hdr_threshold = 0.95
	we.environment = _env
	add_child(we)
	_sun = DirectionalLight3D.new()                        # what is left of the day, low and red, from behind the mast
	_sun.basis = Basis.looking_at(Vector3(-0.72, -0.30, 0.55), Vector3.UP)
	_sun.light_color = Color(1.0, 0.64, 0.42)
	_sun.light_energy = 1.5
	_sun.shadow_enabled = true
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_sun.directional_shadow_max_distance = 60.0
	_sun.shadow_blur = 1.4
	add_child(_sun)
	_shine = DirectionalLight3D.new()                      # the planet's light
	_shine.rotation_degrees = Vector3(-42.0, -32.0, 0.0)
	_shine.light_color = Color(0.60, 0.70, 0.95)
	_shine.light_energy = 0.55
	add_child(_shine)
	_fill = DirectionalLight3D.new()                       # indoors: what keeps the dark from swallowing the room whole
	_fill.rotation_degrees = Vector3(-34.0, -28.0, 0.0)
	_fill.light_specular = 0.3
	add_child(_fill)
	RenderingServer.directional_shadow_atlas_set_size(2048 if Packs.light() else 4096, true)
	_rim = DirectionalLight3D.new()                        # on him alone, from behind and above
	_rim.rotation_degrees = Vector3(-38.0, 172.0, 0.0)
	_rim.light_color = Color(0.5, 0.66, 1.0)
	_rim.light_energy = 4.6
	_rim.light_cull_mask = 2
	_rim.light_specular = 5.0                              # a thin cold edge on his head and shoulders (his armour hardly shines)
	add_child(_rim)


func _foot_dark() -> void:
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 1))
	g.set_color(1, Color(0, 0, 0, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	_contact_mat = StandardMaterial3D.new()
	_contact_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_contact_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_contact_mat.albedo_texture = tex
	_contact_mat.render_priority = 2
	var q := QuadMesh.new()
	q.size = Vector2(1.7, 1.2)
	q.orientation = PlaneMesh.FACE_Y
	_contact = MeshInstance3D.new()
	_contact.mesh = q
	_contact.material_override = _contact_mat
	_contact.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_contact.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_contact)


# --- what is in the rooms --------------------------------------------------------------------------------------------

static func _xy(d: Dictionary, i: int) -> Vector3:
	return Vector3(float(d.a[i]), float(d.a[i + 1]), float(d.get("z", "0")))


## What stays: hatches, blocks, things to read and use, voices. Once, when the room is built.
func _furnish(r: Room) -> void:
	for d: Dictionary in r.things:
		var a: Array = d.a
		match a[0]:
			"door":
				var h := Thing.put(Thing.Hatch.new(), self, r, _xy(d, 2), a[1]) as Thing.Hatch
				h.build(float(a[2]), float(a[3]), a[4] == "l", a[5])
			"block":
				var b := Thing.put(Thing.Block.new(), self, r, _xy(d, 2), a[1]) as Thing.Block
				b.build(a[4], Vector2(Room._f(d, "w", 1.0), Room._f(d, "h", 1.0)), Room._f(d, "hard", 0.0) > 0.0, Room._f(d, "s", 1.0), Room._f(d, "ry", 0.0))
				b.flesh = d.has("flesh")
			"use":
				var s := Thing.put(Thing.Spot.new(), self, r, _xy(d, 2), a[1] + a[2] + a[3]) as Thing.Spot
				s.build(a[1], PackedStringArray((d.get("text", "") as String).split(",", false)), Room._f(d, "reach", 1.1), Room._f(d, "up", 1.6))
				if d.has("id"):
					r.props[d.id] = s
				if d.has("to"):
					var t: PackedStringArray = d.to.split(",")
					s.to_room = t[0]
					s.to_at = Vector2(float(t[1]), float(t[2]))
				s.after = d.get("after", "")
			"voice":
				var v := Thing.put(Thing.Voice.new(), self, r, _xy(d, 2), a[1]) as Thing.Voice
				v.text = a[1]
				v.reach = Vector2(Room._f(d, "rx", 4.0), Room._f(d, "ry", 3.0))
				v.every = Room._f(d, "every", INF)
				if d.has("paper"):
					v.paper()
			"exit", "mark", "pick", "vent", "boss", "walker", "hruska", "crab", "washing", "lamp", "stalker", "beetle", "gut", "spitter", "drifter":
				pass
			_:
				assert(false, "%s.txt: what is this? %s" % [r.id, a])


## What comes and goes: the animals, the people, what is lying about. Each time he comes in.
func _people(r: Room) -> void:
	_hruska = null
	for d: Dictionary in r.things:
		var a: Array = d.a
		match a[0]:
			"crab": Crab.at(self, r, Vector2(float(a[1]), float(a[2])), Room._f(d, "way", 1.0))
			"washing": Washing.at(self, r, Vector2(float(a[1]), float(a[2])))
			"lamp": Lamp.at(self, r, Vector2(float(a[1]), float(a[2])))
			"stalker": Stalker.at(self, r, Vector2(float(a[1]), float(a[2])), Room._f(d, "way", 1.0))
			"beetle": Beetle.at(self, r, Vector2(float(a[1]), float(a[2])), Room._f(d, "way", 1.0))
			"spitter": Spitter.at(self, r, Vector2(float(a[1]), float(a[2])), d.has("over"))
			"drifter": Drifter.at(self, r, Vector2(float(a[1]), float(a[2])), Vector2(Room._f(d, "lo", 0.0), Room._f(d, "hi", 0.0)))
			"gut": Gut.at(self, r, float(a[1]), float(a[2]), float(a[3]))
			"boss":
				if state.bosses.has(a[1]):
					_reward(r, a[1], d)
				else:
					Boss.at(a[1], self, r, Vector2(float(a[2]), float(a[3])), d)
			"walker":
				var n := int(a[1])
				if state.killed.has(n) or state.walkers.has(n):
					continue
				var call_x := INF
				if d.has("call"):
					call_x = float(d.call)
				var at: Vector3 = r.numbers[n] if a[2] == "on" else Vector3(float(a[2]), float(a[3]), 0.0)
				var w := Walker.at(self, r, Vector2(at.x, at.y), n, call_x)
				w.position.z = Room._f(d, "z", -0.35)
				w.wake = Room._f(d, "wake", INF)
				if Room._f(d, "lying", 0.0) > 0.0:
					w.lying = true
					w.state = Walker.DOWN
					w.anim.play("downed")
			"hruska":
				if state.killed.has(212):
					continue
				_hruska = Hruska.at(self, r, Vector2(float(a[1]), float(a[2])), float(a[3]), float(a[4]))
				if state.hruska == "sat":
					_hruska.sit()
			"pick":
				_lay_out(r, a[1], a[2], _xy(d, 3))
	# the called ones he has let by are on their numbers at the steps
	for n: int in state.walkers:
		if state.walkers[n] == r.id and r.numbers.has(n) and not state.killed.has(n):
			var w := Walker.at(self, r, Vector2(r.numbers[n].x, r.numbers[n].y), n, r.numbers[n].x)
			w.position.z = -0.35
	for t: Array in state.tins:
		if t[0] == r.id:
			_tin(r, t[1], t[2], t[3])
	if r.props.has("lastdoor"):
		_dark_beyond(r)
		if state.opened.has("back/lastdoor"):
			_open_last(true)


func _lay_out(r: Room, kind: String, id: String, at: Vector3) -> void:
	if state.taken.has("%s/%s" % [r.id, id]):
		return
	var p := Thing.put(Thing.Pickup.new(), self, r, at, id) as Thing.Pickup
	p.build(kind)


## What one of the great animals had in it, and a tin.
func _reward(r: Room, which: String, d: Dictionary) -> void:
	if not d.has("reward"):
		return
	var at := Vector2(Room._f(d, "rx", float(d.a[2])), Room._f(d, "ry", float(d.a[3])))
	_lay_out(r, d.reward, which, Vector3(at.x, at.y, 0.0))
	if d.has("tin"):
		_tin(r, at.x + 1.05, at.y, int(d.tin))


## The doors of the room he is in, shut while something in it is to be fought, and open again after.
func shut(on: bool) -> void:
	player.hero.seen_through(on)
	for c in level.get_children():
		if c is Thing.Hatch:
			c.lock(on)


func boss_down(b: Boss) -> void:
	state.bosses[b.key] = true
	hud.boss(null)
	_shake = 1.0


func boss_gone(b: Boss) -> void:
	shut(false)
	for d: Dictionary in (level as Room).things:
		if d.a[0] == "boss" and d.a[1] == b.key:
			_reward(level as Room, b.key, d)
	_pick_spots()


func _clear(r: Room, walked_on: bool) -> void:
	for c in r.get_children():
		if walked_on and c is Walker and not c.dead and c.called and c.wake == INF:
			state.walkers[c.number] = "pad"
		if c is Foe or c is Shot or c is Thing.Pickup or c.is_in_group("passing"):
			r.targets.erase(c)
			c.queue_free()


## What is on the map, for Hud: hatches and stations.
func marks(r: Room) -> Array:
	var out := []
	for d: Dictionary in r.things:
		var a: Array = d.a
		if a[0] == "door":
			out.append({"kind": "door", "col": Thing.Hatch.KINDS["blue" if state.opened.has("%s/%s" % [r.id, a[1]]) else a[5]][2], "x": float(a[2]), "y": float(a[3]) + 1.5})
		elif a[0] == "use" and a[1] != "read":
			out.append({"kind": a[1], "x": float(a[2]), "y": float(a[3]) + 1.0})
		elif a[0] == "mark":
			out.append({"kind": a[1], "x": float(a[2]), "y": float(a[3])})
	return out


func drop(r: Room, at: Vector2) -> void:
	if randf() > (0.75 if state.energy < 50 else 0.4):
		return
	var p := Thing.put(Thing.Pickup.new(), self, r, Vector3(at.x, at.y + 0.2, 0.0), "drop") as Thing.Pickup
	p.build("shells" if player.missiles < player.missiles_most and randf() < 0.4 else "energy")


func most() -> int:
	return 99 + 100 * int(state.tanks)


func take(p: Thing.Pickup) -> void:
	Art.burst(level, p.global_position + Vector3(0, 0, 0.4), Color(0.6, 1.0, 0.8), 14, 3.0, 0.05, 0.5)
	match p.what:
		"tank":
			state.tanks += 1
			state.taken[p.key] = true
			state.energy = most()
			hud.hint("tank", 3.0)
		"missiles":
			var first: bool = state.missiles_most == 0
			player.missiles_most += 10 if first else 5
			player.missiles = player.missiles_most
			state.missiles_most = player.missiles_most
			state.taken[p.key] = true
			if first:
				_show_off("missiles", p.global_position)
			else:
				hud.hint("more", 3.0)
		"energy": state.energy = mini(most(), state.energy + 20)
		"shells": player.missiles = mini(player.missiles_most, player.missiles + 2)
		_:
			state.gear[p.what] = true
			state.taken[p.key] = true
			_keep()
			if Beam.key_of(p.what) > 0:
				state.beam = Beam.key_of(p.what)
			player.outfit(state)
			_show_off(p.what, p.global_position)


## What he carries, written into the state.
func _keep() -> void:
	state.beam = player.beam
	state.missiles = player.missiles


## He has something new: its name, its tag, and how it is used.
func _show_off(what: String, at: Vector3) -> void:
	var k := maxi(0, Beam.key_of(what))
	Shot.flash(level, at + Vector3(0, 0.9, 0.6), 1.6, 0.0, k)
	for i in 3:
		Shot.ring(level, player.global_position + Vector3(0, 0.5 + 0.5 * i, 0.2), PI * 0.5, 0.5, 3.0, 0.5 + 0.1 * i, 0.8, k)
	await get_tree().create_timer(0.35).timeout
	hud.got(what)
	await hud.closed
	# it goes on
	for i in 2:
		Shot.ring(level, player.global_position + Vector3(0, 1.1, 0.2), 0.0 if i == 0 else PI * 0.5, 0.3, 3.4, 0.5, 0.9, k)
	Art.burst(level, player.hero.muzzle() if k > 0 else player.global_position + Vector3(0, 1, 0.4), Beam.look(k).glow, 26, 5.0, 0.06, 0.6)


func killed(w: Foe) -> void:
	var n: int = w.number
	state.killed[n] = true
	if n == 212:
		state.hruska = "shot"
	var y := w.global_position.y
	state.tins.append([(level as Room).id, w.global_position.x, y, n])
	_tin(level as Room, w.global_position.x, y, n)


## A called one has walked out of this room: it is on its way to its number, and is found there.
func gone_home(w: Walker) -> void:
	state.walkers[w.number] = "pad"
	w.dead = true
	(level as Room).targets.erase(w)
	w.queue_free()


## A bit of tin with a number on it, where it fell.
func _tin(r: Room, x: float, y: float, n: int) -> void:
	var t := Node3D.new()
	t.add_to_group("passing")
	t.position = Vector3(x, y + 0.17, 0.5)
	t.rotation = Vector3(deg_to_rad(64.0), 0.0, 0.0)            # it has come to rest on its edge, and can be read from where one sits
	t.rotate_z(sin(n * 3.1) * 0.12)
	Art.part(t, Art.box(Vector3(0.62, 0.025, 0.38)), Art.mat("tin", Color(0.82, 0.79, 0.71), 0.5, 0.35))
	var m := Paint.number(n, Vector3(0, 0.018, 0), Color(0.05, 0.05, 0.05), 0.30, 0.54)
	m.rotation.y = 0.0
	t.add_child(m)
	var l := OmniLight3D.new()                                  # a little of the light of the hall, so that it is seen at all
	l.light_color = Color(1.0, 0.9, 0.75)
	l.light_energy = 1.5
	l.omni_range = 1.8
	l.position = Vector3(0.0, 1.0, 0.1)
	t.add_child(l)
	r.add_child(t)


# --- Hruska's door ---------------------------------------------------------------------------------------------------

func hruska_hit() -> void:
	_vent = maxf(_vent, 0.0)


func hruska_sat(h: Hruska) -> void:
	state.hruska = "sat"
	player.carried = false
	var r := level as Room
	var s := r.props.get("clipboard") as Thing.Spot
	if s != null:
		s.ready_ = true
	var _unused := h


## What is behind the last door is not to be seen before it opens: a block of the dark that is between rooms, filling it.
func _dark_beyond(r: Room) -> void:
	if r.props.has("beyond"):
		r.props["beyond"].free()
	var door: Node3D = r.props["lastdoor"]
	var x0 := door.position.x + 0.45
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(12.0, 8.4, 8.0)
	mi.mesh = b
	mi.position = Vector3(x0 + 6.0, door.position.y + 3.9, Room.ZF + 0.02 - 4.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.disable_fog = true
	m.albedo_color = Color(0.006, 0.006, 0.008)
	mi.material_override = m
	r.add_child(mi)
	r.props["beyond"] = mi


func _open_last(at_once: bool) -> void:
	var r: Room = rooms["back"]
	var door: Node3D = r.props["lastdoor"]
	var rect := Rect2(door.position.x - 0.9, door.position.y, 1.8, 4.2)
	for q: Rect2 in r._rects:
		if absf(q.get_center().x - door.position.x) < 0.6 and q.size.y > 3.0:
			rect = q
	r.open_solid(rect, true)
	state.opened["back/lastdoor"] = true
	var dark: MeshInstance3D = r.props["beyond"]
	if at_once:
		door.position.y = 3.0 + 4.4
		dark.hide()
		return
	var m := dark.material_override as StandardMaterial3D
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var fade := dark.create_tween()
	fade.tween_property(m, "albedo_color:a", 0.0, 2.2).set_delay(0.5)
	fade.tween_callback(dark.hide)
	var tw := door.create_tween()
	tw.tween_property(door, "position:y", 3.0 + 4.4, 2.6).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	_shake = 2.4


# --- going about -----------------------------------------------------------------------------------------------------

func _go_to(id: String, at: Vector2, vel := Vector2.ZERO, walked_on := false) -> void:
	var r: Room = rooms[id]
	if level != null:
		_clear(level as Room, walked_on)
		remove_child(level)
	player.let_go()
	player.carried = false
	level = r
	add_child(r)
	state.room = id
	player.place(Vector3(at.x, at.y, 0.0))
	player.velocity = Vector3(vel.x, vel.y, 0.0)
	_people(r)
	var out := r.outside
	_sun.visible = out
	_shine.visible = out
	_fill.visible = not out
	_fill.light_color = r.fill
	_fill.light_energy = r.fill_e
	_rim.light_energy = 4.6 if out else (7.0 if area == "four" else 3.2)      # down there he is as dark as the rock
	_env.background_mode = Environment.BG_SKY if out else Environment.BG_COLOR
	_env.sky = _night if out else _dark_sky
	_env.ambient_light_color = r.ambient
	_env.ambient_light_energy = r.ambient_e
	_env.fog_enabled = r.fog_d > 0.0
	_env.fog_light_color = r.fog
	_env.fog_light_energy = 1.0
	_env.fog_density = r.fog_d
	_env.fog_sky_affect = 0.0
	_view = r.view
	_floor_y = at.y
	_lead = float(player.facing)
	_cam_at = _cam_goal()
	_pick_spots()
	hud.boss(null)
	player.hero.seen_through(false)
	for c in r.get_children():
		if c is Thing.Hatch:
			c.lock(false)
			c.swing(absf(c.position.x - at.x) < 4.0 and absf(c.position.y - at.y) < 3.0, true)
	if r.props.has("clipboard"):
		(r.props.clipboard as Thing.Spot).ready_ = state.hruska != ""
	_see()
	_place_cam()


## What in the room he can put his hand to.
func _pick_spots() -> void:
	_spots = []
	for c in level.get_children():
		if c is Thing.Spot or (c is Thing.Pickup and c.by_hand and not c.is_queued_for_deletion()):
			_spots.append(c)


## The other area is brought in, and this one let go: the lift takes as long as that does. It is dark already.
func _bring(which: String) -> void:
	if which == area:
		return
	hud.going(true)
	# for a while there is nowhere to be
	for n: Node in [self, player]:
		n.set_process(false)
		n.set_physics_process(false)
	if level != null:
		_clear(level as Room, true)
		remove_child(level)
		level = null
	for r: Room in rooms.values():
		r.queue_free()
	rooms.clear()
	hud.forget_maps()
	_hruska = null
	_spots = []
	await get_tree().process_frame
	area = which
	await Packs.fetch(which, self)
	var need := World.sheets(which)
	Room.forget()
	sheets_now = need
	Kit.drop(need)
	Kit.ask(need)
	while Kit.arrived(need) < 1.0:
		await get_tree().process_frame
	for id: String in AREAS[which]:
		build(id)
		_mend(rooms[id])
		await get_tree().process_frame
	level = rooms[AREAS[which][0]]
	add_child(level)
	await warm()
	for n: Node in [self, player]:
		n.set_process(true)
		n.set_physics_process(true)
	hud.going(false)


## The light copy: every room of the area, what lives in it and every kind of shot is drawn once behind the dark. A
## browser works out how a thing is to be drawn when it is first seen, and the game would stand still for it.
func warm() -> void:
	if not Packs.light():
		return
	var kept := state.duplicate(true)
	var eye := Camera3D.new()
	eye.fov = LENS
	eye.far = 500.0
	add_child(eye)
	eye.make_current()
	player.set_physics_process(false)
	var vs := get_viewport().get_visible_rect().size
	var first := true
	for id: String in rooms:
		var r: Room = rooms[id]
		_go_to(id, Vector2(r.w * 0.5, r.h * 0.5))
		r.process_mode = Node.PROCESS_MODE_DISABLED
		var wide := maxf(r.h + 2.0, (r.w + 2.0) * vs.y / maxf(1.0, vs.x))
		eye.position = Vector3(r.w * 0.5, r.h * 0.5, wide * 0.5 / tan(deg_to_rad(LENS * 0.5)) + 2.0)
		var old := r.get_children()
		if first:
			first = false
			var at := Vector3(r.w * 0.5, r.h * 0.5, 0.0)
			for k in Beam.KEYS.size():
				var here := at + Vector3(0.0, 1.5 * k, 0.0)
				Shot.fire(r, here, Vector2.RIGHT, 0.1, 1, k)
				Shot.fire(r, here, Vector2.RIGHT, 0.1, 3, k)
				Shot.muzzle_flash(r, here, 0.0, k)
				Shot.flash(r, here, 0.5, 0.0, k)
				Shot.impact(r, here, Vector2.RIGHT, k)
				Shot.ring(r, here, 0.0, 0.1, 0.4, 0.3, 0.85, k)
			Missile.fire_one(r, at, Vector2.RIGHT)
			Art.burst(r, at, Shot.GLOW)
		for i in 2:
			await get_tree().process_frame
		print("PHONE warmed ", id)
		for c in r.get_children():
			if not c in old:
				c.queue_free()
		r.process_mode = Node.PROCESS_MODE_INHERIT
	state = kept
	player.set_physics_process(true)
	if rooms.has(state.room):
		_go_to(state.room, Vector2(state.x, state.y))
	cam.make_current()
	eye.queue_free()


## He and the lift he stands on, from one height to another (metres from its place).
func _lift(from: float, to: float, seconds: float) -> void:
	player.set_physics_process(false)
	player.velocity = Vector3.ZERO
	var tw := create_tween().set_parallel().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_trans(Tween.TRANS_SINE)
	tw.set_ease(Tween.EASE_IN if from == 0.0 else Tween.EASE_OUT)
	var what: Array[Node3D] = [player]
	if (level as Room).props.has("lift"):
		what.append((level as Room).props.lift)
	for n in what:
		var y := n.position.y
		n.position.y = y + from
		n.reset_physics_interpolation()
		tw.tween_property(n, "position:y", y + to, seconds)


## By the lift, from one area to the other.
func ride(id: String, at: Vector2) -> void:
	busy = true
	playing = false
	_keep()
	var down := -1.0 if area_of(id) == "four" else 1.0
	_lift(0.0, down * 3.0, 1.5)
	await get_tree().create_timer(0.5).timeout
	await hud.fade(1.0, 0.9)
	await _bring(area_of(id))
	_go_to(id, at)
	_lift(-down * 3.0, 0.0, 1.5)
	await get_tree().create_timer(0.1).timeout
	await hud.fade(0.0, 0.7)
	await get_tree().create_timer(0.9).timeout
	player.set_physics_process(true)
	playing = true
	busy = false


## From one room to the next: a moment of dark.
func go(id: String, at: Vector2, hop := 0.0) -> void:
	if busy:
		return
	busy = true
	var v := player.velocity
	playing = false
	await hud.fade(1.0, 0.16)
	_go_to(id, at, Vector2(v.x, hop if hop != 0.0 else minf(v.y, 0.0)), true)
	playing = true
	await hud.fade(0.0, 0.28)
	busy = false


## He starts from the beginning, or from where he last saved.
func begin(anew: bool) -> void:
	busy = true
	playing = false
	hud.black(1.0)
	state = fresh() if anew else load_saved()
	_snap = state.duplicate(true)
	await _bring(area_of(state.room))
	for r: Room in rooms.values():
		_mend(r)
	player.outfit(state)
	_go_to(state.room, Vector2(state.x, state.y))
	if anew:
		hud.read(["orders"], true)
		await hud.closed
	hud.show_play(true)
	await hud.fade(0.0, 1.6 if anew else 0.5)
	playing = true
	busy = false


## Straight to a place with everything he can find, for the tests: "store:35:3"; or to one after another, eight seconds
## each: "store:35:3,power:20:3".
func visit(places: String) -> void:
	state = fresh()
	for k: String in Thing.Pickup.BY_HAND:
		state.gear[k] = true
	state.charge = true
	state.missiles = 10
	state.missiles_most = 10
	_snap = state.duplicate(true)
	state.energy = 9999                                    # nothing is to kill him while it looks round
	for where in places.split(","):
		var p := where.split(":")
		await _bring(area_of(p[0]))
		player.outfit(state)
		_go_to(p[0], Vector2(float(p[1]), float(p[2])))
		hud.show_play(true)
		await hud.fade(0.0, 0.3)
		playing = true
		print("PHONE at ", where)
		if where != places:
			await get_tree().create_timer(8.0).timeout
	for what in Packs.said("show").split(",", false):       # "got_three": the card for a thing found; else a page to read
		if what.begins_with("got_"):
			hud.got(what.substr(4))
		else:
			hud.read([what])
		print("PHONE shows ", what)
		await get_tree().create_timer(4.0).timeout
		hud._turn()
		while hud.page_up and what != "":
			await get_tree().create_timer(2.5).timeout
			hud._turn()


## Puts a room's blocks and doors as `state` says they are.
func _mend(r: Room) -> void:
	for c in r.get_children():
		if c is Thing.Hatch:
			c.kind = "blue" if state.opened.has(c.key) else _was(r, c)
			c.locked = false
			c._dress()
		elif c is Thing.Block and state.broken.has(c.key):
			r.targets.erase(c)
			r.open_solid(c.rect, true)
			c.queue_free()
	# what was broken since the last save is whole again only if its room is built anew
	for key: String in r.gone_for.duplicate():
		if not state.broken.has(key):
			_rebuild(r.id)
			return


func _was(r: Room, h: Thing.Hatch) -> String:
	for d: Dictionary in r.things:
		if d.a[0] == "door" and h.key == "%s/%s" % [r.id, d.a[1]]:
			return d.a[5]
	return "blue"


func _rebuild(id: String) -> void:
	var old: Room = rooms[id]
	if level == old:
		remove_child(old)
		level = null
	old.queue_free()
	build(id)
	for c in (rooms[id] as Room).get_children():
		if c is Thing.Block and state.broken.has(c.key):
			(rooms[id] as Room).targets.erase(c)
			(rooms[id] as Room).open_solid(c.rect, true)
			c.queue_free()


func save(at: Vector2) -> void:
	state.x = at.x
	state.y = at.y
	_keep()
	_snap = state.duplicate(true)
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	if f != null:
		f.store_var(state)


static func load_saved() -> Dictionary:
	var f := FileAccess.open(SAVE, FileAccess.READ)
	var d := fresh()
	if f != null:
		var v: Variant = f.get_var()
		if v is Dictionary:
			d.merge(v, true)
	return d


func _hurt(amount: int) -> void:
	state.energy -= ceili(amount * 0.5) if state.gear.has("plate") else amount
	hud.hurt()
	_shake = maxf(_shake, 0.25)
	if state.energy <= 0:
		state.energy = 0
		_die()


func _die() -> void:
	if busy:
		return
	busy = true
	playing = false
	Art.burst(level, player.global_position + Vector3(0, 1, 0.4), Shot.GLOW, 40, 9.0, 0.08, 0.9)
	player.hero.visible = false
	player.set_process(false)
	await get_tree().create_timer(0.9).timeout
	await hud.fade(1.0, 0.7)
	player.set_process(true)
	player.safe = 0.0
	state = _snap.duplicate(true)
	await _bring(area_of(state.room))
	for r: Room in rooms.values():
		_mend(r)
	player.outfit(state)
	_go_to(state.room, Vector2(state.x, state.y))
	await get_tree().create_timer(0.4).timeout
	await hud.fade(0.0, 0.7)
	playing = true
	busy = false


func _use(s: Thing.Spot) -> void:
	match s.kind:
		"read":
			hud.read(s.texts)
			if s.texts.has("far_side"):
				await hud.closed
				if not state.opened.has("back/lastdoor"):
					_open_last(false)
		"save":
			state.energy = most()
			player.missiles = player.missiles_most
			if not s.texts.is_empty() and not state.read.has(s.texts[0]):
				hud.read(s.texts)                              # he has a letter with him, and reads it here
				await hud.closed
			save(Vector2(player.global_position.x, player.global_position.y + 0.05))
			hud.hint("saved", 2.0)
			Shot.ring(level, player.global_position + Vector3(0, 0.4, 0.2), PI * 0.5, 0.6, 2.4, 0.5, 0.6)
			Shot.ring(level, player.global_position + Vector3(0, 1.2, 0.2), PI * 0.5, 0.6, 2.0, 0.7, 0.5)
		"map":
			state.mapped = true
			hud.hint("mapped", 2.5)
		"booth":
			if state.charge:
				return
			hud.read(["suit_booth"])
			await hud.closed
			state.charge = true
			_keep()
			player.outfit(state)
			s.ready_ = false
			hud.hint("charge", 5.0)
			Shot.ring(level, player.global_position + Vector3(0, 1.0, 0.2), 0.0, 0.4, 2.2, 0.6, 0.8)
		"lift":
			ride(s.to_room, s.to_at)
		"end":
			busy = true
			playing = false
			await hud.fade(1.0, 1.2)
			hud.card(s.texts[0].replace("_", " ") if not s.texts.is_empty() else "The end")
			await hud.closed
			await hud.fade(0.0, 0.8)
			playing = true
			busy = false


## Marks on the map what he has come near.
func _see() -> void:
	var r := level as Room
	var got: Dictionary = state.seen.get_or_add(r.id, {})
	var cx := int(player.global_position.x)
	var cy := int(r.h - 1 - player.global_position.y)
	for y in range((cy - 7) / 4, (cy + 5) / 4 + 1):
		for x in range((cx - 9) / 4, (cx + 9) / 4 + 1):
			got[Vector2i(x, y)] = true


func _physics_process(delta: float) -> void:
	since_shot = 0.0 if player._fire_cd > 0.1 else since_shot + delta
	if deaf > 0.0:
		deaf -= delta
		if deaf <= 0.0 and not busy:
			playing = true
	if not playing or busy:
		return
	state.time += delta
	_see()
	var r := level as Room
	var p := player.global_position
	for d: Dictionary in r.things:
		if d.a[0] != "exit":
			continue
		var a: Array = d.a
		var lo := float(a[2])
		var hi := float(a[3])
		var gone := false
		match a[1]:
			"l": gone = p.x < 0.75 and p.y >= lo - 0.3 and p.y < hi
			"r": gone = p.x > r.w - 0.75 and p.y >= lo - 0.3 and p.y < hi
			"d": gone = p.y < 0.15 and p.x > lo and p.x < hi
			"u": gone = p.y + 1.6 > r.h and p.x > lo and p.x < hi
		if gone:
			go(a[4], Vector2(float(a[5]), float(a[6])), Room._f(d, "hop", 0.0))
			return
	for s in _spots:
		if not is_instance_valid(s) or not s.near() or (s is Thing.Spot and s.kind == "booth" and state.charge):
			continue
		hud.hint("take" if s is Thing.Pickup else s.kind, 0.15)
		if Input.is_action_just_pressed("use"):
			if s is Thing.Pickup:
				_spots.erase(s)
				take(s)
				s.queue_free()
			else:
				_use(s)
			return
	if _hruska != null and is_instance_valid(_hruska) and not _hruska.dead and _hruska.state != Hruska.SAT and _hruska.state != Hruska.GUARD:
		_vent -= delta
		if _vent <= 0.0:
			_vent = 8.0
			_from_vents(r)


## The noise brings them: crabs out of the vents, and now and then washing.
func _from_vents(r: Room) -> void:
	var alive := 0
	for t in r.targets:
		if t is Crab or t is Washing:
			alive += 1
	if alive >= 3:
		return
	var at := []
	for d: Dictionary in r.things:
		if d.a[0] == "vent":
			at.append(d)
	if at.is_empty():
		return
	var d: Dictionary = at[randi() % at.size()]
	var p := Vector2(float(d.a[1]), float(d.a[2]))
	Art.burst(r, Vector3(p.x, p.y, 0.3), Color(0.5, 0.48, 0.44), 12, 4.0, 0.06, 0.5)
	if randf() < 0.3:
		Washing.at(self, r, p + Vector2(0, -0.6)).woken = true
	else:
		Crab.at(self, r, p, 1.0 if randf() < 0.5 else -1.0)


# --- the camera ------------------------------------------------------------------------------------------------------

func _drawn() -> Vector3:
	return player.get_global_transform_interpolated().origin


func _cam_goal() -> Vector2:
	var r := level as Room
	var half_h := _view * 0.5
	var vs := get_viewport().get_visible_rect().size
	var half_w := half_h * vs.x / maxf(1.0, vs.y)
	var p := _drawn()
	if player.is_on_floor():
		_floor_y = p.y
	var y := _floor_y + _view * (0.24 if r.outside else 0.31)      # indoors, only a strip of hull under his floor
	y = clampf(y, p.y + 1.0 - half_h * 0.55, p.y + 1.0 + half_h * 0.62)
	var goal := Vector2(p.x + _lead * (3.0 if TouchPad.on_phone() else 1.6), y)      # on a phone the buttons lie over what is ahead
	# it goes a good way past a side wall, so that a door in one is seen square on its edge
	var past := 3.5
	goal.x = r.w * 0.5 if r.w + past * 2.0 <= half_w * 2.0 else clampf(goal.x, half_w - past, r.w - half_w + past)
	var top := r.top + 0.9 if not r.outside else 99.0
	var low := half_h - 0.2 if not r.outside else r.ground + _view * 0.24
	goal.y = r.h * 0.5 if r.h + 0.8 <= _view and not r.outside else clampf(goal.y, low, maxf(low, top - half_h))
	return goal


func _place_cam() -> void:
	var r := level as Room
	_pitch = LAND_PITCH if r.outside else PITCH
	var dist := _view * 0.5 / tan(deg_to_rad(LENS * 0.5))
	var at := Vector3(_cam_at.x, _cam_at.y, 0.0)
	if _shake > 0.0:
		var t := Time.get_ticks_msec() * 0.001
		at += Vector3(sin(t * 61.0), sin(t * 47.0), 0.0) * minf(_shake, 0.4) * 0.16
	# it looks straight ahead, and its picture is slid down instead: so the floors are seen from a little above, and
	# every upright in the place stands upright on the screen
	cam.global_position = at + Vector3(0.0, tan(_pitch) * dist, dist)
	cam.rotation = Vector3.ZERO
	cam.set_frustum(2.0 * cam.near * tan(deg_to_rad(LENS * 0.5)), Vector2(0.0, -tan(_pitch) * cam.near), cam.near, cam.far)


func _process(delta: float) -> void:
	_shake = maxf(0.0, _shake - delta)
	_lead = lerpf(_lead, float(player.facing), 1.0 - exp(-delta * 2.5))
	var goal := _cam_goal()
	_cam_at.x = lerpf(_cam_at.x, goal.x, 1.0 - exp(-delta * 14.0))
	_cam_at.y = lerpf(_cam_at.y, goal.y, 1.0 - exp(-delta * 5.0))
	_place_cam()
	# the dark under his feet
	var p := _drawn()
	var y := p.y + 0.3
	while y > p.y - 4.0 and not level.solid_at(Vector3(p.x, y, 0.0)):
		y -= 0.08
	var up := maxf(0.0, p.y - y)
	_contact.position = Vector3(p.x, y + 0.1, 0.0)
	_contact.scale = Vector3.ONE * (1.0 + up * 0.12)
	_contact_mat.albedo_color = Color(1, 1, 1, 0.7 * clampf(1.0 - up / 3.0, 0.0, 1.0))
