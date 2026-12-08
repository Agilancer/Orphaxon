## Windowed: the hero close up, from the game's own side view, put through every clip and combination the game
## plays; frames of each go onto one strip (read left to right, top to bottom), for judging the animation.
## godot --path . --script res://tools/anim_sheets.gd -- --out=<dir>
extends SceneTree

const TILE := 320
const PER_ROW := 5

var out := ""
var G: Node
var p
var h
var run_speed := 0.0
var only := PackedStringArray()        # --only=05,09: just the strips whose names begin so


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=").split(",")
	_run.call_deferred()


func wait(sec: float) -> void:
	await create_timer(sec, true, false, true).timeout       # in real time, whatever the game's speed


func grab() -> Image:
	await RenderingServer.frame_post_draw
	var img := get_root().get_texture().get_image()
	img.resize(TILE, TILE, Image.INTERPOLATE_LANCZOS)
	return img


## Plays `setup`, then takes n frames `gap` seconds of game time apart (the game runs slowed, so they land true).
func strip(name: String, setup: Callable, n: int, gap: float, settle := 0.35) -> void:
	if only.size() > 0:
		var wanted := false
		for o in only:
			wanted = wanted or name.begins_with(o)
		if not wanted:
			return
	Engine.time_scale = 1.0
	run_speed = 0.0
	h.set_spin(false)
	h.set_base("stand")
	h.set_aim("ready")
	h.facing = 1
	await wait(0.4)
	var pre = setup.call(0)
	if pre is Signal:
		await pre
	await wait(settle)
	Engine.time_scale = 0.1
	var tiles: Array[Image] = []
	for i in n:
		var step = setup.call(i + 1)
		if step is Signal:
			await step
		tiles.append(await grab())
		await wait(gap / 0.1)
	Engine.time_scale = 1.0
	var rows := ceili(float(n) / PER_ROW)
	var sheet := Image.create(TILE * mini(n, PER_ROW), TILE * rows, false, tiles[0].get_format())
	sheet.fill(Color.WHITE)
	for i in n:
		sheet.blit_rect(tiles[i], Rect2i(0, 0, TILE, TILE), Vector2i((i % PER_ROW) * TILE, (i / PER_ROW) * TILE))
	sheet.save_png(out + "/%s.png" % name)
	print("sheet ", name, " ", n, " frames")


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(640, 640))
	DirAccess.make_dir_recursive_absolute(out)
	G = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	get_root().add_child(G)
	await wait(1.0)
	p = G.player
	h = p.hero
	p.place(Vector3(19.0, 14.02, 0.0))             # on a platform in the room, wall behind him
	await wait(0.5)
	p.set_process(false)
	p.set_physics_process(false)
	G.set_process(false)
	var at: Vector3 = p.global_position + Vector3(0.1, 1.0, 0)
	G.cam.global_position = Vector3(at.x, at.y + 0.15, 1.75 / tan(deg_to_rad(15.0)))

	# the run is driven by the ground covered, as the game drives it
	process_frame.connect(func() -> void: h.run(run_speed, get_root().get_process_delta_time()))
	var base := func(b: String, a: String) -> Callable:
		return func(i: int):
			if i == 0:
				h.set_base(b)
				h.set_aim(a)
				run_speed = Player.RUN if b == "run" else 0.0
	await strip("01_stand", base.call("stand", "ready"), 5, 0.27)
	await strip("02_run", base.call("run", "ready_run"), 10, 0.038)
	await strip("02b_run_firing", base.call("run", "aim_fwd"), 5, 0.076)
	await strip("03_run_aim_45_up", base.call("run", "aim_dup"), 5, 0.076)
	await strip("04_run_aim_45_down", base.call("run", "aim_ddown"), 5, 0.076)
	await strip("05_run_aim_up", base.call("run", "aim_up"), 5, 0.076)
	var order := ["ready", "aim_fwd", "aim_dup", "aim_up", "aim_ddown"]
	var aims := func(i: int):
		if i > 0:
			h.set_aim(order[i - 1])
			return create_timer(0.03, true, false, true).timeout
	await strip("06_stand_aims", aims, 5, 0.3)
	var recoil := func(i: int):
		if i == 1:
			h.set_aim("aim_fwd", true)     # a shot: from the ready carry into the firing pose at once, kicked back, settling
			h.recoil()
		elif i == 9:
			h.set_aim("ready")
	await strip("07_fire_from_ready", recoil, 10, 0.04, 0.5)
	var jump := func(i: int):
		if i == 1:
			h.set_base("jump")
		elif i == 4:
			h.set_base("fall")
	await strip("08_jump_then_fall", jump, 8, 0.07)
	await strip("09_air_aim_down", base.call("air_down", "aim_down"), 5, 0.1)
	var down_shot := func(i: int):
		if i == 0:
			h.set_base("jump")
		elif i == 2:
			h.set_base("air_down")      # as the game does it: the legs go back as the aim goes down, and the shot
			h.set_aim("aim_down", true)   # takes the pose at once
			h.recoil()
	await strip("09b_jump_then_fire_down", down_shot, 8, 0.04)
	await strip("09c_jump_aim_45_down", base.call("jump", "aim_ddown"), 5, 0.1)
	await strip("09d_fall_aim_45_down", base.call("fall", "aim_ddown"), 5, 0.1)
	var spin := func(i: int):
		if i == 0:
			h.set_spin(true)
	await strip("10_somersault", spin, 10, 1.0 / 30.0, 0.5)
	var spin2 := func(i: int):
		if i == 1:
			h.set_base("jump")
			h.set_spin(true)
		elif i == 6:
			h.set_spin(false)
			h.set_base("fall")
	await strip("11_into_and_out_of_somersault", spin2, 10, 0.05)
	var duck := func(i: int):
		if i == 1:
			h.set_base("duck")
		elif i == 7:
			h.set_base("stand")
	await strip("12_duck", duck, 10, 0.06)
	var duck_aims := func(i: int):
		if i == 0:
			h.set_base("duck")
		else:
			h.set_aim(order[i - 1])
			return create_timer(0.03, true, false, true).timeout
	await strip("13_duck_aims", duck_aims, 5, 0.3)
	var land := func(i: int):
		if i == 0:
			h.set_base("fall")
		elif i == 1:
			h.set_base("land")
		elif i == 6:
			h.set_base("stand")
	await strip("14_land", land, 10, 0.05)
	var turn := func(i: int):
		if i == 1:
			h.facing = -1
		elif i == 6:
			h.facing = 1
	await strip("15_turn_round", turn, 10, 0.04)
	var left := func(i: int):
		if i == 0:
			h.facing = -1
			h.set_base("run")
			h.set_aim("ready_run")
			run_speed = Player.RUN
	await strip("16_run_facing_left", left, 5, 0.076)
	var left_aims := func(i: int):
		if i == 0:
			h.facing = -1
		else:
			h.set_aim(["ready", "aim_fwd", "aim_dup", "aim_up", "aim_ddown"][i - 1])
			return create_timer(0.03, true, false, true).timeout
	await strip("17_aims_facing_left", left_aims, 5, 0.3)
	quit()
