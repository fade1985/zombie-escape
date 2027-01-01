# El zombi de tentáculos: muy lento. Cuando tiene a Johnny a tiro, apunta hacia donde está AHORA y, al rato, le da con los
# cuatro tentáculos de la espalda: si Johnny se ha apartado, falla.
# Desde el 1 ene, con dibujo de 48 px como los demás durmientes (zombi-tentaculos, tools/durmiente_tentaculos_48.py).
# El ataque es el de su dibujo, sin nada más (el dueño; antes se pintaba aparte un tentáculo largo que llegaba a 220): llega
# hasta donde llegan los tentáculos dibujados. Va al ritmo del aviso: mientras avisa los echa atrás y, al dar el golpe, los
# lanza hacia delante.
# El aviso es su luz (antes, flechas rojas en el suelo): los tentáculos se van encendiendo en morado mientras espera (hasta
# ESPERANDO), se acaban de encender al echarlos atrás, lucen a tope al dar el golpe y se apagan al recogerlos, y vuelta a empezar
# ("carga", de 0 a 1).
# Le protege un campo de fuerza (campo_fuerza.gd; 1 ene, el dueño): las armas a distancia y las especiales chocan en él y no
# le hacen nada (bala.gd, granada_40.gd, explosion.gd y llamarada.gd, con frena_armas). Los golpes y los arrojables, sí.
extends "res://scripts/zombis/zombi_ojos.gd"

const LARGO := 78.0         # hasta dónde llegan sus tentáculos (medido en el dibujo del golpe)
const ABANICO := 0.8        # lo que barren a cada lado de hacia donde apunta (en radianes, unos 45 grados)
const AVISO := 0.35         # segundos de aviso antes del golpe
const LATIGAZO := 0.35      # lo que dura el golpe (el daño, al empezar)
const ESPERA := 0.3         # entre un latigazo y el siguiente
const DANO_LATIGAZO := 15
const PARARSE := 60.0       # a esta distancia ya no se acerca más: ataca desde ahí
const IMPACTO := 4          # el fotograma del ataque en que lanza los tentáculos (antes, los echa atrás)
const ESPERANDO := 0.35     # lo encendidos que llegan a estar los tentáculos antes de avisar
const LUCE := 0.7           # lo que ilumina alrededor en el golpe (1: como el núcleo del inestable)
const SE_APAGA := 6.0       # lo deprisa que se apagan tras el golpe (por segundo)
const CAMPO_RADIO := 62.0   # el campo de fuerza, tal como se ve...
const CAMPO_ALTO := -14.0   # ...y a qué altura tiene el centro

var espera := 0.0
var t_ataque := 0.0
var angulo := 0.0   # hacia dónde va el latigazo (se fija al empezar el aviso)
var carga := 0.0    # lo encendidos que están los tentáculos, de 0 a 1
var campo: CampoFuerza


func _ready() -> void:
	super()
	espera = randf_range(0.4, 0.9)
	ojos.self_modulate.g = 0.0   # (apagados)


func _physics_process(delta: float) -> void:
	espera -= delta
	super(delta)
	cargar(delta)


# La luz de los tentáculos: se carga poco a poco entre un golpe y el siguiente, acaba de encenderse en el aviso y, tras
# el golpe, se apaga. Con la del aviso, además, ilumina la habitación
func cargar(delta: float) -> void:
	if estado == "muerto" or congelado > 0.0:
		carga = 0.0
	elif estado == "aviso":
		carga = maxf(carga, lerpf(ESPERANDO, 1.0, clampf(t_ataque / AVISO, 0.0, 1.0)))
	elif estado == "latigazo":   # (a tope al dar, y se va apagando mientras los recoge)
		carga = 1.0 if t_ataque < LATIGAZO / 2.0 else move_toward(carga, 0.0, SE_APAGA * delta)
	else:
		var toca := 0.0 if dormido else ESPERANDO * (1.0 - clampf(espera * ritmo / ESPERA, 0.0, 1.0))
		carga = move_toward(carga, toca, SE_APAGA * delta)
	ojos.self_modulate.g = carga
	if carga > ESPERANDO:
		var k := (carga - ESPERANDO) / (1.0 - ESPERANDO)
		lucir(k, k * LUCE)
	else:
		apagar()


func morir() -> void:
	super()
	carga = 0.0
	apagar()


func andar(delta: float, johnny: Node2D) -> void:
	var ve := se_ve(johnny) and not en_puerta()
	var distancia := distancia_a(johnny)
	if ve and espera <= 0.0 and distancia < LARGO + johnny.RADIO:
		# Apunta a donde está Johnny ahora mismo
		estado = "aviso"
		t_ataque = 0.0
		angulo = (johnny.global_position - global_position).angle()
		mirar_hacia(Vector2.from_angle(angulo))
		# El ataque no corre solo: cada fotograma lo elige estado_propio, al ritmo del aviso
		poner_animacion("ataque", true)
		sprite.pause()
		return
	if ve and distancia < PARARSE:
		pedir_velocidad(Vector2.ZERO)
		mirar_hacia(johnny.global_position - global_position)
		poner_animacion("reposo")
		return
	ir_hacia(delta, camino_hacia(johnny.global_position), velocidad)


func estado_propio(delta: float, johnny: Node2D) -> void:
	pedir_velocidad(Vector2.ZERO)
	t_ataque += delta
	if estado == "aviso":
		# Mientras se acaba de encender, echa los tentáculos atrás (los fotogramas de antes del impacto) y tiembla
		sprite.frame = mini(int(t_ataque / AVISO * IMPACTO), IMPACTO - 1)
		sprite.position.x = randf_range(-1.0, 1.0)
		if t_ataque >= AVISO:
			estado = "latigazo"
			t_ataque = 0.0
			sprite.position.x = 0.0
			sprite.frame = IMPACTO
			Sonido.tocar("latigazo")
			if johnny != null and johnny.vivo and alcanza(johnny):
				johnny.recibir_dano(DANO_LATIGAZO, self)
	elif estado == "latigazo":
		# Los lanza en el primer instante y los recoge mientras dura el golpe
		var resto := sprite.sprite_frames.get_frame_count(sprite.animation) - IMPACTO
		sprite.frame = IMPACTO + mini(int(t_ataque / LATIGAZO * resto), resto - 1)
		if t_ataque >= LATIGAZO:
			estado = "andar"
			espera = ESPERA / ritmo   # (con la mejora del VD-7, menos)


# ¿Le dan los tentáculos? Si está a su alcance, hacia donde apuntó y sin una pared en medio (pegado a él, también de lado)
func alcanza(johnny: Node2D) -> bool:
	var hacia: Vector2 = johnny.global_position - global_position
	if hacia.length() > LARGO + johnny.RADIO or not se_ve(johnny):
		return false
	return hacia.length() < radio + johnny.RADIO + 4.0 or absf(angle_difference(angulo, hacia.angle())) <= ABANICO


func recibir_golpe(cantidad: int, fuerza: Vector2) -> void:
	sprite.position.x = 0.0
	super(cantidad, fuerza)


# ── El campo de fuerza ──

# Las armas a distancia y las especiales no le hacen nada (lo miran bala.gd, explosion.gd, llamarada.gd y armas_creadas.gd, con
# CampoFuerza.protege). En el garaje del reto del día «Sin cuerpo a cuerpo» no lleva campo: sin arrojables no se le podría matar
func frena_armas() -> bool:
	return not Garaje.prohibido("fregona")


# El campo, tal como se ve: bala.gd y granada_40.gd lo miran para chocar en su borde, como en la burbuja del jefe de bomberos
func centro_burbuja() -> Vector2:
	return global_position + Vector2(0, CAMPO_ALTO)


func radio_burbuja() -> float:
	return CAMPO_RADIO


func escudo_toca(p: Vector2) -> bool:
	return estado != "muerto" and frena_armas() and p.distance_to(centro_burbuja()) < CAMPO_RADIO


# Los colores del rebote de las balas, de blanco a oscuro como pide impacto.gd
func colores_escudo() -> Array:
	return [Color.WHITE, Color("#ead6ff"), Color("#be6eff"), Color("#8a3ff0"), Color("#4f1e96")]


# Algo ha chocado en "p" (un punto de su borde, tal como se ve): ahí se enciende. Y si dormía, se despierta
func onda_en(p: Vector2) -> void:
	if estado == "muerto":
		return
	if dormido:
		despertar()
	if campo == null:
		campo = CampoFuerza.new()
		campo.radio = CAMPO_RADIO
		campo.position = Vector2(0, CAMPO_ALTO)
		add_child(campo)
	campo.chocar(p - centro_burbuja())
