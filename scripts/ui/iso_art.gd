class_name IsoArt
## Semi-isometric pixel boxes on the 640x360 grid. One projection everywhere: depth z moves a
## point by (+2, -1) per step, so every receding edge is a clean 2:1 pixel stair. Faces are flat
## palette fills drawn with integer rects (no polygons, no anti-aliasing); light comes from the
## upper left, so top faces are lightest and the right side faces darkest.


## A box whose front face is `r` pushed back by `z0`, `depth` steps deep.
static func box(ci: CanvasItem, r: Rect2i, z0: int, depth: int, front: Color, top: Color, side: Color) -> void:
	var a := r.position.x + 2 * z0
	var b := r.end.x + 2 * z0
	var y := r.position.y - z0
	var yb := r.end.y - z0
	for z in range(1, depth + 1):                    # top face, one row per depth step
		ci.draw_rect(Rect2(a + 2 * z, y - z, b - a, 1), top)
	for z in range(1, depth + 1):                    # right side face, a 2-px column per step
		ci.draw_rect(Rect2(b + 2 * z - 2, y - z, 2, yb - y), side)
	ci.draw_rect(Rect2(a, y, b - a, yb - y), front)


## The same box with a 1-px outline around its silhouette (the box grown by one, drawn first).
static func outlined(ci: CanvasItem, r: Rect2i, z0: int, depth: int, front: String, top: String, side: String, outline: String = "void") -> void:
	var o := Assets.col(outline)
	box(ci, r.grow(1), z0, depth, o, o, o)
	box(ci, r, z0, depth, Assets.col(front), Assets.col(top), Assets.col(side))


## Highlight the front edge of a box's top face (the lit lip nearest the viewer).
static func lip(ci: CanvasItem, r: Rect2i, z0: int, colour: String) -> void:
	ci.draw_rect(Rect2(r.position.x + 2 * z0 + 2, r.position.y - z0 - 1, r.size.x, 1), Assets.col(colour))
