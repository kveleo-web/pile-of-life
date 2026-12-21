class_name DitherRect
extends ColorRect
## A flat colour with a second one woven in on the pixel grid (M2-01).

var dots := Color.BLACK
var checker := true

static var _tex := {}


func _draw() -> void:
	var step := 2 if checker else 4
	if not _tex.has(checker):   # one small white tile per pattern, tinted when drawn
		var img := Image.create(step, step, false, Image.FORMAT_RGBA8)
		for y in step:
			for x in step:
				var on := (x + y) % 2 == 0 if checker else (x % 2 == 0 and y % 2 == 0 and (x / 2 + y / 2) % 2 == 0)
				img.set_pixel(x, y, Color.WHITE if on else Color(1, 1, 1, 0))
		_tex[checker] = ImageTexture.create_from_image(img)
	draw_texture_rect(_tex[checker], Rect2(Vector2.ZERO, size), true, dots)
