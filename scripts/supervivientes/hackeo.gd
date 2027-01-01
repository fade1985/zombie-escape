# El rescate propio del informático joven de Torre Velaria, en la Sala de servidores (31 dic, idea del dueño; sustituye al de
# protegerle mientras copiaba los archivos). Él está encerrado en la sala de programación, y la nave de servidores, que hay que cruzar
# para llegar, la guarda la tropa de élite de Velaria:
#   1. Al entrar, la salida se cierra (sitio.fuga, partida.gd) y las puertas de la nave no se abren. El comunicador de la pared
#      (comunicador.gd) llama a Johnny.
#   2. Al contestar, la escena: el informático cuenta quién hay en la nave y su plan. Hackea el sistema y manda por los conductos el
#      mutágeno que queda en el aire del laboratorio: el gas llena la nave, los armarios de servidores les sueltan rayos que les
#      queman el uniforme, y mutan en la élite electrocutada (MUTA_EN, zombis/zombi_elite.gd), ya sin sus fusiles.
#   3. Se abren las puertas y hay que matarlos a todos. Al quedar limpia se abre la de él, como la de los demás
#      (supervivientes.piso_limpio), y se une al arrimarse, sin horda.
# Con la escena ya vista (Guardado "cinematicas", "hackeo"), la siguiente vez va derecha al gas. La E pasa cada frase.
#
# Lo monta supervivientes.gd (al_montar). En la partida desde el 31 dic (planta.gd, tienda_fija); también se juega en F10 → «Viajar» → «Sala de
# servidores». Prueba: --captura --edificio torre --servidores
class_name Hackeo
extends Node

const COMUNICADOR := preload("res://scripts/supervivientes/comunicador.gd")
const FUGA := preload("res://scripts/peligros/fuga_mutageno.gd")
const ELITE := preload("res://escenas/personajes/tropa_elite.tscn")
const MUTA_EN := "durmiente_elite"
# Dónde está cada élite, en partes del ancho y del fondo de la nave: cuatro en el pasillo de arriba y ocho en el de abajo, al tresbolillo,
# que no se tapen (los armarios de "tienda-servidores", en catalogo.gd, quedan en medio)
const PUESTOS := [[0.29, [0.14, 0.38, 0.62, 0.86]], [0.68, [0.2, 0.44, 0.68, 0.92]], [0.79, [0.08, 0.32, 0.56, 0.8]]]
const COMUNICA := 28.5       # la columna del comunicador, en casillas
const REJILLA := 11.5        # la columna de la nave donde está la rejilla por la que entra el gas (mapa.gd, PANELES_TIENDA)
const SU_SITIO := Vector2(4.5, 2.5)   # dónde está él en la sala de programación, en casillas: de pie, delante de su mesa
const CAMARA := 0.8          # lo que tarda la cámara en ir y volver
const LLENA := 2.2           # lo que tarda el gas en llenar la nave antes de que muten
const MUTA := 0.2            # entre uno y otro
const SACUDIDA := 0.55       # lo que se pasa cada uno electrocutándose antes de mutar
const GRACIA := 0.8          # quietos, al acabar la escena
const COLUMNA_X := 32.0
const SE_VEN := Color(4.5, 4.5, 4.8)   # la tropa (de negro y a oscuras) y los mutados, aclarados mientras dura la escena
# La conversación: quién habla ("el", Johnny o una élite), lo que dice y lo que dura. "nave" y "vuelve": la cámara
# [traducir]
const CHARLA := [
	["el", "¡Eh, el de la fregona! ¿Me oyes?", 2.2],
	["johnny", "¿¿¿QUIÉN HABLA???", 1.5],
	["el", "El informático. Estoy encerrado.", 2.2],
	["el", "Y mira quién vigila mi puerta…", 2.0],
	["nave"],
	["el", "La tropa de élite de Velaria.", 2.0],
	["el", "Con fusiles. Muchos fusiles.", 2.0],
	["vuelve"],
	["johnny", "¡¡¡YO TENGO UNA FREGONA!!!", 1.8],
	["el", "Por eso tengo un plan.", 1.8],
	["el", "Aún hay mutágeno en el aire.", 2.0],
	["el", "Lo mando por los conductos y…", 2.0],
	["johnny", "¿¿¿SE VOLVERÁN MONSTRUOS???", 1.8],
	["el", "Sí, pero monstruos sin fusil.", 2.0],
	["johnny", "¡¡¡UN MAL MENOR!!!", 1.6],
	["el", "Je, je. Eso mismo pensé yo.", 2.0],
	["johnny", "¡¡¡JE, JE, JE!!!", 1.4],
]
const GAS := [
	["el", "Hackeando… ¡Listo!", 1.6],
	["nave"],
	["elite", "¿A qué huele?", 1.6],
	["el", "Respirad hondo, chicos.", 1.8],
]
const GRITOS := ["¡¡¡GAS!!!", "¡¡¡NO PUEDO RESPIRAR!!!"]
const FINAL := "¡Todos tuyos, fregona!"
# [/traducir]

var sup: Supervivientes
var mapa: Node2D = null
var comunicador: Node2D = null
var elites: Array = []
var humo: Node2D = null
var nave: Dictionary = {}
var en_escena := false
var en_nave := false         # la cámara está en la nave
var dicho: Label = null      # lo último que ha dicho, que se quita al decir otra cosa
var focos: Array = []        # alumbran a la tropa mientras la cámara la enseña (si no, a oscuras, no se la ve)
var hecho := false           # ya han mutado (en este mapa)


# ¿Es este el rescate de ahora, y está Johnny en su sala?
func es_aqui() -> bool:
	return not sup.rescate.is_empty() and sup.rescate.def.get("rescate", "") == "hackeo" \
		and sup.partida.planta.get("superviviente", {}).get("activo", false) and sup.partida.mapa.sitio.get("tienda", "") == "servidores" \
		and sup.partida.aqui == sup.partida.planta.get("superviviente", {}).get("sitio", -1)


# Recién montada la sala: el comunicador y, si aún no han mutado, la tropa y las puertas de la nave cerradas
func montar() -> void:
	mapa = sup.partida.mapa
	elites = []
	humo = null
	en_escena = false
	en_nave = false
	focos = []
	var sitio: Dictionary = mapa.sitio
	hecho = not sitio.get("fuga", false)
	var accesos: Dictionary = {}
	for s in sitio.apt.salas:
		if s.uso == "tienda":
			nave = s
		elif s.uso == "accesos":
			accesos = s
		elif s.uso == "programacion" and is_instance_valid(sup.npc) and sup.npc.modo == "encerrado":
			sup.npc.position = (Vector2(s.c0, s.f0) + SU_SITIO) * COLUMNA_X
			sup.npc.programando = true
	if not is_instance_valid(comunicador) or comunicador.get_parent() != mapa.cosas:
		comunicador = COMUNICADOR.new()
		comunicador.position = Vector2(COMUNICA * COLUMNA_X, accesos.f0 * COLUMNA_X + 1)
		comunicador.usado.connect(contestar)
		mapa.cosas.add_child(comunicador)
	comunicador.llama = not hecho
	if hecho:
		return
	cerrar_nave(true)
	for fila in PUESTOS:
		for c in fila[1]:
			var e: Node2D = ELITE.instantiate()
			e.position = Vector2(nave.c0 + nave.ancho * c, nave.f0 + nave.fondo * fila[0]) * COLUMNA_X
			e.mira = [Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT][elites.size() % 3]
			mapa.cosas.add_child(e)
			e.sprite.modulate = SE_VEN   # (solo el dibujo: lo que dicen sigue en rojo)
			elites.append(e)
	await esperar(0.9)
	if vale() and not en_escena:
		Sonido.tocar("socorro")
		decir_pared(Idioma.t(CHARLA[0][1]), CHARLA[0][2])


# Las puertas de la nave: ni Johnny ni nadie las abre hasta que acaba la escena
func cerrar_nave(si: bool) -> void:
	for hoja in mapa.hojas:
		if nave.id in [hoja.hueco.a, hoja.hueco.b]:
			hoja.bloqueada = si


# Con todos muertos, el gas se va
func _physics_process(_delta: float) -> void:
	if is_instance_valid(humo) and is_instance_valid(mapa) and mapa.sitio.limpio:
		humo.irse()
		humo = null


func vale() -> bool:
	return is_instance_valid(mapa) and sup.partida.mapa == mapa and sup.johnny.vivo


func contestar() -> void:
	if en_escena or hecho or not vale():
		return
	en_escena = true
	sup.johnny.escena = true
	sup.johnny.escena_meta = Vector2.INF
	Temblor.desplazamiento = Vector2.ZERO
	if not Guardado.cinematica_vista("hackeo"):
		await hablar(CHARLA)
	await hablar(GAS)
	if vale():
		await gasear()
	if not vale():
		en_escena = false
		return
	Guardado.apuntar_cinematica("hackeo")
	mover_camara(Vector2.ZERO)
	await esperar(CAMARA)
	if vale():
		decir_pared(Idioma.t(FINAL), 2.0)
		sup.johnny.escena = false
	en_escena = false


func hablar(lineas: Array) -> void:
	for l in lineas:
		if not vale():
			return
		match l[0]:
			"nave":
				mapa.vistas[nave.id] = true
				mover_camara(centro_nave() - sup.johnny.position)
				await esperar(CAMARA)
			"vuelve":
				mover_camara(Vector2.ZERO)
				await esperar(CAMARA)
			"johnny":
				sup.partida.gran_aviso(Idioma.t(l[1]), Tema.AMARILLO, 110.0, l[2])
				await pasar(l[2])
			"elite":
				if not elites.is_empty():
					elites[5].decir(Idioma.t(l[1]), l[2])
				await pasar(l[2])
			"el":
				comunicador.habla = true
				decir_pared(Idioma.t(l[1]), l[2])
				await pasar(l[2])
				if is_instance_valid(comunicador):
					comunicador.habla = false


# El gas entra por los conductos, llena la nave y las élites mutan, uno detrás de otro
func gasear() -> void:
	Sonido.tocar("siseo")
	humo = FUGA.new()
	humo.montar(mapa)
	mapa.add_child(humo)
	humo.soltar(Vector2(nave.c0 + REJILLA, nave.f0) * COLUMNA_X, elites.map(func(e): return e.position), nave.id)
	humo.bocanadas = humo.bocanadas.filter(func(b): return b.sala == nave.id)   # (solo en la nave)
	elites[5].decir(Idioma.t(GRITOS[0]), 1.4)
	await esperar(LLENA / 2.0)
	if not vale():
		return
	elites[6].decir(Idioma.t(GRITOS[1]), 1.6)
	Sonido.tocar("alarido")
	await esperar(LLENA / 2.0)
	var mutados: Array = []
	for e in elites:
		if not vale():
			return
		electrocutar(e, mutados)
		await esperar(MUTA)
	await esperar(SACUDIDA + 0.2)
	elites = []
	if not vale():
		return
	hecho = true
	mapa.sitio.fuga = false   # (desde ahora cuenta como cualquier sala: limpia al matarlos a todos)
	humo.aclarar()
	cerrar_nave(false)
	await esperar(0.6)
	for z in mutados:
		if is_instance_valid(z):
			z.espabilando = CAMARA + GRACIA
			z.create_tween().tween_property(z.sprite, "modulate", Color.WHITE, CAMARA + GRACIA)


# Uno: los armarios de servidores más cercanos le sueltan rayos, se sacude, se le quema el uniforme y muta
func electrocutar(e: Node2D, mutados: Array) -> void:
	var armarios: Array = get_tree().get_nodes_in_group("muebles").filter(func(m):
		return "serarmario" in m.get_node("Sprite").texture.resource_path and mapa.is_ancestor_of(m))
	armarios.sort_custom(func(a, b): return a.global_position.distance_squared_to(e.global_position) < b.global_position.distance_squared_to(e.global_position))
	var sitio: Vector2 = e.position
	for i in 4:
		if not vale() or not is_instance_valid(e):
			return
		if not armarios.is_empty():
			var de: Vector2 = armarios[i % mini(2, armarios.size())].global_position
			Relampago.soltar(mapa.cosas, de + Vector2(randf_range(-20, 20), -60), e.global_position + Vector2(randf_range(-8, 8), -44))
		Sonido.tocar("rayo")
		Luz.destello(mapa, sitio + Vector2(0, -40), 130.0, 0.16, 1.0, Color("#7fe4ff"))
		e.position = sitio + Vector2(-2 if i % 2 else 2, 0)
		# los trozos del uniforme, ardiendo
		for j in 5:
			Particulas.soltar(mapa.cosas, sitio + Vector2(randf_range(-14, 14), randf_range(-64, -30)),
				Vector2(randf_range(-70, 70), randf_range(-110, -20)), [Color("#ff9a3c"), Color("#ffd23f"), Color("#4a4e58")][j % 3], 4.0, 0.6)
		await esperar(SACUDIDA / 4.0)
	if not vale() or not is_instance_valid(e):
		return
	var z: Node2D = sup.partida.meter_zombi(MUTA_EN, sitio)
	z.espabilando = 60.0   # (quieto hasta que acabe la escena)
	z.sprite.modulate = SE_VEN
	z.destellar()
	Luz.destello(mapa, sitio, 160.0, 0.5, 1.1, Color("#7fe4ff"))
	for i in 10:
		Particulas.soltar(mapa.cosas, sitio + Vector2(randf_range(-16, 16), randf_range(-50, 20)),
			Vector2(randf_range(-60, 60), randf_range(-130, -30)), FUGA.MORADO.lightened(randf() * 0.4), 4.0, 0.5)
	Sonido.tocar("alarido")
	e.queue_free()
	mutados.append(z)


func centro_nave() -> Vector2:
	return Vector2(nave.c0 + nave.ancho / 2.0, nave.f0 + nave.fondo / 2.0) * COLUMNA_X


func mover_camara(hasta: Vector2) -> void:
	en_nave = hasta != Vector2.ZERO
	if en_nave and focos.is_empty():
		for lado in [-1, 1]:
			var foco := PointLight2D.new()
			foco.texture = load("res://escenas/luces/luz_suave.tres")
			foco.texture_scale = 2.6
			foco.energy = 0.0
			foco.color = Color("#dbe8ff")
			foco.range_item_cull_mask = Luz.TODAS
			foco.position = centro_nave() + Vector2(lado * nave.ancho * 8.0, 0)
			mapa.add_child(foco)
			focos.append(foco)
	for foco in focos:
		if is_instance_valid(foco):
			foco.create_tween().tween_property(foco, "energy", 0.5 if en_nave else 0.0, CAMARA)
	create_tween().tween_property(Temblor, "desplazamiento", (hasta / 2.0).round() * 2.0, CAMARA).set_trans(Tween.TRANS_SINE)


# Lo que dice el informático: en blanco, encima del comunicador o, con la cámara en la nave, en medio de lo que se ve
func decir_pared(texto: String, dura: float) -> void:
	var donde: Vector2 = comunicador.position + Vector2(0, -150)
	if is_instance_valid(dicho):
		dicho.queue_free()
	if en_nave:
		donde = centro_nave() + Vector2(0, 90)
	var etiqueta := Zombi.texto_flotante(mapa.cosas, donde, texto.to_upper(), Color.WHITE, 32, true, dura)
	var sin_luz := CanvasItemMaterial.new()
	sin_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	etiqueta.material = sin_luz
	etiqueta.z_index = 50
	dicho = etiqueta


func esperar(s: float) -> void:
	await get_tree().create_timer(s, false).timeout


# Lo que dura una frase, o hasta que Johnny la pasa con la E
func pasar(s: float) -> void:
	var t := 0.0
	while t < s:
		await get_tree().physics_frame
		if not get_tree().paused:
			t += get_physics_process_delta_time()
		if t > 0.3 and Input.is_action_just_pressed("usar"):
			return
