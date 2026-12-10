## Windowed: the game itself, played close up, photographed frame after frame as he runs and as he fires each way,
## in the caves and in the white room: for judging the run, and how the bolt leaves the cannon and looks.
## Each strip reads left to right, top to bottom.
## godot --path . --script res://tools/shot_sheets.gd -- --out=<dir> [--only=02,05]
extends SceneTree

const TILE := Vector2i(640, 400)
const PER_ROW := 4
const VIEW := 5.0                    # metres of height in a tile (the game shows 9 in the caves)

var out := ""
var only := PackedStringArray()
var G: Node
var p


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=").split(",")
	_run.call_deferred()


func wait(sec: float) -> void:
	await create_timer(sec, true, false, true).timeout       # in real time, whatever the game's speed


func release() -> void:
	for a in ["move_left", "move_right", "move_up", "move_down", "jump", "shoot"]:
		Input.action_release(a)


func look() -> void:
	var at: Vector3 = p.global_position + Vector3(p.facing * 1.3, 1.25, 0.0)
	G.cam.global_position = Vector3(at.x, at.y, VIEW * 0.5 / tan(deg_to_rad(G.cam.fov * 0.5)))


## Puts him at `at` and plays `keys` (held from the start; "shoot", and a key beginning with "+", are pressed when
## the frames begin), then takes n frames `gap` seconds of game time apart.
func strip(name: String, at: Vector3, keys: Array, n: int, gap: float, lead := 0.5, facing := 1) -> void:
	if only.size() > 0:
		var wanted := false
		for o in only:
			wanted = wanted or name.begins_with(o)
		if not wanted:
			return
	release()
	Engine.time_scale = 1.0
	p.place(at)
	p.facing = facing
	await wait(0.3)
	var late: Array = []
	for k in keys:
		if k == "shoot" or k.begins_with("+"):
			late.append(k.trim_prefix("+"))
		else:
			Input.action_press(k)
	await wait(lead)
	Engine.time_scale = 0.1
	var tiles: Array[Image] = []
	for i in n:
		if i == 1:
			for k in late:
				Input.action_press(k)
		look()
		await RenderingServer.frame_post_draw
		var img := get_root().get_texture().get_image()
		img.resize(TILE.x, TILE.y, Image.INTERPOLATE_LANCZOS)
		tiles.append(img)
		await wait(gap / 0.1)
	Engine.time_scale = 1.0
	release()
	var rows := ceili(float(n) / PER_ROW)
	var sheet := Image.create(TILE.x * mini(n, PER_ROW), TILE.y * rows, false, tiles[0].get_format())
	for i in n:
		sheet.blit_rect(tiles[i], Rect2i(Vector2i.ZERO, TILE), Vector2i((i % PER_ROW) * TILE.x, (i / PER_ROW) * TILE.y))
	sheet.save_png(out + "/%s.png" % name)
	print("sheet ", name, " ", n, " frames")
	await wait(0.5)


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 800))
	DirAccess.make_dir_recursive_absolute(out)
	G = (load("res://scenes/test_area.tscn") as PackedScene).instantiate()
	get_root().add_child(G)
	await wait(1.0)
	p = G.player
	G.set_process(false)                 # the camera is this tool's
	var lv = G.level
	var cave := func(along: float) -> Vector3:
		var x: float = lv.x_min + along
		return Vector3(x, lv.cave_floor(x) + 0.05, 0.0)
	var room := Vector3(8.0, 2.02, 0.0)
	# the run
	await strip("01_cave_run", cave.call(14.0), ["move_right"], 12, 0.045)
	await strip("02_room_run", room, ["move_right"], 12, 0.045)
	await strip("03_cave_run_left", cave.call(50.0), ["move_left"], 8, 0.045, 0.5, -1)
	# firing: every frame from before the shot until the bolt is well away
	await strip("04_cave_stand_fire", cave.call(16.0), ["shoot"], 8, 1.0 / 60.0)
	await strip("05_cave_run_fire", cave.call(14.0), ["move_right", "shoot"], 12, 1.0 / 60.0)
	await strip("06_cave_run_fire_45_up", cave.call(14.0), ["move_right", "move_up", "shoot"], 8, 1.0 / 60.0)
	await strip("07_cave_run_fire_45_down", cave.call(14.0), ["move_right", "move_down", "shoot"], 8, 1.0 / 60.0)
	await strip("08_cave_fire_up", cave.call(16.0), ["move_up", "shoot"], 8, 1.0 / 60.0)
	await strip("09_cave_duck_fire", cave.call(16.0), ["move_down", "shoot"], 8, 1.0 / 60.0)
	await strip("10_cave_jump_fire_down", cave.call(16.0), ["jump", "+move_down", "shoot"], 12, 1.0 / 60.0, 0.22)
	await strip("11_cave_fire_left", cave.call(50.0), ["shoot"], 8, 1.0 / 60.0, 0.5, -1)
	await strip("12_room_stand_fire", room, ["shoot"], 8, 1.0 / 60.0)
	await strip("13_room_run_fire", room, ["move_right", "shoot"], 12, 1.0 / 60.0)
	# the bolt in flight and landing: wider apart
	await strip("14_cave_bolt_flight", cave.call(16.0), ["shoot"], 8, 0.05)
	await strip("15_room_bolt_flight", room, ["shoot"], 8, 0.05)
	quit()
