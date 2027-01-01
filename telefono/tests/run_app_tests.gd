extends SceneTree
## Prueba la app real: dedos, pausa, tentaciones, derrota y costo por cuadro.
## godot --headless --path telefono -s tests/run_app_tests.gd

const Bot := preload("res://tests/bot.gd")

var main: Node
var fails := 0
var n := 0


func check(ok: bool, msg: String) -> void:
	print(("ok    " if ok else "FALLO ") + msg)
	if not ok:
		fails += 1


func touch(i: int, pos: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = pos
	e.pressed = down
	main._unhandled_input(e)


func drag(i: int, from: Vector2, to: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = to
	e.relative = to - from
	main._unhandled_input(e)


func _initialize() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)


func _process(_dt: float) -> bool:
	n += 1
	if n < 3:
		return false
	main.set_process(false)

	main.show_intro(0)
	main.start_play()
	touch(0, Vector2(300, 900), true)
	drag(0, Vector2(300, 900), Vector2(400, 900))
	var x: float = main.sim.target_x
	check(x > 0.8, "arrastrar a la derecha mueve a Jesús")
	touch(1, Vector2(100, 300), true)
	check(main.sim.target_x == x, "un segundo dedo no lo hace saltar")
	drag(1, Vector2(100, 300), Vector2(60, 100))
	check(main.sim.target_x == x and main.world.zoom > 0.2, "separar dos dedos acerca la cámara")
	touch(0, Vector2(400, 900), false)
	drag(0, Vector2(400, 900), Vector2(0, 900))
	check(main.sim.target_x == x, "un dedo levantado ya no mueve")
	for k in 40:
		drag(1, Vector2(60, 100), Vector2(700, 100))
	check(main.sim.target_x <= Sim.HALF_W, "no sale del camino por mucho que se arrastre")

	main._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(main.screen == "pause", "una llamada pausa el juego")
	var t: float = main.sim.time
	main._process(0.05)
	check(main.sim.time == t, "en pausa no avanza nada")
	main._close_panel()
	main.screen = "play"

	main.show_intro(2)
	main.start_play()
	var s: Sim = main.sim
	s.boss = {"x": 0.0, "z": Sim.BOSS_Z, "hp": 100.0, "max": 100.0, "t": 0.0, "orb": 9.0, "add": 9.0, "hit": 0.0, "here": true}
	s._hit_boss(50.0)
	main._process(0.016)
	check(main._panel != null, "aparece la tentación")
	main._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(s.state == "quiz" and main._panel != null, "una llamada no cierra la tentación")
	main._answer(false)
	main._process(0.016)
	check(s.faith == 75.0 and main._panel != null and main.screen == "play", "respuesta mala deja reintentar")
	for i in 3:
		main._answer(false)
	main._process(0.016)
	check(main.screen == "panel" and s.state == "lost", "fallar siempre lleva a orar de nuevo")

	main.show_intro(4)
	main.start_play()
	s = main.sim
	s.people.append({"x": 0.0, "z": -1.0, "name": "Leproso", "call": false, "ask": Levels.ASK_LEPER})
	main._process(0.016)
	main._process(0.016)
	check(s.state == "quiz" and main._panel != null, "el leproso habla")
	main._answer(true)
	main._process(0.016)
	check(s.healed == 1 and main._panel == null and s.state == "run", "la palabra lo sana y sigue el juego")
	s.net = 1.0
	main._process(0.016)
	check(main._net_button.disabled, "durante la escena de sanidad los poderes esperan")
	for i in 60:
		main.world.update(0.05, true)
	main._process(0.016)
	check(main.world._cine.is_empty() and main._net_button.visible and not main._net_button.disabled, "botón Red listo")
	main._net_button.pressed.emit()
	check(s.net == 0.0, "el botón echa la red")
	s.net = 1.0
	touch(0, Vector2(300, 900), true)
	var tap := InputEventScreenTouch.new()
	tap.index = 1
	tap.pressed = true
	tap.position = main._net_button.get_global_rect().get_center()
	root.push_input(tap, true)
	check(s.net == 0.0 and main._fingers.size() == 1, "el segundo dedo echa la red sin soltar a Jesús")

	main.show_intro(5)
	main.start_play()
	s = main.sim
	s.boss = {"x": 0.0, "z": Sim.BOSS_Z, "hp": 1.0, "max": 100.0, "t": 0.0, "orb": 9.0, "add": 9.0, "hit": 0.0, "here": true}
	s.quiz_index = 1
	s._hit_boss(5.0)
	for i in 12:
		s.tap_bind()
	for i in 60:
		main._process(0.05)
	check(main.screen == "panel" and s.healed == 1 and main.world._followers.size() == 5, "el hombre cautivo queda libre y sigue a Jesús")

	main.show_intro(3)
	main.start_play()
	s = main.sim
	check(main.sound._voice.playing, "la voz del versículo suena")
	s.pickups.append({"x": s.player_x, "z": -1.0, "piece": "escudo"})
	s.giants.append({"x": 0.0, "z": -20.0, "hp": 100.0, "max": 100.0, "name": "Potestad", "push": 0.0, "orb": 9.0, "hit": 0.0})
	main._process(0.016)
	main._process(0.016)
	check(main.world._armor["escudo"].visible and main.world._cine.k == "armor", "Jesús lleva puesto el escudo recogido")
	check(main._boss_box.visible and main._boss_name.text == "Potestad", "se ve la vida del gigante")
	main.sound.set_voices(false)
	check(not main.sound._voice.playing, "se pueden apagar las voces")
	main.sound.set_voices(true)

	main._light = false
	main._auto_light = true
	for i in 20:
		main._watch_speed(0.03)
	check(not main._light, "un tirón corto no cambia los gráficos")
	for i in 300:
		main._watch_speed(0.03)
	check(main._light and not main.world._sun.shadow_enabled, "un teléfono lento pasa a gráficos ligeros")
	main._set_light(false)

	main._kids = false
	main.show_intro(0)
	main.start_play()
	s = main.sim
	main._process(0.016)
	main._fingers.clear()
	touch(0, Vector2(360, 900), true)
	drag(0, Vector2(360, 900), Vector2(480, 890))
	check(s.jump_t == 0.0, "mover a los lados no salta")
	drag(0, Vector2(480, 890), Vector2(485, 760))
	check(s.jump_t > 0.0, "deslizar hacia arriba salta")
	s.pray = 1.0
	s.praise = 1.0
	s.jump_t = 0.0
	main._process(0.016)
	for p in main._powers:
		if p.b.text in ["Orar", "Alabar"]:
			var press := InputEventScreenTouch.new()
			press.index = 1
			press.pressed = true
			press.position = p.b.get_global_rect().get_center()
			root.push_input(press, true)
	check(s.praying > 0.0 and s.stun > 0.0, "Orar y Alabar responden al segundo dedo")
	touch(0, Vector2(485, 760), false)
	s._emit("ring")
	s._emit("ring_hit", {"hit": true})
	main._process(0.016)

	main._kids = true
	main.show_intro(3)
	main.start_play()
	s = main.sim
	s.disciples.assign(["Pedro"])
	main._process(0.016)
	check(main._powers.all(func(p: Dictionary) -> bool: return not p.b.visible), "modo Niños sin botones")
	touch(0, Vector2(360, 900), true)
	drag(0, Vector2(360, 900), Vector2(360, 700))
	check(s.kids and s.jump_t == 0.0, "modo Niños: deslizar arriba no hace nada")
	touch(0, Vector2(360, 700), false)
	main._kids = false

	main.show_intro(0)
	main.start_play()
	main.sim.faith = 0.0
	main._process(0.016)
	main._process(0.016)
	check(main.screen == "panel", "sin fe aparece la pantalla de oración")

	main.show_intro(6)
	main.start_play()
	s = main.sim
	s.water = 0.5
	touch(0, Vector2(360, 900), true)
	check(s.water < 0.5, "un toque en la pantalla saca agua de la barca")
	main._process(0.016)
	check(main._water_box.visible, "se ve el agua que hay en la barca")
	s.boss = {"x": 0.0, "z": Sim.BOSS_Z, "hp": 1.0, "max": 100.0, "t": 0.0, "orb": 9.0, "add": 9.0, "hit": 0.0, "here": true}
	s._hit_boss(5.0)
	for i in 200:
		main._process(0.016)
	check(s.state == "bind" and s.bind_progress == 1.0, "mantener el dedo llena la barra")
	touch(0, Vector2(360, 900), false)
	for i in 60:
		main._process(0.05)
	check(s.state == "won" and main.world._calm == 1.0 and main.screen == "panel", "al soltar llega la bonanza y la victoria")
	main.show_intro(7)
	check(main.world._calm == 0.0 and not main.world._boat.visible, "el siguiente nivel empieza limpio, sin barca")

	main.show_intro(8)
	main.start_play()
	s = main.sim
	s.boss = {"x": 0.0, "z": Sim.BOSS_Z, "hp": 1.0, "max": 100.0, "t": 0.0, "orb": 9.0, "add": 9.0, "hit": 0.0, "here": true, "split": false}
	s.quiz_index = 1
	s._hit_boss(5.0)
	for i in 12:
		s.tap()
	for i in 50:
		main._process(0.05)
	check(main.screen == "play" and main.world._pigs.visible_instance_count > 0, "la manada corre al mar antes de la victoria")
	for i in 60:
		main._process(0.05)
	check(main.screen == "panel" and s.healed == 1, "luego aparece la victoria")

	main.show_intro(2)
	main.start_play()
	main.sim.angels = 150
	main.sim._wave(500, 0.0, 3.8, -8.0)
	main.sim.ehp.fill(1e9) # que no mueran: medimos el peor caso
	var t0 := Time.get_ticks_usec()
	for i in 60:
		main._process(1.0 / 60.0)
	print("      costo de reglas y animación con 500 demonios y 150 ángeles: %.2f ms por cuadro (quedan %d, estado %s)" % [(Time.get_ticks_usec() - t0) / 60000.0, main.sim.ex.size(), main.sim.state])
	print("%d fallos" % fails)
	quit(1 if fails else 0)
	return true
