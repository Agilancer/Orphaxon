## The hero's body: the armoured model (assets/hero/hero.glb) and how its clips are put together.
##
## Two clips play at once, as the clips were made for (tools/blender/hero_anims.py): a BASE clip moves the hips and
## legs (stand, run, jump, fall, air_down, land, duck) and an AIM clip moves the chest, head and arms: the cannon carried
## (ready, and ready_run in step with the run) or one of the five firing poses. The somersault of a moving jump
## ("spin") takes the whole body.
##
## His legs are seen in true profile, so that a planted foot travels straight back along the floor: the run clip is
## not played at a rate but driven by the ground he covers, and its feet stay where they land. The turn of his
## chest toward the camera, and the kick of a shot, are added to the skeleton after the clips (Pose, below).
class_name Hero
extends Node3D

const SCENE := preload("res://assets/hero/hero.glb")
const HEIGHT := 1.78                  # metres tall in the game
const MODEL_HEIGHT := 0.82            # as modelled
const SCALE := HEIGHT / MODEL_HEIGHT
const BASES := ["stand", "run", "jump", "fall", "air_down", "land", "duck"]
const AIMS := ["ready", "ready_run", "aim_fwd", "aim_dup", "aim_up", "aim_ddown", "aim_down"]
const LOOPS := ["stand", "run", "duck", "spin", "ready", "ready_run"]
const CANNON := 0.262                 # elbow to muzzle, as modelled
const RUN_CLIP := 0.6                 # the run clip's length, seconds
const RUN_GROUND := 0.4 * SCALE / 0.28    # metres of floor one run cycle covers: a foot's travel on the ground over its share of the cycle
const CHEST_TWIST := 15.0             # degrees his chest is turned toward the camera
const AIM_FADE := 0.06                # seconds one aim eases into the next

var facing := 1
var skel: Skeleton3D
var tree: AnimationTree
var _model: Node3D
var _pose: Pose
var _base := ""
var _aim := ""
var _spin := 0.0
var _spinning := false
var _yaw := 0.0
var _phase := 0.0
var _forearm := -1
var _aim_tr: AnimationNodeTransition
var _snap := 0
var _twist_k := 1.0


func _ready() -> void:
	_model = SCENE.instantiate()
	_model.scale = Vector3.ONE * SCALE
	add_child(_model)
	var ap: AnimationPlayer = _model.find_child("AnimationPlayer", true, false)
	skel = _model.find_child("Skeleton3D", true, false)
	_forearm = _bone("RightForeArm")
	for n in LOOPS:
		ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	# layer 2 as well: his own lights (Game) fall on him alone
	for mi in _model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).layers = 3

	var bt := AnimationNodeBlendTree.new()
	var base := AnimationNodeTransition.new()
	base.xfade_time = 0.08
	for i in BASES.size():
		base.add_input(BASES[i])
		_clip(bt, "b_" + BASES[i], BASES[i])
	bt.add_node("base", base)
	bt.add_node("run_seek", AnimationNodeTimeSeek.new())
	bt.connect_node("run_seek", 0, "b_run")
	for i in BASES.size():
		bt.connect_node("base", i, "run_seek" if BASES[i] == "run" else "b_" + BASES[i])

	var aim := AnimationNodeTransition.new()
	aim.xfade_time = AIM_FADE
	_aim_tr = aim
	for i in AIMS.size():
		aim.add_input(AIMS[i])
		_clip(bt, "a_" + AIMS[i], AIMS[i])
	bt.add_node("aim", aim)
	bt.add_node("carry_seek", AnimationNodeTimeSeek.new())
	bt.connect_node("carry_seek", 0, "a_ready_run")
	for i in AIMS.size():
		bt.connect_node("aim", i, "carry_seek" if AIMS[i] == "ready_run" else "a_" + AIMS[i])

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

	_clip(bt, "spin", "spin")
	bt.add_node("spin_rate", AnimationNodeTimeScale.new())
	bt.connect_node("spin_rate", 0, "spin")
	bt.add_node("spin_seek", AnimationNodeTimeSeek.new())
	bt.connect_node("spin_seek", 0, "spin_rate")
	bt.add_node("whole", AnimationNodeBlend2.new())
	bt.connect_node("whole", 0, "mix")
	bt.connect_node("whole", 1, "spin_seek")
	bt.connect_node("output", 0, "whole")

	tree = AnimationTree.new()
	tree.tree_root = bt
	_model.add_child(tree)
	tree.anim_player = tree.get_path_to(ap)
	tree.root_node = tree.get_path_to(ap.get_node(ap.root_node))
	tree.active = true
	tree.set("parameters/mix/blend_amount", 1.0)
	tree.set("parameters/whole/blend_amount", 0.0)
	tree.set("parameters/spin_rate/scale", 1.5)        # a turn in a little over a quarter of a second

	_pose = Pose.new()
	_pose.spine = _bone("Spine")
	_pose.chest = _bone("Spine2")
	_pose.forearm = _forearm
	skel.add_child(_pose)
	set_base("stand")
	set_aim("ready")
	snap(1)


func _clip(bt: AnimationNodeBlendTree, node: String, anim: String) -> void:
	var an := AnimationNodeAnimation.new()
	an.animation = anim
	bt.add_node(node, an)


func _bone(suffix: String) -> int:
	for i in skel.get_bone_count():
		if skel.get_bone_name(i).trim_prefix("mixamorig_") == suffix:
			return i
	return -1


func set_base(n: String) -> void:
	if n != _base:
		_base = n
		tree.set("parameters/base/transition_request", n)


## The upper body's clip. A shot does not wait for the arm: with `at_once` the pose is taken on the spot, as a
## sprite changes frame, so the bolt leaves from where the cannon is.
func set_aim(n: String, at_once := false) -> void:
	if n != _aim:
		_aim = n
		if at_once:
			_aim_tr.xfade_time = 0.0
			_snap = 2
		tree.set("parameters/aim/transition_request", n)


## A shot: the cannon and chest are thrown back at once, and come forward again.
func recoil() -> void:
	_pose.kick = 1.0


## The somersault. It always begins from its upright frame, and ends at once rather than unwinding.
func set_spin(on: bool) -> void:
	if on and not _spinning:
		tree.set("parameters/spin_seek/seek_request", 0.0)
	_spinning = on


## The run is driven by the ground he covers (metres a second), so its feet stay where they land.
func run(speed: float, delta: float) -> void:
	_phase = fposmod(_phase + delta * speed / RUN_GROUND, 1.0)
	tree.set("parameters/run_seek/seek_request", _phase * RUN_CLIP)
	tree.set("parameters/carry_seek/seek_request", _phase * RUN_CLIP)


func snap(dir: int) -> void:
	facing = dir
	_yaw = PI * 0.5 * dir
	_model.rotation.y = _yaw


## The cannon's mouth, in the world.
func muzzle() -> Vector3:
	if _forearm < 0:
		return global_position + Vector3(0, 1.2, 0)
	var xf := skel.global_transform * skel.get_bone_global_pose(_forearm)
	return xf.origin + xf.basis.y.normalized() * CANNON * SCALE


func _process(delta: float) -> void:
	_spin = move_toward(_spin, 1.0 if _spinning else 0.0, delta * (16.0 if _spinning else 40.0))
	tree.set("parameters/whole/blend_amount", _spin)
	if _snap > 0:
		_snap -= 1
		if _snap == 0:
			_aim_tr.xfade_time = AIM_FADE
	# he faces along the tunnel, and turns through facing the camera (yaw 0), never through showing it his back
	_yaw = lerpf(_yaw, PI * 0.5 * facing, 1.0 - exp(-delta * 18.0))
	_model.rotation.y = _yaw
	# his chest toward the camera, whichever way he faces (none of it in the somersault, or square on in the turn).
	# Facing right the cannon is the arm nearer the camera, and the turn draws its shoulder back: raised, the arm
	# would cover his helmet, and hung straight down it would lie against his body. So for those aims the turn is
	# left out on that side.
	var clear := _aim == "aim_up" or _aim == "aim_dup" or _aim == "aim_down"
	_twist_k = move_toward(_twist_k, 0.0 if clear and _yaw > 0.0 else 1.0, delta * 10.0)
	_pose.twist = -deg_to_rad(CHEST_TWIST) * sin(_yaw) * (1.0 - _spin) * _twist_k
	_pose.kick = maxf(0.0, _pose.kick - delta * 7.5)


## What is added to the skeleton after the clips: the chest's turn toward the camera, and a shot's kick.
class Pose extends SkeletonModifier3D:
	var spine := -1
	var chest := -1
	var forearm := -1
	var twist := 0.0
	var kick := 0.0

	func _process_modification_with_delta(_delta: float) -> void:
		var sk := get_skeleton()
		if sk == null:
			return
		if absf(twist) > 0.0001:
			_turn(sk, spine, Vector3.UP, twist * 0.55)
			_turn(sk, chest, Vector3.UP, twist * 0.45)
		if kick > 0.0:
			# sharp out, eased back
			var k := kick * kick
			_turn(sk, chest, Vector3.RIGHT, -0.045 * k)
			_turn(sk, forearm, Vector3.RIGHT, -0.16 * k)

	func _turn(sk: Skeleton3D, bone: int, axis: Vector3, angle: float) -> void:
		if bone < 0:
			return
		var g := sk.get_bone_global_pose(bone)
		g.basis = Basis(axis, angle) * g.basis
		sk.set_bone_global_pose(bone, g)
