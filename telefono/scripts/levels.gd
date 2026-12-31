class_name Levels
## Contenido del Mundo 1. Citas: Reina-Valera 1909.

const V4 := "Escrito está: No con solo el pan vivirá el hombre, mas con toda palabra que sale de la boca de Dios."
const V7 := "Escrito está además: No tentarás al Señor tu Dios."
const V10 := "Vete, Satanás, que escrito está: Al Señor tu Dios adorarás y á él solo servirás."

const TEMPTATIONS := [
	{"q": "Si eres Hijo de Dios, di que estas piedras se hagan pan.", "qref": "Mateo 4:3", "a": V4, "aref": "Mateo 4:4"},
	{"q": "Si eres Hijo de Dios, échate abajo.", "qref": "Mateo 4:6", "a": V7, "aref": "Mateo 4:7"},
	{"q": "Todo esto te daré, si postrado me adorares.", "qref": "Mateo 4:9", "a": V10, "aref": "Mateo 4:10"},
]

const ALL := [
	{
		"name": "Llevado al desierto", "theme": "day",
		"intro": "Entonces Jesús fué llevado del Espíritu al desierto, para ser tentado del diablo.", "intro_ref": "Mateo 4:1",
		"outro": "Porque no nos ha dado Dios el espíritu de temor, sino el de fortaleza, y de amor, y de templanza.", "outro_ref": "2 Timoteo 1:7",
		"boss": {"name": "Espíritu de Temor", "hp": 1300.0, "kind": 0, "orb_every": 3.6, "minions": 8},
		"quiz": false,
		"events": [
			{"t": 1.0, "k": "gate", "l": ["add", 5], "r": ["add", 2]},
			{"t": 4.0, "k": "wave", "n": 36, "x": 0.0, "w": 2.5},
			{"t": 9.0, "k": "person", "x": -2.4},
			{"t": 11.0, "k": "wave", "n": 56, "x": 1.2, "w": 2.6},
			{"t": 16.0, "k": "gate", "l": ["add", -5], "r": ["mul", 2]},
			{"t": 19.0, "k": "wave", "n": 100, "x": 0.0, "w": 3.4},
			{"t": 25.0, "k": "person", "x": 2.4},
			{"t": 27.0, "k": "gate", "l": ["pow", 0.5], "r": ["add", 8]},
			{"t": 30.0, "k": "wave", "n": 150, "x": 0.0, "w": 3.6},
			{"t": 38.0, "k": "boss"},
		],
	},
	{
		"name": "Cuarenta días y cuarenta noches", "theme": "dusk",
		"intro": "Y habiendo ayunado cuarenta días y cuarenta noches, después tuvo hambre.", "intro_ref": "Mateo 4:2",
		"outro": "Porque no tenemos lucha contra sangre y carne; sino contra principados, contra potestades...", "outro_ref": "Efesios 6:12",
		"boss": {"name": "Principado del Desierto", "hp": 3400.0, "kind": 1, "orb_every": 2.9, "minions": 12},
		"quiz": false,
		"events": [
			{"t": 1.0, "k": "gate", "l": ["add", 4], "r": ["add", 8]},
			{"t": 4.0, "k": "wave", "n": 72, "x": -1.0, "w": 2.8},
			{"t": 9.0, "k": "person", "x": 2.6},
			{"t": 11.0, "k": "gate", "l": ["pow", 0.5], "r": ["add", -8]},
			{"t": 14.0, "k": "wave", "n": 140, "x": 0.0, "w": 3.6},
			{"t": 21.0, "k": "person", "x": -2.6},
			{"t": 23.0, "k": "gate", "l": ["mul", 0.5], "r": ["mul", 2]},
			{"t": 26.0, "k": "wave", "n": 200, "x": 0.8, "w": 3.2},
			{"t": 33.0, "k": "person", "x": 1.0},
			{"t": 35.0, "k": "gate", "l": ["add", 12], "r": ["pow", 0.5]},
			{"t": 38.0, "k": "wave", "n": 280, "x": 0.0, "w": 3.8},
			{"t": 48.0, "k": "boss"},
		],
	},
	{
		"name": "El tentador", "theme": "night",
		"intro": "Y llegándose á él el tentador, dijo: Si eres Hijo de Dios, di que estas piedras se hagan pan.", "intro_ref": "Mateo 4:3",
		"outro": "El diablo entonces le dejó: y he aquí los ángeles llegaron y le servían.", "outro_ref": "Mateo 4:11",
		"boss": {"name": "Satanás", "hp": 7000.0, "kind": 2, "orb_every": 2.3, "minions": 16},
		"quiz": true,
		"events": [
			{"t": 1.0, "k": "gate", "l": ["add", 10], "r": ["pow", 0.5]},
			{"t": 4.0, "k": "wave", "n": 85, "x": 1.0, "w": 2.8},
			{"t": 10.0, "k": "gate", "l": ["add", -10], "r": ["add", 12]},
			{"t": 13.0, "k": "wave", "n": 140, "x": -0.6, "w": 3.2},
			{"t": 20.0, "k": "person", "x": -2.8},
			{"t": 22.0, "k": "gate", "l": ["mul", 2], "r": ["mul", 0.5]},
			{"t": 25.0, "k": "wave", "n": 250, "x": 0.0, "w": 3.8},
			{"t": 33.0, "k": "person", "x": 2.8},
			{"t": 35.0, "k": "gate", "l": ["add", -15], "r": ["pow", 1.0]},
			{"t": 38.0, "k": "wave", "n": 320, "x": 0.0, "w": 3.8},
			{"t": 47.0, "k": "gate", "l": ["add", 15], "r": ["add", 5]},
			{"t": 50.0, "k": "wave", "n": 330, "x": 0.0, "w": 3.8},
			{"t": 60.0, "k": "boss"},
		],
	},
]
