# Inventario, pieza 6 de 9: el banco de trabajo (su pantalla, su ficha y mejorar).

extends "res://scripts/ui/inventario/baul.gd"


# ── Banco de trabajo ──
# Al arrimarse al banco del taller (parte 5 de la tienda y las piezas): sube de calidad las armas y los paquetes de
# arrojables, de uno en uno y nivel a nivel (Normal → Poco común → Rara → Épica), gastando piezas de su familia
# (Armas.pieza; lo que cuesta cada nivel, Armas.coste). Valen las piezas de la mochila y las del baúl
# (se gastan primero las de la mochila, que son las que se pierden si cae). Se parece al baúl: arriba, las piezas que
# tiene; a la izquierda, sus armas y sus arrojables (las casillas de siempre: "p", "g", "l" y "e"); a la derecha, las
# armas y los paquetes del baúl ("q": su sitio en "baul_equipo"); abajo, la ficha de lo elegido, con lo que gana, lo que
# cuesta y «Mejorar». Aquí no se arrastra nada


# Cómo se titula cada familia de piezas, arriba (las frases con cuántas piezas, en cuantas_piezas)
# [traducir]
const PIEZAS_TITULO := {"pieza_cuerpo": "Cuerpo a cuerpo", "pieza_distancia": "A distancia",
	"pieza_especial": "Especiales", "pieza_arrojable": "Lanzables"}


# [/traducir]


func pintar_banco(columna: VBoxContainer) -> Control:
	var s := Guardado.cargar()
	var johnny: Node2D = partida.johnny
	var lz: Lanzables = partida.lanzables
	asegurar_sel()
	preparar_lienzo(columna)
	# el fondo: el banco de frente, con su tablero perforado y el cajón (de GPT, tools/muebles_gpt.py; 12 nov, antes el
	# recuadro gris). Lo de encima del tablero va en oscuro (TINTA_BANCO); la ficha, en su recuadro, como siempre
	var fondo_banco := TextureRect.new()
	fondo_banco.texture = FONDO_BANCO
	fondo_banco.size = lienzo.custom_minimum_size
	fondo_banco.stretch_mode = TextureRect.STRETCH_SCALE
	fondo_banco.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fondo_banco.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fondo_banco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lienzo.add_child(fondo_banco)
	# (el título, claro y con su contorno, como siempre: va sobre la barra de metal de arriba)
	rotulo(lienzo, Idioma.t("Banco de trabajo"), 480, 26, Color("#e6dec8"), HORIZONTAL_ALIGNMENT_CENTER).theme_type_variation = "Titulo"
	# arriba, las piezas que tiene (las pinta la ficha, que enciende las que gasta lo elegido)
	rotulo(lienzo, Idioma.t("Materiales"), 64, 66, TINTA_BANCO)   # (antes «Tus piezas», 11 nov)
	raya(Rect2(64, 146, 832, 2), RAYA_BANCO)
	# a la izquierda, lo que lleva: sus armas (de cada tipo, la de la mano y la de repuesto) y sus arrojables
	rotulo(lienzo, Idioma.t("Lo que llevas"), 64, 156, TINTA_BANCO)
	rotulo(lienzo, Idioma.t("Armas"), 64, 180, ACENTO_BANCO)
	rotulo(lienzo, Idioma.t("Lanzables"), en_fila(5, 0).position.x, 180, ACENTO_BANCO)
	for i in 2:
		var tipo: String = ["cuerpo", "fuego"][i]
		var id: String = johnny.huecos[tipo]
		casilla_inv(en_fila(i * 2, 202), "p%d" % i, Objetos.icono(id), carga_corta(id), borde(id), 8.0)
		var otra: String = partida.repuesto(tipo)
		if otra != "":
			casilla_inv(en_fila(i * 2 + 1, 202), "g%d" % partida.armas_guardadas.find(otra), Objetos.icono(otra),
				carga_corta(otra), borde(otra), 8.0)
		else:
			casilla_inv(en_fila(i * 2 + 1, 202))
	for i in Lanzables.MANO:
		arrojable(en_fila(5 + i, 202), "l%d" % i, lz.mano[i] if i < lz.mano.size() else "", 8.0)
	raya(Rect2(452, 156, 2, 138), RAYA_BANCO)
	# a la derecha, las armas y los paquetes del baúl (los objetos no se mejoran), con el color de su calidad. Caben en
	# el alto de 2 filas (M105, 15 nov: la ficha va justo debajo, dentro del tablero); si hay más, las casillas se hacen
	# más pequeñas
	var equipo: Array = s.baul_equipo
	var filas := maxi(2, ceili(equipo.size() / 8.0))
	var paso := mini(46, floori(96.0 / filas))
	rotulo(lienzo, Idioma.t("En el baúl"), MITAD, 156, TINTA_BANCO)
	rotulo(lienzo, Idioma.t("Armas y lanzables"), MITAD, 180, ACENTO_BANCO)
	for i in filas * 8:
		var r := Rect2(MITAD + (i % 8) * paso, 202 + floori(i / 8.0) * paso, paso - 4, paso - 4)
		if i < equipo.size():
			var e: Dictionary = equipo[i]
			casilla_inv(r, "q%d" % i, Objetos.icono(e.id), str(int(e.n)) if e.has("n") else "", Armas.color(int(e.calidad)),
				8.0)
		else:
			casilla_inv(r)
	# (la frase de debajo, «No tienes armas ni arrojables guardados», ya no sale: 11 nov)
	# debajo, el marco de la ficha y «Cerrar» (el botón de mejorar va con la ficha). Dentro del tablero claro (M105, 15
	# nov: antes, más abajo, 402-584, encima de la balda y del cajón)
	marco_ficha(lienzo, Rect2(64, 302, 832, 152))
	var salir := boton(lienzo, "cerrar", Idioma.t("Cerrar"), cerrar)
	salir.position = Vector2(600, 404) - ORIGEN
	salir.size = Vector2(280, 38)
	pintar_ficha()
	return lienzo.find_child(sel, false, false)


# La ficha de lo elegido en el banco, abajo, como la del baúl: el dibujo grande; el nombre, qué es y dónde está; lo que
# gana con el nivel de arriba y lo que cuesta (o por qué no se puede); y a la derecha, «Mejorar a...». Arriba, las
# piezas que tiene, con las que gasta lo elegido encendidas. Y la línea de ayuda de abajo
func pintar_ficha_banco() -> void:
	if viva:
		lienzo.remove_child(viva)
		viva.queue_free()
	viva = Control.new()
	viva.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lienzo.add_child(viva)
	asegurar_sel()
	var s := Guardado.cargar()
	var o := en_banco(s)
	var pieza := Armas.pieza(o.id)
	# cada familia, centrada en su cuarto de la fila (antes, pegadas a la izquierda: sobraba hueco a la derecha, 11 nov)
	for i in Objetos.PIEZAS.size():
		var p: String = Objetos.PIEZAS.keys()[i]
		var hay := Panel.new()
		hay.name = p
		hay.add_theme_stylebox_override("panel", estilo(Tema.AMARILLO if p == pieza else Color("#3d3647"), false, false))
		hay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		viva.add_child(hay)
		hay.size = Vector2(42, 42)
		dibujo(hay, Objetos.icono(p), hay.size, 8.0)
		var titulo := rotulo(viva, Idioma.t(PIEZAS_TITULO[p]), 0, 92, ACENTO_BANCO if p == pieza else TINTA_BANCO)
		var cuantas := rotulo(viva, Idioma.t("Tienes %d") % piezas(p, s), 0, 112, GRIS_BANCO)
		var ancho := 52.0 + maxf(titulo.get_minimum_size().x, cuantas.get_minimum_size().x)
		var x := roundf(64.0 + i * 208 + (208 - ancho) / 2.0)
		hay.position = Vector2(x, 92) - ORIGEN
		titulo.position.x = x + 52 - ORIGEN.x
		cuantas.position.x = x + 52 - ORIGEN.x
	var grande := Panel.new()
	grande.add_theme_stylebox_override("panel", estilo(Tema.AMARILLO, false, false))
	grande.mouse_filter = Control.MOUSE_FILTER_IGNORE
	viva.add_child(grande)
	grande.position = Vector2(80, 328) - ORIGEN   # (M105: la ficha, más arriba)
	grande.size = Vector2(100, 100)
	dibujo(grande, Objetos.icono(o.id), grande.size, 16.0)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 0)
	viva.add_child(caja)
	caja.position = Vector2(198, 310) - ORIGEN
	renglon(caja, Armas.nombre(o.id), Color("#e6dec8"), HORIZONTAL_ALIGNMENT_LEFT, ANCHO_NOTA).theme_type_variation = "Titulo"
	# (la línea de debajo del nombre, «Cuerpo a cuerpo · Normal · En la mano», ya no sale: 11 nov)
	# los lanzables se mejoran de uno en uno, y el mejorado va al baúl con los de su calidad nueva (M117, 16 nov)
	if o.has("k"):
		renglon(caja, Idioma.t("Te quedan %d de %d: se mejora uno y va al baúl") % [o.n, partida.lanzables.maximo(o.k)], Tema.TINTA,
			HORIZONTAL_ALIGNMENT_LEFT, ANCHO_NOTA)
	elif o.n > 0:
		var hay_baul: String = Idioma.t("Hay %d en el baúl: se mejora uno") % o.n if o.n > 1 else Idioma.t("Hay %d en el baúl") % o.n
		renglon(caja, hay_baul, Tema.TINTA, HORIZONTAL_ALIGNMENT_LEFT, ANCHO_NOTA)
	espacio(caja, 6)
	# lo que gana con el nivel de arriba (la Épica, lo que ya tiene) y lo que cuesta, o por qué no se puede
	var epica: bool = o.calidad >= Armas.CALIDADES.size() - 1
	var que := Armas.que_da(o.id, o.calidad)
	var arriba := ""
	if not epica:
		que = Idioma.t("Sube a %s") % Armas.que_da(o.id, o.calidad + 1)
		arriba = Armas.calidad_nombre(o.calidad + 1)
	var nota := renglon(caja, que if aviso == "" else aviso, Tema.TINTA if aviso == "" else Tema.AMARILLO,
		HORIZONTAL_ALIGNMENT_LEFT, ANCHO_NOTA)
	nota.name = "nota"   # (las pruebas la leen)
	aviso = ""
	var no := no_mejora(o, s)
	var coste := no
	if no == "":   # (solo lo que cuesta: ni lo que tienes ni lo que falta, 11 nov)
		coste = Idioma.t("Cuesta %s.") % cuantas_piezas(Armas.coste(o.id, o.calidad + 1), pieza)
	renglon(caja, coste, Tema.AMARILLO if no != "" else Tema.TINTA, HORIZONTAL_ALIGNMENT_LEFT, ANCHO_NOTA).name = "coste"
	var b := boton(viva, "mejorar", Idioma.t("Ya es Épica") if epica else Idioma.t("Mejorar a %s") % arriba, mejorar)
	b.disabled = no != ""
	for c in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		b.add_theme_color_override(c, Tema.AMARILLO)
	b.position = Vector2(600, 318) - ORIGEN
	b.size = Vector2(280, 40)
	# (sin la línea de las teclas de abajo: 11 nov)


# Lo que hay en la casilla elegida del banco: {id (el del arma o el tipo del arrojable), calidad, donde («En la mano»,
# «De repuesto», «A mano», «En el baúl»), n (cuántos hay en el montón; las armas, 0) y, si es un montón que lleva,
# k (su clave) y sitio ("l1", "e3"), o, si está en el baúl, equipo (su sitio en "baul_equipo"). De los arrojables se
# mejora uno (M117)}
func en_banco(s: Dictionary) -> Dictionary:
	var i := sel.substr(1).to_int()
	var johnny: Node2D = partida.johnny
	var lz: Lanzables = partida.lanzables
	match sel[0]:
		"p", "g":
			var id: String = johnny.huecos["cuerpo" if i == 0 else "fuego"] if sel[0] == "p" else partida.armas_guardadas[i]
			return {"id": id, "calidad": johnny.calidad(id), "n": 0, "donde": Idioma.t("En la mano") if sel[0] == "p" else Idioma.t("De repuesto")}
		"l", "e":
			var k := lz.clave_en(sel)
			return {"id": Lanzables.tipo_de(k), "calidad": Lanzables.calidad_de(k), "k": k, "sitio": sel,
				"n": lz.cuantos_en(sel), "donde": Idioma.t("A mano") if sel[0] == "l" else Idioma.t("De repuesto")}
	var e: Dictionary = s.baul_equipo[i]
	return {"id": e.id, "calidad": int(e.calidad), "equipo": i, "n": int(e.get("n", 0)), "donde": Idioma.t("En el baúl")}


# Por qué no se puede mejorar eso ("" si se puede): ya es Épica, le faltan piezas o (un lanzable) no hay sitio en el baúl
# para el mejorado, que va allí con los de su calidad nueva (M117; si es el último de su casilla del baúl, deja su sitio)
func no_mejora(o: Dictionary, s: Dictionary) -> String:
	if o.id == "":
		return Idioma.t("No llevas arma a distancia que mejorar.")
	if o.calidad >= Armas.CALIDADES.size() - 1:
		return Idioma.t("Ya es Épica: no se puede mejorar más.")
	var pieza := Armas.pieza(o.id)
	var cuesta: int = Armas.coste(o.id, o.calidad + 1)
	var hay := piezas(pieza, s)
	if hay < cuesta:
		return Idioma.t("Cuesta %s.") % cuantas_piezas(cuesta, pieza)   # (solo lo que cuesta, 11 nov)
	var lleno := Idioma.t("El baúl está lleno: haz sitio para poder mejorarlo.")
	if o.has("k") and Objetos.caben_arrojables(s, o.id, o.calidad + 1, partida.lanzables.quedan_de(o.k) + 1, true) < 1:
		return lleno
	if o.has("equipo") and o.n > 1 and Objetos.caben_arrojables(s, o.id, o.calidad + 1,
			Armas.quedan_de(s.baul_equipo[o.equipo]) + 1, s.baul_equipo[o.equipo].get("usada", false)) < 1:
		return lleno
	return ""


# Cuántas piezas de esa tiene: las de la mochila y las del baúl
func piezas(pieza: String, s: Dictionary) -> int:
	return partida.mochila.count(pieza) + int(s.baul.get(pieza, 0))


# «1 pieza especial», «6 piezas especiales»: una frase entera por familia, con su singular y su plural
func cuantas_piezas(n: int, pieza: String) -> String:
	match pieza:
		"pieza_cuerpo": return Idioma.n("%d material cuerpo a cuerpo", "%d materiales cuerpo a cuerpo", n) % n
		"pieza_distancia": return Idioma.n("%d material a distancia", "%d materiales a distancia", n) % n
		"pieza_especial": return Idioma.n("%d material especial", "%d materiales especiales", n) % n
	return Idioma.n("%d material lanzable", "%d materiales lanzables", n) % n


# Mejora lo elegido: gasta sus piezas (primero las de la mochila) y sube su calidad un nivel. Un arma que lleva cambia
# al momento (johnny.calidades); un arma del baúl, en su casilla. Los lanzables, de uno en uno (M117, 16 nov): el mejorado
# sale de su montón (el que lleva o el del baúl) y va al baúl, con los de su calidad nueva (Objetos.arrojables_al_baul). Suena, da un saltito y, la primera vez, el logro Manitas
func mejorar() -> void:
	var s := Guardado.cargar()
	var o := en_banco(s)
	if no_mejora(o, s) != "":
		Sonido.tocar("no")
		return
	var calidad: int = o.calidad + 1
	var pieza := Armas.pieza(o.id)
	var n: int = Armas.coste(o.id, calidad)
	while n > 0 and pieza in partida.mochila:
		partida.mochila.erase(pieza)
		n -= 1
	Guardado.cambiar(func(g):
		if n > 0:   # (las que faltan, del baúl)
			g.baul[pieza] -= n
			if g.baul[pieza] <= 0:
				g.baul.erase(pieza)
		# la durabilidad (Armas.nuevas): con la subida, una partida más que las que le quedaban
		if o.has("k"):   # uno del montón que lleva, al baúl (ha salido en esta partida: "usada")
			Objetos.arrojables_al_baul(g, o.id, calidad, 1, partida.lanzables.quedan_de(o.k) + 1, true)
		elif o.has("equipo") and o.n > 0:   # uno de la casilla del baúl, a la de su calidad nueva (si era el último, la deja)
			var e: Dictionary = g.baul_equipo[o.equipo]
			var q := Armas.quedan_de(e) + 1
			var usada: bool = e.get("usada", false)
			e.n = o.n - 1
			if e.n <= 0:
				g.baul_equipo.remove_at(o.equipo)
			Objetos.arrojables_al_baul(g, o.id, calidad, 1, q, usada)
		elif o.has("equipo"):
			g.baul_equipo[o.equipo].quedan = Armas.quedan_de(g.baul_equipo[o.equipo]) + 1
			g.baul_equipo[o.equipo].calidad = calidad)
	if o.has("k"):
		partida.lanzables.quitar(o.sitio, 1)
	if o.n > 0:   # (un lanzable: en el banco, la casilla del baúl donde ha entrado, la última de su clase: "q" y su sitio)
		var equipo: Array = Guardado.cargar().baul_equipo
		for j in equipo.size():
			if equipo[j].id == o.id and int(equipo[j].calidad) == calidad and int(equipo[j].get("n", 0)) > 0:
				sel = "q%d" % j
	elif not o.has("equipo"):
		partida.johnny.quedan[o.id] = partida.johnny.quedan_de(o.id) + 1
		partida.johnny.calidades[o.id] = calidad
		partida.johnny.avisar_arma()
	Sonido.tocar("gema")
	aviso = Idioma.t("¡Mejorado! Ahora es %s.") % Armas.nombre(o.id, calidad)
	salta = [sel]
	foco = "mejorar"
	pintar()
	partida.logros.cumplir("manitas")
	if calidad >= Armas.EPICA:
		partida.logros.cumplir("joya_corona")
