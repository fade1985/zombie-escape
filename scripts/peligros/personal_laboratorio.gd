# El personal del laboratorio de Torre Velaria y la cinemática de la fuga del mutágeno (19 dic, el dueño; su idea entera, en
# assets/sources/personal-laboratorio-gpt/idea-del-dueno.txt). Al entrar, con la luz baja de toda la torre, son personas normales
# trabajando, con su mono blanco, en todas las estancias menos en el vestuario (que no haya nadie al entrar: el dueño): casi todos quietos y de frente; en producción, dos que se miran y hablan
# por turnos. Las alarmas rojas de las paredes ya parpadean, como las del pasillo, y no paran nunca (mapa.gd). La primera vez que Johnny pisa producción (por la ducha de aire):
#   1. Johnny se queda quieto (johnny.escena) y la cámara va hacia los dos que hablan;
#   2. falla el sistema: se va la luz y solo quedan las alarmas, que ya estaban en marcha;
#   3. los dos dicen lo que pasa (FRASES);
#   4. explotan varias máquinas y el humo morado va llenando la sala y las demás (fuga_mutageno.gd);
#   5. el traje les quema: todos se retuercen (Trabajador, "quemarse"), los dos se quejan y los demás gritan (GRITOS), en todas las
#      estancias; y justo antes de mutar, todos a la vez;
#   6. mutan en durmientes de fuego (zombi_fuego.gd), los de todas las estancias. Los de producción van ya a por Johnny; los demás
#      esperan dormidos en la suya, como cualquier zombi. La cámara vuelve a Johnny y se le suelta.
# Hasta entonces la sala no cuenta como limpia ("fuga" en sus datos: planta.gd, partida.gd), la salida ya está cerrada y las puertas de
# dentro también, menos la ducha de aire (cerrar_puertas); al acabar se abren todas menos la salida, que espera a que mueran todos
# (20 dic, el dueño). Con todos muertos vuelve la luz de los neones; las alarmas siguen. La sirena suena desde que se entra hasta que empieza la pelea. Ya hecho ("hecho"), no se
# repite: al volver no queda nadie.
# La cinemática sale una sola vez (Guardado, "cinematicas"): en los demás laboratorios se empieza como queda al acabar (ya_mutados),
# sin luz, con las máquinas rotas y un durmiente dormido en el sitio de cada trabajador.
# "parada" en sus datos: con el personal, pero sin la escena (pruebas).
# Pruebas: --captura --edificio torre --fuga (la escena) y --departamentos --tipo laboratorio (dónde está cada uno)
extends Node2D

# Dónde pisa cada uno, en casillas de su estancia (como los muebles "libre" de Catalogo.SALAS): [x, y] o [x, y, hacia dónde mira].
# Los que miran de lado son los que hablan. Con la puerta abajo, las tres filas de abajo de las estancias de arriba (producción, I+D
# y calidad) las tapa el tabique; con la puerta arriba, las de las otras cuatro
const SITIOS := {
	"abajo": {
		"tienda": [[8.9, 7.6, "e"], [11.1, 7.6, "o"], [3.4, 7.0], [16.6, 7.0]],
		"investigacion": [[3.0, 5.2], [8.6, 5.2], [6.0, 10.6]],
		"calidad": [[1.2, 5.4], [9.0, 6.7], [9.0, 11.7]],
		"camara_fria": [[4.6, 4.6], [10.4, 5.4], [14.4, 7.0]],
		"lavado": [[4.4, 4.2], [4.2, 8.6]],
		"residuos": [[3.6, 5.2]],
	},
	"arriba": {
		"tienda": [[8.9, 8.6, "e"], [11.1, 8.6, "o"], [3.4, 7.8], [16.6, 7.8]],
		"investigacion": [[3.0, 5.6], [8.6, 5.6], [6.0, 12.4]],
		"calidad": [[1.2, 5.6], [9.0, 7.0], [9.0, 13.4]],
		"camara_fria": [[4.6, 3.6], [10.4, 3.6], [14.4, 5.0]],
		"lavado": [[4.4, 3.8], [7.2, 6.4]],
		"residuos": [[4.2, 4.0]],
	}}
# Las luces de alarma de la pared de arriba de cada estancia (mapa.gd, alarmas_laboratorio): a cuántas casillas de su borde. Donde las
# puso el dueño (19 dic): centradas en su hueco de pared, encima del autoclave (lavado) o en el sitio de la estantería que se quitó
# (I+D y cámara fría)
const ALARMAS := {
	"abajo": {"tienda": [1.2, 10.0, 18.8], "calidad": [6.0], "investigacion": [4.5], "camara_fria": [6.406, 16.5], "esclusa": [7.0],
		"lavado": [7.625], "residuos": [5.7]},
	"arriba": {"tienda": [0.55, 18.34], "calidad": [6.0], "investigacion": [4.5], "camara_fria": [7.906], "esclusa": [7.0],
		"lavado": [7.625], "residuos": [5.7]}}
const CASILLA := 32.0
const FUGA := preload("res://scripts/peligros/fuga_mutageno.gd")
const TURNO := [2.2, 3.6]         # lo que habla cada uno antes de dejarle hablar al otro (segundos: de, a)
# La cinemática. Quién dice cada cosa (0 y 1, los dos que hablan) y cuánto dura
const FRASES := [[0, "¡¡¡HAN MANIPULADO LOS SISTEMAS DE SEGURIDAD!!!", 3.0], [1, "¡¡¡PUEDE HABER UNA FUGA DE MUTÁGENO!!!", 2.7]]   # [traducir]
const QUEJAS := [[1, "¡¡¡EL TRAJE ME QUEMA!!!", 2.0], [0, "¡¡¡ME QUEMA POR DENTRO!!!", 2.2]]   # [traducir]
# Los gritos de los demás mientras les quema (19 dic, el dueño: para sentirlos más vivos)
const GRITOS := ["¡¡¡AAAHHH!!!", "¡¡¡ME DUELE!!!"]   # [traducir]
const GRITO := 1.6           # lo que dura cada uno
const ULTIMO := 0.9          # del último grito, todos a la vez, a que empiecen a mutar
const CAMARA := 0.9          # lo que tarda la cámara en ir y en volver
const ANTES := 2.0           # lo que se les ve hablar antes del apagón
const SUSTO := 1.4           # del apagón a la primera frase
const REVIENTAN := ["lablinea", "labguantes", "labcabina", "lablinea", "labbrazo", "labguantes"]   # las máquinas, en este orden: a un lado y al otro
const ENTRE := 0.42          # entre una explosión y la siguiente
const HUMEA := 1.6           # lo que se ve el humo llenarlo todo antes de que les queme
const MUTA := 0.28           # entre uno que muta y el siguiente
const GRACIA := 0.9          # lo que tardan en echar a andar cuando Johnny ya se puede mover
const CALLA := 4.0           # lo que sigue sonando después de mutar

var datos: Dictionary
var mapa: Node
var todos: Array[Trabajador] = []
var hablan: Array[Trabajador] = []   # los dos que se miran
var turno := 0
var falta := 1.0                     # lo que queda para cambiar de turno
var sala := -1                       # producción
var empezada := false
var apagado := false                 # si ya se ha ido la luz
var callada := 0.0                   # lo que falta para que se calle la sirena
var humo: Node2D


func montar(d: Dictionary, m: Node) -> void:
	datos = d
	mapa = m
	name = "PersonalLaboratorio"   # no-tr (nombre de nodo)
	for s in m.sitio.apt.salas:
		if s.uso == "tienda":
			sala = s.id
	if d.hecho:
		for mueble in las_que_revientan():   # (siguen rotas al volver)
			FUGA.romper(mueble, m.cosas)
		return
	if not d.get("parada", false):
		if Guardado.cinematica_vista("fuga"):
			ya_mutados()
			return
		callada = INF
		cerrar_puertas(true)
	var apt: Dictionary = m.sitio.apt
	var sitios: Dictionary = SITIOS[apt.entrada.lado]
	for s in apt.salas:
		for lugar in sitios.get(s.uso, []):
			var pies := Vector2(s.c0 + lugar[0], s.f0 + lugar[1]) * CASILLA
			var quien := Trabajador.new()
			quien.montar(pies.round(), lugar[2] if lugar.size() > 2 else "s")
			quien.zona = s.id
			m.cosas.add_child(quien)
			todos.append(quien)
			if lugar.size() > 2:
				hablan.append(quien)


# Las puertas de dentro, menos la ducha de aire (la del vestuario a producción): cerradas hasta que acaba la cinemática
func cerrar_puertas(si: bool) -> void:
	for hoja in mapa.hojas:
		if not mapa.es_ducha(hoja.hueco):
			hoja.bloqueada = si


# Ya vista en otro laboratorio: todo como queda al acabar. Los durmientes los saca partida.gd (montar) con los de "zombis", dormidos
func ya_mutados() -> void:
	var apt: Dictionary = mapa.sitio.apt
	var sitios: Dictionary = SITIOS[apt.entrada.lado]
	var durmientes: Array = []
	for s in apt.salas:
		for lugar in sitios.get(s.uso, []):
			var pies := Vector2(s.c0 + lugar[0], s.f0 + lugar[1]) * CASILLA
			durmientes.append({"tipo": "durmiente_fuego", "pos": pies.round() - Vector2(0, Trabajador.PIES)})
	mapa.sitio.zombis = durmientes
	mapa.sitio.fuga = false
	mapa.sitio.limpio = false
	datos.hecho = true
	apagado = true
	callada = CALLA
	for n in mapa.get_tree().get_nodes_in_group("neon_torre"):
		n.corte = true
	var maquinas := las_que_revientan()
	for mueble in maquinas:
		FUGA.romper(mueble, mapa.cosas)
	humo = FUGA.new()
	humo.montar(mapa)
	mapa.add_child(humo)
	humo.ya_aclarado(maquinas, sala)


func _exit_tree() -> void:
	if empezada:
		Temblor.desplazamiento = Vector2.ZERO


func _process(delta: float) -> void:
	sonar(delta)
	if not empezada and not datos.hecho:
		charlar(delta)


# La conversación: habla uno mientras el otro escucha, y se turnan
func charlar(delta: float) -> void:
	if hablan.size() < 2:
		return
	falta -= delta
	if falta > 0.0:
		return
	falta = randf_range(TURNO[0], TURNO[1])
	turno = 1 - turno
	hablan[turno].poner_modo("hablar")
	hablan[1 - turno].poner_modo("quieto")


func _physics_process(_delta: float) -> void:
	if apagado and datos.hecho and mapa.sitio.limpio:
		acabar()
	if empezada or datos.hecho or datos.get("parada", false) or hablan.size() < 2:
		return
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	if johnny and johnny.vivo and johnny.get_parent() == mapa.cosas and mapa.zona_en(johnny.position) == sala:
		empezada = true
		escena(johnny)


# ── La cinemática ──

func escena(johnny: Node2D) -> void:
	var medio := (hablan[0].position + hablan[1].position) / 2.0
	johnny.escena = true
	# entra un par de pasos, para no quedarse en la ducha de aire, y se queda mirándolos
	var hacia := Vector2(0, signf(medio.y - johnny.position.y))
	johnny.escena_meta = johnny.position + hacia * (40.0 if hacia.y < 0.0 else 16.0)
	var hasta: Vector2 = ((medio - johnny.escena_meta) * 0.8 / 2.0).round() * 2.0
	create_tween().tween_property(Temblor, "desplazamiento", hasta, CAMARA).set_trans(Tween.TRANS_SINE)
	charlar_ya()
	await esperar(ANTES)
	apagar()
	for quien in hablan:
		quien.poner_modo("quieto")
	await esperar(SUSTO)
	for f in FRASES:
		await decir(f)
	await reventar_maquinas()
	for quien in todos:
		quien.poner_modo("quemarse")
	gritos()
	for q in QUEJAS:
		await decir(q)
	ultimo_grito()
	await esperar(ULTIMO)
	# los de producción, uno detrás de otro, a la vista; los demás, en el acto
	var aqui := todos.filter(func(q): return q.zona == sala)
	var durmientes: Array = []
	for quien in todos:
		if quien.zona != sala:
			mutar(quien, true)
	for quien in aqui:
		durmientes.append(mutar(quien, false))
		await esperar(MUTA)
	todos.clear()
	hablan.clear()
	humo.aclarar()
	callada = CALLA
	datos.hecho = true
	mapa.sitio.fuga = false
	mapa.sitio.limpio = false
	cerrar_puertas(false)
	Guardado.apuntar_cinematica("fuga")
	create_tween().tween_property(Temblor, "desplazamiento", Vector2.ZERO, CAMARA).set_trans(Tween.TRANS_SINE)
	await esperar(CAMARA)
	for z in durmientes:
		if is_instance_valid(z):
			z.espabilando = GRACIA
	if is_instance_valid(johnny):
		johnny.escena = false


# Que se les vea hablando al llegar la cámara
func charlar_ya() -> void:
	hablan[0].poner_modo("hablar")
	hablan[1].poner_modo("quieto")


func decir(frase: Array) -> void:
	var quien := hablan[frase[0]]
	if quien.modo == "quieto":
		quien.poner_modo("hablar")
	quien.decir(Idioma.t(frase[1]), frase[2])
	await esperar(frase[2])
	if quien.modo == "hablar":
		quien.poner_modo("quieto")


# Los que no hablan gritan por turnos. En producción, cada uno cuando se queja el del otro lado, que no se pisen las letras; en las
# demás estancias, cada uno a su aire
func gritos() -> void:
	var otros := todos.filter(func(q): return not q in hablan)
	for i in otros.size():
		var quien: Trabajador = otros[i]
		if quien.zona == sala:
			var derecha: bool = quien.position.x > hablan[0].position.x
			gritar(quien, 2.5 if derecha else 0.4, 1 if derecha else 0)
		else:
			gritar(quien, randf_range(0.1, 1.4), i % 2)
			gritar(quien, randf_range(3.2, 4.2), (i + 1) % 2)


# El último, en producción: los de los lados y uno de los dos del medio
func ultimo_grito() -> void:
	gritar(hablan[0], 0.0, 0)
	for quien in todos:
		if quien.zona == sala and not quien in hablan:
			gritar(quien, randf_range(0.1, 0.35), 0 if quien.position.x > hablan[0].position.x else 1)


func gritar(quien: Trabajador, cuando: float, cual: int) -> void:
	if cuando > 0.0:
		await esperar(cuando)
	if not is_instance_valid(quien) or quien.is_queued_for_deletion():
		return
	quien.decir(Idioma.t(GRITOS[cual]), GRITO, 0.0 if quien in hablan else 20.0)
	if quien.zona == sala:
		Sonido.tocar("alarido")


# Se van los neones: solo quedan las alarmas, que siguen a su ritmo
func apagar() -> void:
	apagado = true
	Sonido.tocar("chispa")
	Sonido.tocar("apagon")
	for n in get_tree().get_nodes_in_group("neon_torre"):
		n.corte = true
	# las pantallas y los botones de los aparatos se van un momento y vuelven, cada uno a su tiempo (luz_mueble.gd)
	for m in mapa.muebles:
		var luz: Node = m.get_node_or_null("Luz")
		if luz:
			luz.fallo = randf_range(0.7, 1.8)


func sonar(delta: float) -> void:
	callada -= delta
	if callada > 0.0:
		var neon := get_tree().get_first_node_in_group("neon_torre")
		Sonido.alarma_torre(Sonido.ALARMA_FUERTE, neon.tiempo if neon else 0.0)


func reventar_maquinas() -> void:
	humo = FUGA.new()
	humo.montar(mapa)
	mapa.add_child(humo)
	for m in las_que_revientan():
		humo.reventar(m)
		if humo.t < 0.0:
			humo.soltar(m.position, hablan.map(func(q): return q.position), sala)
		await esperar(ENTRE)
	await esperar(HUMEA)


# Las máquinas de producción que explotan (REVIENTAN), en orden: una a la izquierda de la sala y la siguiente a la derecha
func las_que_revientan() -> Array:
	var s: Dictionary = mapa.sitio.apt.salas[sala]
	var medio: float = (s.c0 + s.ancho / 2.0) * CASILLA
	var maquinas: Array = mapa.muebles.filter(func(m): return m.zona == sala)
	var lista := []
	var lado := 1.0
	for tipo in REVIENTAN:
		lado = -lado
		for m in maquinas:
			if m.datos.tipo == tipo and signf(m.position.x - medio) == lado:
				maquinas.erase(m)
				lista.append(m)
				break
	return lista


# Se prende del todo y, en su sitio, queda el durmiente de fuego
func mutar(quien: Trabajador, dormido: bool) -> Node2D:
	var partida := get_tree().current_scene
	var z: Node2D = partida.meter_zombi("durmiente_fuego", quien.position)
	z.zona = quien.zona
	z.dormido = dormido
	if not dormido:
		z.espabilando = 60.0   # (quieto hasta que acabe la escena)
		z.destellar()
		Sonido.tocar("fuego")
		Luz.destello(self, quien.position, 200.0, 0.6, 1.2, Color(1.0, 0.55, 0.2))
		for i in 26:
			Particulas.soltar(self, quien.position + Vector2(randf_range(-16, 16), randf_range(-50, 24)),
				Vector2(randf_range(-60, 60), randf_range(-150, -40)), Llamas.FUEGO[i % 5], 2.0 * randi_range(1, 2), randf_range(0.35, 0.7))
	for letrero in quien.get_children():   # (lo que estaba gritando se queda encima del durmiente hasta apagarse)
		if letrero is Label:
			letrero.reparent(z)
	quien.queue_free()
	return z


# Con todos muertos: vuelven los neones y el humo se va (las alarmas, como las del pasillo, no paran)
func acabar() -> void:
	apagado = false
	for n in get_tree().get_nodes_in_group("neon_torre"):
		n.corte = false
	if is_instance_valid(humo):
		humo.irse()


func esperar(s: float) -> void:
	await get_tree().create_timer(s, false).timeout
