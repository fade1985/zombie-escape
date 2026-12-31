# La masa de mutágeno de la Zona de residuos de Torre Velaria (31 dic, idea del dueño): lo que se escapaba de los contenedores se ha
# juntado y quiere atrapar a la limpiadora (supervivientes/masa_residuos.gd). También se saca suelta en F9.
#   - Cada vez que pierde un cuarto de su vida, se divide en dos más pequeñas: 1, 2, 4 y 8 (TAMANOS). Las ocho últimas ya se matan del
#     todo. Cuanto más pequeñas, más deprisa andan y atacan, pero con menos vida y menos daño.
#   - Un golpe la divide una sola vez, por fuerte que sea, y recién dividida no le entra nada (PROTEGIDA): así un escopetazo no la
#     parte tres veces de golpe. Congelada o de un golpe mortal, tampoco se muere: se divide.
#   - Ataca con un lengüetazo: se aplasta y aprieta los dientes (el aviso) y suelta la lengua en una de ocho direcciones. Se esquiva
#     apartándose. Llega justo hasta donde se ve la punta (PUNTAS).
#   - Las grandes pesan: los golpes no las paran. Todas se estrechan para pasar por las puertas y se amoldan a lo que tienen a los lados.
# Mientras aporrea la puerta (aporrea), no hace caso de Johnny hasta que le pega o se le arrima.
# La primera es algo más alta que el durmiente grande de los especímenes (160 unidades contra 150) y bastante más ancha (el dueño).
# Su dibujo, de GPT (cuatro tamaños de frente), y todas sus animaciones, de PixelLab (el dueño: nada movido por código): masa-0.png a
# masa-3.png (tools/masa_hoja.py). El dibujo de zombi que hereda no se ve.
class_name ZombiMasa
extends Zombi

signal dividida

const HOJAS := [preload("res://assets/sprites/masa-0.png"), preload("res://assets/sprites/masa-1.png"),
	preload("res://assets/sprites/masa-2.png"), preload("res://assets/sprites/masa-3.png")]
const CUERPO := preload("res://escenas/personajes/masa.gdshader")
const LUMBRE := preload("res://escenas/personajes/masa_lumbre.gdshader")
# vida, velocidad, daño, radio (donde se le da), aviso del lengüetazo y espera entre uno y otro; y del dibujo, en píxeles: medio ancho y
# alto, la casilla de su hoja, en qué fila de ella pisa y a cuánto quedan del centro las dos en que se parte. "pie": lo que bajan sus
# pies del centro, en unidades
const TAMANOS := [
	{"vida": 400, "velocidad": 48.0, "dano": 24, "radio": 60.0, "aviso": 0.95, "espera": 1.8,
		"medio": 57, "alto": 82, "celda": Vector2(192, 145), "pisa": 110, "parte": 42, "pie": 40.0},
	{"vida": 200, "velocidad": 72.0, "dano": 16, "radio": 43.0, "aviso": 0.75, "espera": 1.4,
		"medio": 40, "alto": 61, "celda": Vector2(156, 91), "pisa": 77, "parte": 31, "pie": 33.0},
	{"vida": 100, "velocidad": 100.0, "dano": 10, "radio": 31.0, "aviso": 0.58, "espera": 1.1,
		"medio": 29, "alto": 45, "celda": Vector2(126, 82), "pisa": 66, "parte": 24, "pie": 27.0},
	{"vida": 50, "velocidad": 130.0, "dano": 6, "radio": 24.0, "aviso": 0.42, "espera": 0.8,
		"medio": 22, "alto": 35, "celda": Vector2(116, 86), "pisa": 56, "parte": 0, "pie": 23.0}]
# Hasta dónde llega la punta de la lengua desde los pies, en píxeles (lo imprime tools/masa_hoja.py): este, sureste, sur, suroeste,
# oeste, noroeste, norte y noreste
const PUNTAS := [[84, 84, 16, 47, 71, 104, 96, 83], [58, 39, 9, 35, 76, 76, 70, 69], [58, 47, 14, 47, 58, 76, 60, 76], [56, 40, 27, 40, 56, 69, 55, 69]]
# Las filas de la hoja: reposo, andar, dividirse (en la pequeña, morir) y los lengüetazos, en el orden de PUNTAS. Las dos pequeñas no
# tienen los de la izquierda: son los de la derecha en espejo
const FILAS_LENGUA := [3, 4, 5, 9, 8, 10, 7, 6]
const ESPEJOS := {3: 1, 4: 0, 5: 7}
const PARTE := 0.25          # la parte de su vida que tiene que perder para dividirse
const PROTEGIDA := 0.35
const CHOQUE_MAX := 24.0     # contra las paredes choca como mucho con esto (si no, no cabría por las puertas)
const APUNTA := 0.6          # la parte del aviso en la que aún le sigue; después, ya no gira
const SACA := 0.05           # el lengüetazo: lo que tarda en salir la lengua, lo que está fuera y lo que tarda en recogerla
const FUERA := 0.22
const RECOGE := 0.2
const ABRE := 0.42           # lo que abarca a cada lado, en radianes
const PARTIRSE := 0.6        # lo que tarda en dividirse
const SE_ENTERA := 130.0     # aporreando la puerta: a qué distancia (de su borde) deja de hacerlo
const EMBISTE := 1.5         # cada cuánto le da a la puerta
const ESTRECHA_MAX := 0.42   # lo menos que se queda de ancha, sobre lo suyo
const OSCURO := Color("#52267a")
const MEDIO := Color("#7a3dc8")
const CLARO := Color("#a35cff")

var nivel := 0
var aporrea: Node2D = null   # la puerta que intenta echar abajo
var embiste := 0.0
var protegida := 0.0
var espera := 0.6
var t_ataque := 0.0
var angulo := 0.0
var dado := false
var lados := Vector2.ONE     # el sitio que tiene a la izquierda y a la derecha, sobre su medio ancho (medir_lados)
var blanco := 0.0            # el destello de un golpe
var cae := 0.0               # muriéndose: de 0 a 1, lo que lleva derretida
var dibujo: Sprite2D
var lumbre: Sprite2D         # lo que se ve de ella a oscuras
var puesto := {}             # lo último que se le ha dicho al dibujo (poner)


func _ready() -> void:
	super()
	sprite.visible = false
	$Choque.shape = CircleShape2D.new()   # (la suya: la de la escena la comparten todos)
	dibujo = Sprite2D.new()
	lumbre = Sprite2D.new()
	for s in [dibujo, lumbre]:
		s.region_enabled = true
		s.scale = Vector2(2, 2)
		s.material = ShaderMaterial.new()
		s.material.shader = CUERPO if s == dibujo else LUMBRE
		add_child(s)
	poner_nivel(nivel)


func poner_nivel(n: int) -> void:
	nivel = n
	var d: Dictionary = TAMANOS[n]
	vida_max = d.vida
	vida = d.vida
	velocidad = d.velocidad
	dano = d.dano
	radio = d.radio
	altura = d.alto * 2.0 - d.pie
	empuje = 1.0 if n == TAMANOS.size() - 1 else 0.0
	agente.max_speed = velocidad
	agente.radius = radio + 4.0
	$Choque.shape.radius = minf(radio, CHOQUE_MAX)
	$Sombra.ancho = d.medio * 3.6
	$Sombra.alto = d.medio * 0.8
	$Sombra.position.y = d.pie - 4.0
	$Sombra.queue_redraw()
	for s in [dibujo, lumbre]:
		s.texture = HOJAS[n]
		s.region_rect = Rect2(Vector2.ZERO, d.celda)
		s.offset = Vector2(0, d.celda.y / 2.0 - d.pisa)
		s.position.y = d.pie
	for hijo in get_children():
		if hijo.get_script() == BARRA:
			hijo.alto = altura + 8.0
			hijo.antes = -1.0


func _process(delta: float) -> void:
	blanco -= delta
	poner_dibujo()


func _physics_process(delta: float) -> void:
	protegida -= delta
	espera -= delta * ritmo
	medir_lados(delta)
	if aporrea != null:
		aporrear(delta)
		return
	super(delta)


# Es de baba: no se mete en las paredes, se amolda. Mira cuánto sitio tiene a cada lado, hasta su medio ancho, y se ensancha o se
# estrecha poco a poco. Así pasa por las puertas, y la puerta que aporrea la toca justo por el borde
func medir_lados(delta: float) -> void:
	if estado == "muerto":
		return
	var medio: float = TAMANOS[nivel].medio * 2.0
	var hay := Vector2.ONE
	for i in 2:
		var rayo := PhysicsRayQueryParameters2D.create(global_position, global_position + Vector2(medio * (i * 2 - 1), 0), 1)
		var toca := get_world_2d().direct_space_state.intersect_ray(rayo)
		if not toca.is_empty():
			hay[i] = maxf(absf(toca.position.x - global_position.x) / medio, ESTRECHA_MAX)
	if estado == "latigo" and rumbo_lengua() in [0, 1, 7, 3, 4, 5]:   # (por el lado de la lengua, no)
		hay[1 if rumbo_lengua() in [0, 1, 7] else 0] = 1.0
	lados = lados.move_toward(hay, delta * 3.5)


# Dándole a la puerta, sin hacer caso de Johnny
func aporrear(delta: float) -> void:
	tiempo += delta
	medir_lados(delta)
	sufrir(delta)
	if estado == "muerto":
		return
	var johnny := get_tree().get_first_node_in_group("jugador")
	if not is_instance_valid(aporrea) or vida < vida_max or nivel > 0 \
			or (johnny and johnny.vivo and distancia_a(johnny) < radio + SE_ENTERA and se_ve(johnny)):
		aporrea = null
		espera = 0.7
		Sonido.tocar("rugido")
		return
	var antes := embiste
	embiste = fmod(embiste + delta, EMBISTE)
	angulo = 0.0 if aporrea.global_position.x > global_position.x else PI
	if antes < EMBISTE - RECOGE - FUERA and embiste >= EMBISTE - RECOGE - FUERA:
		aporrea.golpes = 0.45
		Sonido.tocar("chof")
		for i in 6:
			Particulas.soltar(self, aporrea.global_position + Vector2(randf_range(-10, 10), randf_range(-40, 10)),
				Vector2(randf_range(-80, 80), randf_range(-90, 20)), [MEDIO, CLARO][i % 2], 4.0, 0.5)


func andar(delta: float, johnny: Node2D) -> void:
	if diana:
		quedarse(delta, johnny)
		return
	var hacia: Vector2 = johnny.global_position - global_position
	var lejos: float = hacia.length() - radio - johnny.RADIO
	if hacia.length() < llega(hacia.angle()) + johnny.RADIO * 0.7 and se_ve(johnny):
		if espera <= 0.0:
			estado = "cargar"
			t_ataque = 0.0
			dado = false
			angulo = hacia.angle()
			return
		if lejos < 4.0:
			pedir_velocidad(Vector2.ZERO)
			return
	ir_hacia(delta, camino_hacia(johnny.global_position), velocidad)


# Hacia cuál de las ocho direcciones apunta (0, este; y de ahí, como las agujas del reloj)
func rumbo_lengua(a := angulo) -> int:
	return posmod(roundi(a / (PI / 4.0)), 8)


# Hasta dónde llega la lengua hacia ahí, desde su centro
func llega(a := angulo) -> float:
	var n := rumbo_lengua(a)
	var d: Dictionary = TAMANOS[nivel]
	return maxf(PUNTAS[nivel][n] * 2.0 + sin(n * PI / 4.0) * d.pie, radio + 8.0)


func estado_propio(delta: float, johnny: Node2D) -> void:
	pedir_velocidad(Vector2.ZERO)
	t_ataque += delta * (ritmo if estado == "cargar" else 1.0)
	if estado == "partir":
		if t_ataque >= PARTIRSE:
			partida_en_dos()
		return
	var aviso: float = TAMANOS[nivel].aviso
	if estado == "cargar":
		if johnny and t_ataque < aviso * APUNTA:
			angulo = (johnny.global_position - global_position).angle()
		if t_ataque >= aviso:
			estado = "latigo"
			t_ataque = 0.0
			Sonido.tocar("barrido")
	elif estado == "latigo":
		# le da en cuanto la lengua sale entera
		if not dado and t_ataque >= SACA:
			dado = true
			if johnny and johnny.vivo and a_tiro(johnny):
				johnny.recibir_dano(dano, self)
		if t_ataque >= SACA + FUERA + RECOGE:
			estado = "andar"
			espera = TAMANOS[nivel].espera * randf_range(0.85, 1.25)


func a_tiro(johnny: Node2D) -> bool:
	var hacia := johnny.global_position - global_position
	return hacia.length() < llega() + johnny.RADIO and se_ve(johnny) \
		and (hacia.length() < radio + johnny.RADIO or absf(angle_difference(rumbo_lengua() * PI / 4.0, hacia.angle())) < ABRE)


# ═════════════ Dividirse ═════════════

func inmune() -> bool:
	return protegida > 0.0 or estado == "partir"


func avisar_inmune() -> void:
	pass   # (es un instante: sin cartel)


func recibir_golpe(cantidad: int, fuerza: Vector2) -> void:
	if not inmune():
		blanco = 0.07
	super(cantidad, fuerza)
	mirar_si_se_divide()


func herir(cantidad: float, color := Color.WHITE) -> void:
	super(cantidad, color)
	mirar_si_se_divide()


func mirar_si_se_divide() -> void:
	if not estado in ["muerto", "partir"] and nivel < TAMANOS.size() - 1 and vida <= vida_max * (1.0 - PARTE):
		dividirse()


# Las grandes no se mueren: se dividen
func morir() -> void:
	if nivel < TAMANOS.size() - 1 and not diana:
		dividirse()
		return
	super()


# Se estira y se parte por la mitad (la fila "dividirse" de su hoja); al acabar, son dos (partida_en_dos)
func dividirse() -> void:
	aporrea = null
	if congelado > 0.0:
		congelado = 0.0
		aturdido = 0.0
		deshelar()
	vida = maxi(vida, 1)
	estado = "partir"
	t_ataque = 0.0
	velocity = Vector2.ZERO
	Sonido.tocar("chof")
	Particulas.reventon(self, global_position, MEDIO, 14, radio, true, OSCURO, get_parent())
	Mancha.sangre(get_parent(), position + Vector2(0, TAMANOS[nivel].pie), radio * 0.7, OSCURO)


# Ella pasa a ser una de las dos, y la otra es nueva: cada una, donde acaba de dibujarse (o donde le deja la pared)
func partida_en_dos() -> void:
	var antes: Dictionary = TAMANOS[nivel]
	var baja := Vector2(0, antes.pie - TAMANOS[nivel + 1].pie)
	var centro := position
	var cabe := []
	for lado in [-1.0, 1.0]:
		var mas: float = antes.parte * 2.0 + CHOQUE_MAX
		var rayo := PhysicsRayQueryParameters2D.create(global_position, global_position + Vector2(lado * mas, 0), 1)
		var toca := get_world_2d().direct_space_state.intersect_ray(rayo)
		cabe.append(antes.parte * 2.0 if toca.is_empty() else maxf(absf(toca.position.x - global_position.x) - CHOQUE_MAX, 0.0))
	poner_nivel(nivel + 1)
	Sonido.tocar("chof")
	var partida := get_tree().current_scene
	if not partida.has_method("meter_zombi"):
		separarse(Vector2.LEFT)
		return
	var otra: ZombiMasa = partida.meter_zombi("masa", centro + baja + Vector2(cabe[1], 0))
	position = centro + baja - Vector2(cabe[0], 0)
	otra.poner_nivel(nivel)
	separarse(Vector2.LEFT)
	otra.separarse(Vector2.RIGHT)
	dividida.emit()


func separarse(hacia: Vector2) -> void:
	protegida = PROTEGIDA
	espera = randf_range(0.5, 1.1)
	estado = "golpe"   # (se desliza y frena, como con un golpe; zombi.gd)
	poner_animacion("reposo")
	velocity = hacia * 150.0


# Un golpe solo para a las más pequeñas
func encogerse() -> void:
	if nivel < TAMANOS.size() - 1 or estado in ["cargar", "latigo", "partir"]:
		return
	estado = "golpe"


# Se queda en un charco (la mancha la pone partida.sangre)
func caer_muerto() -> void:
	Sonido.tocar("chof")
	if arder_t > 0.0 and llamas:
		llamas.visible = false
	Particulas.reventon(self, global_position, MEDIO, 10, radio, false, OSCURO, get_parent())
	create_tween().tween_property(self, "cae", 1.0, 1.1)


func reventar_hielo() -> void:
	super()
	for n in [dibujo, lumbre]:
		n.visible = false


# ═════════════ El dibujo ═════════════

# La casilla que toca ahora (fotograma y fila) y si va en espejo
func casilla_de_ahora() -> Array:
	if cae > 0.0 or estado == "muerto":
		return [Vector2(mini(int(cae * 2.0 * 12.0), 11) if nivel == 3 else 0, 2 if nivel == 3 else 0), 1.0]
	if estado == "partir":
		return [Vector2(mini(int(t_ataque / PARTIRSE * 12.0), 11), 2), 1.0]
	var foto := -1
	if estado == "cargar":
		foto = mini(int(t_ataque / TAMANOS[nivel].aviso * 4.0), 3)
	elif estado == "latigo":
		foto = foto_de_lengua(t_ataque)
	elif aporrea != null:   # (a la puerta le da a lengüetazos)
		var pega := EMBISTE - SACA - FUERA - RECOGE
		foto = foto_de_lengua(embiste - pega) if embiste >= pega else mini(int(embiste / pega * 4.0), 3)
	if foto >= 0:
		var n := rumbo_lengua()
		var vuelve: bool = nivel >= 2 and n in ESPEJOS
		return [Vector2(foto, FILAS_LENGUA[ESPEJOS[n] if vuelve else n]), -1.0 if vuelve else 1.0]
	var anda: bool = estado == "andar" and velocity.length() > 8.0
	return [Vector2(int(tiempo * (8.0 + nivel * 2.0 if anda else 7.0)) % 8, 1 if anda else 0), 1.0]


func foto_de_lengua(t: float) -> int:
	if t < SACA:
		return 4
	if t < SACA + FUERA:
		return 5 + mini(int((t - SACA) / FUERA * 3.0), 2)
	return 8 + mini(int((t - SACA - FUERA) / RECOGE * 3.0), 2)


func poner_dibujo() -> void:
	var d: Dictionary = TAMANOS[nivel]
	var ahora := casilla_de_ahora()
	var tinte := Color.WHITE
	if congelado > 0.0:
		tinte = HIELO
	elif blanco > 0.0:
		tinte = Color(2.2, 2.2, 2.2)
	elif arder_t > 0.0:
		tinte = Color("#ffb070")
	elif con_acido():
		tinte = Color("#b8ff90")
	tinte.a = 1.0 - maxf(0.0, cae - 0.7) / 0.3   # el charco se va
	poner("celda", d.celda)
	if congelado <= 0.0:   # (congelada, se queda como estaba)
		poner("casilla", ahora[0])
		poner("espejo", ahora[1])
	poner("ancho", 1.0 if estado == "partir" else (lados.x + lados.y) / 2.0)
	poner("corre", 0.0 if estado == "partir" else roundf(d.medio * (lados.y - lados.x) / 2.0))
	poner("tinte", tinte)


# Solo lo que cambia: decirle algo al dibujo cuesta en la web
func poner(que: String, valor: Variant) -> void:
	if puesto.get(que) == valor:
		return
	puesto[que] = valor
	for s in [dibujo, lumbre]:
		s.material.set_shader_parameter(que, valor)
