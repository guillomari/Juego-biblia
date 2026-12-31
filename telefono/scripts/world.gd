class_name World
extends Node3D
## Dibuja lo que dice Sim. No decide reglas.

const THEMES := {
	"day": {"sky": Color(0.93, 0.74, 0.52), "top": Color(0.36, 0.58, 0.82), "sun": Color(1.0, 0.9, 0.72), "sun_e": 1.05, "amb": Color(0.72, 0.68, 0.72), "amb_e": 0.42,
		"sand": Color(0.76, 0.53, 0.32), "shade": Color(0.47, 0.28, 0.17), "rock": Color(0.66, 0.37, 0.22), "dir": Vector3(-52, 38, 0)},
	"dusk": {"sky": Color(0.86, 0.4, 0.27), "top": Color(0.25, 0.16, 0.38), "sun": Color(1.0, 0.6, 0.36), "sun_e": 1.15, "amb": Color(0.55, 0.42, 0.62), "amb_e": 0.5,
		"sand": Color(0.78, 0.47, 0.32), "shade": Color(0.38, 0.2, 0.22), "rock": Color(0.56, 0.28, 0.23), "dir": Vector3(-32, -48, 0)},
	"night": {"sky": Color(0.14, 0.17, 0.33), "top": Color(0.02, 0.03, 0.09), "sun": Color(0.62, 0.74, 1.0), "sun_e": 0.95, "amb": Color(0.36, 0.42, 0.72), "amb_e": 0.6,
		"sand": Color(0.44, 0.41, 0.45), "shade": Color(0.19, 0.17, 0.24), "rock": Color(0.31, 0.28, 0.35), "dir": Vector3(-48, 28, 0)},
}
const GOOD := Color(1.0, 0.76, 0.25)
const POWER := Color(0.35, 0.75, 1.0)
const BAD := Color(0.75, 0.12, 0.3)
const GATE_NAMES := {"add+": "Oración", "add-": "Temor", "mul+": "Palabra", "mul-": "Duda", "pow+": "Ayuno"}
const PUFFS := 220

var sim: Sim
var zoom := 0.0 ## 0 lejos, 1 cerca
var slow := 1.0 ## velocidad de las reglas que pide la cámara

var cam := Camera3D.new()
var _env := Environment.new()
var _sky_mat := ProceduralSkyMaterial.new()
var _sun := DirectionalLight3D.new()
var _ground_mat := ShaderMaterial.new()
var _rock_mat := StandardMaterial3D.new()
var _rocks: Array[Dictionary] = []
var _scroll := 0.0
var _jesus := MeshInstance3D.new()
var _jesus_mat: ShaderMaterial
var _halo: MeshInstance3D
var _ring: MeshInstance3D
var _boss := MeshInstance3D.new()
var _boss_mats: Array[ShaderMaterial] = []
var _boss_meshes: Array[ArrayMesh] = []
var _chains: Array[MeshInstance3D] = []
var _demons: MultiMesh
var _angels: MultiMesh
var _shots: MultiMesh
var _blobs: MultiMesh
var _glows: MultiMesh
var _people: Array[MultiMesh] = []
var _angel_pos := PackedVector2Array()
var _followers: Array[Vector3] = []
var _gate_nodes: Array[Node3D] = []
var _orb_nodes: Array[Node3D] = []
var _puffs: Array[Dictionary] = []
var _cine := {}
var _eye := Vector3(0, 11, 10)
var _look := Vector3(0, 0, -6)
var _shake := 0.0
var _clock := 0.0
var _boss_leave := 0.0
var _label_font: Font = preload("res://fonts/cinzel-700.woff2")


func _ready() -> void:
	var we := WorldEnvironment.new()
	var sky := Sky.new()
	sky.sky_material = _sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.fog_enabled = true
	_env.fog_mode = Environment.FOG_MODE_DEPTH
	_env.fog_depth_begin = 30.0
	_env.fog_depth_end = 72.0
	_env.fog_sky_affect = 0.0
	_env.glow_enabled = true
	_env.glow_intensity = 0.4
	_env.glow_bloom = 0.0
	_env.glow_hdr_threshold = 1.0
	we.environment = _env
	add_child(we)
	_sun.shadow_enabled = true
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_sun.directional_shadow_max_distance = 42.0
	_sun.shadow_opacity = 0.75
	add_child(_sun)
	add_child(cam)
	cam.fov = 52.0
	cam.current = true
	_build_ground()
	_build_rocks()

	_jesus_mat = _crowd_mat(1.4, 0.5)
	_jesus_mat.set_shader_parameter("stride", 0.22)
	_jesus.mesh = MeshFactory.jesus()
	_jesus.material_override = _jesus_mat
	_jesus.scale = Vector3.ONE * 1.12
	add_child(_jesus)
	_halo = _glow_quad(1.5, Color(1.0, 0.75, 0.35, 0.28))
	_jesus.add_child(_halo)
	_halo.position = Vector3(0, 1.72, 0.32)
	_ring = _glow_quad(5.0, Color(1.0, 0.72, 0.35, 0.22))
	add_child(_ring)
	_ring.rotation.x = -PI / 2

	for k in 3:
		_boss_meshes.append(MeshFactory.boss(k))
	var bm := _crowd_mat(1.4, 0.5)
	bm.set_shader_parameter("rim", Color(1.0, 0.25, 0.15, 0.7))
	bm.set_shader_parameter("pace", 2.6)
	bm.set_shader_parameter("walk", 0.45)
	bm.set_shader_parameter("flap", 0.22)
	bm.set_shader_parameter("glow", 3.0)
	_boss_mats.append(bm)
	_boss.material_override = bm
	add_child(_boss)
	for i in 3:
		var c := MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = 0.5
		t.outer_radius = 0.58
		t.rings = 24
		t.ring_segments = 8
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(1.0, 0.8, 0.35)
		m.emission_enabled = true
		m.emission = Color(1.0, 0.7, 0.2)
		m.emission_energy_multiplier = 1.8
		c.mesh = t
		c.material_override = m
		c.visible = false
		_boss.add_child(c)
		_chains.append(c)

	var dm := _crowd_mat(0.74, 0.4)
	dm.set_shader_parameter("rim", Color(1.0, 0.3, 0.12, 0.55))
	dm.set_shader_parameter("pace", 13.0)
	_demons = _multi(MeshFactory.demon(), dm, Sim.MAX_ENEMIES)
	var am := _crowd_mat(1.2, 0.5)
	am.set_shader_parameter("rim", Color(0.7, 0.85, 1.0, 0.7))
	am.set_shader_parameter("pace", 8.0)
	_angels = _multi(MeshFactory.angel(), am, Sim.MAX_ANGELS)
	for c in [[Color(0.42, 0.5, 0.36), Color(0.75, 0.62, 0.42)], [Color(0.5, 0.33, 0.24), Color(0.36, 0.42, 0.56)], [Color(0.34, 0.42, 0.56), Color(0.8, 0.74, 0.62)]]:
		var mm := _multi(MeshFactory.person(c[0], c[1]), _crowd_mat(1.36, 0.5), 8)
		mm.visible_instance_count = 0
		_people.append(mm)

	var q := QuadMesh.new()
	q.orientation = PlaneMesh.FACE_Y
	var blob := StandardMaterial3D.new()
	blob.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	blob.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	blob.albedo_texture = _radial()
	blob.albedo_color = Color(0.07, 0.03, 0.05, 0.62)
	_blobs = _multi(q, blob, Sim.MAX_ENEMIES + Sim.MAX_ANGELS + 20, false)
	var sq := QuadMesh.new()
	sq.orientation = PlaneMesh.FACE_Y
	_shots = _multi(sq, _glow_mat(), Sim.MAX_SHOTS, true)
	var gq := QuadMesh.new()
	_glows = _multi(gq, _glow_mat(), PUFFS, true)


func start(s: Sim) -> void:
	sim = s
	var t: Dictionary = THEMES[s.level.theme]
	_sky_mat.sky_top_color = t.top
	_sky_mat.sky_horizon_color = t.sky
	_sky_mat.ground_horizon_color = t.sky
	_sky_mat.ground_bottom_color = t.sky
	_env.fog_light_color = t.sky
	_env.ambient_light_color = t.amb
	_env.ambient_light_energy = t.amb_e
	_sun.light_color = t.sun
	_sun.light_energy = t.sun_e
	_sun.rotation_degrees = t.dir
	_ground_mat.set_shader_parameter("sand", t.sand)
	_ground_mat.set_shader_parameter("shade", t.shade)
	_rock_mat.albedo_color = t.rock
	_boss.mesh = _boss_meshes[s.level.boss.kind]
	_boss.visible = false
	_boss_leave = 0.0
	for c in _chains:
		c.visible = false
	for n in _gate_nodes + _orb_nodes:
		n.queue_free()
	_gate_nodes.clear()
	_orb_nodes.clear()
	_angel_pos.clear()
	_followers.clear()
	_puffs.clear()
	_cine = {}
	slow = 1.0
	_eye = Vector3(0, 11, 10)


## dt real; el mundo avanza dt * slow si `moving`.
func update(dt: float, moving: bool) -> void:
	_clock += dt
	var walking := moving and sim.state == "run"
	if walking:
		_scroll += Sim.SCROLL * dt * slow
	_ground_mat.set_shader_parameter("scroll", _scroll)
	_update_rocks()
	_update_jesus(dt, walking)
	_update_crowds(dt)
	_update_gates()
	_update_boss(dt)
	_update_orbs()
	_update_puffs(dt)
	_update_camera(dt)


func on_event(e: Dictionary) -> void:
	match e.k:
		"pop":
			if _puffs.size() < PUFFS - 4:
				var col := Color(0.8, 0.1, 0.2) if e.bad else Color(1.0, 0.72, 0.3)
				_puff(Vector3(e.x, 0.7, e.z), col, 0.95, 0.4, Vector3(randf_range(-0.6, 0.6), 2.4, 0))
		"heal":
			for i in 36:
				_puff(Vector3(e.x, 0.2, e.z), Color(1.0, 0.85, 0.5), randf_range(0.25, 0.7), randf_range(0.8, 1.8),
					Vector3(randf_range(-1.2, 1.2), randf_range(0.8, 3.0), randf_range(-1.2, 1.2)))
			_puff(Vector3(e.x, 1.0, e.z), Color(1.0, 0.9, 0.65), 4.5, 1.3, Vector3.ZERO)
			_followers.append(Vector3(e.x, 0, e.z))
			_cine = {"k": "heal", "t": 0.0, "d": 1.9, "p": Vector3(e.x, 0, e.z)}
		"boss_here":
			_cine = {"k": "boss", "t": 0.0, "d": 2.4}
			_shake = 0.5
		"orb_hit":
			_shake = 0.45 if e.hit else 0.18
			for i in 14:
				_puff(Vector3(e.x, 0.3, 0), Color(0.6, 0.15, 0.8), randf_range(0.5, 1.4), randf_range(0.3, 0.7),
					Vector3(randf_range(-4, 4), randf_range(0.5, 3), randf_range(-3, 3)))
		"gate":
			for i in 22:
				_puff(Vector3(sim.player_x + randf_range(-1.5, 1.5), randf_range(0, 2), 0), GOOD if e.good else BAD, randf_range(0.3, 0.8), randf_range(0.5, 1.1), Vector3(0, randf_range(1, 4), -1))
		"bind":
			for c in _chains:
				c.visible = true
		"bind_tap":
			_shake = 0.12
			_puff(_boss.position + Vector3(randf_range(-1, 1), randf_range(1, 4), 1), Color(1.0, 0.8, 0.4), 1.6, 0.5, Vector3(0, 1, 0))
		"won":
			_boss_leave = 0.001
			for i in 50:
				_puff(_boss.position + Vector3(0, 2, 0), Color(1.0, 0.8, 0.45), randf_range(0.5, 2.2), randf_range(0.5, 1.5),
					Vector3(randf_range(-6, 6), randf_range(-1, 7), randf_range(-4, 4)))
			_shake = 0.6


func boss_gone() -> bool:
	return _boss_leave > 1.6


# --- construcción ---

func _crowd_mat(shoulder: float, hip: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/crowd.gdshader")
	m.set_shader_parameter("shoulder", shoulder)
	m.set_shader_parameter("hip", hip)
	return m


func _radial() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
	g.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.5), Color(1, 1, 1, 0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 64
	t.height = 64
	return t


func _glow_mat() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/glow.gdshader")
	m.set_shader_parameter("tex", _radial())
	return m


func _glow_quad(size: float, color: Color) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_fog = true
	m.albedo_texture = _radial()
	m.albedo_color = color
	n.mesh = q
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


func _multi(mesh: Mesh, mat: Material, count: int, colors := false) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true # sin esto, Compatibility pinta de negro los colores del modelo
	mm.use_custom_data = not colors
	mm.mesh = mesh
	mm.instance_count = count
	mm.visible_instance_count = 0
	if not colors:
		for i in count:
			mm.set_instance_color(i, Color.WHITE)
			mm.set_instance_custom_data(i, Color(0, 0, 0, 0))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3(-20, -2, -70), Vector3(40, 20, 90))
	add_child(n)
	return mm


func _build_ground() -> void:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.02
	noise.fractal_octaves = 4
	var nt := NoiseTexture2D.new()
	nt.noise = noise
	nt.seamless = true
	nt.generate_mipmaps = true
	nt.width = 256
	nt.height = 256
	_ground_mat.shader = preload("res://shaders/ground.gdshader")
	_ground_mat.set_shader_parameter("noise_tex", nt)
	var g := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = Vector2(120, 130)
	g.mesh = p
	g.position.z = -45
	g.material_override = _ground_mat
	add_child(g)


func _build_rocks() -> void:
	_rock_mat.vertex_color_use_as_albedo = true
	_rock_mat.roughness = 1.0
	_rock_mat.metallic_specular = 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 40
	for k in 3:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = MeshFactory.rock(k * 11 + 3)
		mm.instance_count = 42
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		n.material_override = _rock_mat
		n.custom_aabb = AABB(Vector3(-40, -5, -90), Vector3(80, 40, 120))
		add_child(n)
		var items := []
		for i in 42:
			var side := -1.0 if i % 2 else 1.0
			var tier := i % 3
			var s := Vector3(rng.randf_range(0.35, 0.8), rng.randf_range(0.3, 0.7), rng.randf_range(0.35, 0.8))
			var x := rng.randf_range(5.0, 6.0)
			if tier == 1:
				s = Vector3(rng.randf_range(1.6, 2.6), rng.randf_range(1.6, 3.4), rng.randf_range(2.0, 3.4))
				x = rng.randf_range(8.0, 9.5)
			elif tier == 2:
				s = Vector3(rng.randf_range(4.0, 6.5), rng.randf_range(6.0, 11.0), rng.randf_range(4.0, 7.0))
				x = rng.randf_range(15.0, 19.0)
			items.append({"b": Basis(Vector3.UP, rng.randf() * TAU).scaled(s), "x": x * side, "z": (i + k / 3.0) * 82.0 / 42.0})
		_rocks.append({"mm": mm, "items": items})


# --- cada cuadro ---

func _update_rocks() -> void:
	for r in _rocks:
		for i in r.items.size():
			var it: Dictionary = r.items[i]
			var z := fposmod(it.z + _scroll, 82.0) - 68.0
			r.mm.set_instance_transform(i, Transform3D(it.b, Vector3(it.x, 0.0, z)))


func _update_jesus(dt: float, walking: bool) -> void:
	_jesus.position.x = sim.player_x
	_jesus_mat.set_shader_parameter("walk", move_toward(_jesus_mat.get_shader_parameter("walk") if _jesus_mat.get_shader_parameter("walk") != null else 1.0, 1.0 if walking else 0.12, dt * 4.0))
	var yaw := 0.0
	var arm := 1.25
	if _cine.get("k") == "heal":
		var d: Vector3 = _cine.p - _jesus.position
		yaw = atan2(-d.x, -d.z)
		arm = 1.0
	elif sim.state == "won" and boss_gone():
		arm = 2.4
	elif sim.state == "bind":
		arm = 1.7
	_jesus.rotation.y = lerp_angle(_jesus.rotation.y, yaw, 1.0 - exp(-7.0 * dt))
	var cur: Variant = _jesus_mat.get_shader_parameter("raise_r")
	_jesus_mat.set_shader_parameter("raise_r", lerpf(cur if cur != null else 0.0, arm, 1.0 - exp(-6.0 * dt)))
	_jesus_mat.set_shader_parameter("raise_l", 2.4 if sim.state == "won" and boss_gone() else 0.0)
	_ring.position = Vector3(sim.player_x, 0.05, 0)


func _update_crowds(dt: float) -> void:
	var blob := 0
	var n := sim.ex.size()
	_demons.visible_instance_count = n
	var flip := Basis(Vector3.UP, PI)
	for i in n:
		var ph := sim.ephase[i]
		var s := 0.88 + ph * 0.28
		var p := Vector3(sim.ex[i], 0, sim.ez[i])
		_demons.set_instance_transform(i, Transform3D(flip.scaled(Vector3(s, s, s)), p))
		_demons.set_instance_custom_data(i, Color(ph, 0, 0, 0))
		_blobs.set_instance_transform(blob, Transform3D(Basis.from_scale(Vector3(0.95, 1, 0.8)), p + Vector3(0, 0.03, 0)))
		blob += 1

	while _angel_pos.size() < sim.angels:
		_angel_pos.append(Vector2(sim.player_x + randf_range(-3, 3), 6.0))
	if _angel_pos.size() > sim.angels:
		_angel_pos.resize(sim.angels)
	var spread := sim.radius()
	var back := 3.2 if _cine.get("k") == "heal" or (sim.state == "won" and boss_gone()) else 0.0 # despejar la vista de Jesús
	var angel_size := lerpf(0.82, 0.62, minf(sim.angels / 80.0, 1.0))
	_angels.visible_instance_count = sim.angels
	for i in sim.angels:
		var a := i * 2.39996
		var r := 0.75 + spread * 1.15 * sqrt((i + 0.5) / maxf(sim.angels, 12.0))
		var goal := Vector2(clampf(sim.player_x + cos(a) * r, -4.6, 4.6), 0.55 + sin(a) * r * 0.85 + back)
		_angel_pos[i] = _angel_pos[i].lerp(goal, 1.0 - exp(-(5.0 + (i % 5)) * dt))
		var ph := fposmod(i * 0.618, 1.0)
		var p := Vector3(_angel_pos[i].x, 0.28 + sin(_clock * 2.2 + ph * TAU) * 0.1, _angel_pos[i].y)
		_angels.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * angel_size), p))
		_angels.set_instance_custom_data(i, Color(ph, 0, 0, 0))
		_blobs.set_instance_transform(blob, Transform3D(Basis.from_scale(Vector3(0.9, 1, 0.8)), Vector3(p.x, 0.03, p.z)))
		blob += 1

	var counts := [0, 0, 0]
	for i in sim.people.size():
		var pr := sim.people[i]
		var k := (int(absf(pr.x) * 10.0)) % 3
		var b := Basis.from_euler(Vector3(-0.55, PI + 0.3, 0.0))
		_people[k].set_instance_transform(counts[k], Transform3D(b, Vector3(pr.x, -0.42, pr.z)))
		_people[k].set_instance_custom_data(counts[k], Color(0, 1, 0, 0))
		counts[k] += 1
		_blobs.set_instance_transform(blob, Transform3D(Basis.from_scale(Vector3(1.3, 1, 1.3)), Vector3(pr.x, 0.03, pr.z)))
		blob += 1
	for i in _followers.size():
		var goal := Vector3(clampf(sim.player_x + (-1.0 if i % 2 else 1.0) * 0.85, -4.2, 4.2), 0, 1.9 + (i / 2) * 1.0)
		if _cine.get("k") == "heal" and i == _followers.size() - 1:
			goal = _followers[i]
		_followers[i] = _followers[i].lerp(goal, 1.0 - exp(-3.0 * dt))
		var k := i % 3
		_people[k].set_instance_transform(counts[k], Transform3D(Basis.IDENTITY if _cine.get("k") != "heal" or i < _followers.size() - 1
			else Basis(Vector3.UP, atan2(-(sim.player_x - _followers[i].x), -(0.0 - _followers[i].z))), _followers[i]))
		_people[k].set_instance_custom_data(counts[k], Color(i * 0.37, 0, 0, 0))
		counts[k] += 1
		_blobs.set_instance_transform(blob, Transform3D(Basis.from_scale(Vector3(1.0, 1, 0.9)), _followers[i] + Vector3(0, 0.03, 0)))
		blob += 1
	for k in 3:
		_people[k].visible_instance_count = counts[k]
	_blobs.visible_instance_count = blob

	_shots.visible_instance_count = sim.sx.size()
	var sw := 0.42 + minf(sim.power - 1.0, 1.5) * 0.16
	for i in sim.sx.size():
		_shots.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(sw, 1, 2.3)), Vector3(sim.sx[i], 0.85, sim.sz[i])))
		_shots.set_instance_color(i, Color(1.0, 0.72, 0.25, 0.85))


static func gate_name(op: Array) -> String:
	return GATE_NAMES[op[0] + ("+" if Sim.gate_is_good(op) else "-")]


static func gate_text(op: Array) -> String:
	var v: String
	match op[0]:
		"mul": v = "x2" if op[1] > 1.0 else "÷2"
		"pow": v = "+Fuerza"
		_: v = "%+d" % int(op[1])
	return v


func _gate_tint(op: Array) -> Color:
	return BAD if not Sim.gate_is_good(op) else (POWER if op[0] == "pow" else GOOD)


func _update_gates() -> void:
	while _gate_nodes.size() > sim.gates.size():
		_gate_nodes.pop_front().queue_free()
	while _gate_nodes.size() < sim.gates.size():
		var root := Node3D.new()
		for side in 2:
			var q := MeshInstance3D.new()
			var qm := QuadMesh.new()
			qm.size = Vector2(4.1, 2.5)
			q.mesh = qm
			var m := ShaderMaterial.new()
			m.shader = preload("res://shaders/gate.gdshader")
			q.material_override = m
			q.position = Vector3(-2.15 if side == 0 else 2.15, 1.3, 0)
			q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(q)
			for row in 2:
				var l := Label3D.new()
				l.font = _label_font
				l.font_size = 96 if row else 52
				l.pixel_size = 0.0098
				l.outline_size = 22
				l.outline_modulate = Color(0.1, 0.04, 0.05, 0.9)
				l.position = Vector3(0, -0.35 if row else 0.68, 0.05)
				l.render_priority = 2
				l.outline_render_priority = 1
				l.no_depth_test = false
				q.add_child(l)
		add_child(root)
		_gate_nodes.append(root)
	for i in sim.gates.size():
		var g := sim.gates[i]
		var node := _gate_nodes[i]
		node.position.z = g.z
		for side in 2:
			var op: Array = g.r if side else g.l
			var q: MeshInstance3D = node.get_child(side)
			q.material_override.set_shader_parameter("tint", _gate_tint(op))
			q.get_child(0).text = gate_name(op)
			var v: Label3D = q.get_child(1)
			v.text = gate_text(op)
			v.font_size = 62 if op[0] == "pow" else 110


func _update_boss(dt: float) -> void:
	if sim.boss.is_empty():
		return
	var k: int = sim.level.boss.kind
	_boss.visible = _boss_leave < 1.6
	var size: float = [2.0, 2.2, 2.35][k]
	_boss.scale = Vector3.ONE * size
	_boss.position = Vector3(sim.boss.x, 0, sim.boss.z)
	_boss.rotation.y = PI
	_boss_mats[0].set_shader_parameter("flash", Color(1.0, 0.75, 0.4, 0.06 if sim.state != "run" else sim.boss.hit * 0.22))
	if sim.state == "bind" or sim.state == "won":
		var b := sim.bind_progress
		for i in 3:
			var c := _chains[i]
			c.position.y = 0.6 + i * 0.4
			c.scale = Vector3.ONE * lerpf(2.6, 0.95, clampf(b * 1.6 - i * 0.2, 0.0, 1.0))
			c.rotation = Vector3(sin(_clock * 3.0 + i) * 0.18, _clock * (1.5 + i), 0)
		_boss.rotation.z = sin(_clock * 22.0) * 0.03 * (1.0 + b)
	if _boss_leave > 0.0:
		_boss_leave += dt
		var f := minf(_boss_leave / 1.6, 1.0)
		_boss.position += Vector3(0, sin(f * PI * 0.5) * 7.0, -f * f * 34.0)
		_boss.rotation.x = -f * 2.4
		_boss.rotation.y += f * 7.0
		_boss.scale *= 1.0 - f * 0.75


func _update_orbs() -> void:
	while _orb_nodes.size() > sim.orbs.size():
		_orb_nodes.pop_front().queue_free()
	while _orb_nodes.size() < sim.orbs.size():
		var root := Node3D.new()
		var ball := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.5
		sm.height = 1.0
		ball.mesh = sm
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.12, 0.02, 0.18)
		m.emission_enabled = true
		m.emission = Color(0.2, 0.02, 0.35)
		ball.material_override = m
		root.add_child(ball)
		var halo := _glow_quad(2.8, Color(0.55, 0.12, 0.8, 0.55))
		halo.material_override.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		ball.add_child(halo)
		# marca roja en el suelo: avisa dónde cae
		var mark := MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = 1.08
		t.outer_radius = 1.25
		var mm := StandardMaterial3D.new()
		mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mm.albedo_color = Color(1.0, 0.16, 0.2)
		mm.no_depth_test = true
		mm.render_priority = 5
		mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mark.mesh = t
		mark.material_override = mm
		mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mark)
		add_child(root)
		_orb_nodes.append(root)
	for i in sim.orbs.size():
		var o := sim.orbs[i]
		var f: float = o.t
		_orb_nodes[i].get_child(0).position = Vector3(lerpf(o.x0, o.x, f), 3.0 + sin(f * PI) * 4.0 - f * 2.6, lerpf(Sim.BOSS_Z, 0.0, f))
		var mark: Node3D = _orb_nodes[i].get_child(1)
		mark.position = Vector3(o.x, 0.07, 0)
		mark.scale = Vector3(1, 0.25, 1) * lerpf(1.35, 1.0, f)


func _puff(p: Vector3, c: Color, size: float, life: float, v: Vector3) -> void:
	if _puffs.size() < PUFFS:
		_puffs.append({"p": p, "c": c, "s": size, "l": life, "t": 0.0, "v": v})


func _update_puffs(dt: float) -> void:
	for i in range(_puffs.size() - 1, -1, -1):
		var f := _puffs[i]
		f.t += dt
		f.p += f.v * dt
		if f.t >= f.l:
			_puffs[i] = _puffs[-1]
			_puffs.pop_back()
	_glows.visible_instance_count = _puffs.size()
	for i in _puffs.size():
		var f := _puffs[i]
		var k: float = f.t / f.l
		_glows.set_instance_transform(i, Transform3D(cam.global_basis.scaled(Vector3.ONE * f.s * (0.7 + k * 0.6)), f.p))
		var c: Color = f.c
		c.a = 1.0 - k
		_glows.set_instance_color(i, c)


func _update_camera(dt: float) -> void:
	var px := sim.player_x
	var eye := Vector3(px * 0.18, 11.4, 9.6).lerp(Vector3(px * 0.75, 4.3, 7.2), zoom)
	var look := Vector3(px * 0.12, 0.0, -7.2).lerp(Vector3(px * 0.6, 1.3, -5.0), zoom)
	var speed := 5.0
	slow = 1.0
	if not _cine.is_empty():
		_cine.t += dt
		if _cine.k == "heal":
			var p: Vector3 = _cine.p
			var mid := Vector3((p.x + px) * 0.5, 1.15, p.z * 0.5)
			var d := Vector3(p.x - px, 0, p.z).normalized()
			var side := Vector3(d.z, 0, -d.x) # de perfil, para ver a los dos
			if side.z > 0.0 or (absf(side.z) < 0.2 and side.x * px > 0.0):
				side = -side
			eye = mid + side * 4.6 + Vector3(0, 0.65, -1.2)
			look = mid
			slow = 0.0
		else:
			eye = Vector3(sim.boss.x + 2.2, 3.0, sim.boss.z + 11.0)
			look = Vector3(sim.boss.x, 3.3, sim.boss.z)
			slow = 0.0
		speed = 7.0
		if _cine.t >= _cine.d:
			_cine = {}
	elif sim.state == "bind" or (sim.state == "won" and not boss_gone()):
		eye = Vector3(sim.boss.x * 0.5, 4.6, sim.boss.z + 11.0)
		look = Vector3(sim.boss.x, 2.6, sim.boss.z)
		speed = 3.0
	elif sim.state == "won":
		var a := _clock * 0.25
		eye = Vector3(px + sin(a) * 1.4, 1.9, -5.6)
		look = Vector3(px, 0.35, 0.4)
		speed = 3.0
	elif sim.state == "quiz":
		eye = Vector3(px * 0.5 + 1.5, 2.6, 6.0)
		look = Vector3(sim.boss.x * 0.6, 2.4, sim.boss.z)
		speed = 2.5
	var k := 1.0 - exp(-speed * dt)
	_eye = _eye.lerp(eye, k)
	_look = _look.lerp(look, k)
	_shake = maxf(0.0, _shake - dt * 1.4)
	var j := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _shake * 0.35
	cam.look_at_from_position(_eye + j, _look + j * 0.5)
