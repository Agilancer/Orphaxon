## Shared looks: materials and simple solids made once and reused, and helpers for building models out of them.
## Everything in the game is drawn from these, so a room is a handful of things to draw (it has to run in a phone's
## browser).
class_name Art
extends RefCounted

const AMBER := Color(1.0, 0.68, 0.24)
const CYAN := Color(0.2, 0.95, 0.88)
const VIOLET := Color(0.72, 0.36, 1.0)
const RED := Color(1.0, 0.22, 0.2)
const GREEN := Color(0.45, 1.0, 0.5)

static var _mats := {}
static var _meshes := {}


## A lit material, made once per key.
static func mat(key: String, col: Color, rough := 0.6, metal := 0.0, emit := Color.BLACK, emit_e := 0.0) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if emit_e > 0.0:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_e
	_mats[key] = m
	return m


## Something that gives its own light: unlit, bright enough to bloom.
static func glow(key: String, col: Color, energy := 2.2) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(col.r * energy, col.g * energy, col.b * energy, 1.0)
	_mats[key] = m
	return m


## A lit material of its own (for a thing that flashes when struck).
static func own(col: Color, rough := 0.6, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	m.emission_enabled = true
	m.emission = Color.WHITE
	m.emission_energy_multiplier = 0.0
	return m


static func box(size: Vector3) -> BoxMesh:
	var key := "b%s" % size
	if not _meshes.has(key):
		var m := BoxMesh.new()
		m.size = size
		_meshes[key] = m
	return _meshes[key]


static func capsule(r: float, h: float) -> CapsuleMesh:
	var key := "c%.3f_%.3f" % [r, h]
	if not _meshes.has(key):
		var m := CapsuleMesh.new()
		m.radius = r
		m.height = h
		m.radial_segments = 10
		m.rings = 3
		_meshes[key] = m
	return _meshes[key]


static func sphere(r: float, seg := 14) -> SphereMesh:
	var key := "s%.3f_%d" % [r, seg]
	if not _meshes.has(key):
		var m := SphereMesh.new()
		m.radius = r
		m.height = r * 2.0
		m.radial_segments = seg
		m.rings = maxi(2, seg / 2)
		_meshes[key] = m
	return _meshes[key]


static func cyl(r_top: float, r_bot: float, h: float, seg := 12) -> CylinderMesh:
	var key := "y%.3f_%.3f_%.3f_%d" % [r_top, r_bot, h, seg]
	if not _meshes.has(key):
		var m := CylinderMesh.new()
		m.top_radius = r_top
		m.bottom_radius = r_bot
		m.height = h
		m.radial_segments = seg
		m.rings = 1
		_meshes[key] = m
	return _meshes[key]


static func torus(inner: float, outer: float) -> TorusMesh:
	var key := "t%.3f_%.3f" % [inner, outer]
	if not _meshes.has(key):
		var m := TorusMesh.new()
		m.inner_radius = inner
		m.outer_radius = outer
		m.rings = 20
		m.ring_segments = 8
		_meshes[key] = m
	return _meshes[key]


static var _soft: GradientTexture2D


## A round patch of light, bright in its middle and gone at its rim: what glows and flares are drawn with.
static func soft_tex() -> GradientTexture2D:
	if _soft == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.35, Color(1, 1, 1, 0.42))
		_soft = GradientTexture2D.new()
		_soft.gradient = g
		_soft.fill = GradientTexture2D.FILL_RADIAL
		_soft.fill_from = Vector2(0.5, 0.5)
		_soft.fill_to = Vector2(0.5, 0.0)
		_soft.width = 64
		_soft.height = 64
	return _soft


## A material of its own for a glow: a soft round patch of one colour, added to what is behind it (light on dark:
## it does not show on white) or laid over it. Its colour's alpha can be faded.
static func soft(col: Color, additive := true) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_texture = soft_tex()
	m.albedo_color = col
	keep("soft_add" if additive else "soft_mix", m)
	return m


## Holds on to the first material of a kind for as long as the game runs. Materials made alike share one compiled
## shader, and the engine throws that away when the last of them goes: without this, the first effect after a quiet
## moment would stop the game for a third of a second while it was compiled again.
static var _kept := {}
static func keep(kind: String, m: Material) -> void:
	if not _kept.has(kind):
		_kept[kind] = m


static func quad(size: Vector2) -> QuadMesh:
	var key := "q%s" % size
	if not _meshes.has(key):
		var m := QuadMesh.new()
		m.size = size
		_meshes[key] = m
	return _meshes[key]


## Adds one solid to a model.
static func part(parent: Node3D, mesh: Mesh, m: Material, pos := Vector3.ZERO, rot_deg := Vector3.ZERO, scl := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scl
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## An empty joint to hang parts from and turn.
static func joint(parent: Node3D, pos := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	parent.add_child(n)
	return n


## A burst of sparks that cleans itself up.
static func burst(parent: Node3D, at: Vector3, col: Color, count := 14, speed := 6.0, size := 0.12, life := 0.45) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = count
	p.lifetime = life
	p.direction = Vector3.UP
	p.spread = 180.0
	p.flatness = 0.85                       # a disc in the plane of play, not a ball toward the camera
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, -9.0, 0)
	p.damping_min = 2.0
	p.damping_max = 4.0
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.0
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 1.0))
	curve.add_point(Vector2(1.0, 0.0))
	p.scale_amount_curve = curve
	p.mesh = sphere(size, 6)
	p.material_override = glow("burst_%s" % col.to_html(false), col, 2.4)
	p.position = at
	p.rotation_degrees = Vector3(90, 0, 0)   # the disc of the spread stands upright
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(p)
	p.emitting = true
	p.get_tree().create_timer(life + 0.3).timeout.connect(p.queue_free)
