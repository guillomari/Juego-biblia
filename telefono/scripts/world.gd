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
	"shore": {"scene": "shore", "sky": Color(0.95, 0.85, 0.72), "top": Color(0.3, 0.58, 0.86), "sun": Color(1.0, 0.93, 0.8), "sun_e": 1.1, "amb": Color(0.66, 0.74, 0.82), "amb_e": 0.45,
		"sand": Color(0.8, 0.66, 0.46), "shade": Color(0.55, 0.42, 0.28), "rock": Color(0.5, 0.52, 0.3), "dir": Vector3(-46, 52, 0), "side": Color(0.5, 0.58, 0.26)},
	"village": {"scene": "village", "sky": Color(0.96, 0.56, 0.36), "top": Color(0.28, 0.24, 0.48), "sun": Color(1.0, 0.7, 0.45), "sun_e": 1.15, "amb": Color(0.62, 0.52, 0.68), "amb_e": 0.5,
		"sand": Color(0.72, 0.55, 0.38), "shade": Color(0.44, 0.3, 0.22), "rock": Color(0.45, 0.38, 0.28), "dir": Vector3(-34, 40, 0), "side": Color(0.5, 0.46, 0.25)},
	"synagogue": {"scene": "synagogue", "sky": Color(0.2, 0.12, 0.09), "top": Color(0.05, 0.03, 0.05), "sun": Color(1.0, 0.8, 0.55), "sun_e": 0.95, "amb": Color(0.62, 0.48, 0.42), "amb_e": 0.55,
		"sand": Color(0.74, 0.63, 0.49), "shade": Color(0.42, 0.33, 0.26), "rock": Color(0.4, 0.3, 0.25), "dir": Vector3(-58, 24, 0)},
	"storm": {"scene": "sea", "sky": Color(0.3, 0.38, 0.44), "top": Color(0.07, 0.1, 0.15), "sun": Color(0.78, 0.88, 1.0), "sun_e": 0.85, "amb": Color(0.5, 0.6, 0.68), "amb_e": 0.6,
		"sand": Color(0.22, 0.46, 0.5), "shade": Color(0.03, 0.12, 0.18), "rock": Color(0.24, 0.27, 0.3), "dir": Vector3(-50, 30, 0), "swell": 1.0, "rain": 1.0},
	"deep": {"scene": "sea", "sky": Color(0.2, 0.28, 0.48), "top": Color(0.02, 0.04, 0.12), "sun": Color(0.72, 0.82, 1.0), "sun_e": 1.0, "amb": Color(0.42, 0.5, 0.8), "amb_e": 0.6,
		"sand": Color(0.2, 0.4, 0.62), "shade": Color(0.02, 0.07, 0.2), "rock": Color(0.2, 0.22, 0.32), "dir": Vector3(-42, -26, 0), "swell": 0.7},
	"calm": {"sky": Color(0.98, 0.8, 0.58), "top": Color(0.34, 0.58, 0.84), "sun": Color(1.0, 0.9, 0.7), "sun_e": 1.15, "amb": Color(0.7, 0.74, 0.8), "amb_e": 0.55,
		"sand": Color(0.34, 0.66, 0.7), "shade": Color(0.06, 0.3, 0.42)},
	"tombs": {"scene": "tombs", "sky": Color(0.72, 0.5, 0.46), "top": Color(0.2, 0.17, 0.3), "sun": Color(1.0, 0.76, 0.58), "sun_e": 1.05, "amb": Color(0.55, 0.48, 0.6), "amb_e": 0.5,
		"sand": Color(0.6, 0.5, 0.42), "shade": Color(0.33, 0.25, 0.23), "rock": Color(0.46, 0.38, 0.36), "dir": Vector3(-38, 44, 0), "side": Color(0.34, 0.33, 0.24)},
}
const DISCIPLES := ["Pedro", "Andrés", "Jacobo", "Juan"]
const CAPTIVE_KIND := 1
const PROPHET_KIND := {"elias": 7, "daniel": 8, "jonas": 9}
const GOOD := Color(1.0, 0.76, 0.25)
const POWER := Color(0.35, 0.75, 1.0)
const BAD := Color(0.75, 0.12, 0.3)
const GATE_NAMES := {"add+": "Oración", "add-": "Temor", "mul+": "Palabra", "mul-": "Duda", "pow+": "Ayuno"}
const PUFFS := 220
const STATIC_PART := 0.0
const GIANTS := {"Potestad": 0, "Gobernador de tinieblas": 1, "Principado": 2, "Malicia espiritual": 3}
const GIANT_SIZE := 2.15
const BOSS_SIZES := [4.6, 4.4, 5.9, 4.3, 4.7, 4.8, 6.2, 5.2, 5.6]
const PIGS := 46
const CALM := "calm" ## a esto cambia el mar cuando obedece
const LOOP := 82.0 ## largo del decorado, que se repite

var sim: Sim
var zoom := 0.0 ## 0 lejos, 1 cerca
var slow := 1.0 ## velocidad de las reglas que pide la cámara

var cam := Camera3D.new()
var _env := Environment.new()
var _sky_mat := ProceduralSkyMaterial.new()
var _sun := DirectionalLight3D.new()
var _ground_mat := ShaderMaterial.new()
var _sea := false
var _calm := 0.0
var _deck := 0.0 ## altura del piso de la barca
var _boat: MeshInstance3D
var _escort: MeshInstance3D ## el barco de los discípulos, a lo lejos
var _bilge: MeshInstance3D ## el agua que entra
var _rain: MeshInstance3D
var _whale: MeshInstance3D
var _surf: Array[Node3D] = []
var _decoys: Array[MeshInstance3D] = []
var _pigs: MultiMesh
var _bolts: Array[MeshInstance3D] = []
var _bolt_t := 2.0
var _demon_meshes: Array[ArrayMesh] = []
var _rock_mat := StandardMaterial3D.new()
var _scenery := {} ## escena -> lista de {mm, node, items}
var _scene := ""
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
var _followers: Array[Dictionary] = [] ## {p, kind}; 0-2 sanados, 3-6 discípulos
var _names: Array[Label3D] = []
var _twins := {} ## MultiMesh -> [el otro, su nodo]
var _armor := {} ## pieza -> malla puesta en Jesús
var _armor_meshes := {}
var _pickup_nodes: Array[Node3D] = []
var _giants: Array[MeshInstance3D] = []
var _giant_meshes: Array[ArrayMesh] = []
var _slash_nodes: Array[MeshInstance3D] = []
var _mats: Array[Node3D] = [] ## esterilla y luz de cada enfermo
var _ring_nodes: Array[MeshInstance3D] = []
var _pray_glow: MeshInstance3D
var _lift := 0.0 ## brazos en alto de quienes siguen a Jesús
var _giant_marks: Array[MeshInstance3D] = []
var _beam: MeshInstance3D
var _beam_t := 1.0
var _coins: MultiMesh
var _lions: Array[MeshInstance3D] = []
var _dome: MeshInstance3D
var _fight := 0.0 ## 0 camino, 1 pelea con el jefe
var _shield_t := 1.0
var _bubble: MeshInstance3D
var _net := MeshInstance3D.new()
var _net_t := 1.0
var _net_from := Vector3.ZERO
var _net_w := 3.0
var _gate_nodes: Array[Node3D] = []
var _orb_nodes: Array[Node3D] = []
var _puffs: Array[Dictionary] = []
var _cine := {}
var _eye := Vector3(0, 11, 10)
var _look := Vector3(0, 0, -6)
var _shake := 0.0
var _clock := 0.0
var _boss_leave := 0.0
var _split := 0.0
var _captive_free := false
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
	cam.near = 0.7 # un rango corto evita que las superficies cercanas entre sí parpadeen
	cam.far = 150.0
	cam.current = true
	_build_ground()
	_build_scenery()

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

	for piece in Sim.ARMOR:
		_armor_meshes[piece] = MeshFactory.armor(piece)
		var worn := MeshInstance3D.new()
		worn.mesh = _armor_meshes[piece]
		worn.material_override = _jesus_mat
		worn.visible = false
		_jesus.add_child(worn)
		_armor[piece] = worn
	_bubble = _glow_quad(4.2, Color(1.0, 0.8, 0.35, 0.0))
	_bubble.position = Vector3(0, 1.0, -0.7)
	_jesus.add_child(_bubble)
	for k in 4:
		_giant_meshes.append(MeshFactory.giant(k))
	for i in 2:
		var g := MeshInstance3D.new()
		var gm := _crowd_mat(1.52, 0.9)
		gm.set_shader_parameter("rim", Color(1.0, 0.35, 0.12, 0.6))
		gm.set_shader_parameter("pace", 4.6)
		gm.set_shader_parameter("stride", 0.55)
		gm.set_shader_parameter("glow", 3.0)
		g.material_override = gm
		g.scale = Vector3.ONE * GIANT_SIZE
		g.rotation.y = PI
		g.visible = false
		add_child(g)
		_giants.append(g)
		var disc := MeshInstance3D.new() # dónde caerá la maza
		var dm := CylinderMesh.new()
		dm.top_radius = Sim.GIANT_REACH
		dm.bottom_radius = Sim.GIANT_REACH
		dm.height = 0.02
		disc.mesh = dm
		disc.material_override = _flat(Color(1.0, 0.1, 0.1, 0.4))
		disc.material_override.no_depth_test = true
		disc.material_override.render_priority = 5
		disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		disc.visible = false
		add_child(disc)
		_giant_marks.append(disc)
	_beam = MeshInstance3D.new()
	var bc := CylinderMesh.new()
	bc.top_radius = 1.0
	bc.bottom_radius = 1.0
	bc.height = 40.0
	_beam.mesh = bc
	_beam.material_override = _flat(Color(1.0, 0.85, 0.45, 0.6))
	_beam.material_override.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_beam.visible = false
	add_child(_beam)
	_dome = MeshInstance3D.new()
	var ds := SphereMesh.new()
	ds.radius = 1.0
	ds.height = 2.0
	_dome.mesh = ds
	_dome.material_override = _flat(Color(1.0, 0.82, 0.4, 0.16))
	_dome.material_override.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_dome.visible = false
	add_child(_dome)
	_pray_glow = _glow_quad(6.0, Color(1.0, 0.85, 0.5, 0.0))
	_pray_glow.position = Vector3(0, 1.4, 0.4)
	_jesus.add_child(_pray_glow)
	for i in 4:
		var root := Node3D.new()
		var light := _glow_quad(4.2, Color(1.0, 0.85, 0.5, 0.7))
		light.rotation.x = -PI / 2
		light.position.y = 0.05
		root.add_child(light)
		var mat := MeshInstance3D.new()
		mat.mesh = MeshFactory.new().box(Vector3(0, 0.07, 0), Vector3(1.5, 0.12, 2.9), Color(0.72, 0.3, 0.2)).box(Vector3(0, 0.1, 0), Vector3(1.1, 0.1, 2.91), Color(0.9, 0.78, 0.5)).build()
		var mm := StandardMaterial3D.new()
		mm.vertex_color_use_as_albedo = true
		mat.material_override = mm
		mat.rotation.y = 0.5
		root.add_child(mat)
		root.visible = false
		add_child(root)
		_mats.append(root)
	for i in 3:
		var r := MeshInstance3D.new()
		var fire := MeshFactory.new()
		for j in 40: # una hilera de llamas de lado a lado
			var fx := -6.0 + j * 0.3
			var tall := 0.75 + 0.5 * absf(sin(j * 2.3))
			fire.tube([Vector3(fx, 0, 0), Vector3(fx + 0.05, tall * 0.45, 0), Vector3(fx - 0.08, tall, 0)], [0.24, 0.17, 0.0], Color(1.0, 0.32, 0.06) if j % 2 else Color(1.0, 0.72, 0.2), 0.0, 6)
		var bm0 := fire.build()
		var rm := StandardMaterial3D.new()
		rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		rm.vertex_color_use_as_albedo = true
		rm.albedo_color = Color(1, 1, 1, 0.9)
		r.mesh = bm0
		r.material_override = rm
		r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		r.visible = false
		add_child(r)
		_ring_nodes.append(r)
	var arc := MeshFactory.crescent()
	for i in 3:
		var a := MeshInstance3D.new()
		var sm := StandardMaterial3D.new()
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sm.cull_mode = BaseMaterial3D.CULL_DISABLED
		sm.albedo_color = Color(1.0, 0.86, 0.5, 0.9)
		a.mesh = arc
		a.material_override = sm
		a.scale = Vector3.ONE * (Sim.SLASH_W + 0.2)
		a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		a.visible = false
		add_child(a)
		_slash_nodes.append(a)

	for k in 9:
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
	_demon_meshes = [MeshFactory.demon(), MeshFactory.demon(true)]
	_demons = _multi(_demon_meshes[0], dm, Sim.MAX_ENEMIES)
	var am := _crowd_mat(1.2, 0.5)
	am.set_shader_parameter("rim", Color(0.7, 0.85, 1.0, 0.7))
	am.set_shader_parameter("pace", 8.0)
	_angels = _multi(MeshFactory.angel(), am, Sim.MAX_ANGELS)
	for c in [[Color(0.42, 0.5, 0.36), Color(0.75, 0.62, 0.42)], [Color(0.5, 0.33, 0.24), Color(0.36, 0.42, 0.56)], [Color(0.34, 0.42, 0.56), Color(0.8, 0.74, 0.62)]]:
		var mm := _multi(MeshFactory.person(c[0], c[1]), _crowd_mat(1.36, 0.5), 8)
		_people.append(mm)
	for c in [[Color(0.3, 0.42, 0.55), Color(0.74, 0.62, 0.42), Color(0.46, 0.42, 0.38), true], [Color(0.56, 0.42, 0.24), Color(0.36, 0.22, 0.14), Color(0.32, 0.18, 0.09), true],
			[Color(0.36, 0.44, 0.28), Color(0.7, 0.6, 0.45), Color(0.12, 0.08, 0.06), true], [Color(0.72, 0.6, 0.4), Color(0.2, 0.36, 0.5), Color(0.38, 0.22, 0.1), false]]:
		_people.append(_multi(MeshFactory.person(c[0], c[1], c[2], c[3]), _crowd_mat(1.36, 0.5), 8))
	# profetas: Elías con manto de pelo y cinto de cuero; Daniel con ropa de la corte
	_people.append(_multi(MeshFactory.person(Color(0.4, 0.27, 0.15), Color(0.62, 0.42, 0.2), Color(0.7, 0.68, 0.64), true), _crowd_mat(1.36, 0.5), 8))
	_people.append(_multi(MeshFactory.person(Color(0.38, 0.2, 0.5), Color(0.95, 0.76, 0.3), Color(0.16, 0.1, 0.07), true), _crowd_mat(1.36, 0.5), 8))
	_people.append(_multi(MeshFactory.person(Color(0.34, 0.5, 0.5), Color(0.78, 0.72, 0.58), Color(0.5, 0.48, 0.44), true), _crowd_mat(1.36, 0.5), 8)) # Jonás
	_build_sea()
	var coin := CylinderMesh.new()
	coin.top_radius = 0.42
	coin.bottom_radius = 0.42
	coin.height = 0.12
	coin.radial_segments = 20
	var cm := StandardMaterial3D.new()
	cm.albedo_color = Color(1.0, 0.78, 0.25)
	cm.metallic = 0.3
	cm.roughness = 0.35
	cm.emission_enabled = true
	cm.emission = Color(0.75, 0.45, 0.08)
	_coins = _multi(coin, cm, 48)
	for i in 2:
		var li := MeshInstance3D.new()
		li.mesh = MeshFactory.lion()
		var lm := _crowd_mat(1.3, 0.8)
		lm.set_shader_parameter("rim", Color(1.0, 0.7, 0.25, 0.8))
		lm.set_shader_parameter("flash", Color(1.0, 0.5, 0.05, 0.25))
		lm.set_shader_parameter("pace", 17.0)
		lm.set_shader_parameter("stride", 0.5)
		li.material_override = lm
		li.scale = Vector3.ONE * 1.5
		li.visible = false
		add_child(li)
		_lions.append(li)
	for i in 4:
		var l := Label3D.new()
		l.font = _label_font
		l.font_size = 60
		l.pixel_size = 0.0085
		l.outline_size = 18
		l.modulate = Color(1.0, 0.9, 0.65)
		l.outline_modulate = Color(0.1, 0.04, 0.05, 0.9)
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.visible = false
		add_child(l)
		_names.append(l)
	var nq := QuadMesh.new()
	nq.orientation = PlaneMesh.FACE_Y
	_net.mesh = nq
	var nm := ShaderMaterial.new()
	nm.shader = preload("res://shaders/net.gdshader")
	_net.material_override = nm
	_net.visible = false
	_net.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_net)

	var q := QuadMesh.new()
	q.orientation = PlaneMesh.FACE_Y
	var blob := StandardMaterial3D.new()
	blob.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	blob.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	blob.albedo_texture = _radial()
	blob.albedo_color = Color(0.07, 0.03, 0.05, 0.62)
	_blobs = _multi(q, blob, Sim.MAX_ENEMIES + Sim.MAX_ANGELS + 40, false)
	var sq := QuadMesh.new()
	sq.orientation = PlaneMesh.FACE_Y
	_shots = _multi(sq, _glow_mat(), Sim.MAX_SHOTS, true)
	var gq := QuadMesh.new()
	_glows = _multi(gq, _glow_mat(), PUFFS, true)


func _build_sea() -> void:
	var wood := _still_mat()
	_boat = MeshInstance3D.new()
	_boat.mesh = MeshFactory.boat(false)
	_boat.scale = Vector3(1.9, 1.35, 1.75)
	_escort = MeshInstance3D.new()
	_escort.mesh = MeshFactory.boat()
	_escort.scale = Vector3.ONE * 1.5
	for b in [_boat, _escort]:
		b.material_override = wood
		add_child(b)
	_bilge = MeshInstance3D.new()
	var pool := CylinderMesh.new()
	pool.top_radius = 1.0
	pool.bottom_radius = 0.9
	pool.height = 0.06
	_bilge.mesh = pool
	_bilge.material_override = _flat(Color(0.35, 0.68, 0.78, 0.75))
	_bilge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_bilge)
	_rain = MeshInstance3D.new()
	_rain.mesh = MeshFactory.rain()
	var rm := ShaderMaterial.new()
	rm.shader = preload("res://shaders/rain.gdshader")
	_rain.material_override = rm
	_rain.custom_aabb = AABB(Vector3(-20, -2, -40), Vector3(40, 30, 60))
	_rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_rain)
	_whale = MeshInstance3D.new()
	_whale.mesh = MeshFactory.whale()
	_whale.material_override = wood
	_whale.scale = Vector3.ONE * 2.7
	_whale.visible = false
	add_child(_whale)
	var wall := MeshFactory.surf()
	var wm := StandardMaterial3D.new()
	wm.vertex_color_use_as_albedo = true
	wm.cull_mode = BaseMaterial3D.CULL_DISABLED
	wm.roughness = 0.5
	for i in 7: # dos tramos y, entre ellos, la luz que marca el paso
		var root := Node3D.new()
		for k in 2:
			var w := MeshInstance3D.new()
			w.mesh = wall
			w.material_override = wm
			w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(w)
		var path := _glow_quad(1.0, Color(0.55, 1.0, 0.75, 0.75))
		path.rotation.x = -PI / 2
		path.position.y = 0.12
		root.add_child(path)
		root.visible = false
		add_child(root)
		_surf.append(root)
	for i in 3:
		var d := MeshInstance3D.new()
		var m := _crowd_mat(1.4, 0.5)
		m.set_shader_parameter("rim", Color(0.5, 0.3, 0.9, 0.9))
		m.set_shader_parameter("flash", Color(0.1, 0.04, 0.2, 0.5))
		m.set_shader_parameter("pace", 2.6)
		m.set_shader_parameter("walk", 0.45)
		m.set_shader_parameter("glow", 0.5)
		d.material_override = m
		d.visible = false
		add_child(d)
		_decoys.append(d)
	var pm := _crowd_mat(1.0, 0.34)
	pm.set_shader_parameter("pace", 19.0)
	_pigs = _multi(MeshFactory.pig(), pm, PIGS)
	for i in 2:
		var b := MeshInstance3D.new()
		var f := MeshFactory.new()
		var rng := RandomNumberGenerator.new()
		rng.seed = i + 5
		var at := Vector3(0, 34, 0)
		var path := [at]
		while at.y > 3.0:
			at += Vector3(rng.randf_range(-3.0, 3.0), -rng.randf_range(3.0, 5.0), 0)
			path.append(at)
		var radii := []
		for k in path.size():
			radii.append(lerpf(0.3, 0.05, k / (path.size() - 1.0)))
		b.mesh = f.tube(path, radii, Color.WHITE, STATIC_PART, 4).build()
		b.material_override = _flat(Color(0.8, 0.88, 1.0, 0.0))
		b.material_override.disable_fog = true
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(b)
		_bolts.append(b)


func _start_sea(t: Dictionary) -> void:
	_sea = _scene == "sea"
	_calm = 0.0
	_bolt_t = 3.0
	_deck = 0.62 if sim.level.get("boat", false) else 0.0
	_boat.visible = _deck > 0.0
	_bilge.visible = false
	_escort.visible = sim.level.get("escort", false)
	_rain.visible = t.has("rain")
	_ground_mat.set_shader_parameter("ocean", 1.0 if _sea else 0.0)
	_ground_mat.set_shader_parameter("swell", t.get("swell", 1.0))
	for mm in [_demons, _twins[_demons][0]]:
		mm.mesh = _demon_meshes[1 if _sea else 0]
	for d in _decoys:
		d.mesh = _boss.mesh
		d.visible = false


func _update_sea(dt: float) -> void:
	var t: Dictionary = THEMES[sim.level.theme]
	if _sea and sim.state == "won" and _calm < 1.0: # «y fué hecha grande bonanza»
		_calm = minf(1.0, _calm + dt / 2.2)
		var c: Dictionary = THEMES[CALM]
		_sky_mat.sky_top_color = t.top.lerp(c.top, _calm)
		for k in ["sky_horizon_color", "ground_horizon_color", "ground_bottom_color"]:
			_sky_mat.set(k, t.sky.lerp(c.sky, _calm))
		_env.fog_light_color = t.sky.lerp(c.sky, _calm)
		_env.ambient_light_color = t.amb.lerp(c.amb, _calm)
		_sun.light_color = t.sun.lerp(c.sun, _calm)
		_sun.light_energy = lerpf(t.sun_e, c.sun_e, _calm)
		_ground_mat.set_shader_parameter("sand", t.sand.lerp(c.sand, _calm))
		_ground_mat.set_shader_parameter("shade", t.shade.lerp(c.shade, _calm))
		_ground_mat.set_shader_parameter("swell", lerpf(t.get("swell", 1.0), 0.08, _calm))
	var rough := 1.0 - _calm
	if _boat.visible:
		_deck = 0.62 + sin(_clock * 1.7) * 0.1 * rough - sim.water * 0.16
		var turn := clampf(sim.target_x - sim.player_x, -1.5, 1.5)
		_boat.position = Vector3(sim.player_x, _deck - 0.62 + sim.height() * 1.9, 0.75)
		_boat.rotation = Vector3(sin(_clock * 1.7 + 0.8) * 0.05 * rough - sim.height() * 0.1, lerpf(_boat.rotation.y, -turn * 0.3, 1.0 - exp(-8.0 * dt)), sin(_clock * 1.3) * 0.06 * rough)
		_bilge.visible = sim.water > 0.04 and sim.state != "won"
		_bilge.position = _boat.position + Vector3(0, 0.34 + sim.water * 0.42, 0.1)
		_bilge.scale = Vector3(1.05 + sim.water * 0.15, 1.0, 2.5)
		_bilge.rotation.y = _boat.rotation.y
		if fmod(_clock, 0.12) < dt and sim.state == "run":
			for s in [-1.0, 1.0]:
				_puff(Vector3(sim.player_x + s * 1.1, 0.15, -1.6), Color(0.8, 0.92, 1.0), 0.7, 0.6, Vector3(s * 1.6, 0.9, 2.5))
	elif _sea and fmod(_clock, 0.25) < dt and sim.jump_t <= 0.0 and sim.state == "run": # cada paso deja un brillo en el agua
		_puff(Vector3(sim.player_x, 0.08, 0.2), Color(0.5, 0.8, 1.0), 1.5, 0.7, Vector3(0, 0.05, 2.2))
	if _escort.visible:
		var near := sim.state == "won" and boss_gone()
		var goal := Vector3(3.6, 0.0, 3.4) if near else Vector3(7.6, 0.0, -13.0)
		_escort.position = _escort.position.lerp(goal, 1.0 - exp(-1.2 * dt))
		_escort.position.y = sin(_clock * 1.5) * 0.3 * rough - 0.15
		_escort.rotation = Vector3(sin(_clock * 1.5 + 0.9) * 0.12 * rough, 0.5, sin(_clock * 1.1) * 0.13 * rough)
	if _rain.visible:
		_rain.position.x = sim.player_x * 0.5
		_rain.material_override.set_shader_parameter("amount", rough)
		_rain.visible = rough > 0.02
		_bolt_t -= dt
		for i in _bolts.size(): # relámpagos a lo lejos, sin destellos en toda la pantalla
			_bolts[i].material_override.albedo_color.a = clampf(_bolt_t, 0.0, 0.35) / 0.35 * 0.8 * rough if _bolt_t < 0.35 and i == int(_clock) % 2 else 0.0
		if _bolt_t <= 0.0:
			_bolt_t = randf_range(4.0, 8.0)
			for b in _bolts:
				b.position = Vector3(randf_range(-26, 26), 0, -62)
	elif _bolts[0].material_override.albedo_color.a > 0.0:
		for b in _bolts:
			b.material_override.albedo_color.a = 0.0
	_whale.visible = sim.fish_t > 0.0
	if _whale.visible:
		var f := 1.0 - sim.fish_t / Sim.FISH_TIME
		_whale.position = Vector3(lerpf(-11.0, 11.0, f), sin(f * PI) * 6.0 - 1.5, -9.0)
		_whale.rotation.z = cos(f * PI) * 0.85
		if randf() < 0.8:
			_puff(_whale.position + Vector3(randf_range(-1, 1), -0.8, 1), Color(0.75, 0.9, 1.0), 1.1, 0.6, Vector3(randf_range(-2, 2), -2.0, 0))
	# olas altas con paso y olas de lado a lado
	var n := 0
	if _cine.is_empty() or _cine.k == "heal":
		for s in sim.swells:
			if n < _surf.size():
				_place_surf(n, s.z, s.x, s.w, 2.3)
				n += 1
		if _sea:
			for z in sim.rings:
				if n < _surf.size():
					_place_surf(n, z, 0.0, 0.0, 1.25)
					n += 1
	while n < _surf.size():
		_surf[n].visible = false
		n += 1
	_update_pigs(dt)


func _place_surf(i: int, z: float, x: float, w: float, tall: float) -> void:
	var root := _surf[i]
	root.visible = true
	root.position.z = z
	var h := tall * clampf((z + 46.0) / 8.0, 0.1, 1.0)
	for k in 2:
		var wall: MeshInstance3D = root.get_child(k)
		var edge := x + (w + 0.35) * (1.0 if k else -1.0) if w > 0.0 else 0.0
		wall.position = Vector3(edge if k else -9.0, sin(_clock * 6.0 + k) * 0.05, 0)
		wall.scale = Vector3((9.0 - edge) if k else (edge + 9.0), h, 1.3)
	var path: MeshInstance3D = root.get_child(2)
	path.visible = w > 0.0
	path.position.x = x
	path.scale = Vector3(w * 3.0, 5.0, 1.0)


## La manada corre del monte al mar y cae por el despeñadero.
func _update_pigs(_dt: float) -> void:
	_pigs = _swap(_pigs)
	var on: bool = sim.level.get("finish", "") == "pigs" and sim.state == "won" and _boss_leave > 0.9 and _boss_leave < end_time() + 1.0
	_pigs.visible_instance_count = PIGS if on else 0
	if not on:
		return
	for i in PIGS:
		var go := (_boss_leave - 0.9) * (8.5 + (i % 5) * 0.5) - (i / 6) * 1.0 - 1.0
		var p := Vector3(11.0 - go, 0, -7.0 - (i % 6) * 1.15 - sin(i * 1.7) * 0.5)
		var drop := maxf(0.0, -6.4 - p.x)
		p.y = absf(sin(_clock * 9.0 + i)) * 0.16 - drop * drop * 0.35
		if drop > 2.0 and drop < 2.5:
			_puff(Vector3(p.x, 0.1, p.z), Color(0.85, 0.94, 1.0), 1.3, 0.7, Vector3(randf_range(-1, 1), 3.0, 0))
		_pigs.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(-minf(drop, 2.0) * 0.5, PI / 2, 0)).scaled(Vector3.ONE * 1.35), p))
		_pigs.set_instance_custom_data(i, Color(i * 0.37, 0, 0, 0))


func end_time() -> float:
	return 4.6 if sim.level.get("finish", "") == "pigs" else 1.6


## La pantalla de victoria espera a que termine la escena.
func end_shown() -> bool:
	return _boss_leave > end_time()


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
	_scene = t.get("scene", "desert")
	_ground_mat.set_shader_parameter("side_color", t.get("side", t.sand))
	_ground_mat.set_shader_parameter("side_mix", 0.85 if t.has("side") else 0.0)
	_ground_mat.set_shader_parameter("sea", 1.0 if _scene in ["shore", "tombs"] else 0.0)
	_ground_mat.set_shader_parameter("paved", 1.0 if _scene == "synagogue" else 0.0)
	for k in _scenery:
		for g in _scenery[k]:
			g.node.visible = k == _scene
	_net.visible = false
	_net_t = 1.0
	_boss.mesh = _boss_meshes[s.level.boss.kind]
	_start_sea(t)
	_boss.visible = false
	_boss_leave = 0.0
	_split = 0.0
	_boss.rotation = Vector3.ZERO
	_captive_free = false
	for c in _chains:
		c.visible = false
	_shield_t = 1.0
	_fight = 0.0
	_lift = 0.0
	_beam_t = 1.0
	for n in _gate_nodes + _orb_nodes + _pickup_nodes:
		n.queue_free()
	_gate_nodes.clear()
	_orb_nodes.clear()
	_pickup_nodes.clear()
	_angel_pos.clear()
	_followers.clear()
	for d in s.disciples:
		_followers.append({"p": Vector3(randf_range(-2, 2), 0, 5), "kind": 3 + DISCIPLES.find(d)})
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
	_update_scenery()
	_update_sea(dt)
	_update_net(dt)
	_update_jesus(dt, walking)
	_update_crowds(dt)
	_update_gates()
	_update_boss(dt)
	_update_orbs()
	_update_giants(dt)
	_update_pickups()
	_update_slashes()
	_update_rings()
	_update_gifts()
	_update_puffs(dt)
	_update_camera(dt)


func on_event(e: Dictionary) -> void:
	match e.k:
		"pop":
			if _puffs.size() < PUFFS - 4:
				var col := Color(0.8, 0.1, 0.2) if e.bad else Color(1.0, 0.72, 0.3)
				_puff(Vector3(e.x, 0.7, e.z), col, 0.95, 0.4, Vector3(randf_range(-0.6, 0.6), 2.4, 0))
		"net":
			_net_t = 0.0
			_net_from = Vector3(e.x, 0, 0)
			_net_w = e.w
			_shake = 0.25
		"heal", "call":
			for i in 36:
				_puff(Vector3(e.x, 0.2, e.z), Color(1.0, 0.85, 0.5), randf_range(0.25, 0.7), randf_range(0.8, 1.8),
					Vector3(randf_range(-1.2, 1.2), randf_range(0.8, 3.0), randf_range(-1.2, 1.2)))
			_puff(Vector3(e.x, 1.0, e.z), Color(1.0, 0.9, 0.65), 4.5, 1.3, Vector3.ZERO)
			_followers.append({"p": Vector3(e.x, 0, e.z), "kind": 3 + DISCIPLES.find(e.name) if e.k == "call" else int(absf(e.x) * 10.0) % 3})
			_cine = {"k": "heal", "t": 0.0, "d": 1.9, "p": Vector3(e.x, 0, e.z)}
		"armor":
			_cine = {"k": "armor", "t": 0.0, "d": 1.7}
			for i in 30:
				var a := randf() * TAU
				_puff(Vector3(sim.player_x + cos(a), randf_range(0.1, 2.2), sin(a)), Color(1.0, 0.85, 0.5), randf_range(0.2, 0.6), randf_range(0.6, 1.5), Vector3(-cos(a), 1.2, -sin(a)))
		"giant_here":
			if _cine.is_empty():
				_cine = {"k": "giant", "t": 0.0, "d": 1.5, "p": Vector3(e.x, 0, e.z)}
			_shake = 0.4
		"giant_down":
			_shake = 0.5
			for i in 46:
				_puff(Vector3(e.x, randf_range(0.5, 3.5), e.z), Color(1.0, 0.75, 0.4) if i % 3 else Color(0.8, 0.15, 0.2), randf_range(0.5, 1.9), randf_range(0.4, 1.2),
					Vector3(randf_range(-5, 5), randf_range(0, 6), randf_range(-4, 3)))
		"slam":
			_shake = 0.7 if e.hit else 0.4
			for i in 18:
				_puff(Vector3(e.x + randf_range(-1.6, 1.6), 0.2, 0.2), Color(0.85, 0.6, 0.4), randf_range(0.6, 1.4), randf_range(0.3, 0.8), Vector3(randf_range(-4, 4), randf_range(0.5, 3), randf_range(-2, 2)))
		"prophet":
			for i in 40:
				_puff(Vector3(e.x, 0.2, e.z), Color(1.0, 0.85, 0.5), randf_range(0.3, 0.9), randf_range(0.8, 1.8), Vector3(randf_range(-1.4, 1.4), randf_range(1.0, 4.0), randf_range(-1.4, 1.4)))
			_followers.append({"p": Vector3(e.x, 0, e.z), "kind": PROPHET_KIND[e.who]})
			_cine = {"k": "heal", "t": 0.0, "d": 1.9, "p": Vector3(e.x, 0, e.z)}
		"coin":
			for i in 5:
				_puff(Vector3(sim.player_x + randf_range(-0.5, 0.5), 1.0, -0.4), Color(1.0, 0.85, 0.35), randf_range(0.2, 0.5), 0.5, Vector3(randf_range(-1, 1), randf_range(1.5, 3.5), 0))
		"rescue":
			_shake = 0.15
		"rescued":
			for i in 40:
				_puff(Vector3(e.x, 0.2, e.z), Color(0.8, 0.95, 1.0) if i % 2 else Color(1.0, 0.88, 0.55), randf_range(0.3, 0.9), randf_range(0.8, 1.6), Vector3(randf_range(-1.6, 1.6), randf_range(1.0, 4.0), randf_range(-1.6, 1.6)))
			_followers.append({"p": Vector3(e.x, 0, e.z), "kind": 3})
			_cine = {"k": "heal", "t": 0.0, "d": 2.2, "p": Vector3(e.x, 0, e.z)}
		"sink":
			for i in range(_followers.size() - 1, -1, -1):
				if _followers[i].kind == 3:
					_followers.remove_at(i)
		"swell_hit":
			if e.hit:
				_shake = 0.5
			for i in 26 if e.hit else 8:
				_puff(Vector3(e.x + randf_range(-1.6, 1.6), randf_range(0.2, 1.6), 0.2), Color(0.8, 0.93, 1.0), randf_range(0.5, 1.4), randf_range(0.4, 0.9), Vector3(randf_range(-3, 3), randf_range(1, 5), randf_range(-1, 3)))
		"bail":
			for s in [-1.0, 1.0]:
				for i in 3:
					_puff(Vector3(sim.player_x + s * 0.9, 1.3, randf_range(0, 2)), Color(0.7, 0.9, 1.0), randf_range(0.4, 0.8), 0.6, Vector3(s * randf_range(2, 4), randf_range(1.5, 3.0), 0))
		"splash":
			_shake = 0.6
			for i in 90:
				_puff(Vector3(randf_range(-4.5, 4.5), 0.2, randf_range(-16.0, -3.0)), Color(0.75, 0.92, 1.0), randf_range(0.8, 2.2), randf_range(0.5, 1.2), Vector3(randf_range(-2, 2), randf_range(2, 8), randf_range(-1, 2)))
		"split", "shuffle", "unsplit":
			_shake = 0.25
			for x in Sim.LANES:
				for i in 10:
					_puff(Vector3(x + randf_range(-0.8, 0.8), randf_range(0.2, 3.5), sim.boss.z), Color(0.35, 0.1, 0.45), randf_range(0.8, 1.9), randf_range(0.4, 0.9), Vector3(randf_range(-1.5, 1.5), randf_range(0, 2), 0))
		"fire":
			for i in 70: # llueve fuego
				_puff(Vector3(e.x + randf_range(-2.6, 2.6), randf_range(4.0, 13.0), e.z + randf_range(-2.0, 2.0)), Color(1.0, randf_range(0.3, 0.7), 0.1), randf_range(1.0, 2.4), randf_range(0.8, 1.1), Vector3(0, -15.0, 0))
		"burn":
			_shake = 0.6
			_beam_t = 0.0
			_beam.material_override.albedo_color = Color(1.0, 0.5, 0.1, 0.7)
			_beam.material_override.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
			_beam.position = Vector3(e.x, 18.0, e.z)
			for i in 60:
				var a := randf() * TAU
				_puff(Vector3(e.x + cos(a) * randf() * 3.0, 0.3, e.z + sin(a) * randf() * 3.0), Color(1.0, randf_range(0.3, 0.75), 0.1), randf_range(0.8, 2.4), randf_range(0.5, 1.3), Vector3(cos(a) * 2.5, randf_range(1.5, 6.0), sin(a) * 2.5))
		"lions":
			_shake = 0.3
		"fast":
			_shake = 0.6
			for i in 110: # estalla un anillo de luz
				var a := TAU * i / 110.0
				_puff(Vector3(e.x, 0.8, 0), Color(1.0, 0.9, 0.55) if i % 2 else Color(0.75, 0.9, 1.0), randf_range(1.0, 2.6), randf_range(0.9, 1.5), Vector3(cos(a) * 11.0, randf_range(0.0, 2.5), sin(a) * 16.0))
		"word":
			_cine = {"k": "word", "t": 0.0, "d": 1.8}
			for i in 30:
				var a := randf() * TAU
				_puff(Vector3(sim.player_x + cos(a) * 1.4, randf_range(0.1, 2.4), sin(a) * 1.4), Color(1.0, 0.88, 0.55), randf_range(0.2, 0.7), randf_range(0.8, 1.8), Vector3(0, randf_range(0.6, 2.2), 0))
		"word_fx":
			_shake = 0.4
			if e.power == "beam":
				_beam_t = 0.0
				_beam.material_override.albedo_color = Color(1.0, 0.85, 0.45, 0.6)
				_beam.material_override.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
				_beam.position = Vector3(e.x, 18.0, e.z)
			for i in 70: # ola de luz por todo el camino
				_puff(Vector3(randf_range(-4.6, 4.6), randf_range(0.2, 2.0), randf_range(-22.0, 0.0)), Color(1.0, 0.88, 0.5), randf_range(0.6, 1.9), randf_range(0.5, 1.3), Vector3(0, randf_range(0.5, 2.5), -4.0))
		"pray", "prayed":
			for i in 24:
				var a := randf() * TAU
				_puff(Vector3(sim.player_x + cos(a) * 1.6, 0.1, sin(a) * 1.6), Color(1.0, 0.9, 0.6), randf_range(0.3, 0.8), randf_range(0.8, 1.8), Vector3(0, randf_range(1.5, 4.0), 0))
		"praise":
			for i in 60:
				_puff(Vector3(randf_range(-4.5, 4.5), randf_range(0.5, 4.0), randf_range(-16.0, 1.0)), Color(0.65, 0.85, 1.0) if i % 2 else Color(1.0, 0.9, 0.6), randf_range(0.5, 1.5), randf_range(1.0, 2.8), Vector3(0, 0.8, 0))
		"ring":
			_shake = 0.35
		"ring_hit":
			_shake = 0.5 if e.hit else 0.1
		"block":
			_shield_t = 0.0
			_shake = 0.2
		"saved":
			_shield_t = 0.0
			for i in 30:
				_puff(Vector3(sim.player_x, 1.9, 0), Color(1.0, 0.9, 0.6), randf_range(0.4, 1.4), randf_range(0.5, 1.3), Vector3(randf_range(-3, 3), randf_range(-1, 4), randf_range(-3, 3)))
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


## Menos trabajo para teléfonos con poca capacidad: sin sombra dinámica, brillo ni suavizado, y 3D a menor resolución.
func set_light(on: bool) -> void:
	_sun.shadow_enabled = not on
	_env.glow_enabled = not on
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED if on else Viewport.MSAA_2X
	get_viewport().scaling_3d_scale = 0.7 if on else 1.0


func boss_gone() -> bool:
	return _boss_leave > 1.6


# --- construcción ---

func _crowd_mat(shoulder: float, hip: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/crowd.gdshader")
	m.set_shader_parameter("shoulder", shoulder)
	m.set_shader_parameter("hip", hip)
	return m


func _still_mat() -> ShaderMaterial:
	var m := _crowd_mat(1.0, 0.5)
	m.set_shader_parameter("walk", 0.0)
	m.set_shader_parameter("rim", Color(1, 1, 1, 0.0))
	m.set_shader_parameter("glow", 1.7)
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


func _flat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = c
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


## Dos copias de cada multitud: se escribe en una mientras la gráfica todavía lee la otra.
func _multi(mesh: Mesh, mat: Material, count: int, colors := false) -> MultiMesh:
	var a := _instances(mesh, count, colors)
	var b := _instances(mesh, count, colors)
	var n := MultiMeshInstance3D.new()
	n.multimesh = a
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3(-20, -2, -70), Vector3(40, 20, 90))
	add_child(n)
	_twins[a] = [b, n]
	_twins[b] = [a, n]
	return a


func _swap(mm: MultiMesh) -> MultiMesh:
	var t: Array = _twins[mm]
	t[1].multimesh = t[0]
	return t[0]


func _instances(mesh: Mesh, count: int, colors: bool) -> MultiMesh:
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
	p.subdivide_width = 79 # para que el mar tenga olas
	p.subdivide_depth = 86
	g.mesh = p
	g.position.z = -45
	g.material_override = _ground_mat
	add_child(g)


func _build_scenery() -> void:
	_rock_mat.vertex_color_use_as_albedo = true
	_rock_mat.roughness = 1.0
	_rock_mat.metallic_specular = 0.0
	var flat := _still_mat()
	var rng := RandomNumberGenerator.new()
	rng.seed = 40
	var rocks: Array[ArrayMesh] = []
	for k in 3:
		rocks.append(MeshFactory.rock(k * 11 + 3))
	for k in 3:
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
			items.append({"b": Basis(Vector3.UP, rng.randf() * TAU).scaled(s), "p": Vector3(x * side, 0, (i + k / 3.0) * 82.0 / 42.0)})
		_add_scenery("desert", rocks[k], _rock_mat, items)

	# sides: -1 izquierda, 1 derecha, 0 ambos. face: la puerta mira al camino.
	var put := func(scene: String, mesh: Mesh, mat: Material, count: int, side: int, x0: float, x1: float, s0: float, s1: float, face := false, tall := 1.0, y := 0.0) -> void:
		var items := []
		for i in count:
			var sd := float(side) if side != 0 else (-1.0 if i % 2 else 1.0)
			var sc := rng.randf_range(s0, s1)
			var yaw := (0.0 if sd < 0.0 else PI) + (rng.randf_range(-0.12, 0.12) if face else rng.randf() * TAU)
			items.append({"b": Basis(Vector3.UP, yaw).scaled(Vector3(sc, sc * tall, sc)),
				"p": Vector3(rng.randf_range(x0, x1) * sd, y, (i + rng.randf_range(-0.12, 0.12)) * 82.0 / count)})
		_add_scenery(scene, mesh, mat, items)
	var olive := MeshFactory.olive()
	var palm := MeshFactory.palm()
	var jars := MeshFactory.jars()
	var grass := MeshFactory.grass()
	put.call("shore", rocks[0], _rock_mat, 14, 1, 24.0, 30.0, 8.0, 12.0, false, 0.7)
	put.call("shore", rocks[1], _rock_mat, 12, -1, 38.0, 46.0, 9.0, 14.0, false, 0.6)
	put.call("shore", rocks[2], _rock_mat, 16, -1, 5.2, 6.6, 0.25, 0.55, false, 0.7)
	put.call("shore", olive, flat, 13, 1, 7.0, 12.0, 1.0, 1.6)
	put.call("shore", palm, flat, 8, 1, 5.8, 6.6, 0.9, 1.25)
	put.call("shore", MeshFactory.house(false), flat, 5, 1, 13.0, 16.0, 1.0, 1.3, true)
	put.call("shore", MeshFactory.boat(), flat, 8, -1, 8.2, 12.0, 1.0, 1.35, false, 1.0, -0.35)
	put.call("shore", grass, flat, 44, 1, 4.7, 9.0, 0.8, 1.6)
	put.call("village", MeshFactory.house(true), flat, 22, 0, 7.6, 8.4, 1.0, 1.3, true)
	put.call("village", MeshFactory.house(false), flat, 18, 0, 12.5, 15.0, 1.2, 1.7, true)
	put.call("village", rocks[0], _rock_mat, 14, 0, 26.0, 32.0, 9.0, 13.0, false, 0.75)
	put.call("village", palm, flat, 10, 0, 5.3, 5.8, 0.9, 1.3)
	put.call("village", jars, flat, 18, 0, 4.9, 5.4, 0.8, 1.2)
	put.call("village", MeshFactory.lamp(), flat, 12, 0, 4.7, 5.0, 0.8, 0.95)
	put.call("synagogue", MeshFactory.column(), flat, 20, 0, 5.6, 5.6, 1.15, 1.15, true)
	put.call("synagogue", MeshFactory.wall(), flat, 20, 0, 9.0, 9.0, 1.0, 1.0, true, 1.2)
	put.call("synagogue", MeshFactory.lamp(), flat, 18, 0, 4.7, 4.8, 1.0, 1.1)
	put.call("synagogue", jars, flat, 8, 0, 6.9, 7.3, 0.9, 1.2)
	put.call("sea", rocks[0], _rock_mat, 9, 0, 9.0, 15.0, 1.2, 2.6, false, 0.9, -0.5)
	put.call("sea", rocks[1], _rock_mat, 12, 0, 36.0, 48.0, 9.0, 14.0, false, 0.5)
	put.call("sea", rocks[2], _rock_mat, 7, 0, 6.5, 8.0, 0.5, 0.9, false, 0.8, -0.3)
	put.call("tombs", MeshFactory.tomb(), flat, 9, 1, 8.0, 9.2, 1.0, 1.25, true)
	put.call("tombs", rocks[1], _rock_mat, 16, 1, 12.5, 17.0, 4.0, 7.0, false, 1.3)
	put.call("tombs", rocks[0], _rock_mat, 14, 1, 24.0, 30.0, 9.0, 13.0, false, 1.1)
	put.call("tombs", rocks[2], _rock_mat, 22, 1, 5.0, 6.2, 0.25, 0.6)
	put.call("tombs", rocks[2], _rock_mat, 16, -1, 5.2, 6.4, 0.3, 0.7, false, 0.8)
	put.call("tombs", rocks[1], _rock_mat, 12, -1, 38.0, 46.0, 9.0, 14.0, false, 0.6)
	put.call("tombs", MeshFactory.dead_tree(), flat, 9, 1, 5.6, 7.0, 0.9, 1.4)


func _add_scenery(scene: String, mesh: Mesh, mat: Material, items: Array) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = items.size()
	for i in items.size():
		mm.set_instance_color(i, Color.WHITE)
		mm.set_instance_custom_data(i, Color(0, 0, 0, 0))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = mat
	n.custom_aabb = AABB(Vector3(-60, -5, -90), Vector3(120, 40, 120))
	n.visible = false
	add_child(n)
	if not _scenery.has(scene):
		_scenery[scene] = []
	var laps := PackedInt32Array()
	laps.resize(items.size())
	laps.fill(-1)
	_scenery[scene].append({"mm": mm, "node": n, "items": items, "laps": laps})


# --- cada cuadro ---

func _update_scenery() -> void:
	for g in _scenery[_scene]:
		# se mueve el nodo entero; cada pieza solo se reescribe al dar la vuelta, detrás de la cámara
		g.node.position.z = _scroll
		g.node.custom_aabb = AABB(Vector3(-60, -5, -90 - _scroll), Vector3(120, 40, 120))
		for i in g.items.size():
			var p: Vector3 = g.items[i].p
			var lap := int(floor((p.z + _scroll) / LOOP))
			if lap != g.laps[i]:
				g.laps[i] = lap
				g.mm.set_instance_transform(i, Transform3D(g.items[i].b, Vector3(p.x, p.y, p.z - lap * LOOP - 68.0)))


func _update_net(dt: float) -> void:
	_net_t += dt / 0.75
	_net.visible = _net_t < 1.0
	if _net.visible:
		var f := 1.0 - pow(1.0 - _net_t, 2.5)
		_net.position = Vector3(_net_from.x, 0.9 + sin(f * PI) * 1.6, lerpf(-1.0, -7.0, f))
		_net.scale = Vector3(_net_w * 2.0, 1.0, 13.0) * lerpf(0.25, 1.0, f)
		_net.material_override.set_shader_parameter("fade", 1.0 - pow(_net_t, 3.0))


func _update_jesus(dt: float, walking: bool) -> void:
	_jesus.position.x = sim.player_x
	_jesus.position.y = sim.height() * 1.9 + _deck
	_pray_glow.visible = sim.praying > 0.0
	_pray_glow.material_override.albedo_color.a = 0.5 + sin(_clock * 6.0) * 0.15
	_jesus_mat.set_shader_parameter("walk", move_toward(_jesus_mat.get_shader_parameter("walk") if _jesus_mat.get_shader_parameter("walk") != null else 1.0, 1.0 if walking else 0.12, dt * 4.0))
	var yaw := 0.0
	var arm := 1.25
	if _cine.get("k") == "heal":
		var d: Vector3 = _cine.p - _jesus.position
		yaw = atan2(-d.x, -d.z)
		arm = 1.0
	elif _cine.get("k") == "armor":
		arm = 2.3
	elif sim.state == "won" and boss_gone():
		arm = 2.4
	elif sim.praying > 0.0 or sim.stun > 0.0 or _cine.get("k") == "word":
		arm = 2.5
	elif sim.state == "bind":
		arm = 1.7
	_jesus.rotation.y = lerp_angle(_jesus.rotation.y, yaw, 1.0 - exp(-7.0 * dt))
	var cur: Variant = _jesus_mat.get_shader_parameter("raise_r")
	_jesus_mat.set_shader_parameter("raise_r", lerpf(cur if cur != null else 0.0, arm, 1.0 - exp(-6.0 * dt)))
	_jesus_mat.set_shader_parameter("raise_l", 2.4 if (sim.state == "won" and boss_gone()) or sim.praying > 0.0 or sim.stun > 0.0 else 0.0)
	for piece in _armor:
		_armor[piece].visible = sim.has(piece)
	if _cine.get("k") == "heal" or not sim._asking.is_empty():
		_armor["espada"].visible = false # nunca apunta a una persona
	_shield_t += dt * 1.8
	_beam_t += dt / 1.3
	_beam.visible = _beam_t < 1.0
	_beam.scale = Vector3(1, 1, 1) * lerpf(3.2, 1.2, clampf(_beam_t, 0.0, 1.0))
	_beam.material_override.albedo_color.a = 0.6 * (1.0 - _beam_t)
	_dome.visible = sim.guard > 0.0 and _cine.is_empty() and sim.state == "run"
	_dome.position = Vector3(sim.player_x, 0.4, 0.5)
	_dome.scale = Vector3.ONE * (sim.radius() * 1.15 + 1.1 + sin(_clock * 5.0) * 0.06)
	_bubble.visible = _shield_t < 1.0
	_bubble.material_override.albedo_color.a = 1.0 - _shield_t
	_bubble.scale = Vector3.ONE * lerpf(0.5, 1.2, _shield_t)
	_ring.position = Vector3(sim.player_x, 0.05, 0)


func _update_crowds(dt: float) -> void:
	_demons = _swap(_demons)
	_angels = _swap(_angels)
	_shots = _swap(_shots)
	_blobs = _swap(_blobs)
	for k in _people.size():
		_people[k] = _swap(_people[k])
	var blob := 0
	var n := 0 if _cine.get("k") in ["armor", "giant", "word"] else sim.ex.size() # nada delante en los acercamientos
	_demons.visible_instance_count = n
	var flip := Basis(Vector3.UP, PI)
	for i in n:
		var ph := sim.ephase[i]
		var s := (0.88 + ph * 0.28) * sim.esize[i]
		var p := Vector3(sim.ex[i], 0.75 + sin(_clock * 4.0 + ph * TAU) * 0.22 if _sea else 0.0, sim.ez[i]) # sobre el mar vuelan
		_demons.set_instance_transform(i, Transform3D(flip.scaled(Vector3(s, s, s)), p))
		_demons.set_instance_custom_data(i, Color(ph, 0, 0, 0))
		_blobs.set_instance_transform(blob, Transform3D(Basis.from_scale(Vector3(0.95 * sim.esize[i], 1, 0.8 * sim.esize[i])), Vector3(p.x, 0.03, p.z)))
		blob += 1

	while _angel_pos.size() < sim.angels:
		_angel_pos.append(Vector2(sim.player_x + randf_range(-3, 3), 6.0))
	if _angel_pos.size() > sim.angels:
		_angel_pos.resize(sim.angels)
	var spread := sim.radius()
	var back := 3.2 if _cine.get("k") in ["heal", "armor", "word"] or not sim._asking.is_empty() or (sim.state == "won" and boss_gone()) else 0.0 # despejar la vista de Jesús
	var angel_size := lerpf(0.82, 0.62, minf(sim.angels / 80.0, 1.0))
	_angels.visible_instance_count = sim.angels
	for i in sim.angels:
		var a := i * 2.39996
		var r := 0.75 + spread * 1.15 * sqrt((i + 0.5) / maxf(sim.angels, 12.0))
		var goal := Vector2(clampf(sim.player_x + cos(a) * r, -4.6, 4.6), 0.55 + sin(a) * r * 0.85 + back)
		_angel_pos[i] = _angel_pos[i].lerp(goal, 1.0 - exp(-(5.0 + (i % 5)) * dt))
		var ph := fposmod(i * 0.618, 1.0)
		var p := Vector3(_angel_pos[i].x, 0.28 + _deck * 1.3 + sin(_clock * 2.2 + ph * TAU) * 0.1 + sim.height() * 1.6, _angel_pos[i].y)
		_angels.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * angel_size), p))
		_angels.set_instance_custom_data(i, Color(ph, 0, 0, 0))
		_blobs.set_instance_transform(blob, Transform3D(Basis.from_scale(Vector3(0.9, 1, 0.8)), Vector3(p.x, 0.03, p.z)))
		blob += 1

	if not sim.boss.is_empty() and _boss.visible and _boss_leave == 0.0:
		_blobs.set_instance_transform(blob, Transform3D(Basis.from_scale(Vector3(8.0, 1, 6.5)), Vector3(sim.boss.x, 0.05, sim.boss.z)))
		blob += 1
	for g in sim.giants if not _cine.get("k") in ["armor", "word"] else []:
		_blobs.set_instance_transform(blob, Transform3D(Basis.from_scale(Vector3(3.6, 1, 3.0)), Vector3(g.x, 0.04, g.z)))
		blob += 1

	var counts := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	var place := func(k: int, t: Transform3D, custom: Color) -> void:
		if counts[k] < 8:
			_people[k].set_instance_transform(counts[k], t)
			_people[k].set_instance_custom_data(counts[k], custom)
			counts[k] += 1
	var shown: Array[Dictionary] = []
	shown.assign(sim.people)
	if not sim._asking.is_empty():
		shown.append(sim._asking)
	var tag := 0
	var bed := 0
	for pr in shown:
		var who: String = pr.get("name", "")
		var top := 1.75
		if pr.get("call", false):
			var yaw := atan2(-(sim.player_x - pr.x), pr.z)
			if pr.has("prophet"):
				place.call(PROPHET_KIND[pr.prophet], Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * 1.25), Vector3(pr.x, 0, pr.z)), Color(0, 0, 0, 0))
				_place_mat(bed, pr, false)
				bed += 1
				top = 2.9
			elif pr.has("sink"): # hundido hasta el pecho y con los brazos en alto
				var deep: float = -0.55 - pr.sink * 0.65 + sin(_clock * 3.0) * 0.08
				if sim.state == "rescue":
					deep = lerpf(-0.9, 0.0, sim.bind_progress)
				place.call(3, Transform3D(Basis.from_euler(Vector3(0, yaw, sin(_clock * 5.0) * 0.1)).scaled(Vector3.ONE * 1.25), Vector3(pr.x, deep, pr.z)), Color(0, 0, 2.6 + sin(_clock * 8.0) * 0.3, 0))
				_place_mat(bed, pr, false)
				bed += 1
				top = 2.3
				who = "¡Pedro!"
				if randf() < 0.3:
					_puff(Vector3(pr.x + randf_range(-0.7, 0.7), 0.1, pr.z), Color(0.8, 0.93, 1.0), 0.6, 0.5, Vector3(randf_range(-1, 1), 2.0, 0))
			else:
				if _sea: # camina sobre el agua, en un círculo de luz
					_place_mat(bed, pr, false)
					bed += 1
				place.call(3 + DISCIPLES.find(who), Transform3D(Basis(Vector3.UP, yaw), Vector3(pr.x, 0, pr.z)), Color(0, 0, 0, 0))
				top = 2.45
		elif who in ["Paralítico", "Suegra de Pedro"]:
			place.call(int(absf(pr.x) * 10.0) % 3, Transform3D(Basis.from_euler(Vector3(PI / 2, 0.5, 0)).scaled(Vector3.ONE * 1.3), Vector3(pr.x - 0.55, 0.45, pr.z - 1.0)), Color(0, 1, 0, 0))
			top = 1.5
			_place_mat(bed, pr, true)
			bed += 1
		else:
			place.call(int(absf(pr.x) * 10.0) % 3, Transform3D(Basis.from_euler(Vector3(-0.35, PI + 0.3, 0.0)).scaled(Vector3.ONE * 1.3), Vector3(pr.x, -0.3, pr.z)), Color(0, 1, 0, 0))
			top = 2.6
			_place_mat(bed, pr, false)
			bed += 1
			if who == "":
				who = "Enfermo"
		_blobs.set_instance_transform(blob, Transform3D(Basis.from_scale(Vector3(1.3, 1, 1.3)), Vector3(pr.x, 0.03, pr.z)))
		blob += 1
		if who != "" and tag < _names.size():
			_names[tag].text = who
			_names[tag].position = Vector3(pr.x, top, pr.z)
			_names[tag].visible = sim.state == "run"
			tag += 1
	while bed < _mats.size():
		_mats[bed].visible = false
		bed += 1
	while tag < _names.size():
		_names[tag].visible = false
		tag += 1
	var all_up: bool = sim.praying > 0.0 or sim.stun > 0.0 or _cine.get("k") == "word" or (sim.state == "won" and boss_gone())
	_lift = lerpf(_lift, 2.4 if all_up else 0.0, 1.0 - exp(-6.0 * dt))
	for i in _followers.size():
		var fo := _followers[i]
		var goal := Vector3(clampf(sim.player_x + (-1.0 if i % 2 else 1.0) * (0.55 if _deck > 0.0 else 0.85), -4.2, 4.2), _deck, (0.95 if _deck > 0.0 else 1.3) + (i / 2) * (0.75 if _deck > 0.0 else 1.0))
		var greeting: bool = _cine.get("k") == "heal" and i == _followers.size() - 1
		if greeting:
			goal = fo.p
		fo.p = fo.p.lerp(goal, 1.0 - exp(-3.0 * dt))
		if _deck > 0.0 and not greeting: # en la barca nadie se queda atrás
			fo.p.x = lerpf(fo.p.x, goal.x, 1.0 - exp(-30.0 * dt))
		place.call(fo.kind, Transform3D(Basis(Vector3.UP, atan2(-(sim.player_x - fo.p.x), fo.p.z)) if greeting else Basis.IDENTITY, fo.p + Vector3(0, sim.height() * 1.9, 0)), Color(i * 0.37, 0, _lift, 0)) # saltan, oran y alaban con Jesús
		_blobs.set_instance_transform(blob, Transform3D(Basis.from_scale(Vector3(1.0, 1, 0.9)), Vector3(fo.p.x, fo.p.y + 0.03, fo.p.z)))
		blob += 1
	if sim.level.get("captive", false) and not sim.boss.is_empty() and not _captive_free:
		var bp := _boss.position if _boss_leave == 0.0 else Vector3(sim.boss.x, 0, sim.boss.z)
		var cp := Vector3(bp.x, 0, bp.z + 1.7)
		place.call(CAPTIVE_KIND, Transform3D(Basis.from_euler(Vector3(-0.35, PI, sin(_clock * 7.0) * 0.08)), cp - Vector3(0, 0.25, 0)), Color(0, 1, 0, 0))
		if boss_gone():
			_captive_free = true
			_followers.insert(0, {"p": cp, "kind": CAPTIVE_KIND}) # al lado de Jesús en la victoria
	for k in counts.size():
		_people[k].visible_instance_count = counts[k]
	_blobs.visible_instance_count = blob

	_shots.visible_instance_count = sim.sx.size()
	var sw := 0.42 + minf(sim.power - 1.0, 1.5) * 0.16
	for i in sim.sx.size():
		_shots.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(sw, 1, 2.3)), Vector3(sim.sx[i], 0.85, sim.sz[i])))
		_shots.set_instance_color(i, Color(1.0, 0.72, 0.25, 0.85))


func _place_mat(i: int, pr: Dictionary, lying: bool) -> void:
	if i >= _mats.size():
		return
	_mats[i].visible = true
	_mats[i].position = Vector3(pr.x, 0, pr.z)
	_mats[i].get_child(1).visible = lying
	_mats[i].get_child(0).scale = Vector3.ONE * (1.0 + sin(_clock * 4.0) * 0.12)


func _update_gifts() -> void:
	_coins = _swap(_coins)
	var n := mini(sim.coins.size(), 48) if _cine.is_empty() and sim.state == "run" else 0 # no tapan las escenas de cerca
	_coins.visible_instance_count = n
	for i in n:
		var c := sim.coins[i]
		_coins.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(PI / 2, 0, 0)).rotated(Vector3.UP, _clock * 3.0 + c.z * 0.3), Vector3(c.x, 0.85 + sin(_clock * 3.0 + i) * 0.08, c.z)))
	for i in _lions.size():
		var li := _lions[i]
		li.visible = i < sim.beasts.size()
		if li.visible:
			li.position = Vector3(sim.beasts[i].x, absf(sin(_clock * 11.0 + i)) * 0.45, sim.beasts[i].z)
			_puff(li.position + Vector3(0, 0.8, 1.2), Color(1.0, 0.75, 0.3), 0.8, 0.45, Vector3(0, 0.6, 1.0))


func _update_rings() -> void:
	for i in _ring_nodes.size():
		var n := _ring_nodes[i]
		n.visible = i < sim.rings.size() and _cine.is_empty() and not _sea
		if n.visible:
			n.position = Vector3(0, 0, sim.rings[i])
			n.scale.y = 1.0 + sin(_clock * 20.0) * 0.25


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
		node.visible = _cine.get("k") != "armor"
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
	var size: float = BOSS_SIZES[k]
	_boss.scale = Vector3.ONE * size
	_split = lerpf(_split, 1.0 if sim.boss.get("split", false) else 0.0, 1.0 - exp(-7.0 * dt))
	size *= lerpf(1.0, 0.5, _split)
	_boss.scale = Vector3.ONE * size
	_boss.position = Vector3(sim.boss.x, (-0.5 - sin(_clock * 1.6) * 0.35) if k == 6 else 0.0, sim.boss.z)
	if k == 6: # el cuello se mece y embiste
		_boss.rotation.z = sin(_clock * 1.1) * 0.08
		_boss.rotation.x = -0.06 + sin(_clock * 1.9) * 0.06
	var free := 0
	for x in Sim.LANES: # las sombras ocupan los otros lugares
		if sim.boss.get("split", false) and sim.state == "run" and free < _decoys.size() and x != Sim.LANES[sim.boss.lane]:
			var d := _decoys[free]
			d.visible = true
			d.scale = Vector3.ONE * size
			d.rotation.y = PI
			d.position = Vector3(x, 0, sim.boss.z - 0.3)
			free += 1
	while free < _decoys.size():
		_decoys[free].visible = false
		free += 1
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


func _update_giants(dt: float) -> void:
	for i in _giants.size():
		var node := _giants[i]
		node.visible = i < sim.giants.size() and not _cine.get("k") in ["armor", "word"]
		var mark := _giant_marks[i]
		mark.visible = node.visible and sim.giants[i].get("wind", 0.0) > 0.0
		if mark.visible:
			mark.position = Vector3(sim.giants[i].tx, 0.08, 0)
			mark.material_override.albedo_color.a = 0.42 + sin(_clock * 18.0) * 0.16
		if not node.visible:
			continue
		var g := sim.giants[i]
		var mesh := _giant_meshes[GIANTS.get(g.name, 0)]
		if node.mesh != mesh:
			node.mesh = mesh
		node.position = Vector3(g.x, -1.1 if _sea else 0.0, g.z) # en el mar, con el agua a las rodillas
		var m: ShaderMaterial = node.material_override
		m.set_shader_parameter("flash", Color(1.0, 0.75, 0.4, g.hit * 0.25))
		var up := 0.4
		var down: bool = g.push > 0.0 or g.get("tired", 0.0) > 0.0
		if down:
			up = 0.9 # la maza ya cayó
		elif g.get("wind", 0.0) > 0.0:
			up = 2.7
		var cur: Variant = m.get_shader_parameter("raise_r")
		m.set_shader_parameter("raise_r", lerpf(cur if cur != null else 0.4, up, 1.0 - exp((-16.0 if down else -7.0) * dt)))
		node.rotation.x = -0.3 if g.get("tired", 0.0) > 0.0 else (0.16 if g.push > 0.0 else 0.0)
		m.set_shader_parameter("walk", 0.1 if g.get("wind", 0.0) > 0.0 or g.get("tired", 0.0) > 0.0 else 1.0)


func _update_pickups() -> void:
	while _pickup_nodes.size() > sim.pickups.size():
		_pickup_nodes.pop_front().queue_free()
	while _pickup_nodes.size() < sim.pickups.size():
		var piece: String = sim.pickups[_pickup_nodes.size()].piece
		var root := Node3D.new()
		var spin := Node3D.new()
		spin.position.y = 1.35
		root.add_child(spin)
		var item := MeshInstance3D.new()
		item.mesh = _armor_meshes[piece]
		var m := _crowd_mat(1.4, 0.5)
		m.set_shader_parameter("walk", 0.0)
		m.set_shader_parameter("rim", Color(1.0, 0.9, 0.6, 0.9))
		item.material_override = m
		var box: AABB = item.mesh.get_aabb()
		var size := 1.5 / maxf(box.size.y, maxf(box.size.x, box.size.z))
		item.scale = Vector3.ONE * size
		item.position = -box.get_center() * size
		if piece == "espada": # de pie, con la punta arriba
			item.rotation.x = PI / 2
			item.position = -(Basis(Vector3.RIGHT, PI / 2) * box.get_center()) * size
		spin.add_child(item)
		var beam := _glow_quad(3.4, Color(1.0, 0.8, 0.4, 0.5))
		beam.material_override.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		beam.position.y = 1.35
		root.add_child(beam)
		var pool := _glow_quad(3.6, Color(1.0, 0.75, 0.35, 0.6))
		pool.rotation.x = -PI / 2
		pool.position.y = 0.06
		root.add_child(pool)
		var l := Label3D.new()
		l.text = Levels.ARMOR[piece].name
		l.font = _label_font
		l.font_size = 60
		l.pixel_size = 0.0085
		l.outline_size = 18
		l.modulate = Color(1.0, 0.9, 0.65)
		l.outline_modulate = Color(0.1, 0.04, 0.05, 0.9)
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.position.y = 2.75
		root.add_child(l)
		add_child(root)
		_pickup_nodes.append(root)
	for i in sim.pickups.size():
		var p := sim.pickups[i]
		_pickup_nodes[i].position = Vector3(p.x, sin(_clock * 2.5) * 0.12, p.z)
		_pickup_nodes[i].get_child(0).rotation.y = _clock * 1.6
		_pickup_nodes[i].visible = _cine.is_empty()


func _update_slashes() -> void:
	for i in _slash_nodes.size():
		var n := _slash_nodes[i]
		n.visible = i < sim.slashes.size() and _cine.is_empty()
		if n.visible:
			var s := sim.slashes[i]
			n.position = Vector3(s.x, 0.95, s.z)
			n.material_override.albedo_color.a = clampf((s.z + Sim.SHOT_RANGE) / 6.0, 0.0, 0.9)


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
		_orb_nodes[i].get_child(0).position = Vector3(lerpf(o.x0, o.x, f), (3.0 if o.get("fire", false) else 6.0) * (1.0 - f) + 0.4 * f + sin(f * PI) * 4.0, lerpf(o.z0, 0.0, f))
		var fire: bool = o.get("fire", false) # dardos de los gigantes
		var ball: MeshInstance3D = _orb_nodes[i].get_child(0)
		ball.material_override.emission = Color(1.0, 0.32, 0.04) if fire else Color(0.2, 0.02, 0.35)
		ball.get_child(0).material_override.albedo_color = Color(1.0, 0.45, 0.1, 0.7) if fire else Color(0.55, 0.12, 0.8, 0.55)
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
	_glows = _swap(_glows)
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
	# con gigantes o jefe, la cámara retrocede y sube la mirada para que quepan enteros
	var big := 0.0
	if sim.boss.get("here", false):
		big = 1.0
	elif not sim.giants.is_empty():
		big = 0.5
	_fight = lerpf(_fight, big, 1.0 - exp(-2.0 * dt))
	eye = eye.lerp(Vector3(px * 0.18, 9.4, 13.4).lerp(Vector3(px * 0.6, 5.2, 9.6), zoom), _fight)
	var tall := 0.0 if sim.boss.is_empty() else maxf(0.0, _boss.scale.y - 4.4) # Satanás es aún más alto
	look = look.lerp(Vector3(px * 0.12, 4.0 + tall, -7.0).lerp(Vector3(px * 0.5, 4.6, -8.0), zoom), _fight)
	cam.fov = lerpf(52.0, 60.0, _fight)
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
			var over := absf(eye.x) - 4.2 # sin salirse del camino: ahí hay casas y palmeras
			if over > 0.0:
				eye.x = clampf(eye.x, -4.2, 4.2)
				eye.z -= over
			look = mid
			slow = 0.0
		elif _cine.k == "armor":
			var a: float = 0.5 - _cine.t * 0.45
			eye = Vector3(px + sin(a) * 3.3, 1.75 + _deck * 1.6, -cos(a) * 3.6)
			look = Vector3(px, 1.2 + _deck, 0)
			slow = 0.0
		elif _cine.k == "word": # de frente y desde abajo, casi detenido
			var a: float = 0.55 - _cine.t * 0.3
			eye = Vector3(px + sin(a) * 4.0, 1.15 + _deck * 1.9, -cos(a) * 4.2)
			look = Vector3(px, 1.55 + _deck * 0.9, 0)
			slow = 0.06
		elif _cine.k == "giant":
			var g: Vector3 = _cine.p
			eye = g + Vector3(2.2, 1.5, 9.6)
			look = g + Vector3(0, 3.1, 0)
			slow = 0.0
		else:
			eye = Vector3(sim.boss.x + 3.5 - _cine.t, 1.6 + _cine.t * (2.2 if sim.level.boss.kind == 6 else 0.8), sim.boss.z + 15.0 + maxf(0.0, _boss.scale.y - 4.4) * 3.0)
			look = Vector3(sim.boss.x, 8.6 if sim.level.boss.kind == 6 else 7.0, sim.boss.z)
			slow = 0.0
		speed = 7.0
		if _cine.t >= _cine.d:
			_cine = {}
	elif sim.state == "rescue":
		var p := Vector3(sim._asking.x, 0, sim._asking.z)
		eye = Vector3((p.x + px) * 0.5 + 1.6, 2.1, -5.2)
		look = Vector3((p.x + px) * 0.5, 0.75, 0.0)
	elif sim.level.get("finish", "") == "pigs" and sim.state == "won" and boss_gone() and not end_shown():
		eye = Vector3(1.5, 6.0, 5.5)
		look = Vector3(-3.0, 0.0, -11.0)
		speed = 3.0
	elif sim.state == "bind" or (sim.state == "won" and not boss_gone()):
		eye = Vector3(sim.boss.x * 0.5, 5.0, sim.boss.z + 16.0 + maxf(0.0, _boss.scale.y - 4.4) * 4.5)
		look = Vector3(sim.boss.x, 5.6, sim.boss.z)
		speed = 3.0
	elif sim.state == "won":
		var a := _clock * 0.25
		eye = Vector3(px + sin(a) * 1.4, 1.9, -5.6)
		look = Vector3(px, 0.35 + _deck, 0.4)
		speed = 3.0
	elif sim.state == "quiz" and not sim._asking.is_empty():
		var p := Vector3(sim._asking.x, 0, sim._asking.z)
		eye = Vector3((p.x + px) * 0.5, 2.2, -10.5)
		look = Vector3((p.x + px) * 0.5, -0.7, 0.0)
		speed = 5.0
	elif sim.state == "quiz":
		eye = Vector3(px * 0.5 + 1.5, 2.6, 6.0)
		look = Vector3(sim.boss.x * 0.6, 4.6, sim.boss.z)
		speed = 2.5
	var k := 1.0 - exp(-speed * dt)
	_eye = _eye.lerp(eye, k)
	_look = _look.lerp(look, k)
	_shake = maxf(0.0, _shake - dt * 1.4)
	var j := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _shake * 0.35
	cam.look_at_from_position(_eye + j, _look + j * 0.5)
