# El comunicador de la entrada de la sala de servidores (31 dic, el dueño), en la pared del control de accesos: un interfono
# con cámara, que sigue a Johnny, y una pantallita, por el que habla el informático joven (hackeo.gd). Se usa
# con la E hasta que se ha hablado con él. El dibujo, de una foto del
# dueño (GPT, tools/muebles_gpt.py sercomunicador), a escala 1 como los paneles de pared; el nodo va en el pie de la pared.
extends Node2D

signal usado

const ZONA := preload("res://scripts/mapa/zona_usar.gd")
const EXCLAMACION := preload("res://scripts/mapa/exclamacion.gd")
const DIBUJO := preload("res://assets/sprites/mueble-sercomunicador.png")
const ESQUINA := Vector2(-17, -84)   # la de arriba a la izquierda del dibujo (34 × 56)
const NEGRO := Color("#14151d")
const LENTE := Color("#2f56c8")
const CIAN := Color("#2ff0ff")
const APAGADO := Color("#1f5a1c")
const ROJO := Color("#ff4a4a")

var llama := true        # espera a que Johnny le conteste
var habla := false       # el informático está hablando: la pantallita se mueve
var t := 0.0
var zona: Area2D


func _ready() -> void:
	var luce := CanvasItemMaterial.new()   # (que se vea a oscuras)
	luce.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = luce
	zona = ZONA.new()
	zona.montar_rect(Rect2(-40, -2, 80, 52))
	zona.puede = func(): return llama
	zona.boton = Idioma.t("Hablar")
	zona.usar.connect(func():
		if llama:
			llama = false
			usado.emit())
	add_child(zona)
	var marca := EXCLAMACION.new()
	marca.condicion = func(): return llama
	marca.position = Vector2(0, -112)
	add_child(marca)


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	draw_texture(DIBUJO, ESQUINA)
	# la cámara: la lente mira hacia donde está Johnny, entre sus dos pilotos rojos, que parpadean
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	var lado := 0
	if johnny and absf(johnny.global_position.x - global_position.x) > 50.0:
		lado = 1 if johnny.global_position.x > global_position.x else -1
	punto(14, 14, 6, 5, NEGRO)
	punto(15 + lado * 2, 14, 4, 5, LENTE)
	punto(15 + lado * 2, 14, 2, 2, Color.WHITE)
	if fmod(t, 1.2) < 0.6:
		punto(9, 16, 2, 2, ROJO)
		punto(23, 16, 2, 2, ROJO)
	# la pantallita: la voz, mientras habla, o una luz que late, mientras llama; y su botón
	punto(6, 42, 13, 5, NEGRO)
	if habla or llama:
		for i in 6:
			var alto := 1 + int(absf(sin(t * 9.0 + i * 1.7)) * 4.0) if habla else (3 if fmod(t, 0.8) < 0.4 else 1)
			punto(7 + i * 2, 47 - alto, 1, alto, CIAN)
	if not llama or fmod(t, 0.8) >= 0.4:
		punto(23, 41, 5, 6, APAGADO)


# En píxeles de su dibujo
func punto(x: int, y: int, ancho: int, alto: int, color: Color) -> void:
	draw_rect(Rect2(ESQUINA + Vector2(x, y), Vector2(ancho, alto)), color)
