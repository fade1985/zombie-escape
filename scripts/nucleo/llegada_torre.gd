# La primera llegada a Torre Velaria (6 dic, el dueño). Solo la primera vez (hasta superarla: "llegada_torre" en el
# guardado); después la torre empieza como los demás edificios, en la sala de mantenimiento de la Planta 14 y con la
# tarjeta de nivel 1 (partida.tiene_tarjeta). Dos partes:
#   1. La cinemática en la azotea (solo una vez: "llegada_azotea"; si Johnny muere en el evento, la siguiente vez se
#      empieza ya en la Planta 14). Es la azotea del centro comercial (Planta.azotea): el helicóptero de Velaria
#      (helicoptero.gd) se posa en el helipuerto, Johnny baja escoltado por dos élites y otras cuatro le esperan en media
#      luna («¡¡¡NO TE MUEVAS!!!»); todos van hacia la escalera de incendios y se funde a negro. Esc la salta.
#   2. El evento en el pasillo de la Planta 14: llegan por la escalera rodeándole («¡¡¡NI UNA TONTERÍA!!!»), suena la
#      alarma, las élites se ponen en posición y por la izquierda llega la horda de durmientes («¡¡¡DISPARAD!!!»). Al caer
#      la primera élite, salen despedidas a los pies de Johnny la llave de las esposas, la MP5 y el bate; al coger la
#      llave se suelta («¡¡¡POR FIN PUEDO MOVERME!!!») y ya lo maneja el jugador. Las élites solo disparan a los zombis
#      (elite.gd), pero Johnny puede matarlas; no dan nada (los durmientes, lo de siempre). Cuando no queda nadie, aparece
#      la tarjeta de nivel 1 (la llave de la planta: partida._al_coger_llave) y se apunta en el guardado. La alarma no
#      se apaga ya nunca (19 dic, el dueño).
# Johnny, mientras tanto, va solo ("escena" y "esposado" en johnny.gd). Lo monta partida.gd (llegada_torre).
extends Node

const ELITE := preload("res://escenas/personajes/tropa_elite.tscn")
const LLAVE := preload("res://assets/sprites/objeto-llave-puerta.png")
const BILLETE := preload("res://scripts/efectos/billete.gd")
# La horda: tres tandas de durmientes de la torre, que salen fuera de la pantalla por la izquierda. Desde el 22 dic
# (el dueño), los sujetos de pruebas (el mono naranja), los científicos, las secretarias y los directivos, uno de cada,
# en vez de los vecinos de los Apartamentos
const TANDAS := [7, 7, 7]
const TANDA_CADA := 2.5
const TIPOS := ["durmiente_sujeto", "durmiente_cientifico", "durmiente_secretaria", "durmiente_directivo"]
const FUERA := 700.0          # a cuánto de Johnny, por la izquierda, salen (fuera de la pantalla)
const ARMAS := ["mp5", "bate"]   # lo que suelta la primera élite que cae (de calidad Normal)
const MARCHA := 150.0         # lo deprisa que se va la fila hacia la escalera de incendios, en la azotea

var partida: Node
var elites: Array = []
var saltar := false           # han pulsado Esc en la cinemática
var en_cinematica := false
var liberado := false
var soltado := false          # ya ha caído la primera élite (y ha soltado la llave y las armas)
var tandas_hechas := 0
var acabado := false


# Lo primero, aún en negro: la azotea si la cinemática no se ha visto; si no, ya el pasillo de la Planta 14
func montar_inicio() -> void:
	partida.negro.modulate.a = 1.0
	ver_hud(false)
	partida.johnny.escena = true
	partida.johnny.esposado = true
	# sin skin: le han quitado todo; hasta que se ponga una en la taquilla de la sala de mantenimiento (6 dic, el dueño)
	Skins.poner("")
	partida.johnny.skin = ""
	partida.johnny.poner_sin_armas()   # (desarmado: ni la fregona, hasta quitarse las esposas)
	if not Guardado.cargar().get("llegada_azotea", false):
		await montar_azotea()
	else:
		await montar_pasillo()


# Todo seguido: la cinemática (si toca) y el evento
func jugar() -> void:
	if partida.planta.get("azotea", false):
		await cinematica()
		await montar_pasillo()
	await evento()


func ver_hud(si: bool) -> void:
	for ruta in ["Pantalla/HUD", "Pantalla/Minimapa"]:
		if partida.has_node(ruta):
			partida.get_node(ruta).visible = si
	partida.lugar.visible = si


# Espera "s" segundos, o menos si se salta la cinemática
func esperar(s: float) -> void:
	var t := 0.0
	while t < s and not (en_cinematica and saltar):
		await get_tree().process_frame
		t += get_process_delta_time()


func _unhandled_input(evento: InputEvent) -> void:
	if en_cinematica and evento.is_action_pressed("pausa"):
		get_viewport().set_input_as_handled()
		saltar = true


func nueva_elite(donde: Vector2, mira: Vector2) -> Node2D:
	var e: Node2D = ELITE.instantiate()
	e.position = donde
	e.mira = mira
	partida.mapa.cosas.add_child(e)
	elites.append(e)
	return e


# ── 1. La azotea ──

func montar_azotea() -> void:
	partida.planta_real = partida.planta
	var azotea: Dictionary = Planta.azotea(Planta.PLANTAS, "centro", "")
	azotea.sitios[0].limpio = true   # (sin jefe)
	partida.planta = azotea
	await partida.montar(0, 0, false)
	partida.lugar.visible = false


func cinematica() -> void:
	en_cinematica = true
	var johnny: Node2D = partida.johnny
	var aro: Vector2 = Planta.AZOTEA_ARO
	var puerta: Vector2 = johnny.position   # (montar lo ha puesto en la entrada de la escalera de incendios)
	var bajada := aro + Vector2(-12, 16)    # la puerta del helicóptero (la del logo), a ras de suelo
	var sitio_j := aro + Vector2(-12, 80)   # donde se para Johnny al bajar
	johnny.position = bajada
	johnny.visible = false
	johnny.direccion = "s"
	johnny.get_node("Camara").reset_smoothing()
	# las cuatro que esperan, en media luna entre Johnny y la escalera, mirándole
	var luna: Array = []
	for ang in [20.0, 65.0, 115.0, 160.0]:
		var p := sitio_j + Vector2.from_angle(deg_to_rad(ang)) * Vector2(170.0, 120.0)
		luna.append(nueva_elite(p, sitio_j - p))
	# el helicóptero llega y se posa
	var heli := Helicoptero.new()
	heli.destino = aro
	heli.aterrizar = true
	partida.mapa.cosas.add_child(heli)
	var fundido := create_tween().set_ignore_time_scale()
	fundido.tween_property(partida.negro, "modulate:a", 0.0, 0.8)
	var posado := [false]
	heli.posado.connect(func(): posado[0] = true)
	while not posado[0] and not saltar:
		await get_tree().process_frame
	heli.z_index = 0   # (ya en el suelo: Johnny y las élites que bajan se ven por delante)
	await esperar(0.7)
	# bajan las dos de la escolta y Johnny entre ellas
	var escolta: Array = []
	for lado in [-1.0, 1.0]:
		var e := nueva_elite(bajada, Vector2.DOWN)
		e.meta = sitio_j + Vector2(46.0 * lado, 6)
		escolta.append(e)
	await esperar(0.35)
	johnny.visible = true
	johnny.escena_meta = sitio_j
	await esperar(1.3)
	johnny.direccion = "se"
	luna[1].decir(Idioma.t("¡¡¡NO TE MUEVAS!!!"))
	await esperar(2.0)
	luna[2].decir(Idioma.t("¡¡¡HAZ LO QUE TE DIGAMOS!!!"))
	await esperar(2.2)
	# todos hacia la escalera de incendios, en fila (Johnny en medio de su escolta). La puerta está a la altura del aire
	# acondicionado de abajo a la derecha (Planta.AZOTEA_APARATOS): se pasa por encima de él y se baja por el hueco que
	# queda entre él y la barandilla, para que nadie lo atraviese (6 dic, el dueño)
	var por_encima := 540.0                  # (el dibujo del aparato empieza en ~586: los pies, por encima)
	var hueco := (1150.0 + 64.0 + Planta.AZOTEA_COLS * Planta.CASILLA - Planta.MURO) / 2.0   # entre el aparato y la barandilla
	var ruta := [Vector2(1000, por_encima), Vector2(hueco, por_encima), Vector2(hueco, puerta.y),
		Vector2(puerta.x + 40.0, puerta.y)]
	var fila: Array = [luna[0], escolta[1], johnny, escolta[0], luna[1], luna[2], luna[3]]
	for i in fila.size():
		if fila[i] == johnny:
			johnny.escena_rapidez = MARCHA
		else:
			fila[i].rapidez = MARCHA
		recorrer(fila[i], ruta, i * 0.4)
	# en cuanto la primera llega a la puerta, a oscuras y a la planta de abajo, mientras los demás siguen andando (6 dic,
	# el dueño: esperando en la puerta, parados o andando sin moverse, quedaba mal)
	while fila[0].position.y < puerta.y - 3.0 and not saltar:   # (ha bajado por el hueco: ya está en la puerta)
		await get_tree().process_frame
	en_cinematica = false
	Guardado.cambiar(func(g): g.llegada_azotea = true)
	await create_tween().set_ignore_time_scale().tween_property(partida.negro, "modulate:a", 1.0, 0.5).finished


# Que una élite (o Johnny) ande por esos puntos, uno tras otro, empezando al cabo de "retraso" segundos
func recorrer(quien: Node2D, puntos: Array, retraso: float) -> void:
	await esperar(retraso)
	for p in puntos:
		if not is_instance_valid(quien):
			return
		if quien == partida.johnny:
			quien.escena_meta = p
		else:
			quien.meta = p
		while is_instance_valid(quien) and quien.position.distance_to(p) > 3.0 and not saltar:
			await get_tree().process_frame


# ── 2. La Planta 14 ──

# El pasillo de la Planta 14, en negro: sin los durmientes del pasillo, con las alarmas apagadas, y Johnny rodeado de
# las seis élites delante de la escalera de incendios (la de la derecha)
func montar_pasillo() -> void:
	for e in elites:
		if is_instance_valid(e):
			e.queue_free()
	elites.clear()
	if partida.planta_real:
		partida.planta = partida.planta_real
		partida.planta_real = {}
		partida.mapas.erase(0)   # (el mapa de la azotea no se guarda: se tira al montar el pasillo)
	partida.planta.sitios[0].zombis = []
	partida.johnny.escena_meta = Vector2.INF   # (lo que le quedara por andar en la azotea)
	await partida.montar(0, partida.puerta_de_tipo("escaleras"), false)
	partida.lugar.visible = false
	var johnny: Node2D = partida.johnny
	johnny.visible = true
	# (un poco a la izquierda de la escalera de incendios, la de la pared de la derecha: que quepan las élites)
	johnny.position = libre(johnny.position + Vector2(-120, 0))
	johnny.direccion = "o"
	johnny.get_node("Camara").reset_smoothing()
	alarma(false)
	for p in [Vector2(-75, -45), Vector2(-75, 45), Vector2(0, -70), Vector2(0, 70), Vector2(70, -45), Vector2(70, 45)]:
		nueva_elite(libre(johnny.position + p), -p)


# El suelo andable más cercano a "p" (si cae en una pared o fuera del pasillo)
func libre(p: Vector2) -> Vector2:
	if partida.mapa.zona_en(p) >= 0:
		return p
	var suelo: Vector2 = partida.mapa.suelo_cerca(p)
	return p if suelo == Vector2.INF else suelo


# Enciende (o apaga) las alarmas rojas del pasillo (neon_torre.gd)
func alarma(si: bool) -> void:
	for n in partida.mapa.cosas.get_children():
		if "alarmas" in n:
			n.alarma = si
			n.tiempo = 0.0                       # (la luz y la sirena empiezan a la vez)
			n.fuerte = 5.0 if si else 0.0        # (al saltar suena fuerte, y después, más floja)


func evento() -> void:
	var johnny: Node2D = partida.johnny
	await create_tween().set_ignore_time_scale().tween_property(partida.negro, "modulate:a", 0.0, 0.8).finished
	await esperar(0.6)
	elites[0].decir(Idioma.t("¡¡¡NI UNA TONTERÍA!!!"))   # (una de las de la izquierda: la frase cabe en la pantalla)
	await esperar(2.4)
	# ¡la alarma! Las élites se ponen en dos filas por delante de Johnny, mirando a la izquierda
	alarma(true)
	var j: Vector2 = johnny.position
	# (bien adelantadas, a por la horda: 6 dic, el dueño)
	var puestos := [Vector2(-330, -78), Vector2(-330, -26), Vector2(-330, 26), Vector2(-330, 78), Vector2(-270, -52),
		Vector2(-270, 52)]
	for i in elites.size():
		elites[i].meta = libre(j + puestos[i])
		elites[i].mira = Vector2.LEFT
		elites[i].rapidez = 200.0
	await esperar(1.6)
	# la horda, por la izquierda
	soltar_tanda()
	await esperar(1.4)
	elites[0].decir(Idioma.t("¡¡¡DISPARAD!!!"))
	for e in elites:
		e.modo = "combate"
	for i in range(1, TANDAS.size()):
		await esperar(TANDA_CADA)
		soltar_tanda()


func soltar_tanda() -> void:
	var johnny: Node2D = partida.johnny
	var mapa: Node = partida.mapa
	for i in TANDAS[tandas_hechas]:
		var x := maxf(Planta.MURO + 40.0, johnny.position.x - FUERA - randf_range(0.0, 160.0))
		var donde: Vector2 = mapa.punto_libre_en_x(x)
		if donde == Vector2.INF:
			continue
		var z: Node2D = partida.meter_zombi(TIPOS[i % TIPOS.size()], donde)
		z.zona = mapa.zona_en(donde)
		z.dormido = false
		z.set_meta("sin_municion", true)   # (sueltan su mutágeno y billetes, pero munición no: partida.gd, al caer)
	tandas_hechas += 1


func _physics_process(_delta: float) -> void:
	if partida == null or partida.mapa == null or elites.is_empty() or acabado:
		return
	# la primera élite que cae suelta la llave de las esposas, la MP5 y el bate, que salen despedidos a los pies de Johnny
	if not soltado:
		for e in elites:
			if is_instance_valid(e) and e.estado == "muerto":
				soltado = true
				soltar_cosas(e.global_position)
				break
	# se acaba cuando ya no queda nadie en pie: ni élites ni durmientes (y ya han salido todas las tandas)
	if liberado and tandas_hechas >= TANDAS.size() and get_tree().get_nodes_in_group("zombis").is_empty():
		acabar()


func soltar_cosas(desde: Vector2) -> void:
	var johnny: Node2D = partida.johnny
	var pies: Vector2 = johnny.position + Vector2(0, 18)
	var llave := lanzar(LLAVE, desde, pies + Vector2(0, 10), 1.2)
	llave.cogido.connect(liberar)
	for i in ARMAS.size():
		var id: String = ARMAS[i]
		var cosa := lanzar(Objetos.textura(Objetos.icono(id)), desde, pies + Vector2(-60.0 if i == 0 else 60.0, 24), 1.0)
		cosa.puede = func() -> bool: return liberado
		cosa.cogido.connect(func():
			# (la MP5, solo con lo que trae en el cargador, sin la reserva de las armas nuevas: cuando se acaba, a batazos;
			# 6 dic, el dueño)
			var tipo := Armas.municion(id)
			var tenia: int = partida.johnny.municion.get(tipo, 0)
			partida.llevar_arma(id, 0, true, true)
			if tipo != "":
				if tenia > 0:
					partida.johnny.municion[tipo] = tenia
				else:
					partida.johnny.municion.erase(tipo)
			Sonido.tocar("compra")
			partida.numero(cosa.position, Armas.nombre(id, 0), Tema.TINTA))


# Una cosa que sale despedida de "desde" y frena en "hasta" (billete.gd: la velocidad se le va como e^-5t, así que
# recorre lo que vale su velocidad entre 5)
func lanzar(icono: Texture2D, desde: Vector2, hasta: Vector2, tamano: float) -> Node2D:
	var cosa := BILLETE.new()
	cosa.johnny = partida.johnny
	cosa.icono = icono
	cosa.tamano = tamano
	cosa.position = desde
	cosa.salida = (hasta - desde) * 5.0
	partida.mapa.cosas.add_child(cosa)
	return cosa


# Johnny coge la llave: se quita las esposas y ya es del jugador
func liberar() -> void:
	if liberado:
		return
	liberado = true
	var johnny: Node2D = partida.johnny
	johnny.esposado = false
	johnny.escena = false
	johnny.escena_meta = Vector2.INF
	johnny.volver_a_su_hoja()   # (ya con su arma en la mano)
	Sonido.tocar("clonc")
	partida.gran_aviso(Idioma.t("¡¡¡POR FIN PUEDO MOVERME!!!"), Tema.AMARILLO, 110.0, 2.2)
	ver_hud(true)
	await get_tree().create_timer(1.6, false).timeout
	partida.tutorial("llegada")


# No queda nadie: la tarjeta de nivel 1 aparece donde está Johnny, y queda apuntado que la llegada ya está hecha
func acabar() -> void:
	acabado = true
	var johnny: Node2D = partida.johnny
	await get_tree().create_timer(0.8, false).timeout
	# (19 dic, el dueño: la alarma ya no se apaga: sigue, con su luz roja y su sirena, en toda la Planta 14)
	var donde: Vector2 = partida.mapa.suelo_cerca(johnny.position + Vector2(60, 0))
	if donde == Vector2.INF:
		donde = johnny.position
	partida.planta.llave = {"sitio": partida.aqui, "pos": donde}
	partida.mapa.poner_llave(donde)
	Guardado.cambiar(func(g): g.llegada_torre = true)
	if partida.guarda_partida:
		PartidaGuardada.apuntar(partida, 1)   # (desde aquí, como una partida más: se puede continuar)
