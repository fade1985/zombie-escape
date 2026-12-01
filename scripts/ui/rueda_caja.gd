# La rueda de combinación de la cámara acorazada de la joyería (1 dic, el dueño; la usa joyeria.gd). Sale grande en la
# pantalla cuando Johnny se arrima a la puerta blindada por el lado de la tienda, y el juego no se para: los zombis siguen
# moviéndose y Johnny no dispara mientras está con ella.
#   - Girar: izquierda y derecha (las teclas de andar, las flechas o el stick del mando). Un toque la mueve un número; si
#     se mantiene, gira cada vez más deprisa. En el móvil (y con el ratón), arrastrando el dedo alrededor de la rueda.
#     Suena un tic en cada número. "Derecha" es girarla como las agujas del reloj (el número de debajo de la marca baja).
#   - El número bueno: solo engancha si se llega girando hacia el lado que toca (el primero a la derecha, el segundo a la
#     izquierda y el tercero a la derecha; la flecha de al lado lo dice). Entonces suena un clic grave y la rueda tiembla, y
#     desde ahí hay "margen" segundos para pulsar usar (o esquivar: el botón A del mando, el espacio) o tocar la rueda.
#   - Pulsar en otro número, girando hacia el otro lado o tarde: golpe seco (fallo).
#   - Salir: arriba, abajo o atacar (con el ratón, si el clic no es en la rueda).
# Lo que pasa al acertar o fallar (las lucecitas, las oportunidades, la alarma, abrir) lo decide joyeria.gd con las señales.
# Se dibuja con el aro y el dial de GPT (assets/ui/rueda-aro.png y rueda-dial.png, tools/rueda_caja_gpt.py) si están; si
# no, con código. El número de debajo de la marca sale además en la ventanita de arriba.
# Prueba: -- --captura --edificio centro --rueda (prueba_sitios.gd)
class_name RuedaCaja
extends Control

signal acierto
signal fallo
signal salir

const NUMEROS := 100           # del 0 al 99, como la de verdad
const RADIO := 118.0           # el aro, en unidades de la pantalla
const RADIO_DIAL := 96.0       # el dial que gira, dentro del aro
const PASO_SOLO := 0.22        # cuánto hay que mantener la tecla para que gire sola (antes, un número por toque)
const VELOCIDAD := [7.0, 30.0] # números por segundo al empezar a girar sola y al rato
const ACELERA := 1.3           # segundos hasta la velocidad más alta
const TEMBLOR_BUENO := 0.22    # lo que tiembla al pasar por el número bueno...
const TEMBLOR_FALLO := 0.35    # ...y al fallar (más fuerte)
const ARO := "res://assets/ui/rueda-aro.png"
const DIAL := "res://assets/ui/rueda-dial.png"
const ACERO := Color("#8a9099")
const ACERO_CLARO := Color("#c3c8cf")
const RANURA := Color("#141518")

var activa := false
var pos := 0.0                 # dónde está la rueda: el número de debajo de la marca, con decimales mientras gira
var objetivo := 0              # el número bueno de ahora
var sentido := -1              # hacia dónde hay que girar para él, en números: -1 a la derecha, +1 a la izquierda
var margen := 0.8              # segundos para pulsar tras el clic
var fijados := 0               # las lucecitas encendidas
var fallos := 0                # las oportunidades gastadas
var ventana_t := 0.0           # lo que queda para pulsar a tiempo (0: no está enganchado)
var temblor_t := 0.0
var temblor_fuerza := 2.0
var destello_t := 0.0          # el destello verde (acierto) o rojo (fallo) de la ventanita
var destello := Tema.VERDE
var sujetado := 0.0            # cuánto lleva mantenida la tecla de girar
var esperar_suelte := false    # llegó con izquierda o derecha pulsada: no gira hasta soltarla
var dedo := -1                 # el dedo que la arrastra (-2: el ratón; -1: ninguno)
var angulo_ant := 0.0
var arrastre := 0.0            # lo que se ha arrastrado con ese dedo (en radianes): poco es un toque, que fija
var calma := 0.0               # lo que queda sin hacer caso a las teclas: al salir y tras una pausa (la tecla o el clic con que
                               # se cierra el tutorial no tiene que contar como un fallo)
var paso_ant := -10            # el último fotograma en que ha corrido (si se salta alguno, el juego ha estado parado)
var a_la_izquierda := false    # en qué lado de la pantalla sale: el contrario al de Johnny, para no taparlo (ni a la puerta)
var aro: Texture2D = null
var dial: Texture2D = null


func _init() -> void:
	name = "RuedaCaja"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	if ResourceLoader.exists(ARO) and ResourceLoader.exists(DIAL):
		aro = load(ARO)
		dial = load(DIAL)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR   # (el dial girado, suave: con nearest se ve dentado)


# Sale: "fijados" y "fallos", los que ya lleva (se guardan en la partida: al volver se sigue desde ahí)
func abrir(desde: float, bueno: int, hacia: int, segundos: float, n_fijados: int, n_fallos: int) -> void:
	activa = true
	visible = true
	pos = desde
	objetivo = bueno
	sentido = hacia
	margen = segundos
	fijados = n_fijados
	fallos = n_fallos
	ventana_t = 0.0
	sujetado = 0.0
	dedo = -1
	esperar_suelte = absf(Input.get_axis("izquierda", "derecha")) > 0.2
	Tactil.tapa = tocar
	queue_redraw()


func cerrar() -> void:
	activa = false
	visible = false
	dedo = -1
	if Tactil.tapa == Callable(self, "tocar"):
		Tactil.tapa = Callable()


# Tras un acierto: el número siguiente
func siguiente(bueno: int, hacia: int) -> void:
	objetivo = bueno
	sentido = hacia
	ventana_t = 0.0


func numero() -> int:
	return wrapi(roundi(pos), 0, NUMEROS)


func centro() -> Vector2:
	return Vector2(size.x * (0.28 if a_la_izquierda else 0.72), size.y * 0.44)


func _process(delta: float) -> void:
	if not activa:
		return
	if Engine.get_process_frames() != paso_ant + 1:
		calma = 0.2
	paso_ant = Engine.get_process_frames()
	calma = maxf(0.0, calma - delta)
	ventana_t = maxf(0.0, ventana_t - delta)
	temblor_t = maxf(0.0, temblor_t - delta)
	destello_t = maxf(0.0, destello_t - delta)
	# girar con las teclas o el stick
	var eje := Input.get_axis("izquierda", "derecha")
	if esperar_suelte or calma > 0.0:
		if absf(eje) < 0.2:
			esperar_suelte = false
		eje = 0.0
	if absf(eje) >= 0.2 and dedo == -1:
		var hacia := -1 if eje > 0.0 else 1   # (a la derecha, como las agujas del reloj: el número baja)
		if sujetado == 0.0:
			mover(roundf(pos) + hacia - pos)   # el toque: un número justo
		sujetado += delta
		if sujetado > PASO_SOLO:
			var v := lerpf(VELOCIDAD[0], VELOCIDAD[1], clampf((sujetado - PASO_SOLO) / ACELERA, 0.0, 1.0))
			mover(hacia * v * absf(eje) * delta)
	else:
		sujetado = 0.0
		if dedo == -1:
			pos = move_toward(pos, roundf(pos), 12.0 * delta)   # suelta: se queda en el número (sin cruzar ninguno)
	if calma > 0.0:
		pass
	elif Input.is_action_just_pressed("usar") or Input.is_action_just_pressed("esquivar"):
		fijar()
	elif Input.is_action_just_pressed("arriba") or Input.is_action_just_pressed("abajo") \
			or (Input.is_action_just_pressed("atacar") and dedo != -2 and not raton_encima()):
		salir.emit()
	queue_redraw()


# Gira "d" números (negativo: a la derecha). Por cada número que cruza, el tic y, si es el bueno y se llega por el lado que
# toca, el clic: desde ahí, "margen" segundos para pulsar
func mover(d: float) -> void:
	var antes := roundi(pos)
	pos += d
	var ahora := roundi(pos)
	var paso := signi(ahora - antes)
	var n := antes
	while n != ahora:
		n += paso
		Sonido.tocar("rueda_tic")
		if wrapi(n, 0, NUMEROS) == objetivo and paso == sentido:
			ventana_t = margen
			temblor_t = TEMBLOR_BUENO
			temblor_fuerza = 2.0
			Sonido.tocar("rueda_clic")
		else:
			ventana_t = 0.0
	if pos < -0.5 or pos >= NUMEROS - 0.5:
		pos = fposmod(pos + 0.5, NUMEROS) - 0.5   # (de 99 a 0 sin saltos)


func fijar() -> void:
	if numero() == objetivo and ventana_t > 0.0:
		ventana_t = 0.0
		destello = Tema.VERDE
		destello_t = 0.4
		fijados += 1
		Sonido.tocar("compra")
		acierto.emit()
	else:
		ventana_t = 0.0
		temblor_t = TEMBLOR_FALLO
		temblor_fuerza = 5.0
		destello = Tema.ROJO
		destello_t = 0.5
		fallos += 1
		Sonido.tocar("rueda_fallo")
		fallo.emit()


# ── El dedo y el ratón ──

# Los toques de la pantalla: Tactil se los pasa antes de mirar sus botones y joysticks (Tactil.tapa). Devuelve si son
# de la rueda
func tocar(evento: InputEvent) -> bool:
	if not activa or not is_visible_in_tree():
		return false
	if evento is InputEventScreenTouch:
		var p: Vector2 = make_input_local(evento).position
		if evento.pressed:
			if dedo == -1 and p.distance_to(centro()) <= RADIO + 14.0:
				empezar(evento.index, p)
				return true
			return false
		if evento.index == dedo:
			soltar()
			return true
	elif evento is InputEventScreenDrag and evento.index == dedo:
		arrastrar(make_input_local(evento).position)
		return true
	return false


func _input(evento: InputEvent) -> void:
	if not activa or evento.device == InputEvent.DEVICE_ID_EMULATION:
		return   # (el ratón que hace el dedo: ya lo lleva tocar)
	if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		var p: Vector2 = make_input_local(evento).position
		if evento.pressed and dedo == -1 and p.distance_to(centro()) <= RADIO + 14.0:
			empezar(-2, p)
			get_viewport().set_input_as_handled()
		elif not evento.pressed and dedo == -2:
			soltar()
			get_viewport().set_input_as_handled()
	elif evento is InputEventMouseMotion and dedo == -2:
		arrastrar(make_input_local(evento).position)


func raton_encima() -> bool:
	return get_local_mouse_position().distance_to(centro()) <= RADIO + 14.0


func empezar(quien: int, p: Vector2) -> void:
	dedo = quien
	angulo_ant = (p - centro()).angle()
	arrastre = 0.0


# Girar con el dedo: lo que gira alrededor del centro, la rueda también (a favor de las agujas del reloj, a la derecha)
func arrastrar(p: Vector2) -> void:
	if p.distance_to(centro()) < 14.0:
		return   # (justo en el centro el ángulo baila)
	var a := (p - centro()).angle()
	var da := wrapf(a - angulo_ant, -PI, PI)
	angulo_ant = a
	arrastre += absf(da)
	mover(-da * NUMEROS / TAU)


func soltar() -> void:
	dedo = -1
	if arrastre < 0.12:
		fijar()   # (un toque sin arrastrar)


# ── El dibujo ──

func _draw() -> void:
	if not activa:
		return
	var c := centro()
	if temblor_t > 0.0:
		c += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * temblor_fuerza
	draw_circle(c + Vector2(0, 7), RADIO + 4.0, Color(0, 0, 0, 0.45))   # su sombra
	var giro := -pos * TAU / NUMEROS
	if aro and dial:
		draw_texture_rect(aro, Rect2(c - Vector2(RADIO, RADIO), Vector2(RADIO, RADIO) * 2.0), false)
		draw_set_transform(c, giro)
		draw_texture_rect(dial, Rect2(-Vector2(RADIO, RADIO), Vector2(RADIO, RADIO) * 2.0), false)   # (del tamaño del aro: el mismo centro)
		draw_set_transform(Vector2.ZERO)
	else:
		dibujar_a_mano(c, giro)
	dibujar_marcas(c)


# Sin el dibujo de GPT: el aro de acero con su marca, la ranura y el dial con sus cien rayitas, los números de diez en diez y
# el pomo
func dibujar_a_mano(c: Vector2, giro: float) -> void:
	draw_circle(c, RADIO, Color("#4d5158"))
	draw_circle(c, RADIO - 5.0, ACERO)
	draw_arc(c, RADIO - 9.0, PI * 1.1, PI * 1.6, 24, Color(1, 1, 1, 0.25), 3.0)   # el brillo de arriba a la izquierda
	draw_circle(c, RADIO_DIAL + 4.0, RANURA)
	draw_circle(c, RADIO_DIAL, ACERO_CLARO)
	draw_circle(c, RADIO_DIAL - 30.0, Color("#a9aeb6"))
	var letra := Tema.FUENTE
	for k in NUMEROS:
		var a := giro + k * TAU / NUMEROS - PI / 2.0
		var dir := Vector2.from_angle(a)
		var largo := 11.0 if k % 5 == 0 else 6.0
		draw_line(c + dir * (RADIO_DIAL - 3.0 - largo), c + dir * (RADIO_DIAL - 3.0), Color("#202226"), 2.0 if k % 10 == 0 else 1.0)
		if k % 10 == 0:
			var texto := str(k)
			var ancho := letra.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
			draw_set_transform(c + dir * (RADIO_DIAL - 25.0), a + PI / 2.0)
			draw_string(letra, Vector2(-ancho / 2.0, 6.0), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#16171a"))
			draw_set_transform(Vector2.ZERO)
	# el pomo, con su borde moleteado (unas rayitas que giran con él)
	draw_circle(c, 36.0, Color("#6f747c"))
	for k in 36:
		var dir := Vector2.from_angle(giro + k * TAU / 36.0)
		draw_line(c + dir * 31.0, c + dir * 36.0, Color("#55595f"), 1.0)
	draw_circle(c, 29.0, Color("#b4b9c0"))
	draw_circle(c + Vector2(-8, -9), 10.0, Color(1, 1, 1, 0.18))
	# la marca del aro, arriba: una flechita que apunta al número
	var arriba := c + Vector2(0, -RADIO_DIAL - 5.0)
	draw_colored_polygon(PackedVector2Array([arriba + Vector2(-7, -11), arriba + Vector2(7, -11), arriba]), Tema.AMARILLO)


# Lo de alrededor: la ventanita con el número de debajo de la marca, la flecha de hacia dónde girar, las tres lucecitas, las
# tres oportunidades y, debajo, cómo se usa
func dibujar_marcas(c: Vector2) -> void:
	var letra := Tema.FUENTE
	# la ventanita, encima de la marca: verde mientras se puede pulsar a tiempo (y el destello del acierto o del fallo)
	var caja := Rect2(c + Vector2(-30, -RADIO - 40), Vector2(60, 30))
	draw_rect(caja.grow(2.0), Tema.LINEA)
	draw_rect(caja, Color("#1c1a24"))
	var borde := Tema.GRIS
	if destello_t > 0.0:
		borde = destello
	elif ventana_t > 0.0:
		borde = Tema.VERDE
	draw_rect(caja, borde, false, 2.0)
	var num := "%02d" % numero()
	draw_string(letra, caja.position + Vector2(0, 23), num, HORIZONTAL_ALIGNMENT_CENTER, caja.size.x, 24, Tema.AMARILLO)
	# la flecha de hacia dónde girar: a la derecha, por el lado derecho y como las agujas del reloj; a la izquierda, al revés
	if fijados < 3:
		var r := RADIO + 16.0
		var desde := -PI * 0.38 if sentido < 0 else PI + PI * 0.38
		var hasta := PI * 0.05 if sentido < 0 else PI - PI * 0.05
		draw_arc(c, r, desde, hasta, 20, Tema.AMARILLO, 4.0)
		var punta := c + Vector2.from_angle(hasta) * r
		var tangente := Vector2.from_angle(hasta + PI / 2.0 * (1 if sentido < 0 else -1))
		var lado := tangente.orthogonal()
		draw_colored_polygon(PackedVector2Array([punta + tangente * 12.0, punta + lado * 8.0, punta - lado * 8.0]), Tema.AMARILLO)
	# las tres lucecitas (los números fijados) y las tres oportunidades, debajo
	for i in 3:
		var luz := c + Vector2((i - 1) * 28.0, RADIO + 22.0)
		draw_circle(luz, 9.0, Tema.LINEA)
		draw_circle(luz, 7.0, Tema.VERDE if i < fijados else Color("#2a3a2e"))
		if i < fijados:
			draw_circle(luz + Vector2(-2, -2), 2.5, Color(1, 1, 1, 0.6))
		var chance := c + Vector2((i - 1) * 22.0, RADIO + 44.0)
		if i < 3 - fallos:
			draw_circle(chance, 5.0, Tema.LINEA)
			draw_circle(chance, 3.5, Tema.TINTA)
		else:
			draw_line(chance + Vector2(-5, -5), chance + Vector2(5, 5), Tema.ROJO, 3.0)
			draw_line(chance + Vector2(-5, 5), chance + Vector2(5, -5), Tema.ROJO, 3.0)
	# cómo se usa
	var ayuda := texto_ayuda()
	var fuente := get_theme_font("font", "Label")
	var y := c.y + RADIO + 74.0
	var ancho := 300.0
	draw_multiline_string_outline(fuente, Vector2(c.x - ancho / 2.0, y), ayuda, HORIZONTAL_ALIGNMENT_CENTER, ancho, 16, -1, 4, Tema.LINEA)
	draw_multiline_string(fuente, Vector2(c.x - ancho / 2.0, y), ayuda, HORIZONTAL_ALIGNMENT_CENTER, ancho, 16, -1, Tema.TINTA)


func texto_ayuda() -> String:
	if Tactil.activo and Tactil.con_dedo:
		return Idioma.t("Arrastra la rueda para girarla y tócala para fijar el número. Para salir, muévete arriba o abajo")
	if Controles.con_mando:
		return Idioma.t("Gira con el stick izquierdo y fija con %s. Para salir, arriba o abajo") % Tutoriales.tecla("usar")
	return Idioma.t("Gira con %s y %s, fija con %s. Para salir, %s o %s") % [Controles.tecla_de("izquierda"),
		Controles.tecla_de("derecha"), Tutoriales.tecla("usar"), Controles.tecla_de("arriba"), Controles.tecla_de("abajo")]
