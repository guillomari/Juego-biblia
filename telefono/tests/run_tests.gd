extends SceneTree
## godot --headless --path telefono -s tests/run_tests.gd

const Bot := preload("res://tests/bot.gd")

var fails := 0


func check(ok: bool, msg: String) -> void:
	print(("ok    " if ok else "FALLO ") + msg)
	if not ok:
		fails += 1


func bare() -> Sim:
	return Sim.new({"events": [], "quiz": Levels.TEMPTATIONS, "boss": Levels.ALL[2].boss})


## mode: 0 inmóvil, 1 hábil, 2 torpe (reacciona cada 1.2 s)
func play(i: int, mode: int, rng_seed := 7, fps := 60.0, quiet := false) -> Sim:
	var s := Sim.new(Levels.ALL[i], rng_seed)
	var peak := 0
	var min_faith := 100.0
	for n in 60 * 240:
		if mode == 1 or (mode == 2 and (n % 72 == 0 or s.state == "quiz" or (s.state == "bind" and n % 10 == 0))):
			Bot.act(s)
		elif mode == 0 and s.state in ["bind", "quiz"]:
			break
		s.step(1.0 / fps)
		s.events.clear()
		peak = maxi(peak, s.ex.size())
		min_faith = minf(min_faith, s.faith)
		if s.state in ["won", "lost"]:
			break
	if quiet:
		return s
	print("      nivel %d %s: %s en %.0fs, ángeles %d, fe %.0f (mín %.0f), sanados %d, máx demonios %d, jefe %s" % [i + 1,
		["inmóvil", "hábil", "torpe"][mode], s.state, s.time, s.angels, s.faith, min_faith, s.healed, peak, "sí" if not s.boss.is_empty() else "no"])
	return s


func _initialize() -> void:
	var s := bare()
	s._apply_gate(["add", 10])
	check(s.angels == 13, "Oración suma ángeles")
	s._apply_gate(["mul", 2])
	check(s.angels == 26, "Palabra multiplica")
	s._apply_gate(["add", -99])
	check(s.angels == 0, "Temor nunca deja ángeles negativos")
	s._apply_gate(["add", 9999])
	check(s.angels == Sim.MAX_ANGELS, "tope de ángeles")
	s._apply_gate(["pow", 0.5])
	check(is_equal_approx(s.power, 1.5), "Ayuno da fuerza")

	s = bare()
	s._wave(5000, 0.0, 3.0, -20.0)
	check(s.ex.size() == Sim.MAX_ENEMIES, "tope de demonios")

	s = bare()
	s.set_target(100.0)
	for i in 120:
		s.step(1.0 / 60.0)
	check(s.player_x <= Sim.HALF_W, "Jesús no sale del camino")

	s = bare()
	s.faith = 50.0
	s.people.append({"x": 0.0, "z": -2.0, "healed": false})
	for i in 60:
		s.step(1.0 / 60.0)
	check(s.healed == 1 and s.faith == 70.0, "acercarse sana y da fe, una sola vez")
	s.people.append({"x": 3.5, "z": -2.0, "healed": false})
	for i in 90:
		s.step(1.0 / 60.0)
	check(s.healed == 1 and s.people.is_empty(), "si pasas lejos no se sana")

	s = bare()
	s._wave(1, 0.0, 0.5, -10.0)
	for i in 60:
		s.step(1.0 / 60.0)
	check(s.ex.is_empty() and s.cast_out == 1, "la luz echa fuera al demonio")

	s = bare()
	s.angels = 0
	s.faith = 5.0
	s._hurt(1, 7.0)
	s.step(0.016)
	check(s.state == "lost" and s.faith == 0.0, "sin fe se vuelve a orar")

	s = bare()
	s.boss = {"x": 0.0, "z": Sim.BOSS_Z, "hp": 100.0, "max": 100.0, "t": 0.0, "orb": 9.0, "add": 9.0, "hit": 0.0, "here": true}
	s._hit_boss(500.0)
	check(s.state == "quiz" and s.boss.hp == 80.0, "un golpe enorme no salta la tentación")
	s.answer(false)
	check(s.state == "quiz" and s.faith == 75.0, "respuesta mala resta fe y deja reintentar")
	s.answer(true)
	check(s.state == "run" and s.quiz_index == 1, "respuesta buena sigue el combate")
	for k in 2:
		s._hit_boss(500.0)
		s.answer(true)
	s._hit_boss(500.0)
	check(s.state == "bind", "tras las tres tentaciones se puede atar")
	for i in 11:
		s.tap_bind()
	check(s.state == "bind", "hay que insistir para atarlo")
	s.tap_bind()
	check(s.state == "won", "atado y echado fuera")

	s = bare()
	s.people.append({"x": -2.0, "z": -1.0, "healed": false, "name": "Pedro", "call": true, "ask": {}})
	s.set_target(3.5)
	s.player_x = 3.5
	for i in 200:
		s.step(1.0 / 60.0)
	check(s.disciples.is_empty() and s.people.size() == 1 and s.people[0].z < 0.0, "un discípulo que pasas de largo vuelve")
	s.set_target(-2.0)
	for i in 600:
		s.step(1.0 / 60.0)
	check(s.disciples == ["Pedro"] and s.healed == 0, "llamar a Pedro lo suma una vez")

	s = bare()
	check(not s.cast_net(), "sin discípulos no hay red")
	s.disciples.assign(["Pedro"])
	s.net = 1.0
	s._wave(30, 0.0, 1.5, -5.0)
	s._wave(1, 3.7, 0.1, -5.0)
	check(s.cast_net() and s.ex.size() == 1 and s.net == 0.0, "la red atrapa lo de delante y se gasta")
	check(not s.cast_net(), "la red necesita recargarse")
	s.boss = {"x": 0.0, "z": Sim.BOSS_Z, "hp": 81.0, "max": 100.0, "t": 0.0, "orb": 9.0, "add": 9.0, "hit": 0.0, "here": true}
	s.net = 1.0
	s.cast_net()
	check(s.state == "quiz" and s.boss.hp == 80.0, "la red tampoco salta una pregunta")

	s = bare()
	s.angels = 20
	s._wave(1, 0.0, 0.7, -0.6, Sim.BRUTE_SIZE)
	s.step(0.016)
	check(s.angels == 15, "un demonio fuerte cuesta 5 ángeles")

	s = bare()
	s.people.append({"x": 0.0, "z": -1.0, "name": "Leproso", "call": false, "ask": Levels.ASK_LEPER})
	s.step(0.016)
	check(s.state == "quiz" and s.healed == 0 and s.question.qref == "Marcos 1:40", "el leproso habla antes de ser sanado")
	s.answer(false)
	check(s.faith == 90.0 and s.state == "quiz", "fallar con un enfermo resta 10")
	s.answer(true)
	check(s.healed == 1 and s.state == "run" and s.quiz_index == 0 and s.boss.is_empty(), "la palabra correcta lo sana")

	for l in Levels.ALL:
		var qs: Array = l.quiz.duplicate()
		for e in l.events:
			if e.has("ask"):
				qs.append(e.ask)
		for q in qs:
			check(q.others.size() == 2 and not q.a in q.others, "opciones distintas: " + q.aref)

	var tmp := "user://prueba.cfg"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	f.store_string("[mundo1]\nabierto=\"zzz\"\n")
	f.close()
	check(Progress.is_open(0, tmp) and not Progress.is_open(1, tmp), "progreso dañado empieza en el nivel 1")
	Progress.won(0, tmp)
	Progress.won(1, tmp)
	Progress.won(0, tmp)
	check(Progress.is_open(2, tmp), "el progreso no retrocede")
	check(Progress.is_open(3, tmp) and not Progress.is_open(4, tmp), "el Mundo 2 abre su primer nivel para todos")
	Progress.won(3, tmp)
	check(Progress.is_open(4, tmp) and Progress.is_open(2, tmp), "avanzar en Galilea conserva el Desierto")
	Progress.won(5, tmp)
	check(Progress.current_world(tmp) == 1, "tras el último nivel no apunta a un mundo inexistente")
	f = FileAccess.open(tmp, FileAccess.WRITE)
	f.store_string("[mundo1]\nabierto=2\n")
	f.close()
	check(Progress.is_open(2, tmp) and Progress.current_world(tmp) == 1, "el guardado de la versión 0.1 sirve")
	DirAccess.remove_absolute(tmp)

	for i in Levels.ALL.size():
		var w := play(i, 1)
		check(w.state == "won", "nivel %d se puede ganar" % (i + 1))
		check(w.time > 45.0 and w.time < 125.0, "nivel %d dura entre 1 y 2 minutos" % (i + 1))
	check(play(0, 2).state == "won", "el nivel 1 perdona a un jugador torpe")
	for i in range(1, Levels.ALL.size()):
		play(i, 2)
	check(play(3, 1).disciples.size() == 4, "se llama a los cuatro discípulos")
	check(play(2, 0).state == "lost", "el nivel 3 exige moverse")

	for i in Levels.ALL.size():
		var wins := [0, 0]
		for k in 12:
			for m in 2:
				if play(i, m + 1, 100 + k, 30.0 if k % 2 else 60.0, true).state == "won":
					wins[m] += 1
		print("      nivel %d, 12 partidas al azar: gana el hábil %d, el torpe %d" % [i + 1, wins[0], wins[1]])
		check(wins[0] >= 11, "nivel %d no depende de la suerte" % (i + 1))

	print("%d fallos" % fails)
	quit(1 if fails else 0)
