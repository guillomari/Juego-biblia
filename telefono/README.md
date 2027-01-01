# Camino de Luz

Juego 3D para Android hecho con [Godot 4.8](https://godotengine.org/download).

Mundos listos: **1. El Desierto**, **2. Galilea** y **3. El Mar** (tres niveles cada uno).

## Cómo se juega
- **Un dedo:** desliza para mover a Jesús. La luz sale sola.
- **Modo Niños:** solo un dedo, enemigos más suaves, la Red sale sola y hay una segunda oportunidad.
- **Modo Aventura:** desliza rápido hacia arriba para saltar las ondas de fuego; **Orar** (quieto 2 s, recupera fe) y **Alabar** (detiene a los enemigos 3 s).
- **Dos dedos:** acercan o alejan la cámara. En computadora: flechas o ratón, y la rueda.
- Elige puertas buenas (Oración, Palabra, Ayuno) y evita Temor y Duda.
- Acércate a los enfermos para sanarlos. Al vencer al jefe, toca rápido para atarlo.
- En Galilea, llama a Pedro, Andrés, Jacobo y Juan. Con ellos puedes echar la **Red** de luz.
- Recoge la **armadura de Dios** (Efesios 6): espada, escudo, coraza, cinto, calzado y yelmo. Cada pieza protege o da fuerza.
- Los **gigantes** cierran el paso: esquiva su maza y sus dardos hasta vencerlos.
- **El Mar.** En la barca: busca el paso entre las olas y toca la pantalla para sacar el agua; para calmar la tormenta, mantén el dedo y suelta. Sobre las aguas: corre hacia Pedro y toca rápido para levantarlo. Legión se reparte entre sombras: el verdadero está donde está el hombre.
- **Profetas:** Elías (fuego), Daniel (leones) y Jonás (el gran pez) dejan su poder durante el nivel.
- Algunos enfermos hablan: elige la palabra que Jesús les dijo.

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
| `scripts/armor_row.gd` | Dibujo de la armadura en la pantalla |
| `audio/voz/` | Voces de los versículos |
| `tools/make_audio.py` | Música y sonidos |

## Pruebas
```
godot --headless --path telefono --import
godot --headless --path telefono -s tests/run_tests.gd        # reglas
godot --headless --path telefono -s tests/run_tests.gd -- 3   # dificultad de un nivel (1 a 9)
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
Modelos, música y efectos: generados por el código de este proyecto. Voces: generadas con inteligencia artificial (ElevenLabs).

## Si un teléfono va lento o parpadea
En el inicio, cambia *Gráficos* a **ligeros**. También se activa solo cuando el juego va lento.
