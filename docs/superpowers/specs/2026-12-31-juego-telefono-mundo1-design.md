# Juego de teléfono, Mundo 1: el Desierto

## Intención
Juego bíblico para Android, vertical y de un dedo, inspirado en la mecánica de
multitudes de los anuncios de *Total Battle*, con arte, personajes y nombre propios.
Es el primero de dos juegos: después viene la aventura para computadora. Comparten
mundos, versículos y personajes. Aprobado por el usuario en la conversación.

## Qué hace
- Jesús avanza por un cañón; se mueve de lado a lado con el dedo. La luz sale sola.
- Puertas: Oración (+ángeles), Palabra (×ángeles), Ayuno (+fuerza); Temor y Duda restan.
- Enfermos y cautivos: al acercarse, Jesús los sana y caminan con él.
- Enemigos: solo demonios y un jefe. Nunca personas.
- Jefe vencido: se ata con toques rápidos y se echa fuera.
- Cámara alta que se acerca sola en milagros, jefes y victoria; zoom con dos dedos.
- Fe a cero: Jesús no muere; se vuelve a orar y se reinicia el nivel.
- 3 niveles de 1 a 2 minutos. Jefes: Espíritu de Temor, Principado del Desierto, Satanás.
- Satanás presenta las tres tentaciones de Mateo 4; se responde con el versículo correcto.
  Al final se va "por un tiempo" (Lucas 4:13).
- El progreso se guarda en el teléfono.

## Límites
- Reina-Valera 1909 literal (dominio público). Las licencias creativas se dicen en Créditos.
- Sin compras, anuncios, internet ni recolección de datos.
- Fuera de alcance: iPhone, tienda de Google, mundos 2 a 6, juego de computadora.
- El juego web actual (`index.html`) no se toca.

## Enfoques considerados
1. **Godot para ambos juegos (elegido):** ligero para la laptop del usuario, exporta a Android y Windows.
2. Unreal: mejor imagen, pero la gráfica integrada no lo mueve bien.
3. Un solo juego para ambos: incómodo en teléfono o corto en computadora.

## Decisiones técnicas
Godot 4.8, renderizador Compatibility. Reglas separadas de la imagen para poder probarlas.
Modelos 3D generados por código, multitudes con MultiMesh, audio sintetizado.
