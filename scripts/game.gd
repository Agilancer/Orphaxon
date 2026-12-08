## Orphaxon's test area: builds the white hallway and room, puts the hero at the hallway's start, and follows him
## with the camera. Nothing else.
class_name Game
extends Node3D

static var inst: Game

const VIEW_H := 9.0               # tiles the camera shows from top to bottom
const CAM_FOV := 30.0

var level: Level
var player: Player
var cam: Camera3D
var _cam_at := Vector2.ZERO


func _init() -> void:
	inst = self


func _ready() -> void:
	_setup_input()
	# a bright, even room: white light, and a pale sky that exists only to be mirrored in the spheres
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.9, 0.91, 0.93)
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.55, 0.62, 0.74)
	sm.sky_horizon_color = Color(0.95, 0.96, 0.98)
	sm.ground_horizon_color = Color(0.9, 0.9, 0.92)
	sm.ground_bottom_color = Color(0.45, 0.47, 0.52)
	sm.sun_angle_max = 0.0
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.94, 0.96, 1.0)
	env.ambient_light_energy = 0.75
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 2.2
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, -24.0, 0.0)
	sun.light_energy = 1.05
	sun.shadow_enabled = false
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-10.0, 150.0, 0.0)
	fill.light_color = Color(0.8, 0.88, 1.0)
	fill.light_energy = 0.45
	fill.shadow_enabled = false
	add_child(fill)

	cam = Camera3D.new()
	cam.fov = CAM_FOV
	cam.near = 1.0
	cam.far = 90.0
	add_child(cam)
	cam.make_current()

	level = Level.new()
	level.setup()
	add_child(level)
	player = Player.new()
	player.name = "Player"
	add_child(player)
	player.place(level.start)
	_cam_at = _cam_goal()
	_place_cam()

	var ui := CanvasLayer.new()
	ui.layer = 10
	add_child(ui)
	ui.add_child(TouchPad.new())


func _setup_input() -> void:
	var keys := {
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT], "move_up": [KEY_W, KEY_UP], "move_down": [KEY_S, KEY_DOWN],
		"jump": [KEY_SPACE, KEY_K, KEY_Z], "shoot": [KEY_J, KEY_X],
	}
	var buttons := {
		"move_left": [JOY_BUTTON_DPAD_LEFT], "move_right": [JOY_BUTTON_DPAD_RIGHT], "move_up": [JOY_BUTTON_DPAD_UP], "move_down": [JOY_BUTTON_DPAD_DOWN],
		"jump": [JOY_BUTTON_A], "shoot": [JOY_BUTTON_X, JOY_BUTTON_RIGHT_SHOULDER],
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


## Where the camera wants to be: a little ahead of him and above his feet, kept inside the map.
func _cam_goal() -> Vector2:
	var half_h := VIEW_H * 0.5
	var vs := get_viewport().get_visible_rect().size
	var half_w := half_h * vs.x / maxf(1.0, vs.y)
	var p := player.global_position
	var goal := Vector2(p.x + player.facing * 1.6, p.y + 2.2)
	goal.x = level.w * 0.5 if level.w <= half_w * 2.0 else clampf(goal.x, half_w, level.w - half_w)
	goal.y = level.h * 0.5 if level.h <= half_h * 2.0 else clampf(goal.y, half_h, level.h - half_h)
	return goal


func _place_cam() -> void:
	cam.global_position = Vector3(_cam_at.x, _cam_at.y, VIEW_H * 0.5 / tan(deg_to_rad(CAM_FOV * 0.5)))
	cam.rotation = Vector3.ZERO


func _process(delta: float) -> void:
	var goal := _cam_goal()
	_cam_at.x = lerpf(_cam_at.x, goal.x, 1.0 - exp(-delta * 6.0))
	_cam_at.y = lerpf(_cam_at.y, goal.y, 1.0 - exp(-delta * 7.0))
	_place_cam()
