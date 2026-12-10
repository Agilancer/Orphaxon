## The solid rock of a room (the % tiles of its map) as one mesh: round where the map is square, rougher the farther it is
## from where he walks, shut off behind, and cut flat where the view goes through it. He walks on the tiles themselves,
## so near the plane of play it keeps to them.
class_name Rock
extends RefCounted

const STEP := 0.25
const ZSTEP := 0.35
const VERSION := 3


## The rock of a room. Working it out takes half a minute, so it is kept beside the room's file and only made again when
## the map has changed.
static func of(r: Room, x0: float, x1: float, zf: float) -> ArrayMesh:
	var key := str([VERSION, r.grid, r.back, x0, x1, zf]).md5_text()
	var path := "res://levels/%s_rock.res" % r.id
	if ResourceLoader.exists(path):
		var m := load(path) as ArrayMesh
		if m != null and m.get_meta("of", "") == key:
			return m
	var made := build(r, x0, x1, zf)
	if made != null and not OS.has_feature("template"):
		made.set_meta("of", key)
		made.take_over_path(path)
		ResourceSaver.save(made, path, ResourceSaver.FLAG_COMPRESS)
	return made


## A mesh for the part of the room between x0 and x1, or null if it has no rock.
static func build(r: Room, x0: float, x1: float, zf: float) -> ArrayMesh:
	var y0 := -4.0
	var y1 := r.h + 4.0
	var zb := r.back - 1.4
	var nx := int((x1 - x0) / STEP) + 1
	var ny := int((y1 - y0) / STEP) + 1
	var nz := int((zf - zb) / ZSTEP) + 2                    # the last layer is open: it makes the cut
	var nxy := nx * ny
	# how deep in the rock (+) or how far out in the open (-) each point of the plane is, to three metres
	var flat := PackedFloat32Array()
	flat.resize(nxy)
	var under := PackedFloat32Array()                       # 1 over a floor near by
	under.resize(nxy)
	for j in ny:
		var y := y0 + j * STEP + 0.0001
		for i in nx:
			var x := x0 + i * STEP + 0.0001
			var c := floori(x)
			var v := floori(y)
			var solid := _solid(r, c, v)
			var best := 3.0
			for dv in range(-3, 4):
				for dc in range(-3, 4):
					if _solid(r, c + dc, v + dv) != solid:
						var gx := maxf(0.0, maxf(c + dc - x, x - (c + dc + 1)))
						var gy := maxf(0.0, maxf(v + dv - y, y - (v + dv + 1)))
						best = minf(best, sqrt(gx * gx + gy * gy))
			flat[j * nx + i] = best if solid else -best
			if _solid(r, c, floori(y - 0.6)) and not _solid(r, c, floori(y + 0.6)):
				under[j * nx + i] = 1.0
	var big := FastNoiseLite.new()
	big.seed = 11
	big.frequency = 0.16
	big.fractal_octaves = 3
	var fine := FastNoiseLite.new()
	fine.seed = 23
	fine.frequency = 0.55
	fine.fractal_octaves = 2
	var f := PackedFloat32Array()
	f.resize(nxy * nz)
	var foot := PackedFloat32Array()                        # the height of the floor under each column, while near it
	foot.resize(nx)
	var bare := PackedByteArray()                           # 1 once there is air over that floor
	bare.resize(nx)
	for k in nz:
		foot.fill(INF)
		bare.fill(0)
		var z := zb + k * ZSTEP
		var last := k == nz - 1
		var off := clampf((absf(z) - 0.7) / 4.0, 0.0, 1.0)   # how far from where he walks
		for j in ny:
			var y := y0 + j * STEP
			for i in nx:
				var at := k * nxy + j * nx + i
				if last:
					f[at] = -0.5
					continue
				var d := flat[j * nx + i]
				var x := x0 + i * STEP
				if d > 2.4:
					f[at] = d
					continue
				var floor_ := under[j * nx + i]
				var rough := big.get_noise_3d(x, y * 1.4, z) * (0.25 + 1.9 * off) + fine.get_noise_3d(x, y * 1.6, z) * (0.12 + 0.34 * off)
				if floor_ > 0.0:
					rough *= 0.12 + off * 0.5
				elif d > -1.2:
					rough = maxf(rough, -0.05 - off)       # overhead and beside him it only ever comes in, a little
				var inside := d > 0.0
				d += rough + off * off * (0.75 if floor_ == 0.0 else 0.15)
				# nothing hangs in the air over a floor: where it has once come clear of the ground it stays clear
				if inside:
					foot[i] = y
					bare[i] = 0
				elif y - foot[i] < 2.9 and y > foot[i]:
					if bare[i] == 1:
						d = minf(d, -0.2)
					elif d < 0.0:
						bare[i] = 1
				d = maxf(d, (r.back + 0.5 - z) + big.get_noise_3d(x * 1.3, y * 1.3, 40.0) * 1.5)
				f[at] = d
	return _skin(f, nx, ny, nz, Vector3(x0, y0, zb), flat, zf)


static func _solid(r: Room, c: int, v: int) -> bool:
	var k := r._kind(c, r.h - 1 - v)
	return k == 35 or k == 37


## Surface nets: a point in every cell the surface passes through, and a face for every edge that crosses it.
static func _skin(f: PackedFloat32Array, nx: int, ny: int, nz: int, o: Vector3, flat: PackedFloat32Array, zf: float) -> ArrayMesh:
	var nxy := nx * ny
	var cell := PackedInt32Array()
	cell.resize(f.size())
	cell.fill(-1)
	var pts := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var corner := PackedInt32Array([0, 1, nx, nx + 1, nxy, nxy + 1, nxy + nx, nxy + nx + 1])
	var cp := PackedVector3Array([Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(1, 1, 0), Vector3(0, 0, 1), Vector3(1, 0, 1), Vector3(0, 1, 1), Vector3(1, 1, 1)])
	var edges := PackedInt32Array([0, 1, 2, 3, 4, 5, 6, 7, 0, 2, 1, 3, 4, 6, 5, 7, 0, 4, 1, 5, 2, 6, 3, 7])
	var v := PackedFloat32Array()
	v.resize(8)
	for k in nz - 1:
		for j in ny - 1:
			for i in nx - 1:
				var at := k * nxy + j * nx + i
				var pos := 0
				for c in 8:
					v[c] = f[at + corner[c]]
					if v[c] > 0.0:
						pos += 1
				if pos == 0 or pos == 8:
					continue
				var sum := Vector3.ZERO
				var n := 0
				for e in range(0, 24, 2):
					var a := v[edges[e]]
					var b := v[edges[e + 1]]
					if (a > 0.0) != (b > 0.0):
						sum += cp[edges[e]].lerp(cp[edges[e + 1]], a / (a - b))
						n += 1
				sum /= n
				var p := o + (Vector3(i, j, k) + sum) * Vector3(STEP, STEP, ZSTEP)
				if k == nz - 2:
					p.z = zf
				cell[at] = pts.size()
				pts.append(p)
				cols.append(Color(1.0 - clampf(flat[j * nx + i] / 3.0, 0.0, 1.0), 0, 0))
				# the three edges that meet in this cell's first corner: a face where the surface crosses one
				var s0 := v[0] > 0.0
				if j > 0 and k > 0 and s0 != (v[1] > 0.0):
					_face(idx, cell, at, at - nx, at - nx - nxy, at - nxy, s0)
				if i > 0 and k > 0 and s0 != (v[2] > 0.0):
					_face(idx, cell, at, at - nxy, at - nxy - 1, at - 1, s0)
				if i > 0 and j > 0 and s0 != (v[4] > 0.0):
					_face(idx, cell, at, at - 1, at - 1 - nx, at - nx, s0)
	if pts.is_empty():
		return null
	var norm := PackedVector3Array()
	norm.resize(pts.size())
	for t in range(0, idx.size(), 3):
		var a := pts[idx[t]]
		var nn := (pts[idx[t + 2]] - a).cross(pts[idx[t + 1]] - a)         # clockwise is the front
		for q in 3:
			norm[idx[t + q]] += nn
	for q in norm.size():
		norm[q] = norm[q].normalized()
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pts
	arr[Mesh.ARRAY_NORMAL] = norm
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


static func _face(idx: PackedInt32Array, cell: PackedInt32Array, a: int, b: int, c: int, d: int, out: bool) -> void:
	var q := [cell[a], cell[b], cell[c], cell[d]]
	if q.has(-1):
		return
	for t in ([0, 2, 1, 0, 3, 2] if out else [0, 1, 2, 0, 2, 3]):
		idx.append(q[t])
