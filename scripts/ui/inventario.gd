# Las pantallas de las cosas de Johnny (en el JS, showInventario y showBaul de src/ui.js). El juego se para
# mientras están abiertas:
#   - Inventario (Tab, I o Select): Johnny grande en medio, de
#     frente, con su skin y el arma que tiene en la mano; a los lados, sus armas (a la izquierda las de cuerpo a cuerpo
#     y a la derecha las de distancia; arriba la de la mano y abajo la de repuesto: partida.llevar_arma), y debajo, los
#     3 arrojables a mano (lanzables.gd; desde el 13 nov no hay de repuesto) y, abajo del todo, el dinero, el mutágeno y el hueco de la llave (no están en el HUD). En medio, la mochila (8), la munición (8, por tipos:
#     Armas.MUNICION) y, abajo, las 2 casillas de las curas (Objetos.USABLES; son de
#     la mochila, pero van aparte y no ocupan casilla de «Objetos»). A la derecha, la ficha de lo elegido (qué es, el cargador, las
#     barras y qué hace) y sus botones: "Ponérmela" (las de repuesto), "Usar" (lo de curar:
#     Objetos.USABLES), "A la mano" y "Al repuesto" (los arrojables) y "Tirar al suelo" (los objetos, la gasolina,
#     los bidones de ácido y las baterías, de uno en uno; las balas, el hueco entero en una caja; los arrojables, de uno en
#     uno, con su calidad y su durabilidad; y las armas: la de la mano, solo si lleva otra de repuesto, que pasa a la mano). Con las flechas o el mando, la ficha sigue a la marca; A (o tocar)
#     la lleva al botón principal de la ficha (A dos veces y hecho), X (o Supr) tira, Y hace lo del botón principal y F
#     cambia el arrojable que se lanza.
#   - Baúl (al arrimarse a él en la sala de mantenimiento): la pantalla partida en
#     dos y se maneja como el inventario. A la izquierda, lo que lleva Johnny: sus armas y los arrojables a mano (solo
#     para verlos) y los objetos, la munición y los arrojables de repuesto. A la derecha, sus 32 casillas: los objetos
#     guardados, que ya no se pierden si Johnny cae. Abajo, la ficha de lo elegido
#     con su botón: «Guardar en el baúl» mete todo lo de esa casilla (también las vendas y el botiquín y todo el
#     hueco de munición, balas y cartuchos incluidos; con el baúl lleno, solo caben más de lo que ya tiene) y
#     «Sacar uno», un objeto de uno en uno (a la mochila o a la munición; la munición, la casilla entera de una vez:
#     Objetos.tanda). «Guardar todo» mete todo lo que se pueda menos la munición (17 nov, lo pidió el dueño: ni balas, ni
#     cartuchos, ni gasolina...; esa, de casilla en casilla). En cada casilla cabe lo de un
#     hueco de munición, un montón de curas o un montón de arrojables (Objetos.monton y monton_arrojables)
#   - Banco de trabajo (al arrimarse a él en el taller): como el baúl, pero para
#     subir de calidad las armas y los paquetes de arrojables, los que lleva y los del baúl, gastando piezas de su
#     familia (ver «Banco de trabajo», abajo).
#   - «Destruir» (el botón rojo de debajo de «Tirar al suelo»; en el baúl, bajo el botón principal): quita para siempre
#     la casilla elegida, entera: los objetos de la mochila y la munición (el hueco), y en el baúl, además, sus
#     objetos, armas y paquetes de arrojables (para hacer sitio). No se puede deshacer, así que pide confirmación: sale
#     en el centro la ventanita «¿Estás seguro?» (confirmar.gd) con lo que se perdería, y con Sí se destruye. Sin atajo
#     del mando y sin arrastrar. Las armas y los arrojables que
#     lleva Johnny no se destruyen (para eso, «Tirar al suelo»)
# Van con el ratón, con flechas + Intro o con el mando (A elige, B cierra). En el inventario y en el baúl, además, las
# cosas se arrastran con el ratón o el dedo (ver «arrastrar», abajo), y lo que llega a
# su sitio nuevo da un saltito (también con los botones y el mando).

extends "res://scripts/ui/inventario/arrastrar.gd"


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS   # funciona con el juego en pausa


func abrir(que: String, p: Node) -> void:
	partida = p
	abierto = que
	if que == "baul" and Guardado.cargar().baul_nuevo:   # (ya has visto lo recién comprado: se quita el «!» del baúl)
		Guardado.cambiar(func(g): g.baul_nuevo = false)
	sel = ""
	foco = ""
	aviso = ""
	llevando = ""
	salta = []
	salta_johnny = false
	pintar(true)


func cerrar() -> void:
	if abierto == "":
		return
	if get_viewport().gui_is_dragging():   # (si se cierra con algo levantado, se suelta sin más)
		get_viewport().gui_cancel_drag()
	arrastre = {}
	llevando = ""
	abierto = ""
	if fondo:
		fondo.queue_free()
		fondo = null
	cerrado.emit()


func pintar(entrar := false) -> void:
	if fondo:
		fondo.queue_free()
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
	columna.add_theme_constant_override("separation", 8)
	panel.add_child(columna)
	if entrar:
		panel.pivot_offset = panel.size / 2.0
		panel.scale = Vector2(0.9, 0.9)
		panel.resized.connect(func(): panel.pivot_offset = panel.size / 2.0)
		panel.create_tween().tween_property(panel, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var primero: Control
	match abierto:
		"inventario": primero = pintar_inventario(columna)
		"baul": primero = pintar_baul(columna)
		"banco": primero = pintar_banco(columna)
	# se queda marcado el mismo botón que antes (o el primero, si ya no está o se ha apagado)
	var marcado: Control = fondo.find_child(foco, true, false) if foco != "" else null
	if marcado == null or not marcado.focus_mode == Control.FOCUS_ALL or (marcado is BaseButton and marcado.disabled):
		marcado = primero
	if marcado:
		dar_foco.call_deferred(marcado)
	salta = []   # (los saltitos ya han empezado)
	salta_johnny = false


# Pone la marca en un botón (al pintar, o al tocar una casilla del inventario). La pone el juego, no el jugador: en el
# inventario no cambia lo elegido (seguir_marca). Si mientras tanto se ha vuelto a pintar, la de la pantalla quitada
# ya no cuenta
func dar_foco(c) -> void:   # (sin tipo: puede llegar ya borrado)
	if not is_instance_valid(c) or not is_instance_valid(fondo) or not fondo.is_ancestor_of(c):
		return
	moviendo_marca = true
	c.grab_focus()
	moviendo_marca = false


# ── Inventario: elegir y hacer ──


# Elige una casilla del inventario: se marca y la ficha enseña lo suyo
func elegir(clave: String) -> void:
	sel = clave
	asegurar_sel()
	for b in huecos_inv:
		marcar_hueco(b)
	pintar_ficha()


# Con las flechas o el mando, la ficha enseña lo de la casilla que tiene la marca, sin pulsar nada (con el ratón, al
# tocarla). Cuando la marca la pone el juego (dar_foco), no
func seguir_marca(clave: String, b: Control) -> void:
	if abierto in ["inventario", "baul", "banco"] and sel != clave and not moviendo_marca and llevando == "" and is_instance_valid(lienzo) \
			and lienzo.is_ancestor_of(b):
		elegir(clave)


# El botón de la ficha que hace lo suyo con lo elegido («Ponérmela», «Usar», «A la mano» o «Al repuesto»; en el baúl,
# «Guardar en el baúl» o «Sacar»; en el banco, «Mejorar»; no «Tirar al suelo»), si se puede pulsar
func principal() -> Button:
	if not is_instance_valid(viva):
		return null
	for nombre in PRINCIPALES:
		var b: Button = viva.find_child(nombre, true, false)
		if b and not b.disabled:
			return b
	return null


# Vuelve a pintar todo, con la marca donde estaba
func repintar() -> void:
	var dueno := get_viewport().gui_get_focus_owner()
	foco = String(dueno.name) if dueno and fondo and fondo.is_ancestor_of(dueno) else ""
	pintar()


# Pasa el montón de arrojables elegido de la mano al repuesto o al revés, o a otro hueco de la mano (16 nov:
# lanzables.gd, mover_en_mano); la ficha sigue con él, en su
# sitio nuevo. Con "por" (el sitio de otro montón, al soltarlo encima), cambia con ese. Si a mano ya lleva esa clase, se
# juntan. Lo que cambia de sitio da un saltito
func mover_lanzable(por := "") -> void:
	var lz: Lanzables = partida.lanzables
	var i := sel.substr(1).to_int()
	var k := lz.clave_en(sel)
	var donde := ""   # el sitio donde queda el elegido
	var otro := ""    # y el del que cambia de sitio con él (o con el que se junta)
	if por != "" and lz.se_juntan(sel, por):
		# encima de otro montón de la misma clave que no está lleno: se le pasan los que quepan (juntar). Lo que llega da
		# el saltito y se queda elegido; si el de donde salían se ha vaciado y era de la mano, su hueco lo ocupa otro
		var vacia_mano := sel.begins_with("l") and lz.cuantos_en(sel) <= lz.maximo(k) - lz.cuantos_en(por)
		var antes_mano := lz.mano.size()
		var antes_rep := lz.repuesto.size()
		lz.juntar(sel, por)
		donde = por
		# (si se ha quitado un montón de antes en la lista de repuesto, el de destino corre un sitio)
		if por.begins_with("e") and sel.begins_with("e") and lz.repuesto.size() < antes_rep and i < por.substr(1).to_int():
			donde = "e%d" % (por.substr(1).to_int() - 1)
		elif por.begins_with("e") and vacia_mano and lz.mano.size() == antes_mano and lz.sitio_de(k).begins_with("l"):
			donde = lz.sitio_de(k)   # (el de la mano se vació y su relevo ha sido justo ese montón)
		if lz.cuantos_en(sel) > 0 and lz.clave_en(sel) == k:
			otro = sel
	elif sel.begins_with("l") and por.begins_with("l") and k != "":
		# a otro hueco de la mano (16 nov): se cambian de sitio (a uno vacío, al final de los que lleva)
		donde = lz.mover_en_mano(i, por.substr(1).to_int())
		if lz.clave_en(sel) != "" and sel != donde:
			otro = sel
	elif sel.begins_with("e") and k != "" and not lz.mano_llena_de(i):
		var antes := lz.repuesto.size()
		lz.a_la_mano(i, lz.clave_en(por) if por.begins_with("l") else "")
		donde = lz.sitio_de(k)
		if lz.repuesto.size() == antes:
			otro = "e%d" % i
	elif sel.begins_with("l") and k != "" and por.begins_with("e") and lz.clave_en(por) != "":
		var j := por.substr(1).to_int()
		var vino := lz.clave_en(por)
		lz.a_la_mano(j, k)
		donde = lz.sitio_de(k) if k in lz.mano else por
		otro = lz.sitio_de(vino)
	elif sel.begins_with("l") and k != "" and lz.repuesto.size() < Lanzables.REPUESTO:
		lz.al_repuesto(i)
		donde = "e%d" % (lz.repuesto.size() - 1)
	else:
		Sonido.tocar("no")
		return
	Sonido.tocar("soltar" if con_dedo else "cambiar")
	sel = donde
	salta = [sel]
	if otro != "" and otro != sel:
		salta.append(otro)
	foco = sel
	pintar()


# Usa lo elegido de la mochila (el botiquín): se cierra el inventario y Johnny se cura. Si no se puede (con la
# vida llena), lo dice en la ficha y no se gasta. Soltado encima de Johnny ("en_johnny"), el inventario sigue abierto
# y Johnny da un saltito
func usar(en_johnny := false) -> void:
	var id := elegido()
	var no: String = partida.usar_objeto(id)
	if no != "":
		Sonido.tocar("no")
		aviso = no
		foco = "usar"
		pintar()
		return
	sel = ""
	if not en_johnny:
		cerrar()
		return
	aviso = Idioma.t("Te has curado %d de vida.") % partida.cura_de(id)
	salta_johnny = true
	foco = ""
	pintar()


# Se pone en la mano el arma de repuesto elegida; la que llevaba (de su mismo tipo) pasa al repuesto. La ficha enseña
# la que se acaba de poner; las dos dan un saltito, y Johnny también
func poner_guardada() -> void:
	var i := sel.substr(1).to_int()
	var guardadas: Array = partida.armas_guardadas
	if not sel.begins_with("g") or i >= guardadas.size():
		return
	var johnny: Node2D = partida.johnny
	var id: String = guardadas[i]
	if no_vale(id):
		return
	var tipo: String = Armas.datos(id).tipo
	guardadas[i] = johnny.huecos[tipo]
	johnny.coger(id)
	Sonido.tocar("cambiar")
	sel = "p0" if tipo == "cuerpo" else "p1"
	salta = [sel, "g%d" % i]
	salta_johnny = true
	foco = sel
	pintar()


# Tira al suelo, a los pies de Johnny, lo elegido: un objeto de la mochila (uno), un arma (la de la mano, solo si lleva
# otra de repuesto, que pasa a la mano), un lanzable (uno, con su calidad y su durabilidad) o munición (la gasolina, los bidones de ácido y las baterías, de uno en uno; las balas, todas
# las del hueco en una caja que las devuelve). Con "todo" (soltándolo en la zona roja), la casilla o el hueco entero, en
# fila a sus pies. Si ya no queda nada de lo elegido, la ficha vuelve al arma de la mano
func tirar(todo := false) -> void:
	var i := sel.substr(1).to_int()
	var suelo: Vector2 = partida.johnny.position + Vector2(0, 34)   # (a los pies de Johnny)
	var tirado := false
	if sel.begins_with("u"):
		tirado = tirar_municion(i, todo, suelo)
	elif sel.begins_with("m"):
		tirado = tirar_de_la_mochila(i, todo, suelo)
	elif sel.begins_with("l") or sel.begins_with("e"):
		tirado = tirar_lanzables(todo, suelo)
	elif sel.begins_with("g"):
		tirado = tirar_guardada(i, suelo)
	elif sel.begins_with("p"):
		tirado = tirar_de_la_mano(suelo)
	if not tirado:
		return
	Sonido.tocar("porrazo")   # (un golpe seco: ha caído al suelo)
	foco = sel
	pintar()


# Tira "n" de un objeto de la mochila, en fila a los pies de Johnny
func a_sus_pies(id: String, n: int, suelo: Vector2) -> void:
	var mochila: Array = partida.mochila
	for k in n:
		mochila.remove_at(mochila.rfind(id))
		partida.soltar_objeto(id, suelo + Vector2((k - (n - 1) / 2.0) * 14.0, 0), true)


# Los trozos de tirar: cada uno tira lo suyo y dice si ha tirado algo (si no, no suena ni se vuelve a pintar)
func tirar_municion(i: int, todo: bool, suelo: Vector2) -> bool:
	var johnny: Node2D = partida.johnny
	var huecos: Array = johnny.huecos_municion()
	if i >= huecos.size():
		return false
	var tipo: String = huecos[i][0]
	if tipo in Objetos.NOMBRES:
		a_sus_pies(tipo, huecos[i][1] if todo else 1, suelo)
	else:
		var n: int = huecos[i][1]
		johnny.municion[tipo] -= n
		if johnny.municion[tipo] <= 0:
			johnny.municion.erase(tipo)
		partida.soltar_municion(suelo, tipo, n)
	johnny.avisar_arma()
	huecos = johnny.huecos_municion()
	if i >= huecos.size() or huecos[i][0] != tipo:
		sel = ""
	return true


func tirar_de_la_mochila(i: int, todo: bool, suelo: Vector2) -> bool:
	var mochila: Array = partida.mochila
	var llenas := Objetos.casillas(mochila)
	if i >= llenas.size():
		return false
	var id: String = llenas[i][0]
	a_sus_pies(id, llenas[i][1] if todo else 1, suelo)
	if not id in mochila:
		sel = ""
	return true


func tirar_lanzables(todo: bool, suelo: Vector2) -> bool:
	var lz: Lanzables = partida.lanzables
	var k := lz.clave_en(sel)
	if k == "":
		return false
	var q := lz.quedan_de(k)   # (sus partidas: vuelven con él al recogerlo)
	var n := lz.quitar(sel, lz.cuantos_en(sel) if todo else 1)
	for j in n:
		partida.soltar_lanzable(k, suelo + Vector2((j - (n - 1) / 2.0) * 14.0, 0), true, q)
	if lz.clave_en(sel) != k:
		sel = ""
	return true


func tirar_guardada(i: int, suelo: Vector2) -> bool:
	var johnny: Node2D = partida.johnny
	var id: String = partida.armas_guardadas[i]
	partida.armas_guardadas.remove_at(i)
	partida.soltar_arma(id, suelo, johnny.calidad(id), johnny.quedan_de(id))   # (con su calidad y sus partidas)
	johnny.calidades.erase(id)
	johnny.quedan.erase(id)
	sel = ""
	return true


func tirar_de_la_mano(suelo: Vector2) -> bool:
	var johnny: Node2D = partida.johnny
	var tipo := "cuerpo" if sel == "p0" else "fuego"
	var otra: String = partida.repuesto(tipo)
	if otra == "":
		Sonido.tocar("no")
		return false
	var id: String = johnny.huecos[tipo]
	var mano: String = johnny.mano
	partida.armas_guardadas.erase(otra)
	johnny.coger(otra)
	if johnny.mano != mano:
		johnny.sostener(mano)   # (la otra mano sigue con la suya)
	partida.soltar_arma(id, suelo, johnny.calidad(id), johnny.quedan_de(id))
	johnny.calidades.erase(id)
	johnny.quedan.erase(id)
	salta = [sel]
	salta_johnny = true
	return true


# Al tocar una casilla del inventario, del baúl o del banco: se elige y, si su ficha tiene un botón que hace lo suyo
# («Ponérmela», «Usar», «A la mano», «Al repuesto», «Guardar en el baúl», «Sacar» o «Mejorar»), la marca salta a él (con
# el mando o las flechas, A dos veces y hecho)
func tocar(clave: String) -> void:
	if llevando.begins_with("l") and clave.begins_with("l"):   # (un montón de lanzables, a otro hueco de la mano)
		mover_llevado(clave)
		return
	if llevando != "":   # (con algo levantado con «Mover»: si es de su grupo, va ahí; si no, se deja donde estaba)
		if grupo_de(clave) == grupo_de(llevando):
			colocar_en(llevando, sitio_de(clave))
			return
		llevando = ""
	if abierto == "baul" and (Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_META)):
		elegir(clave)
		pasar_al_momento()
		return
	Sonido.tocar("click")
	elegir(clave)
	var b: Control = principal()
	dar_foco.call_deferred(b if b else lienzo.find_child(sel, false, false))


# Esc, B del mando o (en el inventario) la misma tecla que lo abrió: cerrar. Va en _input porque Godot usa el
# Tabulador para pasar de un botón a otro y no llegaría. En el inventario, el baúl y el banco, además, los atajos: Y hace lo
# del botón principal de la ficha y, en el inventario, F (o RB) cambia el arrojable que se lanza y X (o Supr) tira lo
# elegido
func _input(evento: InputEvent) -> void:
	if abierto == "" or Confirmar.abierta:   # (con «¿Estás seguro?» delante, sus atajos esperan)
		return
	if llevando != "" and (evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausa")):   # (lo deja donde estaba)
		get_viewport().set_input_as_handled()
		dejar_de_llevar()
		return
	if evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausa") \
			or (abierto == "inventario" and evento.is_action_pressed("inventario")):
		get_viewport().set_input_as_handled()
		cerrar()
		return
	if not arrastre.is_empty():   # (con algo levantado, los atajos esperan)
		return
	if abierto == "inventario" and evento.is_action_pressed("cambiar_lanzable"):
		get_viewport().set_input_as_handled()
		partida.lanzables.cambiar()
		repintar()
		return
	var b: Button = null
	if evento is InputEventJoypadButton and evento.pressed and evento.button_index == JOY_BUTTON_Y:
		b = principal()
	elif (evento is InputEventJoypadButton and evento.pressed and evento.button_index == JOY_BUTTON_X) \
			or (evento is InputEventKey and evento.pressed and not evento.echo and evento.keycode == KEY_DELETE):
		b = viva.find_child("tirar", true, false) if is_instance_valid(viva) else null
	if b and not b.disabled:
		get_viewport().set_input_as_handled()
		b.pressed.emit()
