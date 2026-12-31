# Plan: juego de teléfono, Mundo 1

**Spec:** `docs/superpowers/specs/2026-12-31-juego-telefono-mundo1-design.md`

**Arquitectura:** `Sim` (reglas puras, sin nodos) emite eventos; `World` los dibuja en 3D;
`Main` maneja pantallas y dedos. Proyecto en `telefono/`.

## Restricciones
Godot 4.8 · Android arm64 · vertical 720×1280 · textos en español · versículos RV1909 literales.

## Casos que hay que cuidar
1. El dedo se suelta o entra un segundo dedo: Jesús no salta de lugar.
2. Llega una llamada: el juego se pausa solo.
3. Respuesta equivocada a una tentación: resta fe y permite reintentar.
4. Más de 150 ángeles o cientos de demonios: no se dispara el consumo.
5. Archivo de progreso dañado: empieza en el nivel 1 sin cerrarse.

## Tareas
- [x] 1. Reglas: `scripts/sim.gd`, `scripts/levels.gd`; pruebas en `tests/run_tests.gd`,
      con un jugador automático que debe ganar los 3 niveles y uno inmóvil que pierde el 3.
- [x] 2. Personajes y escenario: `scripts/mesh_factory.gd`, `scripts/world.gd`, `shaders/`.
- [x] 3. Pantallas, control táctil, cámara y guardado: `scripts/main.gd`, `scripts/progress.gd`.
- [x] 4. Sonido: `tools/make_audio.py`, `scripts/sound.gd`.
- [x] 5. Revisión visual con capturas, exportar el APK y verificar su firma.

Prueba: `godot --headless --path telefono -s tests/run_tests.gd` termina en `0 fallos`.
