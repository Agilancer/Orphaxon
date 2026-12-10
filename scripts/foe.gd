## Something alive in a room. The animals (Crab, Washing, Lamp) hurt him and can be killed, drop what heals him, and are
## back when he is; the people (Walker) are another matter, and only share its body.
class_name Foe
extends Node3D

const CORPSE := 0.9                   # seconds a dead animal lies before it is gone

const ICE_LASTS := 6.0                  # seconds that one stays frozen

var _edge: Material = null            # a light along its outline, for one that has the colour of its room
var world: World
var room: Room
var hp := 2.0
var bite := 12                        # what touching it costs
var half := Vector2(0.45, 0.4)        # half its size, for being struck and for touching
var mid := Vector2(0.0, 0.4)          # its middle from its origin
var dead := false
var drops := true
var body: Node3D                      # its model, turned and posed apart from where it is
var skel: Skeleton3D
var anim: AnimationPlayer
var rig: Rig
var chill := 3.0                      # how much cold it takes to freeze it (0: nothing does)
var cold := 0.0
var frozen := 0.0                     # seconds it will stay so: till then it is something to stand on
var pace := Vector2.ZERO              # for those that go on foot (go_on_foot)
var grounded := false
var blocked := false
var hide_: ShaderMaterial             # its skin, if it has no bones (creature.gdshader)
var flare := 1.0                          # how brightly it lights up when it is struck
var _flash := 0.0
var _meshes: Array[MeshInstance3D] = []
var _block := Rect2()
var _deck: StaticBody3D                  # what bears his weight while it is frozen: he comes up through it

static var _hot := {}
static var _ice: StandardMaterial3D
static var _skins := {}


static func put(kind: Foe, w: World, r: Room, at: Vector2) -> Foe:
	kind.world = w
	kind.room = r
	kind.position = Vector3(at.x, at.y, 0.0)
	r.add_child(kind)
	r.targets.append(kind)
	return kind


## Its model under `body`; all of them were made facing the camera.
func model(which: String, size := 1.0) -> void:
	body = Node3D.new()
	add_child(body)
	var m := Kit.enemy(which)
	m.scale *= size
	body.add_child(m)
	skel = m.find_child("Skeleton3D", true, false)
	anim = m.find_child("AnimationPlayer", true, false)
	rig = Rig.new()
	skel.add_child(rig)
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		_meshes.append(mi)


## One without bones: a piece of the kit in a skin that moves it. It faces the camera, its origin where the piece's is.
func shape(piece: String, size := 1.0) -> void:
	body = Node3D.new()
	add_child(body)
	var m := Kit.piece(piece)
	m.scale *= size
	body.add_child(m)
	_meshes.append(m)
	hide_ = ShaderMaterial.new()
	hide_.shader = load("res://shaders/creature.gdshader")
	var own := m.mesh.surface_get_material(0) as BaseMaterial3D
	hide_.set_shader_parameter("albedo_tex", own.albedo_texture)
	hide_.set_shader_parameter("normal_tex", own.normal_texture)
	hide_.set_shader_parameter("orm_tex", own.roughness_texture)
	if own.emission_enabled:
		hide_.set_shader_parameter("glow_tex", own.emission_texture)
	hide_.set_shader_parameter("size", m.mesh.get_aabb().size)
	m.material_override = hide_
	m.extra_cull_margin = 4.0


func centre() -> Vector3:
	return global_position + Vector3(mid.x, mid.y, 0.0)


func struck(shot: Shot) -> bool:
	if dead or not _reaches(shot.position, shot.radius):
		return false
	hit(shot)
	return true


func _reaches(at: Vector3, r: float) -> bool:
	var d := at - centre()
	return absf(d.x) < half.x + r and absf(d.y) < half.y + r


func hit(shot: Shot) -> void:
	var was := frozen > 0.0
	hp -= shot.power
	flash()
	Shot.flash(room, shot.position + Vector3(0, 0, 0.5), 0.35, shot.vel.angle(), shot.kind)
	if shot.kind == Beam.ICE and chill > 0.0:
		if not was:
			hp = maxf(hp, 1.0)                              # it freezes before it dies of it
			cold += shot.power
		if cold >= chill:
			freeze(ICE_LASTS)
	if hp <= 0.0 or (was and (shot.charged or shot is Missile)):
		if was:
			Art.burst(room, centre() + Vector3(0, 0, 0.4), Color(0.7, 0.92, 1.0), 34, 9.0, 0.1, 0.7)
		die(shot.vel.normalized())


## Frozen: it stays where it is, on the ground or in the air, and bears his weight.
func freeze(seconds: float) -> void:
	frozen = seconds
	if anim != null:
		anim.speed_scale = 0.0
	if hide_ != null:
		hide_.set_shader_parameter("cold", 1.0)
	else:
		if _ice == null:
			_ice = StandardMaterial3D.new()
			_ice.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			_ice.albedo_color = Color(0.45, 0.76, 1.0, 0.62)
			_ice.roughness = 0.1
			_ice.metallic_specular = 0.9
			_ice.rim_enabled = true
			_ice.rim = 1.0
			_ice.emission_enabled = true
			_ice.emission = Color(0.08, 0.22, 0.38)
		for m in _meshes:
			m.material_overlay = _ice
	var c := centre()
	_block = Rect2(c.x - half.x, c.y - half.y, half.x * 2.0, half.y * 2.0)


func thaw() -> void:
	frozen = 0.0
	cold = 0.0
	_unblock()
	if anim != null and not dead:
		anim.speed_scale = 1.0
	if hide_ != null:
		hide_.set_shader_parameter("cold", 0.0)
	for m in _meshes:
		m.material_overlay = _edge


func _unblock() -> void:
	if _deck != null:
		if is_instance_valid(_deck):
			room.drop_deck(_deck)
		_deck = null


func _frozen(delta: float) -> void:
	frozen -= delta
	if _deck == null:
		_deck = room._deck(_block.position.x, _block.end.x, _block.end.y, _block.size.y)
	body.position.x = 0.03 * sin(frozen * 70.0) if frozen < 1.0 else 0.0
	if frozen <= 0.0:
		body.position.x = 0.0
		thaw()


func _exit_tree() -> void:
	_unblock()


## Walks, falls and stops at walls as something with feet, at `pace`; with keep_on it stops at an edge too.
func go_on_foot(delta: float, keep_on := true) -> void:
	pace.y = maxf(pace.y - 40.0 * delta, -24.0)
	var way := signf(pace.x)
	var x := position.x + pace.x * delta
	blocked = false
	if way != 0.0:
		for up: float in [0.35, half.y * 1.1]:
			blocked = blocked or room.solid_at(Vector3(x + way * half.x, position.y + up, 0.0))
		if keep_on and grounded and not room.solid_at(Vector3(x + way * half.x * 0.7, position.y - 0.4, 0.0)):
			blocked = true
	if blocked:
		x = position.x
	var y := position.y + pace.y * delta
	grounded = false
	if pace.y <= 0.0 and room.solid_at(Vector3(x, y, 0.0)):
		var n := 0
		while room.solid_at(Vector3(x, y, 0.0)) and n < 60:
			y += 0.02
			n += 1
		pace.y = 0.0
		grounded = true
	elif pace.y > 0.0 and room.solid_at(Vector3(x, y + half.y * 2.0, 0.0)):
		pace.y = 0.0
		y = position.y
	position = Vector3(x, y, position.z)


## Its side turned to the camera, its head the way it goes, over a moment.
func head_for(way: float, k: float, turned := 1.2) -> void:
	var c := body.get_child(0) as Node3D
	c.rotation.y = lerp_angle(c.rotation.y, signf(way) * turned, k)


func flash() -> void:
	_flash = 0.07 if flare > 0.5 else 0.05
	if hide_ != null:
		hide_.set_shader_parameter("struck", flare)
		return
	if not _hot.has(flare):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(1.0, 0.95, 0.85, 0.55 * flare)
		_hot[flare] = m
	for m in _meshes:
		m.material_overlay = _hot[flare]


func die(dir: Vector2) -> void:
	dead = true
	_unblock()
	room.targets.erase(self)
	Art.burst(room, centre() + Vector3(0, 0, 0.3), Color(0.55, 0.12, 0.3), 22, 7.0, 0.09, 0.6)
	Shot.ring(room, centre() + Vector3(0, 0, 0.3), dir.angle(), 0.3, 1.8, 0.25)
	if drops:
		world.drop(room, Vector2(centre().x, centre().y))
	if anim != null:
		anim.speed_scale = 0.0
	fall(dir)


## How it goes: thrown the way of the shot, turning over, and gone.
func fall(dir: Vector2) -> void:
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(self, "position", position + Vector3(dir.x * 1.2, -0.2, 0.0), 0.28).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(body, "rotation:z", body.rotation.z + (2.6 if dir.x < 0.0 else -2.6), 0.28)
	tw.parallel().tween_property(body, "scale", Vector3.ONE * 0.02, 0.2).set_delay(0.12)
	tw.tween_callback(queue_free)


## True if he is touching it, and has been hurt by that.
func touch() -> bool:
	var p := world.player
	if dead or frozen > 0.0 or p.safe > 0.0 or p.carried:
		return false
	var c := centre()
	var low := p.global_position.y
	var high := low + (Player.LOW if p.ducking else Player.TALL) - 0.15
	if absf(p.global_position.x - c.x) < half.x + 0.3 and c.y + half.y > low and c.y - half.y < high:
		p.hurt(bite, c)
		return true
	return false


func tick(_delta: float) -> void:
	pass


func _physics_process(delta: float) -> void:
	if frozen > 0.0 and not dead:
		_frozen(delta)
	elif not dead:
		tick(delta)


func _process(delta: float) -> void:
	if _flash > 0.0:
		_flash -= delta
		if _flash <= 0.0:
			if hide_ != null:
				hide_.set_shader_parameter("struck", 0.0)
			for m in _meshes:
				m.material_overlay = _ice if frozen > 0.0 and hide_ == null else _edge


## Whether nothing solid lies between two points.
func sees(a: Vector3, b: Vector3) -> bool:
	var n := int(a.distance_to(b) / 0.4)
	for i in n:
		if room.solid_at(a.lerp(b, float(i + 1) / (n + 1))):
			return false
	return true
