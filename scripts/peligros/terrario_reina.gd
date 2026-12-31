# La reina de las ratas topo sale de su terrario (20 dic, lo pensó el dueño): en la sala de colonias del animalario de Torre Velaria
# duerme rosa y tranquila, porque aún no ha mutado. Todo está en calma: no hay ni una rata suelta y las puertas de dentro no se abren
# (cerrar_puertas), menos la del vestuario a las colonias. Al pasar Johnny por ella, el sistema se sobrecarga:
#   1. saltan las alarmas de todas las estancias, la cámara se va al terrario y encima se lee «¡¡¡SOBRECARGA EN EL SISTEMA!!!»;
#   2. por las rejillas de arriba cae mutágeno y el terrario se llena (pintar); dentro, la reina y las crías se van poniendo
#      verdes (terrario-reina-mutada.png, de tools/terrario_reina.py) y ella abre los ojos;
#   3. golpea el cristal, que se va rajando, y revienta: cristales y mutágeno por todas partes y el mueble, roto (animterrario_rota);
#   4. salta fuera ya mutada y con su caparazón, ruge, y a pelear (zombi_reina.gd, saltar_desde). A la vez salen las obreras
#      (SITIOS): las de las colonias, del suelo y despiertas; las de las demás estancias, dormidas, hasta que Johnny entre o dispare.
#      Y las puertas ya se abren.
# Mientras la reina viva, cada obrera que cae la sustituye otra, que viene por debajo del suelo desde otra estancia (reponer); esas no
# sueltan nada. Muerta ella, no vienen más.
# La cinemática sale una sola vez (Guardado, "cinematicas", "reina"): en los demás animalarios se empieza como queda al acabar
# (ya_salida), con el terrario roto, las puertas sin cerrar y todas dormidas, como en el laboratorio. Mientras no ha salido, el sitio ni
# está limpio ni se abre (sitio.fuga, partida.gd). Ya hecho ("hecho" en sus datos, que se quedan en la planta), el terrario sigue
# roto. Lo monta mapa.gd (PELIGROS).
extends Node2D

const MUTADA := preload("res://assets/sprites/terrario-reina-mutada.png")
const ROTO := preload("res://assets/sprites/mueble-animterrario_rota.png")
const ROTO_LUZ := preload("res://assets/sprites/mueble-animterrario_rota-luz.png")
const CRISTALES := preload("res://assets/sprites/cachos-cristal.png")
const CHARCO := preload("res://escenas/armas/charco.tscn")
const LUZ_SUAVE := preload("res://escenas/luces/luz_suave.tres")
const MORADO := Color("#8a3fe0")
const TERRARIO := "animterrario"
# Dónde están las obreras sueltas, en casillas desde la esquina de cada estancia, según el lado de la entrada (20 dic, el dueño: que
# sean bastantes, para que agobie; por todo el animalario menos el vestuario, por donde se entra)
const SITIOS := {"abajo": {"tienda": [[8.3, 5.2], [15.0, 4.6], [21.0, 10.5], [8.0, 12.6], [13.5, 12.6], [19.0, 12.8], [22.6, 8.6], [8.3, 3.2]],
		"ensayos": [[2.6, 4.6], [12.4, 4.6], [5.0, 8.6], [9.6, 9.4]], "necropsia": [[3.2, 4.0], [4.6, 8.4], [9.6, 8.8]],
		"cuarentena": [[3.4, 3.6], [6.4, 7.6], [9.6, 4.4]]},
	"arriba": {"tienda": [[8.3, 5.4], [13.0, 5.6], [20.0, 7.0], [7.8, 13.2], [14.0, 13.2], [19.5, 12.4], [22.0, 4.6], [22.2, 9.4]],
		"ensayos": [[2.8, 4.6], [5.2, 10.6], [9.4, 9.8], [7.6, 13.4]], "necropsia": [[3.2, 2.8], [4.4, 5.4], [8.4, 6.0]],
		"cuarentena": [[3.4, 3.0], [6.4, 5.4], [9.6, 3.4]]}}
# Las luces de alarma de cada estancia, en los huecos de la pared de arriba entre los muebles (mapa.gd): a cuántas casillas (20 dic, el
# dueño: en las cinco; en la de necropsias, encima del fregadero). Saltan todas a la vez
const ALARMAS := {"abajo": {"tienda": [8.3, 16.0], "vestuario": [6.19], "ensayos": [7.5], "necropsia": [3.4], "cuarentena": [12.4]},
	"arriba": {"tienda": [7.4, 14.5], "vestuario": [9.87], "ensayos": [5.89], "necropsia": [3.4], "cuarentena": [12.4]}}
const CAMARA := 0.8            # lo que tarda la cámara en ir y en volver
const ENTRA := 40.0            # lo que anda Johnny hacia dentro, para no quedarse en la puerta
const AVISO := "¡¡¡SOBRECARGA EN EL SISTEMA!!!"   # [traducir]
const GRITO := "¡¡¡SE ESTÁ DESPERTANDO!!!"   # [traducir]
const AVISO_DURA := 2.0
const LLENA := 3.4             # lo que tarda en llenarse el terrario
const MUTA := 1.6              # lo que tarda en ponerse verde (empieza cuando el mutágeno la cubre)
const CUBRE := 0.45            # lo lleno que está cuando empieza a cambiar
const GOLPES := 3              # las veces que golpea el cristal
const ENTRE_GOLPES := 0.5
const REPONE := [3.0, 5.0]     # desde que cae una obrera hasta que sale la que la sustituye
const LEJOS := 110.0           # las que salen del suelo en las colonias, ninguna más cerca de Johnny
const SALE := 74.0             # a cuánto del pie del terrario cae
# Por dentro del cristal, en píxeles del dibujo del mueble (120 × 80), y las rejillas de las que cae el mutágeno
const DENTRO := Rect2i(4, 10, 112, 55)
const CHORROS := [31, 88]
const OJO := Vector2i(45, 39)
# Las rajas de cada golpe, en píxeles del dibujo
const RAJAS := [[[[38, 38], [33, 31], [35, 25], [29, 19]], [[38, 38], [46, 33], [51, 24], [49, 16]], [[38, 38], [31, 44], [24, 45], [17, 52]]],
	[[[38, 38], [44, 47], [43, 55], [50, 62]], [[51, 24], [62, 22], [71, 14]], [[46, 33], [60, 36], [73, 33]], [[24, 45], [14, 41], [7, 44]]],
	[[[73, 33], [84, 25], [96, 28], [110, 18]], [[73, 33], [80, 45], [95, 49], [111, 60]], [[44, 47], [63, 51], [74, 62]], [[29, 19], [18, 16], [9, 22]]]]

var datos: Dictionary
var mapa: Node
var terrario: Node2D = null
var capa: Node2D               # lo que se pinta encima del terrario: el mutágeno, la reina mutando y las rajas
var brillo: PointLight2D
var empezada := false
var vienen: Array = []         # lo que les falta para salir a las que sustituyen a las que han caído
var tiempo := 0.0
var lleno := 0.0               # de 0 a 1
var mutada := 0.0              # de 0 a 1
var despierta := false
var rajas := 0
var tiembla := 0.0
var burbujas: Array = []
var alarma := false


# Las obreras, en las estancias de ese sitio
static func obreras(sitio: Dictionary) -> Array:
	var lista := []
	for s in sitio.apt.salas:
		if s.id == sitio.get("escondite", -1):
			continue   # (la secretaria, encerrada aquí: supervivientes/huida.gd)
		lista += SITIOS[sitio.apt.entrada.lado].get(s.uso, []).map(func(p): return {"tipo": "rata",
			"pos": (Vector2(s.c0 + p[0], s.f0 + p[1]) * 32.0).round()})
	return lista


func montar(d: Dictionary, m: Node) -> void:
	datos = d
	mapa = m
	name = "TerrarioReina"   # no-tr (nombre de nodo)
	for mueble in m.muebles:
		if mueble.zona == d.sala and mueble.datos.tipo in [TERRARIO, TERRARIO + "_rota"]:
			terrario = mueble
	if terrario == null:
		d.hecho = true
		m.sitio.fuga = false
		return
	if d.hecho:
		poner_charco()
		return
	if not m.sitio.limpio:   # (limpio sin haber salido: las pruebas)
		if Guardado.cinematica_vista("reina") and not d.get("prueba", false):
			ya_salida()
			return
		cerrar_puertas(true)
	capa = Node2D.new()
	var propio := CanvasItemMaterial.new()
	propio.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED   # (el mutágeno luce)
	capa.material = propio
	capa.draw.connect(pintar)
	terrario.add_child(capa)


# Las puertas de dentro, menos la del vestuario a las colonias: cerradas hasta que sale la reina
func cerrar_puertas(si: bool) -> void:
	for hoja in mapa.hojas:
		var usos: Array = [mapa.sitio.apt.salas[hoja.hueco.a].uso, mapa.sitio.apt.salas[hoja.hueco.b].uso]
		if not ("vestuario" in usos and "tienda" in usos):
			hoja.bloqueada = si


# Ya vista en otro animalario: todo como queda al acabar. A la reina y a las obreras las saca partida.gd (montar), dormidas
func ya_salida() -> void:
	# (ella, en su sitio sin más, sin sitio_de_salida(): la sala se está montando y aún no está el mapa de por dónde se anda)
	mapa.sitio.zombis = obreras(mapa.sitio) + [{"tipo": "reina", "pos": terrario.position + Vector2(0, SALE)}]
	mapa.sitio.fuga = false
	datos.hecho = true
	romper()
	poner_alarma(true)


func _exit_tree() -> void:
	if empezada and not datos.hecho:
		Temblor.desplazamiento = Vector2.ZERO


func _physics_process(delta: float) -> void:
	tiempo += delta
	if alarma and mapa.sitio.limpio:
		poner_alarma(false)
	if mapa.sitio.limpio:
		return
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	if johnny == null or not johnny.vivo or johnny.get_parent() != mapa.cosas:
		return
	if datos.hecho:
		reponer(delta, johnny)
	elif not empezada and terrario and mapa.zona_en(johnny.position) == datos.sala:
		empezada = true
		escena(johnny)


func _process(delta: float) -> void:
	if not empezada or datos.hecho:
		return
	tiembla = maxf(tiembla - delta, 0.0)
	var corre := float([-2, 0, 2, 0][int(tiempo * 30.0) % 4]) if tiembla > 0.0 else 0.0
	for n in ["Sprite", "Luz"]:   # no-tr (nombres de nodo)
		if terrario.has_node(n):
			terrario.get_node(n).position.x = corre
	capa.position.x = corre
	# las burbujas suben hasta la superficie
	if lleno > 0.1 and randf() < 26.0 * delta * lleno:
		burbujas.append({"x": randi_range(DENTRO.position.x + 2, DENTRO.end.x - 4), "y": float(DENTRO.end.y - 2), "v": randf_range(14, 34),
			"g": 2 if randf() < 0.3 else 1})
	for b in burbujas:
		b.y -= b.v * delta
	burbujas = burbujas.filter(func(b): return b.y > nivel() + 2.0)
	if brillo:
		brillo.energy = (0.35 + 0.75 * lleno) * (0.9 + 0.1 * sin(tiempo * 5.0))
	capa.queue_redraw()


# ── La escena ──

func escena(johnny: Node2D) -> void:
	var fuera := sitio_de_salida()
	johnny.escena = true
	johnny.escena_meta = johnny.position + Vector2(0, signf(terrario.position.y - johnny.position.y) * ENTRA)
	if johnny.position.distance_to(fuera) < 170.0:   # (donde va a caer ella: se aparta)
		johnny.escena_meta = apartarse(johnny.position, fuera)
	mover_camara(terrario.position + Vector2(0, -10), johnny)
	poner_alarma(true)
	await esperar(CAMARA * 0.8)   # (que la cámara haya llegado)
	letrero(AVISO)
	await esperar(AVISO_DURA)
	brillo = PointLight2D.new()
	brillo.texture = LUZ_SUAVE
	brillo.texture_scale = 260.0 / 128.0
	brillo.color = Color("#a35cff")
	brillo.range_item_cull_mask = 1 | 2 | Luz.capa_sala(datos.sala)   # (que no se cuele en las estancias de al lado)
	brillo.energy = 0.0
	brillo.position = terrario.position + Vector2(0, -40)
	mapa.cosas.add_child(brillo)
	Sonido.tocar("chorro_acido")
	var t := create_tween()
	t.tween_property(self, "lleno", 1.0, LLENA).set_trans(Tween.TRANS_SINE)
	var cada := 0.0
	var pasa := 0.0
	while lleno < CUBRE:
		await get_tree().physics_frame
		if not is_inside_tree():
			return
		pasa += get_physics_process_delta_time()
		if pasa >= cada:
			cada += 0.45
			Sonido.tocar("chisporroteo")
	create_tween().tween_property(self, "mutada", 1.0, MUTA)
	await esperar(MUTA)
	tiembla = 0.35
	despierta = true
	Sonido.tocar("chillido")
	var partida := get_tree().current_scene
	if partida.has_method("gran_aviso"):
		partida.gran_aviso(Idioma.t(GRITO), Tema.AMARILLO, 110.0, 1.8)
	await esperar(0.9)
	for i in GOLPES:
		rajas = i + 1
		tiembla = 0.25
		Sonido.tocar("pisoton")
		Sonido.tocar("cristal")
		Temblor.temblar(5.0 + 2.0 * i)
		await esperar(ENTRE_GOLPES - 0.08 * i)
	reventar()
	var reina: Node2D = soltar_reina(fuera)
	soltar_obreras(johnny)
	cerrar_puertas(false)
	datos.hecho = true
	mapa.sitio.fuga = false
	if not datos.get("prueba", false):
		Guardado.apuntar_cinematica("reina")
	while is_instance_valid(reina) and reina.estado in ["cayendo", "rugiendo"]:
		await get_tree().physics_frame
		if not is_inside_tree():
			return
	create_tween().tween_property(Temblor, "desplazamiento", Vector2.ZERO, CAMARA).set_trans(Tween.TRANS_SINE)
	if is_instance_valid(johnny):
		johnny.escena = false


func esperar(s: float) -> void:
	await get_tree().create_timer(s, false, true).timeout


func mover_camara(a: Vector2, johnny: Node2D) -> void:
	var desde: Vector2 = johnny.escena_meta if johnny.escena_meta != Vector2.INF else johnny.position
	var hasta: Vector2 = ((a - desde) / 2.0).round() * 2.0
	create_tween().tween_property(Temblor, "desplazamiento", hasta, CAMARA).set_trans(Tween.TRANS_SINE)


# Donde cae: delante del terrario
func sitio_de_salida() -> Vector2:
	var donde := terrario.position + Vector2(0, SALE)
	var suelo: Vector2 = mapa.suelo_cerca(donde)
	return donde if suelo == Vector2.INF else suelo


# El sitio más cercano a Johnny que no está debajo de ella y al que llega andando derecho, sin chocar con nada
func apartarse(de: Vector2, fuera: Vector2) -> Vector2:
	var espacio := get_world_2d().direct_space_state
	for lejos in [190.0, 230.0, 160.0]:
		var hacia := fuera.direction_to(de)
		for giro in [0.0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2, 1.6, -1.6, 2.0, -2.0]:
			var p: Vector2 = fuera + hacia.rotated(giro) * lejos
			if mapa.zona_en(p) == datos.sala and mapa.suelo_cerca(p).distance_to(p) < 6.0 \
					and mapa.suelo_cerca(p + Vector2(0, 36)).distance_to(p + Vector2(0, 36)) < 6.0 \
					and espacio.intersect_ray(PhysicsRayQueryParameters2D.create(mapa.to_global(de), mapa.to_global(p), 1)).is_empty():
				return p
	return Vector2.INF


func poner_alarma(si: bool) -> void:
	alarma = si
	for n in mapa.get_tree().get_nodes_in_group("neon_torre"):
		if not n.alarmas.is_empty():
			n.alarma = si
			n.suena = si and n.rojo   # (la sirena, una vez: la de las colonias)
			n.tiempo = 0.0
			n.fuerte = 9.0 if si else 0.0


# Lo que se lee encima del terrario, en rojo, como si lo dijera un enemigo (el dueño)
func letrero(texto: String) -> void:
	var l := Zombi.texto_flotante(mapa.cosas, terrario.position + Vector2(0, -206), Idioma.t(texto), Tema.ROJO, 32, true, AVISO_DURA)
	var sin_luz := CanvasItemMaterial.new()
	sin_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	l.material = sin_luz


func reventar() -> void:
	romper()
	capa.queue_free()
	var luz := brillo
	create_tween().tween_property(luz, "energy", 0.0, 3.0).finished.connect(luz.queue_free)
	Sonido.tocar("cristal")
	Sonido.tocar("explosion")
	Temblor.temblar(16.0)
	Luz.destello(self, terrario.position + Vector2(0, -50), 320.0, 0.7, 1.3, Color("#b070ff"))
	Cachos.lanzar(mapa.cosas, terrario.position + Vector2(0, 6), 26, {"hoja": CRISTALES, "color": MORADO, "efecto": "sangre-morada",
		"salpicones": 60, "mancha": 1.4})


# El mueble, roto, y lo derramado
func romper() -> void:
	terrario.datos.tipo = TERRARIO + "_rota"
	terrario.get_node("Sprite").texture = ROTO
	terrario.get_node("Sprite").position.x = 0.0
	if terrario.has_node("Luz"):
		terrario.get_node("Luz").texture = ROTO_LUZ
		terrario.get_node("Luz").position.x = 0.0
	poner_charco()


# El mutágeno derramado delante del terrario roto
func poner_charco() -> void:
	for p in [[-56.0, 10.0, 0.75], [50.0, 14.0, 0.85]]:
		var charco: Node2D = CHARCO.instantiate()
		charco.tipo = "mutageno"
		charco.escala = p[2]
		charco.position = terrario.position + Vector2(p[0], p[1])
		mapa.cosas.add_child(charco)
		charco.z_index = -6
		charco.z_as_relative = false


func soltar_reina(fuera: Vector2) -> Node2D:
	var z: Node2D = get_tree().current_scene.meter_zombi("reina", fuera)
	z.zona = mapa.zona_en(z.position)
	z.dormido = false
	z.saltar_desde(terrario.position + Vector2(0, -24))
	return z


# Las de las colonias salen del suelo, a la vista; las demás, dormidas en su estancia
func soltar_obreras(johnny: Node2D) -> void:
	for o in obreras(mapa.sitio):
		var donde: Vector2 = o.pos
		var aqui: bool = mapa.zona_en(donde) == datos.sala
		if aqui and donde.distance_to(johnny.position) < LEJOS:
			var suelo: Vector2 = mapa.suelo_cerca(johnny.position + johnny.position.direction_to(donde) * LEJOS * 1.3)
			if suelo != Vector2.INF and mapa.zona_en(suelo) == datos.sala:
				donde = suelo
		var z := sacar_obrera(donde)
		z.dormido = not aqui
		if aqui:
			z.brotar("temblor")


func sacar_obrera(donde: Vector2) -> Node2D:
	var z: Node2D = get_tree().current_scene.meter_zombi("rata", donde)
	z.zona = mapa.zona_en(z.position)
	return z


# Mientras viva la reina, siempre hay tantas obreras como al principio: por cada una que cae, al rato viene otra por debajo del suelo
func reponer(delta: float, johnny: Node2D) -> void:
	var tipos: Array = get_tree().get_nodes_in_group("zombis").map(func(z): return z.get_meta("tipo", ""))
	if not "reina" in tipos:
		vienen.clear()
		return
	var todas := obreras(mapa.sitio)
	while tipos.count("rata") + vienen.size() < todas.size():
		vienen.append(randf_range(REPONE[0], REPONE[1]))
	for i in vienen.size():
		vienen[i] -= delta
	var ya: int = vienen.find_custom(func(f): return f <= 0.0)
	if ya < 0:
		return
	vienen.remove_at(ya)
	# de una estancia en la que no está Johnny
	var otras := todas.filter(func(o): return mapa.zona_en(o.pos) != mapa.zona_en(johnny.position))
	var z := sacar_obrera(otras.pick_random().pos)
	z.set_meta("llamado", true)   # (no sueltan nada, como los que llama un jefe: si no, serían munición y dinero sin fin)
	z.dormido = false
	z.brotar("bajo")


# ── El dibujo: en píxeles del mueble (120 × 80, los pies en 60,80), cada uno 2 unidades ──

func nivel() -> float:
	return DENTRO.end.y - DENTRO.size.y * lleno


func punto(x: float, y: float, w: float, h: float, color: Color) -> void:
	capa.draw_rect(Rect2((x - 60.0) * 2.0, (y - 80.0) * 2.0, w * 2.0, h * 2.0), color)


func pintar() -> void:
	if not empezada or datos.hecho:
		return
	if mutada > 0.0:
		capa.draw_texture_rect(MUTADA, Rect2(-120, -160, 240, 160), false, Color(1, 1, 1, mutada))
	if lleno > 0.0:
		var arriba := int(nivel())
		var abajo := DENTRO.end.y
		# los dos chorros que caen de las rejillas, hasta que está lleno
		if lleno < 0.97:
			for x in CHORROS:
				var ancho := 3 + int(tiempo * 14.0 + x) % 2
				punto(x - ancho / 2.0, DENTRO.position.y, ancho, arriba - DENTRO.position.y + 1, Color("#8a45e8", 0.9))
				punto(x, DENTRO.position.y, 1, arriba - DENTRO.position.y, Color("#d9b8ff", 0.8))
		# el líquido: más oscuro hacia el fondo, con la superficie que ondea
		for i in 4:
			var y0 := arriba + (abajo - arriba) * i / 4
			var y1 := arriba + (abajo - arriba) * (i + 1) / 4
			punto(DENTRO.position.x, y0, DENTRO.size.x, y1 - y0, Color("#7a35d8").lerp(Color("#3f1a86"), i / 3.0) * Color(1, 1, 1, 0.5))
		if lleno < 0.99:
			for x in range(DENTRO.position.x, DENTRO.end.x, 2):
				var o := roundi(sin(x * 0.28 + tiempo * 6.0) * 1.2 + sin(x * 0.11 - tiempo * 4.0))
				punto(x, maxi(arriba + o, DENTRO.position.y), 2, 1, Color("#e2c4ff"))
		for b in burbujas:
			punto(b.x, int(b.y), b.g, b.g, Color("#d9b8ff", 0.85))
	if mutada > 0.0:   # (otra vez por encima del líquido, a medias: si no, el morado se come el verde)
		capa.draw_texture_rect(MUTADA, Rect2(-120, -160, 240, 160), false, Color(1, 1, 1, 0.62 * mutada))
	if despierta:
		punto(OJO.x - 1, OJO.y - 1, 4, 3, Color("#1a0a14"))
		punto(OJO.x, OJO.y - 1, 2, 2, Color("#ffe23a"))
		punto(OJO.x, OJO.y, 1, 1, Color("#ff3a30"))
	for i in rajas:
		for raja in RAJAS[i]:
			for k in raja.size() - 1:
				linea(Vector2i(raja[k][0], raja[k][1]), Vector2i(raja[k + 1][0], raja[k + 1][1]))


# Una raja, píxel a píxel: blanca, con su sombra debajo
func linea(a: Vector2i, b: Vector2i) -> void:
	var n := maxi(absi(b.x - a.x), absi(b.y - a.y))
	for i in n + 1:
		var p := Vector2(a).lerp(Vector2(b), float(i) / n).round()
		punto(p.x, p.y + 1, 1, 1, Color("#2a1050", 0.7))
		punto(p.x, p.y, 1, 1, Color("#f2ecff"))
