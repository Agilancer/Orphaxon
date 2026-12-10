## A place he can be in: what is solid in it, and what in it a bolt can strike. The rooms of the game (Room) and the
## old test area (Level) are both stages; the hero and his bolts know only this much about where they are.
class_name Stage
extends Node3D

var spheres: Array[Sphere] = []        # the test area's
var targets: Array = []                # what a bolt can strike: each has struck(shot) -> bool


func solid_at(_p: Vector3) -> bool:
	return false


## Carries a bolt's blow to whatever it has reached: true if it struck something and is spent.
func strike(shot: Shot) -> bool:
	for s in spheres:
		var to: Vector3 = shot.position - s.centre()
		if to.length() < shot.radius + s.radius:
			s.hit(shot.vel.normalized(), s.centre() + to.normalized() * s.radius)
			return true
	for t in targets:
		if is_instance_valid(t) and t.struck(shot):
			return true
	return false


## A bolt has burst on something solid here: doors and blocks answer to it.
func struck_solid(_at: Vector3, _dir: Vector2, _power: int) -> void:
	pass
