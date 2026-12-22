extends Node
## Asset access with guaranteed fallbacks.
##
## Reads res://assets/manifest.json and res://assets/palette.hex. `tex(id)` returns the imported
## sprite if it exists, otherwise a flat rectangle in the manifest's fallback colour, so a
## missing or failed MCP asset never breaks the build.

const MANIFEST_PATH := "res://assets/manifest.json"
const PALETTE_PATH := "res://assets/palette.hex"
# Pixel lock (M1-10): every glyph is a bitmap on the 640x360 grid, no anti-aliasing, no hinting.
const FONT_BODY := "res://assets/fonts/pile_regular.fnt"   # Departure Mono rasterized at 11 px by tools/make_bitmap_font.py
const FONT_BOLD := "res://assets/fonts/pile_bold.fnt"
const FONT_LABEL := FONT_BODY   # caps labels share the body face (M3-03): tracked 8-px caps strained the eye
const BODY_SIZE := 11
const LABEL_SIZE := BODY_SIZE
const LABEL_LIFT := 2.0      # layouts place caps for the old 8-px face; the 11-px one starts higher

var palette: PackedColorArray = PackedColorArray()
var palette_names: Dictionary = {}   # name -> Color
var entries: Dictionary = {}         # id -> manifest entry
var missing: Array[String] = []      # ids that fell back (shown in the debug overlay)
var font_body: Font
var font_label: Font
var font_bold: Font         # names and headings
var theme: Theme

var _cache: Dictionary = {}


func _ready() -> void:
	_load_palette()
	_load_manifest()
	_load_fonts()
	theme = _build_theme()


# ------------------------------------------------------------------ palette
func _load_palette() -> void:
	var f := FileAccess.open(PALETTE_PATH, FileAccess.READ)
	if f == null:
		push_warning("palette.hex missing, using greys")
		for i in 32:
			palette.append(Color(i / 31.0, i / 31.0, i / 31.0))
		return
	for line in f.get_as_text().split("\n"):
		line = line.strip_edges()
		if line.length() == 6:
			palette.append(Color.html("#" + line))


## Paper UI (M1-17, recoloured in M2-01): code-drawn screens were dark panels with light text;
## they turn over: panels are paper or a light tint, text and lines are ink, side notes a softer
## ink. Every signal colour a screen asks for becomes the mood's accent, so the UI keeps exactly
## one accent while the art keeps its own colours (those go through raw()).
const INK_UI := {
	"void": "skin_light", "dusk": "skin_light", "screen_deep": "skin_light",
	"shadow": "mauve", "screen_dark": "mauve",
	"mauve_dark": "mauve_dark", "mauve": "mauve_dark", "paper_lilac": "ink", "lilac_light": "ink",
	"white": "ink", "screen_glare": "ink",
	"screen_mid": "alert_red", "leaf": "alert_red", "sketch_ink": "alert_red",
	"screen_light": "sketch_ink_light", "amber_light": "sketch_ink_light", "peach": "sketch_ink_light",
	"perfume_pink": "sketch_ink_light", "skin_mid": "sketch_ink_light", "wood": "sketch_ink",
	"mood_0_mint": "alert_red", "mood_1_green": "alert_red", "mood_2_yellow": "alert_red",
	"mood_3_amber": "alert_red", "mood_4_orange": "alert_red", "mood_5_red": "alert_red",
	"mood_6_blood": "sketch_ink", "mood_7_rot": "ink",
}


func col(name: String) -> Color:
	return palette_names.get(INK_UI.get(name, name), Color.MAGENTA)


## The colour itself, untranslated (art that must keep its value, e.g. the tone shader's palette).
func raw(name: String) -> Color:
	return palette_names.get(name, Color.MAGENTA)


func mood_ramp() -> PackedColorArray:
	var out := PackedColorArray()
	for i in range(24, 32):
		out.append(palette[i] if i < palette.size() else Color.BLACK)
	return out


# ------------------------------------------------------------------ manifest
func _load_manifest() -> void:
	var f := FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	if f == null:
		push_warning("manifest.json missing: every sprite will be a fallback rectangle")
		return
	var data = JSON.parse_string(f.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		push_warning("manifest.json unreadable")
		return
	var names: Array = data.get("palette_names", [])
	for i in min(names.size(), palette.size()):
		palette_names[names[i]] = palette[i]
	for e in data.get("assets", []):
		if e.get("status", "") == "quarantined":
			continue   # off-style art kept out of the game (pixel lock, M1-10)
		entries[e["id"]] = e


func tex(id: String) -> Texture2D:
	if _cache.has(id):
		return _cache[id]
	var t: Texture2D = null
	var e: Dictionary = entries.get(id, {})
	if not e.is_empty():
		var path: String = "res://assets/" + str(e["file"])
		if ResourceLoader.exists(path):
			t = load(path)
	if t == null:
		t = _fallback(id, e)
	_cache[id] = t
	return t


func _fallback(id: String, e: Dictionary) -> Texture2D:
	missing.append(id)
	push_warning("asset '%s' missing, using fallback rectangle" % id)
	var size: Array = e.get("size", [8, 8])
	var c := Color.html("#" + str(e.get("fallback_color", "ff00ff")))
	var img := Image.create(int(size[0]), int(size[1]), false, Image.FORMAT_RGBA8)
	img.fill(c)
	# 1px darker border so fallbacks read as "placeholder" rather than as art
	var edge := c.darkened(0.4)
	for x in img.get_width():
		img.set_pixel(x, 0, edge)
		img.set_pixel(x, img.get_height() - 1, edge)
	for y in img.get_height():
		img.set_pixel(0, y, edge)
		img.set_pixel(img.get_width() - 1, y, edge)
	return ImageTexture.create_from_image(img)


func nine(id: String) -> Array:
	return entries.get(id, {}).get("nine_patch", [2, 2, 2, 2])


## A box for a manifest UI id: a NinePatchRect of the sprite; flat vector chrome when the sprite
## is missing (procedural fallback) or the id is listed in VECTOR_UI.
func nine_rect(id: String) -> Control:
	var t := tex(id)
	if id in VECTOR_UI or id in missing:
		var p := Panel.new()
		p.add_theme_stylebox_override("panel", ui_box(id))
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return p
	var n := NinePatchRect.new()
	n.texture = t
	var m := nine(id)
	n.patch_margin_left = m[0]
	n.patch_margin_top = m[1]
	n.patch_margin_right = m[2]
	n.patch_margin_bottom = m[3]
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return n


func stylebox(id: String, content_margin: int = -1) -> StyleBox:
	var sb := StyleBoxTexture.new()
	sb.texture = tex(id)
	var m := nine(id)
	sb.texture_margin_left = m[0]
	sb.texture_margin_top = m[1]
	sb.texture_margin_right = m[2]
	sb.texture_margin_bottom = m[3]
	if content_margin >= 0:
		sb.content_margin_left = content_margin
		sb.content_margin_right = content_margin
		sb.content_margin_top = content_margin
		sb.content_margin_bottom = content_margin
	return sb


# ------------------------------------------------------------------ fonts / theme
func _pixel_font(path: String) -> Font:
	if not ResourceLoader.exists(path):
		return ThemeDB.fallback_font
	var f: FontFile = load(path)
	f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	f.hinting = TextServer.HINTING_NONE
	f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	f.generate_mipmaps = false
	f.multichannel_signed_distance_field = false
	return f


func _load_fonts() -> void:
	font_body = _pixel_font(FONT_BODY)
	font_bold = _pixel_font(FONT_BOLD)
	font_label = _pixel_font(FONT_LABEL)


func _build_theme() -> Theme:
	var th := Theme.new()
	th.default_font = font_body
	th.default_font_size = BODY_SIZE
	var text := col("lilac_light")
	for type in ["Label", "Button", "RichTextLabel"]:
		th.set_color("font_color", type, text)
	th.set_color("default_color", "RichTextLabel", text)
	th.set_constant("line_spacing", "Label", 1)
	th.set_constant("line_separation", "RichTextLabel", 1)
	# retro-OS buttons (M1-19): paper face on a 2-px ink base; pressing sinks the face under a thick top.
	# Hover keeps the face and turns the label to the accent; flat boxes only if the sprites are missing.
	th.set_stylebox("normal", "Button", _button_style("ui_button", false))
	th.set_stylebox("hover", "Button", _button_style("ui_button", false))
	th.set_stylebox("pressed", "Button", _button_style("ui_button_pressed", true))
	th.set_stylebox("disabled", "Button", _button_style("ui_button_pressed", true))
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	th.set_color("font_hover_color", "Button", col("alert_red"))
	th.set_color("font_pressed_color", "Button", col("white"))
	th.set_color("font_disabled_color", "Button", col("mauve"))   # solid ink on the sunk face: dots made it unreadable
	var panel: StyleBox = ui_box("ui_window") if _is_missing("ui_window") else stylebox("ui_window")
	th.set_stylebox("panel", "Panel", panel)
	th.set_stylebox("panel", "PanelContainer", panel)
	return th


func _is_missing(id: String) -> bool:
	tex(id)
	return id in missing


func _button_style(id: String, pressed: bool) -> StyleBox:
	if _is_missing(id):
		return button_box("screen_mid", "screen_dark", true) if pressed else button_box("dusk", "ink")
	var sb := stylebox(id)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 3 if pressed else 2
	sb.content_margin_bottom = 2 if pressed else 3
	return sb


func button_box(face: String, base: String, pressed: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col(face)
	sb.border_color = col(base)
	sb.set_border_width_all(1)
	sb.border_width_bottom = 1 if pressed else 2
	sb.anti_aliasing = false
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 2 + (1 if pressed else 0)
	sb.content_margin_bottom = 2 if pressed else 2
	if pressed:
		sb.expand_margin_top = -1   # the face sinks by one logical px
	return sb


## Ids still drawn as flat palette boxes. Empty since M1-19: the ui_* pieces are three-ink
## Pixelwright nine-slices; ui_box stays as the fallback when one is missing.
const VECTOR_UI: Array[String] = []


func ui_box(id: String) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.anti_aliasing = false
	match id:
		"ui_window":
			sb.bg_color = col("shadow")
			sb.border_color = col("dusk")
			sb.set_border_width_all(1)
			sb.set_corner_radius_all(2)
		"ui_titlebar":
			sb.bg_color = col("ink")
			sb.corner_radius_top_left = 2
			sb.corner_radius_top_right = 2
		"ui_tab":
			sb.bg_color = col("ink")
			sb.corner_radius_top_left = 2
			sb.corner_radius_top_right = 2
		"ui_tab_active":
			sb.bg_color = col("dusk")
			sb.corner_radius_top_left = 2
			sb.corner_radius_top_right = 2
			sb.border_color = col("screen_mid")
			sb.border_width_top = 2
		_:
			sb.bg_color = col("dusk")
			sb.set_corner_radius_all(2)
	return sb


## Label in the UI face. caps: small tracked all-caps label (titles, section heads).
func label(text: String, color_name: String = "lilac_light", caps: bool = false, bold: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.uppercase = caps
	l.add_theme_font_override("font", font_label if caps else (font_bold if bold else font_body))
	l.add_theme_font_size_override("font_size", LABEL_SIZE if caps else BODY_SIZE)
	l.add_theme_color_override("font_color", col(color_name))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
