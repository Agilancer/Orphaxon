## Windowed: opens the title screen, photographs it, and checks that he answers to nothing until the game is started,
## that the orders are read first, that the press that starts or closes something is not also a jump, and that a saved
## game is offered and gone on with. It keeps its own saved game and leaves the player's alone.
## godot --path . --script res://tools/title_test.gd -- --out=<dir> [--touch] [--w=1600 --h=720]
extends SceneTree

var args := {}
var out := ""
var fails := 0


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_run.call_deferred()


func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_root().get_texture().get_image().save_png(out + "/%s.png" % n)


func wait(sec: float) -> void:
	await create_timer(sec).timeout


func check(what: String, ok: bool, detail := "") -> void:
	print("%s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])
	if not ok:
		fails += 1


## The press that starts the game: Space (which is also Jump), or with --touch a finger where the JUMP button will be.
func press(down: bool) -> void:
	if args.has("touch"):
		var t := InputEventScreenTouch.new()
		var r := get_root().get_visible_rect().size
		t.position = get_root().get_final_transform() * Vector2(r.x - 200.0, r.y - 190.0)
		t.pressed = down
		Input.parse_input_event(t)
	else:
		var k := InputEventKey.new()
		k.physical_keycode = KEY_SPACE
		k.keycode = KEY_SPACE
		k.pressed = down
		Input.parse_input_event(k)


func _open() -> Title:
	var t: Title = (load("res://scenes/title.tscn") as PackedScene).instantiate()
	get_root().add_child(t)
	var t0 := Time.get_ticks_msec()
	await wait(0.5)
	await shot("title_0_loading")
	while not t.ready_:
		await process_frame
	print("ready after %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	return t


func _tap() -> void:
	press(true)
	await wait(0.08)
	press(false)


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(int(args.get("w", "1600")), int(args.get("h", "900"))))
	out = args.get("out", "user://shots")
	DirAccess.make_dir_recursive_absolute(out)
	World.SAVE = "user://title_test.save"
	if World.has_save():
		DirAccess.remove_absolute(World.SAVE)
	var t := await _open()
	await wait(0.7)
	await shot("title_1_opening")
	await wait(2.6)
	await shot("title_2")
	var w := t.game
	var p := w.player
	var at := p.global_position
	for a in ["move_right", "shoot", "jump"]:
		Input.action_press(a)
	await wait(0.4)
	for a in ["move_right", "shoot", "jump"]:
		Input.action_release(a)
	check("behind the title he answers to nothing", p.global_position.distance_to(at) < 0.02 and p.is_on_floor() and not t.started)
	await _tap()
	await wait(1.4)
	check("the orders come first", w.hud.page_up and paused)
	await shot("title_3_orders")
	await _tap()
	await wait(0.4)
	check("a press closes them", not w.hud.page_up and not paused)
	await wait(0.5)
	check("and is not a jump too", p.is_on_floor() and absf(p.global_position.y - at.y) < 0.05)
	await wait(1.4)
	check("then he can be played", w.playing and not w.busy)
	await shot("title_4_game")
	w.state.charge = true
	w.state.read["call_1"] = true
	w._go_to("rest", Vector2(30.0, 2.8))
	w.save(Vector2(30.0, 2.8))
	t.queue_free()
	await wait(0.3)
	t = await _open()
	await wait(2.6)
	await shot("title_5_again")
	check("the saved game is offered", t._saved and t._choice == 0)
	await _tap()
	await wait(2.2)
	w = t.game
	check("and gone on with", w.playing and w.state.room == "rest" and w.player.can_charge and absf(w.player.global_position.x - 30.0) < 0.2 and w.state.read.has("call_1"))
	await shot("title_6_rest")
	DirAccess.remove_absolute(World.SAVE)
	print("TITLE TEST: %d fails" % fails)
	quit(1 if fails > 0 else 0)
