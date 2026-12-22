# El panel del modo dev (F10: nucleo/modo_dev.gd, donde está lo que hace cada botón). Con el juego parado: a la izquierda,
# las pestañas (Viajar, Dios, Inventario); a la derecha, sus botones por apartados, que se deslizan si no caben. Va con el
# ratón o el dedo, el teclado (flechas e Intro) o el mando. F10, Esc o B lo cierran
extends CanvasLayer

const PESTANAS := ["Viajar", "Dios", "Inventario"]
const COLUMNAS := 3

var dev: ModoDev
var partida: Node
var fondo: ColorRect
var pestanas := {}          # nombre → su botón
var hoja: VBoxContainer     # los apartados de la pestaña elegida
var rollo: ScrollContainer
var rejilla: GridContainer  # el apartado en el que se ponen los botones
var pie: Label
var botones: Array = []     # los de la hoja, en orden (para dejar la marca donde estaba al repintar)
var vista := {}             # la planta que se está mirando en Viajar (ModoDev.mirar)
# (static: se acuerdan de una vez para otra)
static var elegida := "Viajar"
static var calidad := 0
static var dar := true


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS   # funciona con el juego en pausa


func abrir() -> void:
	quitar()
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
	for nombre in PESTANAS:
		var b := Button.new()
		b.text = nombre
		b.custom_minimum_size = Vector2(120, 40)
		b.pressed.connect(func():
			elegida = nombre
			pintar(false))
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
		"Dios": pintar_dios()
		"Inventario": pintar_inventario()
	pie.text = aviso if aviso != "" else "Al usar algo, esta partida deja de guardarse  ·  F10, Esc o B: cerrar"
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
		if s.tipo in ["armas", "expo"]:   # (a esos, con F9)
			continue
		var nombre: String = {"pasillo": "Pasillo", "viviendas": "Trasteros"}.get(s.tipo, Planta.nombre_de_sitio(s))
		if s.tipo == "jefe":
			nombre = "Jefe: " + partida.panel_pruebas.JEFES.get(vista.planta.jefe, vista.planta.jefe)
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
			boton("Jefe: " + partida.panel_pruebas.JEFES.get(jefe, jefe), pedir.bind({"jefe": jefe}))
	apartado("Que toquen otras salas en las plantas")
	boton("Cambiarlas al azar", func():
		dev.otro_sorteo()
		vista = dev.mirar(vista.edificio, vista.num)
		if is_same(vista.planta, partida.planta):
			pintar(true, "Cambiadas en las demás plantas: en la que estás todo sigue igual")
		else:
			pintar(true, "Salas cambiadas: arriba tienes las nuevas"))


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


func pintar_dios() -> void:
	var j: Node2D = partida.johnny
	apartado("Se quedan puestos hasta que los quites")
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
	boton("Matar a todos", func():
		cerrar()
		dev.matar_todos())


func pintar_inventario() -> void:
	var j: Node2D = partida.johnny
	apartado("Qué hacen los botones")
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


func _unhandled_input(evento: InputEvent) -> void:
	if fondo == null:
		return
	if evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausa") \
			or (evento is InputEventKey and evento.pressed and not evento.echo and evento.keycode == KEY_F10):
		get_viewport().set_input_as_handled()
		cerrar()
