## The hero's body: the armoured model (assets/hero/hero.glb) and how its clips are put together.
##
## Two clips play at once, as the clips were made for (tools/blender/hero_anims.py): a BASE clip moves the hips and
## legs (stand, run, jump, fall, land, duck) and an AIM clip moves the chest, head and arms (forward, 45 up, up,
## 45 down, down), so he can run, jump or kneel while the cannon points any of five ways. Restarting the aim clip is
## a shot's recoil. The somersault of a moving jump ("spin") takes the whole body.
##
## The model faces +Z; it is turned to face right or left, a little toward the camera either way, and passes through
## facing the camera as it turns.
class_name Hero
extends Node3D

const SCENE := preload("res://assets/hero/hero.glb")
const HEIGHT := 1.78                  # metres tall in the game
const MODEL_HEIGHT := 0.82            # as modelled
const TURNED := 62.0                  # degrees from facing the camera when he faces along the hallway
const BASES := ["stand", "run", "jump", "fall", "land", "duck"]
const AIMS := ["aim_fwd", "aim_dup", "aim_up", "aim_ddown", "aim_down"]
const LOOPS := ["stand", "run", "duck", "spin"]
const CANNON := 0.262                 # elbow to muzzle, as modelled

var facing := 1
var skel: Skeleton3D
var tree: AnimationTree
var _model: Node3D
var _base := ""
var _aim := ""
var _spin := 0.0
var _spinning := false
var _yaw := 0.0
var _forearm := -1


func _ready() -> void:
	_model = SCENE.instantiate()
	_model.scale = Vector3.ONE * (HEIGHT / MODEL_HEIGHT)
	add_child(_model)
	var ap: AnimationPlayer = _model.find_child("AnimationPlayer", true, false)
	skel = _model.find_child("Skeleton3D", true, false)
	for i in skel.get_bone_count():
		if skel.get_bone_name(i).ends_with("RightForeArm"):
			_forearm = i
	for n in LOOPS:
		ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR

	var bt := AnimationNodeBlendTree.new()
	var base := AnimationNodeTransition.new()
	base.xfade_time = 0.09
	for i in BASES.size():
		base.add_input(BASES[i])
		var an := AnimationNodeAnimation.new()
		an.animation = BASES[i]
		bt.add_node("b_" + BASES[i], an)
	bt.add_node("base", base)
	var rate := AnimationNodeTimeScale.new()
	bt.add_node("run_rate", rate)
	bt.connect_node("run_rate", 0, "b_run")
	for i in BASES.size():
		bt.connect_node("base", i, "run_rate" if BASES[i] == "run" else "b_" + BASES[i])

	var aim := AnimationNodeTransition.new()
	aim.xfade_time = 0.07
	aim.allow_transition_to_self = true
	for i in AIMS.size():
		aim.add_input(AIMS[i])
		aim.set_input_reset(i, true)
		var an := AnimationNodeAnimation.new()
		an.animation = AIMS[i]
		bt.add_node("a_" + AIMS[i], an)
	bt.add_node("aim", aim)
	for i in AIMS.size():
		bt.connect_node("aim", i, "a_" + AIMS[i])

	# the aim clip owns the chest, head and arms; the hips, the lowest spine bone and the legs stay the base clip's
	# (the exported clips carry every bone, so the bones are picked here by name)
	var mix := AnimationNodeBlend2.new()
	mix.filter_enabled = true
	var fwd := ap.get_animation("aim_fwd")
	for t in fwd.get_track_count():
		var path := fwd.track_get_path(t)
		var bone := path.get_concatenated_subnames().trim_prefix("mixamorig_")
		if not (bone == "Hips" or bone == "Spine" or bone.contains("Leg") or bone.contains("Foot") or bone.contains("Toe")):
			mix.set_filter_path(path, true)
	bt.add_node("mix", mix)
	bt.connect_node("mix", 0, "base")
	bt.connect_node("mix", 1, "aim")

	var spin := AnimationNodeAnimation.new()
	spin.animation = "spin"
	bt.add_node("spin", spin)
	var spin_rate := AnimationNodeTimeScale.new()
	bt.add_node("spin_rate", spin_rate)
	bt.connect_node("spin_rate", 0, "spin")
	var whole := AnimationNodeBlend2.new()
	bt.add_node("whole", whole)
	bt.connect_node("whole", 0, "mix")
	bt.connect_node("whole", 1, "spin_rate")
	bt.connect_node("output", 0, "whole")

	tree = AnimationTree.new()
	tree.tree_root = bt
	_model.add_child(tree)
	tree.anim_player = tree.get_path_to(ap)
	tree.root_node = tree.get_path_to(ap.get_node(ap.root_node))
	tree.active = true
	tree.set("parameters/mix/blend_amount", 1.0)
	tree.set("parameters/whole/blend_amount", 0.0)
	tree.set("parameters/run_rate/scale", 1.0)
	tree.set("parameters/spin_rate/scale", 2.1)
	set_base("stand")
	set_aim("aim_fwd")
	snap(1)


func set_base(n: String) -> void:
	if n != _base:
		_base = n
		tree.set("parameters/base/transition_request", n)


func set_aim(n: String) -> void:
	if n != _aim:
		_aim = n
		tree.set("parameters/aim/transition_request", n)


## A shot: the aim clip starts again from its kicked-back first frame.
func recoil() -> void:
	tree.set("parameters/aim/transition_request", _aim)


func set_spin(on: bool) -> void:
	_spinning = on


func run_rate(x: float) -> void:
	tree.set("parameters/run_rate/scale", x)


func snap(dir: int) -> void:
	facing = dir
	_yaw = deg_to_rad(TURNED) * dir
	_model.rotation.y = _yaw


## The cannon's mouth, in the world.
func muzzle() -> Vector3:
	if _forearm < 0:
		return global_position + Vector3(0, 1.2, 0)
	var xf := skel.global_transform * skel.get_bone_global_pose(_forearm)
	return xf.origin + xf.basis.y.normalized() * CANNON * (HEIGHT / MODEL_HEIGHT)


func _process(delta: float) -> void:
	_spin = move_toward(_spin, 1.0 if _spinning else 0.0, delta * (14.0 if _spinning else 9.0))
	tree.set("parameters/whole/blend_amount", _spin)
	# in the somersault he is seen square from the side; otherwise turned a little toward the camera
	var want := deg_to_rad(90.0 if _spinning else TURNED) * facing
	_yaw = lerp_angle(_yaw, want, 1.0 - exp(-delta * 18.0))
	_model.rotation.y = _yaw
