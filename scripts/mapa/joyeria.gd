# La cámara acorazada de la joyería (parte 10 del centro comercial, trozo 2; docs/historial/CENTRO_COMERCIAL.md, «Decidido
# con el dueño (22 oct 2026, para la parte 10)»). La joyería sale una vez por partida (planta.gd, joyeria_planta) y
# su cámara, al fondo, tiene la puerta blindada cerrada (mapa/puerta_bano.gd con "acero") y su cerradura: arrimarse
# a la puerta por el lado de la tienda. Se abre de dos maneras:
#   - en silencio, con la rueda de combinación (1 dic, el dueño; hasta entonces, con la llave dorada que soltaba el
#     guardia de la planta, y hasta el 17 nov, con una tarjeta dorada): al arrimarse, la rueda sale grande en la pantalla
#     (ui/rueda_caja.gd, que cuenta cómo se gira y cuándo se pulsa) y el juego sigue. Tres números (la combinación, al
#     azar: combinacion()), el primero girando a la derecha, el segundo a la izquierda y el tercero a la derecha; cuanto
#     más alta la planta, menos tiempo para pulsar tras el clic del número bueno (MARGEN). Con los tres, la puerta se abre
#     con su clac, sin alarma. Moverse arriba o abajo (o atacar) saca de la rueda, y lo acertado se queda: al volver se
#     sigue desde ahí. La primera vez, la ventana del tutorial «La rueda de la cámara»;
#   - la apertura de emergencia: al fallar OPORTUNIDADES veces en la rueda salta la alarma: sirena, una cuenta atrás de
#     CUENTA segundos y zombis entrando por la entrada de la tienda y por las habitaciones, en grupos cada vez mayores.
#     Hay que aguantar dentro de la joyería: si Johnny sale, la cuenta se para hasta que vuelve. Al acabar, la puerta se
#     abre con un clac.
# Dentro, el premio (trozo 3): una vitrina con un arma Épica (EPICA; Armas.CALIDADES) al azar de las de la tienda,
# mejor una que no lleve Johnny (hasta el 25 oct, un arma creada morada), que al pisarla va a la mano como al
# comprarla, y un fajo de billetes (FAJO, más FAJO_POR_PLANTA por planta). Y el logro «Caja fuerte» al abrir
# la cámara la primera vez (logros.gd). El estado va en planta.joyeria (lo crea planta.gd):
#   sitio, sala (la de la cámara), puerta (su hueco, de apt.puertas), abierta, alarma (-1 sin empezar; si no, los
#   segundos que quedan), la rueda (las pone combinacion() la primera vez: combinacion, los tres números; fijados, los
#   acertados; fallos; y rueda, dónde se dejó) y, con la cámara abierta, premio ({arma, calidad, fajo, pos, cogido}).
# Lo engancha partida.gd: preparar(), al_montar() y recoger(). Los números son provisionales.
# Prueba: -- --captura --edificio centro --joyeria (la alarma y el premio) y --rueda (la rueda, en la normal y en la inversa).
class_name Joyeria
extends Node

const PUERTA := preload("res://scripts/mapa/puerta_bano.gd")
const BILLETE := preload("res://scripts/efectos/billete.gd")
const FAJO := 15              # el fajo de billetes de la cámara...
const FAJO_POR_PLANTA := 5    # ...y lo que suma por planta
const EPICA := 3              # la calidad del arma de la vitrina (Armas.CALIDADES)
const BRILLO := Color("#c06bff")   # el brillo morado de la vitrina (el color de la Épica)
const CUENTA := 40.0          # segundos de la apertura de emergencia
const CADA := [5.0, 3.0]      # segundos entre grupo y grupo, al principio y al final
const GRUPO := [2, 4]         # zombis por grupo, al principio y al final (y uno más por cada dos plantas)
const TOPE := 24              # zombis a la vez, como mucho
# (18 nov: sin la dependienta, lo pidió el dueño: su barrera en plena oleada era demasiado)
const TIPOS := [["normal", "normal", "lento", "rapido"],
	["normal", "rapido", "rapido", "vigilante", "explosivo"]]
const SIRENA := 6.0           # cada cuánto suena la sirena
const DELANTE := 64.0         # a qué distancia de la puerta sale la rueda
const MARGEN := [0.8, 0.6, 0.4]   # segundos para pulsar tras el clic del número bueno: planta 1, 2 y de la 3 en adelante
const SENTIDOS := [-1, 1, -1]  # hacia dónde se gira para cada número (RuedaCaja: -1 a la derecha, +1 a la izquierda)
const OPORTUNIDADES := 3       # los fallos que se pueden tener en la rueda: al último, la alarma
const ROJO := Color("#ff4f5e")

var partida: Node
var puerta: Node2D = null     # la puerta blindada montada (null si no estamos en la joyería o ya está abierta)
var capa: Control             # la cuenta atrás, en la pantalla
var rueda := RuedaCaja.new()  # la rueda de combinación, en la pantalla (ui/rueda_caja.gd)
var listo := true             # hay que apartarse de la puerta antes de que vuelva a salir la rueda
var grupo_t := 0.0
var sirena_t := 0.0
var tiempo := 0.0
var cuenta := false           # ya ha sonado el aviso de los últimos 10 segundos


func preparar(p: Node) -> void:
	partida = p
	capa = Control.new()
	capa.name = "Joyeria"
	capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.set_anchors_preset(Control.PRESET_FULL_RECT)
	capa.draw.connect(dibujar)
	var pantalla: Node = p.get_node("Pantalla")
	pantalla.add_child(capa)
	pantalla.move_child(capa, p.negro.get_index())   # por debajo del fundido a negro
	pantalla.add_child(rueda)
	pantalla.move_child(rueda, p.negro.get_index())
	rueda.acierto.connect(_al_acertar)
	rueda.fallo.connect(_al_fallar)
	rueda.salir.connect(dejar_rueda)


# Los datos de la joyería de esta planta ({} si no la tiene)
func datos() -> Dictionary:
	return partida.planta.get("joyeria", {})


func en_joyeria() -> bool:
	var d := datos()
	return not d.is_empty() and partida.aqui == d.sitio


# La alarma está sonando: la cuenta atrás, empezada y sin acabar
func alarma() -> bool:
	var d := datos()
	return not d.is_empty() and d.alarma >= 0.0 and not d.abierta


# Al montar un sitio: en la joyería, la puerta blindada (si sigue cerrada) y, si ya está abierta, la vitrina del premio
func al_montar(idx: int, _sitio: Dictionary, nuevo: bool) -> void:
	var d := datos()
	if d.is_empty():
		return
	listo = false   # (por si se monta con Johnny ya delante de la puerta)
	if idx == d.sitio and not d.abierta:
		partida.tutorial("joyeria")   # (16 nov: cómo se abre la cámara, en su ventana; los avisos de abajo no se ven)
		puerta = PUERTA.new()
		puerta.acero = true
		puerta.montar(d.puerta)
		partida.mapa.cosas.add_child(puerta)
		partida.mapa.rehornear()   # que los zombis no cuenten con pasar por ahí
	if not nuevo:
		return   # (la vitrina ya está en el mapa guardado)
	if idx == d.sitio and d.abierta and d.has("premio") and not d.premio.cogido:
		poner_premio()   # la vitrina sigue dentro hasta que se coja


# Antes de cambiar de sitio: la puerta se queda en el mapa si ya está abierta y, si no, se quita, porque la vuelve a
# poner al_montar (la cuenta atrás, si sigue, espera a que Johnny vuelva)
func recoger() -> void:
	dejar_rueda()
	if is_instance_valid(puerta) and puerta.abierta == 0.0 and not puerta.abriendo:
		puerta.queue_free()
	puerta = null


func _physics_process(delta: float) -> void:
	if partida == null or partida.mapa == null or partida.cambiando or partida.terminada or not partida.johnny.vivo:
		dejar_rueda()
		return
	if not en_joyeria():
		dejar_rueda()
		return
	var d := datos()
	tiempo += delta
	if not d.abierta and puerta:
		mirar_lector()
	if not alarma():
		return
	capa.queue_redraw()
	d.alarma -= delta
	sirena_t -= delta
	if sirena_t <= 0.0:
		sirena_t = SIRENA
		Sonido.tocar("alarma")
	if d.alarma <= 10.0 and not cuenta:   # los últimos 10 segundos: aviso
		cuenta = true
		Sonido.tocar("jefe")
	grupo_t -= delta
	if grupo_t <= 0.0 and d.alarma > 3.0:
		var k: float = 1.0 - d.alarma / CUENTA
		grupo_t = lerpf(CADA[0], CADA[1], k)
		var extra: int = (partida.planta.num - 1) / 2
		grupo(roundi(lerpf(GRUPO[0], GRUPO[1], k)) + extra, TIPOS[0] if k < 0.5 else TIPOS[1])
	if d.alarma <= 0.0:
		abrir(Idioma.t("¡Clac! Se acabó la cuenta: la cámara acorazada se ha abierto"))


# La cerradura: arrimarse a la puerta blindada por el lado de la tienda. Sale la rueda (si no hay alarma ni se han gastado
# las oportunidades); mientras está, Johnny quieto y sin disparar. Para que vuelva a salir hay que apartarse antes
func mirar_lector() -> void:
	var d := datos()
	var p: Vector2 = partida.johnny.global_position
	var delante: bool = p.distance_to(puerta.caja.get_center()) < DELANTE and partida.mapa.zona_en(p) != d.sala
	if rueda.activa:
		if not delante or alarma():
			dejar_rueda()   # (algo lo ha apartado: un empujón, la esquiva...)
		else:
			partida.johnny.sin_mandos = 0.1   # quieto y sin atacar (johnny.gd), mientras siga con ella
			partida.johnny.velocity = Vector2.ZERO
		return
	if not delante:
		listo = true
		return
	if not listo:
		return
	listo = false
	if alarma():
		partida.decir(Idioma.n("Aguanta: la cámara se abre en %d segundo", "Aguanta: la cámara se abre en %d segundos", ceili(d.alarma)) % ceili(d.alarma))
		return
	combinacion()
	if d.fallos >= OPORTUNIDADES:
		return   # (ya saltó la alarma: la cámara se abre al acabar la cuenta)
	partida.tutorial("rueda")   # (la primera vez, cómo se usa: sale encima y para el juego mientras se lee)
	var planta: int = partida.planta.num
	# (en el lado de la pantalla contrario al de Johnny: la cámara no siempre lo tiene en medio, en los bordes del mapa se para)
	rueda.a_la_izquierda = partida.johnny.get_global_transform_with_canvas().origin.x > partida.get_viewport().get_visible_rect().size.x / 2.0
	rueda.abrir(d.rueda, d.combinacion[d.fijados], SENTIDOS[d.fijados], MARGEN[clampi(planta - 1, 0, MARGEN.size() - 1)],
		d.fijados, d.fallos)
	partida.johnny.sin_mandos = 0.1
	partida.johnny.velocity = Vector2.ZERO


# La combinación de esta joyería, la primera vez que se mira (y lo que se lleva de ella): tres números al azar del 0 al 99,
# cada uno lejos del anterior (y el primero, del 0 en que empieza la rueda), para que haya que girar
func combinacion() -> void:
	var d := datos()
	if d.has("combinacion"):
		return
	var nums := []
	var antes := 0
	for i in 3:
		var n := randi() % RuedaCaja.NUMEROS
		while absi(wrapi(n - antes + 50, 0, 100) - 50) < 15:
			n = randi() % RuedaCaja.NUMEROS
		nums.append(n)
		antes = n
	d.merge({"combinacion": nums, "fijados": 0, "fallos": 0, "rueda": 0.0})


# Se quita la rueda (moverse, cambiar de sitio, la alarma, abrir...): dónde se ha dejado se guarda
func dejar_rueda() -> void:
	if not rueda.activa:
		return
	rueda.cerrar()
	var d := datos()
	if not d.is_empty():
		d.rueda = rueda.pos
	if partida and partida.johnny:
		partida.johnny.sin_mandos = 0.0   # (atacar la saca y Johnny ataca enseguida)


# Un número bueno: su lucecita (la enciende la rueda) y el siguiente; con los tres, la puerta se abre, sin alarma
func _al_acertar() -> void:
	var d := datos()
	d.fijados = rueda.fijados
	if d.fijados >= d.combinacion.size():
		dejar_rueda()
		abrir(Idioma.t("¡Clac! Has dado con la combinación: la cámara acorazada se ha abierto"))
		return
	rueda.siguiente(d.combinacion[d.fijados], SENTIDOS[d.fijados])


# Un fallo: gasta una oportunidad; con la última, la alarma (la apertura de emergencia)
func _al_fallar() -> void:
	var d := datos()
	d.fallos = rueda.fallos
	if d.fallos >= OPORTUNIDADES:
		dejar_rueda()
		empezar_alarma()


func empezar_alarma() -> void:
	var d := datos()
	d.alarma = CUENTA
	grupo_t = 3.0
	sirena_t = 0.0
	cuenta = false
	Sonido.musica("horda")
	partida.eventos.mostrar_cartel(Idioma.t("¡ALARMA!"), Idioma.t("Apertura de emergencia: la cámara se abre en %d segundos. ¡Aguanta!") % roundi(CUENTA), ROJO)
	partida.decir(Idioma.t("¡Has disparado la alarma! Vienen a por ti: aguanta %d segundos sin salir de la joyería") % roundi(CUENTA), 4.0)


# La puerta blindada se abre (con la combinación o al acabar la cuenta): deja de chocar, los zombis ya pueden pasar,
# dentro aparece el premio y cae el logro «Caja fuerte»
func abrir(texto: String) -> void:
	var d := datos()
	d.abierta = true
	d.alarma = -1.0
	d.puerta.merge({"cerrada": false, "abierta": true}, true)   # al volver, mapa.gd la pone abierta
	if is_instance_valid(puerta):
		puerta.abrir()
		partida.mapa.rehornear()
	Sonido.tocar("limpio")
	Sonido.musica("menu")
	partida.decir(texto, 3.5)
	capa.queue_redraw()
	if not d.has("premio"):
		preparar_premio()
	poner_premio()
	partida.logros.cumplir("caja_fuerte")


# ── El premio ──

# Qué hay en la vitrina: un arma al azar de las que vende la tienda (Armas.PRECIOS), mejor una que Johnny no lleve, y
# el fajo de billetes de esta planta
func preparar_premio() -> void:
	var d := datos()
	var lleva: Array = partida.johnny.huecos.values() + partida.armas_guardadas
	var armas: Array = Armas.PRECIOS.keys().filter(func(id): return not id in lleva)
	if armas.is_empty():
		armas = Armas.PRECIOS.keys()
	d.premio = {"arma": armas.pick_random(), "calidad": EPICA, "fajo": FAJO + FAJO_POR_PLANTA * (partida.planta.num - 1),
		"pos": Vector2.INF, "cogido": false}


# La vitrina, al fondo de la cámara y en medio (1 dic, el dueño): pegada a la pared de enfrente de la puerta (en la normal la
# puerta está abajo y el fondo es la pared de las estanterías; en la inversa, al revés). El icono del arma en grande, con un
# brillo morado, y se coge pisándola como las demás cosas del suelo
func poner_premio() -> void:
	var d := datos()
	var sitio: Dictionary = partida.planta.sitios[d.sitio]
	var sala: Dictionary = sitio.apt.salas[d.sala]
	if d.premio.pos == Vector2.INF:
		var fila: float = sala.f0 + 2.25 if sitio.apt.get("lado", "abajo") == "abajo" else sala.f0 + sala.fondo - 1.0
		d.premio.pos = Vector2((sala.c0 + sala.ancho / 2.0) * Planta.CASILLA, fila * Planta.CASILLA)
	var cosa := BILLETE.new()
	cosa.name = "Vitrina"
	cosa.johnny = partida.johnny
	cosa.icono = Objetos.textura(Objetos.icono(d.premio.arma))
	# el dibujo de la tienda (de 48) en el mismo cuadro que el icono viejo (de 32 a × 2: 64 unidades)
	cosa.tamano = 64.0 / cosa.icono.get_width()
	cosa.tirado = true   # (quieta: no sale despedida)
	cosa.position = d.premio.pos
	var brillo := PointLight2D.new()
	brillo.texture = load("res://escenas/luces/luz_suave.tres")
	brillo.texture_scale = 0.35
	brillo.color = BRILLO
	brillo.range_item_cull_mask = Luz.TODAS   # (cada habitación tiene su capa de luz: si no, no alumbraría el suelo)
	brillo.position = Vector2(0, -10)
	cosa.add_child(brillo)
	cosa.cogido.connect(coger_premio)
	partida.mapa.cosas.add_child.call_deferred(cosa)


# Al pisar la vitrina: el arma, a la mano como al comprarla (la que llevaba, al repuesto o, si ya tiene dos, al
# suelo: partida.llevar_arma), y el fajo a los dólares de la partida
func coger_premio() -> void:
	var d := datos()
	d.premio.cogido = true
	var id: String = d.premio.arma
	var johnny: Node2D = partida.johnny
	var suelo: Dictionary = partida.llevar_arma(id, d.premio.calidad)
	var arma: String = Armas.nombre(id, d.premio.calidad)
	var fajo: int = partida.sumar_dolares(d.premio.fajo)   # (sin pasar del tope: partida.TOPE)
	var texto: String
	if suelo.is_empty():
		texto = Idioma.t("¡%s! Ya la llevas en la mano. Y un fajo de billetes: +$%d") % [arma, fajo]
	else:
		texto = Idioma.t("¡%s! Ya la llevas en la mano; %s se queda en el suelo. Y un fajo de billetes: +$%d") % [
			arma, Armas.nombre(suelo.id, suelo.calidad), fajo]
	Sonido.tocar("compra")
	partida.numero(johnny.position + Vector2(0, -60), "+$%d" % fajo, Tema.VERDE)
	partida.decir(texto, 4.5)


# Un grupo de zombis entra por la entrada de la tienda o por una habitación donde no esté Johnny (nunca la cámara)
func grupo(n: int, tipos: Array) -> void:
	n = mini(n, TOPE - get_tree().get_nodes_in_group("zombis").size())
	if n <= 0:
		return
	var d := datos()
	var johnny: Node2D = partida.johnny
	var sitio: Dictionary = partida.planta.sitios[partida.aqui]
	var apt: Dictionary = sitio.apt
	var aqui: int = partida.mapa.zona_en(johnny.position)
	var salas: Array = apt.salas.filter(func(s): return s.id != d.sala and s.id != aqui)
	var entrada: Node2D = partida.mapa.puertas[0]
	var por_la_entrada: bool = johnny.position.distance_to(entrada.llegada()) > 220.0 and (salas.is_empty() or randf() < 0.5)
	if por_la_entrada:
		for i in n:
			partida.meter_zombi(tipos.pick_random(), entrada.llegada() + Vector2(randf_range(-24, 24), randf_range(-24, 24)))
	elif not salas.is_empty():
		var sala: Dictionary = salas.pick_random()
		var puestos := 0
		for i in 120:
			if puestos >= n:
				break
			var pos := Vector2((sala.c0 + randf() * sala.ancho) * Planta.CASILLA, (sala.f0 + randf() * sala.fondo) * Planta.CASILLA)
			if not Planta.despejado(apt, pos, 24.0, sala.id) or pos.distance_to(johnny.position) < 180.0:
				continue
			if not Planta.lejos_de_muebles(sitio, pos, 30.0):
				continue
			partida.meter_zombi(tipos.pick_random(), pos)
			puestos += 1


# En la pantalla, arriba: la barra de la cuenta atrás (como la de la barricada del ferretero) y, los últimos diez
# segundos, el número en grande
func dibujar() -> void:
	if not alarma() or not en_joyeria():
		return
	var d := datos()
	var falta := ceili(d.alarma)
	var relleno := Color("#ff2d4b") if int(tiempo * 4.0) % 2 else Color("#c0203a")
	var texto := Idioma.t("Apertura de emergencia · %d:%02d") % [falta / 60, falta % 60]
	CuentaAtras.dibujar(capa, texto, Color("#ffb3b3"), 1.0 - d.alarma / CUENTA, relleno, falta, fmod(d.alarma, 1.0), true)
