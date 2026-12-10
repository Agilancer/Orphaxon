## Windowed: photographs the tunnel every few metres along its length, facing right and then left, for looking over
## the whole of it (and the stretches where its models meet) for faults.
## godot --path . --script res://tools/tunnel_walk.gd -- --out=<dir> [--step=6] [--w=1600 --h=900]
extends SceneTree

var args := {}


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_run.call_deferred()


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(int(args.get("w", "1600")), int(args.get("h", "900"))))
	var out: String = args.get("out", "user://walk")
	DirAccess.make_dir_recursive_absolute(out)
	var g: Node = (load("res://scenes/test_area.tscn") as PackedScene).instantiate()
	get_root().add_child(g)
	await create_timer(1.0).timeout
	var p = g.player
	var lv = g.level
	var step := float(args.get("step", "6"))
	for facing in [1, -1]:
		var x: float = lv.x_min + 4.0
		while x < 2.0:
			p.place(Vector3(x, lv.cave_floor(x) + 0.05, 0.0))
			p.facing = facing
			await create_timer(0.9).timeout
			await RenderingServer.frame_post_draw
			get_root().get_texture().get_image().save_png("%s/%s_%05.1f.png" % [out, "r" if facing > 0 else "l", x - lv.x_min])
			x += step
	quit()
