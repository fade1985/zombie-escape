# La masa de mutágeno de la Zona de residuos de Torre Velaria (31 dic, idea del dueño): lo que se escapaba de los contenedores se ha
# juntado y quiere atrapar a la limpiadora (supervivientes/masa_residuos.gd). También se saca suelta en F9.
#   - Cada vez que pierde un cuarto de su vida, se divide en dos más pequeñas: 1, 2, 4 y 8 (TAMANOS). Las ocho últimas ya se matan del
#     todo. Cuanto más pequeñas, más deprisa andan y atacan, pero con menos vida y menos daño.
#   - Un golpe la divide una sola vez, por fuerte que sea, y recién dividida no le entra nada (PROTEGIDA): así un escopetazo no la
#     parte tres veces de golpe. Congelada o de un golpe mortal, tampoco se muere: se divide.
#   - Ataca con un latigazo: se encoge y se hincha hacia Johnny (el aviso) y lo suelta en línea recta. Se esquiva apartándose.
#   - Las grandes pesan: los golpes no las paran. Todas se estrechan para pasar por las puertas.
# Mientras aporrea la puerta (aporrea), no hace caso de Johnny hasta que le pega o se le arrima.
# El dibujo es provisional, pintado aquí a píxeles de 2 unidades; el de zombi que hereda no se ve.
class_name ZombiMasa
extends Zombi

signal dividida

# vida, velocidad, daño, radio, aviso del latigazo, espera entre uno y otro y lo que alcanza (desde su borde)
const TAMANOS := [
	{"vida": 400, "velocidad": 48.0, "dano": 24, "radio": 44.0, "aviso": 0.95, "espera": 1.8, "alcanza": 70.0},
	{"vida": 200, "velocidad": 72.0, "dano": 16, "radio": 32.0, "aviso": 0.75, "espera": 1.4, "alcanza": 58.0},
	{"vida": 100, "velocidad": 100.0, "dano": 10, "radio": 22.0, "aviso": 0.58, "espera": 1.1, "alcanza": 46.0},
	{"vida": 50, "velocidad": 130.0, "dano": 6, "radio": 15.0, "aviso": 0.42, "espera": 0.8, "alcanza": 36.0}]
const PARTE := 0.25          # la parte de su vida que tiene que perder para dividirse
const PROTEGIDA := 0.35
const SEPARA := 280.0        # lo fuerte que se apartan al dividirse
const CHOQUE_MAX := 24.0     # contra las paredes choca como mucho con esto (si no, no cabría por las puertas)
const APUNTA := 0.6          # la parte del aviso en la que aún le sigue; después, ya no gira
const LATIGO := 0.26         # lo que dura el latigazo
const ABRE := 0.42           # lo que abarca a cada lado, en radianes
const SE_ENTERA := 130.0     # aporreando la puerta: a qué distancia (de su borde) deja de hacerlo
const EMBISTE := 1.1         # cada cuánto le da a la puerta
const P := 2.0
const BORDE := Color("#2a1050")
const OSCURO := Color("#52267a")
const MEDIO := Color("#7a3dc8")
const CLARO := Color("#a35cff")
const BRILLO := Color("#e6cdff")

var nivel := 0
var aporrea: Node2D = null   # la puerta que intenta echar abajo
var embiste := 0.0
var protegida := 0.0
var espera := 0.6
var t_ataque := 0.0
var angulo := 0.0
var dado := false
var estrecha := 1.0          # al pasar por una puerta
var dibujo: Node2D
var lumbre: Node2D           # lo que luce a oscuras: los brillos y las burbujas


func _ready() -> void:
	super()
	sprite.visible = false
	$Choque.shape = CircleShape2D.new()   # (la suya: la de la escena la comparten todos)
	dibujo = Node2D.new()
	dibujo.draw.connect(pintar)
	add_child(dibujo)
	lumbre = Node2D.new()
	lumbre.material = CanvasItemMaterial.new()
	lumbre.material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	lumbre.draw.connect(pintar_lumbre)
	add_child(lumbre)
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
	altura = d.radio * 1.7 + 14.0
	empuje = 1.0 if n == TAMANOS.size() - 1 else 0.0
	agente.max_speed = velocidad
	agente.radius = radio + 4.0
	$Choque.shape.radius = minf(radio, CHOQUE_MAX)
	$Sombra.ancho = radio * 2.2
	$Sombra.alto = radio * 0.8
	$Sombra.position.y = pie()
	$Sombra.queue_redraw()
	for hijo in get_children():
		if hijo.get_script() == BARRA:
			hijo.alto = altura - 8.0
			hijo.antes = -1.0


# Lo que baja su borde de abajo desde su centro
func pie() -> float:
	return minf(27.0, radio * 0.85)


func _process(_delta: float) -> void:
	dibujo.queue_redraw()
	lumbre.queue_redraw()


func _physics_process(delta: float) -> void:
	protegida -= delta
	espera -= delta * ritmo
	estrecha = move_toward(estrecha, 0.6 if radio > CHOQUE_MAX and estado != "muerto" and en_puerta() else 1.0, delta * 3.0)
	if aporrea != null:
		aporrear(delta)
		return
	super(delta)


# Dándole a la puerta, sin hacer caso de Johnny
func aporrear(delta: float) -> void:
	tiempo += delta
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
	Mancha.sangre(get_parent(), position + Vector2(0, pie()), radio * 0.8, OSCURO)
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
	velocity = hacia * SEPARA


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
	var tween := create_tween().set_parallel()
	for n in [dibujo, lumbre]:
		tween.tween_property(n, "scale", Vector2(1.5, 0.1), 0.25)
		tween.tween_property(n, "position:y", pie(), 0.25)
		tween.tween_property(n, "modulate:a", 0.0, 0.15).set_delay(0.2)


func reventar_hielo() -> void:
	super()
	dibujo.visible = false
	lumbre.visible = false


# ═════════════ El dibujo provisional ═════════════

# Lo ancho (x) y alto (y) que es ahora, y dónde tiene el centro
func forma() -> Array:
	var ancho := radio * 1.08
	var alto := radio * 0.86
	var late := sin(tiempo * (3.0 + nivel)) * 0.05
	var centro := Vector2(0, pie() - alto)
	if estado == "cargar":
		var k := minf(t_ataque / TAMANOS[nivel].aviso, 1.0)
		late -= 0.14 * k
		centro -= Vector2.from_angle(angulo) * radio * 0.22 * k   # (se echa hacia atrás)
	elif aporrea != null and is_instance_valid(aporrea):
		# coge impulso y se echa contra la puerta
		var k := embiste / EMBISTE
		var empuja := -0.25 * sin(k * TAU) if k < 0.5 else 0.8 * sin((k - 0.5) * TAU)
		centro += Vector2(signf(aporrea.global_position.x - global_position.x) * radio * 0.4 * empuja, 0)
	return [ancho * (1.0 + late) * estrecha, alto * (1.0 - late) / lerpf(1.0, estrecha, 0.4), centro]


func pintar() -> void:
	var tinte := Color.WHITE
	if congelado > 0.0:
		tinte = HIELO
	elif arder_t > 0.0:
		tinte = Color("#ffb070")
	elif con_acido():
		tinte = Color("#b8ff90")
	if protegida > PROTEGIDA - 0.08:
		tinte = Color(1.8, 1.8, 1.8)   # (el destello de dividirse)
	var f := forma()
	if estado == "latigo" or estado == "cargar":
		pintar_latigo(f[2], tinte)
	mancha(f[2], f[0] + P, f[1] + P, BORDE * tinte)
	mancha(f[2], f[0], f[1], OSCURO * tinte)
	mancha(f[2] + Vector2(-f[0] * 0.06, -f[1] * 0.1), f[0] * 0.84, f[1] * 0.8, MEDIO * tinte)
	mancha(f[2] + Vector2(-f[0] * 0.18, -f[1] * 0.32), f[0] * 0.5, f[1] * 0.42, CLARO * tinte)


# Un óvalo a filas de píxeles, con el borde que ondula
func mancha(centro: Vector2, ancho: float, alto: float, color: Color, lienzo: Node2D = dibujo) -> void:
	var filas := int(alto / P)
	for i in range(-filas, filas + 1):
		var y := i * P
		var medio := sqrt(maxf(0.0, 1.0 - (y / alto) * (y / alto))) * ancho
		var iz := medio * (1.0 + 0.08 * sin(tiempo * 4.0 + i * 0.7))
		var de := medio * (1.0 + 0.08 * sin(tiempo * 3.3 - i * 0.6 + 2.0))
		var x0 := roundf((centro.x - iz) / P) * P
		var x1 := roundf((centro.x + de) / P) * P
		if x1 > x0:
			lienzo.draw_rect(Rect2(x0, roundf((centro.y + y) / P) * P, x1 - x0, P), color)


# El latigazo: un brazo de la masa hacia donde apunta. En el aviso, solo asoma
func pintar_latigo(centro: Vector2, tinte: Color) -> void:
	var largo := 0.0
	if estado == "cargar":
		largo = 0.22 * minf(t_ataque / TAMANOS[nivel].aviso, 1.0)
	else:
		largo = sin(minf(t_ataque / LATIGO, 1.0) * PI)
	var hacia := Vector2.from_angle(angulo)
	var fin := radio + alcance * largo
	var gordo := maxf(radio * 0.42, 8.0)
	for capa in [[P, BORDE], [0.0, OSCURO], [-3.0, MEDIO]]:
		var d := radio * 0.5
		while d <= fin:
			var k := d / maxf(fin, 1.0)
			var r: float = maxf(gordo * (1.0 - 0.45 * k), 5.0) + capa[0]
			mancha(centro * (1.0 - k) + hacia * d, r, r, capa[1] * tinte)
			d += maxf(gordo * 0.5, 4.0)


# A oscuras se le ven los brillos y las burbujas
func pintar_lumbre() -> void:
	if protegida > PROTEGIDA - 0.08:
		return
	var f := forma()
	mancha(f[2], f[0], f[1], Color(MEDIO, 0.28), lumbre)   # (que se la vea venir en lo oscuro)
	mancha(f[2] + Vector2(-f[0] * 0.18, -f[1] * 0.32), f[0] * 0.5, f[1] * 0.42, Color(CLARO, 0.35), lumbre)
	var burbujas := 7 - nivel
	for i in burbujas:
		var ciclo := fmod(tiempo * 0.5 + i * 0.37, 1.0)
		var x: float = sin(i * 2.4 + nivel) * f[0] * 0.6
		var y: float = lerpf(f[1] * 0.5, -f[1] * 0.6, ciclo)
		var lado := P * (2.0 if (i + nivel) % 3 == 0 and nivel < 3 else 1.0)
		var donde: Vector2 = ((f[2] + Vector2(x, y)) / P).round() * P
		lumbre.draw_rect(Rect2(donde, Vector2(lado, lado) * 1.0), Color(BRILLO, 0.85 * sin(ciclo * PI)))
	var alto_brillo: Vector2 = ((f[2] + Vector2(-f[0] * 0.38, -f[1] * 0.5)) / P).round() * P
	lumbre.draw_rect(Rect2(alto_brillo, Vector2(maxf(roundf(f[0] * 0.12), 1.0) * P, P)), Color(BRILLO, 0.7))
