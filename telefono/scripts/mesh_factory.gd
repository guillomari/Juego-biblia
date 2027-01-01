class_name MeshFactory
extends RefCounted
## Construye los personajes por código. Miran hacia -Z, con los pies en y=0.
## UV.x dice al shader qué parte es, para animarla.

const STATIC := 0.0
const LEG_L := 1.0
const LEG_R := 2.0
const ARM_L := 3.0
const ARM_R := 4.0
const WING := 5.0
const GLOW := 6.0
const CLOTH := 7.0

const SKIN := Color(0.72, 0.49, 0.34)
const HAIR := Color(0.2, 0.115, 0.065)

var _v := PackedVector3Array()
var _n := PackedVector3Array()
var _c := PackedColorArray()
var _uv := PackedVector2Array()
var _i := PackedInt32Array()


func build() -> ArrayMesh:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = _v
	a[Mesh.ARRAY_NORMAL] = _n
	a[Mesh.ARRAY_COLOR] = _c
	a[Mesh.ARRAY_TEX_UV] = _uv
	a[Mesh.ARRAY_INDEX] = _i
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m


## Superficie cerrada alrededor de un eje. point(fila, ángulo) da la posición; centers, el eje de cada fila.
func _patch(centers: Array, cols: int, point: Callable, shade: Callable, flag: float) -> void:
	var base := _v.size()
	var rows := centers.size()
	var acc := PackedVector3Array()
	acc.resize(rows * cols)
	for r in rows:
		for c in cols:
			var ang := TAU * c / cols
			_v.append(point.call(r, ang))
			_c.append(shade.call(r, ang))
			_uv.append(Vector2(flag, 0.0))
	for r in rows - 1:
		for c in cols:
			var a := r * cols + c
			var b := r * cols + (c + 1) % cols
			var d := a + cols
			var e := b + cols
			for t in [[a, b, d], [b, e, d]]:
				var pa := _v[base + t[0]]
				var fn := (_v[base + t[1]] - pa).cross(_v[base + t[2]] - pa)
				var out: Vector3 = (_v[base + t[0]] + _v[base + t[1]] + _v[base + t[2]]) / 3.0 - (centers[r] + centers[r + 1]) * 0.5
				if fn.dot(out) < 0.0: # Godot: el frente va en sentido horario
					fn = -fn
					_i.append_array([base + t[0], base + t[1], base + t[2]])
				else:
					_i.append_array([base + t[0], base + t[2], base + t[1]])
				for k in t:
					acc[k] += fn
	for k in rows * cols:
		_n.append(acc[k].normalized() if acc[k].length_squared() > 1e-14 else Vector3.UP)


func ball(center: Vector3, size: Vector3, color: Color, flag := STATIC, rows := 7, cols := 10) -> MeshFactory:
	var cs := []
	for r in rows:
		cs.append(center)
	_patch(cs, cols, func(r: int, a: float) -> Vector3:
		var p := PI * r / (rows - 1)
		return center + Vector3(sin(p) * cos(a) * size.x, cos(p) * size.y, sin(p) * sin(a) * size.z),
		func(r: int, _a: float) -> Color: return color.darkened(0.22 * r / (rows - 1.0)), flag)
	return self


func tube(path: Array, radii: Array, color: Color, flag := STATIC, cols := 8, tip := Color(-1, 0, 0)) -> MeshFactory:
	var frames := []
	for r in path.size():
		var dir: Vector3 = (path[mini(r + 1, path.size() - 1)] - path[maxi(r - 1, 0)]).normalized()
		var side := dir.cross(Vector3.RIGHT if absf(dir.x) < 0.8 else Vector3.UP).normalized()
		frames.append([side, dir.cross(side)])
	_patch(path, cols, func(r: int, a: float) -> Vector3:
		return path[r] + (frames[r][0] * cos(a) + frames[r][1] * sin(a)) * radii[r],
		func(r: int, _a: float) -> Color: return color if tip.r < 0.0 else color.lerp(tip, r / (path.size() - 1.0)), flag)
	return self


## Túnica con pliegues. profile: [altura, radio] de arriba hacia abajo.
func robe(profile: Array, color: Color, folds := 9, depth := 0.09, cols := 40, flat := 0.78, flag := CLOTH, x := 0.0) -> MeshFactory:
	var cs := []
	for p in profile:
		cs.append(Vector3(x, p[0], 0))
	var last := profile.size() - 1.0
	_patch(cs, cols, func(r: int, a: float) -> Vector3:
		var k := pow(r / last, 1.3)
		var w := cos(a * folds + sin(a * 2.0) * 1.3) * 0.7 + cos(a * (folds * 2 + 1)) * 0.3
		var rad: float = profile[r][1] * (1.0 + w * depth * k * 2.0)
		return Vector3(x + cos(a) * rad, profile[r][0], sin(a) * rad * flat),
		func(r: int, a: float) -> Color:
			var k := r / last
			var w := cos(a * folds + sin(a * 2.0) * 1.3) * 0.5 + 0.5
			return color.darkened((1.0 - w) * 0.38 * k + 0.1 * k), flag)
	return self


func feathers(side: float, root: Vector3, span: float, color: Color, tip: Color, count := 7, ragged := 0.0) -> MeshFactory:
	for i in count:
		var f := i / (count - 1.0)
		var ang := lerpf(1.15, -0.75, f)
		var length := span * (0.72 + 0.32 * sin(f * PI * 0.85 + 0.35)) * (1.0 - ragged * (0.45 if i % 2 else 0.0))
		var start := root + Vector3(side * 0.1, 0.12 - f * 0.22, 0.02 * i)
		var dir := Vector3(side * cos(ang), sin(ang), 0.24)
		var mid := start + dir * length * 0.55 + Vector3(0, 0.07 * span, 0)
		var end := start + dir * length - Vector3(0, 0.07 * span, 0)
		tube([start, mid, end], [0.05 * span, 0.105 * span, 0.0], color, WING, 5, tip)
	return self


func _head(y: float, s: float, skin: Color, hair: Color, beard: bool, cols: int) -> void:
	tube([Vector3(0, y - 0.3 * s, 0), Vector3(0, y - 0.1 * s, 0)], [0.09 * s, 0.085 * s], skin, STATIC, 8)
	ball(Vector3(0, y, 0), Vector3(0.165, 0.215, 0.185) * s, skin, STATIC, 9, cols)
	# cabello: casquete hacia atrás y caída sobre los hombros
	ball(Vector3(0, y + 0.055 * s, 0.045 * s), Vector3(0.198, 0.205, 0.2) * s, hair, STATIC, 9, cols)
	if beard:
		tube([Vector3(0, y + 0.08 * s, 0.1 * s), Vector3(0, y - 0.12 * s, 0.125 * s), Vector3(0, y - 0.36 * s, 0.13 * s), Vector3(0, y - 0.47 * s, 0.12 * s)],
			[0.17 * s, 0.175 * s, 0.14 * s, 0.0], hair, STATIC, 10)
		for sx in [-1.0, 1.0]:
			tube([Vector3(sx * 0.15 * s, y + 0.1 * s, 0), Vector3(sx * 0.182 * s, y - 0.1 * s, 0.0), Vector3(sx * 0.17 * s, y - 0.33 * s, -0.02 * s), Vector3(sx * 0.13 * s, y - 0.42 * s, -0.03 * s)],
				[0.05 * s, 0.066 * s, 0.06 * s, 0.0], hair, STATIC, 8)
		ball(Vector3(0, y - 0.145 * s, -0.085 * s), Vector3(0.12, 0.115, 0.115) * s, hair, STATIC, 7, 10)
		tube([Vector3(-0.075 * s, y - 0.095 * s, -0.168 * s), Vector3(0, y - 0.068 * s, -0.192 * s), Vector3(0.075 * s, y - 0.095 * s, -0.168 * s)],
			[0.008 * s, 0.022 * s, 0.008 * s], hair, STATIC, 6)
		ball(Vector3(0, y - 0.107 * s, -0.19 * s), Vector3(0.034, 0.011, 0.012) * s, Color(0.55, 0.27, 0.22), STATIC, 5, 8)
	# nariz, ojos y cejas
	tube([Vector3(0, y + 0.05 * s, -0.172 * s), Vector3(0, y - 0.035 * s, -0.212 * s), Vector3(0, y - 0.052 * s, -0.18 * s)],
		[0.013 * s, 0.026 * s, 0.01 * s], skin.lightened(0.05), STATIC, 6)
	for sx in [-1.0, 1.0]:
		ball(Vector3(sx * 0.067 * s, y + 0.028 * s, -0.163 * s), Vector3(0.03, 0.017, 0.015) * s, Color(0.95, 0.93, 0.9), STATIC, 5, 8)
		ball(Vector3(sx * 0.066 * s, y + 0.027 * s, -0.174 * s), Vector3(0.0145, 0.0155, 0.008) * s, Color(0.17, 0.09, 0.05), STATIC, 5, 8)
		tube([Vector3(sx * 0.03 * s, y + 0.062 * s, -0.182 * s), Vector3(sx * 0.07 * s, y + 0.072 * s, -0.176 * s), Vector3(sx * 0.112 * s, y + 0.055 * s, -0.148 * s)],
			[0.007 * s, 0.011 * s, 0.004 * s], hair, STATIC, 5)


func _arm(side: float, y: float, s: float, sleeve: Color, skin: Color, flag: float) -> void:
	var x := side * 0.25 * s
	tube([Vector3(side * 0.14 * s, y + 0.04 * s, 0), Vector3(x, y - 0.02 * s, 0), Vector3(x + side * 0.05 * s, y - 0.28 * s, -0.02 * s), Vector3(x + side * 0.055 * s, y - 0.5 * s, -0.05 * s)],
		[0.06 * s, 0.098 * s, 0.092 * s, 0.135 * s], sleeve, flag, 10, sleeve.darkened(0.12))
	tube([Vector3(x + side * 0.05 * s, y - 0.4 * s, -0.04 * s), Vector3(x + side * 0.055 * s, y - 0.62 * s, -0.06 * s)], [0.045 * s, 0.036 * s], skin, flag, 7)
	ball(Vector3(x + side * 0.055 * s, y - 0.67 * s, -0.065 * s), Vector3(0.052, 0.085, 0.036) * s, skin, flag, 6, 8)


func box(center: Vector3, size: Vector3, color: Color, flag := STATIC) -> MeshFactory:
	for axis in 3:
		for sg in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[axis] = sg
			var u := Vector3.ZERO
			u[(axis + 1) % 3] = 0.5
			var w := Vector3.ZERO
			w[(axis + 2) % 3] = 0.5
			var base := _v.size()
			for c in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
				_v.append(center + (n * 0.5 + u * c[0] + w * c[1]) * size)
				_n.append(n)
				_c.append(color)
				_uv.append(Vector2(flag, 0.0))
			_i.append_array([base, base + 2, base + 1, base, base + 3, base + 2] if sg > 0.0 else [base, base + 1, base + 2, base, base + 2, base + 3])
	return self


static func jesus() -> ArrayMesh:
	var f := MeshFactory.new()
	var white := Color(0.94, 0.9, 0.82)
	var red := Color(0.62, 0.1, 0.09)
	f.robe([[1.5, 0.07], [1.46, 0.17], [1.38, 0.255], [1.2, 0.25], [0.98, 0.215], [0.7, 0.265], [0.4, 0.32], [0.06, 0.385]], white, 9, 0.085, 48)
	# cinturón
	f.tube([Vector3(0, 1.03, 0), Vector3(0, 0.955, 0)], [0.232, 0.232], Color(0.4, 0.24, 0.12), STATIC, 18)
	# manto rojo cruzado del hombro a la cadera
	var loop := []
	var rad := []
	for i in 19:
		var a := TAU * i / 18.0
		loop.append(Vector3(cos(a) * 0.262, 1.2 + cos(a) * 0.235, sin(a) * 0.212))
		rad.append(0.068 + 0.012 * sin(i * 2.1))
	f.tube(loop, rad, red, STATIC, 8)
	f.tube([Vector3(0.2, 1.43, 0.1), Vector3(0.2, 1.15, 0.21), Vector3(0.19, 0.75, 0.25), Vector3(0.2, 0.3, 0.33)], [0.09, 0.12, 0.125, 0.15], red, CLOTH, 9, red.darkened(0.3))
	f._arm(-1.0, 1.4, 1.0, white, SKIN, ARM_L)
	f._arm(1.0, 1.4, 1.0, white, SKIN, ARM_R)
	f._head(1.74, 1.0, SKIN, HAIR, true, 16)
	for sx in [-0.12, 0.12]:
		f.ball(Vector3(sx, 0.05, -0.18), Vector3(0.065, 0.05, 0.13), SKIN.darkened(0.12), LEG_L if sx < 0 else LEG_R, 5, 8)
	return f.build()


static func person(cloth: Color, wrap: Color, hair := Color(-1, 0, 0), beard := false) -> ArrayMesh:
	var f := MeshFactory.new()
	f.robe([[1.44, 0.07], [1.36, 0.23], [1.0, 0.2], [0.5, 0.28], [0.06, 0.33]], cloth, 7, 0.08, 22)
	f.tube([Vector3(0, 1.03, 0), Vector3(0, 0.96, 0)], [0.215, 0.215], wrap, STATIC, 10)
	f._arm(-1.0, 1.36, 0.95, cloth, SKIN, ARM_L)
	f._arm(1.0, 1.36, 0.95, cloth, SKIN, ARM_R)
	if hair.r < 0.0: # con manto en la cabeza
		f._head(1.66, 0.96, SKIN, wrap, false, 10)
		f.tube([Vector3(0, 1.75, 0.1), Vector3(0, 1.45, 0.14), Vector3(0, 1.15, 0.17)], [0.17, 0.2, 0.1], wrap, STATIC, 9)
	else: # discípulo: cabeza descubierta y banda al hombro
		f._head(1.66, 0.96, SKIN, hair, false, 12)
		if beard:
			f.ball(Vector3(0, 1.51, -0.085), Vector3(0.12, 0.12, 0.11), hair, STATIC, 7, 10)
		var loop := []
		var rad := []
		for i in 15:
			var a := TAU * i / 14.0
			loop.append(Vector3(cos(a) * 0.235, 1.15 + cos(a) * 0.23, sin(a) * 0.195))
			rad.append(0.055)
		f.tube(loop, rad, wrap, STATIC, 6)
	return f.build()


## León de luz de Daniel. Mira hacia -Z.
static func lion() -> ArrayMesh:
	var f := MeshFactory.new()
	var gold := Color(1.0, 0.76, 0.34)
	var mane := Color(0.95, 0.5, 0.12)
	f.tube([Vector3(0, 0.82, 0.75), Vector3(0, 0.86, 0.3), Vector3(0, 0.92, -0.35), Vector3(0, 0.95, -0.6)], [0.2, 0.27, 0.33, 0.24], gold, STATIC, 12)
	f.ball(Vector3(0, 1.12, -0.66), Vector3(0.42, 0.46, 0.3), mane, STATIC, 9, 14)
	for i in 14: # melena
		var a := TAU * i / 14.0
		f.tube([Vector3(cos(a) * 0.3, 1.12 + sin(a) * 0.32, -0.68), Vector3(cos(a) * 0.6, 1.12 + sin(a) * 0.62, -0.5)], [0.13, 0.0], mane.lightened(0.12 if i % 2 else 0.0), STATIC, 6)
	f.ball(Vector3(0, 1.14, -0.9), Vector3(0.24, 0.26, 0.22), gold, STATIC, 9, 12)
	f.ball(Vector3(0, 1.04, -1.08), Vector3(0.14, 0.12, 0.15), gold.lightened(0.35), STATIC, 7, 10)
	f.ball(Vector3(0, 1.1, -1.21), Vector3(0.055, 0.04, 0.04), Color(0.25, 0.1, 0.06), STATIC, 5, 7)
	for s in [-1.0, 1.0]:
		f.ball(Vector3(s * 0.1, 1.22, -1.08), Vector3(0.035, 0.035, 0.03), Color(1, 1, 0.85), GLOW, 5, 7)
		f.ball(Vector3(s * 0.2, 1.4, -0.8), Vector3(0.08, 0.1, 0.05), gold, STATIC, 5, 7)
		f.tube([Vector3(s * 0.19, 0.85, -0.42), Vector3(s * 0.2, 0.45, -0.52), Vector3(s * 0.2, 0.06, -0.5)], [0.14, 0.095, 0.085], gold, LEG_L if s < 0 else LEG_R, 8)
		f.ball(Vector3(s * 0.2, 0.06, -0.57), Vector3(0.1, 0.06, 0.13), gold.lightened(0.2), LEG_L if s < 0 else LEG_R, 5, 8)
		f.tube([Vector3(s * 0.17, 0.82, 0.6), Vector3(s * 0.2, 0.45, 0.78), Vector3(s * 0.19, 0.06, 0.66)], [0.17, 0.095, 0.08], gold, LEG_R if s < 0 else LEG_L, 8)
	f.tube([Vector3(0, 0.9, 0.88), Vector3(0, 1.1, 1.2), Vector3(0, 1.45, 1.3)], [0.05, 0.04, 0.04], gold, STATIC, 6)
	f.ball(Vector3(0, 1.5, 1.3), Vector3(0.1, 0.13, 0.1), mane, STATIC, 6, 8)
	return f.build()


static func angel() -> ArrayMesh:
	var f := MeshFactory.new()
	var robe_c := Color(0.86, 0.92, 1.0)
	f.robe([[1.36, 0.05], [1.28, 0.2], [0.95, 0.17], [0.5, 0.26], [0.1, 0.36]], robe_c, 5, 0.09, 12)
	f.tube([Vector3(0, 0.99, 0), Vector3(0, 0.92, 0)], [0.185, 0.185], Color(0.95, 0.72, 0.25), STATIC, 7)
	f.ball(Vector3(0, 1.53, 0), Vector3(0.14, 0.17, 0.15), SKIN.lightened(0.15), STATIC, 5, 7)
	f.ball(Vector3(0, 1.575, 0.035), Vector3(0.165, 0.165, 0.165), Color(0.78, 0.55, 0.24), STATIC, 5, 7)
	for s in [-1.0, 1.0]:
		f.tube([Vector3(s * 0.17, 1.25, 0), Vector3(s * 0.25, 1.02, -0.12), Vector3(s * 0.1, 1.08, -0.32)], [0.07, 0.085, 0.03], robe_c, STATIC, 5)
		f.feathers(s, Vector3(0, 1.2, 0.14), 0.86, Color(1.0, 0.99, 0.95), Color(0.72, 0.84, 1.0), 5)
	var ring := []
	var rr := []
	for i in 11:
		ring.append(Vector3(cos(TAU * i / 10.0) * 0.16, 1.82, sin(TAU * i / 10.0) * 0.16))
		rr.append(0.02)
	f.tube(ring, rr, Color(1.0, 0.85, 0.4), GLOW, 4)
	return f.build()


static func demon(wings := false) -> ArrayMesh:
	var f := MeshFactory.new()
	var body := Color(0.46, 0.06, 0.07)
	var dark := Color(0.16, 0.03, 0.05)
	f.ball(Vector3(0, 0.58, 0.02), Vector3(0.23, 0.29, 0.19), body, STATIC, 5, 7)
	f.ball(Vector3(0, 0.95, -0.06), Vector3(0.2, 0.18, 0.19), body.lightened(0.07), STATIC, 5, 7)
	for s in [-1.0, 1.0]:
		f.tube([Vector3(s * 0.11, 1.05, -0.04), Vector3(s * 0.23, 1.22, -0.02), Vector3(s * 0.19, 1.4, -0.1)], [0.06, 0.042, 0.0], Color(0.12, 0.1, 0.1), STATIC, 4, Color(0.75, 0.66, 0.5))
		f.ball(Vector3(s * 0.08, 0.98, -0.235), Vector3(0.048, 0.028, 0.02), Color(1.0, 0.78, 0.15), GLOW, 3, 5)
		f.tube([Vector3(s * 0.2, 0.74, 0), Vector3(s * 0.34, 0.56, -0.1), Vector3(s * 0.28, 0.44, -0.28)], [0.075, 0.06, 0.03], body, ARM_L if s < 0 else ARM_R, 4, dark)
		f.tube([Vector3(s * 0.11, 0.4, 0), Vector3(s * 0.13, 0.2, -0.05), Vector3(s * 0.12, 0.0, -0.03)], [0.1, 0.07, 0.055], body, LEG_L if s < 0 else LEG_R, 4, dark)
	if wings:
		for s in [-1.0, 1.0]:
			f.feathers(s, Vector3(0, 0.95, 0.12), 0.72, Color(0.34, 0.07, 0.1), Color(0.1, 0.03, 0.06), 4, 1.0)
	f.tube([Vector3(0, 0.42, 0.15), Vector3(0.06, 0.3, 0.4), Vector3(0, 0.45, 0.56)], [0.06, 0.035, 0.0], dark, STATIC, 4)
	return f.build()


static func boss(kind: int) -> ArrayMesh:
	if kind == 6:
		return leviathan()
	var f := MeshFactory.new()
	var cloth: Color = [Color(0.2, 0.12, 0.3), Color(0.36, 0.06, 0.05), Color(0.09, 0.06, 0.1), Color(0.05, 0.07, 0.13), Color(0.2, 0.24, 0.1), Color(0.24, 0.2, 0.19), Color.BLACK, Color(0.3, 0.38, 0.46), Color(0.16, 0.09, 0.08)][kind]
	var skin: Color = [Color(0.36, 0.33, 0.45), Color(0.45, 0.09, 0.07), Color(0.42, 0.36, 0.38), Color(0.1, 0.13, 0.22), Color(0.46, 0.5, 0.27), Color(0.4, 0.35, 0.32), Color.BLACK, Color(0.5, 0.6, 0.68), Color(0.34, 0.16, 0.13)][kind]
	var eye: Color = [Color(0.6, 0.9, 1.0), Color(1.0, 0.72, 0.1), Color(1.0, 0.12, 0.05), Color(0.35, 0.75, 1.0), Color(0.85, 1.0, 0.2), Color(1.0, 0.3, 0.05), Color.BLACK, Color(0.75, 1.0, 1.0), Color(1.0, 0.45, 0.05)][kind]
	var metal: Color = [Color(0.28, 0.27, 0.36), Color(0.5, 0.33, 0.12), Color(0.45, 0.36, 0.2), Color(0.1, 0.13, 0.22), Color(0.33, 0.29, 0.17), Color(0.2, 0.17, 0.17), Color.BLACK, Color(0.36, 0.44, 0.52), Color(0.3, 0.27, 0.26)][kind]
	f.robe([[1.5, 0.1], [1.42, 0.33], [1.15, 0.32], [0.95, 0.24], [0.72, 0.31], [0.52, 0.38], [0.36, 0.45]], cloth, 11, 0.17, 44)
	f.robe([[1.47, 0.2], [1.42, 0.35], [1.2, 0.375], [0.98, 0.29], [0.94, 0.2]], metal, 4, 0.02, 22, 0.84, STATIC)
	if kind in [0, 3, 4]: # capucha
		f.ball(Vector3(0, 1.83, 0.09), Vector3(0.27, 0.3, 0.25), cloth.darkened(0.2), STATIC, 8, 14)
	f._head(1.76, 1.1, skin, skin.darkened(0.35), false, 14)
	for s in [-1.0, 1.0]:
		var leg := LEG_L if s < 0 else LEG_R # patas con garras: se ve que pisa
		f.tube([Vector3(s * 0.16, 0.75, 0), Vector3(s * 0.18, 0.42, 0.0), Vector3(s * 0.2, 0.2, 0.05), Vector3(s * 0.2, 0.05, -0.02)], [0.1, 0.1, 0.075, 0.085], skin.darkened(0.15), leg, 9)
		f.ball(Vector3(s * 0.2, 0.055, -0.08), Vector3(0.1, 0.06, 0.14), skin.darkened(0.25), leg, 6, 9)
		for k in 3:
			f.tube([Vector3(s * 0.2 + (k - 1) * 0.07, 0.06, -0.17), Vector3(s * 0.2 + (k - 1) * 0.1, 0.0, -0.33)], [0.035, 0.0], Color(0.75, 0.66, 0.5), leg, 5)
		f.ball(Vector3(s * 0.36, 1.42, 0), Vector3(0.17, 0.14, 0.17), metal, STATIC, 6, 10)
		f.tube([Vector3(s * 0.38, 1.5, 0), Vector3(s * 0.52, 1.72, 0.02)], [0.06, 0.0], metal.lightened(0.2), STATIC, 6)
		f.tube([Vector3(s * 0.34, 1.4, 0), Vector3(s * 0.52, 1.1, -0.06), Vector3(s * 0.5, 0.82, -0.26)], [0.1, 0.1, 0.075], skin, ARM_L if s < 0 else ARM_R, 9)
		for k in 3:
			f.tube([Vector3(s * (0.46 + k * 0.04), 0.84, -0.26), Vector3(s * (0.44 + k * 0.05), 0.7, -0.34), Vector3(s * (0.43 + k * 0.05), 0.6, -0.31)], [0.032, 0.022, 0.0], Color(0.08, 0.06, 0.06), ARM_L if s < 0 else ARM_R, 5)
		f.ball(Vector3(s * 0.075, 1.79, -0.192), Vector3(0.046, 0.024, 0.022), eye, GLOW, 5, 8)
		var h: Array = [[0.3, 0.1], [0.42, 0.3], [0.36, 0.42], [0.24, 0.5], [0.34, -0.12], [0.5, 0.2], [0, 0], [0.46, 0.44], [0.44, 0.36]][kind]
		f.tube([Vector3(s * 0.12, 1.9, -0.02), Vector3(s * h[0], 2.02, 0.0), Vector3(s * (h[0] + 0.03), 2.12 + h[1] * 0.5, -0.06), Vector3(s * h[0] * 0.78, 2.1 + h[1], -0.16)], [0.07, 0.062, 0.04, 0.0], Color(0.1, 0.08, 0.08), STATIC, 8, Color(0.62, 0.5, 0.36))
		if kind == 5: # segundo par de cuernos
			f.tube([Vector3(s * 0.15, 1.82, 0.02), Vector3(s * 0.38, 1.74, 0.02), Vector3(s * 0.46, 1.55, -0.12)], [0.055, 0.045, 0.0], Color(0.1, 0.08, 0.08), STATIC, 7, Color(0.62, 0.5, 0.36))
		if kind == 4: # vendas sueltas
			for k in 4:
				f.tube([Vector3(s * (0.1 + k * 0.09), 1.3, -0.22), Vector3(s * (0.2 + k * 0.1), 0.8, -0.34), Vector3(s * (0.16 + k * 0.13), 0.25 + 0.1 * k, -0.42)], [0.03, 0.05, 0.02], Color(0.55, 0.52, 0.36), CLOTH, 4)
		if kind in [1, 2, 3, 5, 7, 8]:
			f.feathers(s, Vector3(0, 1.4, 0.2), 1.75, {1: Color(0.32, 0.05, 0.05), 2: Color(0.12, 0.07, 0.1), 3: Color(0.05, 0.08, 0.17), 5: Color(0.26, 0.21, 0.2), 7: Color(0.34, 0.44, 0.54), 8: Color(0.2, 0.08, 0.07)}[kind], Color(0.03, 0.02, 0.03), 8, 1.0)
	if kind == 7: # remolinos de viento en vez de patas
		for k in 5:
			var ring := []
			for i in 15:
				var a := TAU * i / 12.0 + k * 1.3
				var r := 0.3 + k * 0.1
				ring.append(Vector3(cos(a) * r, 0.1 + k * 0.17 + i * 0.008, sin(a) * r))
			f.tube(ring, [0.0, 0.02, 0.035, 0.045, 0.05, 0.055, 0.055, 0.055, 0.055, 0.05, 0.045, 0.04, 0.03, 0.02, 0.0], Color(0.72, 0.85, 0.95), CLOTH, 5)
	if kind == 8: # muchos: caras en el pecho y cadenas rotas en las muñecas
		for k in 9:
			var a := (k % 3 - 1) * 0.55
			var c := Vector3(sin(a) * 0.36, 0.72 + (k / 3) * 0.24, -cos(a) * 0.36)
			f.ball(c, Vector3(0.095, 0.11, 0.07), skin.lightened(0.06), STATIC, 6, 9)
			for s in [-1.0, 1.0]:
				f.ball(c + Vector3(s * 0.035, 0.025, -0.062), Vector3(0.02, 0.013, 0.014), eye, GLOW, 4, 6)
			f.ball(c + Vector3(0, -0.045, -0.058), Vector3(0.03, 0.022, 0.014), Color(0.03, 0.01, 0.01), STATIC, 4, 6)
		for s in [-1.0, 1.0]:
			for k in 6:
				var arm := ARM_L if s < 0 else ARM_R
				var q := Vector3(s * 0.5, 0.88 - k * 0.1, -0.24 - k * 0.015)
				f.ball(q, Vector3(0.05 if k % 2 else 0.025, 0.06, 0.025 if k % 2 else 0.05), metal.lightened(0.25), arm, 5, 7)
	if kind == 2: # corona rota del ángel caído
		for i in 9:
			if i in [2, 3]:
				continue
			var a := TAU * i / 9.0
			f.tube([Vector3(cos(a) * 0.19, 1.92, sin(a) * 0.2), Vector3(cos(a) * 0.22, 2.12, sin(a) * 0.23)], [0.035, 0.0], Color(0.75, 0.55, 0.2), STATIC, 5)
	return f.build()


## Serpiente del mar: sale del agua, arquea el cuello y abre la boca hacia -z.
static func leviathan() -> ArrayMesh:
	var f := MeshFactory.new()
	var scale_c := Color(0.1, 0.34, 0.34)
	var belly := Color(0.55, 0.6, 0.42)
	var fin := Color(0.75, 0.25, 0.14)
	var bone := Color(0.9, 0.84, 0.66)
	var neck := [Vector3(0, -0.3, 0.5), Vector3(0, 0.3, 0.55), Vector3(0, 0.8, 0.42), Vector3(0, 1.25, 0.2), Vector3(0, 1.6, 0.05), Vector3(0, 1.82, -0.12)]
	f.tube(neck, [0.42, 0.4, 0.34, 0.28, 0.24, 0.2], scale_c, STATIC, 18, scale_c.lightened(0.15))
	for i in 24: # escamas del vientre
		var q := i / 23.0
		var k := q * 3.9 + 0.6
		var a: Vector3 = neck[int(k)].lerp(neck[mini(int(k) + 1, 5)], fposmod(k, 1.0))
		f.ball(a + Vector3(0, 0, -lerpf(0.34, 0.15, q)), Vector3(lerpf(0.27, 0.16, q), 0.055, 0.11), belly.darkened(0.16 * (i % 2)), STATIC, 6, 12)
	for i in 9: # cresta
		var k := i / 8.0 * 4.0 + 0.5
		var a: Vector3 = neck[int(k)].lerp(neck[mini(int(k) + 1, 5)], fposmod(k, 1.0))
		f.tube([a + Vector3(0, 0, 0.15), a + Vector3(0, 0.1, 0.42), a + Vector3(0, 0.24, 0.62)], [0.1, 0.06, 0.0], fin, STATIC, 6, fin.lightened(0.25))
	# cabeza, hocico y mandíbula abierta
	f.ball(Vector3(0, 1.93, -0.2), Vector3(0.27, 0.22, 0.3), scale_c, STATIC, 9, 16)
	f.tube([Vector3(0, 1.95, -0.3), Vector3(0, 1.88, -0.6), Vector3(0, 1.78, -0.88), Vector3(0, 1.76, -0.96)], [0.23, 0.2, 0.15, 0.05], scale_c.lightened(0.05), STATIC, 14)
	f.tube([Vector3(0, 1.76, -0.2), Vector3(0, 1.5, -0.45), Vector3(0, 1.36, -0.68), Vector3(0, 1.36, -0.74)], [0.18, 0.15, 0.1, 0.03], scale_c.darkened(0.15), STATIC, 14)
	f.ball(Vector3(0, 1.66, -0.45), Vector3(0.14, 0.14, 0.2), Color(0.3, 0.02, 0.03), STATIC, 7, 12)
	f.tube([Vector3(0, 1.6, -0.4), Vector3(0, 1.52, -0.66), Vector3(0, 1.58, -0.86)], [0.06, 0.045, 0.0], Color(0.9, 0.2, 0.15), STATIC, 7) # lengua
	for s in [-1.0, 1.0]:
		f.ball(Vector3(s * 0.17, 2.02, -0.42), Vector3(0.065, 0.045, 0.05), Color(1.0, 0.8, 0.1), GLOW, 6, 9)
		f.tube([Vector3(s * 0.07, 2.05, -0.5), Vector3(s * 0.25, 2.13, -0.38)], [0.05, 0.035], scale_c.darkened(0.4), STATIC, 6)
		f.tube([Vector3(s * 0.15, 2.08, -0.1), Vector3(s * 0.3, 2.3, 0.1), Vector3(s * 0.34, 2.38, 0.38)], [0.08, 0.055, 0.0], bone.darkened(0.45), STATIC, 8, bone)
		for k in 3: # aletas de la cara
			f.tube([Vector3(s * 0.22, 1.9 - k * 0.08, -0.1), Vector3(s * (0.5 + k * 0.03), 2.0 - k * 0.17, 0.06), Vector3(s * (0.66 - k * 0.04), 2.02 - k * 0.24, 0.2)], [0.06, 0.07, 0.0], fin, STATIC, 5, fin.lightened(0.3))
		for k in 4: # dientes
			var c := [Vector3(0.05, 1.68, -0.93), Vector3(0.12, 1.7, -0.84), Vector3(0.155, 1.75, -0.7), Vector3(0.17, 1.79, -0.56)][k] as Vector3
			f.tube([c * Vector3(s, 1, 1), c * Vector3(s, 1, 1) + Vector3(0, -0.17 if k == 1 else -0.1, 0)], [0.032, 0.0], bone, STATIC, 6)
			if k < 3:
				var b := Vector3(0.05 + k * 0.035, 1.41 + k * 0.04, -0.7 + k * 0.1)
				f.tube([b * Vector3(s, 1, 1), b * Vector3(s, 1, 1) + Vector3(0, 0.1, 0)], [0.026, 0.0], bone, STATIC, 6)
		# anillos del cuerpo que asoman a los lados
		f.tube([Vector3(s * 0.35, -0.2, 0.5), Vector3(s * 0.62, 0.3, 0.62), Vector3(s * 0.95, 0.44, 0.6), Vector3(s * 1.25, 0.25, 0.5), Vector3(s * 1.4, -0.2, 0.4)], [0.2, 0.22, 0.21, 0.18, 0.15], scale_c.darkened(0.08), STATIC, 12)
		for k in 4:
			f.tube([Vector3(s * (0.66 + k * 0.16), 0.5 - absf(k - 1.0) * 0.05, 0.6), Vector3(s * (0.7 + k * 0.17), 0.82 - absf(k - 1.0) * 0.08, 0.66)], [0.08, 0.0], fin, STATIC, 5)
	return f.build()


## El gran pez de Jonás, de costado: nada hacia +x.
static func whale() -> ArrayMesh:
	var f := MeshFactory.new()
	var top := Color(0.2, 0.34, 0.5)
	f.tube([Vector3(-2.0, 0.35, 0), Vector3(-1.4, 0.12, 0), Vector3(-0.6, 0.0, 0), Vector3(0.3, 0.0, 0), Vector3(1.0, 0.02, 0), Vector3(1.5, 0.0, 0), Vector3(1.7, 0.0, 0)], [0.1, 0.26, 0.55, 0.72, 0.68, 0.42, 0.0], top, STATIC, 18)
	f.ball(Vector3(0.45, -0.26, 0), Vector3(1.05, 0.5, 0.58), Color(0.86, 0.9, 0.9), STATIC, 9, 16)
	for s in [-1.0, 1.0]:
		f.ball(Vector3(1.15, 0.12, s * 0.5), Vector3(0.07, 0.07, 0.05), Color(0.05, 0.05, 0.08), STATIC, 5, 8)
		f.tube([Vector3(0.5, -0.2, s * 0.55), Vector3(0.2, -0.45, s * 1.1), Vector3(-0.15, -0.55, s * 1.4)], [0.2, 0.17, 0.0], top.darkened(0.1), STATIC, 7)
		f.tube([Vector3(-1.95, 0.35, 0), Vector3(-2.35, 0.5, s * 0.5), Vector3(-2.75, 0.55, s * 0.85)], [0.13, 0.17, 0.0], top.darkened(0.1), STATIC, 7)
	return f.build()


static func pig() -> ArrayMesh:
	var f := MeshFactory.new()
	var skin := Color(0.55, 0.4, 0.34)
	f.ball(Vector3(0, 0.5, 0), Vector3(0.27, 0.27, 0.46), skin, STATIC, 7, 10)
	f.ball(Vector3(0, 0.56, -0.5), Vector3(0.18, 0.18, 0.2), skin.lightened(0.05), STATIC, 6, 9)
	f.tube([Vector3(0, 0.52, -0.62), Vector3(0, 0.5, -0.78)], [0.09, 0.08], Color(0.72, 0.5, 0.44), STATIC, 8)
	for s in [-1.0, 1.0]:
		f.tube([Vector3(s * 0.1, 0.7, -0.45), Vector3(s * 0.2, 0.8, -0.5)], [0.07, 0.0], skin.darkened(0.2), STATIC, 5)
		for z in [-0.28, 0.28]:
			f.tube([Vector3(s * 0.15, 0.34, z), Vector3(s * 0.15, 0.0, z)], [0.075, 0.05], skin.darkened(0.25), LEG_L if s * z < 0 else LEG_R, 5)
	return f.build()


## Muro de agua de x = 0 a x = 1, con la cresta rompiendo hacia +z.
static func surf() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shape := [[-1.5, 0.0], [-0.9, 0.42], [-0.35, 0.86], [0.05, 1.0], [0.42, 0.96], [0.56, 0.8], [0.34, 0.66], [0.16, 0.4], [0.3, 0.14], [0.75, 0.0]]
	var tone := [Color(0.05, 0.2, 0.28), Color(0.08, 0.3, 0.38), Color(0.14, 0.45, 0.5), Color(0.85, 0.94, 0.95), Color(0.95, 0.98, 1.0), Color(0.9, 0.96, 0.98), Color(0.3, 0.66, 0.68), Color(0.12, 0.42, 0.48), Color(0.07, 0.28, 0.35), Color(0.7, 0.85, 0.88)]
	var cols := 14
	var at := func(r: int, c: int) -> Vector3:
		var k := sin(c * 2.1) * 0.5 + sin(c * 0.9 + 1.0) * 0.5
		return Vector3(c / float(cols), shape[r][1] * (1.0 + k * 0.13), shape[r][0] + k * 0.14)
	for r in shape.size() - 1:
		for c in cols:
			for q in [[r, c], [r, c + 1], [r + 1, c], [r, c + 1], [r + 1, c + 1], [r + 1, c]]:
				st.set_color(tone[q[0]].darkened(0.1 * absf(sin(q[1] * 1.7))))
				st.add_vertex(at.call(q[0], q[1]))
	st.generate_normals()
	return st.commit()


## Lluvia: gotas finas repartidas; el shader las hace caer. UV.x: altura inicial, UV2.x: prisa.
static func rain() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 260:
		var p := Vector3(rng.randf_range(-9, 9), 0, rng.randf_range(-26, 5))
		var u := Vector2(rng.randf(), 0)
		var v := Vector2(rng.randf(), 0)
		for c in [Vector3(0, 0, 0), Vector3(0.03, 0, 0), Vector3(-0.11, 0.75, 0)]:
			st.set_uv(u)
			st.set_uv2(v)
			st.add_vertex(p + c)
	return st.commit()


## Sepulcro cavado en la peña; la entrada mira a +x.
static func tomb() -> ArrayMesh:
	var f := MeshFactory.new()
	var stone := Color(0.62, 0.55, 0.47)
	f.box(Vector3(-0.3, 1.3, 0), Vector3(3.2, 2.6, 3.6), stone.darkened(0.12))
	f.box(Vector3(-0.3, 2.7, 0), Vector3(3.5, 0.3, 3.9), stone)
	f.box(Vector3(1.32, 0.95, 0), Vector3(0.1, 1.7, 1.2), Color(0.05, 0.04, 0.05))
	for z in [-0.78, 0.78]:
		f.box(Vector3(1.36, 0.95, z), Vector3(0.24, 1.9, 0.3), stone.lightened(0.1))
	f.box(Vector3(1.36, 1.98, 0), Vector3(0.28, 0.28, 2.0), stone.lightened(0.14))
	f.tube([Vector3(1.48, 0.85, 1.55), Vector3(1.78, 0.85, 1.55)], [0.85, 0.85], stone.lightened(0.05), STATIC, 18) # piedra rodada
	f.ball(Vector3(1.78, 0.85, 1.55), Vector3(0.05, 0.85, 0.85), stone.lightened(0.02), STATIC, 6, 18)
	return f.build()


static func dead_tree() -> ArrayMesh:
	var f := MeshFactory.new()
	var wood := Color(0.27, 0.21, 0.18)
	f.tube([Vector3(0, 0, 0), Vector3(0.1, 0.8, 0), Vector3(-0.05, 1.6, 0.05), Vector3(0.15, 2.5, 0)], [0.2, 0.14, 0.1, 0.04], wood, STATIC, 7)
	for b in [[0.9, 1.0, 1.0], [1.3, -1.1, 0.8], [1.7, 0.7, 0.9], [2.0, -0.6, 0.6]]:
		f.tube([Vector3(0, b[0], 0), Vector3(b[1] * 0.5, b[0] + 0.35, b[2] * 0.3), Vector3(b[1], b[0] + 0.9, b[2] * 0.2)], [0.07, 0.045, 0.0], wood, STATIC, 5)
	return f.build()


static func rock(rng_seed: int) -> ArrayMesh:
	var noise := FastNoiseLite.new()
	noise.seed = rng_seed
	noise.frequency = 0.9
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var rows := 8
	var cols := 11
	var at := func(r: int, c: int) -> Vector3:
		var p := PI * r / rows
		var a := TAU * (c % cols) / cols
		var d := Vector3(sin(p) * cos(a), cos(p), sin(p) * sin(a))
		var k := 1.0 + noise.get_noise_3dv(d * 1.4) * 0.75
		var v := d * k
		v.y = lerpf(v.y, snappedf(v.y, 0.28), 0.7) # estratos
		return v
	for r in rows:
		for c in cols:
			var a: Vector3 = at.call(r, c)
			var b: Vector3 = at.call(r, c + 1)
			var d: Vector3 = at.call(r + 1, c)
			var e: Vector3 = at.call(r + 1, c + 1)
			for t in [[a, b, d], [b, e, d]]:
				var band := 0.82 + 0.18 * sin(t[0].y * 11.0)
				for v in t:
					st.set_color(Color(band, band * 0.96, band * 0.92))
					st.add_vertex(v)
	st.generate_normals()
	return st.commit()


# --- escenario de Galilea ---

static func house(lit: bool) -> ArrayMesh:
	var f := MeshFactory.new()
	var stone := Color(0.8, 0.69, 0.53)
	f.box(Vector3(0, 1.1, 0), Vector3(3.0, 2.2, 3.0), stone)
	f.box(Vector3(0, 2.26, 0), Vector3(3.2, 0.24, 3.2), stone.darkened(0.12))
	f.box(Vector3(0.5, 2.8, -0.5), Vector3(1.6, 1.0, 1.6), stone.lightened(0.08))
	f.box(Vector3(0.5, 3.35, -0.5), Vector3(1.75, 0.16, 1.75), stone.darkened(0.12))
	# puerta y ventanas miran a +X y a +Z
	f.box(Vector3(1.5, 0.75, 0.3), Vector3(0.08, 1.5, 0.8), Color(0.3, 0.17, 0.1))
	f.box(Vector3(1.52, 1.58, 0.3), Vector3(0.12, 0.16, 1.1), Color(0.45, 0.28, 0.16))
	var glass := Color(1.0, 0.66, 0.25) if lit else Color(0.2, 0.13, 0.1)
	for c in [[Vector3(1.5, 1.45, -0.85), Vector3(0.08, 0.5, 0.42)], [Vector3(-0.6, 1.4, 1.5), Vector3(0.42, 0.5, 0.08)], [Vector3(0.7, 1.4, 1.5), Vector3(0.42, 0.5, 0.08)]]:
		f.box(c[0], c[1], glass, GLOW if lit else STATIC)
	for k in 4:
		f.tube([Vector3(1.4, 2.05, -1.1 + k * 0.72), Vector3(1.85, 2.05, -1.1 + k * 0.72)], [0.06, 0.06], Color(0.4, 0.25, 0.14), STATIC, 5)
	return f.build()


static func olive() -> ArrayMesh:
	var f := MeshFactory.new()
	f.tube([Vector3(0, 0, 0), Vector3(0.12, 0.5, 0), Vector3(-0.05, 1.0, 0.05), Vector3(0.05, 1.5, 0)], [0.24, 0.17, 0.15, 0.08], Color(0.36, 0.27, 0.19), STATIC, 7)
	for b in [[0, 1.9, 0, 0.75], [0.6, 1.6, 0.2, 0.52], [-0.6, 1.65, -0.1, 0.56], [0.1, 1.6, 0.6, 0.5], [0.0, 1.7, -0.6, 0.5]]:
		f.ball(Vector3(b[0], b[1], b[2]), Vector3(b[3], b[3] * 0.72, b[3]), Color(0.42, 0.5, 0.27).lightened(b[1] * 0.08 - 0.1), STATIC, 5, 8)
	return f.build()


static func palm() -> ArrayMesh:
	var f := MeshFactory.new()
	f.tube([Vector3(0, 0, 0), Vector3(0.12, 1.4, 0), Vector3(0.3, 2.7, 0), Vector3(0.36, 3.7, 0)], [0.2, 0.14, 0.12, 0.13], Color(0.45, 0.32, 0.2), STATIC, 7)
	for i in 10:
		var a := TAU * i / 10.0
		var d := Vector3(cos(a), 0, sin(a))
		var top := Vector3(0.36, 3.7, 0)
		f.tube([top, top + d * 0.7 + Vector3(0, 0.4, 0), top + d * 1.4 + Vector3(0, 0.15, 0), top + d * 1.9 - Vector3(0, 0.6, 0)], [0.05, 0.17, 0.14, 0.0], Color(0.34, 0.48, 0.2), STATIC, 4, Color(0.55, 0.6, 0.27))
	return f.build()


static func boat(sail := true) -> ArrayMesh:
	var f := MeshFactory.new()
	var wood := Color(0.46, 0.29, 0.16)
	var cs := []
	for i in 11:
		cs.append(Vector3(0, 0.25, -2.0 + i * 0.4))
	f._patch(cs, 12, func(r: int, a: float) -> Vector3:
		var t := r / 10.0 * 2.0 - 1.0
		var w := 0.72 * sqrt(maxf(0.0, 1.0 - pow(absf(t), 2.6)))
		return Vector3(cos(a) * w, 0.25 + (sin(a) * 0.5 if sin(a) < 0.0 else 0.0) + 0.3 + t * t * 0.4, -2.0 + r * 0.4),
		func(_r: int, a: float) -> Color: return wood.darkened(0.45) if sin(a) > 0.1 else wood.lightened(0.12 * sin(a * 6.0)), STATIC)
	for z in [-0.8, 0.0, 0.8]:
		f.box(Vector3(0, 0.62, z), Vector3(1.25, 0.07, 0.24), wood.lightened(0.15))
	if not sail: # recogida por la tormenta: deja ver a Jesús
		for s in [-1.0, 1.0]:
			f.tube([Vector3(s * 0.7, 0.62, 0.9), Vector3(s * 1.5, 0.25, 1.5)], [0.035, 0.03], wood.lightened(0.2), STATIC, 5)
			f.ball(Vector3(s * 1.6, 0.2, 1.57), Vector3(0.2, 0.04, 0.12), wood.lightened(0.2), STATIC, 4, 6)
		return f.build()
	f.tube([Vector3(0, 0.4, 0.2), Vector3(0, 3.2, 0.2)], [0.06, 0.045], wood, STATIC, 6)
	f.tube([Vector3(0, 2.0, -1.2), Vector3(0, 3.5, 1.3)], [0.035, 0.03], wood, STATIC, 5)
	f.ball(Vector3(0.12, 1.95, 0.3), Vector3(0.12, 0.95, 0.85), Color(0.93, 0.87, 0.74), STATIC, 7, 10)
	return f.build()


static func column() -> ArrayMesh:
	var f := MeshFactory.new()
	var stone := Color(0.78, 0.7, 0.58)
	f.box(Vector3(0, 0.2, 0), Vector3(1.2, 0.4, 1.2), stone.darkened(0.1))
	f.tube([Vector3(0, 0.4, 0), Vector3(0, 0.6, 0), Vector3(0, 4.6, 0), Vector3(0, 4.9, 0)], [0.5, 0.4, 0.35, 0.5], stone, STATIC, 14)
	f.box(Vector3(0, 5.05, 0), Vector3(1.25, 0.3, 1.25), stone.lightened(0.06))
	return f.build()


static func wall() -> ArrayMesh:
	var f := MeshFactory.new()
	var stone := Color(0.6, 0.5, 0.4)
	for r in 6:
		for c in 3:
			var off := 0.7 if r % 2 else 0.0
			f.box(Vector3(0, 0.55 + r * 1.1, -2.8 + c * 2.8 + off), Vector3(1.0 + 0.08 * ((r + c) % 3), 1.06, 2.74), stone.darkened(0.07 * ((r * 2 + c) % 4)))
	return f.build()


static func lamp() -> ArrayMesh:
	var f := MeshFactory.new()
	var bronze := Color(0.5, 0.35, 0.14)
	f.tube([Vector3(0, 0, 0), Vector3(0, 0.1, 0), Vector3(0, 0.16, 0), Vector3(0, 1.7, 0), Vector3(0, 1.8, 0)], [0.3, 0.26, 0.06, 0.05, 0.22], bronze, STATIC, 8)
	f.tube([Vector3(0, 1.8, 0), Vector3(0, 1.95, 0), Vector3(0, 2.3, 0)], [0.1, 0.13, 0.0], Color(1.0, 0.62, 0.2), GLOW, 7)
	return f.build()


static func jars() -> ArrayMesh:
	var f := MeshFactory.new()
	for j in [[0.0, 0.0, 1.0], [0.55, 0.2, 0.75], [0.15, 0.6, 0.6]]:
		var o := Vector3(j[0], 0, j[1])
		var k: float = j[2]
		f.tube([o, o + Vector3(0, 0.12, 0) * k, o + Vector3(0, 0.42, 0) * k, o + Vector3(0, 0.72, 0) * k, o + Vector3(0, 0.84, 0) * k, o + Vector3(0, 0.9, 0) * k],
			[0.12 * k, 0.2 * k, 0.31 * k, 0.15 * k, 0.13 * k, 0.17 * k], Color(0.68, 0.38, 0.23), STATIC, 10)
	return f.build()


static func grass() -> ArrayMesh:
	var f := MeshFactory.new()
	for i in 7:
		var a := i * 2.4
		var o := Vector3(cos(a), 0, sin(a)) * 0.12 * (i % 3)
		f.tube([o, o + Vector3(cos(a) * 0.12, 0.3, sin(a) * 0.12), o + Vector3(cos(a) * 0.3, 0.52, sin(a) * 0.3)], [0.04, 0.035, 0.0], Color(0.4, 0.5, 0.2), STATIC, 3, Color(0.68, 0.7, 0.32))
	return f.build()


## Piezas de Efesios 6, en las coordenadas y con las partes animadas de jesus().
static func armor(piece: String) -> ArrayMesh:
	var f := MeshFactory.new()
	var gold := Color(0.95, 0.7, 0.26)
	var bronze := Color(0.74, 0.47, 0.17)
	match piece:
		"cinto":
			f.tube([Vector3(0, 1.055, 0), Vector3(0, 1.05, 0), Vector3(0, 0.935, 0), Vector3(0, 0.93, 0)], [0.235, 0.255, 0.255, 0.235], Color(0.5, 0.2, 0.1), STATIC, 20)
			for r in 2:
				f.tube([Vector3(0, 1.052 - r * 0.112, 0), Vector3(0, 1.036 - r * 0.112, 0)], [0.264, 0.264], gold, STATIC, 20)
			f.ball(Vector3(0, 0.99, -0.25), Vector3(0.075, 0.06, 0.035), gold, STATIC, 6, 10)
			for s in [-1.0, 1.0]:
				f.tube([Vector3(s * 0.05, 0.95, 0.255), Vector3(s * 0.07, 0.75, 0.3), Vector3(s * 0.06, 0.6, 0.33)], [0.03, 0.035, 0.04], gold, CLOTH, 6)
		"coraza":
			f.robe([[1.47, 0.15], [1.44, 0.24], [1.36, 0.292], [1.2, 0.285], [1.06, 0.25], [1.05, 0.22]], bronze, 2, 0.015, 26, 0.88, STATIC)
			f.tube([Vector3(0, 1.4, -0.2), Vector3(0, 1.2, -0.27), Vector3(0, 1.07, -0.24)], [0.03, 0.035, 0.03], gold, STATIC, 6)
			f.tube([Vector3(0, 1.42, 0.2), Vector3(0, 1.2, 0.27), Vector3(0, 1.07, 0.24)], [0.03, 0.035, 0.03], gold, STATIC, 6)
			for s in [-1.0, 1.0]:
				f.ball(Vector3(s * 0.265, 1.41, 0), Vector3(0.13, 0.1, 0.15), bronze, STATIC, 7, 12)
				f.ball(Vector3(s * 0.285, 1.35, 0), Vector3(0.125, 0.07, 0.145), gold, STATIC, 6, 12)
		"calzado":
			for s in [-1.0, 1.0]:
				var leg := LEG_L if s < 0 else LEG_R
				f.ball(Vector3(s * 0.12, 0.065, -0.2), Vector3(0.085, 0.07, 0.165), Color(0.6, 0.34, 0.15), leg, 6, 10)
				f.tube([Vector3(s * 0.12, 0.05, -0.24), Vector3(s * 0.12, 0.24, -0.3), Vector3(s * 0.12, 0.44, -0.27)], [0.07, 0.085, 0.05], gold, leg, 8)
				f.tube([Vector3(s * 0.12, 0.05, 0.3), Vector3(s * 0.12, 0.24, 0.34), Vector3(s * 0.12, 0.44, 0.29)], [0.07, 0.085, 0.05], gold, leg, 8)
		"escudo":
			var c := Vector3(-0.47, 0.98, -0.14)
			f.ball(c, Vector3(0.33, 0.45, 0.045), gold, ARM_L, 9, 22)
			f.ball(c, Vector3(0.285, 0.4, 0.062), Color(0.66, 0.1, 0.1), ARM_L, 9, 22)
			f.box(c, Vector3(0.075, 0.62, 0.15), gold, ARM_L)
			f.box(c + Vector3(0, 0.08, 0), Vector3(0.42, 0.075, 0.15), gold, ARM_L)
		"yelmo":
			f.ball(Vector3(0, 1.835, 0.03), Vector3(0.222, 0.205, 0.232), gold, STATIC, 9, 18)
			f.tube([Vector3(0, 1.94, -0.18), Vector3(0, 2.09, -0.05), Vector3(0, 2.1, 0.12), Vector3(0, 1.95, 0.29), Vector3(0, 1.72, 0.36)], [0.02, 0.05, 0.06, 0.055, 0.02], Color(0.72, 0.1, 0.1), STATIC, 8)
			for s in [-1.0, 1.0]:
				f.tube([Vector3(s * 0.2, 1.86, -0.03), Vector3(s * 0.205, 1.72, -0.05), Vector3(s * 0.17, 1.62, -0.08)], [0.05, 0.045, 0.015], gold, STATIC, 6)
		"espada":
			var h := Vector3(0.305, 0.73, -0.065)
			f.tube([h + Vector3(0, 0, 0.13), h + Vector3(0, 0, -0.1)], [0.024, 0.024], Color(0.4, 0.2, 0.1), ARM_R, 7)
			f.ball(h + Vector3(0, 0, 0.15), Vector3(0.04, 0.04, 0.04), gold, ARM_R, 5, 8)
			f.box(h + Vector3(0, 0, -0.11), Vector3(0.26, 0.05, 0.045), gold, ARM_R)
			f.tube([h + Vector3(0, 0, -0.12), h + Vector3(0, 0, -0.85), h + Vector3(0, 0, -1.08)], [0.05, 0.045, 0.0], Color(1.0, 0.98, 0.9), ARM_R, 4)
	return f.build()


## Gigante con maza. 0 Potestad, 1 Gobernador de tinieblas, 2 Principado, 3 Malicia espiritual.
static func giant(kind: int) -> ArrayMesh:
	var f := MeshFactory.new()
	var skin: Color = [Color(0.5, 0.12, 0.09), Color(0.17, 0.16, 0.33), Color(0.55, 0.3, 0.1), Color(0.24, 0.36, 0.17)][kind]
	var eye: Color = [Color(1.0, 0.75, 0.1), Color(0.45, 0.8, 1.0), Color(1.0, 0.2, 0.05), Color(0.9, 1.0, 0.25)][kind]
	var iron := Color(0.24, 0.21, 0.23)
	var bone := Color(0.8, 0.7, 0.52)
	f.ball(Vector3(0, 1.02, 0.02), Vector3(0.36, 0.34, 0.3), skin, STATIC, 9, 14)
	f.ball(Vector3(0, 1.38, 0.03), Vector3(0.5, 0.34, 0.33), skin.lightened(0.05), STATIC, 9, 16)
	for s in [-1.0, 1.0]:
		f.ball(Vector3(s * 0.19, 1.5, -0.16), Vector3(0.23, 0.13, 0.13), skin.lightened(0.04), STATIC, 7, 10)
		for k in 3: # abdomen
			f.ball(Vector3(s * 0.1, 1.27 - k * 0.12, -0.24 - k * 0.02), Vector3(0.1, 0.055, 0.07), skin.lightened(0.05), STATIC, 5, 8)
		f.ball(Vector3(s * 0.52, 1.56, 0.02), Vector3(0.21, 0.19, 0.21), iron, STATIC, 7, 12)
		for k in 3:
			f.tube([Vector3(s * (0.45 + k * 0.1), 1.7 - k * 0.05, 0), Vector3(s * (0.5 + k * 0.15), 1.9 - k * 0.11, 0.02)], [0.045, 0.0], bone, STATIC, 6)
		var arm := ARM_L if s < 0 else ARM_R
		f.tube([Vector3(s * 0.55, 1.52, 0), Vector3(s * 0.7, 1.22, -0.03), Vector3(s * 0.7, 1.0, -0.12), Vector3(s * 0.68, 0.72, -0.28)], [0.15, 0.19, 0.14, 0.12], skin, arm, 10)
		f.tube([Vector3(s * 0.69, 0.98, -0.13), Vector3(s * 0.68, 0.78, -0.25)], [0.165, 0.15], iron, arm, 10)
		f.ball(Vector3(s * 0.67, 0.64, -0.31), Vector3(0.13, 0.13, 0.13), skin.darkened(0.15), arm, 7, 10)
		var leg := LEG_L if s < 0 else LEG_R
		f.tube([Vector3(s * 0.2, 0.92, 0), Vector3(s * 0.26, 0.55, -0.06), Vector3(s * 0.25, 0.3, -0.02), Vector3(s * 0.25, 0.06, 0)], [0.2, 0.19, 0.14, 0.12], skin.darkened(0.1), leg, 10)
		f.ball(Vector3(s * 0.25, 0.07, -0.1), Vector3(0.15, 0.08, 0.23), iron, leg, 6, 10)
		f.ball(Vector3(s * 0.085, 1.83, -0.225), Vector3(0.05, 0.026, 0.025), eye, GLOW, 5, 8)
		f.tube([Vector3(s * 0.02, 1.88, -0.23), Vector3(s * 0.15, 1.9, -0.2)], [0.03, 0.025], skin.darkened(0.45), STATIC, 6)
		f.tube([Vector3(s * 0.09, 1.66, -0.22), Vector3(s * 0.11, 1.8, -0.28)], [0.032, 0.0], bone, STATIC, 6)
		var hs: Array = [[0.42, 2.12, 0.3, 2.42], [0.5, 1.95, 0.62, 2.35], [0.3, 2.15, 0.52, 2.5], [0.42, 1.98, 0.36, 1.68]][kind]
		f.tube([Vector3(s * 0.15, 1.95, 0), Vector3(s * hs[0], hs[1], 0.0), Vector3(s * hs[2], hs[3], -0.12)], [0.085, 0.07, 0.0], Color(0.12, 0.1, 0.1), STATIC, 8, bone)
	f.ball(Vector3(0, 1.8, -0.03), Vector3(0.21, 0.22, 0.21), skin, STATIC, 9, 14)
	f.ball(Vector3(0, 1.68, -0.12), Vector3(0.17, 0.1, 0.13), skin.darkened(0.12), STATIC, 7, 12)
	f.robe([[0.98, 0.37], [0.8, 0.4], [0.5, 0.44]], Color(0.25, 0.13, 0.09), 7, 0.2, 26, 0.9)
	f.tube([Vector3(0, 1.0, 0), Vector3(0, 0.9, 0)], [0.385, 0.385], iron, STATIC, 18)
	f.ball(Vector3(0, 0.95, -0.37), Vector3(0.11, 0.1, 0.05), bone, STATIC, 6, 10)
	# maza con púas en la mano derecha
	var h := Vector3(0.67, 0.64, -0.31)
	f.tube([h + Vector3(0, 0.05, 0.25), h + Vector3(0, 0, -0.5), h + Vector3(0, -0.02, -0.65), h + Vector3(0, -0.05, -1.1), h + Vector3(0, -0.05, -1.2)], [0.04, 0.055, 0.13, 0.19, 0.08], Color(0.3, 0.19, 0.11), ARM_R, 10)
	for k in 8:
		var a := k * 2.4
		var p := h + Vector3(cos(a) * 0.16, -0.04 + sin(a) * 0.16, -0.72 - k * 0.055)
		f.tube([p, p + Vector3(cos(a), sin(a), 0) * 0.15], [0.035, 0.0], iron.lightened(0.3), ARM_R, 5)
	return f.build()


## Media luna de luz del tajo de la espada, acostada y mirando hacia -z.
static func crescent() -> ArrayMesh:
	var f := MeshFactory.new()
	for i in 17:
		var a := lerpf(0.12, PI - 0.12, i / 16.0)
		var thick := sin((a - 0.12) / (PI - 0.24) * PI)
		for r in [1.0, 1.0 - thick * 0.32]:
			f._v.append(Vector3(cos(a) * r, 0, -sin(a) * r * 0.62 + 0.3))
			f._n.append(Vector3.UP)
			f._c.append(Color(1, 1, 1))
			f._uv.append(Vector2(i / 16.0, 0.0 if r == 1.0 else 1.0))
		if i:
			var b := i * 2
			f._i.append_array([b - 2, b - 1, b, b, b - 1, b + 1])
	return f.build()
