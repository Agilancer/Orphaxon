## What is painted on the place: the numbers of the line on its floors, the signs on its walls (assets/paint, made by
## tools/paint_signs.py), and the look of light in dirty air.
class_name Paint
extends RefCounted

const AT := "res://assets/paint/"
const WHITE := Color(1.0, 0.98, 0.92)

static var _mats := {}


## A picture of white paint on nothing, as a material: it takes the light of the place like what it is painted on.
static func mat(picture: String, col := WHITE) -> StandardMaterial3D:
	var key := picture + col.to_html()
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load(AT + picture + ".png")
		m.albedo_color = col
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 0.75
		m.metallic_specular = 0.3
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		m.render_priority = 0 if picture == "patch" else 1             # what is written goes over what it is written on
		_mats[key] = m
	return _mats[key]


## A number of the line as a mesh lying flat, its middle at the origin, its foot toward the camera; `tall` metres high
## and no wider than `fit`: like words on a road, drawn long because they are read from low down.
static func number_mesh(n: int, tall := 0.62, fit := INF) -> ArrayMesh:
	var s := str(n)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const CELL := 819.0 / 8192.0
	var wide := tall * 819.0 / 1280.0 * 0.80             # the figures stand closer than in the picture
	var full := tall * 819.0 / 1280.0
	var narrow := minf(1.0, fit / (wide * s.length()))
	wide *= narrow
	full *= narrow
	for i in s.length():
		var d := s.unicode_at(i) - 48
		var cx := (i - (s.length() - 1) * 0.5) * wide
		var u0 := d * CELL
		var p := [Vector3(cx - full * 0.5, 0, -tall * 0.5), Vector3(cx + full * 0.5, 0, -tall * 0.5),
			Vector3(cx + full * 0.5, 0, tall * 0.5), Vector3(cx - full * 0.5, 0, tall * 0.5)]
		var uv := [Vector2(u0, 0), Vector2(u0 + CELL, 0), Vector2(u0 + CELL, 1), Vector2(u0, 1)]
		for k in [0, 1, 2, 0, 2, 3]:
			st.set_normal(Vector3.UP)
			st.set_tangent(Plane(1, 0, 0, 1))
			st.set_uv(uv[k])
			st.add_vertex(p[k])
	return st.commit()


## A number on the floor.
static func number(n: int, at: Vector3, col := WHITE, tall := 0.62, fit := INF) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "No%d" % n
	mi.mesh = number_mesh(n, tall, fit)
	mi.material_override = mat("numbers", col)
	mi.position = at
	mi.rotation.y = sin(n * 12.9898) * 0.05              # laid down by hand, plate after plate
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## A sign, standing upright and facing the camera, `wide` metres across; `at` is its middle.
static func sign_at(picture: String, at: Vector3, wide: float, col := WHITE, flat := false, deep := 0.0) -> MeshInstance3D:
	var m := mat(picture, col)
	var sz := m.albedo_texture.get_size()
	var q := QuadMesh.new()
	q.size = Vector2(wide, deep if deep > 0.0 else wide * sz.y / sz.x)
	if flat:
		q.orientation = PlaneMesh.FACE_Y
	var mi := MeshInstance3D.new()
	mi.name = picture
	mi.mesh = q
	mi.material_override = m
	mi.position = at
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


static var _window: ShaderMaterial


## The land outside, as seen through a window (assets/paint/outside.png, taken by tools/paint_outside.gd).
static func window() -> ShaderMaterial:
	if _window == null:
		_window = ShaderMaterial.new()
		_window.shader = load("res://shaders/window.gdshader")
		if ResourceLoader.exists(AT + "outside.png"):
			_window.set_shader_parameter("view", load(AT + "outside.png"))
	return _window


static var _beam_shader: Shader


## Light seen in the air: a cone from a lamp, brightest at the lamp and at its middle, fading to nothing.
static func beam(col: Color, length: float, wide: float, strength := 1.0) -> MeshInstance3D:
	if _beam_shader == null:
		_beam_shader = load("res://shaders/beam.gdshader")
	var c := CylinderMesh.new()
	c.top_radius = 0.12
	c.bottom_radius = wide
	c.height = length
	c.radial_segments = 40
	c.rings = 1
	c.cap_top = false
	c.cap_bottom = false
	var m := ShaderMaterial.new()
	m.shader = _beam_shader
	m.set_shader_parameter("tint", col)
	m.set_shader_parameter("strength", strength)
	var mi := MeshInstance3D.new()
	mi.name = "Beam"
	mi.mesh = c
	mi.material_override = m
	mi.rotation_degrees.x = 90.0                         # its narrow end at the lamp, opening along the lamp's -z
	mi.position.z = -length * 0.5
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
