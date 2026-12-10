## The title screen, and what the game opens on: the logo on the dark while the kit's pictures come in (they are large),
## and then, behind it, the hero beside his ship at Selkirk, under the planet. What is behind the logo is the game itself.
class_name Title
extends Node3D

const LOGO := preload("res://assets/ui/logo.png")
const DARK := Color(0.012, 0.011, 0.014)          # the same dark as the loading picture (splash.png) and the game's pages
const GOLD := Color(1.0, 0.8, 0.46)
const CORE := Vector2(0.657, 0.489)               # where the light at the heart of the X is, as a part of the logo
const NEAR := Vector3(-0.6, 1.75, -2.4)           # the title's camera, from the game's own: closer to him and to the ship
const OPEN := 1.8                                 # seconds in which the place comes up out of the dark
const LEAVE := 0.7                                # seconds from the title to the game

var game: World
var cam: Camera3D
var started := false
var ready_ := false                               # everything is here, and a key will start it
var _sheets := []
var _t := 0.0                                     # seconds since it was ready
var _all := 0.0
var _gone := 0.0
var _got := 0.0
var _saved := false
var _choice := 0                                  # 0 go on from where he saved, 1 from the beginning
var _ui: Control
var _cover: ColorRect
var _shade: TextureRect
var _logo: TextureRect
var _glow: TextureRect
var _line: ColorRect
var _prompts: Array[Label] = []


func _ready() -> void:
	Packs.noise()
	if Packs.light():
		get_tree().root.add_child.call_deferred(Pace.new())
	process_priority = 10                             # after the game has placed its camera, which this one goes by
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	_ui = Control.new()
	_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_ui)
	_cover = ColorRect.new()
	_cover.color = DARK
	_cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_cover)
	# the sky behind the logo is darkened from the top down, and left as it is around him
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.36, 0.56, 0.80, 0.97])
	g.colors = PackedColorArray([Color(DARK, 0.80), Color(DARK, 0.50), Color(DARK, 0.0), Color(DARK, 0.0), Color(DARK, 0.88)])
	_shade = _picture(_gradient(g, Vector2(0.0, 0.0), Vector2(0.0, 1.0), GradientTexture2D.FILL_LINEAR))
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_logo = _picture(LOGO)
	_logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# the light at the heart of the X swells and sinks
	var gg := Gradient.new()
	gg.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
	gg.colors = PackedColorArray([Color(1.0, 0.75, 0.35, 0.75), Color(1.0, 0.55, 0.15, 0.25), Color(1.0, 0.4, 0.1, 0.0)])
	_glow = _picture(_gradient(gg, Vector2(0.5, 0.5), Vector2(0.5, 0.0), GradientTexture2D.FILL_RADIAL))
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = add
	_line = ColorRect.new()
	_line.color = Color(GOLD, 0.6)
	_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_line)
	for i in 2:
		var l := Label.new()
		l.add_theme_font_override("font", Hud.spaced("small", 8))
		l.add_theme_color_override("font_color", GOLD)
		l.add_theme_color_override("font_outline_color", Color(DARK, 0.9))
		l.add_theme_constant_override("outline_size", 12)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ui.add_child(l)
		_prompts.append(l)
	_saved = World.has_save()
	_ui.resized.connect(_layout)
	_layout()
	_look()
	_load()


## Everything the rooms are made of, then the rooms, a frame between them so that the logo keeps moving.
func _load() -> void:
	await Packs.fetch("top", self)
	_sheets = World.sheets()
	Kit.ask(_sheets)
	while _got < 1.0:
		_got = Kit.arrived(_sheets)
		await get_tree().process_frame
	var g := (load("res://scenes/main.tscn") as PackedScene).instantiate() as World
	g.playing = false
	for id: String in World.AREAS["top"]:
		g.build(id)
		await get_tree().process_frame
	add_child(g)
	g.hud.show_play(false)
	await g.warm()
	cam = Camera3D.new()
	cam.near = g.cam.near
	cam.far = g.cam.far
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(cam)
	game = g
	_place_cam()
	cam.make_current()
	for i in 4:                                       # the first pictures of a place take long to draw: not in sight
		await get_tree().process_frame
	ready_ = true
	if Packs.light():
		print("PHONE ready after %d s" % (Time.get_ticks_msec() / 1000))


func _gradient(g: Gradient, from: Vector2, to: Vector2, fill: GradientTexture2D.Fill) -> GradientTexture2D:
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = fill
	t.fill_from = from
	t.fill_to = to
	t.width = 8 if fill == GradientTexture2D.FILL_LINEAR else 256
	t.height = 256
	return t


func _picture(tex: Texture2D) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(r)
	return r


## The logo's place. splash.png has it in this same place on a 16:9 screen, so that it stays put as the game opens.
static func logo_rect(screen: Vector2) -> Rect2:
	var w := minf(screen.x * 0.88, screen.y * 1.36)
	var sz := Vector2(w, w * LOGO.get_height() / LOGO.get_width())
	return Rect2(Vector2(screen.x * 0.5, screen.y * 0.3) - sz * 0.5, sz)


func _layout() -> void:
	var r := logo_rect(_ui.size)
	_logo.position = r.position
	_logo.size = r.size
	_logo.pivot_offset = r.size * 0.5
	var gs := Vector2.ONE * r.size.y * 1.1
	_glow.size = gs
	_glow.pivot_offset = gs * 0.5
	_glow.position = r.position + r.size * CORE - gs * 0.5
	var size_ := int(Hud.sz(34) * maxf(1.0, _ui.size.y / 1800.0))
	var y := _ui.size.y * (0.925 if _ui.size.x > _ui.size.y else 0.95)
	for i in 2:
		_prompts[i].add_theme_font_size_override("font_size", size_)
		_prompts[i].size = Vector2(_ui.size.x, 56.0)
		_prompts[i].position = Vector2(0.0, y - 28.0 + (float(i) - 0.5) * 58.0 * (1.0 if _saved else 0.0))


func _input(e: InputEvent) -> void:
	if started or not ready_ or _t < 0.6:
		return
	var key: bool = e is InputEventKey and e.pressed and not e.echo
	var button: bool = e is InputEventJoypadButton and e.pressed
	var point: bool = (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed)
	if _saved:
		if e.is_action_pressed("move_up") or e.is_action_pressed("move_down"):
			_choice = 1 - _choice
			get_viewport().set_input_as_handled()
			return
		if e is InputEventMouseMotion:
			_choice = 1 if e.position.y > _prompts[1].position.y else 0
			return
		if point:
			_choice = 1 if e.position.y > _prompts[1].position.y else 0
	if key or button or point:
		started = true
		Packs.no_note()
		get_viewport().set_input_as_handled()


func _place_cam() -> void:
	var sway := Vector3(sin(_t * 0.23) * 0.35, sin(_t * 0.31) * 0.1, 0.0)
	var at := game.cam.global_position + NEAR + Vector3(0.0, 0.0, 1.6) * (1.0 - smoothstep(0.0, 9.0, _t)) - Vector3(0, 0, 1.2) * smoothstep(0.0, 1.0, _gone)
	# on a screen held upright the picture is narrow: it moves over so that he is all in it
	var vs := get_viewport().get_visible_rect().size
	var half_w := at.z * tan(deg_to_rad(World.LENS * 0.5)) * vs.x / maxf(1.0, vs.y)
	at.x = maxf(minf(at.x, game.player.global_position.x + maxf(0.0, half_w - 1.3)), game.player.global_position.x - maxf(0.0, half_w - 1.3))
	cam.global_position = at + sway
	cam.set_frustum(game.cam.size, game.cam.frustum_offset, cam.near, cam.far)


func _process(delta: float) -> void:
	_all += delta
	if ready_:
		_t += delta
	if started:
		_gone = minf(1.0, _gone + delta / LEAVE)
	if game != null and cam != null:
		_place_cam()
	_look()
	if _gone >= 1.0:
		set_process(false)
		set_process_input(false)
		game.cam.make_current()
		cam.queue_free()
		if Packs.said("window") == "":
			Packs.whole_screen()
		var to := Packs.said("at")
		if to != "":
			game.visit(to)
		else:
			game.begin(not _saved or _choice == 1)
		_ui.get_parent().queue_free()


func _look() -> void:
	_cover.modulate.a = maxf(1.0 - smoothstep(0.1, OPEN, _t), smoothstep(0.1, 1.0, _gone))
	var up := 1.0 - smoothstep(0.0, 0.8, _gone)
	_shade.modulate.a = up
	_logo.modulate.a = up
	_logo.scale = Vector2.ONE * (1.0 + 0.04 * smoothstep(0.0, 1.0, _gone))
	_glow.modulate.a = up * smoothstep(0.0, 1.2, _all) * (0.55 + 0.35 * sin(_all * 2.1))
	var s := _ui.size
	_line.size = Vector2(s.x * 0.22 * (Packs.part * 0.75 if Packs.part < 1.0 else lerpf(0.75 if Packs.light() else 0.0, 1.0, _got)), 2.0)
	_line.position = Vector2(s.x * 0.39, s.y * 0.9)
	_line.modulate.a = 1.0 - smoothstep(0.0, 0.6, _t)
	var on := (1.0 - smoothstep(0.0, 0.4, _gone)) * smoothstep(OPEN, OPEN + 0.5, _t)
	if _saved:
		_prompts[0].text = "CONTINUE"
		_prompts[1].text = "FROM THE BEGINNING"
		for i in 2:
			_prompts[i].modulate.a = on * (0.8 + 0.2 * sin(_all * 3.2) if i == _choice else 0.38)
	else:
		_prompts[0].text = _how()
		_prompts[0].modulate.a = on * (0.72 + 0.28 * sin(_all * 3.2))
		_prompts[1].text = ""


func _how() -> String:
	if TouchPad.on_phone() or TouchPad.forced:
		return "TAP TO START"
	if TouchPad.active or TouchPad.on_phone():
		return "TAP TO BEGIN"
	return "PRESS ANY BUTTON" if not Input.get_connected_joypads().is_empty() else "PRESS ANY KEY"
