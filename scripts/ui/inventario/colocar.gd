# Inventario, pieza 2 de 9: en qué casilla va cada cosa, «Mover» con el mando o el teclado y «Ordenar».

extends "res://scripts/ui/inventario/piezas.gd"


# ── Colocar y ordenar (16 nov) ──
# Lo que se lleva y lo del baúl no apuntan en qué casilla va cada cosa (la mochila es una lista de ids; la munición y el
# baúl, cuántos hay de cada): el orden sale de los datos. Para que el jugador lo coloque a su gusto, encima va una lista
# de qué va en cada casilla, por su nombre («balas#24»: el tipo y, detrás de «#», lo exacto; los iguales se pueden
# cambiar entre sí): la de la mochila, la munición y las curas en la partida (partida.orden_casillas) y la del baúl en el
# guardado («orden_baul»). Al pintar, cada cosa va a la casilla que tiene apuntada (primero la de su nombre exacto y, si
# no, una de su tipo) y lo nuevo, al primer hueco libre; luego se apunta cómo ha quedado, para que no se mueva nada al
# coger otra cosa. Las claves de las casillas («m3», «b12») siguen siendo las de los datos: lo demás (la ficha, tirar,
# guardar, sacar) no se entera. Se mueve arrastrando a otra casilla del mismo grupo (vacía: va allí; con algo: se
# cambian) o con «Mover» de la ficha (mando y teclado: la marca lleva lo levantado y A lo suelta); «Ordenar» lo coloca
# todo agrupado por tipo. Prueba: --ordenar


# El grupo de casillas de lo de esa clave: "objetos", "curas", "municion", "baul" o "" (las armas y los arrojables a
# mano tienen sus casillas fijas)
func grupo_de(clave: String) -> String:
	if not existe(clave):
		return ""
	match clave[0]:
		"m": return "curas" if Objetos.casillas(partida.mochila)[clave.substr(1).to_int()][0] in Objetos.USABLES else "objetos"
		"u": return "municion"
		"b": return "baul" if abierto == "baul" else ""
	return ""


# Cuántas casillas tiene un grupo (el baúl, más si pasa de las suyas: al acabar la partida entra todo)
func casillas_de(grupo: String, s := {}) -> int:
	match grupo:
		"objetos": return Objetos.MOCHILA
		"curas": return Objetos.CURAS
		"municion": return Armas.HUECOS_MUNICION
	return maxi(Objetos.BAUL, cosas_baul(s).size())


# Lo de un grupo, en el orden de los datos: [[clave, tipo, nombre exacto, id], ...]
func cosas_grupo(grupo: String, s := {}) -> Array:
	var lista := []
	match grupo:
		"objetos", "curas":
			var llenas := Objetos.casillas(partida.mochila)
			for i in llenas.size():
				if (llenas[i][0] in Objetos.USABLES) == (grupo == "curas"):
					lista.append(["m%d" % i, llenas[i][0], "%s#%d" % llenas[i], llenas[i][0]])
		"municion":
			var h: Array = partida.johnny.huecos_municion()
			for i in h.size():
				lista.append(["u%d" % i, h[i][0], "%s#%d" % h[i], h[i][0]])
		"baul":
			var cosas := cosas_baul(s)
			for i in cosas.size():
				var o: Dictionary = cosas[i]
				if o.equipo < 0:
					lista.append(["b%d" % i, "o:" + o.id, "o:%s#%d" % [o.id, o.n], o.id])
				else:
					var e: Dictionary = s.baul_equipo[o.equipo]
					var tipo := "e:%s:%d" % [o.id, o.calidad]
					lista.append(["b%d" % i, tipo, "%s#%d:%d:%s" % [tipo, Armas.quedan_de(e), o.n, e.get("usada", false)], o.id])
	return lista


# La lista apuntada de un grupo (qué va en cada casilla)
func orden_de(grupo: String, s := {}) -> Array:
	return s.get("orden_baul", []) if grupo == "baul" else partida.orden_casillas.get(grupo, [])


# Apunta qué va en cada casilla de un grupo (en el baúl, solo si ha cambiado: se escribe el guardado)
func apuntar_orden(grupo: String, lista: Array, s := {}) -> void:
	if grupo != "baul":
		partida.orden_casillas[grupo] = lista
	elif s.get("orden_baul", []) != lista:
		s["orden_baul"] = lista
		Guardado.cambiar(func(g): g.orden_baul = lista)


# Dónde va cada cosa de un grupo: {clave: casilla}. Primero, lo que tiene apuntada una casilla con su nombre exacto;
# luego, con su tipo; lo demás, en los huecos libres, en el orden de los datos
func colocar(grupo: String, s := {}) -> Dictionary:
	var cosas := cosas_grupo(grupo, s)
	var orden := orden_de(grupo, s)
	var total := casillas_de(grupo, s)
	var donde := {}
	var llenas := {}
	for exacto in [true, false]:
		for j in mini(orden.size(), total):
			var buscado: String = orden[j] if exacto else String(orden[j]).get_slice("#", 0)
			if buscado == "" or llenas.has(j):
				continue
			for c in cosas:
				if not donde.has(c[0]) and (c[2] if exacto else c[1]) == buscado:
					donde[c[0]] = j
					llenas[j] = true
					break
	var j := 0
	for c in cosas:
		if donde.has(c[0]):
			continue
		while llenas.has(j):
			j += 1
		donde[c[0]] = j
		llenas[j] = true
	return donde


# Lo que hay en cada casilla de un grupo, como se apunta: [nombre exacto o "", ...]
func lista_de(grupo: String, donde: Dictionary, s := {}) -> Array:
	var lista := []
	lista.resize(casillas_de(grupo, s))
	lista.fill("")
	for c in cosas_grupo(grupo, s):
		lista[donde[c[0]]] = c[2]
	return lista


# Pinta las casillas de un grupo, cada cosa en la suya (colocar), con su sitio para soltar ("M3"...) y, mientras se
# lleva algo de ese grupo con «Mover», las vacías también se pueden elegir. "rect" da el sitio de la casilla j. Apunta
# cómo ha quedado
func pintar_grupo(grupo: String, rect: Callable, margen: float, s := {}) -> void:
	var donde := colocar(grupo, s)
	var en := {}
	for c in donde:
		en[donde[c]] = c
	var con_marca := llevando != "" and grupo_de(llevando) == grupo
	for j in casillas_de(grupo, s):
		var r: Rect2 = rect.call(j)
		var nombre: String = LETRA[grupo] + str(j)
		var c: Control
		if en.has(j):
			var d := dibujo_de(en[j], s)
			c = casilla_inv(r, en[j], d[0], d[1], d[2], margen)
			if en[j] == llevando:
				c.modulate.a = 0.5
		elif con_marca:
			c = hueco_libre(r, nombre)
		else:
			c = casilla_inv(r)
		if con_marca and c is Button:   # (la casilla a la que iría: con el borde amarillo)
			for estado in ["focus", "hover"]:
				c.add_theme_stylebox_override(estado, estilo(Tema.AMARILLO, c.name == llevando, true))
		sitio(nombre, r, c)
	apuntar_orden(grupo, lista_de(grupo, donde, s), s)


# El dibujo, la cuenta y el borde de lo de una casilla: [icono, cuenta, color]
func dibujo_de(clave: String, s := {}) -> Array:
	var i := clave.substr(1).to_int()
	match clave[0]:
		"m":
			var c: Array = Objetos.casillas(partida.mochila)[i]
			return [Objetos.icono(c[0]), "×%d" % c[1] if c[1] > 1 else "", GRIS]
		"u":
			var h: Array = partida.johnny.huecos_municion()[i]
			return [Armas.MUNICION[h[0]].icono, str(h[1]), GRIS]
	var o: Dictionary = cosas_baul(s)[i]
	return [Objetos.icono(o.id), str(o.n) if o.n > 0 else "", GRIS if o.equipo < 0 else Armas.color(o.calidad)]


# Una casilla vacía que se puede elegir mientras se lleva algo con «Mover»: al pulsarla, lo levantado va allí (o hace
# "al_pulsar": un hueco de lanzables, mover_llevado)
func hueco_libre(r: Rect2, nombre: String, al_pulsar := Callable()) -> Button:
	var b := Button.new()
	b.name = nombre
	for estado in ["normal", "pressed", "disabled"]:
		b.add_theme_stylebox_override(estado, estilo(Color("#2a2631"), false, false))
	if al_pulsar.is_valid():
		b.pressed.connect(al_pulsar)
	else:
		b.pressed.connect(func(): colocar_en(llevando, nombre))
	lienzo.add_child(b)
	b.position = r.position - ORIGEN
	b.size = r.size
	return b


# El sitio de la casilla en la que está lo de esa clave ("M3"), o ""
func sitio_de(clave: String) -> String:
	var grupo := grupo_de(clave)
	if grupo == "":
		return ""
	var s := Guardado.cargar() if grupo == "baul" else {}
	return LETRA[grupo] + str(colocar(grupo, s).get(clave, 0))


# Lleva lo de "clave" a la casilla "a_donde" ("M3") de su grupo: si está vacía, va allí; si hay otra cosa, se cambian.
# Lo que se mueve da un saltito
func colocar_en(clave: String, a_donde: String) -> void:
	llevando = ""
	var grupo := grupo_de(clave)
	if grupo == "" or a_donde.length() < 2 or a_donde[0] != LETRA[grupo]:
		repintar()
		return
	var s := Guardado.cargar() if grupo == "baul" else {}
	var donde := colocar(grupo, s)
	var lista := lista_de(grupo, donde, s)
	var desde: int = donde[clave]
	var hasta := a_donde.substr(1).to_int()
	sel = clave
	foco = clave
	if hasta >= lista.size() or hasta == desde:
		pintar()
		return
	var otro: String = lista[hasta]
	lista[hasta] = lista[desde]
	lista[desde] = otro
	apuntar_orden(grupo, lista, s)
	salta = [clave]
	for c in donde:
		if donde[c] == hasta:
			salta.append(c)
	Sonido.tocar("soltar" if con_dedo else "cambiar")
	pintar()


# Pone «Mover» en lo que dice la ficha "d" (sus botones: "botones" en el inventario, delante de «Tirar al suelo»;
# "mover" en el baúl, que lo pone al lado de «Destruir»), si lo elegido se puede cambiar de casilla. Mientras se lleva
# algo, el botón dice «Cancelar», es el único y la ficha cuenta cómo se suelta
func poner_mover(d: Dictionary) -> void:
	if not se_mueve(sel):
		return
	var b := ["mover", Idioma.t("Cancelar") if llevando != "" else Idioma.t("Mover"), mover_marca, false]
	if llevando != "":
		d.que = Idioma.t("Elige su casilla nueva con las flechas o la cruceta y pulsa A o Intro. Si tiene algo, se cambian.")
	if abierto == "baul":
		d["mover"] = b
		return
	if llevando != "":
		d.botones = [b]
		return
	var i: int = d.botones.map(func(x): return x[0]).find("tirar")
	d.botones.insert(i if i >= 0 else d.botones.size(), b)


# «Mover» de la ficha (con el mando o el teclado): levanta lo elegido y la marca se queda en su casilla; con las flechas
# o la cruceta se va a otra y A (o Intro) lo suelta allí. Pulsado otra vez («Cancelar»), lo deja donde estaba
func mover_marca() -> void:
	if llevando != "":
		dejar_de_llevar()
		return
	if not se_mueve(sel):
		return
	llevando = sel
	foco = sel
	Sonido.tocar("coger")
	pintar()


# ¿Se puede cambiar de casilla con «Mover»? Lo de un grupo (los objetos, la munición, las curas, el baúl) y, desde el 16
# nov, un montón de lanzables de la mano si lleva más de uno (va a otro hueco de la mano: mover_llevado)
func se_mueve(clave: String) -> bool:
	if clave == "":
		return false
	if clave[0] == "l":
		return abierto in ["inventario", "baul"] and partida.lanzables.clave_en(clave) != "" \
			and partida.lanzables.mano.size() > 1
	return grupo_de(clave) != ""


# Suelta el montón de lanzables levantado con «Mover» en el hueco "a_donde" de la mano ("l2"): se cambian de sitio o, si
# son iguales y no están llenos, se juntan (mover_lanzable, como al arrastrarlo). En su propio hueco, se deja como estaba
func mover_llevado(a_donde: String) -> void:
	var de := llevando
	if a_donde == de:
		dejar_de_llevar()
		return
	llevando = ""
	sel = de
	mover_lanzable(a_donde)


func dejar_de_llevar() -> void:
	foco = llevando
	llevando = ""
	pintar()


# «Ordenar»: lo coloca todo agrupado por tipo (tipo_orden): lo que lleva y, en el baúl, también lo del baúl
func ordenar() -> void:
	llevando = ""
	var s := Guardado.cargar() if abierto == "baul" else {}
	var grupos := ["objetos", "municion", "curas"] + (["baul"] if abierto == "baul" else [])
	for grupo in grupos:
		var cosas := cosas_grupo(grupo, s)
		cosas.sort_custom(func(a, b): return rango(a, grupo) < rango(b, grupo))
		var lista := []
		lista.resize(casillas_de(grupo, s))
		lista.fill("")
		for j in cosas.size():
			lista[j] = cosas[j][2]
		apuntar_orden(grupo, lista, s)
	Sonido.tocar("cambiar")
	repintar()


# Para ordenar: el tipo (tipo_orden), su sitio en la lista de su clase y, dentro de lo mismo, primero lo mejor y lo más
# lleno (y si no, como estaban)
func rango(c: Array, grupo: String) -> Array:
	var id: String = c[3]
	var de_lista := Objetos.todos().find(id)
	if Armas.DATOS.has(id):
		de_lista = Armas.DATOS.keys().find(id)
	elif Lanzables.DATOS.has(Lanzables.tipo_de(id)):
		de_lista = Lanzables.DATOS.keys().find(Lanzables.tipo_de(id))
	var equipo := grupo == "baul" and String(c[1]).begins_with("e:")
	var calidad := String(c[1]).get_slice(":", 2).to_int() if equipo else 0
	var detras := String(c[2]).get_slice("#", 1)
	var cuantos := detras.get_slice(":", 1).to_int() if equipo else detras.to_int()
	return [tipo_orden(id), de_lista, -calidad, -cuantos, String(c[0]).substr(1).to_int()]


# El orden de los tipos al ordenar: armas cuerpo a cuerpo, a distancia y especiales, lanzables, munición, curas,
# materiales, comida y lo demás
static func tipo_orden(id: String) -> int:
	if Armas.DATOS.has(id):
		return {"cuerpo": 0, "distancia": 1, "especial": 2}.get(Armas.familia(id), 2)
	if Lanzables.DATOS.has(Lanzables.tipo_de(id)):
		return 3
	if id in Armas.MUNICION:
		return 4
	if id in Objetos.USABLES:
		return 5
	if id in Objetos.PIEZAS:
		return 6
	if id in Objetos.COMIDAS:
		return 7
	return 8
