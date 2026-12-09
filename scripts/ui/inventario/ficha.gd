# Inventario, pieza 7 de 9: la ficha de la derecha del inventario (el arma con sus barras, el objeto, la munición,
# el arrojable) y la línea de teclas de abajo.

extends "res://scripts/ui/inventario/banco.gd"


# ── Inventario: la ficha ──


# La ficha de lo elegido, a la derecha, con sus botones debajo, y la línea de ayuda de abajo (con lo que hacen X e Y
# con lo elegido). Es lo que cambia al moverse la marca: se quita la de antes (ya, para que no haya dos «nota») y se
# pinta la nueva. En el baúl y en el banco, la suya (pintar_ficha_baul y pintar_ficha_banco)
func pintar_ficha() -> void:
	if abierto == "baul":
		pintar_ficha_baul()
		return
	if abierto == "banco":
		pintar_ficha_banco()
		return
	if viva:
		lienzo.remove_child(viva)
		viva.queue_free()
	viva = Control.new()
	viva.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lienzo.add_child(viva)
	# la ficha, en una hoja de papel cuadriculado con su clip (M100; antes, el marco oscuro de marco_ficha): el clip
	# sobresale por arriba
	var papel := estampa(PAPEL, PAPEL.get_size() * 2.0)
	viva.add_child(papel)
	papel.position = Vector2(FICHA.position.x, FICHA.end.y - papel.size.y) - ORIGEN   # (el clip sobresale por arriba)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 0)
	caja.custom_minimum_size.x = ANCHO_FICHA
	viva.add_child(caja)
	caja.position = Vector2(630, 158) - ORIGEN
	asegurar_sel()
	# lo de cada cosa: la cabeza de la ficha y lo de debajo, lo que hace ("que") y sus botones ([nombre, texto, al
	# pulsar, apagado])
	var i := sel.substr(1).to_int()
	var d: Dictionary
	match sel[0]:
		"p": d = ficha_arma(caja, partida.johnny.huecos["cuerpo" if i == 0 else "fuego"], true)
		"g": d = ficha_arma(caja, partida.armas_guardadas[i], false)
		"m": d = ficha_objeto(caja, Objetos.casillas(partida.mochila)[i])
		"u": d = ficha_municion(caja, partida.johnny.huecos_municion()[i])
		_: d = ficha_lanzable(caja, sel)   # ("l" a mano y "e" de repuesto)
	poner_mover(d)
	espacio(caja, 8)
	var texto := nota_de(d.que)
	var nota := renglon(caja, texto[0], texto[1], HORIZONTAL_ALIGNMENT_LEFT)
	nota.name = "nota"   # (las pruebas la leen)
	aviso = ""
	# los botones, abajo del todo; el principal, con las letras amarillas
	var botones := VBoxContainer.new()
	botones.add_theme_constant_override("separation", 4)
	botones.custom_minimum_size.x = 206
	viva.add_child(botones)
	var atajos := {}   # lo que hacen X e Y con lo elegido, para la línea de ayuda
	for b in d.botones:
		var pulsar := boton(botones, b[0], b[1], b[2],
			"BotonRojo" if b[0] in ["tirar", "destruir"] else "")   # no-tr
		pulsar.disabled = b[3]
		if b[0] in PRINCIPALES:
			for c in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
				pulsar.add_theme_color_override(c, Tema.AMARILLO)
		if not b[3] and (b[0] in PRINCIPALES or b[0] == "tirar"):   # (sin atajo: «Destruir», para no destruir nada sin querer, y «Mover»)
			atajos["X" if b[0] == "tirar" else "Y"] = Idioma.t("tirar") if b[0] == "tirar" else Idioma.minusculas(b[1], true)
	botones.position = Vector2(634, 572 - botones.get_combined_minimum_size().y) - ORIGEN
	# Si en este idioma lo que hace (más largo que en español: ruso, alemán) llegaría a los botones, se achica la letra
	# (hasta 12) hasta que quepa
	var libre := (572.0 - botones.get_combined_minimum_size().y) - (158.0 + caja.get_combined_minimum_size().y - nota.get_combined_minimum_size().y) - 4.0
	var cortes := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE   # (los del texto que se parte solo)
	var tam := 16
	while tam > 12 and Tema.FUENTE.get_multiline_string_size(texto[0], HORIZONTAL_ALIGNMENT_LEFT, ANCHO_FICHA, tam, -1, cortes).y > libre:
		tam -= 1
	if tam < 16:
		nota.add_theme_font_size_override("font_size", tam)
	# sobre el papel, todo en tinta oscura y sin contorno: lo claro, marrón casi negro; lo amarillo, óxido; lo rojo, rojo
	# oscuro, y lo gris, marrón (los de encima de la madera del banco)
	for t in caja.find_children("*", "Label", true, false):
		var c: Color = t.get_theme_color("font_color")
		t.add_theme_color_override("font_color", {Tema.AMARILLO: ACENTO_BANCO, Tema.ROJO: Color("#a3161a"),
			Tema.GRIS: GRIS_BANCO}.get(c, TINTA_BANCO))
		t.add_theme_constant_override("outline_size", 0)
	pintar_ayuda(atajos)


# La línea de ayuda de abajo: los botones del mando (A elegir, lo que hacen X e Y con lo elegido —"atajos"— y B
# cerrar) y, a la derecha, que también va con el ratón o el dedo. Solo en el inventario: el baúl y el banco ya no la
# llevan (11 nov)
func pintar_ayuda(atajos: Dictionary) -> void:
	var ayuda := HBoxContainer.new()
	ayuda.add_theme_constant_override("separation", 5)
	viva.add_child(ayuda)
	ayuda.position = Vector2(118, 598) - ORIGEN
	var partes := [["A", Idioma.t("elegir")]]
	for k in ["X", "Y"]:
		if k in atajos:
			partes.append([k, atajos[k]])
	partes.append(["B", Idioma.minusculas(Idioma.t("Cancelar"), true) if llevando != "" else Idioma.t("cerrar")])   # (llevando algo con «Mover», B lo deja)
	for p in partes:
		ayuda.add_child(tecla(p[0]))
		var t := Label.new()
		t.text = p[1]
		t.add_theme_color_override("font_color", Tema.GRIS)
		ayuda.add_child(t)
		var hueco := Control.new()
		hueco.custom_minimum_size.x = 11
		ayuda.add_child(hueco)
	rotulo(viva, Idioma.t("Ratón o dedo: tocar o arrastrar"), 842, 599,
		Tema.GRIS, HORIZONTAL_ALIGNMENT_RIGHT)


# Lo de arriba de la ficha: el dibujo grande, el nombre y, debajo, qué es
func cabeza(caja: VBoxContainer, icono: String, nombre: String, que_es: String) -> void:
	var grande := Panel.new()
	grande.custom_minimum_size = Vector2(96, 96)
	grande.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grande.add_theme_stylebox_override("panel", estilo(Tema.AMARILLO, false, false))
	caja.add_child(grande)
	dibujo(grande, icono, Vector2(96, 96), 0.0)
	espacio(caja, 4)
	renglon(caja, nombre, Color("#e6dec8")).theme_type_variation = "Titulo"
	# El «qué es» va en una sola línea: si en este idioma no cabe a tamaño 16 (ruso: «Дальний бой · Необычное · В руках»),
	# se achica la letra (hasta 12) en vez de pasar a dos líneas, que taparían lo de debajo
	var linea := renglon(caja, que_es, Tema.GRIS)
	var tam := 16
	while tam > 12 and Tema.FUENTE.get_string_size(que_es, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x > ANCHO_FICHA:
		tam -= 1
	if tam < 16:
		linea.add_theme_font_size_override("font_size", tam)


# La ficha de un arma ("puesta": la de la mano; si no, la de repuesto): si es de fuego, lo que le queda en el cargador
# (con sus balitas) y en la reserva; las barras, lo que hace y sus botones. La de la mano se puede tirar si lleva otra de
# repuesto (que pasa a la mano)
func ficha_arma(caja: VBoxContainer, id: String, puesta: bool) -> Dictionary:
	var johnny: Node2D = partida.johnny
	if id == "":   # el hueco de fuego vacío: nada que tirar ni que mejorar
		cabeza(caja, Objetos.icono(id), Objetos.nombre(id), Idioma.t("A distancia"))
		return {"que": Idioma.t("La pistola se ha quedado en el baúl y no llevas otra arma a distancia. Sácala de allí para volver a disparar."),
			"botones": []}
	var w: Dictionary = johnny.arma_de(id)
	cabeza(caja, Objetos.icono(id), Objetos.nombre(id), familia_nombre(id))
	renglon(caja, Armas.texto_partidas(johnny.quedan_de(id)), Tema.ROJO if johnny.quedan_de(id) <= 0 else Tema.AMARILLO)
	if w.tipo == "fuego":
		var tipo := Armas.municion(id)
		espacio(caja, 4)
		if w.has("deposito"):
			renglon(caja, Idioma.t("Depósito: %d de %d s") % [ceili(carga(id)), roundi(w.deposito)], Tema.TINTA)
		else:
			balitas(caja, tipo, roundi(carga(id)), w.cargador)
			renglon(caja, Idioma.t("Cargador %d de %d") % [roundi(carga(id)), w.cargador], Tema.TINTA)
		renglon(caja, Idioma.t("Reserva: %s") % cuenta_municion(tipo, johnny.cuanta(tipo)), Tema.GRIS)
	espacio(caja, 8)
	for b in barras(w):
		barra(caja, b[0], b[1])
	var que: String = que_hace(id)
	if not puesta:
		return {"que": que, "botones": [["poner", Idioma.t("Ponérmela"), poner_guardada, false],
			["tirar", Idioma.t("Tirar al suelo"), tirar, false]]}
	var otra: String = partida.repuesto(w.tipo)
	if otra != "":
		que += " " + Idioma.t("Si la tiras, la de repuesto pasa a la mano.")
	return {"que": que, "botones": [["tirar", Idioma.t("Tirar al suelo"), tirar, otra == ""]]}


# Las barras de la ficha de un arma, de 1 a 10 (con los talentos y la skin ya contados: johnny.arma_de): cuánto pega
# cada golpe (o cada segundo, las de depósito), lo rápido que ataca, hasta dónde llega y lo rápido que recarga; las de
# cuerpo a cuerpo, en vez de recargar, lo ancho que barren. La barra llena: 40 de daño, 8 ataques por segundo, el
# alcance del bate (cuerpo a cuerpo) o de la pistola, y el barrido de la fregona
func barras(w: Dictionary) -> Array:
	var lista := [[Idioma.t("Daño"), w.dano * w.get("perdigones", 1) / 4.0],
		[Idioma.t("Cadencia"), 10.0 if w.has("deposito") else w.ritmo / 0.8]]
	if w.tipo == "cuerpo":
		lista.append([Idioma.t("Alcance"), w.alcance / 7.0])
		lista.append([Idioma.t("Empuje"), w.arco / 14.0])
	else:
		lista.append([Idioma.t("Alcance"), w.alcance / 42.0])
		lista.append([Idioma.t("Recarga"), 10.0 - w.recarga * (w.cargador if w.cartucho else 1) * 3.0])   # (la escopeta, uno a uno)
	return lista.map(func(b): return [b[0], clampi(ceili(b[1]), 1, 10)])


# Una barra de la ficha: su nombre y 10 cuadraditos, llenos los que diga "valor"
func barra(caja: VBoxContainer, nombre: String, valor: int) -> void:
	var hilera := HBoxContainer.new()
	hilera.add_theme_constant_override("separation", 0)
	if Idioma.actual == "zh_CN":
		hilera.custom_minimum_size.y = 20   # (los hanzi llenan la línea entera: sin esto, las filas se tocan)
	caja.add_child(hilera)
	var t := Label.new()
	t.text = nombre
	hilera.add_child(t)
	t.custom_minimum_size.x = maxf(96.0, t.get_minimum_size().x + 6.0)   # (el nombre más largo, «Перезарядка», no se pega a los cuadros)
	var cuadros := Control.new()
	cuadros.custom_minimum_size = Vector2(109, 9)
	cuadros.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cuadros.draw.connect(func():
		for i in 10:
			var r := Rect2(i * 11, 0, 8, 9)
			cuadros.draw_rect(r, color_barra(valor) if i < valor else Color("#332e3a"))
			cuadros.draw_rect(r, Tema.LINEA, false, 1.0))
	hilera.add_child(cuadros)


# Las balitas del cargador, una por bala (las gastadas, apagadas); los cartuchos, con su dibujo
func balitas(caja: VBoxContainer, tipo: String, llenas: int, total: int) -> void:
	var tex: Texture2D = load("res://assets/ui/iconos/%s.png" % ("cartucho" if tipo == "cartuchos" else "bala"))
	var paso := mini(7, floori(ANCHO_FICHA / total))
	var hilera := Control.new()
	hilera.custom_minimum_size = Vector2(total * paso - 2, 12)
	hilera.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	hilera.draw.connect(func():
		for i in total:
			hilera.draw_texture(tex, Vector2(i * paso, 1), Color.WHITE if i < llenas else Color(0.35, 0.35, 0.4, 0.8)))
	caja.add_child(hilera)


# La ficha de una casilla de la mochila ([id, cuántos]): lo de curar se usa; lo demás, solo se lleva (hasta el 25 oct
# decía para qué recetas del banco de trabajo servía; ahora las piezas dicen para qué armas son, que_pieza)
func ficha_objeto(caja: VBoxContainer, c: Array) -> Dictionary:
	var id: String = c[0]
	var curar := id in Objetos.USABLES
	cabeza(caja, Objetos.icono(id), Objetos.nombre(id),
		Idioma.t("Para curar") if curar else Idioma.t("Material de fabricación · Mejora armas") if id in Objetos.PIEZAS else Idioma.t("Objeto · Común"))
	if c[1] > 1:
		renglon(caja, Idioma.t("Llevas %d") % c[1], Tema.TINTA)
	if curar:
		var cura := (Idioma.t("Te devuelve un tercio de vida perdido y te cura %d.") if Objetos.USABLES[id].get("tercio", false)
			else Idioma.t("Te cura %d de vida, sin pasar del tercio en el que estás.")) % partida.cura_de(id)
		return {"que": cura + " " + Idioma.t("Sin abrir el inventario, se usa con la tecla %s. Se llevan como mucho %d. Si caes, se pierde (en el baúl queda a salvo).") %
				[Controles.tecla_de(Objetos.USABLES[id].accion), Objetos.TOPE[id]],
			"botones": [["usar", Idioma.t("Usar"), usar, false], ["tirar", Idioma.t("Tirar al suelo"), tirar, false],
				["destruir", Idioma.t("Destruir"), destruir, false]]}
	return {"que": que_pieza(id) + Idioma.t("Si caes, se pierde (en el baúl queda a salvo)."),
		"botones": [["tirar", Idioma.t("Tirar al suelo"), tirar, false], ["destruir", Idioma.t("Destruir"), destruir, false]]}


# La ficha de un hueco de munición ([tipo, cuánta]): cuánta lleva y quién la gasta. La gasolina, el ácido y las
# baterías se tiran de uno en uno; las balas, el hueco entero en una caja
func ficha_municion(caja: VBoxContainer, h: Array) -> Dictionary:
	var tipo: String = h[0]
	var m: Dictionary = Armas.MUNICION[tipo]
	cabeza(caja, m.icono, Armas.municion_nombre(tipo), Idioma.t("Munición"))
	renglon(caja, Idioma.t("%d en este hueco · llevas %d") % [h[1], partida.johnny.cuanta(tipo)], Tema.TINTA)
	var que := Idioma.t("La gastan %s (caben %d en cada hueco). Al tirarlo, el hueco entero se queda en el suelo en una caja.") % [
		Armas.municion_para(tipo), m.hueco]
	if tipo in Objetos.NOMBRES:   # la gasolina, el bidón de ácido y la batería
		que = Idioma.t("Llena %s (caben %d en cada hueco). Se tira de uno en uno.") % [Armas.municion_para(tipo), m.hueco]
	return {"que": que, "botones": [["tirar", Idioma.t("Tirar al suelo"), tirar, false],
		["destruir", Idioma.t("Destruir"), destruir, false]]}


# La ficha de un montón de arrojables ("l1" a mano o "e3" de repuesto): cuántos quedan y lo que hace; se pasa de la mano
# al repuesto y al revés, y se tiran al suelo como las armas (15 nov, lo pidió el dueño)
func ficha_lanzable(caja: VBoxContainer, sitio: String) -> Dictionary:
	var lz: Lanzables = partida.lanzables
	var k := lz.clave_en(sitio)
	var a_mano := sitio.begins_with("l")
	cabeza(caja, icono_lanzable(k), nombre_lanzable(k), Idioma.t("Lanzable"))
	var todos := lz.total(Lanzables.tipo_de(k))   # (de ese tipo, en todos sus montones)
	var quedan: String
	if todos > lz.cuantos_en(sitio):
		quedan = Idioma.t("Te quedan %d de %d · %d en total") % [lz.cuantos_en(sitio), lz.maximo(k), todos]
	else:
		quedan = Idioma.t("Te quedan %d de %d") % [lz.cuantos_en(sitio), lz.maximo(k)]
	renglon(caja, quedan, Tema.TINTA)
	renglon(caja, Armas.texto_partidas(lz.quedan_de(k)), Tema.ROJO if lz.quedan_de(k) <= 0 else Tema.AMARILLO)
	var que: String = que_hace(k)
	if a_mano:
		que += " " + (Idioma.t("Es lo que lanzas ahora.") if sitio == "l%d" % lz.elegido else Idioma.t("Con F lo eliges para lanzarlo."))
		if lz.relevo(k) >= 0:
			que += " " + Idioma.t("Cuando se acabe, entra otro montón de los de repuesto.")
		if Lanzables.REPUESTO <= 0:   # (13 nov: ya no hay repuesto al que pasarlo)
			return {"que": que, "botones": [["tirar", Idioma.t("Tirar al suelo"), tirar, false]]}
		return {"que": que, "botones": [["al_repuesto", Idioma.t("Al repuesto"), mover_lanzable,
			lz.repuesto.size() >= Lanzables.REPUESTO], ["tirar", Idioma.t("Tirar al suelo"), tirar, false]]}
	var j := sitio.substr(1).to_int()
	if lz.mano_llena_de(j):
		que += " " + Idioma.t("Ya llevas a mano un montón lleno de estos: entrará cuando se acabe.")
	elif k in lz.mano:
		que += " " + Idioma.t("«A la mano» llena con estos el montón que llevas a mano.")
	elif lz.mano.size() >= Lanzables.MANO:
		que += " " + Idioma.t("«A la mano» lo cambia por %s, que pasa aquí.") % Idioma.minusculas(nombre_lanzable(lz.tipo))
	return {"que": que, "botones": [["a_la_mano", Idioma.t("A la mano"), mover_lanzable, lz.mano_llena_de(j)],
		["tirar", Idioma.t("Tirar al suelo"), tirar, false]]}
