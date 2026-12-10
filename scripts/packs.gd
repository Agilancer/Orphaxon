## The light copy of the game (the browser's, and so phones'): an area's part of the kit is a download of its own, fetched
## when he gets there. Everywhere else the kit is in the game already, and nothing here does anything.
## tools/phone_build.py makes the parts. The page fetches them (Godot's HTTPRequest leaves no file behind in a browser)
## and hands them to the engine.
class_name Packs
extends RefCounted

const FETCH := """
window.orphaxon = {part: 0, done: false, failed: ""};
(async (o) => {
	try {
		const r = await fetch(new URL("%s", document.baseURI));
		if (!r.ok) throw new Error(r.status);
		const whole = +r.headers.get("Content-Length") || 8e7;
		const got = [], from = r.body.getReader();
		for (let n = 0; ;) {
			const c = await from.read();
			if (c.done) break;
			got.push(c.value);
			n += c.value.length;
			o.part = Math.min(0.99, n / whole);
		}
		engine.copyToFS("%s", await new Blob(got).arrayBuffer());
		o.done = true;
	} catch (e) { o.failed = String(e); }
})(window.orphaxon);
"""

static var part := 1.0                 # how much of what is being fetched is here, 0 to 1
static var failed := false             # it could not be fetched, and is being tried again
static var _have := {}
static var _noise := []


static func light() -> bool:
	return OS.has_feature("light")


## What the page was told to pass on: --at=store:35:3 (only the tests do).
static func said(what: String) -> String:
	for a in OS.get_cmdline_user_args():
		if light() and a.begins_with("--%s=" % what):
			return a.get_slice("=", 1)
	return ""


## A phone gives the game all of its screen, lying on its side, if it can (an iPhone cannot). Only after a touch.
static func whole_screen() -> void:
	if light() and OS.has_feature("web") and TouchPad.on_phone():
		JavaScriptBridge.eval("""document.documentElement.requestFullscreen?.({navigationUI: "hide"})
			.then(() => screen.orientation?.lock?.("landscape")).catch(() => {})""", true)


## The page's word to who comes with a PC (tools/phone_build.py) is for the title only.
static func no_note() -> void:
	if light() and OS.has_feature("web"):
		JavaScriptBridge.eval("document.getElementById('pc')?.remove()", true)


## The noise the light copy's shaders read (tools/light).
static func noise() -> void:
	if not light():
		return
	var r := load("res://noise.res") as Resource
	_noise = [ImageTexture.create_from_image(r.get_meta("flat")), ImageTexture.create_from_image(r.get_meta("sum")),
		_solid(r.get_meta("deep"), false), _solid(r.get_meta("slope"), true)]
	RenderingServer.global_shader_parameter_set("noise_flat", _noise[0])
	RenderingServer.global_shader_parameter_set("noise_sum", _noise[1])
	RenderingServer.global_shader_parameter_set("noise_deep", _noise[2])
	RenderingServer.global_shader_parameter_set("noise_slope", _noise[3])


static func _solid(from: Array, smaller: bool) -> ImageTexture3D:
	var slices: Array[Image] = []
	slices.assign(from)
	var t := ImageTexture3D.new()
	var n := slices[0].get_width()
	t.create(slices[0].get_format(), n, n, n, smaller, slices)
	return t


## Comes back when the area's pictures are here. `by` is any node in the tree.
static func fetch(area: String, by: Node) -> void:
	if not light() or not OS.has_feature("web") or _have.has(area):
		return
	# phones keep pictures on the graphics chip in one form, computers in another
	var file := "%s_%s.zip" % [area, "s3tc" if RenderingServer.has_os_feature("s3tc") else "etc2"]
	var to := "/tmp/" + file
	part = 0.0
	while not _have.has(area):
		JavaScriptBridge.eval(FETCH % [file, to], true)
		var why := ""
		while why == "" and not JavaScriptBridge.eval("window.orphaxon.done", true):
			part = float(JavaScriptBridge.eval("window.orphaxon.part", true))
			why = str(JavaScriptBridge.eval("window.orphaxon.failed", true))
			await by.get_tree().process_frame
		if why == "" and ProjectSettings.load_resource_pack(to):
			_have[area] = true
			break
		push_warning("%s did not come: %s" % [file, why])
		failed = true
		await by.get_tree().create_timer(3.0).timeout
	failed = false
	part = 1.0
