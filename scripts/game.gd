## Orphaxon's test area: builds the tunnel of caves and the white room, puts the hero at the tunnel's start, and
## follows him with the camera. Nothing else.
class_name Game
extends Node3D

static var inst: Game

const VIEW_HALL := 9.0            # metres the camera shows from top to bottom in the tunnel
const VIEW_ROOM := 11.0           # and in the room, where it draws back
const CAM_FOV := 30.0

var level: Level
var player: Player
var cam: Camera3D
var _cam_at := Vector2.ZERO
var _view := VIEW_HALL
var _floor_y := 0.0               # the height he last stood at: the camera rides this, not every jump
var _lead := 1.0                  # how far ahead of him the camera looks, eased from one side to the other as he turns
var _rim: DirectionalLight3D
var _contact: MeshInstance3D      # the dark under his feet in the tunnel
var _contact_mat: StandardMaterial3D


func _init() -> void:
	inst = self


func _ready() -> void:
	_setup_input()
	# A white room needs shade to have any shape: little light from everywhere, one strong light from above and
	# toward the camera that casts shadows down and back onto the floor and the far wall, and a pale sky that
	# exists only to be mirrored in the spheres (bright overhead, a dark band at the floor).
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.012, 0.011, 0.014)          # the dark round the caves (nothing of it shows in the room)
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(1.0, 1.0, 1.0)
	sm.sky_horizon_color = Color(0.8, 0.83, 0.88)
	sm.sky_curve = 0.25
	sm.ground_horizon_color = Color(0.16, 0.17, 0.2)
	sm.ground_bottom_color = Color(0.62, 0.65, 0.7)
	sm.ground_curve = 0.06
	sm.sun_angle_max = 0.0
	sm.sky_energy_multiplier = 1.25
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.96, 0.97, 1.0)
	env.ambient_light_energy = 0.41
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR      # the values below are chosen so that nothing but a floor's top nears white
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-37.0, -20.0, 0.0)
	sun.light_energy = 0.29
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 46.0
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 1.0
	sun.shadow_blur = 1.6
	sun.shadow_opacity = 0.62
	add_child(sun)
	RenderingServer.directional_shadow_atlas_set_size(2048 if TouchPad.on_phone() else 4096, true)
	# straight down, with no shadow: it reaches only what faces up, so what he walks on is the brightest thing here
	var top := DirectionalLight3D.new()
	top.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	top.light_energy = 0.11
	top.light_specular = 0.0
	top.shadow_enabled = false
	add_child(top)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-18.0, 150.0, 0.0)
	fill.light_color = Color(0.8, 0.88, 1.0)
	fill.light_energy = 0.22
	fill.light_specular = 0.0
	fill.shadow_enabled = false
	add_child(fill)
	# on the hero alone (layer 2): a cool light from behind and above, to edge his helmet, shoulders and cannon
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-38.0, 172.0, 0.0)
	rim.light_color = Color(0.7, 0.86, 1.0)
	rim.light_energy = 2.6
	rim.light_cull_mask = 2
	rim.shadow_enabled = false
	add_child(rim)
	_rim = rim

	cam = Camera3D.new()
	cam.fov = CAM_FOV
	cam.near = 1.0
	cam.far = 90.0
	# The game's clock ticks 60 times a second whatever the screen's rate; what moves on it (he, the bolts, the
	# spheres) is drawn smoothly between ticks (project setting physics_interpolation). The camera is moved every
	# frame from where he is drawn, so it is left out of that.
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(cam)
	cam.make_current()

	level = Level.new()
	level.setup()
	add_child(level)
	player = Player.new()
	player.name = "Player"
	add_child(player)
	player.place(level.start)
	_floor_y = level.start.y
	_cam_at = _cam_goal()
	_place_cam()
	# The first bolt, flash and burst would each stop the game for a moment while their looks are made ready. One of
	# each is set off now, far behind the rock in front of the camera, where it is drawn but cannot be seen.
	var hidden := level.start + Vector3(3.0, 2.0, -30.0)
	Shot.fire(level, hidden, Vector2.RIGHT, 0.1).life = 0.15
	Shot.muzzle_flash(level, hidden, 0.0)
	Shot.flash(level, hidden, 0.5)
	Shot.impact(level, hidden)

	# In the tunnel his shadow is lost on the dark rock, so there he has a soft dark patch under his feet instead.
	var grad := Gradient.new()
	grad.set_color(0, Color(0, 0, 0, 1))
	grad.set_color(1, Color(0, 0, 0, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 64
	tex.height = 64
	_contact_mat = StandardMaterial3D.new()
	_contact_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_contact_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_contact_mat.albedo_texture = tex
	var disc := QuadMesh.new()
	disc.size = Vector2(1.7, 1.2)
	disc.orientation = PlaneMesh.FACE_Y
	_contact = MeshInstance3D.new()
	_contact.mesh = disc
	_contact.material_override = _contact_mat
	_contact.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_contact.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF      # placed every frame, like the camera
	add_child(_contact)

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


## Where the camera wants to be: a little ahead of him, and at the height he last stood at rather than following
## every jump (it follows him in the air only when he nears the top or bottom of the picture), kept inside the map.
func _cam_goal() -> Vector2:
	var half_h := _view * 0.5
	var vs := get_viewport().get_visible_rect().size
	var half_w := half_h * vs.x / maxf(1.0, vs.y)
	var p := _drawn()
	if player.is_on_floor():
		_floor_y = p.y
	var y := _floor_y + _view * 0.24
	y = clampf(y, p.y + 1.0 - half_h * 0.55, p.y + 1.0 + half_h * 0.62)
	var goal := Vector2(p.x + _lead * 1.6, y)
	# at the tunnel's far end the picture stops a little short of the rock's end, so that nothing past it shows
	# behind the cave's back wall
	goal.x = clampf(goal.x, level.x_min + half_w * 1.12, level.w - half_w)
	goal.y = level.h * 0.5 if level.h <= half_h * 2.0 else clampf(goal.y, half_h, level.h - half_h)
	return goal


## Where he is drawn this frame: between two ticks of the game's clock.
func _drawn() -> Vector3:
	return player.get_global_transform_interpolated().origin


func _place_cam() -> void:
	cam.global_position = Vector3(_cam_at.x, _cam_at.y, _view * 0.5 / tan(deg_to_rad(CAM_FOV * 0.5)))
	cam.rotation = Vector3.ZERO


func _process(delta: float) -> void:
	var p := _drawn()
	var want := VIEW_ROOM if p.x > level.room_x + 1.5 else VIEW_HALL
	_view = lerpf(_view, want, 1.0 - exp(-delta * 2.2))
	# The camera keeps him at a fixed place in the picture along the way he runs (anything looser shows as him
	# sliding about the screen); only the look ahead swings over, slowly, when he turns.
	_lead = lerpf(_lead, float(player.facing), 1.0 - exp(-delta * 2.5))
	var goal := _cam_goal()
	_cam_at.x = lerpf(_cam_at.x, goal.x, 1.0 - exp(-delta * 14.0))
	_cam_at.y = lerpf(_cam_at.y, goal.y, 1.0 - exp(-delta * 5.0))
	_place_cam()
	# On the dark rock of the tunnel his own lights are turned up, so his whole outline stands off it, and the patch
	# under his feet is shown; both ease out through the doorway into the room.
	var deep := clampf(-p.x / 3.0, 0.0, 1.0)
	_rim.light_energy = lerpf(2.6, 4.2, deep)
	player.lamp.light_energy = lerpf(5.0, 5.5, deep)
	_contact.visible = deep > 0.0
	if _contact.visible:
		var ground := level.cave_floor(p.x)
		var up := maxf(0.0, p.y - ground)
		_contact.position = Vector3(p.x, ground + 0.07, 0.0)
		_contact.rotation.z = atan2(level.cave_floor(p.x + 0.4) - level.cave_floor(p.x - 0.4), 0.8)
		_contact.scale = Vector3.ONE * (1.0 + up * 0.12)
		_contact_mat.albedo_color = Color(1, 1, 1, 0.75 * deep * clampf(1.0 - up / 3.0, 0.0, 1.0))
