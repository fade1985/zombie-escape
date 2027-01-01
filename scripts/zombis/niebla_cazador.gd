# La niebla morada del cazador cuando es invisible (zombi_cazador.gd): dos cintas finas que ondulan a su alrededor, muy tenues (el dueño), y
# las que va dejando atrás al correr, que se borran poco a poco. Con sus ojos, es lo único que se ve de él a oscuras (no le afecta la
# penumbra). El dibujo es de PixelLab (tools/niebla_cazador.py): 8 fotogramas en bucle, fundidos uno con otro para que vaya suave.
extends Node2D

const HOJA := preload("res://assets/sprites/niebla-cazador.png")
const CASILLA := 96.0
const PIE := Vector2(49, 94)    # el punto de abajo de las cintas, dentro de la casilla
const SUELO := 44.0             # a qué altura quedan sus pies, desde el cazador
const TENUE := 0.25             # lo que se ve la que lleva puesta
const TENUE_RASTRO := 0.16      # y las que deja, recién soltadas
const RITMO := 5.0              # fotogramas por segundo
const CADA := 44.0              # suelta una cada tantas unidades que corre
const DURA := 1.1

var cazador: Node2D
var rastro: Array = []   # [dónde, edad, fotograma por el que empieza, del revés]
var ultima := Vector2.INF
var t := 0.0


func _ready() -> void:
	name = "Niebla"   # no-tr (nombre de nodo)
	top_level = true   # (las que suelta se quedan donde salen)
	z_index = 4
	var sin_luz := CanvasItemMaterial.new()
	sin_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = sin_luz


func _process(delta: float) -> void:
	t += delta
	for r in rastro:
		r[1] += delta
		r[0].y -= 9.0 * delta
	rastro = rastro.filter(func(r): return r[1] < DURA)
	if puesta() <= 0.0:
		ultima = Vector2.INF
	elif ultima == Vector2.INF:
		ultima = cazador.global_position
	elif ultima.distance_to(cazador.global_position) >= CADA:
		rastro.append([ultima, 0.0, randf() * 8.0, randf() < 0.5])
		ultima = cazador.global_position
	queue_redraw()


# Lo que se ve la suya: aparece según se va él
func puesta() -> float:
	return 1.0 - cazador.visto if cazador.fase == 2 and cazador.estado != "muerto" else 0.0


func _draw() -> void:
	for r in rastro:
		cintas(r[0], r[2] + r[1] * RITMO, r[3], TENUE_RASTRO * (1.0 - r[1] / DURA))
	if puesta() > 0.0:
		cintas(cazador.global_position, t * RITMO, false, TENUE * puesta())


func cintas(donde: Vector2, fotograma: float, del_reves: bool, tenue: float) -> void:
	var k := int(fotograma)
	var paso := fotograma - k
	draw_set_transform(((donde + Vector2(0, SUELO)) / 2.0).round() * 2.0, 0.0, Vector2(-2 if del_reves else 2, 2))
	for par in [[k % 8, 1.0 - paso], [(k + 1) % 8, paso]]:
		var casilla := Rect2(Vector2(par[0] % 4, par[0] / 4) * CASILLA, Vector2(CASILLA, CASILLA))
		draw_texture_rect_region(HOJA, Rect2(-PIE, casilla.size), casilla, Color(1, 1, 1, tenue * par[1]))
	draw_set_transform(Vector2.ZERO)
