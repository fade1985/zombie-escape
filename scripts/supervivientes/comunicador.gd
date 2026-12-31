# El comunicador de la entrada de la sala de servidores (31 dic, el dueño), en la pared del control de accesos: una cámara de
# seguridad que sigue a Johnny y, debajo, un interfono con su pantallita, por el que habla el informático joven (hackeo.gd). Se usa
# con la E hasta que se ha hablado con él. Dibujo provisional, con código, a píxeles de 2 unidades; el nodo va en el pie de la pared.
extends Node2D

signal usado

const ZONA := preload("res://scripts/mapa/zona_usar.gd")
const EXCLAMACION := preload("res://scripts/mapa/exclamacion.gd")
const NEGRO := Color("#14151d")
const GRIS := Color("#565e72")
const CLARO := Color("#a8b1c6")
const VERDE := Color("#58ff8a")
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
	# la cámara, que mira hacia donde está Johnny
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	var lado := 0
	if johnny and absf(johnny.global_position.x - global_position.x) > 50.0:
		lado = 1 if johnny.global_position.x > global_position.x else -1
	pixel(-1, -46, 2, 4, GRIS)
	pixel(-6 + lado, -43, 12, 7, NEGRO)
	pixel(-5 + lado, -42, 10, 5, GRIS)
	pixel(-5 + lado, -42, 10, 1, CLARO)
	pixel(-2 + lado * 3, -41, 4, 4, NEGRO)
	pixel(-1 + lado * 3, -40, 2, 2, ROJO if fmod(t, 1.2) < 0.6 else ROJO.darkened(0.6))
	# el interfono: la pantallita, la rejilla del altavoz y el botón
	pixel(-9, -32, 18, 19, NEGRO)
	pixel(-8, -31, 16, 17, GRIS)
	pixel(-8, -31, 16, 1, CLARO)
	pixel(-6, -29, 12, 7, NEGRO)
	if habla or llama:
		for i in 5:
			var alto := 1 + int(absf(sin(t * 9.0 + i * 1.7)) * 4.0) if habla else (3 if fmod(t, 0.8) < 0.4 else 1)
			pixel(-5 + i * 2, -23 - alto, 1, alto, VERDE)
	for i in 3:
		pixel(-6, -20 + i * 2, 7, 1, NEGRO)
	pixel(3, -20, 3, 3, VERDE if llama and fmod(t, 0.8) < 0.4 else VERDE.darkened(0.6))


func pixel(x: int, y: int, ancho: int, alto: int, color: Color) -> void:
	draw_rect(Rect2(x * 2, y * 2, ancho * 2, alto * 2), color)
