## The hero's body: the armoured model (assets/hero/hero.glb) and how its clips are put together.
##
## Two clips play at once, as the clips were made for (tools/blender/hero_anims.py): a BASE clip moves the hips and
## legs (stand, run, jump, fall, air_down, land, duck) and an AIM clip moves the chest, head and arms: the cannon carried
## (ready, and ready_run in step with the run) or one of the five firing poses. The somersault of a moving jump
## ("spin") takes the whole body.
##
## His legs are seen in true profile, so that a planted foot travels straight back along the floor: the run clip is
## not played at a rate but driven by the ground he covers, and its feet stay where they land. Three things are
## added to the skeleton after the clips (Pose, below): the turn of his chest toward the camera; the cannon brought
## exactly onto the line of his aim, whatever his legs and the lean of his run are doing to his chest; and the
## kick of a shot.
##
## A shot is asked for with shoot(): `fired` then gives the place of the cannon's mouth as it is drawn that frame,
## with all of the above in it, so the bolt starts at the mouth and flies along the barrel.
class_name Hero
extends Node3D

## The cannon's mouth, in the world, on the frame a shot asked for with shoot() leaves it.
signal fired(mouth: Vector3)

const SCENE := preload("res://assets/hero/hero.glb")
const HEIGHT := 1.78                  # metres tall in the game
const MODEL_HEIGHT := 0.82            # as modelled
const SCALE := HEIGHT / MODEL_HEIGHT
const BASES := ["stand", "run", "jump", "fall", "air_down", "land", "duck"]
const AIMS := ["ready", "ready_run", "aim_fwd", "aim_dup", "aim_up", "aim_ddown", "aim_down"]
const LOOPS := ["stand", "run", "duck", "spin", "ready", "ready_run"]
const MOUTH := Vector3(0.0193, 0.2442, 0.0196)   # the middle of the cannon's mouth in the forearm bone's own space, as modelled (hero_anims.py cannon_bone)
const RUN_CLIP := 0.6                 # the run clip's length, seconds
const RUN_GROUND := 0.48 * SCALE / 0.26   # metres of floor one run cycle covers: a foot's travel on the ground over its share of the cycle
const CHEST_TWIST := 15.0             # degrees his chest is turned toward the camera
const AIM_FADE := 0.06                # seconds one aim eases into the next
const FIRING := ["aim_fwd", "aim_dup", "aim_up", "aim_ddown", "aim_down"]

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
var _base_tr: AnimationNodeTransition
var _snap := 0
var _twist_k := 1.0
var _hold_in := 0.0                   # seconds until the hold on his aim begins to come on
var _sleeves: Array[MeshInstance3D] = []
var _behind := ShaderMaterial.new()    # his shape, where something large is in front of him
var _shot := 0                        # frames left for a shot asked for to leave (it leaves when the skeleton is next posed)


func _ready() -> void:
	_model = SCENE.instantiate()
	_model.scale = Vector3.ONE * SCALE
	add_child(_model)
	var ap: AnimationPlayer = _model.find_child("AnimationPlayer", true, false)
	skel = _model.find_child("Skeleton3D", true, false)
	_forearm = _bone("RightForeArm")
	for n in LOOPS:
		ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	_behind.shader = load("res://shaders/behind.gdshader")
	# layer 2 as well: his own lights (Game) fall on him alone
	for mi in _model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).layers = 3
		(mi as MeshInstance3D).material_overlay = _behind
		for i in (mi as MeshInstance3D).mesh.get_surface_count():
			((mi as MeshInstance3D).get_active_material(i) as BaseMaterial3D).metallic_specular = 0.12      # see Player.lamp
		_sleeve(mi)

	var bt := AnimationNodeBlendTree.new()
	var base := AnimationNodeTransition.new()
	base.xfade_time = 0.08
	_base_tr = base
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
	_pose.chest_low = _bone("Spine1")
	_pose.chest = _bone("Spine2")
	_pose.neck = _bone("Neck")
	_pose.forearm = _forearm
	skel.add_child(_pose)
	skel.skeleton_updated.connect(_posed)
	set_base("stand")
	set_aim("ready")
	snap(1)


## The part of him that is the cannon, once more, a hair larger and with a paint of its own (arm.gdshader): it is shown
## while a head is on.
## While he fights something larger than he is, he can be seen through it.
func seen_through(on: bool) -> void:
	_behind.set_shader_parameter("shown", 1.0 if on else 0.0)


func _sleeve(of: MeshInstance3D) -> void:
	var skin := of.skin
	if skin == null or _forearm < 0:
		return
	var mine := {}
	for i in skin.get_bind_count():
		var b := skin.get_bind_bone(i)
		if b < 0:
			b = skel.find_bone(skin.get_bind_name(i))
		while b >= 0 and b != _forearm:
			b = skel.get_bone_parent(b)
		if b == _forearm:
			mine[i] = true
	for si in of.mesh.get_surface_count():
		var arr: Array = of.mesh.surface_get_arrays(si)
		var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		var n: int = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		var per := bones.size() / n
		var share := PackedColorArray()
		share.resize(n)
		for v in n:
			var w := 0.0
			for k in per:
				if mine.has(bones[v * per + k]):
					w += weights[v * per + k]
			share[v] = Color(w, 0, 0)
		var idx := PackedInt32Array()
		var all: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		for t in all.size() / 3:
			if maxf(maxf(share[all[t * 3]].r, share[all[t * 3 + 1]].r), share[all[t * 3 + 2]].r) > 0.4:
				idx.append_array([all[t * 3], all[t * 3 + 1], all[t * 3 + 2]])
		if idx.is_empty():
			continue
		arr[Mesh.ARRAY_COLOR] = share
		arr[Mesh.ARRAY_INDEX] = idx
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if per == 8 else 0)
		var own := of.get_active_material(si) as BaseMaterial3D
		var sm := ShaderMaterial.new()
		sm.shader = load("res://shaders/arm.gdshader")
		sm.set_shader_parameter("albedo_tex", own.albedo_texture)
		sm.set_shader_parameter("normal_tex", own.normal_texture)
		sm.set_shader_parameter("orm_tex", own.roughness_texture)
		var mi := MeshInstance3D.new()
		mi.name = "Sleeve"
		mi.mesh = m
		mi.skin = skin
		mi.material_override = sm
		mi.layers = 3
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		of.get_parent().add_child(mi)
		mi.transform = of.transform
		mi.skeleton = mi.get_path_to(skel)
		_sleeves.append(mi)


## The colour of the cannon's armour; none (alpha 0) leaves it as it was made.
func set_arm(paint: Color, light: Color) -> void:
	for mi in _sleeves:
		mi.visible = paint.a > 0.0
		var m := mi.material_override as ShaderMaterial
		m.set_shader_parameter("paint", paint)
		m.set_shader_parameter("light", light)
		if paint.a > 0.0 and is_inside_tree():
			var tw := mi.create_tween()
			tw.tween_method(func(v: float) -> void: m.set_shader_parameter("lit", v), 1.0, 0.0, 0.5)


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
		# out of the sprint he plants and stands almost at once (a slow blend would slide his feet together)
		_base_tr.xfade_time = 0.03 if _base == "run" and n == "stand" else 0.08
		_base = n
		tree.set("parameters/base/transition_request", n)


## The upper body's clip. A shot does not wait for the arm: with `at_once` the pose is taken on the spot, as a
## sprite changes frame, so the bolt leaves from where the cannon is. One firing pose gives way to another on the
## spot as well (the cannon is being held to the line of his aim, and a pose half way between two aims is on
## neither). Up from the carry into an aim, and back down to the carry, he eases.
func set_aim(n: String, at_once := false) -> void:
	if n != _aim:
		var was := _aim in FIRING
		var now := n in FIRING
		_aim = n
		if now and (at_once or was):
			_aim_tr.xfade_time = 0.0
			_snap = 2
			_pose.lock = 1.0
			_pose.fade = 0.0
			_hold_in = 0.0
		elif now:
			_pose.lock = 0.0                # the hold comes on once the arm has come up (it would fight the arm on its way)
			_pose.fade = 0.0
			_hold_in = AIM_FADE
		elif was:
			_pose.lock = 0.0                # the hold lets go: what it was adding is eased away with the pose
			_pose.fade = 1.0
		tree.set("parameters/aim/transition_request", n)


## Where the cannon is to point: the angle of his aim above the level, in radians (below it: negative).
func set_aim_angle(a: float) -> void:
	_pose.aim = a


## A shot: `fired` follows, with the cannon's mouth, as soon as the skeleton is posed (this frame), and the kick
## after it.
func shoot() -> void:
	_shot = 2
	# out of the somersault at once, not over a few frames: the cannon is where the firing pose puts it as the
	# bolt leaves
	_spinning = false
	_spin = 0.0
	tree.set("parameters/whole/blend_amount", 0.0)
	_pose.kick = 0.0                # whatever is left of the last shot's kick: the barrel is on the line as this one leaves


func _posed() -> void:
	if _shot > 0:
		_shot = 0
		fired.emit(muzzle())
		_pose.kick = 1.0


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
	if _model.is_inside_tree():
		_model.reset_physics_interpolation()       # at once: not swept round between two steps


## The turn is made on the game's clock (and drawn smoothly between its steps), like everything else that moves him.
func _physics_process(delta: float) -> void:
	# he faces along the tunnel, and turns through facing the camera (yaw 0), never through showing it his back
	_yaw = lerpf(_yaw, PI * 0.5 * facing, 1.0 - exp(-delta * 18.0))
	_model.rotation.y = _yaw


## The cannon's mouth, in the world.
func muzzle() -> Vector3:
	if _forearm < 0:
		return global_position + Vector3(0, 1.2, 0)
	# where the skeleton is drawn this frame (between two steps of the game's clock), not where the last step left it
	var xf := skel.get_global_transform_interpolated() * skel.get_bone_global_pose(_forearm)
	return xf * MOUTH


func _process(delta: float) -> void:
	_spin = move_toward(_spin, 1.0 if _spinning else 0.0, delta * (16.0 if _spinning else 40.0))
	tree.set("parameters/whole/blend_amount", _spin)
	if _snap > 0:
		_snap -= 1
		if _snap == 0:
			_aim_tr.xfade_time = AIM_FADE
	# his chest toward the camera, whichever way he faces (none of it in the somersault, or square on in the turn).
	# Facing right the cannon is the arm nearer the camera, and the turn draws its shoulder back: raised, the arm
	# would cover his helmet, and hung straight down it would lie against his body. So for those aims the turn is
	# left out on that side.
	var clear := _aim == "aim_up" or _aim == "aim_dup" or _aim == "aim_down"
	_twist_k = move_toward(_twist_k, 0.0 if clear and _yaw > 0.0 else 1.0, delta * 10.0)
	_pose.twist = -deg_to_rad(CHEST_TWIST) * sin(_yaw) * (1.0 - _spin) * _twist_k
	_pose.kick = maxf(0.0, _pose.kick - delta * 7.5)
	# the cannon is held on the line of his aim while he is in a firing pose
	if _aim in FIRING:
		_hold_in = maxf(0.0, _hold_in - delta)
		if _hold_in <= 0.0:
			_pose.lock = move_toward(_pose.lock, 1.0, delta * 12.0)
	_pose.fade = move_toward(_pose.fade, 0.0, delta * 12.0)
	if _shot > 0:
		_shot -= 1
		if _shot == 0:                  # the skeleton was not posed again: from where the cannon is
			fired.emit(muzzle())
			_pose.kick = 1.0


## What is added to the skeleton after the clips: the chest's turn toward the camera, the cannon brought onto the
## line of his aim, and a shot's kick.
class Pose extends SkeletonModifier3D:
	var spine := -1
	var chest_low := -1
	var chest := -1
	var neck := -1
	var forearm := -1
	var twist := 0.0
	var kick := 0.0
	var aim := 0.0                # the angle of his aim above the level
	var lock := 0.0               # how firmly the cannon is held to it (0: the clip's own pose)
	var fade := 0.0               # after the hold lets go: how much of what it was last adding is still there
	var held := 0.0               # what the hold last added to his chest, radians

	func _process_modification_with_delta(_delta: float) -> void:
		var sk := get_skeleton()
		if sk == null:
			return
		if absf(twist) > 0.0001:
			_turn(sk, spine, Vector3.UP, twist * 0.55)
			_turn(sk, chest, Vector3.UP, twist * 0.45)
		if lock > 0.0 and forearm >= 0:
			# how far the cannon is off the line, up or down, and the chest turned by that much: both arms and
			# the head go with it, so the hand on the barrel stays on it, and the neck gives most of it back
			# (measured three times: his chest is turned toward the camera, so one turn falls a little short)
			held = 0.0
			for go in 3:
				var f := sk.get_bone_global_pose(forearm).basis.y.normalized()
				var ahead := Vector2(f.x, f.z).length() * (1.0 if f.z >= 0.0 else -1.0)      # behind him: past upright
				var off := clampf(wrapf(aim - atan2(f.y, ahead), -PI, PI), -0.6, 0.6) * lock
				_lean(sk, off)
				held += off
		elif fade > 0.0 and absf(held) > 0.0001:
			# the hold has let go: what it was adding goes with the pose it was added to, not all at once
			_lean(sk, held * fade)
		if kick > 0.0:
			# sharp out, eased back
			var k := kick * kick
			_turn(sk, chest, Vector3.RIGHT, -0.045 * k)
			_turn(sk, forearm, Vector3.RIGHT, -0.16 * k)

	func _lean(sk: Skeleton3D, off: float) -> void:
		_turn(sk, chest_low, Vector3.RIGHT, -off * 0.5)
		_turn(sk, chest, Vector3.RIGHT, -off * 0.5)
		_turn(sk, neck, Vector3.RIGHT, off * 0.6)

	func _turn(sk: Skeleton3D, bone: int, axis: Vector3, angle: float) -> void:
		if bone < 0:
			return
		var g := sk.get_bone_global_pose(bone)
		g.basis = Basis(axis, angle) * g.basis
		sk.set_bone_global_pose(bone, g)
