# La rata topo obrera del animalario de Torre Velaria (20 dic, lo pensó el dueño): una rata topo desnuda del tamaño de un perro,
# mutada (la piel verde de los durmientes y las venas moradas del mutágeno). Ataca por debajo del suelo:
#   "meterse"    cava y se hunde. Hasta que tiene medio cuerpo dentro se le puede pegar, y un golpe se lo corta
#   "bajo"       va por debajo del suelo hacia los pies de Johnny, algo más despacio de lo que él corre: se ve la tierra
#                levantada. No se le puede hacer nada. Pasa por debajo de los muebles, pero no de las paredes ni de las puertas
#   "temblor"    ha llegado: se para y el suelo tiembla, con el círculo de aviso. Es el momento de apartarse
#   "salir"      sale mordiendo
#   "olisquear"  fuera, oliendo el aire un par de segundos: es cuando hay que darle
# Nunca atacan más de dos (turnos) a la vez: las demás corretean alrededor de Johnny esperando. La tierra: efectos/tierra_topo.gd.
# El dibujo: assets/sources/rata-topo-gpt (tools/rata_topo_limpiar.py y tools/hoja_112.py).
extends Zombi

# (sus números van en variables, y no en "const", porque la reina los cambia: zombi_reina.gd)
var turnos := 2
var ataca := 320.0         # a qué distancia de Johnny se mete en el suelo
var ronda := 170.0         # y a cuál le ronda mientras espera
var rapidez_bajo := 185.0  # por debajo del suelo (Johnny corre a 210)
var bajo_max := 4.5        # segundos como mucho bajo tierra: si no le pilla, sale donde esté
var aviso := 0.6           # lo que tiembla el suelo antes de salir
var mordisco := 46.0       # hasta dónde muerde al salir
var olisquea := 2.4        # lo que se queda fuera oliendo el aire
var espera_entre := [0.7, 1.8]   # y lo que tarda en poder volver a meterse
var dentro := 0.55         # en qué punto de meterse ya no se le puede dar
var fuera := 0.22          # y en cuál de salir muerde (su hoja: "impacto")
var surco := 24.0          # cada cuánto deja un trozo de surco
var grande := 1.0          # su agujero y su tierra (la reina, el doble)
# Dónde queda el suelo en sus dibujos de meterse y salir, según hacia dónde mira (en píxeles, desde el 0 del dibujo)
var suelo_dibujo := {"s": 3, "se": 4, "so": 4, "e": 0, "o": 0, "ne": -1, "no": -1, "n": -4}
const INTOCABLE := -9999.0   # su radio bajo tierra: ni los golpes, ni las balas, ni las explosiones, ni el apuntado le alcanzan
const PROPIOS := ["meterse", "bajo", "temblor", "salir", "olisquear"]

var bajo_tierra := false
var radio_suyo := 16.0
var t := 0.0               # lo que lleva en el estado de ahora
var espera := 0.0          # lo que le falta para poder meterse
var mordido := false
var lado := 1.0            # hacia dónde ronda a Johnny
var desvio := Vector2.ZERO # no van todas al mismo punto
var avanzado := 0.0
var agujero: TierraTopo = null
var delante: Node2D        # el borde de delante del agujero, que le tapa los pies
var bulto: Node2D          # la tierra levantada mientras va por debajo


func _ready() -> void:
	super()
	radio_suyo = radio
	espera = randf_range(0.2, 1.2)
	lado = [-1.0, 1.0].pick_random()
	delante = Node2D.new()
	delante.draw.connect(func():
		if is_instance_valid(agujero):
			TierraTopo.pintar(delante, agujero.fase(), 4, Vector2.ZERO, grande))
	delante.visible = false
	add_child(delante)
	bulto = Node2D.new()
	bulto.z_index = -1   # por debajo de los muebles y de la gente
	bulto.draw.connect(func(): TierraTopo.pintar(bulto, int(tiempo * 12.0) % 4, 0, Vector2.ZERO, grande))
	bulto.visible = false
	add_child(bulto)


# Cuántas están atacando ahora (también las que tiemblan o salen)
func atacando() -> int:
	return get_tree().get_nodes_in_group("zombis").filter(func(z):
		return z.get_script() == get_script() and z.estado in ["meterse", "bajo", "temblor", "salir"]).size()


func andar(delta: float, johnny: Node2D) -> void:
	if diana:
		quedarse(delta, johnny)
		return
	espera -= delta * ritmo
	var d := distancia_a(johnny)
	if espera <= 0.0 and d < ataca and libre_hasta(johnny.global_position) and atacando() < turnos:
		empezar("meterse")
		mirar_hacia(johnny.global_position - global_position)
		poner_animacion("meterse", true)
		desvio = Vector2.from_angle(randf() * TAU) * randf_range(0.0, 18.0)
		return
	# mientras espera, le ronda: corre alrededor de él sin acercarse más de la cuenta
	var meta := johnny.global_position
	if d < ronda * 1.4:
		if trabado > 0.3:
			lado = -lado
		var desde := johnny.global_position.direction_to(global_position)
		meta = johnny.global_position + desde.rotated(lado * 0.7) * ronda
	ir_hacia(delta, camino_hacia(meta), velocidad)


func empezar(nuevo: String) -> void:
	estado = nuevo
	t = 0.0


func estado_propio(delta: float, johnny: Node2D) -> void:
	t += delta
	match estado:
		"meterse":
			pedir_velocidad(Vector2.ZERO)
			var k := avance_animacion()
			if k > 0.2 and not is_instance_valid(agujero):
				abrir_agujero()
			if k > 0.2:
				escarbar(delta, 26.0)
			if k >= dentro and not bajo_tierra:
				esconderse()
			if k >= 0.99:
				empezar("bajo")
				avanzado = 0.0
				ver_cuerpo(false)
				agujero = null   # (el agujero se queda ahí, cerrándose solo)
		"bajo":
			ir_por_debajo(delta, johnny)
		"temblor":
			bulto.position = Vector2(randi_range(-1, 1), sprite.position.y / 2.0 + randi_range(-1, 1)) * 2.0
			bulto.queue_redraw()
			escarbar(delta, 34.0)
			Aviso.abanico(self, Vector2(0, 6) * grande, 0.0, PI, mordisco, clampf(t / aviso, 0.0, 1.0), tiempo)
			if t >= aviso:
				asomar(johnny)
		"salir":
			pedir_velocidad(Vector2.ZERO)
			var k := avance_animacion()
			if not mordido and k >= fuera:
				mordido = true
				if johnny and global_position.distance_to(johnny.global_position) < mordisco:
					Sonido.tocar("mordisco")
					dar_zarpazo(johnny)
		"olisquear":
			pedir_velocidad(Vector2.ZERO)
			if t >= olisquea / ritmo:
				espera = randf_range(espera_entre[0], espera_entre[1])
				estado = "andar"


# Por debajo del suelo: derecha hacia Johnny si no hay pared en medio; si la hay, por donde iría andando
func ir_por_debajo(delta: float, johnny: Node2D) -> void:
	velocity = Vector2.ZERO
	var meta := global_position
	if johnny and johnny.vivo:
		meta = johnny.global_position + desvio
	var llega := global_position.distance_to(meta) < 10.0
	if llega or t > bajo_max:
		# no sale debajo de un mueble: al suelo libre más cercano
		var mapa := get_tree().get_first_node_in_group("mapa")
		var sitio: Vector2 = mapa.suelo_cerca(global_position) if mapa else global_position
		if sitio == Vector2.INF or sitio.distance_to(global_position) < 6.0 or t > bajo_max + 2.0:
			if sitio != Vector2.INF:
				global_position = sitio
			empezar("temblor")
			Sonido.tocar("cavar")
			return
		meta = sitio
	var hacia := global_position.direction_to(meta) if libre_hasta(meta) else camino_hacia(meta)
	var paso := minf(rapidez_bajo * delta, global_position.distance_to(meta))
	var mapa_ := get_tree().get_first_node_in_group("mapa")
	if mapa_ == null or mapa_.zona_en(global_position + hacia * paso) >= 0:   # (nunca dentro de un muro)
		global_position += hacia * paso
	mirar_hacia(hacia)
	avanzado += paso
	if avanzado >= surco:
		avanzado -= surco
		TierraTopo.poner(get_parent(), "surco", position + Vector2(randf_range(-3, 3), sprite.position.y), grande)
		Sonido.tocar("cavar")
	bulto.position = Vector2(0, sprite.position.y)
	bulto.queue_redraw()
	escarbar(delta, 16.0)


# Sale mordiendo, mirando a Johnny
func asomar(johnny: Node2D) -> void:
	if johnny:
		mirar_hacia(johnny.global_position - global_position)
	empezar("salir")
	mordido = false
	abrir_agujero()
	agujero.t = TierraTopo.ABRE * 0.5   # (se abre de golpe)
	salir_a_la_luz()
	poner_animacion("salir", true)
	Sonido.tocar("cavar")
	for i in roundi(14 * grande * grande):
		Particulas.volar(self, global_position + Vector2(randf_range(-16, 16), 8) * grande, 4.0, Vector2.from_angle(randf() * TAU) * randf_range(30, 110) * grande,
			randf_range(90, 190), terron(), [2.0, 4.0].pick_random(), null, Color.TRANSPARENT, Vector2.ZERO, false)


func abrir_agujero() -> void:
	agujero = TierraTopo.poner(get_parent(), "agujero", position + Vector2(0, sprite.position.y + suelo_dibujo[direccion] * 2.0 - 4.0 * grande), grande)
	delante.position = agujero.position - position
	Sonido.tocar("cavar")


# Los terrones que saltan mientras cava ("n" por segundo)
func escarbar(delta: float, n: float) -> void:
	if randf() < n * grande * delta:
		Particulas.volar(self, global_position + Vector2(randf_range(-18, 18), 8) * grande, 6.0, Vector2(randf_range(-60, 60), randf_range(-30, 30)),
			randf_range(50, 110), terron(), [2.0, 4.0].pick_random(), null, Color.TRANSPARENT, Vector2.ZERO, false)


func terron() -> Color:
	return [Color("#4e3728"), Color("#684c36"), Color("#826246"), Color("#80858f")].pick_random()


func libre_hasta(donde: Vector2) -> bool:
	var mapa := get_tree().get_first_node_in_group("mapa")
	return mapa == null or mapa.muro_entre(global_position, donde).is_empty()


# ── Bajo tierra no existe para nadie: ni choca, ni se le da, ni arde (la tierra le apaga el fuego y le quita el ácido) ──

func esconderse() -> void:
	bajo_tierra = true
	radio = INTOCABLE
	$Choque.set_deferred("disabled", true)
	agente.avoidance_enabled = false
	arder_t = 0.0
	estados.clear()
	pisando.clear()
	helor = 0.0
	if has_node("herida_acido"):
		get_node("herida_acido").queue_free()


func salir_a_la_luz() -> void:
	bajo_tierra = false
	radio = radio_suyo
	$Choque.set_deferred("disabled", false)
	agente.avoidance_enabled = true
	ver_cuerpo(true)


func ver_cuerpo(si: bool) -> void:
	sprite.visible = si
	$Sombra.visible = si
	bulto.visible = not si


func _physics_process(delta: float) -> void:
	if bajo_tierra:
		aturdido = 0.0
		liado = 0.0
		if estado == "andar":   # (por si algo le ha cortado el ataque: fuera)
			salir_a_la_luz()
	super(delta)
	if estado != "muerto":
		delante.visible = is_instance_valid(agujero) and (estado == "meterse" or estado == "salir" and avance_animacion() < 0.5)
		if delante.visible:
			delante.queue_redraw()
		elif not estado in PROPIOS:
			agujero = null


func recibir_golpe(cantidad: int, fuerza: Vector2) -> void:
	if bajo_tierra:
		return
	if estado == "salir" or estado == "meterse":
		fuerza *= 0.2   # (con medio cuerpo en el agujero, no le mueven)
	super(cantidad, fuerza)


func herir(cantidad: float, color := Color.WHITE) -> void:
	if not bajo_tierra:
		super(cantidad, color)


func pisar(estados_charco: Dictionary) -> void:
	if not bajo_tierra:
		super(estados_charco)


func prender(dano_lanzar := 1.0) -> void:
	if not bajo_tierra:
		super(dano_lanzar)


func enfriar(cuanto: float, segundos: float) -> void:
	if not bajo_tierra:
		super(cuanto, segundos)


func congelar(segundos: float) -> void:
	if not bajo_tierra:
		super(segundos)


func gasear(dormir: float) -> void:
	if not bajo_tierra:
		super(dormir)


# Un golpe le corta lo que hacía, menos el mordisco con el que sale
func encogerse() -> void:
	if estado == "salir" and not mordido:
		return
	if estado in PROPIOS:
		espera = maxf(espera, randf_range(espera_entre[0], espera_entre[1]))
	super()


func morir() -> void:
	delante.visible = false
	bulto.visible = false
	super()


func _al_acabar_animacion() -> void:
	if estado == "salir":
		empezar("olisquear")
		poner_animacion("olisquear", true)
		return
	super()
