# El panel del modo dev (F10: nucleo/modo_dev.gd, donde está lo que hace cada botón). El único que hay desde el 23 dic: antes,
# la sala de pruebas (sala_armas.gd) tenía el suyo. Con el juego parado: a la izquierda, el botón que lleva a la sala de
# pruebas (o vuelve de ella) y las pestañas; a la derecha, los botones por apartados, que se deslizan si no caben:
#   Viajar     a cualquier sitio, a la exposición y al Reto del día de prueba
#   Johnny     trucos (invencible, un golpe mata...), skin e inventario: dar y quitar cosas
#   Enemigos   sacar jefes (atajo en la sala: Mayús + 1 a 0), «a media vida» (ya enfadado) y «quieto» (ataca y avisa, sin
#              moverse), y zombis (atajo: 1 a 0), cuántos de golpe y borrarlos. Solo en la sala de pruebas
#   Pruebas    lo de la sala (la diana, el combate nuevo, las líneas de ayuda), los avisos de los jefes, la penumbra, efectos
#              secundarios, un objeto, piezas al baúl, Colecciones y un científico muerto
# Lo que saca algo o lleva a otro sitio cierra el panel. Va con el ratón o el dedo, el teclado (flechas e Intro) o el mando.
# F10, L3 + R3, Esc o B lo cierran
extends CanvasLayer

const PESTANAS := ["Viajar", "Johnny", "Enemigos", "Pruebas"]
const COLUMNAS := 3
const JEFES := {"portera": "Portera", "antidisturbios": "Antidisturbios", "cocinero": "Cocinero", "modista": "Modista",
	"mascota": "Mascota", "gerente": "Gerente", "gloton": "Glotón", "gymbro": "Gymbro", "bombero": "Jefe de bomberos",
	"cientifico_jefe": "Científico jefe", "directora": "Directora de RR. HH.", "informatico": "Informático", "presentador": "Presentador", "becario": "Becario",
	"sujeto_1": "Sujeto 1", "guardia": "Jefe de seguridad"}
const ZOMBIS := {"normal": "Normal", "lento": "Lento", "rapido": "Rápido", "explosivo": "Explosivo",
	"tentaculos": "Tentáculos", "venenoso": "Venenoso", "vigilante": "Vigilante", "dependienta": "Dependienta",
	"vecina": "Vecina", "unas": "La de las uñas",
	"durmiente_policia": "Sleeper policía", "durmiente_militar": "Sleeper militar",   # (los de uniforme de los apartamentos)
	"gigante": "Sleeper grande", "engendro": "Engendro",   # (sin atajo: de la 11 en adelante; estos dos, de la Sala de especímenes de Torre Velaria)
	"durmiente_cientifico": "Sleeper científico",   # (y este, también de la torre)
	"durmiente_sujeto": "Sleeper sujeto de pruebas",   # (y este)
	"durmiente_secretaria": "Sleeper secretaria",   # (y esta)
	"durmiente_directivo": "Sleeper directivo",   # (y este)
	"durmiente_forense": "Sleeper forense", "nomuerto": "Nomuerto",   # (y estos dos, de la morgue)
	"durmiente_fuego": "Sleeper de fuego",   # (y este, del laboratorio)
	"durmiente_elite": "Élite electrocutada",   # (y este, de la Sala de servidores)
	"masa": "Masa de mutágeno",   # (y esta, de la Zona de residuos)
	"rata": "Rata topo", "reina": "Reina rata topo"}   # (y estas dos, del animalario)
const CUANTOS := [1, 3, 5, 10]
# Los botones del Reto del día (pestaña «Viajar»): lo que no vale con cada condición (Garaje.CONDICIONES)
const RETOS := {"cuerpo": "sin cuerpo a cuerpo", "distancia": "sin distancia", "especial": "sin especiales",
	"lanzables": "sin lanzables", "curas": "sin curas"}
# Los atajos de la sala de pruebas (también con el panel cerrado): 1 a 8, los zombis; Mayús + 1 a 0, los jefes (en
# el orden de JEFES y ZOMBIS)
const NUMEROS := [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_0]
const AYUDAS := {"alcance": "Alcance del arma", "apuntado": "A quién apunta", "trayectoria": "Por dónde irá la bala",
	"circulos": "Círculos de acierto", "balas": "Camino de las balas"}

var dev: ModoDev
var partida: Node
var fondo: ColorRect
var boton_sala: Button      # «A la sala» o «Volver»
var pestanas := {}          # nombre → su botón
var hoja: VBoxContainer     # los apartados de la pestaña elegida
var rollo: ScrollContainer
var rejilla: GridContainer  # el apartado en el que se ponen los botones
var pie: Label
var botones: Array = []     # los de la hoja, en orden (para dejar la marca donde estaba al repintar)
var vista := {}             # la planta que se está mirando en Viajar (ModoDev.mirar)
# (static: se acuerdan de una vez para otra)
static var elegida := "Viajar"
static var ultima := {false: "Viajar", true: "Enemigos"}   # la pestaña en la que se dejó: fuera y dentro de la sala de pruebas
static var media_vida := false   # las opciones de sacar jefes y zombis
static var quieto := false
static var cuantos := 1
static var calidad := 0
static var dar := true


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS   # funciona con el juego en pausa


func abierto() -> bool:
	return fondo != null


func abrir() -> void:
	quitar()
	elegida = ultima[dev.en_sala()]
	vista = dev.mirar(partida.edificio, partida.planta.num)
	fondo = ColorRect.new()
	fondo.color = Color(0.04, 0.03, 0.06, 0.72)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.theme = Tema.crear()
	add_child(fondo)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.add_child(centro)
	var marco := PanelContainer.new()
	centro.add_child(marco)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 8)
	marco.add_child(columna)
	var titulo := Label.new()
	titulo.theme_type_variation = "Titulo"
	titulo.text = "Modo dev"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(titulo)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 14)
	columna.add_child(fila)
	var lado := VBoxContainer.new()
	lado.add_theme_constant_override("separation", 6)
	fila.add_child(lado)
	var sala := Button.new()
	sala.text = "Volver" if partida.en_pruebas() else "A la sala"
	sala.tooltip_text = "Volver adonde estabas" if partida.en_pruebas() else "Ir a la sala de pruebas"
	sala.custom_minimum_size = Vector2(120, 40)
	sala.add_theme_color_override("font_color", Tema.VERDE)
	sala.pressed.connect(cerrar_y.bind(partida.pruebas))
	lado.add_child(sala)
	boton_sala = sala
	lado.add_child(HSeparator.new())
	for nombre in PESTANAS:
		var b := Button.new()
		b.text = nombre
		b.custom_minimum_size = Vector2(120, 40)
		b.pressed.connect(elegir.bind(nombre))
		lado.add_child(b)
		pestanas[nombre] = b
	rollo = ScrollContainer.new()
	rollo.custom_minimum_size = Vector2(700, 420)
	rollo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rollo.follow_focus = true
	fila.add_child(rollo)
	hoja = VBoxContainer.new()
	hoja.add_theme_constant_override("separation", 6)
	rollo.add_child(hoja)
	pie = Label.new()
	pie.theme_type_variation = "Sub"
	pie.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(pie)
	pintar(false)
	pestanas[elegida].grab_focus()


func elegir(nombre: String) -> void:
	elegida = nombre
	ultima[dev.en_sala()] = nombre
	pintar(false)


# Pinta la pestaña elegida. Con "seguir", deja la marca y lo deslizado como estaban (tras pulsar un botón de la hoja)
func pintar(seguir := true, aviso := "") -> void:
	var marca := botones.find(get_viewport().gui_get_focus_owner()) if seguir else -1
	var bajado := rollo.scroll_vertical if seguir else 0
	for n in pestanas:
		for c in ["font_color", "font_hover_color", "font_focus_color"]:
			pestanas[n].add_theme_color_override(c, Tema.AMARILLO if n == elegida else Color("#e6dec8"))
	for hijo in hoja.get_children():
		hoja.remove_child(hijo)
		hijo.queue_free()
	botones.clear()
	match elegida:
		"Viajar": pintar_viajar()
		"Johnny": pintar_johnny()
		"Enemigos": pintar_enemigos()
		"Pruebas": pintar_pruebas()
	var que_pasa := "Al usar algo, esta partida deja de guardarse  ·  F10, Esc o B: cerrar"
	if dev.activo:
		que_pasa = "Partida de prueba: no se guarda  ·  F10, Esc o B: cerrar"
	elif dev.en_sala():
		que_pasa = "Aquí no se toca tu partida (si viajas o te das dinero, deja de guardarse)  ·  F10, Esc o B: cerrar"
	pie.text = aviso if aviso != "" else que_pasa
	if marca >= 0 and not botones.is_empty():
		botones[mini(marca, botones.size() - 1)].grab_focus()
	await get_tree().process_frame   # (hasta que se coloca lo nuevo no se puede deslizar)
	if is_instance_valid(rollo):
		rollo.scroll_vertical = bajado


func pintar_viajar() -> void:
	if Garaje.activo:
		apartado("Desde el garaje del Reto del día no se puede viajar")
		return
	apartado("Edificio")
	for id in Edificios.LISTA:
		boton(Edificios.LISTA[id].nombre, mirar.bind(id, vista.num), id == vista.edificio)
	apartado("Planta")
	for num in range(1, Planta.PLANTAS + 1):
		boton(nombre_de_planta(num), mirar.bind(vista.edificio, num), num == vista.num)
	apartado("Lo que hay ahora en esta planta")
	for i in vista.planta.sitios.size():
		var s: Dictionary = vista.planta.sitios[i]
		if s.tipo in ["armas", "expo"]:   # (la sala, con su botón de la izquierda; la exposición, abajo)
			continue
		var nombre: String = {"pasillo": "Pasillo", "viviendas": "Trasteros"}.get(s.tipo, Planta.nombre_de_sitio(s))
		if s.tipo == "jefe":
			nombre = "Jefe: " + JEFES.get(vista.planta.jefe, vista.planta.jefe)
		boton(nombre, ir.bind(i), is_same(vista.planta, partida.planta) and i == partida.aqui)
	# lo que no ha tocado en esa planta: se monta de nuevo con ello (en la última no hay más que el jefe final: en la de antes)
	var se_monta := "monta la planta de nuevo"
	if vista.num == Planta.PLANTAS:
		se_monta = "te lleva a: %s, montada de nuevo" % nombre_de_planta(Planta.PLANTAS - 1)
	if vista.edificio != "apartamentos":
		apartado("Las demás salas (%s)" % se_monta)
		var tipos := Tienda.de_edificio(vista.edificio) + (["joyeria"] if vista.edificio == "centro" else [])
		for t in tipos:
			if dev.sitio_de(vista.planta, {"tienda": t}) < 0:
				boton(Tienda.TIPOS[t].nombre, pedir.bind({"tienda": t}))
	apartado("Los demás jefes (%s)" % se_monta)
	for jefe in Edificios.LISTA[vista.edificio].minijefes:
		if partida.ZOMBIS.has(jefe) and jefe != vista.planta.jefe:
			boton("Jefe: " + JEFES.get(jefe, jefe), pedir.bind({"jefe": jefe}))
	apartado("Que toquen otras salas en las plantas")
	boton("Cambiarlas al azar", func():
		dev.otro_sorteo()
		vista = dev.mirar(vista.edificio, vista.num)
		if is_same(vista.planta, partida.planta):
			pintar(true, "Cambiadas en las demás plantas: en la que estás todo sigue igual")
		else:
			pintar(true, "Salas cambiadas: arriba tienes las nuevas"))
	apartado("Para probar")
	boton("Exposición", cerrar_y.bind(partida.ir_a_expo), partida.aqui == partida.planta.expo)
	if not partida.planta.get("superviviente", {}).is_empty():
		boton("Superviviente", cerrar_y.bind(func():
			dev.activar()
			partida.supervivientes.probar_aqui()))
	boton("Piso del cazador", ir_de_prueba.bind(partida.ir_al_cazador))
	# las salas de la torre con su rescate por hacer (arriba, en las demás salas, salen sin él)
	apartado("Rescates de Torre Velaria")
	boton("Informático (servidores)", ir_de_prueba.bind(partida.ir_a_sala_de_torre.bind("servidores")))
	boton("Limpiadora (residuos)", ir_de_prueba.bind(partida.ir_a_sala_de_torre.bind("vertedero")))
	boton("Secretaria: su escondite", ir_de_prueba.bind(partida.ir_con_la_secretaria))
	# el Reto del día (el garaje) del edificio en el que se está, con cada condición; la de hoy, marcada. Es de prueba: deja
	# esta partida (la guardada sigue, al principio de la planta) y no cuenta (garaje.gd, empezar_prueba)
	apartado("Reto del día de prueba (deja esta partida; no gasta el de hoy)")
	var hoy := Garaje.condicion_de(Garaje.hoy())
	for cond in Garaje.CONDICIONES:
		boton("Reto: " + RETOS[cond] + (" (hoy)" if cond == hoy else ""), cerrar_y.bind(ir_al_reto.bind(cond)))


func ir_de_prueba(accion: Callable) -> void:
	cerrar()
	dev.activar()
	accion.call()


# El reto de prueba: el garaje de este edificio con esa condición, sin alerta, como desde «Elige edificio»
func ir_al_reto(cond: String) -> void:
	Alerta.nivel = 0
	Garaje.empezar_prueba(cond)
	partida.get_tree().paused = false
	Captura.ir_a_la_partida()


func nombre_de_planta(num: int) -> String:
	if vista.edificio == "torre":
		return Planta.nombre_torre_es(num)
	return "Azotea" if num == Planta.PLANTAS else Planta.nombre_planta_es(num)


func mirar(edificio: String, num: int) -> void:
	vista = dev.mirar(edificio, num)
	pintar()


func ir(sitio: int) -> void:
	cerrar()
	dev.viajar(vista, sitio)


func pedir(que: Dictionary) -> void:
	vista = dev.mirar(vista.edificio, mini(vista.num, Planta.PLANTAS - 1), que)
	var sitio := dev.sitio_de(vista.planta, que)
	if sitio < 0:
		pintar(true, "Esa sala no ha cabido en la planta: prueba en otra")
		return
	ir(sitio)


func pintar_johnny() -> void:
	var j: Node2D = partida.johnny
	apartado("Trucos: se quedan puestos hasta que los quites")
	interruptor("Invencible", j.invencible, dev.poner_invencible)
	interruptor("Munición sin fin", j.municion_sin_fin, dev.poner_sin_fin)
	interruptor("Un golpe mata", j.golpe_letal, dev.poner_letal)
	interruptor("Atravesar paredes", dev.mascara >= 0, dev.poner_atravesar)
	interruptor("Correr más", j.rapidez_dev > 1.0, dev.poner_correr)
	interruptor("Puertas abiertas", dev.puertas, dev.poner_puertas)
	apartado("Ahora mismo")
	boton("Curar del todo", func():
		dev.curar()
		pintar(true, "Curado"))
	boton("Siguiente skin", func():
		dev.tocar()
		j.vestir(Skins.siguiente(j.skin))
		pintar(true, "Skin: " + Skins.nombre(j.skin)))
	apartado("Inventario: qué hacen los botones de abajo")
	boton("Modo: DAR" if dar else "Modo: QUITAR", func():
		dar = not dar
		pintar(), true)
	boton("Calidad: " + Armas.calidad_nombre(calidad), func():
		calidad = (calidad + 1) % Armas.CALIDADES.size()
		pintar(), true)
	interruptor("Llave", partida.planta.tiene_llave, dev.llave)
	boton("Vaciarlo todo", func():
		dev.vaciar()
		pintar(true, "Solo queda la fregona"))
	apartado("Armas")
	for id in Armas.DATOS:
		boton(Objetos.nombre(id), func(): pintar(true, dev.arma(id, calidad, dar)),
			id in j.huecos.values() or id in partida.armas_guardadas)
	apartado("Lanzables")
	for id in Lanzables.DATOS:
		var n: int = partida.lanzables.total(id)
		boton(con_cuenta(Lanzables.uno(id), n), func(): pintar(true, dev.lanzable(id, calidad, dar)), n > 0)
	apartado("Munición")
	de_objetos(Armas.MUNICION.keys())
	apartado("Curas y materiales")
	de_objetos(Objetos.USABLES.keys() + Objetos.PIEZAS.keys())
	apartado("Comida")
	de_objetos(Objetos.COMIDAS)
	apartado("Dólares: $%d  ·  Mutágeno: %d" % [partida.cartera(), partida.mutageno_total()])
	for n in [100, 1000]:
		boton("%s$%d" % ["+" if dar else "-", n], func():
			dev.dinero(n if dar else -n)
			pintar())
	for n in [10, 100]:
		boton("%s%d mutágeno" % ["+" if dar else "-", n], func():
			dev.mutageno(n if dar else -n)
			pintar())
	boton("Dólares a 0", func():
		dev.dinero(0)
		pintar())
	boton("Mutágeno a 0", func():
		dev.mutageno(0)
		pintar())


# Lo que solo vale en la sala de pruebas: fuera, el botón que lleva a ella. Devuelve si se está allí
func solo_en_sala() -> bool:
	if dev.en_sala():
		return true
	apartado("Esto es de la sala de pruebas")
	boton("Ir a la sala de pruebas", cerrar_y.bind(dev.ir_a_sala))
	return false


func pintar_enemigos() -> void:
	apartado("Los que hay aquí")
	boton("Matar a todos", func():
		cerrar()
		dev.matar_todos())
	if not dev.en_sala():
		solo_en_sala()
		return
	boton("Borrar todos", func():
		dev.borrar_zombis()
		pintar(true, "Zombis borrados"))
	apartado("Sacar un jefe, lejos de Johnny (atajo: Mayús + el número)")
	interruptor("A media vida", media_vida, func(si): media_vida = si)
	interruptor("Quieto", quieto, func(si): quieto = si)
	for i in JEFES.size():
		var tipo: String = JEFES.keys()[i]
		boton(con_atajo(i, NUMEROS.size(), JEFES[tipo]), sacar_jefe.bind(tipo))
	apartado("Sacar zombis (atajo: el número)")
	boton("Cuántos: %d" % cuantos, func():
		cuantos = CUANTOS[(CUANTOS.find(cuantos) + 1) % CUANTOS.size()]
		pintar(), true)
	for i in ZOMBIS.size():
		var tipo: String = ZOMBIS.keys()[i]
		boton(con_atajo(i, NUMEROS.size(), ZOMBIS[tipo]), sacar_zombis.bind(tipo))


# «3 · Cocinero»; los que no tienen tecla, solo el nombre
func con_atajo(i: int, teclas: int, nombre: String) -> String:
	return "%d · %s" % [(i + 1) % 10, nombre] if i < teclas else nombre


func pintar_pruebas() -> void:
	if solo_en_sala():
		var la_sala := dev.sala()
		apartado("Cosas de la sala")
		interruptor("Diana", SalaArmas.con_diana, func(si):
			SalaArmas.con_diana = si
			if si:
				la_sala.poner_diana()
			else:
				la_sala.quitar_diana())
		interruptor("Combate nuevo", SalaArmas.combate_nuevo, la_sala.con_combate)
		if SalaArmas.combate_nuevo:
			pintar_combate()
		apartado("Líneas de ayuda y panel de daño")
		interruptor("Esconder todo (-)", SalaArmas.escondido, func(si): SalaArmas.escondido = si)
		for k in AYUDAS:
			interruptor(AYUDAS[k], SalaArmas.ayudas[k], func(si): SalaArmas.ayudas[k] = si)
		interruptor("Panel de daño", SalaArmas.con_panel, func(si): SalaArmas.con_panel = si)
	apartado("En cualquier sitio")
	interruptor("Avisos de los jefes", not Aviso.apagados, func(si):
		dev.tocar()
		Aviso.apagados = not si)
	interruptor("Penumbra", not Luz.apagada, func(si):
		dev.tocar()
		Luz.apagada = not si)
	apartado("Aquí y ahora")
	var j: Node2D = partida.johnny
	boton("Soltar un objeto", cerrar_y.bind(func():
		dev.tocar()
		partida.soltar_objeto(Objetos.al_azar(partida.edificio, ""), j.position + Vector2(0, 50))))
	boton("Científico muerto", cerrar_y.bind(func():
		dev.tocar()
		partida.probar_cientifico()))
	apartado("Cambia a Johnny para toda la partida: deja de guardarse")
	boton("Efectos secundarios", cerrar_y.bind(func():
		dev.activar()
		partida.abrir_mutacion()))
	var de_verdad := dev.en_sala() and not dev.activo
	apartado("Van a tu guardado DE VERDAD" if de_verdad else "Van al guardado de prueba")
	boton("Piezas al baúl", func():
		dev.tocar()
		partida.dar_objetos()
		pintar(true, "Al baúl de la sala de mantenimiento"))
	boton("Colecciones completas", func():
		dev.tocar()
		Bestiario.todo_visto()
		pintar(true, "Colecciones: todo encontrado y visto"))


# Los números del combate nuevo (combate_nuevo.gd): una fila por ajuste, con menos y más. Se notan en el siguiente golpe
func pintar_combate() -> void:
	CombateNuevo.cargar()
	apartado("Ajustes del combate nuevo (en amarillo, los que has cambiado; se quedan guardados)")
	for a in CombateNuevo.AJUSTES:
		var valor: float = CombateNuevo.valores[a[0]]
		boton("−", func():
			CombateNuevo.ajustar_uno(a, -1)
			pintar())
		var l := Label.new()
		l.text = "%s: %s" % [a[1], String.num(valor, 2)]
		l.custom_minimum_size = Vector2(222, 36)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", 14)
		if not is_equal_approx(valor, a[2]):
			l.add_theme_color_override("font_color", Tema.AMARILLO)
		rejilla.add_child(l)
		boton("+", func():
			CombateNuevo.ajustar_uno(a, 1)
			pintar())
	boton("Todo como al principio", func():
		CombateNuevo.de_serie()
		pintar(true, "Ajustes del combate como al principio"))
	boton("Copiar los números", func():
		DisplayServer.clipboard_set(CombateNuevo.en_texto())
		pintar(true, "Copiados: pégalos donde quieras"))


func sacar_jefe(tipo: String) -> void:
	cerrar()
	var jefe: Node2D = partida.meter_zombi(tipo, partida.mapa.punto_libre(partida.johnny.position, 300.0))
	if tipo == "guardia":
		# El jefe de seguridad (zombi_guardia.gd) no es un minijefe (ni media vida ni quieto): hace la ronda de punta a
		# punta de la sala y, al ver a Johnny, ruge y llama a sus guardias, como en el pasillo (partida.poner_guardia)
		var sitio: Dictionary = partida.planta.sitios[partida.aqui]
		jefe.puntas = [Vector2(Planta.MURO + 70, sitio.alto / 2.0), Vector2(sitio.ancho - Planta.MURO - 70, sitio.alto / 2.0)]
		jefe.rugido.connect(partida._al_rugir)
		return
	if media_vida and jefe.has_method("romper_escudo"):
		jefe.romper_escudo()   # (el antidisturbios no se enfada a media vida: sale ya sin escudo, en su fase 2)
	elif media_vida:
		jefe.vida = floori(jefe.vida_max * jefe.enfado)   # (al siguiente paso se enfada, con su grito)
		if jefe.has_signal("vida_cambiada"):
			jefe.vida_cambiada.emit(jefe.vida, jefe.vida_max)
	jefe.quieto = quieto


func sacar_zombis(tipo: String) -> void:
	cerrar()
	for i in cuantos:
		partida.meter_zombi(tipo, partida.mapa.punto_libre(partida.johnny.position, 300.0))


func de_objetos(ids: Array) -> void:
	for id in ids:
		var n := dev.cuantos(id)
		boton(con_cuenta(Objetos.nombre(id), n), func(): pintar(true, dev.objeto(id, dar)), n > 0)


func con_cuenta(texto: String, n: int) -> String:
	return "%s (%d)" % [texto, n] if n > 0 else texto


# Un apartado nuevo de la hoja: su título y la rejilla de sus botones
func apartado(titulo: String) -> void:
	var l := Label.new()
	l.theme_type_variation = "Sub"
	l.text = titulo
	hoja.add_child(l)
	rejilla = GridContainer.new()
	rejilla.columns = COLUMNAS
	rejilla.add_theme_constant_override("h_separation", 6)
	rejilla.add_theme_constant_override("v_separation", 6)
	hoja.add_child(rejilla)


func boton(texto: String, accion: Callable, marcado := false) -> Button:
	var b := Button.new()
	b.text = texto
	b.tooltip_text = texto
	b.clip_text = true
	b.custom_minimum_size = Vector2(222, 36)
	b.add_theme_font_size_override("font_size", 14)
	if marcado:
		for c in ["font_color", "font_hover_color", "font_focus_color"]:
			b.add_theme_color_override(c, Tema.AMARILLO)
	b.pressed.connect(func():
		Sonido.tocar("cambiar")
		accion.call())
	rejilla.add_child(b)
	botones.append(b)
	return b


func interruptor(texto: String, encendido: bool, cambiar: Callable) -> void:
	var b := boton("%s: %s" % [texto, "SÍ" if encendido else "NO"], func():
		cambiar.call(not encendido)
		pintar())
	for c in ["font_color", "font_hover_color", "font_focus_color"]:
		b.add_theme_color_override(c, Tema.VERDE if encendido else Tema.GRIS)


func cerrar_y(accion: Callable) -> void:
	cerrar()
	accion.call()


func cerrar() -> void:
	if fondo == null:
		return
	quitar()
	get_tree().paused = false


func quitar() -> void:
	if fondo:
		fondo.queue_free()
		fondo = null
	pestanas.clear()
	botones.clear()


# Un atajo de la sala de pruebas (partida.gd lo pasa aquí): si la tecla es de un zombi o de un jefe, lo saca (con
# las opciones del panel) y dice que sí
func atajo(evento: InputEventKey) -> bool:
	var n := NUMEROS.find(evento.keycode)
	if evento.shift_pressed and n >= 0 and n < JEFES.size():
		sacar_jefe(JEFES.keys()[n])
	elif not evento.shift_pressed and n >= 0 and n < ZOMBIS.size():
		sacar_zombis(ZOMBIS.keys()[n])
	else:
		return false
	return true


func _unhandled_input(evento: InputEvent) -> void:
	if fondo == null:
		return
	if dev.en_sala() and evento is InputEventKey and evento.pressed and not evento.echo and atajo(evento):
		get_viewport().set_input_as_handled()
		return
	if evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausa") or ModoDev.lo_pide(evento):
		get_viewport().set_input_as_handled()
		cerrar()
