## Everything drawn over the game: energy, what he carries, the map, a room's name as he enters it, the word on what
## he has just found, the keeper's bar, the title, the pause menu, and the fade between rooms. Also the touch pad.
## Nothing here draws itself again unless what it shows has changed.
class_name Hud
extends CanvasLayer

const INK := Color(0.82, 0.93, 0.95)
const DIM := Color(0.5, 0.62, 0.68)

var ui: Control
var pad: TouchPad
var _energy: Energy
var _carry: Label
var _map: MiniMap
var _room: Label
var _banner: PanelContainer
var _banner_title: Label
var _banner_text: Label
var _boss: Control
var _boss_fill: ColorRect
var _boss_of: Enemy
var _fade: ColorRect
var _title: Control
var _continue: Button
var _pause: Control
var _note: Label
var _help: Label


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	ui = Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui)

	_energy = Energy.new()
	_energy.position = Vector2(40, 34)
	_energy.size = Vector2(520, 70)
	ui.add_child(_energy)
	_carry = _label("", 20, DIM)
	_carry.position = Vector2(42, 104)
	ui.add_child(_carry)

	_map = MiniMap.new()
	_map.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_map.offset_left = -330.0
	_map.offset_right = -40.0
	_map.offset_top = 34.0
	_map.offset_bottom = 134.0
	ui.add_child(_map)

	_room = _label("", 34, INK, 8)
	_room.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_room.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_room.offset_top = 44.0
	_room.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_room.modulate.a = 0.0
	ui.add_child(_room)

	# the keeper's bar
	_boss = Control.new()
	_boss.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_boss.offset_left = -420.0
	_boss.offset_right = 420.0
	_boss.offset_top = -84.0
	_boss.offset_bottom = -54.0
	_boss.visible = false
	ui.add_child(_boss)
	var bb := ColorRect.new()
	bb.color = Color(0.02, 0.02, 0.04, 0.8)
	bb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_boss.add_child(bb)
	_boss_fill = ColorRect.new()
	_boss_fill.color = Art.VIOLET
	_boss_fill.position = Vector2(4, 4)
	_boss_fill.size = Vector2(832, 22)
	_boss.add_child(_boss_fill)
	var bl := _label("THE GANGLION", 20, INK, 6)
	bl.position = Vector2(0, -32)
	_boss.add_child(bl)

	# word of a find
	_banner = PanelContainer.new()
	_banner.add_theme_stylebox_override("panel", _box(Color(0.02, 0.04, 0.07, 0.9), Art.CYAN, 2, 26))
	_banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_banner.grow_vertical = Control.GROW_DIRECTION_BOTH
	_banner.offset_top = -250.0
	_banner.offset_bottom = -250.0
	_banner.modulate.a = 0.0
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(_banner)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	_banner.add_child(col)
	_banner_title = _label("", 40, Art.AMBER, 8)
	_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_banner_title)
	_banner_text = _label("", 24, INK)
	_banner_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner_text.custom_minimum_size = Vector2(760, 0)
	col.add_child(_banner_text)

	_note = _label("", 26, INK, 4)
	_note.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_note.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_note.offset_top = -150.0
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note.modulate.a = 0.0
	ui.add_child(_note)

	pad = TouchPad.new()
	ui.add_child(pad)

	_build_title()
	_build_pause()

	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 1)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.modulate.a = 0.0
	ui.add_child(_fade)


# ---- small makers ------------------------------------------------------------------------------------------------------

static func _label(text: String, size: int, col: Color, spacing := 0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 6)
	if spacing > 0:
		var fv := FontVariation.new()
		fv.base_font = ThemeDB.fallback_font
		fv.spacing_glyph = spacing
		l.add_theme_font_override("font", fv)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func _box(bg: Color, edge: Color, width: int, pad_px: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = edge
	s.set_border_width_all(width)
	s.set_corner_radius_all(6)
	s.set_content_margin_all(pad_px)
	return s


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(440, 76)
	b.add_theme_font_size_override("font_size", 30)
	b.add_theme_color_override("font_color", INK)
	b.add_theme_stylebox_override("normal", _box(Color(0.03, 0.06, 0.09, 0.9), Color(Art.CYAN, 0.6), 2, 10))
	b.add_theme_stylebox_override("hover", _box(Color(0.05, 0.12, 0.15, 0.95), Art.CYAN, 3, 10))
	b.add_theme_stylebox_override("pressed", _box(Color(0.08, 0.2, 0.22, 1.0), Art.AMBER, 3, 10))
	b.add_theme_stylebox_override("focus", _box(Color(0.05, 0.12, 0.15, 0.95), Art.AMBER, 3, 10))
	b.pressed.connect(func() -> void:
		Sfx.play("ui", -8.0)
		cb.call())
	return b


# ---- the title and the pause menu --------------------------------------------------------------------------------------

func _build_title() -> void:
	_title = Control.new()
	_title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(_title)
	var shade := ColorRect.new()
	shade.color = Color(0.0, 0.01, 0.02, 0.55)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title.add_child(shade)
	var col := VBoxContainer.new()
	col.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	col.grow_horizontal = Control.GROW_DIRECTION_BOTH
	col.grow_vertical = Control.GROW_DIRECTION_BOTH
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 18)
	col.offset_top = -150.0             # the words sit above the middle, clear of him standing below
	col.offset_bottom = -150.0
	_title.add_child(col)
	var name_l := _label("ORPHAXON", 150, Art.AMBER, 30)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(name_l)
	var sub := _label("The moon is dead. Its nerves are not.", 28, INK, 3)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(sub)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 40)
	col.add_child(gap)
	var row := VBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	row.add_theme_constant_override("separation", 14)
	col.add_child(row)
	_continue = _button("Continue", func() -> void: Game.inst.begin(false))
	row.add_child(_continue)
	row.add_child(_button("New Descent", func() -> void: Game.inst.begin(true)))
	_help = _label("", 20, DIM)
	_help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_help.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_help.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_help.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_help.offset_bottom = -28.0
	_title.add_child(_help)


func _build_pause() -> void:
	_pause = Control.new()
	_pause.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause.visible = false
	ui.add_child(_pause)
	var shade := ColorRect.new()
	shade.color = Color(0.0, 0.01, 0.02, 0.7)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause.add_child(shade)
	var col := VBoxContainer.new()
	col.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	col.grow_horizontal = Control.GROW_DIRECTION_BOTH
	col.grow_vertical = Control.GROW_DIRECTION_BOTH
	col.add_theme_constant_override("separation", 14)
	_pause.add_child(col)
	var h := _label("PAUSED", 60, Art.AMBER, 14)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(h)
	col.add_child(_button("Resume", func() -> void: Game.inst.set_paused(false)))
	col.add_child(_button("Back to the Last Haven", func() -> void:
		Game.inst.set_paused(false)
		Game.inst.begin(false)))
	col.add_child(_button("Quit to Title", func() -> void:
		Game.inst.set_paused(false)
		Game.inst.to_title()))


func show_title(on: bool, has_save := false) -> void:
	_title.visible = on
	_continue.visible = has_save
	_help.text = "Touch: left thumb moves and aims, right thumb jumps and shoots." if TouchPad.active else \
			"Move and aim: WASD or arrows      Jump: Space      Shoot: J or X      Dash: L or Shift      Pause: Esc\nA gamepad works too."
	for w in [_energy, _carry, _map]:
		(w as Control).visible = not on
	if on:
		var first: Button = _continue if has_save else (_continue.get_parent().get_child(1) as Button)
		first.grab_focus.call_deferred()


func show_pause(on: bool) -> void:
	_pause.visible = on
	if on:
		((_pause.get_child(1) as Control).get_child(1) as Button).grab_focus.call_deferred()


# ---- what changes as he plays ------------------------------------------------------------------------------------------

func _process(delta: float) -> void:
	var g := Game.inst
	if g == null or g.player == null:
		return
	_energy.show_value(g.player.hp, g.player.hp_max)
	var have: Array[String] = []
	for k in ["breaker", "jets", "surge"]:
		if g.state.abilities.has(k):
			have.append({"breaker": "BREAKER", "jets": "JETS", "surge": "SURGE"}[k])
	var txt := "  ·  ".join(have)
	if _carry.text != txt:
		_carry.text = txt
	_map.tick(delta)
	if _boss.visible:
		if _boss_of == null or not is_instance_valid(_boss_of) or not _boss_of.alive:
			_boss.visible = false
		else:
			_boss_fill.size.x = 832.0 * clampf(_boss_of.hp / _boss_of.hp_max, 0.0, 1.0)


func _unhandled_input(e: InputEvent) -> void:
	var g := Game.inst
	if g == null:
		return
	if e.is_action_pressed("pause") and (g.mode == Game.Mode.PLAY or g.mode == Game.Mode.PAUSED):
		g.set_paused(g.mode == Game.Mode.PLAY)
		get_viewport().set_input_as_handled()


func room_title(text: String) -> void:
	_room.text = text.to_upper()
	var tw := create_tween()
	tw.tween_property(_room, "modulate:a", 1.0, 0.25)
	tw.tween_interval(1.6)
	tw.tween_property(_room, "modulate:a", 0.0, 0.8)


func banner(title: String, text: String, hold := 4.0) -> void:
	_banner_title.text = title
	_banner_text.text = text
	_banner.reset_size()
	var tw := create_tween()
	tw.tween_property(_banner, "modulate:a", 1.0, 0.2)
	tw.tween_interval(hold)
	tw.tween_property(_banner, "modulate:a", 0.0, 0.6)


func note(text: String, hold := 2.2) -> void:
	_note.text = text
	var tw := create_tween()
	tw.tween_property(_note, "modulate:a", 1.0, 0.2)
	tw.tween_interval(hold)
	tw.tween_property(_note, "modulate:a", 0.0, 0.6)


func boss_bar(e: Enemy) -> void:
	_boss_of = e
	_boss.visible = true


## Fades the picture to black (1) or back (0) and waits for it.
func fade(to: float, sec: float) -> void:
	var tw := create_tween()
	tw.tween_property(_fade, "modulate:a", to, sec)
	await tw.finished


func map_changed() -> void:
	_map.queue_redraw()


# ---- energy ------------------------------------------------------------------------------------------------------------

class Energy extends Control:
	var _hp := -1.0
	var _max := -1.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func show_value(hp: float, hp_max: float) -> void:
		if roundf(hp) != _hp or hp_max != _max:
			_hp = roundf(hp)
			_max = hp_max
			queue_redraw()

	func _draw() -> void:
		var f := ThemeDB.fallback_font
		draw_string_outline(f, Vector2(0, 22), "ENERGY", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 6, Color(0, 0, 0, 0.85))
		draw_string(f, Vector2(0, 22), "ENERGY", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Hud.DIM)
		var num := "%d" % int(_hp)
		draw_string_outline(f, Vector2(96, 26), num, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, 6, Color(0, 0, 0, 0.85))
		draw_string(f, Vector2(96, 26), num, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Art.AMBER)
		# a cell for every 25 of capacity
		var cells := int(ceil(_max / 25.0))
		for i in cells:
			var r := Rect2(i * 42.0, 38.0, 36.0, 16.0)
			var fill := clampf((_hp - i * 25.0) / 25.0, 0.0, 1.0)
			draw_rect(r.grow(2.0), Color(0, 0, 0, 0.6))
			draw_rect(r, Color(0.08, 0.12, 0.14, 0.9))
			if fill > 0.0:
				var c := Art.AMBER if _hp > _max * 0.3 else Art.RED
				draw_rect(Rect2(r.position, Vector2(r.size.x * fill, r.size.y)), c)
			draw_rect(r, Color(Hud.INK, 0.5), false, 1.5)


# ---- the map -----------------------------------------------------------------------------------------------------------

class MiniMap extends Control:
	const CW := 34.0
	const CH := 20.0
	var _blink := 0.0
	var _on := true

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func tick(delta: float) -> void:
		_blink += delta
		var on := fmod(_blink, 0.8) < 0.5
		if on != _on:
			_on = on
			queue_redraw()

	func _draw() -> void:
		var g := Game.inst
		if g == null:
			return
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.03, 0.05, 0.6))
		draw_rect(Rect2(Vector2.ZERO, size), Color(Art.CYAN, 0.45), false, 1.5)
		var here: Vector2i = g.current_cell()
		# the view keeps his cell near the middle
		var o := size * 0.5 - Vector2((here.x + 0.5) * CW, (here.y + 0.5) * CH)
		for key in g.state.seen:
			var c := Vector2i(int(String(key).get_slice(",", 0)), int(String(key).get_slice(",", 1)))
			var r := Rect2(o + Vector2(c.x * CW, c.y * CH), Vector2(CW - 2.0, CH - 2.0))
			if r.position.x < 2.0 or r.position.y < 2.0 or r.end.x > size.x - 2.0 or r.end.y > size.y - 2.0:
				continue
			var col := Color(0.1, 0.45, 0.5, 0.9)
			if g.state.seen[key] == "haven":
				col = Color(0.2, 0.6, 0.3, 0.95)
			elif g.state.seen[key] == "ganglion":
				col = Color(0.45, 0.2, 0.6, 0.95)
			draw_rect(r, col)
			if c == here and _on:
				draw_rect(r.grow(-4.0), Art.AMBER)
