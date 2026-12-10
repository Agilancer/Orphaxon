## Windowed: plays the game's rooms by pressing its buttons, from the lighter to the lift, and checks the way through
## them and the rules of the story: that nobody in the line hurts him, that a called one takes his hand and can be pulled
## away from, that only a shot fired ducking ends one, that Hruska carries him back and sits down the third time.
## godot --path . --script res://tools/rooms_test.gd -- [--from=hall] [--out=<dir>] [--speed=2]
extends SceneTree

var args := {}
var fails := 0
var W: World
var P: Player
var out := ""
var shots := 0
var mortal := false                   # whether he can be hurt


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_run.call_deferred()


func check(what: String, ok: bool, detail := "") -> void:
	print("%s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])
	if not ok:
		fails += 1
		pic("fail")


func pic(n: String) -> void:
	if out == "":
		return
	await RenderingServer.frame_post_draw
	get_root().get_texture().get_image().save_png("%s/%02d_%s.png" % [out, shots, n])
	shots += 1


func x() -> float:
	return P.global_position.x


func y() -> float:
	return P.global_position.y


func step() -> void:
	await physics_frame
	if not mortal:
		P.safe = 9.0
		W.state.energy = W.most()


func wait(sec: float) -> void:
	for i in int(sec * 60.0):
		await step()


func let_up() -> void:
	for a in ["move_left", "move_right", "move_up", "move_down", "jump", "shoot", "use", "dash", "missile"]:
		Input.action_release(a)


func tap(action: String, hold := 0.06) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	Input.parse_input_event(e)
	await create_timer(hold).timeout
	e = InputEventAction.new()
	e.action = action
	e.pressed = false
	Input.parse_input_event(e)
	await create_timer(0.05).timeout


## Runs to a place along the room, jumping when something stops him. False if he has not got there in time.
func run_to(tx: float, seconds := 8.0, jumps := true) -> bool:
	var room: String = W.state.room
	var stuck := 0.0
	for i in int(seconds * 60.0):
		var d := tx - x()
		if absf(d) < 0.2 or W.state.room != room:
			let_up()
			return true
		Input.action_press("move_right" if d > 0.0 else "move_left")
		Input.action_release("move_left" if d > 0.0 else "move_right")
		stuck = stuck + 1.0 / 60.0 if absf(P.velocity.x) < 0.6 else 0.0
		if jumps and stuck > 0.12 and P.is_on_floor():
			Input.action_press("jump")
			stuck = -0.5
		elif stuck > -0.1:
			Input.action_release("jump")
		await step()
	let_up()
	return false


## A jump straight up beside something and then onto it: up first, then over.
func hop_to(tx: float, ty: float) -> bool:
	for attempt in 4:
		var d := signf(tx - x())
		Input.action_press("jump")
		for i in 70:
			await step()
			if y() > ty + 0.05 or i > 16:
				Input.action_press("move_right" if d > 0.0 else "move_left")
			if (tx - x()) * d < 0.1:
				break
		let_up()
		for i in 60:
			await step()
			if P.is_on_floor():
				break
		if absf(y() - ty) < 0.4:
			return true
	return false


## The same with the second jump, in the air.
func hop2(tx: float, ty: float) -> bool:
	for attempt in 4:
		Input.action_press("jump")
		await wait(0.42)
		Input.action_release("jump")
		await step()
		await step()
		Input.action_press("jump")
		for i in 60:
			await step()
			var d := tx - x()
			var go := absf(d) > 0.3 and (y() > ty + 0.05 or i > 14)
			key("move_right", go and d > 0.0)
			key("move_left", go and d < 0.0)
			if i > 20 and P.is_on_floor():
				break
		let_up()
		for i in 60:
			await step()
			if P.is_on_floor():
				break
		if absf(y() - ty) < 0.4:
			return true
	return false


## Down through the gallery he stands on.
func drop_down(ty: float) -> bool:
	Input.action_press("move_down")
	await wait(0.15)
	Input.action_press("jump")
	await wait(0.1)
	let_up()
	for i in 90:
		await step()
		if P.is_on_floor() and i > 6:
			break
	return absf(y() - ty) < 0.3


func face(d: int) -> void:
	Input.action_press("move_right" if d > 0 else "move_left")
	await step()
	await step()
	let_up()
	await step()


func shoot(times := 1, low := false) -> void:
	if low:
		Input.action_press("move_down")
		await wait(0.2)
	for i in times:
		Input.action_press("shoot")
		await wait(0.1)
		Input.action_release("shoot")
		await wait(0.12)
	if low:
		Input.action_release("move_down")
		await wait(0.1)


func charged() -> void:
	Input.action_press("shoot")
	await wait(1.0)
	Input.action_release("shoot")
	await wait(0.35)


## Reads or uses what is here, and closes its pages.
func use(pages := 1) -> bool:
	await tap("use")
	var was := W.hud.page_up
	for i in pages:
		await create_timer(0.5).timeout
		if i == 0:
			was = was or W.hud.page_up
			pic("page")
			await create_timer(0.1).timeout
		await tap("use")
	await create_timer(0.3).timeout
	return was


func people() -> Array:
	return W.level.targets.filter(func(t: Object) -> bool: return t is Walker)


func person(n: int) -> Walker:
	for t in people():
		if t.number == n:
			return t
	return null


func at(id: String) -> bool:
	return W.state.room == id


func through(id: String, seconds := 2.0) -> bool:
	for i in int(seconds * 60.0):
		if at(id) and not W.busy:
			return true
		await step()
	return at(id)


func _run() -> void:
	out = args.get("out", "")
	if out != "":
		DirAccess.make_dir_recursive_absolute(out)
	World.SAVE = "user://rooms_test.save"
	if World.has_save():
		DirAccess.remove_absolute(World.SAVE)
	Engine.time_scale = float(args.get("speed", "1"))
	W = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	get_root().add_child(W)
	P = W.player
	W.playing = false
	var from: String = args.get("from", "pad")
	W.begin(true)
	await create_timer(0.8).timeout
	check("the orders are read first", W.hud.page_up)
	await tap("use")
	await create_timer(2.2).timeout
	check("he is at his lighter", at("pad") and W.playing and P.is_on_floor() and absf(y() - 7.08) < 0.1, "%.2f %.2f" % [x(), y()])
	var order := ["pad", "gate", "hall", "rest", "gate2", "hall2", "back", "four", "road", "face", "store", "freezer", "hanging", "roost", "power", "locks", "glove", "harm", "tanks", "touch"]
	var go := false
	for s: String in order:
		if s == args.get("to", ""):
			break
		go = go or s == from
		if go:
			print("-- ", s)
			await call("_" + s)
	let_up()
	if World.has_save():
		DirAccess.remove_absolute(World.SAVE)
	print("ROOMS TEST: %d fails" % fails)
	quit(1 if fails > 0 else 0)


func _pad() -> void:
	await run_to(24.6)
	await wait(0.3)
	check("his first log can be read at the ship", await use() and W.state.read.has("log_first"))
	check("down the steps to number 55", await run_to(33.3) and absf(y() - 4.0) < 0.1, "%.2f %.2f" % [x(), y()])
	await wait(0.3)
	check("her last call is there", await use() and W.state.read.has("call_1"))
	var w := person(56)
	check("56 has set out", w != null and w.state == Walker.WALK or w.state == Walker.HOLD)
	var e: int = W.state.energy
	await run_to(w.position.x - 2.2, 4.0)
	for i in 400:
		await step()
		if P.held != null:
			break
	check("a called one takes his hand", P.held == w)
	pic("hand")
	var x0 := x()
	await wait(1.0)
	check("and leads him toward the lighter", x() < x0 - 0.5, "%.2f -> %.2f" % [x0, x()])
	Input.action_press("move_right")
	await wait(1.4)
	let_up()
	check("he can pull free", P.held == null, "%.2f" % x())
	check("nobody has hurt him", W.state.energy == e)
	await run_to(w.position.x - 3.0 if x() < w.position.x else w.position.x + 3.0)
	await face(1 if w.position.x > x() else -1)
	await shoot(1)
	await wait(0.4)
	check("a bolt knocks one down", w.state == Walker.DOWN)
	pic("down")
	await shoot(3)
	await wait(0.3)
	check("and standing shots do not end it", not w.dead)
	await wait(0.3)
	await run_to(w.position.x - 1.5 if x() < w.position.x else w.position.x + 1.5)
	await face(1 if w.position.x > x() else -1)
	await shoot(2, true)
	await wait(0.4)
	check("a shot fired ducking does", W.state.killed.has(56) and (not is_instance_valid(w) or w.dead))
	pic("tin")
	check("61 and 62 have come as he came", person(61) != null and person(62) != null)
	await run_to(44.0, 8.0)
	check("he passes them", x() > 43.5, "%.2f" % x())
	await run_to(60.0, 6.0)
	check("into the base", await through("gate"), W.state.room)


func _gate() -> void:
	if not at("gate"):
		W._go_to("gate", Vector2(1.6, 3.05))
	await wait(0.6)
	await run_to(2.9)
	check("the notice can be read", await use() and W.state.read.has("notice"))
	pic("gate")
	var c := Crab.at(W, W.level, Vector2(x() + 4.0, 3.0), 1.0)
	c.set_physics_process(false)
	await face(1)
	await shoot(3)
	await wait(0.3)
	check("a crab is too low for a shot fired standing", not c.dead)
	await shoot(3, true)
	await wait(0.3)
	check("and not for one fired ducking", not is_instance_valid(c) or c.dead)
	await _up_the_gate()
	var hatch: Thing.Hatch = W.level.find_children("*", "", false, false).filter(func(c: Node) -> bool: return c is Thing.Hatch and c.kind == "blue" and c.position.y > 10.0)[0]
	check("the blue hatch is shut", not hatch.open)
	await face(1)
	await shoot(1)
	await wait(0.4)
	check("a shot opens it", hatch.open)
	await run_to(46.0, 3.0)
	check("to the long hall", await through("hall"), W.state.room)


## The galleries of the gate, to the upper floor.
func _up_the_gate() -> void:
	await run_to(23.4)
	check("up to the first gallery", await hop_to(25.4, 6.0), "%.2f %.2f" % [x(), y()])
	await run_to(24.4)
	check("the second", await hop_to(21.8, 9.0), "%.2f %.2f" % [x(), y()])
	await run_to(22.7)
	check("the upper floor", await hop_to(26.6, 12.0), "%.2f %.2f" % [x(), y()])
	await run_to(40.4)


func _hall() -> void:
	if not at("hall"):
		W._go_to("hall", Vector2(2.6, 3.05))
	await wait(0.6)
	pic("hall")
	var n := people().size()
	check("they are on their numbers", n >= 14, str(n))
	for t: Walker in people():
		check("%d stands on %d" % [t.number, t.number], absf(t.position.x - W.level.numbers[t.number].x) < 0.1) if absf(t.position.x - W.level.numbers[t.number].x) >= 0.1 else null
	check("he passes the whole line", await run_to(47.5, 16.0), "%.2f" % x())
	check("and nobody has hurt him", W.state.energy >= 99)
	await run_to(50.5, 3.0)
	check("down the hole", await through("rest"), W.state.room)


func _rest() -> void:
	if not at("rest"):
		W._go_to("rest", Vector2(50.5, 15.4))
	await wait(0.9)
	check("onto the high bunks", absf(y() - 11.0) < 0.1 or absf(y() - 13.0) < 0.1, "%.2f %.2f" % [x(), y()])
	pic("rest")
	await run_to(39.6, 5.0)
	await wait(0.8)
	check("down to the floor", absf(y() - 2.0) < 0.1, "%.2f %.2f" % [x(), y()])
	check("under the lower bunks to the booth", await run_to(48.4, 5.0) and absf(y() - 2.0) < 0.1, "%.2f %.2f" % [x(), y()])
	await wait(0.4)
	check("the booth", await use())
	await create_timer(1.2).timeout
	check("he can charge a shot", P.can_charge and W.state.charge)
	await run_to(38.0)
	await wait(0.3)
	await tap("use")
	check("the map of the site", W.state.mapped)
	await run_to(32.4)
	await wait(0.4)
	check("up on the saving station", absf(y() - 2.74) < 0.12, "%.2f" % y())
	await tap("use")
	check("saved", World.has_save())
	await wait(0.4)
	await tap("map")
	await create_timer(0.4).timeout
	pic("map")
	await create_timer(0.2).timeout
	await tap("map")
	await run_to(19.8, 5.0, false)
	check("the first step in the rock", await hop_to(18.2, 4.0), "%.2f %.2f" % [x(), y()])
	check("the second", await hop_to(16.0, 6.0), "%.2f %.2f" % [x(), y()])
	await run_to(14.0)
	check("the third", await hop_to(12.0, 9.0), "%.2f %.2f" % [x(), y()])
	pic("tunnel")
	await run_to(9.0)
	check("the fourth", await hop_to(7.2, 12.0), "%.2f %.2f" % [x(), y()])
	await run_to(3.5)
	await face(-1)
	await shoot(1)
	await wait(0.3)
	check("its door wants more than a plain shot", not W.state.opened.has("rest/tunnel"))
	await charged()
	await wait(0.3)
	check("and opens to a charged one", W.state.opened.has("rest/tunnel"))
	await run_to(-2.0, 3.0)
	check("back into the gate", await through("gate"), W.state.room)


func _gate2() -> void:
	if not at("gate"):
		W.state.charge = true
		P.can_charge = true
		W._go_to("gate", Vector2(41.4, 3.05))
	await wait(0.5)
	check("on the far side of the fall", x() > 25.0)
	await run_to(32.6)
	await face(-1)
	await shoot(2)
	check("an ordinary shot does nothing to it", not W.state.broken.has("gate/fall"))
	await charged()
	check("a charged one clears it", W.state.broken.has("gate/fall"))
	pic("cleared")
	check("and the floor is open", await run_to(12.0, 6.0, false), "%.2f" % x())
	await _up_the_gate()
	await face(1)
	await shoot(1)
	await wait(0.4)
	await run_to(46.0, 3.0)
	check("to the hall again", await through("hall"), W.state.room)


func _hall2() -> void:
	if not at("hall"):
		W.state.charge = true
		P.can_charge = true
		W._go_to("hall", Vector2(2.6, 3.05))
	await wait(0.4)
	await run_to(48.2, 16.0)
	Input.action_press("move_right")
	Input.action_press("jump")
	await wait(0.7)
	let_up()
	await wait(0.4)
	check("over the hole", at("hall") and x() > 52.0, "%s %.2f %.2f" % [W.state.room, x(), y()])
	await run_to(53.7)
	await wait(0.2)
	await tap("use")
	await create_timer(0.6).timeout
	pic("boots")
	check("the boots of number 201", W.state.gear.has("boots") and W.hud.page_up)
	await create_timer(0.8).timeout
	await tap("use")
	await create_timer(0.5).timeout
	check("the card goes away", not W.hud.page_up and W.playing)
	var had: int = W.state.tanks
	await run_to(54.4)
	check("a second jump in the air takes him to the gallery", await hop2(54.6, 9.0), "%.2f %.2f" % [x(), y()])
	await wait(0.3)
	check("and the tank on it", W.state.tanks == had + 1, str(W.state.tanks))
	check("he lets himself down through it", await drop_down(3.0), "%.2f %.2f" % [x(), y()])
	await run_to(56.0)
	await face(1)
	await charged()
	check("the growth gives way to a charged shot", W.state.broken.has("hall/flesh"))
	pic("flesh")
	await run_to(66.0, 5.0)
	await face(1)
	await shoot(1)
	await wait(0.4)
	await run_to(72.0, 3.0)
	check("to the back of the line", await through("back"), W.state.room)


func _back() -> void:
	if not at("back"):
		W.state.charge = true
		P.can_charge = true
		W._go_to("back", Vector2(2.6, 3.05))
	await wait(0.5)
	var h := W._hruska
	check("he is at his door", h != null and h.state == Hruska.GUARD)
	await run_to(12.6, 5.0)
	await wait(1.0)
	check("he lets him stand at STAND HERE", h.state == Hruska.GUARD)
	pic("stand_here")
	await run_to(17.0, 3.0)
	var seen := false
	for i in 600:
		await step()
		if P.carried and not seen:
			seen = true
			await wait(0.4)
			pic("carried")
		if seen and not P.carried:
			break
	check("past the line he is picked up", seen)
	check("and put down on STAND HERE", absf(x() - h.mark) < 1.6, "%.2f (%.2f)" % [x(), h.mark])
	check("unhurt", W.state.energy == W.most())
	var t := 0
	while h.state != Hruska.SAT and t < 200:
		t += 1
		if P.carried or not P.is_on_floor():
			await step()
			continue
		if h.state == Hruska.DOWN:
			await wait(0.3)
			continue
		await face(1 if h.position.x > x() else -1)
		Input.action_press("shoot")
		await wait(0.95)
		Input.action_release("shoot")
		await wait(0.25)
		if h.state == Hruska.GUARD and x() < 15.0:
			await run_to(17.5, 1.5)
	check("the third time he stays sitting", h.state == Hruska.SAT and W.state.hruska == "sat", "%d shots" % t)
	pic("sat")
	await wait(0.6)
	check("to the door", await run_to(29.4, 8.0), "%.2f" % x())
	await wait(0.4)
	check("the swaps, and the other side", await use(2) and W.state.read.has("swaps") and W.state.read.has("far_side"))
	await create_timer(3.2).timeout
	check("the last door is open", W.state.opened.has("back/lastdoor"))
	pic("open")
	check("through it, past them", await run_to(39.2, 5.0), "%.2f" % x())
	await wait(0.3)
	pic("lift")
	await tap("use")
	await create_timer(1.6).timeout
	for i in 4000:
		if at("four") and W.playing:
			break
		await create_timer(0.1).timeout
	check("the lift goes down to Level Four", at("four") and W.playing, W.state.room)
	pic("four")


# --- Level Four ------------------------------------------------------------------------------------------------------

## Starts in a room with what he would have by then, if the test was not played up to it.
func _start(id: String, at_: Vector2, gear: String) -> void:
	if not at(id):
		for k in gear.split(",", false):
			W.state.gear[k] = true
		W.state.charge = true
		if not W.rooms.has(id):
			await W._bring(World.area_of(id))
		W.player.outfit(W.state)
		W._go_to(id, at_)
		W.playing = true
	await wait(0.5)


func things(kind: Callable) -> Array:
	return W.level.get_children().filter(func(c: Node) -> bool: return kind.call(c) and not c.is_queued_for_deletion())


func boss() -> Boss:
	for c in W.level.get_children():
		if c is Boss:
			return c
	return null


func key(action: String, on: bool) -> void:
	if on:
		Input.action_press(action)
	else:
		Input.action_release(action)


## Fights one of the great animals as a player would who does not mind being hit. The seconds it took, or -1.
func slay(seconds := 150.0) -> float:
	var b := boss()
	if b == null:
		return -1.0
	var n := 0
	var name_: String = b.key
	while n < int(seconds * 60.0):
		n += 1
		if not is_instance_valid(b) or b.dead:
			let_up()
			return n / 60.0
		var soft := b.centre()
		if b is Borer and (b as Borer)._mouth.visible:        # its rings turn a bolt; anybody would shoot at the mouth
			soft = (b as Borer)._mouth.global_position
		var d := soft - (P.global_position + Vector3(0, 1.2, 0))
		var steep := d.y / maxf(0.3, absf(d.x))
		var near := absf(d.x) < 4.0 and steep < 2.2
		key("move_up", steep > 0.4)
		key("move_down", steep < -0.5 and not P.is_on_floor())
		var way := signf(d.x)
		if near and fmod(n / 60.0, 3.0) < 1.6:
			way = -way
		var stand := steep > 2.2
		key("move_right", way > 0.0 and not stand)
		key("move_left", way < 0.0 and not stand)
		key("shoot", n % 12 < 6)
		key("jump", n % 130 < 14)
		if n % 240 == 100:
			pic(name_)
		await step()
	let_up()
	return -1.0


## What the great animal left, taken, and its card closed.
func prize(what: String, at_: float) -> void:
	await create_timer(4.0).timeout
	check("what it had in it lies there", things(func(c: Node) -> bool: return c is Thing.Pickup and c.what == what).size() == 1)
	pic("prize")
	await run_to(at_)
	await wait(0.3)
	if not W.state.gear.has(what):
		await tap("use")
	await create_timer(1.8).timeout
	check("he has the %s head" % what, W.state.gear.has(what) and P.beam == Beam.key_of(what), str(P.beam))
	pic("card")
	await tap("use")
	await create_timer(0.8).timeout
	pic("arm")


func door(id: String, seconds := 4.0) -> bool:
	await wait(0.5)
	return await through(id, seconds)


func _four() -> void:
	await _start("four", Vector2(20, 4.05), "boots")
	pic("four")
	await run_to(26.4)
	await wait(0.2)
	check("her letter is at the saving station", await use() and W.state.read.has("letter_1"))
	await create_timer(0.5).timeout
	check("saved on Level Four", World.has_save())
	await run_to(47.0, 6.0)
	await face(1)
	await shoot(2)
	await wait(0.3)
	await run_to(54.0, 3.0)
	check("to the haulage road", await door("road"), W.state.room)


func _road() -> void:
	await _start("road", Vector2(2.6, 3.05), "boots")
	check("dogs on the road", things(func(c: Node) -> bool: return c is Stalker).size() == 3)
	pic("road")
	await run_to(21.6, 8.0)
	await wait(0.3)
	check("the first missiles", W.state.missiles_most == 10 and P.missiles == 10, str(P.missiles))
	await create_timer(1.6).timeout
	pic("missiles")
	await tap("use")
	await create_timer(0.6).timeout
	var had := P.missiles
	await face(1)
	await tap("missile")
	await wait(0.4)
	check("one is fired", P.missiles == had - 1, str(P.missiles))
	await run_to(37.8, 10.0)
	check("up on the rock with two jumps", await hop2(41.0, 9.0), "%.2f %.2f" % [x(), y()])
	await run_to(44.6)
	await wait(0.2)
	await tap("use")
	await create_timer(1.8).timeout
	check("the three-way head", W.state.gear.has("three") and P.beam == Beam.THREE)
	pic("three")
	await tap("use")
	await create_timer(0.8).timeout
	await face(1)
	await shoot(2)
	pic("threeshot")
	await run_to(57.2, 12.0)
	await run_to(71.2, 10.0)
	pic("green")
	await face(1)
	await shoot(2)
	await wait(0.4)
	await run_to(76.0, 3.0)
	check("the green door, to the face", await door("face"), W.state.room)


func _face() -> void:
	await _start("face", Vector2(2.6, 3.05), "boots,three")
	await run_to(8.0)
	await wait(1.0)
	var b := boss()
	check("the borer wakes", b != null and b.fighting)
	pic("borer")
	var t := await slay()
	check("it can be killed", t > 0.0, "%.0f s" % t)
	await prize("plasma", 16.0)
	await run_to(4.0, 8.0)
	await face(-1)
	await shoot(2)
	await wait(0.4)
	await run_to(-2.0, 3.0)
	check("and out again", await door("road"), W.state.room)


func _store() -> void:
	await _start("store", Vector2(53.0, 9.05), "boots,three,plasma")
	pic("store")
	await run_to(34.0, 8.0)
	check("down into the cold", absf(y() - 3.0) < 0.1, "%.2f %.2f" % [x(), y()])
	await run_to(26.2)
	check("up", await hop_to(27.6, 6.0), "%.2f %.2f" % [x(), y()])
	await run_to(27.5)
	check("and up", await hop_to(23.4, 9.0), "%.2f %.2f" % [x(), y()])
	await run_to(20.4)
	check("to the upper floor", await hop_to(15.0, 11.0), "%.2f %.2f" % [x(), y()])
	await run_to(3.0, 5.0)
	await face(-1)
	await shoot(2)
	await wait(0.4)
	await run_to(-2.0, 3.0)
	check("to the freezing room", await door("freezer"), W.state.room)


func _freezer() -> void:
	await _start("freezer", Vector2(29.4, 3.05), "boots,three,plasma")
	await run_to(22.0)
	await wait(1.2)
	var b := boss()
	check("the sheet opens", b != null and b.fighting)
	pic("shroud")
	var t := await slay()
	check("it can be killed", t > 0.0, "%.0f s" % t)
	await prize("ice", 16.0)


func _hanging() -> void:
	await _start("hanging", Vector2(2.6, 3.05), "boots,three,plasma,ice,dash")
	W.player.set_beam(Beam.ICE)
	pic("hanging")
	await run_to(15.0, 8.0)
	# the first of the two that rise and sink, frozen low enough to stand on
	var up: Array = things(func(c: Node) -> bool: return c is Drifter)
	check("two rise and sink in the shaft", up.size() == 2, str(up.size()))
	await run_to(18.4, 5.0)
	(up[0] as Drifter).position.y = 8.2
	up[0].freeze(Foe.ICE_LASTS)                        # each for no longer than it is in the game
	await wait(0.2)
	pic("frozen")
	check("onto the first, frozen", await hop2(20.6, up[0].centre().y + up[0].half.y), "%.2f %.2f" % [x(), y()])
	print("stands at %.2f %.2f" % [x(), y()])
	(up[1] as Drifter).position.y = 13.4
	up[1].freeze(Foe.ICE_LASTS)
	check("onto the second", await hop2(25.6, up[1].centre().y + up[1].half.y), "%.2f %.2f" % [x(), y()])
	print("stands at %.2f %.2f" % [x(), y()])
	Input.action_press("move_right")
	Input.action_press("jump")
	await wait(0.42)
	Input.action_release("jump")
	await wait(0.04)
	Input.action_press("jump")
	await wait(0.9)
	let_up()
	await wait(0.5)
	check("and over the edge", absf(y() - 17.0) < 0.1, "%.2f %.2f" % [x(), y()])
	await run_to(50.0, 10.0)
	await face(1)
	await shoot(2)
	await wait(0.4)
	await run_to(56.0, 3.0)
	check("to the lamp room", await door("roost"), W.state.room)


func _roost() -> void:
	await _start("roost", Vector2(2.6, 3.05), "boots,three,plasma,ice,dash")
	W.player.set_beam(Beam.PLASMA)
	await run_to(10.0)
	await wait(1.2)
	var b := boss()
	check("the lamp mother gets up", b != null and b.fighting)
	pic("lampmother")
	var t := await slay()
	check("it can be killed", t > 0.0, "%.0f s" % t)
	await prize("wave", 17.0)


func _power() -> void:
	await _start("power", Vector2(37.4, 3.05), "boots,three,plasma,ice,wave,dash")
	W.player.set_beam(Beam.PLASMA)
	pic("power")
	await run_to(24.0)
	await wait(1.2)
	var b := boss()
	check("what stands there in the dark", b != null and b.fighting)
	pic("titan")
	var t := await slay(220.0)
	check("it can be killed", t > 0.0, "%.0f s" % t)
	await create_timer(4.5).timeout
	await run_to(4.2, 12.0)
	await wait(0.4)
	await tap("use")
	await create_timer(2.5).timeout
	check("the end of part two", W.hud.page_up)
	pic("end")
	await tap("use")
	await create_timer(1.5).timeout
	check("and he can go on walking about", W.playing)
	await W._bring("top")


## The locks, from both sides: what cannot be reached without the second jump and can be with it, that the two lower
## branches are open to him without it, and that the last door takes its three heads in any order and no fewer.
func _locks() -> void:
	if not W.rooms.has("four"):
		await W._bring(World.area_of("four"))
	await _kit("")
	W._go_to("four", Vector2(38.3, 13.05))
	await wait(0.5)
	check("without the boots the right ledge is out of reach", not await hop_to(43.6, 18.0), "%.2f %.2f" % [x(), y()])
	W._go_to("four", Vector2(9.6, 13.05))
	await wait(0.5)
	check("and the left one", not await hop_to(7.2, 19.0), "%.2f %.2f" % [x(), y()])
	# the cold store, on foot
	W._go_to("four", Vector2(14.2, 4.05))
	await wait(0.4)
	check("without them he gets to the cold store", await hop_to(12.0, 7.0) and await _over(6.2, 10.0), "%.2f %.2f" % [x(), y()])
	await run_to(3.2)
	await face(-1)
	await shoot(1)
	await wait(0.3)
	await run_to(-2.0, 3.0)
	check("which is open", await door("store"), W.state.room)
	# and the face, with a missile
	W.state.missiles_most = 10
	P.missiles = 10
	P.missiles_most = 10
	W._go_to("road", Vector2(66.4, 4.05))            # any nearer, and he has come in by that door and it is open
	await wait(0.4)
	for d: Stalker in things(func(c: Node) -> bool: return c is Stalker):
		d.die(Vector2.RIGHT)                                # they would stop it
	await wait(0.4)
	await face(1)
	await tap("missile")
	for i in 120:
		await step()
		if W.state.opened.has("road/b"):
			break
	check("a missile opens the green door", W.state.opened.has("road/b"))
	await run_to(70.6)
	await face(1)
	await shoot(1)
	await wait(0.3)
	await run_to(76.0, 3.0)
	check("so the face can be had without them too", await door("face"), W.state.room)
	await _kit("boots")
	W._go_to("four", Vector2(38.3, 13.05))
	await wait(0.5)
	check("with them he is on the right ledge", await hop2(43.8, 18.0), "%.2f %.2f" % [x(), y()])
	W._go_to("four", Vector2(9.6, 13.05))
	await wait(0.5)
	check("and on the left one", await hop2(7.0, 19.0), "%.2f %.2f" % [x(), y()])
	await _kit("boots,three,ice,plasma,wave")
	await run_to(4.0)
	pic("seal_dark")
	for b: int in [Beam.WAVE, Beam.THREE, Beam.ICE]:
		P.set_beam(b)
		await face(-1)
		await shoot(1)
		await wait(0.4)
	check("two heads do not open the last door", not W.state.opened.has("four/d") and W.state.opened.has("four/d:ice") and W.state.opened.has("four/d:wave"))
	pic("seal_two")
	P.set_beam(Beam.PLASMA)
	await face(-1)
	await shoot(1)
	await wait(0.3)
	check("the third does", W.state.opened.has("four/d"))
	pic("seal_open")
	await run_to(-2.0, 3.0)
	check("to the power house", await door("power"), W.state.room)
	# the hanging wall with the boots alone: neither from its floor nor from the step in it
	await _kit("boots")
	for d: Drifter in things(func(c: Node) -> bool: return c is Drifter):
		d.die(Vector2.RIGHT)
	W._go_to("hanging", Vector2(30.0, 5.05))
	await wait(0.5)
	for d: Drifter in things(func(c: Node) -> bool: return c is Drifter):
		d.die(Vector2.RIGHT)
	check("the boots alone do not take him up the hanging wall", not await hop2(32.0, 17.0), "%.2f %.2f" % [x(), y()])
	# the shaft out of the rest room
	await W._bring("top")
	await _kit("")
	W._go_to("rest", Vector2(50.5, 11.05))
	await wait(0.5)
	Input.action_press("jump")
	await wait(0.9)
	let_up()
	await wait(0.8)
	check("without the boots the shaft is too high", at("rest"), W.state.room)
	pic("shaft")
	await _kit("boots")
	Input.action_press("jump")
	await wait(0.42)
	Input.action_release("jump")
	await wait(0.04)
	Input.action_press("jump")
	await wait(0.8)
	let_up()
	check("with them he is up in the hall", await through("hall"), W.state.room)
	Input.action_press("move_right")
	await wait(0.9)
	let_up()
	await wait(0.3)
	check("and stands beside the hole", P.is_on_floor() and absf(y() - 3.0) < 0.1, "%.2f %.2f" % [x(), y()])


## Up the hanging wall with the glove and no ice.
func _glove() -> void:
	if not W.rooms.has("four"):
		await W._bring(World.area_of("four"))
	await _kit("boots")
	W._go_to("road", Vector2(59.0, 4.05))
	await wait(0.4)
	check("up to the glove", await hop2(60.7, 10.0), "%.2f %.2f" % [x(), y()])
	await face(1)
	await shoot(3)
	await wait(0.3)
	await run_to(64.4, 5.0)
	await wait(0.2)
	await tap("use")
	await create_timer(1.2).timeout
	check("the climbing glove", W.state.gear.has("claw"))
	pic("glove")
	await tap("use")
	await create_timer(0.8).timeout
	for d: Drifter in things(func(c: Node) -> bool: return c is Drifter):
		d.die(Vector2.RIGHT)
	W._go_to("hanging", Vector2(26.0, 3.05))
	await wait(0.4)
	await run_to(30.3, 5.0)
	# against the wall: hold it, kick off, jump again in the air and back to it, higher
	for k in 14:
		Input.action_press("move_right")
		Input.action_press("jump")
		await wait(0.30)
		Input.action_release("jump")
		await wait(0.05)
		Input.action_press("jump")
		await wait(0.34)
		Input.action_release("jump")
		for i in 40:
			await step()
			if P._wall != 0 or y() > 17.2:
				break
		if y() > 17.0:
			break
	await wait(0.8)
	let_up()
	await wait(0.3)
	check("the glove alone takes him up the hanging wall", y() > 16.9 and x() > 31.0, "%.2f %.2f" % [x(), y()])
	pic("up_the_wall")


## Gives him just these things and puts every door back as it was.
func _kit(gear: String) -> void:
	W.state.gear = {}
	for g: String in gear.split(",", false):
		W.state.gear[g] = true
	W.state.beam = 0
	W.state.opened = {}
	for r: Room in W.rooms.values():
		for c in r.get_children():
			if c is Thing.Hatch:
				c.kind = W._was(r, c)
				c.swing(false, true)
				c._dress()
	P.outfit(W.state)
	await wait(0.1)


## From a gallery to a ledge beside and above it.
func _over(tx: float, ty: float) -> bool:
	await run_to(9.6)
	return await hop_to(tx, ty)


## Being hurt, dying, and coming back as he was at the last save.
func _harm() -> void:
	if not W.rooms.has("gate"):
		await W._bring("top")
	W._go_to("gate", Vector2(2.9, 3.05))
	W.state.charge = false
	P.can_charge = false
	W.state.energy = W.most()
	W.save(Vector2(2.9, 3.05))
	var most := W.most()
	W.state.killed[199] = true
	mortal = true
	P.safe = 0.0
	var c := Crab.at(W, W.level, Vector2(x() + 1.6, 3.0), -1.0)
	for i in 240:
		await step()
		if W.state.energy < most:
			break
	check("a crab hurts him", W.state.energy == most - c.bite, str(W.state.energy))
	check("and throws him back", absf(P.velocity.x) > 2.0 and P.safe > 0.5)
	pic("hurt")
	var e: int = W.state.energy
	await wait(0.6)
	check("and nothing else hurts him for a moment", W.state.energy == e)
	W.state.energy = 30
	var d := Thing.put(Thing.Pickup.new(), W, W.level, P.global_position + Vector3(0, 0.5, 0), "drop") as Thing.Pickup
	d.build("energy")
	await wait(0.2)
	check("what they drop heals him", W.state.energy == 50, str(W.state.energy))
	W.state.energy = 5
	P.safe = 0.0
	P.hurt(12, P.global_position + Vector3(1, 0, 0))
	check("he dies", not W.playing and W.busy)
	await create_timer(0.5).timeout
	pic("dies")
	await create_timer(3.6).timeout
	check("and is back where he saved, with what he had then", W.playing and at("gate") and absf(x() - 2.9) < 0.1
		and W.state.energy == most and not W.state.killed.has(199) and P.hero.visible, "%.2f %d" % [x(), W.state.energy])
	var l := Lamp.at(W, W.level, Vector2(x() + 0.6, 11.0))
	l._wake = 0.0
	P.safe = 0.0
	for i in 600:
		await step()
		if W.state.energy < most:
			break
	check("a lamp comes down and hunts him", not l.hanging and W.state.energy < most, "%.2f %.2f" % [l.position.x, l.position.y])
	pic("lamp")
	W.state.energy = most
	P.safe = 0.0
	l.die(Vector2.RIGHT)
	var v := Washing.at(W, W.level, Vector2(x() + 3.0, 7.0))
	v.woken = true
	for i in 900:
		await step()
		if i % 60 == 0 and v._dive > 0.1:
			pic("dive")
		if W.state.energy < most:
			break
	check("washing dives at him", W.state.energy < most, "%.2f %.2f" % [v.position.x, v.position.y])
	v.die(Vector2.RIGHT)
	mortal = false


func _tanks() -> void:
	if not W.rooms.has("pad"):
		await W._bring("top")
	W.state.charge = true
	P.can_charge = true
	var had: int = W.state.tanks
	W._go_to("pad", Vector2(15.0, 7.1))
	await wait(0.4)
	await run_to(14.6, 4.0, false)
	Input.action_press("jump")
	Input.action_press("move_left")
	for i in 60:
		await step()
		if x() < 11.2:
			break
	let_up()
	await wait(0.4)
	check("left off the pad, to the ledge", absf(y() - 7.2) < 0.15, "%.2f %.2f" % [x(), y()])
	check("up onto the rock", await hop_to(7.2, 10.6), "%.2f %.2f" % [x(), y()])
	await face(-1)
	await shoot(1)
	check("an ordinary shot does nothing there", not W.state.broken.has("pad/tank_a"))
	await charged()
	Input.action_press("shoot")
	Input.action_press("move_down")
	await wait(1.0)
	Input.action_release("shoot")
	await wait(0.2)
	Input.action_release("move_down")
	await wait(0.3)
	await run_to(3.0, 3.0)
	await wait(0.3)
	check("the tank up in the rock by the pad", W.state.tanks == had + 1 and W.most() == 99 + 100 * W.state.tanks, "%d  %.2f %.2f" % [W.state.tanks, x(), y()])
	pic("tank")


func finger(at_: Vector2, down: bool, n := 0) -> void:
	var e := InputEventScreenTouch.new()
	e.index = n
	e.position = at_
	e.pressed = down
	Input.parse_input_event(e)
	await create_timer(0.1).timeout


func _touch() -> void:
	W._go_to("gate", Vector2(2.9, 3.05))
	await wait(0.4)
	var pad: TouchPad = W.find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c is TouchPad)[0]
	pad.set_active(true)
	await wait(0.3)
	pic("touch")
	var to := func(nm: String) -> Vector2: return pad.get_viewport().get_screen_transform() * (pad._btn[nm].c as Vector2)
	await finger(to.call("use"), true)
	await finger(to.call("use"), false)
	await create_timer(0.5).timeout
	check("by touch: the button reads", W.hud.page_up)
	await finger(Vector2(500, 500), true)
	await finger(Vector2(500, 500), false)
	await create_timer(0.4).timeout
	check("a tap closes the page", not W.hud.page_up and W.playing)
	await finger(to.call("map"), true)
	await finger(to.call("map"), false)
	check("the small map opens the large one", W.hud.map_up)
	await finger(Vector2(500, 500), true)
	await finger(Vector2(500, 500), false)
	check("and a tap closes it", not W.hud.map_up)
	pad.set_active(false)
