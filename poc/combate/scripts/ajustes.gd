# Los números del "tacto" del combate, todos juntos. En el juego se cambian en vivo con F1 (panel.gd) y se guardan en el
# ordenador de quien juega. Aquí están los de fábrica: si unos gustan más, se copian aquí.
extends Node

const ARCHIVO := "user://ajustes.json"
# clave: [nombre, valor de fábrica, mínimo, máximo, paso]
const LISTA := {
	"velocidad": ["Velocidad de Johnny", 265.0, 150.0, 400.0, 5.0],
	"ritmo_golpes": ["Rapidez de los golpes", 1.0, 0.6, 1.6, 0.05],
	"iman": ["Imán hacia el enemigo", 1.0, 0.0, 1.6, 0.1],
	"parry_ventana": ["Ventana del parry (s)", 0.22, 0.08, 0.4, 0.01],
	"parry_espera": ["Espera entre parrys (s)", 0.34, 0.1, 0.8, 0.02],
	"aviso_brillo": ["Antelación del destello (s)", 0.32, 0.15, 0.6, 0.01],
	"esquiva_distancia": ["Distancia de la esquiva", 165.0, 80.0, 260.0, 5.0],
	"esquiva_dura": ["Duración de la esquiva (s)", 0.17, 0.1, 0.35, 0.01],
	"esquiva_recarga": ["Recarga de la esquiva (s)", 0.65, 0.2, 1.6, 0.05],
	"perfecta_ventana": ["Ventana de esquiva perfecta (s)", 0.2, 0.05, 0.4, 0.01],
	"lento_dura": ["Cámara lenta (s)", 1.2, 0.0, 3.0, 0.1],
	"margen": ["Memoria de botones (s)", 0.18, 0.0, 0.4, 0.01],
	"paron": ["Parón de los golpes", 1.0, 0.0, 2.0, 0.1],
	"temblor": ["Temblor de cámara", 1.0, 0.0, 2.0, 0.1],
	"atacantes": ["Zombis que atacan a la vez", 2.0, 1.0, 6.0, 1.0],
	"enemigo_ritmo": ["Rapidez de los enemigos", 1.0, 0.5, 1.6, 0.05],
	"dano_recibido": ["Daño que recibe Johnny", 1.2, 0.0, 3.0, 0.1],
}

var v := {}


func _ready() -> void:
	de_fabrica()
	if FileAccess.file_exists(ARCHIVO) and OS.get_cmdline_user_args().is_empty():   # (las pruebas, con los de fábrica)
		var leido = JSON.parse_string(FileAccess.get_file_as_string(ARCHIVO))
		if leido is Dictionary:
			for k in leido:
				if LISTA.has(k):
					v[k] = float(leido[k])


func de_fabrica() -> void:
	for k in LISTA:
		v[k] = LISTA[k][1]


func guardar() -> void:
	var f := FileAccess.open(ARCHIVO, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(v, "\t"))
