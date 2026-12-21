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


## What's behind them: one flat, untranslated.
static func backdrop(parent: Node, name: String, size: Vector2) -> void:
	var r := UI.rect(parent, Vector2.ZERO, size, "dusk")
	r.color = Assets.raw(String(all().get(who(name), {}).get("bg", "mauve")))


## A framed portrait, looking out. The sprite is 88x100; a smaller frame closes in on the face
## (FOCUS sits at the same height in every frame). Returns the picture, for set_mood.
const FOCUS := Vector2(44, 47)

static func portrait(parent: Node, name: String, pos: Vector2, size: Vector2, mood: String = "", focus: Vector2 = FOCUS) -> TextureRect:
	UI.rect(parent, pos, size, "ink")
	var inner := Control.new()
	inner.position = pos + Vector2.ONE
	inner.size = size - Vector2(2, 2)
	inner.clip_contents = true
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(inner)
	backdrop(inner, name, inner.size)
	var id := face(name, mood)
	if id == "":
		return null
	var at := (inner.size * 0.5 - focus).round()
	at.y = maxf(at.y, inner.size.y - 100.0)          # shoulders never float
	if inner.size.y >= 100.0:
		at.y = inner.size.y - 100.0
	return UI.sprite(inner, id, at)


static func set_mood(pic: TextureRect, name: String, mood: String) -> void:
	var id := face(name, mood)
	if is_instance_valid(pic) and id != "":
		pic.texture = Assets.tex(id)


## 24x24 for lists: one eye. A stranger or a channel gets a tile with an initial (# for a channel).
static func avatar(parent: Node, name: String, pos: Vector2) -> void:
	var n := who(name)
	if n != "" and face(n) != "":
		portrait(parent, n, pos, Vector2(24, 24), "", Vector2(33, 43))
		return
	UI.rect(parent, pos, Vector2(24, 24), "ink")
	UI.rect(parent, pos + Vector2.ONE, Vector2(22, 22), "sketch_ink_light")
	var ch := name.left(1).to_upper()
	UI.text(parent, ch, pos + Vector2(floorf((24.0 - UI.text_width(ch, Assets.BODY_SIZE, true)) / 2.0), 4), "ink", 0, false, true)
