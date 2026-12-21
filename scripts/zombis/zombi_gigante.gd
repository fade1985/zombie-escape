# El durmiente grande de la Sala de especímenes de Torre Velaria (6 dic, el dueño): un durmiente enorme, calvo y con
# ampollas de ácido, con el cuerpo y la actitud del Gymbro, verde y sin ropa (7 dic, el dueño: como el engendro). Sale del tanque ancho que hay
# detrás del panel de mandos (especimenes.gd) y no es de la horda normal. Es un zombi de los de siempre (hereda de
# zombi.gd) con tres cosas suyas:
#   - Puñetazo de arriba abajo: si Johnny está cerca, levanta los dos puños cerrados y los estampa. Avisa en el suelo con
#     un abanico rojo (se esquiva) y, si le pilla, le quita DANO_PUNO y le tira.
#   - Salto: si Johnny está lejos, se agacha y salta hacia él. En el aire se le puede dar, pero nada le corta el salto (si le
#     aturden o le congelan, le hace efecto al caer: 21 dic), y se ve en el suelo la zona donde cae;
#     al caer, si Johnny está dentro, le quita DANO_SALTO y le tira (como el del Gymbro, gymbro.gd).
#   - Ampollas: cada golpe o bala que recibe salpica ácido hasta donde está Johnny y deja allí un charco (como el Glotón,
#     gloton.gd). A él no le quema.
# No se encoge con los golpes (pesa demasiado) y no hay animación de morir: cae como los que no la tienen (zombi.gd).
# Su hoja, de tools/hoja_112.py (assets/sources/durmiente-grande-gpt/hoja.json). Números provisionales: se ajustan jugando.
extends Zombi

const VERDE := Color("#b9d12b")             # el ácido de las ampollas
const PIE := 34.0                           # a qué altura dibuja los pies respecto a su centro (la posición del Sprite)
const PUNO_CERCA := 96.0                    # a esta distancia (de centro a centro) empieza el puñetazo
const AVISO_PUNO := 0.75                    # lo que tarda en levantar los puños (el aviso)
const GOLPE_PUNO := 0.55                    # lo que tarda en bajarlos y recuperarse
const ALCANCE_PUNO := 120.0                 # hasta dónde llega el golpe, desde sus pies
const MEDIO_PUNO := 0.8                     # medio ángulo del abanico (radianes)
const DANO_PUNO := 26
const ESPERA_PUNO := 1.4                    # lo menos entre dos puñetazos
const SALTO_LEJOS := 230.0                  # más lejos que esto (y a la vista), salta
const ESPERA_SALTO := [3.5, 6.0]
const AGACHARSE := 0.5
const VUELO := 0.9
const ALTURA_SALTO := 150.0
const RADIO_SALTO := 130.0                  # la zona donde cae: de lado a lado, el doble (de arriba abajo, el 60 %)
const DANO_SALTO := 22
const ATERRIZAR := 0.55
const DESPEGUE := 4                         # fotograma de la hoja en que despega y en el que cae (salto_*: 12 fotogramas)
const ATERRIZA := 9
const ACIDO_CADA := 0.25                    # lo menos entre dos salpicones de ácido

var t := 0.0                                # lo que lleva en el estado
var espera_puno := 0.0
var espera_salto := 0.0
var puno_dado := false
var desde := Vector2.ZERO                   # el salto: de dónde sale y a dónde cae
var hasta := Vector2.ZERO
var salpico_t := 0.0
var mirada := Vector2.DOWN
var dibujando := false


func _ready() -> void:
	super()
	aguanta_acido = true   # (los charcos de ácido no le queman: ni los suyos)
	espera_salto = randf_range(ESPERA_SALTO[0], ESPERA_SALTO[1])


func _physics_process(delta: float) -> void:
	espera_puno -= delta
	espera_salto -= delta
	salpico_t -= delta
	if estado != "muerto":
		sprite.position = Vector2(0, PIE)   # (la de la escena; el salto la sube en animar_salto)
	# En el aire, lo que le aturde o le marea espera a que caiga: si le cortara el salto (zombi.gd, mareo), se quedaría sin
	# choques y atravesaría las paredes
	if estado == "salto":
		var aturdido_antes := aturdido
		var liado_antes := liado
		aturdido = 0.0
		liado = 0.0
		super(delta)
		aturdido = maxf(aturdido, aturdido_antes)
		liado = maxf(liado, liado_antes)
	else:
		super(delta)
	if estado == "muerto":
		return
	if estado in ["aviso_puno", "puno", "agacharse", "salto", "aterrizar"]:
		t += delta
		queue_redraw()
		dibujando = true
	elif dibujando:
		dibujando = false
		queue_redraw()


# Andar: a por Johnny; cerca, el puñetazo; lejos y a la vista, el salto
func andar(delta: float, johnny: Node2D) -> void:
	if diana:
		quedarse(delta, johnny)
		return
	var hacia: Vector2 = global_position.direction_to(johnny.global_position)
	var distancia := distancia_a(johnny)
	var ve := se_ve(johnny) and not en_puerta()
	if ve and distancia < PUNO_CERCA and espera_puno <= 0.0:
		empezar("aviso_puno", hacia)
		return
	if ve and distancia > SALTO_LEJOS and espera_salto <= 0.0:
		empezar("agacharse", hacia)
		return
	ir_hacia(delta, camino_hacia(johnny.global_position), velocidad)


func empezar(nuevo: String, hacia: Vector2) -> void:
	estado = nuevo
	t = 0.0
	puno_dado = false
	if hacia != Vector2.ZERO:
		mirada = hacia.normalized()
		mirar_hacia(hacia)
	if nuevo == "aviso_puno":
		Sonido.tocar("rugido")


func estado_propio(_delta: float, johnny: Node2D) -> void:
	match estado:
		"aviso_puno":
			pedir_velocidad(Vector2.ZERO)
			fijar("ataque", int(minf(0.999, t / AVISO_PUNO) * 4.0))   # (levanta los puños: los 4 primeros dibujos)
			if t >= AVISO_PUNO:
				estado = "puno"
				t = 0.0
		"puno":
			pedir_velocidad(Vector2.ZERO)
			var total := sprite.sprite_frames.get_frame_count("ataque_" + direccion)
			fijar("ataque", 4 + int(minf(0.999, t / GOLPE_PUNO) * (total - 4)))
			if not puno_dado and t >= GOLPE_PUNO * 0.2:
				puno_dado = true
				estampar(johnny)
			if t >= GOLPE_PUNO:
				estado = "andar"
				espera_puno = ESPERA_PUNO
		"agacharse":
			pedir_velocidad(Vector2.ZERO)
			fijar("salto", int(minf(0.999, t / AGACHARSE) * DESPEGUE))
			if t >= AGACHARSE:
				despegar(johnny)
		"salto":
			var k := minf(1.0, t / VUELO)
			var p := desde.lerp(hasta, k)
			velocity = Vector2.ZERO
			global_position = p
			fijar("salto", DESPEGUE + int(k * (ATERRIZA - DESPEGUE)))
			sprite.position.y = PIE - sin(k * PI) * ALTURA_SALTO
			if k >= 1.0:
				aterrizar(johnny)
		"aterrizar":
			pedir_velocidad(Vector2.ZERO)
			var resto := sprite.sprite_frames.get_frame_count("salto_" + direccion) - ATERRIZA
			fijar("salto", ATERRIZA + clampi(int(t / ATERRIZAR * resto), 0, maxi(0, resto - 1)))
			if t >= ATERRIZAR:
				estado = "andar"
				espera_puno = 0.6


# Un fotograma concreto de una animación, parado
func fijar(anim: String, fotograma: int) -> void:
	var nombre := anim + "_" + direccion
	if sprite.animation != nombre:
		sprite.animation = nombre
	sprite.pause()
	sprite.frame = clampi(fotograma, 0, sprite.sprite_frames.get_frame_count(nombre) - 1)


func pies() -> Vector2:
	return Vector2(0, PIE - 6.0)


# El puñetazo cae delante de él: si Johnny está en el abanico (y no tapado por una pared), le quita vida y le tira
func estampar(johnny: Node2D) -> void:
	Sonido.tocar("pisoton")
	Temblor.temblar(9.0)
	var centro := global_position + pies() + mirada * 50.0
	EfectoSuelo.soltar(get_parent(), "pisoton", centro, 0.55)
	var pj: Vector2 = johnny.global_position + Vector2(0, 16)
	var rel := pj - (global_position + pies())
	if rel.length() <= ALCANCE_PUNO + johnny.RADIO * 0.6 and absf(angle_difference(mirada.angle(), rel.angle())) <= MEDIO_PUNO \
			and esquiva_poco(johnny) and not Aviso.tapado(self, pj, pies()):
		johnny.recibir_dano(DANO_PUNO, self)
		if johnny.has_method("empujar"):
			johnny.empujar(rel.normalized() * 500.0)


func despegar(johnny: Node2D) -> void:
	hasta = johnny.global_position
	var cerca := NavigationServer2D.map_get_closest_point(agente.get_navigation_map(), hasta)
	if cerca.distance_to(hasta) < 60.0:
		hasta = cerca
	desde = global_position
	if hasta != desde:
		mirada = desde.direction_to(hasta)
		mirar_hacia(mirada)
	estado = "salto"
	t = 0.0
	$Choque.set_deferred("disabled", true)
	Sonido.tocar("rugido")


func aterrizar(johnny: Node2D) -> void:
	global_position = hasta
	$Choque.set_deferred("disabled", false)
	estado = "aterrizar"
	t = 0.0
	espera_salto = randf_range(ESPERA_SALTO[0], ESPERA_SALTO[1])   # (aquí, por si al caer está aturdido y no acaba de aterrizar)
	Sonido.tocar("pisoton")
	Temblor.temblar(12.0)
	EfectoSuelo.soltar(get_parent(), "pisoton", global_position + pies(), RADIO_SALTO / EfectoSuelo.ONDA_PISOTON)
	var pj: Vector2 = johnny.global_position + Vector2(0, 16)
	var hacia: Vector2 = johnny.global_position - global_position
	if en_la_zona(pj, johnny.RADIO * 0.6) and esquiva_poco(johnny) and not Aviso.tapado(self, pj, pies()):
		johnny.recibir_dano(DANO_SALTO, self)
		if johnny.has_method("empujar"):
			johnny.empujar((hacia.normalized() if hacia != Vector2.ZERO else Vector2.DOWN) * 650.0)
			johnny.pisar({"tirado": {}})


# ¿No se está esquivando (la voltereta de Johnny)? Quien no es Johnny (el científico de la sala) no esquiva
func esquiva_poco(a_quien: Node2D) -> bool:
	return a_quien.get("esquiva_t") == null or a_quien.esquiva_t <= 0.0


# La zona del salto: una elipse en el suelo (se ve un poco desde arriba)
func en_la_zona(punto: Vector2, margen: float) -> bool:
	var d := punto - (global_position + pies())
	var r := RADIO_SALTO + margen
	return (d.x / r) ** 2 + (d.y / (r * 0.6)) ** 2 <= 1.0


# Pesa demasiado para encogerse con cada golpe
func encogerse() -> void:
	pass


# Un golpe o una bala (no el fuego ni los charcos): las ampollas salpican ácido hasta donde está Johnny
func recibir_golpe(cantidad: int, fuerza: Vector2) -> void:
	var antes := vida
	super(cantidad, fuerza)
	if estado == "muerto" or vida == antes:
		return
	salpicar_acido()


func salpicar_acido() -> void:
	var johnny := get_tree().get_first_node_in_group("jugador")
	if johnny == null or salpico_t > 0.0:
		return
	salpico_t = ACIDO_CADA
	Sonido.tocar("chisporroteo")
	var destino: Vector2 = johnny.global_position
	var vuelo := lerpf(0.5, 0.9, clampf(global_position.distance_to(destino) / 400.0, 0.0, 1.0))
	Particulas.salpicar_hasta(self, get_parent(), global_position + Vector2(0, 6), altura * 0.55, destino, VERDE, 44, vuelo)
	var sitio := get_parent()
	await get_tree().create_timer(vuelo, false).timeout
	if not is_instance_valid(sitio) or not sitio.is_inside_tree():
		return
	var charco: Node2D = CHARCO.instantiate()
	charco.tipo = "sangre_gloton"
	charco.dueno = self if is_instance_valid(self) else null   # a él no le quema
	charco.position = ((destino - sitio.global_position) / 2.0).round() * 2.0   # (en píxel entero del dibujo)
	sitio.add_child(charco)


func morir() -> void:
	$Choque.set_deferred("disabled", false)
	sprite.position = Vector2(0, PIE)
	queue_redraw()
	super()


# Los avisos, en el suelo: el abanico del puñetazo y, al saltar, el círculo de donde cae
func _draw() -> void:
	if estado == "muerto":
		return
	match estado:
		"aviso_puno":
			Aviso.golpe(self, pies(), mirada.angle(), MEDIO_PUNO, ALCANCE_PUNO, minf(1.0, t / AVISO_PUNO), tiempo)
		"salto":
			var k := minf(1.0, t / VUELO)
			Aviso.golpe(self, hasta - global_position + pies(), 0.0, PI, RADIO_SALTO, k, tiempo, 0.6, 0.15 + 0.3 * k)
