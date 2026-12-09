# Inventario, pieza 1 de 9 (la de abajo): lo que recuerda la pantalla mientras está abierta (qué casilla está elegida,
# qué se arrastra...), las medidas y los dibujos de siempre y los «ladrillos» con los que se pinta todo (botones,
# rótulos, la cinta, las casillas, las teclas...) y las reglas pequeñas que miran todas las piezas.
# El inventario está partido en 9 archivos encadenados: cada uno «se apoya» en el anterior (extends) y el último,
# scripts/ui/inventario.gd, es el que usa el juego. Para el juego es una sola cosa; partido es solo para leerlo mejor.
# El orden: piezas → colocar → mochila → baul_guardar → baul → banco → ficha → arrastrar → inventario.gd
# (ver «inventario.gd» en docs/CODIGO.md).

extends CanvasLayer


signal cerrado
const FONDO_CASILLA := Color("#1b1822")
const GRIS := Color("#8a8494")               # el borde de las casillas (las armas y los objetos de siempre)
var partida: Node
var fondo: ColorRect
var abierto := ""          # "inventario", "baul", "banco" o "" (nada)
var sel := ""              # la casilla elegida: "m2" la 3.ª de la mochila, "g0" la 1.ª arma guardada,
                           # "b2" el 3.er objeto del baúl, "u1" el 2.º hueco de munición, "l0" el 1.er arrojable a mano,
                           # "e3" el 4.º de repuesto, "p0" y "p1" las armas de la mano (la de cuerpo a cuerpo y la de distancia),
                           # "q1" en el banco, la 2.ª arma o paquete del baúl
var foco := ""             # el botón que tiene que quedar marcado al volver a pintar
var aviso := ""            # inventario y baúl: lo que se dice abajo una vez (por qué no se puede usar o no cabe)
var lienzo: Control        # inventario y baúl: donde va todo, cada cosa en su sitio
var viva: Control          # inventario y baúl: lo que cambia al moverse la marca (la ficha y la ayuda de abajo)
var huecos_inv: Array = [] # inventario y baúl: las casillas que se pueden elegir (para marcar la elegida)
var moviendo_marca := false   # la marca la está poniendo el juego (dar_foco), no el jugador
var sitios: Array = []     # inventario y baúl: dónde se puede soltar lo que se arrastra, [nombre, Rect2 en el lienzo, casilla]
var arrastre := {}         # lo que se está arrastrando: {"clave": su casilla} (vacío: nada)
var capa: Control          # mientras se arrastra: los sitios encendidos (encima del lienzo)
var tapa: Control          # y lo que recibe lo que se suelta (encima de todo)
var encima := ""           # el sitio encendido que está bajo el dedo (crece un poco)
var salta: Array = []      # las casillas que dan un saltito al volver a pintar (lo que acaba de llegar)
var salta_johnny := false  # y Johnny, al ponerse un arma o curarse
var encendidos := {}       # mientras se arrastra: los sitios donde se puede soltar (destinos)
var con_dedo := false      # lo que se hace ahora viene de soltar algo arrastrado (suena «soltar» en vez de «cambiar»)
const ORIGEN := Vector2(24, 12)    # la esquina del panel del inventario en la pantalla


# Desde el M100 (13 nov) el inventario va dentro de una mochila abierta y es más pequeño que antes (las casillas, de 52
# a 48; las armas, de 76 a 64; Johnny, a ×3), para que alrededor se vea la mochila entera. La letra, igual (16)
const LADO := 48                   # las casillas de los tres grupos de 8 (las de las armas, 64, y las de los arrojables a


# mano, 72, sin apenas margen: así sus dibujos siguen a × 2, como antes; el grande de la ficha, 96, a × 3)
const PASO := 54                   # de una casilla a la siguiente
const FICHA := Rect2(618, 146, 238, 434)   # el papel de la ficha (sin el clip, que sobresale por arriba)
const ANCHO_FICHA := 214.0         # lo ancho que es lo de dentro de la ficha


# Lo del M100, de GPT y reducido con tools/inventario_gpt.py: la mochila de fondo (su forro, de 100,140 a 860,584 de la
# pantalla), el papel de la ficha, la cinta de los títulos y la etiqueta de la llave. Todo, a 2
const MOCHILA := preload("res://assets/ui/inventario-mochila.png")
const MOCHILA_EN := Vector2(-61, -45)   # dónde va su esquina en la pantalla (lo dice tools/inventario_gpt.py)
const PAPEL := preload("res://assets/ui/inventario-papel.png")
const CINTA := preload("res://assets/ui/inventario-cinta.png")
const ETIQUETA := preload("res://assets/ui/inventario-etiqueta.png")
const CHAPA := preload("res://scripts/ui/chapa.gd")   # la pantallita del dinero, la de la tienda de armas


# Lo que hace cada arma de la tienda y cada arrojable (se traduce al enseñarlo, en que_hace; el ordenador también lo lee)
# [traducir]
const QUE_HACE := {
	"fregona": "Barre un abanico muy ancho y echa lejos a los durmientes.",
	"bate": "Un golpe fuerte que empuja a los durmientes.",
	"cuchillo": "Muy rápido, pero hay que arrimarse.",
	"motosierra": "Lenta, pero un durmiente normal cae de un solo golpe. Llega lejos, recto hacia delante.",
	"katana": "Desenvaina de golpe y corta de abajo arriba. Rápida, con un abanico medio.",
	"pistola": "Dispara de una en una, recto y lejos.",
	"escopeta": "Cinco perdigones en abanico. Se recarga de cartucho en cartucho.",
	"mp5": "Ráfagas muy rápidas. Gasta las mismas balas que la pistola.",
	"gatling": "Tarda un momento en arrancar y luego no para. Pesa: andas más despacio. Gasta cinta de balas.",
	"lanzagranadas": "Granadas que revientan al tocar algo y hacen daño alrededor (¡también a ti!). Se recarga de una en una.",
	"lanzallamas": "Llamarada continua que quema a todos. Se llena con gasolina.",
	"desintegrador": "Chorro de ácido continuo que corroe a todos. Se llena con bidones de ácido.",
	"lanza_hielo": "Nube helada que no hace daño: enfría a todos hasta congelarlos, y luego se rematan con otra arma. Se llena con bombonas de nitrógeno.",
	"pistola_electrica": "Rayo continuo que aturde y salta al durmiente de al lado. Se llena con baterías.",
	"molotov": "Se rompe y deja un charco de fuego que quema a los durmientes.",
	"granada": "Bota, rueda y explota a los 2 segundos.",
	"atraedora": "Suena, atrae a los durmientes 3 s y explota.",
	"congeladora": "Explota y deja a los durmientes congelados 3 s.",
}


# [/traducir]
const PRINCIPALES := ["poner", "usar", "a_la_mano", "al_repuesto", "guardar", "sacar", "mejorar"]   # los de la ficha que no son tirar
const TINTA_BANCO := Color("#2b1d12")    # los textos: marrón muy oscuro (antes, hueso claro sobre el gris)
const ACENTO_BANCO := Color("#8a3410")   # lo que antes iba en amarillo: óxido oscuro
const GRIS_BANCO := Color("#5c4630")     # «Tienes 4»
const RAYA_BANCO := Color("#6e5236")     # las rayas que separan


# La letra de los sitios de las casillas de cada grupo ("M3": la 4.ª casilla de Objetos, esté vacía o no)
const LETRA := {"objetos": "M", "curas": "C", "municion": "U", "baul": "B"}
var llevando := ""         # mando y teclado: lo levantado con «Mover», que espera su casilla nueva ("" nada)

# ── Lo que está en las piezas de arriba ──
# Una pieza solo ve lo suyo y lo de las de debajo. Estas funciones están escritas más arriba, pero las de abajo también
# las llaman: aquí solo se dice que existen (la de verdad, la de arriba, ocupa su lugar). Si cambia cómo se llama una o lo
# que recibe, hay que cambiarla también aquí (Godot avisa al arrancar).

func pintar(_entrar := false) -> void: pass                         # inventario.gd
func cerrar() -> void: pass                                         # inventario.gd
func tocar(_clave: String) -> void: pass                            # inventario.gd
func elegir(_clave: String) -> void: pass                           # inventario.gd
func seguir_marca(_clave: String, _b: Control) -> void: pass        # inventario.gd
func repintar() -> void: pass                                       # inventario.gd
func usar(_en_johnny := false) -> void: pass                        # inventario.gd
func tirar(_todo := false) -> void: pass                            # inventario.gd
func poner_guardada() -> void: pass                                 # inventario.gd
func mover_lanzable(_por := "") -> void: pass                       # inventario.gd
func pintar_ficha() -> void: pass                                   # ficha.gd
func levantar(_donde: Vector2, _clave: String, _b: Button) -> Variant: return null   # arrastrar.gd


# ── Ladrillos ──


# Un título de grupo sobre una tira de cinta de papel (M100), con la letra oscura: la cinta se estira al largo del
# texto (sus puntas rotas, quietas) y va a 2, como todo. Como rotulo: a la izquierda, x es donde empieza el texto; a
# la derecha, donde acaba; centrado, su mitad. Con "ancho_max", si en este idioma el texto no cabe, se achica la letra (hasta 11)
func cinta(s: String, x: float, y: float, alinear := HORIZONTAL_ALIGNMENT_LEFT, ancho_max := 0.0) -> Label:
	var t := rotulo(lienzo, s, x, y, TINTA_BANCO, alinear)
	var tam := t.get_theme_font_size("font_size")
	var ancho := Tema.FUENTE.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	if ancho_max > 0.0 and ancho > ancho_max:
		var antes := tam
		while tam > 11 and ancho > ancho_max:
			tam -= 1
			ancho = Tema.FUENTE.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
		t.add_theme_font_size_override("font_size", tam)
		t.position.y += floorf((antes - tam) / 2.0)
	var izquierda := x - ancho if alinear == HORIZONTAL_ALIGNMENT_RIGHT else x - floorf(ancho / 2.0) if alinear == HORIZONTAL_ALIGNMENT_CENTER else x
	var tira := NinePatchRect.new()
	tira.texture = CINTA
	tira.patch_margin_left = 4
	tira.patch_margin_right = 4
	tira.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE_FIT
	tira.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tira.scale = Vector2(2, 2)
	tira.size = Vector2(ceilf((ancho + 12.0) / 2.0), CINTA.get_height())
	lienzo.add_child(tira)
	lienzo.move_child(tira, t.get_index())
	tira.position = Vector2(izquierda - 6.0, y - 1.0) - ORIGEN
	return t


# Apunta un sitio donde se puede soltar lo que se arrastra (en coordenadas de la pantalla): una casilla ("nodo", para
# que crezca al pasar por encima) o una zona (Johnny, la ficha, una mitad del baúl)
func sitio(nombre: String, r: Rect2, nodo: Control = null) -> void:
	sitios.append([nombre, Rect2(r.position - ORIGEN, r.size), nodo])


# Una raya que separa las partes del lienzo (en coordenadas de la pantalla)
func raya(r: Rect2, color := Color("#3d3647")) -> void:
	var c := ColorRect.new()
	c.color = color
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lienzo.add_child(c)
	c.position = r.position - ORIGEN
	c.size = r.size


# El sitio de la casilla i de un grupo de 8 (4 por fila) que empieza en "y"
func rejilla(i: int, y: float) -> Rect2:
	return Rect2(392 + (i % 4) * PASO, y + floori(i / 4.0) * PASO, LADO, LADO)


# Abajo, en el sitio del tercer grupo de 8, las casillas de las curas (Objetos.CURAS), en una fila y centradas
func cuadro(i: int) -> Rect2:
	var r := rejilla(i, 470)
	r.position.x += (rejilla(3, 0).end.x - rejilla(Objetos.CURAS - 1, 0).end.x) / 2.0
	return r


# ¿Hay algo en esa casilla del inventario, del baúl o del banco?
func existe(clave: String) -> bool:
	if clave.length() < 2:
		return false
	var i := clave.substr(1).to_int()
	var lz: Lanzables = partida.lanzables
	match clave[0]:
		"p": return i < 2
		"g": return i < partida.armas_guardadas.size()
		"m": return i < Objetos.casillas(partida.mochila).size()
		"u": return i < partida.johnny.huecos_municion().size()
		"l": return i < lz.mano.size()
		"e": return i < lz.repuesto.size()
		"b": return i < cosas_baul(Guardado.cargar()).size()
		"q": return i < Guardado.cargar().baul_equipo.size()
	return false


# Una casilla del inventario en su sitio (en coordenadas de la pantalla): su dibujo, lo más grande que quepa (dejando
# "margen" alrededor), y abajo a la derecha cuántos. Sin "clave", vacía (no se elige). Al llegarle la marca (flechas o
# mando), la ficha enseña lo suyo; con el ratón o el dedo, además, se arrastra (levantar). Si acaba de llegar ("salta"),
# su dibujo da un saltito
func casilla_inv(r: Rect2, clave := "", icono := "", cuenta := "", color := GRIS, margen := 12.0) -> Control:
	var c: Control
	if clave == "":
		c = Panel.new()
		c.add_theme_stylebox_override("panel", estilo(Color("#2a2631"), false, false))
	else:
		var b := Button.new()
		b.name = clave
		b.set_meta("borde", color)
		b.pressed.connect(tocar.bind(clave))
		b.focus_entered.connect(seguir_marca.bind(clave, b))
		b.set_drag_forwarding(levantar.bind(clave, b), Callable(), Callable())
		huecos_inv.append(b)
		marcar_hueco(b)
		c = b
	lienzo.add_child(c)
	c.position = r.position - ORIGEN
	c.size = r.size
	if icono != "":
		var d := dibujo(c, icono, r.size, margen)
		c.set_meta("dibujo", d)
		if clave in salta:
			saltar(d, 10.0)
	if cuenta != "":
		var t := Label.new()
		t.text = cuenta
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		t.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(t)
		t.size = r.size - Vector2(5, 1)
	return c


# El borde y el fondo de una casilla según esté elegida o no
func marcar_hueco(b: Button) -> void:
	var color: Color = b.get_meta("borde")
	var elegida: bool = b.name == sel
	b.add_theme_stylebox_override("normal", estilo(color, elegida, false))
	b.add_theme_stylebox_override("hover", estilo(color, elegida, true))
	b.add_theme_stylebox_override("pressed", estilo(color, true, true))
	b.add_theme_stylebox_override("focus", estilo(color, elegida, true))


# El dibujo de un icono en medio de una casilla de ese tamaño, lo más grande que quepa a escala entera (para que los
# píxeles no se deformen)
func dibujo(padre: Control, icono: String, lado: Vector2, margen: float) -> TextureRect:
	# las armas, con el dibujo de la tienda de armas (Objetos.textura: de 48, 13 nov; la fregona, que no se vende, también
	# tiene el suyo). Esos dibujos ya traen aire alrededor: sin margen (si no, en las fichas grandes del baúl y del banco
	# saldrían a × 1, más pequeños que el icono). En las casillas donde no cabe a × 1 (las pequeñas del baúl y del banco:
	# 16 nov), se encoge al cuadro que ocupaba el icono viejo (32, con su aire alrededor y sin tocar el borde)
	var tex := Objetos.textura(icono)
	var k := maxf(1.0, floorf(minf((lado.x - margen) / tex.get_width(), (lado.y - margen) / tex.get_height())))
	if Objetos.de_tienda(tex):
		k = floorf(minf(lado.x / tex.get_width(), lado.y / tex.get_height()))
		if k < 1.0:
			var cuadro := 32.0 * maxf(1.0, floorf(minf((lado.x - margen) / 32.0, (lado.y - margen) / 32.0)))
			k = minf(cuadro, minf(lado.x, lado.y)) / maxf(tex.get_width(), tex.get_height())
	var r := estampa(tex, (tex.get_size() * k).floor())
	padre.add_child(r)
	r.position = ((lado - r.size) / 2.0).floor()
	return r


# El marco oscuro de la ficha, en su sitio (en coordenadas de la pantalla)
func marco_ficha(padre: Control, r: Rect2) -> void:
	var marco := Panel.new()
	var e := StyleBoxFlat.new()
	e.bg_color = Color("#141119")
	e.border_color = Color("#3d3647")
	e.set_border_width_all(2)
	e.set_corner_radius_all(4)
	marco.add_theme_stylebox_override("panel", e)
	padre.add_child(marco)
	marco.position = r.position - ORIGEN
	marco.size = r.size


# Cómo se dice la familia de un arma, lo que sale en la ficha debajo de su nombre (13 nov: antes, también su calidad y
# si es la de la mano o la de repuesto)
static func familia_nombre(id: String) -> String:
	match Armas.familia(id):
		"cuerpo": return Idioma.t("Cuerpo a cuerpo")
		"especial": return Idioma.t("Especial")
	return Idioma.t("A distancia")


# El color de los cuadraditos llenos de una barra (M100): rojos si hay 3 o menos, amarillos de 4 a 7 y verdes de 8 a 10
static func color_barra(valor: int) -> Color:
	if valor <= 3:
		return Color("#e0483c")
	return Tema.AMARILLO if valor <= 7 else Color("#5cc94a")


# Lo que dice la ficha de una pieza (Objetos.PIEZAS): para qué armas es y dónde se gasta. De lo demás, nada ("")
func que_pieza(id: String) -> String:
	if not id in Objetos.PIEZAS:
		return ""
	return Idioma.t("Sirve para mejorar %s en el banco de trabajo del taller.") % Objetos.pieza_para(Objetos.PIEZAS[id]) + " "


# Una línea de la ficha (si no cabe en "ancho", se parte en varias)
func renglon(caja: VBoxContainer, s: String, color: Color, alinear := HORIZONTAL_ALIGNMENT_CENTER,
		ancho := ANCHO_FICHA) -> Label:
	var t := Label.new()
	t.text = s
	t.horizontal_alignment = alinear
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size.x = ancho
	t.add_theme_constant_override("line_spacing", -2)
	t.add_theme_color_override("font_color", color)
	caja.add_child(t)
	return t


func espacio(caja: BoxContainer, alto: int) -> void:
	var c := Control.new()
	c.custom_minimum_size.y = alto
	caja.add_child(c)


# Una tecla del mando en la ayuda de abajo: su letra en una cajita de metal
func tecla(letra: String) -> PanelContainer:
	var c := PanelContainer.new()
	var e := StyleBoxFlat.new()
	e.bg_color = Tema.METAL
	e.border_color = Tema.GRIS
	e.set_border_width_all(2)
	e.set_corner_radius_all(2)
	e.content_margin_left = 6
	e.content_margin_right = 6
	c.add_theme_stylebox_override("panel", e)
	var t := Label.new()
	t.text = letra
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(t)
	return c


# Un texto en su sitio (en coordenadas de la pantalla): a la izquierda empieza en x; centrado, x es su centro, y a la
# derecha, su borde derecho. Con "ancho", se parte en líneas si no cabe
func rotulo(padre: Control, s: String, x: float, y: float, color := Tema.TINTA, alinear := HORIZONTAL_ALIGNMENT_LEFT,
		ancho := 0.0) -> Label:
	var t := Label.new()
	t.text = s
	t.horizontal_alignment = alinear
	t.add_theme_color_override("font_color", color)
	if color in [TINTA_BANCO, ACENTO_BANCO, GRIS_BANCO]:   # (los oscuros del banco, sobre la madera: sin el contorno)
		t.add_theme_constant_override("outline_size", 0)
	var w := ancho if ancho > 0.0 else 300.0
	if ancho > 0.0:
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.add_theme_constant_override("line_spacing", -4)
	padre.add_child(t)
	var dx: float = {HORIZONTAL_ALIGNMENT_CENTER: w / 2.0, HORIZONTAL_ALIGNMENT_RIGHT: w}.get(alinear, 0.0)
	t.position = Vector2(x - dx, y) - ORIGEN
	t.size = Vector2(w, 0)
	return t


# El borde de la casilla de un arma que lleva: el color de su calidad (Armas.CALIDADES; la Normal, gris)
func borde(id: String) -> Color:
	return Armas.color(partida.johnny.calidad(id))


# El objeto de la casilla de la mochila elegida ("" si no hay ninguna elegida)
func elegido() -> String:
	var llenas := Objetos.casillas(partida.mochila)
	var i := sel.substr(1).to_int()
	return llenas[i][0] if sel.begins_with("m") and i < llenas.size() else ""


# El garaje del reto del día: lo que hoy no vale (garaje.gd, la condición del día) no sale del baúl ni se pone en la
# mano. Si es eso, lo dice abajo y devuelve true
func no_vale(id: String) -> bool:
	if not Garaje.prohibido(id):
		return false
	Sonido.tocar("no")
	aviso = Garaje.no_vale()
	pintar()
	return true


# Los objetos del baúl, en el orden de Objetos.todos(): [[id, cuántos], ...], una por casilla (Objetos.monton como mucho:
# primero las llenas y al final la que sobra, así que de 50 balas salen 24, 24 y 2)
func objetos_baul(s: Dictionary) -> Array:
	var lista := []
	for id in Objetos.todos():
		var quedan: int = s.baul.get(id, 0)
		var tope := Objetos.monton(id)
		while quedan > 0:
			lista.append([id, mini(quedan, tope)])
			quedan -= tope
	return lista


# Las casillas del baúl, en orden: primero los objetos (objetos_baul) y luego las armas y los paquetes de arrojables
# ("baul_equipo" del guardado), cada uno en la suya: [{id, n (cuántos; las armas, 0), calidad, equipo (su sitio en
# "baul_equipo"; los objetos, -1)}, ...]
func cosas_baul(s: Dictionary) -> Array:
	var lista := []
	for o in objetos_baul(s):
		lista.append({"id": o[0], "n": o[1], "calidad": 0, "equipo": -1})
	for i in s.baul_equipo.size():
		var e: Dictionary = s.baul_equipo[i]
		lista.append({"id": e.id, "n": int(e.get("n", 0)), "calidad": int(e.calidad), "equipo": i})
	return lista


# ¿Se puede sacar esa casilla del baúl? Un objeto, si le cabe en la mochila o en la munición; un arma, siempre (la que
# sobre entra en el baúl en su lugar); unos arrojables, si le cabe al menos uno (en un montón suyo o en uno nuevo)
func se_saca(o: Dictionary) -> bool:
	if Garaje.prohibido(o.id):   # (el garaje del reto del día: lo que hoy no vale se queda en el baúl)
		return false
	var johnny: Node2D = partida.johnny
	if o.equipo < 0:
		return johnny.sitio(o.id) > 0 if o.id in Armas.MUNICION else Objetos.cabe(partida.mochila, o.id)
	if Armas.DATOS.has(o.id):
		return true
	return partida.lanzables.cabe(Lanzables.clave(o.id, o.calidad))


# ¿Es la fregona Normal de la mano sin otra arma cuerpo a cuerpo de repuesto? Esa no va al baúl: Johnny se quedaría sin
# con qué pegar (M61; con repuesto, sí, y el repuesto pasa a la mano)
func fregona_sola(clave: String, id: String) -> bool:
	return clave[0] == "p" and id == Armas.SIEMPRE.cuerpo and partida.johnny.calidad(id) == 0 and partida.repuesto("cuerpo") == ""


# Lo que hace un arma (por su id) o un arrojable (por la clave de su paquete): lo de QUE_HACE y, si no es Normal, lo que
# le da su calidad (Armas.que_da; la del arma, la que lleva Johnny si no se dice otra)
func que_hace(id: String, calidad := -1) -> String:
	if Lanzables.DATOS.has(Lanzables.tipo_de(id)):
		calidad = Lanzables.calidad_de(id)
		id = Lanzables.tipo_de(id)
	elif calidad < 0 and Armas.DATOS.has(id):
		calidad = partida.johnny.calidad(id)
	var que: String = Idioma.t(QUE_HACE.get(id, ""))
	var da := Armas.que_da(id, calidad) if Armas.DATOS.has(id) or Lanzables.DATOS.has(id) else ""
	return que if da == "" else "%s %s" % [que, da]


# El texto de la ficha y su color: lo suyo ("que") o un aviso que se dice una vez: [texto, color]
func nota_de(que: String) -> Array:
	if aviso != "":
		return [aviso, Tema.AMARILLO]
	return [que, Tema.TINTA]


# Cuántas balas, cartuchos, gasolinas... («1 gasolina», «2 gasolinas»): una frase entera por tipo, con su singular y su
# plural (cada idioma, los suyos: el ruso tiene tres)
func cuenta_municion(tipo: String, n: int) -> String:
	match tipo:
		"balas": return Idioma.n("%d bala", "%d balas", n) % n
		"cartuchos": return Idioma.n("%d cartucho", "%d cartuchos", n) % n
		"cinta": return Idioma.n("%d bala de cinta", "%d balas de cinta", n) % n
		"granadas_40": return Idioma.n("%d granada de 40 mm", "%d granadas de 40 mm", n) % n
		"gasolina": return Idioma.n("%d gasolina", "%d gasolinas", n) % n
		"bidon_acido": return Idioma.n("%d bidón de ácido", "%d bidones de ácido", n) % n
		"nitrogeno": return Idioma.n("%d bombona de nitrógeno", "%d bombonas de nitrógeno", n) % n
	return Idioma.n("%d batería", "%d baterías", n) % n


# Un dibujo de icono de ese tamaño, con los píxeles nítidos
func estampa(tex: Texture2D, lado: Vector2) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.size = lado
	return r


# Un temblor de lado a lado (lo que no se ha podido soltar donde se ha soltado)
func temblar(n: Control) -> void:
	var x := n.position.x
	var t := n.create_tween()
	for dx in [5.0, -4.0, 3.0, -2.0, 0.0]:
		t.tween_property(n, "position:x", x + dx, 0.04)


# Un saltito: sube un poco y cae botando (lo que acaba de llegar a su casilla, o Johnny al ponerse un arma o curarse).
# "n" es un Control o un Node2D
func saltar(n, alto: float) -> void:
	var y: float = n.position.y
	var t: Tween = n.create_tween()
	t.tween_property(n, "position:y", y - alto, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(n, "position:y", y, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


# ── Piezas ──


func boton(caja: Control, nombre: String, texto: String, al_pulsar: Callable, variacion := "") -> Button:
	var b := Button.new()
	b.name = nombre
	b.text = texto
	b.theme_type_variation = variacion
	b.pressed.connect(al_pulsar)
	caja.add_child(b)
	return b


# Si el texto de un botón no cabe en su ancho (en otros idiomas), su letra se achica hasta que quepa (hasta 12)
func encoger(b: Button) -> void:
	var fuente: Font = b.get_theme_font("font")
	var tam := b.get_theme_font_size("font_size")
	while tam > 12 and fuente.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x > b.size.x - 12.0:
		tam -= 1
	if tam != b.get_theme_font_size("font_size"):
		b.add_theme_font_size_override("font_size", tam)


func estilo(borde: Color, elegida: bool, encima: bool) -> StyleBoxFlat:
	var e := StyleBoxFlat.new()
	e.bg_color = Color("#3a3226") if elegida else (Color("#26222e") if encima else FONDO_CASILLA)
	e.border_color = Tema.AMARILLO if elegida else borde
	e.set_border_width_all(3 if elegida else 2)
	e.set_corner_radius_all(3)
	return e
