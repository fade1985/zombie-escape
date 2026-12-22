# La reina de las ratas topo, mutada (20 dic, la pensó el dueño): el doble de grande que una obrera y ataca igual, por debajo
# del suelo (zombi_rata.gd: meterse, bajo, temblor, salir, olisquear), más despacio pero con más daño y en un círculo el doble
# de ancho. En dos partes:
#   - Con placas: la piel endurecida del lomo le hace de escudo. Los golpes y las balas rebotan («¡CLONC!») y casi no le quitan
#     nada; el fuego y los charcos, la mitad. Solo duele de verdad cuando, después de morder, se queda olisqueando y enseña
#     la garganta. Con ellas no baja de media vida.
#   - A media vida se le rompen ("romperse": ruge y salen volando, y mientras no se le puede hacer nada). Con el lomo en
#     carne viva todo le duele, pero va más deprisa, avisa menos y olisquea menos rato.
# Es un bicho grande, como el durmiente grande (zombi_gigante.gd): no es un jefe ni lleva su barra.
# El dibujo: assets/sources/rata-reina-gpt, dos hojas (rata-reina, con placas, y rata-reina-herida), solo hacia el este: hacia el
# oeste se le da la vuelta (mirar_hacia). Números provisionales: se ajustan jugando.
extends "res://scripts/zombis/zombi_rata.gd"

const HERIDA := preload("res://assets/sprites/rata-reina-herida.tres")
const REBOTA := 0.1          # lo que le llega de un golpe con las placas puestas
const QUEMA := 0.5           # y del fuego y los charcos
const CERCA := 130.0         # mientras espera para atacar, hasta dónde se acerca
const SE_ROMPEN := 0.4       # en qué punto de "romperse" saltan las placas
const ENCOGE_CADA := 2.5     # herida, los golpes la encogen, pero solo de vez en cuando
const ENTRADA := ["cayendo", "rugiendo"]   # (al salir del terrario)
const PLACA := [Color("#8a7650"), Color("#6b5a3c"), Color("#a8946a"), Color("#7a3fd0")]

const VUELO := 0.55          # el salto con el que sale del terrario
const ALTO := 96.0
const RUGE := 1.2

var placas := true
var sale_de := Vector2.ZERO  # (al salir del terrario: de dónde salta, desde donde cae)
var pie := Vector2.ZERO      # dónde va su dibujo (el Sprite de la escena)
var rotas := false           # (ya han saltado, aunque siga rugiendo)
var clonc_t := 0.0
var encoge_t := 0.0
var no_se_gira := false     # (un golpe no le da la vuelta en mitad de un ataque)


func _init() -> void:
	turnos = 1
	agrieta = false
	ataca = 430.0
	ronda = 0.0          # (no corretea alrededor: va derecha, andar)
	rapidez_bajo = 150.0
	bajo_max = 5.5
	aviso = 0.95
	mordisco = 92.0
	olisquea = 3.2
	espera_entre = [1.4, 2.4]
	dentro = 0.7
	fuera = 0.3
	surco = 40.0
	grande = 2.0
	suelo_dibujo = {"s": 4, "se": 4, "e": -3, "ne": 0, "n": 2}


func _ready() -> void:
	super()
	pie = sprite.position
	importante = true   # (Ninja no la mata de un golpe)


# Su hoja solo tiene los dibujos hacia el este: hacia el oeste, los mismos del revés
func mirar_hacia(v: Vector2) -> void:
	if no_se_gira:
		return
	super(v)
	var este: Variant = {"so": "se", "o": "e", "no": "ne"}.get(direccion)
	if este != null:
		direccion = este
		sprite.flip_h = true
	elif not direccion in ["s", "n"]:
		sprite.flip_h = false


func _physics_process(delta: float) -> void:
	clonc_t -= delta
	encoge_t -= delta
	if estado in ENTRADA or estado == "romperse":   # (ni aturdida ni mareada, ni a medio despertar: que ruja)
		aturdido = 0.0
		liado = 0.0
		espabilando = 0.0
	super(delta)


# Entre ataque y ataque no corretea como las obreras: se le acerca despacio y le planta cara
func andar(delta: float, johnny: Node2D) -> void:
	var d := distancia_a(johnny)
	if not diana and espera > 0.0 and d < CERCA and libre_hasta(johnny.global_position):
		espera -= delta * ritmo
		pedir_velocidad(Vector2.ZERO)
		mirar_hacia(johnny.global_position - global_position)
		poner_animacion("reposo")
		return
	super(delta, johnny)


# Sale de su terrario (peligros/terrario_reina.gd): ya está en el sitio donde cae, y su dibujo llega desde "donde" de un salto,
# con la boca abierta. Al caer, retumba y ruge; hasta entonces no se le puede hacer nada
func saltar_desde(donde: Vector2) -> void:
	sale_de = donde - position
	direccion = "s"
	empezar("cayendo")
	boca_abierta()


func boca_abierta() -> void:
	poner_animacion("salir", true)
	sprite.pause()
	sprite.frame = 4


func al_caer() -> void:
	sprite.position = pie
	$Sombra.visible = true
	empezar("rugiendo")
	Sonido.tocar("pisoton")
	Sonido.tocar("rugido")
	Temblor.temblar(15.0)
	EfectoSuelo.soltar(get_parent(), "pisoton", global_position + Vector2(0, 20), 0.9)
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	if johnny and not johnny.get("escena") and global_position.distance_to(johnny.global_position) < 90.0:
		johnny.empujar(global_position.direction_to(johnny.global_position) * 600.0)   # (que no le caiga encima)


func estado_propio(delta: float, johnny: Node2D) -> void:
	if estado == "cayendo":
		t += delta
		pedir_velocidad(Vector2.ZERO)
		var k := minf(t / VUELO, 1.0)
		sprite.position = ((pie + sale_de * (1.0 - k) + Vector2(0, -sin(k * PI) * ALTO)) / 2.0).round() * 2.0
		$Sombra.visible = k > 0.5
		if k >= 1.0:
			al_caer()
		return
	if estado == "rugiendo":
		t += delta
		pedir_velocidad(Vector2.ZERO)
		sprite.position.x = pie.x + (2.0 if int(t * 24.0) % 2 == 0 and t < RUGE * 0.8 else 0.0)
		if t >= RUGE:
			sprite.position = pie
			espera = 0.8
			estado = "andar"
			poner_animacion("reposo", true)
		return
	if estado != "romperse":
		super(delta, johnny)
		return
	t += delta
	pedir_velocidad(Vector2.ZERO)
	if not rotas and avance_animacion() >= SE_ROMPEN:
		rotas = true
		saltar_placas()


# Al salir del suelo retumba todo
func asomar(johnny: Node2D) -> void:
	super(johnny)
	Sonido.tocar("rugido")
	Temblor.temblar(9.0)


# El mordisco le lanza fuera de debajo de ella (si no, no se le vería), hacia donde no haya un mueble o una pared
func dar_zarpazo(johnny: Node2D) -> void:
	super(johnny)
	if johnny.has_method("empujar"):
		var hacia := global_position.direction_to(johnny.global_position)
		if hacia == Vector2.ZERO:
			hacia = Vector2.DOWN
		for giro_ in [0.0, 0.6, -0.6, 1.2, -1.2, 1.9, -1.9, PI]:
			if not Aviso.tapado(self, johnny.global_position + hacia.rotated(giro_) * 120.0):
				hacia = hacia.rotated(giro_)
				break
		johnny.empujar(hacia * 760.0)


# ¿Le rebotan los golpes ahora?
func protegida() -> bool:
	return placas and estado != "olisquear"


func recibir_golpe(cantidad: int, fuerza: Vector2) -> void:
	if bajo_tierra or estado in ENTRADA or estado == "romperse" or estado == "muerto":
		return
	if protegida():   # (sin sangre ni destello: se tiene que ver que no le duele)
		if dormido:   # (pero la despierta, como a todos: zombi.gd)
			despertar()
			espabilando = 0.0
		rebotar(fuerza)
		cantidad = maxi(1, roundi(cantidad * REBOTA))
		vida -= cantidad
		herido.emit(cantidad, true)
		if diana:
			vida = vida_max
		Zombi.texto_flotante(get_parent(), global_position + Vector2(randf_range(-14, 2), -altura), str(cantidad), Color("#9aa3b5"), 16)
		if vida <= 0:
			morir()
		mirar_si_se_rompen()
		return
	no_se_gira = estado != "andar"
	super(cantidad, fuerza)
	no_se_gira = false
	mirar_si_se_rompen()


func herir(cantidad: float, color := Color.WHITE) -> void:
	if estado in ENTRADA or estado == "romperse":
		return
	super(cantidad * (QUEMA if placas else 1.0), color)
	mirar_si_se_rompen()


# «¡CLONC!» y chispas, como el escudo del antidisturbios
func rebotar(fuerza: Vector2) -> void:
	var hacia := -fuerza.normalized()
	var donde := global_position + hacia * radio + Vector2(0, -altura * 0.35)
	for i in 6:
		Particulas.soltar(self, donde, hacia.rotated(randf_range(-1.0, 1.0)) * randf_range(90.0, 200.0),
			Color("#fff3a8") if i % 2 else Color.WHITE, 3, 0.25)
	if clonc_t <= 0.0:
		clonc_t = 0.25
		Zombi.texto_flotante(get_parent(), donde + Vector2(0, -30), Idioma.t("¡CLONC!"), Color("#bfe9ff"), 18, true)
		Sonido.tocar("clonc")


# Con las placas no baja de media vida: al llegar, se le rompen
func mirar_si_se_rompen() -> void:
	if placas and estado != "muerto" and estado != "romperse" and vida <= ceili(vida_max * 0.5):
		empezar_a_romperse()


func morir() -> void:
	if placas and not diana:   # (por mucho que le quite un golpe)
		empezar_a_romperse()
		return
	super()


func empezar_a_romperse() -> void:
	vida = ceili(vida_max * 0.5)
	velocity = Vector2.ZERO
	arder_t = 0.0
	agujero = null
	empezar("romperse")
	poner_animacion("romperse", true)
	Sonido.tocar("rugido")


func saltar_placas() -> void:
	Sonido.tocar("clonc")
	Sonido.tocar("cristal")
	Temblor.temblar(14.0)
	for i in 46:
		Particulas.volar(self, global_position + Vector2(randf_range(-50, 50), 10), randf_range(40, 100),
			Vector2.from_angle(randf() * TAU) * randf_range(60, 260), randf_range(80, 240), PLACA.pick_random(), [4.0, 6.0, 8.0].pick_random(),
			null, Color.TRANSPARENT, Vector2.ZERO, false)


# Sin placas: otra hoja y otro genio
func quedarse_herida() -> void:
	placas = false
	sprite.sprite_frames = HERIDA
	velocidad = 115.0
	agente.max_speed = velocidad
	rapidez_bajo = 178.0
	aviso = 0.75
	olisquea = 2.3
	espera_entre = [0.5, 1.1]
	espera = 0.4
	estado = "andar"
	poner_animacion("reposo", true)


# Pesa demasiado para encogerse con cada golpe: olisqueando, solo el dibujo; herida, de vez en cuando; y si no, nada
func encogerse() -> void:
	if estado == "olisquear":
		if not sprite.animation.begins_with("golpe"):
			poner_animacion("golpe", true)
	elif estado == "andar" and not placas and encoge_t <= 0.0:
		encoge_t = ENCOGE_CADA
		super()


# No se congela del todo (un golpe la mataría): solo se pone azul y va más despacio
func enfriar(cuanto: float, segundos: float) -> void:
	super(minf(cuanto, maxf(0.0, 0.9 - helor)), segundos)


func congelar(_segundos: float) -> void:
	if bajo_tierra or estado == "romperse":
		return
	helor = 0.9
	helor_espera = 0.0
	pintar_helor()


func _al_acabar_animacion() -> void:
	if estado == "romperse":
		quedarse_herida()
		return
	if estado == "olisquear" and sprite.animation.begins_with("golpe"):
		poner_animacion("olisquear", true)
		return
	super()
