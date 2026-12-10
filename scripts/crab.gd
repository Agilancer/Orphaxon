## A crab: it goes round and round whatever it is on, over the top, down the side and along underneath, and minds
## nothing. The first animal he meets, and the one he learns to duck for: it is too low for a shot fired standing.
class_name Crab
extends Foe

const SPEED := 1.9

var n := Vector2.UP * -1.0            # out of what it is standing on
var t := Vector2.RIGHT                # the way it goes
var _turn := 0.0
var _hold := 0.0


static func at(w: World, r: Room, p: Vector2, way := 1.0) -> Crab:
	var c := Crab.new()
	c.n = Vector2(0, 1)
	c.t = Vector2(signf(way), 0)
	c.hp = 3
	c.bite = 12
	c.half = Vector2(0.5, 0.42)
	c.mid = Vector2(0, 0.42)
	Foe.put(c, w, r, p)
	c.model("crawler", 0.72)
	c.anim.play("walk")
	c.anim.speed_scale = 1.5
	c.anim.seek(randf() * 0.8)
	c._lie(1.0)
	return c


func _s(p: Vector2) -> bool:
	return room.solid_at(Vector3(p.x, p.y, 0.0))


func tick(delta: float) -> void:
	_hold -= delta
	var p := Vector2(position.x, position.y)
	if not _s(p - n * 0.2) and not _s(p - n * 0.2 - t * 0.35):
		# nothing under it: it falls until there is
		n = Vector2(0, 1)
		t = Vector2(signf(t.x) if t.x != 0.0 else 1.0, 0.0)
		p.y -= 7.0 * delta
		if _s(p):
			p.y = ceilf(p.y * 20.0) / 20.0
		position = Vector3(p.x, p.y, 0.0)
		_lie(1.0 - exp(-delta * 10.0))
		return
	var step := SPEED * delta
	if _s(p + t * 0.34 + n * 0.22):                                # a wall ahead: up it
		var o := n
		n = -t
		t = o
	elif not _s(p + t * 0.06 - n * 0.16):                          # an edge: over it and down the side
		var o := n
		p += t * 0.06 - n * 0.05
		n = t
		t = -o
	else:
		p += t * step
		# kept on the surface
		for i in 6:
			if _s(p):
				p += n * 0.03
			elif not _s(p - n * 0.05):
				p -= n * 0.02
			else:
				break
	position = Vector3(p.x, p.y, 0.0)
	mid = n * 0.42
	half = Vector2(0.5, 0.42) if absf(n.y) > 0.5 else Vector2(0.42, 0.5)
	_lie(1.0 - exp(-delta * 9.0))
	touch()


func _lie(k: float) -> void:
	_turn = lerp_angle(_turn, n.angle() - PI * 0.5, k)
	body.rotation.z = _turn
	# it walks side on to the camera, turned a little toward it, the way it is going
	var ahead := 1.0 if t.dot(Vector2(n.y, -n.x)) > 0.0 else -1.0
	body.get_child(0).rotation.y = lerp_angle(body.get_child(0).rotation.y, ahead * 1.15, k)
