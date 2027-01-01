# El cazador (M126; 1 ene 2027, el dueño): el único durmiente de su piso (Planta.piso_cazador). Todo lo decidido, en docs/CAZADOR.md.
#   - Duerme de pie en el salón, de espaldas, mirando sus trofeos, hasta que ve a Johnny (u oye un disparo).
#   - Nada le hace daño: lleva las hachas cruzadas y lo para todo, con un campo de fuerza como el del de los tentáculos (parar). Solo cuando cae en uno de sus cepos (cepo.gd) o se queda ciego
#     con una lámpara, un par de segundos como mucho (VULNERABLE).
#   - Primera mitad de la vida: corre detrás de Johnny dejando copias de sí mismo (estela_cazador.gd), le da hachazos al llegar y cada pocos segundos pone un cepo donde está.
#   - Segunda mitad: se vuelve invisible (se le ven los ojos y la niebla morada que arrastra: niebla_cazador.gd) y se van todas las luces
#     del piso, la linterna también, menos una lámpara. Si entra en su luz persiguiendo a Johnny, aparece y se queda ciego. Si no muere,
#     esa lámpara se apaga y se enciende otra en otra estancia.
#   - Al morir vuelve la luz y suelta la llave del armero y del baúl (partida.soltar_llave_cazador).
# El juego no explica nada de esto a propósito: se descubre jugando.
# Su dibujo, un leñador a 48 px hecho en PixelLab: tools/durmiente_cazador_48.py y tools/hoja_112.py durmiente-cazador-48. Con las hachas
# cruzadas (andar y guardia) lo para todo; caídas (atrapado y ciego), se le puede pegar. Mientras pone un cepo no las lleva.
extends "res://scripts/zombis/zombi_ojos.gd"

const CEPO := preload("res://scripts/zombis/cepo.gd")
const NIEBLA := preload("res://scripts/zombis/niebla_cazador.gd")
const ESTELA := preload("res://scripts/zombis/estela_cazador.gd")
const ZANCADA := 182.0        # a qué velocidad van bien los pies de su dibujo: más deprisa, mueve más las piernas

const CORRE := 205.0          # persiguiendo, a la vista o invisible (Johnny anda a 210 con la vida entera, y más lento si está herido). Hasta el 1 ene 2027, 182
const VULNERABLE := 2.0       # lo que dura aturdido en el cepo o ciego
const AMAGO := 0.2            # lo que tarda en caer el hachazo...
const HACHAZO := 0.42         # ...y lo que dura entero
const LLEGA := 30.0           # cuánto más allá de los dos cuerpos llegan las hachas
const DESCANSO := 0.45        # tras un hachazo que no da
const DESCANSO_DA := 0.8      # y tras uno que da: que Johnny pueda apartarse
const DESCANSO_INVISIBLE := 1.5
const CADA_CEPO := 3.5        # segundos entre cepo y cepo
const PONIENDO := 0.45        # lo que se para a ponerlo...
const EN_EL_SUELO := 0.22     # ...y cuándo lo deja: con las manos en el suelo
const CEPOS := 4              # los que puede haber a la vez (si pone otro, se quita el más viejo)
# el pie que no mueve al forcejear, a los lados de su centro: ahí se le cierra el cepo (las del oeste, al revés)
const PIE_ATRAPADO := {"s": 8.0, "se": 12.0, "e": 0.0, "ne": -10.0, "n": 12.0, "no": 10.0, "o": 0.0, "so": -12.0}
const ESFUMARSE := 1.3        # lo que tarda en desaparecer a media vida
const A_OSCURAS := 0.13       # la oscuridad de más con las luces apagadas (Luz.evento)
const EN_LA_LUZ := 0.75       # se ciega dentro de esta parte de lo que alumbra la lámpara (la que se ve clara)
const CAMPO_RADIO := 62.0     # su campo de fuerza, como el del de los tentáculos (zombi_tentaculos.gd)...
const CAMPO_ZONA := 40.0      # ...lo que se ve de él alrededor de cada golpe (el dueño: solo donde le dan, no la cúpula entera)...
const CAMPO_ALTO := -14.0     # ...y a qué altura tiene el centro
const LAMPARAS := ["cazalampara", "cazamesilla"]   # las que valen, además de los faroles (la chimenea y el fogón son fuego: no)

var fase := 1                 # 1: a la vista, con cepos; 2: invisible
var vulnerable := 0.0         # lo que le queda sin poder parar los golpes
var visto := 1.0              # lo que se le ve (0: invisible)
var t_estado := 0.0
var dado := false             # si este hachazo ya ha caído (o si este cepo ya está puesto)
var descanso := 0.0
var cepo_t := 1.5
var cepos: Array = []
var lamparas: Array = []      # las que valen en este piso (las de luz/lampara.gd)
var encendida: Node2D = null  # la única que luce a oscuras
var niebla: Node2D
var campo: CampoFuerza


func _ready() -> void:
	direccion = "n"   # (mirando sus trofeos)
	importante = true   # (Ninja no lo mata de un golpe)
	se_enfurece = false
	velocidad = CORRE * Alerta.velocidad() / Alerta.BASE
	super()
	agente.max_speed = velocidad
	giro *= velocidad / ZANCADA * 1.05   # (más deprisa, gira más cerrado: si no, al dar la vuelta se abría y se saltaba sus propios cepos)
	niebla = NIEBLA.new()
	niebla.cazador = self
	add_child(niebla)
	var estela := ESTELA.new()   # (las copias que deja al correr, detrás de él)
	estela.cazador = self
	add_child(estela)
	move_child(estela, sprite.get_index())


# Si se va de la escena a oscuras (Johnny cae, se cambia de sitio), la luz vuelve a lo suyo
func _exit_tree() -> void:
	if fase == 2:
		Luz.evento = 0.0
		Luz.sin_linterna = false


func _physics_process(delta: float) -> void:
	if estado == "muerto":
		return
	# ni calambres, ni hielo, ni mareos: lo suyo va por "vulnerable"; y, mientras lo para todo, tampoco arde
	aturdido = 0.0
	liado = 0.0
	if inmune():
		arder_t = 0.0
		estados.clear()
	super(delta)
	if estado == "muerto":
		return
	descanso -= delta
	cepo_t -= delta
	visto = move_toward(visto, 0.0 if fase == 2 and vulnerable <= 0.0 else 1.0, delta / (0.8 if fase == 2 and vulnerable <= 0.0 else 0.12))
	# (después de sufrir(), que le pone su tinte en cada paso; los ojos van aparte y se siguen viendo)
	sprite.self_modulate.a = visto
	$Sombra.visible = visto > 0.3
	$Barra.self_modulate.a = visto   # (invisible, la barra era un rectángulo negro encima de la niebla)
	if fase == 2:
		Luz.evento = A_OSCURAS
		Luz.sin_linterna = true
		if vulnerable <= 0.0 and estado != "esfumarse" and en_la_luz():
			cegar()


# ── Perseguir y pegar ──

# Dormido, solo se despierta si ve a Johnny de cerca (o con un disparo): en cuanto pisa el salón, aún no
func vigilar(johnny: Node2D) -> void:
	if johnny == null or not johnny.vivo:
		return
	if distancia_a(johnny) < VISTA * Skins.camuflaje(str(johnny.get("skin"))) and se_ve(johnny):
		despertar()


func despertar() -> void:
	if dormido:
		cepo_t = 2.0   # (el primero, un poco después de echar a correr)
	super()


func andar(delta: float, johnny: Node2D) -> void:
	if descanso > 0.0:
		pedir_velocidad(Vector2.ZERO)
		mirar_hacia(johnny.global_position - global_position)
		sprite.speed_scale = 1.0
		poner_animacion("guardia")
		return
	var distancia := distancia_a(johnny)
	if distancia < radio + johnny.RADIO + alcance and se_ve(johnny):
		estado = "hachazo"
		t_estado = 0.0
		dado = false
		mirar_hacia(johnny.global_position - global_position)
		sprite.speed_scale = 1.0
		poner_animacion("ataque", true)
		Sonido.tocar("barrido")
		return
	if fase == 1 and cepo_t <= 0.0 and distancia > 90.0 and not en_puerta():
		estado = "poniendo"
		t_estado = 0.0
		dado = false
		sprite.speed_scale = 1.0
		poner_animacion("poner", true)
		return
	sprite.speed_scale = CORRE / ZANCADA
	ir_hacia(delta, camino_hacia(johnny.global_position), velocidad)


func estado_propio(delta: float, johnny: Node2D) -> void:
	t_estado += delta
	match estado:
		"hachazo":
			# sigue avanzando mientras levanta las hachas: si te pilla, te da (solo lo evita el dash)
			var hacia := (johnny.global_position - global_position) if johnny else Vector2.ZERO
			pedir_velocidad(hacia.normalized() * velocidad * 0.6 if not dado and hacia.length() > radio + 20.0 else Vector2.ZERO)
			if not dado and t_estado >= AMAGO / ritmo:
				dado = true
				if johnny and johnny.vivo and hacia.length() < radio + johnny.RADIO + LLEGA and se_ve(johnny):
					descanso = DESCANSO_DA if fase == 1 else DESCANSO_INVISIBLE
					johnny.recibir_dano(dano, self)
				else:
					descanso = DESCANSO
			if t_estado >= HACHAZO / ritmo:
				estado = "andar"
		"poniendo":
			pedir_velocidad(Vector2.ZERO)
			if not dado and t_estado >= EN_EL_SUELO:
				dado = true
				poner_cepo()
			if t_estado >= PONIENDO:
				estado = "andar"
		"cepo", "ciego":
			pedir_velocidad(Vector2.ZERO)
			vulnerable -= delta
			if randf() < 8.0 * delta:
				Particulas.soltar(self, global_position + Vector2(randf_range(-10, 10), -altura * 0.75), Vector2(randf_range(-15, 15), -35),
					Color("#ffd23f"), 2, 0.45)
			if vulnerable <= 0.0:
				recuperarse()
		"esfumarse":
			pedir_velocidad(Vector2.ZERO)
			if t_estado >= ESFUMARSE:
				estado = "andar"


# ── Los cepos ──

func poner_cepo() -> void:
	cepo_t = CADA_CEPO
	cepos = cepos.filter(func(c): return is_instance_valid(c) and not c.cerrado)
	while cepos.size() >= CEPOS:
		cepos.pop_front().queue_free()
	var cepo := CEPO.new()
	cepo.cazador = self
	cepo.position = position
	suelo().add_child(cepo)
	cepos.append(cepo)
	Sonido.tocar("clonc")


# Lo llama el cepo que pisa (cepo.gd)
func caer_en_cepo() -> void:
	quedar_vulnerable("cepo")


func quitar_cepos() -> void:
	for c in cepos:
		if is_instance_valid(c):
			c.queue_free()
	cepos = []


func quedar_vulnerable(como: String) -> void:
	estado = como
	t_estado = 0.0
	vulnerable = VULNERABLE
	pedir_velocidad(Vector2.ZERO)
	velocity = Vector2.ZERO
	sprite.speed_scale = 1.0
	poner_animacion("atrapado" if como == "cepo" else "ciego", true)
	destellar()
	Sonido.tocar("alarido")


func recuperarse() -> void:
	vulnerable = 0.0
	estado = "andar"
	descanso = 0.0
	if fase == 2:
		siguiente_lampara()


# ── Lo que para y lo que no ──

func inmune() -> bool:
	return vulnerable <= 0.0


# Los golpes y los arrojables: el campo se enciende por el lado del que vienen, sin empujarle y sin decir nada (que lo descubra el jugador)
func parar(fuerza: Vector2) -> void:
	if tiempo - inmune_avisado < 0.08 and inmune_avisado >= 0.0:
		return
	inmune_avisado = tiempo
	if not frena_armas():
		Sonido.tocar("clonc")   # (invisible, ni campo ni nada: se sabría dónde está)
		return
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	var desde := -fuerza   # (lo que no empuja, como el molotov: por el lado de Johnny)
	if desde == Vector2.ZERO and johnny:
		desde = johnny.global_position - global_position
	mirar_hacia(desde)
	onda_en(centro_burbuja() + desde.normalized() * CAMPO_RADIO)


# El campo de fuerza con el que se cubre (1 ene 2027, el dueño: como el de los tentáculos; efectos/campo_fuerza.gd). En él chocan las armas a distancia y
# las especiales (bala.gd, granada_40.gd, explosion.gd, llamarada.gd y armas_creadas.gd, con CampoFuerza.protege). Atrapado, ciego o invisible no lo lleva
func frena_armas() -> bool:
	return estado != "muerto" and inmune() and visto >= 0.5


func centro_burbuja() -> Vector2:
	return global_position + Vector2(0, CAMPO_ALTO)


func radio_burbuja() -> float:
	return CAMPO_RADIO


func escudo_toca(p: Vector2) -> bool:
	return frena_armas() and p.distance_to(centro_burbuja()) < CAMPO_RADIO


# Los colores del rebote de las balas, de blanco a oscuro como pide impacto.gd
func colores_escudo() -> Array:
	return [Color.WHITE, Color("#ead6ff"), Color("#be6eff"), Color("#8a3ff0"), Color("#4f1e96")]


# Algo ha chocado en "p" (un punto de su borde): ahí se enciende. Y si dormía, se despierta
func onda_en(p: Vector2) -> void:
	if estado == "muerto":
		return
	if dormido:
		despertar()
	if campo == null:
		campo = CampoFuerza.new()
		campo.radio = CAMPO_RADIO
		campo.zona = CAMPO_ZONA
		campo.position = Vector2(0, CAMPO_ALTO)
		add_child(campo)
	campo.chocar(p - centro_burbuja())


func recibir_golpe(cantidad: int, fuerza: Vector2) -> void:
	if estado == "muerto":
		return
	if cantidad >= 99999:   # (el modo dev: golpe letal y matar a todos)
		fase = 3
		vulnerable = maxf(vulnerable, 0.01)
		super(cantidad, fuerza)
		return
	if inmune():   # (y si dormía, se despierta)
		if dormido:
			despertar()
		parar(fuerza)
		return
	super(cantidad, fuerza)
	mirar_media_vida()


func herir(cantidad: float, color := Color.WHITE) -> void:
	super(cantidad, color)
	mirar_media_vida()


# Atrapado o ciego no se encoge ni sale despedido: sigue donde está
func encogerse() -> void:
	velocity = Vector2.ZERO


func prender(dano_lanzar := 1.0) -> void:
	if not inmune():
		super(dano_lanzar)


func pisar(estados_charco: Dictionary) -> void:
	if not inmune():
		super(estados_charco)


# (ni se congela, que de un golpe moriría, ni se duerme con el gas)
func enfriar(_cuanto: float, _segundos: float) -> void:
	pass


func congelar(_segundos: float) -> void:
	pass


func gasear(_dormir: float) -> void:
	pass


# ── La segunda mitad: invisible ──

# A media vida cambia siempre, aunque el golpe diera para matarlo entero (morir, abajo)
func mirar_media_vida() -> void:
	if fase != 1 or estado == "muerto" or vida > vida_max / 2:
		return
	vida = vida_max / 2
	lamparas = buscar_lamparas()
	if lamparas.is_empty():   # (fuera de su piso, sin lámparas, no habría forma de ganarle: se queda como está)
		return
	fase = 2
	vulnerable = 0.0
	arder_t = 0.0
	estado = "esfumarse"
	t_estado = 0.0
	sprite.speed_scale = 1.0
	poner_animacion("guardia")
	quitar_cepos()   # (a oscuras no se verían)
	Sonido.tocar("apagon")
	Sonido.tocar("rugido")
	var mapa := get_tree().get_first_node_in_group("mapa")
	for s in mapa.niebla:   # (todas las estancias a la vista: que la lámpara se vea desde lejos)
		mapa.vistas[s] = true
	cortar_luces(true)
	siguiente_lampara()


func morir() -> void:
	if fase == 1 and not buscar_lamparas().is_empty():
		vida = 1   # (mirar_media_vida le deja la mitad)
		return
	vulnerable = 0.0
	visto = 1.0
	quitar_cepos()
	if fase == 2:
		Luz.evento = 0.0
		Luz.sin_linterna = false
		cortar_luces(false)
		Sonido.tocar("encendido")
	super()
	sprite.self_modulate.a = 1.0
	$Sombra.visible = true


func todas_las_lamparas() -> Array:
	var mapa := get_tree().get_first_node_in_group("mapa")
	return mapa.find_children("*", "", true, false).filter(func(n): return n.scene_file_path == "res://escenas/luces/lampara.tscn") if mapa else []


# Las que valen para cegarle: las de astas, las de las mesillas y los faroles
func buscar_lamparas() -> Array:
	return todas_las_lamparas().filter(func(l): return l.name.begins_with("Farol") \
		or (l.get_parent().get("datos") is Dictionary and l.get_parent().datos.get("tipo", "") in LAMPARAS))


# Apaga (o enciende) todas las luces del piso: las lámparas, el fuego de la chimenea y lo que luce de los muebles
func cortar_luces(si: bool) -> void:
	for l in todas_las_lamparas():
		l.corte = 0.0 if si else 1.0
		if not si:
			l.parpadea = l.get_meta("parpadeaba", l.parpadea)
	for m in get_tree().get_nodes_in_group("muebles"):
		if m.has_node("Luz") and m.get_node("Luz") is Sprite2D:
			m.get_node("Luz").visible = not si


# Se apaga la que lucía y se enciende otra en otra estancia, la más lejos de Johnny que se pueda sin repetir la de antes. Como
# siempre queda alguna en las demás estancias, nunca se acaban
func siguiente_lampara() -> void:
	var antes := encendida
	if antes:
		antes.corte = 0.0
	var johnny := get_tree().get_first_node_in_group("jugador")
	var mapa := get_tree().get_first_node_in_group("mapa")
	var aqui: int = mapa.zona_en(johnny.position) if johnny else -1
	var suya: int = mapa.zona_en(position)
	var otras := lamparas.filter(func(l): return l.zona != aqui and l.zona != suya and (antes == null or l.zona != antes.zona))
	if otras.is_empty():
		otras = lamparas.filter(func(l): return l != antes)
	encendida = otras.pick_random()
	encendida.corte = 1.0
	if not encendida.has_meta("parpadeaba"):
		encendida.set_meta("parpadeaba", encendida.parpadea)
	encendida.parpadea = false   # (que no falle justo esa)


func centro_de_luz(l: Node2D) -> Vector2:
	return l.to_global(l.suelo)


func en_la_luz() -> bool:
	if encendida == null:
		return false
	var mapa := get_tree().get_first_node_in_group("mapa")
	return mapa.zona_en(position) == encendida.zona and global_position.distance_to(centro_de_luz(encendida)) < encendida.radio * EN_LA_LUZ


func cegar() -> void:
	quedar_vulnerable("ciego")
	Luz.destello(self, global_position + Vector2(0, -30), 180.0, 0.35)
