# El personal del laboratorio de Torre Velaria y la cinemática de la fuga del mutágeno (19 dic, el dueño; su idea entera, en
# assets/sources/personal-laboratorio-gpt/idea-del-dueno.txt). Al entrar, el laboratorio está bien iluminado y son personas normales
# trabajando, con su mono blanco, en todas las estancias: casi todos quietos y de frente; en producción, dos que se miran y hablan
# por turnos. La primera vez que Johnny pisa producción (por la ducha de aire):
#   1. Johnny se queda quieto (johnny.escena) y la cámara va hacia los dos que hablan;
#   2. salta la alarma: se van los neones y se encienden las luces rojas, también las que giran;
#   3. los dos dicen lo que pasa (FRASES);
#   4. explotan varias máquinas y el humo morado va llenando la sala y las demás (fuga_mutageno.gd);
#   5. el traje les quema: todos se retuercen (Trabajador, "quemarse");
#   6. mutan en durmientes de fuego (zombi_fuego.gd), los de todas las estancias. Los de producción van ya a por Johnny; los demás
#      esperan dormidos en la suya, como cualquier zombi. La cámara vuelve a Johnny y se le suelta.
# Hasta entonces la sala no cuenta como limpia ni se cierra ("fuga" en sus datos: planta.gd, partida.gd). Con todos muertos, la alarma se
# calla y vuelve la luz de los neones. Ya hecho ("hecho"), no se repite: al volver no queda nadie.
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
		"calidad": [[9.0, 6.7], [9.0, 11.7]],
		"camara_fria": [[4.6, 4.6], [10.4, 5.4]],
		"esclusa": [[2.4, 8.2], [8.2, 8.4]],
		"lavado": [[4.4, 4.2], [4.2, 8.6]],
		"residuos": [[3.6, 5.2]],
	},
	"arriba": {
		"tienda": [[8.9, 8.6, "e"], [11.1, 8.6, "o"], [3.4, 7.8], [16.6, 7.8]],
		"investigacion": [[3.0, 5.6], [8.6, 5.6], [6.0, 12.4]],
		"calidad": [[9.0, 7.0], [9.0, 13.4]],
		"camara_fria": [[4.6, 3.6], [10.4, 3.6]],
		"esclusa": [[2.4, 6.3], [8.2, 6.0]],
		"lavado": [[4.4, 3.8], [7.2, 6.4]],
		"residuos": [[4.2, 4.0]],
	}}
# Las luces de alarma de la pared de arriba de cada estancia, donde no las tapa ningún mueble (mapa.gd, alarmas_laboratorio): a cuántas
# casillas de su borde. El laboratorio de I+D tiene la pared llena: solo su luz giratoria
const ALARMAS := {
	"abajo": {"tienda": [1.2, 10.0, 18.8], "calidad": [6.0], "camara_fria": [16.4], "esclusa": [7.0], "lavado": [6.0], "residuos": [5.7]},
	"arriba": {"tienda": [17.6], "calidad": [6.0], "camara_fria": [16.4], "esclusa": [7.0], "lavado": [6.0], "residuos": [5.7]}}
const CASILLA := 32.0
const TURNO := [2.2, 3.6]         # lo que habla cada uno antes de dejarle hablar al otro (segundos: de, a)
# La cinemática. Quién dice cada cosa (0 y 1, los dos que hablan) y cuánto dura
const FRASES := [[0, "¡¡¡HA FALLADO EL SISTEMA!!!", 2.3], [1, "¡¡¡PUEDE HABER UNA FUGA DE MUTÁGENO!!!", 2.7]]   # [traducir]
const QUEJAS := [[1, "¡¡¡EL TRAJE ME QUEMA!!!", 2.0], [0, "¡¡¡ME QUEMA POR DENTRO!!!", 2.2]]   # [traducir]
const CLARO := -0.62         # lo que se aclara el laboratorio antes de la alarma (Luz.extra)
const CAMARA := 0.9          # lo que tarda la cámara en ir y en volver
const ANTES := 2.0           # lo que se les ve hablar antes de la alarma
const SUSTO := 1.4           # de la alarma a la primera frase
const REVIENTAN := ["lablinea", "labguantes", "labcabina", "lablinea", "labbrazo", "labguantes"]   # las máquinas, en este orden: a un lado y al otro
const ENTRE := 0.42          # entre una explosión y la siguiente
const HUMEA := 1.6           # lo que se ve el humo llenarlo todo antes de que les queme
const MUTA := 0.28           # entre uno que muta y el siguiente
const GRACIA := 0.9          # lo que tardan en echar a andar cuando Johnny ya se puede mover
const SIRENA := 1.7          # cada cuánto suena la alarma
const CALLA := 4.0           # lo que sigue sonando después de mutar
const ROJO := Color(1.0, 0.1, 0.07)
const VUELTA := 2.6          # lo que tardan en dar una vuelta las luces que giran

var datos: Dictionary
var mapa: Node
var todos: Array[Trabajador] = []
var hablan: Array[Trabajador] = []   # los dos que se miran
var turno := 0
var falta := 1.0                     # lo que queda para cambiar de turno
var sala := -1                       # producción
var empezada := false
var alarma := false
var sirena := 0.0                    # lo que falta para que vuelva a sonar
var callada := INF                   # y lo que falta para que se calle
var giros: Array[PointLight2D] = []  # las luces rojas que giran, una por estancia
var humo: Node2D
static var haz: ImageTexture         # el dibujo de su luz: dos haces, uno hacia cada lado


func montar(d: Dictionary, m: Node) -> void:
	datos = d
	mapa = m
	name = "PersonalLaboratorio"   # no-tr (nombre de nodo)
	if d.hecho:
		return
	Luz.extra = CLARO
	var apt: Dictionary = m.sitio.apt
	var sitios: Dictionary = SITIOS[apt.entrada.lado]
	for s in apt.salas:
		if s.uso == "tienda":
			sala = s.id
		for lugar in sitios.get(s.uso, []):
			var pies := Vector2(s.c0 + lugar[0], s.f0 + lugar[1]) * CASILLA
			var quien := Trabajador.new()
			quien.montar(pies.round(), lugar[2] if lugar.size() > 2 else "s")
			quien.zona = s.id
			m.cosas.add_child(quien)
			todos.append(quien)
			if lugar.size() > 2:
				hablan.append(quien)


func _exit_tree() -> void:
	if not datos.hecho or alarma:
		Luz.extra = 0.0
	if empezada:
		Temblor.desplazamiento = Vector2.ZERO


func _process(delta: float) -> void:
	if alarma:
		sonar_y_girar(delta)
	elif not empezada and not datos.hecho:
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
	if alarma and datos.hecho and mapa.sitio.limpio:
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
	dar_la_alarma()
	for quien in hablan:
		quien.poner_modo("quieto")
	await esperar(SUSTO)
	for f in FRASES:
		await decir(f)
	await reventar_maquinas(medio)
	for quien in todos:
		quien.poner_modo("quemarse")
	for q in QUEJAS:
		await decir(q)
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


# Se van los neones y la claridad, y se encienden las luces rojas
func dar_la_alarma() -> void:
	alarma = true
	create_tween().tween_method(func(v: float): Luz.extra = v, Luz.extra, 0.0, 0.25)
	Sonido.tocar("chispa")
	for n in get_tree().get_nodes_in_group("neon_torre"):
		n.corte = true
		n.alarma = true
		n.tiempo = 0.0
	for s in mapa.sitio.apt.salas:
		var giro := PointLight2D.new()
		giro.texture = dibujo_haz()
		giro.texture_scale = maxf(s.ancho, s.fondo) * CASILLA * 0.66 / 64.0
		giro.color = ROJO
		giro.energy = 1.5
		giro.range_item_cull_mask = Luz.CAPA_SUELO | Luz.CAPA_COSAS | Luz.capa_sala(s.id)
		giro.position = Vector2(s.c0 + s.ancho / 2.0, s.f0 + s.fondo / 2.0) * CASILLA
		giro.set_meta("sala", s.id)
		add_child(giro)
		giros.append(giro)


func sonar_y_girar(delta: float) -> void:
	for g in giros:
		g.rotation += TAU / VUELTA * delta
		g.visible = mapa.niebla.get(g.get_meta("sala"), 0.0) < 0.5
	callada -= delta
	sirena -= delta
	if sirena <= 0.0 and callada > 0.0:
		sirena = SIRENA
		Sonido.tocar("alarma")


func reventar_maquinas(medio: Vector2) -> void:
	humo = preload("res://scripts/peligros/fuga_mutageno.gd").new()
	humo.montar(mapa)
	mapa.add_child(humo)
	var maquinas: Array = mapa.muebles.filter(func(m): return m.zona == sala)
	var lado := 1.0
	for tipo in REVIENTAN:
		# una a la izquierda de los dos y la siguiente a la derecha
		lado = -lado
		for m in maquinas:
			if m.datos.tipo == tipo and signf(m.position.x - medio.x) == lado:
				maquinas.erase(m)
				humo.reventar(m)
				if humo.t < 0.0:
					humo.soltar(m.position, medio)
				break
		await esperar(ENTRE)
	await esperar(HUMEA)


# Se prende del todo y, en su sitio, queda el durmiente de fuego
func mutar(quien: Trabajador, dormido: bool) -> Node2D:
	var partida := get_tree().current_scene
	var z: Node2D = partida.meter_zombi("fuego", quien.position)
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
	quien.queue_free()
	return z


# Con todos muertos: se calla, se apagan las luces rojas, vuelven los neones y el humo se va
func acabar() -> void:
	alarma = false
	for g in giros:
		g.queue_free()
	giros.clear()
	for n in get_tree().get_nodes_in_group("neon_torre"):
		n.corte = false
		n.alarma = false
	if is_instance_valid(humo):
		humo.irse()


# El dibujo de la luz que gira: dos haces que salen del medio, uno hacia cada lado (se hace una vez)
static func dibujo_haz() -> ImageTexture:
	if haz:
		return haz
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var v := Vector2(x - 63.5, y - 63.5)
			var d := v.length() / 64.0
			var a := absf(atan(v.y / v.x))   # (lo que se aparta del eje, a un lado o al otro)
			var k := (1.0 - smoothstep(0.25, 0.6, a)) * clampf(1.0 - d, 0.0, 1.0)
			k = maxf(k, 0.35 * clampf(1.0 - d * 2.2, 0.0, 1.0))
			img.set_pixel(x, y, Color(k, k, k, 1.0))
	haz = ImageTexture.create_from_image(img)
	return haz


func esperar(s: float) -> void:
	await get_tree().create_timer(s, false).timeout
