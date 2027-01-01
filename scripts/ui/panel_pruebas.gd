# El panel de la sala de pruebas (sala_armas.gd): con la P, allí dentro, se para el juego y sale esta ventana. A la
# izquierda, las pestañas; a la derecha, sus botones:
#   Jefes     uno por jefe (atajo en la sala: Mayús + 1 a 0), y dos casillas: «a media vida» (sale ya enfadado) y «quieto» (ataca y avisa, pero no se
#             mueve de su sitio: para mirar sus avisos)
#   Zombis    uno por tipo (atajo en la sala: 1 a 8), cuántos sacar de golpe y «borrar todos»
#   Ayudas    cada una se enciende y se apaga: las líneas de la sala, el panel de daño, los avisos de los jefes en el
#             suelo (aviso.gd) y la penumbra
#   Johnny    invencible, munición sin fin, la diana y la siguiente skin
#   Ir a      la exposición, la azotea, el superviviente, la habitación de cada minijefe del edificio y el Reto del día
#             (el garaje) con cada condición, de prueba
#   Varios    mutaciones, un objeto, piezas al baúl de verdad, Colecciones completas y un científico muerto
# Lo que saca algo o lleva a otro sitio cierra el panel. Va con el ratón o el dedo, con el teclado (flechas e Intro) o
# con el mando. P, Esc o B lo cierran.
extends CanvasLayer

const PESTANAS := ["Sleepwalkers", "Sleepers", "Ayudas", "Johnny", "Ir a", "Varios"]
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
# Los botones del Reto del día (pestaña «Ir a»): lo que no vale con cada condición (Garaje.CONDICIONES)
const RETOS := {"cuerpo": "sin cuerpo a cuerpo", "distancia": "sin distancia", "especial": "sin especiales",
	"lanzables": "sin lanzables", "curas": "sin curas"}
# Los atajos de la sala de pruebas (también con el panel cerrado): 1 a 8, los zombis; Mayús + 1 a 0, los jefes (en
# el orden de JEFES y ZOMBIS)
const NUMEROS := [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_0]
const AYUDAS := {"alcance": "Alcance del arma", "apuntado": "A quién apunta", "trayectoria": "Por dónde irá la bala",
	"circulos": "Círculos de acierto", "balas": "Camino de las balas"}

var partida: Node
var fondo: ColorRect
var pestanas := {}             # nombre → su botón
var hoja: GridContainer        # los botones de la pestaña elegida
var pie: Label
var elegida := "Sleepwalkers"
# Las opciones de sacar (static: se acuerdan de una vez para otra)
static var media_vida := false
static var quieto := false
static var cuantos := 1


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS   # funciona con el juego en pausa


func abierto() -> bool:
	return fondo != null


func abrir(p: Node) -> void:
	partida = p
	quitar()
	fondo = ColorRect.new()
	fondo.color = Color(0.04, 0.03, 0.06, 0.72)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.theme = Tema.crear()
	add_child(fondo)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.add_child(centro)
	var panel := PanelContainer.new()
	centro.add_child(panel)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 10)
	panel.add_child(columna)
	var titulo := Label.new()
	titulo.theme_type_variation = "Titulo"
	titulo.text = "Panel de pruebas"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(titulo)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 18)
	columna.add_child(fila)
	var lado := VBoxContainer.new()
	lado.add_theme_constant_override("separation", 6)
	fila.add_child(lado)
	for nombre in PESTANAS:
		var b := Button.new()
		b.text = nombre
		b.custom_minimum_size = Vector2(120, 40)
		b.pressed.connect(elegir.bind(nombre))
		lado.add_child(b)
		pestanas[nombre] = b
	hoja = GridContainer.new()
	hoja.columns = 3
	hoja.custom_minimum_size = Vector2(570, 310)
	hoja.add_theme_constant_override("h_separation", 8)
	hoja.add_theme_constant_override("v_separation", 8)
	fila.add_child(hoja)
	pie = Label.new()
	pie.theme_type_variation = "Sub"
	pie.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(pie)
	elegir(elegida)
	pestanas[elegida].grab_focus()


# Una pestaña: se pintan sus botones
func elegir(nombre: String) -> void:
	elegida = nombre
	for n in pestanas:
		pestanas[n].add_theme_color_override("font_color", Tema.AMARILLO if n == nombre else Color("#e6dec8"))
	for hijo in hoja.get_children():
		hoja.remove_child(hijo)
		hijo.queue_free()
	pie.text = "P, Esc o B: cerrar"
	var la_sala := sala()
	match nombre:
		"Sleepwalkers":
			for i in JEFES.size():
				var tipo: String = JEFES.keys()[i]
				boton("%d · %s" % [(i + 1) % 10, JEFES[tipo]], sacar_jefe.bind(tipo))
			interruptor("A media vida", media_vida, func(si): media_vida = si)
			interruptor("Quieto", quieto, func(si): quieto = si)
			pie.text = "Atajo en la sala: Mayús + el número. Salen lejos de Johnny  ·  " + pie.text
		"Sleepers":
			for i in ZOMBIS.size():
				var tipo: String = ZOMBIS.keys()[i]
				boton("%d · %s" % [i + 1, ZOMBIS[tipo]], sacar_zombis.bind(tipo))
			boton("Cuántos: %d" % cuantos, func():
				cuantos = CUANTOS[(CUANTOS.find(cuantos) + 1) % CUANTOS.size()]
				elegir("Sleepers")
				hoja.get_child(ZOMBIS.size()).grab_focus())
			boton("Borrar todos", borrar_zombis)
		"Ayudas":
			for k in AYUDAS:
				interruptor(AYUDAS[k], SalaArmas.ayudas[k], func(si): SalaArmas.ayudas[k] = si)
			interruptor("Panel de daño", SalaArmas.con_panel, func(si): SalaArmas.con_panel = si)
			interruptor("Esconder todo (-)", SalaArmas.escondido, func(si): SalaArmas.escondido = si)
			interruptor("Avisos de los jefes", not Aviso.apagados, func(si): Aviso.apagados = not si)
			interruptor("Penumbra", not Luz.apagada, func(si): Luz.apagada = not si)
		"Johnny":
			interruptor("Invencible", partida.johnny.invencible, func(si): partida.johnny.invencible = si)
			interruptor("Munición sin fin", SalaArmas.sin_fin, func(si):
				SalaArmas.sin_fin = si
				if la_sala:
					la_sala.con_sin_fin(si))
			interruptor("Diana", SalaArmas.con_diana, func(si):
				SalaArmas.con_diana = si
				if la_sala and si:
					la_sala.poner_diana()
				elif la_sala:
					la_sala.quitar_diana())
			boton("Siguiente skin", func():
				partida.johnny.vestir(Skins.siguiente(partida.johnny.skin))
				partida.decir("Skin: " + Skins.nombre(partida.johnny.skin)))
			pie.text = "Al salir, Johnny vuelve a llevar lo que llevaba (la skin no se guarda)  ·  P, Esc o B: cerrar"
		"Ir a":
			boton("Exposición", cerrar_y.bind(func(): partida.montar(partida.planta.expo, 0)))
			if partida.ed.get("azotea", false):
				boton("Azotea", cerrar_y.bind(partida.ir_a_azotea))
			if not partida.planta.get("superviviente", {}).is_empty():
				boton("Superviviente (H)", cerrar_y.bind(partida.supervivientes.probar_aqui))
			# la sala de verdad de cada minijefe: los de este edificio y, detrás, los de los otros (al ir, la partida se
			# cambia a ese edificio y deja de guardarse: partida.ir_al_jefe)
			for otro in Edificios.LISTA:
				for tipo in Edificios.LISTA[otro].get("minijefes", []):
					if not partida.ZOMBIS.has(tipo) or (otro == partida.edificio) != (tipo in partida.orden_jefes):
						continue
					var fuera := "" if otro == partida.edificio else "  (%s)" % Edificios.LISTA[otro].nombre
					boton("Sala: " + JEFES.get(tipo, tipo) + fuera, cerrar_y.bind(partida.ir_al_jefe.bind(tipo)))
			boton("Piso del cazador (Apartamentos)", cerrar_y.bind(partida.ir_al_cazador))
			boton("Animalario (Torre Velaria)", cerrar_y.bind(partida.ir_al_animalario))
			boton("Invernadero (Torre Velaria)", cerrar_y.bind(partida.ir_a_sala_de_torre.bind("invernadero")))
			boton("Morgue (Torre Velaria)", cerrar_y.bind(partida.ir_a_sala_de_torre.bind("morgue")))
			boton("Dormitorios de ensayo (Torre Velaria)", cerrar_y.bind(partida.ir_a_sala_de_torre.bind("dormitorios")))
			boton("Quirófano (Torre Velaria)", cerrar_y.bind(partida.ir_a_sala_de_torre.bind("quirofano")))
			boton("Sala de servidores (Torre Velaria)", cerrar_y.bind(partida.ir_a_sala_de_torre.bind("servidores")))
			boton("Zona de residuos (Torre Velaria)", cerrar_y.bind(partida.ir_a_sala_de_torre.bind("vertedero")))
			boton("Recursos Humanos (Torre Velaria)", cerrar_y.bind(partida.ir_a_sala_de_torre.bind("rrhh")))
			boton("La secretaria: su siguiente escondite (Torre Velaria)", cerrar_y.bind(partida.ir_con_la_secretaria))
			# el Reto del día (el garaje) de este edificio, con cada condición; la de hoy, marcada. Es de prueba: deja
			# esta partida (la guardada sigue, al principio de la planta) y no cuenta (garaje.gd, empezar_prueba)
			var hoy := Garaje.condicion_de(Garaje.hoy())
			for cond in Garaje.CONDICIONES:
				boton("Reto: " + RETOS[cond] + (" (hoy)" if cond == hoy else ""), cerrar_y.bind(ir_al_reto.bind(cond)))
			pie.text = "F9 vuelve de la exposición. «Reto»: el garaje de prueba (no gasta el de hoy ni guarda nada)  ·  P: cerrar"
		"Varios":
			boton("Efectos secundarios", cerrar_y.bind(partida.abrir_mutacion))
			boton("Soltar un objeto", cerrar_y.bind(func():
				partida.soltar_objeto(Objetos.al_azar(partida.edificio, ""), partida.johnny.position + Vector2(0, 50))))
			boton("Piezas al baúl", partida.dar_objetos)
			boton("Colecciones completas", func():
				Bestiario.todo_visto()
				partida.decir("Colecciones: todo encontrado y visto"))
			boton("Científico muerto", cerrar_y.bind(partida.probar_cientifico))
			pie.text = "«Piezas al baúl» va al baúl de verdad (el de la sala de mantenimiento)  ·  P: cerrar"


func boton(texto: String, accion: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(184, 40)
	b.pressed.connect(func():
		Sonido.tocar("cambiar")
		accion.call())
	hoja.add_child(b)
	return b


# Un botón que se enciende y se apaga: «Nombre: SÍ» en verde o «Nombre: NO» en gris
func interruptor(texto: String, encendido: bool, cambiar: Callable) -> void:
	var b := boton("", func(): pass)
	var pintar := func(si: bool):
		b.text = "%s: %s" % [texto, "SÍ" if si else "NO"]
		for c in ["font_color", "font_hover_color", "font_focus_color"]:
			b.add_theme_color_override(c, Tema.VERDE if si else Tema.GRIS)
	b.set_meta("si", encendido)
	pintar.call(encendido)
	b.pressed.connect(func():
		var si: bool = not b.get_meta("si")
		b.set_meta("si", si)
		cambiar.call(si)
		pintar.call(si))


# La sala de pruebas montada (o null)
func sala() -> SalaArmas:
	for n in partida.mapa.get_children():
		if n is SalaArmas:
			return n
	return null


func cerrar_y(accion: Callable) -> void:
	cerrar()
	accion.call()


# El reto de prueba: el garaje de este edificio con esa condición, sin alerta, como desde «Elige edificio»
func ir_al_reto(cond: String) -> void:
	Alerta.nivel = 0
	Garaje.empezar_prueba(cond)
	partida.get_tree().paused = false
	Captura.ir_a_la_partida()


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


# Fuera todos los zombis y jefes (menos la diana), sin que cuenten como muertos
func borrar_zombis() -> void:
	var s := sala()
	for z in get_tree().get_nodes_in_group("zombis"):
		if s == null or z != s.diana:
			z.queue_free()
	partida.get_node("Pantalla/Jefa").hide()
	partida.decir("Zombis borrados")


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
	if evento is InputEventKey and evento.pressed and not evento.echo and atajo(evento):
		get_viewport().set_input_as_handled()
		return
	if evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausa") \
			or (evento is InputEventKey and evento.pressed and not evento.echo and evento.keycode == KEY_P):
		get_viewport().set_input_as_handled()
		cerrar()
