# La cristalera de la ventanilla de Recursos Humanos (31 dic, idea del dueño), en la pared de arriba de la oficina general: detrás se ve
# a la secretaria, agachada y muerta de miedo, mientras los durmientes la aporrean (huida.gd). Se va agrietando, pero no llega a
# romperse. El marco y el mostrador, del dueño (GPT, tools/rrhh.py), con los cristales vacíos: el interior, ella, el cristal y las grietas se
# pintan aquí, detrás. El nodo va en el pie de la pared, en medio del cristal
class_name Cristalera
extends Node2D

const DIBUJO := preload("res://assets/sprites/cristalera-rrhh.png")
const BAJA := 4.0            # el mostrador sobresale de la pared: pisa un poco el suelo
# Los tres cristales, dentro del dibujo (desde el medio de su pie)
const ANCHO := 212.0
const ALTO := 52.0
const PIE := 24.0            # lo que queda de pared por debajo
const FONDO := Color("#1b2434")
const CRISTAL := Color(0.62, 0.85, 1.0, 0.16)
const BRILLO := Color(1, 1, 1, 0.16)
const GRIETA := Color(0.92, 0.98, 1.0, 0.85)
const HOJA := preload("res://assets/sprites/superviviente-secretaria160.tres")
# El trozo de su dibujo que asoma por encima del mostrador (agachada: de la cabeza al pecho), en píxeles de su casilla
const ASOMA := Rect2(30, 44, 36, 24)

var ella := false            # está dentro, a la vista
var grietas: Array = []      # cada una: una línea quebrada, desde donde le han dado
var tiembla := 0.0
var t := 0.0


func _ready() -> void:
	name = "Cristalera"   # no-tr
	var luce := CanvasItemMaterial.new()   # (que se vea desde la entrada, aunque la oficina esté a oscuras)
	luce.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = luce
	var marco := Sprite2D.new()   # (a oscuras, como la pared)
	marco.texture = DIBUJO
	marco.scale = Vector2(2, 2)
	marco.position.y = BAJA - DIBUJO.get_height()
	add_child(marco)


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
	draw_rect(r, FONDO)
	if ella:
		# agachada, tapándose los oídos: solo asoma de pecho para arriba, y tiembla
		var foto: Texture2D = HOJA.get_frame_texture("encogido_s", int(t * 10.0) % HOJA.get_frame_count("encogido_s"))
		var donde := Rect2(Vector2(-ASOMA.size.x, r.end.y - ASOMA.size.y * 2.0) + Vector2(roundf(sin(t * 38.0)) * 1.0, 0), ASOMA.size * 2.0)
		draw_texture_rect_region(foto, donde, ASOMA)
	var mueve := Vector2(2.0 if tiembla > 0.0 and int(t * 50.0) % 2 else 0.0, 0)
	draw_rect(r, CRISTAL)
	for x in [-70.0, 34.0]:
		draw_colored_polygon(PackedVector2Array([Vector2(x + 22, r.position.y), Vector2(x + 34, r.position.y), Vector2(x + 8, r.end.y),
			Vector2(x - 4, r.end.y)]), BRILLO)
	for g in grietas:
		draw_polyline(Transform2D(0.0, mueve) * g, GRIETA, 2.0)
