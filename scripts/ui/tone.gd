class_name Tone
extends CanvasLayer
## The mood grade (M2-01): a 32-colour table per mood, applied by shaders/tone_remap.gdshader to
## everything drawn below this layer. The art keeps its own colours; her mood changes the light:
## clear when she's fine, warm and close when it's a strain, cold and drained when it's bad.
## The three accent slots (accent, its dark, its pale) are set outright per mood, so the UI's
## one signal colour still tells the mood at a glance.

const ACCENT := "alert_red"
const ACCENT_DARK := "sketch_ink"
const ACCENT_PALE := "sketch_ink_light"
## what the screen's UI is made of: graded at a third of the strength, so text stays readable
const PAPER_SLOTS := ["skin_light", "white", "mauve", "dusk", "ink", "void", "mauve_dark"]

## mood step (0 calm .. 5 worst, the same steps as the mood frame)
## acc / dark / pale: the accent slots; tint: multiplied in; sat: 1 = as painted; dim: 1 = as painted
const MOODS := [
	{"acc": "2f8f97", "dark": "1d5c66", "pale": "bfe0dc", "tint": "ffffff", "sat": 1.0, "dim": 1.0},
	{"acc": "3f7fb0", "dark": "234e78", "pale": "c4dcec", "tint": "fdfaf6", "sat": 0.96, "dim": 0.99},
	{"acc": "d9822b", "dark": "8a4a1c", "pale": "fbdcae", "tint": "fff0d6", "sat": 0.92, "dim": 0.97},
	{"acc": "d8573f", "dark": "86302c", "pale": "f8cdbd", "tint": "f8dcd6", "sat": 0.82, "dim": 0.92},
	{"acc": "c23a44", "dark": "6b1f30", "pale": "efc0c0", "tint": "ccd2e6", "sat": 0.6, "dim": 0.84},
	{"acc": "a32638", "dark": "511524", "pale": "e3aaa6", "tint": "d8a8b0", "sat": 0.52, "dim": 0.68},
]
const EVENING := {"tint": "c9bfe6", "sat": 0.9, "dim": 0.84}   # after hours: on top of the mood
const COLLAPSE := ["1a0b10", "3d1019", "7a1f29", "b8453c"]      # dark to light, by brightness
const SWAP_SECONDS := 0.5

var rect: ColorRect
var current := ""
var _t := 1.0
var _old := ""


func _ready() -> void:
	layer = 100
	rect = ColorRect.new()
	rect.size = Vector2(640, 360)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/tone_remap.gdshader")
	var pal := PackedVector3Array()
	for i in 32:
		pal.append(_v(Assets.palette[i] if i < Assets.palette.size() else Color.BLACK))
	mat.set_shader_parameter("pal", pal)
	rect.material = mat
	add_child(rect)
	current = key_for(1.0, false, false)
	_old = current
	_apply()


static func _v(c: Color) -> Vector3:
	return Vector3(c.r, c.g, c.b)


static func mood_step(mood01: float) -> int:
	var stress := 1.0 - mood01
	return mini(int(floor(pow(stress, 1.3) * 6.0 + 0.0001)), 5)


static func key_for(mood01: float, evening: bool, collapsed: bool) -> String:
	return "x" if collapsed else str(mood_step(mood01)) + ("e" if evening else "")


static func _grade(c: Color, tint: Color, sat: float, dim: float, k: float) -> Color:
	var l := c.get_luminance()
	var s := lerpf(1.0, sat, k)
	var out := Color(lerpf(l, c.r, s), lerpf(l, c.g, s), lerpf(l, c.b, s))
	out = out * Color.WHITE.lerp(tint, k) * lerpf(1.0, dim, k)
	out.a = 1.0
	return out.clamp()


## The 32 colours shown for a key, in palette order.
static func table(key: String) -> PackedColorArray:
	var out := PackedColorArray()
	var names: Array = Assets.palette_names.keys()
	for i in 32:
		var c: Color = Assets.palette[i] if i < Assets.palette.size() else Color.BLACK
		var n: String = names[i] if i < names.size() else ""
		if key == "x":
			var l := c.get_luminance()
			out.append(Color.html(COLLAPSE[0 if l < 0.2 else (1 if l < 0.42 else (2 if l < 0.72 else 3))]))
			continue
		var m: Dictionary = MOODS[int(key.left(1))]
		var k := 0.34 if n in PAPER_SLOTS else 1.0
		match n:
			ACCENT: c = Color.html(m["acc"])
			ACCENT_DARK: c = Color.html(m["dark"])
			ACCENT_PALE: c = Color.html(m["pale"])
			_: c = _grade(c, Color.html(m["tint"]), m["sat"], m["dim"], k)
		if key.ends_with("e"):
			var ek := 0.0 if n == ACCENT else k
			c = _grade(c, Color.html(EVENING["tint"]), EVENING["sat"], EVENING["dim"], ek)
		out.append(c)
	return out


## Called every frame by the director; a new table dissolves in over SWAP_SECONDS.
func update(mood01: float, evening: bool, collapsed: bool, delta: float) -> void:
	var want := key_for(mood01, evening, collapsed)
	if want != current:
		_old = current
		current = want
		_t = 0.0
		_apply()
	elif _t < 1.0:
		_t = minf(_t + delta / SWAP_SECONDS, 1.0)
		(rect.material as ShaderMaterial).set_shader_parameter("swap", _t)


func _apply() -> void:
	var m := rect.material as ShaderMaterial
	for pair in [["lut", current], ["old_lut", _old]]:
		var v := PackedVector3Array()
		for c in table(pair[1]):
			v.append(_v(c))
		m.set_shader_parameter(pair[0], v)
	m.set_shader_parameter("swap", _t)
