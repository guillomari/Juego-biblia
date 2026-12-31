class_name Main
extends Node
## Pantallas, control con el dedo y conexión entre Sim, World y Sound.

const GOLD := Color(0.98, 0.8, 0.42)
const CREAM := Color(0.97, 0.93, 0.85)
const INK := Color(0.09, 0.05, 0.06, 0.9)
const TITLE_FONT := preload("res://fonts/cinzel-700.woff2")
const BODY_FONT := preload("res://fonts/alegreya-sans-latin-400-normal.woff2")
const BOLD_FONT := preload("res://fonts/alegreya-sans-latin-700-normal.woff2")
const DRAG_GAIN := 1.45

var world := World.new()
var sound := Sound.new()
var sim: Sim
var level_index := 0
var screen := "title" ## title, play, pause, panel
var won_wait := false

var _ui := Control.new()
var _hud := Control.new()
var _panel: Control
var _faith := ProgressBar.new()
var _boss_box := VBoxContainer.new()
var _boss_bar := ProgressBar.new()
var _boss_name := Label.new()
var _count := Label.new()
var _hint := Label.new()
var _bind_bar := ProgressBar.new()
var _hurt_flash := ColorRect.new()
var _fingers := {}
var _hint_until := 0.0
var _clock := 0.0


func _ready() -> void:
	add_child(world)
	add_child(sound)
	var layer := CanvasLayer.new()
	add_child(layer)
	_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var theme := Theme.new()
	theme.default_font = BODY_FONT
	theme.default_font_size = 32
	_ui.theme = theme
	layer.add_child(_ui)
	_build_hud()
	show_title()


# --- flujo ---

func show_title() -> void:
	screen = "title"
	_begin_sim(0)
	world.zoom = 1.0
	_hud.visible = false
	sound.music("calm")
	var box := _open_panel(false)
	_text(box, "Camino de Luz", 74, GOLD, TITLE_FONT)
	_text(box, "Mundo 1 · El Desierto", 36, CREAM, BOLD_FONT)
	_gap(box, 440)
	var unlocked := Progress.load_unlocked()
	for i in Levels.ALL.size():
		var b := _button(box, "%d. %s" % [i + 1, Levels.ALL[i].name], func() -> void: show_intro(i), i == unlocked)
		if i > unlocked:
			b.disabled = true
			b.text = "%d. Gana el nivel anterior" % (i + 1)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	var snd := _button(row, "", func() -> void: pass)
	snd.text = "Sonido: no" if sound.muted else "Sonido: sí"
	snd.pressed.connect(func() -> void:
		sound.set_muted(not sound.muted)
		snd.text = "Sonido: no" if sound.muted else "Sonido: sí")
	_button(row, "Créditos", show_credits)


func show_credits() -> void:
	screen = "panel"
	var box := _open_panel()
	_text(box, "Créditos", 52, GOLD, TITLE_FONT)
	_text(box, "Textos bíblicos: Reina-Valera 1909, dominio público.", 31)
	_text(box, "Los ejércitos de ángeles, los demonios en multitud, las sanidades en el desierto, el Espíritu de Temor y el Principado del Desierto son una representación creativa. El relato bíblico está en Mateo 4 y Lucas 4.", 31)
	_text(box, "Hecho con Godot Engine (licencia MIT). Tipografías Cinzel y Alegreya Sans (licencia OFL).", 31)
	_button(box, "Volver", show_title, true)


func show_intro(i: int) -> void:
	level_index = i
	screen = "panel"
	_begin_sim(i)
	world.zoom = 0.0
	_hud.visible = false
	var l: Dictionary = Levels.ALL[i]
	var box := _open_panel()
	_text(box, "Nivel %d" % (i + 1), 34, CREAM, BOLD_FONT)
	_text(box, l.name, 50, GOLD, TITLE_FONT)
	_verse(box, l.intro, l.intro_ref)
	_button(box, "Comenzar", start_play, true)
	_button(box, "Volver", show_title)


func start_play() -> void:
	_close_panel()
	screen = "play"
	won_wait = false
	_hud.visible = true
	sound.music("battle")
	hint(["Desliza el dedo para mover a Jesús", "Acércate a los enfermos para sanarlos", "Responde al tentador con la Palabra"][level_index], 4.5)


func show_pause() -> void:
	if screen != "play" or sim.state in ["quiz", "won", "lost"]:
		return
	screen = "pause"
	_fingers.clear()
	var box := _open_panel()
	_text(box, "Pausa", 54, GOLD, TITLE_FONT)
	_button(box, "Seguir", func() -> void:
		_close_panel()
		screen = "play", true)
	_button(box, "Reiniciar nivel", func() -> void: show_intro(level_index))
	_button(box, "Salir al inicio", show_title)


func show_quiz(note := "") -> void:
	var t: Dictionary = Levels.TEMPTATIONS[sim.quiz_index]
	_fingers.clear()
	var box := _open_panel()
	_text(box, "Tentación %d de 3" % (sim.quiz_index + 1), 32, Color(1.0, 0.5, 0.42), BOLD_FONT)
	_verse(box, t.q, t.qref)
	_text(box, note if note else "¿Con qué palabra responde Jesús?", 32, Color(1.0, 0.6, 0.5) if note else GOLD, BOLD_FONT)
	var order := [0, 1, 2]
	order.shuffle()
	for k in order:
		var b := _button(box, Levels.TEMPTATIONS[k].a, func() -> void: _answer(k))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size", 30)
		b.custom_minimum_size.y = 128


func _answer(k: int) -> void:
	if sim.answer(k):
		_close_panel()
		hint(Levels.TEMPTATIONS[k].aref + "  ·  +12 ángeles", 2.5)
	elif sim.state == "quiz":
		show_quiz("Esa palabra es verdad, pero no responde a esto. Fe −25")


func show_won() -> void:
	screen = "panel"
	_hud.visible = false
	Progress.unlock(level_index + 1)
	var l: Dictionary = Levels.ALL[level_index]
	var box := _open_panel(true, true)
	_text(box, "¡Echado fuera!" if level_index < 2 else "¡Victoria!", 54, GOLD, TITLE_FONT)
	_verse(box, l.outro, l.outro_ref)
	_text(box, "Sanados: %d     Demonios echados fuera: %d" % [sim.healed, sim.cast_out], 31, CREAM, BOLD_FONT)
	if level_index < Levels.ALL.size() - 1:
		_button(box, "Siguiente nivel", func() -> void: show_intro(level_index + 1), true)
	else:
		_verse(box, "Y acabada toda tentación, el diablo se fué de él por un tiempo.", "Lucas 4:13")
		_text(box, "Mundo 1 completo. Próximo: Galilea.", 31, GOLD, BOLD_FONT)
	_button(box, "Inicio", show_title)
	sound.music("calm")


func show_lost() -> void:
	screen = "panel"
	_hud.visible = false
	sound.play("lost")
	sound.music("calm")
	var box := _open_panel()
	_text(box, "Vuelve a la oración", 50, GOLD, TITLE_FONT)
	_text(box, "La fe se agotó. Jesús se aparta a orar y el camino empieza de nuevo.", 34)
	_button(box, "Orar y seguir", func() -> void:
		_begin_sim(level_index)
		world.zoom = 0.0
		start_play(), true)
	_button(box, "Inicio", show_title)


func _begin_sim(i: int) -> void:
	sim = Sim.new(Levels.ALL[i], randi())
	world.start(sim)
	_fingers.clear()
	won_wait = false


func _process(dt: float) -> void:
	dt = minf(dt, 0.1)
	_clock += dt
	var playing := screen == "play"
	if playing:
		_keyboard(dt)
		if world.slow > 0.0:
			sim.step(dt * world.slow)
	# también fuera de "play": responder a una tentación emite eventos
	var evs := sim.events
	sim.events = []
	for e in evs:
		world.on_event(e)
		_react(e)
	if screen != "pause":
		world.update(dt, playing or screen == "title")
	if won_wait and world.boss_gone():
		won_wait = false
		show_won()
	_refresh_hud(dt)


func _react(e: Dictionary) -> void:
	match e.k:
		"pop":
			if not e.bad:
				sound.play("pop", -11.0, 0.07)
		"gate":
			sound.play("gate_good" if e.good else "gate_bad", -3.0)
			var is_power: bool = e.op[0] == "pow"
			_float("%s: %s" % [World.gate_name(e.op), "más fuerza" if is_power else "%+d ángeles" % e.delta],
				World.POWER if is_power else (GOLD if e.good else Color(1.0, 0.45, 0.5)))
		"heal":
			sound.play("heal", -2.0)
			_float("¡Sano y libre!", CREAM)
		"hurt":
			sound.play("hurt", -7.0, 0.12)
			_hurt_flash.color.a = 0.28
		"boss":
			hint("Se acerca " + sim.level.boss.name, 3.0)
		"boss_here":
			sound.play("boss")
		"orb":
			sound.play("orb", -5.0)
			if level_index == 0:
				hint("¡Sal del círculo rojo!", 1.4)
		"orb_hit":
			sound.play("boom", -4.0)
		"quiz":
			sound.play("boss", -4.0)
			show_quiz()
		"quiz_ok":
			sound.play("gate_good")
		"quiz_bad":
			sound.play("gate_bad")
		"bind":
			sound.play("boss", -6.0)
			hint("¡Átalo! Toca rápido la pantalla", 99.0)
		"bind_tap":
			sound.play("tap", -5.0, 0.03, 1.0 + sim.bind_progress * 0.6)
		"won":
			sound.play("win")
			hint("¡Fuera!", 1.5)
			won_wait = true
		"lost":
			show_lost()


# --- control ---

func _keyboard(dt: float) -> void:
	var k := Input.get_axis("ui_left", "ui_right")
	if k != 0.0:
		sim.set_target(sim.target_x + k * 9.0 * dt)


func _unhandled_input(e: InputEvent) -> void:
	if screen != "play":
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			_fingers[e.index] = e.position
			sim.tap_bind()
		else:
			_fingers.erase(e.index)
	elif e is InputEventScreenDrag and _fingers.has(e.index):
		if _fingers.size() == 1:
			var w := get_viewport().get_visible_rect().size.x
			sim.set_target(sim.target_x + e.relative.x / w * Sim.HALF_W * 2.0 * DRAG_GAIN)
		elif _fingers.size() == 2:
			var ids := _fingers.keys()
			var other: Vector2 = _fingers[ids[0] if ids[1] == e.index else ids[1]]
			var before: float = _fingers[e.index].distance_to(other)
			world.zoom = clampf(world.zoom + (e.position.distance_to(other) - before) / 420.0, 0.0, 1.0)
		_fingers[e.index] = e.position
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		world.zoom = clampf(world.zoom + (0.12 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -0.12), 0.0, 1.0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if is_node_ready():
			show_pause()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if screen == "play" and sim.state != "quiz":
			show_pause()
		elif screen == "title":
			get_tree().quit()
		else:
			show_title()


# --- interfaz ---

func _build_hud() -> void:
	_hurt_flash.color = Color(0.8, 0.05, 0.1, 0.0)
	_hurt_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hurt_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_hurt_flash)
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_hud)

	var top := VBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 24
	top.offset_right = -24
	top.offset_top = 24 + _notch()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation", 14)
	_hud.add_child(top)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 18)
	top.add_child(row)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(left)
	var fl := Label.new()
	fl.text = "Fe"
	_style(fl, 30, CREAM, BOLD_FONT)
	left.add_child(fl)
	_bar(_faith, GOLD, 22)
	left.add_child(_faith)
	_style(_count, 40, CREAM, BOLD_FONT)
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_count.custom_minimum_size.x = 210
	_count.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_count)
	var pause := _button(row, "II", show_pause)
	pause.custom_minimum_size = Vector2(84, 84)
	pause.size_flags_horizontal = Control.SIZE_SHRINK_END
	pause.add_theme_font_override("font", TITLE_FONT)

	_boss_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(_boss_box)
	_style(_boss_name, 32, Color(1.0, 0.62, 0.52), TITLE_FONT)
	_boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_box.add_child(_boss_name)
	_bar(_boss_bar, Color(0.82, 0.12, 0.16), 24)
	_boss_box.add_child(_boss_bar)

	_style(_hint, 40, CREAM, BOLD_FONT)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.anchor_left = 0.08
	_hint.anchor_right = 0.92
	_hint.anchor_top = 0.83
	_hint.anchor_bottom = 0.93
	_hud.add_child(_hint)
	_bar(_bind_bar, GOLD, 36)
	_bind_bar.anchor_left = 0.14
	_bind_bar.anchor_right = 0.86
	_bind_bar.anchor_top = 0.78
	_bind_bar.anchor_bottom = 0.78
	_bind_bar.offset_bottom = 36
	_bind_bar.max_value = 1.0
	_hud.add_child(_bind_bar)


func _notch() -> float:
	var win := DisplayServer.window_get_size()
	if win.y <= 0 or not OS.has_feature("mobile"):
		return 0.0
	return DisplayServer.get_display_safe_area().position.y * get_viewport().get_visible_rect().size.y / win.y


func _refresh_hud(dt: float) -> void:
	_faith.value = lerpf(_faith.value, sim.faith, 1.0 - exp(-10.0 * dt))
	_count.text = "%d ángel%s" % [sim.angels, "" if sim.angels == 1 else "es"]
	_boss_box.visible = not sim.boss.is_empty() and sim.state != "won"
	if _boss_box.visible:
		_boss_name.text = sim.level.boss.name
		_boss_bar.max_value = sim.boss.max
		_boss_bar.value = sim.boss.hp
	_bind_bar.visible = sim.state == "bind"
	_bind_bar.value = sim.bind_progress
	_hurt_flash.color.a = move_toward(_hurt_flash.color.a, 0.0, dt * 0.9)
	_hint.modulate.a = clampf((_hint_until - _clock) * 3.0, 0.0, 1.0)


func hint(t: String, seconds: float) -> void:
	_hint.text = t
	_hint_until = _clock + seconds


func _float(t: String, c: Color) -> void:
	var l := Label.new()
	l.text = t
	_style(l, 46, c, BOLD_FONT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.anchor_right = 1.0
	l.anchor_top = 0.5
	l.anchor_bottom = 0.5
	_hud.add_child(l)
	var tw := create_tween().set_parallel()
	tw.tween_property(l, "offset_top", -150.0, 1.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(l, "modulate:a", 0.0, 0.5).set_delay(0.9)
	tw.chain().tween_callback(l.queue_free)


func _close_panel() -> void:
	if _panel:
		_panel.queue_free()
		_panel = null


func _open_panel(card := true, low := false) -> VBoxContainer:
	_close_panel()
	_panel = MarginContainer.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right"]:
		_panel.add_theme_constant_override("margin_" + side, 40)
	_panel.add_theme_constant_override("margin_top", 50 + int(_notch()))
	_panel.add_theme_constant_override("margin_bottom", 50)
	_ui.add_child(_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 20)
	var holder: Container = PanelContainer.new() if card else MarginContainer.new()
	if card:
		holder.add_theme_stylebox_override("panel", _box(INK, GOLD.darkened(0.25), 2, 20, 34))
	holder.size_flags_vertical = Control.SIZE_SHRINK_END if low else Control.SIZE_SHRINK_CENTER
	holder.add_child(box)
	_panel.add_child(holder)
	_panel.modulate.a = 0.0
	_panel.create_tween().tween_property(_panel, "modulate:a", 1.0, 0.25)
	return box


func _box(bg: Color, border: Color, width: int, corner: int, pad: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(corner)
	s.set_content_margin_all(pad)
	return s


func _style(l: Label, size: int, color: Color, font: Font) -> void:
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.03, 0.04, 0.8))
	l.add_theme_constant_override("outline_size", 9)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _text(box: Container, t: String, size: int, color := CREAM, font: Font = BODY_FONT) -> Label:
	var l := Label.new()
	l.text = t
	_style(l, size, color, font)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(l)
	return l


func _verse(box: Container, t: String, ref: String) -> void:
	_text(box, "«%s»" % t, 37)
	_text(box, ref, 30, GOLD, BOLD_FONT)


func _gap(box: Container, h: float) -> void:
	var c := Control.new()
	c.custom_minimum_size.y = h
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(c)


func _button(box: Container, t: String, action: Callable, main := false) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size.y = 92
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", BOLD_FONT)
	b.add_theme_font_size_override("font_size", 36)
	var bg := GOLD if main else Color(0.2, 0.12, 0.12, 0.88)
	b.add_theme_stylebox_override("normal", _box(bg, GOLD.darkened(0.2), 2, 14, 16))
	b.add_theme_stylebox_override("hover", _box(bg.lightened(0.06), GOLD, 2, 14, 16))
	b.add_theme_stylebox_override("pressed", _box(bg.darkened(0.2), GOLD, 2, 14, 16))
	b.add_theme_stylebox_override("disabled", _box(Color(0.12, 0.08, 0.08, 0.7), Color(0.4, 0.33, 0.25), 1, 14, 16))
	for st in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(st, Color(0.16, 0.08, 0.05) if main else CREAM)
	b.add_theme_color_override("font_disabled_color", Color(0.72, 0.66, 0.58))
	b.pressed.connect(func() -> void:
		sound.play("click", -6.0)
		action.call())
	box.add_child(b)
	return b


func _bar(b: ProgressBar, color: Color, h: float) -> void:
	b.show_percentage = false
	b.custom_minimum_size.y = h
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.step = 0.0
	b.add_theme_stylebox_override("background", _box(Color(0.08, 0.04, 0.05, 0.75), CREAM.darkened(0.35), 2, 8, 0))
	b.add_theme_stylebox_override("fill", _box(color, color, 2, 8, 0))
