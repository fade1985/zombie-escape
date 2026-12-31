# La lejía de la limpiadora de noche de Torre Velaria (31 dic, idea del dueño): el chorro que le tira a un durmiente cuando te acompaña
# (aliado.gd, "lejia"). Al llegarle, el durmiente queda empapado hasta que muere (zombi.lejia) y todo le quita la mitad más
# (Zombi.CON_LEJIA). Aquí va el bote en el aire y, luego, las gotas que le escurren. Dibujo provisional, a píxeles de 2 unidades.
class_name Lejia
extends Node2D

const VUELA := 0.42
const SUBE := 46.0
const GOTAS := [Color("#ffffff"), Color("#dff4ff"), Color("#a9d8f0")]

var a: Zombi                 # a quién va
var desde := Vector2.ZERO
var hasta := Vector2.ZERO    # (si se muere por el camino, cae donde estaba)
var t := 0.0
var puesta := false          # ya le ha llegado: ahora es hija suya


func _ready() -> void:
	material = CanvasItemMaterial.new()
	material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	desde = position
	z_index = 5


func _process(delta: float) -> void:
	t += delta
	queue_redraw()
	if puesta:
		if a.estado == "muerto":
			queue_free()
		return
	var viva := is_instance_valid(a) and a.estado != "muerto"
	if viva:
		hasta = a.global_position + Vector2(0, -a.altura * 0.45)
	var k := minf(t / VUELA, 1.0)
	position = desde.lerp(hasta, k) - Vector2(0, sin(k * PI) * SUBE)
	if k < 1.0:
		return
	Sonido.tocar("chof")
	for i in 14:
		Particulas.soltar(self, hasta, Vector2.from_angle(randf() * TAU) * randf_range(40.0, 130.0), GOTAS[i % 3], 4.0, 0.4)
	if not viva:
		queue_free()
		return
	a.lejia = true
	puesta = true
	z_index = 1
	reparent(a, false)
	position = Vector2.ZERO


func _draw() -> void:
	if not puesta:
		# el bote, dando vueltas, y su estela
		draw_set_transform(Vector2.ZERO, snappedf(t * 14.0, PI / 4.0))
		draw_rect(Rect2(-6, -8, 12, 16), Color("#1d1b2c"))
		draw_rect(Rect2(-4, -4, 8, 10), Color("#f4f8ff"))
		draw_rect(Rect2(-4, 0, 8, 4), Color("#4aa3e8"))
		draw_rect(Rect2(-2, -8, 4, 4), Color("#4aa3e8"))
		return
	var ancho := a.radio * 0.75
	for i in 11:
		var k := fmod(t * 0.7 + i * 0.41, 1.0)
		var x := sin(i * 2.1) * ancho
		var y := lerpf(-a.altura * 0.75, 18.0, k)
		var donde := (Vector2(x, y) / 2.0).round() * 2.0
		draw_rect(Rect2(donde, Vector2(4, 6 if i % 2 else 10)), Color(GOTAS[i % 3], 0.9 * sin(k * PI)))
	# encima de la cabeza, una gota que late: a estos hay que pegarles
	var sube := roundf(sin(t * 5.0)) * 2.0
	var g := Vector2(0, -a.altura - 14.0 + sube)
	for fila in [[-10, 1], [-8, 1], [-6, 3], [-4, 5], [-2, 5], [0, 3]]:
		draw_rect(Rect2(g + Vector2(-fila[1] - 2, fila[0]), Vector2(fila[1] * 2 + 4, 2)), Color("#1d1b2c"))
		draw_rect(Rect2(g + Vector2(-fila[1], fila[0]), Vector2(fila[1] * 2, 2)), Color("#dff4ff"))
