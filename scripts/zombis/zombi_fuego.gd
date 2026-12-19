# El durmiente de fuego (19 dic, lo pidió el dueño): el personal del laboratorio de Torre Velaria, mutado dentro de su traje blanco,
# que le arde por dentro. Echa una llamarada por la máscara de gas (llamarada_mascara.gd). De momento solo está en la sala
# de pruebas (F9); saldrá en el laboratorio con la fuga del mutágeno.
#   - Persigue a Johnny. En cuanto le ve y le tiene a tiro (A_TIRO), se planta, echa el cuerpo atrás y coge aire: AVISO
#     segundos, con chispas que se le van metiendo en la máscara. Hasta APUNTA le sigue con la mirada; después, ya no gira.
#   - Sopla DURA segundos. El fuego le quita DANO y le deja ardiendo un poco (QUEMA); rodando se cruza sin que le pase
#     nada, y las paredes y los muebles lo paran.
#   - Descansa y vuelve a acercarse. No da zarpazos, ni siquiera pegado a Johnny: le sopla encima.
#   - Cogiendo aire o soplando, los golpes le quitan vida, pero no se lo cortan (el hielo, el rayo y el gas, sí).
#   - El fuego no le hace nada (inmune_fuego). Al morir cae ardiendo y se vuelve ceniza (quemado.gd).
# Números provisionales: se ajustan jugando.
extends Zombi

const A_TIRO := 165.0        # la llama llega algo más lejos (190): que no le baste con un paso atrás
const AVISO := 0.6           # (los seis primeros dibujos de su ataque, a 10 por segundo)
const APUNTA := 0.35
const DURA := 1.1
const ESPERA := 1.8          # de una llamarada a otra (y hasta medio segundo más, al azar)
const DANO := 10
const QUEMA := {"fuego": {"dps": 6.0, "despues": 1.0}}
const GIRA := 0.45           # lo que se puede apartar la llama de hacia donde mira su dibujo (radianes)
const PEGADO := 26.0         # pegado a él, la llama da aunque no pase justo por encima
const SOPLA := 6             # desde qué dibujo de su ataque sopla (los dos últimos, en bucle)
# Dónde tiene la máscara en cada dirección, desde su centro (hacia la izquierda, en espejo)
const BOCA := {"s": Vector2(2, -39), "se": Vector2(22, -37), "e": Vector2(34, -39), "ne": Vector2(16, -49), "n": Vector2(0, -49)}
const LUMBRE := preload("res://escenas/personajes/lumbre.gdshader")

var inmune_fuego := true     # lo miran proyectil.gd, armas_creadas.gd, llamarada.gd y contagiar (zombi.gd)
var fuego_propio := true     # (quemado.gd: al morir, arde con las llamas de su dibujo)
var espera := 0.0
var t_ataque := 0.0
var llamarada: LlamaradaMascara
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
	llamarada = LlamaradaMascara.new()
	add_child(llamarada)


func _process(_delta: float) -> void:
	lumbre.animation = sprite.animation
	lumbre.frame = sprite.frame
	# congelado no arde; muerto, se va apagando con su luz
	lumbre.visible = congelado <= 0.0 and llamas.fuerza > 0.0
	lumbre.self_modulate.a = llamas.fuerza


func _physics_process(delta: float) -> void:
	espera -= delta
	super(delta)
	if estado != "soplar":
		llamarada.apagar()   # (le han cortado el soplido o ha acabado)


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
	if ve and distancia_a(johnny) < A_TIRO * 0.6:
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
			llamarada.encender(llamarada.angulo)
			Sonido.tocar("llamarada")
	elif estado == "soplar":
		sprite.frame = SOPLA + int(t_ataque * 8.0) % 2
		if johnny:
			quemar_a(johnny)
		if t_ataque >= DURA:
			estado = "andar"
			espera = randf_range(ESPERA, ESPERA + 0.5) / ritmo   # (con la mejora del VD-7, menos)


# Pone la llamarada en la boca y apuntando al cuerpo de Johnny, sin torcerse demasiado de hacia donde mira el dibujo
func apuntar(johnny: Node2D) -> void:
	var izquierda := direccion.ends_with("o")
	var boca: Vector2 = BOCA[direccion.left(-1) + "e" if izquierda else direccion]
	llamarada.position = Vector2(-boca.x, boca.y) if izquierda else boca
	# mirando hacia arriba, el fuego sale por detrás de él; si no, por delante de todo
	var detras := direccion.begins_with("n")
	llamarada.z_index = 0 if detras else 1
	llamarada.show_behind_parent = detras
	move_child(llamarada, sprite.get_index() if detras else -1)
	var mira := DIRS.find(direccion) * PI / 4.0
	var hacia := (pecho(johnny) - llamarada.global_position).angle()
	llamarada.angulo = mira + clampf(angle_difference(mira, hacia), -GIRA, GIRA)


func pecho(johnny: Node2D) -> Vector2:
	return johnny.global_position + Vector2(0, -12)


func quemar_a(johnny: Node2D) -> void:
	var hacia := johnny.global_position - global_position
	var pegado: bool = hacia.length() < radio + johnny.RADIO + PEGADO \
		and absf(angle_difference(hacia.angle(), llamarada.angulo)) < PI / 2.0
	if not (pegado or llamarada.da_a(pecho(johnny), johnny.RADIO * 0.7)) or not se_ve(johnny):
		return
	if johnny.has_method("ignifugo"):   # (a la skin del bombero, el fuego no le hace nada)
		if johnny.ignifugo() or johnny.invulnerable > 0.0:
			return
		Estados.pisar(johnny.pisando, QUEMA)
	johnny.recibir_dano(DANO, self)


# Coge aire: chispas que van hacia la máscara
func coger_aire(delta: float) -> void:
	if randf() < 40.0 * delta:
		var de := Vector2.from_angle(llamarada.angulo + randf_range(-0.9, 0.9)) * randf_range(26.0, 44.0)
		Particulas.soltar(self, llamarada.global_position + de, -de * 3.0, Llamas.FUEGO[randi() % 4], 2, 0.3)


# Un golpe le quita vida, pero no le corta la llamarada
func encogerse() -> void:
	if estado == "coger" or estado == "soplar":
		velocity = Vector2.ZERO
		return
	super()


# Cae ardiendo y acaba en ceniza, como los que mueren quemados (quemado.gd)
func caer_muerto() -> void:
	llamarada.apagar()
	arder_t = 1.0
	super()
	arder_t = 0.0
