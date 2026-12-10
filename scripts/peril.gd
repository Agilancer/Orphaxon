## Something thrown that hurts him: a spitter's acid, a ball of frost, a stone, a wave that runs along the floor. Most of
## them can be shot out of the air.
class_name Peril
extends Node3D

var world: World
var room: Room
var kind := ""                        # acid, frost, stone, wave
var vel := Vector2.ZERO
var fall := 0.0                       # what pulls it down, metres a second a second
var bite := 14
var radius := 0.28
var life := 6.0
var hp := 1.0
var dead := false
var _vis: Node3D
var _t := 0.0


static func throw(w: World, r: Room, what: String, at: Vector2, v: Vector2, g := 0.0, hurts := 14, size := 1.0) -> Peril:
	var p := Peril.new()
	p.world = w
	p.room = r
	p.kind = what
	p.vel = v
	p.fall = g
	p.bite = hurts
	p.position = Vector3(at.x, at.y, 0.0)
	p.add_to_group("passing")
	p._vis = Node3D.new()
	p.add_child(p._vis)
	match what:
		"acid":
			p.radius = 0.26 * size
			p._ball(Color(0.80, 1.0, 0.30), Color(0.50, 0.72, 0.05), 0.24 * size)
		"frost":
			p.radius = 0.3 * size
			p._ball(Color(0.96, 1.0, 1.0), Color(0.45, 0.78, 1.0), 0.26 * size)
		"stone":
			p.radius = 0.5 * size
			p.hp = 4.0
			var m := Kit.piece("cave_rock/boulder")
			var b := m.mesh.get_aabb()
			m.scale = Vector3.ONE * (1.05 * size / maxf(b.size.x, b.size.y))
			m.position = -b.get_center() * m.scale.x
			p._vis.add_child(m)
		"wave":
			p.radius = 0.45
			p.hp = INF
			p.life = 1.5
			Art.part(p._vis, Art.quad(Vector2(2.6, 1.7)), Art.soft(Color(1.0, 0.72, 0.35, 0.55), false), Vector3(0, 0.35, 0.1))
			Art.part(p._vis, Art.quad(Vector2(0.8, 1.5)), Art.soft(Color(1.0, 0.94, 0.8, 0.9), false), Vector3(0, 0.45, 0.15))
	r.add_child(p)
	if p.hp < INF:
		r.targets.append(p)
	return p


func _ball(core: Color, col: Color, size: float) -> void:
	Art.part(_vis, Art.sphere(1.0, 16), Art.glow("peril_%s" % col.to_html(false), col.lerp(core, 0.5), 1.2), Vector3.ZERO, Vector3.ZERO, Vector3.ONE * size)
	Art.part(_vis, Art.quad(Vector2(1, 1) * size * 6.0), Art.soft(Color(col, 0.6), false), Vector3(0, 0, -0.1))
	var l := OmniLight3D.new()
	l.light_color = col
	l.light_energy = 1.1
	l.omni_range = 3.4
	l.position.z = 0.6
	add_child(l)


## The throw that lands at `to`, `t` seconds from now.
static func lob(from: Vector2, to: Vector2, t: float, g: float) -> Vector2:
	return Vector2((to.x - from.x) / t, (to.y - from.y) / t + 0.5 * g * t)


func struck(shot: Shot) -> bool:
	if dead or shot.position.distance_to(position) > radius + shot.radius + 0.12:
		return false
	hp -= shot.power
	if hp <= 0.0:
		_gone()
	else:
		Shot.flash(room, shot.position + Vector3(0, 0, 0.4), 0.3, 0.0, shot.kind)
	return true


func _gone() -> void:
	dead = true
	room.targets.erase(self)
	match kind:
		"acid": Art.burst(room, position + Vector3(0, 0, 0.3), Color(0.60, 0.85, 0.10), 12, 4.5, 0.07, 0.45)
		"frost": Art.burst(room, position + Vector3(0, 0, 0.3), Color(0.65, 0.90, 1.0), 14, 5.0, 0.07, 0.45)
		"stone":
			Art.burst(room, position + Vector3(0, 0, 0.3), Color(0.30, 0.25, 0.22), 24, 6.5, 0.11, 0.7)
			world._shake = maxf(world._shake, 0.15)
	queue_free()


func _physics_process(delta: float) -> void:
	if dead:
		return
	_t += delta
	life -= delta
	vel.y -= fall * delta
	if kind == "wave":
		_vis.scale = Vector3(1.0, 0.85 + 0.2 * sin(_t * 50.0), 1.0) * clampf(life * 3.0, 0.0, 1.0)
		var ahead := Vector3(position.x + signf(vel.x) * 0.4, position.y + 0.4, 0.0)
		if room.solid_at(ahead) or not room.solid_at(Vector3(position.x, position.y - 0.3, 0.0)):
			life = minf(life, 0.0)
	else:
		_vis.rotation.z += delta * signf(vel.x) * -5.0
	var n := maxi(1, ceili(vel.length() * delta / 0.3))
	for i in n:
		position += Vector3(vel.x, vel.y, 0.0) * delta / n
		if kind != "wave" and room.solid_at(position):
			_gone()
			return
		if _on_him():
			world.player.hurt(bite, position)
			if kind != "wave":
				_gone()
				return
	if life <= 0.0:
		dead = true
		room.targets.erase(self)
		queue_free()


func _on_him() -> bool:
	var p := world.player
	if p.safe > 0.0 or p.carried:
		return false
	var lo := p.global_position.y + 0.1
	var hi := p.global_position.y + (Player.LOW if p.ducking else Player.TALL) - 0.2
	var d := Vector2(position.x - p.global_position.x, position.y - clampf(position.y, lo, hi))
	if kind == "wave":
		return absf(d.x) < 0.6 and p.global_position.y < position.y + 0.95
	return d.length() < radius + 0.3
