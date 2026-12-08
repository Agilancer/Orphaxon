## Playing by touch. The left thumb gets a stick that appears where it lands (pushed past a third of its reach it
## runs him; pushed up it aims up, down it crouches or aims down). The right thumb gets Jump and Shoot, and Dash once
## he has it. A small button under the energy bar pauses.
## The pad presses the same input actions the keys do, so nothing else in the game knows about it. It turns itself
## on at the first touch, and starts on for a phone. It is drawn again only when something on it changes.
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
		"dash": {"c": Vector2(w - 330.0, hh - 390.0), "r": 74.0, "label": "DASH", "action": "dash"},
		"pause": {"c": Vector2(86.0, 196.0), "r": 44.0, "label": "II", "action": "pause"},
	}


func _playing() -> bool:
	return Game.inst != null and Game.inst.mode == Game.Mode.PLAY


func _shown(nm: String) -> bool:
	if nm == "dash":
		return Game.inst != null and Game.inst.state.abilities.has("surge")
	if nm == "pause":
		return Game.inst != null and (Game.inst.mode == Game.Mode.PLAY or Game.inst.mode == Game.Mode.PAUSED)
	return true


func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and not active:
		set_active(true)
	elif e is InputEventKey and e.pressed and active and not forced and not on_phone():
		set_active(false)
	if not active:
		return
	if e is InputEventScreenTouch:
		var at: Vector2 = _to_canvas(e.position)
		if e.pressed:
			var hit := ""
			for nm in _btn:
				if _shown(nm) and at.distance_to(_btn[nm].c) <= float(_btn[nm].r) + 14.0:
					hit = nm
			if hit != "":
				if hit == "pause" or _playing():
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
	for a in ["move_left", "move_right", "move_up", "move_down", "jump", "shoot", "dash"]:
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
	if not _playing() and (_stick_id >= 0 or not _held.is_empty()):
		var pausing := _held.values().has("pause")
		_release_all()
		if pausing:
			Input.action_release("pause")
	var h := hash([_stick_id >= 0, _stick_o, _stick_v, _held.values(), _shown("dash"), _shown("pause"), _playing(), size])
	if h != _sig:
		_sig = h
		queue_redraw()


func _draw() -> void:
	var f := ThemeDB.fallback_font
	var line := Color(Art.CYAN, 0.75)
	if _playing():
		var held := _stick_id >= 0
		var o := _stick_o if held else Vector2(250.0, size.y - 250.0)
		var a := 0.8 if held else 0.4
		draw_circle(o, STICK_R + 24.0, Color(0.02, 0.04, 0.06, 0.3 * a / 0.8))
		draw_arc(o, STICK_R + 24.0, 0.0, TAU, 48, Color(line, 0.6 * a), 3.0, true)
		var k := o + _stick_v * STICK_R
		draw_circle(k, 56.0, Color(0.05, 0.1, 0.12, 0.7 * a))
		draw_arc(k, 56.0, 0.0, TAU, 36, Color(line, a), 3.0, true)
	for nm in _btn:
		if not _shown(nm) or (nm != "pause" and not _playing()):
			continue
		var b: Dictionary = _btn[nm]
		var down: bool = _held.values().has(nm)
		var c: Vector2 = b.c
		var r: float = b.r
		var col := Art.AMBER if nm == "jump" else (Art.CYAN if nm != "dash" else Art.VIOLET)
		draw_circle(c, r, Color(col.r * 0.12, col.g * 0.12, col.b * 0.14, 0.62 if down else 0.4))
		draw_arc(c, r - 2.0, 0.0, TAU, 48, Color(col, 1.0 if down else 0.7), 5.0 if down else 3.0, true)
		var fs := int(r * 0.34)
		var ts := f.get_string_size(b.label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		draw_string(f, c + Vector2(-ts.x * 0.5, fs * 0.36), b.label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(col.lerp(Color.WHITE, 0.5), 0.95 if down else 0.8))
