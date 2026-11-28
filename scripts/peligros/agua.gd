# El agua con corriente de la tienda de electrónica (peligros.gd): un charco grande en la sala de venta con un
# cable pelado dentro. Mientras hay corriente, cada "pulso" da un calambrazo a todo el charco: a Johnny le quita
# vida y lo deja tieso un momento (el estado "calambre", estados.gd), y a los zombis despiertos los hiere y los
# aturde, así que se quedan dentro y les vuelve a dar.
#
# La corriente es la de toda la tienda: con ella, las estanterías de teles dan luz y la tienda está más clara que
# un piso; en el cuadro eléctrico (cuadro.gd) se baja la palanca y el agua deja de hacer daño, pero la tienda se
# queda a oscuras (solo se ve con la linterna). Se puede volver a subir: atraes a la horda al agua y das la luz.
# Si el técnico la arregla (su rescate, averia.gd), el cable queda empalmado con cinta aislante y el agua ya no da
# calambres nunca más ("arreglado"); la corriente sigue siendo la de la luz de la tienda.
#
# Se dibuja todo con código: el agua (como los demás charcos: a cuadraditos que tiemblan, charco.gd), las
# chispitas sobre el agua, los rayos de cada calambrazo y el cable, que baja por la pared y llega hasta el agua.
# (27 nov, el dueño) la tienda está inundada (Tienda.LABERINTOS): solo se puede andar por un camino seco hasta la sala de
# juegos. Tanta agua la pinta la tarjeta gráfica de una vez (escenas/armas/agua_corriente.gdshader), con el borde en las
# casillas y las esquinas de fuera redondeadas: lo que se ve seco está seco (en_agua mira lo mismo).
# (28 nov, el dueño: que se sepa de dónde sale el agua) el cortocircuito ha hecho saltar la alarma de incendios: mientras hay corriente
# llueve de los aspersores, encima de toda la tienda (Aspersores, abajo; la misma lluvia que la del evento, eventos.gd), y suena
# la sirena al entrar y cada tanto (SIRENA). Al cortar la luz, o con el cable arreglado, se para todo
# Y en las habitaciones del fondo, unos pocos charcos sin corriente, que resbalan (poner_charcos)
extends Node2D

const SIRENA := 12.0         # cada cuánto vuelve a sonar la sirena (como en el evento de la alarma de incendios)

const CASILLA := 32
const LAMPARA := preload("res://escenas/luces/lampara.tscn")
const RAYO := Color("#9fe8ff")
const CABLE := Color("#16171b")
const COBRE := Color("#d9873f")
const TELE := Color(0.55, 0.75, 1.0)
const SHADER := preload("res://escenas/armas/agua_corriente.gdshader")
const CHARCO := preload("res://escenas/armas/charco.tscn")
const NEON_PARED := preload("res://scripts/mapa/neon_pared.gd")
const CHARCOS_SALA := [2, 3]   # charcos sin corriente en el almacén y la sala de juegos (poner_charcos)
const CHARCOS_ASEO := [1, 2]   # y en el aseo, que es pequeño
const LADO := 16.0           # cuadraditos (Charco.GOTA) por casilla
const REDONDEO := 4.0        # el radio de las esquinas de fuera, en cuadraditos (como en el shader)

var datos: Dictionary
var mapa: Node
var mojado := {}             # las casillas del charco
var charco: Node2D           # el cable por el suelo (se pinta una vez) y, detrás, el agua (dibujo)
var dibujo: Sprite2D         # el agua: la pinta el shader (agua_corriente.gdshader)
var chispas: Node2D          # lo eléctrico: luce por sí mismo
var cuadro: Node2D
var pared: Node2D            # el cable que baja por la pared
var teles: Array = []        # las luces de las estanterías de teles
var puestos: Array = []      # lo que luce de los puestos de la sala de juegos (luz_mueble.gd): se apaga sin corriente
var luces_puestos: Array = []   # y la luz de color que echan (mapa.poner_luz_de_color)
var neones: Array = []       # las tiras de neón de las paredes (neon_pared.gd): se apagan sin corriente
var luz_cable: PointLight2D
var rayos: Array = []        # cada uno, una lista de puntos; se ven mientras "destello" > 0
var punta: Vector2           # la punta pelada del cable
var t := 0.0
var pulso := 0.0
var destello := 0.0
var cerca_cable: Array = []  # las casillas de agua cerca del cable: adonde van los rayos de cada calambrazo
var ultimo_seco := Vector2.INF   # dónde estuvo Johnny en seco por última vez: ahí lo devuelve el agua (rechazar)
var aspersores: Node2D       # la lluvia de la alarma de incendios, encima de toda la tienda
var sirena_t := 0.0


func montar(d: Dictionary, m: Node) -> void:
	datos = d
	mapa = m
	name = "Agua"   # no-tr (nombre de nodo)
	z_index = -1
	light_mask = Luz.CAPA_SUELO   # lo alumbran las luces del suelo (la linterna, las teles)
	for c in d.casillas:
		mojado[c] = true
	punta = Peligros.centro(d.cable) + Vector2(-6, 2)
	charco = Node2D.new()
	charco.name = "Charco"
	charco.light_mask = Luz.CAPA_SUELO
	charco.draw.connect(dibujar_charco)
	add_child(charco)
	hacer_dibujo()
	for c in d.casillas:
		if absi(c.x - d.cable.x) + absi(c.y - d.cable.y) <= 8:
			cerca_cable.append(c)
	chispas = Node2D.new()
	chispas.name = "Chispas"
	var propio := CanvasItemMaterial.new()
	propio.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	chispas.material = propio
	chispas.draw.connect(dibujar_chispas)
	add_child(chispas)
	# lo que va en la pared: el cable que baja hasta el suelo, y el cuadro eléctrico
	pared = Node2D.new()
	pared.name = "CablePared"
	pared.position = d.cable_desde + Vector2(0, 1)
	pared.draw.connect(dibujar_cable_pared.bind(pared))
	m.cosas.add_child(pared)
	cuadro = preload("res://scripts/peligros/cuadro.gd").new()
	cuadro.montar(d.cuadro, self, m)
	m.cosas.add_child(cuadro)
	# la lucecita azul de la punta del cable
	luz_cable = PointLight2D.new()
	luz_cable.texture = preload("res://escenas/luces/luz_suave.tres")
	luz_cable.texture_scale = 110.0 / 128.0
	luz_cable.color = RAYO
	luz_cable.range_item_cull_mask = Luz.CAPA_SUELO | Luz.CAPA_COSAS | Luz.capa_sala(0)
	luz_cable.position = punta
	add_child(luz_cable)
	poner_teles()
	poner_puestos()
	# la lluvia de los aspersores (28 nov, el dueño: en toda la tienda, no solo en la sala de venta): lo que ocupan todas sus habitaciones
	var caja := Rect2(Vector2(d.casillas[0]) * CASILLA, Vector2.ONE * CASILLA)
	for sala in m.sitio.apt.salas:
		caja = caja.merge(Rect2(Vector2(sala.c0, sala.f0) * CASILLA, Vector2(sala.ancho, sala.fondo) * CASILLA))
	aspersores = Aspersores.new()
	aspersores.caja = caja
	add_child(aspersores)
	poner_charcos()
	encender(d.corriente, false)


# (28 nov, el dueño) charcos de agua sin corriente en las habitaciones del fondo (el almacén, la sala de juegos y el aseo): los de la
# alarma de incendios de los pisos (charco.gd "agua": resbalan y no se secan), unos pocos por habitación (CHARCOS_SALA, en el aseo
# CHARCOS_ASEO), en el suelo libre, sin muebles encima y lejos de las puertas. Se reparten la primera vez y se apuntan en "charcos": al
# volver, siguen donde estaban
func poner_charcos() -> void:
	if not datos.has("charcos"):
		datos.charcos = repartir_charcos()
	for pos in datos.charcos:
		var c: Node2D = CHARCO.instantiate()
		c.tipo = "agua"
		c.position = pos
		mapa.cosas.add_child(c)


func repartir_charcos() -> Array:
	var lista := []
	var sitio: Dictionary = mapa.sitio
	var puertas: Array = sitio.apt.puertas.map(func(p): return Vector2(p.c + p.ancho / 2.0, p.f + p.fondo / 2.0) * CASILLA)
	for sala in sitio.apt.salas:
		if sala.id == 0:
			continue   # (la sala de venta ya tiene la suya, con corriente)
		var r := Rect2(Vector2(sala.c0, sala.f0) * CASILLA, Vector2(sala.ancho, sala.fondo) * CASILLA)
		var cuantos: int = randi_range(CHARCOS_ASEO[0], CHARCOS_ASEO[1]) if sala.uso == "bano" else randi_range(CHARCOS_SALA[0], CHARCOS_SALA[1])
		var puestos := 0
		for i in 300:
			if puestos >= cuantos:
				break
			var p := Vector2(randf_range(r.position.x + 56, r.end.x - 56), randf_range(r.position.y + 40, r.end.y - 34))
			# entero en el suelo de la habitación, sin muebles encima, lejos de las puertas y de los otros charcos
			if [Vector2.ZERO, Vector2(-56, 0), Vector2(56, 0), Vector2(0, -34), Vector2(0, 34)].any(func(o): return mapa.zona_en(p + o) != sala.id):
				continue
			if not Planta.lejos_de_muebles(sitio, p, 24.0) or puertas.any(func(q): return q.distance_to(p) < 90.0):
				continue
			if lista.any(func(q): return q.distance_to(p) < 140.0):
				continue
			lista.append(p)
			puestos += 1
	return lista


# (28 nov, el dueño) las tiras de neón de las paredes de la tienda: las pone cada cara del muro en su _ready (cara_pared.gd), que va
# antes que este (los muros se montan antes que los peligros), así que aquí ya están
func _ready() -> void:
	for n in mapa.find_children("*", "Node2D", true, false):
		if n.get_script() == NEON_PARED:
			neones.append(n)
			n.visible = datos.corriente


func _enter_tree() -> void:   # (también al volver a un mapa guardado)
	Luz.extra = Peligros.AGUA.oscuro_con if datos.corriente else Peligros.AGUA.oscuro_sin
	sirena_t = 0.6   # la sirena, nada más entrar
	# (28 nov, el dueño) la ventana de la tienda inundada, la primera vez (tutoriales.gd "electronica"; partida.tutorial la deja para
	# cuando no haya otra pantalla ni se esté cambiando de sitio, detrás de la de «Peligros de las tiendas» si salen las dos)
	var partida := get_tree().current_scene
	if mapa and mapa.sitio.apt.has("cable") and partida and partida.has_method("tutorial"):
		partida.tutorial.call_deferred("electronica")


func _exit_tree() -> void:
	Luz.extra = 0.0


# Las estanterías de teles de la sala de venta (unas pocas, repartidas) dan una luz azulada que parpadea
func poner_teles() -> void:
	var lista: Array = mapa.muebles.filter(func(mueble): return mueble.datos.tipo == "tvshelf" and mueble.zona == 0)
	lista.sort_custom(func(a, b): return a.position.x < b.position.x)
	var n := mini(Peligros.AGUA.teles, lista.size())
	for i in n:
		var mueble: Node2D = lista[int((i + 0.5) * lista.size() / n)]
		var luz := LAMPARA.instantiate()
		luz.parpadea = true
		luz.semilla = fposmod(mueble.position.x * 0.0137, 1.0)
		luz.radio = 170.0
		luz.alto = 40.0
		luz.suelo = Vector2(0, 26)   # delante de la estantería (dentro de su hueco, su sombra lo taparía)
		luz.mapa = mapa
		luz.zona = 0
		luz.get_node("Bombilla").visible = false
		for nombre in ["LuzSuelo", "LuzCosas"]:   # no-tr (nombres de nodo)
			luz.get_node(nombre).color = TELE
		luz.get_node("LuzCosas").range_item_cull_mask = Luz.CAPA_COSAS | Luz.capa_sala(0)
		mueble.add_child(luz)
		luz.get_node("Polvo").visible = false
		teles.append(luz)


# (28 nov, el dueño) los puestos de la sala de juegos: sus pantallas y torres de luces, y la luz que echan, se apagan al cortar la luz
func poner_puestos() -> void:
	for mueble in mapa.muebles:
		if not (mueble.datos.tipo as String).begins_with("juegospuesto"):
			continue
		if mueble.has_node("Luz"):
			puestos.append(mueble.get_node("Luz"))
		for hijo in mueble.get_children():
			if hijo.scene_file_path == LAMPARA.resource_path:
				luces_puestos.append([hijo, hijo.fuerza])


# Con corriente o sin ella: el agua, las teles, los puestos de juegos, los neones de las paredes, la luz del cable y lo oscura que está la tienda
func encender(si: bool, avisar := true) -> void:
	datos.corriente = si
	for luz in teles:
		luz.fuerza = 0.8 if si else 0.0
	for luz in puestos:
		luz.visible = si
	for n in neones:
		n.visible = si
	for par in luces_puestos:
		par[0].fuerza = par[1] if si else 0.0
	luz_cable.visible = si and not datos.get("arreglado", false)
	aspersores.visible = si and not datos.get("arreglado", false)
	sirena_t = 0.6
	Luz.extra = Peligros.AGUA.oscuro_con if si else Peligros.AGUA.oscuro_sin
	pulso = 0.0
	if avisar:
		Sonido.tocar("encendido" if si else "apagon")
		var partida := get_tree().current_scene
		if partida and partida.has_method("decir"):
			partida.decir(Idioma.t("¡Ha vuelto la corriente!") if si else Idioma.t("¡Clac! Se ha ido la luz de la tienda"))


func cambiar_corriente() -> void:
	encender(not datos.corriente)


# El técnico ha arreglado el cable (averia.gd): ya no hay calambres ni chispas, y se ve el empalme
func arreglar() -> void:
	datos.arreglado = true
	luz_cable.visible = false
	aspersores.visible = false
	destello = 0.0
	charco.queue_redraw()
	pared.queue_redraw()


# ¿Está en el agua? Como la pinta el shader: su casilla mojada, menos las esquinas de fuera redondeadas
func en_agua(p: Vector2) -> bool:
	var c := Peligros.casilla(p)
	if not mojado.has(c):
		return false
	var l := (p - Vector2(c) * CASILLA) / Charco.GOTA   # dentro de la casilla, en cuadraditos (de 0 a 16)
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			if mojado.has(c + Vector2i(sx, 0)) or mojado.has(c + Vector2i(0, sy)):
				continue
			var en_esquina: bool = (l.x < REDONDEO if sx < 0 else l.x > LADO - REDONDEO) and (l.y < REDONDEO if sy < 0 else l.y > LADO - REDONDEO)
			var centro := Vector2(REDONDEO if sx < 0 else LADO - REDONDEO, REDONDEO if sy < 0 else LADO - REDONDEO)
			if en_esquina and l.distance_to(centro) > REDONDEO:
				return false
	return true


func _physics_process(delta: float) -> void:
	t += delta
	destello = maxf(0.0, destello - delta)
	var johnny := get_tree().get_first_node_in_group("jugador")
	if johnny and johnny.vivo:
		if not en_agua(johnny.global_position):
			ultimo_seco = johnny.global_position
		elif datos.corriente and not datos.get("arreglado", false) and johnny.global_position.distance_to(ultimo_seco) < 96.0:
			rechazar(johnny)
	if datos.corriente and not datos.get("arreglado", false):
		if johnny and johnny.vivo and cerca(johnny.global_position, 90.0):
			Peligros.avisar(self, datos, Idioma.t("¡Ojo! El agua tiene corriente"))
		sirena_t -= delta
		if sirena_t <= 0.0:
			sirena_t = SIRENA
			Sonido.tocar("alarma")
		pulso += delta
		if pulso >= Peligros.AGUA.pulso:
			pulso -= Peligros.AGUA.pulso
			calambrazo(johnny)
		# la punta del cable chisporrotea
		if randf() < 9.0 * delta:
			var a := randf() * TAU
			Particulas.soltar(self, punta + Vector2(randf_range(-3, 3), -randf_range(0, 6)), Vector2(cos(a), sin(a) - 0.6) * randf_range(40, 110),
				Color.WHITE if randf() < 0.4 else RAYO, 2, randf_range(0.15, 0.3))
			if johnny and johnny.global_position.distance_to(punta) < 260.0 and randf() < 0.3:
				Sonido.tocar("chispa")
		luz_cable.energy = (0.5 + 0.35 * randf() + destello * 4.0) * Luz.fuerza()
	charco.modulate = Color.WHITE.lerp(Color(1.7, 2.0, 2.3), destello / 0.2)
	dibujo.material.set_shader_parameter("t", t)   # el agua se mueve
	chispas.queue_redraw()


# ¿Está a menos de "margen" de alguna casilla del charco?
func cerca(p: Vector2, margen: float) -> bool:
	var c := Peligros.casilla(p)
	var n := ceili(margen / CASILLA)
	for f in range(c.y - n, c.y + n + 1):
		for cc in range(c.x - n, c.x + n + 1):
			if mojado.has(Vector2i(cc, f)) and Rect2(Vector2(cc, f) * CASILLA, Vector2(CASILLA, CASILLA)).grow(margen).has_point(p):
				return true
	return false


# El calambrazo: rayos desde el cable por el agua, un fogonazo azul y daño a todo el que esté dentro
func calambrazo(johnny: Node2D) -> void:
	var a: Dictionary = Peligros.AGUA
	destello = 0.2
	rayos.clear()
	for i in 4:
		rayos.append(rayo_hasta((cerca_cable if not cerca_cable.is_empty() else datos.casillas).pick_random()))
	var visto: bool = mapa.niebla.get(0, 0.0) < 0.5
	if visto:
		Luz.destello(self, punta, 260.0, 0.25, 0.8, RAYO)
	var dio := false
	if johnny and johnny.vivo and johnny.esquiva_t <= 0.0 and en_agua(johnny.global_position):
		johnny.pisar({"calambre": {"despues": a.tieso}})
		johnny.recibir_dano(a.dano, null, "agua")
		dio = true
	for zombi in get_tree().get_nodes_in_group("zombis"):
		if zombi.get("dormido") or zombi.get("estado") == "muerto" or not en_agua(zombi.global_position):
			continue
		zombi.herir(a.dano_zombi, Estados.LISTA.calambre.color)
		if "aturdido" in zombi:
			zombi.aturdido = maxf(zombi.aturdido, a.aturde)
		for k in 6:
			Particulas.soltar(zombi, zombi.global_position + Vector2(randf_range(-14, 14), -randf_range(0, 50)),
				Vector2(randf_range(-60, 60), randf_range(-60, 30)), Color.WHITE if k % 2 else RAYO, 2, 0.2)
		dio = true
	if dio or (johnny and cerca(johnny.global_position, 200.0)):
		Sonido.tocar("calambre")


# (27 nov, el dueño: sin atajos por el agua) Johnny acaba de meter el pie en el agua con corriente: calambrazo al momento, con
# su rayo desde el cable, y de vuelta a donde estaba en seco. Esquivando tampoco se cruza (se le corta la esquiva)
func rechazar(johnny: Node2D) -> void:
	var a: Dictionary = Peligros.AGUA
	var dentro: Vector2 = johnny.global_position
	johnny.esquiva_t = 0.0
	johnny.global_position = ultimo_seco
	johnny.velocity = Vector2.ZERO
	johnny.pisar({"calambre": {"despues": a.tieso}})
	johnny.recibir_dano(a.dano, null, "agua")
	destello = 0.2
	rayos = [rayo_hasta(Peligros.casilla(dentro))]
	Luz.destello(self, dentro, 180.0, 0.2, 0.8, RAYO)
	for k in 8:
		Particulas.soltar(self, dentro + Vector2(randf_range(-10, 10), -randf_range(0, 20)),
			Vector2(randf_range(-80, 80), randf_range(-90, 10)), Color.WHITE if k % 2 else RAYO, 2, 0.25)
	Sonido.tocar("calambre")


# Un rayo de la punta del cable hasta una casilla del charco, yendo por el agua (casilla a casilla, en zigzag)
func rayo_hasta(meta: Vector2i) -> Array:
	var ruta := Peligros.camino(mojado, datos.cable, meta)
	var puntos := [punta]
	for c in ruta.slice(1):
		puntos.append(Peligros.centro(c) + Vector2(randf_range(-10, 10), randf_range(-10, 10)))
	return puntos


# ── Dibujos ──

# El agua: un Sprite2D detrás del cable, con una textura de un texel por casilla (rojo: agua; con una casilla seca alrededor)
# que agrandada cubre el agua entera, y el shader (agua_corriente.gdshader), con los colores del agua de los charcos
# (Charco.BURBUJEO) y unos anillos de ondas repartidos por el agua (en casillas con agua a los cuatro lados)
func hacer_dibujo() -> void:
	var c0 := Vector2i(999999, 999999)
	var c1 := Vector2i(-999999, -999999)
	for c in datos.casillas:
		c0 = Vector2i(mini(c0.x, c.x), mini(c0.y, c.y))
		c1 = Vector2i(maxi(c1.x, c.x), maxi(c1.y, c.y))
	c0 -= Vector2i.ONE
	var imagen := Image.create(c1.x - c0.x + 2, c1.y - c0.y + 2, false, Image.FORMAT_R8)
	for c in datos.casillas:
		imagen.set_pixel(c.x - c0.x, c.y - c0.y, Color.RED)
	dibujo = Sprite2D.new()
	dibujo.name = "Dibujo"   # no-tr (nombre de nodo)
	dibujo.texture = ImageTexture.create_from_image(imagen)
	dibujo.centered = false
	dibujo.position = Vector2(c0) * CASILLA
	dibujo.scale = Vector2(CASILLA, CASILLA)
	dibujo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	dibujo.show_behind_parent = true
	dibujo.light_mask = Luz.CAPA_SUELO
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("esquina", dibujo.position)
	var col: Dictionary = Charco.BURBUJEO.agua
	for k in ["borde", "oscuro", "medio", "centro", "brillo", "luz"]:
		m.set_shader_parameter(k, col[k])
	var lista := PackedVector4Array()
	var hondas: Array = datos.casillas.filter(func(c): return Peligros.LADOS.all(func(v): return mojado.has(c + v)))
	hondas.shuffle()
	for c in hondas.slice(0, clampi(datos.casillas.size() / 18, 2, 24)):
		var p := Peligros.centro(c) + Vector2(randf_range(-8, 8), randf_range(-8, 8))
		lista.append(Vector4(p.x, p.y, randf_range(1.8, 2.6), randf() * 3.0))
	m.set_shader_parameter("ondas", lista)
	m.set_shader_parameter("cuantas", lista.size())
	dibujo.material = m
	charco.add_child(dibujo)


# El cable por el suelo, desde el pie de la pared hasta el agua, con una curva, y su punta
func dibujar_charco() -> void:
	var desde: Vector2 = datos.cable_desde + Vector2(0, 4)
	var lado := Vector2(punta - desde).orthogonal().normalized() * (18.0 if hash(datos.cable) % 2 else -18.0)
	var medio := (desde + punta) / 2.0 + lado
	var n := maxi(8, int(desde.distance_to(punta) / 2.0))
	for i in n + 1:
		var k := float(i) / n
		var p := desde.lerp(medio, k).lerp(medio.lerp(punta, k), k)
		p = (p / 2.0).floor() * 2.0
		charco.draw_rect(Rect2(p, Vector2(4, 4)), CABLE)
		charco.draw_rect(Rect2(p, Vector2(2, 2)), Color("#3c3f47"))
	# la punta: los hilos de cobre abiertos o, arreglado, el empalme con cinta aislante
	if datos.get("arreglado", false):
		charco.draw_rect(Rect2(punta + Vector2(-8, -4), Vector2(12, 8)), CABLE)
		charco.draw_rect(Rect2(punta + Vector2(-6, -2), Vector2(8, 4)), Color("#3f4a5c"))
		charco.draw_rect(Rect2(punta + Vector2(-6, -2), Vector2(8, 2)), Color("#5d6b80"))
		return
	for h in [Vector2(-6, -4), Vector2(-7, 2), Vector2(-4, 6)]:
		charco.draw_line(punta, punta + h, COBRE, 2.0)


# Lo eléctrico, que luce solo: chispitas sueltas sobre el agua y, en cada calambrazo, los rayos
func dibujar_chispas() -> void:
	if not datos.corriente or datos.get("arreglado", false):
		return
	for i in clampi(datos.casillas.size() / 8, 6, 50):   # (más cuantas más casillas: la tienda inundada lleva cientos)
		var c: Vector2i = datos.casillas[int(fposmod(t * 13.0 + i * 7.3, 1.0) * datos.casillas.size())]
		if randf() < 0.5:
			chispas.draw_rect(Rect2(Vector2(c) * CASILLA + Vector2(randi_range(1, 14), randi_range(1, 14)) * 2.0, Vector2(2, 2)), RAYO)
	if destello <= 0.0:
		return
	for puntos in rayos:
		for i in puntos.size() - 1:
			chispas.draw_line(puntos[i], puntos[i + 1], Color(RAYO, 0.6), 6.0)
			chispas.draw_line(puntos[i], puntos[i + 1], Color.WHITE, 2.0)


# En la pared: el cable baja desde una caja de empalmes reventada hasta el suelo
func dibujar_cable_pared(pared: Node2D) -> void:
	pared.draw_rect(Rect2(-2, -58, 4, 58), CABLE)
	pared.draw_rect(Rect2(-2, -58, 2, 58), Color("#3c3f47"))
	pared.draw_rect(Rect2(-10, -72, 20, 14), Color("#2b2d33"))
	pared.draw_rect(Rect2(-8, -70, 16, 10), Color("#6b7078"))
	pared.draw_rect(Rect2(-8, -70, 16, 2), Color("#9aa1aa"))
	if datos.get("arreglado", false):
		pared.draw_rect(Rect2(-6, -68, 12, 6), Color("#3f4a5c"))   # tapada con cinta aislante
		pared.draw_rect(Rect2(-6, -68, 12, 2), Color("#5d6b80"))
	else:
		pared.draw_rect(Rect2(-2, -66, 6, 4), Color("#1a1b1f"))   # la tapa arrancada
	# una mancha de quemado alrededor
	for p in [Vector2(-14, -76), Vector2(10, -74), Vector2(-12, -60), Vector2(8, -58)]:
		pared.draw_rect(Rect2(p, Vector2(4, 4)), Color(0.08, 0.07, 0.07, 0.6))


# La lluvia de los aspersores: gotas que caen en diagonal, como las del evento de la alarma de incendios (eventos.gd, Lluvia), pero
# solo dentro de "caja" (la sala de venta) y en sus coordenadas, así que se queda en su sitio al moverse la cámara. Luce por sí misma
class Aspersores extends Node2D:
	const GOTAS_POR_PANTALLA := 200   # (más que la del evento, 110 por pantalla, y más clara: que se vea bien de dónde sale el agua)
	const COLOR := Color(0.78, 0.9, 1.0, 0.45)
	var caja: Rect2
	var gotas: Array = []   # [x, y (de 0 a 1 en la caja), velocidad, largo]
	var t := 0.0

	func _ready() -> void:
		name = "Aspersores"   # no-tr (nombre de nodo)
		z_index = 40
		z_as_relative = false
		var propio := CanvasItemMaterial.new()
		propio.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		material = propio
		var n := roundi(GOTAS_POR_PANTALLA * caja.get_area() / (960.0 * 640.0))
		for i in n:
			gotas.append([randf(), randf(), randf_range(0.9, 1.4) * 640.0 / caja.size.y, randi_range(4, 8) * 2])

	func _process(delta: float) -> void:
		if visible:
			t += delta
			queue_redraw()

	func _draw() -> void:
		for g in gotas:
			var y := fposmod(g[1] + t * g[2], 1.0)
			# (en diagonal, como la del evento: lo que se corre hacia la izquierda, dentro de la caja)
			var x := fposmod(g[0] * caja.size.x - y * caja.size.y * 30.0 / 640.0, caja.size.x - 8.0) + 4.0
			var p := caja.position + Vector2(x, y * (caja.size.y - g[3]))
			p = (p / 2.0).floor() * 2.0
			draw_rect(Rect2(p, Vector2(2, g[3])), COLOR)
			if y > 0.93:   # al llegar abajo, una salpicadura
				draw_rect(Rect2(p + Vector2(-4, g[3] + 2), Vector2(2, 2)), COLOR)
				draw_rect(Rect2(p + Vector2(4, g[3] + 2), Vector2(2, 2)), COLOR)
