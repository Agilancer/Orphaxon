## The test area, built from its map in levels/test_area.txt: a long white hallway opening into a large white room
## with platforms, and metal spheres hanging in the air to shoot.
##
## The map is rows of characters, one a tile (a metre). Play is in the plane z = 0; x runs right, y up, and the
## map's lower left corner is the origin, so the tile in column c, row r (rows count down from the top) fills
## x c..c+1, y (h-1-r)..(h-r).
##   #  wall     =  platform     .  open     P  where he starts     O  a sphere
class_name Level
extends Node3D

const ZF := 1.3                        # the walls' face toward the camera
const ZB := -1.7                       # the back wall
const MARGIN := 14                     # tiles of wall drawn round the map, for screens that see past its edge
const WALL := Color(0.93, 0.94, 0.95)
const PLATFORM := Color(0.8, 0.84, 0.9)
const BACK := Color(0.7, 0.73, 0.78)

var w := 0
var h := 0
var grid: Array[PackedByteArray] = []
var start := Vector3(3.0, 2.0, 0.0)
var spheres: Array[Sphere] = []


func cell_of(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x), h - 1 - floori(p.y))


func solid(c: int, r: int) -> bool:
	if c < 0 or r < 0 or c >= w or r >= h:
		return true
	var k := grid[r][c]
	return k == 35 or k == 61


func solid_at(p: Vector3) -> bool:
	var c := cell_of(p)
	return solid(c.x, c.y)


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
			if k == 80:
				start = Vector3(c + 0.5, h - 1 - r + 0.02, 0.0)
				grid[r][c] = 46
			elif k == 79:
				var s := Sphere.new()
				s.setup(self, Vector3(c + 0.5, h - 1 - r + 0.5, 0.0))
				add_child(s)
				spheres.append(s)
				grid[r][c] = 46
	_build()


## The walls, floors and platforms as one mesh, the back wall behind them, and their collision as a few boxes.
func _build() -> void:
	var pw := w + MARGIN * 2
	var ph := h + MARGIN * 2
	var kinds := PackedByteArray()      # 0 open, 1 wall, 2 platform
	kinds.resize(pw * ph)
	for r in ph:
		for c in pw:
			var gc := c - MARGIN
			var gr := r - MARGIN
			var k := 1
			if gc >= 0 and gr >= 0 and gc < w and gr < h:
				var t := grid[gr][gc]
				k = 1 if t == 35 else (2 if t == 61 else 0)
			kinds[r * pw + c] = k
	var cols := [Color.BLACK, WALL, PLATFORM]
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in ph:
		var y1 := float(h - (r - MARGIN))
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
	# the back wall, behind everything open
	_quad(s, Vector3(0, h, ZB), Vector3(w, h, ZB), Vector3(w, 0, ZB), Vector3(0, 0, ZB), Vector3.BACK, BACK)
	var mi := MeshInstance3D.new()
	mi.name = "Walls"
	mi.mesh = s.commit()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/panel.gdshader")
	mi.material_override = m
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
