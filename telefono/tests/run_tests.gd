extends SceneTree
## godot --headless --path telefono -s tests/run_tests.gd            (reglas)
## godot --headless --path telefono -s tests/run_tests.gd -- 3        (dificultad del nivel 3; se pueden correr en paralelo)

const Bot := preload("res://tests/bot.gd")

var fails := 0


func check(ok: bool, msg: String) -> void:
	print(("ok    " if ok else "FALLO ") + msg)
	if not ok:
		fails += 1


func bare() -> Sim:
	return Sim.new({"events": [], "quiz": Levels.TEMPTATIONS, "boss": Levels.ALL[2].boss})


## mode: 0 inmóvil, 1 hábil, 2 torpe (reacciona cada 1.2 s)
func play(i: int, mode: int, rng_seed := 7, fps := 60.0, quiet := false, kids := false) -> Sim:
	var s := Sim.new(Levels.ALL[i], rng_seed, kids)
	var peak := 0
	var min_faith := 100.0
	for n in 60 * 240:
		if mode == 1 or (mode >= 2 and (n % (72 if mode == 2 else 120) == 0 or s.state == "quiz" or (s.state in ["bind", "rescue"] and n % 10 == 0))):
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
		["inmóvil", "hábil", "torpe", "niña"][mode], s.state, s.time, s.angels, s.faith, min_faith, s.healed, peak, "sí" if not s.boss.is_empty() else "no"])
	return s


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		rules()
	else:
		difficulty(int(args[0]) - 1)
	print("%d fallos" % fails)
	quit(1 if fails else 0)


func sea(extra := {}, kids_mode := false) -> Sim:
	var l := {"events": [], "quiz": [], "boss": Levels.ALL[8].boss}
	l.merge(extra)
	var s := Sim.new(l, 7, kids_mode)
	s._coin_t = 999.0
	s._word_cool = 999.0
	return s


func run(s: Sim, seconds: float) -> void:
	for i in int(seconds * 60.0):
		s.step(1.0 / 60.0)


func sea_rules() -> void:
	var s := sea({"boat": true})
	s.angels = 40
	s.swells.append({"z": -4.0, "x": 2.5, "w": 1.2})
	run(s, 1.0)
	check(s.water > 0.38 and s.angels < 40, "la ola fuera del paso mete agua y cuesta ángeles")
	for i in 20:
		s.tap()
	check(s.water == 0.0, "tocando se saca toda el agua, sin bajar de cero")
	s.swells.append({"z": -4.0, "x": 2.5, "w": 1.2})
	s.set_target(2.5)
	var had := s.angels
	run(s, 1.0)
	check(s.angels == had + 2, "por el paso no hay daño y llegan dos ángeles")
	s.water = 1.0
	run(s, 2.0)
	check(s.faith < 90.0, "la barca llena agota la fe")
	s = sea({"boat": true}, true)
	s.water = 0.8
	run(s, 17.0)
	check(s.water == 0.0 and s.state == "run", "en Niños el agua sale sola")

	s = sea()
	s.disciples.assign(["Pedro"])
	s.level.events = [{"t": 0.0, "k": "sink", "x": 3.0}]
	s.set_target(-3.0)
	run(s, 8.9)
	check(s.people.size() == 1 and s.people[0].z < -20.0 and s.faith < 100.0, "si no se llega a Pedro, vuelve a pedir ayuda")
	s.set_target(3.0)
	run(s, 8.0)
	check(s.state == "rescue" and s.disciples.is_empty(), "al llegar junto a Pedro empieza el rescate")
	for i in 9:
		s.tap()
	check(s.state == "run" and s.disciples.size() == 1 and s.people.is_empty() and s._asking.is_empty(), "Pedro queda a salvo y el camino sigue")

	s = sea({"finish": "hold"})
	s.state = "bind"
	s.tap()
	check(s.bind_progress == 0.0, "para la tormenta no sirve tocar rápido")
	s.holding = true
	run(s, 1.0)
	s.holding = false
	run(s, 1.0)
	check(s.state == "bind" and s.bind_progress == 0.0, "soltar antes de tiempo no basta")
	s.holding = true
	run(s, 4.0)
	check(s.state == "bind" and s.bind_progress == 1.0, "espera a que se suelte el dedo")
	s.holding = false
	run(s, 0.1)
	check(s.state == "won", "al soltar, la tormenta obedece")

	s = sea({"finish": "pigs"})
	s.level.events = [{"t": 0.0, "k": "boss"}]
	s.set_target(3.4)
	run(s, 8.0)
	s._hit_boss(s.boss.hp - s.boss.max * 0.6)
	check(s.boss.get("split", false) and s.boss_w() < 1.0, "Legión se reparte al perder fuerza")
	s.boss.lane_t = 99.0
	s.boss.orb = 99.0
	s.boss.ring = 99.0
	s.boss.add = 99.0
	run(s, 2.0)
	var hp: float = s.boss.hp
	run(s, 1.0)
	check(s.boss.hp == hp, "la luz no daña a las sombras")
	s.set_target(s.boss.x)
	run(s, 2.0)
	check(s.boss.hp < hp, "frente al verdadero sí lo alcanza")
	s._hit_boss(s.boss.hp - s.boss.max * 0.37)
	run(s, 0.1)
	check(not s.boss.split and s.boss_w() > 2.0, "después ya no puede esconderse")

	s = sea()
	s.prophets.assign(["jonas"])
	s.fish = 1.0
	s._wave(100, 0.0, 3.0, -7.0)
	var crowd := s.ex.size()
	check(s.use_fish(), "Jonás llama al gran pez")
	run(s, 1.0)
	check(s.ex.size() < crowd * 0.4 and s.fish < 0.1, "el pez se traga a la multitud y descansa")


func difficulty(i: int) -> void:
	var w := play(i, 1)
	check(w.state == "won", "nivel %d se puede ganar" % (i + 1))
	check(w.time > 60.0 and w.time < 180.0, "nivel %d dura entre 1 y 3 minutos" % (i + 1))
	if i == 3:
		check(w.disciples.size() == 4, "se llama a los cuatro discípulos")
	play(i, 2)
	check(play(i, 0).state == "lost", "nivel %d exige moverse" % (i + 1))
	var wins := [0, 0]
	var low := 100.0
	for k in 12:
		for m in 2:
			var s := play(i, m + 1, 100 + k, 30.0 if k % 2 else 60.0, true)
			if s.state == "won":
				wins[m] += 1
				if m == 0:
					low = minf(low, s.faith)
	print("      nivel %d, 12 partidas al azar: gana el hábil %d, el torpe %d" % [i + 1, wins[0], wins[1]])
	check(wins[0] >= 11, "nivel %d no depende de la suerte" % (i + 1))
	var small := 0
	for k in 12:
		if play(i, 3, 100 + k, 60.0, true, true).state == "won":
			small += 1
	print("      nivel %d, modo Niños con reacción de 2 s: gana %d de 12" % [i + 1, small])
	check(small >= 11, "modo Niños al alcance de una niña pequeña")
	if i == 0:
		check(wins[1] >= 6, "el nivel 1 perdona a un jugador torpe")


func rules() -> void:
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

	s = bare()
	s.giants.append({"x": 0.0, "z": -10.0, "hp": 1e9, "max": 1e9, "name": "Potestad", "push": 0.0, "orb": 99.0, "hit": 0.0})
	s.angels = 60
	for i in 60 * 3:
		s.step(1.0 / 60.0)
	check(s.angels == 42 and s.giants[0].z < -1.2, "el gigante golpea una vez y retrocede")
	check(s.clock == 0.0 and s.time > 2.9, "el camino espera a que caiga el gigante")
	s.angels = 5
	for i in 60 * 9:
		s.step(1.0 / 60.0)
		s.faith = 100.0
	check(s.gates.size() + s.angels > 0 and s._help < 9.0, "con pocos ángeles llega ayuda en la pelea")
	s.angels = 42
	s._hit_giant(0, 2e9)
	check(s.giants.is_empty() and s.angels == 50, "al caer el gigante vienen más ángeles")

	s = bare()
	s.angels = 100
	s.pickups.append({"x": 0.0, "z": -1.0, "piece": "escudo"})
	s.step(0.016)
	check(s.armor == ["escudo"] and s.shield == 1.0, "se recoge el escudo")
	s._hurt(18, 38.0)
	check(s.angels == 100 and s.shield == 0.0, "el escudo detiene un golpe entero")
	s._hurt(18, 38.0)
	check(s.angels == 82, "sin recargar, el siguiente golpe duele")
	s.armor.append("cinto")
	for i in 10:
		s._hurt(1, 4.0)
	check(s.angels == 76, "con el cinto se pierden 6 de cada 10")
	s.armor.append("coraza")
	s.angels = 0
	s._hurt(1, 4.0)
	s._hurt(1, 4.0)
	check(s.faith == 98.0 or s.faith == 96.0, "la cota de justicia protege la fe")
	s.armor.append("yelmo")
	s.faith = -5.0
	s.step(0.016)
	check(s.state == "run" and s.faith == 40.0, "el yelmo levanta una vez")
	s.faith = -5.0
	s.step(0.016)
	check(s.state == "lost", "el yelmo no levanta dos veces")

	s = bare()
	s.armor.append("espada")
	s.angels = 0
	s._volley = 1e9 # solo la espada
	s._wave(12, 0.0, 1.2, -6.0)
	for i in 40:
		s.step(1.0 / 60.0)
	check(s.ex.is_empty() and s.cast_out == 12, "la espada atraviesa a todo el grupo")
	s.boss = {"x": 0.0, "z": Sim.BOSS_Z, "hp": 1.0, "max": 100.0, "t": 0.0, "orb": 9.0, "add": 9.0, "hit": 0.0, "here": true}
	s.quiz_index = 3
	for i in 200:
		s.step(1.0 / 60.0)
	check(s.state == "bind", "la espada también puede vencer al jefe")

	s = bare()
	s.angels = 50
	s.rings.append(-0.05)
	s.step(0.016)
	check(s.angels == 40, "la onda golpea a quien no salta")
	s.jump()
	for i in 20:
		s.step(1.0 / 60.0)
	s.rings.append(-0.05)
	s.step(0.016)
	check(s.angels == 40, "saltando se evita la onda")
	s = bare()
	s.faith = 50.0
	check(not s.start_prayer(), "orar necesita recargarse")
	s.pray = 1.0
	s.praise = 1.0
	s.start_prayer()
	s.set_target(3.0)
	for i in 60:
		s.step(1.0 / 60.0)
	check(s.player_x == 0.0 and s.faith == 50.0, "orando no se mueve")
	for i in 70:
		s.step(1.0 / 60.0)
	check(s.faith == 75.0, "al terminar de orar vuelve la fe")
	s.giants.append({"x": 0.0, "z": -15.0, "hp": 1e9, "max": 1e9, "name": "Potestad", "push": 0.0, "orb": 99.0, "hit": 0.0})
	s.start_praise()
	for i in 60:
		s.step(1.0 / 60.0)
	check(s.giants[0].z == -15.0, "la alabanza detiene al gigante")
	s = Sim.new({"events": [], "quiz": Levels.TEMPTATIONS, "boss": Levels.ALL[2].boss}, 7, true)
	s.pray = 1.0
	check(not s.jump() and not s.start_prayer(), "en modo Niños no hay acciones extra")
	s.disciples.assign(["Pedro"])
	s.net = 1.0
	s._wave(30, 0.0, 1.5, -5.0)
	s.step(0.016)
	check(s.net < 1.0, "en modo Niños la red sale sola")
	s.faith = -1.0
	s.step(0.016)
	check(s.state == "run" and s.faith == 60.0, "en modo Niños hay segunda oportunidad")

	# golpe del gigante: avisa, se puede salir, y la espada defiende
	for caso in ["quieto", "sale", "espada"]:
		s = bare()
		s.angels = 60
		if caso == "espada":
			s.armor.assign(["espada"])
		s._word_cool = 99.0
		s.giants.append({"x": 0.0, "z": -5.0, "hp": 1e9, "max": 1e9, "name": "Potestad", "push": 0.0, "orb": 99.0, "hit": 0.0})
		var warned := 0.0
		for i in 60 * 2:
			s.step(1.0 / 60.0)
			if s.giants[0].get("wind", 0.0) > 0.0:
				warned += 1.0 / 60.0
				if caso == "sale":
					s.set_target(2.6)
		check(warned > 1.0, "el gigante avisa un segundo antes (%s)" % caso)
		check(s.angels == {"quieto": 42, "sale": 60, "espada": 49}[caso], "ángeles tras el golpe (%s): %d" % [caso, s.angels])
		if caso == "sale":
			var hp: float = s.giants[0].hp
			s._hit_giant(0, 1000.0)
			check(s.giants[0].hp == hp - 2000.0, "el gigante que falla recibe doble")
	s = bare()
	s._word_cool = 0.0
	s._wave(200, 0.0, 3.5, -10.0)
	var crowd := s.ex.size()
	s.step(0.016)
	check(s.word == "p_mil" and s.guard > 0.0, "ante un batallón Jesús dice el Salmo 91:7")
	for i in 15:
		s.step(0.016)
	check(s.ex.size() < crowd * 0.6, "y caen los demonios")
	s = Sim.new({"events": [], "quiz": [], "boss": Levels.ALL[0].boss, "boss_words": Levels.ALL[0].boss_words})
	s.boss = {"x": 0.0, "z": Sim.BOSS_Z, "hp": 1000.0, "max": 1000.0, "t": 0.0, "orb": 99.0, "add": 99.0, "ring": 99.0, "hit": 0.0, "here": true}
	var said: Array[String] = []
	for i in 60 * 30:
		s.step(1.0 / 60.0)
		s.boss.hp -= 0.6
		if s.word != "" and not s.word in said:
			said.append(s.word)
		if s.boss.hp < 5.0:
			break
	check(said == ["p_potestad", "p_rodilla", "p_abismo"], "tres palabras durante la pelea con el jefe")
	for id in Levels.WORDS:
		check(ResourceLoader.exists("res://audio/voz/%s.mp3" % id), "voz de " + id)

	# profetas y ayunos
	s = bare()
	s._word_cool = 99.0
	s._coin_t = 99.0
	check(not s.use_fire() and not s.use_lions() and not s.use_fast(), "sin profetas ni ayunos no hay superpoderes")
	s.prophets.assign(["elias", "daniel"])
	s.fire = 1.0
	s.lions = 1.0
	s._wave(100, 0.0, 2.0, -9.0)
	crowd = s.ex.size()
	check(s.use_fire(), "Elías hace descender fuego")
	for i in 40:
		s.step(1.0 / 60.0)
	check(s.ex.size() < crowd * 0.5 and s.fire < 0.1, "el fuego consume y se recarga despacio")
	s.use_lions()
	s.angels = 50
	s._hurt(18, 38.0)
	check(s.angels == 50 and s.beasts.size() == 2, "con el poder de Daniel nada lo daña")
	for i in 60 * 3:
		s.step(1.0 / 60.0)
	check(s.beasts.is_empty(), "los leones terminan su carrera")
	s._wave(100, 0.0, 3.0, -20.0)
	for i in Sim.FASTS:
		s.coins.append({"x": s.player_x, "z": -0.1})
	s.step(0.016)
	check(s.fasts == 21 and s.use_fast() and s.ex.is_empty() and s.fasts == 0, "21 ayunos limpian la pantalla y se gastan")
	for l in Levels.ALL:
		for e in l.events:
			if e.k == "prophet":
				check(e.who in Levels.PROPHETS and ResourceLoader.exists("res://audio/voz/%s.mp3" % Levels.PROPHETS[e.who].say), "profeta con voz")
	check(ResourceLoader.exists("res://audio/voz/p_ayuno.mp3"), "voz del ayuno")

	sea_rules()
	for v in ["q_salvame", "j_dudaste", "j_nombre", "l_legion", "e_jonas"]:
		check(ResourceLoader.exists("res://audio/voz/%s.mp3" % v), "existe la voz " + v)
	for l in Levels.ALL:
		for k in ["say_start", "say_call", "say_bind"]:
			if l.get(k, "") != "":
				check(ResourceLoader.exists("res://audio/voz/%s.mp3" % l[k]), "existe la voz " + l[k])

	for l in Levels.ALL:
		var last := 0.0
		var seen := []
		for e in l.events:
			if e.t < last:
				check(false, "eventos en orden")
			last = e.t
			if e.k == "armor":
				if e.p in seen or not Levels.ARMOR.has(e.p):
					check(false, "pieza repetida o desconocida")
				seen.append(e.p)
		for v in [l.say_in, l.say_cast] + l.say_out + seen:
			check(ResourceLoader.exists("res://audio/voz/%s.mp3" % v), "existe la voz " + v)

	for l in Levels.ALL:
		var qs: Array = l.quiz.duplicate()
		for e in l.events:
			if e.has("ask"):
				qs.append(e.ask)
		for q in qs:
			for v in [q.vq, q.va]:
				if not ResourceLoader.exists("res://audio/voz/%s.mp3" % v):
					check(false, "falta la voz " + v)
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
	check(Progress.current_world(tmp) == 2, "al terminar Galilea se abre el mar")
	Progress.won(8, tmp)
	check(Progress.current_world(tmp) == 2, "tras el último nivel no apunta a un mundo inexistente")
	f = FileAccess.open(tmp, FileAccess.WRITE)
	f.store_string("[mundo1]\nabierto=2\n")
	f.close()
	check(Progress.is_open(2, tmp) and Progress.current_world(tmp) == 1, "el guardado de la versión 0.1 sirve")
	DirAccess.remove_absolute(tmp)
