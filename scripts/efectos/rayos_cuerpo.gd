# Los rayos que recorren el cuerpo de la élite electrocutada (31 dic, idea del dueño: como en su primera imagen,
# assets/sources/durmiente-elite-gpt/personaje-1-con-rayos.webp). Va de hijo del zombi, encima de su dibujo (rayos_cuerpo.dibujo).
# Son arcos finos en zigzag, del celeste de los suyos, pegados a su silueta: cada uno nace en un punto del borde, corre por él
# (casco, brazos, cintura, piernas) y se apaga; de vez en cuando, uno le cruza el cuerpo de lado a lado. Cambian de forma FORMAS
# veces por segundo. La silueta se saca de cada fotograma (una sola vez, para todos: "siluetas"), así que le siguen al moverse.
# "carga" (0 a 1): cogiendo fuerza para lanzar la descarga, más rayos y más separados del cuerpo
class_name RayosCuerpo
extends Node2D

const FORMAS := 15.0
const ARCOS := 5             # a la vez, en calma
const ARCOS_CARGA := 5       # los que se le suman, cargado
const RADIOS := 40           # en cuántas direcciones se mide la silueta
const ACHATA := 0.55         # (es más alto que ancho: así los puntos quedan repartidos)
const AZUL := Color("#22a8f0")
const CUERPO := Color("#7fe4ff")
const BLANCO := Color("#f0feff")

static var hojas := {}       # atlas → su imagen
static var siluetas := {}    # fotograma → sus RADIOS puntos del borde, en píxeles de la casilla

var dibujo: AnimatedSprite2D
var carga := 0.0
var bola := 0.0              # la que le crece en las manos al cargar: su radio (0: no la hay) y dónde
var manos := Vector2.ZERO
var arcos: Array = []        # {u: dónde está (0 a 1, dando la vuelta), v: lo que corre, largo, t, vida, cruza}
var caminos: Array = []
var t := 0.0
var forma := -1
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	material = CanvasItemMaterial.new()
	material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED   # (lucen a oscuras)
	rng.randomize()
	t = rng.randf()


func _process(delta: float) -> void:
	if not visible:
		return
	t += delta
	for a in arcos:
		a.t += delta
		a.u += a.v * delta
	arcos = arcos.filter(func(a): return a.t < a.vida)
	while arcos.size() < ARCOS + roundi(ARCOS_CARGA * carga):
		arcos.append({"u": rng.randf(), "v": rng.randf_range(0.25, 0.7) * (1 if rng.randf() < 0.5 else -1),
			"largo": rng.randf_range(0.07, 0.15), "t": 0.0, "vida": rng.randf_range(0.12, 0.38), "cruza": rng.randf() < 0.22})
	var f := int(t * FORMAS)
	if f != forma:
		forma = f
		trazar()
		queue_redraw()


# Los arcos de ahora, en unidades desde el centro del zombi
func trazar() -> void:
	caminos.clear()
	var borde := silueta(dibujo.sprite_frames.get_frame_texture(dibujo.animation, dibujo.frame))
	if borde.is_empty():
		return
	for a in arcos:
		if a.cruza:
			Relampago.trazar(caminos, rng, punto(borde, a.u, 0.0), punto(borde, a.u + 0.42, 0.0), 0.2, 0.0)
			continue
		# un zigzag pegado al borde: las puntas tocan el cuerpo y los picos saltan hacia fuera y hacia dentro, a tirones
		var puntos := []
		var n := maxi(3, roundi(a.largo * 40.0))
		for i in n + 1:
			var fuera := 0.0 if i == 0 or i == n else (rng.randf_range(2.5, 6.0 + 3.0 * carga) if i % 2 else rng.randf_range(-3.0, 1.0))
			puntos.append(punto(borde, a.u + a.largo * (i + (rng.randf_range(-0.3, 0.3) if i > 0 and i < n else 0.0)) / n, fuera))
		caminos.append([puntos, 1.0])
		# y a veces, una chispa que se le escapa
		if rng.randf() < 0.45:
			var de: Vector2 = puntos[n / 2]
			var sale := punto(borde, a.u + a.largo * 0.5, 9.0 + 4.0 * carga) + Vector2(rng.randf_range(-8, 8), rng.randf_range(-8, 8))
			Relampago.trazar(caminos, rng, de, sale, 0.35, 0.0, 0.5)


# Un punto del borde ("u", de 0 a 1 dando la vuelta), separado "fuera" píxeles
func punto(borde: PackedVector2Array, u: float, fuera: float) -> Vector2:
	var x := fposmod(u, 1.0) * RADIOS
	var p := borde[int(x) % RADIOS].lerp(borde[(int(x) + 1) % RADIOS], fposmod(x, 1.0))
	p += Vector2.from_angle(fposmod(u, 1.0) * TAU) * fuera
	return (p + dibujo.offset) * dibujo.scale + dibujo.position


# El borde de un fotograma, visto desde su centro
static func silueta(textura: Texture2D) -> PackedVector2Array:
	if siluetas.has(textura):
		return siluetas[textura]
	var puntos := PackedVector2Array()
	if textura is AtlasTexture:
		if not hojas.has(textura.atlas):
			hojas[textura.atlas] = textura.atlas.get_image()
			if hojas[textura.atlas].is_compressed():
				hojas[textura.atlas].decompress()
		var im: Image = hojas[textura.atlas].get_region(Rect2i(textura.region))
		var caja := Rect2(im.get_used_rect())
		if caja.has_area():
			var medio := caja.get_center()
			for i in RADIOS:
				var dir := Vector2.from_angle(TAU * i / RADIOS) * Vector2(ACHATA, 1.0)
				var r := caja.size.length()
				while r > 0.0:
					var p := Vector2i(medio + dir * r)
					if Rect2i(caja).has_point(p) and im.get_pixelv(p).a > 0.5:
						break
					r -= 0.7
				puntos.append(medio + dir * maxf(r, 0.0) + textura.margin.position)
	siluetas[textura] = puntos
	return puntos


func _draw() -> void:
	# (unos gordos, con su halo, y otros de un píxel: cambia con cada forma)
	for i in caminos.size():
		var gordo: Array = [1.0, -1.0, 0.0] if (i + forma) % 3 == 0 or carga > 0.5 else [-1.0, 0.0, -1.0]
		Relampago.pintar_con(self, [caminos[i]], gordo, [-1.0, 0.0, -1.0], [AZUL, CUERPO, BLANCO], Vector2.ZERO)
	if bola > 0.0:
		DescargaRebota.pintar_bola(self, manos, bola)
