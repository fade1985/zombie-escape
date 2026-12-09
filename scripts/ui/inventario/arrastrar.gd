# Inventario, pieza 8 de 9: arrastrar con el ratón o el dedo en el inventario y en el baúl.

extends "res://scripts/ui/inventario/ficha.gd"


# ── Inventario y baúl: arrastrar ──
# Con el ratón o el dedo: se aprieta en una casilla y, al mover un poco, lo de dentro
# se levanta y sigue al dedo, y su casilla se queda apagada (levantar; va con el arrastrar de Godot, así que el botón ya
# no cuenta como tocado). Se encienden los sitios donde se puede soltar (destinos): en el inventario, la mano o el
# repuesto de su tipo (las armas se cambian), Johnny (se pone el arma, sin marca, o usa la cura, con un óvalo), los arrojables de la mano al
# repuesto y al revés (encima de otro, se cambian esos dos; si es de la misma clave, el mismo tipo y la misma calidad, y no
# está lleno, se juntan: Lanzables.juntar, también entre dos de repuesto) y la ficha, que se vuelve la zona roja de tirar (la casilla
# entera); en el baúl, la otra mitad (guardar o sacar). El sitio que hay bajo el dedo crece un poco (mirar). Al soltar,
# se hace lo mismo que con los botones de la ficha (soltar_en) y lo que llega da un saltito; si no se puede soltar ahí,
# vuelve a su casilla y, si se ha soltado en otro sitio, tiembla (volver). Con el mando y el teclado no cambia nada


# Empieza a arrastrarse lo de una casilla: la ficha lo enseña, su casilla se apaga, lo que sigue al dedo es su dibujo
# (vista_arrastre) y se encienden los sitios donde se puede soltar
func levantar(_donde: Vector2, clave: String, b: Button) -> Variant:
	if not abierto in ["inventario", "baul"] or not arrastre.is_empty() or not existe(clave) or not b.has_meta("dibujo"):
		return null
	if sel != clave:
		elegir(clave)
	arrastre = {"clave": clave}
	for h in b.get_children():
		h.modulate.a = 0.25
	b.set_drag_preview(vista_arrastre(b.get_meta("dibujo")))
	encender(clave)
	Sonido.tocar("coger")
	return {"cosa": clave}


# Lo que sigue al dedo: el dibujo de la casilla (al menos al doble) con su sombra, un poco por encima del dedo para que
# en el móvil se vea. Sale con un pequeño salto
func vista_arrastre(d: TextureRect) -> Control:
	var lado := d.texture.get_size() * maxi(2, roundi(d.size.x / d.texture.get_width()))
	var raiz := Control.new()
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for sombra in [true, false]:
		var r := estampa(d.texture, lado)
		r.position = -lado / 2.0 + (Vector2(5, 0) if sombra else Vector2(0, -10))
		if sombra:
			r.modulate = Color(0, 0, 0, 0.4)
		raiz.add_child(r)
	raiz.scale = Vector2(0.75, 0.75)
	create_tween().tween_property(raiz, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return raiz


# Dónde se puede soltar lo de esa casilla y qué se hace al soltarlo ahí: {sitio: "poner", "tirar", "usar", "mover" (los
# arrojables), "guardar" o "sacar"}. Lo que no se puede tirar (los arrojables; la de la mano, sin otra de repuesto) no
# enciende la zona roja; en el baúl, lo que no va al baúl o no cabe no enciende nada
func destinos(clave: String) -> Dictionary:
	var d := {}
	if not existe(clave):
		return d
	var i := clave.substr(1).to_int()
	var johnny: Node2D = partida.johnny
	if abierto == "baul":
		var s := Guardado.cargar()
		match clave[0]:
			"m":
				var id: String = Objetos.casillas(partida.mochila)[i][0]
				if Objetos.cabe_baul(s, id):
					d["baul"] = "guardar"
			"u":
				var tipo: String = johnny.huecos_municion()[i][0]
				if Objetos.cabe_baul(s, tipo):
					d["baul"] = "guardar"
			"p", "g":
				var id: String = johnny.huecos["cuerpo" if i == 0 else "fuego"] if clave[0] == "p" else partida.armas_guardadas[i]
				if Armas.al_baul(id, johnny.calidad(id)) and not fregona_sola(clave, id) and Objetos.hueco_baul(s):
					d["baul"] = "guardar"
			"l", "e":
				if caben_lanzables(s, partida.lanzables.clave_en(clave)) > 0:
					d["baul"] = "guardar"
				huecos_mano(clave, d)
			"b":
				if se_saca(cosas_baul(s)[i]):
					d["llevas"] = "sacar"
		otras_casillas(clave, d)
		return d
	match clave[0]:
		"g":
			d["p%d" % mano_de(partida.armas_guardadas[i])] = "poner"
			d["johnny"] = "poner"
			d["tirar"] = "tirar"
		"p":
			if partida.repuesto("cuerpo" if i == 0 else "fuego") != "":
				d["r%d" % i] = "poner"
				d["tirar"] = "tirar"
		"m":
			d["tirar"] = "tirar"
			if Objetos.casillas(partida.mochila)[i][0] in Objetos.USABLES:
				d["johnny"] = "usar"
		"u":
			d["tirar"] = "tirar"
		"l":
			d["tirar"] = "tirar"
			for j in Lanzables.REPUESTO:
				d["e%d" % j] = "mover"
			huecos_mano(clave, d)
		"e":
			d["tirar"] = "tirar"
			for j in Lanzables.MANO:
				d["l%d" % j] = "mover"
			# encima de otro de repuesto de la misma clave (tipo y calidad) que no esté lleno: se juntan
			for j in Lanzables.REPUESTO:
				if partida.lanzables.se_juntan(clave, "e%d" % j):
					d["e%d" % j] = "mover"
	otras_casillas(clave, d)
	return d


# Un montón de arrojables de la mano ("l1") se puede soltar en los otros huecos de la mano (16 nov): se cambia de sitio
# con lo que haya o, si es de la misma clave y no está lleno, se juntan (mover_lanzable)
func huecos_mano(clave: String, d: Dictionary) -> void:
	if clave[0] != "l":
		return
	for j in Lanzables.MANO:
		if "l%d" % j != clave:
			d["l%d" % j] = "mover"


# Las otras casillas de su grupo (16 nov): soltarlo en una lo lleva allí o lo cambia por lo que haya (colocar_en)
func otras_casillas(clave: String, d: Dictionary) -> void:
	var grupo := grupo_de(clave)
	if grupo == "":
		return
	var propia := sitio_de(clave)
	var s := Guardado.cargar() if grupo == "baul" else {}
	for j in casillas_de(grupo, s):
		if LETRA[grupo] + str(j) != propia:
			d[LETRA[grupo] + str(j)] = "colocar"


# La mano de un arma: 0 la de cuerpo a cuerpo y 1 la de distancia ("p0", "r1"...)
func mano_de(id: String) -> int:
	return 0 if Armas.datos(id).tipo == "cuerpo" else 1


# Los sitios de donde sale lo de esa casilla: soltarlo ahí no es un error, solo vuelve (su casilla y, en el baúl, su mitad)
func propios(clave: String) -> Array:
	var lista := [sitio_de(clave)]
	if abierto == "baul":
		lista.append("baul" if clave[0] == "b" else "llevas")
	match clave[0]:
		"g": lista.append("r%d" % mano_de(partida.armas_guardadas[clave.substr(1).to_int()]))
		"p", "l", "e": lista.append(clave)
	return lista


# Enciende los sitios donde se puede soltar lo que se acaba de levantar y pone encima de todo la tapa: es la que
# recibe lo que se suelta (esté donde esté) y la que va mirando qué sitio hay bajo el dedo
func encender(clave: String) -> void:
	capa = Control.new()
	capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lienzo.add_child(capa)
	var hay := destinos(clave)
	encendidos = hay
	for s in sitios:
		if s[0] in hay:
			luz(s[0], s[1], hay[s[0]], clave)
	tapa = Control.new()
	tapa.set_anchors_preset(Control.PRESET_FULL_RECT)
	tapa.set_drag_forwarding(Callable(), mirar, soltar)
	fondo.add_child(tapa)
	encima = ""


# Un sitio encendido, encima de lo suyo: una casilla, con un marco amarillo; Johnny, con un óvalo y «Usar» (con un arma de
# repuesto no se enciende nada: se le puede soltar encima y se la pone, pero sin óvalo, L29); la ficha, la zona roja de
# tirar; y una mitad del baúl, con lo que pasa. Lleva dos estilos, el de siempre y el de cuando el dedo está encima (crecer)
func luz(nombre: String, r: Rect2, que: String, clave: String) -> void:
	if nombre == "johnny" and que == "poner":
		return
	var rojo := que == "tirar"
	var es_casilla := nombre.length() <= 3   # ("p0", "M3", "B12"; las zonas tienen nombres largos: "johnny", "baul")
	if es_casilla:
		r = r.grow(3)
	var p := Panel.new()
	p.name = "luz_" + nombre
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(p)
	p.position = r.position
	p.size = r.size
	for de_encima in [false, true]:
		var e := StyleBoxFlat.new()
		if rojo:
			e.bg_color = Color("#5c1a1f") if de_encima else Color("#3a1216")
			e.border_color = Color("#d64541")
		else:
			e.bg_color = Color(Tema.AMARILLO, 0.22 if de_encima else 0.08)
			e.border_color = Tema.AMARILLO
		e.set_border_width_all(4 if de_encima else (3 if rojo or es_casilla else 2))
		e.set_corner_radius_all(int(r.size.x / 2.0) if nombre == "johnny" else 4)
		p.set_meta("encima" if de_encima else "normal", e)
	p.add_theme_stylebox_override("panel", p.get_meta("normal"))
	match que:
		"tirar": zona_roja(p, clave)
		"usar": cartel(p, [Idioma.t("Usar")], 0.0)
		"guardar": cartel(p, [Idioma.t("Suelta aquí"), Idioma.t("para guardarlo en el baúl")], r.size.y / 2.0 - 28.0)
		"sacar": cartel(p, [Idioma.t("Suelta aquí"), Idioma.t("para sacar uno") if clave[0] == "b" else Idioma.t("para sacarla")],
			r.size.y / 2.0 - 28.0)


# La zona roja de tirar (encima de la ficha): una flecha que baja al suelo y lo que se tira, que se queda a tus pies
func zona_roja(p: Panel, clave: String) -> void:
	var rojo := Color("#d64541")
	var flecha := Control.new()
	flecha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flecha.draw.connect(func():
		Formas.poligono(flecha, PackedVector2Array([Vector2(-14, 0), Vector2(14, 0), Vector2(14, 32), Vector2(30, 32),
			Vector2(0, 62), Vector2(-30, 32), Vector2(-14, 32)]), rojo)
		flecha.draw_rect(Rect2(-46, 74, 92, 4), rojo))
	p.add_child(flecha)
	flecha.position = Vector2(p.size.x / 2.0, 126)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 0)
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(caja)
	caja.position = Vector2(12, 226)
	var ancho := p.size.x - 24.0
	var claro := Color("#ffc4be")
	renglon(caja, Idioma.t("Suelta aquí"), claro, HORIZONTAL_ALIGNMENT_CENTER, ancho).theme_type_variation = "Titulo"
	renglon(caja, Idioma.t("para tirarlo al suelo"), claro, HORIZONTAL_ALIGNMENT_CENTER, ancho)
	espacio(caja, 18)
	renglon(caja, que_se_tira(clave), Color("#e6dec8"), HORIZONTAL_ALIGNMENT_CENTER, ancho)
	renglon(caja, Idioma.t("se queda a tus pies"), Tema.GRIS, HORIZONTAL_ALIGNMENT_CENTER, ancho)
	if clave[0] == "p":
		renglon(caja, Idioma.t("y la de repuesto pasa a la mano"), Tema.GRIS, HORIZONTAL_ALIGNMENT_CENTER, ancho)


# Lo que se tira al soltar en la zona roja, con cuántos: «Escopeta», «Trapo ×2», «24 balas»...
func que_se_tira(clave: String) -> String:
	var i := clave.substr(1).to_int()
	match clave[0]:
		"g": return Objetos.nombre(partida.armas_guardadas[i])
		"p": return Objetos.nombre(partida.johnny.huecos["cuerpo" if i == 0 else "fuego"])
		"m":
			var c: Array = Objetos.casillas(partida.mochila)[i]
			return Objetos.nombre(c[0]) + (" ×%d" % c[1] if c[1] > 1 else "")
		"u":
			var h: Array = partida.johnny.huecos_municion()[i]
			return cuenta_municion(h[0], h[1]) if h[1] > 1 else Armas.municion_nombre(h[0])
		"l", "e":
			var n: int = partida.lanzables.cuantos_en(clave)
			return nombre_lanzable(partida.lanzables.clave_en(clave)) + (" ×%d" % n if n > 1 else "")
	return ""


# Un cartelito oscuro en medio de un sitio encendido, a la altura "y": la primera línea en amarillo y las demás en
# blanco
func cartel(padre: Control, lineas: Array, y: float) -> void:
	var c := PanelContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var e := StyleBoxFlat.new()
	e.bg_color = Color("#141119")
	e.border_color = Tema.AMARILLO
	e.set_border_width_all(2)
	e.set_corner_radius_all(4)
	e.set_content_margin_all(6)
	c.add_theme_stylebox_override("panel", e)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 0)
	c.add_child(caja)
	for k in lineas.size():
		var t := Label.new()
		t.text = lineas[k]
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.add_theme_color_override("font_color", Tema.AMARILLO if k == 0 else Tema.TINTA)
		caja.add_child(t)
	padre.add_child(c)
	c.position = Vector2(((padre.size.x - c.get_combined_minimum_size().x) / 2.0), y).floor()


# Mientras se arrastra (la tapa lo pregunta cada vez que se mueve el dedo): el sitio encendido que hay debajo crece un
# poco y el de antes vuelve a su tamaño. Se puede soltar en cualquier sitio: si ahí no vale, vuelve a su casilla
func mirar(donde: Vector2, _datos: Variant) -> bool:
	var nuevo := sitio_en(en_lienzo(donde), encendidos)
	if not is_instance_valid(capa) or capa.get_node_or_null(NodePath("luz_" + nuevo)) == null:
		nuevo = ""
	if nuevo != encima:
		crecer(encima, false)
		crecer(nuevo, true)
		encima = nuevo
	return true


# Un punto de la tapa (la pantalla) en el lienzo
func en_lienzo(donde: Vector2) -> Vector2:
	return lienzo.get_global_transform().affine_inverse() * (tapa.get_global_transform() * donde)


# El sitio que hay en ese punto del lienzo ("" ninguno). Si hay varios (una casilla del baúl, dentro de su mitad), el
# primero de "validos" (donde se puede soltar) o, si no, el primero
func sitio_en(punto: Vector2, validos := {}) -> String:
	var primero := ""
	for s in sitios:
		if s[1].has_point(punto):
			if s[0] in validos:
				return s[0]
			if primero == "":
				primero = s[0]
	return primero


# Con el dedo encima, un sitio encendido se ilumina más y, si es una casilla, crece un poco (y al irse, vuelve)
func crecer(nombre: String, si: bool) -> void:
	if nombre == "" or not is_instance_valid(capa):
		return
	var marco: Panel = capa.get_node_or_null(NodePath("luz_" + nombre))
	if marco == null:
		return
	marco.add_theme_stylebox_override("panel", marco.get_meta("encima" if si else "normal"))
	if nombre.length() > 3:
		return
	for s in sitios:
		if s[0] == nombre and is_instance_valid(s[2]):
			for n in [marco, s[2]]:
				if n.has_meta("crece"):
					n.get_meta("crece").kill()
				n.pivot_offset = n.size / 2.0
				var t: Tween = n.create_tween()
				t.tween_property(n, "scale", Vector2(1.12, 1.12) if si else Vector2.ONE, 0.08)
				n.set_meta("crece", t)


# Al soltar: se mira en qué sitio ha caído y, en cuanto Godot acaba de soltar, se hace lo suyo (soltar_en)
func soltar(donde: Vector2, _datos: Variant) -> void:
	var clave: String = arrastre.get("clave", "")
	arrastre = {}
	soltar_en.call_deferred(clave, sitio_en(en_lienzo(donde), encendidos), tapa.get_global_transform() * donde)


# Suelta lo de la casilla "clave" en el sitio "a_donde": si se puede, se hace lo mismo que con el botón de la ficha
# (sonando «soltar» en vez de «cambiar»); si no, vuelve a su casilla desde "punto" (donde se ha soltado). Las pruebas
# la llaman sin arrastrar
func soltar_en(clave: String, a_donde: String, punto := Vector2.INF) -> void:
	if clave == "" or not abierto in ["inventario", "baul"]:
		apagar()
		return
	var que: String = destinos(clave).get(a_donde, "")
	var mal := a_donde != "" and not a_donde in propios(clave)
	apagar()
	if que == "":
		volver(clave, mal, punto)
		return
	sel = clave
	con_dedo = true
	match que:
		"poner":
			if clave[0] == "p":   # la de la mano, a su repuesto: se pone la de repuesto
				sel = "g%d" % partida.armas_guardadas.find(partida.repuesto("cuerpo" if clave == "p0" else "fuego"))
			poner_guardada()
		"tirar": tirar(true)
		"usar": usar(true)
		"mover": mover_lanzable(a_donde if clave[0] == "l" and a_donde[0] == "l" else otro_lanzable(a_donde))
		"guardar": guardar()
		"sacar": sacar()
		"colocar": colocar_en(clave, a_donde)
	con_dedo = false


# Ese sitio ("l1", "e3") si hay un montón de arrojables en él, o "" si está vacío
func otro_lanzable(a_donde: String) -> String:
	return a_donde if partida.lanzables.clave_en(a_donde) != "" else ""


# Apaga los sitios encendidos y quita la tapa (al soltar, o si se corta el arrastre)
func apagar() -> void:
	arrastre = {}
	encendidos = {}
	crecer(encima, false)
	encima = ""
	for n in [capa, tapa]:
		if is_instance_valid(n):
			n.queue_free()
	capa = null
	tapa = null


# Lo que no se puede soltar ahí vuelve volando a su casilla y, si se había soltado en otro sitio ("mal"), suena «no» y
# la casilla tiembla
func volver(clave: String, mal: bool, punto := Vector2.INF) -> void:
	if mal:
		Sonido.tocar("no")
	var b: Control = lienzo.get_node_or_null(NodePath(clave)) if clave != "" and is_instance_valid(lienzo) else null
	if b == null:
		return
	var llegar := func():
		if not is_instance_valid(b):
			return
		for h in b.get_children():
			h.modulate.a = 1.0
		if mal:
			temblar(b)
	var d: TextureRect = b.get_meta("dibujo") if b.has_meta("dibujo") else null
	if d == null or punto == Vector2.INF:
		llegar.call()
		return
	var vuela := estampa(d.texture, d.size)
	lienzo.add_child(vuela)
	vuela.global_position = punto - d.size / 2.0
	var t := vuela.create_tween()
	t.tween_property(vuela, "global_position", d.global_position, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_callback(func():
		vuela.queue_free()
		llegar.call())


# Si el arrastre se corta sin soltar en la tapa (al soltar fuera de la ventana...), lo levantado vuelve a su casilla
func _process(_delta: float) -> void:
	if not arrastre.is_empty() and not get_viewport().gui_is_dragging():
		var clave: String = arrastre.clave
		apagar()
		volver(clave, false)
