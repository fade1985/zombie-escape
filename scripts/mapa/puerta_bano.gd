# La puerta de dentro de las casas: tapa el hueco de un tabique entre dos habitaciones ("hueco" es la puerta de
# apt.puertas, en casillas). Cerrada choca, no deja pasar la luz ni ver lo de dentro (la niebla, mapa.gd) y para las
# balas y la vista de los zombis (sus rayos chocan con la capa 1, como con los muros). Al abrirse deja de chocar y
# gira sobre las bisagras. De frente es un dibujo de PixelLab (puerta-bano) que se tuerce hacia la habitación de
# abajo hasta quedarse casi de canto, dentro de un marco que llena el hueco hasta el dintel (el trozo de muro de
# encima, que pone mapa.gd); de lado (hoja_de_lado), un tablón de madera fino metido en el hueco, con su pomo de latón
# sobresaliendo por los dos lados (puerta-bano-lado-cerrada, de tools/puerta_lado_cerrada.py), y que al abrirse gira de pie
# hasta quedarse casi pegada a la pared. Abierta, se queda así: lo apunta en su hueco ("abierta") para que siga abierta al volver. Abierta del todo
# es otro dibujo de PixelLab (de frente puerta-bano-abierta y de lado puerta-bano-abierta-lado, de
# tools/puerta_abierta.py): nuestra puerta casi de canto, con su canto, su pomo y su sombra en el suelo.
#
# Las "libres" las pone mapa.gd en cada hueco de los pisos, las tiendas y la sala de mantenimiento: empiezan cerradas
# y las abren Johnny y los que le acompañan con solo arrimarse, y los zombis despiertos empujándolas un momento. La
# navegación cuenta con pasar por ellas, para que los zombis vayan a abrirlas.
# Las libres (menos las de los trasteros) se cierran a mano, como se usan el baúl y el banco (zona_usar.gd: delante de
# la puerta, el clic encima, J, B o el botón «Cerrar» del móvil, con el contorno amarillo; Johnny no deja de atacar por
# ello: J y el clic atacan a la vez). Si hay alguien en el hueco,
# no se cierra: tiembla. Cerrada a mano, Johnny y los suyos no la vuelven a abrir con solo estar delante: hay que irse y
# volver a arrimarse, o usarla otra vez sin moverse. Los zombis la siguen abriendo empujando.
# Las demás van cerradas con llave (su hueco lleva "cerrada", y ahí mapa.gd no pone la libre) y la navegación no cuenta
# con pasar por ellas hasta que se abren:
#   - la del baño donde se esconde el superviviente (PuertaBano en src/props.js del JS), hasta que se limpia el piso.
#     Tiembla cuando él da golpes desde dentro ("golpes", lo pone supervivientes.gd al gritar). La del almacén del
#     ferretero lleva además tablas clavadas por encima ("tablas", las que quedan): las va quitando él (barricada.gd)
#   - las de las viviendas de quien aún no está rescatado (mapa.gd)
# Las de las viviendas ("trastero": son los trasteros del edificio) son azules lisas, con el pomo de metal y el marco
# de chapa crema: los mismos dibujos de frente repintados (puerta-trastero y puerta-trastero-abierta, de
# tools/trastero.py); la del fondo del pasillo, en un tabique de lado, con los de lado repintados igual
# (puerta-trastero-lado-cerrada y puerta-trastero-abierta-lado).
#   - la blindada de la cámara acorazada de la joyería (joyeria.gd): de acero ("acero", también en su hueco)
extends StaticBody2D

const CASILLA := 32
const ALTO := 86.0          # lo alto de la hoja vista de frente (casi lo alto de la cara del muro)
const LINEA := Color("#1d1b2c")
const DIBUJO := preload("res://assets/sprites/puerta-bano.png")   # la hoja de frente: 28 × 43 píxeles (56 × 86 unidades)
const FRENTE := Vector2(28, 43)
const MARCO := 4.0          # de frente, el grueso del marco (2 píxeles): con la hoja, llena el hueco de lado a lado
const DINTEL := ALTO + MARCO   # de frente, lo alto del marco; por encima va el dintel (mapa.gd: poner_caras). Los de siempre:
# en las tiendas de pared alta (Tienda.TIPOS "sube"), "alto" y "dintel" (alargar)
const ALARGAR := preload("res://scripts/mapa/alargar.gd")
const ABIERTA := preload("res://assets/sprites/puerta-bano-abierta.png")   # la hoja abierta del todo, de frente: 14 × 67 píxeles (64 de hoja y 3 de sombra)
const GIRO := 1.1071        # lo que gira de frente al abrirse del todo, 63 grados (cada píxel hacia un lado, dos hacia abajo)
const ABIERTA_LADO := preload("res://assets/sprites/puerta-bano-abierta-lado.png")   # la de lado, abierta del todo: 14 × 67
const SOMBRA_LADO := 3      # las filas de abajo de ese dibujo que son la sombra del suelo
const GIRO_LADO := 2.6779   # lo que gira de lado al abrirse del todo, 153 grados: casi pegada a la pared (cada píxel hacia un lado, dos hacia arriba)
const DIBUJO_TRASTERO := preload("res://assets/sprites/puerta-trastero.png")
const ABIERTA_TRASTERO := preload("res://assets/sprites/puerta-trastero-abierta.png")
const CERRADA_LADO_TRASTERO := preload("res://assets/sprites/puerta-trastero-lado-cerrada.png")
const ABIERTA_LADO_TRASTERO := preload("res://assets/sprites/puerta-trastero-abierta-lado.png")
const CERRADA_LADO := preload("res://assets/sprites/puerta-bano-lado-cerrada.png")   # la de lado, cerrada: un tablón de 16 × 32 (el hueco entero, con el tablón en medio)
# Los dibujos de madera: limpios, los de arriba (solo en las zonas seguras: mapa.gd), o sucios, con sangre y arañazos (tools/puertas_sucias.py)
const MADERA_LIMPIA := {"frente": DIBUJO, "abierta": ABIERTA, "lado": ABIERTA_LADO, "cerrada": CERRADA_LADO}
const MADERA_SUCIA := {"frente": preload("res://assets/sprites/puerta-bano-sucia.png"),
	"abierta": preload("res://assets/sprites/puerta-bano-abierta-sucia.png"),
	"lado": preload("res://assets/sprites/puerta-bano-abierta-lado-sucia.png"),
	"cerrada": preload("res://assets/sprites/puerta-bano-lado-cerrada-sucia.png")}
# la metálica de la sala de mantenimiento, la del despacho al taller (mapa.gd, poner_hojas; de GPT, tools/puerta_metal.py)
const METAL := {"frente": preload("res://assets/sprites/puerta-metal.png"), "abierta": ABIERTA,
	"lado": preload("res://assets/sprites/puerta-metal-abierta-lado.png"),
	"cerrada": preload("res://assets/sprites/puerta-metal-lado-cerrada.png")}
# (16 dic, el dueño) y la de las puertas del laboratorio de la torre (mapa.gd, poner_hojas): la misma, con su hoja abierta de frente
# también de acero (puerta-metal-abierta.png: la abierta de lado dada la vuelta; la de METAL, de madera, solo se ve en las de lado)
const METAL_LAB := {"frente": METAL.frente, "abierta": preload("res://assets/sprites/puerta-metal-abierta.png"),
	"lado": METAL.lado, "cerrada": METAL.cerrada}
# y la misma, destrozada (19 nov, de GPT, tools/puertas_ropa_destrozadas.py, con la forma de la de arriba): la del aseo de la tienda de
# ropa (mapa.gd, poner_hojas). La sala de mantenimiento sigue con la de arriba
const METAL_ROPA := {"frente": METAL.frente, "abierta": ABIERTA,
	"lado": preload("res://assets/sprites/puerta-aseo-ropa-abierta-lado.png"),
	"cerrada": preload("res://assets/sprites/puerta-aseo-ropa-lado-cerrada.png")}
# La cortina de los probadores de la tienda de ropa (18 nov, de GPT, tools/cortina_gpt.py): en vez de una hoja que gira, un
# dibujo entero (marco, barra y cortina) de 32 × 61 píxeles que llena el hueco hasta el dintel; al abrirse, la cortina se
# recoge deslizándose hacia la izquierda hasta quedarse como en el dibujo de abierta. Tres, destrozadas cada una de otra forma (19 nov,
# el dueño), para que los probadores no tengan todos la misma: cada uno lleva siempre la suya (cortina_n, que pone mapa.gd)
const CORTINAS := [preload("res://assets/sprites/cortina-probador.png"), preload("res://assets/sprites/cortina-probador2.png"),
	preload("res://assets/sprites/cortina-probador3.png")]
const CORTINAS_ABIERTAS := [preload("res://assets/sprites/cortina-probador-abierta.png"),
	preload("res://assets/sprites/cortina-probador2-abierta.png"), preload("res://assets/sprites/cortina-probador3-abierta.png")]
const CORTINA_BORDE := 2     # píxeles del dibujo que ocupa cada montante de madera
const CORTINA_RECOGIDA := [8, 10, 10]  # y lo que ocupa recogida cada cortina, a la izquierda (de los 28 de hueco)
# La de los trasteros de las viviendas, pero metalizada: la del almacén de la tienda de ropa (mapa.gd, poner_hojas). Sin trastero = true:
# se abre y se cierra a mano como las demás. Destrozada desde el 19 nov (de GPT, tools/puertas_ropa_destrozadas.py, con la forma de la
# gris acero de antes, puerta-trastero-metal y su abierta, de tools/trastero_metal.py); de lado, la del aseo destrozada
const TRASTERO_METALIZADA := {"frente": preload("res://assets/sprites/puerta-almacen-ropa.png"),
	"abierta": preload("res://assets/sprites/puerta-almacen-ropa-abierta.png"), "lado": METAL_ROPA.lado, "cerrada": METAL_ROPA.cerrada}
const FIN_CERRADA := 0.2    # de lado, lo que tarda en irse el dibujo de la cerrada al empezar a abrirse
const ARRIMADO := 26.0      # a cuánto del hueco, por delante o por detrás, hay que llegar para abrir una libre
const EMPUJE := 0.5         # los segundos que tarda un zombi en abrir una libre empujándola
const MIRAR := 0.1          # cada cuánto mira una libre si alguien la empuja
const ALCANCE := 90.0       # a cuánto del hueco, por delante o por detrás, se cierra o se abre a mano (más que ARRIMADO: con la horda encima no hay que afinar; antes 60)
const ALCANCE_LADO := 32.0  # y lo que sobra por los lados del hueco (antes 16)
const HOLGURA := 8.0        # lo que se mira alrededor del hueco para ver si hay alguien dentro al cerrar
const VUELTA := 2.5         # lo rápido que gira al abrirse o cerrarse (en 0,4 s)
const ZONA_USAR := preload("res://scripts/mapa/zona_usar.gd")
const CAMARA_JOYERIA := preload("res://assets/sprites/puerta-camara-joyeria.png")   # la blindada de la joyería, de frente: 28 × 43 píxeles
const CAMARA_JOYERIA_CANTO := preload("res://assets/sprites/puerta-camara-joyeria-canto.png")   # y la franja de acero de su canto: 8 × 43
const GRUESO_ACERO := 16.0  # lo gruesa que es la blindada (un poco más de la cuarta parte de lo ancha)
const CIERRES := [0.16, 0.32, 0.49, 0.66, 0.82]   # a qué altura de su canto van los cierres (como en el dibujo de GPT)

const AVISO := 2.5          # cada cuánto dice Johnny que una bloqueada está cerrada

var hueco: Dictionary
var alto := ALTO            # lo alto de esta hoja, de frente (alargar)
var dintel := DINTEL        # y de su marco
var frente := FRENTE        # el trozo de cada modelo del dibujo de frente, en píxeles
var de_frente := false      # hueco en un tabique horizontal: la hoja se ve de frente, como los muros
var caja := Rect2()         # el hueco, en unidades del mundo
var arrimo := Rect2()       # dónde hay que estar para abrir una libre: delante o detrás del hueco
var abierta := 0.0          # 0 cerrada, 1 abierta del todo
var abriendo := false
var golpes := 0.0           # segundos que le quedan temblando
var tablas := 0:            # las tablas que le quedan clavadas (la barricada del ferretero)
	set(n):
		tablas = n
		queue_redraw()
var acero := false          # la puerta blindada de la cámara acorazada de la joyería (joyeria.gd): de acero, sin madera
var cortina := false        # la de un probador de la tienda de ropa: una cortina que se desliza (ver arriba)
var cortina_n := 0          # y cuál de las tres (CORTINAS)
var metalizada := false     # de las metálicas (METAL_ROPA o TRASTERO_METALIZADA: mapa.gd lo pone; el diccionario se copia al alargarse, así que no se compara)

var sonido := "crujido"      # lo que suena al abrirse y al cerrarse (la ducha de aire, ducha_aire.gd: "corredera")
var trastero := false       # la de un trastero de las viviendas (mapa.gd): azul lisa (ver arriba)
var madera: Dictionary = MADERA_SUCIA
var libre := false         # se abre empujando (ver arriba)
var bloqueada := false     # una libre que de momento no abre nadie: tiembla y Johnny lo dice (las del laboratorio de la torre hasta
                            # que acaba su cinemática: personal_laboratorio.gd)
var aviso_t := 0.0          # lo que falta para que lo vuelva a decir
var empuje := 0.0           # lo que lleva un zombi empujándola
var mirar_t := 0.0
var tiempo := 0.0
var cerrando := false
var espera := false         # cerrada a mano: Johnny y los suyos no la abren arrimándose hasta que se vayan de delante
var uso: Node2D = null      # para cerrarla o volver a abrirla a mano: su zona (zona_usar.gd) y el dibujo del contorno
var al_reves := false       # la de lado, que se abre hacia la habitación de la izquierda en vez de la de la derecha: la
                            # metálica del despacho al taller (mapa.gd), para que abierta no se quede de pie junto al banco


# Para la pared alta (Tienda.TIPOS "sube"): la hoja, "mas" píxeles del dibujo más alta (16 por casilla más de pared),
# con sus dibujos alargados por en medio (alargar.gd), no estirados. Antes de montar
func alargar(mas: int) -> void:
	if mas <= 0:
		return
	alto = ALTO + mas * 2.0
	dintel = alto + MARCO
	frente = FRENTE + Vector2(0, mas)
	if metalizada:
		# las metálicas, con su pomo (que repetido por en medio salía dos veces): el pomo solo, en el medio de la hoja más alta
		var de_trastero: bool = madera.frente == TRASTERO_METALIZADA.frente
		madera = {"frente": ALARGAR.dibujo_con_pomo(madera.frente, int(frente.y), 17 if de_trastero else 19, 26 if de_trastero else 24),
			"abierta": ALARGAR.dibujo(madera.abierta, madera.abierta.get_height() + mas),
			"lado": madera.lado if de_trastero else ALARGAR.dibujo_con_pomo(madera.lado, madera.lado.get_height() + mas, 20, 31),
			"cerrada": madera.cerrada}
		return
	madera = {"frente": ALARGAR.dibujo(madera.frente, int(frente.y)),
		"abierta": ALARGAR.dibujo(madera.abierta, madera.abierta.get_height() + mas),
		"lado": ALARGAR.dibujo(madera.lado, madera.lado.get_height() + mas), "cerrada": madera.cerrada}


func montar(datos: Dictionary) -> void:
	hueco = datos
	de_frente = hueco.fondo == 1
	acero = acero or hueco.get("acero", false)
	caja = Rect2(hueco.c * CASILLA, hueco.f * CASILLA, hueco.ancho * CASILLA, hueco.fondo * CASILLA)
	arrimo = caja.grow_individual(4, ARRIMADO, 4, ARRIMADO) if de_frente else caja.grow_individual(ARRIMADO, 4, ARRIMADO, 4)
	# para ordenarla con lo demás: su "y" es el pie del hueco (la de lado, abierta, se queda arriba: ver arriba_de_lado)
	position = Vector2(caja.get_center().x, caja.end.y + 1)
	collision_layer = 1
	collision_mask = 0
	if libre and hueco.get("abierta", false):
		abierta = 1.0   # ya la abrió alguien: sigue abierta, sin chocar
		abriendo = true
		arriba_de_lado()
		poner_uso()
		return
	if libre:
		hueco.abierta = false
	else:
		add_to_group("obstaculos")   # la navegación no cuenta con pasar por aquí mientras esté cerrada
	poner_choque()
	poner_uso()   # (desde el principio: una libre cerrada también se abre a mano, sin esperar a arrimarse del todo)


# Cerrada: choca y tapa la luz
func poner_choque() -> void:
	var forma := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = caja.size
	forma.shape = rect
	forma.position = caja.get_center() - position
	add_child(forma)
	# y su sombra: cerrada, la luz tampoco pasa (la de las lámparas ni la linterna de Johnny)
	var sombra := LightOccluder2D.new()
	var huella := OccluderPolygon2D.new()
	var r := Rect2(caja.position - position, caja.size)
	huella.polygon = PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	sombra.occluder = huella
	add_child(sombra)


func quitar_choque() -> void:
	for hijo in get_children():
		if hijo is CollisionShape2D:
			hijo.set_deferred("disabled", true)
			hijo.queue_free()
		elif hijo is LightOccluder2D:
			hijo.queue_free()


# Se abre: deja de chocar y, poco a poco, gira
func abrir() -> void:
	if abriendo:
		return
	abriendo = true
	cerrando = false
	espera = false
	hueco.abierta = true
	remove_from_group("obstaculos")
	quitar_choque()
	quitar_uso()
	arriba_de_lado()


# Se cierra a mano (abierta del todo): vuelve a chocar enseguida y, poco a poco, gira hasta cerrarse. Si hay alguien en
# el hueco, no: tiembla
func cerrar() -> void:
	if not abriendo or abierta < 1.0:
		return
	if hueco_ocupado():
		golpes = 0.3
		return
	abriendo = false
	cerrando = true
	espera = true
	hueco.abierta = false
	position.y = caja.end.y + 1   # (la de lado se ordena otra vez por el pie del hueco: ver arriba_de_lado)
	quitar_uso()
	poner_choque.call_deferred()   # (desde la física no se pueden poner formas que chocan)
	Sonido.tocar(sonido)


# Si hay alguien (Johnny, uno de los suyos o un zombi) en el hueco, o casi
func hueco_ocupado() -> bool:
	var dentro := caja.grow(HOLGURA)
	for grupo in ["jugador", "aliados", "zombis"]:
		for c in get_tree().get_nodes_in_group(grupo):
			if c is Node2D and c.get("estado") != "muerto" and dentro.has_point(c.global_position):
				return true
	return false


# Si se puede usar a mano ahora (zona_usar.gd): abierta del todo o cerrada del todo, y Johnny fuera del hueco (si
# está dentro, J ataca)
func se_puede_usar() -> bool:
	if bloqueada or cerrando or (abriendo and abierta < 1.0):
		return false
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	return johnny == null or not caja.grow(HOLGURA).has_point(johnny.global_position)


# Si Johnny está pegado al hueco (a lo que hay que arrimarse para abrirla: ARRIMADO). Lejos de él, delante de un
# mueble, la E es para el mueble (zona_usar.gd, cede; F25)
func johnny_la_toca() -> bool:
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	return johnny != null and caja.grow(ARRIMADO).has_point(johnny.global_position)


func usar_a_mano() -> void:
	if abriendo:
		cerrar()
	else:
		abrir_empujando()


# La zona para usarla a mano, delante y detrás del hueco (más amplia que donde se abre arrimándose: ALCANCE), con un dibujo escondido igual que
# el de la puerta ahora (abierta del todo o cerrada) del que zona_usar.gd saca el contorno amarillo
func poner_uso() -> void:
	if not libre or trastero or acero or uso:
		return
	var dibujo := Sprite2D.new()
	dibujo.centered = false
	dibujo.visible = false
	var r := caja
	r.position -= position
	if cortina:
		# la cortina: el contorno es su dibujo entero (cerrada o recogida), llenando el hueco hasta el dintel
		dibujo.texture = CORTINAS_ABIERTAS[cortina_n] if abierta >= 1.0 else CORTINAS[cortina_n]
		dibujo.position = Vector2(r.position.x, r.end.y - dintel)
		dibujo.scale = Vector2(r.size.x, dintel) / Vector2(dibujo.texture.get_size())
	elif abierta >= 1.0:
		var tex: Texture2D
		if de_frente:
			tex = madera.abierta
			dibujo.position = Vector2(r.position.x + MARCO, r.end.y - alto)
		else:
			tex = madera.lado
			dibujo.position = Vector2(r.end.x - 2.0 - 4.0, r.position.y + 4.0 - tex.get_height() * 2.0 + SOMBRA_LADO * 2.0)
			if al_reves:
				# (el mismo dibujo dado la vuelta, del otro lado del hueco: ver hoja_de_lado)
				dibujo.flip_h = true
				dibujo.position.x = r.position.x + r.end.x - dibujo.position.x - tex.get_width() * 2.0
		dibujo.texture = tex
		dibujo.scale = Vector2(2, 2)
	elif de_frente:
		var modelo := posmod(roundi((caja.position.x + caja.position.y) / CASILLA), roundi(madera.frente.get_width() / frente.x))
		# (su modelo, suelto: el contorno no puede salir de un trozo de la tira de modelos)
		var trozo := Rect2i(Vector2i(modelo * int(frente.x), 0), Vector2i(frente))
		dibujo.texture = ImageTexture.create_from_image(madera.frente.get_image().get_region(trozo))
		dibujo.position = Vector2(r.position.x + MARCO, r.end.y - alto)
		dibujo.scale = Vector2(r.size.x - MARCO * 2, alto) / frente
	else:
		dibujo.texture = madera.cerrada
		dibujo.position = r.position
		dibujo.scale = r.size / madera.cerrada.get_size()
	uso = Node2D.new()
	uso.name = "Uso"   # no-tr
	uso.add_child(dibujo)
	var zona := ZONA_USAR.new()
	# (la de lado, abierta, se queda de pie por encima del hueco, casi lo alto de la hoja: la zona sube con ella, para
	# poder cerrarla también junto a la parte de arriba)
	var alcance := caja.grow_individual(ALCANCE_LADO, ALCANCE, ALCANCE_LADO, ALCANCE) if de_frente 		else caja.grow_individual(ALCANCE, alto + ALCANCE_LADO, ALCANCE, ALCANCE_LADO)
	zona.montar_rect(Rect2(alcance.position - position, alcance.size))
	zona.puede = se_puede_usar
	zona.tocada = johnny_la_toca   # (sin tocarla, si hay un mueble al alcance, la E es para el mueble: F25)
	zona.corta_ataque = false   # (con las puertas Johnny sigue atacando: J o el clic la usan y atacan a la vez)
	zona.cierra = abierta >= 1.0
	zona.usar.connect(usar_a_mano)
	uso.add_child(zona)
	add_child(uso)


func quitar_uso() -> void:
	if uso:
		uso.queue_free()
		uso = null


# La de lado, abierta, se queda de pie arriba del hueco (su bisagra, 4 unidades por debajo del borde): se ordena con lo
# demás por ahí (si no, taparía a quien pase por debajo de ella)
func arriba_de_lado() -> void:
	if not de_frente:
		position.y = caja.position.y + 4


# Una libre, cerrada: si Johnny o uno de los suyos se arrima, se abre; si un zombi despierto la empuja, tiembla y,
# al rato, también
func _physics_process(delta: float) -> void:
	if not libre or abriendo or cerrando:
		return
	aviso_t -= delta
	mirar_t -= delta
	if mirar_t > 0.0:
		return
	mirar_t = MIRAR
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	var amigo := johnny != null and arrimo.has_point(johnny.global_position)
	if bloqueada:
		if amigo:
			no_se_abre()
		return
	var atrancado := false   # uno de los suyos, pegado a la puerta por el lado contrario al de Johnny: no puede llegar a él
	for a in get_tree().get_nodes_in_group("aliados"):
		if a.modo == "huye" and arrimo.has_point(a.global_position):   # (la secretaria, escapándose: huida.gd)
			abrir_empujando()
			return
		if a.modo == "equipo" and arrimo.has_point(a.global_position):
			amigo = true
			if johnny != null and lado_de(a.global_position) * lado_de(johnny.global_position) < 0.0:
				atrancado = true
	# (11 nov) Cerrada a mano, Johnny no la abre arrimándose hasta irse de delante, pero un acompañante que se ha quedado
	# detrás de ella, al otro lado de Johnny, sí: la abre él para llegar hasta Johnny
	if amigo and (not espera or atrancado):
		abrir_empujando()
		return
	if not amigo:
		espera = false   # (cerrada a mano: ya se han ido de delante, la próxima vez se abre al arrimarse)
	for z in get_tree().get_nodes_in_group("zombis"):
		if z is Zombi and not z.dormido and z.estado != "muerto" and arrimo.has_point(z.global_position):
			empuje += MIRAR
			golpes = MIRAR + 0.05
			if empuje >= EMPUJE:
				abrir_empujando()
			return
	empuje = 0.0


# Johnny arrimado a una bloqueada: tiembla y, de vez en cuando, lo dice
func no_se_abre() -> void:
	golpes = MIRAR + 0.05
	if aviso_t > 0.0:
		return
	aviso_t = AVISO
	Sonido.tocar("no")
	var partida := get_tree().current_scene
	if partida and partida.has_method("gran_aviso"):
		partida.gran_aviso(Idioma.t("¡¡¡ESTÁ CERRADA!!!"))


# De qué lado del hueco cae un punto: negativo a un lado, positivo al otro (arriba/abajo en las de frente, izquierda/derecha en las de lado)
func lado_de(punto: Vector2) -> float:
	return punto.y - caja.get_center().y if de_frente else punto.x - caja.get_center().x


func abrir_empujando() -> void:
	abrir()
	Sonido.tocar(sonido)


func _process(delta: float) -> void:
	tiempo += delta
	var cambia := golpes > 0.0 or (abriendo and abierta < 1.0) or cerrando
	golpes = maxf(0.0, golpes - delta)
	if abriendo and abierta < 1.0:
		abierta = minf(1.0, abierta + delta * VUELTA)
		if abierta >= 1.0:
			poner_uso()
	elif cerrando:
		abierta = maxf(0.0, abierta - delta * VUELTA)
		if abierta <= 0.0:
			cerrando = false
			poner_uso()
	if cambia:
		queue_redraw()


func _draw() -> void:
	var temblor := sin(tiempo * 70.0) * 2.0 * minf(1.0, golpes / 0.15) if golpes > 0.0 else 0.0
	var r := caja
	r.position -= position
	if de_frente and cortina:
		cortina_de_frente(r, temblor)
	elif de_frente:
		# el marco, que llena el hueco de lado a lado y hasta el dintel: oscuro por fuera y claro por dentro
		var de_metal: bool = acero or metalizada
		var oscuro := Color("#2b3036") if de_metal else Color("#7d776a") if trastero else Color("#4a2e1e")
		var claro := Color("#7a848c") if de_metal else Color("#d8d2c0") if trastero else Color("#a0704a")
		var arriba := r.end.y - dintel
		draw_rect(Rect2(r.position.x, arriba, r.size.x, MARCO), claro)
		draw_rect(Rect2(r.position.x, arriba, MARCO, dintel), claro)
		draw_rect(Rect2(r.end.x - MARCO, arriba, MARCO, dintel), claro)
		draw_rect(Rect2(r.position.x, arriba, r.size.x, 2), oscuro)
		draw_rect(Rect2(r.position.x, arriba, 2, dintel), oscuro)
		draw_rect(Rect2(r.end.x - 2, arriba, 2, dintel), oscuro)
		# la hoja, del pie del hueco hasta el marco. Gira sobre las bisagras, a la izquierda, hacia la habitación de
		# abajo: se estrecha, se tuerce hacia abajo y se oscurece, y se le va viendo el canto
		var ancho := r.size.x - MARCO * 2
		var giro := abierta * GIRO
		var bisagra := Vector2(r.position.x + MARCO + temblor, r.end.y)
		if abierta >= 1.0 and not acero:
			# abierta del todo: su dibujo, con la esquina de arriba a la izquierda en la bisagra (con su canto y su sombra)
			var dibujo: Texture2D = ABIERTA_TRASTERO if trastero else madera.abierta
			draw_texture_rect(dibujo, Rect2(bisagra - Vector2(0, alto), dibujo.get_size() * 2.0), false)
		else:
			draw_set_transform_matrix(Transform2D(Vector2(cos(giro), sin(giro)), Vector2(0, 1), bisagra))
			var hoja := Rect2(0, -alto, ancho, alto)
			if acero:
				acero_de_frente(hoja)
			else:
				pintar_frente(hoja, Color.WHITE.darkened(0.15 * abierta))
			draw_set_transform_matrix(Transform2D.IDENTITY)
			if abierta > 0.0:
				# el canto de fuera, que da a la luz
				var punta := bisagra + Vector2(cos(giro), sin(giro)) * ancho
				if acero:
					acero_abierta(bisagra, punta, giro)
				else:
					var canto := Rect2(punta.x, punta.y - alto, maxf(2.0, 6.0 * sin(giro)), alto)
					draw_rect(canto, Color("#9aa3aa") if metalizada else Color("#568abe") if trastero else Color("#b07a4e"))
					draw_rect(canto, LINEA, false, 2.0)
		# la barricada: tablas torcidas de lado a lado, más anchas que la puerta, con un clavo en cada punta
		for i in tablas:
			var y: float = r.end.y - alto + alto * [0.18, 0.4, 0.62, 0.84][i]
			tabla(Vector2(r.position.x - 6 + temblor, y - [5, -6, 4, -5][i] / 2.0),
				Vector2(r.end.x + 6 + temblor, y + [5, -6, 4, -5][i] / 2.0))
	else:
		# en un tabique de lado: el umbral, el suelo del hueco, que lo llena de lado a lado del grueso del muro (al
		# abrirse se va: abierta, la puerta se ordena por arriba y les taparía los pies a los que pasan)
		if abierta < 1.0:
			var umbral := Color("#2b3036") if acero else Color("#4b505c") if trastero or madera == METAL or madera == METAL_LAB else Color("#4a3428")
			var borde := LINEA
			umbral.a = 1.0 - abierta
			borde.a = 1.0 - abierta
			draw_rect(r, umbral)
			draw_rect(Rect2(r.position.x, r.position.y, 2, r.size.y), borde)
			draw_rect(Rect2(r.end.x - 2, r.position.y, 2, r.size.y), borde)
		if acero or tablas > 0:
			# la blindada y la del almacén con tablas: la hoja vista desde arriba, de punta a punta del hueco, con la
			# bisagra arriba; gira hacia la habitación de la derecha hasta quedarse de través, contra el marco
			var grueso := 18.0 if acero else 14.0
			draw_set_transform(Vector2(r.get_center().x + temblor, r.position.y + grueso / 2), -abierta * PI / 2)
			var hoja := Rect2(-grueso / 2, -grueso / 2, grueso, r.size.y)
			if acero:
				draw_rect(hoja, Color("#5c646c"))
				draw_rect(Rect2(hoja.position.x + 3, hoja.position.y, 4, hoja.size.y), Color("#7a848c"))
				draw_rect(hoja, LINEA, false, 2.0)
				draw_rect(Rect2(hoja.position.x + 6, hoja.end.y - 16, 6, 6), Color("#23272b"))
			else:
				draw_rect(hoja, Color("#6e4b35"))
				draw_rect(hoja, LINEA, false, 2.0)
				draw_rect(Rect2(hoja.position.x + 4, hoja.end.y - 14, 5, 5), Color("#c9a227"))   # el pomo
			for i in tablas:
				var y: float = hoja.position.y + r.size.y * (i + 1) / (tablas + 1.0)
				tabla(Vector2(hoja.position.x - 10, y - 3), Vector2(hoja.end.x + 10, y + 3))
			draw_set_transform(Vector2.ZERO)
		else:
			if al_reves:
				# dada la vuelta alrededor del medio del hueco: gira hacia la habitación de la izquierda
				draw_set_transform_matrix(Transform2D(Vector2(-1, 0), Vector2(0, 1), Vector2(r.position.x + r.end.x, 0)))
			hoja_de_lado(r, temblor)
			draw_set_transform_matrix(Transform2D.IDENTITY)


# La cortina de un probador: el dibujo entero, del pie del hueco hasta el dintel. Cerrada es su dibujo; abierta, el otro, con la
# cortina recogida a la izquierda; entre las dos, la abierta debajo y encima la cortina cerrada, apretándose (solo su trozo
# de hueco, de montante a montante) hasta quedarse del ancho de la recogida
func cortina_de_frente(r: Rect2, temblor: float) -> void:
	var arriba := r.end.y - dintel
	var tam := Vector2(r.size.x, dintel)
	var pos := Vector2(r.position.x + temblor, arriba)
	var cerrada: Texture2D = CORTINAS[cortina_n]
	var recogida: Texture2D = CORTINAS_ABIERTAS[cortina_n]
	if abierta >= 1.0:
		draw_texture_rect(recogida, Rect2(pos, tam), false)
		return
	if abierta <= 0.0:
		draw_texture_rect(cerrada, Rect2(pos, tam), false)
		return
	draw_texture_rect(recogida, Rect2(pos, tam), false)
	var px := tam.x / cerrada.get_width()
	var hueco_px := cerrada.get_width() - CORTINA_BORDE * 2
	var ancho := lerpf(hueco_px, CORTINA_RECOGIDA[cortina_n], abierta)
	draw_texture_rect_region(cerrada, Rect2(pos + Vector2(CORTINA_BORDE * px, 0), Vector2(ancho * px, tam.y)),
		Rect2(CORTINA_BORDE, 0, hueco_px, cerrada.get_height()))


# La hoja de madera de un tabique de lado, con la bisagra arriba del hueco: cerrada, su dibujo (puerta-bano-lado-cerrada:
# un tablón fino con su pomo, de canto, a lo largo del hueco; en cuanto empieza a girar se va); al abrirse, la puerta de
# verdad (la de frente, torcida) gira hacia la habitación de la derecha hasta quedarse casi pegada a la pared, de pie,
# con su cara hacia quien mira y su canto de la bisagra a la izquierda; y abierta del todo es su dibujo
# (puerta-bano-abierta-lado). La bisagra pasa del medio del hueco al borde de la habitación para que la hoja no se
# quede encima del tabique
func hoja_de_lado(r: Rect2, temblor: float) -> void:
	if abierta < FIN_CERRADA:
		var tinte := Color.WHITE
		tinte.a = 1.0 - abierta / FIN_CERRADA
		draw_texture_rect(CERRADA_LADO_TRASTERO if trastero else madera.cerrada, Rect2(r.position.x + temblor, r.position.y, r.size.x, r.size.y), false, tinte)
	if abierta <= 0.0:
		return
	var bisagra := Vector2(lerpf(r.get_center().x, r.end.x - 2.0, abierta) + temblor, r.position.y + 4.0)
	if abierta >= 1.0:
		# (la esquina de arriba a la izquierda del dibujo, 4 unidades a la izquierda de la cara: el canto de la bisagra)
		var lado: Texture2D = ABIERTA_LADO_TRASTERO if trastero else madera.lado
		var tam: Vector2 = lado.get_size() * 2.0
		draw_texture_rect(lado, Rect2(bisagra + Vector2(-4.0, -tam.y + SOMBRA_LADO * 2.0), tam), false)
		return
	var giro := abierta * GIRO_LADO
	var vuelta := Transform2D(Vector2(-1, 0), Vector2(0, 1), Vector2(r.position.x + r.end.x, 0)) if al_reves else Transform2D.IDENTITY
	draw_set_transform_matrix(vuelta * Transform2D(Vector2(sin(giro), cos(giro)), Vector2(0, 1), bisagra))
	pintar_frente(Rect2(0, -alto, r.size.y - 8.0, alto), Color.WHITE.darkened(0.15 * abierta))
	draw_set_transform_matrix(Transform2D.IDENTITY)


# La hoja vista de frente: la azul de los trasteros o la de madera. Las sucias son varios dibujos, uno al lado de otro, y cada puerta
# coge el suyo según dónde esté, para que las de un piso no sean todas iguales
func pintar_frente(hoja: Rect2, tinte: Color) -> void:
	var dibujo: Texture2D = DIBUJO_TRASTERO if trastero else madera.frente
	var modelo := posmod(roundi((caja.position.x + caja.position.y) / CASILLA), roundi(dibujo.get_width() / frente.x))
	draw_texture_rect_region(dibujo, hoja, Rect2(Vector2(modelo * frente.x, 0), frente), tinte)


# La puerta blindada de la cámara acorazada de la joyería, de frente ("hoja" con el pie en 0): desde el 30 nov (el dueño), la de
# GPT (tools/puerta_camara_joyeria.py): una hoja de acero antracita con sus bisagras, el volante, el teclado y el tirador, del
# tamaño de las demás. Gira como la de madera y se oscurece al abrirse
func acero_de_frente(hoja: Rect2) -> void:
	draw_texture_rect(CAMARA_JOYERIA, hoja, false, Color.WHITE.darkened(0.15 * abierta))
	draw_rect(hoja, LINEA, false, 2.0)


# La blindada de la joyería, abriéndose: lo grueso que es, un bloque de acero y no una hoja. Detrás de su cara (la de la hoja,
# girada), "grueso" hacia dentro del muro: su cara de arriba, que se ve desde arriba, a lo largo de la hoja, y su canto, en la punta,
# con los cierres metidos en él (se ven de punta: redondos). Las dos, con la franja de acero del canto de GPT
func acero_abierta(bisagra: Vector2, punta: Vector2, giro: float) -> void:
	var fondo := Vector2(sin(giro), -cos(giro)) * GRUESO_ACERO   # hacia dentro del muro, girado con la hoja
	var arriba := Vector2(0, -alto)
	var sombra := Color.WHITE.darkened(0.15 * abierta)
	# la cara de arriba: la franja a lo largo, de la bisagra a la punta, con más luz (le da de arriba)
	draw_polygon(PackedVector2Array([bisagra + arriba, punta + arriba, punta + arriba + fondo, bisagra + arriba + fondo]),
		PackedColorArray([Color.WHITE.lightened(0.1)]), PackedVector2Array([Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0)]),
		CAMARA_JOYERIA_CANTO)
	# el canto, de pie en la punta
	var canto := PackedVector2Array([punta + arriba, punta + arriba + fondo, punta + fondo, punta])
	draw_polygon(canto, PackedColorArray([sombra]), PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]),
		CAMARA_JOYERIA_CANTO)
	canto.append(canto[0])
	Formas.polilinea(self, canto, LINEA, 2.0)
	# los cierres, metidos en el canto: de punta, un círculo de acero claro con su hueco oscuro alrededor y su brillo
	var ancho_canto := absf(fondo.x)
	if ancho_canto < 6.0:
		return
	var r := minf(4.0, ancho_canto * 0.3)
	for v in CIERRES:
		var c: Vector2 = punta + fondo / 2.0 + arriba * (1.0 - v)
		Formas.disco(self, c, r + 1.0, Color("#2d2a29"))
		Formas.disco(self, c, r, Color("#a39a96") * sombra)
		Formas.disco(self, c - Vector2(1, 1), r * 0.45, Color("#d8d0cc") * sombra)


# Una tabla de la barricada, de "desde" a "hasta" (los centros de sus dos puntas)
func tabla(desde: Vector2, hasta: Vector2) -> void:
	var grueso := Vector2(0, 5)
	var forma := PackedVector2Array([desde - grueso, hasta - grueso, hasta + grueso, desde + grueso])
	Formas.poligono(self, forma, Color("#a0703f"))
	draw_line(desde - grueso + Vector2(0, 2), hasta - grueso + Vector2(0, 2), Color("#c4945c"), 2.0)   # el canto con luz
	forma.append(forma[0])
	Formas.polilinea(self, forma, LINEA, 2.0)
	for punta in [desde.lerp(hasta, 0.08), desde.lerp(hasta, 0.92)]:
		draw_rect(Rect2(punta - Vector2(2, 2), Vector2(4, 4)), Color("#c0c4d0"))
		draw_rect(Rect2(punta - Vector2(2, 2), Vector2(4, 4)), LINEA, false, 1.0)
