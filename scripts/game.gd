## What every way of playing has in common: the hero, the stage he is on, the camera and the buttons. The game itself is
## World; the old test area is TestArea.
class_name Game
extends Node3D

static var inst: Game

const CAM_FOV := 30.0

var playing := true                # false while the title is up, or a page is being read: he answers to nothing
var level: Stage
var player: Player
var cam: Camera3D


func _init() -> void:
	inst = self


func _setup_input() -> void:
	var keys := {
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT], "move_up": [KEY_W, KEY_UP], "move_down": [KEY_S, KEY_DOWN],
		"jump": [KEY_SPACE, KEY_K, KEY_Z], "shoot": [KEY_J, KEY_X], "use": [KEY_E, KEY_ENTER], "map": [KEY_M, KEY_TAB],
		"dash": [KEY_SHIFT, KEY_L], "missile": [KEY_I, KEY_V], "beam": [KEY_Q, KEY_C],
		"beam_1": [KEY_1], "beam_2": [KEY_2], "beam_3": [KEY_3], "beam_4": [KEY_4], "beam_5": [KEY_5],
	}
	var buttons := {
		"move_left": [JOY_BUTTON_DPAD_LEFT], "move_right": [JOY_BUTTON_DPAD_RIGHT], "move_up": [JOY_BUTTON_DPAD_UP], "move_down": [JOY_BUTTON_DPAD_DOWN],
		"jump": [JOY_BUTTON_A], "shoot": [JOY_BUTTON_X, JOY_BUTTON_RIGHT_SHOULDER], "use": [JOY_BUTTON_Y], "map": [JOY_BUTTON_BACK],
		"dash": [JOY_BUTTON_B], "missile": [JOY_BUTTON_LEFT_SHOULDER], "beam": [JOY_BUTTON_RIGHT_STICK],
	}
	var axes := {"move_left": [JOY_AXIS_LEFT_X, -1.0], "move_right": [JOY_AXIS_LEFT_X, 1.0], "move_up": [JOY_AXIS_LEFT_Y, -1.0], "move_down": [JOY_AXIS_LEFT_Y, 1.0],
		"beam": [JOY_AXIS_TRIGGER_RIGHT, 1.0], "dash": [JOY_AXIS_TRIGGER_LEFT, 1.0]}
	for action in keys:
		if InputMap.has_action(action):
			InputMap.erase_action(action)
		InputMap.add_action(action, 0.5 if action == "dash" or action == "beam" else 0.3)
		for k in keys[action]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(action, e)
		for b in buttons.get(action, []):
			var e := InputEventJoypadButton.new()
			e.button_index = b
			InputMap.action_add_event(action, e)
		if axes.has(action):
			var e := InputEventJoypadMotion.new()
			e.axis = axes[action][0]
			e.axis_value = axes[action][1]
			InputMap.action_add_event(action, e)
