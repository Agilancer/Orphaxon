## Playing by touch. The left thumb gets a stick that appears where it lands (pushed past a third of its reach it
## runs him; pushed up it aims up, down it ducks or aims down). The right thumb gets Jump and Shoot, and a third
## button whenever there is something to read or use where he stands. The small map in the corner opens the large one.
## The pad presses the same input actions the keys and a controller do, so nothing else in the game knows about it.
## It turns itself on at the first touch (on a desktop's touch screen as on a phone) and starts on for a phone. It
## steps aside while a controller is being used, on a phone as well, and for the keys on a desktop; the next touch
## brings it back. It is drawn again only when something on it changes.
class_name TouchPad
extends Control

const STICK_R := 120.0

static var active := false
static var forced := false

var _stick_id := -1
var _stick_o := Vector2.ZERO
var _stick_v := Vector2.ZERO
var _held := {}                # finger -> button name
var _btn := {}                 # name -> {c: Vector2, r: float, label: String, action: String, on: bool}
var _sig := 0


static func on_phone() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	forced = args.has("--touch")
	set_active(forced or on_phone())


func set_active(on: bool) -> void:
	active = on
	visible = on
	if not on:
		_release_all()


func _layout() -> void:
	var w := size.x
	var hh := size.y
	_btn = {
		"jump": {"c": Vector2(w - 200.0, hh - 190.0), "r": 105.0, "label": "JUMP", "action": "jump"},
		"shoot": {"c": Vector2(w - 440.0, hh - 150.0), "r": 90.0, "label": "SHOOT", "action": "shoot"},
		"use": {"c": Vector2(w - 400.0, hh - 385.0), "r": 84.0, "label": "READ", "action": "use"},
		"dash": {"c": Vector2(w - 190.0, hh - 420.0), "r": 70.0, "label": "DASH", "action": "dash"},
		"missile": {"c": Vector2(w - 640.0, hh - 120.0), "r": 66.0, "label": "MISSILE", "action": "missile"},
		"beam": {"c": Vector2(w - 600.0, hh - 290.0), "r": 68.0, "label": "WEAPON", "action": "beam"},
		"map": {"c": Vector2(w - 173.0, 110.0), "r": 130.0, "label": "", "action": "map"},
	}


## The pad is there only in play, not over the title.
func _playing() -> bool:
	return Game.inst.playing


func _shown(nm: String) -> bool:
	if nm == "use" or nm == "map":
		var w := Game.inst as World
		return w != null and _playing() and (nm == "map" or w.hud.use_here() != "")
	if nm in ["dash", "missile", "beam"]:
		var w := Game.inst as World
		if w == null or w.player == null or not _playing():
			return false
		match nm:
			"dash": return w.player.gear.has("dash")
			"missile": return w.player.missiles_most > 0
			"beam": return Beam.KEYS.any(func(k: String) -> bool: return w.player.gear.has(k))
	return _playing()


func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and not active:
		set_active(true)
	elif e is InputEventKey and e.pressed and active and not forced and not on_phone():
		set_active(false)
	elif active and not forced and ((e is InputEventJoypadButton and e.pressed) or (e is InputEventJoypadMotion and absf(e.axis_value) > 0.5)):
		set_active(false)                 # a controller is in use: the pad's buttons are in the way
	if not active:
		return
	if e is InputEventScreenTouch:
		var at: Vector2 = _to_canvas(e.position)
		if e.pressed:
			var hit := ""
			for nm in _btn:
				if _shown(nm) and at.distance_to(_btn[nm].c) <= float(_btn[nm].r) + 14.0:
					hit = nm
			if hit == "map":
				var m := InputEventAction.new()        # the map answers to an event, not to a button held
				m.action = "map"
				m.pressed = true
				Input.parse_input_event(m)
				get_viewport().set_input_as_handled()
			elif hit != "":
				_held[e.index] = hit
				Input.action_press(_btn[hit].action)
			elif _playing() and at.x < size.x * 0.5 and _stick_id < 0:
				_stick_id = e.index
				_stick_o = at
				_stick_v = Vector2.ZERO
		else:
			if e.index == _stick_id:
				_stick_id = -1
				_stick_v = Vector2.ZERO
				_apply_stick()
			elif _held.has(e.index):
				Input.action_release(_btn[_held[e.index]].action)
				_held.erase(e.index)
	elif e is InputEventScreenDrag and e.index == _stick_id:
		var d: Vector2 = _to_canvas(e.position) - _stick_o
		if d.length() > STICK_R:
			# the base follows a thumb that slides past its rim
			_stick_o += d - d.normalized() * STICK_R
			d = d.normalized() * STICK_R
		_stick_v = d / STICK_R
		_apply_stick()


## A finger's place in this control's own units (events reach _input already in the canvas's units).
func _to_canvas(p: Vector2) -> Vector2:
	return p


func _apply_stick() -> void:
	var v := _stick_v
	_press("move_right", v.x > 0.32)
	_press("move_left", v.x < -0.32)
	_press("move_up", v.y < -0.5)
	_press("move_down", v.y > 0.5)


func _press(action: String, on: bool) -> void:
	if on:
		Input.action_press(action)
	elif Input.is_action_pressed(action):
		Input.action_release(action)


func _release_all() -> void:
	_stick_id = -1
	_stick_v = Vector2.ZERO
	for a in ["move_left", "move_right", "move_up", "move_down", "jump", "shoot", "use", "dash", "missile", "beam"]:
		if InputMap.has_action(a):
			Input.action_release(a)
	_held.clear()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_release_all()
	elif what == NOTIFICATION_RESIZED:
		_layout()


func _process(_delta: float) -> void:
	if not active:
		return
	if _btn.is_empty():
		_layout()
	var w := Game.inst as World
	var use := w.hud.use_here() if w != null and _playing() else ""
	if use != "":
		_btn.use.label = use.replace("TAKE THE ", "")
	var h := hash([_playing(), _stick_id >= 0, _stick_o, _stick_v, _held.values(), size, use, _shown("dash"), _shown("missile"), _shown("beam")])
	if h != _sig:
		_sig = h
		queue_redraw()


## Drawn to read on white walls and on dark rock alike: a dark see-through fill, a light ring with a dark edge
## round it, and light lettering with a dark outline.
func _draw() -> void:
	var f := ThemeDB.fallback_font
	var light := Color(0.9, 0.95, 1.0)
	var edge := Color(0.02, 0.04, 0.07)
	if _playing():
		var held := _stick_id >= 0
		var o := _stick_o if held else Vector2(250.0, size.y - 250.0)
		var a := 1.0 if held else 0.6
		draw_circle(o, STICK_R + 24.0, Color(edge, 0.3 * a))
		draw_arc(o, STICK_R + 27.0, 0.0, TAU, 48, Color(edge, 0.55 * a), 3.0, true)
		draw_arc(o, STICK_R + 24.0, 0.0, TAU, 48, Color(light, 0.8 * a), 3.0, true)
		var k := o + _stick_v * STICK_R
		draw_circle(k, 56.0, Color(edge, 0.5 * a))
		draw_arc(k, 59.0, 0.0, TAU, 36, Color(edge, 0.55 * a), 3.0, true)
		draw_arc(k, 56.0, 0.0, TAU, 36, Color(light, 0.9 * a), 3.0, true)
	for nm in _btn:
		if not _shown(nm) or _btn[nm].label == "":
			continue
		var b: Dictionary = _btn[nm]
		var down: bool = _held.values().has(nm)
		var c: Vector2 = b.c
		var r: float = b.r
		var col := Color(0.25, 0.9, 0.55) if nm == "jump" else (Color(0.35, 0.7, 1.0) if nm == "shoot" else Color(1.0, 0.78, 0.4))
		draw_circle(c, r, Color(col.darkened(0.75), 0.75 if down else 0.5))
		draw_arc(c, r + 1.5, 0.0, TAU, 48, Color(edge, 0.6), 3.0, true)
		draw_arc(c, r - 2.0, 0.0, TAU, 48, Color(col, 1.0 if down else 0.85), 6.0 if down else 4.0, true)
		var fs := maxi(int(r * 0.34), 27)
		var ts := f.get_string_size(b.label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		var at := c + Vector2(-ts.x * 0.5, fs * 0.36)
		draw_string_outline(f, at, b.label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 8, Color(edge, 0.85))
		draw_string(f, at, b.label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, light)
