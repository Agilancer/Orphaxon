## The base's own building: walls in even bays between ribs, with a skirting, a rail and a beam over them; galleries on
## posts or hangers; plain beams. It is made here, square to the millimetre, where the kit's pieces are things that stand
## in front of it.
class_name Bays
extends RefCounted

const RIB := 0.24
const DEEP := 0.22

static var _shader: Shader


static func skin(low: Color, high: Color, steel: Color, foot: float, from_x: float, bay: float, wear: float, dado := 1.45) -> ShaderMaterial:
	if _shader == null:
		_shader = load("res://shaders/wall.gdshader")
	var m := ShaderMaterial.new()
	m.shader = _shader
	for k: Array in [["low", low], ["high", high], ["steel", steel], ["foot", foot], ["from_x", from_x], ["bay", bay], ["wear", wear], ["dado", dado]]:
		m.set_shader_parameter(k[0], k[1])
	return m


## A box with its edges toward the camera taken off a little, so that they catch the light.
static func bar(s: SurfaceTool, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, part := 0.5, b := 0.018) -> void:
	var c := Color(part, 0, 0)
	var cs := [c, c, c, c]
	b = minf(b, minf((x1 - x0) * 0.4, (y1 - y0) * 0.4))
	var f := z1 - b
	Room.quad(s, [Vector3(x0 + b, y1 - b, z1), Vector3(x1 - b, y1 - b, z1), Vector3(x1 - b, y0 + b, z1), Vector3(x0 + b, y0 + b, z1)], Vector3.BACK, cs)
	Room.quad(s, [Vector3(x0, y1, f), Vector3(x1, y1, f), Vector3(x1 - b, y1 - b, z1), Vector3(x0 + b, y1 - b, z1)], Vector3(0, 1, 1).normalized(), cs)
	Room.quad(s, [Vector3(x0 + b, y0 + b, z1), Vector3(x1 - b, y0 + b, z1), Vector3(x1, y0, f), Vector3(x0, y0, f)], Vector3(0, -1, 1).normalized(), cs)
	Room.quad(s, [Vector3(x0, y1, f), Vector3(x0 + b, y1 - b, z1), Vector3(x0 + b, y0 + b, z1), Vector3(x0, y0, f)], Vector3(-1, 0, 1).normalized(), cs)
	Room.quad(s, [Vector3(x1 - b, y1 - b, z1), Vector3(x1, y1, f), Vector3(x1, y0, f), Vector3(x1 - b, y0 + b, z1)], Vector3(1, 0, 1).normalized(), cs)
	Room.quad(s, [Vector3(x0, y1, z0), Vector3(x1, y1, z0), Vector3(x1, y1, f), Vector3(x0, y1, f)], Vector3.UP, cs)
	Room.quad(s, [Vector3(x0, y0, f), Vector3(x1, y0, f), Vector3(x1, y0, z0), Vector3(x0, y0, z0)], Vector3.DOWN, cs)
	Room.quad(s, [Vector3(x0, y1, z0), Vector3(x0, y1, f), Vector3(x0, y0, f), Vector3(x0, y0, z0)], Vector3.LEFT, cs)
	Room.quad(s, [Vector3(x1, y1, f), Vector3(x1, y1, z0), Vector3(x1, y0, z0), Vector3(x1, y0, f)], Vector3.RIGHT, cs)


## A stretch from a to b, less what the holes take out of it: the pieces that are left.
static func _left(a: float, b: float, cuts: Array) -> Array:
	var out := [[a, b]]
	for c: Array in cuts:
		var next := []
		for p: Array in out:
			if c[1] <= p[0] or c[0] >= p[1]:
				next.append(p)
				continue
			if c[0] > p[0] + 0.01:
				next.append([p[0], c[0]])
			if c[1] < p[1] - 0.01:
				next.append([c[1], p[1]])
		out = next
	return out


static func _put(to: Node3D, s: SurfaceTool, m: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = s.commit()
	mi.material_override = m
	to.add_child(mi)


static func _new() -> SurfaceTool:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	return s


## A wall from x0 to x1, y0 to y1, its face at z. `holes` (Rect2) are openings, framed, with sides as thick as `thick`.
## `belts` are heights at which a beam runs along it. Each bay is a mesh of its own: a mesh can only be lit by so many lamps.
static func wall(to: Node3D, x0: float, x1: float, y0: float, y1: float, z: float, m: ShaderMaterial, bay: float, holes: Array[Rect2], belts: PackedFloat32Array, thick := 0.7, foot := true) -> void:
	var n := maxi(1, roundi((x1 - x0) / bay))
	var w := (x1 - x0) / n
	m.set_shader_parameter("bay", w)
	m.set_shader_parameter("from_x", x0)
	var none := Color(0, 0, 0)
	for i in n:
		var s := _new()
		var a := x0 + i * w
		var b := a + w
		# the panels, round the openings
		var ys := [y0, y1]
		for h in holes:
			if h.position.x < b and h.end.x > a:
				ys.append_array([clampf(h.position.y, y0, y1), clampf(h.end.y, y0, y1)])
		ys.sort()
		for k in ys.size() - 1:
			if ys[k + 1] - ys[k] < 0.01:
				continue
			var mid: float = (ys[k] + ys[k + 1]) * 0.5
			var cuts := []
			for h in holes:
				if h.position.y < mid and h.end.y > mid:
					cuts.append([h.position.x, h.end.x])
			for p: Array in _left(a, b, cuts):
				Room.quad(s, [Vector3(p[0], ys[k + 1], z), Vector3(p[1], ys[k + 1], z), Vector3(p[1], ys[k], z), Vector3(p[0], ys[k], z)], Vector3.BACK, [none, none, none, none])
		# what runs along it
		var runs := [[y1 - 0.30, y1, 0.26]]
		if foot:
			runs.append_array([[y0, y0 + 0.30, 0.09], [y0 + 1.45, y0 + 1.53, 0.07]])
		for q in belts:
			runs.append([q - 0.14, q + 0.14, 0.24])
		for r: Array in runs:
			var cuts := []
			for h in holes:
				if h.position.y < r[1] and h.end.y > r[0]:
					cuts.append([h.position.x - 0.16, h.end.x + 0.16])
			for p: Array in _left(a, b, cuts):
				bar(s, p[0], p[1], r[0], r[1], z, z + r[2], 0.5)
		# its ribs: one at its left, and the last bay has one at its right too
		for x: float in ([a, b] if i == n - 1 else [a]):
			var cuts := []
			for h in holes:
				if h.position.x < x + RIB and h.end.x > x - RIB:
					cuts.append([h.position.y - 0.16, h.end.y + 0.16])
			for p: Array in _left(y0, y1, cuts):
				bar(s, x - RIB, x + RIB, p[0], p[1], z, z + 0.05, 0.5, 0.01)
				bar(s, x - RIB * 0.5, x + RIB * 0.5, p[0], p[1], z, z + DEEP, 0.5)
		_put(to, s, m)
	for h in holes:
		var s := _new()
		const F := 0.18
		bar(s, h.position.x - F, h.position.x, h.position.y - F, h.end.y + F, z - thick, z + 0.30, 1.0)
		bar(s, h.end.x, h.end.x + F, h.position.y - F, h.end.y + F, z - thick, z + 0.30, 1.0)
		bar(s, h.position.x, h.end.x, h.end.y, h.end.y + F, z - thick, z + 0.30, 1.0)
		if h.position.y > y0 + 0.05:
			bar(s, h.position.x, h.end.x, h.position.y - F, h.position.y, z - thick, z + 0.34, 1.0)
		_put(to, s, m)


## A gallery he can stand on: a plate on two girders, held up by posts from `low`, or hung from `high`.
static func gallery(to: Node3D, x0: float, x1: float, y: float, m: ShaderMaterial, holds: PackedFloat32Array, low: float, high: float, back := -1.6, rail := false) -> void:
	var s := _new()
	bar(s, x0, x1, y - 0.07, y, back, 1.30, 0.5, 0.01)
	bar(s, x0, x1, y - 0.40, y - 0.07, 1.06, 1.24, 0.5)
	bar(s, x0, x1, y - 0.40, y - 0.07, back, back + 0.18, 0.5)
	var n := maxi(1, roundi((x1 - x0) / 1.1))
	for i in n + 1:
		var x := lerpf(x0 + 0.06, x1 - 0.06, float(i) / n)
		bar(s, x - 0.05, x + 0.05, y - 0.30, y - 0.07, back + 0.18, 1.06, 0.5, 0.01)
	for x in holds:
		if high > y:
			for z: float in [back + 0.1, 1.0]:
				bar(s, x - 0.035, x + 0.035, y, high, z - 0.035, z + 0.035, 0.5, 0.01)
		else:
			for z: float in [back + 0.12, 0.98]:
				bar(s, x - 0.11, x + 0.11, low, y - 0.40, z - 0.11, z + 0.11, 0.5)
				bar(s, x - 0.22, x + 0.22, low, low + 0.08, z - 0.22, z + 0.22, 0.5)
	if rail:
		for yy: float in [0.55, 1.05]:
			bar(s, x0, x1, y + yy - 0.025, y + yy + 0.025, back + 0.06, back + 0.11, 1.0, 0.008)
		for i in n + 1:
			if i % 2 == 0:
				var x := lerpf(x0 + 0.06, x1 - 0.06, float(i) / n)
				bar(s, x - 0.025, x + 0.025, y, y + 1.05, back + 0.06, back + 0.11, 1.0, 0.008)
	_put(to, s, m)


static func beam(to: Node3D, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, m: ShaderMaterial, part := 0.5) -> void:
	var s := _new()
	bar(s, x0, x1, y0, y1, z0, z1, part)
	_put(to, s, m)
