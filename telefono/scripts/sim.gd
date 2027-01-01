class_name Sim
extends RefCounted
## Reglas del juego, sin nada visual. Jesús está en z=0 y todo viene desde z negativa.
## La vista lee el estado y vacía `events` en cada cuadro.

const HALF_W := 4.0
const SPAWN_Z := -46.0
const SCROLL := 4.4
const ENEMY_SPEED := 5.0
const SHOT_SPEED := 30.0
const MAX_ANGELS := 150
const MAX_ENEMIES := 520
const MAX_SHOTS := 160
const SHOT_RANGE := 23.0 ## la multitud debe verse llegar
const VOLLEY := 0.15
const ENEMY_HP := 1.0
const BRUTE_HP := 26.0
const BRUTE_SIZE := 2.1
const NET_CHARGE := 13.0 ## segundos con un discípulo; con cuatro, la mitad
const NET_REACH := 13.0
const BOSS_Z := -17.0
const GIANT_SPEED := 3.6
const GIANT_REACH := 1.7
const GIANT_STOP := -4.6 ## aquí se planta y levanta la maza
const WINDUP := 1.15
const TIRED := 1.9 ## si falla, queda cansado y recibe doble
const GUARD_TIME := 5.0
const WORD_GAP := 16.0
const FASTS := 21 ## ayunos para el superpoder: los días de Daniel 10
const FAST_GAP := 6.0
const FIRE_CHARGE := 24.0
const FIRE_FALL := 0.5
const LION_CHARGE := 28.0
const LION_SPEED := 15.0
const WORD_DELAY := 0.15 ## la palabra se dice en cámara lenta y luego obra
const SHIELD_CHARGE := 9.0
const SLASH_EVERY := 1.5
const SLASH_SPEED := 24.0
const SLASH_W := 1.7
const HELP_EVERY := 9.0
const HELP_BELOW := 25
const PRAY_CHARGE := 18.0
const PRAY_TIME := 2.0
const PRAISE_CHARGE := 22.0
const PRAISE_TIME := 3.0
const JUMP_TIME := 0.8
const RING_EVERY := 6.5
const RING_SPEED := 9.0
const SWELL_SPEED := 8.0
const LEAK := 0.016 ## la barca hace agua sola
const BAIL := 0.055 ## cada toque saca esto
const SINK_TIME := 9.0
const FISH_CHARGE := 26.0
const FISH_TIME := 0.9
const LANES := [-3.0, -1.0, 1.0, 3.0] ## Legión repartida: solo uno es el verdadero
const SPLIT_FROM := 0.62
const SPLIT_TO := 0.38
const ARMOR := ["cinto", "coraza", "calzado", "escudo", "yelmo", "espada"]
const CELL_W := 0.6
const COLS := 18
const ROWS := 64

var level: Dictionary
var kids := false ## modo Niños: un dedo, todo más suave
var state := "run" ## run, quiz, bind, rescue, won, lost
var time := 0.0
var clock := 0.0 ## guion del nivel; se detiene mientras haya un gigante
var player_x := 0.0
var target_x := 0.0
var angels := 3
var power := 1.0
var faith := 100.0
var healed := 0
var cast_out := 0
var quiz_index := 0
var question := {} ## la pregunta abierta mientras state == "quiz"
var disciples: Array[String] = []
var net := 0.0 ## 0..1, lista en 1
var bind_progress := 0.0
var events: Array[Dictionary] = []

var ex := PackedFloat32Array()
var ez := PackedFloat32Array()
var ehp := PackedFloat32Array()
var ephase := PackedFloat32Array()
var esize := PackedFloat32Array()
var sx := PackedFloat32Array()
var sz := PackedFloat32Array()
var sd := PackedFloat32Array()
var gates: Array[Dictionary] = []
var people: Array[Dictionary] = []
var orbs: Array[Dictionary] = []
var boss := {}
var giants: Array[Dictionary] = []
var pickups: Array[Dictionary] = []
var slashes: Array[Dictionary] = []
var armor: Array[String] = []
var shield := 0.0 ## 0..1, detiene un golpe cuando está en 1
var helmet_used := false
var second_chance := false ## modo Niños: ya se usó
var pray := 0.4 ## 0..1, lista en 1
var praise := 0.4
var praying := 0.0 ## segundos que faltan
var stun := 0.0 ## enemigos detenidos por la alabanza
var jump_t := 0.0
var prophets: Array[String] = []
var fire := 0.0 ## 0..1, el fuego de Elías
var lions := 0.0 ## 0..1, el poder de Daniel
var fasts := 0
var coins: Array[Dictionary] = [] ## ayunos en el camino
var beasts: Array[Dictionary] = [] ## leones de luz corriendo
var guard := 0.0 ## segundos en que nada lo daña
var word := "" ## la palabra que está diciendo
var water := 0.0 ## 0..1, agua dentro de la barca
var swells: Array[Dictionary] = [] ## olas altas con un paso {z, x, w}
var fish := 0.0 ## 0..1, el pez de Jonás
var fish_t := 0.0
var fish_x := 0.0
var holding := false ## hay un dedo en la pantalla
var rings: Array[float] = [] ## ondas del jefe: posición z

var _next := 0
var _ready_said := false
var _asking := {} ## el enfermo que habló
var _volley := 0.0
var _slash := 0.0
var _debt := 0.0
var _help := 0.0
var _word_t := 0.0
var _fire_t := 0.0
var _fire_at := Vector2.ZERO
var _coin_t := 3.0
var _word_cool := 8.0
var _boss_words := 0
var _crowd_words := 0
var _giant_words := 0
var _rng := RandomNumberGenerator.new()
var _head := PackedInt32Array()
var _link := PackedInt32Array()


func _init(level_data: Dictionary, rng_seed := 7, kids_mode := false) -> void:
	level = level_data
	kids = kids_mode
	_rng.seed = rng_seed
	_head.resize(COLS * ROWS)
	if level.get("disciples", false):
		disciples.assign(["Pedro", "Andrés", "Jacobo", "Juan"])


func radius() -> float:
	return minf(0.55 + 0.17 * sqrt(float(angels)), 2.1)


func set_target(x: float) -> void:
	target_x = clampf(x, -HALF_W + 0.5, HALF_W - 0.5)


func step(dt: float) -> void:
	dt = minf(dt, 0.05)
	jump_t = maxf(0.0, jump_t - dt) # también al terminar: nadie queda en el aire
	if state == "bind":
		if level.get("finish", "") == "hold":
			_hold(dt)
		else:
			bind_progress = maxf(0.0, bind_progress - 0.16 * dt)
		return
	if state == "rescue":
		bind_progress = maxf(0.0, bind_progress - (0.05 if kids else 0.12) * dt)
		return
	if state != "run":
		return
	time += dt
	if giants.is_empty():
		clock += dt
	stun = maxf(0.0, stun - dt)
	guard = maxf(0.0, guard - dt)
	_step_word(dt)
	_step_prophets(dt)
	_move_coins(dt)
	if not kids:
		pray = minf(1.0, pray + dt / PRAY_CHARGE)
		praise = minf(1.0, praise + dt / PRAISE_CHARGE)
	if praying > 0.0:
		praying -= dt
		if praying <= 0.0:
			faith = minf(100.0, faith + 25.0)
			_add_angels(5)
			_emit("prayed")
	else:
		player_x = lerpf(player_x, target_x, 1.0 - exp(-16.0 * dt))
	var foe := 0.0 if stun > 0.0 else dt
	if not disciples.is_empty():
		net = minf(1.0, net + dt / (NET_CHARGE * (1.0 - 0.125 * disciples.size() + 0.125)))
	if has("escudo"):
		shield = minf(1.0, shield + dt / SHIELD_CHARGE)
	_spawn()
	_step_boat(dt)
	_move_swells(dt)
	_send_help(dt)
	_move_gates(dt)
	_move_people(dt)
	_move_pickups(dt)
	_move_enemies(foe)
	_fire(dt)
	_move_shots(dt)
	_move_slashes(dt)
	_move_giants(foe)
	_move_boss(foe)
	_move_orbs(foe)
	_move_rings(foe)
	if kids:
		_auto_powers()
	if state == "run":
		_check_faith()


## La barca: se llena poco a poco y con cada ola; llena, la fe se agota.
func _step_boat(dt: float) -> void:
	if not level.get("boat", false):
		return
	water = clampf(water + (-0.05 if kids else LEAK) * dt, 0.0, 1.0) # en Niños achican los discípulos
	if water >= 1.0:
		faith -= 7.0 * dt


func _flood(amount: float) -> void:
	var before := water
	water = minf(1.0, water + amount * (0.6 if kids else 1.0))
	if before < 0.5 and water >= 0.5:
		_emit("flood")


func _move_swells(dt: float) -> void:
	for i in range(swells.size() - 1, -1, -1):
		var s := swells[i]
		s.z += SWELL_SPEED * dt
		if s.z < 0.0:
			continue
		swells.remove_at(i)
		var hit: bool = absf(player_x - s.x) > s.w and height() < 0.75
		_emit("swell_hit", {"hit": hit, "x": player_x})
		if not hit:
			_add_angels(2)
		elif level.get("boat", false):
			_flood(0.4)
			_hurt(7, 14.0)
		else:
			_hurt(8, 18.0)


## Un toque en la pantalla: atar, sacar agua o levantar a Pedro, según el momento.
func tap() -> void:
	if state == "bind":
		tap_bind()
	elif state == "rescue":
		bind_progress += 0.25 if kids else 0.13
		_emit("rescue_tap")
		if bind_progress >= 1.0:
			_rescued()
	elif state == "run" and level.get("boat", false) and water > 0.0:
		water = maxf(0.0, water - BAIL)
		_emit("bail")


func _rescued() -> void:
	state = "run"
	bind_progress = 0.0
	var p := _asking
	_asking = {}
	if not "Pedro" in disciples:
		disciples.append("Pedro")
	faith = minf(100.0, faith + 25.0)
	_add_angels(8)
	net = 1.0
	_emit("rescued", {"x": p.x, "z": p.z, "name": "Pedro"})


## Reprender la tempestad: mantener el dedo hasta llenar y soltar.
func _hold(dt: float) -> void:
	if holding:
		bind_progress = minf(1.0, bind_progress + dt * (0.6 if kids else 0.38))
		if bind_progress >= 1.0 and not _ready_said:
			_ready_said = true
			_emit("calm_ready")
	elif bind_progress >= 1.0:
		_win()
	else:
		bind_progress = maxf(0.0, bind_progress - 0.5 * dt)


## Jonás: un gran pez salta de lado a lado y se traga lo que haya delante.
func use_fish() -> bool:
	if state != "run" or fish < 1.0:
		return false
	fish = 0.0
	fish_t = FISH_TIME
	fish_x = player_x
	_emit("fish")
	return true


func _splash() -> void:
	_emit("splash")
	for i in range(ex.size() - 1, -1, -1):
		if ez[i] > -17.0 and ez[i] < -3.0:
			cast_out += 1
			_emit("pop", {"x": ex[i], "z": ez[i], "bad": false})
			_remove_enemy(i)
	for i in range(giants.size() - 1, -1, -1):
		if giants[i].z > -20.0:
			_hit_giant(i, giants[i].max * 0.18)
	if boss.get("here", false):
		_hit_boss(boss.max * 0.05)


## Medio ancho en que la luz alcanza al jefe.
func boss_w() -> float:
	return 0.95 if boss.get("split", false) else 2.3


func _step_split(dt: float) -> void:
	boss.lane_t -= dt
	if boss.hp <= boss.max * SPLIT_TO:
		boss.split = false
		boss.t = asin(clampf(boss.x / 2.3, -1.0, 1.0)) / 0.8 # sigue desde donde está
		_emit("unsplit")
	elif boss.lane_t <= 0.0:
		boss.lane_t = 5.0 if kids else 3.4
		var was: int = boss.lane
		while boss.lane == was:
			boss.lane = _rng.randi() % LANES.size()
		_emit("shuffle")
	boss.x = move_toward(boss.x, LANES[boss.lane], 9.0 * dt)


func has(piece: String) -> bool:
	return piece in armor


func _check_faith() -> void:
	if faith > 0.0:
		return
	if has("yelmo") and not helmet_used:
		helmet_used = true
		faith = 40.0
		_emit("saved")
		return
	if kids and not second_chance:
		second_chance = true
		faith = 60.0
		_add_angels(12)
		_emit("saved")
		return
	faith = 0.0
	state = "lost"
	_emit("lost")


func answer(correct: bool) -> void:
	if state != "quiz":
		return
	if not correct:
		faith -= 0.0 if kids else question.cost
		_emit("quiz_bad")
		_check_faith()
		return
	state = "run"
	question = {}
	if _asking.is_empty():
		quiz_index += 1
		boss.hp = maxf(1.0, boss.hp - boss.max * 0.05)
		_add_angels(12)
		_emit("quiz_ok")
	else:
		var p := _asking
		_asking = {}
		_emit("quiz_ok")
		_heal(p)


## La red de luz de los discípulos: atrapa lo que esté delante.
func cast_net() -> bool:
	if state != "run" or net < 1.0:
		return false
	net = 0.0
	var width := 1.6 + 0.35 * disciples.size()
	_emit("net", {"x": player_x, "w": width})
	for i in range(ex.size() - 1, -1, -1):
		if ez[i] > -NET_REACH and ez[i] < 1.0 and absf(ex[i] - player_x) < width:
			ehp[i] -= 12.0
			if ehp[i] <= 0.0:
				cast_out += 1
				_emit("pop", {"x": ex[i], "z": ez[i], "bad": false})
				_remove_enemy(i)
	if not boss.is_empty() and boss.here and absf(boss.x - player_x) < width + boss_w() - 0.3:
		_hit_boss(boss.max * 0.05)
	for i in range(giants.size() - 1, -1, -1):
		if giants[i].z > -NET_REACH - 2.0 and absf(giants[i].x - player_x) < width + 0.8:
			_hit_giant(i, giants[i].max * 0.1)
	return true


## En modo Niños los poderes salen solos, de uno en uno, cuando hacen falta.
func _auto_powers() -> void:
	if state != "run" or not beasts.is_empty() or _fire_t > 0.0 or fish_t > 0.0 or word != "":
		return
	var big: bool = boss.get("here", false)
	for g in giants:
		if g.z > -18.0:
			big = true
	if net >= 1.0 and _net_useful():
		cast_net()
	elif not (big or _net_useful()):
		return
	elif fire >= 1.0:
		use_fire()
	elif lions >= 1.0:
		use_lions()
	elif fish >= 1.0:
		use_fish()
	elif fasts >= FASTS and big:
		use_fast()


## Elías: cae fuego sobre el más fuerte, o sobre la multitud más cercana.
func use_fire() -> bool:
	if state != "run" or fire < 1.0:
		return false
	fire = 0.0
	_fire_at = Vector2(player_x, -9.0)
	if boss.get("here", false):
		_fire_at = Vector2(boss.x, boss.z)
	elif not giants.is_empty() and giants[0].z > -26.0:
		_fire_at = Vector2(giants[0].x, giants[0].z)
	else:
		var n := 0
		var sum := Vector2.ZERO
		for i in ex.size():
			if ez[i] > -20.0:
				sum += Vector2(ex[i], ez[i])
				n += 1
		if n > 0:
			_fire_at = sum / n
	_fire_t = FIRE_FALL
	_emit("fire", {"x": _fire_at.x, "z": _fire_at.y})
	return true


## Daniel: nada lo daña y dos leones de luz corren contra el mal.
func use_lions() -> bool:
	if state != "run" or lions < 1.0:
		return false
	lions = 0.0
	guard = maxf(guard, GUARD_TIME)
	for side in [-1.3, 1.3]:
		beasts.append({"x": clampf(player_x + side, -3.2, 3.2), "z": -1.0, "giants": [], "boss": false})
	_emit("lions")
	return true


## Veintiún ayunos: «este linaje no sale sino por oración y ayuno».
func use_fast() -> bool:
	if state != "run" or fasts < FASTS:
		return false
	fasts -= FASTS
	cast_out += ex.size()
	for i in ex.size():
		_emit("pop", {"x": ex[i], "z": ez[i], "bad": false})
	for a in [ex, ez, ehp, ephase, esize]:
		a.clear()
	orbs.clear()
	rings.clear()
	stun = maxf(stun, 2.0)
	_emit("fast", {"x": player_x})
	for i in range(giants.size() - 1, -1, -1):
		_hit_giant(i, giants[i].max * 0.35)
	if boss.get("here", false):
		_hit_boss(boss.max * 0.1)
	return true


func _step_prophets(dt: float) -> void:
	if "elias" in prophets:
		fire = minf(1.0, fire + dt / FIRE_CHARGE)
	if "daniel" in prophets:
		lions = minf(1.0, lions + dt / LION_CHARGE)
	if "jonas" in prophets:
		fish = minf(1.0, fish + dt / FISH_CHARGE)
	if fish_t > 0.0:
		fish_t -= dt
		if fish_t <= 0.0:
			_splash()
	if _fire_t > 0.0:
		_fire_t -= dt
		if _fire_t <= 0.0:
			_burn()
	for i in range(beasts.size() - 1, -1, -1):
		var b := beasts[i]
		b.z -= LION_SPEED * dt
		for e in range(ex.size() - 1, -1, -1):
			if absf(ez[e] - b.z) < 1.1 and absf(ex[e] - b.x) < 1.35:
				cast_out += 1
				_emit("pop", {"x": ex[e], "z": ez[e], "bad": false})
				_remove_enemy(e)
		for k in range(giants.size() - 1, -1, -1):
			if b.z < giants[k].z + 0.8 and absf(giants[k].x - b.x) < 2.6 and not giants[k].name in b.giants:
				b.giants.append(giants[k].name)
				_hit_giant(k, giants[k].max * 0.12)
		if boss.get("here", false) and b.z < boss.z + 1.0 and not b.boss:
			b.boss = true
			_hit_boss(boss.max * 0.035)
			if state != "run":
				return # al vencerlo ya se retiraron los leones
		if b.z < -28.0 or b.boss:
			beasts.remove_at(i)
		if state != "run":
			return


func _burn() -> void:
	_emit("burn", {"x": _fire_at.x, "z": _fire_at.y})
	for i in range(ex.size() - 1, -1, -1):
		if Vector2(ex[i], ez[i]).distance_to(_fire_at) < 4.2:
			cast_out += 1
			_emit("pop", {"x": ex[i], "z": ez[i], "bad": false})
			_remove_enemy(i)
	for i in range(giants.size() - 1, -1, -1):
		if Vector2(giants[i].x, giants[i].z).distance_to(_fire_at) < 4.5:
			_hit_giant(i, giants[i].max * 0.2)
	if boss.get("here", false):
		_hit_boss(boss.max * 0.06)


func _move_coins(dt: float) -> void:
	_coin_t -= dt
	if _coin_t <= 0.0:
		_coin_t = FAST_GAP
		var x := _rng.randf_range(-2.8, 2.8)
		for i in 5: # una fila: se sigue con el dedo
			coins.append({"x": clampf(x + sin(i * 0.7) * 0.5, -3.3, 3.3), "z": SPAWN_Z * 0.7 - i * 1.3})
	for i in range(coins.size() - 1, -1, -1):
		var c := coins[i]
		c.z += SCROLL * dt
		if absf(c.z) < 0.8 and absf(c.x - player_x) < (2.0 if kids else 1.1):
			coins.remove_at(i)
			_emit("coin", {"full": fasts == FASTS - 1})
			fasts = mini(fasts + 1, FASTS)
		elif c.z > 3.0:
			coins.remove_at(i)


func _net_useful() -> bool:
	var near := 0
	for i in ex.size():
		if ez[i] > -9.0 and absf(ex[i] - player_x) < 2.5:
			near += 1
	for g in giants:
		if g.z > -NET_REACH:
			near += 99
	return near > 10 or boss.get("here", false)


## Quieto unos segundos; al terminar vuelven la fe y los ángeles.
func start_prayer() -> bool:
	if kids or state != "run" or pray < 1.0 or jump_t > 0.0:
		return false
	pray = 0.0
	praying = PRAY_TIME
	_emit("pray")
	return true


func start_praise() -> bool:
	if kids or state != "run" or praise < 1.0:
		return false
	praise = 0.0
	stun = PRAISE_TIME
	_emit("praise")
	return true


func jump() -> bool:
	if kids or state != "run" or jump_t > 0.0 or praying > 0.0:
		return false
	jump_t = JUMP_TIME
	_emit("jump")
	return true


## 0 en el suelo, 1 en lo más alto.
func height() -> float:
	return sin(PI * (1.0 - jump_t / JUMP_TIME)) if jump_t > 0.0 else 0.0


func tap_bind() -> void:
	if state != "bind" or level.get("finish", "") == "hold":
		return
	bind_progress += 0.2 if kids else 0.085
	_emit("bind_tap")
	if bind_progress >= 1.0:
		bind_progress = 1.0
		_win()


func _win() -> void:
	state = "won"
	cast_out += 1
	if level.get("captive", false):
		healed += 1
	_emit("won")


static func gate_is_good(op: Array) -> bool:
	return op[1] >= 1.0 if op[0] == "mul" else op[1] > 0.0


func _emit(k: String, data := {}) -> void:
	data["k"] = k
	events.append(data)


func _spawn() -> void:
	var list: Array = level.events
	while _next < list.size() and list[_next].t <= clock:
		var e: Dictionary = list[_next]
		_next += 1
		match e.k:
			"wave":
				_wave(ceili(e.n * (0.55 if kids else 1.2)), e.x, e.w, SPAWN_Z)
			"gate":
				gates.append({"z": SPAWN_Z, "l": e.l.duplicate(), "r": e.r.duplicate(), "lc": 0.0, "rc": 0.0,
					"l0": e.l[1], "r0": e.r[1]})
			"brute":
				_wave(int(ceil(e.n * 0.55)) if kids else e.n, e.x, e.w, SPAWN_Z, BRUTE_SIZE)
			"giant":
				giants.append({"x": e.x, "z": SPAWN_Z, "hp": e.hp * _ease(), "max": e.hp * _ease(), "name": e.name, "push": 0.0, "orb": 2.0, "hit": 0.0})
				_emit("giant", {"name": e.name})
			"armor":
				pickups.append({"x": e.x, "z": SPAWN_Z, "piece": e.p})
			"person":
				people.append({"x": e.x, "z": SPAWN_Z, "healed": false, "name": e.get("call", e.get("name", "")),
					"done": e.get("done", ""), "say": e.get("say", "j_fe"), "call": e.has("call"), "ask": e.get("ask", {})})
			"prophet":
				people.append({"x": e.x, "z": SPAWN_Z, "healed": false, "name": Levels.PROPHETS[e.who].name, "call": true, "prophet": e.who, "ask": {}})
			"swell": # en Niños el paso es mucho más ancho
				swells.append({"z": SPAWN_Z, "x": e.x, "w": 2.1 if kids else e.w})
				_emit("swell")
			"crest": # de lado a lado: se salta; en Niños no hay salto y se abre un paso
				if kids:
					swells.append({"z": SPAWN_Z, "x": e.x, "w": 2.1})
				else:
					rings.append(SPAWN_Z)
				_emit("crest")
			"sink":
				disciples.erase("Pedro")
				for i in range(people.size() - 1, -1, -1):
					if people[i].name == "Pedro":
						people.remove_at(i)
				people.append({"x": e.x, "z": -34.0, "healed": false, "name": "Pedro", "call": true, "sink": 0.0, "ask": {}})
				_emit("sink")
			"boss":
				var b: Dictionary = level.boss
				boss = {"x": 0.0, "z": SPAWN_Z, "hp": b.hp * _ease(), "max": b.hp * _ease(), "ring": 4.0, "t": 0.0, "orb": b.orb_every, "add": 5.0, "hit": 0.0, "here": false}
				_emit("boss")


func _ease() -> float:
	return 0.4 if kids else 1.3


## En una pelea larga con pocos ángeles llega ayuda: ninguna pelea queda sin salida.
func _send_help(dt: float) -> void:
	if giants.is_empty() and not boss.get("here", false):
		_help = 0.0
		return
	_help += dt
	if _help >= HELP_EVERY and angels < HELP_BELOW:
		_help = 0.0
		var side := _rng.randf() < 0.5
		gates.append({"z": SPAWN_Z * 0.6, "l": ["add", 12 if side else 4], "r": ["add", 4 if side else 12], "lc": 0.0, "rc": 0.0,
			"l0": 12 if side else 4, "r0": 4 if side else 12})


func _wave(n: int, cx: float, w: float, z: float, size := 1.0) -> void:
	var per_row := maxi(1, int(w * 2.0 / (0.62 * size)))
	for i in n:
		if ex.size() >= MAX_ENEMIES:
			return
		var row := i / per_row
		var col := i % per_row
		var x := cx - w + (col + 0.5) * (2.0 * w / per_row) + _rng.randf_range(-0.16, 0.16)
		ex.append(clampf(x, -HALF_W + 0.3, HALF_W - 0.3))
		ez.append(z - row * 0.72 * size + _rng.randf_range(-0.2, 0.2))
		ehp.append(ENEMY_HP if size == 1.0 else BRUTE_HP)
		esize.append(size)
		ephase.append(_rng.randf())


func _move_gates(dt: float) -> void:
	for i in range(gates.size() - 1, -1, -1):
		var g := gates[i]
		g.z += SCROLL * dt
		if g.z >= 0.0:
			var op: Array = g.l if player_x < 0.0 else g.r
			_apply_gate(op)
			gates.remove_at(i)


func _apply_gate(op: Array) -> void:
	var before := angels
	match op[0]:
		"add":
			_add_angels(int(op[1]))
		"mul":
			_add_angels(int(round(angels * op[1])) - angels)
		"pow":
			power += op[1]
	_emit("gate", {"op": op, "good": gate_is_good(op), "delta": angels - before})


func _add_angels(n: int) -> void:
	angels = clampi(angels + n, 0, MAX_ANGELS)


func _move_people(dt: float) -> void:
	for i in range(people.size() - 1, -1, -1):
		var p := people[i]
		p.z += SCROLL * dt
		if p.has("sink"):
			p.sink = minf(1.0, p.sink + dt / SINK_TIME)
			if absf(p.z) < 1.6 and absf(p.x - player_x) < (2.5 if kids else 1.7):
				people.remove_at(i)
				_asking = p
				state = "rescue"
				bind_progress = 0.0
				orbs.clear()
				_emit("rescue")
				return
			if p.z > 4.0: # no se le abandona: vuelve a pedir ayuda
				p.z = -30.0
				p.sink = 0.3
				faith -= 4.0 if kids else 12.0
				_emit("sink")
			continue
		if absf(p.z) < 1.4 and absf(p.x - player_x) < (2.5 if kids else 2.0 if p.get("call", false) else 1.5):
			people.remove_at(i)
			if not p.get("ask", {}).is_empty():
				_asking = p
				_ask(p.ask)
				return
			_heal(p)
		elif p.z > 4.0:
			if p.get("call", false):
				p.z = -30.0 # un discípulo no se pierde: vuelve a aparecer
			else:
				people.remove_at(i)


func _ask(q: Dictionary) -> void:
	question = q
	state = "quiz"
	orbs.clear()
	rings.clear()
	_emit("quiz")


func _heal(p: Dictionary) -> void:
	faith = minf(100.0, faith + 20.0)
	if p.has("prophet"):
		prophets.append(p.prophet)
		if p.prophet == "elias":
			fire = 0.9 if kids else 1.0 # en Niños sale solo: que acabe antes la escena
		elif p.prophet == "jonas":
			fish = 0.9 if kids else 1.0
		else:
			lions = 0.9 if kids else 1.0
		_add_angels(3)
		_emit("prophet", {"x": p.x, "z": p.z, "who": p.prophet})
	elif p.get("call", false):
		disciples.append(p.name)
		_add_angels(2)
		net = 1.0
		_emit("call", {"x": p.x, "z": p.z, "name": p.name})
	else:
		healed += 1
		_add_angels(3)
		_emit("heal", {"x": p.x, "z": p.z, "name": p.get("done", ""), "say": p.get("say", "j_fe")})


func _move_pickups(dt: float) -> void:
	for i in range(pickups.size() - 1, -1, -1):
		var p := pickups[i]
		p.z += SCROLL * dt
		if absf(p.z) < 1.2 and absf(p.x - player_x) < (2.5 if kids else 1.5):
			pickups.remove_at(i)
			if not has(p.piece):
				armor.append(p.piece)
			if p.piece == "escudo":
				shield = 1.0
			faith = minf(100.0, faith + 10.0)
			_emit("armor", {"piece": p.piece, "full": armor.size() == ARMOR.size()})
		elif p.z > 4.0:
			pickups.remove_at(i)


func _hit_giant(i: int, d: float) -> void:
	var g := giants[i]
	g.hit = 1.0
	g.hp -= d * (2.0 if g.get("tired", 0.0) > 0.0 else 1.0)
	if g.hp <= 0.0:
		giants.remove_at(i)
		cast_out += 1
		_add_angels(8)
		_emit("giant_down", {"x": g.x, "z": g.z, "name": g.name})


func _move_giants(dt: float) -> void:
	for g in giants:
		if g.z > -24.0 and not g.get("here", false):
			g.here = true
			_emit("giant_here", {"x": g.x, "z": g.z, "name": g.name})
		g.hit = maxf(0.0, g.hit - dt * 5.0)
		if g.push > 0.0: # retrocede después de golpear
			g.push -= dt
			g.z -= 11.0 * dt
			continue
		if g.get("tired", 0.0) > 0.0:
			g.tired -= dt
			if g.tired <= 0.0:
				g.push = 0.7
			continue
		if g.get("wind", 0.0) > 0.0: # el círculo ya está marcado: hay tiempo de salir
			g.wind -= dt
			if g.wind <= 0.0:
				_slam(g)
			continue
		g.z += (GIANT_SPEED if g.z > -24.0 else GIANT_SPEED * 2.5) * dt
		if g.hp < g.max * 0.5 and not g.get("spoken", false) and g.z > -20.0 and _word_cool <= 0.0:
			g.spoken = true
			_say_word(Levels.GIANT_WORDS[_giant_words % Levels.GIANT_WORDS.size()])
			_giant_words += 1
		if g.z > -20.0:
			g.x = move_toward(g.x, player_x, 1.1 * dt)
		g.orb -= dt
		if g.orb <= 0.0 and g.z > -26.0 and g.z < -7.0:
			g.orb = 2.8
			orbs.append({"x": player_x, "z0": g.z, "x0": g.x, "t": 0.0, "fire": true})
			_emit("orb")
		if g.z >= GIANT_STOP:
			g.wind = WINDUP * (1.6 if kids else 1.0)
			g.tx = player_x
			_emit("windup", {"x": g.tx})


func _slam(g: Dictionary) -> void:
	var hit: bool = absf(g.tx - player_x) < GIANT_REACH
	var before := angels
	var sword := has("espada")
	if hit:
		_hurt(11 if sword else 18, 24.0 if sword else 38.0) # la espada desvía parte del golpe
		g.push = 1.0
		if sword: # y quien choca con la espada sale herido
			g.hit = 1.0
			g.hp = maxf(1.0, g.hp - g.max * 0.08)
	else:
		g.tired = TIRED
	_emit("slam", {"x": g.tx, "hit": hit, "lost": before - angels, "sword": sword})


func _say_word(id: String) -> void:
	word = id
	_word_t = WORD_DELAY
	_word_cool = WORD_GAP
	guard = maxf(guard, 1.0) # mientras habla nada lo toca
	_emit("word", {"id": id})


func _step_word(dt: float) -> void:
	_word_cool = maxf(0.0, _word_cool - dt)
	if word != "":
		_word_t -= dt
		if _word_t <= 0.0:
			var id := word
			word = ""
			_word_power(id)
		return
	if boss.get("here", false):
		if _boss_words < Levels.BOSS_AT.size() and boss.hp <= boss.max * Levels.BOSS_AT[_boss_words]:
			_boss_words += 1
			_say_word(level.get("boss_words", ["p_potestad", "p_rodilla", "p_abismo"])[_boss_words - 1])
	elif giants.is_empty() and _word_cool <= 0.0:
		var near := 0
		for z in ez:
			if z > -24.0 and z < -5.0:
				near += 1
		if near >= 70:
			_say_word(Levels.CROWD_WORDS[_crowd_words % Levels.CROWD_WORDS.size()])
			_crowd_words += 1


func _word_power(id: String) -> void:
	var power_kind: String = Levels.WORDS[id].power
	var fx := {"id": id, "power": power_kind, "x": player_x, "z": 0.0}
	match power_kind:
		"fall":
			var share := 0.8 if kids else 0.55
			for i in range(ex.size() - 1, -1, -1):
				if ez[i] > -26.0 and esize[i] == 1.0 and _rng.randf() < share:
					cast_out += 1
					_emit("pop", {"x": ex[i], "z": ez[i], "bad": false})
					_remove_enemy(i)
		"guard":
			guard = GUARD_TIME
		"light":
			faith = minf(100.0, faith + 25.0)
			_add_angels(10)
		"beam":
			orbs.clear()
			rings.clear()
			if boss.get("here", false):
				fx.x = boss.x
				fx.z = boss.z
				stun = maxf(stun, 1.5)
	_emit("word_fx", fx)
	if power_kind == "beam" and boss.get("here", false):
		_hit_boss(boss.max * 0.06)


func _cut(d: float) -> float:
	return d * (5.0 + angels) * 0.2 * power


## Tajos de la Espada del Espíritu: atraviesan todo lo que tocan, una sola vez.
func _move_slashes(dt: float) -> void:
	if has("espada"):
		_slash -= dt
		if _slash <= 0.0:
			_slash = SLASH_EVERY
			slashes.append({"x": player_x, "z": -1.0})
			_emit("slash")
	for i in range(slashes.size() - 1, -1, -1):
		var s := slashes[i]
		var z0: float = s.z
		s.z -= SLASH_SPEED * dt
		for e in range(ex.size() - 1, -1, -1):
			if ez[e] <= z0 + ENEMY_SPEED * dt and ez[e] > s.z and absf(ex[e] - s.x) < SLASH_W + esize[e] * 0.2:
				ehp[e] -= 1.0 + _cut(0.5)
				if ehp[e] <= 0.0:
					cast_out += 1
					_emit("pop", {"x": ex[e], "z": ez[e], "bad": false})
					_remove_enemy(e)
		for k in range(giants.size() - 1, -1, -1):
			if giants[k].z <= z0 + GIANT_SPEED * dt and giants[k].z > s.z and absf(giants[k].x - s.x) < SLASH_W + 0.9:
				_hit_giant(k, _cut(2.0))
		if not boss.is_empty() and boss.z <= z0 and boss.z > s.z and absf(boss.x - s.x) < SLASH_W + boss_w() - 0.3:
			_hit_boss(_cut(2.0))
			if state != "run":
				return # _hit_boss ya vació los tajos o abrió una pregunta
		if s.z < -SHOT_RANGE:
			slashes.remove_at(i)


func _hurt(cost_angels: int, cost_faith: float) -> void:
	if guard > 0.0:
		_emit("guarded")
		return
	if cost_angels >= 5 and has("escudo") and shield >= 1.0:
		shield = 0.0
		_emit("block")
		return
	if kids:
		cost_angels = ceili(cost_angels * 0.5)
		cost_faith *= 0.4
	else:
		cost_angels = ceili(cost_angels * level.get("hard", 1.0))
		cost_faith *= level.get("hard", 1.0)
	if has("cinto"): # lo que no llega a un ángel entero se acumula
		_debt += cost_angels * 0.6
		cost_angels = int(_debt + 0.001)
		_debt -= cost_angels
	if has("coraza"):
		cost_faith *= 0.5
	if angels >= cost_angels:
		angels -= cost_angels
	else:
		angels = 0
		faith -= cost_faith
	_emit("hurt")


func _remove_enemy(i: int) -> void:
	var last := ex.size() - 1
	ex[i] = ex[last]
	ez[i] = ez[last]
	ehp[i] = ehp[last]
	ephase[i] = ephase[last]
	esize[i] = esize[last]
	ex.resize(last)
	ez.resize(last)
	ehp.resize(last)
	ephase.resize(last)
	esize.resize(last)


func _move_enemies(dt: float) -> void:
	var r := radius() * 0.75 + 0.3
	for i in range(ex.size() - 1, -1, -1):
		var z := ez[i] + ENEMY_SPEED * dt
		ez[i] = z
		if z > -16.0:
			ex[i] = move_toward(ex[i], player_x, 0.9 * dt)
		if z > -0.7 and z < 1.6 and absf(ex[i] - player_x) < r + (esize[i] - 1.0) * 0.3:
			var big := esize[i] > 1.0
			_emit("pop", {"x": ex[i], "z": z, "bad": true})
			_remove_enemy(i)
			_hurt(5 if big else 1, 14.0 if big else 4.0)
		elif z > 3.0:
			_remove_enemy(i)
			faith -= 0.6


func _fire(dt: float) -> void:
	_volley -= dt
	if _volley > 0.0:
		return
	_volley += VOLLEY
	var lanes := clampi(2 + angels / 5, 2, 9)
	var dmg := (5.0 + angels) * 0.2 * power / lanes
	var r := radius()
	for i in lanes:
		if sx.size() >= MAX_SHOTS:
			return
		var f := (i + 0.5) / lanes * 2.0 - 1.0
		sx.append(clampf(player_x + f * r, -HALF_W, HALF_W))
		sz.append(-0.8 - (1.0 - absf(f)) * 0.7)
		sd.append(dmg)


func _build_grid() -> void:
	_head.fill(-1)
	_link.resize(ex.size())
	for i in ex.size():
		var c := clampi(int((ex[i] + 5.4) / CELL_W), 0, COLS - 1)
		var r := int(-ez[i])
		if r < 0 or r >= ROWS:
			continue
		var k := r * COLS + c
		_link[i] = _head[k]
		_head[k] = i


func _move_shots(dt: float) -> void:
	_build_grid()
	var dead: Array[int] = []
	var dz := SHOT_SPEED * dt
	for i in range(sx.size() - 1, -1, -1):
		var x := sx[i]
		var z0 := sz[i]
		var z1 := z0 - dz
		var d := sd[i]
		for g in gates:
			if g.z <= z0 and g.z > z1:
				_charge(g, x < 0.0, d)
		var c := clampi(int((x + 5.4) / CELL_W), 0, COLS - 1)
		var row0 := maxi(0, int(-z0))
		var row1 := mini(ROWS - 1, int(-z1) + 1)
		for row in range(row0, row1 + 1):
			if d <= 0.0:
				break
			for cc in range(maxi(0, c - 1), mini(COLS - 1, c + 1) + 1):
				var e := _head[row * COLS + cc]
				while e != -1 and d > 0.0:
					if ehp[e] > 0.0 and absf(ex[e] - x) < 0.5 * esize[e] and ez[e] <= z0 + 0.5 and ez[e] >= z1 - 0.4:
						var take := minf(d, ehp[e])
						ehp[e] -= take
						d -= take
						if ehp[e] <= 0.0001:
							ehp[e] = 0.0
							dead.append(e)
					e = _link[e]
		for k in range(giants.size() - 1, -1, -1):
			if d > 0.0 and z1 <= giants[k].z + 0.6 and z0 > giants[k].z - 1.0 and absf(x - giants[k].x) < 1.3:
				_hit_giant(k, d)
				d = 0.0
		if d > 0.0 and not boss.is_empty() and z1 <= boss.z + 0.8 and absf(x - boss.x) < boss_w():
			_hit_boss(d)
			if state == "bind":
				return # _hit_boss ya vació todo
			d = 0.0
		if d <= 0.0 or z1 < -SHOT_RANGE:
			var last := sx.size() - 1
			sx[i] = sx[last]
			sz[i] = sz[last]
			sd[i] = sd[last]
			sx.resize(last)
			sz.resize(last)
			sd.resize(last)
		else:
			sz[i] = z1
			sd[i] = d
	dead.sort()
	dead.reverse()
	for e in dead:
		cast_out += 1
		_emit("pop", {"x": ex[e], "z": ez[e], "bad": false})
		_remove_enemy(e)


## La luz que cruza una puerta de Oración o Temor le va sumando, hasta +10.
func _charge(g: Dictionary, left: bool, d: float) -> void:
	var op: Array = g.l if left else g.r
	if op[0] != "add":
		return
	var ck := "lc" if left else "rc"
	var base: int = g.l0 if left else g.r0
	g[ck] += d
	op[1] = base + mini(10, int(g[ck] / 4.0))


func _hit_boss(d: float) -> void:
	if not boss.here:
		return
	boss.hit = 1.0
	boss.hp -= d
	if quiz_index < level.quiz.size():
		var gate_hp: float = boss.max * level.quiz[quiz_index].at
		if boss.hp <= gate_hp:
			boss.hp = gate_hp
			if state == "run":
				_ask(level.quiz[quiz_index])
			return
	if level.boss.get("split", false) and not boss.has("split") and boss.hp <= boss.max * SPLIT_FROM:
		boss.split = true
		boss.lane = 0 if player_x > 0.0 else 3
		boss.lane_t = 4.0
		orbs.clear()
		_emit("split")
	if boss.hp <= 0.0 and state == "run":
		boss.hp = 0.0
		state = "bind"
		orbs.clear()
		rings.clear()
		slashes.clear()
		beasts.clear()
		swells.clear()
		fish_t = 0.0
		_fire_t = 0.0
		for i in ex.size():
			_emit("pop", {"x": ex[i], "z": ez[i], "bad": false})
		cast_out += ex.size()
		for a in [ex, ez, ehp, ephase, esize, sx, sz, sd]:
			a.clear()
		_emit("bind")


func _move_boss(dt: float) -> void:
	if boss.is_empty() or state != "run":
		return
	boss.hit = maxf(0.0, boss.hit - dt * 5.0)
	if not boss.here:
		boss.z += SCROLL * 2.2 * dt
		if boss.z >= BOSS_Z:
			boss.z = BOSS_Z
			boss.here = true
			_emit("boss_here")
		return
	boss.t += dt
	if boss.get("split", false):
		_step_split(dt)
	else:
		boss.x = lerpf(boss.x, sin(boss.t * 0.8) * 2.3, 1.0 - exp(-8.0 * dt))
	if level.boss.has("swell_every"):
		boss.swell = boss.get("swell", 3.0) - dt
		if boss.swell <= 0.0 and rings.is_empty(): # nunca las dos olas a la vez
			boss.swell = level.boss.swell_every * (1.6 if kids else 1.0)
			swells.append({"z": BOSS_Z - 3.0, "x": clampf(player_x + (3.2 if player_x < 0.0 else -3.2), -2.8, 2.8), "w": 2.1 if kids else 1.25})
			_emit("swell")
	boss.orb -= dt
	if boss.orb <= 0.0:
		boss.orb = level.boss.orb_every
		orbs.append({"x": player_x, "z0": BOSS_Z, "x0": boss.x, "t": 0.0})
		if level.boss.get("orbs", 1) > 1: # el segundo cierra un lado: hay que elegir por dónde salir
			var side := -1.0 if player_x > 0.6 or (player_x > -0.6 and _rng.randf() < 0.5) else 1.0
			orbs.append({"x": player_x + side * 2.6, "z0": BOSS_Z, "x0": boss.x, "t": 0.0})
		_emit("orb")
	boss.add -= dt
	if boss.add <= 0.0:
		boss.add = 6.0
		_wave(level.boss.minions / (2 if kids else 1), boss.x, 1.6, BOSS_Z - 1.0)
	if not kids:
		boss.ring = boss.get("ring", RING_EVERY) - dt
		if boss.ring <= 0.0 and swells.is_empty():
			boss.ring = RING_EVERY
			rings.append(BOSS_Z)
			_emit("ring")


## Ondas que barren todo el ancho: solo se evitan saltando.
func _move_rings(dt: float) -> void:
	if state != "run":
		return
	for i in range(rings.size() - 1, -1, -1):
		rings[i] += RING_SPEED * dt
		if rings[i] >= 0.0 and dt > 0.0:
			rings.remove_at(i)
			var hit := height() < 0.3
			_emit("ring_hit", {"hit": hit})
			if hit:
				if level.get("boat", false):
					_flood(0.25)
				_hurt(10, 22.0)


func _move_orbs(dt: float) -> void:
	if state != "run":
		return
	for i in range(orbs.size() - 1, -1, -1):
		var o := orbs[i]
		o.t += dt / (2.2 if kids else 1.5)
		if o.t >= 1.0:
			var hit := absf(o.x - player_x) < (0.9 if has("calzado") or kids else 1.25)
			_emit("orb_hit", {"x": o.x, "hit": hit})
			if hit:
				_hurt(6, 18.0)
			orbs.remove_at(i)
