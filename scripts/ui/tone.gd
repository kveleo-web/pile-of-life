class_name Tone
extends CanvasLayer
## The three-ink look (M1-17): paper, accent and ink, picked by mood and status, applied by
## shaders/tone_remap.gdshader over everything drawn below this layer.
##
## Art is drawn in three slot colours (skin_light = paper, alert_red = accent, ink = ink); the
## shader also maps every other palette colour to a role, so code-drawn screens and any art not
## yet redrawn follow the same three inks, mid tones as fixed dot patterns.

const PAPER := 0
const ACCENT := 1
const INK := 2
const INK_PAPER_50 := 3
const INK_DOTS := 4
const PAPER_DOTS := 5
const ACCENT_PAPER_50 := 6
const ACCENT_INK_50 := 7
const ACCENT_DOTS := 8

## palette name -> role
const ROLES := {
	"void": INK, "ink": INK, "shadow": PAPER_DOTS, "dusk": INK_PAPER_50, "mauve_dark": INK_PAPER_50,
	"mauve": INK_DOTS, "paper_lilac": PAPER, "lilac_light": PAPER, "white": PAPER,
	"sketch_ink": ACCENT, "sketch_ink_light": ACCENT_PAPER_50,
	"screen_deep": INK, "screen_dark": PAPER_DOTS, "screen_mid": ACCENT, "screen_light": ACCENT_PAPER_50,
	"screen_glare": PAPER, "amber_light": ACCENT_PAPER_50, "alert_red": ACCENT, "peach": ACCENT_PAPER_50,
	"skin_light": PAPER, "skin_mid": ACCENT_DOTS, "wood": ACCENT_INK_50, "perfume_pink": ACCENT_PAPER_50,
	"leaf": ACCENT, "mood_0_mint": ACCENT, "mood_1_green": ACCENT, "mood_2_yellow": ACCENT,
	"mood_3_amber": ACCENT, "mood_4_orange": ACCENT, "mood_5_red": ACCENT, "mood_6_blood": ACCENT_INK_50,
	"mood_7_rot": INK,
}

## mood step (0 calm .. 5 worst, the same steps as the mood frame) -> [paper, accent, ink]
const MOOD_SETS := [
	["screen_glare", "screen_mid", "screen_deep"],   # calm: blueprint blue
	["lilac_light", "sketch_ink", "ink"],            # fine: teal
	["skin_light", "mood_4_orange", "ink"],          # strained: orange
	["skin_light", "alert_red", "ink"],              # stressed: red
	["skin_light", "mood_5_red", "mood_7_rot"],      # critical: deep red on rot
	["skin_light", "mood_6_blood", "mood_7_rot"],    # breaking: blood
]
const EVENING_PAPER := "paper_lilac"                 # status: after hours the paper dims
const COLLAPSE_SET := ["mood_6_blood", "mood_5_red", "mood_7_rot"]
const SWAP_SECONDS := 0.5

var rect: ColorRect
var current: Array = []
var _t := 1.0


func _ready() -> void:
	layer = 100
	rect = ColorRect.new()
	rect.size = Vector2(640, 360)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/tone_remap.gdshader")
	var pal := PackedVector3Array()
	var roles := PackedInt32Array()
	var names: Array = Assets.palette_names.keys()
	for i in 32:
		var c: Color = Assets.palette[i] if i < Assets.palette.size() else Color.BLACK
		pal.append(Vector3(c.r, c.g, c.b))
		roles.append(ROLES.get(names[i] if i < names.size() else "", PAPER))
	mat.set_shader_parameter("pal", pal)
	mat.set_shader_parameter("roles", roles)
	rect.material = mat
	add_child(rect)
	current = MOOD_SETS[3]
	_apply(current, current, 1.0)


static func mood_step(mood01: float) -> int:
	var stress := 1.0 - mood01
	return mini(int(floor(pow(stress, 1.3) * 6.0 + 0.0001)), 5)


static func set_for(mood01: float, evening: bool, collapsed: bool) -> Array:
	if collapsed:
		return COLLAPSE_SET
	var s: Array = MOOD_SETS[mood_step(mood01)].duplicate()
	if evening:
		s[0] = EVENING_PAPER
	return s


## Called every frame by the director; a new set dissolves in over SWAP_SECONDS.
func update(mood01: float, evening: bool, collapsed: bool, delta: float) -> void:
	var want := set_for(mood01, evening, collapsed)
	if want != current:
		var shown := _shown()
		current = want
		_t = 0.0
		_apply(current, shown, 0.0)
	elif _t < 1.0:
		_t = minf(_t + delta / SWAP_SECONDS, 1.0)
		(rect.material as ShaderMaterial).set_shader_parameter("swap", _t)


var _old: Array = []


func _shown() -> Array:
	return current if _t >= 1.0 or _old.is_empty() else _old


func _apply(new_set: Array, old_set: Array, t: float) -> void:
	_old = old_set
	var m := rect.material as ShaderMaterial
	for i in 3:
		var key: String = ["paper", "accent", "ink"][i]
		var c := Assets.raw(new_set[i])
		var o := Assets.raw(old_set[i])
		m.set_shader_parameter(key, Vector3(c.r, c.g, c.b))
		m.set_shader_parameter("old_" + key, Vector3(o.r, o.g, o.b))
	m.set_shader_parameter("swap", t)
