# El campo de fuerza del zombi de los tentáculos (1 ene, el dueño): una burbuja morada, como el mutágeno, que solo se ve
# cuando algo choca en ella. Donde le dan salta un destello y de ahí corre una onda por toda la burbuja, que enseña sus
# celdas y su borde mientras pasa. La pinta su shader (escenas/personajes/campo_fuerza.gdshader), en pixel art y sin que
# le afecte la penumbra. Con "zona" (el cazador; 1 ene 2027, el dueño) no se ve la burbuja entera: solo el trozo donde da
# el golpe, con su onda. Va de hijo del zombi, con el centro en el de la burbuja. Apagado, no se dibuja.
class_name CampoFuerza
extends Node2D

const SOMBREADO := preload("res://escenas/personajes/campo_fuerza.gdshader")
const DURA := 0.55       # lo que tarda en apagarse cada golpe
const GOLPES := 6        # cuántos se ven a la vez (los del shader)
const JUNTOS := 14.0     # dos golpes más cerca que esto y casi a la vez son el mismo (los perdigones, las ráfagas)
const MORADO := Color(0.64, 0.36, 1.0)

var radio := 54.0
var zona := 0.0          # hasta dónde se ve alrededor de cada golpe (0: la burbuja entera)
var golpes: Array = []   # {p (desde el centro), t}
var luz_en := 0.0        # lo que falta para poder alumbrar otra vez


func _init() -> void:
	material = ShaderMaterial.new()
	material.shader = SOMBREADO
	visible = false


# ¿Le protege a este zombi un campo de fuerza de las armas a distancia y de las especiales?
static func protege(zombi: Node) -> bool:
	return zombi.has_method("frena_armas") and zombi.frena_armas()


# Algo ha chocado en "p" (desde el centro)
func chocar(p: Vector2) -> void:
	Sonido.tocar("campo")
	for g in golpes:
		if g.t < 0.08 and g.p.distance_to(p) < JUNTOS:
			return
	golpes.append({"p": p.limit_length(radio), "t": 0.0})
	if golpes.size() > GOLPES:
		golpes.pop_front()
	if luz_en <= 0.0:
		luz_en = 0.12
		Luz.destello(self, global_position + p, 130.0, 0.2, 0.7, MORADO)
	visible = true
	queue_redraw()


func _process(delta: float) -> void:
	luz_en -= delta
	if not visible:
		return
	for g in golpes:
		g.t += delta
	golpes = golpes.filter(func(g): return g.t < DURA)
	visible = not golpes.is_empty()
	var datos := PackedVector3Array()
	for i in GOLPES:
		datos.append(Vector3(golpes[i].p.x, golpes[i].p.y, golpes[i].t / DURA) if i < golpes.size() else Vector3(0, 0, 1))
	material.set_shader_parameter("golpes", datos)
	material.set_shader_parameter("radio", radio)
	material.set_shader_parameter("zona", zona)


func _draw() -> void:
	var r := radio + 6.0
	draw_rect(Rect2(-r, -r, r * 2.0, r * 2.0), Color.WHITE)
