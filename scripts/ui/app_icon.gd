class_name AppIcon
extends Control
## App / favicon / system icon. Pixel lock (M1-10): draws the pipeline's palette-strict pixel
## sprite (16x16 app icons, 12x12 status icons, 8x8 favicons) at an integer offset, never scaled but by whole numbers.
## Hover: a 1-px light frame. A missing sprite falls back to a flat palette tile.

const SPRITE := {
	"postbox": "icon_postbox", "ping": "icon_ping", "files": "icon_files", "sheets": "icon_sheets", "connectinn": "icon_rungs", "projects": "icon_files",
	"home": "icon_home", "meeting": "icon_meeting", "camera": "icon_camera", "agent": "icon_agent", "secondly": "icon_secondly", "start": "icon_start", "alert": "icon_alert",
	"cliptok": "fav_cliptok", "reeltube": "fav_reeltube", "scentvault": "fav_scentvault",
	"cartgrave": "fav_cartgrave", "threadbare": "fav_threadbare",
}

var kind := ""
var tile := true            # kept for callers; the sprite carries its own tile
var glyph_color := Color.WHITE
var muted := false
var hovered := false
var zoom := 1               # 2 on the phone, for thumbs


static func make(k: String, side: float, with_tile: bool = true) -> AppIcon:
	var i := AppIcon.new()
	i.kind = k
	i.tile = with_tile
	i.size = Vector2(side, side).floor()
	i.custom_minimum_size = i.size
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i


func _ready() -> void:
	mouse_entered.connect(func(): hovered = true; queue_redraw())
	mouse_exited.connect(func(): hovered = false; queue_redraw())


func sprite_id() -> String:
	if kind == "speaker":
		return "icon_speaker_off" if muted else "icon_speaker_on"
	return SPRITE.get(kind, "")


func _draw() -> void:
	var id := sprite_id()
	var t: Texture2D = Assets.tex(id) if id != "" else null
	if t == null:
		draw_rect(Rect2(Vector2.ZERO, size), Assets.col("mauve_dark"))
		return
	var z := zoom
	if z == 2 and Assets.entries.has(id + "_lg"):   # drawn at that size, not blown up to it
		t = Assets.tex(id + "_lg")
		z = 1
	var ts := t.get_size() * z
	# favicons are 8x8: shown 1:1 even in a 9-px slot; never scaled off the grid
	var off := ((size - ts) / 2.0).floor()
	draw_texture_rect(t, Rect2(off, ts), false)
	if hovered:
		draw_rect(Rect2(off - Vector2.ONE, ts + Vector2(2, 2)), Assets.col("paper_lilac"), false, 1.0)
