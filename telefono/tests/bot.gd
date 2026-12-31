extends RefCounted
## Jugador automático compartido por las pruebas y las capturas.


static func gate_score(s: Sim, op: Array) -> float:
	match op[0]:
		"mul": return s.angels * (op[1] - 1.0)
		"pow": return 28.0 * op[1]
	return op[1]


## Puerta buena, persona cercana, esquivar orbes, buscar la multitud.
static func act(s: Sim) -> void:
	if s.state == "bind":
		s.tap_bind()
		return
	if s.state == "quiz":
		s.answer(s.quiz_index)
		return
	var x := s.player_x
	var best := -99.0
	for i in s.ex.size():
		if s.ez[i] > best:
			best = s.ez[i]
			x = s.ex[i]
	if not s.boss.is_empty() and best < -10.0:
		x = s.boss.x
	for g in s.gates:
		if g.z > -14.0:
			x = -1.8 if gate_score(s, g.l) > gate_score(s, g.r) else 1.8
	for p in s.people:
		if p.z > -9.0 and p.z < 1.0:
			x = p.x
	for o in s.orbs:
		if o.t > 0.45 and absf(o.x - x) < 1.5:
			x = o.x + (1.7 if o.x < 0.0 else -1.7)
	s.set_target(x)
