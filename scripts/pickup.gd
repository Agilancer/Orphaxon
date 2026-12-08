## Something to take: a vital core, one of the diver's abilities, or the small light a dead thing leaves.
class_name Pickup
extends Node3D

const LOOK := {
	"core": [Color(1.0, 0.3, 0.35), "VITAL CORE", "Energy capacity raised by 25."],
	"breaker": [Color(1.0, 0.68, 0.24), "BREAKER COIL", "Hold SHOOT to charge, release to fire. A charged bolt shatters cracked stone."],
	"jets": [Color(0.2, 0.95, 0.88), "VAULT JETS", "Press JUMP again in the air."],
	"surge": [Color(0.72, 0.36, 1.0), "SURGE DRIVE", "Press DASH to surge forward, on the ground or in the air."],
	"orb": [Color(0.45, 1.0, 0.5), "", ""],
}

var kind := "core"
var key := ""
var _gem: Node3D
var _t := 0.0
var _life := -1.0
var _base := Vector3.ZERO


func setup(what: String, save_key: String, at: Vector3) -> void:
	kind = what
	key = save_key
	position = at
	_base = at
	var col: Color = LOOK[kind][0]
	_gem = Art.joint(self)
	if kind == "orb":
		_life = 9.0
		Art.part(_gem, Art.sphere(0.16, 8), Art.glow("orb", col, 2.4))
	else:
		# a cut stone turning in a ring of its own light, on a short stand
		Art.part(_gem, Art.sphere(0.3, 4), Art.glow("gem_" + kind, col, 2.2), Vector3.ZERO, Vector3.ZERO, Vector3(0.8, 1.25, 0.8))
		Art.part(_gem, Art.torus(0.42, 0.47), Art.glow("gem_ring_" + kind, col, 1.4), Vector3.ZERO, Vector3(90, 0, 0))
		Art.part(self, Art.cyl(0.2, 0.34, 0.3, 8), Art.mat("stand", Color(0.22, 0.24, 0.3), 0.4, 0.8), Vector3(0, -0.55, 0))
		var lamp := OmniLight3D.new()
		lamp.light_color = col
		lamp.light_energy = 1.2
		lamp.omni_range = 5.0
		lamp.position = Vector3(0, 0.2, 1.0)
		add_child(lamp)


func _physics_process(delta: float) -> void:
	_t += delta
	_gem.rotation.y = _t * 2.2
	_gem.position.y = sin(_t * 2.6) * 0.1
	if _life > 0.0:
		_life -= delta
		_gem.visible = _life > 2.0 or fmod(_life, 0.2) < 0.12
		if _life <= 0.0:
			queue_free()
			return
	var p: Player = Game.inst.player
	if p == null or p.dead:
		return
	if kind == "orb":
		# drawn to him when he is near
		var to := p.middle() - global_position
		if to.length() < 3.5:
			global_position += to.normalized() * delta * 9.0
	if global_position.distance_to(p.middle()) < 0.95:
		Game.inst.take(self)
