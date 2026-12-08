## A bolt from the arm cannon. It flies straight, stops at a wall, and knocks a sphere it meets.
class_name Shot
extends Node3D

const COL := Color(0.45, 1.0, 0.5)

var level: Level
var vel := Vector2.ZERO
var life := 0.9
var radius := 0.2


static func fire(lv: Level, at: Vector3, dir: Vector2, speed: float) -> Shot:
	var s := Shot.new()
	s.level = lv
	s.vel = dir.normalized() * speed
	s.position = Vector3(at.x, at.y, 0.0)
	s.rotation.z = dir.angle()
	Art.part(s, Art.capsule(0.11, 0.8), Art.glow("shot", COL, 1.25), Vector3.ZERO, Vector3(0, 0, 90))
	Art.part(s, Art.capsule(0.055, 0.6), Art.glow("shot_core", Color(0.9, 1.0, 0.9), 1.6), Vector3.ZERO, Vector3(0, 0, 90))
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
			_pop()
			return
		for s in level.spheres:
			if position.distance_to(s.centre()) < radius + s.radius:
				s.hit(vel.normalized())
				_pop()
				return


func _pop() -> void:
	Art.burst(level, position + Vector3(0, 0, 0.5), COL, 6, 4.5, 0.07, 0.25)
	queue_free()
