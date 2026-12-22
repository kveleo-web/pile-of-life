class_name Tone
extends CanvasLayer
## Five inks (M2-03), picked by her mood, applied by shaders/tone_remap.gdshader to everything
## drawn below this layer. The sets tell the run: cold navy on cream while she copes, a street at
## noon in red, blue and black when it's a strain, and a sick acid green with one drop of red
## when it's bad. Mid tones are fixed screentone, never a blend.

enum { K, P, T, A, B, S }     # ink, paper, mid tone, accent, second colour, soft ink (small text)

## palette name -> [ink, second ink, pattern] (patterns: 0 solid, 1 checker, 2 dots 1/4, 3 dots 1/8)
const ROLES := {
	"void": [K, K, 0], "ink": [K, K, 0], "shadow": [K, S, 2], "dusk": [T, T, 0], "mauve_dark": [S, S, 0],
	"mauve": [P, T, 2], "paper_lilac": [T, K, 2], "lilac_light": [P, T, 1], "white": [P, P, 0],
	"sketch_ink": [A, K, 1], "sketch_ink_light": [T, T, 0],
	"screen_deep": [K, K, 0], "screen_dark": [B, K, 1], "screen_mid": [B, B, 0], "screen_light": [B, P, 1],
	"screen_glare": [P, B, 2], "amber_light": [P, P, 0], "alert_red": [A, A, 0], "peach": [P, P, 0],
	"skin_light": [P, P, 0], "skin_mid": [P, T, 1], "wood": [T, K, 1], "perfume_pink": [A, P, 1],
	"leaf": [B, K, 1], "mood_0_mint": [K, B, 2], "mood_1_green": [T, T, 0], "mood_2_yellow": [T, P, 1],
	"mood_3_amber": [T, K, 2], "mood_4_orange": [A, P, 2], "mood_5_red": [A, A, 0],
	"mood_6_blood": [K, T, 2], "mood_7_rot": [K, K, 0],
}

## mood step (0 calm .. 5 worst, the same steps as the mood frame) -> ink, paper, tone, accent, second, soft
const SETS := [
	["20284a", "e9e3d2", "aab2b8", "3f6596", "7f9cc0", "5d6580"],   # calm: one pen, one page
	["1f2340", "e6dfcc", "b0ad9f", "2d6f8e", "93aab0", "5f6070"],   # fine
	["1a1512", "ddd2ba", "a8987c", "c2331c", "2a6d8c", "665a4a"],   # strained: noon, no shade
	["140f10", "d3c4ab", "998468", "b8200f", "1f5266", "5e4c40"],   # stressed
	["12300e", "9ccb18", "689c18", "a3200c", "3c6a12", "2a4f0e"],   # critical: acid
	["0c1f0c", "86a816", "557a12", "8f0f08", "28500f", "223f0c"],   # breaking
]
## after hours the page goes grey-blue; the bad moods stay the colour they are, only darker
const EVENING_PAPER := ["a9b0bf", "a6abb5", "a8a08f", "a08e78", "83aa1c", "6f8e15"]
const EVENING_TONE := ["7a8399", "7c8290", "7d705c", "745f4b", "567f16", "486810"]
const GREY_SECOND := ["8a9099", "85868a", "857c70", "786a5c", "55701f", "425c14"]   # what the second colour fades to
const TITLE := ["140f10", "e6dfcc", "a8987c", "c2331c", "2a6d8c", "665a4a"]   # the poster (M3-01)
const COLLAPSE := ["120406", "a3180c", "5e0d0b", "120406", "3a0808", "120406"]
const SWAP_SECONDS := 0.5

var rect: ColorRect
var current := ""
var grey := false        # (M1-46) the days after someone: the accent and the second colour are gone
var poster := false      # the start screen has its own set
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
	var roles: Array[Vector3i] = []
	var names: Array = Assets.palette_names.keys()
	for i in 32:
		pal.append(_v(Assets.palette[i] if i < Assets.palette.size() else Color.BLACK))
		var r: Array = ROLES.get(names[i] if i < names.size() else "", [P, P, 0])
		roles.append(Vector3i(r[0], r[1], r[2]))
	mat.set_shader_parameter("pal", pal)
	mat.set_shader_parameter("roles", roles)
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


## The six inks for a key.
static func inks(key: String) -> Array:
	if key == "x":
		return COLLAPSE
	if key == "t":
		return TITLE
	var i := int(key.left(1))
	var s: Array = SETS[i].duplicate()
	if key.contains("g"):
		s[A] = s[S]
		s[B] = GREY_SECOND[i]
	if key.contains("e"):
		s[P] = EVENING_PAPER[i]
		s[T] = EVENING_TONE[i]
	return s


## Called every frame by the director; a new set dissolves in over SWAP_SECONDS.
func update(mood01: float, evening: bool, collapsed: bool, delta: float) -> void:
	var want := "t" if poster else key_for(mood01, evening, collapsed) + ("g" if grey and not collapsed else "")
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
	for pair in [["inks", current], ["old_inks", _old]]:
		var v := PackedVector3Array()
		for h in inks(pair[1]):
			v.append(_v(Color.html(h)))
		m.set_shader_parameter(pair[0], v)
	m.set_shader_parameter("swap", _t)
