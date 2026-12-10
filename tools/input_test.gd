## Windowed: plays the test area through the devices themselves, not through the actions: a controller's stick, d-pad
## and buttons, and fingers on the touch pad, and checks that he moves, aims, jumps and fires for each.
## godot --path . --script res://tools/input_test.gd -- [--touch] [--w=1600 --h=720]
## Run it plain (a desktop) and with --touch at a phone's shape (the pad showing from the start).
extends SceneTree

var args := {}
var G: Node
var p
var pad
var fails := 0


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_run.call_deferred()


func wait(sec: float) -> void:
	await create_timer(sec).timeout


func check(what: String, ok: bool, detail := "") -> void:
	print("%s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])
	if not ok:
		fails += 1


func bolts() -> int:
	var n := 0
	for c in G.level.get_children():
		if c is Shot:
			n += 1
	return n


func axis(a: int, v: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.device = 0
	e.axis = a
	e.axis_value = v
	Input.parse_input_event(e)


func button(b: int, down: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.device = 0
	e.button_index = b
	e.pressed = down
	e.pressure = 1.0 if down else 0.0
	Input.parse_input_event(e)


## A place on the pad (in its own units) as a place in the window.
func win(at: Vector2) -> Vector2:
	return get_root().get_final_transform() * at


func touch(finger: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = finger
	e.position = win(at)
	e.pressed = down
	Input.parse_input_event(e)


func drag(finger: int, from: Vector2, to: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = finger
	e.position = win(to)
	e.relative = win(to) - win(from)
	Input.parse_input_event(e)


func home() -> void:
	p.place(Vector3(20.0, 2.02, 0.0))          # on the room's floor, clear of walls and platforms
	p.facing = 1
	await wait(0.4)


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(int(args.get("w", "1600")), int(args.get("h", "900"))))
	G = (load("res://scenes/test_area.tscn") as PackedScene).instantiate()
	get_root().add_child(G)
	await wait(1.2)
	p = G.player
	for c in G.find_children("*", "Control", true, false):
		if c is TouchPad:
			pad = c
	check("the touch pad is there", pad != null)
	check("it shows from the start only where it should", pad.visible == args.has("touch"), "showing: %s" % pad.visible)

	# ---- a controller ----
	await home()
	var x0: float = p.global_position.x
	axis(JOY_AXIS_LEFT_X, 1.0)
	await wait(0.5)
	check("controller: the stick pushed right runs him right", p.global_position.x - x0 > 2.0 and p.facing == 1, "%.1f m" % (p.global_position.x - x0))
	axis(JOY_AXIS_LEFT_X, -1.0)
	await wait(0.6)
	check("controller: pushed left turns and runs him left", p.facing == -1 and p.velocity.x < -4.0)
	axis(JOY_AXIS_LEFT_X, 0.0)
	await wait(0.3)
	check("controller: let go, he stops", absf(p.velocity.x) < 0.2)
	button(JOY_BUTTON_DPAD_RIGHT, true)
	await wait(0.4)
	check("controller: the d-pad runs him too", p.velocity.x > 4.0 and p.facing == 1)
	button(JOY_BUTTON_DPAD_RIGHT, false)
	await wait(0.3)
	axis(JOY_AXIS_LEFT_Y, -1.0)
	await wait(0.15)
	check("controller: the stick pushed up aims up", p.aim.distance_to(Vector2(0, 1)) < 0.01, "%s" % p.aim)
	axis(JOY_AXIS_LEFT_Y, 1.0)
	await wait(0.3)
	check("controller: pulled down, standing, ducks", p.ducking)
	axis(JOY_AXIS_LEFT_Y, 0.0)
	await wait(0.3)
	button(JOY_BUTTON_DPAD_UP, true)
	button(JOY_BUTTON_DPAD_RIGHT, true)
	await wait(0.15)
	check("controller: d-pad up and right aims 45 up", p.aim.distance_to(Vector2(1, 1).normalized()) < 0.01, "%s" % p.aim)
	button(JOY_BUTTON_DPAD_UP, false)
	button(JOY_BUTTON_DPAD_RIGHT, false)
	await wait(0.3)
	var y0: float = p.global_position.y
	button(JOY_BUTTON_A, true)
	var top := y0
	for i in 40:
		await physics_frame
		top = maxf(top, p.global_position.y)
	button(JOY_BUTTON_A, false)
	check("controller: A jumps", top - y0 > 3.0, "%.2f m" % (top - y0))
	await wait(0.6)
	var n0 := bolts()
	var most := 0
	button(JOY_BUTTON_X, true)
	for i in 20:
		await physics_frame
		most = maxi(most, bolts())
	button(JOY_BUTTON_X, false)
	check("controller: X fires", most > n0, "%d bolts" % most)
	await wait(1.0)
	n0 = bolts()
	most = 0
	button(JOY_BUTTON_RIGHT_SHOULDER, true)
	for i in 20:
		await physics_frame
		most = maxi(most, bolts())
	button(JOY_BUTTON_RIGHT_SHOULDER, false)
	check("controller: so does the right shoulder button", most > n0, "%d bolts" % most)
	await wait(1.0)

	# ---- touch ----
	await home()
	var size: Vector2 = pad.size
	var thumb := Vector2(size.x * 0.2, size.y * 0.7)
	touch(0, thumb, true)
	await wait(0.1)
	check("touch: a finger down brings the pad up", pad.visible and TouchPad.active)
	x0 = p.global_position.x
	drag(0, thumb, thumb + Vector2(110, 0))
	await wait(0.5)
	check("touch: the stick pushed right runs him right", p.global_position.x - x0 > 2.0 and p.facing == 1, "%.1f m" % (p.global_position.x - x0))
	drag(0, thumb + Vector2(110, 0), thumb + Vector2(-110, 0))
	await wait(0.6)
	check("touch: pushed left turns and runs him left", p.facing == -1 and p.velocity.x < -4.0)
	drag(0, thumb + Vector2(-110, 0), thumb + Vector2(0, -110))
	await wait(0.3)
	check("touch: pushed up aims up", p.aim.distance_to(Vector2(0, 1)) < 0.01, "%s" % p.aim)
	drag(0, thumb + Vector2(0, -110), thumb + Vector2(0, 110))
	await wait(0.4)
	check("touch: pulled down, standing, ducks", p.ducking)
	touch(0, thumb + Vector2(0, 110), false)
	await wait(0.4)
	check("touch: the finger lifted, he stands still", not p.ducking and absf(p.velocity.x) < 0.2)
	var jump_at: Vector2 = pad._btn["jump"].c
	var shoot_at: Vector2 = pad._btn["shoot"].c
	y0 = p.global_position.y
	top = y0
	touch(1, jump_at, true)
	for i in 40:
		await physics_frame
		top = maxf(top, p.global_position.y)
	touch(1, jump_at, false)
	check("touch: JUMP jumps", top - y0 > 3.0, "%.2f m" % (top - y0))
	await wait(0.6)
	n0 = bolts()
	most = 0
	touch(1, shoot_at, true)
	for i in 20:
		await physics_frame
		most = maxi(most, bolts())
	touch(1, shoot_at, false)
	check("touch: SHOOT fires", most > n0, "%d bolts" % most)
	await wait(1.0)
	# two thumbs at once: running and jumping
	await home()
	touch(0, thumb, true)
	drag(0, thumb, thumb + Vector2(110, 0))
	await wait(0.2)
	y0 = p.global_position.y
	top = y0
	touch(1, jump_at, true)
	for i in 30:
		await physics_frame
		top = maxf(top, p.global_position.y)
	check("touch: run and jump together is a somersault", top - y0 > 2.5 and p.velocity.x > 4.0, "%.2f m up" % (top - y0))
	touch(1, jump_at, false)
	touch(0, thumb + Vector2(110, 0), false)
	await wait(0.8)

	# ---- a controller picked up where the pad is showing (a phone), and put down again ----
	var was_forced: bool = TouchPad.forced
	TouchPad.forced = false
	pad.set_active(true)
	await wait(0.1)
	button(JOY_BUTTON_A, true)
	await wait(0.1)
	button(JOY_BUTTON_A, false)
	check("a controller in use on a phone clears the pad off the screen", not pad.visible)
	await home()
	x0 = p.global_position.x
	axis(JOY_AXIS_LEFT_X, 1.0)
	await wait(0.5)
	axis(JOY_AXIS_LEFT_X, 0.0)
	check("and it plays", p.global_position.x - x0 > 2.0, "%.1f m" % (p.global_position.x - x0))
	await wait(0.3)
	touch(0, thumb, true)
	await wait(0.1)
	touch(0, thumb, false)
	check("the next touch brings the pad back", pad.visible)
	TouchPad.forced = was_forced
	print("FAILS ", fails)
	quit(1 if fails > 0 else 0)
