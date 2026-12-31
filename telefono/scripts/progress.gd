class_name Progress
## Guarda, por mundo, el último nivel abierto. Un archivo dañado equivale a empezar de cero.
## El primer nivel de cada mundo siempre está abierto.

const PATH := "user://progreso.cfg"


static func _key(world: int) -> String:
	return "mundo%d" % (world + 1)


static func setting(key: String, normal: Variant, path := PATH) -> Variant:
	var c := ConfigFile.new()
	c.load(path)
	var v: Variant = c.get_value("ajustes", key, normal)
	return v if typeof(v) == typeof(normal) else normal


static func set_setting(key: String, value: Variant, path := PATH) -> void:
	var c := ConfigFile.new()
	c.load(path)
	c.set_value("ajustes", key, value)
	c.save(path)


static func unlocked_in(world: int, path := PATH) -> int:
	var c := ConfigFile.new()
	if c.load(path) != OK:
		return 0
	var v: Variant = c.get_value(_key(world), "abierto", 0)
	return clampi(v, 0, Levels.PER_WORLD - 1) if v is int else 0


static func is_open(level: int, path := PATH) -> bool:
	return level % Levels.PER_WORLD <= unlocked_in(Levels.world_of(level), path)


static func won(level: int, path := PATH) -> void:
	var c := ConfigFile.new()
	c.load(path)
	var w := Levels.world_of(level)
	c.set_value(_key(w), "abierto", clampi(maxi(level % Levels.PER_WORLD + 1, unlocked_in(w, path)), 0, Levels.PER_WORLD - 1))
	c.set_value("general", "mundo", mini(w + 1, Levels.WORLDS.size() - 1) if Levels.is_last(level) else w)
	c.save(path)


## Mundo que se muestra al abrir. Quien ya abrió el último nivel del Mundo 1 en la 0.1 ve el 2.
static func current_world(path := PATH) -> int:
	var c := ConfigFile.new()
	if c.load(path) != OK:
		return 0
	var v: Variant = c.get_value("general", "mundo", 1 if unlocked_in(0, path) == Levels.PER_WORLD - 1 else 0)
	return clampi(v, 0, Levels.WORLDS.size() - 1) if v is int else 0
