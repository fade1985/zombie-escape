# El aviso de la rata topo y, el doble de grande, de la reina (zombi_rata.gd; 22 dic, el dueño: en lugar del círculo rojo, y sin líneas ni grietas, que parecían
# pelos): el montón de tierra crece. Alrededor del bulto se levantan más trozos de suelo (los del surco, tierra_topo.gd) hasta
# ocupar lo que alcanza su mordisco: de ahí hay que apartarse. Al final (BRILLA) todo se pone rojo, también a oscuras: sale ya.
# Luego se apaga. Va suelto en el suelo, por debajo del bulto, y recortado en las paredes como los demás efectos (Recorte).
class_name SueloTopo
extends Node2D

const TROZOS := 8
const MEDIO := Vector2(23, 15)   # lo que mide un trozo desde su centro (para que ninguno se pase del borde)
const CRECE := 0.35     # en qué parte del aviso ha llegado al borde
const BRILLA := 0.5     # desde cuál se pone rojo
const APAGA := 0.6      # lo que tarda en irse cuando ya ha salido (s)
const ROJO := Color(2.6, 0.75, 0.5)   # (multiplica al dibujo: la tierra, al rojo)

var radio := 46.0
var grande := 1.0        # (la reina, 2: sus propios dibujos)
var dura := 0.6
var t := 0.0
var trozos: Array = []   # [hacia dónde, qué dibujo], de atrás adelante
var brasa: Node2D        # el rojo, encima y sin que le afecte la penumbra


static func poner(sala: Node, donde: Vector2, radio_: float, dura_: float, grande_ := 1.0) -> SueloTopo:
	var n := SueloTopo.new()
	n.radio = radio_
	n.dura = dura_
	n.grande = grande_
	n.position = (donde / 2.0).round() * 2.0
	n.z_index = -2   # (en el suelo, como el surco y el agujero)
	n.material = Recorte.material("suelo")
	sala.add_child(n)
	return n


func _ready() -> void:
	add_to_group("suelo_topo")
	for i in TROZOS:
		trozos.append([Vector2.from_angle(TAU * (i + randf_range(-0.15, 0.15)) / TROZOS), i % 4])
	trozos.sort_custom(func(a, b): return a[0].y < b[0].y)
	brasa = Node2D.new()
	brasa.material = Recorte.material("brilla")
	brasa.draw.connect(pintar.bind(brasa))
	add_child(brasa)
	_process(0.0)


func _process(delta: float) -> void:
	t += delta
	if t >= dura + APAGA:
		queue_free()
		return
	visible = not Aviso.apagados
	modulate.a = clampf((dura + APAGA - t) / APAGA, 0.0, 1.0)
	brasa.modulate = Color(ROJO, rojo(t / dura) if t < dura else clampf(1.0 - (t - dura) / 0.15, 0.0, 1.0))
	queue_redraw()
	brasa.queue_redraw()


# Lo rojo que está, según lo que lleva de aviso (0 a 1)
static func rojo(k: float) -> float:
	return clampf((k - BRILLA) / 0.3, 0.0, 1.0)


func _draw() -> void:
	pintar(self)


func pintar(quien: CanvasItem) -> void:
	var k := lerpf(0.4, 1.0, clampf(t / dura / CRECE, 0.0, 1.0))
	for z in trozos:
		TierraTopo.pintar(quien, z[1], 1, ((z[0] * (Vector2(radio, radio) - MEDIO * grande) * k + Vector2(0, 3) * grande) / 2.0).round() * 2.0, grande)
