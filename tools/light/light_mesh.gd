## Used by tools/phone_build.py, in the light copy only: as a sheet of the kit is imported, the pieces nobody asks for are
## left out, and what is left loses the detail that is finer than a phone shows.
@tool
extends EditorScenePostImport

const FINE := 0.06                    # as Godot reckons it, which counts the turn of the light too: no difference can be seen


func _post_import(scene: Node) -> Object:
	var used: Array = JSON.parse_string(FileAccess.get_file_as_string("res://used.json"))
	var sheet := get_source_file().get_base_dir().trim_prefix("res://assets/kit/")
	var was := 0
	var now := 0
	for mi: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		if not sheet.begins_with("enemies/") and not "%s/%s" % [sheet, mi.name] in used:
			mi.get_parent().remove_child(mi)
			mi.free()
			continue
		var to := ArrayMesh.new()
		to.resource_name = mi.mesh.resource_name
		for s in mi.mesh.get_surface_count():
			was += _corners(mi.mesh.surface_get_arrays(s)) / 3
			now += _thin(mi.mesh, s, to)
		mi.mesh = to
	print("LIGHT %s %d %d" % [sheet, was, now])
	return scene


func _corners(a: Array) -> int:
	return (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size()


func _thin(from: Mesh, s: int, to: ArrayMesh) -> int:
	var a := from.surface_get_arrays(s)
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a)
	im.generate_lods(60.0, -1.0, [])
	var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var coarser := {}
	for i in im.get_surface_lod_count(0):
		if im.get_surface_lod_size(0, i) <= FINE:
			idx = im.get_surface_lod_indices(0, i)
		else:
			coarser[im.get_surface_lod_size(0, i)] = im.get_surface_lod_indices(0, i)
	# only the points that are still used, in the order they come
	var count := (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var place := PackedInt32Array()
	place.resize(count)
	place.fill(-1)
	var keep := PackedInt32Array()
	for l: PackedInt32Array in [idx] + coarser.values():
		for v in l:
			if place[v] < 0:
				place[v] = keep.size()
				keep.append(v)
	var b := []
	b.resize(Mesh.ARRAY_MAX)
	for k in Mesh.ARRAY_MAX:
		if a[k] == null or k == Mesh.ARRAY_INDEX:
			continue
		var each: int = a[k].size() / count
		var l = a[k].duplicate()
		l.resize(keep.size() * each)
		for n in keep.size():
			for e in each:
				l[n * each + e] = a[k][keep[n] * each + e]
		b[k] = l
	b[Mesh.ARRAY_INDEX] = _moved(idx, place)
	var lods := {}
	for size: float in coarser:
		lods[size] = _moved(coarser[size], place)
	# what has bones cannot be packed: it comes out torn
	to.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b, [], lods, 0 if a[Mesh.ARRAY_BONES] else Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	to.surface_set_material(to.get_surface_count() - 1, from.surface_get_material(s))
	to.surface_set_name(to.get_surface_count() - 1, from.surface_get_name(s) if from is ArrayMesh else "")
	return idx.size() / 3


func _moved(l: PackedInt32Array, place: PackedInt32Array) -> PackedInt32Array:
	var o := l.duplicate()
	for i in o.size():
		o[i] = place[o[i]]
	return o
