## Orphaxon: the game's root. Owns the run (what he carries, what he has taken and broken, where he has been), the room
## in play, the camera, and the passage from room to room.
class_name Game
extends Node3D

static var inst: Game

enum Mode { TITLE, PLAY, PAUSED, DEAD }

const SAVE_FILE := "user://orphaxon_save.json"
const START_ROOM := "landing"
const VIEW_H := 11.5              # tiles the camera shows from top to bottom
const CAM_FOV := 30.0

var mode := Mode.TITLE
var level: Level
var player: Player
var cam: Camera3D
var hud: Hud
var env: Environment
var state := {}
var _busy := false                # a passage between rooms is under way
var _shake := 0.0
var _cam_at := Vector2.ZERO
var _cell := Vector2i(-99, -99)


static func new_state() -> Dictionary:
	return {"room": START_ROOM, "at": [], "abilities": {}, "taken": {}, "broken": {}, "seen": {}, "boss": false,
		"hp_max": 100.0}


func _init() -> void:
	inst = self
	state = new_state()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_input()
	var sfx := Sfx.new()
	sfx.name = "Sfx"
	add_child(sfx)

	var we := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.01, 0.014, 0.025)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.66, 0.74)
	env.ambient_light_energy = 0.5
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 4.0
	# bloom on what gives light (left off on a phone, where it costs more than it shows)
	env.glow_enabled = not TouchPad.on_phone()
	env.glow_intensity = 0.7
	env.glow_bloom = 0.05
	env.glow_hdr_threshold = 1.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38.0, -28.0, 0.0)
	sun.light_color = Color(0.9, 0.93, 1.0)
	sun.light_energy = 1.0
	sun.shadow_enabled = false
	add_child(sun)

	cam = Camera3D.new()
	cam.fov = CAM_FOV
	cam.near = 1.0
	cam.far = 90.0
	add_child(cam)
	cam.make_current()

	player = Player.new()
	player.name = "Player"
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(player)

	hud = Hud.new()
	add_child(hud)
	to_title()


func _setup_input() -> void:
	var keys := {
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT], "move_up": [KEY_W, KEY_UP], "move_down": [KEY_S, KEY_DOWN],
		"jump": [KEY_SPACE, KEY_K, KEY_Z], "shoot": [KEY_J, KEY_X], "dash": [KEY_L, KEY_SHIFT, KEY_C], "pause": [KEY_ESCAPE, KEY_P],
	}
	var buttons := {
		"move_left": [JOY_BUTTON_DPAD_LEFT], "move_right": [JOY_BUTTON_DPAD_RIGHT], "move_up": [JOY_BUTTON_DPAD_UP], "move_down": [JOY_BUTTON_DPAD_DOWN],
		"jump": [JOY_BUTTON_A], "shoot": [JOY_BUTTON_X, JOY_BUTTON_RIGHT_SHOULDER], "dash": [JOY_BUTTON_B, JOY_BUTTON_LEFT_SHOULDER], "pause": [JOY_BUTTON_START],
	}
	var axes := {"move_left": [JOY_AXIS_LEFT_X, -1.0], "move_right": [JOY_AXIS_LEFT_X, 1.0], "move_up": [JOY_AXIS_LEFT_Y, -1.0], "move_down": [JOY_AXIS_LEFT_Y, 1.0]}
	for action in keys:
		if InputMap.has_action(action):
			InputMap.erase_action(action)
		InputMap.add_action(action, 0.3)
		for k in keys[action]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(action, e)
		for b in buttons[action]:
			var e := InputEventJoypadButton.new()
			e.button_index = b
			InputMap.action_add_event(action, e)
		if axes.has(action):
			var e := InputEventJoypadMotion.new()
			e.axis = axes[action][0]
			e.axis_value = axes[action][1]
			InputMap.action_add_event(action, e)


# ---- the run -----------------------------------------------------------------------------------------------------------

static func has_save() -> bool:
	return FileAccess.file_exists(SAVE_FILE)


func to_title() -> void:
	mode = Mode.TITLE
	get_tree().paused = false
	# the title stands over the landing, as a new descent would find it
	state = new_state()
	player.revive()
	player.controls = false
	_enter(START_ROOM, "", Vector3.INF)
	hud.show_title(true, has_save())


## Starts play: a new descent, or from the last haven he saved at.
func begin(fresh: bool) -> void:
	if _busy:
		return
	_busy = true
	await hud.fade(1.0, 0.25)
	state = new_state()
	if not fresh and has_save():
		_read_save()
	elif fresh and has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_FILE))
	hud.show_title(false)
	player.hp_max = state.hp_max
	player.revive()
	var at := Vector3.INF
	if state.at is Array and state.at.size() == 2:
		at = Vector3(state.at[0], state.at[1], 0.0)
	_enter(state.room, "", at)
	mode = Mode.PLAY
	player.controls = true
	hud.room_title(level.title)
	await hud.fade(0.0, 0.35)
	_busy = false
	if fresh:
		hud.note("Find a way down.", 3.0)


func _read_save() -> void:
	var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE_FILE))
	if d is Dictionary:
		var base := new_state()
		for k in base:
			if d.has(k) and typeof(d[k]) == typeof(base[k]):
				base[k] = d[k]
		state = base


func _write_save() -> void:
	var f := FileAccess.open(SAVE_FILE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(state))


## Builds a room and stands him in it: inside a door, at a given spot, or where the map says a run starts.
func _enter(room: String, door: String, at: Vector3) -> void:
	if level:
		remove_child(level)
		level.queue_free()
	level = Level.new()
	level.process_mode = Node.PROCESS_MODE_PAUSABLE
	level.setup(room)
	add_child(level)
	var spot := at
	var face := 0
	if door != "":
		spot = level.door_spawn(door)
		face = -int(level.doors[door].side) if level.doors.has(door) else 0
	elif spot == Vector3.INF:
		spot = level.start if level.start != Vector3.INF else (level.save_pos if level.save_pos != Vector3.INF else Vector3(3.0, 2.0, 0.0))
		face = 1
	player.place(spot, face)
	state.room = room
	_on_save = at != Vector3.INF          # woken on a pedestal: it has kept him already
	_cell = Vector2i(-99, -99)
	_mark_seen()
	_cam_at = _cam_goal()
	_place_cam()


## He has walked out through a door.
func leave(d: Dictionary) -> void:
	if _busy or mode != Mode.PLAY:
		return
	_busy = true
	player.controls = false
	player.set_physics_process(false)
	await hud.fade(1.0, 0.16)
	_enter(d.to_room, d.to_door, Vector3.INF)
	player.set_physics_process(true)
	player.controls = true
	hud.room_title(level.title)
	await hud.fade(0.0, 0.22)
	_busy = false


func set_paused(on: bool) -> void:
	if mode != Mode.PLAY and mode != Mode.PAUSED:
		return
	mode = Mode.PAUSED if on else Mode.PLAY
	get_tree().paused = on
	hud.show_pause(on)


## He has reached something to take.
func take(p: Pickup) -> void:
	var look: Array = Pickup.LOOK[p.kind]
	match p.kind:
		"orb":
			player.heal(15.0)
			Sfx.play("orb", -8.0)
		"core":
			state.hp_max += 25.0
			player.hp_max = state.hp_max
			player.hp = player.hp_max
			Sfx.play("pickup")
			hud.banner(look[1], look[2], 2.6)
		_:
			state.abilities[p.kind] = true
			player.hp = player.hp_max
			Sfx.play("power")
			hud.banner(look[1], look[2], 5.0)
			if p.kind == "surge":
				hud.note("The way down opens from here. That is as far as this build goes: thank you for playing.", 9.0)
	if p.key != "":
		state.taken[p.key] = true
	Art.burst(level, p.global_position, look[0], 18, 7.0, 0.12, 0.6)
	p.queue_free()


## He stands on a haven's pedestal: everything he has done is kept, and he is made whole.
func save_here() -> void:
	state.room = level.id
	state.at = [level.save_pos.x, level.save_pos.y + 0.3]
	player.hp = player.hp_max
	_write_save()
	Sfx.play("save")
	hud.note("Kept. Energy restored.")
	Art.burst(level, level.save_pos + Vector3(0, 1.2, 0.5), Art.GREEN, 18, 5.0, 0.1, 0.7)


func boss_down(at: Vector3) -> void:
	state.boss = true
	level.boss_down()
	for c in level.get_children():
		if c is Shot and (c as Shot).hostile:
			c.queue_free()              # what it had in the air dies with it
	var p := Pickup.new()
	p.setup("surge", "ganglion:surge", Vector3(level.w * 0.5, 3.0, 0.0))
	level.add_child(p)


func player_died() -> void:
	mode = Mode.DEAD
	hud.note("Signal lost.", 2.0)
	await get_tree().create_timer(1.8).timeout
	if mode != Mode.DEAD:
		return
	_busy = false
	begin(false)


func shake(amount: float) -> void:
	_shake = maxf(_shake, amount)


# ---- the map and the camera --------------------------------------------------------------------------------------------

## The screen of the map he is in.
func current_cell() -> Vector2i:
	if level == null:
		return Vector2i.ZERO
	var sx := clampi(floori(player.global_position.x / Level.SCREEN.x), 0, maxi(0, ceili(float(level.w) / Level.SCREEN.x) - 1))
	var sy := clampi(floori((level.h - player.global_position.y) / Level.SCREEN.y), 0, maxi(0, ceili(float(level.h) / Level.SCREEN.y) - 1))
	return level.cell + Vector2i(sx, sy)


func _mark_seen() -> void:
	var c := current_cell()
	if c == _cell:
		return
	_cell = c
	var key := "%d,%d" % [c.x, c.y]
	if not state.seen.has(key):
		state.seen[key] = level.id
	if hud:
		hud.map_changed()


func _cam_goal() -> Vector2:
	var half_h := VIEW_H * 0.5
	var vs := get_viewport().get_visible_rect().size
	var half_w := half_h * vs.x / maxf(1.0, vs.y)
	var p := player.global_position
	var goal := Vector2(p.x + player.facing * 1.6, p.y + 1.6)
	if level:
		goal.x = level.w * 0.5 if level.w <= half_w * 2.0 else clampf(goal.x, half_w, level.w - half_w)
		goal.y = level.h * 0.5 if level.h <= half_h * 2.0 else clampf(goal.y, half_h, level.h - half_h)
	return goal


func _place_cam() -> void:
	var dist := VIEW_H * 0.5 / tan(deg_to_rad(CAM_FOV * 0.5))
	var off := Vector2.ZERO
	if _shake > 0.0:
		off = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake * 0.5
	cam.global_position = Vector3(_cam_at.x + off.x, _cam_at.y + off.y, dist)
	cam.rotation = Vector3.ZERO


func _process(delta: float) -> void:
	if level == null or get_tree().paused:
		return
	_shake = maxf(0.0, _shake - delta * 1.8)
	var goal := _cam_goal()
	_cam_at.x = lerpf(_cam_at.x, goal.x, 1.0 - exp(-delta * 6.0))
	_cam_at.y = lerpf(_cam_at.y, goal.y, 1.0 - exp(-delta * 8.0))
	_place_cam()
	if mode == Mode.PLAY:
		_mark_seen()
		# a haven keeps him when he steps onto its pedestal (once a visit, till he steps off)
		if level.save_pos != Vector3.INF:
			var on_it := player.global_position.distance_to(level.save_pos) < 1.0 and player.is_on_floor()
			if on_it and not _on_save:
				save_here()
			_on_save = on_it


var _on_save := false
