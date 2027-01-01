# La tele de un salón que enseña las noticias de Canal 8 (M91). Cada planta tiene una: planta.gd marca un mueble "tv" de
# un salón al azar (sitio.tele = {"estado"}) y mapa.gd le cuelga este nodo. Estados:
#   "apagada"    todavía no se ha limpiado el apartamento (o ya no quedan noticias): es un mueble más
#   "encendida"  pantalla en blanco, con su «!» encima: con Johnny delante y el clic (zona_usar.gd) sale la noticia
#   "vista"      ya se ha visto la noticia: apagada para siempre
# Va de hijo del mueble (mueble.gd), así que el contorno amarillo de la zona se saca de su dibujo.
extends Node2D

signal usar

const ZONA_USAR := preload("res://scripts/mapa/zona_usar.gd")
const EXCLAMACION := preload("res://scripts/mapa/exclamacion.gd")
const POLIGONO := preload("res://scripts/efectos/poligono.gd")   # (no un Polygon2D: ver poligono.gd)

# La pantalla de cada mueble que hace de tele (Planta.TELE_EN), en unidades locales (el dibujo, a escala 2 y con el pie abajo
# en medio): [la pantalla, lo que se le recortan las esquinas, lo alto que es el dibujo (el «!», encima)]. La tele de un
# salón (mueble-tv.png, 32 × 42 píxeles); y desde el 10 dic, en la pared de teles de la
# Electrónica nueva (mueble-telespared3.png, 104 × 136, de GPT: un píxel por unidad), la tele grande de la balda del medio
const PANTALLAS := {
	"tv": [Rect2(-16, -64, 32, 22), 4.0, 84.0],
	"cazatele": [Rect2(-22, -92, 42, 30), 4.0, 100.0],   # (la del salón del cazador, 1 ene 2027)
	"telespared3": [Rect2(12, -82, 32, 18), 1.0, 136.0],
	# los ordenadores de Torre Velaria (31 dic, el dueño: los que ya estaban dibujados)
	"panelmandos": [Rect2(-10, -86, 10, 12), 0.0, 98.0],
	"labmicroscopio": [Rect2(-32, -86, 36, 22), 0.0, 94.0],
	"animpuesto": [Rect2(-54, -128, 50, 30), 0.0, 132.0],
	"dorpuesto": [Rect2(-28, -122, 56, 26), 0.0, 126.0],
	"panelmandos_detras": [Rect2(-20, -90, 40, 30), 0.0, 98.0],
	"sermesa": [Rect2(-26, -98, 52, 30), 0.0, 102.0],   # (la pantalla del medio)
	"rhpuesto": [Rect2(-58, -94, 36, 20), 0.0, 100.0],   # (la de la izquierda)
	"mormostrador": [Rect2(-72, -80, 44, 22), 0.0, 82.0],
}

# Los que se ven por detrás: no se les ve la pantalla, solo el resplandor
const DE_ESPALDAS := ["panelmandos_detras", "mormostrador"]

var de_espaldas := false
var datos: Dictionary          # sitio.tele: {"estado"}
var pantalla: Node2D
var brillo: PointLight2D
var marca: Node2D
var zona: Area2D
var t := 0.0


# "mueble": el mueble "tv" o "telespared3" (mueble.gd), donde se cuelga la zona de uso (así el contorno sale de su dibujo); "ancho": lo que
# ocupa en el suelo
func montar(d: Dictionary, mueble: Node2D, ancho: float) -> void:
	datos = d
	name = "TeleSalon"   # no-tr
	var luz := CanvasItemMaterial.new()
	luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	de_espaldas = mueble.datos.tipo in DE_ESPALDAS
	var cual: Array = PANTALLAS.get(mueble.datos.tipo, PANTALLAS.tv)
	var r: Rect2 = cual[0]
	var e: float = cual[1]
	pantalla = POLIGONO.new()
	pantalla.polygon = PackedVector2Array([r.position + Vector2(e, 0), Vector2(r.end.x - e, r.position.y),
		Vector2(r.end.x, r.position.y + e), Vector2(r.end.x, r.end.y - e),
		Vector2(r.end.x - e, r.end.y), Vector2(r.position.x + e, r.end.y),
		Vector2(r.position.x, r.end.y - e), Vector2(r.position.x, r.position.y + e)])
	pantalla.color = Color("#f1f4f7")
	pantalla.material = luz   # (sin luz: una pantalla encendida se ve también a oscuras)
	add_child(pantalla)
	brillo = PointLight2D.new()
	brillo.texture = load("res://escenas/luces/luz_suave.tres")
	brillo.texture_scale = 0.4
	brillo.color = Color("#dbe8ff")
	brillo.position = r.get_center()
	add_child(brillo)
	# el «!» que bota encima mientras está encendida y sin ver
	marca = EXCLAMACION.new()
	marca.name = "Exclamacion"   # no-tr
	marca.condicion = func() -> bool: return datos.estado == "encendida"
	marca.position = Vector2(r.get_center().x, -cual[2] - 30.0)   # (encima de la pantalla, aunque no esté en medio del mueble)
	add_child(marca)
	# la zona de alrededor (delante, detrás y a los lados: una tele contra la pared de abajo se ve de espaldas y Johnny
	# llega por detrás), donde se para Johnny: se usa con el clic, como los botiquines (zona_usar.gd). Solo desde la
	# misma habitación que la tele: que no se encienda a través de la pared
	var fondo: float = mueble.datos.get("h", 40.0)
	zona = ZONA_USAR.new()
	zona.montar_rect(Rect2(-(ancho + 20) / 2.0, -fondo - 34.0, ancho + 20, fondo + 34.0 + 38.0))
	zona.puede = func() -> bool: return datos.estado == "encendida" and en_su_sala(zona.johnny)
	mueble.add_child(zona)
	zona.usar.connect(usar.emit)
	refrescar()


# Si Johnny está en la misma habitación que la tele (mapa.gd, sala_de), para no usarla desde el otro lado de la pared
func en_su_sala(quien: Node2D) -> bool:
	if quien == null:
		return true   # (sin Johnny en la zona no se usa igualmente; así el contorno con el ratón sale como antes)
	var mapa := get_parent()
	while mapa and not mapa.has_method("sala_de"):
		mapa = mapa.get_parent()
	if mapa == null:
		return true
	var casilla := func(p: Vector2) -> Vector2i: return Vector2i((mapa.to_local(p) / 32.0).floor())   # (32: mapa.CASILLA)
	# la tele, por el medio de su hueco en el suelo (su pie está en el borde de abajo)
	var t: Vector2i = casilla.call(get_parent().global_position - Vector2(0, get_parent().datos.get("h", 40.0) / 2.0))
	var j: Vector2i = casilla.call(quien.global_position)
	if mapa.es_muro(j.x, j.y):
		return false
	return mapa.sala_de(t.x, t.y) == mapa.sala_de(j.x, j.y)


# Enciende la pantalla en blanco (al limpiar el apartamento)
func encender() -> void:
	datos.estado = "encendida"
	refrescar()
	marca.refrescar()


# Ya vista: se apaga y se queda así
func apagar() -> void:
	datos.estado = "vista"
	refrescar()
	marca.refrescar()


func refrescar() -> void:
	var encendida: bool = datos.estado == "encendida"
	pantalla.visible = encendida and not de_espaldas
	brillo.visible = encendida


func _process(delta: float) -> void:
	t += delta
	if datos.estado == "encendida":
		# parpadea un poco, como una tele sin señal
		pantalla.color = Color("#f1f4f7").darkened(0.06 * (0.5 + 0.5 * sin(t * 23.0) * sin(t * 7.0)))
		brillo.energy = 0.7 + sin(t * 9.0) * 0.08
