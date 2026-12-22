# El aviso de la rata topo (zombi_rata.gd; 22 dic, el dueño: en lugar del círculo rojo): el suelo se agrieta por donde va a salir.
# Las grietas crecen desde el centro hasta donde llega su mordisco, que marcan con sus puntas: de ahí es de donde hay que
# apartarse. Van negras por fuera y en rojo flojo por dentro desde el principio, para que se vean a oscuras, y al final
# (BRILLA) se encienden: sale ya. Luego se quedan un momento y se apagan. El bulto de tierra va encima y tapa el centro.
# Va suelto en el suelo, con sus cuadraditos de 2 en la cuadrícula, recortado en las paredes como los demás efectos (Recorte).
class_name GrietasTopo
extends Node2D

const P := 2.0
const CRECE := 0.35     # en qué parte del aviso han llegado al borde
const BRILLA := 0.55    # y desde cuál se encienden
const APAGA := 0.6      # lo que tardan en irse cuando ya ha salido (s)
const BRAZOS := 7
const HUECO := Color("#1c1210")
const ROJO := Color("#ff3d2e")
const VIVO := Color("#ff9a4a")
const FLOJO := 0.4      # lo que se ve el rojo al principio

var radio := 46.0
var dura := 0.6
var t := 0.0
var hechos := {}               # (para no repetir casilla)
var puntos: Array = []        # [casilla, a qué distancia del centro (0 a 1), lo que mide]
var brasa: Node2D             # lo que brilla, encima y sin que le afecte la penumbra


static func poner(sala: Node, donde: Vector2, radio_: float, dura_: float) -> GrietasTopo:
	var n := GrietasTopo.new()
	n.radio = radio_
	n.dura = dura_
	n.position = (donde / P).round() * P
	n.z_index = -2   # (en el suelo, como el surco y el agujero)
	n.material = Recorte.material("suelo")
	sala.add_child(n)
	return n


func _ready() -> void:
	add_to_group("grietas_topo")
	trazar()
	brasa = Node2D.new()
	brasa.material = Recorte.material("brilla")
	brasa.draw.connect(pintar_brasa)
	add_child(brasa)


# Los brazos, en zigzag hacia fuera; a medio camino, cada uno se abre en dos (o en tres), y las puntas llegan justo al borde
func trazar() -> void:
	var giro := randf() * TAU
	for i in BRAZOS:
		var a := giro + TAU * (i + randf_range(-0.2, 0.2)) / BRAZOS
		var parte := randf_range(0.6, 0.76)
		linea(a, a, 0.25, parte, 2.0)
		linea(a, a + randf_range(0.14, 0.34), parte, 1.0, 1.0)
		linea(a, a - randf_range(0.14, 0.34), parte, randf_range(0.86, 1.0), 1.0)


# De una distancia a otra (de 0 a 1), torciéndose un poco en cada tramo
func linea(angulo: float, acaba: float, de: float, hasta: float, mide: float) -> void:
	var antes := Vector2.from_angle(angulo) * radio * de
	for i in range(1, 5):
		var f := i / 4.0
		var a := lerp_angle(angulo, acaba, f) + (randf_range(-0.09, 0.09) if i < 4 else 0.0)
		var hacia := Vector2.from_angle(a) * radio * lerpf(de, hasta, f)
		var pasos := maxi(1, ceili(antes.distance_to(hacia) / P))
		for j in pasos:
			var p := antes.lerp(hacia, float(j) / pasos)
			punto(p, p.length() / radio, mide)
		antes = hacia


func punto(p: Vector2, lejos: float, mide: float) -> void:
	var casilla := (p / P).round() * P
	if not hechos.has(casilla):
		hechos[casilla] = true
		puntos.append([casilla, lejos, mide])


func _process(delta: float) -> void:
	t += delta
	if t >= dura + APAGA:
		queue_free()
		return
	modulate.a = clampf((dura + APAGA - t) / APAGA, 0.0, 1.0)
	visible = not Aviso.apagados
	queue_redraw()
	brasa.queue_redraw()


# Hasta dónde han llegado (0 a 1)
func llegan() -> float:
	return clampf(t / dura / CRECE, 0.0, 1.0)


func _draw() -> void:
	var k := llegan()
	for g in puntos:   # (lo negro asoma alrededor de la brasa)
		if g[1] <= k + 0.02:
			draw_rect(Rect2(g[0] - Vector2(P, P), Vector2.ONE * P * (g[2] + 2.0)), HUECO)


func pintar_brasa() -> void:
	var b := clampf((t / dura - BRILLA) / (1.0 - BRILLA), 0.0, 1.0)
	var color := ROJO.lerp(VIVO, b * b)
	color.a = lerpf(FLOJO, 1.0, minf(1.0, b * 3.0)) * clampf(1.0 - (t - dura) / 0.2, 0.0, 1.0)
	if color.a <= 0.0:
		return
	var k := llegan()
	for g in puntos:
		if g[1] <= k + 0.02:
			brasa.draw_rect(Rect2(g[0], Vector2.ONE * P * g[2]), color)
