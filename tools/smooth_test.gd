## Windowed: measures how smoothly he moves on the screen. The game's clock ticks 60 times a second; the screen may
## be drawn at any rate. He is run along the room's floor at each of several frame rates and, on every drawn frame,
## where he is drawn is noted: how far he moved since the last frame (it should match the time that frame took), and
## where he stands in the picture (it should hold still while he runs). The same is done with the smoothing
## between ticks turned off, to show what it is worth.
## godot --path . --script res://tools/smooth_test.gd
extends SceneTree

var G: Node
var p
var fails := 0


func _init() -> void:
	_run.call_deferred()


func check(what: String, ok: bool, detail := "") -> void:
	print("%s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])
	if not ok:
		fails += 1


## Runs him right for `secs` at `fps` drawn frames a second. Returns [the worst error of a frame's movement against
## the time it took, as a share of a tick's movement; how far he wandered in the picture, metres].
func measure(fps: int, secs: float) -> Array:
	Engine.max_fps = fps
	p.place(Vector3(6.0, 2.02, 0.0))
	p.facing = 1
	await create_timer(0.4).timeout
	Input.action_press("move_right")
	await create_timer(0.9).timeout          # up to speed, the camera settled on him
	var last_x: float = p.hero._model.get_global_transform_interpolated().origin.x
	var last_t := Time.get_ticks_usec()
	var worst := 0.0
	var lo := 1e9
	var hi := -1e9
	var frames := 0
	var t_end := Time.get_ticks_msec() + int(secs * 1000.0)
	while Time.get_ticks_msec() < t_end:
		await process_frame
		var x: float = p.hero._model.get_global_transform_interpolated().origin.x
		var now := Time.get_ticks_usec()
		var dt := (now - last_t) / 1e6
		if dt > 0.0005 and dt < 0.05:
			worst = maxf(worst, absf((x - last_x) - Player.RUN * dt) / (Player.RUN / 60.0))
			var in_picture: float = x - G.cam.global_position.x
			lo = minf(lo, in_picture)
			hi = maxf(hi, in_picture)
			frames += 1
		last_x = x
		last_t = now
	Input.action_release("move_right")
	await create_timer(0.3).timeout
	return [worst, hi - lo, frames]


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	G = (load("res://scenes/test_area.tscn") as PackedScene).instantiate()
	get_root().add_child(G)
	await create_timer(1.0).timeout
	p = G.player
	for smooth in [false, true]:
		physics_interpolation = smooth
		await create_timer(0.3).timeout
		for fps in [60, 75, 90, 120, 144]:
			var r: Array = await measure(fps, 1.5)
			var line := "%s, %3d frames a second: a frame's movement is off by up to %3.0f%% of a tick's; he wanders %.1f cm in the picture (%d frames)" % [
				"smoothed" if smooth else "unsmoothed", fps, r[0] * 100.0, r[1] * 100.0, r[2]]
			if smooth:
				check(line, r[0] < 0.35 and r[1] < 0.03)
			else:
				print("      ", line)
	Engine.max_fps = 0
	print("FAILS ", fails)
	quit(1 if fails > 0 else 0)
