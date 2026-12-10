## Windowed: stands the asset kit's pieces in rows beside the hero, at the game's scale and under its lights, photographs
## each sheet (assets/kit/<sheet>) and the enemies, and checks what Godot made of them: every piece there, its origin
## where its .json says, its pictures and its glow on it, the enemies' moves.
## godot --path . --script res://tools/kit_look.gd -- --out=<dir> [--only=doors,enemies] [--w=1600 --h=900]
extends SceneTree

const KIT := "res://assets/kit/"
const HERO := "res://assets/hero/hero.glb"
const HERO_SCALE := 1.78 / 0.82
const PX := 8192

var args := {}
var fails := 0
var world: Node3D
var cam: Camera3D


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_run.call_deferred()


func _check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL  ", what)


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(int(args.get("w", "1600")), int(args.get("h", "900"))))
	var out: String = args.get("out", "user://kit")
	DirAccess.make_dir_recursive_absolute(out)
	_stage()
	var sheets := Array(DirAccess.get_directories_at(KIT))
	if args.has("only"):
		sheets = Array((args["only"] as String).split(","))
	for s: String in sheets:
		if s == "enemies":
			await _enemies(out)
		else:
			await _sheet(s, out)
	print("KIT LOOK: %d fails" % fails)
	quit(1 if fails > 0 else 0)


func _stage() -> void:
	world = Node3D.new()
	get_root().add_child(world)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.10, 0.105, 0.12)
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.96, 0.97, 1.0)
	env.ambient_light_energy = 0.41
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)
	for l: Array in [[Vector3(-50, -35, 0), 1.1], [Vector3(-20, 60, 0), 0.5]]:
		var d := DirectionalLight3D.new()
		d.rotation_degrees = l[0]
		d.light_energy = l[1]
		world.add_child(d)
	var floor_ := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(400, 60)
	floor_.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.22, 0.225, 0.24)
	floor_.material_override = fm
	floor_.position.y = -0.005
	world.add_child(floor_)
	cam = Camera3D.new()
	cam.fov = 24.0
	world.add_child(cam)


func _hero(row: Node3D) -> void:
	var h: Node3D = (load(HERO) as PackedScene).instantiate()
	h.scale = Vector3.ONE * HERO_SCALE
	row.add_child(h)
	var ap: AnimationPlayer = h.find_child("AnimationPlayer", true, false)
	ap.play("stand")


func _info(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))


## The camera far enough back to take in a row from x = -1 to `x`, `high` tall.
func _shoot(x: float, high: float, file: String) -> void:
	var size := get_root().get_visible_rect().size
	var t := tan(deg_to_rad(cam.fov * 0.5))
	var w := x + 1.0
	var dist := maxf(w * 0.5 / (t * size.x / size.y), (high + 0.8) * 0.5 / t) * 1.06 + 1.5
	cam.position = Vector3(x * 0.5 - 0.5, high * 0.5 + dist * 0.10, dist)
	cam.look_at(Vector3(x * 0.5 - 0.5, high * 0.47, 0.0))
	await create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_root().get_texture().get_image().save_png(file)


func _material(mi: MeshInstance3D, what: String, glows: bool) -> void:
	var m := mi.get_active_material(0) as BaseMaterial3D
	_check(m != null, what + ": has a material")
	if m == null:
		return
	_check(m.emission_enabled == glows, what + ": glow")
	_check(m.normal_enabled, what + ": relief is used")
	var pics := {"colour": m.albedo_texture, "relief": m.normal_texture, "roughness": m.roughness_texture, "metal": m.metallic_texture}
	if glows:
		pics["glow"] = m.emission_texture
	for k: String in pics:
		var t: Texture2D = pics[k]
		_check(t != null and t.get_width() == PX and t.get_height() == PX, "%s: %s picture at %d" % [what, k, PX])


func _sheet(s: String, out: String) -> void:
	var scene := load(KIT + "%s/%s.gltf" % [s, s]) as PackedScene
	_check(scene != null, s + ": opens")
	if scene == null:
		return
	var info := _info(KIT + "%s/%s.json" % [s, s])
	var glows := FileAccess.file_exists(KIT + "%s/%s_glow.jpg.import" % [s, s])
	var row := Node3D.new()
	world.add_child(row)
	_hero(row)
	var kit := scene.instantiate() as Node3D
	var x := 1.0
	var high := 1.9
	var tris := 0
	for n: String in info:
		var mi := kit.get_node_or_null(n) as MeshInstance3D
		_check(mi != null, "%s/%s is there" % [s, n])
		if mi == null:
			continue
		var box := mi.get_aabb()
		var d: Dictionary = info[n]
		var lo := Vector3(d["low"][0], d["low"][1], d["low"][2])
		var hi := Vector3(d["high"][0], d["high"][1], d["high"][2])
		_check(mi.transform.is_equal_approx(Transform3D.IDENTITY), n + ": stands at its own origin")
		_check(box.position.distance_to(lo) < 0.04 and box.end.distance_to(hi) < 0.04, "%s: size %s as listed" % [n, box.size])
		_material(mi, n, glows)
		for i in mi.mesh.get_surface_count():
			tris += mi.mesh.surface_get_array_index_len(i) / 3
		kit.remove_child(mi)
		mi.owner = null
		row.add_child(mi)
		var gap := maxf(0.35, box.size.x * 0.08)
		mi.position = Vector3(x + gap - box.position.x, 0.0 if d["base"] == "floor" else -box.position.y, 0.0)
		x += box.size.x + gap
		high = maxf(high, box.size.y)
	kit.free()
	print("%-20s %d pieces, %d triangles" % [s, info.size(), tris])
	await _shoot(x, high, "%s/%s.png" % [out, s])
	row.free()


func _enemies(out: String) -> void:
	var row := Node3D.new()
	world.add_child(row)
	_hero(row)
	var x := 1.0
	var high := 1.9
	for e: String in DirAccess.get_directories_at(KIT + "enemies"):
		var scene := load(KIT + "enemies/%s/%s.gltf" % [e, e]) as PackedScene
		_check(scene != null, e + ": opens")
		if scene == null:
			continue
		var d: Dictionary = _info(KIT + "enemies/%s/%s.json" % [e, e])[e]
		var n := scene.instantiate() as Node3D
		row.add_child(n)
		var sk: Skeleton3D = n.find_child("Skeleton3D", true, false)
		_check(sk != null and sk.get_bone_count() == int(d["bones"]), "%s: %d bones" % [e, int(d["bones"])])
		var glows := FileAccess.file_exists(KIT + "enemies/%s/%s_glow.jpg.import" % [e, e])
		_material(n.find_children("*", "MeshInstance3D", true, false)[0], e, glows)
		var ap: AnimationPlayer = n.find_child("AnimationPlayer", true, false)
		var had := Array(ap.get_animation_list()) if ap else []
		for m: String in d["moves"]:
			_check(m in had, "%s: move %s (has %s)" % [e, m, had])
			if m in had:
				var a := ap.get_animation(m)
				_check(absf(a.length - float(d["moves"][m])) < 0.06, "%s %s: %.2f s" % [e, m, a.length])
				_check((a.loop_mode == Animation.LOOP_LINEAR) == (m in d["loops"]), "%s %s: goes round" % [e, m])
		for m: String in ["walk", "idle"]:
			if m in had:
				ap.play(m)
				break
		var w: float = d["size"][0]
		n.position = Vector3(x + 0.4 + w * 0.5, 1.2 if e == "flyer" else 0.0, 0.0)
		x += w + 0.4
		high = maxf(high, float(d["size"][1]))
		print("%-20s %d triangles, moves %s" % [e, int(d["triangles"]), had])
	for i in 4:
		await _shoot(x, high, "%s/enemies_%d.png" % [out, i + 1])
	row.free()
