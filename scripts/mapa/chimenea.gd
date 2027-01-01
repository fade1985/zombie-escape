# El fuego de la chimenea del salón de trofeos del piso del cazador (1 ene 2027, el dueño): las llamas de pixel art de siempre
# (Llamas.llama) encima de las brasas del dibujo (mueble-cazachimenea.png, de GPT, que viene sin llamas), y su luz naranja, que tiembla.
# Va de hijo del mueble (mapa.gd, poner_chimenea). Solo es ambiente: no quema.
extends Node2D

const BASE := -50.0   # lo alto de las brasas, en unidades desde el pie del mueble
# cada llama: a qué distancia del centro, su ancho y su alto (en píxeles del dibujo) y su ritmo
const LLAMAS := [[-15.0, 4, 8, 1.3], [14.0, 4, 9, 4.1], [-7.0, 6, 13, 2.7], [6.0, 6, 12, 5.9], [0.0, 5, 15, 0.4]]

var luz: Node2D       # la lámpara (escenas/luces) que alumbra el salón
var mapa: Node
var zona := -1
var t := 0.0


func _ready() -> void:
	var sin_luz := CanvasItemMaterial.new()
	sin_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED   # (el fuego se ve igual a oscuras)
	material = sin_luz


func _process(delta: float) -> void:
	t += delta
	if luz:
		luz.fuerza = 1.05 + 0.1 * sin(t * 9.0) + 0.07 * sin(t * 21.3 + 1.7)
	modulate.a = (1.0 - (mapa.niebla.get(zona, 0.0) if mapa else 0.0)) * (luz.corte if luz else 1.0)   # en una habitación sin descubrir, no se ve
	queue_redraw()


func _draw() -> void:
	for l in LLAMAS:
		Llamas.llama(self, l[0], BASE, l[1], l[2], t, l[3])
