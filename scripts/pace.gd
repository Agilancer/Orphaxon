## In the light copy: keeps the game running evenly on whatever it runs on. The picture is drawn smaller when the frames
## come too slowly, and larger again when there is time to spare; the browser stretches it over the screen. Where that is
## not enough, the shadows and the glow go.
## It is the page's canvas that is made smaller, not the 3D picture inside it (Viewport.scaling_3d_scale): that needs a
## second picture of full size, which a phone can ill afford, and AMD's driver for Windows crashes over it every other time.
class_name Pace
extends Node

const LEAST := 440.0                  # points from the top of the screen to its foot
const FIRST := 800.0                  # what a phone is tried with
const MOST := 1080.0
const SLOW := 1.0 / 50.0              # seconds to a frame: longer than this, and the picture gets smaller
const EASY := 1.0 / 57.0

static var tall := MOST               # how many points high the picture is now
static var plain := false             # no shadows and no glow

var _most := MOST
var _sum := 0.0
var _n := 0
var _good := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_viewport().mesh_lod_threshold = 5.0                # points by which a shape may be out before a finer one is taken
	_draw_at(FIRST if TouchPad.on_phone() else MOST)
	var held := Packs.said("pace")                         # the tests hold it at one size: --pace=700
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
		_most = maxf(LEAST, tall - 40.0)                   # it has been shown not to keep up with this one
		if tall > LEAST:
			_draw_at(maxf(LEAST, tall * clampf(sqrt(SLOW / each), 0.7, 0.94)))
		elif not plain:
			_plain()
	elif each < EASY:
		_good += 1.5
		if _good > 9.0 and tall < _most - 20.0:
			_good = 0.0
			_draw_at(minf(_most, tall + 80.0))


## The page is told that its screen has fewer points to the inch than it has; the engine makes its canvas accordingly.
func _draw_at(to: float) -> void:
	tall = to
	print("PHONE drawn %d points high" % to)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("""(() => {
			const w = window;
			if (!w.orphaxonPoints) {
				const real = Object.getOwnPropertyDescriptor(w, "devicePixelRatio") ?? Object.getOwnPropertyDescriptor(Window.prototype, "devicePixelRatio");
				Object.defineProperty(w, "devicePixelRatio", { configurable: true, get: () => Math.min(real.get.call(w), w.orphaxonPoints / Math.min(w.innerWidth, w.innerHeight)) });
			}
			w.orphaxonPoints = %f;
		})()""" % to, true)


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
