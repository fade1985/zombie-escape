# El jugador automático, para probar que nada falla y sacar fotos:
#   -- --bot [--olas N] [--maestria 0.8] [--semilla 1] [--arma katana] [--desde N]   juega solo y escribe el resumen
#   -- --bot --fotos CARPETA                                      además guarda una foto de cada jugada
#   -- --mandos                                                   comprueba ratón, teclado y mando
#   -- --entreno                                                  hace el entrenamiento entero
extends Node

var arena: Node2D
var mov := Vector2.ZERO
var angulo := 0.0
var mantiene := false
var olas := 6
var maestria := 0.8
var fotos := ""
var _hechas := {}
var _decidido := {}      # lo que va a hacer con cada golpe: "parry", "esquivar" o "" (se lo come)
var _t := 0.0
var _pulsa := 0.0
var _carga := 0.0
var _hora := 0.0
var _fin := 0.0
var _por_ola := []
var _ola := 0
var _lentas := 0
var _imagenes := 0
var _args: PackedStringArray


func _dato(nombre: String, si_no: String) -> String:
	var i := _args.find(nombre)
	return _args[i + 1] if i >= 0 and i + 1 < _args.size() else si_no


func _ready() -> void:
	_args = OS.get_cmdline_user_args()
	process_physics_priority = -10
	seed(int(_dato("--semilla", "1")))
	olas = int(_dato("--olas", "6"))
	maestria = float(_dato("--maestria", "0.8"))
	fotos = _dato("--fotos", "")
	await get_tree().process_frame
	if "--mandos" in _args:
		probar_mandos()
		return
	if fotos != "":
		await get_tree().create_timer(0.3).timeout
		await foto("menu")
	arena.hud.menu.hide()
	arena.jugador.bot = self
	arena.jugador.ha_hecho.connect(func(que): foto_luego(que))
	arena.jugador.poner_arma(_dato("--arma", "bate"), true)
	if "--entreno" in _args:
		arena.entrenar()
		foto_luego("entreno")
	else:
		arena.jugar()
		arena.oleada = int(_dato("--desde", "1")) - 1
		_ola = arena.oleada
	if "--panel" in _args:
		arena.hud.panel.show()


func _process(_delta: float) -> void:
	if Engine.get_process_frames() > 90 and Tiempo.real > 0.026:
		_lentas += 1
	_imagenes += 1


func foto_luego(que: String) -> void:
	if fotos == "" or _hechas.get(que, 0) >= 2:
		return
	_hechas[que] = _hechas.get(que, 0) + 1
	var n: int = _hechas[que]
	for i in 4 if que != "especial" else 1:
		await get_tree().process_frame
	foto("%s-%d" % [que, n])


func foto(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(fotos.path_join(nombre + ".png"))


func _physics_process(delta: float) -> void:
	if arena.jugador.bot != self:
		return
	_t += delta
	_hora += delta
	if fotos != "":
		for e in arena.enemigos:
			if e.atacando() and not e.pegado and e.t > e.dura_aviso() * 0.8:
				var forma: String = e.golpe.get("forma", "")
				foto_luego("aviso-%s-%s" % [e.tipo, forma])
	_pulsa -= delta
	_carga -= delta
	var j: Jugador = arena.jugador
	if arena.oleada != _ola:
		if _ola > 0:
			_por_ola.append("ola %d: %.0f s, vida %d, golpes recibidos %d" % [_ola, _t, j.vida, arena.recibidos])
		_ola = arena.oleada
		_t = 0.0
	if arena.modo == "derrota" or (arena.modo == "jugando" and arena.oleada > olas) or _hora > 420.0:
		_fin += delta
		if _fin > (1.5 if arena.modo == "derrota" else 0.0):
			resumen()
		return
	if arena.modo == "jugando" and "--entreno" in _args:
		print("ENTRENO COMPLETO en %.0f s" % _hora)
		get_tree().quit()
		return
	if arena.enemigos.is_empty():
		mov = Vector2.ZERO
		return
	var leccion := ""
	if arena.modo == "entreno":
		leccion = arena.LECCIONES[mini(arena.leccion, arena.LECCIONES.size() - 1)].que
	if defenderse(j, leccion):
		return
	atacar(j, leccion)


func defenderse(j: Jugador, leccion: String) -> bool:
	for p in get_tree().get_nodes_in_group("proyectiles"):
		if p.enemigo and p.global_position.distance_to(j.global_position) < 85.0 and randf() < maestria * 0.2:
			j.pedir("parry")
			return true
	for e in arena.enemigos:
		if not e.atacando():
			continue
		var falta: float = e.dura_aviso() - e.t
		if e.pegado:       # la carga del jefe: apartarse de lado
			falta = 0.0 if e.global_position.distance_to(j.global_position) < 170.0 else 9.0
		if falta > 0.1:
			_decidido.erase(e)
			continue
		if _decidido.has(e):
			continue
		var alcance: float = e.golpe.alcance + e.golpe.get("avance", 0.0) + 20.0
		var centro: Vector2 = e.meta if e.golpe.get("forma", "") == "salto" else e.global_position
		if centro.distance_to(j.global_position) > alcance and not e.pegado:
			continue
		if randf() > maestria:
			_decidido[e] = ""
			continue
		var fuera: Vector2 = centro.direction_to(j.global_position)
		if e.golpe.get("rojo", false) or leccion == "perfecta" or (leccion == "" and randf() < 0.25):
			_decidido[e] = "esquivar"
			mov = fuera if not e.pegado else Vector2.from_angle(e.angulo).orthogonal()
			mantiene = false
			j.pedir("esquivar")
		else:
			_decidido[e] = "parry"
			j.pedir("parry")
		return true
	return false


func atacar(j: Jugador, leccion: String) -> void:
	var blanco: Node2D = null
	var nota := INF
	for e in arena.enemigos:
		var n: float = e.global_position.distance_to(j.global_position) - (200.0 if e.roto() else 0.0)
		if n < nota:
			nota = n
			blanco = e
	var hacia: Vector2 = blanco.global_position - j.global_position
	angulo = hacia.angle()
	var lejos: float = hacia.length() - blanco.radio
	mov = hacia.normalized() if lejos > 70.0 else hacia.normalized().orthogonal() * 0.5
	if leccion in ["parry", "perfecta", "contra"] and j.contra_t <= 0.0:
		mantiene = false
		return
	if j.energia >= 100.0 and (arena.enemigos.size() >= 3 or blanco.grande() or leccion == "especial"):
		j.pedir("especial")
	if _carga > 0.0:
		mantiene = _carga > 0.1
		return
	mantiene = false
	if _pulsa > 0.0:
		return
	_pulsa = randf_range(0.09, 0.15)
	if leccion == "embestida":
		if j.estado == Jugador.E.ESQUIVA:
			j.pedir("atacar")
		elif lejos > 60.0:
			j.pedir("esquivar")
		return
	if lejos < 170.0 or j.contra_t > 0.0:
		j.pedir("atacar")
		if randf() < 0.05 or leccion == "pared":
			_carga = 1.0
	elif randf() < 0.06 and j.cargas >= 2.0:
		j.pedir("esquivar")
	elif j.estado == Jugador.E.ESQUIVA:
		j.pedir("atacar")
	if randf() < 0.02:
		j.poner_arma(Jugador.ORDEN.pick_random())


# --mandos: pulsa de verdad (ratón, teclado y mando) y mira que cada cosa haga lo suyo
func probar_mandos() -> void:
	var j: Jugador = arena.jugador
	for b in arena.hud.menu.find_children("*", "Button", true, false):
		if b.text == "Pelear":
			var centro: Vector2 = get_viewport().get_final_transform() * b.get_global_rect().get_center()
			await raton(MOUSE_BUTTON_LEFT, true, centro)
			await raton(MOUSE_BUTTON_LEFT, false, centro)
	mira_que("clic en Pelear", arena.modo == "jugando" and not arena.hud.menu.visible)
	arena.descanso = 999.0
	await tecla(KEY_D, true, 0.3)
	mira_que("D anda a la derecha", j.velocity.x > 200.0)
	await tecla(KEY_D, false, 0.2)
	await raton(MOUSE_BUTTON_LEFT, true)
	mira_que("clic: golpe", j.estado == Jugador.E.GOLPE)
	await espera(0.45)
	mira_que("mantener: carga", j.estado == Jugador.E.CARGANDO)
	await espera(0.45)
	await raton(MOUSE_BUTTON_LEFT, false)
	mira_que("soltar: golpe cargado", j.estado == Jugador.E.GOLPE and j.golpe.has("cargado"))
	await espera(0.6)
	await raton(MOUSE_BUTTON_RIGHT, true)
	mira_que("clic derecho: parry", j.parry_t > 0.0)
	await raton(MOUSE_BUTTON_LEFT, true)
	await raton(MOUSE_BUTTON_LEFT, false)
	mira_que("atacar no quita el parry", j.parry_t > 0.0)
	await espera(0.2)
	mira_que("y el golpe sale después", j.estado == Jugador.E.GOLPE)
	await raton(MOUSE_BUTTON_RIGHT, false)
	await tecla(KEY_SPACE, true, 0.02)
	mira_que("espacio corta el golpe y esquiva", j.estado == Jugador.E.ESQUIVA)
	await tecla(KEY_SPACE, false, 0.5)
	await raton(MOUSE_BUTTON_WHEEL_DOWN, true)
	mira_que("rueda: katana", j.arma == "katana")
	await tecla(KEY_3, true, 0.02)
	mira_que("3: fregona", j.arma == "fregona")
	await tecla(KEY_ESCAPE, true, 0.05)
	await tecla(KEY_ESCAPE, false, 0.05)
	mira_que("Esc: pausa", get_tree().paused and arena.hud.menu.visible)
	await tecla(KEY_ESCAPE, true, 0.05)
	await tecla(KEY_ESCAPE, false, 0.05)
	mira_que("Esc: sigue", not get_tree().paused)
	for b in [[JOY_BUTTON_X, func(): return j.estado == Jugador.E.GOLPE, "X: golpe"], [JOY_BUTTON_RIGHT_SHOULDER, func(): return j.parry_t > 0.0, "RB: parry"],
			[JOY_BUTTON_A, func(): return j.estado == Jugador.E.ESQUIVA, "A: esquiva"]]:
		await espera(0.7)
		var ev := InputEventJoypadButton.new()
		ev.button_index = b[0]
		ev.pressed = true
		Input.parse_input_event(ev)
		await espera(0.03)
		mira_que("mando, " + b[2], b[1].call())
		ev = ev.duplicate()
		ev.pressed = false
		Input.parse_input_event(ev)
	await espera(0.5)
	var gatillo := InputEventJoypadMotion.new()
	gatillo.axis = JOY_AXIS_TRIGGER_RIGHT
	gatillo.axis_value = 1.0
	Input.parse_input_event(gatillo)
	await espera(0.03)
	mira_que("mando, RT: golpe", j.estado == Jugador.E.GOLPE)
	j.danar(500.0, j.global_position + Vector2(10, 0))
	await espera(1.6)
	mira_que("sin vida: derrota", arena.modo == "derrota")
	await tecla(KEY_R, true, 0.05)
	mira_que("R: otra vez", arena.modo == "jugando" and j.vida == 100.0)
	print("FIN mandos: %d fallos" % _fallos)
	get_tree().quit()


var _fallos := 0

func mira_que(que: String, bien: bool) -> void:
	print("FIN %s  %s" % ["bien " if bien else "FALLA", que])
	_fallos += 0 if bien else 1


func espera(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func tecla(k: Key, abajo: bool, s: float) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = k
	ev.keycode = k
	ev.pressed = abajo
	Input.parse_input_event(ev)
	await espera(s)


func raton(b: MouseButton, abajo: bool, donde := Vector2(300, 300)) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = b
	ev.pressed = abajo
	ev.position = donde
	ev.global_position = donde
	Input.parse_input_event(ev)
	await espera(0.04)


func resumen() -> void:
	set_physics_process(false)
	print("ola: %d imagenes, %d lentas" % [_imagenes, _lentas])
	for l in _por_ola:
		print(l)
	print("FIN %s | arma %s | maestria %.2f | ola %d | %d s | recibidos %d | %s" % [arena.modo, arena.jugador.arma, maestria, arena.oleada, arena.reloj, arena.recibidos, arena.cuentas])
	get_tree().quit()
