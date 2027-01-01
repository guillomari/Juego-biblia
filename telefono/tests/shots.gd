extends SceneTree
## Juega solo en la app real y guarda capturas.
## xvfb-run godot --path telefono --fixed-fps 30 -s tests/shots.gd -- <nivel 0-8> <carpeta>
## Con --write-movie y un tercer argumento "video" graba la partida completa.

const Bot := preload("res://tests/bot.gd")

var main: Node
var out := ""
var lvl := 0
var n := 0
var end_at := -1
var shots := {}
var pending := ""
var wait := 0
var video := false


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	lvl = int(a[0])
	out = a[1]
	video = a.has("video")
	RenderingServer.render_loop_enabled = video
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)


func snap(id: String) -> void:
	if not shots.has(id) and pending == "":
		shots[id] = true
		pending = id
		wait = 4
		RenderingServer.render_loop_enabled = true


## Solo dibuja alrededor de cada captura (exige --fixed-fps): sin GPU, dibujar todo tarda minutos.
func _flush() -> void:
	if pending != "":
		wait -= 1
		if wait <= 0:
			root.get_texture().get_image().save_png("%s/n%d_%s.png" % [out, lvl + 1, pending])
			pending = ""
			RenderingServer.render_loop_enabled = video


func _process(_dt: float) -> bool:
	n += 1
	_flush()
	var s: Sim = main.sim
	if n == 24 and lvl == 0:
		snap("00_titulo")
	elif n == 32:
		main._kids = OS.get_cmdline_user_args().has("ninos")
		main.show_intro(lvl)
	elif n == 48:
		snap("01_intro")
	elif n == 55:
		main.start_play()
		if OS.get_cmdline_user_args().has("ligero"):
			main.world.set_light(true)
	if n < 60:
		return false
	var cine: String = main.world._cine.get("k", "")
	if main.screen == "play":
		if s.state == "quiz":
			if main._panel and main._panel.modulate.a > 0.95:
				if shots.has("w_pregunta%d" % (s.quiz_index * 10 + s.healed)) and pending == "":
					main._answer(true)
				else:
					snap("w_pregunta%d" % (s.quiz_index * 10 + s.healed))
		elif cine == "" and (not s.state in ["bind", "rescue"] or n % 5 == 0):
			Bot.act(s)
			if s.state == "bind" and s.level.get("finish", "") == "hold":
				main._fingers = {0: Vector2.ZERO} if s.holding else {} # la app lee el dedo
		for t in [5, 11, 18, 24, 34, 44]:
			if s.time > t and s.state == "run" and s.boss.is_empty() and cine == "":
				snap("t%02d" % t)
		if cine == "heal" and main.world._cine.t > 1.0:
			snap("heal%d_%d" % [s.healed, s.disciples.size()])
		if main.world._net_t > 0.25 and main.world._net_t < 0.6 and cine == "":
			snap("red")
		if cine == "armor" and main.world._cine.t > 1.1:
			snap("armadura%d" % s.armor.size())
		if cine == "giant" and main.world._cine.t > 1.1:
			snap("gigante%d" % s.giants[0].max)
		if cine == "" and s.state == "run" and not s.giants.is_empty() and s.giants[0].z > -6.0 and s.giants[0].push <= 0.0:
			snap("golpe%d" % s.giants[0].max)
		if cine == "" and s.pickups.size() > 0 and s.pickups[0].z > -9.0 and s.state == "run":
			snap("pieza%d" % s.armor.size())
		if s.boss.get("here", false) and cine == "" and s.state == "run" and s.boss.t > 4.0:
			snap("pelea")
		if cine == "word" and main.world._cine.t > 1.2:
			snap("palabra_" + s.word)
		if main.world._beam_t > 0.15 and main.world._beam_t < 0.5 and cine == "":
			snap("rayo")
		if s.guard > 2.0 and cine == "":
			snap("guarda")
		if not s.beasts.is_empty() and s.beasts[0].z < -4.0 and s.beasts[0].z > -6.0:
			snap("leones")
		if s._fire_t > 0.1 and s._fire_t < 0.3:
			snap("fuego")
		if s.coins.size() > 3 and s.coins[0].z > -8.0 and s.coins[0].z < -4.0:
			snap("ayunos")
		for pr in s.people:
			if pr.has("prophet") and pr.z > -6.0:
				snap("profeta_" + pr.prophet)
		if not s.swells.is_empty() and s.swells[0].z > -11.0 and cine == "":
			snap("paso")
		if s.water > 0.3 and cine == "":
			snap("agua")
		if s.fish_t > 0.3 and s.fish_t < 0.6:
			snap("pez")
		for pr in s.people:
			if pr.has("sink") and pr.z > -7.0:
				snap("hundido")
		if s.state == "rescue" and s.bind_progress > 0.4:
			snap("rescate")
		if s.boss.get("split", false) and s.boss.lane_t < 2.0 and cine == "":
			snap("legion")
		if s.state == "won" and main.world._boss_leave > 2.3:
			snap("manada")
		if s.jump_t > 0.3 and s.jump_t < 0.5:
			snap("salto")
		if cine == "" and not s.giants.is_empty() and s.giants[0].get("wind", 0.0) > 0.0 and s.giants[0].wind < 0.6:
			snap("aviso")
		if s.rings.size() > 0 and s.rings[0] > -5.0:
			snap("onda")
		if s.praying > 0.0 and s.praying < 1.2:
			snap("orar")
		if main.world._shield_t < 0.4:
			snap("escudo")
		if cine == "boss" and main.world._cine.t > 1.8:
			snap("u_jefe")
		if cine == "" and not s.orbs.is_empty() and s.orbs[0].t > 0.5:
			snap("v_orbe")
		if s.state == "bind" and s.bind_progress > 0.55:
			snap("x_atar")
	elif main.screen == "panel" and end_at < 0:
		end_at = n + 60
	if n == end_at - 8:
		snap("y_" + s.state)
	if n == end_at:
		print("nivel %d: %s, %d capturas" % [lvl + 1, s.state, shots.size()])
		quit(0 if s.state == "won" else 1)
	if n > 9000:
		print("no terminó")
		quit(1)
	return false
