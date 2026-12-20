# Las dos líneas de neón de la pared de arriba del pasillo de Torre Velaria (6 dic, el dueño: en vez de los apliques). Dos tubos de
# luz blanca y fría que recorren la pared de punta a punta, por encima de las cristaleras: uno arriba, debajo del perfil de aluminio,
# y otro abajo, a ras del suelo (este se corta en las puertas y en el ascensor). Dibujados con código, píxel a píxel, con su
# resplandor. Hacen de lámparas: cada tramo de unas 7 casillas lleva su luz (lampara.gd, sin bombilla ni polvo), y el tubo de
# ese tramo luce, tiembla y falla de vez en cuando con ella. No le afecta la penumbra (se ve aunque el pasillo esté a oscuras).
# Lo pone mapa.gd (poner_neon_torre) en el pie del muro de arriba, después de las cristaleras, para quedar por delante de ellas.
# También lleva las luces de alarma de la pared, arriba, a los lados del ascensor y encima del lector de tarjetas de cada puerta (6 dic, el dueño; de GPT, tools/muebles_gpt.py
# alarma_on y alarma_off): se encienden y se apagan a la vez, y al encenderse tiñen de rojo la pared y el suelo de alrededor
extends Node2D

const LAMPARA := preload("res://escenas/luces/lampara.tscn")
const TRAMO := 224.0                      # el largo de cada tramo con su luz, en unidades
const COLOR_LUZ := Color(0.78, 0.9, 1.0)  # la luz que echa al pasillo
const TUBO := Color("f4fbff")             # el tubo encendido
const HALO := Color("8fdcff")             # su resplandor
const COLOR_ROJO := Color(1.0, 0.36, 0.3)   # y los tres, en las estancias de luz roja (rojo: la de las colonias del animalario)
const TUBO_ROJO := Color("ffd2c8")
const HALO_ROJO := Color("ff4a3a")
const APAGADO := Color("5a6670")          # el tubo cuando falla
const ARRIBA := -92.0                     # dónde va cada tubo, por encima del pie del muro (la pared mide 96)
const ABAJO := -6.0
const ALARMA_ON := preload("res://assets/sprites/alarma-torre-encendida.png")
const ALARMA_OFF := preload("res://assets/sprites/alarma-torre-apagada.png")
const LUZ_SUAVE := preload("res://escenas/luces/luz_suave.tres")
const ALARMA_Y := -76.0                       # el centro de cada alarma, por encima del pie del muro (entre el tubo de arriba y el lector)
const ALARMA_CICLO := 1.0                     # cada cuánto se enciende, en segundos (la mitad del tiempo, encendida): como los toques de su sirena
const ALARMA_COLOR := Color(1.0, 0.12, 0.08)  # la luz roja que echa

var desde := 64.0       # de dónde a dónde va (lo pone mapa.gd), en unidades desde el pie del muro
var hasta := 1728.0
var huecos: Array = []  # [[x0, x1]] donde no va el tubo de abajo (las puertas y el ascensor)
var huecos_arriba: Array = []   # y donde no va el de arriba (la ducha de aire del laboratorio, cuyo marco llega hasta él)
var luces: Array = []   # [{x0, x1, luz}]
var alarmas: Array = []  # dónde va cada luz de alarma (lo pone mapa.gd: a los lados del ascensor y encima de los lectores)
var luces_alarma: Array = []   # sus luces rojas (PointLight2D)
var capas_alarma := {}   # en una sala, la capa de luz de su pared y sus cosas (Luz.capa_sala; lo pone mapa.gd): {x de la alarma: capa}
var tiempo := 0.0
var rojo := false        # si la luz es roja (lo pone mapa.gd, LUZ_ROJA)
var corte := false       # sin luz: los tubos, apagados (la fuga del laboratorio, personal_laboratorio.gd)
var suena := false      # si además suena la sirena, floja (en el pasillo; la del laboratorio, personal_laboratorio.gd)
var fuerte := 0.0       # lo que le queda sonando fuerte (al saltar, en la llegada: llegada_torre.gd)
var alarma := true      # si las alarmas parpadean (en la llegada a la torre, apagadas hasta que suena la alarma: llegada_torre.gd)


func _ready() -> void:
	add_to_group("neon_torre")   # (para la prueba: partida_prueba.gd, --edificio torre --departamentos)
	var propio := CanvasItemMaterial.new()
	propio.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = propio
	var n := maxi(1, roundi((hasta - desde) / TRAMO))
	var largo := (hasta - desde) / n
	for i in n:
		var x0 := desde + i * largo
		var luz := LAMPARA.instantiate()
		luz.parpadea = true
		luz.tramo = 9.0   # (fallan de vez en cuando, no a menudo)
		luz.semilla = fposmod(x0 * 0.0137 + position.y * 0.0071, 1.0)
		luz.radio = 230.0
		luz.alto = 50.0
		luz.suelo = Vector2(0, 56)
		luz.fuerza = 0.85
		luz.position = Vector2(x0 + largo / 2.0, 0)
		add_child(luz)
		luz.get_node("Bombilla").visible = false
		luz.get_node("Polvo").visible = false
		for nodo in ["LuzSuelo", "LuzCosas"]:   # no-tr (nombres de nodo)
			luz.get_node(nodo).color = COLOR_ROJO if rojo else COLOR_LUZ
		# (sin sombras: el tubo recorre toda la pared, y con la luz delante de los muebles pegados a ella, como las kentias, el
		# suelo de detrás de cada uno se quedaba en un cuadrado negro)
		luz.get_node("LuzSuelo").shadow_enabled = false
		luces.append({"x0": x0, "x1": x0 + largo, "luz": luz})
	# la luz roja de cada alarma: una para el suelo (capa 2) y otra para la pared y lo que haya delante (capa 1), sin sombras
	for x in alarmas:
		for capa in [[2, Vector2(x, 36)], [1 | int(capas_alarma.get(x, 0)), Vector2(x, ALARMA_Y + 20)]]:
			var roja := PointLight2D.new()
			roja.texture = LUZ_SUAVE
			roja.texture_scale = 130.0 / 128.0
			roja.color = ALARMA_COLOR
			roja.energy = 1.3
			roja.range_item_cull_mask = capa[0]
			roja.position = capa[1]
			add_child(roja)
			luces_alarma.append(roja)


func _process(delta: float) -> void:
	tiempo += delta
	fuerte -= delta
	if suena and alarma:
		Sonido.alarma_torre(Sonido.ALARMA_FUERTE if fuerte > 0.0 else Sonido.ALARMA_FLOJA, tiempo)
	for roja in luces_alarma:
		roja.visible = alarma_encendida()
	for t in luces:
		t.luz.fuerza = 0.0 if corte else 0.85
	queue_redraw()


func alarma_encendida() -> bool:
	return alarma and fposmod(tiempo, ALARMA_CICLO) < ALARMA_CICLO / 2.0


func _draw() -> void:
	for t in luces:
		var b: float = 0.0 if corte else clampf(t.luz.brillo(tiempo), 0.0, 1.0)
		for r in sin_huecos(t.x0, t.x1, huecos_arriba):
			tubo(r[0], r[1], ARRIBA, b)
		# el de abajo, sin pasar por delante de las puertas ni del ascensor
		for r in sin_huecos(t.x0, t.x1, huecos):
			tubo(r[0], r[1], ABAJO, b)
	for x in alarmas:
		draw_texture_rect(ALARMA_ON if alarma_encendida() else ALARMA_OFF, Rect2(x - 12.0, ALARMA_Y - 12.0, 24, 24), false)


# Lo que queda de x0 a x1 al quitarle esos huecos: los trozos [[x0, x1]]
func sin_huecos(x0: float, x1: float, quitar: Array) -> Array:
	var tramos: Array = [[x0, x1]]
	for h in quitar:
		var quedan: Array = []
		for r in tramos:
			if h[1] <= r[0] or h[0] >= r[1]:
				quedan.append(r)
				continue
			if h[0] > r[0]:
				quedan.append([r[0], h[0]])
			if h[1] < r[1]:
				quedan.append([h[1], r[1]])
		tramos = quedan
	return tramos


# Un trozo de tubo de x0 a x1 (redondeado a píxeles del dibujo, 2 unidades), a la altura y: el tubo de un píxel y su resplandor
# arriba y abajo, más flojo cuanto más lejos. Con b (el brillo de su luz) casi apagado, el tubo gris, sin resplandor
func tubo(x0: float, x1: float, y: float, b: float) -> void:
	x0 = roundf(x0 / 2.0) * 2.0
	x1 = roundf(x1 / 2.0) * 2.0
	if x1 - x0 < 2.0:
		return
	var w := x1 - x0
	var halo := HALO_ROJO if rojo else HALO
	if b < 0.3:
		draw_rect(Rect2(x0, y, w, 2), APAGADO)
		return
	for d in [[2.0, 0.42], [4.0, 0.16]]:
		var c := Color(halo, d[1] * b)
		draw_rect(Rect2(x0, y - d[0], w, 2), c)
		draw_rect(Rect2(x0, y + d[0], w, 2), c)
	draw_rect(Rect2(x0, y, w, 2), (TUBO_ROJO if rojo else TUBO).lerp(halo, 1.0 - b))
