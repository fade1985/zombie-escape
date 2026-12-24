# La sala de la prueba: monta el suelo, las paredes y a Johnny; suelta las oleadas, reparte los turnos de ataque de los
# zombis, lleva el ritmo (la nota de lo bien que se pelea) y el entrenamiento.
extends Node2D

const SALA := Rect2(-720, -430, 1440, 860)     # el suelo que se pisa
const COLUMNAS := [Vector2(-380, -170), Vector2(380, -170), Vector2(-380, 210), Vector2(380, 210)]
const LADO := 64.0                             # lo que ocupa cada columna en el suelo
const OLEADAS := [
	["normal", "normal", "normal", "normal", "normal"],
	["normal", "normal", "rapido", "normal", "rapido", "normal", "rapido", "normal"],
	["normal", "unas", "normal", "venenoso", "normal", "unas", "rapido", "rapido", "unas"],
	["rapido", "directivo", "rapido", "unas", "normal", "venenoso", "rapido", "directivo", "unas", "directivo", "venenoso"],
	["gigante", "normal", "normal", "rapido", "directivo", "unas", "normal", "rapido", "gigante", "unas"],
	["jefe"],
]
const A_LA_VEZ := 7
const RANGOS := [[0.0, "", Color.WHITE], [14.0, "D", Color("#a8b0c0")], [32.0, "C", Color("#7fd9a0")], [52.0, "B", Color("#5fc8ff")],
	[72.0, "A", Color("#ffb03a")], [90.0, "S", Color("#ff5a9e")]]
const LEMAS := ["", "Barriendo", "Fregando", "Abrillantando", "Desinfectando", "¡IMPECABLE!"]
# El entrenamiento: qué hay que hacer, cuántas veces y qué hace el muñeco mientras ("ataca": si pega)
const LECCIONES := [
	{"que": "cadena", "veces": 2, "ataca": false, "titulo": "CADENA DE GOLPES", "texto": "Pulsa ATACAR cuatro veces seguidas. El cuarto es un molinete."},
	{"que": "parry", "veces": 3, "ataca": true, "titulo": "PARRY", "texto": "Aviso AMARILLO: cuando el zombi suelte el destello, pulsa PARRY."},
	{"que": "contra", "veces": 2, "ataca": true, "titulo": "CONTRAATAQUE", "texto": "Después de un parry, pulsa ATACAR enseguida."},
	{"que": "perfecta", "veces": 2, "ataca": true, "titulo": "ESQUIVA PERFECTA", "texto": "Con el destello, ESQUIVA. El mundo va a cámara lenta: ¡aprovecha y ataca!"},
	{"que": "embestida", "veces": 2, "ataca": false, "titulo": "EMBESTIDA", "texto": "ESQUIVA hacia el zombi y pulsa ATACAR a mitad de la esquiva."},
	{"que": "pared", "veces": 1, "ataca": false, "titulo": "GOLPE CARGADO", "texto": "MANTÉN pulsado ATACAR y suéltalo al llenarse el círculo. Estámpalo contra una pared."},
	{"que": "remate", "veces": 1, "ataca": true, "titulo": "REMATE", "texto": "Golpes y parrys llenan su barra amarilla. Cuando esté ROTO, ATACA."},
	{"que": "especial", "veces": 1, "ataca": false, "titulo": "ZAFARRANCHO", "texto": "Tu barra azul está llena: pulsa ZAFARRANCHO."},
]

var enemigos: Array = []
var jugador: Jugador
var mundo: Node2D             # lo que se ordena por altura: Johnny, los zombis, las columnas
var suelo_avisos: Node2D
var manchas: Node2D
var fx: Particulas
var hud: CanvasLayer
var camara: Camera2D
var tinte: CanvasModulate
var modo := "titulo"          # titulo, jugando, entreno, derrota
var oleada := 0
var cola := []
var salir_t := 0.0
var descanso := 0.0
var turno_t := 0.0
var ritmo := 0.0
var ritmo_t := 0.0
var rango := 0
var ultimos := []
var aciertos := 0
var aciertos_t := 0.0
var muertos := 0
var reloj := 0.0
var cuentas := {}             # cuántas veces se ha hecho cada cosa (para el resumen y las pruebas)
var recibidos := 0
var leccion := 0
var hechas := 0
var oscuro := 0.0
var oscuro_quiere := 0.0
var _t := 0.0


func _ready() -> void:
	poner_controles()
	montar_sala()
	fx = Particulas.new()
	add_child(fx)
	jugador = Jugador.new()
	jugador.arena = self
	mundo.add_child(jugador)
	jugador.global_position = Vector2(0, 60)
	jugador.ha_hecho.connect(_ha_hecho)
	camara = Camera2D.new()
	add_child(camara)
	camara.make_current()
	hud = preload("res://scripts/hud.gd").new()
	hud.arena = self
	add_child(hud)
	get_tree().set_auto_accept_quit(true)
	if not OS.get_cmdline_user_args().is_empty():
		var prueba: Node = preload("res://scripts/prueba.gd").new()
		prueba.arena = self
		add_child(prueba)


# ---------------------------------------------------------------- montaje

func poner_controles() -> void:
	var teclas := {"izquierda": [KEY_A, KEY_LEFT], "derecha": [KEY_D, KEY_RIGHT], "arriba": [KEY_W, KEY_UP], "abajo": [KEY_S, KEY_DOWN],
		"atacar": [KEY_J], "parry": [KEY_K, KEY_E], "esquivar": [KEY_SPACE, KEY_SHIFT, KEY_L], "especial": [KEY_Q, KEY_F],
		"arma_1": [KEY_1], "arma_2": [KEY_2], "arma_3": [KEY_3], "arma_sig": [], "arma_ant": [], "pausa": [KEY_ESCAPE], "panel": [KEY_F1],
		"reiniciar": [KEY_R]}
	var ratones := {"atacar": [MOUSE_BUTTON_LEFT], "parry": [MOUSE_BUTTON_RIGHT], "especial": [MOUSE_BUTTON_MIDDLE],
		"arma_sig": [MOUSE_BUTTON_WHEEL_DOWN], "arma_ant": [MOUSE_BUTTON_WHEEL_UP]}
	var botones := {"atacar": [JOY_BUTTON_X], "parry": [JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_B], "esquivar": [JOY_BUTTON_A, JOY_BUTTON_LEFT_SHOULDER],
		"especial": [JOY_BUTTON_Y], "arma_sig": [JOY_BUTTON_DPAD_RIGHT], "arma_ant": [JOY_BUTTON_DPAD_LEFT], "pausa": [JOY_BUTTON_START]}
	var ejes := {"izquierda": [JOY_AXIS_LEFT_X, -1.0], "derecha": [JOY_AXIS_LEFT_X, 1.0], "arriba": [JOY_AXIS_LEFT_Y, -1.0],
		"abajo": [JOY_AXIS_LEFT_Y, 1.0], "atacar": [JOY_AXIS_TRIGGER_RIGHT, 1.0], "especial": [JOY_AXIS_TRIGGER_LEFT, 1.0]}
	for accion in teclas:
		InputMap.add_action(accion, 0.4)
		for k in teclas[accion]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(accion, ev)
		for b in ratones.get(accion, []):
			var ev := InputEventMouseButton.new()
			ev.button_index = b
			InputMap.action_add_event(accion, ev)
		for b in botones.get(accion, []):
			var ev := InputEventJoypadButton.new()
			ev.button_index = b
			InputMap.action_add_event(accion, ev)
		if ejes.has(accion):
			var ev := InputEventJoypadMotion.new()
			ev.axis = ejes[accion][0]
			ev.axis_value = ejes[accion][1]
			InputMap.action_add_event(accion, ev)


func dibujo(nombre: String, donde: Rect2, padre: Node, z := 0) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://assets/sprites/%s.png" % nombre)
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.region_enabled = true
	s.region_rect = Rect2(Vector2.ZERO, donde.size / 2.0)
	s.scale = Vector2(2, 2)
	s.centered = false
	s.position = donde.position
	s.z_index = z
	padre.add_child(s)
	return s


func muro(r: Rect2) -> void:
	var cuerpo := StaticBody2D.new()
	cuerpo.collision_layer = 1
	var c := CollisionShape2D.new()
	var f := RectangleShape2D.new()
	f.size = r.size
	c.shape = f
	cuerpo.position = r.get_center()
	cuerpo.add_child(c)
	add_child(cuerpo)


func montar_sala() -> void:
	tinte = CanvasModulate.new()
	tinte.color = Color(0.56, 0.54, 0.70)
	add_child(tinte)
	dibujo("suelo-linoleo", SALA, self, -20).modulate = Color(0.72, 0.72, 0.80)
	dibujo("pared-pasillo-torre", Rect2(SALA.position - Vector2(0, 96), Vector2(SALA.size.x, 96)), self, -20)
	var sombra := Polygon2D.new()      # la sombra al pie de la pared
	sombra.polygon = PackedVector2Array([SALA.position, SALA.position + Vector2(SALA.size.x, 0), SALA.position + Vector2(SALA.size.x, 26), SALA.position + Vector2(0, 26)])
	sombra.vertex_colors = PackedColorArray([Color(0, 0, 0, 0.55), Color(0, 0, 0, 0.55), Color(0, 0, 0, 0), Color(0, 0, 0, 0)])
	sombra.z_index = -19
	add_child(sombra)
	manchas = Node2D.new()
	manchas.z_index = -18
	add_child(manchas)
	suelo_avisos = Node2D.new()
	suelo_avisos.z_index = -10
	add_child(suelo_avisos)
	mundo = Node2D.new()
	mundo.y_sort_enabled = true
	add_child(mundo)
	var g := 200.0
	muro(Rect2(SALA.position - Vector2(g, g), Vector2(SALA.size.x + g * 2, g)))
	muro(Rect2(SALA.position.x - g, SALA.end.y, SALA.size.x + g * 2, g))
	muro(Rect2(SALA.position - Vector2(g, g), Vector2(g, SALA.size.y + g * 2)))
	muro(Rect2(SALA.end.x, SALA.position.y - g, g, SALA.size.y + g * 2))
	for c in COLUMNAS:
		muro(Rect2(c - Vector2(LADO, LADO) * 0.5, Vector2(LADO, LADO)))
		var col := Node2D.new()
		col.position = c + Vector2(0, LADO * 0.5)
		mundo.add_child(col)
		dibujo("pared-pasillo-torre", Rect2(-LADO * 0.5, -96, LADO, 96), col).modulate = Color(0.8, 0.8, 0.9)
		var techo := Polygon2D.new()
		techo.polygon = PackedVector2Array([Vector2(-32, -160), Vector2(32, -160), Vector2(32, -96), Vector2(-32, -96)])
		techo.color = Color("#55586e")
		col.add_child(techo)
		var borde := Line2D.new()
		borde.points = PackedVector2Array([Vector2(-31, -96), Vector2(-31, -159), Vector2(31, -159), Vector2(31, -96), Vector2(-31, -96)])
		borde.width = 2.0
		borde.default_color = Color("#a9adc4")
		col.add_child(borde)
		var pie := Polygon2D.new()       # su sombra en el suelo
		pie.polygon = PackedVector2Array([c + Vector2(-40, 26), c + Vector2(40, 26), c + Vector2(48, 50), c + Vector2(-48, 50)])
		pie.color = Color(0, 0, 0, 0.3)
		pie.z_index = -19
		add_child(pie)
	# las lámparas
	var degradado := GradientTexture2D.new()
	degradado.gradient = Gradient.new()
	degradado.gradient.colors = PackedColorArray([Color.WHITE, Color(0.35, 0.35, 0.35), Color.BLACK])
	degradado.gradient.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	degradado.fill = GradientTexture2D.FILL_RADIAL
	degradado.fill_from = Vector2(0.5, 0.5)
	degradado.fill_to = Vector2(1.0, 0.5)
	degradado.width = 256
	degradado.height = 256
	for luz in [[Vector2(0, 20), 4.6, Color("#fff0d0"), 0.75], [Vector2(-560, -260), 3.0, Color("#ffb36b"), 0.7], [Vector2(560, -260), 3.0, Color("#7fb4ff"), 0.8],
			[Vector2(-560, 300), 3.0, Color("#7fb4ff"), 0.7], [Vector2(560, 300), 3.0, Color("#ffb36b"), 0.7]]:
		var l := PointLight2D.new()
		l.texture = degradado
		l.texture_scale = luz[1]
		l.position = luz[0]
		l.color = luz[2]
		l.energy = luz[3]
		add_child(l)


# ---------------------------------------------------------------- partidas

func limpiar() -> void:
	for e in enemigos:
		if is_instance_valid(e):
			e.quitar_aviso()
	for n in mundo.get_children():
		if n is Enemigo or n is Proyectil:
			n.queue_free()
	for n in manchas.get_children() + suelo_avisos.get_children():
		n.queue_free()
	enemigos.clear()
	cola.clear()
	fx.limpiar()
	Tiempo.reiniciar()
	ritmo = 0.0
	rango = 0
	ultimos.clear()
	aciertos = 0
	muertos = 0
	reloj = 0.0
	recibidos = 0
	cuentas.clear()
	oscuro_quiere = 0.0
	jugador.reiniciar(Vector2(0, 60))
	get_tree().paused = false


func jugar() -> void:
	limpiar()
	modo = "jugando"
	oleada = 0
	descanso = 1.0


func entrenar() -> void:
	limpiar()
	modo = "entreno"
	leccion = 0
	hechas = 0
	poner_leccion()


func derrota() -> void:
	modo = "derrota"


func siguiente_oleada() -> void:
	oleada += 1
	if oleada <= OLEADAS.size():
		cola = OLEADAS[oleada - 1].duplicate()
	else:
		# después del jefe, sin fin: cada vez más y peores
		var extra := oleada - OLEADAS.size()
		cola = []
		for i in 6 + extra * 2:
			cola.append(["normal", "rapido", "unas", "directivo", "venenoso"].pick_random())
		if extra % 2 == 1:
			cola.push_front("gigante")
		if extra % 4 == 0:
			cola.push_front("jefe")
	salir_t = 0.0
	Sonido.tocar("oleada")
	hud.cartel("JEFE" if cola[0] == "jefe" else "OLEADA %d" % oleada, "El antidisturbios: para su serie entera" if cola[0] == "jefe" else "")


func soltar(tipo: String, pos := Vector2.INF) -> Enemigo:
	var e := Enemigo.new()
	e.preparar(tipo, self)
	if pos == Vector2.INF:
		# por un borde de la sala, no encima de Johnny
		for i in 12:
			pos = Vector2(randf_range(SALA.position.x + 50, SALA.end.x - 50), randf_range(SALA.position.y + 40, SALA.end.y - 40))
			match randi() % 4:
				0: pos.x = SALA.position.x + 50
				1: pos.x = SALA.end.x - 50
				2: pos.y = SALA.position.y + 40
				3: pos.y = SALA.end.y - 40
			var lejos := pos.distance_to(jugador.global_position)
			if lejos > 260.0 and lejos < 760.0:
				break
	e.position = libre(pos, e.radio)
	enemigos.append(e)
	mundo.add_child(e)
	fx.polvo(e.position, 16)
	return e


func refuerzos(tipos: Array) -> void:
	for tipo in tipos:
		soltar(tipo)


func ha_muerto(e: Enemigo) -> void:
	enemigos.erase(e)
	muertos += 1
	sumar("muertos")
	if e.d.get("jefe", false):
		Tiempo.ralentizar(1.6, 0.12)
		Tiempo.acercar(1.35, 1.4)
		Tiempo.temblar(1.0)
		hud.cartel("¡LIMPIO!", "Ahora, oleadas sin fin")
		for otro in enemigos.duplicate():
			otro.recibir(999.0, e.global_position.direction_to(otro.global_position), {"fuerte": true, "tipo": "onda", "lanza": 500.0})
	elif enemigos.is_empty() and cola.is_empty() and modo == "jugando":
		Tiempo.ralentizar(0.7, 0.15)
		Tiempo.acercar(1.15, 0.6)


# ---------------------------------------------------------------- entrenamiento

func poner_leccion() -> void:
	for e in enemigos.duplicate():
		e.quitar_aviso()
		e.queue_free()
	enemigos.clear()
	hechas = 0
	var m := soltar("normal", Vector2(170, 60) if jugador.global_position.x < 100.0 else Vector2(-170, 60))
	m.maniqui = true
	m.espera = 1.2
	if LECCIONES[leccion].que == "remate":
		m.postura = m.d.postura * 0.5
	if LECCIONES[leccion].que == "especial":
		jugador.energia = 100.0
		for x in [-1.0, 1.0]:
			var otro := soltar("normal", Vector2(x * 200.0, -120))
			otro.maniqui = true


func _ha_hecho(que: String) -> void:
	sumar(que)
	if modo == "entreno" and leccion < LECCIONES.size() and LECCIONES[leccion].que == que:
		hechas += 1
		if hechas >= LECCIONES[leccion].veces:
			leccion += 1
			Sonido.tocar("listo")
			if leccion >= LECCIONES.size():
				hud.cartel("¡A TRABAJAR!", "")
				await get_tree().create_timer(1.6).timeout
				if modo == "entreno":
					jugar()
			else:
				await get_tree().create_timer(0.9).timeout
				if modo == "entreno":
					poner_leccion()


# ---------------------------------------------------------------- turnos: quién puede atacar

func hay_turno() -> bool:
	if turno_t > 0.0:
		return false
	var van := 0
	for e in enemigos:
		if e.atacando():
			van += 1
	return van < int(Ajustes.v.atacantes) + (1 if oleada >= 3 else 0) + (1 if oleada > 8 else 0)


func pide_turno(_e: Enemigo) -> bool:
	if not hay_turno():
		return false
	turno_t = 0.34 if oleada < 3 else 0.24     # que no salten dos en el mismo instante
	return true


# ---------------------------------------------------------------- ritmo

func sumar(que: String) -> void:
	cuentas[que] = cuentas.get(que, 0) + 1


# Repetir siempre lo mismo suma cada vez menos: variar es lo que sube la nota
func estilo(tipo: String, puntos: float) -> void:
	var repes := ultimos.count(tipo)
	ultimos.append(tipo)
	if ultimos.size() > 6:
		ultimos.pop_front()
	ritmo = minf(ritmo + puntos * 0.55 / (1.0 + repes * 0.55), 100.0)
	ritmo_t = 1.8


func acierto() -> void:
	aciertos += 1
	aciertos_t = 2.6


func golpeado() -> void:
	ritmo = maxf(ritmo - 26.0, 0.0)
	aciertos = 0
	recibidos += 1
	hud.susto()


func brio() -> float:
	return 1.0 + 0.16 * ritmo / 100.0


func fuerza() -> float:
	return 1.0 + 0.35 * ritmo / 100.0


# ---------------------------------------------------------------- la sala

func en_pared(p: Vector2, margen: float) -> bool:
	if not SALA.grow(-margen).has_point(p):
		return true
	for c in COLUMNAS:
		if Rect2(c - Vector2(LADO, LADO) * 0.5, Vector2(LADO, LADO)).grow(margen).has_point(p):
			return true
	return false


# El sitio pisable más cercano a "p" para alguien de ese radio
func libre(p: Vector2, radio: float) -> Vector2:
	var r := SALA.grow(-radio - 2.0)
	p = p.clamp(r.position, r.end)
	for c in COLUMNAS:
		var caja := Rect2(c - Vector2(LADO, LADO) * 0.5, Vector2(LADO, LADO)).grow(radio + 2.0)
		if caja.has_point(p):
			var fuera: Vector2 = p - c
			if absf(fuera.x) > absf(fuera.y):
				p.x = caja.end.x if fuera.x > 0.0 else caja.position.x
			else:
				p.y = caja.end.y if fuera.y > 0.0 else caja.position.y
	return p


func a_la_vista(p: Vector2) -> bool:
	var medio := get_viewport_rect().size * 0.5 / camara.zoom
	var lejos := (p - camara.global_position).abs()
	return lejos.x < medio.x - 10.0 and lejos.y < medio.y - 10.0


func mancha(pos: Vector2) -> void:
	if manchas.get_child_count() > 70:
		manchas.get_child(0).queue_free()
	var s := Sprite2D.new()
	s.texture = load("res://assets/sprites/sangre-suelo-%d.png" % randi_range(1, 12))
	s.position = pos.snapped(Vector2(2, 2))
	s.scale = Vector2(2, 2)
	s.flip_h = randf() < 0.5
	s.modulate.a = 0.8
	manchas.add_child(s)


func oscurecer(si: bool) -> void:
	oscuro_quiere = 1.0 if si else 0.0


# ---------------------------------------------------------------- cada paso

func _physics_process(delta: float) -> void:
	turno_t -= delta * Tiempo.mundo
	if jugador.estado != Jugador.E.ESPECIAL:
		aciertos_t -= delta
		ritmo_t -= delta
	if aciertos_t <= 0.0:
		aciertos = 0
	if ritmo_t <= 0.0:
		ritmo = maxf(ritmo - delta * 9.0, 0.0)
	var nuevo := 0
	for i in RANGOS.size():
		if ritmo >= RANGOS[i][0] and (i > 0 or ritmo <= 0.0 or i == 0):
			nuevo = i
	if ritmo < 1.0:
		nuevo = 0
	if nuevo > rango:
		Sonido.tocar("rango", 0.8 + 0.1 * nuevo)
		hud.salta_rango()
	rango = nuevo
	Sonido.intensidad = ritmo / 100.0 if modo != "titulo" else 0.0
	match modo:
		"jugando":
			reloj += delta
			_oleadas(delta)
		"entreno":
			jugador.vida = maxf(jugador.vida, 60.0)
			if leccion < LECCIONES.size():
				for e in enemigos:
					if not LECCIONES[leccion].ataca:
						e.espera = maxf(e.espera, 0.5)
					else:
						e.espera = minf(e.espera, 0.7)


func _oleadas(delta: float) -> void:
	if enemigos.is_empty() and cola.is_empty():
		descanso -= delta
		if descanso <= 0.0:
			if oleada > 0:
				jugador.vida = minf(jugador.vida + 20.0, Jugador.VIDA)
			siguiente_oleada()
			descanso = 2.2
	elif not cola.is_empty() and enemigos.size() < A_LA_VEZ:
		salir_t -= delta * Tiempo.mundo
		if salir_t <= 0.0:
			soltar(cola.pop_front())
			salir_t = 0.3 if enemigos.size() < 5 else 0.9


func _process(_delta: float) -> void:
	var real: float = Tiempo.real
	_t += real
	if get_tree().paused:
		return
	# la cámara: sigue a Johnny, se adelanta un poco hacia donde apunta y no se sale mucho de la sala
	var va := jugador.global_position + Vector2(0, -20)
	if modo in ["jugando", "entreno"] and jugador.bot == null:
		var asoma := Vector2.from_angle(jugador.angulo) * 40.0
		if not jugador.con_mando:
			asoma = (get_global_mouse_position() - jugador.global_position).limit_length(420.0) * 0.14
		va += asoma
	var medio := get_viewport_rect().size * 0.5
	var r := SALA.grow_individual(60, 150, 60, 60)
	for eje in 2:
		if r.size[eje] < medio[eje] * 2.0:
			va[eje] = r.get_center()[eje]
		else:
			va[eje] = clampf(va[eje], r.position[eje] + medio[eje], r.end[eje] - medio[eje])
	camara.global_position = camara.global_position.lerp(va, 1.0 - exp(-real * 9.0))
	camara.zoom = Vector2.ONE * Tiempo.zoom
	var k: float = Tiempo.trauma * Tiempo.trauma
	camara.offset = Tiempo.tiron + Vector2(sin(_t * 71.0) + sin(_t * 113.0), sin(_t * 83.0) + sin(_t * 127.0)) * 9.0 * k
	# el color de la sala: morado en la cámara lenta, casi negro en el zafarrancho
	oscuro = move_toward(oscuro, oscuro_quiere, real * 5.0)
	var lento := clampf((1.0 - Tiempo.mundo) * 1.2, 0.0, 1.0) * (1.0 - oscuro)
	tinte.color = Color(0.56, 0.54, 0.70).lerp(Color(0.40, 0.33, 0.78), lento).lerp(Color(0.14, 0.20, 0.34), oscuro)


func _unhandled_input(ev: InputEvent) -> void:
	if ev.is_action_pressed("reiniciar") and modo in ["jugando", "derrota"]:
		jugar()
	elif modo == "derrota" and jugador.t > 0.8 and ev.is_action_pressed("atacar"):
		jugar()
