## One of the great animals under the mine. It has a room to itself; the doors of it stay shut while it lives, and what it
## kept is his when it does not. While it lives a line at the foot of the picture says how much of it is left.
class_name Boss
extends Foe

var key := ""                         # its name in the saved game
var notice := ""                      # the text that names it, as it comes
var most := 60.0
var fighting := false
var wakes := 12.0                     # how near he comes before it stirs
var reward := ""
var reward_at := Vector2.ZERO
var late := false                     # it has less than half of it left
var t := 0.0                          # seconds in the present state
var st := 0
var dir := 1.0


static func at(which: String, w: World, r: Room, p: Vector2, d: Dictionary) -> Boss:
	var b: Boss
	match which:
		"borer": b = Borer.new()
		"shroud": b = Shroud.new()
		"lampmother": b = Lampmother.new()
		"titan": b = Titan.new()
	b.key = which
	b.notice = "boss_" + which
	b.wakes = Room._f(d, "wake", b.wakes)
	b.reward = d.get("reward", "")
	b.reward_at = Vector2(Room._f(d, "rx", p.x), Room._f(d, "ry", p.y))
	b.drops = false
	b.chill = 0.0
	b.flare = 0.3
	Foe.put(b, w, r, p)
	b.make()
	b.hp = b.most
	return b


func make() -> void:
	pass


## It has seen him.
func rouse() -> void:
	pass


func to_(state: int) -> void:
	st = state
	t = 0.0


func tick(delta: float) -> void:
	t += delta
	if not fighting:
		var d := world.player.global_position - position
		if absf(d.x) < wakes and world.player.is_on_floor():
			fighting = true
			world.shut(true)
			world.hud.boss(self)
			to_(0)
			rouse()
		else:
			asleep(delta)
		return
	if not late and hp < most * 0.5:
		late = true
		turned()
	fight(delta)


func asleep(_delta: float) -> void:
	pass


func fight(_delta: float) -> void:
	pass


func turned() -> void:
	pass


## A bolt on what is hard: it glances off.
func glance(shot: Shot) -> void:
	Shot.impact(room, shot.position, shot.vel.normalized(), shot.kind)


## A bolt where it is soft.
func wound(shot: Shot, share := 1.0) -> void:
	hp -= shot.power * share
	flash()
	Shot.flash(room, shot.position + Vector3(0, 0, 0.6), 0.5, shot.vel.angle(), shot.kind)
	if hp <= 0.0 and not dead:
		die(shot.vel.normalized())


func hurts(box: Rect2, amount := -1) -> bool:
	var p := world.player
	if p.safe > 0.0 or p.carried:
		return false
	var low := p.global_position.y
	var him := Rect2(p.global_position.x - 0.3, low + 0.1, 0.6, (Player.LOW if p.ducking else Player.TALL) - 0.25)
	if box.intersects(him):
		p.hurt(bite if amount < 0 else amount, Vector3(box.get_center().x, box.get_center().y, 0.0))
		return true
	return false


func dust(at_: Vector2, n := 16, speed := 6.0) -> void:
	Art.burst(room, Vector3(at_.x, at_.y, 0.5), Color(0.36, 0.30, 0.26), n, speed, 0.11, 0.7)


## Two waves along the floor, away from where something heavy came down.
func waves(at_: Vector2, speed := 10.0) -> void:
	for way: float in [-1.0, 1.0]:
		Peril.throw(world, room, "wave", at_ + Vector2(way * 1.2, 0.1), Vector2(way * speed, 0.0), 0.0, 18)
	world._shake = maxf(world._shake, 0.45)
	dust(at_, 26, 8.0)


func die(_dir: Vector2) -> void:
	dead = true
	room.targets.erase(self)
	for c in room.get_children():
		if c is Peril:
			room.targets.erase(c)
			c.queue_free()
		elif c is Foe and c != self and not c.dead:
			c.drops = true
			c.die(Vector2.RIGHT)
	world.boss_down(self)
	if anim != null:
		anim.speed_scale = 0.12
	going()


## It takes its time to die.
func going() -> void:
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for i in 9:
		tw.tween_callback(func() -> void:
			var at_ := centre() + Vector3(randf_range(-half.x, half.x), randf_range(-half.y, half.y), 0.6)
			Shot.impact(room, at_, Vector2.from_angle(randf() * TAU), Beam.PLASMA if i % 2 else Beam.PLAIN)
			Art.burst(room, at_, Color(0.55, 0.12, 0.3), 16, 7.0, 0.1, 0.6)
			flash()
			world._shake = maxf(world._shake, 0.2))
		tw.tween_interval(0.22 - i * 0.012)
	tw.tween_callback(func() -> void:
		Shot.flash(room, centre() + Vector3(0, 0, 0.8), 3.2, 0.0, Beam.PLAIN)
		Art.burst(room, centre() + Vector3(0, 0, 0.5), Color(0.55, 0.12, 0.3), 60, 13.0, 0.16, 1.1)
		world._shake = 0.8)
	tw.tween_property(body, "scale", Vector3(1.15, 0.02, 1.15), 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(world.boss_gone.bind(self))
	tw.tween_callback(queue_free)
