## Windowed: plays the test area and checks what it sees, photographing each thing he does: standing, running, the
## straight jump, the somersault, ducking, the five aims, firing, and knocking a sphere.
## godot --path . --script res://tools/demo_test.gd -- --out=<dir> [--touch] [--w=1600 --h=720]
extends SceneTree

var args := {}
var out := ""
var G: Node
var fails := 0


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_run.call_deferred()


func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_root().get_texture().get_image().save_png(out + "/%s.png" % n)
	print("shot ", n)


func wait(sec: float) -> void:
	await create_timer(sec).timeout


func check(what: String, ok: bool, detail := "") -> void:
	print("%s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])
	if not ok:
		fails += 1


func release() -> void:
	for a in ["move_left", "move_right", "move_up", "move_down", "jump", "shoot"]:
		Input.action_release(a)


func bolts() -> int:
	var n := 0
	for c in G.level.get_children():
		if c is Shot:
			n += 1
	return n


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(int(args.get("w", "1600")), int(args.get("h", "900"))))
	out = args.get("out", "user://shots")
	DirAccess.make_dir_recursive_absolute(out)
	G = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	get_root().add_child(G)
	await wait(1.2)
	var p = G.player
	check("he starts in the hallway, on its floor", p.is_on_floor() and p.global_position.x < 8.0, "at %.1f, %.1f" % [p.global_position.x, p.global_position.y])
	check("the hallway is long and low, the room large", G.level.w > 80 and not G.level.solid(20, 23) and G.level.solid(20, 18) and not G.level.solid(70, 5))
	check("there are spheres to shoot", G.level.spheres.size() >= 4, "%d" % G.level.spheres.size())
	await shot("01_stand")

	var x0: float = p.global_position.x
	Input.action_press("move_right")
	await wait(0.5)
	await shot("02_run")
	await wait(0.4)
	check("he runs", p.global_position.x - x0 > 5.0, "%.1f m in 0.9 s" % (p.global_position.x - x0))
	# a jump on the move is a somersault
	Input.action_press("jump")
	await wait(0.22)
	check("a jump on the move is a somersault", p.spinning)
	await shot("03_somersault")
	Input.action_press("shoot")
	await wait(0.08)
	check("firing opens it out", not p.spinning)
	Input.action_release("shoot")
	Input.action_release("jump")
	await wait(0.7)
	release()
	await wait(0.4)
	# a jump standing still is straight, and four tiles high
	var y0: float = p.global_position.y
	var top := y0
	Input.action_press("jump")
	for i in 14:
		await physics_frame
		top = maxf(top, p.global_position.y)
	check("a standing jump is not a somersault", not p.spinning)
	await shot("04_jump")
	for i in 30:
		await physics_frame
		top = maxf(top, p.global_position.y)
	Input.action_release("jump")
	check("in the hallway a jump reaches its ceiling", top - y0 > 3.0, "%.2f" % (top - y0))
	await wait(0.5)

	# ducking
	Input.action_press("move_down")
	await wait(0.4)
	check("down ducks", p.ducking)
	Input.action_press("shoot")
	await wait(0.2)
	await shot("05_duck_fire")
	release()
	await wait(0.3)
	check("and he stands again", not p.ducking)

	# the five aims, firing each
	for step in [["06_aim_up", ["move_up"], Vector2(0, 1)], ["07_aim_diag_up", ["move_up", "move_right"], Vector2(1, 1).normalized()],
			["08_aim_diag_down", ["move_down", "move_right"], Vector2(1, -1).normalized()], ["09_aim_forward", [], Vector2.RIGHT]]:
		for a in step[1]:
			Input.action_press(a)
		Input.action_press("shoot")
		await wait(0.32)
		check("%s points the cannon that way and fires" % step[0], p.aim.distance_to(step[2]) < 0.01 and p._fire_cd > -0.05, "%s" % p.aim)
		await shot(step[0])
		release()
		await wait(0.25)
	# straight down, in the air
	Input.action_press("jump")
	await wait(0.25)
	Input.action_press("move_down")
	Input.action_press("shoot")
	await wait(0.12)
	check("down in the air aims straight down", p.aim.distance_to(Vector2(0, -1)) < 0.01)
	await shot("10_aim_down")
	release()
	await wait(0.8)

	# a sphere: stand before the one in the hallway and shoot it
	var s = G.level.spheres[0]
	for k in G.level.spheres:
		if k.global_position.x < s.global_position.x:
			s = k
	p.place(Vector3(s.global_position.x - 6.0, 2.02, 0.0))
	p.facing = 1
	await wait(0.4)
	var home: Vector3 = s.global_position
	# it hangs above his cannon: a jump brings the bolt to it
	var moved := 0.0
	Input.action_press("shoot")
	for i in 3:
		Input.action_press("jump")
		for f in 50:
			await physics_frame
			moved = maxf(moved, s.global_position.distance_to(home))
		Input.action_release("jump")
		await wait(0.3)
	release()
	check("a bolt knocks a sphere", moved > 0.3, "moved %.2f m" % moved)
	await shot("11_sphere")
	await wait(3.0)
	check("and it swings back to where it hangs", s.global_position.distance_to(home) < 0.25, "%.2f m off" % s.global_position.distance_to(home))

	# on into the room, and up its platforms
	p.place(Vector3(50.0, 2.02, 0.0))
	await wait(0.6)
	await shot("12_room")
	y0 = p.global_position.y
	top = y0
	Input.action_press("jump")
	for i in 44:
		await physics_frame
		top = maxf(top, p.global_position.y)
	Input.action_release("jump")
	check("in the open a held jump clears four tiles", top - y0 > 4.0 and top - y0 < 4.6, "%.2f" % (top - y0))
	await wait(0.5)
	p.place(Vector3(64.0, 14.05, 0.0))
	await wait(0.6)
	check("he can stand on a platform", p.is_on_floor() and p.global_position.y > 13.9)
	await shot("13_platforms")
	print("things drawn %d, triangles %dk" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	print("FAILS ", fails)
	quit(1 if fails > 0 else 0)
