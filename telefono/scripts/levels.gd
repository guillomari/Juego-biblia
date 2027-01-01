class_name Levels
## Contenido de los mundos. Citas: Reina-Valera 1909.

const V4 := "Escrito está: No con solo el pan vivirá el hombre, mas con toda palabra que sale de la boca de Dios."
const V7 := "Escrito está además: No tentarás al Señor tu Dios."
const V10 := "Vete, Satanás, que escrito está: Al Señor tu Dios adorarás y á él solo servirás."

const LEPER := "Quiero, sé limpio."
const PARALYTIC := "Levántate, y toma tu lecho, y vete á tu casa."
const REBUKE := "Enmudece, y sal de él."
const FOLLOW := "Venid en pos de mí, y os haré pescadores de hombres."

const WORLDS := [
	{"name": "El Desierto", "end": "Mundo 1 completo. Sigue Galilea."},
	{"name": "Galilea", "end": "Mundo 2 completo. Próximo: el mar y Gadara."},
]
const PER_WORLD := 3

## Efesios 6:14-17. "say" es el archivo en audio/voz.
const ARMOR := {
	"cinto": {"name": "Cinto de la verdad", "effect": "Pierdes menos ángeles"},
	"coraza": {"name": "Cota de justicia", "effect": "Protege tu fe"},
	"calzado": {"name": "Calzado del evangelio", "effect": "Esquivas mejor los dardos"},
	"escudo": {"name": "Escudo de la fe", "effect": "Detiene un golpe fuerte"},
	"yelmo": {"name": "Yelmo de salud", "effect": "Te levanta una vez"},
	"espada": {"name": "Espada del Espíritu", "effect": "Tajos de luz que atraviesan"},
}

## Palabras que Jesús dice en la batalla. "power": fall (caen demonios), guard (nada lo daña), light (fe y ángeles), beam (golpe de luz al más fuerte).
const WORDS := {
	"p_mil": {"name": "¡Caerán mil!", "ref": "Salmo 91:7", "power": "fall"},
	"p_campo": {"name": "¡No temeré!", "ref": "Salmo 27:3", "power": "fall"},
	"p_luz": {"name": "¡Luz del mundo!", "ref": "Juan 8:12", "power": "fall"},
	"p_temere": {"name": "¡Dios me guarda!", "ref": "Salmo 27:1", "power": "guard"},
	"p_herramienta": {"name": "¡No prosperará!", "ref": "Isaías 54:17", "power": "guard"},
	"p_fuerza": {"name": "¡Nada os dañará!", "ref": "Lucas 10:19", "power": "light"},
	"p_vencido": {"name": "¡He vencido!", "ref": "Juan 16:33", "power": "light"},
	"p_potestad": {"name": "¡Toda potestad!", "ref": "Mateo 28:18", "power": "beam"},
	"p_rodilla": {"name": "¡Toda rodilla!", "ref": "Filipenses 2:10", "power": "beam"},
	"p_abismo": {"name": "¡Al abismo!", "ref": "Apocalipsis 20:3", "power": "beam"},
	"p_rayo": {"name": "¡Como un rayo!", "ref": "Lucas 10:18", "power": "beam"},
}
## Profetas que Jesús encuentra en el camino: cada uno deja su poder para todo el nivel.
const PROPHETS := {
	"elias": {"name": "Elías", "say": "e_fuego", "ref": "2 Reyes 1:10", "gift": "Fuego del cielo"},
	"daniel": {"name": "Daniel", "say": "e_leones", "ref": "Daniel 6:22", "gift": "Resiste el mal y suelta leones de luz"},
}
const CROWD_WORDS := ["p_mil", "p_campo", "p_luz"]
const GIANT_WORDS := ["p_temere", "p_fuerza", "p_herramienta"]
## Con el jefe, al bajar su vida a cada fracción; no coinciden con las preguntas.
const BOSS_AT := [0.68, 0.36, 0.1]

const HINT_BAD := "Esa palabra es verdad, pero no responde a esto."

## Preguntas del jefe, en orden. "at": fracción de vida en que se detiene. "a": respuesta correcta.
const TEMPTATIONS := [
	{"at": 0.8, "head": "Tentación 1 de 3", "ask": "¿Con qué palabra responde Jesús?", "q": "Si eres Hijo de Dios, di que estas piedras se hagan pan.", "qref": "Mateo 4:3", "vq": "d_piedras", "va": "j_pan", "a": V4, "aref": "Mateo 4:4", "others": [V7, V10], "cost": 25.0},
	{"at": 0.5, "head": "Tentación 2 de 3", "ask": "¿Con qué palabra responde Jesús?", "q": "Si eres Hijo de Dios, échate abajo.", "qref": "Mateo 4:6", "vq": "d_abajo", "va": "j_tentaras", "a": V7, "aref": "Mateo 4:7", "others": [V4, V10], "cost": 25.0},
	{"at": 0.2, "head": "Tentación 3 de 3", "ask": "¿Con qué palabra responde Jesús?", "q": "Todo esto te daré, si postrado me adorares.", "qref": "Mateo 4:9", "vq": "d_todo", "va": "j_vete", "a": V10, "aref": "Mateo 4:10", "others": [V4, V7], "cost": 25.0},
]
const UNCLEAN := [
	{"at": 0.5, "head": "El espíritu inmundo da voces", "ask": "¿Qué le ordena Jesús?", "q": "¿Qué tienes con nosotros, Jesús Nazareno? ¿Has venido á destruirnos?", "qref": "Marcos 1:24", "vq": "d_nosotros", "va": "j_enmudece", "a": REBUKE, "aref": "Marcos 1:25", "others": [LEPER, FOLLOW], "cost": 25.0},
]
const ASK_LEPER := {"head": "Un leproso, de rodillas", "ask": "¿Qué le dice Jesús?", "q": "Si quieres, puedes limpiarme.", "qref": "Marcos 1:40", "vq": "q_leproso", "va": "j_leproso", "a": LEPER, "aref": "Marcos 1:41", "others": [PARALYTIC, REBUKE], "cost": 10.0}
const ASK_PARALYTIC := {"head": "Un paralítico", "ask": "¿Qué le dice Jesús?", "q": "Entonces vinieron á él unos trayendo un paralítico, que era traído por cuatro.", "qref": "Marcos 2:3", "vq": "q_paralitico", "va": "j_paralitico", "a": PARALYTIC, "aref": "Marcos 2:11", "others": [LEPER, FOLLOW], "cost": 10.0}

const ALL := [
	{
		"name": "Llevado al desierto", "theme": "day",
		"say_in": "n1_in", "say_out": ["n1_out"], "say_cast": "j_echo", "boss_words": ["p_potestad", "p_rodilla", "p_abismo"],
		"intro": "Entonces Jesús fué llevado del Espíritu al desierto, para ser tentado del diablo.", "intro_ref": "Mateo 4:1",
		"outro": "Porque no nos ha dado Dios el espíritu de temor, sino el de fortaleza, y de amor, y de templanza.", "outro_ref": "2 Timoteo 1:7",
		"boss": {"name": "Espíritu de Temor", "hp": 3150.0, "kind": 0, "orb_every": 3.6, "minions": 8},
		"quiz": [],
		"events": [
			{"t": 1.0, "k": "gate", "l": ["add", 5], "r": ["add", 2]},
			{"t": 4.0, "k": "wave", "n": 50, "x": 0.0, "w": 2.5},
			{"t": 6.5, "k": "armor", "p": "espada", "x": 2.0},
			{"t": 9.0, "k": "person", "x": -2.4},
			{"t": 11.0, "k": "wave", "n": 78, "x": 1.2, "w": 2.6},
			{"t": 14.5, "k": "prophet", "x": 2.0, "who": "elias"},
			{"t": 16.0, "k": "gate", "l": ["add", -5], "r": ["mul", 2]},
			{"t": 19.0, "k": "wave", "n": 141, "x": 0.0, "w": 3.4},
			{"t": 21.5, "k": "armor", "p": "escudo", "x": -2.0},
			{"t": 24.0, "k": "giant", "name": "Potestad", "hp": 500.0, "x": 0.0},
			{"t": 25.0, "k": "person", "x": 2.4},
			{"t": 27.0, "k": "gate", "l": ["pow", 0.5], "r": ["add", 8]},
			{"t": 30.0, "k": "wave", "n": 212, "x": 0.0, "w": 3.6},
			{"t": 37.0, "k": "giant", "name": "Gobernador de tinieblas", "hp": 1080.0, "x": 0.0},
			{"t": 38.0, "k": "boss"},
		],
	},
	{
		"name": "Cuarenta días y cuarenta noches", "theme": "dusk",
		"say_in": "n2_in", "say_out": ["n2_out"], "say_cast": "j_echo", "boss_words": ["p_vencido", "p_potestad", "p_abismo"],
		"intro": "Y habiendo ayunado cuarenta días y cuarenta noches, después tuvo hambre.", "intro_ref": "Mateo 4:2",
		"outro": "Porque no tenemos lucha contra sangre y carne; sino contra principados, contra potestades...", "outro_ref": "Efesios 6:12",
		"boss": {"name": "Principado del Desierto", "hp": 6070.0, "kind": 1, "orb_every": 2.9, "minions": 12},
		"quiz": [],
		"events": [
			{"t": 1.0, "k": "gate", "l": ["add", 4], "r": ["add", 8]},
			{"t": 4.0, "k": "wave", "n": 92, "x": -1.0, "w": 2.8},
			{"t": 6.5, "k": "armor", "p": "espada", "x": 2.2},
			{"t": 9.0, "k": "person", "x": 2.6},
			{"t": 11.0, "k": "gate", "l": ["pow", 0.5], "r": ["add", -8]},
			{"t": 12.8, "k": "armor", "p": "cinto", "x": -2.0},
			{"t": 14.0, "k": "wave", "n": 180, "x": 0.0, "w": 3.6},
			{"t": 18.0, "k": "giant", "name": "Potestad", "hp": 410.0, "x": 0.0},
			{"t": 20.0, "k": "prophet", "x": -2.2, "who": "daniel"},
			{"t": 21.0, "k": "person", "x": -2.6},
			{"t": 23.0, "k": "gate", "l": ["mul", 0.5], "r": ["mul", 2]},
			{"t": 24.6, "k": "armor", "p": "escudo", "x": 2.2},
			{"t": 26.0, "k": "wave", "n": 257, "x": 0.8, "w": 3.2},
			{"t": 30.0, "k": "armor", "p": "coraza", "x": -2.4},
			{"t": 31.0, "k": "giant", "name": "Gobernador de tinieblas", "hp": 870.0, "x": 0.0},
			{"t": 33.0, "k": "person", "x": 1.0},
			{"t": 35.0, "k": "gate", "l": ["add", 12], "r": ["pow", 0.5]},
			{"t": 38.0, "k": "wave", "n": 360, "x": 0.0, "w": 3.8},
			{"t": 46.0, "k": "giant", "name": "Principado", "hp": 1510.0, "x": 0.0},
			{"t": 48.0, "k": "boss"},
		],
	},
	{
		"name": "El tentador", "theme": "night",
		"say_in": "n3_in", "say_out": ["n3_out", "n3_end"], "say_cast": "j_vete_corto", "boss_words": ["p_potestad", "p_rodilla", "p_rayo"],
		"intro": "Y llegándose á él el tentador, dijo: Si eres Hijo de Dios, di que estas piedras se hagan pan.", "intro_ref": "Mateo 4:3",
		"outro": "El diablo entonces le dejó: y he aquí los ángeles llegaron y le servían.", "outro_ref": "Mateo 4:11",
		"boss": {"name": "Satanás", "hp": 10110.0, "kind": 2, "orb_every": 2.3, "minions": 16},
		"quiz": TEMPTATIONS,
		"events": [
			{"t": 1.0, "k": "gate", "l": ["add", 10], "r": ["pow", 0.5]},
			{"t": 4.0, "k": "wave", "n": 95, "x": 1.0, "w": 2.8},
			{"t": 6.0, "k": "armor", "p": "espada", "x": -2.2},
			{"t": 10.0, "k": "gate", "l": ["add", -10], "r": ["add", 12]},
			{"t": 11.8, "k": "armor", "p": "escudo", "x": 2.2},
			{"t": 13.0, "k": "wave", "n": 158, "x": -0.6, "w": 3.2},
			{"t": 14.0, "k": "prophet", "x": 2.2, "who": "elias"},
			{"t": 17.0, "k": "giant", "name": "Potestad", "hp": 420.0, "x": 0.0},
			{"t": 20.0, "k": "person", "x": -2.8},
			{"t": 22.0, "k": "gate", "l": ["mul", 2], "r": ["mul", 0.5]},
			{"t": 23.8, "k": "armor", "p": "cinto", "x": -2.2},
			{"t": 25.0, "k": "wave", "n": 283, "x": 0.0, "w": 3.8},
			{"t": 29.0, "k": "armor", "p": "coraza", "x": 2.0},
			{"t": 29.0, "k": "prophet", "x": -2.2, "who": "daniel"},
			{"t": 31.0, "k": "giant", "name": "Gobernador de tinieblas", "hp": 1010.0, "x": 0.0},
			{"t": 33.0, "k": "person", "x": 2.8},
			{"t": 35.0, "k": "gate", "l": ["add", -15], "r": ["pow", 1.0]},
			{"t": 36.8, "k": "armor", "p": "calzado", "x": 2.2},
			{"t": 38.0, "k": "wave", "n": 362, "x": 0.0, "w": 3.8},
			{"t": 47.0, "k": "gate", "l": ["add", 15], "r": ["add", 5]},
			{"t": 48.6, "k": "armor", "p": "yelmo", "x": -2.2},
			{"t": 50.0, "k": "wave", "n": 373, "x": 0.0, "w": 3.8},
			{"t": 57.0, "k": "giant", "name": "Principado", "hp": 1760.0, "x": -1.5},
			{"t": 57.1, "k": "giant", "name": "Potestad", "hp": 1090.0, "x": 1.5},
			{"t": 60.0, "k": "boss"},
		],
	},
	{
		"name": "Pescadores de hombres", "theme": "shore", "music": "galilea",
		"say_in": "j_venid", "say_out": ["n4_out"], "say_cast": "j_echo", "boss_words": ["p_potestad", "p_rodilla", "p_abismo"],
		"intro": "Venid en pos de mí, y os haré pescadores de hombres.", "intro_ref": "Mateo 4:19",
		"outro": "El pueblo asentado en tinieblas, vió gran luz; y á los sentados en región y sombra de muerte, luz les esclareció.", "outro_ref": "Mateo 4:16",
		"boss": {"name": "Espíritu de Tinieblas", "hp": 5780.0, "kind": 3, "orb_every": 3.0, "minions": 10},
		"quiz": [],
		"events": [
			{"t": 1.0, "k": "gate", "l": ["add", 6], "r": ["add", 3]},
			{"t": 4.0, "k": "wave", "n": 71, "x": 0.5, "w": 2.6},
			{"t": 6.5, "k": "armor", "p": "espada", "x": 2.2},
			{"t": 9.0, "k": "person", "x": -2.4, "call": "Pedro"},
			{"t": 11.0, "k": "person", "x": -2.4, "call": "Andrés"},
			{"t": 14.0, "k": "wave", "n": 157, "x": 0.0, "w": 3.6},
			{"t": 17.0, "k": "armor", "p": "escudo", "x": 2.0},
			{"t": 18.5, "k": "giant", "name": "Potestad", "hp": 460.0, "x": 0.0},
			{"t": 20.0, "k": "gate", "l": ["mul", 2], "r": ["add", -6]},
			{"t": 23.0, "k": "wave", "n": 171, "x": 0.4, "w": 3.2},
			{"t": 25.0, "k": "brute", "n": 2, "x": 0.0, "w": 1.6},
			{"t": 26.0, "k": "prophet", "x": 2.0, "who": "elias"},
			{"t": 27.5, "k": "armor", "p": "cinto", "x": -2.0},
			{"t": 28.8, "k": "giant", "name": "Gobernador de tinieblas", "hp": 980.0, "x": 0.0},
			{"t": 30.0, "k": "person", "x": -2.4, "call": "Jacobo"},
			{"t": 32.0, "k": "person", "x": -2.4, "call": "Juan"},
			{"t": 34.0, "k": "gate", "l": ["add", 8], "r": ["pow", 0.5]},
			{"t": 35.8, "k": "armor", "p": "coraza", "x": 2.2},
			{"t": 37.0, "k": "wave", "n": 328, "x": 0.0, "w": 3.8},
			{"t": 40.0, "k": "brute", "n": 3, "x": 0.0, "w": 2.6},
			{"t": 47.0, "k": "giant", "name": "Malicia espiritual", "hp": 1820.0, "x": 0.0},
			{"t": 48.0, "k": "boss"},
		],
	},
	{
		"name": "Al ponerse el sol", "theme": "village", "music": "galilea", "disciples": true,
		"say_in": "n5_in", "say_out": ["n5_out"], "say_cast": "j_echo", "boss_words": ["p_vencido", "p_potestad", "p_abismo"],
		"intro": "Y cuando fué la tarde, luego que el sol se puso, traían á él todos los que tenían mal, y endemoniados.", "intro_ref": "Marcos 1:32",
		"outro": "El mismo tomó nuestras enfermedades, y llevó nuestras dolencias.", "outro_ref": "Mateo 8:17",
		"boss": {"name": "Espíritu de Enfermedad", "hp": 7900.0, "kind": 4, "orb_every": 3.0, "orbs": 2, "minions": 14},
		"quiz": [],
		"events": [
			{"t": 1.0, "k": "gate", "l": ["add", 5], "r": ["add", 10]},
			{"t": 4.0, "k": "person", "x": 2.4, "name": "Suegra de Pedro", "done": "La fiebre la dejó", "say": "sana_suegra"},
			{"t": 6.0, "k": "wave", "n": 115, "x": -0.5, "w": 3.2},
			{"t": 10.0, "k": "armor", "p": "espada", "x": -2.0},
			{"t": 13.0, "k": "person", "x": -2.0, "name": "Leproso", "done": "¡El leproso fué limpio!", "say": "", "ask": ASK_LEPER},
			{"t": 16.0, "k": "gate", "l": ["pow", 0.5], "r": ["mul", 0.5]},
			{"t": 17.8, "k": "armor", "p": "escudo", "x": -2.2},
			{"t": 18.0, "k": "wave", "n": 182, "x": 0.0, "w": 3.6},
			{"t": 21.0, "k": "brute", "n": 3, "x": 0.0, "w": 2.4},
			{"t": 23.0, "k": "prophet", "x": 2.0, "who": "daniel"},
			{"t": 24.0, "k": "giant", "name": "Potestad", "hp": 650.0, "x": 0.0},
			{"t": 26.0, "k": "person", "x": 2.6},
			{"t": 28.0, "k": "person", "x": -0.5},
			{"t": 30.0, "k": "gate", "l": ["mul", 2], "r": ["add", 12]},
			{"t": 31.8, "k": "armor", "p": "cinto", "x": -2.2},
			{"t": 33.0, "k": "wave", "n": 292, "x": 0.0, "w": 3.8},
			{"t": 38.0, "k": "armor", "p": "coraza", "x": 2.2},
			{"t": 40.0, "k": "giant", "name": "Gobernador de tinieblas", "hp": 1300.0, "x": 0.0},
			{"t": 42.0, "k": "person", "x": 1.8, "name": "Paralítico", "done": "¡El paralítico anda!", "say": "", "ask": ASK_PARALYTIC},
			{"t": 45.0, "k": "gate", "l": ["add", 12], "r": ["add", -12]},
			{"t": 45.8, "k": "armor", "p": "calzado", "x": -2.2},
			{"t": 47.0, "k": "wave", "n": 316, "x": 0.0, "w": 3.8},
			{"t": 50.0, "k": "brute", "n": 5, "x": 0.0, "w": 3.2},
			{"t": 56.0, "k": "armor", "p": "yelmo", "x": 1.5},
			{"t": 57.0, "k": "giant", "name": "Malicia espiritual", "hp": 2100.0, "x": 0.0},
			{"t": 59.0, "k": "boss"},
		],
	},
	{
		"name": "En la sinagoga", "theme": "synagogue", "music": "battle", "disciples": true, "captive": true,
		"say_in": "n6_in", "say_out": ["n6_out"], "say_cast": "j_enmudece", "boss_words": ["p_vencido", "p_potestad", "p_abismo"],
		"intro": "Y había en la sinagoga de ellos un hombre con espíritu inmundo, el cual dió voces.", "intro_ref": "Marcos 1:23",
		"outro": "¿Qué nueva doctrina es ésta, que con potestad aun á los espíritus inmundos manda, y le obedecen?", "outro_ref": "Marcos 1:27",
		"boss": {"name": "Espíritu inmundo", "hp": 9660.0, "kind": 5, "orb_every": 2.5, "orbs": 2, "minions": 18},
		"quiz": UNCLEAN,
		"events": [
			{"t": 1.0, "k": "gate", "l": ["pow", 0.5], "r": ["add", 10]},
			{"t": 4.0, "k": "wave", "n": 126, "x": 0.8, "w": 3.0},
			{"t": 6.0, "k": "armor", "p": "espada", "x": 2.0},
			{"t": 8.0, "k": "brute", "n": 2, "x": -1.0, "w": 1.4},
			{"t": 12.0, "k": "gate", "l": ["add", 14], "r": ["add", -10]},
			{"t": 13.8, "k": "armor", "p": "escudo", "x": -2.2},
			{"t": 15.0, "k": "wave", "n": 213, "x": -0.4, "w": 3.4},
			{"t": 17.0, "k": "prophet", "x": 2.2, "who": "elias"},
			{"t": 20.0, "k": "giant", "name": "Potestad", "hp": 710.0, "x": 0.0},
			{"t": 22.0, "k": "person", "x": 2.6},
			{"t": 24.0, "k": "gate", "l": ["mul", 0.5], "r": ["mul", 2]},
			{"t": 25.8, "k": "armor", "p": "cinto", "x": 2.2},
			{"t": 27.0, "k": "wave", "n": 327, "x": 0.0, "w": 3.8},
			{"t": 31.0, "k": "brute", "n": 4, "x": 0.0, "w": 3.0},
			{"t": 34.0, "k": "armor", "p": "coraza", "x": 2.0},
			{"t": 34.0, "k": "prophet", "x": -2.0, "who": "daniel"},
			{"t": 36.0, "k": "giant", "name": "Gobernador de tinieblas", "hp": 1430.0, "x": 0.0},
			{"t": 38.0, "k": "person", "x": -2.6},
			{"t": 40.0, "k": "gate", "l": ["pow", 0.5], "r": ["add", 14]},
			{"t": 41.8, "k": "armor", "p": "calzado", "x": 2.2},
			{"t": 43.0, "k": "wave", "n": 414, "x": 0.0, "w": 3.8},
			{"t": 48.0, "k": "brute", "n": 6, "x": 0.0, "w": 3.4},
			{"t": 53.0, "k": "armor", "p": "yelmo", "x": -1.5},
			{"t": 55.0, "k": "giant", "name": "Malicia espiritual", "hp": 1760.0, "x": -1.6},
			{"t": 55.1, "k": "giant", "name": "Principado", "hp": 1760.0, "x": 1.6},
			{"t": 57.0, "k": "boss"},
		],
	},
]


static func world_of(i: int) -> int:
	return i / PER_WORLD


static func is_last(i: int) -> bool:
	return i % PER_WORLD == PER_WORLD - 1
