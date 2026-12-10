## In the light copy: keeps the game running evenly on whatever it runs on. The 3D picture is drawn smaller when the frames
## come too slowly, and larger again when there is time to spare; what is written on the screen stays sharp. Where that is
## not enough, the shadows and the glow go. (A phone is asked for its full size only if it can keep up with it.)
class_name Pace
extends Node

const LEAST := 0.45
const SLOW := 1.0 / 50.0              # seconds to a frame: longer than this, and the picture gets smaller
const EASY := 1.0 / 57.0

static var scale_now := 1.0
static var plain := false             # no shadows and no glow

var _most := 1.0
var _sum := 0.0
var _n := 0
var _good := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_viewport().mesh_lod_threshold = 5.0                # points by which a shape may be out before a finer one is taken
	_draw_at(0.75 if TouchPad.on_phone() else 1.0)
	var held := Packs.said("pace")                         # the tests hold it at one size: --pace=0.6
	if held != "":
		_draw_at(float(held))
		set_process(false)
		if Packs.said("plain") != "":
			_plain()
		await get_tree().create_timer(6.0).timeout
		_without(Packs.said("without").split(",", false))


func _process(delta: float) -> void:
	if delta > 0.25 or get_tree().paused:                 # something was being read in, or he is reading
		return
	_sum += delta
	_n += 1
	if _sum < 1.5:
		return
	var each := _sum / _n
	_sum = 0.0
	_n = 0
	if each > SLOW:
		_good = 0.0
		_most = maxf(LEAST, scale_now - 0.05)              # it has been shown not to keep up with this one
		if scale_now > LEAST:
			_draw_at(maxf(LEAST, scale_now * clampf(sqrt(SLOW / each), 0.7, 0.94)))
		elif not plain:
			_plain()
	elif each < EASY:
		_good += 1.5
		if _good > 9.0 and scale_now < _most - 0.02:
			_good = 0.0
			_draw_at(minf(_most, scale_now + 0.08))


func _draw_at(to: float) -> void:
	scale_now = to
	var v := get_viewport()
	v.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	v.scaling_3d_scale = to
	print("PHONE drawn at %.2f of %s" % [to, v.get_window().size])


func _plain() -> void:
	plain = true
	var w := Game.inst as World
	if w == null:
		return
	w._env.glow_enabled = false
	w._sun.shadow_enabled = false
	for r: Room in w.rooms.values():
		dim(r)


static func dim(r: Node) -> void:
	for l: Light3D in r.find_children("*", "Light3D", true, false):
		l.shadow_enabled = false


## The tests switch things off one at a time, to see what each costs.
func _without(what: PackedStringArray) -> void:
	var w := Game.inst as World
	while w == null or not w.playing:
		await get_tree().process_frame
		w = Game.inst as World
	var seen: Node = null
	while true:
		if w.level != seen and w.level != null:
			seen = w.level
			print("PHONE holds %d MB of pictures, %d MB of shapes, %d MB else" % [Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1e6,
				Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1e6, OS.get_static_memory_usage() / 1e6])
			_off(w, what)
		await get_tree().process_frame


func _off(w: World, what: PackedStringArray) -> void:
	for k in what:
		match k:
			"glow": w._env.glow_enabled = false
			"sun": w._sun.shadow_enabled = false
			"lamps":
				for r: Room in w.rooms.values():
					dim(r)
			"omni":
				for l in w.find_children("*", "OmniLight3D", true, false) + w.find_children("*", "SpotLight3D", true, false):
					l.visible = false
			"msaa": get_viewport().msaa_3d = Viewport.MSAA_DISABLED
			"lod2", "lod4", "lod8", "lod16": get_viewport().mesh_lod_threshold = float(k.substr(3))
			"haze":
				for m in w.find_children("*", "MeshInstance3D", true, false):
					if m.material_override is ShaderMaterial and m.material_override.shader.resource_path.ends_with("haze.gdshader"):
						m.visible = false
			"tone": w._env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
			"fog": w._env.fog_enabled = false
			"fill":
				w._fill.visible = false
				w._shine.visible = false
				w._rim.visible = false
			"light": get_viewport().debug_draw = Viewport.DEBUG_DRAW_UNSHADED
			"sky":
				w._env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
				w._env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
			"suns":
				for l in w.find_children("*", "DirectionalLight3D", true, false):
					l.visible = false
			"rim": w._rim.visible = false
			"aniso":
				for m in w.find_children("*", "MeshInstance3D", true, false):
					for i in m.mesh.get_surface_count() if m.mesh else 0:
						var q = m.mesh.surface_get_material(i)
						if q is BaseMaterial3D:
							q.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			"normal":
				for m in w.find_children("*", "MeshInstance3D", true, false):
					for i in m.mesh.get_surface_count() if m.mesh else 0:
						var q = m.mesh.surface_get_material(i)
						if q is BaseMaterial3D:
							q.normal_enabled = false
			"over":
				for m in w.find_children("*", "MeshInstance3D", true, false):
					if m.material_override != null or m.material_overlay != null:
						m.visible = false
			"all3d": get_viewport().disable_3d = true
			"sheets":
				for m in w.find_children("*", "MeshInstance3D", true, false):
					m.visible = false
			"hud": w.hud.visible = false
			"glass":
				for m in w.find_children("*", "ColorRect", true, false):
					m.visible = false
	print("PHONE without ", what)
