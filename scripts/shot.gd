## A bolt in flight: the diver's (plain or charged) or something hostile's. It flies straight, stops at stone, and
## strikes what it meets. Tiles and distances are asked directly; nothing here is a physics body.
class_name Shot
extends Node3D

var level: Level
var vel := Vector2.ZERO
var dmg := 1.0
var hostile := false
var big := false
var life := 0.85
var radius := 0.16


static func fire(lv: Level, at: Vector3, dir: Vector2, speed: float, damage: float, is_hostile: bool, is_big: bool) -> Shot:
	var s := Shot.new()
	s.level = lv
	s.vel = dir.normalized() * speed
	s.dmg = damage
	s.hostile = is_hostile
	s.big = is_big
	s.position = Vector3(at.x, at.y, 0.0)
	if is_hostile:
		s.radius = 0.24
		s.life = 4.0
		Art.part(s, Art.sphere(0.24, 10), Art.glow("shot_foe", Art.VIOLET, 2.6))
		Art.part(s, Art.sphere(0.13, 8), Art.glow("shot_foe_core", Color(1, 0.85, 1), 3.0))
	elif is_big:
		s.radius = 0.4
		s.life = 1.1
		Art.part(s, Art.sphere(0.4, 12), Art.glow("shot_big", Art.AMBER, 2.6))
		Art.part(s, Art.sphere(0.22, 8), Art.glow("shot_core", Color(1, 0.97, 0.85), 3.2))
	else:
		var m := Art.part(s, Art.capsule(0.09, 0.62), Art.glow("shot", Art.AMBER, 2.8), Vector3.ZERO, Vector3(0, 0, 90))
		m.get_parent().rotation.z = dir.angle()
	lv.add_child(s)
	return s


func _physics_process(delta: float) -> void:
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	var steps := maxi(1, ceili(vel.length() * delta / 0.3))
	var step := Vector3(vel.x, vel.y, 0.0) * delta / steps
	for i in steps:
		position += step
		if level.solid_at(position):
			if not hostile:
				level.shot_struck(position, big)
			_pop()
			return
		if hostile:
			var p: Player = Game.inst.player
			if p and not p.dead and position.distance_to(p.middle()) < radius + 0.42:
				p.hurt(dmg, position.x - signf(vel.x) * 0.5)
				_pop()
				return
		else:
			for e in level.enemies:
				if is_instance_valid(e) and e.alive and position.distance_to(e.centre()) < radius + e.radius:
					e.hit(dmg, position)
					_pop()
					return


func _pop() -> void:
	var col := Art.VIOLET if hostile else Art.AMBER
	Art.burst(level, position + Vector3(0, 0, 0.5), col, 12 if big else 5, 7.0 if big else 4.0, 0.12 if big else 0.07, 0.4 if big else 0.25)
	queue_free()
