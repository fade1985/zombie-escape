# La cristalera de la ventanilla de Recursos Humanos (31 dic, idea del dueño), en la pared de arriba de la oficina general: detrás se ve
# a la secretaria, agachada y muerta de miedo, mientras los durmientes la aporrean (huida.gd). Se va agrietando, pero no llega a
# romperse. De momento, dibujada con código (provisional: faltan los muebles). El nodo va en el pie de la pared, en medio del cristal
class_name Cristalera
extends Node2D

const ANCHO := 256.0
const ALTO := 58.0
const PIE := 20.0            # lo que queda de pared por debajo del mostrador
const MARCO := Color("#3a4152")
const FONDO := Color("#1b2434")
const CRISTAL := Color(0.62, 0.85, 1.0, 0.16)
const BRILLO := Color(1, 1, 1, 0.16)
const GRIETA := Color(0.92, 0.98, 1.0, 0.85)
const MOSTRADOR := Color("#59617a")
const HOJA := preload("res://assets/sprites/superviviente-recepcionista.tres")
# El trozo de su dibujo que asoma por encima del mostrador (de la cabeza al pecho), en píxeles de su casilla
const ASOMA := Rect2(30, 26, 36, 24)

var ella := false            # está dentro, a la vista
var grietas: Array = []      # cada una: una línea quebrada, desde donde le han dado
var tiembla := 0.0
var t := 0.0


func _ready() -> void:
	name = "Cristalera"   # no-tr
	var luce := CanvasItemMaterial.new()   # (que se vea desde la entrada, aunque la oficina esté a oscuras)
	luce.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = luce


func _process(delta: float) -> void:
	t += delta
	tiembla = maxf(0.0, tiembla - delta)
	queue_redraw()


# Un golpe a la altura "x" (en unidades, desde el medio): tiembla y, de vez en cuando, una grieta más
func golpear(x: float, agrieta: bool) -> void:
	tiembla = 0.16
	if not agrieta or grietas.size() >= 9:
		return
	var de := Vector2(clampf(x, -ANCHO / 2.0 + 16.0, ANCHO / 2.0 - 16.0), -PIE - randf_range(16.0, ALTO - 14.0))
	for rama in 3:
		var linea := PackedVector2Array([de])
		var hacia := Vector2.from_angle(TAU * (rama + randf() * 0.6) / 3.0)
		for i in 3:
			var p: Vector2 = linea[-1] + hacia.rotated(randf_range(-0.6, 0.6)) * randf_range(5.0, 11.0)
			p.x = clampf(p.x, -ANCHO / 2.0 + 4.0, ANCHO / 2.0 - 4.0)
			p.y = clampf(p.y, -PIE - ALTO + 4.0, -PIE - 4.0)
			linea.append((p / 2.0).round() * 2.0)
		grietas.append(linea)


func _draw() -> void:
	var r := Rect2(-ANCHO / 2.0, -PIE - ALTO, ANCHO, ALTO)
	draw_rect(r.grow(4), MARCO)
	draw_rect(r, FONDO)
	if ella:
		# agachada: solo asoma de pecho para arriba, y tiembla
		var foto: Texture2D = HOJA.get_frame_texture("reposo_s", 0)
		var donde := Rect2(Vector2(-ASOMA.size.x, r.end.y - ASOMA.size.y * 2.0) + Vector2(roundf(sin(t * 38.0)) * 1.0, 0), ASOMA.size * 2.0)
		draw_texture_rect_region(foto, donde, ASOMA)
	var mueve := Vector2(2.0 if tiembla > 0.0 and int(t * 50.0) % 2 else 0.0, 0)
	draw_rect(r, CRISTAL)
	for x in [-70.0, 34.0]:
		draw_colored_polygon(PackedVector2Array([Vector2(x + 22, r.position.y), Vector2(x + 34, r.position.y), Vector2(x + 8, r.end.y),
			Vector2(x - 4, r.end.y)]), BRILLO)
	for g in grietas:
		draw_polyline(Transform2D(0.0, mueve) * g, GRIETA, 2.0)
	for x in [-ANCHO / 6.0, ANCHO / 6.0]:
		draw_rect(Rect2(roundf(x) - 2.0, r.position.y, 4, ALTO), MARCO)
	draw_rect(Rect2(r.position.x - 6, r.end.y, ANCHO + 12, 6), MOSTRADOR.lightened(0.25))
	draw_rect(Rect2(r.position.x - 2, r.end.y + 6, ANCHO + 4, PIE - 8), MOSTRADOR)
