## The diver's body: a hard-shell salvage suit put together from simple solids, moved by code. He is built facing +X
## with his feet at the origin; the whole figure turns to face left or right, a little toward the camera either way.
## Legs swing from the hips and bend at the knee; both arms carry the caster, and turn with it to where he aims.
class_name HeroModel
extends Node3D

const HIP_Y := 0.9
const TURN := 0.42                    # how far he stands turned toward the camera, radians
const SIZE := 1.08                    # drawn a little larger than the body the world collides with

var blink := false
var _rig: Node3D
var _hips: Node3D
var _torso: Node3D
var _head: Node3D
var _aimer: Node3D
var _gun: Node3D
var _thigh: Array[Node3D] = []
var _knee: Array[Node3D] = []
var _scarf: Array[Node3D] = []
var _muzzle: MeshInstance3D
var _core: MeshInstance3D
var _phase := 0.0
var _t := 0.0
var _kick := 0.0
var _squash := 0.0
var _aim_a := 0.0
var _yaw := -TURN
var _lean := 0.0
var _crouch := 0.0
var _air := 0.0


func _init() -> void:
	var shell := Art.mat("suit_shell", Color(0.82, 0.86, 0.88), 0.35, 0.2)
	var teal := Art.mat("suit_teal", Color(0.08, 0.42, 0.46), 0.45, 0.3)
	var dark := Art.mat("suit_dark", Color(0.08, 0.09, 0.11), 0.7, 0.1)
	var metal := Art.mat("suit_metal", Color(0.32, 0.34, 0.38), 0.3, 0.9)
	var amber := Art.glow("suit_amber", Art.AMBER, 2.4)
	var cloth := Art.mat("suit_cloth", Color(0.85, 0.3, 0.12), 0.9)

	_rig = Art.joint(self)
	_hips = Art.joint(_rig, Vector3(0, HIP_Y, 0))
	# legs
	for side in [1.0, -1.0]:
		var th := Art.joint(_hips, Vector3(0, -0.02, 0.13 * side))
		Art.part(th, Art.capsule(0.095, 0.46), dark, Vector3(0, -0.21, 0))
		Art.part(th, Art.box(Vector3(0.17, 0.26, 0.19)), teal, Vector3(0.03, -0.17, 0))
		var kn := Art.joint(th, Vector3(0, -0.43, 0))
		Art.part(kn, Art.sphere(0.085, 8), metal)
		Art.part(kn, Art.capsule(0.08, 0.44), dark, Vector3(0, -0.2, 0))
		Art.part(kn, Art.box(Vector3(0.15, 0.27, 0.17)), shell, Vector3(0.025, -0.2, 0))
		Art.part(kn, Art.box(Vector3(0.3, 0.11, 0.17)), teal, Vector3(0.06, -0.41, 0))
		_thigh.append(th)
		_knee.append(kn)
	# trunk
	_torso = Art.joint(_hips)
	Art.part(_torso, Art.box(Vector3(0.25, 0.17, 0.32)), dark, Vector3(0, 0.03, 0))
	Art.part(_torso, Art.box(Vector3(0.29, 0.14, 0.36)), metal, Vector3(0, 0.12, 0))
	Art.part(_torso, Art.capsule(0.17, 0.52), teal, Vector3(0, 0.38, 0), Vector3.ZERO, Vector3(0.95, 1.0, 1.12))
	Art.part(_torso, Art.box(Vector3(0.2, 0.27, 0.35)), shell, Vector3(0.09, 0.43, 0))
	_core = Art.part(_torso, Art.box(Vector3(0.03, 0.08, 0.14)), amber, Vector3(0.195, 0.44, 0))
	# the pack on his back, and its two jets
	Art.part(_torso, Art.box(Vector3(0.17, 0.4, 0.3)), metal, Vector3(-0.2, 0.4, 0))
	for z in [-0.1, 0.1]:
		Art.part(_torso, Art.cyl(0.05, 0.065, 0.16, 8), dark, Vector3(-0.22, 0.17, z))
	Art.part(_torso, Art.box(Vector3(0.04, 0.22, 0.2)), amber, Vector3(-0.292, 0.44, 0))
	# shoulders
	for z in [-0.23, 0.23]:
		Art.part(_torso, Art.box(Vector3(0.2, 0.12, 0.14)), shell, Vector3(0.0, 0.6, z))
	# the scarf, trailing
	var s0 := Art.joint(_torso, Vector3(-0.1, 0.62, 0.0))
	Art.part(s0, Art.box(Vector3(0.26, 0.05, 0.16)), cloth, Vector3(-0.13, 0, 0))
	var s1 := Art.joint(s0, Vector3(-0.26, 0, 0))
	Art.part(s1, Art.box(Vector3(0.24, 0.045, 0.13)), cloth, Vector3(-0.12, 0, 0))
	_scarf = [s0, s1]
	# head: a lantern of a helmet with one lit slit
	_head = Art.joint(_torso, Vector3(0.02, 0.66, 0))
	Art.part(_head, Art.cyl(0.07, 0.085, 0.1, 8), dark, Vector3(0, 0.03, 0))
	Art.part(_head, Art.sphere(0.175, 14), shell, Vector3(0.01, 0.19, 0), Vector3.ZERO, Vector3(1.05, 1.0, 0.95))
	Art.part(_head, Art.box(Vector3(0.2, 0.09, 0.3)), dark, Vector3(0.09, 0.19, 0))
	Art.part(_head, Art.box(Vector3(0.05, 0.045, 0.24)), amber, Vector3(0.18, 0.19, 0))
	Art.part(_head, Art.box(Vector3(0.22, 0.05, 0.1)), teal, Vector3(-0.02, 0.36, 0))
	Art.part(_head, Art.cyl(0.008, 0.012, 0.3, 5), metal, Vector3(-0.13, 0.42, 0.08))
	Art.part(_head, Art.sphere(0.025, 6), amber, Vector3(-0.13, 0.58, 0.08))
	# arms and the caster: one piece that turns at the shoulders to where he aims
	_aimer = Art.joint(_torso, Vector3(0.03, 0.52, 0))
	_gun = Art.joint(_aimer, Vector3(0.36, -0.03, 0.03))
	Art.part(_gun, Art.box(Vector3(0.46, 0.11, 0.09)), metal)
	Art.part(_gun, Art.box(Vector3(0.2, 0.07, 0.11)), shell, Vector3(-0.04, 0.07, 0))
	Art.part(_gun, Art.box(Vector3(0.08, 0.16, 0.07)), dark, Vector3(-0.14, -0.11, 0))
	Art.part(_gun, Art.box(Vector3(0.18, 0.09, 0.07)), dark, Vector3(-0.3, -0.02, 0))
	Art.part(_gun, Art.cyl(0.035, 0.035, 0.3, 8), dark, Vector3(0.36, 0.01, 0), Vector3(0, 0, 90))
	Art.part(_gun, Art.cyl(0.05, 0.05, 0.05, 8), teal, Vector3(0.3, 0.01, 0), Vector3(0, 0, 90))
	_muzzle = Art.part(_gun, Art.sphere(0.05, 8), amber, Vector3(0.52, 0.01, 0))
	# near arm to the grip, far arm to the fore-end
	_arm(Vector3(0.0, 0.03, 0.23), Vector3(0.1, -0.17, 0.2), Vector3(0.24, -0.12, 0.06), dark, shell)
	_arm(Vector3(0.0, 0.03, -0.23), Vector3(0.2, -0.13, -0.2), Vector3(0.46, -0.06, -0.02), dark, shell)
	_rig.rotation.y = _yaw
	scale = Vector3.ONE * SIZE


## An arm of two straight pieces: shoulder to elbow to hand, in the aimer's own space.
func _arm(sh: Vector3, el: Vector3, hand: Vector3, m: Material, plate: Material) -> void:
	for seg in [[sh, el, 0.07], [el, hand, 0.06]]:
		var a: Vector3 = seg[0]
		var b: Vector3 = seg[1]
		var mi := Art.part(_aimer, Art.capsule(seg[2], (b - a).length() + seg[2] * 2.0), m, (a + b) * 0.5)
		mi.basis = Basis(Quaternion(Vector3.UP, (b - a).normalized()))
	Art.part(_aimer, Art.sphere(0.075, 8), plate, hand)


func snap(facing: int) -> void:
	_yaw = -TURN if facing > 0 else PI + TURN
	_rig.rotation.y = _yaw


func jump() -> void:
	_squash = -0.5


func land() -> void:
	_squash = 1.0


func kick() -> void:
	_kick = 1.0


## Poses him for this frame from what he is doing.
func pose(delta: float, s: Dictionary) -> void:
	_t += delta
	visible = not blink or fmod(_t, 0.12) < 0.07
	var vx: float = s.vx
	var vy: float = s.vy
	var on_floor: bool = s.floor
	var facing: int = s.facing
	var aim: Vector2 = s.aim
	var speed := absf(vx) / Player.RUN
	var k := 1.0 - exp(-delta * 16.0)

	# which way he stands
	_yaw = lerp_angle(_yaw, -TURN if facing > 0 else PI + TURN, 1.0 - exp(-delta * 22.0))
	_rig.rotation.y = _yaw

	_crouch = lerpf(_crouch, 1.0 if s.crouch else 0.0, k)
	_air = lerpf(_air, 0.0 if on_floor else 1.0, 1.0 - exp(-delta * 20.0))
	_squash = move_toward(_squash, 0.0, delta * 6.0)
	_kick = move_toward(_kick, 0.0, delta * 9.0)

	var running: bool = on_floor and speed > 0.08 and not s.crouch
	if running:
		_phase += delta * (7.0 + 7.5 * speed)
	else:
		# come to rest with the feet under him
		_phase = lerp_angle(_phase, roundf(_phase / PI) * PI, k)
	var stride := (speed if running else 0.0) * (1.0 - _air)
	var th := [0.0, 0.0]
	var kn := [0.0, 0.0]
	for i in 2:
		var ph := _phase + PI * i
		var swing := sin(ph)
		th[i] = swing * 0.85 * stride + 0.12 * stride
		kn[i] = (0.25 + 0.95 * maxf(0.0, -cos(ph))) * stride
	# standing: feet a little apart
	var rest := (1.0 - stride) * (1.0 - _air) * (1.0 - _crouch)
	th[0] += 0.16 * rest
	th[1] -= 0.14 * rest
	kn[0] += 0.1 * rest
	kn[1] += 0.18 * rest
	# in the air: rising, knees up; falling, legs reaching
	var rise := clampf(vy / 12.0, -1.0, 1.0)
	th[0] += _air * (0.75 + 0.35 * rise)
	kn[0] += _air * (1.25 + 0.3 * rise)
	th[1] += _air * (-0.25 + 0.3 * rise)
	kn[1] += _air * (0.55 - 0.25 * rise)
	# crouched: one knee forward, sitting on the other heel
	th[0] += _crouch * 1.45
	kn[0] += _crouch * 2.1
	th[1] += _crouch * 0.35
	kn[1] += _crouch * 2.25
	if s.dash:
		th[0] = 0.5
		kn[0] = 0.3
		th[1] = -0.9
		kn[1] = 0.5
	for i in 2:
		_thigh[i].rotation.z = lerp_angle(_thigh[i].rotation.z, th[i], k * 1.4)
		_knee[i].rotation.z = lerp_angle(_knee[i].rotation.z, -kn[i], k * 1.4)

	var bob := absf(sin(_phase)) * 0.05 * stride
	var breathe := sin(_t * 2.2) * 0.008 * rest
	_hips.position.y = HIP_Y - bob - _crouch * 0.42 - maxf(0.0, _squash) * 0.1 + breathe
	_rig.scale = Vector3(1.0 + _squash * 0.06, 1.0 - _squash * 0.08, 1.0 + _squash * 0.06)
	var lean := -0.2 * stride - 0.12 * _crouch + (0.12 * rise) * _air
	if s.dash:
		lean = -0.75
	_lean = lerpf(_lean, lean, k)
	_torso.rotation.z = _lean
	_torso.position.y = breathe * 2.0

	# the caster to where he aims (his own forward is +X whichever way he faces)
	var want := atan2(aim.y, absf(aim.x))
	_aim_a = lerp_angle(_aim_a, want, 1.0 - exp(-delta * 26.0))
	_aimer.rotation.z = _aim_a - _lean
	_gun.position.x = 0.36 - 0.07 * _kick
	_head.rotation.z = clampf(_aim_a, -0.5, 0.7) * 0.55 - _lean * 0.6
	var ch: float = s.charge
	var glow := 1.0 + ch * 2.4 * (0.75 + 0.25 * sin(_t * 30.0)) + _kick * 1.5
	_muzzle.scale = Vector3.ONE * glow
	_core.scale = Vector3(1.0, 1.0 + ch * 0.6, 1.0)

	# the scarf streams behind him
	var drag := clampf(speed, 0.0, 1.0)
	var flutter := sin(_t * 9.0) * (0.06 + 0.12 * drag)
	_scarf[0].rotation.z = lerp_angle(_scarf[0].rotation.z, 0.95 - 0.8 * drag - 0.5 * _air * signf(vy) + flutter - _lean, k)
	_scarf[1].rotation.z = lerp_angle(_scarf[1].rotation.z, 0.4 - 0.3 * drag + flutter * 1.6, k)
