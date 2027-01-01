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
var _water_box := VBoxContainer.new()
var _water := ProgressBar.new()
var _boss_box := VBoxContainer.new()
var _boss_bar := ProgressBar.new()
var _boss_name := Label.new()
var _count := Label.new()
var _hint := Label.new()
var _bind_bar := ProgressBar.new()
var _hurt_flash := ColorRect.new()
var _net_button: Button
var _powers: Array[Dictionary] = [] ## {b, bar, act, charge, shown}
var _kids := false
var _swipe := {}
var _world := 0
var _armor_row := ArmorRow.new()
var _light := false
var _auto_light := true
var _slow_time := 0.0
var _fps_time := 0.0
var _fps_frames := 0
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
	_world = Progress.current_world()
	sound.voices = Progress.setting("voces", true)
	_kids = Progress.setting("ninos", false)
	_light = Progress.setting("ligero", false)
	_auto_light = Progress.setting("auto", true)
	world.set_light(_light)
	show_title()


# --- flujo ---

func show_title() -> void:
	screen = "title"
	_begin_sim(_world * Levels.PER_WORLD)
	world.zoom = 1.0
	_hud.visible = false
	sound.hush()
	sound.music("calm")
	var box := _open_panel(false)
	_text(box, "Camino de Luz", 74, GOLD, TITLE_FONT)
	_text(box, "Mundo %d · %s" % [_world + 1, Levels.WORLDS[_world].name], 38, CREAM, BOLD_FONT)
	_gap(box, 130)
	var modes := HBoxContainer.new()
	modes.add_theme_constant_override("separation", 16)
	box.add_child(modes)
	for k in [true, false]:
		_button(modes, "Modo Niños" if k else "Modo Aventura", func() -> void:
			_kids = k
			Progress.set_setting("ninos", k)
			show_title(), k == _kids)
	_text(box, "Un solo dedo, más suave" if _kids else "Saltos, poderes y más dificultad", 30, CREAM, BOLD_FONT)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 16)
	box.add_child(tabs)
	for w in Levels.WORLDS.size():
		_button(tabs, Levels.WORLDS[w].name, func() -> void:
			_world = w
			show_title(), w == _world).add_theme_font_size_override("font_size", 29)
	var newest := Progress.unlocked_in(_world)
	for k in Levels.PER_WORLD:
		var i := _world * Levels.PER_WORLD + k
		var b := _button(box, "%d. %s" % [k + 1, Levels.ALL[i].name], func() -> void: show_intro(i), k == newest)
		if not Progress.is_open(i):
			b.disabled = true
			b.text = "%d. Gana el nivel anterior" % (k + 1)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	var snd := _button(row, "", func() -> void: pass)
	snd.text = "Sonido: no" if sound.muted else "Sonido: sí"
	snd.pressed.connect(func() -> void:
		sound.set_muted(not sound.muted)
		snd.text = "Sonido: no" if sound.muted else "Sonido: sí")
	var voz := _button(row, "Voces: sí" if sound.voices else "Voces: no", func() -> void: pass)
	voz.pressed.connect(func() -> void:
		sound.set_voices(not sound.voices)
		Progress.set_setting("voces", sound.voices)
		voz.text = "Voces: sí" if sound.voices else "Voces: no")
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 16)
	box.add_child(row2)
	var gfx := _button(row2, "Gráficos: ligeros" if _light else "Gráficos: altos", func() -> void: pass)
	gfx.pressed.connect(func() -> void:
		_auto_light = false # manda lo que elige la persona
		Progress.set_setting("auto", false)
		_set_light(not _light)
		gfx.text = "Gráficos: ligeros" if _light else "Gráficos: altos")
	_button(row2, "Créditos", show_credits)


func _set_light(on: bool) -> void:
	_light = on
	world.set_light(on)
	Progress.set_setting("ligero", on)


## Si el teléfono va lento varios segundos seguidos, pasa solo a gráficos ligeros.
func _watch_speed(real_dt: float) -> void:
	if _light or not _auto_light or screen != "play" or real_dt > 0.5:
		return
	_fps_time += real_dt
	_fps_frames += 1
	if _fps_time < 2.0:
		return
	_slow_time = _slow_time + _fps_time if _fps_frames / _fps_time < 38.0 else 0.0
	_fps_time = 0.0
	_fps_frames = 0
	if _slow_time >= 6.0:
		_set_light(true)
		hint("Gráficos ligeros activados para que vaya fluido", 3.0)


func show_credits() -> void:
	screen = "panel"
	var box := _open_panel()
	_text(box, "Créditos", 52, GOLD, TITLE_FONT)
	_text(box, "Textos bíblicos: Reina-Valera 1909, dominio público.", 31)
	_text(box, "Los ejércitos de ángeles, los demonios en multitud, las sanidades en el desierto, la red de luz, los gigantes, Jesús vestido con las piezas de la armadura y los espíritus con nombre propio son una representación creativa. También se reúnen en un mismo nivel sanidades de distintos momentos. El relato está en Mateo 4 y 8, Marcos 1, 2, 4 y 5, Mateo 14, y Lucas 4 y 13; la armadura de Dios, en Efesios 6. «Te ato, y te echo fuera» se inspira en Mateo 12:28-29, «En mi nombre se doblará toda rodilla» en Filipenses 2:10 y «Al abismo serás arrojado» en Apocalipsis 20:3; no son citas textuales. Jesús dice en la batalla versículos de Salmos, Isaías y los Evangelios, algunos abreviados. Los profetas Elías (2 Reyes 1:10) y Daniel (Daniel 6:22), que aquí acompañan a Jesús, los leones de luz y las monedas de ayuno son simbólicos; los 21 ayunos recuerdan Daniel 10:2-13, y el superpoder, Mateo 17:21. En el mar, los Evangelios hablan de viento y olas, no de un monstruo: Leviatán (Isaías 27:1), el Espíritu del Viento Contrario y el pez de Jonás (Jonás 2:1) representan la lucha. Legión repartida entre varias sombras también es una licencia; lo demás sigue Marcos 5. En los Evangelios Jesús no permitió pedir fuego contra personas (Lucas 9:54-55): en el juego solo cae sobre demonios.", 29)
	_text(box, "Las voces son generadas por inteligencia artificial (ElevenLabs).", 31)
	_text(box, "Hecho con Godot Engine (licencia MIT). Tipografías Cinzel y Alegreya Sans (licencia OFL).", 31)
	_button(box, "Volver", show_title, true)


func show_intro(i: int) -> void:
	level_index = i
	_world = Levels.world_of(i)
	screen = "panel"
	_begin_sim(i)
	world.zoom = 0.0
	_hud.visible = false
	var l: Dictionary = Levels.ALL[i]
	var box := _open_panel()
	_text(box, "%s · Nivel %d · %s" % [Levels.WORLDS[_world].name, i % Levels.PER_WORLD + 1, "Niños" if _kids else "Aventura"], 34, CREAM, BOLD_FONT)
	_text(box, l.name, 50, GOLD, TITLE_FONT)
	_verse(box, l.intro, l.intro_ref)
	sound.say(l.say_in)
	_button(box, "Comenzar", start_play, true)
	_button(box, "Volver", show_title)


func start_play() -> void:
	_close_panel()
	screen = "play"
	won_wait = false
	_hud.visible = true
	sound.music(sim.level.get("music", "battle"))
	hint(sim.level.hint, 4.5)
	sound.say(sim.level.get("say_start", ""))


func show_pause() -> void:
	if screen != "play" or sim.state in ["quiz", "won", "lost"]:
		return
	screen = "pause"
	sound.hold_voice(true)
	_fingers.clear()
	var box := _open_panel()
	_text(box, "Pausa", 54, GOLD, TITLE_FONT)
	_button(box, "Seguir", func() -> void:
		_close_panel()
		sound.hold_voice(false)
		screen = "play", true)
	_button(box, "Reiniciar nivel", func() -> void: show_intro(level_index))
	_button(box, "Salir al inicio", show_title)


func show_quiz(note := "") -> void:
	var t: Dictionary = sim.question
	_fingers.clear()
	var sick := not sim._asking.is_empty()
	var box := _open_panel(true, sick)
	_text(box, t.head, 32, CREAM if sick else Color(1.0, 0.5, 0.42), BOLD_FONT)
	_verse(box, t.q, t.qref)
	_text(box, note if note else t.ask, 32, Color(1.0, 0.6, 0.5) if note else GOLD, BOLD_FONT)
	var options: Array = [t.a] + (t.others.slice(0, 1) if sim.kids else t.others)
	options.shuffle()
	for o in options:
		var b := _button(box, o, func() -> void: _answer(o == t.a))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size", 30)
		b.custom_minimum_size.y = 96 if sick else 128


func _answer(right: bool) -> void:
	if sim.state != "quiz":
		return
	var t := sim.question
	var boss_asked := sim._asking.is_empty()
	sim.answer(right)
	if right:
		sound.say(t.va)
		_close_panel()
		hint(t.aref + ("  ·  +12 ángeles" if boss_asked else ""), 2.5)
	elif sim.state == "quiz":
		show_quiz(Levels.HINT_BAD if sim.kids else "%s Fe −%d" % [Levels.HINT_BAD, int(t.cost)])


func show_won() -> void:
	screen = "panel"
	_hud.visible = false
	Progress.won(level_index)
	var l: Dictionary = Levels.ALL[level_index]
	var box := _open_panel(true, true)
	_text(box, "¡Victoria!" if Levels.is_last(level_index) else "¡Echado fuera!", 54, GOLD, TITLE_FONT)
	_verse(box, l.outro, l.outro_ref)
	for v in l.say_out:
		sound.say(v, true)
	_text(box, ("Discípulos: %d" % sim.disciples.size() if sim.healed == 0 else "Sanados: %d" % sim.healed) + "     Demonios echados fuera: %d" % sim.cast_out, 31, CREAM, BOLD_FONT)
	if Levels.is_last(level_index):
		if level_index == 2:
			_verse(box, "Y acabada toda tentación, el diablo se fué de él por un tiempo.", "Lucas 4:13")
		_text(box, Levels.WORLDS[_world].end, 31, GOLD, BOLD_FONT)
	if level_index < Levels.ALL.size() - 1:
		_button(box, "Ir a " + Levels.WORLDS[_world + 1].name if Levels.is_last(level_index) else "Siguiente nivel",
			func() -> void: show_intro(level_index + 1), true)
	_button(box, "Inicio", show_title)
	sound.music("calm")


func show_lost() -> void:
	screen = "panel"
	_hud.visible = false
	sound.play("lost")
	sound.music("calm")
	var box := _open_panel()
	_text(box, "Vuelve a la oración", 50, GOLD, TITLE_FONT)
	_verse(box, "Velad y orad, para que no entréis en tentación", "Mateo 26:41")
	sound.say("j_velad")
	_text(box, "La fe se agotó. El camino empieza de nuevo.", 34)
	_button(box, "Orar y seguir", func() -> void:
		_begin_sim(level_index)
		world.zoom = 0.0
		start_play(), true)
	_button(box, "Inicio", show_title)


func _begin_sim(i: int) -> void:
	sim = Sim.new(Levels.ALL[i], randi(), _kids)
	world.start(sim)
	_fingers.clear()
	won_wait = false


func _process(dt: float) -> void:
	_watch_speed(dt)
	dt = minf(dt, 0.1)
	_clock += dt
	var playing := screen == "play"
	if playing:
		_keyboard(dt)
		sim.holding = not _fingers.is_empty()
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
	if won_wait and world.end_shown():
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
			_float(e.name if e.name else "¡Sano y libre!", CREAM)
			sound.say_soft(e.say)
		"call":
			sound.play("heal", -2.0)
			_float("%s sigue a Jesús" % e.name, GOLD)
			if sim.disciples.size() == 1:
				sound.say(sim.level.get("say_call", "j_venid"))
			if sim.disciples.size() == 1:
				hint("Los discípulos echan la red de luz" if sim.kids else "Toca Red: los discípulos echan la red de luz", 5.0)
		"net":
			sound.play("net", -2.0)
		"hurt":
			sound.play("hurt", -7.0, 0.12)
			_hurt_flash.color.a = 0.28
		"armor":
			sound.play("gate_good")
			_float(Levels.ARMOR[e.piece].name, GOLD)
			hint(Levels.ARMOR[e.piece].effect, 4.0)
			sound.say_soft(e.piece)
			if e.full:
				sound.say_soft("armadura", true)
		"giant_here":
			sound.play("boss", -4.0, 1.0)
			hint("¡%s! %s" % [e.name, "La armadura te defiende" if sim.has("escudo") else "Apártate de su golpe"], 3.0)
		"giant_down":
			sound.play("win", -5.0)
			sound.say_soft("j_fuera")
			_float("¡Fuera!  +8 ángeles", GOLD)
		"prophet":
			var who: Dictionary = Levels.PROPHETS[e.who]
			sound.play("heal")
			sound.say(who.say)
			_float("¡%s te acompaña!" % who.name, GOLD)
			hint("%s (%s)" % [who.gift, who.ref], 4.0)
		"coin":
			sound.play("tap", -9.0, 0.03, 1.0 + sim.fasts * 0.03)
			if e.full:
				sound.play("gate_good")
				_float("¡21 ayunos!", GOLD)
				hint("Superpoder del ayuno listo" if sim.kids else "Toca Ayuno: superpoder listo", 3.0)
		"fire":
			sound.play("orb", 0.0, 0.05, 0.6)
			sound.say_soft("e_fuego")
			_float("¡Fuego del cielo!", Color(1.0, 0.6, 0.25))
		"burn":
			sound.play("boom")
		"lions":
			sound.play("boss", -2.0, 0.05, 1.3)
			_float("¡Los leones de Daniel!", GOLD)
		"fast":
			sound.play("win")
			sound.say("p_ayuno")
			_float("¡Oración y ayuno!", GOLD)
			hint("Mateo 17:21", 2.6)
		"windup":
			sound.play("orb", -3.0, 0.05, 0.7)
			hint("¡Sal del círculo rojo!", 1.3)
		"slam":
			sound.play("boom")
			if not e.hit:
				hint("¡Falló! Ahora pégale: recibe doble", 1.8)
			elif e.lost > 0:
				_float("Te golpeó: −%d ángeles" % e.lost, Color(1.0, 0.45, 0.5))
		"word":
			sound.say(e.id)
			hint("%s\n%s" % [Levels.WORDS[e.id].name, Levels.WORDS[e.id].ref], 2.6)
		"word_fx":
			sound.play("win" if e.power == "beam" else "heal", -3.0)
			if e.power == "guard":
				hint("Nada te daña por unos segundos", 2.5)
			elif e.power == "light":
				hint("+Fe  +10 ángeles", 2.5)
		"guarded":
			sound.play("boom", -14.0, 0.25, 1.7)
		"slash":
			sound.play("net", -15.0, 0.05, 1.7)
		"pray":
			sound.play("heal", -4.0, 0.05, 0.8)
			_float("Jesús ora…", GOLD)
		"prayed":
			sound.play("gate_good")
			_float("+Fe  +5 ángeles", GOLD)
		"praise":
			sound.play("heal", 0.0, 0.05, 1.3)
			_float("¡Alabanza!", World.POWER)
		"jump":
			sound.play("net", -9.0, 0.05, 1.3)
		"ring":
			sound.play("boom", -8.0, 0.05, 0.7)
			hint("¡Salta! Desliza el dedo hacia arriba", 1.8)
		"ring_hit":
			if e.hit:
				sound.play("boom")
		"block":
			sound.play("boom", -4.0, 0.05, 1.6)
			_float("El escudo te defendió", GOLD)
		"saved":
			sound.play("heal")
			_float("El yelmo te levanta" if sim.helmet_used else "¡Ánimo! Dios te levanta", GOLD)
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
			sound.play("boss" if sim._asking.is_empty() else "tap", -4.0)
			show_quiz()
			sound.say(sim.question.vq)
		"quiz_ok":
			sound.play("gate_good")
		"quiz_bad":
			sound.play("gate_bad")
		"bind":
			sound.play("boss", -6.0)
			if sim.level.get("finish", "") == "hold":
				hint("Mantén el dedo en la pantalla y luego suelta", 99.0)
			else:
				hint("«¡Te ato!»  Toca rápido la pantalla", 99.0)
				sound.say(sim.level.get("say_bind", "j_ato"))
		"bind_tap":
			sound.play("tap", -5.0, 0.03, 1.0 + sim.bind_progress * 0.6)
		"won":
			sound.play("win")
			hint({"j_echo": "«¡Y te echo fuera!»", "j_vete_corto": "«¡Vete, Satanás!»", "j_calla": "«¡Calla, enmudece!»", "j_sal": "«¡Sal de este hombre!»"}.get(sim.level.say_cast, "«¡Enmudece, y sal de él!»"), 2.2)
			sound.say(sim.level.say_cast)
			won_wait = true
		"calm_ready":
			sound.play("gate_good")
			hint("¡Suelta ahora!", 99.0)
		"swell":
			sound.play("boom", -12.0, 0.05, 0.5)
			hint("Busca el paso entre las olas", 1.8)
		"crest":
			sound.play("boom", -12.0, 0.05, 0.5)
			hint("Busca el paso entre las olas" if sim.kids else "¡Viene una ola! Sáltala al llegar", 2.4)
		"swell_hit":
			if e.hit:
				sound.play("boom", -2.0, 0.05, 0.8)
			else:
				sound.play("gate_good", -8.0)
				_float("¡Bien!  +2 ángeles", GOLD)
		"flood":
			sound.play("gate_bad")
			hint("Los discípulos sacan el agua" if sim.kids else "¡Entra agua! Toca la pantalla para sacarla", 2.6)
		"bail":
			sound.play("net", -14.0, 0.03, 1.8)
		"sink":
			sound.say("q_salvame")
			hint("¡Pedro se hunde! Corre hacia él", 3.5)
		"rescue":
			sound.play("heal", -4.0)
			hint("¡Toca rápido para levantarlo!", 99.0)
		"rescue_tap":
			sound.play("tap", -5.0, 0.03, 1.0 + sim.bind_progress * 0.6)
		"rescued":
			sound.play("heal")
			sound.say("j_dudaste")
			_float("¡Pedro está a salvo!", GOLD)
			hint("+Fe  +8 ángeles", 2.5)
		"fish":
			sound.say_soft("e_jonas")
			_float("¡El gran pez!", World.POWER)
		"splash":
			sound.play("boom", 0.0, 0.05, 0.6)
		"split":
			sound.play("boss")
			sound.say("j_nombre")
			sound.say("l_legion", true)
			hint("«Legión me llamo; porque somos muchos»\nBusca al hombre: ahí está el verdadero", 5.0)
		"unsplit":
			sound.play("boss", -3.0)
			hint("¡Ya no puede esconderse!", 2.2)
		"lost":
			show_lost()


# --- control ---

func _keyboard(dt: float) -> void:
	var k := Input.get_axis("ui_left", "ui_right")
	if k != 0.0:
		sim.set_target(sim.target_x + k * 9.0 * dt)
	if Input.is_action_just_pressed("ui_up"):
		sim.jump()


## Los botones de Godot solo oyen al primer dedo; la red se toca con el segundo, sin soltar a Jesús.
func _input(e: InputEvent) -> void:
	if screen != "play" or not (e is InputEventScreenTouch and e.pressed):
		return
	for p in _powers:
		if p.b.visible and p.b.get_global_rect().grow(8.0).has_point(e.position):
			p.act.call()
			get_viewport().set_input_as_handled()
			return


func _unhandled_input(e: InputEvent) -> void:
	if screen != "play":
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			_fingers[e.index] = e.position
			_swipe[e.index] = [e.position, _clock]
			sim.tap()
		else:
			_fingers.erase(e.index)
	elif e is InputEventScreenDrag and _fingers.has(e.index):
		if _fingers.size() == 1:
			_check_swipe(e)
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


## Deslizar rápido hacia arriba: saltar.
func _check_swipe(e: InputEventScreenDrag) -> void:
	var from: Array = _swipe.get(e.index, [e.position, _clock])
	var d: Vector2 = e.position - from[0]
	if d.y < -90.0 and absf(d.x) < -d.y:
		sim.jump()
		_swipe[e.index] = [e.position, _clock]
	elif _clock - from[1] > 0.22 or d.y > 0.0:
		_swipe[e.index] = [e.position, _clock]
	else:
		_swipe[e.index] = from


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
	_water_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.add_child(_water_box)
	var wl := Label.new()
	wl.text = "Agua en la barca"
	_style(wl, 26, CREAM, BOLD_FONT)
	_water_box.add_child(wl)
	_bar(_water, World.POWER, 18)
	_water.max_value = 1.0
	_water_box.add_child(_water)
	_style(_count, 40, CREAM, BOLD_FONT)
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_count.custom_minimum_size.x = 210
	_count.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_count)
	var pause := _button(row, "II", show_pause)
	pause.custom_minimum_size = Vector2(84, 84)
	pause.size_flags_horizontal = Control.SIZE_SHRINK_END
	pause.add_theme_font_override("font", TITLE_FONT)

	_armor_row.font = BOLD_FONT
	top.add_child(_armor_row)
	_boss_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(_boss_box)
	_style(_boss_name, 32, Color(1.0, 0.62, 0.52), TITLE_FONT)
	_boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_box.add_child(_boss_name)
	_bar(_boss_bar, Color(0.82, 0.12, 0.16), 24)
	_boss_box.add_child(_boss_bar)

	_net_button = _power("Red", 1.0, 0.0, func() -> void: sim.cast_net(), func() -> float: return sim.net, func() -> bool: return not sim.disciples.is_empty())
	_power("Orar", 0.0, 0.0, func() -> void: sim.start_prayer(), func() -> float: return sim.pray, func() -> bool: return true)
	_power("Alabar", 0.0, 1.0, func() -> void: sim.start_praise(), func() -> float: return sim.praise, func() -> bool: return true)
	_power("Ayuno", 0.0, 2.0, func() -> void: sim.use_fast(), func() -> float: return float(sim.fasts) / Sim.FASTS, func() -> bool: return sim.fasts >= Sim.FASTS)
	_power("Fuego", 1.0, 1.0, func() -> void: sim.use_fire(), func() -> float: return sim.fire, func() -> bool: return "elias" in sim.prophets)
	_power("Pez", 1.0, 2.0, func() -> void: sim.use_fish(), func() -> float: return sim.fish, func() -> bool: return "jonas" in sim.prophets)
	_power("Leones", 1.0, 2.0, func() -> void: sim.use_lions(), func() -> float: return sim.lions, func() -> bool: return "daniel" in sim.prophets)

	_style(_hint, 40, CREAM, BOLD_FONT)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.anchor_left = 0.08
	_hint.anchor_right = 0.92
	_hint.anchor_top = 0.5
	_hint.anchor_bottom = 0.59
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_hud.add_child(_hint)
	_bar(_bind_bar, GOLD, 36)
	_bind_bar.anchor_left = 0.14
	_bind_bar.anchor_right = 0.86
	_bind_bar.anchor_top = 0.82
	_bind_bar.anchor_bottom = 0.82
	_bind_bar.offset_bottom = 36
	_bind_bar.max_value = 1.0
	_hud.add_child(_bind_bar)


## Botón redondo de poder con su barra de recarga. side 0 izquierda, 1 derecha; row 0 abajo.
func _power(t: String, side: float, row: float, act: Callable, charge: Callable, shown: Callable) -> Button:
	var b := _button(_hud, t, func() -> void:
		if screen == "play":
			act.call(), true)
	var bar := ProgressBar.new()
	_bar(bar, GOLD, 12)
	bar.max_value = 1.0
	_hud.add_child(bar)
	for c in [b, bar]:
		c.anchor_left = side
		c.anchor_right = side
		c.anchor_top = 1.0
		c.anchor_bottom = 1.0
	var x := 28.0 if side == 0.0 else -176.0
	var y := -196.0 - row * 160.0
	b.offset_left = x
	b.offset_right = x + 148.0
	b.offset_top = y
	b.offset_bottom = y + 120.0
	bar.offset_left = x + 12.0
	bar.offset_right = x + 136.0
	bar.offset_top = y + 134.0
	bar.offset_bottom = y + 148.0
	b.add_theme_stylebox_override("normal", _box(GOLD, CREAM, 4, 60, 10))
	b.add_theme_stylebox_override("disabled", _box(Color(0.12, 0.08, 0.08, 0.75), GOLD.darkened(0.4), 3, 60, 10))
	_powers.append({"b": b, "bar": bar, "act": act, "charge": charge, "shown": shown})
	return b


func _notch() -> float:
	var win := DisplayServer.window_get_size()
	if win.y <= 0 or not OS.has_feature("mobile"):
		return 0.0
	return DisplayServer.get_display_safe_area().position.y * get_viewport().get_visible_rect().size.y / win.y


func _refresh_hud(dt: float) -> void:
	_faith.value = lerpf(_faith.value, sim.faith, 1.0 - exp(-10.0 * dt))
	_count.text = "%d ángel%s" % [sim.angels, "" if sim.angels == 1 else "es"]
	_armor_row.refresh(sim)
	_water_box.visible = sim.level.get("boat", false)
	_water.value = lerpf(_water.value, sim.water, 1.0 - exp(-10.0 * dt))
	_water_box.modulate = Color(1.0, 0.55, 0.5) if sim.water > 0.7 and fmod(_clock, 0.8) < 0.4 else Color.WHITE
	_boss_box.visible = (not sim.boss.is_empty() and sim.state != "won") or not sim.giants.is_empty()
	if not sim.giants.is_empty():
		var names := PackedStringArray()
		_boss_bar.max_value = 0.0
		var hp := 0.0
		for g in sim.giants:
			names.append(g.name)
			_boss_bar.max_value += g.max
			hp += g.hp
		_boss_name.text = " y ".join(names)
		_boss_bar.value = hp
	elif _boss_box.visible:
		_boss_name.text = sim.level.boss.name
		_boss_bar.max_value = sim.boss.max
		_boss_bar.value = sim.boss.hp
	for p in _powers:
		var v: float = p.charge.call()
		p.b.visible = not sim.kids and sim.state == "run" and world._cine.get("k") != "word" and p.shown.call()
		p.b.disabled = v < 1.0 or not world._cine.is_empty() # durante una escena el efecto no se vería
		p.bar.visible = p.b.visible and v < 1.0
		p.bar.value = v
	_bind_bar.visible = sim.state in ["bind", "rescue"]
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
	l.anchor_top = 0.45
	l.anchor_bottom = 0.45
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


func _button(box: Control, t: String, action: Callable, main := false) -> Button:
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
	b.add_theme_stylebox_override("fill", _box(color, Color(0.08, 0.04, 0.05), 3, 8, 0))
