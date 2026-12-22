class_name UI
## Small constructors shared by all screens. Pure layout helpers, no art.


static func flat(color_name: String, margin: int = 2, border_name: String = "") -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Assets.col(color_name)
	sb.content_margin_left = margin
	sb.content_margin_right = margin
	sb.content_margin_top = maxi(1, margin - 1)
	sb.content_margin_bottom = maxi(1, margin - 1)
	if border_name != "":
		sb.border_color = Assets.col(border_name)
		sb.set_border_width_all(1)
	sb.anti_aliasing = false
	sb.set_corner_radius_all(2)
	return sb


static func rect(parent: Node, pos: Vector2, size: Vector2, color_name: String) -> ColorRect:
	var r := ColorRect.new()
	r.position = pos
	r.size = size
	r.color = Assets.col(color_name)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r


## Where text sits (M1-19b): a solid paper plate in a 1-px ink frame, with a 2-px shade down and
## right. Dither stays off the text.
static func plate(parent: Node, pos: Vector2, size: Vector2, framed: bool = true) -> ColorRect:
	var sh := rect(parent, pos + Vector2(2, 2), size, "dusk")
	sh.color = Assets.raw("dusk")
	if framed:
		rect(parent, pos, size, "ink")
		return rect(parent, pos + Vector2.ONE, size - Vector2(2, 2), "dusk")
	return rect(parent, pos, size, "dusk")


## A screentone band (gutter, rule, shade) that never carries text; the tone layer draws the dots.
static func dither(parent: Node, pos: Vector2, size: Vector2, checker: bool = false) -> ColorRect:
	var r := rect(parent, pos, size, "dusk")
	r.color = Assets.raw("lilac_light" if checker else "mauve")
	return r


## A paper box style for text containers: ink frame with a 2-px base, like the buttons.
static func paper_box(margin: int = 3) -> StyleBoxFlat:
	var sb := flat("dusk", margin, "ink")
	sb.set_corner_radius_all(0)
	sb.border_width_bottom = 2
	sb.border_width_right = 2
	return sb


## A sprite at a whole-number size. If it was also drawn at that size (id_x2, id_x3), that drawing is used.
static func sprite(parent: Node, id: String, pos: Vector2, scale: int = 1) -> TextureRect:
	if scale > 1 and Assets.entries.has("%s_x%d" % [id, scale]):
		id = "%s_x%d" % [id, scale]
		scale = 1
	var t := TextureRect.new()
	t.texture = Assets.tex(id)
	t.position = pos
	t.size = t.texture.get_size() * scale
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)
	return t


static func text(parent: Node, s: String, pos: Vector2, color_name: String = "lilac_light", width: float = 0.0, caps: bool = false, bold: bool = false) -> Label:
	var l := Assets.label(s, color_name, caps, bold)
	if width > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = width
	parent.add_child(l)
	# size after entering the tree, or the theme pass resets it (same issue as buttons)
	l.position = pos - Vector2(0, Assets.LABEL_LIFT if caps else 0.0)
	if width > 0.0:
		l.size = Vector2(width, 0)
	return l


static func button(parent: Node, s: String, pos: Vector2, width: float, cb: Callable, height: float = 14.0) -> Button:
	var b := Button.new()
	# theme before text and size: assigning a theme afterwards grows the control past its height
	b.theme = Assets.theme
	b.text = s
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.pressed.connect(func():
		Sfx.play("click")
		cb.call())
	parent.add_child(b)
	b.custom_minimum_size = Vector2(width, height)
	b.position = pos
	b.size = Vector2(width, height)
	return b


## Button whose text wraps (for reply options). Height grows with the text.
static func option_button(s: String, width: float, cb: Callable) -> Button:
	var b := Button.new()
	b.theme = Assets.theme
	b.text = s
	b.focus_mode = Control.FOCUS_NONE
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(width, 14)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.pressed.connect(func():
		Sfx.play("click")
		cb.call())
	return b


static func text_width(s: String, size: int = Assets.BODY_SIZE, bold: bool = false) -> float:
	return (Assets.font_bold if bold else Assets.font_body).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
