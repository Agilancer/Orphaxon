## What is on the glass: his energy, the little map, the words of the place as he passes them, a page when he stops to
## read one, the whole map, and the dark between rooms.
class_name Hud
extends CanvasLayer

const INK := Color(0.93, 0.90, 0.84)
const DIM := Color(0.62, 0.60, 0.56)
const AMBER := Color(1.0, 0.78, 0.42)
const COLD := Color(0.45, 0.85, 1.0)
const DARK := Color(0.012, 0.011, 0.014)
const ROOM_COL := Color(0.10, 0.34, 0.44)
const HERE_COL := Color(0.20, 0.55, 0.66)

signal closed

var world: World
var page_up := false
var map_up := false
var _root: Control
var _bar: Control
var _mini: Control
var _black: ColorRect
var _say: Label
var _hint: Label
var _page: Control
var _page_bg: ColorRect
var _head: Label
var _text: RichTextLabel
var _pic: TextureRect
var _foot: Label
var _map: Control
var _queue: PackedStringArray = []
var _say_t := 0.0
var _hint_t := 0.0
var _hint_key := ""
var _pages: PackedStringArray = []
var _page_id := ""
var _rest := ""                     # of a page too long for a phone, what comes after it is turned
var _hurt := 0.0
var _hurt_rect: TextureRect              # red at the edges of the picture, and none over him
var _shown := 99.0
var _maps := {}                       # room -> its picture for the map
var _boss: Boss
var _boss_bar: Control
var _boss_hp := 0.0
var _boss_in := 0.0
var _line: ColorRect                  # how much of the next area is here, on the dark
var _got: Control                     # the card for something new: it, turning, and what it is
var _stand: SubViewport
var _turning: Node3D
var _got_name: Label
var _got_tag: Label
var _got_how: Label
var _got_t := 0.0
var _got_rule: ColorRect

static var _fonts := {}


static func font(kind: String) -> Font:
	if not _fonts.has(kind):
		var f := SystemFont.new()
		match kind:
			"type": f.font_names = PackedStringArray(["Cambria", "Georgia", "Times New Roman", "serif"])
			"hand": f.font_names = PackedStringArray(["Segoe Print", "Bradley Hand", "Noteworthy", "cursive"])
			"small": f.font_names = PackedStringArray(["Bahnschrift", "DIN Alternate", "Roboto Condensed", "sans-serif"])
		f.multichannel_signed_distance_field = false
		f.generate_mipmaps = true
		_fonts[kind] = f
	return _fonts[kind]


static func spaced(kind: String, by: int) -> FontVariation:
	var v := FontVariation.new()
	v.base_font = font(kind)
	v.spacing_glyph = by
	return v


func _init(w: World) -> void:
	world = w
	layer = 15
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	g.colors = PackedColorArray([Color(0.7, 0.05, 0.04, 0.0), Color(0.7, 0.05, 0.04, 0.0), Color(0.7, 0.05, 0.04, 1.0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.08, 1.08)
	_hurt_rect = TextureRect.new()
	_hurt_rect.texture = t
	_hurt_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_hurt_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hurt_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hurt_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hurt_rect.modulate.a = 0.0
	_root.add_child(_hurt_rect)
	_bar = Control.new()
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.draw.connect(_draw_bar)
	_root.add_child(_bar)
	_mini = Control.new()
	_mini.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mini.clip_contents = true
	_mini.draw.connect(_draw_mini)
	_root.add_child(_mini)
	_say = _label("type", 34, INK)
	_say.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint = _label("small", 24, AMBER)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_bar = Control.new()
	_boss_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_bar.draw.connect(_draw_boss)
	_root.add_child(_boss_bar)
	_black = _rect(DARK, _root)
	_black.modulate.a = 0.0
	_line = ColorRect.new()
	_line.color = Color(AMBER, 0.6)
	_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_line.visible = false
	_root.add_child(_line)
	_make_got()
	# a page
	_page = Control.new()
	_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_page.visible = false
	_root.add_child(_page)
	_page_bg = _rect(Color(DARK, 0.9), _page)
	_pic = TextureRect.new()
	_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_page.add_child(_pic)
	_head = _label("small", 22, AMBER, _page)
	_head.add_theme_font_override("font", spaced("small", 3))
	_text = RichTextLabel.new()
	_text.bbcode_enabled = true
	_text.scroll_active = false
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text.add_theme_color_override("default_color", INK)
	_text.add_theme_constant_override("line_separation", 9)
	_page.add_child(_text)
	_foot = _label("small", 20, DIM, _page)
	_foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# the whole map
	_map = Control.new()
	_map.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map.visible = false
	_map.draw.connect(_draw_map)
	_root.add_child(_map)
	_root.resized.connect(_layout)
	_layout()
	show_play(false)


func _rect(col: Color, to: Control) -> ColorRect:
	var r := ColorRect.new()
	r.color = col
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	to.add_child(r)
	return r


## How high a line of text is to be: on a phone nothing is smaller than it can be read in the hand.
static func sz(size: int) -> int:
	return maxi(31, roundi(size * 1.25)) if TouchPad.on_phone() and size < 50 else size


func _label(kind: String, size: int, col: Color, to: Control = null) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", font(kind))
	l.add_theme_font_size_override("font_size", sz(size))
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(DARK, 0.92))
	l.add_theme_constant_override("outline_size", 10)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(_root if to == null else to).add_child(l)
	return l


func _layout() -> void:
	var s := _root.size
	_bar.position = Vector2(48, 40)
	_bar.size = Vector2(560, 90)
	_mini.size = Vector2(260, 150)
	_mini.position = Vector2(s.x - 260 - 44, 36)
	_say.size = Vector2(s.x * 0.8, 110)
	_say.position = Vector2(s.x * 0.1, s.y - 190)
	_say.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	if TouchPad.on_phone():                                # below are his thumbs
		_say.position.y = 44.0
		_say.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		_say.autowrap_mode = TextServer.AUTOWRAP_WORD      # between his strength and the map
		_say.size.x = minf(s.x - 2.0 * 480.0, 1440.0)
		_say.position.x = (s.x - _say.size.x) * 0.5
	_hint.size = Vector2(s.x, 40)
	_hint.position = Vector2(0, s.y - 64)
	_boss_bar.size = Vector2(minf(760.0, s.x - 2.0 * 740.0 if TouchPad.on_phone() else s.x * 0.5), 60)
	_boss_bar.position = Vector2((s.x - _boss_bar.size.x) * 0.5, s.y - 92)
	_foot.size = Vector2(s.x, 40)
	_foot.position = Vector2(0, s.y - 78)


func show_play(on: bool) -> void:
	_bar.visible = on
	_mini.visible = on
	_say.visible = on
	_hint.visible = on
	_boss_bar.visible = on


# --- words -----------------------------------------------------------------------------------------------------------

func say(which: String) -> void:
	_say.add_theme_font_override("font", font("hand" if which.begins_with("place") else "type"))
	_queue.append_array(Story.pieces(which))


func speaking() -> bool:
	return not _queue.is_empty() or _say_t > 0.0


func hush() -> void:
	_queue.clear()
	_say_t = 0.0
	_say.text = ""


const USES := {"read": "READ", "save": "SAVE", "map": "TAKE THE MAP", "booth": "STEP IN", "end": "GO ON", "lift": "RIDE", "take": "TAKE"}


func _use_key() -> String:
	if TouchPad.active:
		return "TAP"
	return "E" if Input.get_connected_joypads().is_empty() else "Y"


const NOTHING := "AN ORDINARY SHOT DOES NOTHING TO IT"


## What there is to use where he stands ("" if nothing).
func use_here() -> String:
	return USES.get(_hint_key, "") if _hint_t > 0.0 else ""


func hint(what: String, seconds := 1.6) -> void:
	_hint_key = what
	_hint_t = seconds


func _hint_text() -> String:
	if TouchPad.active and USES.has(_hint_key):
		return ""                           # the touch pad has a button that says it
	match _hint_key:
		"read", "save", "map", "booth", "end", "lift", "take": return "%s   %s" % [_use_key(), USES[_hint_key]]
		"saved": return "SAVED"
		"mapped": return "MAP OF THE SITE"
		"locked", "locked_red": return "IT NEEDS A CHARGED SHOT" if world.player.can_charge else NOTHING
		"locked_missile": return "IT NEEDS A MISSILE" if world.player.missiles_most > 0 else NOTHING
		"locked_three", "locked_ice", "locked_plasma", "locked_wave":
			var k := _hint_key.substr(7)
			return "IT NEEDS THE %s" % Beam.NAMES[Beam.key_of(k)] if world.player.gear.has(k) else NOTHING
		"shut": return "IT WILL NOT OPEN"
		"out": return "NO MISSILES LEFT"
		"more": return "FIVE MORE MISSILES"
		"charge": return "HOLD %s, THEN LET GO" % ("SHOOT" if TouchPad.active else "THE FIRE BUTTON")
		"tank": return "ENERGY TANK"
	return ""


## Opens a page, or several one after another. The game waits until the last is closed.
func read(ids: PackedStringArray, black := false) -> void:
	_rest = ""
	_pages = ids.duplicate()
	_page_bg.color = Color(DARK, 1.0 if black else 0.9)
	page_up = true
	get_tree().paused = true
	_turn()


## How it is used, in one line.
func _how(what: String) -> String:
	var pad := not Input.get_connected_joypads().is_empty()
	var touch := TouchPad.active
	var key: String = {"dash": "DASH" if touch else ("B" if pad else "SHIFT"), "missiles": "MISSILE" if touch else ("LB" if pad else "V")}.get(what, "")
	var t := Story.body("how_" + what)
	if t.contains("%s"):
		t = t % key
	if Beam.key_of(what) > 0:
		t += "
" + (Story.body("how_heads_touch") if touch else Story.body("how_heads") % ("RT" if pad else "Q"))
	return t


func _make_got() -> void:
	_got = Control.new()
	_got.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_got.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_got.visible = false
	_root.add_child(_got)
	_rect(Color(DARK, 0.88), _got)
	_stand = SubViewport.new()
	_stand.size = Vector2i(900, 900)
	_stand.own_world_3d = true
	_stand.transparent_bg = true
	_stand.msaa_3d = Viewport.MSAA_4X
	_stand.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_stand)
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0, 0, 0, 0)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.45, 0.50, 0.60)
	e.ambient_light_energy = 0.5
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = e
	_stand.add_child(we)
	for l: Array in [[Vector3(-30, -35, 0), Color(1.0, 0.92, 0.8), 1.7], [Vector3(-20, 145, 0), Color(0.6, 0.8, 1.0), 2.2], [Vector3(25, 60, 0), Color(1.0, 0.7, 0.5), 0.5]]:
		var d := DirectionalLight3D.new()
		d.rotation_degrees = l[0]
		d.light_color = l[1]
		d.light_energy = l[2]
		_stand.add_child(d)
	var c := Camera3D.new()
	c.fov = 24.0
	c.position = Vector3(0, 0.12, 3.1)
	c.rotation_degrees.x = -2.2
	_stand.add_child(c)
	_turning = Node3D.new()
	_stand.add_child(_turning)
	var pic := TextureRect.new()
	pic.name = "Pic"
	pic.texture = _stand.get_texture()
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_got.add_child(pic)
	_got_name = _label("small", 62, INK, _got)
	_got_name.add_theme_font_override("font", spaced("small", 6))
	_got_rule = ColorRect.new()
	_got_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_got.add_child(_got_rule)
	_got_tag = _label("type", 29, Color(INK, 0.88), _got)
	_got_tag.add_theme_constant_override("line_spacing", 9)
	_got_tag.autowrap_mode = TextServer.AUTOWRAP_WORD
	_got_how = _label("small", 24, AMBER, _got)
	_got_how.autowrap_mode = TextServer.AUTOWRAP_WORD


## Something new to wear, or a new head for the cannon: the game waits while he looks at it.
func got(what: String) -> void:
	_rest = ""
	_pages = []
	page_up = true
	get_tree().paused = true
	for c in _turning.get_children():
		c.queue_free()
	var pieces: Array = ["upgrades_worn/boot", "upgrades_worn/boot_b"] if what == "boots" else [Thing.Pickup.PIECES[what][0]]
	var tall := 0.0
	for i in pieces.size():
		var m := Kit.piece(pieces[i], false)
		var b := m.mesh.get_aabb()
		tall = maxf(tall, b.size.y)
		m.position = -b.get_center() + Vector3((i - 0.5) * 0.28 if pieces.size() > 1 else 0.0, 0, 0)
		_turning.add_child(m)
	_turning.scale = Vector3.ONE * (1.0 / tall)
	_turning.rotation = Vector3(0.12, -0.5, 0.0)
	_stand.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var k := Beam.key_of(what)
	var col: Color = Beam.look(k).glow if k > 0 else AMBER
	var s := _root.size
	var upright := s.x < s.y
	var side := minf(s.y * 0.62, s.x * (0.8 if upright else 0.36))
	var pic := _got.get_node("Pic") as TextureRect
	pic.size = Vector2(side, side)
	pic.position = Vector2((s.x - side) * 0.5, s.y * 0.10) if upright else Vector2(s.x * 0.30 - side * 0.5, (s.y - side) * 0.46)
	var x := s.x * (0.1 if upright else 0.49)
	var wide := s.x * 0.8 if upright else minf(760.0, s.x * 0.44)
	var y := s.y * (0.56 if upright else 0.30)
	_got_name.text = Story.head("got_" + what)
	_got_name.add_theme_color_override("font_color", col.lerp(Color.WHITE, 0.35))
	_got_name.position = Vector2(x, y)
	_got_name.size = Vector2(wide, 70)
	_got_rule.color = Color(col, 0.75)
	_got_rule.position = Vector2(x + 2, y + 88)
	_got_rule.size = Vector2(0, 3)
	_got_tag.text = Story.body("got_" + what)
	_got_tag.position = Vector2(x + 2, y + 112)
	_got_tag.size = Vector2(wide, 10)
	_got_how.text = _how(what)
	_got_how.size = Vector2(wide, 30)
	_got_how.position = Vector2(x + 2, y + 112 + _got_tag.get_minimum_size().y + 34)
	_got.visible = true
	_got_t = 0.0
	_got.modulate.a = 0.0
	_page.modulate.a = 0.0
	_page.visible = false
	var tw := create_tween()
	tw.tween_property(_got, "modulate:a", 1.0, 0.22)
	tw.parallel().tween_property(_got_rule, "size:x", wide * 0.94, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	await get_tree().process_frame
	_got_how.position.y = y + 112 + _got_tag.get_minimum_size().y + 34


# --- what is to be fought ------------------------------------------------------------------------------------------------

func boss(b: Boss) -> void:
	if b != null:
		_boss_in = 0.0
		_boss_hp = 0.0
	_boss = b


func _draw_boss() -> void:
	if _boss == null or not is_instance_valid(_boss):
		return
	var w := _boss_bar.size.x * smoothstep(0.0, 0.9, _boss_in)
	var x := (_boss_bar.size.x - w) * 0.5
	var f := spaced("small", 7)
	var n := Story.body(_boss.notice)
	_boss_bar.draw_string_outline(f, Vector2(0, 26), n, HORIZONTAL_ALIGNMENT_CENTER, _boss_bar.size.x, sz(25), 10, Color(DARK, 0.9 * _boss_in))
	_boss_bar.draw_string(f, Vector2(0, 26), n, HORIZONTAL_ALIGNMENT_CENTER, _boss_bar.size.x, sz(25), Color(INK, _boss_in))
	_boss_bar.draw_rect(Rect2(x - 2, 40, w + 4, 10), Color(DARK, 0.8))
	_boss_bar.draw_rect(Rect2(x, 42, w, 6), Color(0.25, 0.08, 0.06))
	_boss_bar.draw_rect(Rect2(x, 42, w * clampf(_boss_hp, 0.0, 1.0), 6), Color(0.90, 0.30, 0.18))


## Between one area and the next, on the dark: a thin line, as long as what has come in.
func going(on: bool) -> void:
	_line.visible = on
	_line.size = Vector2.ZERO


func forget_maps() -> void:
	_maps.clear()


## A few words on the dark.
func card(words: String) -> void:
	_rest = ""
	_pages = []
	page_up = true
	get_tree().paused = true
	_page.visible = true
	_page.modulate.a = 1.0
	_page_bg.color = DARK
	_pic.visible = false
	_foot.text = ""
	_head.text = ""
	_text.visible = true
	_text.add_theme_font_override("normal_font", font("type"))
	_text.add_theme_font_size_override("normal_font_size", sz(44))
	_text.size = Vector2(_root.size.x, 80)
	_text.position = Vector2(0, _root.size.y * 0.44)
	_text.text = "[center]%s[/center]" % words


const GAP := "\n\n"                                      # between two paragraphs


func _turn() -> void:
	var more := _rest                                      # what did not go on a phone's page the first time
	_rest = ""
	if more == "" and _pages.is_empty():
		page_up = false
		_page.visible = false
		_got.visible = false
		_stand.render_target_update_mode = SubViewport.UPDATE_DISABLED
		get_tree().paused = false
		if world.playing:
			world.playing = false
			world.deaf = 0.18
		closed.emit()
		return
	_page.modulate.a = 0.0
	if more == "":
		_page_id = _pages[0]
		_pages.remove_at(0)
	var id := _page_id
	world.state.read[id] = true
	var s := _root.size
	var hand: bool = id in ["place_58", "place_61", "place_80", "far_side", "letter_1", "letter_2", "letter_3", "parcel", "bunk"]
	var pic := "res://assets/paint/%s.png" % id
	_page.visible = true
	_head.text = Story.head(id)
	var big := sz(34 if hand else 33)
	var wide := minf(980.0 * big / 33.0, s.x * 0.62)
	var painted := hand and ResourceLoader.exists(pic) and id == "far_side"
	_pic.visible = painted
	_text.visible = not painted
	if painted:
		_pic.texture = load(pic)
		_pic.modulate = Color(0.86, 0.85, 0.80)
		_pic.size = Vector2(wide * 1.15, s.y * 0.62)
		_pic.position = Vector2((s.x - wide * 1.15) * 0.5, s.y * 0.2)
		_head.position = Vector2((s.x - wide) * 0.5, s.y * 0.2 - 60)
	else:
		_text.add_theme_font_override("normal_font", font("hand" if hand else "type"))
		_text.add_theme_font_size_override("normal_font_size", big)
		var words := more if more != "" else Story.marked(id)
		_text.text = words
		_text.size = Vector2(wide, 10)
		_text.position = Vector2((s.x - wide) * 0.5, 0)
		_text.fit_content = true
		await get_tree().process_frame
		var h := float(_text.get_content_height())
		while h > s.y - 230.0 and TouchPad.on_phone() and words.contains(GAP):      # turned over at a paragraph
			var cut := words.rfind(GAP)
			_rest = words.substr(cut + 2) + (GAP + _rest if _rest != "" else "")
			words = words.left(cut)
			_text.text = words
			await get_tree().process_frame
			h = float(_text.get_content_height())
		_text.position.y = maxf(120.0, (s.y - h) * 0.46)
		_head.position = Vector2(_text.position.x, _text.position.y - 62)
	_head.size = Vector2(wide, 30)
	_foot.text = _use_key()
	var tw := create_tween()
	tw.tween_property(_page, "modulate:a", 1.0, 0.25)


func _unhandled_input(e: InputEvent) -> void:
	if page_up and _got.visible:
		# it does not have to be put away: whatever he does next does that
		if _got_t > 0.9 and e.is_pressed() and not e.is_echo() and not e is InputEventMouseMotion:
			if not e.is_action("map"):
				get_viewport().set_input_as_handled()
			_turn()
	elif page_up and _page.modulate.a > 0.8:
		if e.is_action_pressed("use") or e.is_action_pressed("jump") or e.is_action_pressed("shoot") \
				or (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed):
			get_viewport().set_input_as_handled()
			_turn()
	elif map_up:
		if e.is_action_pressed("map") or e.is_action_pressed("use") or e.is_action_pressed("jump") \
				or (e is InputEventScreenTouch and e.pressed):
			get_viewport().set_input_as_handled()
			map_up = false
			_map.visible = false
			get_tree().paused = false
	elif e.is_action_pressed("map") and world.playing:
		get_viewport().set_input_as_handled()
		map_up = true
		_map.visible = true
		_map.queue_redraw()
		get_tree().paused = true


# --- the dark between rooms ------------------------------------------------------------------------------------------

func black(a: float) -> void:
	_black.modulate.a = a


func fade(to: float, seconds: float) -> void:
	var tw := create_tween()
	tw.tween_property(_black, "modulate:a", to, seconds)
	await tw.finished


func hurt() -> void:
	_hurt = 1.0


# --- his energy, and the map ----------------------------------------------------------------------------------------

func _process(delta: float) -> void:
	if not get_tree().paused:
		if _say_t > 0.0:
			_say_t -= delta
			if _say_t <= 0.0:
				_say.text = ""
		elif not _queue.is_empty():
			_say.text = _queue[0]
			_say_t = 1.5 + _queue[0].length() * 0.048
			_queue.remove_at(0)
		_hint_t -= delta
	_say.modulate.a = clampf(_say_t / 0.3, 0.0, 1.0)
	if not TouchPad.on_phone():
		_say.position.y = _root.size.y - 190.0 - 70.0 * smoothstep(0.0, 1.0, _boss_in)         # clear of the name of what he fights
	_hint.text = _hint_text() if _hint_t > 0.0 else ""
	_hurt = maxf(0.0, _hurt - delta * 2.5)
	_hurt_rect.modulate.a = _hurt * 0.7
	_shown = move_toward(_shown, float(world.state.energy), delta * 70.0)
	_bar.queue_redraw()
	_mini.queue_redraw()
	if _boss != null and is_instance_valid(_boss):
		_boss_in = minf(1.0, _boss_in + delta * 1.1)
		_boss_hp = move_toward(_boss_hp, _boss.hp / _boss.most, delta * 0.9)
	_boss_bar.queue_redraw()
	_hint.position.y = _root.size.y - (128 if _boss != null else 64)
	if _got.visible and page_up:
		_turning.rotation.y += delta * 0.55
		_got_t += delta
		if _got_t > 9.0:
			_turn()
	if _line.visible:
		var k := Packs.part * 0.75 if Packs.part < 1.0 else Kit.arrived(World.sheets_now)
		_line.size = Vector2(_root.size.x * 0.22 * k, 2.0)
		_line.position = Vector2(_root.size.x * 0.39, _root.size.y * 0.9)
	if map_up:
		_map.queue_redraw()


func _draw_bar() -> void:
	var e := int(ceilf(_shown))
	var tanks: int = world.state.tanks
	var low := e < 30
	var f := font("small")
	var col := Color(1.0, 0.42, 0.32) if low else INK
	for i in tanks:
		var full := (i + 1) * 100 <= e
		_bar.draw_rect(Rect2(86 + i * 26, 2, 20, 9), AMBER if full else Color(0.2, 0.19, 0.17))
	var n := "%02d" % (e % 100 if e < tanks * 100 + 100 else 99)
	_bar.draw_string_outline(f, Vector2(0, 52), n, HORIZONTAL_ALIGNMENT_LEFT, -1, 56, 10, Color(DARK, 0.9))
	_bar.draw_string(f, Vector2(0, 52), n, HORIZONTAL_ALIGNMENT_LEFT, -1, 56, col)
	_bar.draw_rect(Rect2(86, 20, 300, 26), Color(DARK, 0.75))
	_bar.draw_rect(Rect2(88, 22, 296.0 * (e % 100) / 99.0, 22), Color(0.86, 0.26, 0.18) if low else Color(0.88, 0.80, 0.62))
	_bar.draw_rect(Rect2(86, 20, 300, 26), Color(INK, 0.5), false, 1.5)
	if world.player != null and world.player.can_charge:
		var k := clampf(world.player.charge / Player.CHARGE, 0.0, 1.0)
		_bar.draw_rect(Rect2(86, 50, 300.0 * k, 4), Beam.look(world.player.beam).glow)
	if world.player == null:
		return
	# the heads he has, the one that is on lit; and the missiles
	var x := 86.0
	var heads := [0]
	for k in range(1, Beam.KEYS.size()):
		if world.player.gear.has(Beam.KEYS[k]):
			heads.append(k)
	if heads.size() > 1:
		for k: int in heads:
			var c: Color = Beam.look(k).glow
			var on := k == world.player.beam
			_bar.draw_rect(Rect2(x - 1, 61, 38, 12), Color(DARK, 0.8))
			_bar.draw_rect(Rect2(x, 62, 36, 10), c if on else Color(c.r * 0.3, c.g * 0.3, c.b * 0.3))
			if on:
				_bar.draw_rect(Rect2(x - 3, 59, 42, 16), Color(INK, 0.9), false, 1.5)
			x += 46.0
		var nm: String = Beam.NAMES[world.player.beam]
		_bar.draw_string_outline(f, Vector2(86, 104), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, sz(27), 8, Color(DARK, 0.9))
		_bar.draw_string(f, Vector2(86, 104), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, sz(27), Beam.look(world.player.beam).glow)
	if world.player.missiles_most > 0:
		var m := "%02d" % world.player.missiles
		var at := Vector2(408, 46)
		var steel := Color(INK, 0.95) if world.player.missiles > 0 else Color(0.5, 0.3, 0.28)
		_bar.draw_rect(Rect2(at.x, at.y - 20, 9, 20), steel)
		_bar.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -21), at + Vector2(9, -21), at + Vector2(4.5, -30)]), Color(0.9, 0.25, 0.16))
		_bar.draw_colored_polygon(PackedVector2Array([at + Vector2(-4, 0), at + Vector2(13, 0), at + Vector2(9, -7), at + Vector2(0, -7)]), steel)
		_bar.draw_string_outline(f, at + Vector2(22, 0), m, HORIZONTAL_ALIGNMENT_LEFT, -1, sz(30), 8, Color(DARK, 0.9))
		_bar.draw_string(f, at + Vector2(22, 0), m, HORIZONTAL_ALIGNMENT_LEFT, -1, sz(30), steel)


## A room as the map draws it: its open tiles, and their edge.
func _map_of(r: Room) -> ImageTexture:
	if not _maps.has(r.id):
		var im := Image.create(r.w, r.h, false, Image.FORMAT_RGBA8)
		_maps[r.id] = {"im": im, "tex": ImageTexture.create_from_image(im), "n": -1}
	var m: Dictionary = _maps[r.id]
	var seen: Dictionary = world.state.seen.get(r.id, {})
	var whole: bool = world.state.mapped
	var n := seen.size() + (100000 if whole else 0)
	if m.n != n:
		m.n = n
		var im: Image = m.im
		for y in r.h:
			for x in r.w:
				var known: bool = seen.has(Vector2i(x / 4, y / 4))
				var col := Color(0, 0, 0, 0)
				if (known or whole) and r.grid[y][x] != 35 and r.grid[y][x] != 37 and not (r.outside and y < r.h - 16):
					var edge := false
					for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
						var k := r._kind(x + d.x, y + d.y)
						edge = edge or k == 35 or k == 37 or k == 45
					col = (Color(0.72, 0.90, 0.95) if edge else ROOM_COL) if known else (Color(0.34, 0.36, 0.38) if edge else Color(0.14, 0.15, 0.16))
				im.set_pixel(x, y, col)
		(m.tex as ImageTexture).update(im)
	return m.tex


func _draw_rooms(c: Control, middle: Vector2, k: float, whole: bool) -> void:
	# middle: the point of the place (metres, y up) that is drawn at the middle of the control
	for id: String in world.rooms:
		var r: Room = world.rooms[id]
		if not world.state.seen.has(id) and not world.state.mapped:
			continue
		var at := Vector2(r.map_at.x - middle.x, middle.y - r.map_at.y - r.h) * k + c.size * 0.5
		c.draw_texture_rect(_map_of(r), Rect2(at, Vector2(r.w, r.h) * k), false)
		for m: Dictionary in world.marks(r):
			var p := at + Vector2(m.x, r.h - m.y) * k
			if not (world.state.mapped or world.state.seen.get(id, {}).has(Vector2i(int(m.x) / 4, int(r.h - m.y) / 4))):
				continue
			match m.kind:
				"door": c.draw_rect(Rect2(p - Vector2(1, 2) * k * 0.8, Vector2(2, 4) * k * 0.8), m.col)
				_:
					if whole:
						c.draw_string(font("small"), p + Vector2(-8, 4), {"save": "S", "map": "M", "booth": "B", "ship": "L", "lift": "C"}.get(m.kind, "?"), HORIZONTAL_ALIGNMENT_LEFT, -1, 32, AMBER)
					else:
						c.draw_circle(p, 3.0, AMBER)


func _him() -> Vector2:
	var r := world.level as Room
	if r == null or world.player == null:
		return Vector2.ZERO
	return Vector2(r.map_at.x + world.player.global_position.x, r.map_at.y + world.player.global_position.y + 1.0)


func _draw_mini() -> void:
	_mini.draw_rect(Rect2(Vector2.ZERO, _mini.size), Color(DARK, 0.62))
	_draw_rooms(_mini, _him(), 3.4, false)
	var b := 0.55 + 0.45 * sin(Time.get_ticks_msec() * 0.006)
	_mini.draw_circle(_mini.size * 0.5, 5.0, Color(1.0, 0.85, 0.4, b))
	_mini.draw_rect(Rect2(Vector2.ZERO, _mini.size), Color(INK, 0.35), false, 1.5)


func _draw_map() -> void:
	_map.draw_rect(Rect2(Vector2.ZERO, _map.size), Color(DARK, 0.95))
	var box := Rect2()
	var first := true
	for id: String in world.rooms:
		if world.state.seen.has(id) or world.state.mapped:
			var r: Room = world.rooms[id]
			var b := Rect2(r.map_at, Vector2(r.w, mini(r.h, 18)))
			box = b if first else box.merge(b)
			first = false
	var k := minf(minf(_map.size.x * 0.86 / box.size.x, _map.size.y * 0.66 / box.size.y), 26.0)
	var middle := box.get_center()
	_draw_rooms(_map, middle, k, true)
	var h := _him()
	var b2 := 0.55 + 0.45 * sin(Time.get_ticks_msec() * 0.006)
	_map.draw_circle(Vector2(h.x - middle.x, middle.y - h.y) * k + _map.size * 0.5, 9.0, Color(1.0, 0.85, 0.4, b2))
	var f := spaced("small", 4)
	_map.draw_string(f, Vector2(60, 84), "SELKIRK", HORIZONTAL_ALIGNMENT_LEFT, -1, sz(34), INK)
	_map.draw_string(f, Vector2(60, 118), (world.level as Room).title.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, sz(22), AMBER)
	_map.draw_string(font("small"), Vector2(60, _map.size.y - 56), "L  LIGHTER     S  SAVE     M  MAP     B  SUIT BOOTH     C  CAGE", HORIZONTAL_ALIGNMENT_LEFT, -1, sz(28), DIM)
