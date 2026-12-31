# La masa de mutágeno de la Zona de residuos de Torre Velaria (31 dic, idea del dueño): lo que se escapaba de los contenedores se ha
# juntado y quiere atrapar a la limpiadora (supervivientes/masa_residuos.gd). También se saca suelta en F9.
#   - Cada vez que pierde un cuarto de su vida, se divide en dos más pequeñas: 1, 2, 4 y 8 (TAMANOS). Las ocho últimas ya se matan del
#     todo. Cuanto más pequeñas, más deprisa andan y atacan, pero con menos vida y menos daño.
#   - Un golpe la divide una sola vez, por fuerte que sea, y recién dividida no le entra nada (PROTEGIDA): así un escopetazo no la
#     parte tres veces de golpe. Congelada o de un golpe mortal, tampoco se muere: se divide.
#   - Ataca con un lengüetazo: se echa atrás y asoma la lengua hacia Johnny (el aviso) y la suelta en línea recta. Se esquiva apartándose.
#   - Las grandes pesan: los golpes no las paran. Todas se estrechan para pasar por las puertas y se amoldan a lo que tienen a los lados.
# Mientras aporrea la puerta (aporrea), no hace caso de Johnny hasta que le pega o se le arrima.
# La primera es algo más alta que el durmiente grande de los especímenes (160 unidades contra 150) y bastante más ancha (el dueño).
# Su dibujo, de GPT (tools/masa_gpt.py): cuatro tamaños de frente (masa.png) y la lengua (masa-lengua.png). El de zombi que hereda no se ve.
class_name ZombiMasa
extends Zombi

signal dividida

const HOJA := preload("res://assets/sprites/masa.png")
const LENGUA := preload("res://assets/sprites/masa-lengua.png")
const CUERPO := preload("res://escenas/personajes/masa.gdshader")
const LUMBRE := preload("res://escenas/personajes/masa_lumbre.gdshader")
# vida, velocidad, daño, radio (donde se le da), aviso del lengüetazo, espera entre uno y otro y lo que alcanza (desde su radio); y del
# dibujo, en píxeles: medio ancho, alto, dónde tiene la boca (desde los pies) y lo que mide la lengua. "pie": lo que bajan sus pies del centro
const TAMANOS := [
	{"vida": 400, "velocidad": 48.0, "dano": 24, "radio": 60.0, "aviso": 0.95, "espera": 1.8, "alcanza": 90.0,
		"medio": 57, "alto": 82, "boca": Vector2(5, -47), "lengua": Vector2(152, 22), "pie": 40.0},
	{"vida": 200, "velocidad": 72.0, "dano": 16, "radio": 43.0, "aviso": 0.75, "espera": 1.4, "alcanza": 74.0,
		"medio": 40, "alto": 61, "boca": Vector2(4, -32), "lengua": Vector2(116, 17), "pie": 33.0},
	{"vida": 100, "velocidad": 100.0, "dano": 10, "radio": 31.0, "aviso": 0.58, "espera": 1.1, "alcanza": 58.0,
		"medio": 29, "alto": 45, "boca": Vector2(1, -22), "lengua": Vector2(92, 14), "pie": 27.0},
	{"vida": 50, "velocidad": 130.0, "dano": 6, "radio": 24.0, "aviso": 0.42, "espera": 0.8, "alcanza": 46.0,
		"medio": 22, "alto": 35, "boca": Vector2(3, -16), "lengua": Vector2(77, 12), "pie": 23.0}]
const CELDA := Vector2(152, 104)      # la casilla de la hoja (masa.gdshaderinc)
const CELDA_LENGUA := Vector2(152, 22)
const PARTE := 0.25          # la parte de su vida que tiene que perder para dividirse
const PROTEGIDA := 0.35
const CHOQUE_MAX := 24.0     # contra las paredes choca como mucho con esto (si no, no cabría por las puertas)
const APUNTA := 0.6          # la parte del aviso en la que aún le sigue; después, ya no gira
const LATIGO := 0.26         # lo que dura el lengüetazo
const ABRE := 0.42           # lo que abarca a cada lado, en radianes
const SE_ENTERA := 130.0     # aporreando la puerta: a qué distancia (de su borde) deja de hacerlo
const EMBISTE := 1.1         # cada cuánto le da a la puerta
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
var lengua: Node2D


func _ready() -> void:
	super()
	sprite.visible = false
	$Choque.shape = CircleShape2D.new()   # (la suya: la de la escena la comparten todos)
	dibujo = Sprite2D.new()
	lumbre = Sprite2D.new()
	for s in [dibujo, lumbre]:
		s.texture = HOJA
		s.hframes = TAMANOS.size()
		s.scale = Vector2(2, 2)
		s.offset = Vector2(0, -CELDA.y / 2.0)
		s.material = ShaderMaterial.new()
		s.material.shader = CUERPO if s == dibujo else LUMBRE
		add_child(s)
	lengua = Node2D.new()
	lengua.draw.connect(pintar_lengua)
	add_child(lengua)
	poner_nivel(nivel)


func poner_nivel(n: int) -> void:
	nivel = n
	var d: Dictionary = TAMANOS[n]
	vida_max = d.vida
	vida = d.vida
	velocidad = d.velocidad
	dano = d.dano
	radio = d.radio
	alcance = d.alcanza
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
		s.frame = n
		s.position.y = d.pie
		s.material.set_shader_parameter("cual", float(n))
	for hijo in get_children():
		if hijo.get_script() == BARRA:
			hijo.alto = altura + 8.0
			hijo.antes = -1.0


func _process(delta: float) -> void:
	blanco -= delta
	poner_forma()
	lengua.queue_redraw()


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
	if antes < EMBISTE * 0.5 and embiste >= EMBISTE * 0.5:
		aporrea.golpes = 0.45
		Sonido.tocar("chof")
		for i in 6:
			Particulas.soltar(self, aporrea.global_position + Vector2(randf_range(-10, 10), randf_range(-40, 10)),
				Vector2(randf_range(-80, 80), randf_range(-90, 20)), [MEDIO, CLARO][i % 2], 4.0, 0.5)


func andar(delta: float, johnny: Node2D) -> void:
	if diana:
		quedarse(delta, johnny)
		return
	var lejos: float = distancia_a(johnny) - radio - johnny.RADIO
	if lejos < alcance * 0.8 and se_ve(johnny):
		if espera <= 0.0:
			estado = "cargar"
			t_ataque = 0.0
			dado = false
			angulo = (johnny.global_position - global_position).angle()
			return
		if lejos < 6.0:
			pedir_velocidad(Vector2.ZERO)
			return
	ir_hacia(delta, camino_hacia(johnny.global_position), velocidad)


func estado_propio(delta: float, johnny: Node2D) -> void:
	pedir_velocidad(Vector2.ZERO)
	t_ataque += delta * (ritmo if estado == "cargar" else 1.0)
	var aviso: float = TAMANOS[nivel].aviso
	if estado == "cargar":
		if johnny and t_ataque < aviso * APUNTA:
			angulo = (johnny.global_position - global_position).angle()
		if t_ataque >= aviso:
			estado = "latigo"
			t_ataque = 0.0
			Sonido.tocar("barrido")
	elif estado == "latigo":
		# le da en cuanto llega a lo más largo
		if not dado and t_ataque >= LATIGO * 0.4:
			dado = true
			if johnny and johnny.vivo and a_tiro(johnny):
				johnny.recibir_dano(dano, self)
		if t_ataque >= LATIGO:
			estado = "andar"
			espera = TAMANOS[nivel].espera * randf_range(0.85, 1.25)


func a_tiro(johnny: Node2D) -> bool:
	var hacia := johnny.global_position - global_position
	return hacia.length() < radio + johnny.RADIO + alcance and se_ve(johnny) \
		and (hacia.length() < radio + johnny.RADIO or absf(angle_difference(angulo, hacia.angle())) < ABRE)


# ═════════════ Dividirse ═════════════

func inmune() -> bool:
	return protegida > 0.0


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
	if estado != "muerto" and nivel < TAMANOS.size() - 1 and vida <= vida_max * (1.0 - PARTE):
		dividirse()


# Las grandes no se mueren: se dividen
func morir() -> void:
	if nivel < TAMANOS.size() - 1 and not diana:
		dividirse()
		return
	super()


func dividirse() -> void:
	aporrea = null
	if congelado > 0.0:
		congelado = 0.0
		aturdido = 0.0
		deshelar()
	poner_nivel(nivel + 1)
	Sonido.tocar("chof")
	Particulas.reventon(self, global_position, MEDIO, 14, radio, true, OSCURO, get_parent())
	Mancha.sangre(get_parent(), position + Vector2(0, TAMANOS[nivel].pie), radio * 0.7, OSCURO)
	var hacia := Vector2.from_angle(randf() * TAU)
	var johnny := get_tree().get_first_node_in_group("jugador")
	if johnny:   # a los lados de donde está él, que no le caiga una encima
		hacia = (johnny.global_position - global_position).normalized().orthogonal()
	separarse(hacia)
	var partida := get_tree().current_scene
	if not partida.has_method("meter_zombi"):
		return
	var otra: ZombiMasa = partida.meter_zombi("masa", position - hacia * 12.0)
	otra.poner_nivel(nivel)
	otra.separarse(-hacia)
	dividida.emit()


func separarse(hacia: Vector2) -> void:
	protegida = PROTEGIDA
	espera = randf_range(0.5, 1.1)
	estado = "golpe"   # (se desliza y frena, como con un golpe; zombi.gd)
	poner_animacion("reposo")
	velocity = hacia * sqrt(2.0 * 900.0 * TAMANOS[nivel].medio * 1.7)   # (para acabar una al lado de la otra: zombi.gd frena a 900)


# Un golpe solo para a las más pequeñas
func encogerse() -> void:
	if nivel < TAMANOS.size() - 1 or estado in ["cargar", "latigo"]:
		return
	estado = "golpe"


# Se queda en un charco (la mancha la pone partida.sangre)
func caer_muerto() -> void:
	Sonido.tocar("chof")
	if arder_t > 0.0 and llamas:
		llamas.visible = false
	Particulas.reventon(self, global_position, MEDIO, 10, radio, false, OSCURO, get_parent())
	create_tween().tween_property(self, "cae", 1.0, 0.45)


func reventar_hielo() -> void:
	super()
	for n in [dibujo, lumbre, lengua]:
		n.visible = false


# ═════════════ El dibujo ═════════════

# Lo ancho, lo alto y lo ladeada que está en este momento
func poner_forma() -> void:
	var late := sin(tiempo * (3.0 + nivel)) * 0.035
	var ladea := 0.0
	if estado == "cargar":
		var k := minf(t_ataque / TAMANOS[nivel].aviso, 1.0)
		late -= 0.12 * k                                       # se estira y se echa atrás
		ladea = -cos(angulo) * 12.0 * k
	elif estado == "latigo":
		late += 0.1 * sin(minf(t_ataque / LATIGO, 1.0) * PI)    # y se vuelca hacia delante
		ladea = cos(angulo) * 10.0 * sin(minf(t_ataque / LATIGO, 1.0) * PI)
	elif aporrea != null and is_instance_valid(aporrea):
		# coge impulso y se echa contra la puerta
		var k := embiste / EMBISTE
		ladea = signf(aporrea.global_position.x - global_position.x) * (-14.0 * sin(k * TAU) if k < 0.5 else 12.0 * sin((k - 0.5) * TAU))
	var ancho := (lados.x + lados.y) / 2.0
	var talla := Vector2(ancho * (1.0 + late), (1.0 - late) / lerpf(1.0, ancho, 0.3))
	if cae > 0.0:
		talla *= Vector2(1.0 + 0.3 * cae, 1.0 - 0.88 * cae)
	var tinte := Color.WHITE
	if congelado > 0.0:
		tinte = HIELO
	elif blanco > 0.0 or protegida > PROTEGIDA - 0.08:
		tinte = Color(2.2, 2.2, 2.2)
	elif arder_t > 0.0:
		tinte = Color("#ffb070")
	elif con_acido():
		tinte = Color("#b8ff90")
	tinte.a = 1.0 - maxf(0.0, cae - 0.6) / 0.4
	for s in [dibujo, lumbre]:
		var m: ShaderMaterial = s.material
		m.set_shader_parameter("talla", talla)
		m.set_shader_parameter("ladea", Vector2(TAMANOS[nivel].medio * (lados.y - lados.x) / 2.0, ladea))
		m.set_shader_parameter("fase", 0.0 if congelado > 0.0 else tiempo * 5.0)
		m.set_shader_parameter("tinte", tinte)


# La lengua, de la boca hacia donde apunta. En el aviso, solo asoma
func pintar_lengua() -> void:
	if not estado in ["cargar", "latigo"]:
		return
	var d: Dictionary = TAMANOS[nivel]
	var boca: Vector2 = Vector2(0, d.pie) + d.boca * 2.0 * Vector2((lados.x + lados.y) / 2.0, 1.0)
	var punta := Vector2.from_angle(angulo) * (radio + alcance)
	var largo := 0.0
	if estado == "cargar":
		largo = 0.3 * minf(t_ataque / d.aviso, 1.0) + 0.02 * sin(tiempo * 40.0)
	else:
		largo = maxf(0.3, sin(minf(t_ataque / LATIGO, 1.0) * PI))
	var va := (punta - boca) * largo
	var mide := minf(va.length() / 2.0, d.lengua.x)
	if mide < 4.0:
		return
	# (se ve siempre la punta: lo que falta se queda dentro de la boca)
	lengua.draw_set_transform(boca, va.angle(), Vector2(va.length() / mide, 2.0))
	lengua.draw_texture_rect_region(LENGUA, Rect2(0, -CELDA_LENGUA.y / 2.0, mide, CELDA_LENGUA.y),
		Rect2(CELDA_LENGUA.x - mide, CELDA_LENGUA.y * nivel, mide, CELDA_LENGUA.y))
