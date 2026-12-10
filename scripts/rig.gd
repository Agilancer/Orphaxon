## Moving bones by code: for the monsters that came without moves, and to lay a gesture over a move. The monsters' own
## space has +X ahead of them, +Y up and +Z at their right hand.
class_name Rig
extends SkeletonModifier3D

## What is asked of the skeleton after its clips: bone -> [axis, angle] turns, and an arm to hold out.
var turns := {}                       # bone index -> Array of [axis in the skeleton's space, radians]
var reach := 0.0                      # 0 to 1: the right arm held out ahead, hand open, as one does to shake hands
var reach_up := 0.0                   # radians the arm is raised above level
var look := Vector2.ZERO              # the head's turn: x to its left or right, y up or down
var _arm := PackedInt32Array()
var _head := -1


func _ready() -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	_head = sk.find_bone("Head")
	for b in ["R_Upperarm", "R_Forearm", "R_Hand", "R_Mid1"]:
		_arm.append(sk.find_bone(b))


func _process_modification_with_delta(_d: float) -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	for b: int in turns:
		for t: Array in turns[b]:
			turn(sk, b, t[0], t[1])
	if _head >= 0 and look != Vector2.ZERO:
		turn(sk, _head, Vector3.UP, look.x)
		turn(sk, _head, Vector3.BACK, look.y)
	if reach > 0.0 and _arm.size() == 4 and _arm[0] >= 0:
		var a := reach_up
		point(sk, _arm[0], _arm[1], Vector3(cos(a - 0.55), sin(a - 0.55), 0.05), reach)
		point(sk, _arm[1], _arm[2], Vector3(cos(a + 0.12), sin(a + 0.12), -0.10), reach)
		point(sk, _arm[2], _arm[3], Vector3(cos(a), sin(a), -0.05), reach)


## Turns a bone, as it stands now, about an axis of the skeleton's space.
static func turn(sk: Skeleton3D, b: int, axis: Vector3, angle: float) -> void:
	var g := sk.get_bone_global_pose(b).basis.orthonormalized()
	_give(sk, b, Basis(axis, angle) * g)


## Turns a bone so that its child lies along `dir`.
static func point(sk: Skeleton3D, b: int, child: int, dir: Vector3, k: float) -> void:
	var g := sk.get_bone_global_pose(b)
	var now := (sk.get_bone_global_pose(child).origin - g.origin).normalized()
	var q := Quaternion(now, dir.normalized())
	_give(sk, b, Basis(Quaternion.IDENTITY.slerp(q, k)) * g.basis.orthonormalized())


static func _give(sk: Skeleton3D, b: int, g: Basis) -> void:
	var p := sk.get_bone_parent(b)
	var pb := sk.get_bone_global_pose(p).basis.orthonormalized() if p >= 0 else Basis.IDENTITY
	sk.set_bone_pose_rotation(b, (pb.inverse() * g).get_rotation_quaternion())
