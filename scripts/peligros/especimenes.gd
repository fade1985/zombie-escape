# La Sala de especímenes de Torre Velaria (6 dic, el dueño): el científico de Velaria y sus ocho tanques de mutágeno.
# La primera vez que entra Johnny:
#   1. el científico ya está de espaldas, tecleando en el panel de mandos (cientifico_vivo.gd; no anda nunca), y Johnny
#      se queda quieto (johnny.escena, como en la llegada a la torre);
#   2. se gira hacia él y le pregunta quién es; vuelve a teclear: no sabe qué está pasando y no puede contenerlos (19 dic, el
#      dueño, en vez de «¡¡¡NUNCA NOS DETENDRÉIS!!!»; FRASES, en rojo, encima);
#   3. los tanques revientan todos a la vez (su dibujo pasa a tanque_roto); de cada uno sale un engendro, aturdido
#      (espabilando) un momento;
#   4. entonces el científico se encoge temblando y pide ayuda, y los durmientes van primero a por él (grupo "primero", zombi.gd);
#      Johnny no se puede mover, ni la cámara se va, hasta que le matan (20 dic, el dueño). Después, van a por Johnny.
# Ya hecho ("hecho" en sus datos, que se quedan en la planta), no se repite: los tanques siguen rotos.
# Y la cinemática sale una sola vez (Guardado, "cinematicas"; 20 dic, el dueño): en las demás Salas de especímenes se empieza justo
# después (ya_reventados), con los tanques rotos, los durmientes fuera y el científico pidiendo ayuda.
# Las luces de alarma de la pared (19 dic, el dueño; neon_torre.gd) parpadean siempre; su sirena, fuerte hasta que empieza la pelea y
# después, floja, como la del pasillo.
# Los tanques y el panel son muebles de la sala (Catalogo.SALAS "tienda-especimenes"); de cada tanque pequeño sale un
# engendro (zombi_engendro.tscn; 7 dic, lo pidió el dueño: solo engendros, la horda de la sala no se usa). Lo monta mapa.gd
# (PELIGROS).
extends Node2D

const CIENTIFICO := preload("res://escenas/personajes/cientifico_vivo.tscn")
const TANQUE_ROTO := preload("res://assets/sprites/mueble-tanque_roto.png")
const TANQUE_ROTO_LUZ := preload("res://assets/sprites/mueble-tanque_roto-luz.png")
const ANCHO_ROTO := preload("res://assets/sprites/mueble-tanque_ancho_roto.png")   # (el tanque ancho, roto)
const ANCHO_ROTO_LUZ := preload("res://assets/sprites/mueble-tanque_ancho_roto-luz.png")
const PANEL_DETRAS := "panelmandos_detras"   # el mismo panel visto por detrás: en la sala con la puerta arriba mira hacia ella
const PANEL := "panelmandos"   # el mueble del panel de mandos, en medio de la sala (el de GPT)
const PRIMERO := 1.0           # lo que pasa desde que entra Johnny hasta que el científico se gira
const CAMARA := 0.8            # lo que tarda la cámara en ir hasta el científico y en volver
const FRASES := ["¿¿¿TÚ QUIÉN ERES???", "¡¡¡NO SÉ QUÉ ESTÁ PASANDO!!!", "¡¡¡NO PUEDO CONTENERLOS!!!"]   # [traducir]
const DURA := [2.2, 2.6, 2.0]  # lo que dura cada una...
const PAUSA := [0.1, 1.0, 0.0] # ...y lo que pasa hasta la siguiente (o hasta que revientan los tanques)
const TECLEA := 0.6            # lo que teclea, ya de vuelta en el panel, antes de la segunda
const AYUDA := "¡¡¡AYÚDAME, POR FAVOR!!!"   # [traducir]
const AYUDA_DURA := 2.8
const RESPIRO := 0.9           # sin cinemática, lo que tardan los durmientes en echar a andar desde que entra Johnny
const MUERTO_SE_VE := 0.5      # lo que se queda la cámara con él desde que le matan
const ESPERA_MAX := 15.0       # si en este tiempo no le han matado (se han quedado trabados), se suelta a Johnny de todas formas
# Las luces de alarma de la pared de arriba: a cuántas casillas del muro de la izquierda (donde había un armario de datos)
const ALARMAS := {"abajo": [10.0, 19.5, 26.5, 36.0], "arriba": [11.219, 19.781, 26.219, 34.781]}
const CADA := 0.0              # entre tanque y tanque (6 dic, el dueño: todos a la vez)
const TUBO := preload("res://assets/sprites/tubo-especimenes.png")   # (un tramo de manguera, 9 px de ancho: se repite)
const CRISTALES := preload("res://assets/sprites/cachos-cristal.png")   # (los cristales que saltan al reventar un tanque, 16 px cada uno)
const MORADO := Color("#8a3fe0")   # (el mutágeno: gotas, manchas y salpicones)
const CHARCO := preload("res://escenas/armas/charco.tscn")   # (el mutágeno derramado alrededor de cada tanque)
const PASO_ABAJO := 14.0       # a cuánto por debajo del panel (pegado a él) se pone el científico en la sala normal
const PASO_ARRIBA := 98.0     # con la puerta arriba, a cuánto por encima del panel (por detrás de él) se pone el científico
const PUERTA_ANCHO := 60.0     # lo que mide su puerta (la del pasillo de la torre, 30 píxeles)
const SALE := 56.0             # a cuánto del pie del tanque, hacia el medio de la sala, sale su durmiente

var datos: Dictionary
var mapa: Node
var tanques: Array = []        # los muebles de los tanques
var invertida := false         # la sala con la puerta arriba: las mangueras van a la pared de abajo, por debajo del tabique
var tanque_ancho: Node2D = null   # el tanque ancho de detrás del panel: de él sale el durmiente grande (zombi_gigante.gd)
var cientifico: Node2D = null
var empezado := false
var sin_otros := 0.0           # lo que lleva sin quedar más enemigos que el científico
var cables: Array = []         # los cables del suelo: {puntos, tanque} (se dibujan en _draw; el tanque, para apagarlo al romperse)
var reloj := 0.0
var mangueras: Array = []      # las mangueras de mutágeno: cada una, los puntos de su recorrido (del tanque al anclaje de pared)


func montar(d: Dictionary, m: Node) -> void:
	datos = d
	mapa = m
	name = "Especimenes"   # no-tr (nombre de nodo)
	var panel: Node2D = null
	for mueble in m.muebles:
		if mueble.zona != d.sala:
			continue
		if mueble.datos.tipo == "tanque" or mueble.datos.tipo == "tanque_roto":
			tanques.append(mueble)
		elif mueble.datos.tipo == "tanque_ancho" or mueble.datos.tipo == "tanque_ancho_roto":
			tanque_ancho = mueble
		elif mueble.datos.tipo == PANEL or mueble.datos.tipo == PANEL_DETRAS:
			panel = mueble
	# de arriba abajo y de izquierda a derecha: revientan en ese orden
	tanques.sort_custom(func(a, b): return orden(a) < orden(b))
	invertida = panel != null and panel.datos.tipo == PANEL_DETRAS
	if invertida:
		poner_cristaleras(m)
	if panel != null:
		poner_cables(m, panel)
	if d.hecho or panel == null:
		return
	# el científico, delante del panel, de espaldas
	cientifico = CIENTIFICO.instantiate()
	# (con la puerta arriba, el panel mira hacia ella: el científico se pone entre la puerta y el panel, de cara a él)
	var invertido: bool = panel.datos.tipo == PANEL_DETRAS
	cientifico.invertido = invertido
	cientifico.position = panel.position + (Vector2(0, -PASO_ARRIBA) if invertido else Vector2(0, PASO_ABAJO))
	m.cosas.add_child(cientifico)
	cientifico.zona = m.zona_en(cientifico.position)


# Los cables: de la base de cada tanque (también el grande) al pie del panel de mandos, por el suelo, combados. Los de los
# tanques que están por detrás del panel acaban bajo él (el panel los tapa); cada uno entra por un sitio distinto de su
# frente, de izquierda a derecha según de qué lado esté el tanque, para que no se crucen
func poner_cables(m: Node, panel: Node2D) -> void:
	var todos: Array = []
	for mueble in m.muebles:
		if mueble.zona == datos.sala and mueble.datos.tipo in ["tanque", "tanque_roto", "tanque_ancho", "tanque_ancho_roto"]:
			todos.append(mueble)
	todos.sort_custom(func(a, b): return a.position.x < b.position.x or (a.position.x == b.position.x and a.position.y > b.position.y))
	var ancho: float = Catalogo.MUEBLES[PANEL].len - 24.0
	for i in todos.size():
		var t: Node2D = todos[i]
		var desde: Vector2 = t.position + Vector2(0, -8)
		var hasta: Vector2 = panel.position + Vector2(-ancho / 2.0 + ancho * (i + 0.5) / todos.size(), -6)
		var medio: Vector2 = (desde + hasta) / 2.0 + Vector2(0, 26)   # (combado hacia abajo, como un cable tirado)
		var puntos: PackedVector2Array = []
		for k in 25:
			var u := k / 24.0
			puntos.append((desde * (1 - u) * (1 - u) + medio * 2 * u * (1 - u) + hasta * u * u).round())
		cables.append({"puntos": puntos, "tanque": t})
	poner_mangueras(m, todos)
	for t in todos:   # (si ya se rompieron en otra visita, su charco ya está ahí)
		if t.datos.tipo in ["tanque_roto", "tanque_ancho_roto"]:
			poner_charco(t)
	z_index = -5   # (sobre el suelo, bajo los muebles, los cuerpos y los personajes)
	z_as_relative = false


# Las mangueras de mutágeno: una por tanque, del tanque (por detrás, que lo tapa) a un anclaje de la pared de arriba. Cada
# columna de tanques tiene tres anclajes (catalogo.gd, "anclaje", a dos casillas de lado y lado y en medio): el tanque de arriba
# va al de en medio y los de abajo al de la izquierda y al de la derecha, que los tanques de encima no tapan. El tanque grande va
# al anclaje que quede más cerca (si la puerta de la sala está arriba, el de al lado de la puerta)
func poner_mangueras(m: Node, tanques_todos: Array) -> void:
	if invertida:
		poner_mangueras_abajo(tanques_todos)
		return
	var anclajes: Array = []
	for mueble in m.muebles:
		if mueble.zona == datos.sala and mueble.datos.tipo == "anclaje":
			anclajes.append(mueble)
	var usados: Array = []
	var columnas := {}
	for t in tanques_todos:
		if not t.datos.tipo in ["tanque_ancho", "tanque_ancho_roto"]:
			var x: float = t.position.x
			if not columnas.has(x):
				columnas[x] = []
			columnas[x].append(t)
	var pendientes: Array = []
	for x in columnas:
		var col: Array = columnas[x]
		col.sort_custom(func(a, b): return a.position.y < b.position.y)
		for i in col.size():
			var ancla := anclaje_en(anclajes, x + [0.0, -64.0, 64.0][i % 3], usados)
			if ancla != null:
				usados.append(ancla)
				manguera_de_pared(m, ancla)
				mangueras.append([Vector2(x, col[i].position.y - 10.0), Vector2(ancla.position.x, col[i].position.y - 10.0), ancla.position])
	for t in tanques_todos:
		if t.datos.tipo in ["tanque_ancho", "tanque_ancho_roto"]:
			var libres: Array = anclajes.filter(func(a): return not a in usados)
			libres.sort_custom(func(a, b): return absf(a.position.x - t.position.x) < absf(b.position.x - t.position.x))
			if not libres.is_empty():
				usados.append(libres[0])
				manguera_de_pared(m, libres[0])
				mangueras.append([Vector2(t.position.x, t.position.y - 10.0), Vector2(libres[0].position.x, t.position.y - 10.0), libres[0].position])


# Las cristaleras de la pared de arriba de la sala con la puerta arriba (6 dic, el dueño): las mismas del pasillo de la torre
# (planta.gd, cristaleras_torre), dos a cada lado de la puerta, como las que hay entre la pared del pasillo y el ascensor. Apoyadas
# en el suelo, en el pie de la cara del muro (como los escaparates, mapa.gd poner_escaparates)
func poner_cristaleras(m: Node) -> void:
	var puerta := 0.0
	for salida in m.sitio.salidas:
		if salida.dir == "arriba":
			puerta = salida.en
	var variedad := ["cristalera-a", "cristalera-b", "cristalera-a", "cristalera-c"]   # no-tr (nombres de archivo)
	# la misma distancia entre la tubería de la izquierda, las dos cristaleras, la puerta, las otras dos y la tubería de la derecha
	var tubo_izq := 76.0
	var tubo_der: float = m.sitio.ancho - 76.0
	var hueco := (tubo_der - tubo_izq - 4.0 * Planta.CRISTALERA - PUERTA_ANCHO) / 6.0
	var k := 0
	for lado in [-1.0, 1.0]:
		for fuera in [false, true]:
			var medio: float = PUERTA_ANCHO / 2.0 + hueco + Planta.CRISTALERA / 2.0
			if fuera:
				medio += hueco + Planta.CRISTALERA
			var nodo := Node2D.new()
			nodo.position = Vector2(puerta + lado * medio, 64.0 + 1.0)   # (MURO de mapa.gd, 64)
			var dibujo := Sprite2D.new()
			dibujo.texture = load("res://assets/sprites/escaparate-%s.png" % variedad[k % variedad.size()])
			dibujo.centered = false
			dibujo.scale = Vector2(2, 2)
			var t := dibujo.texture.get_size()
			dibujo.position = Vector2(-t.x, -1.0 - t.y * 2)   # (el pie, 1 por encima del suelo: "pie" de las cristaleras de la torre)
			nodo.add_child(dibujo)
			m.cosas.add_child(nodo)
			k += 1


# Las mangueras de la sala con la puerta arriba (6 dic, el dueño): en vez de a la pared de arriba, bajan a la de abajo, donde no
# se ve ninguna conexión: el tubo se mete por debajo del tabique. Cada columna, como en la otra: el tanque de abajo va derecho
# y los de encima se desvían a un lado y a otro (los de abajo no los tapan). El tanque grande, derecho
func poner_mangueras_abajo(tanques_todos: Array) -> void:
	var fondo: float = mapa.sitio.alto - 62.0   # (justo donde empieza el tabique de abajo, pegada a él)
	var columnas := {}
	for t in tanques_todos:
		if not t.datos.tipo in ["tanque_ancho", "tanque_ancho_roto"]:
			var x: float = t.position.x
			if not columnas.has(x):
				columnas[x] = []
			columnas[x].append(t)
		else:
			mangueras.append([Vector2(t.position.x, t.position.y - 10.0), Vector2(t.position.x, t.position.y - 10.0), Vector2(t.position.x, fondo)])
	for x in columnas:
		var col: Array = columnas[x]
		col.sort_custom(func(a, b): return a.position.y > b.position.y)   # (de abajo arriba)
		for i in col.size():
			var lado: float = [0.0, -64.0, 64.0][i % 3]
			var y: float = col[i].position.y - 10.0
			mangueras.append([Vector2(x, y), Vector2(x + lado, y), Vector2(x + lado, fondo)])


# El mutágeno derramado alrededor de la base de un tanque que se ha roto (6 dic, el dueño: solo cuando se rompe el cristal): un charco
# grande como los de ácido, del morado del mutágeno y sin hacer daño (charco.gd, "mutageno"). Va debajo de los cables y las mangueras
func poner_charco(t: Node2D) -> void:
	var charco: Node2D = CHARCO.instantiate()
	charco.tipo = "mutageno"
	charco.position = t.position + Vector2(0, -8)
	mapa.cosas.add_child(charco)
	charco.z_index = -6   # (_ready lo pone en -1: aquí, por debajo de los cables, las mangueras y los muebles)
	charco.z_as_relative = false


# El tramo de manguera que pasa por delante del zócalo y del neón de la pared (que el suelo, por debajo, no alcanza), con los
# muebles y los personajes (ordenados por su pie, junto al del anclaje), para que la manguera llegue de verdad al conector
func manguera_de_pared(m: Node, ancla: Node2D) -> void:
	var tramo := Node2D.new()
	tramo.position = Vector2(0, ancla.position.y + 1.0)
	var x: float = ancla.position.x
	var arriba: float = -6.0 - float(Catalogo.MUEBLES["anclaje"].get("alzado", 0.0)) - 1.0   # (empieza dentro del conector, que acaba en su "alzado")
	tramo.draw.connect(func() -> void:
		tramo.draw_set_transform(Vector2(x - 9.0, arriba), 0.0, Vector2(2, 2))
		tramo.draw_texture_rect(TUBO, Rect2(0, 0, 9, 11), true)
		tramo.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE))
	tramo.z_index = 2   # (por encima del neón y el zócalo de la pared, que se pintan sobre lo que ordena por el pie)
	m.cosas.add_child(tramo)


func anclaje_en(anclajes: Array, x: float, usados: Array) -> Node2D:
	for a in anclajes:
		if absf(a.position.x - x) < 8.0 and not a in usados:
			return a
	return null


# Un tramo recto de manguera, horizontal o vertical, con el dibujo repetido (el dibujo mide 9 px de ancho y se pinta a escala 2)
func tubo(de: Vector2, a: Vector2) -> void:
	if absf(de.x - a.x) < 1.0:
		var arriba := minf(de.y, a.y)
		draw_set_transform(Vector2(de.x - 9.0, arriba), 0.0, Vector2(2, 2))
		draw_texture_rect(TUBO, Rect2(0, 0, 9, roundf(absf(de.y - a.y) / 2.0)), true)
	elif absf(de.y - a.y) < 1.0:
		var izq := minf(de.x, a.x)
		draw_set_transform(Vector2(izq, de.y - 9.0), PI / 2.0, Vector2(2, 2))
		draw_texture_rect(TUBO, Rect2(0, -roundf(absf(de.x - a.x) / 2.0), 9, roundf(absf(de.x - a.x) / 2.0)), true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw() -> void:
	for h in mangueras:
		if absf(h[0].x - h[1].x) > 1.0:
			tubo(h[0], h[1])
		tubo(h[1], h[2] if invertida else h[2] + Vector2(0, -6.0 - float(Catalogo.MUEBLES["anclaje"].get("alzado", 0.0))))   # (hasta el conector, que está subido sobre el zócalo; en la invertida, hasta el tabique)
		if absf(h[0].x - h[1].x) > 1.0:   # (la abrazadera del codo)
			draw_rect(Rect2(h[1] - Vector2(8, 8), Vector2(16, 16)), Color("#0d0b12"))
			draw_rect(Rect2(h[1] - Vector2(6, 6), Vector2(12, 12)), Color("#8a8a97"))
			draw_rect(Rect2(h[1] - Vector2(6, 6), Vector2(12, 4)), Color("#c9c9d4"))
	for c in cables:
		var viva: bool = not c.tanque.datos.tipo in ["tanque_roto", "tanque_ancho_roto"]
		draw_polyline(c.puntos, Color("#0d0b12"), 4.0)
		draw_polyline(c.puntos, Color("#2e2a3a"), 2.0)
		if viva:
			var brillo := 0.55 + 0.35 * sin(reloj * 2.5 + c.puntos[0].x * 0.01)
			draw_polyline(c.puntos, Color(0.64, 0.36, 1.0, brillo), 1.0)


func orden(t: Node2D) -> float:
	return t.position.y * 10000.0 + t.position.x   # (de arriba abajo y, en cada fila, de izquierda a derecha)


func _process(delta: float) -> void:
	reloj += delta
	if not datos.hecho:
		for n in get_tree().get_nodes_in_group("neon_torre"):
			n.fuerte = 1.5   # (la sirena, fuerte: se va a floja un momento después de que empiece la pelea)
	if not cables.is_empty():
		queue_redraw()


func _physics_process(delta: float) -> void:
	# ya han salido todos: si no queda ningún otro enemigo y el científico sigue en pie, deja de ser inmune (si no, la puerta,
	# que no se abre hasta que cae todo el mundo, se quedaría cerrada para siempre)
	if datos.hecho and vivo() and not cientifico.de_zombi:
		var otros := get_tree().get_nodes_in_group("zombis").filter(func(z): return z != cientifico and z.get("estado") != "muerto")
		sin_otros = sin_otros + delta if otros.is_empty() else 0.0
		if sin_otros > 2.0:
			cientifico.de_zombi = true
	if empezado or datos.hecho or cientifico == null:
		return
	var johnny := get_tree().get_first_node_in_group("jugador")
	if johnny and johnny.get_parent() == mapa.cosas:
		empezado = true
		if Guardado.cinematica_vista("especimenes"):
			ya_reventados()
		else:
			escena(johnny)


# Ya vista en otra sala: todo como queda al acabar la cinemática, sin parar a Johnny ni mover la cámara
func ya_reventados() -> void:
	for t in tanques:
		romper(t, false)
		sacar_engendro(t, RESPIRO)
	soltar_gigante(false, RESPIRO)
	datos.hecho = true
	cientifico.poner_modo("encogido")
	cientifico.decir(Idioma.t(AYUDA), AYUDA_DURA)


func escena(johnny: Node2D) -> void:
	johnny.escena = true
	johnny.escena_meta = Vector2.INF
	# la cámara se va hasta el científico (al entrar por abajo quedaría fuera de la pantalla), como en la presentación de los
	# jefes (Temblor.desplazamiento), y vuelve a Johnny al soltarle
	var hasta: Vector2 = ((cientifico.position + Vector2(0, 60) - johnny.position) / 2.0).round() * 2.0
	create_tween().tween_property(Temblor, "desplazamiento", hasta, CAMARA).set_trans(Tween.TRANS_SINE)
	await esperar(PRIMERO)
	if not vivo():
		soltar(johnny)
		return
	cientifico.poner_modo("hablar")
	for i in FRASES.size():
		if i == 1:
			cientifico.poner_modo("teclear")
			await esperar(TECLEA)
		if vivo():
			cientifico.decir(Idioma.t(FRASES[i]), DURA[i])
		await esperar(DURA[i] + PAUSA[i])
		if not vivo():
			soltar(johnny)
			return
	for i in tanques.size():
		var t: Node2D = tanques[i]
		romper(t)
		sacar_engendro(t, (tanques.size() - i) * CADA + 0.4)   # (aturdidos hasta que han salido todos)
		await esperar(CADA)
	soltar_gigante()
	datos.hecho = true
	if vivo():
		cientifico.poner_modo("encogido")
		cientifico.decir(Idioma.t(AYUDA), AYUDA_DURA)
		# a los durmientes les queda el trabajo: Johnny lo ve sin poder moverse
		var falta := ESPERA_MAX
		while vivo() and falta > 0.0:
			await get_tree().physics_frame
			if not is_inside_tree():
				return
			if not get_tree().paused:
				falta -= get_physics_process_delta_time()
		await esperar(MUERTO_SE_VE)
	soltar(johnny)


# De un tanque pequeño sale su engendro (7 dic, el dueño: de los pequeños, solo engendros), aturdido "aturdido" segundos
func sacar_engendro(t: Node2D, aturdido: float) -> void:
	var partida := get_tree().current_scene
	if partida == null or not partida.has_method("meter_zombi"):
		return
	var centro: Vector2 = mapa.sitio.ancho / 2.0 * Vector2.RIGHT + mapa.sitio.alto / 2.0 * Vector2.DOWN
	var donde: Vector2 = t.position + (centro - t.position).normalized() * SALE
	var z: Node2D = partida.meter_zombi("engendro", donde)
	z.zona = mapa.zona_en(z.position)
	z.dormido = false
	z.espabilando = aturdido
	z.mirar_hacia(centro - t.position)


# El tanque ancho de detrás del panel también revienta, a la vez, y de él sale el durmiente grande (no es de la horda
# normal: es un zombi suelto de zombi_gigante.gd). Sale aturdido un momento, como los demás
# ("estalla": con su ruido y sus cristales)
func soltar_gigante(estalla := true, aturdido := 0.8) -> void:
	var t := tanque_ancho
	if t == null or not is_instance_valid(t) or t.datos.tipo != "tanque_ancho":
		return
	var partida := get_tree().current_scene
	if partida == null or not partida.has_method("meter_zombi"):
		return
	t.datos.tipo = "tanque_ancho_roto"
	t.get_node("Sprite").texture = ANCHO_ROTO
	if t.has_node("Luz"):
		t.get_node("Luz").texture = ANCHO_ROTO_LUZ
	poner_charco(t)
	if estalla:
		Sonido.tocar("cristal")
		Cachos.lanzar(mapa.cosas, t.position + Vector2(0, -16), 14, {"hoja": CRISTALES, "color": MORADO, "efecto": "sangre-morada",
			"salpicones": 50, "mancha": 1.0})
	var centro: Vector2 = mapa.sitio.ancho / 2.0 * Vector2.RIGHT + mapa.sitio.alto / 2.0 * Vector2.DOWN
	var donde: Vector2 = t.position + (centro - t.position).normalized() * SALE
	var z: Node2D = partida.meter_zombi("gigante", donde)
	z.zona = mapa.zona_en(z.position)
	z.dormido = false
	z.espabilando = aturdido
	z.mirar_hacia(centro - t.position)


func soltar(johnny: Node2D) -> void:
	datos.hecho = true
	Guardado.apuntar_cinematica("especimenes")
	create_tween().tween_property(Temblor, "desplazamiento", Vector2.ZERO, CAMARA).set_trans(Tween.TRANS_SINE)
	if is_instance_valid(johnny):
		johnny.escena = false


func vivo() -> bool:
	return is_instance_valid(cientifico) and cientifico.estado != "muerto"


# Revienta el cristal: su dibujo pasa a roto (también en sus datos, para cuando se vuelva a la sala). "estalla": con su ruido y sus cristales
func romper(t: Node2D, estalla := true) -> void:
	t.datos.tipo = "tanque_roto"
	t.get_node("Sprite").texture = TANQUE_ROTO
	if t.has_node("Luz"):
		t.get_node("Luz").texture = TANQUE_ROTO_LUZ
	poner_charco(t)
	if not estalla:
		return
	Sonido.tocar("cristal")
	# los cristales y los salpicones de mutágeno, hacia todos los lados desde el tanque (como los cachos del explosivo, sin su explosión)
	Cachos.lanzar(mapa.cosas, t.position + Vector2(0, -16), 9, {"hoja": CRISTALES, "color": MORADO, "efecto": "sangre-morada",
		"salpicones": 34, "mancha": 1.0})


func esperar(s: float) -> void:
	await get_tree().create_timer(s, false).timeout
