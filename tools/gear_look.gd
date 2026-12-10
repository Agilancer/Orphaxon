## Windowed: every weapon in his hand, held and fired, and then the suit with and without the vest, close to; and the
## large map of both areas. godot --path . --script res://tools/gear_look.gd -- --out=<dir>
extends SceneTree

var args := {}
var W: World
var n := 0


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_run.call_deferred()


func shot(what: String) -> void:
	await RenderingServer.frame_post_draw
	get_root().get_texture().get_image().save_png("%s/%02d_%s.png" % [args.get("out", "user://"), n, what])
	n += 1


func _run() -> void:
	W = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	get_root().add_child(W)
	W.playing = false
	for k in ["boots", "three", "ice", "plasma", "wave", "dash", "claw"]:
		W.state.gear[k] = true
	W.state.missiles = 10
	W.state.missiles_most = 10
	await create_timer(0.5).timeout
	W.hud.show_play(true)
	W.playing = true
	W._go_to("hall", Vector2(18.0, 3.0))
	await create_timer(1.0).timeout
	for b in 5:
		W.state.beam = b
		W.player.outfit(W.state)
		await create_timer(0.5).timeout
		W._view = 7.0
		W._cam_at = W._cam_goal()
		await shot("held_%d" % b)
		Input.action_press("shoot")
		for i in 14:
			await physics_frame
			if i == 5 or i == 9:
				await shot("fired_%d" % b)
		Input.action_release("shoot")
		await create_timer(0.6).timeout
	W.state.gear["plate"] = true
	W.player.outfit(W.state)
	await create_timer(0.5).timeout
	await shot("vest")
	Input.action_press("missile")
	for i in 12:
		await physics_frame
		if i % 5 == 4:
			await shot("missile")
	Input.action_release("missile")
	await create_timer(0.5).timeout
	W.state.mapped = true
	for a: String in ["hall", "four"]:
		if not W.rooms.has(a):
			await W._bring(World.area_of(a))
			W._go_to(a, Vector2(20.0, 4.0))
			await create_timer(1.0).timeout
		await tap("map")
		await create_timer(0.7).timeout
		await shot("map_" + a)
		await tap("map")
		await create_timer(0.5).timeout
	quit()


func tap(action: String) -> void:
	for on: bool in [true, false]:
		var e := InputEventAction.new()
		e.action = action
		e.pressed = on
		Input.parse_input_event(e)
		await create_timer(0.06).timeout
