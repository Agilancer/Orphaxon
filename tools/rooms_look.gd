## Windowed: the rooms of the game, photographed at places along them, for judging how they look. It starts a new game
## behind the scenes, puts him where it is told and takes a picture of what the player would see.
## godot --path . --script res://tools/rooms_look.gd -- --out=<dir> [--only=pad:23.4:7.1,gate:4:3] [--wide=pad]
extends SceneTree

const PLACES := {
	"pad": [[23.4, 7.1], [33.0, 4.0], [42.0, 4.0], [7.0, 10.7], [50.0, 4.0]],
	"gate": [[3.0, 3.0], [12.0, 3.0], [21.5, 9.0], [34.0, 12.0], [40.0, 3.0]],
	"hall": [[4.0, 3.0], [18.0, 3.0], [30.0, 7.1], [44.0, 3.0], [54.5, 3.0], [65.0, 3.0]],
	"rest": [[4.0, 12.1], [16.0, 6.1], [29.0, 2.1], [38.0, 2.1], [47.0, 2.1], [50.0, 11.1]],
	"back": [[4.0, 3.0], [14.0, 3.0], [25.0, 3.0], [37.0, 3.0]],
	"four": [[20.0, 4.0], [28.0, 4.8], [40.0, 10.0], [47.0, 18.0], [4.0, 19.0]],
	"road": [[4.0, 3.0], [26.0, 5.0], [36.0, 3.0], [44.0, 9.0], [60.0, 4.0], [69.0, 4.0]],
	"face": [[5.0, 3.0], [16.0, 3.0]],
	"store": [[50.0, 9.0], [35.0, 3.0], [22.0, 9.0], [8.0, 11.0], [8.0, 3.0]],
	"freezer": [[27.0, 3.0], [16.0, 3.0]],
	"hanging": [[4.0, 3.0], [14.0, 3.0], [22.0, 3.0], [34.0, 17.0], [47.0, 17.0]],
	"roost": [[5.0, 3.0], [17.0, 3.0]],
	"power": [[35.0, 3.0], [20.0, 3.0], [6.0, 3.0]],
}
var args := {}
var W: World


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_run.call_deferred()


func _run() -> void:
	var out: String = args.get("out", "user://rooms")
	DirAccess.make_dir_recursive_absolute(out)
	var t0 := Time.get_ticks_msec()
	W = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	get_root().add_child(W)
	print("built in %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	W.playing = false
	W.state.charge = args.has("charge")
	for k: String in (args.get("gear", "") as String).split(",", false):
		W.state.gear[k] = true
	W.state.beam = int(args.get("beam", "0"))
	if args.has("missiles"):
		W.state.missiles = 7
		W.state.missiles_most = 10
	for k: String in (args.get("dead", "") as String).split(",", false):        # bosses already killed: what they had in them lies there
		W.state.bosses[k] = true
	W.player.outfit(W.state)
	W.hud.show_play(args.has("hud"))
	var list := []
	if args.has("only"):
		for s: String in (args.only as String).split(","):
			var p := s.split(":")
			if p.size() == 1:
				for q: Array in PLACES[p[0]]:
					list.append([p[0], q[0], q[1]])
			else:
				list.append([p[0], float(p[1]), float(p[2])])
	else:
		for r: String in PLACES:
			for q: Array in PLACES[r]:
				list.append([r, q[0], q[1]])
	if args.has("fps"):
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
	var i := 0
	for l: Array in list:
		if not W.rooms.has(l[0]):
			var t1 := Time.get_ticks_msec()
			await W._bring(World.area_of(l[0]))
			print("brought in %s in %.1f s" % [W.area, (Time.get_ticks_msec() - t1) / 1000.0])
		W._go_to(l[0], Vector2(l[1], l[2]))
		if l[0] == "back" and l[1] > 32.0:
			W._open_last(true)
		await create_timer(float(args.get("wait", "1.2"))).timeout
		W._cam_at = W._cam_goal()
		if args.has("wide"):
			W._view = float(args.wide)
			W._cam_at = W._cam_goal()
		if args.has("fps"):
			var n := 0
			var t := Time.get_ticks_usec()
			while Time.get_ticks_usec() - t < 1000000:
				await process_frame
				n += 1
			print("%s %d: %d fps, %d draw calls, %d k triangles" % [l[0], int(l[1]), n, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000.0)])
		await process_frame
		await RenderingServer.frame_post_draw
		get_root().get_texture().get_image().save_png("%s/%02d_%s_%d.png" % [out, i, l[0], int(l[1])])
		i += 1
	print("%d pictures, %d fps, %.0f MB of pictures on the card" % [i, Engine.get_frames_per_second(), Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0])
	quit()
