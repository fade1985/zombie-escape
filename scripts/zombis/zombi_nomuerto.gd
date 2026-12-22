# El nomuerto de la morgue de Torre Velaria (23 dic, el dueño): un muerto de los nichos. Pelea como un durmiente normal, de zarpazos, pero
# en el evento de la morgue (peligros/morgue.gd, que pone "se_levanta") no se queda muerto: cae, se queda TENDIDO segundos en el suelo,
# tiembla y se vuelve a levantar con toda la vida, una y otra vez. Solo acaba con él el suelo del incinerador (fogones_damero.gd, que
# llama a quemar_del_todo, esté de pie o tendido): el molotov y los demás fuegos lo tumban, pero se levanta igual. No cuenta como muerto ni
# suelta nada ("murio") hasta que se quema. En la sala de pruebas (F9), sin "se_levanta", muere como cualquiera.
extends Zombi

signal levantado   # se ha vuelto a levantar después de matarlo (morgue.gd: para las pistas de Johnny)

const TENDIDO := 4.5
const TIEMBLA := 1.2     # lo último que está tendido, temblando, para que se vea venir
const BAJA := 0.45       # lo que tarda en bajar de la camilla o en salir del cajón

var se_levanta := false
var rematado := false
var tendido := 0.0
var nace := false          # se está levantando por primera vez (de la camilla o del cajón)
var donde_dibujo := Vector2.ZERO   # el sitio del dibujo, para dejarlo igual después de temblar


func _ready() -> void:
	super()
	add_to_group("nomuertos")
	donde_dibujo = sprite.position


func _physics_process(delta: float) -> void:
	if not se_levanta or rematado:
		super(delta)
		return
	if estado == "levantando":
		return
	if estado != "muerto":
		super(delta)
		return
	tendido -= delta
	if tendido <= 0.0:
		sprite.position = donde_dibujo
		levantarse()
	elif tendido < TIEMBLA:
		sprite.position = donde_dibujo + Vector2(2.0 if int(tendido * 24.0) % 2 == 0 else -2.0, 0)


# Sale por primera vez: tendido en la camilla o en el cajón ("desde", respecto a donde se pone de pie), y se levanta
func salir(desde: Vector2) -> void:
	se_levanta = true
	nace = true
	direccion = "s"
	fuera_de_combate()
	sprite.position = donde_dibujo + desde
	create_tween().tween_property(sprite, "position", donde_dibujo, BAJA).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	levantarse()


func morir() -> void:
	if not se_levanta or rematado or diana:
		super()
		return
	estado = "muerto"
	tendido = TENDIDO
	Sonido.tocar("muerte")
	Sonido.tocar("chof")
	limpiar_efectos()
	fuera_de_combate()
	poner_animacion("muerte", true)
	z_index = -1
	Cuerpo.caer(self, sprite)


# Lo que llevara encima (fuego, ácido, hielo...) se le va al caer: se levanta limpio
func limpiar_efectos() -> void:
	if congelado > 0.0:
		deshelar()
	helor = 0.0
	sprite.speed_scale = 1.0
	arder_t = 0.0
	if llamas:
		llamas.fuerza = 0.0
	for n in ["herida_acido", "LuzAcido"]:   # no-tr (nombres de nodo)
		if has_node(n):
			get_node(n).queue_free()
	estados.clear()
	pisando = {}
	acido_t = 0.0
	aturdido = 0.0
	liado = 0.0
	gaseado = 0.0
	sprite.self_modulate = Color.WHITE
	Zombi.quemaduras(sprite, 0.0, 0.0, tiempo)
	con_quemaduras = false


# Tendido o levantándose: ni choca, ni le apuntan, ni le dan
func fuera_de_combate() -> void:
	velocity = Vector2.ZERO
	remove_from_group("zombis")
	$Choque.set_deferred("disabled", true)
	agente.avoidance_enabled = false
	$Sombra.apagar()


func levantarse() -> void:
	estado = "levantando"
	z_index = 0
	Sonido.tocar("crujido")
	sprite.play_backwards("muerte_" + direccion)


func _al_acabar_animacion() -> void:
	if estado != "levantando":
		super()
		return
	estado = "andar"
	vida = vida_max
	espabilando = ESPABILAR * 0.5
	add_to_group("zombis")
	$Choque.set_deferred("disabled", false)
	agente.avoidance_enabled = true
	create_tween().tween_property($Sombra, "modulate:a", 1.0, 0.2)
	poner_animacion("reposo")
	if nace:
		nace = false
	else:
		levantado.emit()


# El suelo del incinerador: este ya no se levanta. Arde y se deshace en ceniza, como los que mueren ardiendo (quemado.gd)
func quemar_del_todo() -> void:
	if not se_levanta or rematado:
		return
	var tirado := estado == "muerto"
	rematado = true
	sprite.position = donde_dibujo
	if estado == "levantando":
		sprite.stop()
	if not is_in_group("zombis"):
		add_to_group("zombis")   # (morir lo saca)
	vida = 0
	a_golpes = false
	prender()
	super.morir()
	if tirado:
		sprite.frame = sprite.sprite_frames.get_frame_count(sprite.animation) - 1   # (ya estaba tendido: no vuelve a caer)
