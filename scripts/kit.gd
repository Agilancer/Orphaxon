## The asset kit (assets/kit): its sheets are loaded once and its pieces handed out by name, as "doors/blast_door".
class_name Kit
extends RefCounted

const AT := "res://assets/kit/"

static var _scenes := {}               # sheet -> its scene, kept: its pictures stay on the graphics card
static var _meshes := {}               # "sheet/piece" -> its mesh


static func path_of(sheet: String) -> String:
	return "%s%s/%s.gltf" % [AT, sheet, sheet.get_file()]


## Starts loading sheets beside the game, so the title can stand while they come.
static func ask(sheets: Array) -> void:
	if not OS.has_feature("threads"):              # a browser's copy has none: arrived() takes them in one at a time
		return
	for s: String in sheets:
		if not _scenes.has(s):
			ResourceLoader.load_threaded_request(path_of(s))


## How much of what was asked for is here, 0 to 1. It takes in whatever has arrived.
static func arrived(sheets: Array) -> float:
	var got := 0.0
	if not OS.has_feature("threads"):
		for s: String in sheets:
			if not _scenes.has(s):
				_take(s, load(path_of(s)))
				break
		for s: String in sheets:
			got += 1.0 if _scenes.has(s) else 0.0
		return got / maxf(1.0, sheets.size())
	for s: String in sheets:
		if _scenes.has(s):
			got += 1.0
			continue
		var p := []
		var st := ResourceLoader.load_threaded_get_status(path_of(s), p)
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			_take(s, ResourceLoader.load_threaded_get(path_of(s)))
			got += 1.0
		elif st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			got += float(p[0]) * 0.9
	return got / maxf(1.0, sheets.size())


## Lets go of every sheet but these, with its pictures.
static func drop(but: Array) -> void:
	for s: String in _scenes.keys():
		if not s in but:
			_scenes.erase(s)
			for k: String in _meshes.keys():
				if k.get_base_dir() == s:
					_meshes.erase(k)


static func _take(sheet: String, scene: PackedScene) -> void:
	_scenes[sheet] = scene
	if sheet.begins_with("enemies/"):
		return
	var n := scene.instantiate()
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		_meshes["%s/%s" % [sheet, mi.name]] = (mi as MeshInstance3D).mesh
	n.free()


static func mesh(piece: String) -> Mesh:
	if not _meshes.has(piece):
		var sheet := piece.get_base_dir()
		if not _scenes.has(sheet):
			_take(sheet, load(path_of(sheet)))
	assert(_meshes.has(piece), "no such piece in the kit: " + piece)
	return _meshes[piece]


static func piece(which: String, shadow := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = which.get_file()
	mi.mesh = mesh(which)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


static func enemy(which: String) -> Node3D:
	var sheet := "enemies/" + which
	if not _scenes.has(sheet):
		_take(sheet, load(path_of(sheet)))
	return (_scenes[sheet] as PackedScene).instantiate()
