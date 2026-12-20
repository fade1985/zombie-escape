# El durmiente de fuego (19 dic, lo pidió el dueño): el personal del laboratorio de Torre Velaria, mutado dentro de su traje blanco,
# que le arde por dentro. Lanza bolas de fuego por la máscara de gas (bola_mascara.gd; hasta el 20 dic, una llamarada). Sale en el
# laboratorio con la fuga del mutágeno (peligros/personal_laboratorio.gd) y en la sala de pruebas (F9).
#   - Persigue a Johnny. En cuanto le ve y le tiene a tiro (A_TIRO), se planta, echa el cuerpo atrás y coge aire: AVISO
#     segundos, con chispas que se le van metiendo en la máscara. Hasta APUNTA le sigue con la mirada; después, ya no gira.
#   - Escupe una bola que va recta: le quita DANO y le deja ardiendo un poco (QUEMA); rodando se cruza sin que le pase nada,
#     y las paredes y los muebles la paran.
#   - Descansa y vuelve a acercarse, hasta CERCA. No da zarpazos, ni siquiera pegado a Johnny: se la escupe encima.
#   - Cogiendo aire o escupiendo, los golpes le quitan vida, pero no se lo cortan (el hielo, el rayo y el gas, sí).
#   - El fuego no le hace nada (inmune_fuego). Al morir cae ardiendo y se vuelve ceniza (quemado.gd).
# Números provisionales: se ajustan jugando.
extends Zombi

const A_TIRO := 460.0        # (casi media pantalla de ancho, que son 480; el dueño, 20 dic: antes, 300)
const CERCA := 130.0         # mientras descansa, no se acerca más
const AVISO := 0.6           # (los seis primeros dibujos de su ataque, a 10 por segundo)
const APUNTA := 0.35
const DURA := 0.4            # lo que se queda echado hacia delante tras escupirla
const ESPERA := 1.8          # de una bola a otra (y hasta medio segundo más, al azar)
const VELOCIDAD_BOLA := 280.0   # (Johnny corre a 210)
const DANO := 10
const QUEMA := {"fuego": {"dps": 6.0, "despues": 1.0}}
const GIRA := 0.45           # lo que se puede apartar la bola de hacia donde mira su dibujo (radianes)
const SOPLA := 6             # desde qué dibujo de su ataque sopla (los dos últimos, en bucle)
# Dónde tiene la máscara en cada dirección, desde su centro (hacia la izquierda, en espejo)
const BOCA := {"s": Vector2(2, -39), "se": Vector2(22, -37), "e": Vector2(34, -39), "ne": Vector2(16, -49), "n": Vector2(0, -49)}
const LUMBRE := preload("res://escenas/personajes/lumbre.gdshader")

var inmune_fuego := true     # lo miran proyectil.gd, armas_creadas.gd, llamarada.gd y contagiar (zombi.gd)
var fuego_propio := true     # (quemado.gd: al morir, arde con las llamas de su dibujo)
var espera := 0.0
var t_ataque := 0.0
var angulo := 0.0            # hacia dónde va a escupir
var lumbre: AnimatedSprite2D   # la copia de su dibujo que brilla a oscuras


func _ready() -> void:
	super()
	espera = randf_range(0.2, 0.8)
	llamas = Llamas.new()      # (solo su luz: las llamas ya están en su dibujo)
	llamas.alto = altura * 0.8
	llamas.cuerpo = false
	add_child(llamas)
	lumbre = AnimatedSprite2D.new()
	lumbre.material = ShaderMaterial.new()
	lumbre.material.shader = LUMBRE
	lumbre.sprite_frames = sprite.sprite_frames
	lumbre.centered = false
	lumbre.offset = sprite.offset
	sprite.add_child(lumbre)


func _process(_delta: float) -> void:
	lumbre.animation = sprite.animation
	lumbre.frame = sprite.frame
	# congelado no arde; muerto, se va apagando con su luz
	lumbre.visible = congelado <= 0.0 and llamas.fuerza > 0.0
	lumbre.self_modulate.a = llamas.fuerza


func _physics_process(delta: float) -> void:
	espera -= delta
	super(delta)


# Su luz no depende de que le hayan prendido, como a los demás (zombi.gd, sufrir)
func sufrir(delta: float) -> void:
	super(delta)
	if estado != "muerto":
		llamas.fuerza = 0.0 if congelado > 0.0 else 1.0


func prender(_dano_lanzar := 1.0) -> void:
	pass


# Los charcos de fuego no le queman (los demás, sí)
func pisar(estados_charco: Dictionary) -> void:
	if estados_charco.has("fuego"):
		estados_charco = estados_charco.duplicate()
		estados_charco.erase("fuego")
	super(estados_charco)


func andar(delta: float, johnny: Node2D) -> void:
	if diana:
		quedarse(delta, johnny)
		return
	var ve := se_ve(johnny)
	if espera <= 0.0 and ve and distancia_a(johnny) < A_TIRO and not en_puerta():
		estado = "coger"
		t_ataque = 0.0
		mirar_hacia(johnny.global_position - global_position)
		poner_animacion("ataque", true)
		return
	# mientras descansa no se le echa encima: se queda a unos pasos, mirándole
	if ve and distancia_a(johnny) < CERCA:
		pedir_velocidad(Vector2.ZERO)
		mirar_hacia(johnny.global_position - global_position)
		poner_animacion("reposo")
		return
	ir_hacia(delta, camino_hacia(johnny.global_position), velocidad)


func estado_propio(delta: float, johnny: Node2D) -> void:
	pedir_velocidad(Vector2.ZERO)
	t_ataque += delta * (ritmo if estado == "coger" else 1.0)
	if estado == "coger":
		if johnny and t_ataque < APUNTA:
			mirar_hacia(johnny.global_position - global_position)
			apuntar(johnny)
			poner_animacion("ataque")
		coger_aire(delta)
		if t_ataque >= AVISO:
			estado = "soplar"
			t_ataque = 0.0
			sprite.pause()
			escupir(johnny)
	elif estado == "soplar":
		sprite.frame = SOPLA + int(t_ataque * 8.0) % 2
		if t_ataque >= DURA:
			estado = "andar"
			espera = randf_range(ESPERA, ESPERA + 0.5) / ritmo   # (con la mejora del VD-7, menos)


# Dónde tiene la máscara ahora, desde su centro
func boca() -> Vector2:
	var izquierda := direccion.ends_with("o")
	var b: Vector2 = BOCA[direccion.left(-1) + "e" if izquierda else direccion]
	return Vector2(-b.x, b.y) if izquierda else b


# De dónde sale la bola, por el suelo: lo que la máscara se adelanta a su cuerpo (lo que está más alta es altura). Con una
# pared o un mueble en medio, de su cuerpo: que no le salga al otro lado
func salida() -> Vector2:
	var a := global_position + Vector2(boca().x, 0)
	var rayo := PhysicsRayQueryParameters2D.create(global_position, a, 1)
	return a if a == global_position or get_world_2d().direct_space_state.intersect_ray(rayo).is_empty() else global_position


# Apunta a Johnny, sin torcerse demasiado de hacia donde mira el dibujo
func apuntar(johnny: Node2D) -> void:
	var mira := DIRS.find(direccion) * PI / 4.0
	var hacia := (johnny.global_position - salida()).angle()
	angulo = mira + clampf(angle_difference(mira, hacia), -GIRA, GIRA)


func escupir(johnny: Node2D) -> void:
	var bola := BolaMascara.new()
	bola.dueno = self
	bola.desde = salida()
	bola.alto = -boca().y
	bola.velocidad = Vector2.from_angle(angulo) * VELOCIDAD_BOLA
	bola.dano = DANO
	bola.quema = QUEMA
	bola.hacia_arriba = direccion.begins_with("n")
	if johnny:
		bola.baja_en = maxf(bola.desde.distance_to(johnny.global_position), 60.0)
	get_parent().add_child(bola)
	Sonido.tocar("fuego")
	Luz.destello(get_parent(), bola.desde + Vector2(0, -bola.alto), 110.0, 0.25, 0.6)


# Coge aire: chispas que van hacia la máscara
func coger_aire(delta: float) -> void:
	if randf() < 40.0 * delta:
		var de := Vector2.from_angle(angulo + randf_range(-0.9, 0.9)) * randf_range(26.0, 44.0)
		Particulas.soltar(self, global_position + boca() + de, -de * 3.0, Llamas.FUEGO[randi() % 4], 2, 0.3)


# Un golpe le quita vida, pero no le corta el ataque
func encogerse() -> void:
	if estado == "coger" or estado == "soplar":
		velocity = Vector2.ZERO
		return
	super()


# Cae ardiendo y acaba en ceniza, como los que mueren quemados (quemado.gd)
func caer_muerto() -> void:
	arder_t = 1.0
	super()
	arder_t = 0.0
