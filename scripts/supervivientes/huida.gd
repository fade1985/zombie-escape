# El rescate propio de la secretaria de Torre Velaria (31 dic, idea del dueño; id "recepcionista"): está muerta de miedo y hay que
# perseguirla por los cuatro pisos, de arriba abajo:
#   1. Piso 14, siempre en Recursos Humanos: se protege detrás de la cristalera de la ventanilla (cristalera.gd) y los durmientes intentan
#      romperla. Johnny los llama y van todos a por él. El cristal se agrieta, pero no se rompe.
#   2. Con la sala limpia se abre su puerta. Al acercarse Johnny, cree que le va a hacer daño y se escapa por la salida.
#   3. En cada piso siguiente (13, 12 y 11) se encierra en una habitación pequeña de otra sala (ESCONDITES), sin durmientes dentro, que
#      no se abre hasta limpiar la sala. En el 13 y el 12 vuelve a escaparse.
#   4. En el último ve que Johnny es de los buenos y se une al equipo.
# Si en un piso no se da con ella, se la pierde: no hay rescate en esa partida (el dueño).
# Con ella en el equipo, las armas no gastan durabilidad (Armas.sin_gasto).
#
# "planta" del rescate dice en qué planta está ahora; al escaparse pasa a la siguiente. Lo monta supervivientes.gd (al_montar).
# En la partida desde el 31 dic (el dueño); también se juega en F10 → «Viajar» → «Recursos Humanos».
# Prueba: --captura --edificio torre --rrhh
class_name Huida
extends Node

const PRIMERA := {"tienda": "rrhh", "sala": "ventanilla"}
# Dónde se esconde en los pisos 13, 12 y 11, en un orden distinto cada partida: la habitación pequeña de cada sala, donde no pasa
# nada del evento de la sala (en el animalario, sin las ratas de la cuarentena: terrario_reina.gd)
const ESCONDITES := [{"tienda": "animalario", "sala": "cuarentena"}, {"tienda": "dormitorios", "sala": "aislamiento"},
	{"tienda": "quirofano", "sala": "gases"}]
# Los que aporrean el cristal, en unidades desde el medio de su pie: cuatro pegados a él, a los lados (en medio se la ve a ella), y
# seis detrás, empujando
const PUESTOS := [Vector2(-104, 26), Vector2(-64, 24), Vector2(64, 24), Vector2(104, 26),
	Vector2(-118, 104), Vector2(-72, 110), Vector2(-26, 102), Vector2(24, 108), Vector2(70, 102), Vector2(116, 110)]
const SE_VEN := Color(3.0, 3.0, 3.2)   # aclarados mientras la cámara los enseña (de espaldas y a oscuras no se les ve)
const TIPOS := ["durmiente_secretaria", "durmiente_directivo"]
const CAMARA := 0.7          # lo que tarda la cámara en ir y volver
const CERCA := 170.0         # a esta distancia de Johnny (en su habitación) se asusta
const SE_LA_VE := Color(2.6, 2.6, 2.6)
const CORRE := 270.0         # Johnny va a 210
const TOPE := 14.0           # si en esto no ha llegado a la salida, desaparece igual
# [traducir]
const SOCORRO := "¡Que rompen el cristal!"
const LLAMA := "¡¡¡EH, LOS DE LA CORBATA!!!"
const AQUI := "¡¡¡DEJADLA EN PAZ!!!"
# Lo que dice ella al abrirse la puerta y al escaparse, y lo que le grita Johnny, en cada piso
const ASUSTADA := ["¡No me hagas daño!", "¡¿Otra vez tú?!", "¿Por qué me sigues?"]
const RESPUESTA := ["¡¡¡ESPERA, QUE SOY EL CONSERJE!!!", "¡¡¡QUE VENGO A AYUDARTE!!!", "¡¡¡SI SOLO LLEVO UNA FREGONA!!!"]
const SE_ESCAPA := "La secretaria se ha escapado a la planta %d: búscala allí o le perderás el rastro"
const PERDIDA := "Has perdido el rastro de la secretaria: ya no podrás rescatarla en esta partida"
# [/traducir]

var sup: Supervivientes
var mapa: Node2D = null
var cristal: Cristalera = null
var aporrean: Array = []     # los que están con el cristal, sin hacer caso de Johnny
var golpe_t := 0.0
var golpes := 0
var en_escena := false
var ella: Aliado = null      # mientras corre hacia la salida
var corre_t := 0.0


# Dónde está en la planta "num" (Planta.tienda_fija)
static func en(num: int, escondites: Array) -> Dictionary:
	var donde: Dictionary = PRIMERA if num <= 1 else escondites[(num - 2) % escondites.size()]
	return {"planta": num, "tienda": donde.tienda, "sala": donde.sala, "cuarto": ""}


# ¿Es el suyo el rescate de esta partida?
func es_el_suyo() -> bool:
	return not sup.rescate.is_empty() and sup.rescate.def.get("rescate", "") == "huida" and not sup.rescate.rescatado


# ¿Está Johnny en la sala en la que se esconde ahora?
func es_aqui() -> bool:
	return es_el_suyo() and sup.hay_sos() and sup.partida.aqui == sup.partida.planta.superviviente.sitio


# En el último piso ya no huye
func ultimo() -> bool:
	return sup.partida.planta.num >= Planta.PLANTAS - 1


# Recién montada una sala: la cristalera, si es Recursos Humanos, y, si está ella, las otras puertas de su habitación bloqueadas y, la
# primera vez, los que aporrean el cristal
func montar() -> void:
	mapa = sup.partida.mapa
	aporrean = []
	en_escena = false
	cristal = null
	var sitio: Dictionary = mapa.sitio
	if sitio.get("tienda", "") == "rrhh":
		cristal = mapa.cosas.get_node_or_null("Cristalera")   # no-tr
		if cristal == null:
			cristal = Cristalera.new()
			var oficina := sala_de("tienda")
			var ventanilla := sala_de("ventanilla")
			cristal.position = Vector2((ventanilla.c0 + 5) * 32.0, oficina.f0 * 32.0 + 1.0)
			mapa.cosas.add_child(cristal)
	if not es_aqui():
		return
	if sup.encerrado():
		bloquear(true)
	if cristal and sitio.get("fuga", false):
		sitio.fuga = false   # (desde ahora cuenta como cualquier sala: limpia al matarlos a todos)
		for i in PUESTOS.size():
			var z: Node2D = sup.partida.meter_zombi(TIPOS[i % TIPOS.size()], cristal.position + PUESTOS[i])
			z.set_physics_process(false)   # (con el cristal: ni ven a Johnny ni se mueven, hasta soltarlos)
			z.mirar_hacia(Vector2.UP)
			z.poner_animacion("reposo")
			z.sprite.modulate = SE_VEN
			aporrean.append(z)
		escena()


func sala_de(uso: String) -> Dictionary:
	return mapa.sitio.apt.salas.filter(func(s): return s.uso == uso)[0]


# Las demás puertas de su habitación, si tiene más de una (la suya la cierra supervivientes.gd)
func bloquear(si: bool) -> void:
	var suya: int = sup.partida.planta.superviviente.sala
	for hoja in mapa.hojas:
		if is_instance_valid(hoja) and suya in [hoja.hueco.a, hoja.hueco.b]:
			hoja.bloqueada = si


func vale() -> bool:
	return is_instance_valid(mapa) and sup.partida.mapa == mapa and sup.johnny.vivo


# Al entrar: la cámara enseña la cristalera (la primera vez), Johnny los llama y van todos a por él
func escena() -> void:
	en_escena = true
	while vale() and sup.partida.cambiando:
		await get_tree().physics_frame
	await esperar(0.4)
	var vista := Guardado.cinematica_vista("secretaria")   # no-tr
	if vale() and not vista and not aporrean.is_empty():
		sup.johnny.escena = true
		sup.johnny.escena_meta = Vector2.INF
		mover_camara((cristal.position + Vector2(0, 60) - sup.johnny.position) * 0.9)
		await esperar(CAMARA)
		if vale():
			sup.frase(cristal.position + Vector2(0, -112), Idioma.t(SOCORRO), 2.0, Color.WHITE)
			Sonido.tocar("socorro")
		await esperar(2.3)
		mover_camara(Vector2.ZERO)
		await esperar(CAMARA)
		sup.johnny.escena = false
	if vale() and not aporrean.is_empty():
		Guardado.apuntar_cinematica("secretaria")   # no-tr
		sup.partida.gran_aviso(Idioma.t(LLAMA), Tema.AMARILLO, 110.0, 1.6)
		await esperar(0.7)
		soltar()
		await esperar(1.0)
		if vale():
			sup.partida.gran_aviso(Idioma.t(AQUI), Tema.AMARILLO, 110.0, 1.4)
	en_escena = false


# Dejan el cristal y van a por Johnny
func soltar() -> void:
	for z in aporrean:
		if is_instance_valid(z) and z.estado != "muerto":
			z.set_physics_process(true)
			z.espabilando = randf_range(0.2, 0.6)
			z.create_tween().tween_property(z.sprite, "modulate", Color.WHITE, 0.8)
			Zombi.texto_flotante(z.get_parent(), z.global_position + Vector2(-4, -z.altura), "!", Tema.TINTA, 18)
	if not aporrean.is_empty():
		Sonido.tocar("alarido")
	aporrean = []


func mover_camara(hasta: Vector2) -> void:
	create_tween().tween_property(Temblor, "desplazamiento", (hasta / 2.0).round() * 2.0, CAMARA).set_trans(Tween.TRANS_SINE)


func esperar(s: float) -> void:
	await get_tree().create_timer(s, false).timeout


func _physics_process(delta: float) -> void:
	# (ella, más clara mientras se esconde o huye, que a oscuras no se la veía; ya en el equipo, como los demás)
	if es_el_suyo() and is_instance_valid(sup.npc) and sup.npc.sprite and sup.npc.modo == "encerrado":
		sup.npc.sprite.modulate = SE_LA_VE
	if ella != null:
		correr(delta)
	if not vale():
		return
	if is_instance_valid(cristal):
		cristal.ella = es_aqui() and sup.encerrado()
	if not aporrean.is_empty():
		aporrear(delta)
	if es_aqui() and not sup.encerrado() and not ultimo() and is_instance_valid(sup.npc) and sup.npc.modo == "encerrado":
		sup.npc.asustado = true
		if mapa.zona_en(sup.johnny.position) == sup.partida.planta.superviviente.sala \
				and sup.johnny.position.distance_to(sup.npc.position) < CERCA:
			escapar()


# Cada poco, uno le da un golpe al cristal. Si a alguno le hacen daño (o Johnny se arrima), lo dejan todos
func aporrear(delta: float) -> void:
	for z in aporrean:
		if not is_instance_valid(z) or z.estado == "muerto" or z.vida < z.vida_max or z.global_position.distance_to(sup.johnny.global_position) < 130.0:
			soltar()
			return
	golpe_t -= delta
	if golpe_t > 0.0:
		return
	golpe_t = randf_range(0.14, 0.3)
	golpes += 1
	var z: Node2D = aporrean[randi() % 4] if golpes % 2 else aporrean.pick_random()   # (sobre todo, los pegados al cristal)
	z.poner_animacion("ataque", true)
	cristal.golpear(z.position.x - cristal.position.x, golpes % 5 == 0)
	Sonido.tocar("cristal" if golpes % 5 == 0 else "golpe")


# La puerta de su habitación ya está abierta (supervivientes.abrir_escondite)
func abierta() -> void:
	if is_instance_valid(mapa) and sup.partida.mapa == mapa:
		bloquear(false)


# Lo que dice al abrirse su puerta ("": lo de siempre, "al_abrir")
func al_abrir() -> String:
	return Idioma.t(sup.rescate.def.al_abrir) if ultimo() else ""


# Johnny se le acerca: grita y sale corriendo hacia la salida. Desde ya está en el piso siguiente, aunque Johnny salga antes que ella
func escapar() -> void:
	var num: int = sup.partida.planta.num
	ella = sup.npc
	sup.npc = null
	corre_t = -0.7   # (lo que tarda en reaccionar)
	var paso := clampi(num - 1, 0, ASUSTADA.size() - 1)
	ella.decir(Idioma.t(ASUSTADA[paso]), Color.WHITE)
	Sonido.tocar("socorro")
	sup.partida.planta.superviviente.activo = false
	sup.mover_rescate(num + 1)
	await esperar(0.9)
	if is_instance_valid(ella):
		ella.callar()
	if vale():
		sup.partida.gran_aviso(Idioma.t(RESPUESTA[paso]), Tema.AMARILLO, 110.0, 1.6)
	await esperar(1.6)
	if sup.partida.planta.num == num and not sup.partida.terminada:
		sup.partida.decir(Idioma.t(SE_ESCAPA) % Planta.numero_torre(num + 1), 5.0)


func correr(delta: float) -> void:
	if not is_instance_valid(ella) or not ella.is_inside_tree():
		ella = null
		return
	corre_t += delta
	if corre_t < 0.0:
		return
	var salida: Node2D = sup.partida.mapa.puertas[0]
	ella.modo = "huye"
	ella.corre_a = salida.llegada()
	ella.corre = CORRE
	if ella.position.distance_to(salida.llegada()) < 26.0 or corre_t > TOPE:
		if not sup.partida.mapa.oculto(ella.position):
			Sonido.tocar("portazo")
		ella.queue_free()
		ella = null


# Al salir de la sala: ya no se la ve
func recoger() -> void:
	if is_instance_valid(ella):
		ella.queue_free()
	ella = null
	aporrean = []


# Al llegar a una planta: si en la de antes no se dio con ella, se la ha perdido (y se dice, una vez)
func nueva_planta() -> void:
	var num: int = sup.partida.planta.num
	if not es_el_suyo() or sup.rescate.planta != num - 1:
		return
	await esperar(3.0)
	if sup.partida.planta.num == num and not sup.partida.terminada:
		sup.partida.decir(Idioma.t(PERDIDA), 5.0)
