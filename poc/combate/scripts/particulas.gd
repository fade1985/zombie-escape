# Todo lo que salta: sangre, chispas, polvo, anillos, rayas, números y letreros. Un solo nodo lo mueve y lo pinta todo, a
# cuadraditos de 2 unidades (un píxel del dibujo), que sale mucho más barato que un nodo por cosa.
class_name Particulas
extends Node2D

const TOPE := 700
const LETRA: Font = preload("res://assets/fuentes/jersey-25.ttf")

var _p: Array = []        # [posición, velocidad, vida, vida total, tamaño, color, altura, velocidad de altura, ¿sangre?]
var _anillos: Array = []  # [posición, radio, vida, total, color, grueso]
var _rayas: Array = []    # [de, a, vida, total, color, ancho]
var _textos: Array = []   # [posición, texto, vida, total, color, tamaño]
var _brillos: Array = []  # [posición o Node2D, altura, vida, total, color, tamaño]


func _ready() -> void:
	z_index = 50
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m


func limpiar() -> void:
	for lista in [_p, _anillos, _rayas, _textos, _brillos]:
		lista.clear()


func soltar(pos: Vector2, dir: Vector2, abre: float, rapidez: float, color: Color, tamano := 4.0, vida := 0.5, alto := 40.0) -> void:
	if _p.size() >= TOPE:
		return
	var v := dir.rotated(randf_range(-abre, abre)) * rapidez * randf_range(0.35, 1.0)
	var dura := vida * randf_range(0.6, 1.2)
	_p.append([pos, v, dura, dura, tamano * randf_range(0.6, 1.2), color, alto, randf_range(20.0, 190.0)])


func sangre(pos: Vector2, dir: Vector2, cuanta: int, alto := 44.0) -> void:
	for i in cuanta:
		var c: Color = [Color("#c81e2b"), Color("#8f1220"), Color("#5f9a2e"), Color("#e8434a")].pick_random()
		soltar(pos, dir, 0.7, 420.0, c, 5.0, 0.55, alto)


func chispas(pos: Vector2, dir: Vector2, cuantas: int, color: Color, abre := PI, alto := 44.0, rapidez := 560.0) -> void:
	for i in cuantas:
		soltar(pos, dir, abre, rapidez, color if randf() < 0.7 else Color.WHITE, 4.5, 0.32, alto)


func polvo(pos: Vector2, cuanto: int, dir := Vector2.ZERO) -> void:
	for i in cuanto:
		if _p.size() < TOPE:
			var v := Vector2.from_angle(randf() * TAU) * randf_range(20.0, 110.0) + dir * 90.0
			var dura := randf_range(0.25, 0.5)
			_p.append([pos, v, dura, dura, randf_range(4.0, 8.0), Color(0.75, 0.72, 0.7, 0.5), 3.0, 30.0])


func anillo(pos: Vector2, radio: float, color: Color, vida := 0.3, grueso := 6.0) -> void:
	_anillos.append([pos, radio, vida, vida, color, grueso])


func raya(de: Vector2, a: Vector2, color: Color, vida := 0.2, ancho := 10.0) -> void:
	_rayas.append([de, a, vida, vida, color, ancho])


func texto(pos: Vector2, que: String, color := Color.WHITE, tamano := 24, vida := 0.7) -> void:
	# que no se amontonen: como mucho tres letreros a la vez (los números van aparte), nunca uno encima de otro ni repetido
	if tamano >= 26 and not que.is_valid_int():
		var grandes := _textos.filter(func(t): return t[5] >= 26 and not t[1].is_valid_int())
		for t in grandes:
			if t[1] == que and t[3] - t[2] < 0.3:
				return
		if grandes.size() >= 3:
			_textos.erase(grandes[0])
		grandes.sort_custom(func(a, b): return a[0].y > b[0].y)
		for t in grandes:
			if absf(t[0].x - pos.x) < 170.0 and absf(t[0].y - pos.y) < 30.0:
				pos.y = t[0].y - 30.0
	_textos.append([pos, que, vida, vida, color, tamano])


# El destello de "¡ahora!": una estrella de cuatro puntas pegada a quien ataca
func brillo(quien: Node2D, alto: float, color: Color, tamano := 34.0, vida := 0.3) -> void:
	_brillos.append([quien, alto, vida, vida, color, tamano])


func _process(delta: float) -> void:
	for lista in [_anillos, _rayas, _textos, _brillos]:
		for i in range(lista.size() - 1, -1, -1):
			lista[i][2] -= delta
			if lista[i][2] <= 0.0:
				lista.remove_at(i)
	for i in range(_p.size() - 1, -1, -1):
		var q: Array = _p[i]
		q[2] -= delta
		if q[2] <= 0.0:
			_p[i] = _p[-1]
			_p.pop_back()
			continue
		q[0] += q[1] * delta
		q[7] -= 620.0 * delta
		q[6] += q[7] * delta
		if q[6] <= 0.0:
			q[6] = 0.0
			q[7] *= -0.3
			q[1] *= 0.5
		q[1] *= exp(-delta * 2.5)
	queue_redraw()


func _draw() -> void:
	var vista := get_canvas_transform().affine_inverse() * get_viewport_rect()
	for a in _anillos:
		var k: float = 1.0 - a[2] / a[3]
		var r: float = a[1] * (1.0 - pow(1.0 - k, 3.0))
		var c: Color = a[4]
		c.a *= 1.0 - k
		draw_set_transform(a[0], 0.0, Vector2(1.0, 0.86))
		draw_arc(Vector2.ZERO, maxf(r, 1.0), 0.0, TAU, 40, c, maxf(a[5] * (1.0 - k), 2.0))
	draw_set_transform(Vector2.ZERO)
	for r in _rayas:
		var k: float = r[2] / r[3]
		var de: Vector2 = r[0]
		var a: Vector2 = r[1]
		var lado: Vector2 = (a - de).normalized().orthogonal() * r[5] * 0.5 * k
		var medio := de.lerp(a, 0.6)
		if de.distance_to(a) > 2.0 and lado.length() > 0.3:
			draw_colored_polygon(PackedVector2Array([de, medio + lado, a, medio - lado]), Color(r[4], k))
			draw_line(de.lerp(a, 0.15), a, Color(1, 1, 1, k), maxf(r[5] * 0.25 * k, 1.0))
	for q in _p:
		var k: float = q[2] / q[3]
		var t: float = maxf(2.0, snappedf(q[4] * (0.4 + 0.6 * k), 2.0))
		var pos: Vector2 = (q[0] - Vector2(0, q[6])).snapped(Vector2(2, 2))
		draw_rect(Rect2(pos - Vector2(t, t) * 0.5, Vector2(t, t)), Color(q[5], q[5].a * minf(k * 2.0, 1.0)))
	for b in _brillos:
		if not is_instance_valid(b[0]):
			continue
		var k: float = 1.0 - b[2] / b[3]
		var s: float = b[5] * sin(minf(k * 1.6 + 0.25, 1.0) * PI) + 2.0
		draw_set_transform(b[0].global_position - Vector2(0, b[1]), k * 1.1)
		for i in 2:
			var c: Color = b[4] if i == 0 else Color.WHITE
			var l := s * (1.0 if i == 0 else 0.6)
			var g := maxf(l * 0.13, 1.0)
			draw_colored_polygon(PackedVector2Array([Vector2(0, -l), Vector2(g, -g), Vector2(l, 0), Vector2(g, g),
				Vector2(0, l), Vector2(-g, g), Vector2(-l, 0), Vector2(-g, -g)]), c)
	draw_set_transform(Vector2.ZERO)
	for t in _textos:
		var k: float = 1.0 - t[2] / t[3]
		var pop := 1.0 + 0.6 * maxf(1.0 - k * 7.0, 0.0)
		var alfa := minf((1.0 - k) * 3.0, 1.0)
		var ancho := LETRA.get_string_size(t[1], HORIZONTAL_ALIGNMENT_LEFT, -1, t[5]).x
		draw_set_transform(t[0] - Vector2(0, 34.0 * (1.0 - pow(1.0 - k, 3.0))), 0.0, Vector2.ONE * pop)
		var sitio := Vector2(-ancho * 0.5, 0)
		if t[5] >= 26:    # que no se salga de la pantalla
			var donde: Vector2 = t[0]
			donde.x = clampf(donde.x, vista.position.x + ancho * 0.5 + 10.0, vista.end.x - ancho * 0.5 - 10.0)
			donde.y = maxf(donde.y, vista.position.y + 90.0)
			draw_set_transform(donde - Vector2(0, 34.0 * (1.0 - pow(1.0 - k, 3.0))), 0.0, Vector2.ONE * pop)
		draw_string_outline(LETRA, sitio, t[1], HORIZONTAL_ALIGNMENT_LEFT, -1, t[5], 8, Color(0.05, 0.03, 0.08, alfa))
		draw_string(LETRA, sitio, t[1], HORIZONTAL_ALIGNMENT_LEFT, -1, t[5], Color(t[4], alfa))
	draw_set_transform(Vector2.ZERO)
