# Las pruebas del jugador automático (el bot, bot.gd; docs/BOT.md). Parte de la cadena de la partida de prueba (ver
# partida_prueba.gd).
#
# Con "--captura --bot-jefes" (y --edificio X, el de los Apartamentos si no se dice): Johnny, recién empezado (la pistola
# y la fregona, sin talentos ni mutaciones), pelea él solo con cada jefe del edificio (los cuatro minijefes, cada uno en
# la planta que le toca en el sorteo, y el jefe final en la azotea) varias veces y a tres niveles de jugador (novato,
# normal y bueno). Cada pelea va en una línea de capturas/bot/jefes-<edificio>-<semilla>.jsonl, para que
# tools/bot.py haga el resumen. Opciones:
#   --peleas N            cuántas peleas con cada jefe y nivel (5)
#   --niveles a,b         qué niveles (novato,normal,bueno)
#   --jefes a,b           qué jefes (todos los del edificio; el final se llama como su escena: cientifico_jefe...)
#   --semilla S           la semilla del azar (si no, una cualquiera; va en el nombre del archivo)
# Sin fotos: se puede lanzar con --headless --fixed-fps 60, que va a toda prisa (tools/bot.py lo hace así).
#
# La vida: Johnny pelea con muchísima vida (VIDA_BOT) para que no se caiga de verdad (el cartel de derrota pararía la
# prueba) y la vida que tendría se lleva aparte: cuando llega a 0, la pelea está perdida. Los tercios que pierde sí se le
# quitan (anda más despacio), como en el juego.
extends "res://scripts/pruebas/trailer.gd"

const BOT := preload("res://scripts/pruebas/bot.gd")
const VIDA_BOT := 1000000
const PELEA_MAX := 180.0   # (s de juego) una pelea que dura más se da por no acabada
const MUNICION_BOT := 300  # las balas de reserva de la pistola en cada pelea
var bot: Node = null
var con_bot := false       # mientras juega el bot: sin el recuadro de las mutaciones ni el final del edificio
var municion_inicial := {}


# Tras un jefe, el recuadro de las mutaciones pararía el juego (y la mutación cambiaría a Johnny para la siguiente
# pelea): con el bot de los jefes, no sale; con el de la partida, elige una al azar sin abrirlo
func abrir_mutacion() -> void:
	if con_bot or elegir_mutacion_bot():
		return
	await super()


# El final del edificio (el helicóptero, el laboratorio): con el bot de los jefes, la pelea acaba al caer el jefe y sigue
# la siguiente; con el de la partida, ha ganado
func fin_del_edificio() -> void:
	if con_bot:
		return
	if con_bot_partida:
		bot_gana = true
		return
	await super()


func probar_bot_jefes() -> void:
	con_bot = true
	# Con --fixed-fps 60, cada fotograma es 1/60 s de juego: cuantos más fotogramas por segundo, más deprisa va. Sin tope
	# ni esperar a la pantalla (con ventana va más rápido que con --headless, que se queja a cada paso)
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Guardado.cambiar(func(g):
		g.ajustes.temblor = 0   # sin los parones de los golpes (Temblor cambia Engine.time_scale)
		g.ajustes.disparo_asistido = false
		g.acompanante = "")   # solo, sin el rescatado que acompaña (en el guardado de prueba suele haber uno)
	# Munición de sobra (MUNICION_BOT): se mide la pelea, no lo que se ha recogido antes por la planta (eso, la fase 2)
	municion_inicial = johnny.municion.duplicate()
	var tipo_pistola: String = johnny.base("pistola").municion
	municion_inicial[tipo_pistola] = maxi(int(municion_inicial.get(tipo_pistola, 0)), MUNICION_BOT)
	var semilla := int(Captura.dato("--semilla", str(randi() % 100000)))
	seed(semilla)
	bot = BOT.new()
	bot.partida = self
	bot.johnny = johnny
	add_child(bot)
	var peleas := int(Captura.dato("--peleas", "5"))
	var niveles := Captura.dato("--niveles", "novato,normal,bueno").split(",")
	var jefes: Array = ed.minijefes.duplicate()
	if ZOMBIS.has(ed.get("final", "")):
		jefes.append(ed.final)
	var pedidos := Captura.dato("--jefes")
	if pedidos != "":
		jefes = jefes.filter(func(j): return j in pedidos.split(","))
	DirAccess.make_dir_recursive_absolute(Captura.CARPETA + "bot")
	var ruta := Captura.CARPETA + "bot/jefes-%s-%d.jsonl" % [edificio, semilla]
	# (si ya existe, se añade al final: tools/bot.py --misma-planta lanza un jefe cada vez con la misma semilla)
	var archivo: FileAccess
	if FileAccess.file_exists(ruta):
		archivo = FileAccess.open(ruta, FileAccess.READ_WRITE)
		archivo.seek_end()
	else:
		archivo = FileAccess.open(ruta, FileAccess.WRITE)
	print("BOT: %s, jefes %s, niveles %s, %d peleas de cada, semilla %d → %s" % [edificio, jefes, niveles, peleas, semilla, ruta])
	await get_tree().create_timer(0.3).timeout
	for tipo in jefes:
		for nivel in niveles:
			for i in peleas:
				var r := await pelear(tipo, nivel)
				r.merge({"edificio": edificio, "jefe": tipo, "nivel": nivel, "semilla": semilla, "n": i})
				archivo.store_line(JSON.stringify(r))
				archivo.flush()
				print("BOT: %s %s #%d: %s en %d s, le quitan %d de %d%s" % [tipo, nivel, i + 1,
					"GANA" if r.get("gana") else ("NO ACABA" if r.get("no_acaba") else "PIERDE"), roundi(r.get("segundos", 0)),
					r.get("dano", 0), r.get("vida_max", 0), " (%s)" % r.error if r.has("error") else ""])
	archivo.close()
	bot.parar()
	print("BOT: TERMINADO")
	get_tree().quit()


# Con "--captura --edificio torre --sala-bot" (6 dic): el bot (nivel "bueno", o --niveles X) intenta pasarse la Sala de
# especímenes con la puerta abajo y con la puerta arriba: entra, deja que revienten los tanques, pelea con los durmientes y con
# el durmiente grande y, si los vence, sale por la puerta. Dice en la terminal (SALA-BOT-EMPIEZA fotograma) cuándo empieza cada
# sala, para cortar el vídeo si se graba con --write-movie (tools/video_sala.py)
func probar_sala_bot() -> void:
	con_bot = true
	Guardado.cambiar(func(g):
		g.ajustes.temblor = 0
		g.ajustes.disparo_asistido = false
		g.acompanante = "")
	municion_inicial = johnny.municion.duplicate()
	var tipo_pistola: String = johnny.base("pistola").municion
	municion_inicial[tipo_pistola] = maxi(int(municion_inicial.get(tipo_pistola, 0)), MUNICION_BOT)
	seed(int(Captura.dato("--semilla", "7")))
	bot = BOT.new()
	bot.partida = self
	bot.johnny = johnny
	add_child(bot)
	var nivel: String = Captura.dato("--niveles", "bueno")
	Planta.departamento_forzado = "especimenes"
	for lado in ["abajo", "arriba"]:
		var sitio := await ir_a_departamento("especimenes", lado)
		if sitio.is_empty():
			continue
		sitio.limpio = false   # (ir_a_departamento lo deja limpio: en el juego no, y entonces la puerta se cierra al entrar)
		reponer_johnny()
		# la gatling con cinta de sobra (para el vídeo; --arma pistola, la de siempre)
		var arma_bot: String = Captura.dato("--arma", "gatling")
		if arma_bot != "pistola":
			llevar_arma(arma_bot, 0, true, true, 9999)
			var tipo_municion: String = Armas.datos(arma_bot).get("municion", "")
			if tipo_municion != "":
				johnny.municion[tipo_municion] = 5000
			johnny.balas = johnny.base(arma_bot).cargador
		await get_tree().create_timer(0.3).timeout
		var e: Node = peligro_de("especimenes")
		while not is_instance_valid(e):
			await get_tree().physics_frame
			e = peligro_de("especimenes")
		print("SALA-BOT-EMPIEZA %d %s" % [Engine.get_frames_drawn(), lado])
		bot.empezar(nivel)
		var t := 0.0
		var sin_enemigos := 0.0
		# (hasta 90 s: que haya salido todo el mundo y no quede nadie, o que Johnny caiga)
		while t < 90.0 and johnny.vivo:
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
			if is_instance_valid(e) and e.datos.hecho:
				var quedan := get_tree().get_nodes_in_group("zombis").filter(func(z): return bot.vale(z) and z.get("estado") != "muerto").size()
				sin_enemigos = sin_enemigos + get_physics_process_delta_time() if quedan == 0 else 0.0
				if sin_enemigos > 1.5:
					break
		var gana: bool = johnny.vivo and t < 90.0
		print("SALA-BOT: puerta %s: %s en %d s, vida %d de %d" % [lado, "SE LA PASA" if gana else ("MUERE" if not johnny.vivo else "NO ACABA"),
			roundi(t), johnny.vida, johnny.stats.vida_max])
		if not gana and johnny.vivo:
			for z in get_tree().get_nodes_in_group("zombis"):
				if bot.vale(z):
					print("SALA-BOT: queda %s en %s, estado %s, vida %s, dormido %s" % [z.get_meta("tipo", z.name), z.global_position.round(), z.get("estado"), z.get("vida"), z.get("dormido")])
		if gana:
			# y sale por la puerta
			var puerta: Dictionary = sitio.salidas[0]
			bot.meta = mapa.to_global(Vector2(puerta.en, 90.0 if puerta.dir == "arriba" else sitio.alto - 90.0))
			var salida_t := 0.0
			while salida_t < 12.0 and johnny.global_position.distance_to(bot.meta) > 40.0 and johnny.vivo:
				await get_tree().physics_frame
				salida_t += get_physics_process_delta_time()
			await get_tree().create_timer(1.0).timeout
		else:
			await get_tree().create_timer(2.0).timeout
		bot.parar()
		print("SALA-BOT-ACABA %d %s" % [Engine.get_frames_drawn(), lado])
	Planta.departamento_forzado = ""
	print("SALA-BOT: TERMINADO")
	get_tree().quit()


# Johnny como al empezar: con toda la vida, sin nada encima y con la munición del principio
func reponer_johnny() -> void:
	johnny.vida = johnny.stats.vida_max
	johnny.tercios = 3
	johnny.invulnerable = 0.0
	johnny.estados.clear()
	johnny.municion = municion_inicial.duplicate()
	johnny.sostener("fuego")
	johnny.balas = johnny.base("pistola").cargador
	johnny.recargando = 0.0
	johnny.esquiva_espera = 0.0
	# y dos molotovs y dos granadas a mano, como las demás pruebas (los tira bot.gd, lanzar)
	lanzables.vaciar()
	for k in ["molotov", "granada"]:
		lanzables.poner(k, 2)
	lanzables.tipo = "molotov"


# Una pelea con "tipo" a ese nivel. Devuelve lo que ha pasado: si gana, lo que tarda, el daño que le hacen (y de quién)
func pelear(tipo: String, nivel: String) -> Dictionary:
	bot.parar()
	reponer_johnny()
	if tipo == ed.get("final", ""):
		await ir_a_la_azotea()
	else:
		ir_al_jefe(tipo)
		var espera := 0.0
		while not cambiando and espera < 1.0:
			await get_tree().physics_frame
			espera += get_physics_process_delta_time()
		while (cambiando or not is_instance_valid(jefa)) and espera < 6.0:
			await get_tree().physics_frame
			espera += get_physics_process_delta_time()
	if not is_instance_valid(jefa):
		return {"error": "no ha salido el jefe"}
	for a in supervivientes.equipo:   # (y sin nadie que le ayude)
		if is_instance_valid(a):
			a.queue_free()
	supervivientes.equipo.clear()
	reponer_johnny()
	var vida_max: int = johnny.stats.vida_max
	johnny.vida = VIDA_BOT
	# el daño que le hacen, apuntado por quién (johnny.golpe_de: el jefe, un charco, sus esbirros...)
	var cuenta := {"antes": VIDA_BOT, "de": {}}
	var al_cambiar := func(v: int, _m: int) -> void:
		var quitado: int = cuenta.antes - v
		cuenta.antes = v
		if quitado > 0:
			var quien: String = johnny.golpe_de if johnny.golpe_de != "" else "?"
			cuenta.de[quien] = cuenta.de.get(quien, 0) + quitado
	johnny.vida_cambiada.connect(al_cambiar)
	var el_jefe: Node2D = jefa
	var vida_jefe := float(el_jefe.get("vida_max") if el_jefe.get("vida_max") != null else el_jefe.vida)
	bot.empezar(nivel)
	var tiempo := 0.0
	var parado := 0.0
	var sin_jefe := 0.0
	var r := {}
	while true:
		await get_tree().physics_frame
		var delta := get_physics_process_delta_time()
		if get_tree().paused:
			parado += delta
			if parado > 5.0:
				r.error = "el juego se ha quedado en pausa (%s)" % menus.abierto
				break
			continue
		tiempo += delta
		# con --fotos-bot, una foto cada 3 s de la pelea, para ver cómo juega (capturas/bot-<jefe>-<nivel>-<s>.png)
		if "--fotos-bot" in OS.get_cmdline_user_args() and fmod(tiempo, 3.0) < delta:
			Captura.foto("bot-%s-%s-%02d.png" % [tipo, nivel, roundi(tiempo)])
		var dano: int = VIDA_BOT - johnny.vida
		var queda := vida_max - dano
		johnny.tercios = clampi(ceili(queda / (vida_max / 3.0) - 0.000001), 1, 3)
		if queda <= 0:
			r.gana = false
			break
		# ha caído el jefe (y no queda otro grande: la criatura del científico, por ejemplo)
		if planta.jefa_muerta or not bot.vale(jefa):
			sin_jefe += delta
			if planta.jefa_muerta or (sin_jefe > 1.5 and bot.jefes().is_empty()):
				r.gana = true
				break
		else:
			sin_jefe = 0.0
		if tiempo > PELEA_MAX:
			r.gana = false
			r.no_acaba = true
			break
	bot.parar()
	johnny.vida_cambiada.disconnect(al_cambiar)
	var dano_total: int = VIDA_BOT - johnny.vida
	r.merge({"segundos": snappedf(tiempo, 0.1), "dano": dano_total, "vida_max": vida_max, "de": cuenta.de,
		"esquivas": bot.esquivas, "lanzados": bot.lanzados, "planta": planta.num,
		"jefe_queda": 0.0 if r.get("gana") or not is_instance_valid(el_jefe) else snappedf(maxf(el_jefe.vida, 0) / vida_jefe, 0.01)})
	johnny.vida = johnny.stats.vida_max
	return r


# A la azotea, con el jefe final: Johnny sube al ring para que deje de esperar (como en --cupula)
func ir_a_la_azotea() -> void:
	nueva_planta(Planta.PLANTAS)
	await montar(0, puerta_de_llegada(), false)
	await get_tree().create_timer(1.0).timeout
	var s: Dictionary = planta.sitios[0]
	if s.has("helipuerto"):
		johnny.position = Vector2(Planta.plataforma(s).end.x - 60.0, s.helipuerto.y)
	var espera := 0.0
	while espera < 5.0 and (not is_instance_valid(jefa) or jefa.get("esperando")):
		await get_tree().physics_frame
		espera += get_physics_process_delta_time()


# ── Fase 2: una partida entera ──
#
# Con "--captura --bot-partida" (y --edificio X; --nivel novato/normal/bueno, normal si no se dice; --semilla S): el bot
# juega una partida de verdad desde la sala de mantenimiento, como una persona: sale al pasillo, limpia los apartamentos
# (o las tiendas), coge la llave, mata al jefe (y elige una mutación al azar), sube por las escaleras... hasta que muere,
# acaba el edificio o se atasca. Johnny recién empezado (la pistola y la fregona, 2 molotovs y 2 granadas), con su
# munición de verdad y su vida de verdad (se cura con las vendas y el botiquín que encuentre). Lo apunta, con cada planta
# (lo que tarda, la vida con la que llega al jefe, quién le quita vida), en capturas/bot/partida-<edificio>-<nivel>-<semilla>.jsonl.
# Si se queda atascado (20 s sin moverse ni pelear), saca una foto (capturas/bot/atasco-...png) y lo apunta: así
# salen las puertas que no se abren, los zombis trabados y lo que el bot aún no sabe hacer.
# Lo que no hace aún: leer los terminales del código (Torre Velaria), usar muebles, la tienda o el ordenador.

const PARTIDA_MAX := 2400.0   # (s de juego) una partida que dura más se da por atascada
var con_bot_partida := false
var bot_gana := false
var cruzar_t := 0.0

# ── Fase 3: la carrera (tools/bot.py --carrera) ──
# Partidas seguidas con el mismo guardado, como alguien que juega hasta pasarse el edificio. En la sala de
# mantenimiento, al empezar, compra en el ordenador (las mutaciones del árbol con el mutágeno; en la tienda, molotovs,
# granadas y el mejor arma cuerpo a cuerpo que le llegue) y saca del baúl lo comprado. El mutágeno que se coge en una
# partida se pierde al caer, así que el listo vuelve al ordenador a gastarlo: en la planta 1, antes del jefe (andando),
# y en las demás, en cuanto cae el jefe (en el ascensor). El despistado solo compra al empezar.
# Las mutaciones, por este orden: de cada una, primero el 1.er punto de todas, luego el 2.º... (lo barato primero)
const PRIORIDAD := ["durito", "corpulento", "ataque", "tirador", "reflejos", "camorrista", "acero", "mirilla", "lobezno",
	"sanitario", "larguirucho", "blindaje", "gatillo", "frenesi", "desfibrilador", "aliento", "ninja", "veterano",
	"adrenalina", "artificiero", "punteria", "fabricante", "sombra", "racimo"]
const CUERPO_MEJORES := ["motosierra", "katana", "bate", "cuchillo"]   # de mejor a peor (la fregona, la peor)
const LANZABLES_BOT := 2   # los molotovs y las granadas que quiere llevar de cada
var carrera := ""          # el nombre de la carrera (--bot-carrera X); vacío, una partida suelta
var listo := true
var en_sala := ""          # lo que hace en la sala de mantenimiento: "ordenador", "baul" o "" (ya ha acabado o no está)
var visita := ""           # el momento (bot_momento()) en el que ha ido a la sala por última vez
var compras := []          # lo que ha comprado en esta partida, para el informe
var recoger_t := 0.0       # (s) lo que lleva yendo a por lo que hay en el suelo de este sitio: con 15, lo deja
# Lo que no consigue alcanzar (un zombi o una cosa del suelo detrás de un mueble o de una puerta): tras 10 s atascado
# yendo hacia ello, lo olvida hasta que cambia de sitio. Antes, a los 6 s, pulsa «usar», como haría una persona
var olvidadas := []
var sitio_antes := -1
var meta_cosa := false     # la meta es un zombi o una cosa del suelo (no una puerta ni un mueble)


# La partida del bot, con su propio guardado (una copia del de prueba): así se puede jugar a la vez que otra prueba y lo
# que gane o pierda no toca el guardado de prueba de las demás
func preparar_prueba() -> void:
	super()
	var args := OS.get_cmdline_user_args()
	if "--bot-carrera" in args:
		# la carrera (fase 3): su propio guardado, que pasa de una partida a la siguiente. La primera («--nueva»)
		# empieza de cero, como alguien que acaba de instalar el juego, con el regalo de bienvenida de la tienda ya
		# cogido: la pistola (en la mano: la de prueba_comun) y un lanzable de cada, al baúl (sin él no sale de la sala)
		carrera = Captura.dato("--bot-carrera", "bot")
		listo = not "--despistado" in args
		Guardado.usar("user://carrera-" + carrera)
		if "--nueva" in args:
			var g: Dictionary = Guardado.NUEVO.duplicate(true)
			for k in preload("res://scripts/ui/tienda_armas.gd").REGALO_LANZABLES:
				Objetos.arrojables_al_baul(g, k, 0, 1)
			g.regalos_lanzables = preload("res://scripts/ui/tienda_armas.gd").REGALO_LANZABLES.duplicate()
			Guardado.escribir(g)
		Guardado.cambiar(func(g):
			g.ajustes.tutoriales = false
			g.regalo_cogido = true)
	elif "--bot-partida" in args:
		var g := Guardado.cargar()
		Guardado.usar("user://guardado-bot-%s" % Captura.dato("--semilla", "0"))
		Guardado.escribir(g)
	elif "--bot-garaje" in args:
		# el garaje del reto del día (fase 4 de M125): su propio guardado, con los talentos del perfil (--mejoras) y sin
		# tutoriales. El equipo se le da al entrar (probar_bot_garaje)
		var g := Guardado.cargar()
		Guardado.usar("user://guardado-bot-garaje-%s-%s-%s" % [Captura.dato("--mejoras", "medio"), Captura.dato("--nivel", "normal"),
			Captura.dato("--semilla", "0")])
		var perfil: Dictionary = PERFILES_GARAJE[Captura.dato("--mejoras", "medio")]
		g.talentos = {}
		for t in Talentos.LISTA:
			var n := ceili(t.max * perfil.talentos)
			if n > 0:
				g.talentos[t.id] = n
		g.ajustes.tutoriales = false
		Guardado.escribir(g)
		Garaje.empezar()


# Johnny elige una de las dos mutaciones al azar, sin abrir el recuadro (que pararía el juego)
func elegir_mutacion_bot() -> bool:
	if not con_bot_partida:
		return false
	if mutaciones.tengo.size() < Mutaciones.MAXIMO:
		var opciones := mutaciones.sortear()
		if not opciones.is_empty():
			elegir_mutacion(opciones.pick_random().id)
	return true


func probar_bot_partida() -> void:
	con_bot_partida = true
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Guardado.cambiar(func(g):
		g.ajustes.temblor = 0
		g.ajustes.disparo_asistido = false
		g.acompanante = "")
	var nivel := Captura.dato("--nivel", "normal")
	var semilla := int(Captura.dato("--semilla", str(randi() % 100000)))
	seed(semilla)
	bot = BOT.new()
	bot.partida = self
	bot.johnny = johnny
	add_child(bot)
	for a in supervivientes.equipo:
		if is_instance_valid(a):
			a.queue_free()
	supervivientes.equipo.clear()
	await get_tree().create_timer(0.5).timeout
	bot.empezar(nivel)
	var r := {"edificio": edificio, "nivel": nivel, "semilla": semilla, "plantas": [], "atascos": [], "pausas": {}}
	var al_empezar_s := Guardado.cargar()
	if carrera != "":
		r.carrera = carrera
		r.listo = listo
		r.partida = int(al_empezar_s.partidas)
		r.ahorro_al_empezar = {"dolares": int(al_empezar_s.dolares), "mutageno": int(al_empezar_s.mutageno)}
	var cogido := {"mutageno": 0, "antes": mutageno}   # el mutágeno que coge en la partida (lo gaste o no)
	var cuenta := {"antes": johnny.vida}
	var al_cambiar := func(v: int, _m: int) -> void:
		var quitado: int = cuenta.antes - v
		cuenta.antes = v
		if quitado > 0 and not r.plantas.is_empty():
			var quien: String = johnny.golpe_de if johnny.golpe_de != "" else "?"
			var de: Dictionary = r.plantas[-1].de
			de[quien] = de.get(quien, 0) + quitado
	johnny.vida_cambiada.connect(al_cambiar)
	var tiempo := 0.0
	var pensar := 0.0
	var quieto_t := 0.0
	var parado := 0.0
	var donde: Vector2 = johnny.global_position
	var planta_num := -1
	while true:
		await get_tree().physics_frame
		var delta := get_physics_process_delta_time()
		if not johnny.vivo:
			r.final = "muere"
			r.muere = {"planta": planta.num, "sitio": planta.sitios[aqui].tipo, "de": johnny.golpe_de}
			break
		if bot_gana:
			r.final = "gana"
			break
		if get_tree().paused:
			if menus.abierto == "mutacion":
				continue
			# (el ordenador al arrimarse a su mesa, una página, la tele, un tutorial: al medio segundo se cierra, como lo
			# haría una persona, y se apunta qué era)
			parado += delta
			if parado > 0.5:
				parado = 0.0
				var que: String = menus.abierto
				if ordenador.fondo != null:
					que = "ordenador"
					ordenador.apagar()
				if inventario.abierto != "":
					que = inventario.abierto
					inventario.cerrar()
				r.pausas[que if que != "" else "?"] = r.pausas.get(que if que != "" else "?", 0) + 1
				menus.cerrar()
				get_tree().paused = false
			continue
		parado = 0.0
		tiempo += delta
		if mutageno > cogido.antes:
			cogido.mutageno += mutageno - cogido.antes
		cogido.antes = mutageno
		if tiempo > PARTIDA_MAX:
			r.final = "no acaba"
			break
		if planta.num != planta_num:
			planta_num = planta.num
			r.plantas.append({"planta": planta.num, "entra": snappedf(tiempo, 0.1), "de": {}, "dolares": cartera()})
		var esta: Dictionary = r.plantas[-1]
		if planta.sitios[aqui].tipo == "jefe" and not esta.has("vida_al_jefe"):
			esta.vida_al_jefe = johnny.vida
			esta.llega_jefe = snappedf(tiempo, 0.1)
			esta.balas_al_jefe = johnny.balas + int(johnny.municion.get(johnny.base("pistola").municion, 0))
			esta.cuerpo_a_cuerpo = 0.0
		# (cuánto rato pelea con el jefe solo con la fregona: se ha quedado sin balas)
		if esta.has("cuerpo_a_cuerpo") and not planta.jefa_muerta and johnny.arma().tipo == "cuerpo":
			esta.cuerpo_a_cuerpo += delta
		if planta.jefa_muerta and not esta.has("jefe_muerto"):
			esta.jefe_muerto = snappedf(tiempo, 0.1)
		pensar -= delta
		cruzar_t -= delta
		if pensar <= 0.0:
			pensar = 0.25
			decidir_bot()
		# atascos: 20 s sin moverse (40 px) ni pelear
		if johnny.global_position.distance_to(donde) > 40.0 or bot.en_pelea() or cambiando:
			donde = johnny.global_position
			quieto_t = 0.0
		else:
			quieto_t += delta
		if Input.is_action_pressed("usar"):
			Input.action_release("usar")
		if quieto_t > 6.0 and quieto_t - delta <= 6.0:
			Input.action_press("usar")
		if quieto_t > 10.0 and meta_cosa and bot.meta != Vector2.INF:
			olvidadas.append(bot.meta)
			r.olvidadas = r.get("olvidadas", 0) + 1
			meta_cosa = false
			quieto_t = 0.0
		if quieto_t > 20.0:
			quieto_t = 0.0
			var foto := "bot/atasco-%s-%d-%d.png" % [edificio, semilla, r.atascos.size() + 1]
			Captura.foto(foto)
			r.atascos.append({"planta": planta.num, "sitio": planta.sitios[aqui].tipo, "pos": [roundi(donde.x), roundi(donde.y)],
				"meta": str(bot.meta), "llave": planta.tiene_llave, "jefe_muerto": planta.jefa_muerta,
				"zombis": get_tree().get_nodes_in_group("zombis").size(), "foto": foto})
			print("BOT: ATASCO en la planta %d (%s): %s" % [planta.num, planta.sitios[aqui].tipo, r.atascos[-1]])
			if r.atascos.size() >= 3:
				r.final = "atasco"
				break
	bot.parar()
	r.segundos = snappedf(tiempo, 0.1)
	r.dolares = cartera()
	r.planta_max = planta.num
	var ruta := Captura.CARPETA + "bot/partida-%s-%s-%d.jsonl" % [edificio, nivel, semilla]
	if carrera != "":
		# la partida se cierra como en el juego (lo que se guarda al caer o al ganar: partida.terminar), y se apunta en
		# la carrera lo que se ha cogido, comprado y guardado
		if not terminada:
			terminar(false)
		var espera := 0.0
		while not terminada and espera < 5.0:
			await get_tree().create_timer(0.1, true).timeout
			espera += 0.1
		var s := Guardado.cargar()
		r.mutageno_cogido = cogido.mutageno
		r.compras = compras
		r.talentos = s.talentos.duplicate()
		r.puntos = Talentos.puestos(s)
		r.mutaciones = mutaciones.tengo.duplicate()
		r.ahorro_al_acabar = {"dolares": int(s.dolares), "mutageno": int(s.mutageno)}
		ruta = Captura.CARPETA + "bot/carrera-%s.jsonl" % carrera
	DirAccess.make_dir_recursive_absolute(Captura.CARPETA + "bot")
	var archivo: FileAccess
	if carrera != "" and FileAccess.file_exists(ruta) and not "--nueva" in OS.get_cmdline_user_args():
		archivo = FileAccess.open(ruta, FileAccess.READ_WRITE)
		archivo.seek_end()
	else:
		archivo = FileAccess.open(ruta, FileAccess.WRITE)
	archivo.store_line(JSON.stringify(r))
	archivo.close()
	print("BOT: PARTIDA %s %s: %s en la planta %d tras %d s%s" % [edificio, nivel, r.final.to_upper(), planta.num,
		roundi(tiempo), " (%s)" % r.muere if r.has("muere") else ""])
	print("BOT: TERMINADO")
	get_tree().quit()


# Adónde va ahora: la llave si está en el suelo; en un sitio con zombis, a por el más cercano; limpio, de vuelta al
# pasillo; y en el pasillo, a la puerta que toca (las escaleras con el jefe muerto, la del jefe con la llave, si no, el
# sitio más cercano sin limpiar). Al llegar a la puerta, la cruza. Y se cura si le queda poca vida
func decidir_bot() -> void:
	bot.meta = Vector2.INF
	if cambiando or mapa == null:
		return
	if johnny.vida < johnny.stats.vida_max * 0.4:
		for id in ["botiquin", "vendas"]:
			if id in mochila:
				usar_cura(id)
				break
	var sitio: Dictionary = planta.sitios[aqui]
	meta_cosa = false
	if aqui != sitio_antes:
		sitio_antes = aqui
		olvidadas.clear()
	if carrera != "" and decidir_carrera(sitio):
		return
	if not planta.tiene_llave and not planta.get("llave_usada", false) and planta.llave.get("sitio", -1) == aqui:
		bot.meta = mapa.to_global(planta.llave.pos)
		return
	var puerta: Node2D = null
	if sitio.tipo != "pasillo":
		if not sitio.get("limpio", false) and not sitio.tipo in ["mantenimiento", "viviendas"]:
			# (el más cercano al que se puede llegar: el camino acaba junto a él; uno detrás de una puerta con llave, no)
			var cerca := INF
			var mapa_nav: RID = johnny.get_world_2d().navigation_map
			for z in get_tree().get_nodes_in_group("zombis"):
				var d: float = johnny.global_position.distance_to(z.global_position)
				if bot.vale(z) and d < cerca and not olvidada(z.global_position):
					var camino := NavigationServer2D.map_get_path(mapa_nav, johnny.global_position, z.global_position, true)
					if not camino.is_empty() and camino[-1].distance_to(z.global_position) < 48.0:
						cerca = d
						bot.meta = z.global_position
						meta_cosa = true
			if bot.meta == Vector2.INF and sitio.tipo == "jefe" and not jefa_salio:
				bot.meta = mapa.to_global(Vector2(sitio.get("ancho", 600), sitio.get("alto", 400)) / 2.0)   # (que salga el jefe)
			if bot.meta != Vector2.INF:
				return
		if bot_recoger():
			return
		for p in mapa.puertas:
			var a: int = p.salida.get("a", -1)
			if p.salida.tipo == "puerta" and a >= 0 and planta.sitios[a].tipo == "pasillo":
				puerta = p
	else:
		if bot_recoger():
			return
		puerta = puerta_del_pasillo()
	bot_a_la_puerta(puerta)


# Va a esa puerta y, al llegar, la cruza
func bot_a_la_puerta(puerta: Node2D) -> void:
	if puerta == null:
		return
	bot.meta = puerta.global_position
	if johnny.global_position.distance_to(puerta.global_position) < 56.0 and cruzar_t <= 0.0:
		cruzar_t = 1.5
		recoger_t = 0.0
		cruzar(puerta.indice)


func olvidada(p: Vector2) -> bool:
	return olvidadas.any(func(o): return o.distance_to(p) < 60.0)


# Lo que han soltado los zombis (billetes, mutágeno, munición, objetos): sin nadie con quien pelear, va a por lo más
# cercano que le quepa, como haría una persona. Lo que no puede alcanzar o tras 15 s en el mismo sitio, lo deja
func bot_recoger() -> bool:
	if bot.en_pelea() or recoger_t > 15.0 or mapa.get("cosas") == null:
		return false
	var cerca := INF
	var mapa_nav: RID = johnny.get_world_2d().navigation_map
	for c in mapa.cosas.get_children():
		if c.get_script() != BILLETE or c.tirado or not c.puede.call():
			continue
		var d: float = johnny.global_position.distance_to(c.global_position)
		if d < cerca and d > 8.0 and not olvidada(c.global_position):
			var camino := NavigationServer2D.map_get_path(mapa_nav, johnny.global_position, c.global_position, true)
			if not camino.is_empty() and camino[-1].distance_to(c.global_position) < johnny.stats.iman * 0.8:
				cerca = d
				bot.meta = c.global_position
				meta_cosa = true
	if bot.meta == Vector2.INF:
		return false
	recoger_t += 0.25
	return true


# La carrera: en la sala de mantenimiento, al ordenador y al baúl; y el listo, de vuelta a la sala a gastar el mutágeno
# (en la planta 1, con la llave y antes del jefe; en las demás, con el jefe muerto y el ascensor arreglado)
func decidir_carrera(sitio: Dictionary) -> bool:
	var sala: int = planta.get("mantenimiento", -1)
	if aqui == sala and sala >= 0:
		if visita != bot_momento():
			visita = bot_momento()
			en_sala = "ordenador"
		if en_sala != "":
			var mueble: Node2D = mapa.ordenador if en_sala == "ordenador" else mapa.baul
			if mueble == null:
				en_sala = ""
				return false
			var mapa_nav: RID = johnny.get_world_2d().navigation_map
			var junto := NavigationServer2D.map_get_closest_point(mapa_nav, mueble.global_position)
			bot.meta = junto
			if johnny.global_position.distance_to(junto) < 56.0:
				if en_sala == "ordenador":
					compras.append_array(bot_mutaciones())
					compras.append_array(bot_tienda())
					en_sala = "baul"
				else:
					compras.append_array(bot_baul())
					en_sala = ""
			return true
		# hecho: sale por su puerta de siempre (al pasillo o, en las plantas de arriba, al ascensor)
		for p in mapa.puertas:
			if p.indice == 0:
				bot_a_la_puerta(p)
				return true
		return false
	if not listo or visita == bot_momento() or sala < 0 or mutageno <= 0 or sitio.tipo != "pasillo":
		return false
	if not bot_momento().ends_with("jefe"):
		return false
	for p in mapa.puertas:
		if p.salida.get("a", -1) == sala and p.salida.get("cerrojo", "") == "":
			bot_a_la_puerta(p)
			return true
	return false


# En qué momento de la partida está, para ir a la sala una sola vez en cada uno: "1" al empezar; "1-jefe" en la
# planta 1 con la llave y el jefe vivo (antes de entrar a por él); "N-jefe" en las demás, con el jefe muerto
func bot_momento() -> String:
	if planta.num == 1:
		return "1-jefe" if planta.tiene_llave and not planta.jefa_muerta else "1"
	return "%d-jefe" % planta.num if planta.jefa_muerta else str(planta.num)


# Gasta todo el mutágeno que puede en las mutaciones del árbol (PRIORIDAD): primero el 1.er punto de las que pueda,
# luego el 2.º... Devuelve las compradas
func bot_mutaciones() -> Array:
	var compradas := []
	for nivel in range(1, 6):
		var otra := true
		while otra:
			otra = false
			for id in PRIORIDAD:
				var s := Guardado.cargar()
				if Talentos.nivel_de(s, id) < nivel and Talentos.motivo(s, id, mutageno_total()) == "":
					if not Talentos.subir(id, self).is_empty():
						compradas.append(id)
						otra = true
	if not compradas.is_empty():
		aplicar_talentos(Guardado.cargar().talentos)
	return compradas


# En la tienda: hasta LANZABLES_BOT molotovs y granadas, y el mejor arma cuerpo a cuerpo que le llegue si es mejor que
# la que lleva (todo va al baúl, como en el juego). Se paga como en ordenador.pagar: primero lo de esta partida
func bot_tienda() -> Array:
	var compradas := []
	for k in ["molotov", "granada"]:
		var tiene: int = lanzables.cuantas(k)
		for e in Guardado.cargar().baul_equipo:
			if e.id == k:
				tiene += int(e.get("n", 0))
		for i in maxi(LANZABLES_BOT - tiene, 0):
			var s := Guardado.cargar()
			var precio: int = Supervivientes.precio(Lanzables.PRECIOS[k])
			if cartera() < precio or Objetos.caben_arrojables(s, k, 0) <= 0:
				break
			bot_pagar(s, precio)
			Objetos.arrojables_al_baul(s, k, 0, 1)
			Guardado.escribir(s)
			compradas.append(k)
	var lleva: int = CUERPO_MEJORES.find(johnny.huecos.get("cuerpo", "fregona"))
	for i in CUERPO_MEJORES.size():
		var id: String = CUERPO_MEJORES[i]
		if lleva >= 0 and i >= lleva:
			break
		var s := Guardado.cargar()
		var precio: int = Supervivientes.precio(Armas.PRECIOS[id])
		if cartera() >= precio and Objetos.hueco_baul(s):
			bot_pagar(s, precio)
			if not id in s.armas:
				s.armas.append(id)
			s.baul_equipo.append({"id": id, "calidad": 0, "quedan": Armas.nuevas(0) + 1})
			Guardado.escribir(s)
			compradas.append(id)
			break
	return compradas


func bot_pagar(s: Dictionary, precio: int) -> void:
	var de_partida := mini(precio, dolares)
	dolares -= de_partida
	s.dolares = maxi(s.dolares - (precio - de_partida), 0)
	ahorrados = s.dolares


# Del baúl: los lanzables, las curas y el arma cuerpo a cuerpo si es mejor que la que lleva (como con el inventario)
func bot_baul() -> Array:
	var sacadas := []
	inventario.abrir("baul", self)   # (abre el baúl como una persona: así el inventario sabe de qué partida es)
	var cosas: Array = inventario.cosas_baul(Guardado.cargar())
	for i in range(cosas.size() - 1, -1, -1):   # (de atrás adelante: al sacar, una casilla puede desaparecer)
		var o: Dictionary = cosas[i]
		if o.equipo < 0:
			if o.id in ["vendas", "botiquin"] and inventario.se_saca(o):
				inventario.sacar_objeto(o.id)
				sacadas.append("baul:" + o.id)
			continue
		if Armas.DATOS.has(o.id):
			var lleva: int = CUERPO_MEJORES.find(johnny.huecos.get("cuerpo", "fregona"))
			var esta: int = CUERPO_MEJORES.find(o.id)
			if esta < 0 or (lleva >= 0 and esta >= lleva):
				continue
		elif not o.id in ["molotov", "granada"]:
			continue
		if inventario.se_saca(o):
			inventario.sacar_equipo(o)
			sacadas.append("baul:" + o.id)
	inventario.cerrar()
	get_tree().paused = false
	return sacadas


func puerta_del_pasillo() -> Node2D:
	var mejor: Node2D = null
	var cerca := INF
	for p in mapa.puertas:
		var s: Dictionary = p.salida
		var a: int = s.get("a", -1)
		var sirve := false
		if planta.jefa_muerta:
			sirve = s.tipo == "escaleras"
		elif planta.tiene_llave and s.cerrojo == "llave":
			sirve = true
		elif s.tipo == "puerta" and (s.cerrojo == "" or (s.cerrojo == "maestra" and planta.tiene_llave)) and a >= 0:
			var destino: Dictionary = planta.sitios[a]
			sirve = not destino.get("limpio", false) and not destino.tipo in ["mantenimiento", "viviendas", "pasillo"]
		if sirve:
			var d: float = johnny.global_position.distance_to(p.global_position)
			if d < cerca:
				cerca = d
				mejor = p
	return mejor


# ── Fase 4: el garaje del reto del día (tools/bot.py --garaje; M125) ──
# Johnny entra en el garaje con el equipo de un perfil de mejoras (--mejoras) y pelea oleada tras oleada hasta caer o
# superar las 25. Lo que dice si la curva está bien: con «nuevo» y «medio» tiene que caer bastante antes del final, y
# solo con «maximo» (casi todo mejorado al máximo) llegar a la 25. Cada partida, una línea de
# capturas/bot/garaje-<edificio>-<nivel>-<mejoras>-<semilla>.jsonl. Por defecto, con la condición «especial» (ningún
# arma especial: el bot no las usa, así que no le quita nada); con --condicion X, otra.
# Los perfiles: la parte de cada talento que tiene puesta (0, la mitad o todos sus puntos), las dos armas con su calidad
# (Armas.CALIDADES: 0 Normal... 3 Épica), los lanzables a mano (montones llenos, y con «repuesto», otro de cada de
# repuesto) y las curas de la mochila. La munición, la de siempre al coger un arma (el cargador y dos más) y la que
# sueltan los durmientes (Garaje.MUNICION)
const PERFILES_GARAJE := {
	"nuevo": {"talentos": 0.0, "cuerpo": ["fregona", 0], "fuego": ["pistola", 0], "lanzables": ["molotov"],
		"repuesto": false, "curas": ["vendas"]},
	"medio": {"talentos": 0.5, "cuerpo": ["bate", 2], "fuego": ["escopeta", 2], "lanzables": ["molotov", "granada"],
		"repuesto": false, "curas": ["vendas", "vendas", "botiquin"]},
	"maximo": {"talentos": 1.0, "cuerpo": ["katana", 3], "fuego": ["gatling", 3], "lanzables": ["molotov", "granada"],
		"repuesto": true, "curas": ["botiquin", "botiquin", "botiquin", "vendas", "vendas", "vendas"]},
}
const GARAJE_MAX := 3600.0   # (s de juego) un garaje que dura más se da por atascado
const ATASCO_GARAJE := 120.0  # (s de juego) una oleada que dura más, atasco


func probar_bot_garaje() -> void:
	con_bot_partida = true
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Guardado.cambiar(func(g):
		g.ajustes.temblor = 0
		g.ajustes.disparo_asistido = false
		g.acompanante = "")
	var nivel := Captura.dato("--nivel", "normal")
	var mejoras := Captura.dato("--mejoras", "medio")
	var semilla := int(Captura.dato("--semilla", str(randi() % 100000)))
	seed(semilla)
	var perfil: Dictionary = PERFILES_GARAJE[mejoras]
	for a in supervivientes.equipo:
		if is_instance_valid(a):
			a.queue_free()
	supervivientes.equipo.clear()
	# el equipo del perfil: primero la de fuego y luego la cuerpo a cuerpo, sin soltar nada al suelo; en la mano, la de
	# fuego (al quedarse sin balas se pasa sola a la otra, y al coger munición vuelve)
	llevar_arma(perfil.cuerpo[0], perfil.cuerpo[1], false, false)
	llevar_arma(perfil.fuego[0], perfil.fuego[1], true, false)
	if johnny.mano != "fuego":
		johnny.cambiar_mano()
	lanzables.vaciar()
	for k in perfil.lanzables:
		lanzables.poner(k, lanzables.maximo(k))
		if perfil.repuesto:
			lanzables.repuesto.append(k)
			lanzables.en_repuesto.append(lanzables.maximo(k))
	lanzables.tipo = perfil.lanzables[0]
	mochila.append_array(perfil.curas)
	bot = BOT.new()
	bot.partida = self
	bot.johnny = johnny
	add_child(bot)
	await get_tree().create_timer(0.5).timeout
	garaje.arrancar()
	bot.empezar(nivel)
	var r := {"edificio": edificio, "nivel": nivel, "mejoras": mejoras, "condicion": Garaje.condicion, "semilla": semilla,
		"vida_max": johnny.stats.vida_max, "oleadas": [], "pausas": {}}
	var tiempo := 0.0
	var pensar := 0.0
	var parado := 0.0
	var oleada := 0
	var curas := mochila.size()
	var en_oleada := 0.0   # (s) lo que lleva en la oleada de ahora: con ATASCO_GARAJE, se apunta como atasco (con foto)
	r.atascos = []
	while true:
		await get_tree().physics_frame
		var delta := get_physics_process_delta_time()
		if not johnny.vivo:
			r.final = "muere"
			r.de = johnny.golpe_de
			break
		if garaje.superadas >= Garaje.OLEADAS:
			r.final = "gana"
			break
		if get_tree().paused:
			parado += delta
			if parado > 0.5:   # (un recuadro que se haya abierto: se cierra, como lo haría una persona)
				parado = 0.0
				var que: String = menus.abierto if menus.abierto != "" else inventario.abierto
				r.pausas[que if que != "" else "?"] = r.pausas.get(que if que != "" else "?", 0) + 1
				if inventario.abierto != "":
					inventario.cerrar()
				menus.cerrar()
				get_tree().paused = false
			continue
		parado = 0.0
		tiempo += delta
		if tiempo > GARAJE_MAX:
			r.final = "no acaba"
			break
		# lo de cada oleada al acabarla: cuánto ha durado, la vida que le queda y las curas que ha gastado
		if garaje.superadas > oleada:
			oleada = garaje.superadas
			r.oleadas.append({"n": oleada, "t": snappedf(tiempo, 0.1), "vida": johnny.vida, "curas": curas - mochila.size()})
			curas = mochila.size()
			en_oleada = 0.0
		en_oleada += delta
		if en_oleada > ATASCO_GARAJE:
			en_oleada = 0.0
			var foto := "bot/atasco-garaje-%s-%s-%d-%d.png" % [edificio, mejoras, semilla, r.atascos.size() + 1]
			Captura.foto(foto)
			var zombis := get_tree().get_nodes_in_group("zombis").map(func(z): return "%s %s en %s (%s)" % [
				Bestiario.de(z), z.get("estado"), z.global_position.round(), "vale" if bot.vale(z) else "no vale"])
			r.atascos.append({"oleada": garaje.oleada, "quedan": garaje.quedan, "jefe": garaje.jefe_pendiente,
				"johnny": johnny.global_position.round(), "meta": str(bot.meta), "zombis": zombis, "foto": foto})
			print("BOT: ATASCO en la oleada %d: %s" % [garaje.oleada, r.atascos[-1]])
			if r.atascos.size() >= 3:
				r.final = "atasco"
				break
		pensar -= delta
		if pensar <= 0.0:
			pensar = 0.25
			decidir_garaje()
	bot.parar()
	r.superadas = garaje.superadas
	r.oleada = garaje.oleada
	r.segundos = snappedf(tiempo, 0.1)
	r.curas_quedan = mochila.size()
	var ruta := Captura.CARPETA + "bot/garaje-%s-%s-%s-%d.jsonl" % [edificio, nivel, mejoras, semilla]
	DirAccess.make_dir_recursive_absolute(Captura.CARPETA + "bot")
	var archivo := FileAccess.open(ruta, FileAccess.WRITE)
	archivo.store_line(JSON.stringify(r))
	archivo.close()
	print("BOT: GARAJE %s %s %s: %s con %d oleadas superadas tras %d s%s" % [edificio, nivel, mejoras, r.final.to_upper(),
		garaje.superadas, roundi(tiempo), " (%s)" % r.de if r.has("de") else ""])
	print("BOT: TERMINADO")
	get_tree().quit()


# En el garaje: se cura con poca vida; con durmientes, a por el más cercano al que se puede llegar; sin ellos, a por lo
# que han soltado y, si no hay nada, al centro (junto al baúl), a esperar la siguiente
func decidir_garaje() -> void:
	bot.meta = Vector2.INF
	meta_cosa = false
	if johnny.vida < johnny.stats.vida_max * 0.4:
		for id in ["botiquin", "vendas"]:
			if id in mochila:
				usar_cura(id)
				break
	var cerca := INF
	var mapa_nav: RID = johnny.get_world_2d().navigation_map
	for z in get_tree().get_nodes_in_group("zombis"):
		var d: float = johnny.global_position.distance_to(z.global_position)
		if bot.vale(z) and d < cerca:
			var camino := NavigationServer2D.map_get_path(mapa_nav, johnny.global_position, z.global_position, true)
			if not camino.is_empty() and camino[-1].distance_to(z.global_position) < 48.0:
				cerca = d
				bot.meta = z.global_position
	if bot.meta != Vector2.INF:
		return
	recoger_t = 0.0
	if bot_recoger():
		return
	var s: Dictionary = planta.sitios[aqui]
	bot.meta = mapa.to_global(Vector2(s.ancho / 2.0, s.alto / 2.0 + 70.0))


# ── El piso del cazador (1 ene 2027, el dueño: una pelea de prueba y si va fluido) ──

const CAZADOR_TIPOS := ["normal", "venenoso", "tentaculos", "lento", "explosivo", "rapido", "durmiente_policia"]
const CAZADOR_ZOMBIS := 24


# Un piso del cazador con la entrada a ese lado y otro normal de la misma planta: [índice del suyo, índice del normal]
func planta_del_cazador(lado: String) -> Array:
	for i in 30:
		Planta.semilla = 500 + i
		Planta.piso_cazador = 2
		nueva_planta(2)
		Planta.piso_cazador = 0
		var suyo := -1
		var normal := -1
		for k in planta.sitios.size():
			var apt: Dictionary = planta.sitios[k].get("apt", {})
			if planta.sitios[k].tipo != "apartamento" or apt.is_empty() or planta.superviviente.get("sitio", -1) == k:
				continue
			if apt.get("especial", "") == "cazador":
				suyo = k if apt.entrada.lado == lado else -1
			elif normal < 0:
				normal = k
		if suyo >= 0 and normal >= 0:
			planta.cientifico = {}   # (sin la página del dosier, que lo pararía todo)
			planta.sitios[suyo].limpio = true   # (los zombis los pone la prueba, los mismos en los dos)
			planta.sitios[normal].limpio = true
			return [suyo, normal]
	return []


# "cuantos" zombis mezclados y despiertos, repartidos por todas las estancias, donde caben
func llenar_de_zombis(cuantos: int) -> Array:
	var red := get_world_2d().navigation_map
	var salas: Array = mapa.sitio.apt.salas.filter(func(s): return s.puertas.any(func(d): return not d.get("cerrada", false)))
	var puestos := []
	for intento in 600:
		if puestos.size() >= cuantos:
			break
		var s: Dictionary = salas[intento % salas.size()]
		var p := NavigationServer2D.map_get_closest_point(red, Vector2(s.c0 + randf() * s.ancho, s.f0 + randf() * s.fondo) * 32.0)
		if mapa.zona_en(p) == s.id and p.distance_to(johnny.position) > 120.0 and puestos.all(func(o): return o.distance_to(p) > 44.0):
			puestos.append(p)
	var lista := []
	for i in puestos.size():
		var z: Node2D = meter_zombi(CAZADOR_TIPOS[i % CAZADOR_TIPOS.size()], puestos[i])
		z.despertar()
		lista.append(z)
	if not lista.is_empty():   # (con la puerta cerrada, como en el juego mientras quede alguno: si no, Johnny se sale del piso)
		mapa.sitio.limpio = false
		cerrar_salida()
	return lista


# Apunta en "quietos" los zombis despiertos que llevan 4 s sin moverse lejos de Johnny (como --congelados), con el mueble de al lado
func mirar_quietos(zombis: Array, rastro: Dictionary, quietos: Dictionary) -> void:
	for z in zombis:
		if not is_instance_valid(z) or z.estado == "muerto" or quietos.has(z):
			continue
		var hist: Array = rastro.get_or_add(z, [])
		hist.append(z.global_position)
		if hist.size() <= 8:
			continue
		hist.pop_front()
		if z.global_position.distance_to(johnny.global_position) < 140.0 or hist.any(func(p): return p.distance_to(z.global_position) > 6.0):
			continue
		if z.get_meta("tipo") in ATASCO_DE_LEJOS and johnny.se_ve(z):   # (los que atacan de lejos se plantan)
			continue
		quietos[z] = "%s en %s, junto a %s" % [z.get_meta("tipo"), z.position.round(), mueble_mas_cerca(z.position)]


func mueble_mas_cerca(p: Vector2) -> String:
	var mejor := "nada"
	var cerca := INF
	for m in mapa.sitio.muebles:
		var h := Muebles.hueco(m)
		var d := p.distance_to(p.clamp(h.position, h.end))
		if d < cerca:
			cerca = d
			mejor = "%s (a %d)" % [m.tipo, roundi(d)]
	return mejor


func probar_pelea_cazador() -> void:
	con_bot = true
	Guardado.cambiar(func(g):
		g.ajustes.temblor = 0
		g.ajustes.disparo_asistido = false
		g.acompanante = "")
	municion_inicial = johnny.municion.duplicate()
	municion_inicial[johnny.base("pistola").municion] = 2000
	seed(int(Captura.dato("--semilla", "7")))
	bot = BOT.new()
	bot.partida = self
	bot.johnny = johnny
	add_child(bot)
	for lado in Captura.dato("--lado", "abajo,arriba").split(","):   # (por partes: --lado abajo --cual cazador)
		var par := planta_del_cazador(lado)
		if par.is_empty():
			print("Pelea del cazador: no sale el piso con la puerta %s (esperado: que salga)" % lado)
			continue
		for k in 2:
			if Captura.dato("--cual", "") not in ["", ["cazador", "normal"][k]]:
				continue
			await pelea_en_piso(par[k], "%s, puerta %s" % ["cazador" if k == 0 else "normal", lado], "%s-%s" % ["cazador" if k == 0 else "normal", lado])
	get_tree().quit()


func pelea_en_piso(idx: int, nombre: String, archivo: String) -> void:
	# 1. Johnny, sin disparar, va a los cuatro lados de cada mueble con todos los zombis detrás
	await montar(idx, 0, false)
	await get_tree().create_timer(1.0).timeout
	for a in supervivientes.equipo:
		if is_instance_valid(a):
			a.queue_free()
	supervivientes.equipo.clear()
	reponer_johnny()
	lanzables.vaciar()
	johnny.modo = "quieto"
	johnny.vida = VIDA_BOT
	var red := get_world_2d().navigation_map
	var desde: Vector2 = johnny.position
	var metas := []
	for m in mapa.sitio.muebles:
		var h := Muebles.hueco(m).grow(26.0)
		for p in [Vector2(h.position.x, m.y), Vector2(m.x, h.end.y), Vector2(h.end.x, m.y), Vector2(m.x, h.position.y)]:
			var q := NavigationServer2D.map_get_closest_point(red, p)
			if q.distance_to(p) < 12.0 and metas.all(func(o): return o.distance_to(q) > 40.0):
				metas.append(q)
	var zombis := llenar_de_zombis(CAZADOR_ZOMBIS)
	var puestos := zombis.size()
	var rastro := {}
	var quietos := {}
	var no_llega := []
	var enganches := []
	var t := 0.0
	bot.set_physics_process(false)   # (si no, parado suelta los botones en cada paso)
	for meta in metas:
		bot.meta = mapa.to_global(meta)
		var va := 0.0
		var sin_andar := 0.0
		while johnny.position.distance_to(meta) > 16.0 and va < 10.0:
			bot.mover(bot.hacia_meta(johnny.global_position))
			await get_tree().physics_frame
			var delta := get_physics_process_delta_time()
			va += delta
			if fmod(t, 0.5) + delta >= 0.5:
				mirar_quietos(zombis, rastro, quietos)
			t += delta
			johnny.vida = VIDA_BOT
			# quiere andar y no anda, sin un zombi encima que se lo impida
			if johnny.get_real_velocity().length() < 20.0 and not zombis.any(func(z): return is_instance_valid(z) and z.estado != "muerto" and z.position.distance_to(johnny.position) < 70.0):
				sin_andar += delta
				if sin_andar > 0.7:
					enganches.append("%s, junto a %s" % [johnny.position.round(), mueble_mas_cerca(johnny.position)])
					sin_andar = -99.0
			else:
				sin_andar = 0.0
		if johnny.position.distance_to(meta) > 16.0:
			no_llega.append("%s, junto a %s" % [meta.round(), mueble_mas_cerca(meta)])
	bot.soltar()
	bot.set_physics_process(true)
	print("Pelea (%s): Johnny rodea los muebles con %d zombis detrás, %.0f s: %d sitios, no llega a %s · enganches %s (esperado: [] y [])" % [
		nombre, puestos, t, metas.size(), no_llega, enganches])
	print("Pelea (%s): zombis que se quedan quietos lejos de Johnny %s (esperado: [])" % [nombre, quietos.values()])
	for z in zombis:
		if is_instance_valid(z):
			z.queue_free()
	# 2. el bot pelea de verdad: los mata a todos yendo de estancia en estancia
	johnny.position = desde
	await get_tree().create_timer(1.5).timeout
	zombis = llenar_de_zombis(CAZADOR_ZOMBIS)
	puestos = zombis.size()
	reponer_johnny()
	johnny.vida = VIDA_BOT
	rastro = {}
	quietos = {}
	enganches = []
	bot.empezar("normal")
	t = 0.0
	var caidos := []   # [segundo, a qué distancia de Johnny]
	var parado := 0.0
	var fotos := 0
	var quedan := zombis
	while t < 90.0 and not quedan.is_empty():
		await get_tree().physics_frame
		var delta := get_physics_process_delta_time()
		t += delta
		quedan = zombis.filter(func(z): return is_instance_valid(z) and z.estado != "muerto")
		for z in zombis:
			if is_instance_valid(z) and z.estado == "muerto" and not z.has_meta("contado"):
				z.set_meta("contado", true)
				caidos.append([snappedf(t, 0.1), roundi(z.position.distance_to(johnny.position)), z.get_meta("tipo")])
		if quedan.is_empty():
			break
		quedan.sort_custom(func(a, b): return a.position.distance_to(johnny.position) < b.position.distance_to(johnny.position))
		bot.meta = quedan[0].global_position
		if fmod(t, 0.5) + delta >= 0.5:
			mirar_quietos(zombis, rastro, quietos)
		if bot.pedido != Vector2.ZERO and johnny.get_real_velocity().length() < 20.0 and quedan[0].position.distance_to(johnny.position) > 70.0:
			parado += delta
			if parado > 1.0:
				enganches.append("%s, junto a %s" % [johnny.position.round(), mueble_mas_cerca(johnny.position)])
				parado = -3.0
		else:
			parado = 0.0
		if fotos < 2 and t > 3.0 + fotos * 8.0:
			fotos += 1
			if DisplayServer.get_name() != "headless":
				Captura.foto("captura-pelea-%s-%d.png" % [archivo, fotos])
	bot.parar()
	if not quedan.is_empty():
		print("Pelea (%s): quedan vivos %s, con Johnny en %s" % [nombre, quedan.map(func(z): return "%s a %d, %s, %s (vida %s)" % [z.get_meta("tipo"),
			roundi(z.position.distance_to(johnny.position)), z.estado, "a la vista" if johnny.se_ve(z) else "tapado", z.vida]), johnny.position.round()])
	print("Pelea (%s): el bot mata %d de %d en %.0f s y le quitan %d de vida · enganches %s · zombis quietos %s (esperado: todos, [] y [])" % [
		nombre, puestos - quedan.size(), puestos, t, VIDA_BOT - johnny.vida, enganches, quietos.values()])
	if "--caidos" in OS.get_cmdline_user_args():
		print("Pelea (%s): caídos [segundo, distancia, tipo] %s" % [nombre, caidos])
	johnny.vida = johnny.stats.vida_max


# Lo que se apaga en "cazador-<que>", para saber qué pesa (--vueltas)
func apagar_para_medir(que: String) -> void:
	for l in mapa.find_children("LuzSuelo", "PointLight2D", true, false):
		var lampara: Node2D = l.get_parent()
		var suya: bool = lampara.name.begins_with("Farol") or lampara.get_parent().has_node("Fuego") or lampara.radio == 250.0   # (faroles, chimenea y fogón)
		if que == "sinsombras" or (que == "sinsombrassuyas" and suya):
			l.shadow_enabled = false
		elif que == "sinluces" or (que == "sinlucessuyas" and suya):
			lampara.visible = false
	if que == "sinreparto":
		quitar_reparto()
	if que == "sinpolvo":
		for p in mapa.find_children("Polvo", "", true, false):
			p.visible = false
	elif que == "sinmuebles":
		for m in mapa.muebles:
			m.visible = false


# Las sombras como antes del 1 ene 2027: cada luz mira todos los muros y muebles (Luz.repartir_sombras)
func quitar_reparto() -> void:
	for l in get_tree().root.find_children("*", "PointLight2D", true, false):
		l.shadow_item_cull_mask = Luz.CAPA_COSAS | Luz.CAPA_SUELO
	for o in mapa.find_children("*", "LightOccluder2D", true, false):
		o.occluder_light_mask = Luz.CAPA_COSAS


# Que con las sombras repartidas se vea igual: la misma foto, con el juego parado, con el reparto y como antes. En el pasillo y los pisos de
# una planta con el del cazador (o, con --edificio, en una del centro comercial o de la torre), con todas las luces encendidas y Johnny con su linterna en medio de cada estancia
func probar_sombras_iguales() -> void:
	Guardado.cambiar(func(g):
		g.ajustes.temblor = 0
		g.acompanante = "")
	seed(7)
	if edificio == "apartamentos":
		planta_del_cazador("abajo")
	else:
		Planta.semilla = 500
		nueva_planta(2)
		planta.cientifico = {}
	johnny.modo = "quieto"
	johnny.invulnerable = 999.0
	var peor := 0
	var fotos := 0
	for i in planta.sitios.size():
		await montar(i, 0, false)
		for z in get_tree().get_nodes_in_group("zombis"):
			z.queue_free()
		var salas: Array = mapa.sitio.apt.salas if mapa.sitio.has("apt") else [{"id": -1, "centro": Vector2(mapa.sitio.ancho, mapa.sitio.alto) / 2.0}]
		var oclusores := mapa.find_children("*", "LightOccluder2D", true, false)
		var luces := mapa.find_children("LuzSuelo", "PointLight2D", true, false).filter(func(l): return l.shadow_enabled)
		var antes := oclusores.size() * luces.size()
		var ahora := 0
		for l in luces:
			ahora += oclusores.filter(func(o): return o.occluder_light_mask & l.shadow_item_cull_mask).size()
		print("Sombras · %s %d: %d luces, %d muros y muebles; sombras que calcular: %d, antes %d" % [mapa.sitio.tipo, i, luces.size(), oclusores.size(), ahora, antes])
		for s in salas:
			if s.id >= 0:
				mapa.vistas[s.id] = true
				mapa.niebla[s.id] = 0.0
		for s in salas:
			johnny.position = NavigationServer2D.map_get_closest_point(get_world_2d().navigation_map, s.centro)
			johnny.get_node("Camara").reset_smoothing()
			await get_tree().create_timer(0.25).timeout
			get_tree().paused = true
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var con := get_viewport().get_texture().get_image()
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var otra := get_viewport().get_texture().get_image()   # (igual que la de antes: lo que cambia solo, con el juego parado)
			var mascaras := {}
			for n in get_tree().root.find_children("*", "PointLight2D", true, false):
				mascaras[n] = n.shadow_item_cull_mask
			for o in mapa.find_children("*", "LightOccluder2D", true, false):   # (otra vez: alguno puede haberse quitado)
				mascaras[o] = o.occluder_light_mask
			quitar_reparto()
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var sin := get_viewport().get_texture().get_image()
			for n in mascaras:
				n.set("occluder_light_mask" if n is LightOccluder2D else "shadow_item_cull_mask", mascaras[n])
			get_tree().paused = false
			var solo := diferencia(con, otra)
			var cambia := diferencia(otra, sin)
			fotos += 1
			if cambia[1] > peor:
				peor = cambia[1]
				con.save_png("res://capturas/captura-sombras-con.png")
				sin.save_png("res://capturas/captura-sombras-sin.png")
			print("Sombras ·   %s, estancia %d: %d píxeles distintos, como mucho en %d de 255 (sin tocar nada: %d, %d)" % [mapa.sitio.tipo, s.id, cambia[0], cambia[1], solo[0], solo[1]])
	print("Sombras · %d fotos; lo que más cambia un color, %d de 255 (esperado: que no se note)" % [fotos, peor])
	get_tree().quit()


# Cuántos píxeles cambian (en más de 1 de 255) y cuánto el que más
func diferencia(una: Image, otra: Image) -> Array:
	var a := una.get_data()
	var b := otra.get_data()
	var paso := a.size() / (una.get_width() * una.get_height())
	var distintos := 0
	var mas := 0
	for k in range(0, a.size(), paso):
		var d := maxi(absi(a[k] - b[k]), maxi(absi(a[k + 1] - b[k + 1]), absi(a[k + 2] - b[k + 2])))
		if d > 1:
			distintos += 1
			mas = maxi(mas, d)
	return [distintos, mas]


func luces_encendidas() -> Array:
	return mapa.find_children("*", "PointLight2D", true, false).filter(func(l): return l.enabled and l.is_visible_in_tree())


# Lo que tarda cada fotograma en el salón y el pasillo de un piso normal y del del cazador (la misma planta), sin zombis y con 20
func probar_fluidez_cazador() -> void:
	con_bot = true
	Guardado.cambiar(func(g):
		g.ajustes.temblor = 0
		g.ajustes.disparo_asistido = false
		g.acompanante = "")
	seed(7)
	var par := planta_del_cazador("abajo")
	johnny.invencible = true
	johnny.modo = "quieto"
	# (--vueltas "normal,cazador,cazador-sinsombras...": el orden y, en el del cazador, qué se apaga: apagar_para_medir)
	for cual in Captura.dato("--vueltas", "normal,cazador,cazador,normal").split(","):
		await montar(par[1 if cual.begins_with("normal") else 0], 0, false)
		for s in mapa.sitio.apt.salas:   # todo visto, con todas las luces encendidas: lo que más cuesta
			mapa.vistas[s.id] = true
			mapa.niebla[s.id] = 0.0
		apagar_para_medir(cual.get_slice("-", 1) if "-" in cual else "")
		await get_tree().create_timer(1.0).timeout
		johnny.set_physics_process(false)
		johnny.invulnerable = 999.0
		for uso in ["salon", "pasillo"]:
			var sala: Dictionary = mapa.sitio.apt.salas.filter(func(s): return s.uso == uso)[0]
			var casa := NavigationServer2D.map_get_closest_point(get_world_2d().navigation_map, sala.centro)
			johnny.position = casa
			johnny.get_node("Camara").reset_smoothing()
			for n in ([0, 20] if Captura.dato("--zombis", "") == "" else [int(Captura.dato("--zombis", "20"))]):
				var zombis := llenar_de_zombis(n)
				await get_tree().create_timer(0.8).timeout
				var tiempos: Array[float] = []
				var proceso := 0.0
				var fisica := 0.0
				var empezo := Time.get_ticks_usec()
				var antes := empezo
				while Time.get_ticks_usec() - empezo < 2000000:
					await get_tree().process_frame
					var ahora := Time.get_ticks_usec()
					tiempos.append((ahora - antes) / 1000.0)
					antes = ahora
					proceso += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
					fisica += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
				var media: float = tiempos.reduce(func(a, b): return a + b, 0.0) / tiempos.size()
				tiempos.sort()
				print("Fluidez · %s, %s, %d zombis, %d luces (%d con sombra): mediana %.1f · medio %.1f ms (%.0f fps) · 95%% por debajo de %.1f · peor %.1f · proceso %.1f · física %.1f · llamadas de dibujo %d" % [
					cual, uso, n, luces_encendidas().size(), luces_encendidas().filter(func(l): return l.shadow_enabled).size(), tiempos[tiempos.size() / 2], media, 1000.0 / media, tiempos[int(tiempos.size() * 0.95)], tiempos[-1],
					proceso / tiempos.size(), fisica / tiempos.size(),
					RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
				for z in zombis:
					if is_instance_valid(z):
						z.queue_free()
		johnny.set_physics_process(true)
	print("Fluidez: fin")
	get_tree().quit()


# ── El combate del cazador (M126; zombis/zombi_cazador.gd) ──

func el_cazador() -> Node2D:
	for z in get_tree().get_nodes_in_group("zombis"):
		if z.get_meta("tipo", "") == "cazador":
			return z
	return null


# Espera hasta que se cumpla algo o pasen "segundos" (de juego). Devuelve los segundos que ha tardado, o -1
func hasta(condicion: Callable, segundos: float) -> float:
	var t := 0.0
	while t < segundos:
		if condicion.call():
			return snappedf(t, 0.01)
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	return -1.0


func foto_cazador(nombre: String) -> void:
	if DisplayServer.get_name() != "headless":
		Captura.foto("captura-combate-%s.png" % nombre)


func ir_al_piso_del_cazador() -> Node2D:
	Guardado.cambiar(func(g):
		g.ajustes.temblor = 0
		g.acompanante = "")
	await ir_al_cazador()
	planta.cientifico = {}
	for a in supervivientes.equipo:
		if is_instance_valid(a):
			a.queue_free()
	supervivientes.equipo.clear()
	return el_cazador()


# Cada regla por separado, con Johnny colocado a mano
func probar_cazador() -> void:
	seed(int(Captura.dato("--semilla", "7")))
	var c := await ir_al_piso_del_cazador()
	var mitad: int = c.vida_max / 2
	johnny.modo = "quieto"
	lanzables.vaciar()
	print("Combate: zombis en el piso %d, dormido %s, mirando al %s, en %s (esperado: 1, true, n y Salón de trofeos)" % [
		get_tree().get_nodes_in_group("zombis").size(), c.dormido, c.direccion, mapa.sitio.apt.salas[mapa.zona_en(c.position)].nombre])
	var cae := func() -> void: johnny.vida = johnny.stats.vida_max
	var l := -1.0 if mapa.zona_en(c.position + Vector2(-400, 130)) >= 0 else 1.0   # (hacia dónde hay salón: el oso cambia con la puerta)
	johnny.position = c.position + Vector2(380 * l, 130)
	johnny.velocity = Vector2.ZERO
	await get_tree().create_timer(1.2).timeout
	foto_cazador("1-dormido")
	print("Combate: con Johnny en el salón, a 400, sigue dormido %s (esperado: true)" % c.dormido)
	johnny.position = c.position + Vector2(200 * l, 130)
	print("Combate: se despierta al verle en %.2f s (esperado: menos de 0,1)" % await hasta(func(): return not c.dormido, 1.0))
	# nada le hace daño
	var antes: int = c.vida
	c.recibir_golpe(50, Vector2.RIGHT * 100.0)
	c.prender()
	c.herir(30.0)
	ArmasCreadas.aturdir(c, 3.0)
	c.enfriar(2.0, 3.0)
	var donde: Vector2 = c.position
	await get_tree().create_timer(0.9).timeout
	foto_cazador("2-persigue")
	print("Combate: con un golpe, fuego, ácido, calambre y hielo pierde %d, arde %s, aturdido %s, congelado %s y anda %d (esperado: 0, false, false, false y más de 40)" % [
		antes - c.vida, c.arder_t > 0.0, c.aturdido > 0.0, c.congelado > 0.0, c.position.distance_to(donde)])
	# alcanza a Johnny y le da
	cae.call()
	var tarda := await hasta(func(): return johnny.vida < johnny.stats.vida_max, 6.0)
	foto_cazador("3-hachazo")
	print("Combate: alcanza a Johnny quieto en %.2f s y le quita %d (esperado: que llegue)" % [tarda, johnny.stats.vida_max - johnny.vida])
	# los cepos: pone uno y, al volver a por Johnny, cae
	quitar_y_poner(c, donde + Vector2(200 * l, 165))
	var cepo: Node2D = c.cepos[0]
	c.position = cepo.position + Vector2(110, 0)
	johnny.position = cepo.position + Vector2(-110, 0)
	johnny.invulnerable = 0.0
	await get_tree().physics_frame
	await get_tree().physics_frame
	tarda = await hasta(func(): return c.estado == "cepo", 3.0)
	await get_tree().create_timer(0.3).timeout
	foto_cazador("4-cepo")
	antes = c.vida
	c.recibir_golpe(10, Vector2.LEFT * 100.0)
	var dura := await hasta(func(): return c.estado != "cepo", 4.0)
	print("Combate: cae en su cepo en %.2f s, un golpe de 10 le quita %d y está atrapado %.2f s (esperado: que caiga, 10 y como mucho 2)" % [
		tarda, antes - c.vida, dura + 0.3])
	antes = c.vida
	c.recibir_golpe(10, Vector2.LEFT * 100.0)
	print("Combate: suelto, otro golpe le quita %d (esperado: 0)" % (antes - c.vida))
	# Johnny en un cepo, y cruzándolo con el dash
	c.set_physics_process(false)
	for dash in [false, true]:
		quitar_y_poner(c, donde + Vector2(200 * l, 130))
		cepo = c.cepos[0]
		c.position = donde
		johnny.position = cepo.position + Vector2(-70, 0)
		johnny.velocity = Vector2.ZERO
		johnny.invulnerable = 0.0
		johnny.esquiva_espera = 0.0
		johnny.atrapado = 0.0
		johnny.direccion = "e"
		cae.call()
		await get_tree().create_timer(0.4).timeout
		Input.action_press("derecha")
		await get_tree().physics_frame
		if dash:
			pulsar_accion("esquivar", true)
		await get_tree().create_timer(0.55).timeout
		pulsar_accion("esquivar", false)
		Input.action_release("derecha")
		if not dash:
			foto_cazador("5-johnny-cepo")
		print("Combate: Johnny cruza un cepo %s: atrapado %s, pierde %d, el cepo se cierra %s (esperado: %s)" % ["con el dash" if dash else "andando",
			johnny.atrapado > 0.0, johnny.stats.vida_max - johnny.vida, cepo.cerrado, "false, 0 y false" if dash else "true, más de 0 y true"])
	c.set_physics_process(true)
	# a media vida, invisible
	johnny.atrapado = 0.0
	johnny.position = donde + Vector2(200 * l, 130)
	c.quedar_vulnerable("cepo")
	c.recibir_golpe(5000, Vector2.LEFT)
	await get_tree().create_timer(0.1).timeout
	print("Combate: un golpe enorme lo deja en %d (esperado: %d, la mitad) y en la fase %d (esperado: 2)" % [c.vida, mitad, c.fase])
	await get_tree().create_timer(1.1).timeout
	foto_cazador("6-invisible")
	await get_tree().create_timer(0.8).timeout   # (la niebla, con el rastro que deja al correr)
	foto_cazador("6-niebla")
	var lucen: Array = c.todas_las_lamparas().filter(func(l): return l.corte > 0.0)
	print("Combate: lámparas que valen %d, encendidas %d, linterna %s, oscuridad %.2f, se le ve %.1f, cepos %d (esperado: 8 con la puerta abajo, 1, false, 0.97, 0 y 0)" % [
		c.lamparas.size(), lucen.size(), luz.linterna.visible, Luz.nivel, c.visto, c.cepos.size()])
	antes = c.vida
	c.recibir_golpe(30, Vector2.LEFT * 100.0)
	print("Combate: invisible, un golpe le quita %d (esperado: 0)" % (antes - c.vida))
	# cada lámpara le ciega, se apaga y se enciende otra en otra estancia
	for i in 3:
		var lam: Node2D = c.encendida
		var red := get_world_2d().navigation_map
		var luz_en: Vector2 = mapa.to_local(c.centro_de_luz(lam))
		johnny.position = NavigationServer2D.map_get_closest_point(red, luz_en + Vector2(40, 30))
		johnny.invulnerable = 99.0
		c.position = NavigationServer2D.map_get_closest_point(red, luz_en + Vector2(-60 if i else 60, 150))
		tarda = await hasta(func(): return c.estado == "ciego", 5.0)
		await get_tree().create_timer(0.3).timeout
		foto_cazador("7-ciego-%d" % i)
		antes = c.vida
		c.recibir_golpe(10, Vector2.LEFT)
		dura = await hasta(func(): return c.estado != "ciego", 4.0)
		print("Combate: la lámpara de %s le ciega en %.2f s, se le ve %s, pierde %d, dura %.2f s; luego luce la de %s y la otra %s (esperado: que le ciegue, 10, hasta 2 s y apagada)" % [
			mapa.sitio.apt.salas[lam.zona].nombre, tarda, c.visto > 0.0, antes - c.vida, dura + 0.3, mapa.sitio.apt.salas[c.encendida.zona].nombre, "apagada" if lam.corte == 0.0 else "encendida"])
	# el premio, cerrado sin la llave; al caer, la luz vuelve y suelta la llave
	c.quedar_vulnerable("ciego")
	var caido: Vector2 = c.position
	johnny.position = NavigationServer2D.map_get_closest_point(get_world_2d().navigation_map, caido + Vector2(160, 0))
	c.recibir_golpe(5000, Vector2.LEFT)
	await get_tree().create_timer(1.0).timeout
	foto_cazador("8-muerto")
	print("Combate: cae: estado %s, oscuridad %.2f, linterna %s, lámparas encendidas %d de %d, piso limpio %s, llave en el suelo %s (esperado: muerto, 0.84, true, todas, true y true)" % [
		c.estado, Luz.nivel, luz.linterna.visible, c.todas_las_lamparas().filter(func(l): return l.corte > 0.0).size(), c.todas_las_lamparas().size(),
		mapa.sitio.limpio, mapa.cosas.has_node("LlaveCazador")])
	if mapa.cosas.has_node("LlaveCazador"):
		johnny.position = mapa.cosas.get_node("LlaveCazador").position
	print("Combate: coge la llave en %.2f s (esperado: que la coja)" % await hasta(func(): return mapa.sitio.get("llave_cazador", false), 3.0))
	foto_cazador("9-llave")
	await get_tree().create_timer(0.1).timeout
	get_tree().quit()


# El piso del cazador en la partida (1 ene 2027): cuánto sale, que en su planta no falte nada, que se guarde con la partida y, entrando en él
# con un acompañante, que se cierre, se apunte en el bestiario y se abra al caer. "--cuantas N": plantas de cada (100)
func probar_piso_en_partida() -> void:
	seed(int(Captura.dato("--semilla", "7")))
	for conocido in [false, true]:
		var veces := {0: 0, 2: 0, 3: 0}
		for i in 4000:
			veces[Planta.sortear_cazador(conocido)] += 1
		print("Piso del cazador · %s: en ninguna %d %%, en la 1ª %d %%, en la 2ª %d %% (esperado: %s)" % ["ya conocido" if conocido else "sin conocer",
			roundi(veces[0] / 40.0), roundi(veces[2] / 40.0), roundi(veces[3] / 40.0), "50, 25 y 25" if conocido else "0, 50 y 50"])
	# muchas plantas, con y sin superviviente por rescatar, con cada minijefe
	var mal := {}
	var miradas := 0
	var tele_suya := 0
	Planta.semilla = 0
	for k in int(Captura.dato("--cuantas", "100")):
		for num in Planta.PLANTAS_CAZADOR:
			Planta.piso_cazador = num
			Planta.rescate_planta = num if k % 2 else 0
			var p: Dictionary = Planta.generar(num, "apartamentos", ["portera", "gloton", "gymbro", "bombero"][k % 4])
			miradas += 1
			var suyos := range(p.sitios.size()).filter(func(i): return p.sitios[i].get("apt", {}).get("especial", "") == "cazador")
			var fallos := []
			if suyos.size() != 1:
				fallos.append("hay %d pisos del cazador" % suyos.size())
			else:
				var suyo: Dictionary = p.sitios[suyos[0]]
				if suyo.zombis.size() != 1 or suyo.zombis[0].tipo != "cazador":
					fallos.append("no está él solo")
				if suyo.zombis.any(func(z): return z.get("llave", false)):
					fallos.append("lleva la llave de la jefa")
				if p.superviviente.get("sitio", -1) == suyos[0]:
					fallos.append("el superviviente se esconde con él")
				if p.get("cientifico", {}).get("sitio", -1) == suyos[0]:
					fallos.append("la página está en su piso")
				if suyo.has("tele"):
					tele_suya += 1
			var con_llave := 0
			for s in p.sitios:
				con_llave += s.get("zombis", []).filter(func(z): return z.get("llave", false)).size()
			if con_llave != 1:
				fallos.append("%d llaves de la jefa" % con_llave)
			if p.superviviente.is_empty():
				fallos.append("sin superviviente")
			if p.get("cientifico", {}).is_empty():
				fallos.append("sin página")
			if p.sitios.filter(func(s): return s.has("tele")).size() != 1:
				fallos.append("sin tele")
			for q in fallos:
				mal[q] = mal.get(q, 0) + 1
	print("Piso del cazador · %d plantas con él, las noticias en su tele en %d; lo que está mal: %s (esperado: {})" % [miradas, tele_suya, mal])
	Planta.rescate_planta = 0
	# se guarda con la partida y vuelve igual
	Planta.piso_cazador = 3
	PartidaGuardada.apuntar(self, 2)
	var foto: Dictionary = PartidaGuardada.guardada()
	Planta.piso_cazador = 0
	PartidaGuardada.poner(self, foto)
	var vuelve := Planta.piso_cazador
	foto.erase("cazador")
	PartidaGuardada.poner(self, foto)
	print("Piso del cazador · al continuar, en la %d; con una partida guardada de antes, en la %d (esperado: 3 y 0)" % [vuelve, Planta.piso_cazador])
	# y se entra en él como en los demás, con un acompañante
	Guardado.cambiar(func(g):
		g.bestiario.erase("cazador")
		g.sujetos_nuevos.erase("cazador"))
	Planta.piso_cazador = 2
	guarda_mapas = true   # (como en la partida: al volver, el piso está como se dejó)
	await nueva_planta(2)
	supervivientes.equipo.append(supervivientes.crear(Supervivientes.DATOS.policia, "equipo"))
	var suyo := -1
	for i in planta.sitios.size():
		if planta.sitios[i].get("apt", {}).get("especial", "") == "cazador":
			suyo = i
	await montar(suyo, 0)
	await get_tree().create_timer(1.0).timeout
	var c := el_cazador()
	var amigos := get_tree().get_nodes_in_group("aliados").size()
	print("Piso del cazador · al entrar: la puerta cerrada %s, en el bestiario %s, acompañantes %d (esperado: true, true y 1)" % [cerrada,
		Bestiario.visto(Guardado.cargar(), "cazador"), amigos])
	# media vida y a oscuras, con el acompañante disparando: no le quita nada
	johnny.invulnerable = 999.0
	c.despertar()
	c.quedar_vulnerable("cepo")
	c.recibir_golpe(5000, Vector2.LEFT)
	await get_tree().create_timer(2.0).timeout
	var antes: int = c.vida
	await hasta(func(): return c.vulnerable > 0.0, 4.0)
	print("Piso del cazador · invisible, con el acompañante al lado, pierde %d (esperado: 0)" % [antes - c.vida])
	c.quedar_vulnerable("ciego")
	c.recibir_golpe(5000, Vector2.LEFT)
	await get_tree().create_timer(1.0).timeout
	print("Piso del cazador · al caer: limpio %s, la puerta cerrada %s, oscuridad %.2f (esperado: true, false y 0)" % [planta.sitios[suyo].limpio, cerrada, Luz.evento])
	await montar(0, 0)
	await montar(suyo, 0)
	await get_tree().create_timer(0.5).timeout
	print("Piso del cazador · al volver: cazador %s, la puerta cerrada %s, oscuridad %.2f, su llave %s (esperado: false, false, 0 y que siga ahí)" % [
		el_cazador() != null, cerrada, Luz.evento, mapa.find_child("LlaveCazador", true, false) != null or planta.sitios[suyo].get("llave_cazador", false)])
	PartidaGuardada.borrar()
	get_tree().quit()


# Los dibujos del cazador y de su cepo, con luz (en el pasillo): una foto por estado, con Johnny pillado en otro cepo al lado
func probar_cepos() -> void:
	var c := await ir_al_piso_del_cazador()
	johnny.modo = "quieto"
	var pasillo: Dictionary = mapa.sitio.apt.salas.filter(func(s): return s.nombre == "Pasillo")[0]
	var medio: Vector2 = Vector2(pasillo.c0 + pasillo.ancho / 2.0, pasillo.f0 + pasillo.fondo / 2.0) * mapa.CASILLA
	c.dormido = false
	c.set_physics_process(false)
	johnny.position = medio + Vector2(-60, 20)
	c.position = medio + Vector2(70, 20)
	for par in [["reposo", "n"], ["guardia", "s"], ["guardia", "o"], ["andar", "so"], ["andar", "o"], ["ataque", "o"], ["poner", "s"],
			["atrapado", "s"], ["atrapado", "so"], ["atrapado", "o"], ["atrapado", "no"], ["atrapado", "n"], ["ciego", "s"], ["muerte", "so"]]:
		c.direccion = par[1]
		c.poner_animacion(par[0], true)
		var cepos := []
		for x in ([0, 130] if par[0] == "atrapado" else [65]):
			var cepo: Node2D = c.CEPO.new()
			cepo.position = johnny.position + Vector2(x, 0)
			mapa.add_child(cepo)
			cepo.set_physics_process(false)
			if par[0] == "atrapado":
				cepo.cerrar(c.PIE_ATRAPADO[par[1]] if x else null)
			cepos.append(cepo)
		await get_tree().create_timer(0.9 if par[0] == "muerte" else 0.25).timeout
		print("Cepos: %s_%s en la foto, %s" % [par[0], par[1], c.get_global_transform_with_canvas().origin.round()])
		Captura.foto("captura-cepos-%s-%s.png" % par)
		await get_tree().create_timer(0.05).timeout
		for cepo in cepos:
			cepo.queue_free()
	get_tree().quit()


func quitar_y_poner(c: Node2D, donde: Vector2) -> void:
	c.quitar_cepos()
	c.estado = "andar"
	c.descanso = 0.0
	c.position = donde
	c.poner_cepo()
	c.cepos[0].suelto = true


# El campo de fuerza del cazador (zombi_cazador.gd; como el de los tentáculos): parado en guardia, en su salón, se le ataca con todo. Nada le quita vida
# ni le prende y siempre se enciende el campo; atrapado le duele y no lo lleva, e invisible tampoco se ve
func probar_campo_cazador() -> void:
	var c := await ir_al_piso_del_cazador()
	johnny.modo = "quieto"
	johnny.invencible = true
	johnny.municion_sin_fin = true
	var l := -1.0 if mapa.zona_en(c.position + Vector2(-400, 130)) >= 0 else 1.0
	var sitio_suyo: Vector2 = c.position + Vector2(200 * l, 130)
	c.despertar()
	var angulo := PI if l > 0.0 else 0.0   # (Johnny, del lado de dentro del salón, mirándole)
	var colocar := func(lejos: float) -> void:
		c.estado = "andar"
		c.descanso = 99.0
		c.cepo_t = 99.0
		c.position = sitio_suyo
		johnny.position = sitio_suyo + Vector2(lejos * l, 0)
		johnny.velocity = Vector2.ZERO
		johnny.direccion = "o" if l > 0.0 else "e"
		johnny.get_node("Camara").reset_smoothing()
	if "--seguidas" in OS.get_cmdline_user_args():   # (tres tiros de pistola y tres golpes, en fotos seguidas centradas en él, para un GIF)
		for i in 150:
			if i % 25 == 0:
				colocar.call(150.0 if i < 75 else 52.0)
				johnny.coger("pistola") if i < 75 else johnny.sostener("cuerpo")
			if i % 25 == 8:
				johnny.disparar(angulo) if i < 75 else johnny.golpear(angulo)
			await get_tree().physics_frame
			if i % 2 == 0 and DisplayServer.get_name() != "headless":
				var en: Vector2 = c.get_global_transform_with_canvas().origin
				get_viewport().get_texture().get_image().get_region(Rect2i(Vector2i(en) - Vector2i(110, 130), Vector2i(300, 190))).save_png("res://capturas/captura-campo-seguida-%03d.png" % i)
		get_tree().quit()
		return
	var mal: Array = []
	var ataques: Array = Armas.DATOS.keys().filter(func(id): return Armas.datos(id).tipo == "fuego") + ["golpe", "granada"]
	for id in ataques:
		colocar.call(52.0 if id == "golpe" else 150.0)
		await get_tree().create_timer(0.7).timeout   # (que se apague el de antes)
		var antes: int = c.vida
		if id == "golpe":
			johnny.sostener("cuerpo")
			johnny.golpear(angulo)
		elif id == "granada":
			var boom: Node2D = preload("res://escenas/armas/explosion.tscn").instantiate()
			boom.radio = 90.0
			boom.dano = 0
			boom.dano_zombis = 60
			boom.position = sitio_suyo + Vector2(70 * l, 0)
			mapa.add_child(boom)
		else:
			johnny.coger(id)
			if Armas.familia(id) == "especial":
				echar_fuego(angulo, 0.6)
			else:
				johnny.disparar(angulo)
		var sale := await hasta(func(): return c.campo != null and c.campo.visible and not c.campo.golpes.is_empty() and c.campo.golpes[-1].t > 0.05, 1.5)
		foto_cazador("campo-" + id)
		await get_tree().create_timer(0.5).timeout
		print("Campo del cazador · %s: sale a los %.2f s, pierde %d, arde %s, movido %.0f (esperado: que salga, 0, false y 0)" % [id, sale, antes - c.vida,
			c.arder_t > 0.0, c.position.distance_to(sitio_suyo)])
		if sale < 0.0 or c.vida != antes or c.arder_t > 0.0:
			mal.append(id)
	# atrapado, y luego invisible
	for como in ["atrapado", "invisible"]:
		colocar.call(150.0)
		johnny.coger("pistola")
		if como == "atrapado":
			c.quedar_vulnerable("cepo")
		else:
			c.fase = 2
		await get_tree().create_timer(0.3 if como == "atrapado" else 1.2).timeout
		var antes: int = c.vida
		johnny.disparar(angulo)
		await get_tree().create_timer(0.35).timeout
		foto_cazador("campo-" + como)
		print("Campo del cazador · %s, con la pistola: se ve %s, pierde %d (esperado: false y %s)" % [como, c.campo.visible, antes - c.vida,
			"más de 0" if como == "atrapado" else "0"])
		if c.campo.visible or (c.vida < antes) != (como == "atrapado"):
			mal.append(como)
		c.vulnerable = 0.0
	if not mal.is_empty():
		Captura.fallar("el campo del cazador no va bien con: %s" % ", ".join(mal))
		return
	get_tree().quit()


# El cazador corriendo detrás de Johnny por el salón, sin cepos: fotos seguidas de sus copias (estela_cazador.gd), centradas en él, para un GIF
func probar_estela_cazador() -> void:
	var c := await ir_al_piso_del_cazador()
	var salon: Dictionary = mapa.sitio.apt.salas.filter(func(s): return s.uso == "salon")[0]
	var red := get_world_2d().navigation_map
	var vuelta := []
	for k in [[0.3, 0.55], [0.5, 0.5], [0.8, 0.5], [0.85, 0.85], [0.5, 0.92], [0.2, 0.85], [0.12, 0.6]]:
		vuelta.append(NavigationServer2D.map_get_closest_point(red, Vector2(salon.c0 + k[0] * salon.ancho, salon.f0 + k[1] * salon.fondo) * 32.0))
	johnny.modo = "quieto"
	johnny.position = vuelta[0]
	johnny.get_node("Camara").reset_smoothing()
	c.position = vuelta[6]
	c.despertar()
	var paso := 1
	var mas := 0
	for i in 300:
		await get_tree().physics_frame
		johnny.invulnerable = 9.0
		c.cepo_t = 9.0
		if johnny.position.distance_to(vuelta[paso]) < 8.0:
			paso = (paso + 1) % vuelta.size()
		johnny.position = johnny.position.move_toward(vuelta[paso], 210.0 / 60.0)
		var estela: Node2D = c.get_node("Estela")
		mas = maxi(mas, estela.copias.size())
		if i % 4 == 0 and DisplayServer.get_name() != "headless":
			var foto := get_viewport().get_texture().get_image()
			var en: Vector2 = c.get_global_transform_with_canvas().origin
			foto.get_region(Rect2i(Vector2i(en) - Vector2i(210, 150), Vector2i(420, 260))).save_png("res://capturas/captura-estela-%03d.png" % i)
	print("Estela: %d copias a la vez como mucho; a %d por segundo (esperado: unas 7)" % [mas, roundi(c.velocidad)])
	get_tree().quit()


# Un combate entero jugado: se le lleva a sus cepos y a las lámparas y se le dispara solo cuando se puede. Dice si se gana, lo que
# tarda, cuántas veces cae y cuánta vida quita (--arma pistola|escopeta|mp5, --semilla)
func probar_cazador_bot() -> void:
	seed(int(Captura.dato("--semilla", "7")))
	var c := await ir_al_piso_del_cazador()
	var arma: String = Captura.dato("--arma", "pistola")
	armas_guardadas.assign([])
	llevar_arma(arma)
	johnny.municion[johnny.base(arma).municion] = 900
	lanzables.vaciar()
	bot = BOT.new()
	bot.partida = self
	bot.johnny = johnny
	add_child(bot)
	bot.set_physics_process(false)
	johnny.sostener("fuego")
	var vida0: int = johnny.stats.vida_max
	johnny.vida = VIDA_BOT
	c.despertar()
	var red := get_world_2d().navigation_map
	var salon: Dictionary = mapa.sitio.apt.salas.filter(func(s): return s.uso == "salon")[0]
	# la vuelta que da por el salón mientras no hay cepos
	var vuelta := []
	for k in [[0.25, 0.5], [0.5, 0.45], [0.8, 0.5], [0.8, 0.85], [0.5, 0.9], [0.25, 0.85]]:
		vuelta.append(NavigationServer2D.map_get_closest_point(red, Vector2(salon.c0 + k[0] * salon.ancho, salon.f0 + k[1] * salon.fondo) * 32.0))
	var paso := 0
	var t := 0.0
	var veces := {"cepo": 0, "ciego": 0}
	var media := -1.0
	var golpes := 0
	var antes_vida: int = johnny.vida
	var estado := ""
	while t < 240.0 and is_instance_valid(c) and c.estado != "muerto":
		await get_tree().physics_frame
		if get_tree().paused:   # (una ventana del juego lo ha parado: decir cuál)
			var abiertas := get_tree().root.find_children("*", "Control", true, false).filter(func(n): return n.is_visible_in_tree() and (n is Button or n is Label) and str(n.text) != "")
			print("  EN PAUSA a los %.0f s, con Johnny en %s: %s" % [t, johnny.position.round(), abiertas.map(func(n): return str(n.get_path()).right(60) + "=" + str(n.text).left(40))])
			break
		var delta := get_physics_process_delta_time()
		t += delta
		if johnny.vida < antes_vida:
			golpes += 1
		antes_vida = johnny.vida
		if c.estado != estado:
			estado = c.estado
			if veces.has(estado):
				veces[estado] += 1
		if c.fase == 2 and media < 0.0:
			media = t
		# (si se alarga, dónde está cada uno: para ver quién se ha quedado parado)
		if t > 90.0 and fmod(t, 30.0) < delta:
			print("  a los %.0f s: cazador %s en %s (%s, descanso %.1f), Johnny en %s (%s), lámpara %s en %s, distancia a la luz %.0f, se ven %s" % [t, c.estado,
				c.position.round(), mapa.zona_en(c.position), c.descanso, johnny.position.round(), mapa.zona_en(johnny.position), c.encendida.name if c.encendida else "-",
				mapa.to_local(c.centro_de_luz(c.encendida)).round() if c.encendida else "-", c.global_position.distance_to(c.centro_de_luz(c.encendida)) if c.encendida else 0.0, c.se_ve(johnny)])
		var suyo: Vector2 = c.position
		var mio: Vector2 = johnny.position
		johnny.modo = "asistido" if c.vulnerable > 0.0 else "quieto"
		var meta := mio
		if c.vulnerable > 0.0:
			if mio.distance_to(suyo) < 90.0:
				meta = mio + (mio - suyo).normalized() * 60.0
		elif c.fase == 2:
			if c.encendida:   # se pone al otro lado de la luz
				var centro: Vector2 = mapa.to_local(c.centro_de_luz(c.encendida))
				meta = centro + (centro - suyo).normalized() * (70.0 if mapa.zona_en(suyo) == c.encendida.zona else 20.0)
		else:
			var abiertos: Array = c.cepos.filter(func(x): return is_instance_valid(x) and not x.cerrado and x.suelto)
			abiertos.sort_custom(func(a, b): return a.position.distance_to(mio) < b.position.distance_to(mio))
			if not abiertos.is_empty() and abiertos[0].position.distance_to(mio) < abiertos[0].position.distance_to(suyo) + 40.0:
				var p: Vector2 = abiertos[0].position
				meta = p + (p - suyo).normalized() * 90.0
			else:
				if mio.distance_to(vuelta[paso]) < 50.0:
					paso = (paso + 1) % vuelta.size()
				meta = vuelta[paso]
		meta = NavigationServer2D.map_get_closest_point(red, meta)
		bot.meta = mapa.to_global(meta)
		var v: Vector2 = bot.hacia_meta(johnny.global_position)
		bot.mover(v)
		# salta los cepos, y se escapa si lo tiene encima
		var salta: bool = c.vulnerable <= 0.0 and mio.distance_to(suyo) < 62.0
		for x in c.cepos:
			if is_instance_valid(x) and not x.cerrado and mio.distance_to(x.position) < 48.0 and v.dot((x.position - mio).normalized()) > 0.6:
				salta = true
		if salta and johnny.esquiva_espera <= 0.0 and v != Vector2.ZERO:
			pulsar_accion("esquivar", true)
		else:
			pulsar_accion("esquivar", false)
	bot.soltar()
	print("Combate jugado (%s, semilla %s): %s en %.0f s (media vida a los %.0f); cae %d veces en cepos y se ciega %d; da %d golpes y quita %d de vida (la de Johnny: %d)" % [
		arma, Captura.dato("--semilla", "7"), "gana" if not is_instance_valid(c) or c.estado == "muerto" else "NO GANA, le quedan %d" % c.vida,
		t, media, veces.cepo, veces.ciego, golpes, VIDA_BOT - johnny.vida, vida0])
	get_tree().quit()
