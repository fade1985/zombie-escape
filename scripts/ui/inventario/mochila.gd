# Inventario, pieza 3 de 9: el dibujo de la pantalla del inventario (Johnny, sus armas, la mochila, las mutaciones,
# la llave, el dinero) y la información de los arrojables y de la carga de las armas.

extends "res://scripts/ui/inventario/colocar.gd"


# ── Inventario ──
# La pantalla «todo a la vista» (parte 3 del inventario nuevo; la maqueta es diseno-1-prueba.png), hecha para la
# pantalla de 960×640: cada cosa va en su sitio, en coordenadas de la pantalla (el panel va de 24,12 a 936,628). Al
# moverse la marca solo se vuelven a pintar la ficha y la ayuda de abajo (pintar_ficha); todo, al hacer algo.


func pintar_inventario(columna: VBoxContainer) -> Control:
	var johnny: Node2D = partida.johnny
	var lz: Lanzables = partida.lanzables
	asegurar_sel()
	preparar_lienzo(columna)
	# el fondo: la mochila de lona abierta, con todo dentro, sobre el forro (M100, de GPT; sin el marco gris ni el título
	# «Inventario» de antes). Es más grande que la pantalla: se sale por los lados, arriba y abajo
	columna.get_parent().add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var mochila := estampa(MOCHILA, MOCHILA.get_size() * 2.0)
	lienzo.add_child(mochila)
	mochila.position = MOCHILA_EN - ORIGEN
	fila_mutaciones()   # arriba, encima de la cremallera: las mutaciones que lleva
	johnny_y_sus_armas(johnny)
	lanzables_a_mano(lz)
	llave_y_marcadores()
	grupos_del_centro()
	sitio("tirar", FICHA)   # la ficha: al arrastrar algo que se puede tirar, se vuelve la zona roja
	pintar_ficha()
	return lienzo.find_child(sel, false, false)


# Johnny, grande, entre sus armas: a la izquierda las de cuerpo a cuerpo y a la derecha las de distancia (arriba
# la de la mano y abajo la de repuesto)
func johnny_y_sus_armas(johnny: Node2D) -> void:
	muneco(johnny)
	sitio("johnny", Rect2(186, 170, 108, 160))
	cinta(Idioma.t("Cuerpo a cuerpo"), 118, 146)
	cinta(Idioma.t("A distancia"), 362, 146, HORIZONTAL_ALIGNMENT_RIGHT)
	for i in 2:
		var tipo: String = ["cuerpo", "fuego"][i]
		var x := 118.0 if i == 0 else 298.0
		var id: String = johnny.huecos[tipo]
		var r := Rect2(x, 172, 64, 64)
		sitio("p%d" % i, r, casilla_inv(r, "p%d" % i, Objetos.icono(id), "", borde(id), 0.0))   # (sin «12/12»: M100)
		rotulo(lienzo, Idioma.t("Equipada"), x + 32, 238, Tema.AMARILLO, HORIZONTAL_ALIGNMENT_CENTER)
		var otra: String = partida.repuesto(tipo)
		r = Rect2(x, 262, 64, 64)
		if otra != "":
			sitio("r%d" % i, r, casilla_inv(r, "g%d" % partida.armas_guardadas.find(otra), Objetos.icono(otra),
				"", borde(otra), 0.0))
		else:
			sitio("r%d" % i, r, casilla_inv(r))
		rotulo(lienzo, Idioma.t("Guardada"), x + 32, 328, Tema.GRIS, HORIZONTAL_ALIGNMENT_CENTER)


# Debajo de las armas, los arrojables a mano (F cambia entre ellos): el que se lanza ahora, con un marco amarillo alrededor
func lanzables_a_mano(lz: Lanzables) -> void:
	cinta(Idioma.t("Lanzables"), 118, 356)   # (sin «F cambia» a la derecha desde el M100)
	for i in Lanzables.MANO:
		var x := 120.0 + i * 84
		var k: String = lz.mano[i] if i < lz.mano.size() else ""
		sitio("l%d" % i, Rect2(x, 382, 72, 72), arrojable(Rect2(x, 382, 72, 72), "l%d" % i, k, 8.0, false))
		if k == "":
			continue
		rotulo(lienzo, nombre_lanzable(k), x + 36, 456, Tema.TINTA, HORIZONTAL_ALIGNMENT_CENTER, 84)
		if i == lz.elegido:   # (por su sitio: desde el 16 nov puede llevar dos montones de la misma clave)
			var ahora := Panel.new()
			var e := StyleBoxFlat.new()
			e.draw_center = false
			e.border_color = Tema.AMARILLO
			e.set_border_width_all(2)
			e.set_corner_radius_all(4)
			ahora.add_theme_stylebox_override("panel", e)
			ahora.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lienzo.add_child(ahora)
			ahora.position = Vector2(x - 4, 378) - ORIGEN
			ahora.size = Vector2(80, 80)


# Abajo, la etiqueta de la llave y, a su derecha, el dinero en la pantallita de la tienda de armas (chapa.gd: el «$»
	# y la cifra en amarillo, sin los «8» apagados) y, debajo, el mutágeno, el guardado más el de esta partida (15 nov: la hélice y
	# la cifra en morado; lo mismo que en el árbol de talentos). Los dos, del mismo tamaño (4 cifras, con un «8» apagado en cada casilla; desde 10.000, «8MAX»: CHAPA, fijo).
# En el HUD no se ven
func llave_y_marcadores() -> void:
	hueco_llave()
	var fuente: Font = Tema.FUENTE
	for m in [["dinero", partida.cartera(), CHAPA.AMARILLO, false, 488], ["mutageno", partida.mutageno_total(), CHAPA.MORADO, true, 526]]:
		var marcador := Control.new()
		marcador.name = m[0]
		marcador.mouse_filter = Control.MOUSE_FILTER_IGNORE
		marcador.size = CHAPA.medida_fija(fuente)
		marcador.draw.connect(func(): CHAPA.dibujar_marcador(marcador, fuente, Rect2(Vector2.ZERO, marcador.size), m[1], m[2], m[3], true))
		lienzo.add_child(marcador)
		marcador.position = Vector2(262, m[4]) - ORIGEN


# En medio, los dos grupos de 8: los objetos de la mochila y la munición y, abajo, las 2 casillas de las curas, en
# medio (13 nov: antes, 4, y a su izquierda 4 de arrojables de repuesto). Y debajo, «Ordenar» y «Seguir»
func grupos_del_centro() -> void:
	raya(Rect2(380, 148, 2, 430))
	# (cada cosa en su casilla, la que le ha dado el jugador o la primera libre: pintar_grupo, 16 nov)
	cinta(Idioma.t("Objetos"), 392, 146)   # (sin «0 / 8» desde el M100; igual los demás)
	pintar_grupo("objetos", rejilla.bind(170), 10.0)
	# (los tres grupos, repartidos a lo alto hasta «Seguir», con el mismo hueco entre ellos: 13 nov)
	cinta(Idioma.t("Munición"), 392, 296)
	pintar_grupo("municion", rejilla.bind(320), 10.0)
	cinta(Idioma.t("Curas"), (cuadro(0).position.x + cuadro(Objetos.CURAS - 1).end.x) / 2.0, 446, HORIZONTAL_ALIGNMENT_CENTER)
	pintar_grupo("curas", cuadro, 10.0)
	# abajo, «Ordenar» (lo coloca todo agrupado por tipo: 16 nov) y «Seguir», que vuelve a la partida («Resume»)
	var orden := boton(lienzo, "ordenar", Idioma.t("Ordenar"), ordenar)
	orden.position = Vector2(392, 544) - ORIGEN
	orden.size = Vector2(106, 36)
	var seguir := boton(lienzo, "cerrar", Idioma.t("Seguir", "inventario"), cerrar)
	seguir.position = Vector2(502, 544) - ORIGEN
	seguir.size = Vector2(106, 36)
	for b in [orden, seguir]:
		encoger(b)


# Las mutaciones que lleva Johnny (17 nov): cuatro casillas (Mutaciones.MAXIMO) en medio de la pantalla, un poco por
# encima de la cremallera de la mochila, con el dibujo de cada una (el de las cartas al elegirla, a la mitad:
# assets/ui/mutaciones/mini, de tools/muebles_gpt.py); las que aún no tiene, vacías. Al pasar por una (ratón, mando o
# dedo) se despliega debajo su recuadro (globo_mutacion): en una vacía, «Efecto secundario»; en una llena, su nombre con la letra
# del juego y lo que hace con la letra lisa. En el juego se llaman «efectos secundarios»
const MUT_LADO := 58      # lo que mide cada casilla
const MUT_PASO := 68      # de una a la siguiente
const MUT_ARRIBA := 40    # dónde empiezan, en la pantalla: por encima de la sombra de la cremallera (y = 104 a 130)
const MUT_BORDE := Color("#a04fb0")   # el borde de las que tiene: morado, como «¡¡¡DIFERENTE!!!»
const MUT_ANCHO := 260.0  # lo ancho que es el recuadro


func fila_mutaciones() -> void:
	var tengo: Array = partida.mutaciones.tengo
	var x0 := 480.0 - (MUT_PASO * (Mutaciones.MAXIMO - 1) + MUT_LADO) / 2.0
	for i in Mutaciones.MAXIMO:
		var id: String = tengo[i] if i < tengo.size() else ""
		var r := Rect2(x0 + i * MUT_PASO, MUT_ARRIBA, MUT_LADO, MUT_LADO)
		var b := Button.new()
		b.name = "mut%d" % i
		var borde := MUT_BORDE if id != "" else Color("#4a4452")
		b.add_theme_stylebox_override("normal", estilo(borde, false, false))
		for estado in ["hover", "focus", "pressed"]:
			b.add_theme_stylebox_override(estado, estilo(Tema.AMARILLO, false, true))
		lienzo.add_child(b)
		b.position = r.position - ORIGEN
		b.size = r.size
		if id != "":
			var tex: Texture2D = load("res://assets/ui/mutaciones/mini/%s.png" % id)
			var d := estampa(tex, tex.get_size())
			b.add_child(d)
			d.position = ((r.size - d.size) / 2.0).floor()
		b.pressed.connect(func(): Sonido.tocar("click"))
		for senal in [b.mouse_entered, b.focus_entered]:
			senal.connect(globo_mutacion.bind(b, id))
		b.mouse_exited.connect(quitar_globo_mutacion.bind(b, true))
		b.focus_exited.connect(quitar_globo_mutacion.bind(b, false))


# El recuadro de una casilla de las mutaciones, debajo de ella, que se despliega de arriba abajo (como la ficha de los
# talentos: el fondo oscuro con el borde de color)
func globo_mutacion(b: Button, id: String) -> void:
	if not is_instance_valid(lienzo):
		return
	var viejo := lienzo.get_node_or_null("globo_mutacion")
	if viejo:
		viejo.free()
	var globo := PanelContainer.new()
	globo.name = "globo_mutacion"
	globo.set_meta("de", b.name)
	globo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	globo.z_index = 10
	var e := StyleBoxFlat.new()
	e.bg_color = Color("#101215")
	e.border_color = MUT_BORDE
	e.set_border_width_all(2)
	e.set_content_margin_all(8)
	e.content_margin_left = 10
	e.content_margin_right = 10
	globo.add_theme_stylebox_override("panel", e)
	var caja := VBoxContainer.new()
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_theme_constant_override("separation", 6)
	globo.add_child(caja)
	var texto := func(s: String, lisa: bool, color: Color, tam: int, partir: bool) -> void:
		var l := Label.new()
		l.text = s
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_color", color)
		l.add_theme_font_size_override("font_size", tam)
		if lisa:
			l.add_theme_font_override("font", Tema.lisa(Tema.PESO_LISA_TITULO if not partir else Tema.PESO_LISA))
			l.add_theme_constant_override("outline_size", 0)
		if partir:
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size.x = MUT_ANCHO - 20
		caja.add_child(l)
	if id == "":
		texto.call(Idioma.t("Efecto secundario"), true, Tema.TINTA, 17, false)
	else:
		var m := Mutaciones.mutacion(id)
		texto.call(m.nombre, false, Tema.AMARILLO, 16, false)
		texto.call(m.desc, true, Tema.TINTA, 17, true)
	lienzo.add_child(globo)
	globo.reset_size()
	# debajo de la casilla, centrado con ella y sin salirse de la pantalla
	var centro := b.position.x + b.size.x / 2.0
	globo.position = Vector2(clampf(centro - globo.size.x / 2.0, 8.0 - ORIGEN.x, 952.0 - ORIGEN.x - globo.size.x),
		b.position.y + b.size.y + 6)
	# se despliega de arriba abajo
	globo.pivot_offset = Vector2(globo.size.x / 2.0, 0)
	globo.scale = Vector2(1, 0.1)
	globo.create_tween().tween_property(globo, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


# Se quita al salir el ratón de su casilla, o al irse la marca si el ratón no sigue encima (si aún es el de esa casilla)
func quitar_globo_mutacion(b: Button, raton: bool) -> void:
	if not is_instance_valid(lienzo) or (not raton and b.is_hovered()):
		return
	var globo := lienzo.get_node_or_null("globo_mutacion")
	if globo and globo.get_meta("de") == b.name:
		globo.queue_free()


# El hueco de la llave de la jefa (o de la llave maestra, en el centro comercial), al lado del dinero: una etiqueta
# de cartón con su cordel (M100), apagada y con su nombre desvaído hasta que Johnny la coge; entonces se enciende, con
# el nombre de la puerta que abre ("Maestra", la del centro comercial; hasta el M100, un recuadro con el borde amarillo).
# La maestra no se gasta: se apaga al cambiar de planta (tiene_llave es de cada planta)
func hueco_llave() -> void:
	var tiene: bool = partida.planta.tiene_llave
	var caja := estampa(ETIQUETA, ETIQUETA.get_size() * 2.0)
	caja.modulate = Color.WHITE if tiene else Color(0.5, 0.48, 0.45)
	lienzo.add_child(caja)
	caja.position = Vector2(118, 504) - ORIGEN
	var icono := dibujo(caja, "tarjeta" if partida.ed.cerrojo == "tarjeta" else "llave", Vector2(42, 40), 8.0)   # (la de la torre, una tarjeta)
	icono.modulate.a = 1.0 if tiene else 0.35
	var nombre: String = Idioma.t("Llave")
	if tiene:
		nombre = {"maestra": Idioma.t("Maestra"), "tarjeta": Idioma.t("Nivel 1")}.get(partida.ed.cerrojo, partida.nombre_jefa())
	# (con la tarjeta de la torre, más baja que la llave, el nombre un poco más abajo: a la altura de su mitad, 6 dic)
	var t := rotulo(lienzo, nombre, 160, 517 if partida.ed.cerrojo == "tarjeta" else 513, TINTA_BANCO, HORIZONTAL_ALIGNMENT_LEFT, 0.0)
	if not tiene:
		t.modulate.a = 0.45
	# (lo que no cabe antes del ojal, con la letra más pequeña)
	var tam := 16
	while tam > 11 and Tema.FUENTE.get_string_size(t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x > 72:
		tam -= 1
	if tam < 16:
		t.add_theme_font_size_override("font_size", tam)
		t.position.y += (16 - tam) / 2.0


# El panel, sin márgenes por dentro, con el lienzo donde va cada cosa en su sitio (el inventario y el baúl)
func preparar_lienzo(columna: VBoxContainer) -> void:
	var panel: PanelContainer = columna.get_parent()
	var marco: StyleBox = panel.get_theme_stylebox("panel").duplicate()
	for lado in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		marco.set_content_margin(lado, 0)
	panel.add_theme_stylebox_override("panel", marco)
	lienzo = Control.new()
	lienzo.custom_minimum_size = Vector2(912, 616)
	columna.add_child(lienzo)
	viva = null
	huecos_inv.clear()
	sitios.clear()


# Si lo elegido ya no está (o no hay nada elegido), se elige otra cosa: la ficha nunca está vacía. En el inventario, el
# arma que tiene en la mano; en el baúl, lo primero que se puede guardar (de la mochila y luego de la munición) y, si no
# hay nada, lo primero del baúl (y si está vacío, el arma de la mano)
func asegurar_sel() -> void:
	if existe(sel):
		return
	if abierto == "baul":
		if not Objetos.casillas(partida.mochila).is_empty():
			sel = "m0"
			return
		var huecos: Array = partida.johnny.huecos_municion()
		for i in huecos.size():
			if huecos[i][0] in Objetos.NOMBRES:
				sel = "u%d" % i
				return
		for clave in ["a0", "b0"]:
			if existe(clave):
				sel = clave
				return
	sel = "p0" if partida.johnny.mano == "cuerpo" else "p1"


# Johnny grande (× 3; × 4 hasta el M100) en medio, con su sombra: de frente y respirando, con su skin y el arma que tiene en la mano. Si
# se acaba de poner un arma o de curar, da un saltito
func muneco(johnny: Node2D) -> void:
	var pies := Vector2(240, 322) - ORIGEN
	var sombra := Control.new()
	sombra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sombra.draw.connect(func():
		sombra.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.24))
		Formas.disco(sombra, Vector2.ZERO, 26.0, Color(0, 0, 0, 0.43)))
	lienzo.add_child(sombra)
	sombra.position = pies
	var w: Dictionary = Armas.datos(johnny.huecos[johnny.mano])
	var vista := AnimatedSprite2D.new()
	vista.name = "johnny"
	vista.sprite_frames = Skins.hoja(w.hoja, johnny.skin)
	vista.centered = false
	vista.offset = -w.pies
	vista.scale = Vector2(3, 3)
	vista.position = pies
	vista.material = johnny.sprite.material.duplicate()   # (el de partir la cintura, entero, como en la taquilla)
	vista.material.set_shader_parameter("parte", 0)
	lienzo.add_child(vista)
	vista.play("reposo_s")
	vista.speed_scale = 2.0   # respira el doble de rápido que en el juego (una vez cada 1,5 s), para que no parezca muerto (M101)
	if salta_johnny:
		saltar(vista, 12.0)


# La casilla de un montón de arrojables ("" la deja vacía): su dibujo y cuántos quedan en él, de los que caben (con
# "con_cuenta" en falso, sin eso: así va en el inventario desde el M100; el baúl y el banco lo siguen diciendo)
func arrojable(r: Rect2, clave: String, k: String, margen := 12.0, con_cuenta := true) -> Control:
	var con_marca := llevando.begins_with("l") and clave.begins_with("l")   # (llevando un lanzable con «Mover»)
	if k == "":
		return hueco_libre(r, clave, mover_llevado.bind(clave)) if con_marca else casilla_inv(r)
	var lz: Lanzables = partida.lanzables
	var c := casilla_inv(r, clave, icono_lanzable(k), "%d/%d" % [lz.cuantos_en(clave), lz.maximo(k)] if con_cuenta else "",
		Armas.color(Lanzables.calidad_de(k)), margen)
	if con_marca:
		if clave == llevando:
			c.modulate.a = 0.5
		for estado in ["focus", "hover"]:   # (el hueco al que iría: con el borde amarillo, como en pintar_grupo)
			c.add_theme_stylebox_override(estado, estilo(Tema.AMARILLO, clave == llevando, true))
	return c


# Cuántos de un montón de arrojables (por su clave) caben en el baúl, con los de su clase que ya haya
func caben_lanzables(s: Dictionary, k: String) -> int:
	return Objetos.caben_arrojables(s, Lanzables.tipo_de(k), Lanzables.calidad_de(k), partida.lanzables.quedan_de(k), true)


# El nombre de un paquete por su clave, con su calidad («Molotov (Rara)»)
func nombre_lanzable(k: String) -> String:
	return Armas.nombre(Lanzables.tipo_de(k), Lanzables.calidad_de(k))


func icono_lanzable(k: String) -> String:
	return Lanzables.tipo_de(k)   # (assets/ui/iconos/<tipo>.png)


# Lo que le queda a un arma de fuego que lleva: en el cargador (balas) o, las de depósito, en el depósito (segundos).
# La de la mano, lo de ahora; la de repuesto, lo que le quedaba al dejarla (johnny.coger) o, si no la ha llevado
# nunca en la mano, lleno
func carga(id: String) -> float:
	var johnny: Node2D = partida.johnny
	var w: Dictionary = johnny.base(id)
	var deposito: bool = w.has("deposito")
	if johnny.huecos.fuego == id:
		return johnny.deposito if deposito else float(johnny.balas)
	return float(johnny.cargadores.get(id, w.get("deposito", w.cargador)))


# Lo que se ve en la esquina de la casilla de un arma de fuego: «8/12» o, las de depósito, «6 s» ("" las de cuerpo a
# cuerpo)
func carga_corta(id: String) -> String:
	if id == "":
		return ""   # (sin arma a distancia)
	var w: Dictionary = partida.johnny.base(id)
	if w.tipo != "fuego":
		return ""
	if w.has("deposito"):
		return "%d s" % ceili(carga(id))
	return "%d/%d" % [roundi(carga(id)), w.cargador]
