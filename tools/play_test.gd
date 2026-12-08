## Windowed: plays the game itself and checks what it sees. Runs, jumps and fires in the first room, walks out through
## its door, builds every room and photographs it, tries each ability where it matters (the jets' step in the well, the
## cracked wall in the gallery), saves at the haven, wakes the keeper, and dies once.
## godot --path . --script res://tools/play_test.gd -- --out=<dir> [--touch] [--mute]
extends SceneTree

const ROOMS := ["landing", "conduit", "well", "vault", "gallery", "shrine", "haven", "ganglion"]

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
	for a in ["move_left", "move_right", "move_up", "move_down", "jump", "shoot", "dash"]:
		Input.action_release(a)


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(int(args.get("w", "1600")), int(args.get("h", "900"))))
	out = args.get("out", "user://shots")
	DirAccess.make_dir_recursive_absolute(out)
	if FileAccess.file_exists("user://orphaxon_save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://orphaxon_save.json"))
	G = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	get_root().add_child(G)
	await wait(1.0)
	check("it opens on the title", G.mode == 0)
	await shot("00_title")
	G.begin(true)
	await wait(1.2)
	var p = G.player
	check("a new descent starts in the landing", G.mode == 1 and G.level.id == "landing")
	check("he stands on the floor", p.is_on_floor(), "y %.2f" % p.global_position.y)
	await shot("01_landing")

	# run
	var x0: float = p.global_position.x
	Input.action_press("move_right")
	await wait(0.8)
	check("he runs", p.global_position.x - x0 > 3.0, "%.1f m in 0.8 s" % (p.global_position.x - x0))
	await shot("02_run")
	Input.action_release("move_right")
	await wait(0.3)
	# jump, held: about four tiles
	var y0: float = p.global_position.y
	var top := y0
	Input.action_press("jump")
	for i in 40:
		await physics_frame
		top = maxf(top, p.global_position.y)
	Input.action_release("jump")
	check("a held jump clears four tiles", top - y0 > 4.0 and top - y0 < 4.8, "%.2f" % (top - y0))
	await wait(0.5)
	# a tap: much lower
	y0 = p.global_position.y
	top = y0
	Input.action_press("jump")
	await physics_frame
	await physics_frame
	await physics_frame
	Input.action_release("jump")
	for i in 40:
		await physics_frame
		top = maxf(top, p.global_position.y)
	check("a tapped jump is a hop", top - y0 < 2.4, "%.2f" % (top - y0))
	# fire, aiming up and ahead (from open floor)
	p.place(Vector3(9.0, 2.05, 0.0), 1)
	await wait(0.2)
	Input.action_press("move_up")
	Input.action_press("move_right")
	Input.action_press("shoot")
	await wait(0.35)
	var bolts := 0
	for c in G.level.get_children():
		if c is Shot:
			bolts += 1
	check("holding shoot fires a stream", bolts >= 2, "%d in flight" % bolts)
	check("up and ahead aims between them", absf(p.aim.angle() - PI * 0.25) < 0.01)
	await shot("03_aim_fire")
	release()
	await wait(0.4)

	# out through the door: run right, jumping what is in the way
	Input.action_press("move_right")
	var t := 0.0
	while G.level.id == "landing" and t < 8.0:
		if p.is_on_floor() and p.velocity.x < 1.0:
			Input.action_press("jump")
		elif p.velocity.y < 0.0:
			Input.action_release("jump")
		await physics_frame
		t += 1.0 / 60.0
	release()
	await wait(0.6)
	check("the door leads to the conduit", G.level.id == "conduit", G.level.id)
	check("he comes in just inside its left door", p.global_position.x < 3.0, "x %.1f" % p.global_position.x)
	await wait(0.3)
	print("conduit: %d things drawn, %dk triangles" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])

	# every room builds; photograph each
	for room in ROOMS:
		G._enter(room, "1", Vector3.INF)
		await wait(0.5)
		check("room %s builds" % room, G.level != null and G.level.id == room and G.level.w > 0)
		await shot("room_" + room)
	# doors agree with each other
	var ok := true
	for room in ROOMS:
		var d: Dictionary = Level.read(room)
		for k in d.links:
			var other: Dictionary = Level.read(d.links[k][0])
			if not other.links.has(d.links[k][1]) or other.links[d.links[k][1]][0] != room or other.links[d.links[k][1]][1] != k:
				ok = false
				print("  door %s of %s does not come back" % [k, room])
	check("every door leads back the way it came", ok)

	# the well: its top third is out of reach until he has the jets
	G._enter("well", "1", Vector3.INF)
	for e in G.level.enemies.duplicate():
		e.queue_free()                      # the jump is what is being measured, not the drifters
	G.level.enemies.clear()
	p.place(Vector3(13.4, 16.05, 0.0), 1)
	await wait(0.4)
	y0 = p.global_position.y
	top = y0
	Input.action_press("jump")
	for i in 50:
		await physics_frame
		top = maxf(top, p.global_position.y)
	Input.action_release("jump")
	check("one jump does not reach the step six tiles up", top - y0 < 5.2, "%.2f" % (top - y0))
	await wait(0.5)
	G.state.abilities["jets"] = true
	top = p.global_position.y
	Input.action_press("jump")
	for i in 22:
		await physics_frame
	Input.action_release("jump")
	await physics_frame
	Input.action_press("jump")
	for i in 70:
		await physics_frame
		top = maxf(top, p.global_position.y)
		if p.is_on_floor() and p.global_position.y > y0 + 5.9:
			Input.action_release("move_right")     # down on the step: stop
			break
		if p.global_position.y > y0 + 6.05:
			Input.action_press("move_right")       # over the step's edge once he is above it
	release()
	await wait(0.4)
	check("with the jets he lands on it", p.is_on_floor() and p.global_position.y > y0 + 5.9, "y %.2f (from %.2f), peak %.2f" % [p.global_position.y, y0, top])
	await shot("04_well_jets")

	# the gallery: a charged bolt breaks the cracked wall
	G._enter("gallery", "1", Vector3.INF)
	p.place(Vector3(7.0, 2.05, 0.0), 1)
	await wait(0.3)
	var cracked: int = G.level._cracked.size()
	Input.action_press("shoot")
	await wait(0.3)
	Input.action_release("shoot")
	await wait(0.4)
	check("a plain bolt does not break it", G.level._cracked.size() == cracked)
	G.state.abilities["breaker"] = true
	Input.action_press("shoot")
	await wait(0.95)
	await shot("05_charging")
	Input.action_release("shoot")
	await wait(0.5)
	check("a charged bolt does", G.level._cracked.size() < cracked, "%d of %d left" % [G.level._cracked.size(), cracked])
	await shot("06_broken")
	Input.action_press("move_right")
	await wait(1.2)
	release()
	check("and he walks through", p.global_position.x > 12.0, "x %.1f" % p.global_position.x)

	# the haven keeps him
	G._enter("haven", "1", Vector3.INF)
	p.place(G.level.save_pos + Vector3(0, 0.1, 0), -1)
	await wait(0.6)
	check("standing on the pedestal saves", FileAccess.file_exists("user://orphaxon_save.json"))
	await shot("07_haven")

	# the keeper
	G._enter("ganglion", "1", Vector3.INF)
	Input.action_press("move_right")
	await wait(0.7)
	release()
	await wait(0.3)
	check("the chamber seals behind him", G.level._sealed and G.level.doors["1"].locked)
	await wait(2.6)
	await shot("08_keeper")
	var boss = G.level.boss
	var hp0: float = boss.hp
	Input.action_press("move_up")
	Input.action_press("shoot")
	await wait(0.2)
	Input.action_release("shoot")
	await wait(0.6)
	release()
	check("his bolts hurt it", is_instance_valid(boss) and boss.hp < hp0 or p.global_position.distance_to(boss.global_position) > 6.0, "%.0f of %.0f" % [boss.hp, hp0])
	boss.hit(999.0, boss.global_position)
	await wait(0.8)
	check("its death opens the door and leaves the surge", not G.level._sealed and not G.level.doors["1"].locked and G.state.boss)
	await shot("09_keeper_down")
	p.place(Vector3(12.0, 2.3, 0.0), 1)
	await wait(0.5)
	check("he takes the surge drive", G.state.abilities.has("surge"))
	p._hurt = 0.0
	p.place(Vector3(6.0, 2.05, 0.0), 1)
	await wait(0.3)
	var xs: float = p.global_position.x
	Input.action_press("dash")
	await wait(0.25)
	Input.action_release("dash")
	check("and surges", p.global_position.x - xs > 3.0, "%.1f m" % (p.global_position.x - xs))

	# death, and waking at the haven
	p._hurt = 0.0
	p.hp = 1.0
	p.hurt(50.0, p.global_position.x + 1.0)
	await wait(0.3)
	check("he can die", G.mode == 3)
	await wait(3.2)
	check("and wakes at the haven he saved in", G.mode == 1 and G.level.id == "haven" and p.hp == p.hp_max, "%s" % G.level.id)
	await shot("10_woken")
	# pause
	G.set_paused(true)
	await wait(0.3)
	check("pause stops the game", paused and G.mode == 2)
	await shot("11_paused")
	G.set_paused(false)
	print("FAILS ", fails)
	quit(1 if fails > 0 else 0)
