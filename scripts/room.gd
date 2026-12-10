## One room of the game, built from its file in levels/. The file holds, in this order:
##
##   key value                 the room's settings (name, view, depth, light, ...)
##   map                       its shape: rows of characters, one a metre tile, ended by a line "end"
##       #  solid metal        %  solid rock        -  a thin deck: the top of the tile only        .  open
##   p piece x y z k=v ...     a piece of the kit (ry= rx= rz= turn it, s= sizes it, flip=1 mirrors it, dark=0.5 dims it,
##                             spin=0.5 turns it like a wheel, so many radians a second)
##   paint low high [steel]    the two colours its walls are painted, and the colour of their steel; wear 0 to 1
##   edge colour strength      the light that lies along the near edge of everything he can walk on
##   bays x0 x1 y0 y1 z k=v    a wall of the base in even bays (Bays): hole=x0:x1:y0:y1,... openings in it, belts=y,... beams
##                             along it, wide= a bay's width, foot=0 without a skirting
##   gallery x0 x1 y k=v       something to walk on, on posts=x,x,... from low= or hung by hang=x,x,... from high=; rail=1
##   beam x0 x1 y0 y1 z0 z1    a plain beam or post (part=1 painted yellow)
##   outlook x0 x1 y0 y1 z     the land outside, for behind an opening
##   haze z colour a y0 y1     a veil of dust across the room at that depth, thickest at y0 and gone at y1 (x0= x1=)
##   wall x0 x1 y0 y1 z pieces...  pieces side by side, over and over, fitted to fill the wall from edge to edge
##                             (wide=1.5 draws them broader, dark= dims them; floor, ceil and side can be dimmed too)
##   floor x0 x1 y piece       pieces laid edge to edge over a floor, as many rows deep as the room is
##   ceil x0 x1 y piece        the same overhead, face down
##   side x y0 y1 l|r piece    the same up a side wall that faces left or right
##   num from to x y k=v       the line's numbers painted on the floor, step= metres apart, abreast= files
##   sign picture x y z k=v    something painted on a wall (assets/paint), wide= metres, c= its colour, flat=1 on the floor (deep= metres)
##   omni|spot x y z k=v       a lamp (c= colour, e= strength, r= reach, a= the spot's angle, to=x,y,z, shadow=1, beam=1, f= flicker)
##   solid x0 y0 x1 y1         something to stand on or be stopped by that is not a whole tile
##   ramp x0 y0 x1 y1          a slope from one point to the other
##   anything else             kept in `things` for World: doors, creatures, texts, what can be picked up
##
## Play is in the plane z = 0; x runs right, y up, and the map's lower left corner is the origin.
class_name Room
extends Stage

const ZF := 1.5                        # the cut through floors and walls, toward the camera

var id := ""
var title := ""
var view := 10.0                       # metres the camera shows from top to bottom
var back := -5.2                       # how far back the room runs
var outside := false                   # no cut and no back wall: the ground runs on toward the camera
var ambient := Color(0.30, 0.34, 0.42)
var ambient_e := 0.35
var fill := Color(0.62, 0.68, 0.78)     # the soft light from the viewer's side that nothing in the room accounts for
var fill_e := 0.3
var fog := Color(0.02, 0.022, 0.03)
var fog_d := 0.0
var edge := Color(0.75, 0.82, 0.95)     # what light lies along the near edge of the floors
var edge_e := 0.55
var low_paint := Color(0.15, 0.21, 0.23)
var high_paint := Color(0.40, 0.41, 0.37)
var steel := Color(0.19, 0.195, 0.21)
var wear := 0.5
var w := 0
var h := 0
var top := 0.0                        # how high its highest ceiling is (a shaft up out of it does not count)
var map_at := Vector2i.ZERO            # where it lies on the map of the whole place, in map squares
var grid: Array[PackedByteArray] = []
var things: Array[Dictionary] = []     # what World puts in it
var lamps: Array[Dictionary] = []      # lamps that flicker
var decks: Array[StaticBody3D] = []    # the galleries he can come up through
var wheels := []                      # pieces that turn, and how fast
var props := {}                        # pieces that were given a name with id=
var gone := {}                         # solids taken away since (blocks broken, doors open): Rect2 -> true
var gone_for := []                     # the names of the blocks broken since it was built (World._mend)
var numbers := {}                      # the line's numbers painted here: number -> where
var ground := 0.0                      # out of doors, how high the ground lies
var _rects: Array[Rect2] = []          # solids that are not tiles
var _ramps: Array[PackedVector2Array] = []
var _shapes := {}                      # Rect2 -> its CollisionShape3D
var _body: StaticBody3D


static func read(which: String) -> Room:
	var r := Room.new()
	r.id = which
	r.name = which
	var txt := FileAccess.get_file_as_string("res://levels/%s.txt" % which)
	assert(txt != "", "no such room: " + which)
	var in_map := false
	var later: Array = []
	for raw in txt.split("\n"):
		var line := raw.strip_edges(false, true)
		if in_map:
			if line.strip_edges() == "end":
				in_map = false
			else:
				var b := line.strip_edges().to_ascii_buffer()
				r.grid.append(b)
				r.w = maxi(r.w, b.size())
			continue
		line = line.strip_edges()
		if line == "" or line.begins_with(";"):
			continue
		if line == "map":
			in_map = true
			continue
		later.append(line)
	r.h = r.grid.size()
	for b in r.grid:
		assert(b.size() == r.w, "%s: a row of the map is %d long, not %d" % [which, b.size(), r.w])
	for i in r.h:
		if r.grid[i].count(46) >= 6:
			r.top = r.h - i
			break
	r._body = StaticBody3D.new()
	r._body.collision_layer = 1
	r._body.collision_mask = 0
	r.add_child(r._body)
	for line: String in later:
		r._do(line)
	r._mass()
	r._tiles()
	if not r.outside:
		r._lips()
	return r


## The tokens of a line that are k=v, as a dictionary; the rest are taken out of it into "a".
static func _parse(line: String) -> Dictionary:
	var d := {"a": []}
	for t in line.split(" ", false):
		var i := t.find("=")
		if i > 0:
			d["angle" if t.substr(0, i) == "a" else t.substr(0, i)] = t.substr(i + 1)
		else:
			d.a.append(t)
	return d


static func _list(t: String) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for s in t.split(",", false):
		out.append(float(s))
	return out


func _skin(foot: float) -> ShaderMaterial:
	return Bays.skin(low_paint, high_paint, steel, foot, 0.0, 3.2, wear)


func _bays(d: Dictionary) -> void:
	var a: Array = d.a
	var holes: Array[Rect2] = []
	for t: String in (d.get("hole", "") as String).split(",", false):
		var q := t.split(":")
		holes.append(Rect2(float(q[0]), float(q[2]), float(q[1]) - float(q[0]), float(q[3]) - float(q[2])))
	var m := _skin(float(a[3]))
	if d.has("dark"):
		for k in ["low", "high", "steel"]:
			var c: Color = m.get_shader_parameter(k)
			m.set_shader_parameter(k, Color(c.r * float(d.dark), c.g * float(d.dark), c.b * float(d.dark)))
	if _f(d, "foot", 1.0) <= 0.0:
		m.set_shader_parameter("dado", -50.0)
	Bays.wall(self, float(a[1]), float(a[2]), float(a[3]), float(a[4]), float(a[5]), m, _f(d, "wide", 3.2), holes, _list(d.get("belts", "")), _f(d, "thick", 0.7), _f(d, "foot", 1.0) > 0.0)


static var _lip_tex: GradientTexture2D
## Light along the near edge of something he can walk on, from x0 to x1 at height y: it is how he knows it for that.
func _lip(x0: float, x1: float, y: float, z: float) -> void:
	if edge_e <= 0.0:
		return
	if _lip_tex == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.12, 0.16, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.95), Color(1, 1, 1, 0.22), Color(1, 1, 1, 0)])
		_lip_tex = GradientTexture2D.new()
		_lip_tex.gradient = g
		_lip_tex.fill_from = Vector2(0, 0)
		_lip_tex.fill_to = Vector2(0, 1)
		_lip_tex.width = 4
		_lip_tex.height = 128
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_texture = _lip_tex
	m.albedo_color = Color(edge, edge_e)
	m.disable_fog = true
	var q := QuadMesh.new()
	q.size = Vector2(x1 - x0, 0.42)
	var mi := MeshInstance3D.new()
	mi.name = "Lip"
	mi.mesh = q
	mi.material_override = m
	mi.position = Vector3((x0 + x1) * 0.5, y - 0.21, z + 0.004)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Every floor of the map has that light along it, but for rock, which has its own.
func _lips() -> void:
	for r in range(1, h):
		var c := 0
		while c < w:
			if grid[r][c] == 35 and _open(c, r - 1):
				var c0 := c
				while c < w and grid[r][c] == 35 and _open(c, r - 1):
					c += 1
				_lip(c0, c, h - r, ZF)
			c += 1


func _haze(d: Dictionary) -> void:
	var a: Array = d.a
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/haze.gdshader")
	m.set_shader_parameter("tint", Color(Color.html(a[2]), float(a[3])))
	m.render_priority = -2
	var x0 := _f(d, "x0", -3.0)
	var x1 := _f(d, "x1", w + 3.0)
	var y0 := float(a[4])
	var y1 := float(a[5])
	var q := QuadMesh.new()
	q.size = Vector2(x1 - x0, absf(y1 - y0))
	var mi := MeshInstance3D.new()
	mi.name = "Haze"
	mi.mesh = q
	mi.material_override = m
	mi.position = Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, float(a[1]))
	if y1 < y0:
		mi.rotation.z = PI
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


static func _f(d: Dictionary, k: String, other: float) -> float:
	return float(d[k]) if d.has(k) else other


func _do(line: String) -> void:
	var d := _parse(line)
	var a: Array = d.a
	match a[0]:
		"name": title = line.substr(5)
		"view": view = float(a[1])
		"depth": back = -float(a[1])
		"outside":
			outside = true
			ground = float(a[1])
		"ambient":
			ambient = Color.html(a[1])
			ambient_e = float(a[2])
		"fill":
			fill = Color.html(a[1])
			fill_e = float(a[2])
		"fog":
			fog = Color.html(a[1])
			fog_d = float(a[2])
		"paint":
			low_paint = Color.html(a[1])
			high_paint = Color.html(a[2])
			if a.size() > 3:
				steel = Color.html(a[3])
			wear = _f(d, "wear", wear)
		"edge":
			edge = Color.html(a[1])
			edge_e = float(a[2])
		"bays": _bays(d)
		"gallery":
			var hung := d.has("hang")
			Bays.gallery(self, float(a[1]), float(a[2]), float(a[3]), _skin(_f(d, "low", 3.0)), _list(d.get("hang" if hung else "posts", "")),
				_f(d, "low", 3.0), _f(d, "high", 10.0) if hung else -99.0, _f(d, "back", -1.6), _f(d, "rail", 0.0) > 0.0)
			_lip(float(a[1]), float(a[2]), float(a[3]), 1.305)
		"beam":
			Bays.beam(self, float(a[1]), float(a[2]), float(a[3]), float(a[4]), float(a[5]), float(a[6]), _skin(0.0), _f(d, "part", 0.5))
		"haze": _haze(d)
		"outlook":
			var q := QuadMesh.new()
			q.size = Vector2(float(a[2]) - float(a[1]), float(a[4]) - float(a[3]))
			var mi := MeshInstance3D.new()
			mi.mesh = q
			mi.material_override = Paint.window()
			mi.position = Vector3((float(a[1]) + float(a[2])) * 0.5, (float(a[3]) + float(a[4])) * 0.5, float(a[5]))
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mi)
		"mapat": map_at = Vector2i(int(a[1]), int(a[2]))
		"p": _piece(d)
		"wall": _wall(d)
		"floor": _lay(float(a[1]), float(a[2]), float(a[3]), a[4], false, _f(d, "from", ZF), _f(d, "dark", 1.0))
		"ceil": _lay(float(a[1]), float(a[2]), float(a[3]), a[4], true, _f(d, "from", ZF), _f(d, "dark", 1.0))
		"side": _side(float(a[1]), float(a[2]), float(a[3]), a[4] == "r", a[5], _f(d, "dark", 1.0))
		"num": _numbers(d)
		"sign":
			var mi := Paint.sign_at(a[1], Vector3(float(a[2]), float(a[3]), float(a[4])), _f(d, "wide", 4.0), Color.html(d.get("c", "ccc9bd")), _f(d, "flat", 0.0) > 0.0, _f(d, "deep", 0.0))
			add_child(mi)
		"omni", "spot": _lamp(d)
		"solid": add_solid(Rect2(float(a[1]), float(a[2]), float(a[3]) - float(a[1]), float(a[4]) - float(a[2])))
		"ramp": _ramp(Vector2(float(a[1]), float(a[2])), Vector2(float(a[3]), float(a[4])))
		"exit":
			things.append(d)
			if not outside and (a[1] == "l" or a[1] == "r") and d.get("bare", "0") == "0":
				_passage(a[1] == "l", float(a[2]), float(a[3]))
		_: things.append(d)


func _piece(d: Dictionary) -> MeshInstance3D:
	var a: Array = d.a
	var mi := Kit.piece(a[1], _f(d, "shadow", 1.0) > 0.0)
	mi.position = Vector3(float(a[2]), float(a[3]), float(a[4]))
	mi.rotation_degrees = Vector3(_f(d, "rx", 0.0), _f(d, "ry", 0.0), _f(d, "rz", 0.0))
	var s := _f(d, "s", 1.0)
	mi.scale = Vector3(s * _f(d, "sx", 1.0), s * _f(d, "sy", 1.0), s * _f(d, "sz", 1.0))
	if _f(d, "flip", 0.0) > 0.0:
		mi.scale.x = -mi.scale.x
	if d.has("dark"):
		_dim(mi, float(d.dark))
	if d.has("id"):
		props[d.id] = mi
	if d.has("spin"):
		wheels.append([mi, float(d.spin)])
	if _f(d, "solid", 0.0) > 0.0:
		var b := mi.transform * mi.mesh.get_aabb()
		var g := _f(d, "inset", 0.08)
		add_solid(Rect2(b.position.x + g, b.position.y, b.size.x - g * 2.0, b.size.y - _f(d, "low", 0.0)))
	add_child(mi)
	return mi


static func forget() -> void:
	_dims.clear()


static var _dims := {}
## The same piece in less light than falls on it: for what stands far back, or in a corner no lamp reaches.
static func _dim(mi: MeshInstance3D, k: float) -> void:
	for i in mi.mesh.get_surface_count():
		var m := mi.mesh.surface_get_material(i) as BaseMaterial3D
		if m == null:
			continue
		var key := "%d_%.2f" % [m.get_instance_id(), k]
		if not _dims.has(key):
			var c := m.duplicate() as BaseMaterial3D
			c.albedo_color = Color(k, k, k)
			_dims[key] = c
		mi.set_surface_override_material(i, _dims[key])


func _wall(d: Dictionary) -> void:
	var a: Array = d.a
	var broad := _f(d, "wide", 0.0)
	var dark := _f(d, "dark", 1.0)
	var x0 := float(a[1])
	var long := float(a[2]) - x0
	var y := float(a[3])
	var tall := float(a[4]) - y
	var row := []
	var sum := 0.0
	var i := 6
	while true:
		var b := Kit.mesh(a[i]).get_aabb()
		var wide := (b.size.x - 0.05) * (broad if broad > 0.0 else minf(1.25, tall / b.size.y))
		if sum + wide * 0.5 > long and not row.is_empty():
			break
		row.append([a[i], b, wide])
		sum += wide
		i = i + 1 if i + 1 < a.size() else 6
	var k := long / sum
	var x := x0
	for p: Array in row:
		var b: AABB = p[1]
		var wide: float = p[2] * k
		var mi := Kit.piece(p[0])
		mi.scale = Vector3((wide + 0.05) / b.size.x, (tall + 0.02) / b.size.y, 1.0)
		mi.position = Vector3(x - 0.025 - b.position.x * mi.scale.x, y - b.position.y * mi.scale.y, float(a[5]))
		if dark < 1.0:
			_dim(mi, dark)
		add_child(mi)
		if (p[0] as String).begins_with("walls_windows/window_wall"):
			var q := QuadMesh.new()                         # what is outside, where its glass is
			q.size = Vector2(2.16, 1.9)
			var g := MeshInstance3D.new()
			g.mesh = q
			g.material_override = Paint.window()
			g.position = Vector3(0.02, 1.6, 0.0)
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.add_child(g)
		x += wide


## Pieces edge to edge over a floor (or face down under a ceiling), fitted to the length so that the last one ends
## where it should.
func _lay(x0: float, x1: float, y: float, piece: String, overhead: bool, from: float, dark := 1.0) -> void:
	var b := Kit.mesh(piece).get_aabb()
	var wall := b.size.y > b.size.z * 1.5        # a wall's piece laid on its back
	var wide := b.size.x - 0.03
	var deep := (b.size.y if wall else b.size.z) - 0.03
	var n := maxi(1, roundi((x1 - x0) / wide))
	var sx := (x1 - x0) / (n * wide)
	var z := from
	while z > back + 0.1:
		for i in n:
			var mi := Kit.piece(piece, not overhead)
			var cx := x0 + (i + 0.5) * wide * sx
			if wall:
				mi.rotation_degrees = Vector3(90.0 if overhead else -90.0, 0, 0)
				mi.position = Vector3(cx - b.get_center().x * sx, y + (b.end.z * 0.6 if overhead else -b.end.z), z - (deep if overhead else 0.0))
			else:
				if overhead:
					mi.rotation_degrees.x = 180.0
				mi.position = Vector3(cx, y, z - deep * 0.5)
			mi.scale.x = sx
			if dark < 1.0:
				_dim(mi, dark)
			add_child(mi)
		z -= deep


func _side(x: float, y0: float, y1: float, right: bool, piece: String, dark := 1.0) -> void:
	var b := Kit.mesh(piece).get_aabb()
	var wide := b.size.x - 0.03
	var n := maxi(1, roundi((y1 - y0) / b.size.y))
	var sy := (y1 - y0) / (n * b.size.y)
	var z := ZF - wide * 0.5
	while z > back:
		for i in n:
			var mi := Kit.piece(piece)
			mi.rotation_degrees.y = 90.0 if right else -90.0
			mi.position = Vector3(x - b.end.z * (0.25 if right else -0.25), y0 + i * b.size.y * sy, z)
			mi.scale.y = sy
			if dark < 1.0:
				_dim(mi, dark)
			add_child(mi)
		z -= wide


## The way out through a side wall: two metres of passage, square and plain, closed off behind him.
func _passage(left: bool, y0: float, y1: float) -> void:
	const FACE := -1.75
	var x0 := 0.0 if left else w - 2.0
	var m := _skin(y0)
	var holes: Array[Rect2] = []
	Bays.wall(self, x0 - 3.0 if left else x0, x0 + 2.0 if left else x0 + 5.0, y0, y1, FACE, m, 2.5, holes, PackedFloat32Array(), 0.7, true)
	# the end of the wall it goes through, seen from the room
	Bays.beam(self, x0 + 1.4 if left else x0, x0 + 2.0 if left else x0 + 0.6, y0, y1, back - 0.9, FACE, _skin(y0), 0.5)


## The numbers of the line, painted on the floor.
func _numbers(d: Dictionary) -> void:
	var a: Array = d.a
	var step := _f(d, "step", 0.9)
	var files := int(_f(d, "abreast", 1.0))
	var i := 0
	for n in range(int(a[1]), int(a[2]) + 1):
		var at := Vector3(float(a[3]) + (i / files) * step, float(a[4]) + 0.04, _f(d, "z", 0.75) - (i % files) * 1.0)
		numbers[n] = Vector3(at.x, float(a[4]), 0.0)
		add_child(Paint.number(n, at, Paint.WHITE, 1.15, step * 0.76))
		i += 1


func _lamp(d: Dictionary) -> void:
	var a: Array = d.a
	var l: Light3D
	var col := Color.html(d.get("c", "ffffff"))
	var reach := _f(d, "r", 7.0)
	if a[0] == "omni":
		var o := OmniLight3D.new()
		o.omni_range = reach
		o.omni_attenuation = _f(d, "fall", 1.2)
		l = o
	else:
		var s := SpotLight3D.new()
		s.spot_range = reach
		s.spot_angle = _f(d, "angle", 35.0)
		s.spot_attenuation = _f(d, "fall", 0.9)
		s.spot_angle_attenuation = 1.2
		l = s
	l.position = Vector3(float(a[1]), float(a[2]), float(a[3]))
	l.light_color = col
	l.light_energy = _f(d, "e", 1.0)
	l.light_specular = _f(d, "spec", 0.5)
	if _f(d, "shadow", 0.0) > 0.0:
		l.shadow_enabled = true
		l.shadow_bias = 0.05
		l.shadow_blur = 1.5
	add_child(l)
	if a[0] == "spot":
		var to := Vector3(l.position.x, l.position.y - 5.0, l.position.z)
		if d.has("to"):
			var t: PackedStringArray = d.to.split(",")
			to = Vector3(float(t[0]), float(t[1]), float(t[2]))
		var dir := (to - l.position).normalized()
		l.look_at_from_position(l.position, to, Vector3.RIGHT if absf(dir.y) > 0.95 else Vector3.UP)
		if _f(d, "beam", 0.0) > 0.0:
			var length := _f(d, "long", reach * 0.8)
			var cone := Paint.beam(col, length, tan(deg_to_rad(_f(d, "angle", 35.0) * 0.72)) * length, _f(d, "beam", 1.0))
			l.add_child(cone)
	if d.has("f"):
		lamps.append({"l": l, "e": l.light_energy, "f": float(d.f), "t": randf() * 10.0})
	if d.has("id"):
		props[d.id] = l


# --- what is solid ---------------------------------------------------------------------------------------------------

func _kind(c: int, r: int) -> int:
	if c < 0 or r < 0 or c >= w or r >= h:
		return 35                                # past the map's edge is solid
	return grid[r][c]


func tile(x: float, y: float) -> int:
	return _kind(floori(x), h - 1 - floori(y))


func solid_at(p: Vector3) -> bool:
	var k := tile(p.x, p.y)
	if k == 35 or k == 37 or (k == 45 and p.y - floorf(p.y) > 0.6):
		return not (outside and p.y > h - 0.5)           # out of doors nothing is over the top of the map
	for r in _rects:
		if not gone.has(r) and r.has_point(Vector2(p.x, p.y)):
			return true
	for t in _ramps:
		if Geometry2D.is_point_in_polygon(Vector2(p.x, p.y), t):
			return true
	return false


func add_solid(r: Rect2) -> void:
	_rects.append(r)
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(r.size.x, r.size.y, 3.0)
	cs.shape = b
	cs.position = Vector3(r.get_center().x, r.get_center().y, 0.0)
	_body.add_child(cs)
	_shapes[r] = cs


func drop_solid(r: Rect2) -> void:
	_rects.erase(r)
	if _shapes.has(r):
		(_shapes[r] as Node).queue_free()
		_shapes.erase(r)


## Takes a solid away, or puts it back.
func open_solid(r: Rect2, open: bool) -> void:
	if open:
		gone[r] = true
	else:
		gone.erase(r)
	if _shapes.has(r):
		(_shapes[r] as CollisionShape3D).set_deferred("disabled", open)


func _ramp(a: Vector2, b: Vector2) -> void:
	var low := minf(a.y, b.y)
	var hi := a if a.y > b.y else b
	var tri := PackedVector2Array([a, b, Vector2(hi.x, low)])
	_ramps.append(tri)
	var shape := ConvexPolygonShape3D.new()
	var pts := PackedVector3Array()
	for p in tri:
		pts.append(Vector3(p.x, p.y, -1.5))
		pts.append(Vector3(p.x, p.y, 1.5))
	shape.points = pts
	var cs := CollisionShape3D.new()
	cs.shape = shape
	_body.add_child(cs)


## The tiles' collision: runs along each row, joined downward where the next row's run is the same.
func _tiles() -> void:
	var active := {}
	for r in h + 1:
		var runs := {}
		if r < h:
			var c := 0
			while c < w:
				var k := grid[r][c]
				if k != 35 and k != 37:
					if k == 45:                          # a deck: its own thin box
						var c1 := c
						while c1 < w and grid[r][c1] == 45:
							c1 += 1
						_deck(c, c1, h - r)
						c = c1
						continue
					c += 1
					continue
				var c0 := c
				while c < w and (grid[r][c] == 35 or grid[r][c] == 37):
					c += 1
				runs[Vector2i(c0, c - 1)] = true
		for key in active.keys():
			if not runs.has(key):
				_box(key.x, h - r, key.y + 1, h - active[key])
				active.erase(key)
		for key in runs:
			if not active.has(key):
				active[key] = r
	for e in [[-2.0, 0.0], [w, w + 2.0]]:                 # nobody walks off the map
		_box(e[0], -4.0, e[1], h + 12.0)


## A gallery is a body of its own: from below he jumps up through it, and from above he can let himself down (Player).
func _deck(x0: float, x1: float, top_: float, thick := 0.4) -> StaticBody3D:
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = Vector3(x1 - x0, thick, 3.0)
	cs.shape = s
	b.add_child(cs)
	b.position = Vector3((x0 + x1) * 0.5, top_ - thick * 0.5, 0.0)
	b.set_meta("top", top_)
	add_child(b)
	decks.append(b)
	return b


func drop_deck(b: StaticBody3D) -> void:
	decks.erase(b)
	b.queue_free()


func _box(x0: float, y0: float, x1: float, y1: float) -> void:
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(x1 - x0, y1 - y0, 3.0)
	cs.shape = b
	cs.position = Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, 0.0)
	_body.add_child(cs)


# --- the mass the view cuts through ----------------------------------------------------------------------------------

## The solid tiles as one mesh: their cut faces, dark, and behind the kit's pieces a plain dark hull wherever solid
## meets open, so that nothing shows through a seam.
func _mass() -> void:
	if outside:
		_land()
		return
	const M := 14                                         # tiles drawn past the map's edge
	var zb := back - 1.0                                  # behind every piece on the back wall
	var near := _nearness(M)
	var rock := _rock()
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hull := SurfaceTool.new()
	hull.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pw := w + M * 2
	for r in range(-M, h + M):
		for c in range(-M, w + M):
			var k := _kind(c, r)
			var x := float(c)
			var y1 := float(h - r)
			if k != 35 and k != 37:
				if c >= 0 and r >= 0 and c < w and r < h and not (c >= rock.x and c < rock.y):
					Room.quad(hull, [Vector3(x, y1, zb), Vector3(x + 1, y1, zb), Vector3(x + 1, y1 - 1, zb), Vector3(x, y1 - 1, zb)], Vector3.BACK)
				continue
			if c >= rock.x and c < rock.y and r >= -4 and r < h + 4:
				continue                                    # the rock has a face of its own there
			var g := 1.0 if _kind(clampi(c, 0, w - 1), clampi(r, 0, h - 1)) == 37 else 0.0
			var cs := []
			for o in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				cs.append(Color(near[(r + M + o.y) * (pw + 1) + c + M + o.x], g, 0))
			Room.quad(s, [Vector3(x, y1, ZF), Vector3(x + 1, y1, ZF), Vector3(x + 1, y1 - 1, ZF), Vector3(x, y1 - 1, ZF)], Vector3.BACK, cs)
			if _open(c, r - 1):
				var yf := y1 - 0.22                             # the floor's own pieces lie a little under its level
				Room.quad(hull, [Vector3(x, yf, zb), Vector3(x + 1, yf, zb), Vector3(x + 1, yf, ZF), Vector3(x, yf, ZF)], Vector3.UP)
			if _open(c, r + 1):
				Room.quad(hull, [Vector3(x, y1 - 1, ZF), Vector3(x + 1, y1 - 1, ZF), Vector3(x + 1, y1 - 1, zb), Vector3(x, y1 - 1, zb)], Vector3.DOWN)
			if _open(c - 1, r):
				Room.quad(hull, [Vector3(x, y1, zb), Vector3(x, y1, ZF), Vector3(x, y1 - 1, ZF), Vector3(x, y1 - 1, zb)], Vector3.LEFT)
			if _open(c + 1, r):
				Room.quad(hull, [Vector3(x + 1, y1, ZF), Vector3(x + 1, y1, zb), Vector3(x + 1, y1 - 1, zb), Vector3(x + 1, y1 - 1, ZF)], Vector3.RIGHT)
	var cut := MeshInstance3D.new()
	cut.name = "Cut"
	cut.mesh = s.commit()
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/cut.gdshader")
	cut.material_override = sm
	cut.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cut)
	var hm := MeshInstance3D.new()
	hm.name = "Hull"
	hm.mesh = hull.commit()
	hm.material_override = Art.mat("hull", Color(0.055, 0.056, 0.06), 0.8, 0.2)
	add_child(hm)
	var night := MeshInstance3D.new()                     # and behind that, the dark
	var q := QuadMesh.new()
	q.size = Vector2(w + 60.0, h + 60.0)
	night.mesh = q
	night.position = Vector3(w * 0.5, h * 0.5, back - 2.6)
	var nm := StandardMaterial3D.new()
	nm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	nm.albedo_color = Color(0.004, 0.004, 0.006)
	nm.disable_fog = true
	night.material_override = nm
	add_child(night)


## The rock there is, made round; the columns it covers are returned, from and to.
func _rock() -> Vector2i:
	var lo := 999
	var hi := -999
	for r in h:
		for c in w:
			if grid[r][c] == 37 and (_open(c - 1, r) or _open(c + 1, r) or _open(c, r - 1) or _open(c, r + 1)):
				lo = mini(lo, c)
				hi = maxi(hi, c + 1)
	if lo > hi:
		return Vector2i(0, 0)
	lo = -4 if lo < 5 else lo
	hi = w + 4 if hi > w - 5 else hi
	var mi := MeshInstance3D.new()
	mi.name = "Rock"
	mi.mesh = Rock.of(self, lo, hi + 0.3, ZF)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/rock.gdshader")
	m.set_shader_parameter("cut_z", ZF)
	m.set_shader_parameter("edge", Color(edge, 1.0))
	m.set_shader_parameter("edge_e", edge_e)
	mi.material_override = m
	add_child(mi)
	return Vector2i(lo, hi)


## Out of doors: the ground, from far behind to under the camera, rough but for the strip he walks on.
func _land() -> void:
	const X0 := -70.0
	const X1 := 130.0
	var rough := FastNoiseLite.new()
	rough.seed = 7
	rough.frequency = 0.045
	rough.fractal_octaves = 4
	var zs: Array[float] = []
	var z := 16.0
	while z > -150.0:
		zs.append(z)
		z -= 0.6 if z > -8.0 else 0.6 + (-8.0 - z) * 0.07
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := int((X1 - X0) / 1.0)
	for zz in zs:
		for i in n + 1:
			var x := X0 + (X1 - X0) * i / n
			var off := clampf((absf(zz + 0.5) - 2.6) / 7.0, 0.0, 1.0)
			var y := ground + (rough.get_noise_2d(x, zz) * 2.6 + 0.35) * off * off
			if zz < -30.0:
				y += (-30.0 - zz) * 0.05
			s.set_uv(Vector2(x, zz))
			s.add_vertex(Vector3(x, y - 0.02, zz))
	for j in zs.size() - 1:
		for i in n:
			var k := j * (n + 1) + i
			for q in [k, k + n + 1, k + 1, k + 1, k + n + 1, k + n + 2]:
				s.add_index(q)
	s.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = "Ground"
	mi.mesh = s.commit()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/ground.gdshader")
	mi.material_override = m
	add_child(mi)


func _open(c: int, r: int) -> bool:
	var k := _kind(c, r)
	return k != 35 and k != 37 and k != 45 and c >= 0 and r >= 0 and c < w and r < h


## For every corner of the tiles, how near open space it is: 1 at an edge, 0 from four metres in.
func _nearness(m: int) -> PackedFloat32Array:
	var pw := w + m * 2 + 1
	var ph := h + m * 2 + 1
	var v := PackedFloat32Array()
	v.resize(pw * ph)
	for r in ph:
		for c in pw:
			var cc := c - m
			var rr := r - m
			var best := 4.0
			for dr in range(-4, 4):
				for dc in range(-4, 4):
					if _open(cc + dc, rr + dr):
						var gx := float(maxi(maxi(dc, -dc - 1), 0))
						var gy := float(maxi(maxi(dr, -dr - 1), 0))
						best = minf(best, sqrt(gx * gx + gy * gy))
			v[r * pw + c] = 1.0 - best / 4.0
	return v


static func quad(s: SurfaceTool, p: Array, n: Vector3, c: Array = []) -> void:
	var order := [0, 1, 2, 0, 2, 3]
	if (p[1] - p[0]).cross(p[2] - p[0]).dot(n) > 0.0:
		order = [0, 3, 2, 0, 2, 1]
	for i in order:
		s.set_normal(n)
		if not c.is_empty():
			s.set_color(c[i])
		s.add_vertex(p[i])


## Lamps that are failing.
func _process(delta: float) -> void:
	for q: Array in wheels:
		(q[0] as Node3D).rotation.z += q[1] * delta
	for d in lamps:
		d.t += delta * d.f
		var t: float = d.t
		var k := 0.72 + 0.28 * sin(t * 7.3) * sin(t * 3.1 + 1.0)
		if sin(t * 1.7) + sin(t * 2.9 + 2.0) > 1.45:
			k *= 0.12
		(d.l as Light3D).light_energy = d.e * k
