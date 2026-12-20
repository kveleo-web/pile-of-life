extends Node
## Asset access with guaranteed fallbacks.
##
## Reads res://assets/manifest.json and res://assets/palette.hex. `tex(id)` returns the imported
## sprite if it exists, otherwise a flat rectangle in the manifest's fallback colour, so a
## missing or failed MCP asset never breaks the build.

const MANIFEST_PATH := "res://assets/manifest.json"
const PALETTE_PATH := "res://assets/palette.hex"
const FONT_BODY := "res://assets/fonts/pile_regular.fnt"   # Pixelify Sans rasterized at 11 px by tools/make_bitmap_font.py
const FONT_BOLD := "res://assets/fonts/pile_bold.fnt"
const BODY_SIZE := 11
const FONT_LABEL := "res://assets/fonts/Silkscreen-Regular.ttf"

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


func col(name: String) -> Color:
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


## A NinePatchRect for a manifest sprite with nine_patch margins.
func nine_rect(id: String) -> NinePatchRect:
	var n := NinePatchRect.new()
	n.texture = tex(id)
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
	font_label = _pixel_font(FONT_LABEL)
	font_bold = _pixel_font(FONT_BOLD)


func _build_theme() -> Theme:
	var th := Theme.new()
	th.default_font = font_body
	th.default_font_size = BODY_SIZE
	var text := col("lilac_light")
	for type in ["Label", "Button", "RichTextLabel"]:
		th.set_color("font_color", type, text)
	th.set_color("default_color", "RichTextLabel", text)
	th.set_constant("line_spacing", "Label", 2)
	th.set_constant("line_separation", "RichTextLabel", 2)
	th.set_stylebox("normal", "Button", stylebox("ui_button", 3))
	th.set_stylebox("hover", "Button", stylebox("ui_button", 3))
	th.set_stylebox("pressed", "Button", stylebox("ui_button_pressed", 3))
	th.set_stylebox("disabled", "Button", stylebox("ui_button_pressed", 3))
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	th.set_color("font_hover_color", "Button", col("white"))
	th.set_color("font_pressed_color", "Button", col("paper_lilac"))
	th.set_color("font_disabled_color", "Button", col("mauve"))
	th.set_stylebox("panel", "Panel", stylebox("ui_window", 4))
	th.set_stylebox("panel", "PanelContainer", stylebox("ui_window", 4))
	return th


## Label with the pixel font at its native size.
func label(text: String, color_name: String = "lilac_light", caps: bool = false, bold: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font_label if caps else (font_bold if bold else font_body))
	l.add_theme_font_size_override("font_size", 8 if caps else BODY_SIZE)
	l.add_theme_color_override("font_color", col(color_name))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
