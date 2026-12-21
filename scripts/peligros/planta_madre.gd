# La planta madre del invernadero de Torre Velaria (20-21 dic, la pensó el dueño): una flor monstruosa, la madre de todas las del
# invernadero, pegada a la pared en el medio de la nave de cultivo, con sus raíces en estrella por la pared. Es un enemigo fuerte de la
# sala, con su barra de vida, como la reina del animalario; no el jefe de la planta.
# Dónde: en el centro de la pared de arriba de la nave, que no tiene puertas. El invernadero siempre tiene la entrada abajo: del revés
# (con la planta en la pared de abajo) no quedaba bien y el dueño lo quitó (21 dic; Planta.SOLO_PUERTA_ARRIBA).
# Los dibujos son de GPT (assets/sources/planta-madre-gpt, reducidos con tools/muebles_gpt.py): viva y marchitándose, un estado por
# cada válvula de riego cerrada, hasta muerta. Todos del mismo tamaño y encajados uno encima de otro. La flor no se mueve nunca: solo
# laten sus raíces, que se hinchan y se deshinchan como venas (21 dic, el dueño). Ese latido, de PixelLab, con la flor del dibujo
# pegada encima, en una hoja de 8 fotogramas por estado (tools/planta_madre.py), que va de ida y vuelta; la muerta, quieta.
# Lo monta mapa.gd (PELIGROS) con los datos que le pone peligros.gd: {tipo, sala, hecho}. Sus dibujos van en "cosas" y se van con el
# mapa: aquí no se borran al salir de la escena, porque el mapa se guarda y se vuelve a él (partida.gd, dejar_mapa).
extends Node2D

const ESTADOS := [preload("res://assets/sprites/planta-madre-viva-latido.png"),
	preload("res://assets/sprites/planta-madre-marchita1-latido.png"), preload("res://assets/sprites/planta-madre-marchita2-latido.png"),
	preload("res://assets/sprites/planta-madre-marchita3-latido.png"), preload("res://assets/sprites/planta-madre-muerta.png")]
const FOTOGRAMAS := 8
# La tira de raíces que cubre la pared de arriba de la nave, de punta a punta, por detrás de la planta y de los muebles (se repite: sus
# dos puntas casan). Late a la vez que la planta: sus 8 fotogramas, uno debajo de otro (tools/planta_madre.py). Al morir, seca y quieta
const RAICES := preload("res://assets/sprites/planta-madre-raices-pared-latido.png")
const RAICES_SECAS := preload("res://assets/sprites/planta-madre-raices-pared-secas.png")
const RAICES_BAJO := 4.0       # lo que baja la tira por debajo del pie del muro (el resto, en la cara de la pared)
# Lo que dura cada fotograma del latido: más despacio cuanto más marchita
const LATIDO := [0.11, 0.13, 0.16, 0.2]
# Lo que sube el dibujo por encima del pie del muro (21 dic, el dueño: la flor, en la pared y no en el suelo): la flor queda a caballo
# del pie del muro, más en la cara de la pared que en el suelo; las raíces de arriba se salen por lo alto del mapa
const SOBRE_PARED := 110.0

var datos: Dictionary
var mapa: Node
var nave: Dictionary
var dibujo: Sprite2D
var raices: Sprite2D
var estado := 0                # 0, viva; 1 a 3, marchita (las válvulas cerradas); 4, muerta
var latido := 0.0              # por dónde va el latido, en fotogramas (de ida y vuelta: 0 a 14)


func montar(d: Dictionary, m: Node) -> void:
	datos = d
	mapa = m
	name = "PlantaMadre"   # no-tr (nombre de nodo)
	nave = m.sitio.apt.salas[d.sala]
	var c: float = m.CASILLA
	var x: float = (nave.c0 + nave.ancho / 2.0) * c
	var pared: float = nave.f0 * c
	# las raíces de la pared, justo por detrás de la planta
	raices = Sprite2D.new()
	raices.texture = RAICES
	raices.centered = false
	raices.scale = Vector2(2, 2)
	raices.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	raices.region_enabled = true
	raices.region_rect = Rect2(0, 0, nave.ancho * c / 2.0, RAICES_SECAS.get_height())
	raices.position = Vector2(nave.c0 * c, pared + 1.0)
	raices.offset = Vector2(0, -(RAICES_SECAS.get_height() * 2.0 - RAICES_BAJO + 1.0) / 2.0)
	m.cosas.add_child(raices)
	raices.set_meta("sala", d.sala)
	dibujo = Sprite2D.new()
	dibujo.centered = false
	dibujo.scale = Vector2(2, 2)
	poner_estado(estado)
	var ancho := dibujo.texture.get_width() * 2.0 / dibujo.hframes
	# Va en "cosas" (ordenadas por su "y") justo por delante del pie del muro, para que la cara de la pared no la corte: los muebles
	# de los lados, que están más abajo, le tapan las raíces, y Johnny pasa siempre por delante
	dibujo.position = Vector2(roundf((x - ancho / 2.0) / 2.0) * 2.0, pared + 2.0)
	dibujo.offset = Vector2(0, -(SOBRE_PARED + 2.0) / 2.0)
	m.cosas.add_child(dibujo)
	# (y con la luz de lo que está en un muro, como las caras de muro: la de su habitación solo alumbra del pie del muro para abajo,
	# y la dejaba a oscuras. mapa.separar_salas no la cambia si ya lleva su sala)
	dibujo.set_meta("sala", d.sala)


# Un estado de la planta (marchitándose con cada válvula cerrada; 4, muerta), con su dibujo
func poner_estado(e: int) -> void:
	estado = e
	dibujo.texture = ESTADOS[e]
	dibujo.hframes = FOTOGRAMAS if e < 4 else 1
	dibujo.frame = 0
	if is_instance_valid(raices):
		raices.texture = RAICES if e < 4 else RAICES_SECAS
		raices.region_rect.position.y = 0


func _process(delta: float) -> void:
	if estado >= 4:
		return
	var vuelta := FOTOGRAMAS * 2 - 2
	latido = fmod(latido + delta / LATIDO[estado], vuelta)
	var f := int(latido)
	dibujo.frame = f if f < FOTOGRAMAS else vuelta - f
	raices.region_rect.position.y = dibujo.frame * RAICES_SECAS.get_height()
