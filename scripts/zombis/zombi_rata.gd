# La rata topo obrera del animalario de Torre Velaria (20 dic, lo pensó el dueño): una rata topo desnuda del tamaño de un perro,
# mutada (la piel verde de los durmientes y las venas moradas del mutágeno). Ataca por debajo del suelo:
#   "meterse"    cava y se hunde. Hasta que tiene medio cuerpo dentro se le puede pegar, y un golpe se lo corta
#   "bajo"       va por debajo del suelo hacia los pies de Johnny, algo más despacio de lo que él corre: se ve la tierra
#                levantada. No se le puede hacer nada. Pasa por debajo de los muebles, de los tabiques y de las puertas cerradas
#   "temblor"    ha llegado: se para y el suelo tiembla y el montón de tierra crece y se pone rojo (efectos/suelo_topo.gd). Es el momento de apartarse
#   "salir"      sale mordiendo
#   "olisquear"  fuera, oliendo el aire un par de segundos: es cuando hay que darle
# Nunca atacan más de "turnos" a la vez: las demás corretean alrededor de Johnny esperando. La tierra: efectos/tierra_topo.gd.
# (20 dic, el dueño: que agobien) Dormidas, se despiertan como todos: si Johnny entra en su habitación o si dispara. Despiertas, le
# siguen esté donde esté: si es en otra habitación, van a por él por debajo de los tabiques ("viaje"): no gastan turno y, al llegar a
# su sala, atacan si hay turno o salen cerca de él. Las saca peligros/terrario_reina.gd (brotar).
# El dibujo: assets/sources/rata-topo-gpt (tools/rata_topo_limpiar.py y tools/hoja_112.py).
extends Zombi

# (sus números van en variables, y no en "const", porque la reina los cambia: zombi_reina.gd)
var turnos := 4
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
var remueve := true        # avisa haciendo crecer el montón de tierra (la reina, de momento, con el círculo de los jefes)
# Dónde queda el suelo en sus dibujos de meterse y salir, según hacia dónde mira (en píxeles, desde el 0 del dibujo)
var suelo_dibujo := {"s": 3, "se": 4, "so": 4, "e": 0, "o": 0, "ne": -1, "no": -1, "n": -4}
const ESPABILA := [0.4, 2.2]   # lo que tarda en ponerse en marcha al despertar (no salen todas a la vez)
const VIAJE_MAX := 12.0      # segundos como mucho yendo de una habitación a otra
const VIAJE_CORRE := 1.35    # y lo que corre de más hasta llegar a la suya
const SALE_CERCA := 135.0    # al llegar sin turno, a qué distancia de él sale
const INTOCABLE := -9999.0   # su radio bajo tierra: ni los golpes, ni las balas, ni las explosiones, ni el apuntado le alcanzan
const PROPIOS := ["meterse", "bajo", "temblor", "salir", "olisquear"]

var bajo_tierra := false
var radio_suyo := 16.0
var t := 0.0               # lo que lleva en el estado de ahora
var espera := 0.0          # lo que le falta para poder meterse
var mordido := false
var viaje := false         # va de una habitación a otra por debajo de los tabiques
var sale_por := Vector2.INF   # y por dónde va a salir
var buen_sitio := Vector2.INF   # el último en el que no estaba dentro de una pared (no_salirse)
var lado := 1.0            # hacia dónde ronda a Johnny
var desvio := Vector2.ZERO # no van todas al mismo punto
var avanzado := 0.0
var agujero: TierraTopo = null
var delante: Node2D        # el borde de delante del agujero, que le tapa los pies
var removida: SueloTopo = null
var brasa: Node2D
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
	bulto.draw.connect(func(): if se_nota(): TierraTopo.pintar(bulto, int(tiempo * 12.0) % 4, 0, Vector2.ZERO, grande))
	bulto.visible = false
	add_child(bulto)
	brasa = Node2D.new()   # (el bulto al rojo, encima, sin que le afecte la penumbra: suelo_topo.gd)
	brasa.material = Recorte.material("brilla")
	brasa.modulate = Color(SueloTopo.ROJO, 0.0)
	brasa.draw.connect(func(): if se_nota(): TierraTopo.pintar(brasa, int(tiempo * 12.0) % 4, 0, Vector2.ZERO, grande))
	bulto.add_child(brasa)


# Cuántas están atacando ahora (también las que tiemblan o salen)
func atacando() -> int:
	return get_tree().get_nodes_in_group("zombis").filter(func(z):
		return z.get_script() == get_script() and not z.viaje and z.estado in ["meterse", "bajo", "temblor", "salir"]).size()


func andar(delta: float, johnny: Node2D) -> void:
	if diana:
		quedarse(delta, johnny)
		return
	if johnny.get("escena"):   # (la cinemática de la reina: hasta que Johnny se pueda mover)
		pedir_velocidad(Vector2.ZERO)
		poner_animacion("reposo")
		return
	espera -= delta * ritmo
	var d := distancia_a(johnny)
	var separados := not libre_hasta(johnny.global_position)
	if espera <= 0.0 and (separados or d < ataca and atacando() < turnos):
		viaje = separados
		sale_por = Vector2.INF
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
			if k > 0.2 and not is_instance_valid(agujero) and se_nota():   # (en una habitación sin ver, ni agujero ni terrones)
				abrir_agujero()
			if k > 0.2 and se_nota():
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
			bulto.visible = true
			var k := clampf(t / aviso, 0.0, 1.0)
			var tiembla := 2 if remueve and k > 0.5 else 1   # (sube y tiembla cada vez más)
			bulto.position = Vector2(randi_range(-tiembla, tiembla), sprite.position.y / 2.0 + randi_range(-1, 1) - (roundi(k * 3.0) if remueve else 0)) * 2.0
			if remueve:   # (al final se pone rojo, como la tierra de alrededor)
				brasa.modulate.a = SueloTopo.rojo(k)
				brasa.queue_redraw()
			bulto.queue_redraw()
			escarbar(delta, 34.0 + (60.0 * k if remueve else 0.0))
			if remueve and not is_instance_valid(removida) and se_nota():
				removida = SueloTopo.poner(get_parent(), position + Vector2(0, 6) * grande, mordisco, aviso - t)
			# (el círculo, sin pintar, sigue ahí para el bot: es como ve los avisos)
			Aviso.abanico(self, Vector2(0, 6) * grande, 0.0, PI, mordisco, k, tiempo).oculto = remueve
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
			if t >= olisquea * (0.5 if viaje else 1.0) / ritmo:
				viaje = false
				espera = randf_range(espera_entre[0], espera_entre[1])
				estado = "andar"


# Por debajo del suelo, derecha hacia Johnny, también por debajo de los tabiques
func ir_por_debajo(delta: float, johnny: Node2D) -> void:
	velocity = Vector2.ZERO
	var meta := global_position
	if johnny and johnny.vivo:
		meta = johnny.global_position + desvio
	var rapidez := rapidez_bajo
	if viaje and johnny and johnny.vivo:
		if not en_su_sala(johnny):
			sale_por = Vector2.INF
			rapidez *= VIAJE_CORRE
		elif distancia_a(johnny) < ataca and atacando() < turnos:
			viaje = false   # (hay turno: sigue derecha a morderle)
			t = 0.0
		else:
			if sale_por == Vector2.INF or sale_por.distance_to(johnny.global_position) > SALE_CERCA * 2.0:
				sale_por = hueco_cerca(johnny)
			meta = sale_por
	var tope := VIAJE_MAX if viaje else bajo_max
	var mapa := get_tree().get_first_node_in_group("mapa")
	var llega := global_position.distance_to(meta) < 10.0
	if llega or t > tope:
		# no sale debajo de un mueble ni de una pared: al suelo libre más cercano
		var sitio: Vector2 = mapa.suelo_cerca(global_position) if mapa else global_position
		if sitio == Vector2.INF or sitio.distance_to(global_position) < 6.0 or t > tope + 2.0:
			if sitio != Vector2.INF:
				global_position = sitio
			empezar("temblor")
			Sonido.tocar("cavar")
			return
		meta = sitio
	var hacia := global_position.direction_to(meta)
	var paso := minf(rapidez * delta, global_position.distance_to(meta))
	global_position += hacia * paso
	mirar_hacia(hacia)
	avanzado += paso
	bulto.position = Vector2(0, sprite.position.y)
	bulto.queue_redraw()
	if avanzado >= surco:
		avanzado -= surco
		if se_nota():
			TierraTopo.poner(get_parent(), "surco", position + Vector2(randf_range(-3, 3), sprite.position.y), grande)
		if johnny and distancia_a(johnny) < 450.0:
			Sonido.tocar("cavar")
	if se_nota():
		escarbar(delta, 16.0)


# ¿Se ve la tierra que levanta? (Ni debajo de una pared ni en una habitación que Johnny aún no ha visto)
func se_nota() -> bool:
	var mapa := get_tree().get_first_node_in_group("mapa")
	return mapa == null or mapa.zona_en(global_position) >= 0 and not mapa.oculto(global_position)


# ¿Ha salido ya de debajo del tabique y está en la misma sala que él?
func en_su_sala(johnny: Node2D) -> bool:
	var mapa := get_tree().get_first_node_in_group("mapa")
	return (mapa == null or mapa.zona_en(global_position) >= 0) and libre_hasta(johnny.global_position)


# Un sitio libre de su sala a unos pasos de él, para salir sin turno de ataque. Si no hay ninguno, donde está ella
func hueco_cerca(johnny: Node2D) -> Vector2:
	var mapa := get_tree().get_first_node_in_group("mapa")
	if mapa == null:
		return global_position
	var desde := johnny.global_position.direction_to(global_position).angle()
	for i in 10:
		var p: Vector2 = johnny.global_position + Vector2.from_angle(desde + randf_range(-0.3, 0.3) * (i + 1)) * SALE_CERCA
		var suelo: Vector2 = mapa.suelo_cerca(p)
		if suelo != Vector2.INF and suelo.distance_to(p) < 24.0 and mapa.muro_entre(suelo, johnny.global_position).is_empty():
			return suelo
	return global_position


# Recién puesta, sale de debajo del suelo ahí mismo ("temblor") o viene por debajo desde otra habitación ("bajo")
func brotar(como: String) -> void:
	esconderse()
	ver_cuerpo(false)
	viaje = como == "bajo"
	empezar(como)


func despertar() -> void:
	if not dormido:
		return
	exclamacion = se_nota()   # (la «!», solo si se la ve)
	super()
	espabilando = randf_range(ESPABILA[0], ESPABILA[1])


# Sale mordiendo, mirando a Johnny
func asomar(johnny: Node2D) -> void:
	if johnny:
		mirar_hacia(johnny.global_position - global_position)
	empezar("salir")
	mordido = false
	removida = null   # (se queda un momento y se va sola)
	brasa.modulate.a = 0.0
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
	buen_sitio = Vector2.INF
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


# Si sale del suelo donde ya hay otras (o la reina) pegadas a una pared, el empujón puede meterla en el muro y echarla al otro lado:
# vuelve a su último sitio bueno
func no_salirse() -> void:
	if bajo_tierra or estado == "muerto":
		return
	var mapa := get_tree().get_first_node_in_group("mapa")
	if mapa == null:
		return
	if mapa.zona_en(position) >= 0:
		buen_sitio = position
	elif buen_sitio != Vector2.INF:
		position = buen_sitio


func mover(v: Vector2) -> void:
	super(v)
	no_salirse()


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
	no_salirse()
	super(delta)
	no_salirse()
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
		viaje = false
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
