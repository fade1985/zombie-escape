# Johnny en la prueba de combate. Tres botones y todo sale de encadenarlos:
#   ATACAR    toque: cadena de 4 golpes · mantener: golpe cargado que lanza por los aires
#             justo tras un parry o una esquiva perfecta: contraataque · a un enemigo ROTO: remate · esquivando: embestida
#   PARRY     para cualquier golpe con aviso amarillo y devuelve proyectiles
#   ESQUIVAR  atraviesa enemigos y golpes; en el último instante, esquiva perfecta (cámara lenta)
# y, con la barra llena, el ZAFARRANCHO.
# Para que no se sienta tosco: esquivar y parar cortan CUALQUIER gesto; los botones se recuerdan un instante (pedir) si se
# pulsan antes de tiempo; el golpe se acerca solo a su objetivo (apuntar_a); y un parry que llega 5 centésimas tarde, vale.
class_name Jugador
extends CharacterBody2D

enum E {LIBRE, GOLPE, CARGANDO, ESQUIVA, EMBESTIDA, CONTRA, REMATE, ESPECIAL, HERIDO, MUERTO}

const DIRS := ["e", "se", "s", "so", "o", "no", "n", "ne"]
const ESPEJO := {"e": "o", "o": "e", "se": "so", "so": "se", "ne": "no", "no": "ne", "s": "s", "n": "n"}
const RADIO := 18.0
const VIDA := 100.0
const GRACIA := 0.05        # un parry o una esquiva que llega este poco tarde, vale igual
const CUERPO: Shader = preload("res://sombreadores/cuerpo.gdshader")
const CAIDA: SpriteFrames = preload("res://assets/sprites/conserje-48-caida.tres")
# impacto: el fotograma del dibujo en el que da el golpe
const ARMAS := {
	"bate": {"nombre": "Bate", "hoja": preload("res://assets/sprites/conserje-48-bate.tres"), "pies": Vector2(48, 72), "impacto": 3,
		"dano": 9.0, "postura": 8.0, "alcance": 96.0, "arco": 130.0, "ritmo": 1.0, "empuje": 1.0, "color": Color("#ffe9b0"), "suena": "golpe"},
	"katana": {"nombre": "Katana", "hoja": preload("res://assets/sprites/conserje-48-katana.tres"), "pies": Vector2(48, 84), "impacto": 2,
		"dano": 7.5, "postura": 5.0, "alcance": 108.0, "arco": 110.0, "ritmo": 1.28, "empuje": 0.6, "color": Color("#ffd75e"), "suena": "corte"},
	"fregona": {"nombre": "Fregona", "hoja": preload("res://assets/sprites/conserje-48-guardia.tres"), "pies": Vector2(48, 72), "impacto": 3,
		"dano": 8.5, "postura": 12.0, "alcance": 112.0, "arco": 170.0, "ritmo": 0.86, "empuje": 1.8, "color": Color("#5fd8ff"), "suena": "golpe"},
}
const ORDEN := ["bate", "katana", "fregona"]
# Los cuatro golpes de la cadena: impacto = cuándo da; cancela = desde cuándo se puede encadenar el siguiente
const CADENA := [
	{"impacto": 0.07, "cancela": 0.15, "dura": 0.28, "fuerza": 1.0, "empuje": 0.7},
	{"impacto": 0.07, "cancela": 0.15, "dura": 0.28, "fuerza": 1.0, "empuje": 0.7, "espejo": true},
	{"impacto": 0.08, "cancela": 0.18, "dura": 0.32, "fuerza": 1.3, "empuje": 1.0},
	{"impacto": 0.11, "cancela": 0.32, "dura": 0.42, "fuerza": 1.8, "empuje": 1.6, "giro": true, "lanza": 520.0},
]

signal ha_hecho(que: String)      # para el entrenamiento: "cadena", "parry", "contra", "perfecta", "lanzado"...

var arena: Node2D
var bot: Node = null
var estado := E.LIBRE
var t := 0.0                      # lo que lleva en ese estado
var vida := VIDA
var naranja := 0.0                # vida perdida que aún se puede recuperar pegando
var naranja_t := 0.0
var energia := 0.0                # la barra del zafarrancho, de 0 a 100
var arma := "bate"
var w: Dictionary = ARMAS.bate
var angulo := PI / 2              # hacia dónde apunta
var mira := PI / 2                # hacia dónde está girado el dibujo
var mov := Vector2.ZERO
var pedidos := {}
var combo := 0
var combo_t := 0.0
var golpe := {}
var carga := 0.0
var cargado_t := -1.0             # lo que lleva cargado del todo
var tocados := []
var cargas := 2.0                 # esquivas listas
var esquiva_dir := Vector2.DOWN
var esquiva_inv := 0.0
var esquiva_hace := 9.0
var esquiva_desde := Vector2.ZERO
var perfecta_hecha := false
var parry_t := 0.0
var parry_espera := 0.0
var pose_parry := 0.0
var contra_t := 0.0
var contra_a: Node2D = null
var inv_t := 0.0
var pendiente := {}
var objetivo: Node2D = null
var de := Vector2.ZERO
var hasta := Vector2.ZERO
var lista := []
var estela_t := 0.0
var destello := 0.0
var color_destello := Color.WHITE
var con_mando := false
var ultimo_stick := Vector2.DOWN
var sprite: AnimatedSprite2D
var piel: ShaderMaterial


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 0
	collision_mask = 1
	var c := CollisionShape2D.new()
	var f := CircleShape2D.new()
	f.radius = RADIO
	c.shape = f
	add_child(c)
	sprite = AnimatedSprite2D.new()
	sprite.centered = false
	sprite.scale = Vector2(2, 2)
	piel = ShaderMaterial.new()
	piel.shader = CUERPO
	sprite.material = piel
	add_child(sprite)
	poner_arma("bate", true)


func reiniciar(pos: Vector2) -> void:
	global_position = pos
	vida = VIDA
	naranja = 0.0
	energia = 0.0
	cargas = 2.0
	combo = 0
	pendiente = {}
	contra_t = 0.0
	pedidos.clear()
	inv_t = 1.0
	velocity = Vector2.ZERO
	show()
	pasar(E.LIBRE)
	poner_arma(arma, true)


# ---------------------------------------------------------------- mandos

func _unhandled_input(ev: InputEvent) -> void:
	if bot:
		return
	if ev is InputEventJoypadButton or (ev is InputEventJoypadMotion and absf(ev.axis_value) > 0.4):
		con_mando = true
	elif ev is InputEventMouse or ev is InputEventKey:
		con_mando = false
	for accion in ["atacar", "parry", "esquivar", "especial"]:
		if ev.is_action_pressed(accion):
			pedir(accion)
	for i in ORDEN.size():
		if ev.is_action_pressed("arma_%d" % (i + 1)):
			poner_arma(ORDEN[i])
	if ev.is_action_pressed("arma_sig"):
		poner_arma(ORDEN[(ORDEN.find(arma) + 1) % ORDEN.size()])
	elif ev.is_action_pressed("arma_ant"):
		poner_arma(ORDEN[(ORDEN.find(arma) + ORDEN.size() - 1) % ORDEN.size()])


func pedir(accion: String) -> void:
	pedidos[accion] = maxf(Ajustes.v.margen, 0.02)


func pide(accion: String) -> bool:
	return pedidos.get(accion, 0.0) > 0.0


func mantiene() -> bool:
	return bot.mantiene if bot else Input.is_action_pressed("atacar")


func leer_mandos() -> void:
	if bot:
		mov = bot.mov
		angulo = bot.angulo
		return
	mov = Input.get_vector("izquierda", "derecha", "arriba", "abajo", 0.25)
	if con_mando:
		var stick := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
		if stick.length() > 0.4:
			ultimo_stick = stick
		elif mov.length() > 0.2:
			ultimo_stick = mov
		angulo = ultimo_stick.angle()
	else:
		angulo = (get_global_mouse_position() - (global_position + Vector2(0, -34))).angle()


# ---------------------------------------------------------------- cada paso

func _physics_process(delta: float) -> void:
	for k in pedidos:
		if k != "atacar" or parry_t <= 0.0:    # (el ataque pedido durante un parry espera a que acabe: no se pierde)
			pedidos[k] -= delta
	t += delta
	inv_t = maxf(inv_t - delta, 0.0)
	parry_t = maxf(parry_t - delta, 0.0)
	parry_espera = maxf(parry_espera - delta, 0.0)
	pose_parry = maxf(pose_parry - delta, 0.0)
	contra_t = maxf(contra_t - delta, 0.0)
	esquiva_inv = maxf(esquiva_inv - delta, 0.0)
	esquiva_hace += delta
	cargas = minf(cargas + delta / Ajustes.v.esquiva_recarga, 2.0)
	if estado != E.GOLPE:
		combo_t -= delta
		if combo_t <= 0.0:
			combo = 0
	naranja_t -= delta
	if naranja_t <= 0.0:
		naranja = maxf(naranja - delta * 22.0, 0.0)
	leer_mandos()
	if not pendiente.is_empty():
		pendiente.t -= delta
		if pendiente.t <= 0.0:
			var p := pendiente
			pendiente = {}
			danar(p.dano, p.de)
	atender()
	match estado:
		E.LIBRE: _libre(delta)
		E.GOLPE: _golpe(delta)
		E.CARGANDO: _cargando(delta)
		E.ESQUIVA: _esquiva(delta)
		E.EMBESTIDA: _embestida(delta)
		E.CONTRA: _contra()
		E.REMATE: _remate()
		E.ESPECIAL: _especial(delta)
		E.HERIDO:
			velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-delta * 9.0))
			if t > 0.26:
				pasar(E.LIBRE)
		E.MUERTO:
			velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-delta * 5.0))
	move_and_slide()
	animar()


func pasar(nuevo: E) -> void:
	estado = nuevo
	t = 0.0


func atender() -> void:
	if estado in [E.CONTRA, E.REMATE, E.ESPECIAL, E.MUERTO] or (estado == E.HERIDO and t < 0.1):
		return
	if pide("esquivar") and cargas >= 1.0 and not (estado == E.ESQUIVA and t < 0.1):
		pedidos.esquivar = 0.0
		esquivar()
	elif pide("parry") and parry_espera <= 0.0 and estado != E.ESQUIVA:
		pedidos.parry = 0.0
		hacer_parry()
	elif pide("especial"):
		pedidos.especial = 0.0
		if energia >= 100.0:
			zafarrancho()
		else:
			Sonido.tocar("nope")
	elif pide("atacar") and puede_atacar():
		pedidos.atacar = 0.0
		atacar()


func puede_atacar() -> bool:
	if contra_t > 0.0 and estado != E.HERIDO:
		return true
	if parry_t > 0.0:
		return false     # (que atacar enseguida no le quite el parry: el golpe sale al cerrarse la ventana)
	match estado:
		E.LIBRE: return true
		E.GOLPE: return t >= golpe.cancela
		E.ESQUIVA: return t >= Ajustes.v.esquiva_dura * 0.4
		E.EMBESTIDA: return t >= 0.2
	return false


func _libre(delta: float) -> void:
	var k := 0.55 if parry_t > 0.0 else 1.0
	velocity = velocity.lerp(mov * Ajustes.v.velocidad * k, 1.0 - exp(-delta * 22.0))


# ---------------------------------------------------------------- atacar

func atacar() -> void:
	var rot := buscar_roto()
	if contra_t > 0.0 and es_valido(contra_a):
		contraatacar(contra_a)
	elif rot:
		rematar(rot)
	elif estado == E.ESQUIVA:
		embestir()
	else:
		var paso: Dictionary = CADENA[combo % CADENA.size()]
		combo += 1
		dar(paso, "giro" if paso.has("giro") else "cadena")


func es_valido(e) -> bool:
	return is_instance_valid(e) and e.vida > 0.0


# El imán: el enemigo más a mano hacia donde se apunta (o casi). Devuelve null si no hay ninguno
func apuntar_a(lejos: float, ancho := 1.0) -> Node2D:
	var mejor: Node2D = null
	var nota := INF
	for e in arena.enemigos:
		if e.vida <= 0.0:
			continue
		var hacia: Vector2 = e.global_position - global_position
		var d: float = hacia.length() - e.radio
		var desvio := absf(angle_difference(angulo, hacia.angle()))
		if d > lejos or (desvio > ancho and d > 40.0):
			continue
		var n := d + desvio * 90.0
		if n < nota:
			nota = n
			mejor = e
	return mejor


func dar(paso: Dictionary, tipo: String, extra := {}) -> void:
	var ritmo: float = w.ritmo * Ajustes.v.ritmo_golpes * arena.brio()
	golpe = {"impacto": paso.impacto / ritmo, "cancela": paso.cancela / ritmo, "dura": paso.dura / ritmo, "fuerza": paso.fuerza,
		"empuje": paso.empuje, "espejo": paso.get("espejo", false), "giro": paso.get("giro", false), "lanza": paso.get("lanza", 0.0),
		"tipo": tipo, "hecho": false, "alcance": w.alcance, "arco": deg_to_rad(w.arco), "fuerte": paso.get("giro", false)}
	golpe.merge(extra, true)
	var a := angulo
	var avance := 24.0
	var blanco := apuntar_a(w.alcance + 95.0 * Ajustes.v.iman)
	if blanco and Ajustes.v.iman > 0.0:
		var hacia: Vector2 = blanco.global_position - global_position
		a = hacia.angle()
		avance = clampf(hacia.length() - blanco.radio - 42.0, 0.0, 110.0 * Ajustes.v.iman)
	if golpe.giro:
		golpe.arco = TAU
		golpe.alcance *= 1.12
	golpe.angulo = a
	golpe.avance = Vector2.from_angle(a) * avance / golpe.impacto
	mira = a
	parry_t = 0.0
	pose_parry = 0.0
	pasar(E.GOLPE)
	Sonido.tocar("aire_fuerte" if golpe.fuerte else "aire", 1.0 + 0.08 * (combo % 4))
	if avance > 50.0:
		estela_t = 0.0


func _golpe(delta: float) -> void:
	if not golpe.hecho:
		velocity = golpe.avance
		_estela(delta, golpe.avance.length() > 500.0)
		if t >= golpe.impacto:
			golpe.hecho = true
			velocity *= 0.15
			Tajo.lanzar(self, golpe.angulo, golpe.alcance, golpe.arco, w.color, -1.0 if golpe.espejo else 1.0,
				0.26 if golpe.fuerte else 0.18, 0.62 if golpe.fuerte else 0.42)
			var dados := golpear(golpe.angulo, golpe.alcance, golpe.arco, golpe)
			if golpe.fuerte:
				arena.fx.polvo(global_position, 14)
			if dados > 0 and golpe.giro:
				ha_hecho.emit("cadena")
	else:
		velocity = velocity.lerp(mov * Ajustes.v.velocidad * 0.5, 1.0 - exp(-delta * 18.0))
	if t >= golpe.dura:
		combo_t = 0.45
		if mantiene() and not golpe.has("cargado"):
			carga = 0.0
			cargado_t = -1.0
			pasar(E.CARGANDO)
		else:
			pasar(E.LIBRE)


# Pega a todo lo que pille el abanico. Devuelve a cuántos
func golpear(a: float, alcance: float, arco: float, g: Dictionary) -> int:
	var dados := 0
	var muertos := 0
	for e in arena.enemigos.duplicate():
		if e.vida <= 0.0:
			continue
		var hacia: Vector2 = e.global_position - global_position
		var d: float = hacia.length() - e.radio
		if d > alcance or (absf(angle_difference(a, hacia.angle())) > arco * 0.5 + 0.2 and d > 12.0):
			continue
		var dir := hacia.normalized() if hacia.length() > 1.0 else Vector2.from_angle(a)
		pegar(e, dir, g)
		dados += 1
		if not is_instance_valid(e) or e.vida <= 0.0:
			muertos += 1
	for p in get_tree().get_nodes_in_group("proyectiles"):
		if p.enemigo and p.global_position.distance_to(global_position) < alcance + 14.0:
			p.devolver(self, "¡BATEADO!")
			arena.estilo("bateado", 14.0)
			dados += 1
	if dados > 0:
		var fuerte: bool = g.get("fuerte", false)
		Tiempo.parar((0.075 if fuerte else 0.035) + 0.03 * mini(muertos, 2) + 0.006 * mini(dados, 5))
		Tiempo.temblar((0.38 if fuerte else 0.16) + 0.05 * dados)
		Tiempo.empujon(Vector2.from_angle(a) * (16.0 if fuerte else 7.0))
		Sonido.tocar("golpe_fuerte" if fuerte else w.suena, 1.0 + 0.06 * (combo % 4))
		arena.estilo(g.tipo, 5.0 + 2.5 * dados)
	return dados


func pegar(e: Node2D, dir: Vector2, g: Dictionary) -> void:
	var dano: float = w.dano * g.fuerza * arena.fuerza()
	e.recibir(dano, dir, {"empuje": 190.0 * g.empuje * w.empuje, "postura": w.postura * g.fuerza, "lanza": g.get("lanza", 0.0),
		"fuerte": g.get("fuerte", false), "tipo": g.tipo})
	recuperar(2.0 * g.fuerza)
	ganar_energia(1.1 * g.fuerza)


func recuperar(cuanto: float) -> void:
	var r := minf(cuanto, naranja)
	naranja -= r
	vida = minf(vida + r, VIDA)
	naranja_t = maxf(naranja_t, 0.8)


func ganar_energia(cuanta: float) -> void:
	var antes := energia
	energia = minf(energia + cuanta, 100.0)
	if antes < 100.0 and energia >= 100.0:
		Sonido.tocar("listo")
		arena.hud.salta_barra()


func _cargando(delta: float) -> void:
	mira = angulo
	velocity = velocity.lerp(mov * Ajustes.v.velocidad * 0.55, 1.0 - exp(-delta * 14.0))
	carga = minf(carga + delta / 0.42, 1.0)
	if carga >= 1.0:
		if cargado_t < 0.0:
			cargado_t = 0.0
			Sonido.tocar("cargado")
			brillar(w.color, 1.0)
			arena.fx.anillo(global_position - Vector2(0, 30), 60.0, w.color, 0.25)
		cargado_t += delta
	elif randf() < 0.3:
		var lado := Vector2.from_angle(randf() * TAU) * 60.0
		arena.fx.soltar(global_position + lado, -lado, 0.0, 200.0, w.color, 4.0, 0.25, 30.0)
	if not mantiene():
		# soltarlo justo al llenarse pega todavía más
		var justo := cargado_t >= 0.0 and cargado_t < 0.2
		combo = 0
		dar({"impacto": 0.06, "cancela": 0.24, "dura": 0.38, "fuerza": lerpf(1.6, 4.6, carga) * (1.4 if justo else 1.0), "empuje": 2.0,
			"lanza": lerpf(380.0, 820.0, carga)}, "cargado",
			{"cargado": true, "fuerte": true, "arco": deg_to_rad(w.arco + 30.0), "alcance": w.alcance * 1.2})
		if justo:
			arena.fx.texto(global_position - Vector2(0, 100), "¡JUSTO!", w.color, 26)


# ---------------------------------------------------------------- esquivar

func esquivar() -> void:
	cargas -= 1.0
	esquiva_dir = mov.normalized() if mov.length() > 0.2 else Vector2.from_angle(angulo) * -1.0
	esquiva_desde = global_position
	esquiva_hace = 0.0
	esquiva_inv = Ajustes.v.esquiva_dura + 0.05
	perfecta_hecha = false
	estela_t = 0.0
	parry_t = 0.0
	mira = esquiva_dir.angle()
	pasar(E.ESQUIVA)
	Sonido.tocar("esquiva")
	arena.fx.polvo(global_position, 7, -esquiva_dir)
	if not pendiente.is_empty():
		var e = pendiente.e
		pendiente = {}
		perfecta(e)


func _esquiva(delta: float) -> void:
	var k := t / float(Ajustes.v.esquiva_dura)
	velocity = esquiva_dir * (Ajustes.v.esquiva_distancia / Ajustes.v.esquiva_dura) * lerpf(1.35, 0.65, k)
	_estela(delta, true)
	if k >= 1.0:
		velocity = mov * Ajustes.v.velocidad
		pasar(E.LIBRE)


# Un golpe que le habría dado de no moverse: lo avisa el enemigo al fallar
func rozado(e: Node2D) -> void:
	if not perfecta_hecha and esquiva_hace <= Ajustes.v.perfecta_ventana + 0.08:
		perfecta(e)


func perfecta(e) -> void:
	perfecta_hecha = true
	esquiva_inv = maxf(esquiva_inv, 0.3)
	Tiempo.ralentizar(Ajustes.v.lento_dura)
	Tiempo.acercar(1.08, 0.25)
	if is_instance_valid(e):
		contra_a = e
		contra_t = Ajustes.v.lento_dura + 0.15
	cargas = minf(cargas + 1.0, 2.0)
	brillar(Color("#9b7bff"), 0.9)
	Sonido.tocar("perfecta")
	arena.fx.texto(global_position - Vector2(0, 104), "¡ESQUIVA PERFECTA!", Color("#c3a8ff"), 30, 0.9)
	arena.fx.anillo(global_position - Vector2(0, 30), 130.0, Color("#9b7bff"), 0.4, 8.0)
	arena.estilo("perfecta", 26.0)
	ganar_energia(12.0)
	ha_hecho.emit("perfecta")


func embestir() -> void:
	esquiva_dir = Vector2.from_angle(angulo)
	var blanco := apuntar_a(230.0, 0.7)
	if blanco:
		esquiva_dir = global_position.direction_to(blanco.global_position)
	mira = esquiva_dir.angle()
	de = global_position
	tocados = []
	combo = 2   # (después entran los dos golpes gordos de la cadena)
	combo_t = 0.5
	estela_t = 0.0
	esquiva_inv = maxf(esquiva_inv, 0.12)
	pasar(E.EMBESTIDA)
	Sonido.tocar("aire_fuerte", 1.3)


func _embestida(delta: float) -> void:
	if t < 0.13:
		velocity = esquiva_dir * 1250.0
		_estela(delta, true)
		for e in arena.enemigos.duplicate():
			if e.vida > 0.0 and not e in tocados and e.global_position.distance_to(global_position) < e.radio + 44.0:
				tocados.append(e)
				pegar(e, esquiva_dir, {"fuerza": 1.6, "empuje": 1.0, "tipo": "embestida", "fuerte": true})
				Tiempo.parar(0.045)
				Tiempo.temblar(0.22)
				Sonido.tocar(w.suena, 1.2)
				arena.estilo("embestida", 9.0)
	else:
		if velocity.length() > 900.0:
			arena.fx.raya(de - Vector2(0, 30), global_position + esquiva_dir * 40.0 - Vector2(0, 30), w.color, 0.22, 22.0)
			ha_hecho.emit("embestida")
		velocity = velocity.lerp(mov * Ajustes.v.velocidad * 0.6, 1.0 - exp(-delta * 26.0))
		if t > 0.3:
			combo_t = 0.45
			pasar(E.LIBRE)


# ---------------------------------------------------------------- parry

func hacer_parry() -> void:
	parry_t = Ajustes.v.parry_ventana
	parry_espera = Ajustes.v.parry_ventana + Ajustes.v.parry_espera
	pose_parry = Ajustes.v.parry_ventana
	mira = angulo
	pasar(E.LIBRE)
	Sonido.tocar("aire", 1.6, -5.0)
	if not pendiente.is_empty() and pendiente.parable:
		var e = pendiente.e
		pendiente = {}
		if is_instance_valid(e):
			parado(e, true)


# Lo llama el parry de un golpe cuerpo a cuerpo que ha salido bien
func parado(e: Node2D, tarde := false) -> void:
	fiesta_parry(e.global_position)
	e.al_parry(tarde)
	if e.vida > 0.0 and e.indefenso():
		contra_a = e
		contra_t = 1.1


func fiesta_parry(desde: Vector2) -> void:
	var dir := global_position.direction_to(desde)
	mira = dir.angle()
	parry_t = 0.12           # (un pelín más abierto, por si llegan dos golpes a la vez)
	parry_espera = 0.0       # el que acierta puede parar otra vez al momento
	pose_parry = 0.16
	inv_t = maxf(inv_t, 0.16)
	Tiempo.parar(0.11)
	Tiempo.temblar(0.3)
	Tiempo.empujon(-dir * 16.0)
	Tiempo.acercar(1.07, 0.16)
	brillar(Color("#bff6ff"), 0.8)
	Sonido.tocar("parry")
	var punto := global_position + dir * 30.0
	arena.fx.chispas(punto, dir, 22, Color("#ffe27a"), 1.4)
	arena.fx.anillo(punto - Vector2(0, 40), 90.0, Color("#bff6ff"), 0.28, 9.0)
	arena.fx.brillo(self, 44.0, Color("#bff6ff"), 60.0, 0.2)
	arena.fx.texto(global_position - Vector2(0, 104), "¡PARRY!", Color("#bff6ff"), 32, 0.7)
	arena.estilo("parry", 22.0)
	recuperar(18.0)
	ganar_energia(12.0)
	ha_hecho.emit("parry")


func contraatacar(e: Node2D) -> void:
	contra_t = 0.0
	objetivo = e
	de = global_position
	var dir := global_position.direction_to(e.global_position)
	if dir == Vector2.ZERO:
		dir = Vector2.from_angle(angulo)
	hasta = arena.libre(e.global_position + dir * (e.radio + 62.0), RADIO)
	mira = dir.angle()
	velocity = Vector2.ZERO
	golpe = {"hecho": false}
	estela_t = 0.0
	pasar(E.CONTRA)
	Sonido.tocar("aire_fuerte", 1.4)


func _contra() -> void:
	velocity = Vector2.ZERO
	if t < 0.08:
		global_position = de.lerp(hasta, t / 0.08)
		_estela(1.0, true)
	elif not golpe.hecho:
		golpe.hecho = true
		global_position = hasta
		var dir := de.direction_to(hasta)
		arena.fx.raya(de - Vector2(0, 34), hasta + dir * 50.0 - Vector2(0, 34), Color("#ffd23f"), 0.32, 34.0)
		for e in arena.enemigos.duplicate():
			if e.vida <= 0.0:
				continue
			var cerca := Geometry2D.get_closest_point_to_segment(e.global_position, de, hasta)
			if e == objetivo or e.global_position.distance_to(cerca) < e.radio + 34.0:
				var principal: bool = e == objetivo
				e.recibir((62.0 if principal else 22.0) * arena.fuerza(), dir, {"empuje": 300.0, "postura": 34.0 if principal else 12.0,
					"lanza": 620.0, "fuerte": true, "tipo": "contra"})
		Tiempo.parar(0.14)
		Tiempo.temblar(0.55)
		Tiempo.empujon(dir * 26.0)
		Tiempo.acercar(1.12, 0.14)
		Sonido.tocar("contra")
		arena.fx.texto(hasta - Vector2(0, 104), "¡CONTRAATAQUE!", Color("#ffd23f"), 32, 0.8)
		arena.estilo("contra", 24.0)
		recuperar(12.0)
		ganar_energia(8.0)
		ha_hecho.emit("contra")
	elif t > 0.2:
		inv_t = maxf(inv_t, 0.25)
		combo = 2
		combo_t = 0.6
		pasar(E.LIBRE)


# ---------------------------------------------------------------- remate

func buscar_roto() -> Node2D:
	var mejor: Node2D = null
	var cerca := 190.0
	for e in arena.enemigos:
		if e.vida > 0.0 and e.roto():
			var hacia: Vector2 = e.global_position - global_position
			var d: float = hacia.length() - e.radio
			if d < cerca and (d < 70.0 or absf(angle_difference(angulo, hacia.angle())) < 1.0):
				cerca = d
				mejor = e
	return mejor


func rematar(e: Node2D) -> void:
	objetivo = e
	contra_t = 0.0
	de = global_position
	var dir := e.global_position.direction_to(global_position)
	hasta = arena.libre(e.global_position + dir * (e.radio + 34.0), RADIO)
	mira = (-dir).angle()
	golpe = {"hecho": false, "espera": 0.34 if e.grande() else 0.16}
	velocity = Vector2.ZERO
	pasar(E.REMATE)
	e.sujetar()
	Sonido.tocar("aire_fuerte", 0.8)
	Tiempo.acercar(1.35 if e.grande() else 1.14, golpe.espera + 0.1)
	if e.grande():
		Tiempo.ralentizar(0.6, 0.08)


func _remate() -> void:
	velocity = Vector2.ZERO
	global_position = de.lerp(hasta, minf(t / 0.07, 1.0))
	if not golpe.hecho and t >= golpe.espera:
		golpe.hecho = true
		cargas = 2.0
		if es_valido(objetivo):
			var dir := global_position.direction_to(objetivo.global_position)
			var gordo: bool = objetivo.grande()
			var punto := objetivo.global_position
			Tajo.lanzar(self, dir.angle(), w.alcance * 1.3, 3.6, Color("#ff5a4e"), 1.0, 0.3, 0.7)
			objetivo.rematado(dir)
			arena.fx.sangre(punto, dir, 40 if gordo else 24)
			arena.fx.anillo(punto, 170.0, Color("#ff5a4e"), 0.35, 12.0)
			arena.fx.texto(punto - Vector2(0, 110), "¡REMATE!", Color("#ff7a5c"), 38 if gordo else 30, 0.9)
			for otro in arena.enemigos.duplicate():   # la onda aparta a los de alrededor
				if otro != objetivo and otro.vida > 0.0 and otro.global_position.distance_to(punto) < 150.0:
					otro.recibir(9.0, punto.direction_to(otro.global_position), {"empuje": 380.0, "postura": 12.0, "lanza": 430.0, "tipo": "onda"})
			Tiempo.parar(0.2 if gordo else 0.1)
			Tiempo.temblar(0.9 if gordo else 0.5)
			Sonido.tocar("remate")
			arena.estilo("remate", 28.0)
			vida = minf(vida + (15.0 if gordo else 3.0), VIDA)
			recuperar(20.0)
			ganar_energia(12.0)
			ha_hecho.emit("remate")
	elif t > golpe.espera + 0.14:
		inv_t = maxf(inv_t, 0.3)
		pasar(E.LIBRE)


# ---------------------------------------------------------------- el zafarrancho de limpieza

func zafarrancho() -> void:
	lista = arena.enemigos.filter(func(e): return e.vida > 0.0 and arena.a_la_vista(e.global_position))
	lista.sort_custom(func(a, b): return a.global_position.distance_to(global_position) < b.global_position.distance_to(global_position))
	if lista.is_empty():
		Sonido.tocar("nope")
		return
	lista = lista.slice(0, 12)
	energia = 0.0
	golpe = {"paso": -1, "pasos": maxi(lista.size(), 7), "final": false}
	velocity = Vector2.ZERO
	contra_t = 0.0
	pasar(E.ESPECIAL)
	Sonido.tocar("especial")
	arena.oscurecer(true)
	arena.fx.texto(global_position - Vector2(0, 110), "¡ZAFARRANCHO!", Color("#7df5ff"), 42, 1.0)


func _especial(delta: float) -> void:
	velocity = Vector2.ZERO
	Tiempo.ralentizar(0.12, 0.0)
	var paso := int((t - 0.28) / 0.07) if t > 0.28 else -1
	if paso > golpe.paso and golpe.paso < golpe.pasos - 1:
		golpe.paso += 1
		var e = lista[golpe.paso % lista.size()]
		if es_valido(e):
			var antes := global_position
			var dir := Vector2.from_angle(randf() * TAU)
			global_position = arena.libre(e.global_position + dir * (e.radio + 40.0), RADIO)
			mira = (-dir).angle()
			arena.fx.raya(antes - Vector2(0, 34), global_position - Vector2(0, 34), Color("#7df5ff"), 0.5, 16.0)
			var cruce := Vector2.from_angle(randf() * TAU) * 90.0
			arena.fx.raya(e.global_position - Vector2(0, 40) - cruce, e.global_position - Vector2(0, 40) + cruce, Color.WHITE, 0.4, 12.0)
			e.brillar(Color.WHITE, 1.0)
			_estela(1.0, true)
			Sonido.tocar("tajo", 0.9 + 0.05 * golpe.paso)
			Tiempo.temblar(0.12)
	var fin: float = 0.28 + golpe.pasos * 0.07 + 0.3
	if t >= fin and not golpe.final:
		golpe.final = true
		arena.oscurecer(false)
		for e in lista:
			if es_valido(e):
				var dir := global_position.direction_to(e.global_position)
				e.recibir(70.0 * arena.fuerza(), dir if dir != Vector2.ZERO else Vector2.RIGHT, {"empuje": 400.0, "postura": 45.0, "lanza": 700.0, "fuerte": true, "tipo": "especial"})
				arena.fx.anillo(e.global_position - Vector2(0, 30), 90.0, Color("#7df5ff"), 0.35, 8.0)
		Tiempo.parar(0.16)
		Tiempo.temblar(1.0)
		Sonido.tocar("remate")
		arena.estilo("especial", 30.0)
		ha_hecho.emit("especial")
	elif golpe.final:
		inv_t = maxf(inv_t, 0.5)
		pasar(E.LIBRE)


# ---------------------------------------------------------------- recibir

func intocable() -> bool:
	return inv_t > 0.0 or estado in [E.CONTRA, E.REMATE, E.ESPECIAL, E.MUERTO]


# Un golpe que le alcanza. "parable": aviso amarillo (el rojo solo se esquiva). Si no lo para ni lo esquiva, el daño espera
# GRACIA segundos por si el botón llega un pelín tarde
func recibir_ataque(e: Node2D, dano: float, parable: bool) -> void:
	if estado == E.MUERTO or not pendiente.is_empty():
		return
	if esquiva_inv > 0.0:
		rozado(e)
		return
	if parry_t > 0.0 and parable:
		parado(e)
		return
	if intocable():
		return
	if parry_t > 0.0:
		arena.fx.texto(global_position - Vector2(0, 104), "¡LO ROJO SE ESQUIVA!", Color("#ff6b5e"), 24, 0.9)
	pendiente = {"e": e, "dano": dano, "parable": parable, "de": e.global_position, "t": GRACIA}


# Un proyectil: "si" si ha chocado con él (para que se borre)
func recibir_proyectil(p: Node2D) -> bool:
	if estado == E.MUERTO:
		return false
	if esquiva_inv > 0.0:
		rozado(p.dueno if is_instance_valid(p.dueno) else null)
		return false
	if parry_t > 0.0:
		fiesta_parry(p.global_position)
		p.devolver(self, "")
		return false
	if intocable():
		return false
	danar(p.dano, p.global_position)
	return true


func danar(cuanto: float, desde: Vector2) -> void:
	if intocable() or esquiva_inv > 0.0:
		return
	cuanto *= Ajustes.v.dano_recibido
	vida -= cuanto
	naranja = minf(naranja + cuanto * 0.45, VIDA - maxf(vida, 0.0))
	naranja_t = 2.4
	combo = 0
	parry_t = 0.0
	var dir := desde.direction_to(global_position)
	velocity = dir * 430.0
	mira = (-dir).angle()
	inv_t = 0.75
	brillar(Color("#ff4040"), 1.0)
	Tiempo.parar(0.08)
	Tiempo.temblar(0.55)
	Tiempo.empujon(dir * 20.0)
	Sonido.tocar("dano")
	arena.fx.sangre(global_position, dir, 9)
	arena.fx.texto(global_position - Vector2(0, 96), "-%d" % roundi(cuanto), Color("#ff6b5e"), 26)
	arena.golpeado()
	pasar(E.HERIDO)
	if vida <= 0.0:
		vida = 0.0
		naranja = 0.0
		pasar(E.MUERTO)
		Sonido.tocar("muerte_johnny")
		Tiempo.ralentizar(1.5, 0.15)
		Tiempo.acercar(1.3, 1.4)
		sprite.sprite_frames = CAIDA
		sprite.offset = -Vector2(32, 56)
		sprite.flip_h = false
		sprite.speed_scale = 0.7
		sprite.play("caer_" + dir_de(mira))
		arena.derrota()


# ---------------------------------------------------------------- dibujo

func poner_arma(cual: String, callado := false) -> void:
	if estado in [E.CONTRA, E.REMATE, E.ESPECIAL, E.MUERTO] or (cual == arma and not callado):
		return
	var en_faena := estado == E.GOLPE or combo_t > 0.0
	arma = cual
	w = ARMAS[cual]
	sprite.sprite_frames = w.hoja
	sprite.offset = -w.pies
	if callado:
		return
	Sonido.tocar("arma")
	brillar(w.color, 0.6)
	if estado == E.GOLPE and golpe.hecho:
		golpe.cancela = 0.0     # cambiar de arma a mitad de cadena deja seguir al momento
	if en_faena and combo > 0:
		arena.estilo("cambio", 8.0)


func brillar(color: Color, fuerza: float) -> void:
	color_destello = color
	destello = fuerza


func dir_de(a: float) -> String:
	return DIRS[posmod(roundi(a / (PI / 4)), 8)]


func gesto(d: String, k: float, espejo := false) -> void:
	# k: de 0 a 1 antes del impacto; de 1 a 2, después
	var nombre: String = "ataque_" + (ESPEJO[d] if espejo else d)
	var n: int = w.hoja.get_frame_count(nombre)
	var f: int = roundi(lerpf(1.0, w.impacto, k)) if k < 1.0 else w.impacto + int((k - 1.0) * (n - w.impacto))
	sprite.flip_h = espejo
	if sprite.animation != nombre:
		sprite.animation = nombre
	sprite.pause()
	sprite.frame = clampi(f, 0, n - 1)


func animar() -> void:
	destello = move_toward(destello, 0.0, get_physics_process_delta_time() * 6.0)
	piel.set_shader_parameter("destello", destello)
	piel.set_shader_parameter("color_destello", color_destello)
	piel.set_shader_parameter("contorno", Color("#ffd23f", 0.9) if contra_t > 0.0 else Color("#bff6ff", 0.9) if parry_t > 0.0 else Color(0, 0, 0, 0))
	sprite.modulate.a = 0.55 if inv_t > 0.0 and estado == E.LIBRE and fmod(inv_t, 0.12) < 0.05 else 1.0
	queue_redraw()
	if estado == E.MUERTO:
		return
	var d := dir_de(mira)
	match estado:
		E.GOLPE:
			var k: float = t / golpe.impacto if t < golpe.impacto else 1.0 + minf((t - golpe.impacto) / (golpe.dura - golpe.impacto), 0.99)
			if golpe.giro and t >= golpe.impacto * 0.6:
				# el molinete: el mismo fotograma del golpe, girando por las ocho direcciones
				var v := clampf((t - golpe.impacto * 0.6) / (golpe.cancela - golpe.impacto * 0.6), 0.0, 1.0)
				d = DIRS[posmod(DIRS.find(d) + int(v * 8.0), 8)]
				k = 1.0 if v < 1.0 else k
			gesto(d, k, golpe.espejo)
		E.CARGANDO:
			gesto(d, 0.1)
			sprite.position.x = randf_range(-1.0, 1.0) * carga * 2.0
			return
		E.EMBESTIDA, E.CONTRA:
			gesto(d, 1.0 if t < 0.16 else 1.4)
		E.REMATE:
			gesto(d, 0.2 if not golpe.hecho else 1.1)
		E.ESPECIAL:
			gesto(d, 1.1)
		E.HERIDO:
			gesto(d, 0.0)
		_:
			sprite.flip_h = false
			if pose_parry > 0.0:
				gesto(d, 0.4 if parry_t > 0.0 and parry_espera > 0.0 else 1.0)
			elif estado == E.ESQUIVA:
				sprite.animation = "andar_" + d
				sprite.pause()
				sprite.frame = 1
			elif velocity.length() > 30.0 and mov.length() > 0.1:
				mira = lerp_angle(mira, mov.angle(), 0.35)
				sprite.speed_scale = velocity.length() / 185.0
				if sprite.animation != "andar_" + dir_de(mira) or not sprite.is_playing():
					var f := sprite.frame if sprite.animation.begins_with("andar") else 0
					sprite.play("andar_" + dir_de(mira))
					sprite.frame = f
			else:
				mira = angulo
				sprite.speed_scale = 1.0
				if sprite.animation != "reposo_" + dir_de(mira) or not sprite.is_playing():
					sprite.play("reposo_" + dir_de(mira))
	sprite.position.x = 0.0
	# estirarse al esquivar y encogerse al pegar
	var quiere := Vector2(2, 2)
	if estado == E.ESQUIVA:
		quiere = Vector2(2.24, 1.8)
	sprite.scale = sprite.scale.lerp(quiere, 0.25)


func _estela(delta: float, si: bool) -> void:
	estela_t -= delta
	if not si or estela_t > 0.0:
		return
	estela_t = 0.028
	var copia := Sprite2D.new()
	copia.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	copia.centered = false
	copia.offset = sprite.offset
	copia.flip_h = sprite.flip_h
	copia.scale = sprite.scale
	copia.global_position = global_position
	copia.modulate = Color("#7df5ff", 0.5) if estado != E.CONTRA else Color("#ffd23f", 0.6)
	copia.z_index = -1
	arena.mundo.add_child(copia)
	var tw := copia.create_tween()
	tw.tween_property(copia, "modulate:a", 0.0, 0.22)
	tw.tween_callback(copia.queue_free)


func _draw() -> void:
	draw_set_transform(Vector2(0, -2), 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2.ZERO, 24.0, Color(0, 0, 0, 0.4))
	draw_set_transform(Vector2.ZERO)
	if estado == E.MUERTO:
		return
	# la flechita del suelo que dice hacia dónde se apunta
	var a := Vector2.from_angle(angulo)
	draw_set_transform(Vector2(0, -4), 0.0, Vector2(1.0, 0.86))
	var punta := a * 46.0
	draw_colored_polygon(PackedVector2Array([punta, a * 36.0 + a.orthogonal() * 6.0, a * 36.0 - a.orthogonal() * 6.0]), Color(1, 1, 1, 0.45))
	if parry_t > 0.0:
		draw_arc(Vector2(0, -34), 42.0, 0.0, TAU, 28, Color("#bff6ff", 0.8), 3.0)
	if estado == E.CARGANDO:
		draw_arc(Vector2.ZERO, 34.0, -PI / 2, -PI / 2 + TAU * carga, 28, w.color, 5.0)
	draw_set_transform(Vector2.ZERO)
