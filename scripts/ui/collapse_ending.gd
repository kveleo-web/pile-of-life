class_name CollapseEnding
extends Control
## Shown on the dead monitor after the collapse sequence.

signal restart


static var CARD := Rect2(102, 40, 240, 196)   # the toppled pile lands around this, never under it


func show_for(day: int, clock: String, run: Dictionary, pile_total: int) -> void:
	size = Monitor.SCREEN.size
	var o := CARD.position
	mouse_filter = Control.MOUSE_FILTER_STOP
	modulate.a = 0.0
	# a dark card so the toppled pile stays visible around the text without covering it
	UI.rect(self, CARD.position - Vector2.ONE, CARD.size + Vector2(2, 2), "dusk")
	UI.rect(self, CARD.position, CARD.size, "void")
	UI.text(self, "DAY %d · %s" % [day, clock], o + Vector2(16, 12), "white", 0, true)   # solid ink: the blood tone renders as a checker
	var l := UI.text(self, GameState.line_of("collapse"), o + Vector2(16, 25), "paper_lilac", 212)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var rows := [
		["days", str(day)],
		["tabs closed", str(run.get("tabs_closed", 0))],
		["replies in my words", str(run.get("replies_self", 0))],
		["replies written by AI", str(run.get("replies_ai", 0))],
		["conflicts", str(run.get("conflicts", 0))],
		["things I couldn't throw away", str(run.get("items_piled", 0))],
		["things on the pile", str(pile_total)],
	]
	var y := o.y + 59.0
	for r in rows:
		UI.text(self, r[0], Vector2(o.x + 16, y), "mauve")
		var v := UI.text(self, r[1], Vector2(o.x + 194, y), "lilac_light")
		v.size.x = 30.0
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		y += 14.0
	UI.text(self, GameState.chain_line(), Vector2(o.x + 16, y + 1), "lilac_light")   # (M1-46) who the week was for
	UI.button(self, "start over", o + Vector2(80, 174), 80, func(): restart.emit(), 16)
	create_tween().tween_property(self, "modulate:a", 1.0, 1.5)
