# La niebla morada que arrastra el cazador cuando es invisible (zombi_cazador.gd): va soltando nubes de píxeles gordos que se quedan atrás
# y se deshacen. Con sus ojos, es lo único que se ve de él a oscuras (no le afecta la penumbra).
extends Node2D

const CADA := 0.05
const DURA := 0.9
const PIXEL := 4.0
const TONOS := [Color(0.42, 0.2, 0.72), Color(0.55, 0.3, 0.9), Color(0.3, 0.13, 0.55)]

var cazador: Node2D
var nubes: Array = []   # [dónde, edad, radio, tono]
var t := 0.0


func _ready() -> void:
	name = "Niebla"   # no-tr (nombre de nodo)
	top_level = true   # (las nubes se quedan donde salen)
	z_index = 4
	var sin_luz := CanvasItemMaterial.new()
	sin_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = sin_luz


func _process(delta: float) -> void:
	t += delta
	if cazador.fase == 2 and cazador.visto < 0.9 and cazador.estado != "muerto":
		while t >= CADA:
			t -= CADA
			nubes.append([cazador.global_position + Vector2(randf_range(-16, 16), randf_range(-34, 24)), 0.0, randf_range(9, 20), TONOS.pick_random()])
	else:
		t = 0.0
	for n in nubes:
		n[1] += delta
		n[0].y -= 9.0 * delta
	nubes = nubes.filter(func(n): return n[1] < DURA)
	queue_redraw()


func _draw() -> void:
	for n in nubes:
		var k: float = n[1] / DURA
		var r: float = n[2] * (0.6 + 0.6 * k)
		var color := Color(n[3], 0.3 * (1.0 - k))
		# un círculo a cuadros: cada fila, un rectángulo encajado en la cuadrícula
		var y := -r
		while y < r:
			var medio := roundf(sqrt(maxf(r * r - y * y, 0.0)) / PIXEL) * PIXEL
			if medio > 0.0:
				draw_rect(Rect2((Vector2(n[0].x - medio, n[0].y + y) / PIXEL).round() * PIXEL, Vector2(medio * 2.0, PIXEL)), color)
			y += PIXEL
