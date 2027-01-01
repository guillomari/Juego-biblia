class_name ArmorRow
extends Control
## Las seis piezas de la armadura en la pantalla: apagadas hasta recogerlas.

const SLOT := 62.0
const GOLD := Color(0.98, 0.8, 0.42)
const SHAPES := {
	"cinto": [[-20, -7], [20, -7], [20, 7], [7, 7], [7, 11], [-7, 11], [-7, 7], [-20, 7]],
	"coraza": [[-19, -17], [-8, -19], [0, -11], [8, -19], [19, -17], [15, 1], [12, 19], [-12, 19], [-15, 1]],
	"calzado": [[-12, -19], [3, -19], [4, 3], [19, 9], [19, 18], [-12, 18]],
	"escudo": [[-17, -18], [17, -18], [17, 2], [0, 21], [-17, 2]],
	"yelmo": [[-17, 18], [-18, -3], [-10, -17], [0, -21], [10, -17], [18, -3], [17, 18], [7, 18], [7, 3], [-7, 3], [-7, 18]],
	"espada": [[-3, -22], [0, -25], [3, -22], [4, 7], [13, 7], [13, 12], [3, 12], [3, 21], [-3, 21], [-3, 12], [-13, 12], [-13, 7], [-4, 7]],
}

var sim: Sim
var font: Font
var _state := ""


func _init() -> void:
	custom_minimum_size = Vector2(SLOT * 8.4, SLOT - 4)
	mouse_filter = MOUSE_FILTER_IGNORE


func refresh(s: Sim) -> void:
	sim = s
	var now := "%s %d %s %d" % [s.armor, int(s.shield * 24.0), s.helmet_used, s.fasts]
	if now != _state:
		_state = now
		queue_redraw()


func _draw() -> void:
	if sim == null:
		return
	for i in Sim.ARMOR.size():
		var piece: String = Sim.ARMOR[i]
		var c := Vector2(SLOT * (i + 0.5) - 3.0, SLOT * 0.5 - 2.0)
		var on := sim.has(piece)
		var ready := on and not (piece == "yelmo" and sim.helmet_used) and not (piece == "escudo" and sim.shield < 1.0)
		draw_circle(c, 27.0, Color(0.08, 0.04, 0.05, 0.72 if on else 0.45), true, -1.0, true)
		if on:
			draw_arc(c, 26.0, -PI / 2, -PI / 2 + TAU * (sim.shield if piece == "escudo" else 1.0), 32, GOLD if ready else GOLD.darkened(0.45), 3.0, true)
		var pts := PackedVector2Array()
		for p in SHAPES[piece]:
			pts.append(c + Vector2(p[0], p[1]) * 0.78)
		draw_colored_polygon(pts, GOLD if ready else (GOLD.darkened(0.5) if on else Color(0.6, 0.55, 0.5, 0.3)))
	# ayunos juntados
	var full := sim.fasts >= Sim.FASTS
	var m := Vector2(SLOT * 6.55, SLOT * 0.5 - 2.0)
	draw_circle(m, 21.0, GOLD if full else GOLD.darkened(0.2), true, -1.0, true)
	draw_arc(m, 15.0, 0.0, TAU, 28, Color(0.5, 0.3, 0.08), 2.5, true)
	draw_rect(Rect2(m - Vector2(2, 10), Vector2(4, 20)), Color(0.5, 0.3, 0.08))
	draw_rect(Rect2(m - Vector2(7, 5), Vector2(14, 4)), Color(0.5, 0.3, 0.08))
	if font:
		var at := Vector2(SLOT * 6.98, SLOT * 0.5 + 9.0)
		var t := "%d/%d" % [sim.fasts, Sim.FASTS]
		draw_string_outline(font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, 8, Color(0.08, 0.04, 0.05))
		draw_string(font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, GOLD if full else Color(1.0, 0.95, 0.85))
