## Windowed: takes the picture of the land outside that is seen through the windows (assets/paint/outside.png), from the
## Pad's own far country, so that it is the same place. Run it again when the Pad's background is changed.
## godot --path . --script res://tools/paint_outside.gd
extends SceneTree


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var w: World = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	get_root().add_child(w)
	w.playing = false
	w.hud.show_play(false)
	w.player.visible = false
	w._contact.visible = false
	for c in w.level.get_children():
		if c is Node3D and c.name != "Ground" and c.position.z > -12.0:
			(c as Node3D).visible = false
	var v := SubViewport.new()
	v.size = Vector2i(4096, 1024)
	v.msaa_3d = Viewport.MSAA_4X
	v.world_3d = w.get_world_3d()
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	get_root().add_child(v)
	var cam := Camera3D.new()
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.fov = 21.2
	cam.far = 260.0
	v.add_child(cam)
	cam.global_position = Vector3(40.0, 8.0, 16.0)
	cam.make_current()
	await create_timer(1.5).timeout
	await RenderingServer.frame_post_draw
	var img := v.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.save_png("res://assets/paint/outside.png")
	print("outside.png ", img.get_size())
	quit()
