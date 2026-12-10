## Makes the pictures of noise that the light copy's shaders read (tools/light/shaders/noise.gdshaderinc). Run by
## tools/phone_build.py inside the copy; they are the same sums as in shaders/noise.gdshaderinc, made to repeat.
extends SceneTree

const FLAT := 512
const SUM := 1024
const DEEP := 96

var _g2 := PackedVector2Array()
var _g3 := PackedVector3Array()
var _out: Array[PackedFloat32Array] = []
var _tall: Array[PackedFloat32Array] = []             # the two octaves, slice by slice


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 65536:
		_g2.append(Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)))
		_g3.append(Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)))
	var flat := _picture(FLAT, func(x: float, y: float) -> float: return _n2(x * 32.0, y * 32.0, 32, 0))
	var sum := _picture(SUM, func(x: float, y: float) -> float:
		var s := 0.0
		var a := 0.5
		for k in 5:
			s += a * _n2(x * 24.0 * (1 << k) + k * 0.37, y * 24.0 * (1 << k) + k * 0.61, 24 << k, k + 1)
			a *= 0.5
		return s)
	var deep := []
	_out.resize(DEEP)
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(_slice, DEEP))
	for z in DEEP:
		var l := PackedFloat32Array()
		l.resize(DEEP * DEEP)
		for i in DEEP * DEEP:
			l[i] = _out[z][i * 2 + 1]
		_tall.append(l)
	const HALF := DEEP / 2                                 # only the corners of meshes read this one
	for z in HALF:
		var l := PackedFloat32Array()
		for y in HALF:
			for x in HALF:
				var a := Vector2.ZERO
				for c in 8:
					var i := ((y * 2 + ((c >> 1) & 1)) * DEEP + x * 2 + (c & 1)) * 2
					a += Vector2(_out[z * 2 + (c >> 2)][i], _out[z * 2 + (c >> 2)][i + 1]) / 8.0
				l.append(a.x)
				l.append(a.y)
		var im := Image.create_from_data(HALF, HALF, false, Image.FORMAT_RGF, l.to_byte_array())
		im.convert(Image.FORMAT_RGH)
		deep.append(im)
	var r := Resource.new()
	r.set_meta("flat", flat)
	r.set_meta("sum", sum)
	r.set_meta("deep", deep)
	r.set_meta("slope", _slopes())
	ResourceSaver.save(r, "res://noise.res", ResourceSaver.FLAG_COMPRESS)
	print("NOISE made")
	quit()


func _picture(n: int, f: Callable) -> Image:
	_out.resize(n)
	var row := func(y: int) -> void:
		var l := PackedFloat32Array()
		l.resize(n)
		for x in n:
			l[x] = f.call((x + 0.5) / n, (y + 0.5) / n)
		_out[y] = l
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(row, n))
	var all := PackedFloat32Array()
	for l in _out:
		all.append_array(l)
	var im := Image.create_from_data(n, n, false, Image.FORMAT_RF, all.to_byte_array())
	im.convert(Image.FORMAT_RH)
	im.generate_mipmaps()
	return im


func _slice(z: int) -> void:
	var l := PackedFloat32Array()
	l.resize(DEEP * DEEP * 2)
	var i := 0
	for y in DEEP:
		for x in DEEP:
			var p := Vector3(x + 0.5, y + 0.5, z + 0.5) / DEEP * 8.0
			var a := _n3(p, 8, 0)
			l[i] = a
			l[i + 1] = 0.5 * a + 0.25 * _n3(p * 2.0 + Vector3(0.37, 0.61, 0.83), 16, 1)
			i += 2
	_out[z] = l


## The two octaves' slope and height, four bytes a point, and every smaller size down to one point.
func _slopes() -> Array:
	var out := []
	var n := DEEP
	var now: Array[PackedFloat32Array] = []
	now.resize(n)
	var first := func(z: int) -> void:
		var l := PackedFloat32Array()
		l.resize(n * n * 4)
		var per := DEEP / 8.0 * 0.5                         # half a cell's worth of points, for a difference over two
		var i := 0
		for y in n:
			for x in n:
				l[i] = (_tall[z][y * n + posmod(x + 1, n)] - _tall[z][y * n + posmod(x - 1, n)]) * per
				l[i + 1] = (_tall[z][posmod(y + 1, n) * n + x] - _tall[z][posmod(y - 1, n) * n + x]) * per
				l[i + 2] = (_tall[posmod(z + 1, n)][y * n + x] - _tall[posmod(z - 1, n)][y * n + x]) * per
				l[i + 3] = _tall[z][y * n + x]
				i += 4
		now[z] = l
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(first, n))
	while true:
		for z in n:
			var b := PackedByteArray()
			b.resize(n * n * 4)
			for i in n * n * 4:
				b[i] = clampi(roundi((now[z][i] * (0.8 if i % 4 == 3 else 1.0 / 6.0) + 0.5) * 255.0), 0, 255)
			out.append(Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, b))
		if n == 1:
			return out
		var m := maxi(1, n / 2)
		var next: Array[PackedFloat32Array] = []
		for z in m:
			var l := PackedFloat32Array()
			l.resize(m * m * 4)
			for y in m:
				for x in m:
					for k in 4:
						var s := 0.0
						for c in 8:
							s += now[mini(z * 2 + (c >> 2), n - 1)][(mini(y * 2 + ((c >> 1) & 1), n - 1) * n + mini(x * 2 + (c & 1), n - 1)) * 4 + k]
						l[(y * m + x) * 4 + k] = s / 8.0
			next.append(l)
		now = next
		n = m
	return out


func _ease(t: float) -> float:
	return t * t * t * (t * (t * 6.0 - 15.0) + 10.0)


func _n2(x: float, y: float, per: int, k: int) -> float:
	var ix := floori(x)
	var iy := floori(y)
	var f := Vector2(x - ix, y - iy)
	var x0 := posmod(ix, per)
	var x1 := posmod(ix + 1, per)
	var y0 := posmod(iy, per) * 383 + k * 7919
	var y1 := posmod(iy + 1, per) * 383 + k * 7919
	var u := _ease(f.x)
	return lerpf(lerpf(_g2[(x0 + y0) & 65535].dot(f), _g2[(x1 + y0) & 65535].dot(f - Vector2(1, 0)), u),
		lerpf(_g2[(x0 + y1) & 65535].dot(f - Vector2(0, 1)), _g2[(x1 + y1) & 65535].dot(f - Vector2(1, 1)), u), _ease(f.y))


func _n3(p: Vector3, per: int, k: int) -> float:
	var i := Vector3i(p.floor())
	var f := p - p.floor()
	var u := Vector3(_ease(f.x), _ease(f.y), _ease(f.z))
	var s := 0.0
	for c in 8:
		var o := Vector3i(c & 1, (c >> 1) & 1, c >> 2)
		var q := Vector3i(posmod(i.x + o.x, per), posmod(i.y + o.y, per), posmod(i.z + o.z, per))
		var w := (u.x if o.x else 1.0 - u.x) * (u.y if o.y else 1.0 - u.y) * (u.z if o.z else 1.0 - u.z)
		s += w * _g3[(q.x + q.y * 31 + q.z * 997 + k * 7919) & 65535].dot(f - Vector3(o))
	return s
