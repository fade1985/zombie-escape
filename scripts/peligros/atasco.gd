# La puerta del almacén de la tienda de electrónica, atascada por el cortocircuito (28 nov, el dueño): mientras la tienda
# tiene corriente (el agua con corriente, agua.gd), el marco echa chispas y la puerta no la abre nadie, ni Johnny ni los
# suyos ni los zombis (la navegación no cuenta con pasar por ella). Si Johnny se arrima, tiembla, salta un chispazo y grita
# «¡¡¡ESTÁ ATASCADA!!!» (sin quitarle vida). Al cortar la luz en el cuadro de la sala de juegos (cuadro.gd) se desatasca para
# siempre, aunque luego se vuelva a dar la luz: se queda como una puerta normal de las que se abren arrimándose. Si el
# técnico es el superviviente de la partida (está encerrado detrás de ella, supervivientes.gd), al desatascarse se abre
# su escondite ("al_soltar").
# El hueco lo marca Peligros.agua ("atascada" en su puerta de apt.puertas: así sigue igual al volver a la tienda). Lo pone
# mapa.gd (poner_hojas) en la puerta normal, o supervivientes.gd en la del escondite, con poner(): va de hija de la puerta.
extends Node2D

const CHISPAS_NEON := preload("res://scripts/mapa/chispas_neon.gd")
const CADA := [0.35, 1.1]     # segundos entre chispa y chispa del marco
const AVISO := 2.5            # lo que tarda en volver a gritar «¡¡¡ESTÁ ATASCADA!!!» si Johnny sigue arrimado
const OIDO := 420.0           # a cuánto de la puerta se oyen las chispas
const LUZ := Color("#9fe8ff")

var puerta: Node2D            # la puerta (puerta_bano.gd)
var datos: Dictionary         # el agua con corriente de la tienda (peligros.gd): "corriente"
var al_soltar := Callable()   # el escondite del técnico: lo que abre su puerta (si no, se queda libre)
var chispas: CPUParticles2D
var brillo: PointLight2D
var chispa_t := 0.5
var aviso_t := 0.0
var mirar_t := 0.0
var soltada := false
var arco: PackedVector2Array   # el rayito en zigzag de cada chispazo
var arco_t := 0.0


# La pone en "hoja" (ya montada) si su hueco está atascado y la tienda tiene el agua con corriente
static func poner(hoja: Node2D, sitio: Dictionary, soltar := Callable()) -> void:
	if not hoja.hueco.get("atascada", false):
		return
	var agua: Array = sitio.get("peligros", []).filter(func(p): return p.tipo == "agua")
	if agua.is_empty():
		hoja.hueco.atascada = false
		return
	var a = load("res://scripts/peligros/atasco.gd").new()
	a.puerta = hoja
	a.datos = agua[0]
	a.al_soltar = soltar
	hoja.add_child(a)


func _ready() -> void:
	name = "Atasco"   # no-tr (nombre de nodo)
	# las chispas de los neones rotos (chispas_neon.gd), pero de electricidad: blancas y azuladas, de dos píxeles
	chispas = CHISPAS_NEON.crear()
	chispas.scale_amount_min = 2.0
	chispas.scale_amount_max = 4.0
	chispas.initial_velocity_max = 160.0
	var color := Gradient.new()
	color.set_color(0, Color(1, 1, 1, 1))
	color.set_color(1, Color(0.3, 0.7, 1, 0))
	color.add_point(0.3, Color(0.65, 0.92, 1, 1))
	chispas.color_ramp = color
	add_child(chispas)
	var sin_luz := CanvasItemMaterial.new()   # (el rayito, sin que le afecte la penumbra)
	sin_luz.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	sin_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = sin_luz
	z_index = 5
	# un brillo azulado que se enciende en cada chispazo
	brillo = PointLight2D.new()
	brillo.texture = preload("res://escenas/luces/luz_suave.tres")
	brillo.texture_scale = 0.6
	brillo.color = LUZ
	brillo.energy = 0.0
	add_child(brillo)


# Un punto del marco, donde salta la chispa: por los dos montantes o por arriba (la de frente) o a lo largo del hueco (la de lado)
func sitio_chispa() -> Vector2:
	var r: Rect2 = puerta.caja
	r.position -= puerta.position
	if puerta.de_frente:
		var alto: float = puerta.dintel
		match randi() % 3:
			0: return Vector2(r.position.x + 2, r.end.y - randf_range(20, alto))
			1: return Vector2(r.end.x - 2, r.end.y - randf_range(20, alto))
			_: return Vector2(randf_range(r.position.x, r.end.x), r.end.y - alto)
	return Vector2(r.get_center().x, randf_range(r.position.y - puerta.alto + 20, r.end.y))


# Un chispazo: chispas, brillo y su chasquido (si Johnny anda cerca)
func chispazo(fuerte := false) -> void:
	chispas.position = sitio_chispa()
	chispas.amount = 40 if fuerte else 16
	chispas.restart()
	# el rayito: un zigzag desde la chispa, a píxeles de 2 unidades
	arco = PackedVector2Array([chispas.position])
	var hacia := Vector2.from_angle(randf() * TAU)
	for i in (7 if fuerte else 4):
		var paso := hacia.rotated(randf_range(-0.9, 0.9)) * randf_range(6, 12)
		arco.append((arco[-1] + paso).snapped(Vector2(2, 2)))
	arco_t = 0.18 if fuerte else 0.1
	queue_redraw()
	brillo.position = chispas.position
	brillo.energy = 1.2 if fuerte else 0.7
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	if johnny and johnny.global_position.distance_to(global_position) < OIDO:
		Sonido.tocar("calambre" if fuerte else "chispa")


func _physics_process(delta: float) -> void:
	if soltada:
		return
	brillo.energy = maxf(0.0, brillo.energy - delta * 4.0)
	if arco_t > 0.0:
		arco_t -= delta
		if arco_t <= 0.0:
			queue_redraw()
	if not datos.get("corriente", true) or datos.get("arreglado", false):
		soltar()
		return
	chispa_t -= delta
	if chispa_t <= 0.0:
		chispa_t = randf_range(CADA[0], CADA[1])
		chispazo()
	aviso_t -= delta
	mirar_t -= delta
	if mirar_t > 0.0:
		return
	mirar_t = 0.1
	# Johnny arrimado (donde una libre se abriría): tiembla, chispazo y el grito
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	if johnny and johnny.get("vivo") and puerta.arrimo.has_point(johnny.global_position):
		puerta.golpes = 0.3
		if aviso_t <= 0.0:
			aviso_t = AVISO
			chispazo(true)
			var partida := get_tree().current_scene
			if partida and partida.has_method("gran_aviso"):
				partida.gran_aviso(Idioma.t("¡¡¡ESTÁ ATASCADA!!!"))


func _draw() -> void:
	if arco_t > 0.0 and arco.size() > 1:
		draw_polyline(arco, Color(0.4, 0.8, 1, 0.5), 6.0)
		draw_polyline(arco, Color(0.85, 0.97, 1), 2.0)


# Se ha cortado la luz: se desatasca para siempre (un último chispazo y se va)
func soltar() -> void:
	soltada = true
	puerta.hueco.atascada = false
	chispazo(true)
	if al_soltar.is_valid():
		al_soltar.call()
	else:
		# ya es una puerta normal: se abre arrimándose y la navegación cuenta con pasar por ella
		puerta.libre = true
		puerta.hueco.abierta = false
		puerta.remove_from_group("obstaculos")
		puerta.poner_uso()
		var partida := get_tree().current_scene
		if partida and partida.get("mapa"):
			partida.mapa.rehornear.call_deferred()
	get_tree().create_timer(1.0, false).timeout.connect(queue_free)
