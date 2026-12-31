# Camino de Luz · Mundo 1: el Desierto

Juego 3D para Android hecho con [Godot 4.8](https://godotengine.org/download).

## Cómo se juega
- **Un dedo:** desliza para mover a Jesús. La luz sale sola.
- **Dos dedos:** acercan o alejan la cámara. En computadora: flechas o ratón, y la rueda.
- Elige puertas buenas (Oración, Palabra, Ayuno) y evita Temor y Duda.
- Acércate a los enfermos para sanarlos. Al vencer al jefe, toca rápido para atarlo.

## Abrirlo en la computadora
Instala Godot 4.8, pulsa *Importar*, elige `telefono/project.godot` y presiona F5.

## Dónde cambiar cosas
| Archivo | Qué contiene |
|---|---|
| `scripts/levels.gd` | Niveles, versículos, jefes y dificultad |
| `scripts/sim.gd` | Reglas del juego |
| `scripts/mesh_factory.gd` | Forma y colores de los personajes |
| `scripts/world.gd` | Escenario, cámara y efectos |
| `scripts/main.gd` | Pantallas y control táctil |
| `tools/make_audio.py` | Música y sonidos |

## Pruebas
```
godot --headless --path telefono --import
godot --headless --path telefono -s tests/run_tests.gd
godot --headless --path telefono -s tests/run_app_tests.gd
```

## Crear el APK
Con el SDK de Android y las plantillas de Godot instaladas, define `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`,
`_USER` y `_PASSWORD`, y ejecuta:
```
godot --headless --path telefono --export-release Android build/camino-de-luz.apk
```
La llave de firma no se guarda en el repositorio.

## Licencias
Textos: Reina-Valera 1909 (dominio público). Tipografías Cinzel y Alegreya Sans: OFL, en `fonts/`.
Modelos y sonidos: generados por el código de este proyecto.
