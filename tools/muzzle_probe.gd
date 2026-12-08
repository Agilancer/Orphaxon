## Windowed: prints where the cannon's mouth is in each firing pose, from his feet (ahead of him, and up), for the
## table in scripts/player.gd.
## godot --path . --script res://tools/muzzle_probe.gd
extends SceneTree


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var g: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	get_root().add_child(g)
	await create_timer(1.0).timeout
	var p = g.player
	p.place(Vector3(19.0, 14.02, 0.0))
	await create_timer(0.5).timeout
	p.set_process(false)
	p.set_physics_process(false)
	var h = p.hero
	for row in [["aim_fwd", "stand"], ["aim_dup", "stand"], ["aim_up", "stand"], ["aim_ddown", "stand"], ["aim_down", "air_down"], ["aim_fwd", "duck"]]:
		for facing in [1, -1]:
			h.facing = facing
			h.set_base(row[1])
			h.set_aim(row[0])
			await create_timer(0.6).timeout
			var m: Vector3 = h.muzzle() - p.global_position
			print("%s on %s facing %d: %.2f ahead, %.2f up" % [row[0], row[1], facing, m.x * facing, m.y])
	quit()
