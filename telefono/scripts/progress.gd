class_name Progress
## Guarda el último nivel abierto. Un archivo dañado equivale a empezar de cero.

const PATH := "user://progreso.cfg"


static func load_unlocked(path := PATH) -> int:
	var c := ConfigFile.new()
	if c.load(path) != OK:
		return 0
	var v: Variant = c.get_value("mundo1", "abierto", 0)
	return clampi(v, 0, Levels.ALL.size() - 1) if v is int else 0


static func unlock(i: int, path := PATH) -> void:
	var c := ConfigFile.new()
	c.set_value("mundo1", "abierto", clampi(maxi(i, load_unlocked(path)), 0, Levels.ALL.size() - 1))
	c.save(path)
