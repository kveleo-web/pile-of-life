class_name Backdrop
extends Control
## The room behind the monitor. Kept quiet on purpose: a dim wall lit by the screen,
## and the desk. Mood lives on the bezel only. Smooth gradients, not palette-quantized.

const DESK_Y := 334


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(640, 360)
	var wall := Gradient.new()
	wall.set_color(0, Assets.col("ink").darkened(0.25))
	wall.set_color(1, Assets.col("shadow"))
	_grad_rect(Rect2(0, 0, 640, DESK_Y), wall, Vector2(0, 0), Vector2(0, 1))
	# screen light on the wall: cool, faint, centred on the monitor
	var glow := Gradient.new()
	glow.set_color(0, Color(Assets.col("screen_mid"), 0.22))
	glow.set_color(1, Color(Assets.col("screen_mid"), 0.0))
	var g := _grad_rect(Rect2(-120, -150, 720, 560), glow, Vector2(0.5, 0.5), Vector2(1.0, 0.5))
	(g.texture as GradientTexture2D).fill = GradientTexture2D.FILL_RADIAL
	# desk: wood in shadow, lit edge, darker front lip
	var desk := Gradient.new()
	desk.set_color(0, Assets.col("wood").darkened(0.45))
	desk.set_color(1, Assets.col("wood").darkened(0.7))
	_grad_rect(Rect2(0, DESK_Y, 640, 20), desk, Vector2(0, 0), Vector2(0, 1))
	UI.rect(self, Vector2(0, DESK_Y), Vector2(640, 1), "wood")
	UI.rect(self, Vector2(0, DESK_Y + 20), Vector2(640, 6), "void")
	# monitor shadow on the desk
	var sh := ColorRect.new()
	sh.color = Color(0, 0, 0, 0.35)
	sh.position = Vector2(150, DESK_Y + 1)
	sh.size = Vector2(190, 4)
	sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sh)


func _grad_rect(r: Rect2, grad: Gradient, from: Vector2, to: Vector2) -> TextureRect:
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = maxi(2, int(r.size.x / 4.0))
	tex.height = maxi(2, int(r.size.y / 4.0))
	tex.fill_from = from
	tex.fill_to = to
	var t := TextureRect.new()
	t.texture = tex
	t.position = r.position
	t.size = r.size
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(t)
	return t
