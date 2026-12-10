## The old test area, which the game no longer uses: a tunnel of caves leading into a large white room with platforms, and metal spheres hanging in
## the air to shoot.
##
## The room is built from its map in levels/test_area.txt: rows of characters, one a tile (a metre). Play is in the
## plane z = 0; x runs right, y up, and the map's lower left corner is the origin, so the tile in column c, row r
## (rows count down from the top) fills x c..c+1, y (h-1-r)..(h-r).
##   #  wall     =  platform     .  open     O  a sphere
##
## The tunnel is assets/caves/tunnel.glb (see the README there): one long piece of cave lying to the left of the
## map, its right end against the doorway in the room's left wall. What is solid in it comes from its profile: the
## heights of its floor and ceiling along the line he walks.
class_name Level
extends Stage

const ROCK_LIGHT := 1.1                # the rock is drawn a little brighter than painted, under this place's lights
const END_WALL := 2.0                  # metres in from the tunnel's far end that he is stopped
const ZF := 1.3                        # the cut through the walls, toward the camera
const HALL_ZB := -1.7                  # the doorway's back wall: close behind him
const ROOM_ZB := -7.0                  # the room's: far back, so the room has depth and the platforms stand free in it
const SLAB := 1.3                      # how far a platform reaches either side of the plane of play
const MARGIN := 14                     # tiles of wall drawn round the map, for screens that see past its edge
# Colours. A face's alpha says how it is panelled (panel.gdshader): 0 plain, 0.5 two-metre panels, 1 four-metre
# panels with ribs. The solid mass the view cuts through is plain and a little dark, so the lit rooms are the
# brightest thing on the screen.
const CUT := Color(0.72, 0.73, 0.75, 0.0)
const WALL := Color(0.97, 0.975, 0.985)
const PLATFORM := Color(0.92, 0.93, 0.95)
const BACK := Color(0.82, 0.83, 0.85)

var w := 0
var h := 0
var grid: Array[PackedByteArray] = []
var start := Vector3(3.0, 2.0, 0.0)
var room_x := 0                        # the first column of the room
var x_min := 0.0                       # the tunnel's far end (the map begins at x = 0)
var floor_y := 0.0                     # the height of the room's floor, and of the tunnel's where its pieces meet
var rock_top := 0.0                    # the height of the top of the tunnel's rock at its end, and of its underside
var rock_bottom := 0.0
var _cave_x := PackedFloat32Array()    # along the tunnel: where each height below was taken,
var _cave_floor := PackedFloat32Array()    # the floor there,
var _cave_ceil := PackedFloat32Array()     # and the ceiling


func cell_of(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x), h - 1 - floori(p.y))


func solid(c: int, r: int) -> bool:
	if c < 0 or r < 0 or c >= w or r >= h:
		return true
	var k := grid[r][c]
	return k == 35 or k == 61


func solid_at(p: Vector3) -> bool:
	if p.x < 0.0:
		return p.x < x_min or p.y < cave_floor(p.x) or p.y > cave_ceiling(p.x)
	var c := cell_of(p)
	return solid(c.x, c.y)


## The height of the tunnel's floor at x, and of its ceiling.
func cave_floor(x: float) -> float:
	return _along(_cave_floor, x)


func cave_ceiling(x: float) -> float:
	return _along(_cave_ceil, x)


func _along(v: PackedFloat32Array, x: float) -> float:
	var i := _cave_x.bsearch(x)
	if i <= 0:
		return v[0]
	if i >= _cave_x.size():
		return v[v.size() - 1]
	return lerpf(v[i - 1], v[i], inverse_lerp(_cave_x[i - 1], _cave_x[i], x))


func setup() -> void:
	name = "Level"
	var txt := FileAccess.get_file_as_string("res://levels/test_area.txt")
	for raw in txt.split("\n"):
		var line := raw.trim_suffix("\r")
		if line != "":
			grid.append(line.to_ascii_buffer())
			w = maxi(w, line.length())
	h = grid.size()
	for r in h:
		for c in w:
			var k := grid[r][c]
			if k == 79:
				var s := Sphere.new()
				s.setup(self, Vector3(c + 0.5, h - 1 - r + 0.5, 0.0))
				add_child(s)
				spheres.append(s)
				grid[r][c] = 46
	for r in h:
		if grid[r][0] != 35:
			floor_y = float(h - 1 - r)          # the doorway's sill
	_build_caves()
	_build()
	start = Vector3(x_min + 6.0, cave_floor(x_min + 6.0) + 0.02, 0.0)


## The walls, floors and platforms as one mesh, the back walls behind them, and their collision as a few boxes.
func _build() -> void:
	for c in w:
		if grid[2][c] != 35:
			room_x = c
			break
	var pw := w + MARGIN * 2
	var ph := h + MARGIN * 2
	var kinds := PackedByteArray()      # 0 open, 1 wall, 2 platform, 3 nothing (left of the map, where the tunnel's rock is)
	kinds.resize(pw * ph)
	for r in ph:
		for c in pw:
			var gc := c - MARGIN
			var gr := r - MARGIN
			# left of the map the tunnel's rock fills its own height; over and under it the wall's mass carries on
			var cy := float(h - 1 - gr)
			var k := 3 if gc < 0 and cy >= rock_bottom and cy + 1.0 <= rock_top else 1
			if gc >= 0 and gr >= 0 and gc < w and gr < h:
				var t := grid[gr][gc]
				k = 1 if t == 35 else (2 if t == 61 else 0)
			kinds[r * pw + c] = k
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var plat_top := Color(WALL.r, WALL.g, WALL.b, 0.0)           # what he walks on is the brightest thing in the room
	var plat_side := Color(PLATFORM.r * 0.93, PLATFORM.g * 0.93, PLATFORM.b * 0.93, 0.5)
	var wall_top := Color(WALL.r, WALL.g, WALL.b, 0.0)
	var wall_side := Color(WALL.r, WALL.g, WALL.b, 0.5)
	for r in ph:
		var y1 := float(h - (r - MARGIN))
		var y0 := y1 - 1.0
		var c := 0
		while c < pw:
			var k := kinds[r * pw + c]
			if k == 0 or k == 3:
				c += 1
				continue
			var c0 := c
			while c < pw and kinds[r * pw + c] == k:
				c += 1
			var x0 := float(c0 - MARGIN)
			var x1 := float(c - MARGIN)
			# the face toward the camera: the cut through a wall, or a platform's front
			var fc: Color = CUT if k == 1 else plat_side
			_quad(s, [Vector3(x0, y1, ZF), Vector3(x1, y1, ZF), Vector3(x1, y0, ZF), Vector3(x0, y0, ZF)], Vector3.BACK, [fc, fc, fc, fc])
			for cc in range(c0, c):
				var x := float(cc - MARGIN)
				var up := kinds[(r - 1) * pw + cc] if r > 0 else 1
				var dn := kinds[(r + 1) * pw + cc] if r < ph - 1 else 1
				var lf := kinds[r * pw + cc - 1] if cc > 0 else 1
				var rt := kinds[r * pw + cc + 1] if cc < pw - 1 else 1
				if k == 2:
					# a platform: a slab standing free of the back wall
					var zb := -SLAB
					if up == 0:
						_quad(s, [Vector3(x, y1, zb), Vector3(x + 1, y1, zb), Vector3(x + 1, y1, ZF), Vector3(x, y1, ZF)], Vector3.UP, [plat_top, plat_top, plat_top, plat_top])
					if dn == 0:
						_quad(s, [Vector3(x, y0, ZF), Vector3(x + 1, y0, ZF), Vector3(x + 1, y0, zb), Vector3(x, y0, zb)], Vector3.DOWN, [plat_side, plat_side, plat_side, plat_side])
					if lf == 0:
						_quad(s, [Vector3(x, y1, zb), Vector3(x, y1, ZF), Vector3(x, y0, ZF), Vector3(x, y0, zb)], Vector3.LEFT, [plat_side, plat_side, plat_side, plat_side])
					if rt == 0:
						_quad(s, [Vector3(x + 1, y1, ZF), Vector3(x + 1, y1, zb), Vector3(x + 1, y0, zb), Vector3(x + 1, y0, ZF)], Vector3.RIGHT, [plat_side, plat_side, plat_side, plat_side])
					continue
				# a wall: its faces into the open run back to that place's back wall, a little darker where they
				# meet it
				var gc := cc - MARGIN
				if up != 1:
					var zb := _zb(gc)
					var far := _dim(wall_top, 0.8)
					_quad(s, [Vector3(x, y1, zb), Vector3(x + 1, y1, zb), Vector3(x + 1, y1, ZF), Vector3(x, y1, ZF)], Vector3.UP, [far, far, wall_top, wall_top])
				if dn != 1:
					var zb := _zb(gc)
					var near := _dim(wall_top, 0.9)
					var far := _dim(wall_top, 0.74)
					_quad(s, [Vector3(x, y0, ZF), Vector3(x + 1, y0, ZF), Vector3(x + 1, y0, zb), Vector3(x, y0, zb)], Vector3.DOWN, [near, near, far, far])
				if lf != 1:
					var zb := _zb(gc - 1)
					var far := _dim(wall_side, 0.8)
					_quad(s, [Vector3(x, y1, zb), Vector3(x, y1, ZF), Vector3(x, y0, ZF), Vector3(x, y0, zb)], Vector3.LEFT, [far, wall_side, wall_side, far])
				if rt != 1:
					var zb := _zb(gc + 1)
					var far := _dim(wall_side, 0.8)
					_quad(s, [Vector3(x + 1, y1, ZF), Vector3(x + 1, y1, zb), Vector3(x + 1, y0, zb), Vector3(x + 1, y0, ZF)], Vector3.RIGHT, [wall_side, far, far, wall_side])
	# The back walls, a tile at a time, darkened toward every corner a wall, floor or ceiling meets them at, and a
	# little toward their foot.
	for r in h:
		for c in w:
			if solid_wall(c, r):
				continue
			var zb := _zb(c)
			var a := 1.0 if c >= room_x else 0.5
			var x := float(c)
			var y1 := float(h - r)
			var cs: Array = []
			for corner in [Vector2i(c, r), Vector2i(c + 1, r), Vector2i(c + 1, r + 1), Vector2i(c, r + 1)]:
				var shade := 0.74 if _corner_walled(corner.x, corner.y) else 1.0
				shade *= lerpf(0.93, 1.0, clampf(float(h - corner.y) / h, 0.0, 1.0))
				cs.append(Color(BACK.r * shade, BACK.g * shade, BACK.b * shade, a))
			_quad(s, [Vector3(x, y1, zb), Vector3(x + 1, y1, zb), Vector3(x + 1, y1 - 1.0, zb), Vector3(x, y1 - 1.0, zb)], Vector3.BACK, cs)
	# where the doorway's near back wall gives way to the room's far one: the wall that turns the corner
	for r in h:
		if not solid_wall(room_x - 1, r) and not solid_wall(room_x, r):
			var y1 := float(h - r)
			var near := _dim(wall_side, 0.92)
			var far := _dim(wall_side, 0.76)
			_quad(s, [Vector3(room_x, y1, HALL_ZB), Vector3(room_x, y1, ROOM_ZB), Vector3(room_x, y1 - 1.0, ROOM_ZB), Vector3(room_x, y1 - 1.0, HALL_ZB)], Vector3.RIGHT, [near, far, far, near])
	var mi := MeshInstance3D.new()
	mi.name = "Walls"
	mi.mesh = s.commit()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/panel.gdshader")
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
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
				if not solid(c, r):
					c += 1
					continue
				var c0 := c
				while c < w and solid(c, r):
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


func solid_wall(c: int, r: int) -> bool:
	return c < 0 or r < 0 or c >= w or r >= h or grid[r][c] == 35


## How far back the open space runs at a column: to the doorway's near wall, or the room's far one.
func _zb(c: int) -> float:
	return HALL_ZB if c < room_x else ROOM_ZB


## The tunnel, ending at the doorway, and what is solid in it.
func _build_caves() -> void:
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/caves/caves.json"))
	var piece: Dictionary = meta["tunnel"]
	var width := float(piece["width"])
	x_min = -width
	rock_top = floor_y + float(meta["edge"]["top"])
	rock_bottom = floor_y + float(meta["edge"]["bottom"])
	var dark := StandardMaterial3D.new()
	dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dark.albedo_color = Color(meta["dark"][0], meta["dark"][1], meta["dark"][2])
	var phone := TouchPad.on_phone()
	var x := x_min
	var node: Node3D = (load("res://assets/caves/tunnel.glb") as PackedScene).instantiate()
	node.name = "Tunnel"
	node.position = Vector3(x, floor_y, 0.0)
	add_child(node)
	for found in node.find_children("*", "MeshInstance3D", true, false):
		var mi := found as MeshInstance3D
		# the rock's own pictures carry its light and shade; it throws no shadow of its own onto itself
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for si in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(si) as StandardMaterial3D
			if m == null or m.albedo_texture == null:
				mi.set_surface_override_material(si, dark)      # the backing
				continue
			m.albedo_color = Color(ROCK_LIGHT, ROCK_LIGHT, ROCK_LIGHT)
			m.roughness = 1.0
			m.metallic = 0.0
			m.metallic_specular = 0.0
			if phone:
				# a phone goes without the rock's surface relief
				m.normal_enabled = false
				m.normal_texture = null
	var fl: Array = piece["floor"]
	var ce: Array = piece["ceiling"]
	var count := fl.size()
	for i in count:
		# the floor he walks is the rock's with its cracks and pebbles smoothed over
		var f := 0.0
		var wsum := 0.0
		for k in range(-2, 3):
			var j := clampi(i + k, 0, count - 1)
			var wk := 3.0 - absf(k)
			f += float(fl[j]) * wk
			wsum += wk
		_cave_x.append(x + width * i / (count - 1))
		_cave_floor.append(floor_y + (f / wsum if i > 0 and i < count - 1 else 0.0))
		_cave_ceil.append(floor_y + float(ce[i]))
	# solid: under the floor and over the ceiling, a block for every two steps along, and a wall at the far end
	var body := StaticBody3D.new()
	body.name = "CaveGround"
	body.collision_layer = 1
	body.collision_mask = 0
	var i := 0
	while i < _cave_x.size() - 1:
		var j := mini(i + 2, _cave_x.size() - 1)
		for side in 2:
			var v := _cave_floor if side == 0 else _cave_ceil
			var far := floor_y - 6.0 if side == 0 else floor_y + 14.0
			var pts := PackedVector3Array()
			for k in range(i, j + 1):
				for z in [-1.5, 1.5]:
					pts.append(Vector3(_cave_x[k], v[k], z))
			for z in [-1.5, 1.5]:
				pts.append(Vector3(_cave_x[i], far, z))
				pts.append(Vector3(_cave_x[j], far, z))
			var shape := ConvexPolygonShape3D.new()
			shape.points = pts
			var cs := CollisionShape3D.new()
			cs.shape = shape
			body.add_child(cs)
		i = j
	var end := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.0, 20.0, 3.0)
	end.shape = box
	end.position = Vector3(x_min + END_WALL - 1.0, floor_y + 4.0, 0.0)
	body.add_child(end)
	add_child(body)


func _dim(c: Color, k: float) -> Color:
	return Color(c.r * k, c.g * k, c.b * k, c.a)


## Whether any of the four tiles meeting at a grid corner is wall.
func _corner_walled(cx: int, ry: int) -> bool:
	return solid_wall(cx - 1, ry - 1) or solid_wall(cx, ry - 1) or solid_wall(cx - 1, ry) or solid_wall(cx, ry)


## Adds a four-cornered face with a colour at each corner, wound so that it faces along n whatever order the
## corners came in.
func _quad(s: SurfaceTool, p: Array, n: Vector3, c: Array) -> void:
	var order := [0, 1, 2, 0, 2, 3]
	if (p[1] - p[0]).cross(p[2] - p[0]).dot(n) > 0.0:
		order = [0, 3, 2, 0, 2, 1]
	for i in order:
		s.set_normal(n)
		s.set_color(c[i])
		s.add_vertex(p[i])
