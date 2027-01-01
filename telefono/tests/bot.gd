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
		s.holding = s.bind_progress < 1.0
		s.tap()
		return
	if s.state == "rescue":
		s.tap()
		return
	if s.state == "quiz":
		s.answer(true)
		return
	var x := s.player_x
	var best := -99.0
	for i in s.ex.size():
		if s.ez[i] > best:
			best = s.ez[i]
			x = s.ex[i]
	if not s.boss.is_empty() and best < -10.0:
		x = s.boss.x
	var giant := false
	for g in s.giants:
		if g.z > best - 2.0:
			giant = true
			x = g.x
			if g.get("wind", 0.0) > 0.0: # salir del círculo
				x = g.tx + (2.4 if g.tx < 0.0 else -2.4)
	for g in s.gates:
		if g.z > -14.0:
			x = -1.8 if gate_score(s, g.l) > gate_score(s, g.r) else 1.8
	for p in s.people:
		if p.z > -9.0 and p.z < 1.0:
			x = p.x
	for p in s.pickups:
		if p.z > -9.0 and p.z < 1.0:
			x = p.x
	for w in s.swells:
		if w.z > -14.0:
			x = w.x
	if s.level.get("boat", false) and s.water > 0.3 and not s.kids:
		s.tap()
	if not s.orbs.is_empty() and s.orbs[0].t > 0.35:
		var pick := x
		var cost := 1e9
		for k in 29: # el lugar libre más cercano
			var c := -3.5 + k * 0.25
			var bad := 0.0
			for o in s.orbs:
				if absf(o.x - c) < 1.4:
					bad = 100.0
			if bad + absf(c - s.player_x) < cost:
				cost = bad + absf(c - s.player_x)
				pick = c
		x = pick
	elif not giant and best < -9.0:
		for c in s.coins:
			if c.z > -6.0 and c.z < 0.5:
				x = c.x
				break
	s.set_target(x)
	if s.kids:
		return
	if giant or best > -12.0 or s.boss.get("here", false):
		if not s.use_fast() and not s.use_fire() and not s.use_fish():
			s.use_lions()
	for r in s.rings:
		if r > -4.0:
			s.jump()
	if s.pray >= 1.0 and s.rings.is_empty() and s.orbs.is_empty() and (s.faith < 70.0 or s.angels < 30):
		s.start_prayer()
	if s.praise >= 1.0 and (best > -7.0 or (giant and s.giants[0].z > -9.0) or s.boss.get("here", false)):
		s.start_praise()
	if s.net >= 1.0:
		var near := 0
		for i in s.ex.size():
			if s.ez[i] > -9.0 and absf(s.ex[i] - s.player_x) < 2.5:
				near += 1
		if near > 12 or giant or (not s.boss.is_empty() and s.boss.here and absf(s.boss.x - s.player_x) < 2.0):
			s.cast_net()
