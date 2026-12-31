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
const BOSS_Z := -14.0
const CELL_W := 0.6
const COLS := 18
const ROWS := 64

var level: Dictionary
var state := "run" ## run, quiz, bind, won, lost
var time := 0.0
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

var _next := 0
var _asking := {} ## el enfermo que habló
var _volley := 0.0
var _rng := RandomNumberGenerator.new()
var _head := PackedInt32Array()
var _link := PackedInt32Array()


func _init(level_data: Dictionary, rng_seed := 7) -> void:
	level = level_data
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
	if state == "bind":
		bind_progress = maxf(0.0, bind_progress - 0.16 * dt)
		return
	if state != "run":
		return
	time += dt
	player_x = lerpf(player_x, target_x, 1.0 - exp(-16.0 * dt))
	if not disciples.is_empty():
		net = minf(1.0, net + dt / (NET_CHARGE * (1.0 - 0.125 * disciples.size() + 0.125)))
	_spawn()
	_move_gates(dt)
	_move_people(dt)
	_move_enemies(dt)
	_fire(dt)
	_move_shots(dt)
	_move_boss(dt)
	if state == "run" and faith <= 0.0:
		faith = 0.0
		state = "lost"
		_emit("lost")


func answer(correct: bool) -> void:
	if state != "quiz":
		return
	if not correct:
		faith -= question.cost
		_emit("quiz_bad")
		if faith <= 0.0:
			faith = 0.0
			state = "lost"
			_emit("lost")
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
	if not boss.is_empty() and boss.here and absf(boss.x - player_x) < width + 1.0:
		_hit_boss(boss.max * 0.05)
	return true


func tap_bind() -> void:
	if state != "bind":
		return
	bind_progress += 0.085
	_emit("bind_tap")
	if bind_progress >= 1.0:
		bind_progress = 1.0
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
	while _next < list.size() and list[_next].t <= time:
		var e: Dictionary = list[_next]
		_next += 1
		match e.k:
			"wave":
				_wave(e.n, e.x, e.w, SPAWN_Z)
			"gate":
				gates.append({"z": SPAWN_Z, "l": e.l.duplicate(), "r": e.r.duplicate(), "lc": 0.0, "rc": 0.0,
					"l0": e.l[1], "r0": e.r[1]})
			"brute":
				_wave(e.n, e.x, e.w, SPAWN_Z, BRUTE_SIZE)
			"person":
				people.append({"x": e.x, "z": SPAWN_Z, "healed": false, "name": e.get("call", e.get("name", "")),
					"done": e.get("done", ""), "call": e.has("call"), "ask": e.get("ask", {})})
			"boss":
				var b: Dictionary = level.boss
				boss = {"x": 0.0, "z": SPAWN_Z, "hp": b.hp, "max": b.hp, "t": 0.0, "orb": b.orb_every, "add": 5.0, "hit": 0.0, "here": false}
				_emit("boss")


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
		if absf(p.z) < 1.4 and absf(p.x - player_x) < (2.0 if p.get("call", false) else 1.5):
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
	_emit("quiz")


func _heal(p: Dictionary) -> void:
	faith = minf(100.0, faith + 20.0)
	if p.get("call", false):
		disciples.append(p.name)
		_add_angels(2)
		net = 1.0
		_emit("call", {"x": p.x, "z": p.z, "name": p.name})
	else:
		healed += 1
		_add_angels(3)
		_emit("heal", {"x": p.x, "z": p.z, "name": p.get("done", "")})


func _hurt(cost_angels: int, cost_faith: float) -> void:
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
		if d > 0.0 and not boss.is_empty() and z1 <= boss.z + 0.8 and absf(x - boss.x) < 1.5:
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
	if boss.hp <= 0.0 and state == "run":
		boss.hp = 0.0
		state = "bind"
		orbs.clear()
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
	boss.x = sin(boss.t * 0.8) * 2.3
	boss.orb -= dt
	if boss.orb <= 0.0:
		boss.orb = level.boss.orb_every
		orbs.append({"x": player_x, "z": BOSS_Z, "x0": boss.x, "t": 0.0})
		if level.boss.get("orbs", 1) > 1: # el segundo cierra un lado: hay que elegir por dónde salir
			var side := -1.0 if player_x > 0.6 or (player_x > -0.6 and _rng.randf() < 0.5) else 1.0
			orbs.append({"x": player_x + side * 2.6, "z": BOSS_Z, "x0": boss.x, "t": 0.0})
		_emit("orb")
	boss.add -= dt
	if boss.add <= 0.0:
		boss.add = 6.0
		_wave(level.boss.minions, boss.x, 1.6, BOSS_Z - 1.0)
	for i in range(orbs.size() - 1, -1, -1):
		var o := orbs[i]
		o.t += dt / 1.5
		if o.t >= 1.0:
			var hit := absf(o.x - player_x) < 1.25
			_emit("orb_hit", {"x": o.x, "hit": hit})
			if hit:
				_hurt(6, 18.0)
			orbs.remove_at(i)
