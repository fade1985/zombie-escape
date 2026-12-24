# Lo que se ve por encima: vida, esquivas, barra del zafarrancho, nota del ritmo, jefe, carteles, menú y el panel de F1
extends CanvasLayer

const LETRA: Font = preload("res://assets/fuentes/jersey-25.ttf")
const TINTA := Color("#0e0b16")
var arena: Node2D
var lienzo: Control
var menu: PanelContainer
var panel: Control
var _titulo := ""
var _sub := ""
var _cartel_t := 0.0
var _rango_t := 0.0
var _susto := 0.0
var _barra_t := 0.0
var _vida_vista := 100.0
var _musica := true


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	lienzo = Control.new()
	lienzo.set_anchors_preset(Control.PRESET_FULL_RECT)
	lienzo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lienzo.draw.connect(_pintar)
	add_child(lienzo)
	_hacer_menu()
	panel = preload("res://scripts/panel.gd").new()
	add_child(panel)
	panel.hide()


func cartel(titulo: String, sub: String) -> void:
	_titulo = titulo
	_sub = sub
	_cartel_t = 2.2


func salta_rango() -> void:
	_rango_t = 0.35


func salta_barra() -> void:
	_barra_t = 1.4


func susto() -> void:
	_susto = 1.0


# ---------------------------------------------------------------- menú

func _hacer_menu() -> void:
	menu = PanelContainer.new()
	menu.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	menu.grow_horizontal = Control.GROW_DIRECTION_BOTH
	menu.grow_vertical = Control.GROW_DIRECTION_BOTH
	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color(TINTA, 0.93)
	fondo.border_color = Color("#ffd23f")
	fondo.set_border_width_all(3)
	fondo.set_content_margin_all(22)
	menu.add_theme_stylebox_override("panel", fondo)
	var tema := Theme.new()
	tema.default_font = LETRA
	tema.default_font_size = 22
	menu.theme = tema
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	menu.add_child(v)
	var titulo := Label.new()
	titulo.text = "PRUEBA DE COMBATE"
	titulo.add_theme_font_size_override("font_size", 44)
	titulo.add_theme_color_override("font_color", Color("#ffd23f"))
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(titulo)
	var rejilla := GridContainer.new()
	rejilla.columns = 3
	rejilla.add_theme_constant_override("h_separation", 26)
	for fila in [["", "Teclado y ratón", "Mando"], ["Moverse", "WASD", "Stick izquierdo"], ["Atacar (mantener: cargado)", "Clic izquierdo", "X o RT"],
			["Parry (avisos amarillos)", "Clic derecho o E", "RB o B"], ["Esquivar (avisos rojos)", "Espacio o Mayús", "A o LB"],
			["Zafarrancho (barra llena)", "Q o F", "Y o LT"], ["Cambiar de arma", "1 2 3 o rueda", "Cruceta"], ["Ajustar los números", "F1", ""]]:
		for i in 3:
			var l := Label.new()
			l.text = fila[i]
			l.add_theme_font_size_override("font_size", 20)
			l.add_theme_color_override("font_color", Color("#9aa3b8") if i == 0 or fila[0] == "" else Color.WHITE)
			rejilla.add_child(l)
	v.add_child(rejilla)
	for b in [["Seguir", _seguir], ["Entrenamiento (empieza por aquí)", func(): _elegir("entrenar")], ["Pelear", func(): _elegir("jugar")],
			["Música: sí / no", _cambiar_musica], ["Salir", func(): get_tree().quit()]]:
		var boton := Button.new()
		boton.text = b[0]
		boton.pressed.connect(b[1])
		v.add_child(boton)
		if b[0] == "Seguir":
			boton.name = "Seguir"
	add_child(menu)
	_abrir()


func _abrir() -> void:
	var seguir: Button = menu.find_child("Seguir", true, false)
	seguir.visible = arena.modo != "titulo"
	menu.show()
	for b in menu.find_children("*", "Button", true, false):
		if b.visible:
			b.grab_focus()
			break


func _seguir() -> void:
	menu.hide()
	get_tree().paused = false


func _elegir(que: String) -> void:
	menu.hide()
	arena.call(que)


func _cambiar_musica() -> void:
	_musica = not _musica
	Sonido.musica_si(_musica)


func _unhandled_input(ev: InputEvent) -> void:
	if ev.is_action_pressed("panel"):
		panel.visible = not panel.visible
		if not panel.visible:
			Ajustes.guardar()
	elif ev.is_action_pressed("pausa") and arena.modo != "titulo":
		if panel.visible:
			panel.hide()
			Ajustes.guardar()
		elif menu.visible:
			_seguir()
		else:
			get_tree().paused = true
			_abrir()


func _process(_delta: float) -> void:
	var real: float = Tiempo.real
	_cartel_t = maxf(_cartel_t - real, 0.0)
	_rango_t = maxf(_rango_t - real, 0.0)
	_barra_t = maxf(_barra_t - real, 0.0)
	_susto = maxf(_susto - real * 2.0, 0.0)
	_vida_vista = lerpf(_vida_vista, arena.jugador.vida, 1.0 - exp(-real * 14.0))
	lienzo.queue_redraw()


# ---------------------------------------------------------------- dibujo

func _letras(pos: Vector2, que: String, tam: int, color: Color, centrado := false) -> void:
	if centrado:
		pos.x -= LETRA.get_string_size(que, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x * 0.5
	lienzo.draw_string_outline(LETRA, pos, que, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 8, Color(TINTA, color.a))
	lienzo.draw_string(LETRA, pos, que, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, color)


func _barra(r: Rect2, k: float, color: Color, k2 := 0.0, color2 := Color.WHITE) -> void:
	lienzo.draw_rect(r.grow(4), TINTA)
	lienzo.draw_rect(r, Color("#2a2536"))
	if k2 > 0.0:
		lienzo.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(k2, 0, 1), r.size.y)), color2)
	lienzo.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(k, 0, 1), r.size.y)), color)
	lienzo.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(k, 0, 1), 4)), color.lightened(0.35))


func _pintar() -> void:
	var tam := lienzo.size
	var j: Jugador = arena.jugador
	# el marco rojo al recibir, el morado de la cámara lenta
	for m in [[_susto, Color("#ff2a2a")], [(1.0 - Tiempo.mundo) * 0.7 * (1.0 - arena.oscuro), Color("#7a4dff")], [0.35 if j.vida < 26.0 and arena.modo == "jugando" else 0.0, Color("#ff2a2a")]]:
		if m[0] > 0.01:
			for i in 8:
				lienzo.draw_rect(Rect2(Vector2(i, i) * 9.0, tam - Vector2(i, i) * 18.0), Color(m[1], m[0] * 0.42 * (1.0 - i / 8.0)), false, 9.0)
	if arena.modo == "titulo":
		return
	# vida, con lo recuperable en naranja
	_barra(Rect2(24, 24, 260, 20), _vida_vista / 100.0, Color("#e8434a"), (j.vida + j.naranja) / 100.0, Color("#ff9d3b"))
	# zafarrancho
	var lleno: bool = j.energia >= 100.0
	var azul := Color("#4fc3ff") if not lleno or fmod(arena._t, 0.3) < 0.15 else Color("#d5fbff")
	_barra(Rect2(24, 54, 200, 10), j.energia / 100.0, azul)
	if lleno:
		_letras(Vector2(234, 68), ("Q" if not j.con_mando else "Y") + ("  ¡ZAFARRANCHO LISTO!" if _barra_t > 0.0 else ""), 24, Color("#7df5ff"))
	# esquivas
	for i in 2:
		var k := clampf(j.cargas - i, 0.0, 1.0)
		var c := Vector2(34 + i * 26, 86)
		lienzo.draw_colored_polygon(_rombo(c, 12.0), TINTA)
		lienzo.draw_colored_polygon(_rombo(c, 8.0 * maxf(k, 0.1)), Color("#c3a8ff") if k >= 1.0 else Color("#5a4c80"))
	_letras(Vector2(84, 94), j.w.nombre, 22, j.w.color)
	# ritmo
	var rg: Array = arena.RANGOS[arena.rango]
	if arena.rango > 0:
		var salto := 1.0 + _rango_t * 1.6
		_letras(Vector2(tam.x - 70, 92), rg[1], int(84 * salto), rg[2], true)
		_letras(Vector2(tam.x - 70, 118), arena.LEMAS[arena.rango], 20, rg[2], true)
		var desde: float = rg[0]
		var hasta: float = arena.RANGOS[arena.rango + 1][0] if arena.rango + 1 < arena.RANGOS.size() else 100.0
		_barra(Rect2(tam.x - 120, 130, 100, 6), (arena.ritmo - desde) / (hasta - desde), rg[2])
	if arena.aciertos > 2:
		_letras(Vector2(tam.x - 70, 168), "%d golpes" % arena.aciertos, 24, Color.WHITE, true)
	# jefe
	for e in arena.enemigos:
		if e.d.get("jefe", false):
			var r := Rect2(tam.x * 0.5 - 230, tam.y - 46, 460, 16)
			_letras(Vector2(tam.x * 0.5, tam.y - 56), "EL ANTIDISTURBIOS", 24, Color.WHITE, true)
			_barra(r, e.vida / e.vida_max, Color("#e8434a"))
			lienzo.draw_rect(Rect2(r.get_center().x - 2, r.position.y, 4, r.size.y), TINTA)
			_barra(Rect2(tam.x * 0.5 - 150, tam.y - 20, 300, 6), e.postura / e.d.postura, Color("#ffd23f"))
	if arena.modo == "jugando":
		_letras(Vector2(tam.x * 0.5, 34), "Oleada %d  ·  quedan %d" % [arena.oleada, arena.enemigos.size() + arena.cola.size()], 22, Color("#c9cfdd"), true)
	elif arena.modo == "entreno" and arena.leccion < arena.LECCIONES.size():
		var l: Dictionary = arena.LECCIONES[arena.leccion]
		lienzo.draw_rect(Rect2(tam.x * 0.5 - 370, tam.y - 124, 740, 96), Color(TINTA, 0.85))
		_letras(Vector2(tam.x * 0.5, tam.y - 88), "%s   %d / %d" % [l.titulo, arena.hechas, l.veces], 32, Color("#ffd23f"), true)
		_letras(Vector2(tam.x * 0.5, tam.y - 48), l.texto, 22, Color.WHITE, true)
	elif arena.modo == "derrota":
		lienzo.draw_rect(Rect2(Vector2.ZERO, tam), Color(TINTA, clampf(j.t * 0.6, 0.0, 0.7)))
		_letras(tam * 0.5 - Vector2(0, 40), "SE ACABÓ EL TURNO", 60, Color("#ff5a4e"), true)
		_letras(tam * 0.5 + Vector2(0, 6), "Oleada %d · %d zombis · %d parrys · %d esquivas perfectas · %d remates" % [arena.oleada, arena.muertos,
			arena.cuentas.get("parry", 0), arena.cuentas.get("perfecta", 0), arena.cuentas.get("remate", 0)], 24, Color.WHITE, true)
		_letras(tam * 0.5 + Vector2(0, 50), "R o ATACAR para repetir", 26, Color("#ffd23f"), true)
	if _cartel_t > 0.0:
		var a := minf(_cartel_t * 2.0, 1.0)
		var entra := pow(maxf(_cartel_t - 1.9, 0.0) / 0.3, 2.0)
		_letras(Vector2(tam.x * (0.5 - entra), tam.y * 0.3), _titulo, 72, Color(Color("#ffd23f"), a), true)
		_letras(Vector2(tam.x * (0.5 + entra), tam.y * 0.3 + 36), _sub, 26, Color(1, 1, 1, a), true)


func _rombo(c: Vector2, r: float) -> PackedVector2Array:
	return PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)])
