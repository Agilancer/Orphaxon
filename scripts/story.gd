## The words of the game, read out of story/script.md. How that file is laid out is said at its head.
class_name Story
extends RefCounted

static var _texts := {}               # name -> {"head": String, "body": String, "words": as it stands in the file}


static func _load() -> void:
	var t := FileAccess.get_file_as_string("res://story/script.md")
	assert(t != "", "story/script.md is missing")
	var name_ := ""
	var head := ""
	var lines: PackedStringArray = []
	for raw in (t + "\n## ").split("\n"):
		var l := raw.strip_edges(false, true)
		if l.begins_with("## ") or l == "##":
			if name_ != "":
				var body := "\n".join(lines).strip_edges()
				_texts[name_] = {"head": head, "body": body}
			name_ = l.substr(3).strip_edges() if l.length() > 3 else ""
			head = ""
			lines = []
		elif l.begins_with("# ") or l.begins_with(">"):
			continue
		elif head == "" and l.begins_with("[") and l.ends_with("]"):
			head = l.substr(1, l.length() - 2)
		else:
			lines.append(l)


static func has(which: String) -> bool:
	if _texts.is_empty():
		_load()
	return _texts.has(which)


static func head(which: String) -> String:
	return _the(which).head


static func body(which: String) -> String:
	return _the(which).body


# has() reads the file in, so it must not stand inside an assert: an exported game leaves those out
static func _the(which: String) -> Dictionary:
	if has(which):
		return _texts[which]
	push_error("no such text: " + which)
	return {"head": "", "body": ""}


## With its crossings-out marked for a RichTextLabel.
static func marked(which: String) -> String:
	var parts := body(which).split("~~")
	var s := ""
	for i in parts.size():
		s += "[s]%s[/s]" % parts[i] if i % 2 == 1 else parts[i]
	return s


## Broken into what one hears or reads at a time: a sentence or two, no more than about sixty letters.
static func pieces(which: String) -> PackedStringArray:
	var out: PackedStringArray = []
	var line := ""
	for s in body(which).replace("\n", " ").split(". ", false):
		var t := s.strip_edges()
		if t == "":
			continue
		if not (t.ends_with(".") or t.ends_with("?")):
			t += "."
		if line != "" and line.length() + t.length() > 62:
			out.append(line)
			line = t
		else:
			line = (line + " " + t).strip_edges()
	if line != "":
		out.append(line)
	return out
