class_name People
## The cast (M2-02). One lookup for everyone's face and pronouns, so a name always comes with the
## same person wherever it turns up. Strangers and channels get a plain tile with their initial.

const PRONOUNS := {
	"she": {"they": "she", "them": "her", "their": "her", "theirs": "hers"},
	"he": {"they": "he", "them": "him", "their": "his", "theirs": "his"},
	"they": {"they": "they", "them": "them", "their": "their", "theirs": "theirs"},
}
static var _data := {}


static func all() -> Dictionary:
	if _data.is_empty():
		var f := FileAccess.open("res://data/people.json", FileAccess.READ)
		if f:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_data = d.get("people", {})
	return _data


## The full name for a name, a first name, or a "Name: line" in a channel; "" if it's nobody.
static func who(s: String) -> String:
	if all().has(s):
		return s
	var first := s.get_slice(":", 0).strip_edges()
	for n in all():
		if String(n).get_slice(" ", 0) == first:
			return n
	return ""


## mood: "" | "warm" | "tense". Falls back to the resting face, then to "".
static func face(name: String, mood: String = "") -> String:
	var p: Dictionary = all().get(who(name), {})
	if p.is_empty():
		return ""
	var id := "face_" + String(p["face"])
	if mood != "" and Assets.entries.has(id + "_" + mood):
		return id + "_" + mood
	return id if Assets.entries.has(id) else ""


static func pronouns(line: String, name: String) -> String:
	var set_: Dictionary = PRONOUNS[String(all().get(name, {}).get("pronoun", "they"))]
	for k in set_:
		line = line.replace("{" + k + "}", set_[k])
	return line


## The wall behind them: two neighbouring tones, dithered.
static func backdrop(parent: Node, name: String, pos: Vector2, size: Vector2) -> ColorRect:
	var bg: Array = all().get(who(name), {}).get("bg", ["mauve", "dusk"])
	return UI.dither(parent, pos, size, false, bg[0], bg[1])


## A framed portrait. The face stands on the frame's bottom edge; returns the picture, for set_mood.
static func portrait(parent: Node, name: String, pos: Vector2, size: Vector2, mood: String = "") -> TextureRect:
	UI.rect(parent, pos, size, "ink")
	var inner := Control.new()
	inner.position = pos + Vector2.ONE
	inner.size = size - Vector2(2, 2)
	inner.clip_contents = true
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(inner)
	backdrop(inner, name, Vector2.ZERO, inner.size)
	var id := face(name, mood)
	if id == "":
		return null
	return UI.sprite(inner, id, Vector2(floorf((inner.size.x - 44.0) / 2.0), maxf(0.0, inner.size.y - 52.0)))


static func set_mood(pic: TextureRect, name: String, mood: String) -> void:
	var id := face(name, mood)
	if is_instance_valid(pic) and id != "":
		pic.texture = Assets.tex(id)


## 24x24: their head, or a tile with an initial (# for a channel).
static func avatar(parent: Node, name: String, pos: Vector2) -> void:
	var n := who(name)
	UI.rect(parent, pos, Vector2(24, 24), "ink")
	if n != "" and Assets.entries.has("head_" + String(all()[n]["face"])):
		var c := Control.new()
		c.position = pos + Vector2.ONE
		c.size = Vector2(22, 22)
		c.clip_contents = true
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(c)
		backdrop(c, n, Vector2.ZERO, c.size)
		UI.sprite(c, "head_" + String(all()[n]["face"]), Vector2(-1, -1))
		return
	UI.rect(parent, pos + Vector2.ONE, Vector2(22, 22), "sketch_ink_light")
	var ch := name.left(1).to_upper()
	UI.text(parent, ch, pos + Vector2(floorf((24.0 - UI.text_width(ch, Assets.BODY_SIZE, true)) / 2.0), 4), "ink", 0, false, true)
