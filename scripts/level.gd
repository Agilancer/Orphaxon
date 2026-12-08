## One room, built from its map in levels/<id>.txt: the stone (one mesh, a few collision boxes), what lies behind it,
## its doors, cracked blocks, spikes, and whatever lives or waits in it.
##
## A map is rows of characters, one a tile (a metre). Play is in the plane z = 0; x runs right, y up, and the room's
## lower left corner is the origin, so the tile in column c, row r (rows count down from the top) fills
## x c..c+1, y (h-1-r)..(h-r).
##
##   #  stone            =  plating          %  cracked stone (a charged shot breaks it)
##   ^  spikes           .  open
##   1-9  a door: in the left or right edge column, at the foot of an opening three tiles tall
##   P  where a new run starts               S  a haven's save pedestal
##   C  crawler   F  drifter   T  spitter    X  the Ganglion
##   H  vital core   B  breaker coil   J  vault jets
class_name Level
extends Node3D

const SCREEN := Vector2i(24, 14)      # tiles in one screen of the map
const ZF := 1.2                        # the stone's face toward the camera
const ZB := -1.6                       # and its back
const MARGIN := 12                     # tiles of solid rock drawn round the room, for screens wider than it

const THEMES := {
	"rock": {"rock": Color(0.2, 0.22, 0.27), "metal": Color(0.36, 0.38, 0.42), "nerve": Color(0.1, 0.9, 0.8),
		"deep": Color(0.02, 0.034, 0.06), "high": Color(0.045, 0.075, 0.125)},
	"metal": {"rock": Color(0.23, 0.21, 0.25), "metal": Color(0.44, 0.39, 0.33), "nerve": Color(0.7, 0.35, 1.0),
		"deep": Color(0.034, 0.024, 0.055), "high": Color(0.085, 0.05, 0.12)},
}

static var _cache := {}

var id := ""
var title := ""
var cell := Vector2i.ZERO
var theme := "rock"
var w := 0
var h := 0
var grid: Array[PackedByteArray] = []
var doors := {}                        # "1" -> {id, col, row, side, x, y0, to_room, to_door, node, strips, shape, t, locked}
var enemies: Array[Enemy] = []
var start := Vector3.INF
var save_pos := Vector3.INF
var boss: Enemy
var _door_cells := {}                  # Vector2i -> door
var _cracked := {}                     # Vector2i -> Node3D
var _sealed := false


# ---- reading a map -----------------------------------------------------------------------------------------------------

static func read(room: String) -> Dictionary:
	if _cache.has(room):
		return _cache[room]
	var d := {"name": room, "cell": Vector2i.ZERO, "theme": "rock", "links": {}, "rows": PackedStringArray()}
	var txt := FileAccess.get_file_as_string("res://levels/%s.txt" % room)
	var body := false
	var width := 0
	for raw in txt.split("\n"):
		var line := raw.trim_suffix("\r")
		if not body:
			if line.begins_with("---"):
				body = true
			elif line.contains(":"):
				var k := line.get_slice(":", 0).strip_edges()
				var v := line.get_slice(":", 1).strip_edges()
				if k == "name":
					d.name = v
				elif k == "cell":
					d.cell = Vector2i(int(v.get_slice(",", 0)), int(v.get_slice(",", 1)))
				elif k == "theme":
					d.theme = v
				elif k.begins_with("door "):
					d.links[k.trim_prefix("door ").strip_edges()] = [v.get_slice(" ", 0), v.get_slice(" ", 1)]
		elif line != "":
			d.rows.append(line)
			width = maxi(width, line.length())
	for i in d.rows.size():
		d.rows[i] = d.rows[i].rpad(width, "#")
	d["w"] = width
	d["h"] = d.rows.size()
	_cache[room] = d
	return d


## How many screens of the map a room covers.
static func screens(room: String) -> Vector2i:
	var d := read(room)
	return Vector2i(ceili(float(d.w) / SCREEN.x), ceili(float(d.h) / SCREEN.y))


# ---- questions about tiles ---------------------------------------------------------------------------------------------

func cell_of(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x), h - 1 - floori(p.y))


func centre_of(c: int, r: int) -> Vector3:
	return Vector3(c + 0.5, h - 1 - r + 0.5, 0.0)


func tile(c: int, r: int) -> int:
	if c < 0 or r < 0 or c >= w or r >= h:
		return 35
	return grid[r][c]


func solid(c: int, r: int) -> bool:
	if c < 0 or r < 0 or c >= w or r >= h:
		return true
	var k := grid[r][c]
	if k == 35 or k == 61 or k == 37:
		return true
	var d = _door_cells.get(Vector2i(c, r))
	return d != null and d.t < 0.5


func solid_at(p: Vector3) -> bool:
	var c := cell_of(p)
	return solid(c.x, c.y)


func spike_at(p: Vector3) -> bool:
	var c := cell_of(p)
	return tile(c.x, c.y) == 94


# ---- building ----------------------------------------------------------------------------------------------------------

func setup(room: String) -> void:
	id = room
	name = "Level_" + room
	var d := read(room)
	title = d.name
	cell = d.cell
	theme = d.theme if THEMES.has(d.theme) else "rock"
	w = d.w
	h = d.h
	for row in d.rows:
		grid.append((row as String).to_ascii_buffer())
	var things: Array = []               # [char, col, row]
	var st: Dictionary = Game.inst.state
	for r in h:
		for c in w:
			var k := grid[r][c]
			if k >= 49 and k <= 57 and (c == 0 or c == w - 1):
				var key := char(k)
				var link: Array = d.links.get(key, ["", ""])
				doors[key] = {"id": key, "col": c, "row": r, "side": -1 if c == 0 else 1, "x": c + 0.5,
					"y0": float(h - 1 - r), "to_room": link[0], "to_door": link[1], "t": 0.0, "locked": false}
				grid[r][c] = 46
			elif k == 37:
				if st.broken.has("%s:%d:%d" % [id, c, r]):
					grid[r][c] = 46
			elif k != 35 and k != 46 and k != 61 and k != 94:
				things.append([char(k), c, r])
				grid[r][c] = 46
	for dd in doors.values():
		for k in 3:
			_door_cells[Vector2i(dd.col, dd.row - k)] = dd
	_build_stone()
	_build_backdrop()
	_build_spikes()
	for dd in doors.values():
		_build_door(dd)
	for r in h:
		for c in w:
			if grid[r][c] == 37:
				_build_cracked(c, r)
	for t in things:
		_place(t[0], t[1], t[2])


## The room's stone as one mesh, and its collision as a few boxes.
func _build_stone() -> void:
	var th: Dictionary = THEMES[theme]
	# kinds over the room and its margin: 0 open, 1 stone, 2 plating, 3 the rock outside
	var pw := w + MARGIN * 2
	var ph := h + MARGIN * 2
	var kinds := PackedByteArray()
	kinds.resize(pw * ph)
	for r in ph:
		for c in pw:
			var gc := c - MARGIN
			var gr := r - MARGIN
			var k := 3
			if gc >= 0 and gr >= 0 and gc < w and gr < h:
				var t := grid[gr][gc]
				k = 1 if t == 35 else (2 if t == 61 else 0)
			else:
				for dd in doors.values():
					if gr <= dd.row and gr >= dd.row - 2 and ((dd.side < 0 and gc < 0) or (dd.side > 0 and gc >= w)):
						k = 0                # the passage beyond a door stays open
			kinds[r * pw + c] = k
	var cols := [Color.BLACK, Color(th.rock, 1.0), Color(th.metal, 0.35), Color(th.rock.r * 0.42, th.rock.g * 0.42, th.rock.b * 0.42, 0.0)]
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in ph:
		var y1 := float(h - (r - MARGIN))          # the row's top
		var y0 := y1 - 1.0
		var c := 0
		while c < pw:
			var k := kinds[r * pw + c]
			if k == 0:
				c += 1
				continue
			var c0 := c
			while c < pw and kinds[r * pw + c] == k:
				c += 1
			var x0 := float(c0 - MARGIN)
			var x1 := float(c - MARGIN)
			var col: Color = cols[k]
			_quad(s, Vector3(x0, y1, ZF), Vector3(x1, y1, ZF), Vector3(x1, y0, ZF), Vector3(x0, y0, ZF), Vector3.BACK, col)
			for cc in range(c0, c):
				var x := float(cc - MARGIN)
				if r > 0 and kinds[(r - 1) * pw + cc] == 0:
					_quad(s, Vector3(x, y1, ZB), Vector3(x + 1, y1, ZB), Vector3(x + 1, y1, ZF), Vector3(x, y1, ZF), Vector3.UP, col)
				if r < ph - 1 and kinds[(r + 1) * pw + cc] == 0:
					_quad(s, Vector3(x, y0, ZF), Vector3(x + 1, y0, ZF), Vector3(x + 1, y0, ZB), Vector3(x, y0, ZB), Vector3.DOWN, col)
				if cc > 0 and kinds[r * pw + cc - 1] == 0:
					_quad(s, Vector3(x, y1, ZB), Vector3(x, y1, ZF), Vector3(x, y0, ZF), Vector3(x, y0, ZB), Vector3.LEFT, col)
				if cc < pw - 1 and kinds[r * pw + cc + 1] == 0:
					_quad(s, Vector3(x + 1, y1, ZF), Vector3(x + 1, y1, ZB), Vector3(x + 1, y0, ZB), Vector3(x + 1, y0, ZF), Vector3.RIGHT, col)
	var mi := MeshInstance3D.new()
	mi.name = "Stone"
	mi.mesh = s.commit()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/block.gdshader")
	m.set_shader_parameter("nerve", th.nerve)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	# collision: runs of solid tiles along each row, joined downward where the next row's run is the same
	var body := StaticBody3D.new()
	body.name = "Ground"
	body.collision_layer = 1
	body.collision_mask = 0
	var active := {}
	for r in h + 1:
		var runs := {}
		if r < h:
			var c := 0
			while c < w:
				var t := grid[r][c]
				if t != 35 and t != 61:
					c += 1
					continue
				var c0 := c
				while c < w and (grid[r][c] == 35 or grid[r][c] == 61):
					c += 1
				runs[Vector2i(c0, c - 1)] = true
		for key in active.keys():
			if not runs.has(key):
				var r0: int = active[key]
				var cs := CollisionShape3D.new()
				var bs := BoxShape3D.new()
				bs.size = Vector3(key.y - key.x + 1, r - r0, 3.0)
				cs.shape = bs
				cs.position = Vector3((key.x + key.y + 1) * 0.5, h - (r0 + r) * 0.5, 0.0)
				body.add_child(cs)
				active.erase(key)
		for key in runs:
			if not active.has(key):
				active[key] = r
	add_child(body)


## Adds a four-cornered face, wound so that it faces along n whatever order the corners came in.
func _quad(s: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	if (b - a).cross(c - a).dot(n) > 0.0:
		var tmp := b
		b = d
		d = tmp
	for p in [a, b, c, a, c, d]:
		s.set_normal(n)
		s.set_color(col)
		s.add_vertex(p)


## The hollow behind the room, and a scatter of old works standing in it.
func _build_backdrop() -> void:
	var th: Dictionary = THEMES[theme]
	var q := QuadMesh.new()
	q.size = Vector2(w + MARGIN * 2 + 30.0, h + MARGIN * 2 + 30.0)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/backdrop.gdshader")
	m.set_shader_parameter("deep", th.deep)
	m.set_shader_parameter("high", th.high)
	var back := Art.part(self, q, m, Vector3(w * 0.5, h * 0.5, -9.0))
	back.name = "Backdrop"
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	var sc := screens(id)
	var n := sc.x * sc.y
	# pillars and girders
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Art.box(Vector3.ONE)
	mm.instance_count = n * 7
	for i in mm.instance_count:
		var upright := rng.randf() < 0.65
		var size := Vector3(rng.randf_range(0.35, 0.9), rng.randf_range(4.0, float(h) * 0.8), rng.randf_range(0.35, 0.9))
		if not upright:
			size = Vector3(rng.randf_range(5.0, 14.0), rng.randf_range(0.25, 0.6), rng.randf_range(0.3, 0.7))
		var at := Vector3(rng.randf_range(0.0, w), rng.randf_range(0.0, h), rng.randf_range(-7.5, -2.6))
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(size), at))
	var props := MultiMeshInstance3D.new()
	props.name = "Works"
	props.multimesh = mm
	props.material_override = Art.mat("works", Color(0.1, 0.13, 0.19), 0.7, 0.3)
	props.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(props)
	# the moon's nerve knots, still lit
	var lm := MultiMesh.new()
	lm.transform_format = MultiMesh.TRANSFORM_3D
	lm.mesh = Art.sphere(0.16, 8)
	lm.instance_count = n * 6
	for i in lm.instance_count:
		var at := Vector3(rng.randf_range(0.0, w), rng.randf_range(0.0, h), rng.randf_range(-7.0, -2.4))
		lm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * rng.randf_range(0.5, 1.4)), at))
	var knots := MultiMeshInstance3D.new()
	knots.name = "Knots"
	knots.multimesh = lm
	knots.material_override = Art.glow("knot_" + theme, th.nerve, 1.6)
	knots.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(knots)


func _build_spikes() -> void:
	var xf: Array[Transform3D] = []
	for r in h:
		for c in w:
			if grid[r][c] == 94:
				for k in 3:
					for z in [-0.5, 0.35]:
						xf.append(Transform3D(Basis.IDENTITY, Vector3(c + 0.2 + k * 0.3, h - 1 - r + 0.36, z)))
	if xf.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Art.cyl(0.0, 0.15, 0.72, 6)
	mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
	var mi := MultiMeshInstance3D.new()
	mi.name = "Spikes"
	mi.multimesh = mm
	mi.material_override = Art.mat("spike", Color(0.5, 0.2, 0.22), 0.4, 0.6, Art.RED, 0.5)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _build_door(d: Dictionary) -> void:
	var node := Node3D.new()
	node.name = "Door" + String(d.id)
	node.position = Vector3(d.x, d.y0, 0.0)
	add_child(node)
	var shutter := Art.joint(node, Vector3(0, 1.5, 0))
	Art.part(shutter, Art.box(Vector3(0.5, 3.0, 2.2)), Art.mat("door", Color(0.22, 0.25, 0.3), 0.35, 0.8))
	var strips: Array[MeshInstance3D] = []
	for y in [-0.9, 0.0, 0.9]:
		strips.append(Art.part(shutter, Art.box(Vector3(0.54, 0.12, 2.24)), Art.glow("door_free", Art.CYAN, 1.8), Vector3(0, y, 0)))
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.6, 3.0, 3.0)
	cs.shape = bs
	cs.position = Vector3(0, 1.5, 0)
	body.add_child(cs)
	node.add_child(body)
	d["node"] = shutter
	d["strips"] = strips
	d["shape"] = cs


func _build_cracked(c: int, r: int) -> void:
	var node := StaticBody3D.new()
	node.collision_layer = 1
	node.collision_mask = 0
	node.position = centre_of(c, r)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.0, 1.0, 3.0)
	cs.shape = bs
	node.add_child(cs)
	Art.part(node, Art.box(Vector3(0.98, 0.98, ZF - ZB)), Art.mat("cracked", Color(0.36, 0.3, 0.26), 0.9, 0.0, Art.AMBER, 0.12), Vector3(0, 0, (ZF + ZB) * 0.5))
	# the cracks: dark seams across its face
	for k in 3:
		var a := 35.0 + k * 55.0 + float((c * 7 + r * 13 + k * 5) % 30)
		Art.part(node, Art.box(Vector3(0.9, 0.05, 0.02)), Art.mat("crack", Color(0.03, 0.02, 0.02), 1.0), Vector3(0, 0, ZF + 0.01), Vector3(0, 0, a))
	add_child(node)
	_cracked[Vector2i(c, r)] = node


func _place(k: String, c: int, r: int) -> void:
	var st: Dictionary = Game.inst.state
	var at := Vector3(c + 0.5, h - 1 - r, 0.0)       # the foot of the tile
	match k:
		"P":
			start = at
		"S":
			save_pos = at
			_build_save(at)
		"C", "F", "T":
			var e := Enemy.new()
			e.setup({"C": "crawler", "F": "drifter", "T": "spitter"}[k], self, at)
			add_child(e)
			enemies.append(e)
		"X":
			if not st.boss:
				boss = Enemy.new()
				boss.setup("ganglion", self, at)
				add_child(boss)
				enemies.append(boss)
		"H", "B", "J":
			var kind: String = {"H": "core", "B": "breaker", "J": "jets"}[k]
			var key := "%s:%d:%d" % [id, c, r]
			if not st.taken.has(key):
				var p := Pickup.new()
				p.setup(kind, key, at + Vector3(0, 0.7, 0))
				add_child(p)


func _build_save(at: Vector3) -> void:
	var node := Art.joint(self, at)
	node.name = "Save"
	Art.part(node, Art.cyl(0.9, 1.05, 0.22, 16), Art.mat("save_base", Color(0.25, 0.28, 0.34), 0.35, 0.8), Vector3(0, 0.11, 0))
	Art.part(node, Art.torus(0.62, 0.74), Art.glow("save_ring", Art.GREEN, 2.0), Vector3(0, 0.26, 0))
	var beam := Art.part(node, Art.cyl(0.5, 0.62, 2.6, 14), null, Vector3(0, 1.5, 0))
	var bm := StandardMaterial3D.new()
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	bm.albedo_color = Color(0.3, 1.0, 0.45, 0.13)
	bm.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam.material_override = bm
	var lamp := OmniLight3D.new()
	lamp.light_color = Art.GREEN
	lamp.light_energy = 1.4
	lamp.omni_range = 7.0
	lamp.position = Vector3(0, 1.4, 1.0)
	node.add_child(lamp)


# ---- doors, cracked stone, the arena -----------------------------------------------------------------------------------

## Where the hero stands on coming in through a door.
func door_spawn(door_id: String) -> Vector3:
	var d: Dictionary = doors.get(door_id, {})
	if d.is_empty():
		return start if start != Vector3.INF else Vector3(2.0, 2.0, 0.0)
	d.t = 1.0
	_apply_door(d)
	return Vector3(d.x - d.side * 1.5, d.y0 + 0.02, 0.0)


## The door whose opening holds this height on this side, if any.
func door_on(side: int, y: float) -> Dictionary:
	for d in doors.values():
		if d.side == side and y >= d.y0 - 0.2 and y <= d.y0 + 3.0:
			return d
	return {}


func lock_doors(on: bool) -> void:
	for d in doors.values():
		d.locked = on
		for s in d.strips:
			(s as MeshInstance3D).material_override = Art.glow("door_shut", Art.RED, 1.8) if on else Art.glow("door_free", Art.CYAN, 1.8)


func _apply_door(d: Dictionary) -> void:
	(d.node as Node3D).position.y = 1.5 + 3.0 * d.t
	(d.shape as CollisionShape3D).set_deferred("disabled", d.t > 0.5)


func _physics_process(delta: float) -> void:
	var p: Player = Game.inst.player
	if p == null:
		return
	for d in doors.values():
		var want := 0.0
		if not d.locked and not p.dead:
			var dy: float = p.position.y - d.y0
			if absf(p.position.x - d.x) < 3.2 and dy > -1.0 and dy < 3.6:
				want = 1.0
		if d.t != want:
			if (d.t == 0.0 and want == 1.0) or (d.t == 1.0 and want == 0.0):
				Sfx.play("door", -8.0)
			d.t = move_toward(d.t, want, delta * 5.0)
			_apply_door(d)
	# the arena shuts behind him while its keeper lives
	if boss != null and is_instance_valid(boss) and boss.alive and not _sealed and p.position.x > 3.5 and p.position.x < w - 3.5:
		_sealed = true
		lock_doors(true)
		Game.inst.hud.boss_bar(boss)
		Sfx.play("alarm", -6.0)


func boss_down() -> void:
	_sealed = false
	lock_doors(false)


## A shot has struck a solid tile. A charged one shatters cracked stone about the spot.
func shot_struck(at: Vector3, big: bool) -> void:
	if not big:
		return
	var st: Dictionary = Game.inst.state
	var broke := false
	for key in _cracked.keys():
		var c: Vector3 = centre_of(key.x, key.y)
		if c.distance_to(at) <= 1.75:
			(_cracked[key] as Node).queue_free()
			_cracked.erase(key)
			grid[key.y][key.x] = 46
			st.broken["%s:%d:%d" % [id, key.x, key.y]] = true
			Art.burst(self, c + Vector3(0, 0, 0.6), Color(0.8, 0.6, 0.4), 10, 7.0, 0.14, 0.6)
			broke = true
	if broke:
		Sfx.play("crumble")
		Game.inst.shake(0.25)
