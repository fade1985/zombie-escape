# La tierra que levanta la rata topo del animalario (zombi_rata.gd; 20 dic): el agujero por el que se mete y sale, y los trozos
# del surco que va dejando por debajo del suelo. Se quedan un rato y se van. El dibujo (placas de suelo rotas y tierra) lo
# hace tools/rata_topo_tierra.py; va en casillas de 44 × 30 píxeles.
class_name TierraTopo
extends Node2D

const HOJA := preload("res://assets/sprites/rata-topo-tierra.png")
const HOJA_REINA := preload("res://assets/sprites/rata-reina-tierra.png")   # la de la reina: el doble de grande
const CASILLA := Vector2(44, 30)
const CENTRO := Vector2(22, 17)   # el punto de la casilla que va en su sitio
const ABRE := 0.3                 # lo que tarda en abrirse el agujero
const DURA := {"agujero": 7.0, "surco": 3.2}
const LEVANTADO := 1.1            # el surco: lo que tarda en hundirse
const SE_VA := 0.8
const MAXIMO := 90                # trozos a la vez: si hay más, se quitan los más viejos

var tipo := "agujero"
var t := 0.0
var version := 0
var escala := 1.0   # (la de la reina, 2: con su hoja, que no es la otra agrandada)


static func poner(sala: Node, tipo_: String, donde: Vector2, escala_ := 1.0) -> TierraTopo:
	var n := TierraTopo.new()
	n.tipo = tipo_
	n.escala = escala_
	n.version = randi() % 4
	n.position = (donde / 2.0).round() * 2.0   # (en píxel entero del dibujo)
	n.z_index = -2   # en el suelo, por debajo de todos, como las manchas
	n.material = Recorte.material("suelo")   # (ni encima de las paredes ni al otro lado)
	n.add_to_group("tierra_topo")
	sala.add_child(n)
	var todas := sala.get_tree().get_nodes_in_group("tierra_topo")
	if todas.size() > MAXIMO:
		todas[0].queue_free()
	return n


func _process(delta: float) -> void:
	t += delta
	if t >= DURA[tipo]:
		queue_free()
		return
	modulate.a = clampf((DURA[tipo] - t) / SE_VA, 0.0, 1.0)
	queue_redraw()


func _draw() -> void:
	if tipo == "agujero":
		TierraTopo.pintar(self, fase(), 3, Vector2.ZERO, escala)
	else:
		TierraTopo.pintar(self, version, 1 if t < LEVANTADO else 2, Vector2.ZERO, escala)


# El agujero abriéndose: de 0 a 3
func fase() -> int:
	return clampi(int(t / ABRE * 4.0), 0, 3)


static func pintar(quien: CanvasItem, columna: int, fila: int, donde: Vector2, escala_ := 1.0) -> void:
	var casilla := CASILLA * escala_
	quien.draw_texture_rect_region(HOJA_REINA if escala_ > 1.0 else HOJA, Rect2(donde - CENTRO * 2.0 * escala_, casilla * 2.0),
		Rect2(Vector2(columna, fila) * casilla, casilla))
