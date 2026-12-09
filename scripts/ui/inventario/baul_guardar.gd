# Inventario, pieza 4 de 9: lo que pasa entre la mochila y el baúl (guardar, sacar, «Guardar todo») y «Destruir».

extends "res://scripts/ui/inventario/mochila.gd"


# ── Baúl: guardar y sacar ──


# Ctrl + clic en el baúl: lo elegido pasa al otro lado sin pulsar el botón. De lo que lleva, la casilla entera al baúl
# (como «Guardar en el baúl»); del baúl, la casilla entera a lo que lleva: un arma o un montón de arrojables (como
# «Sacar») y, de un objeto, todos los de esa casilla que quepan (no de uno en uno). Si no cabe nada, suena el «no»
func pasar_al_momento() -> void:
	if not sel.begins_with("b"):
		guardar()
		return
	var i := sel.substr(1).to_int()
	var cosas := cosas_baul(Guardado.cargar())
	if i >= cosas.size():
		return
	var o: Dictionary = cosas[i]
	if no_vale(o.id):
		return
	if o.equipo >= 0:
		sacar_equipo(o)
		return
	var johnny: Node2D = partida.johnny
	var municion: bool = o.id in Armas.MUNICION
	var cabe := func() -> bool: return johnny.sitio(o.id) > 0 if municion else Objetos.cabe(partida.mochila, o.id)
	if not cabe.call():
		Sonido.tocar("no")
		return
	var hay := func() -> int: return int(Guardado.cargar().baul.get(o.id, 0))
	var hasta: int = hay.call() - o.n   # (lo que queda en el baúl cuando esta casilla se ha vaciado)
	while hay.call() > hasta and cabe.call():
		sel = "b%d" % i
		sacar_objeto(o.id, hay.call() - hasta)


# Saca del baúl lo elegido: un objeto, uno (sacar_objeto); un arma, entera, o un montón de arrojables (sacar_equipo)
func sacar() -> void:
	var i := sel.substr(1).to_int()
	var cosas := cosas_baul(Guardado.cargar())
	if not sel.begins_with("b") or i >= cosas.size():
		return
	if cosas[i].equipo < 0:
		sacar_objeto(cosas[i].id, cosas[i].n)
	else:
		sacar_equipo(cosas[i])


# Saca del baúl un arma o un paquete de arrojables. El arma va a la mano como al comprarla (partida.llevar_arma): la
# que llevaba pasa al repuesto o, si ya lleva dos, entra en el baúl en su lugar. Si ya llevaba esa misma (en la mano o
# de repuesto), se cambian: la del baúl ocupa su sitio y la suya entra en el baúl. Nunca se queda en el suelo, ni la
# fregona o la pistola Normales (que no se pueden guardar a mano). De los arrojables sale un montón, los que quepan
# (lanzables.meter); los demás se quedan en el baúl
func sacar_equipo(o: Dictionary) -> void:
	if no_vale(o.id):
		return
	if not se_saca(o):
		Sonido.tocar("no")
		return
	var fuera := {}
	var quedan := 0
	var de_repuesto: bool = o.id in partida.armas_guardadas   # (ya la llevaba de repuesto: se cambia ahí)
	# la durabilidad (Armas.nuevas): al salir del baúl gasta una partida, si no había salido ya en esta
	var casilla: Dictionary = Guardado.cargar().baul_equipo[o.equipo].duplicate()
	var partidas := Armas.estrenar(casilla)
	var ultima := partidas == 0   # (para el aviso: es su última partida)
	if Armas.DATOS.has(o.id):
		fuera = partida.llevar_arma(o.id, o.calidad, true, false, partidas)
	else:
		var k := Lanzables.clave(o.id, o.calidad)
		quedan = o.n - partida.lanzables.meter_de_baul(k, mini(o.n, partida.lanzables.maximo(k)), partidas)
	Guardado.cambiar(func(g):
		if quedan > 0:
			g.baul_equipo[o.equipo].n = quedan
			g.baul_equipo[o.equipo].quedan = casilla.quedan   # (los que se quedan también han salido: el montón entero)
			g.baul_equipo[o.equipo].usada = true
		elif not fuera.is_empty():
			fuera.usada = true   # (la que entra en su lugar ha salido en esta partida)
			g.baul_equipo[o.equipo] = fuera   # (en la misma casilla)
		else:
			g.baul_equipo.remove_at(o.equipo))
	Sonido.tocar("soltar" if con_dedo else "cambiar")
	if Armas.DATOS.has(o.id):
		var mano := "p0" if Armas.datos(o.id).tipo == "cuerpo" else "p1"
		if de_repuesto:
			mano = "g%d" % partida.armas_guardadas.find(o.id)
		salta = [mano] if fuera.is_empty() else [mano, sel]
		salta_johnny = true
		if not fuera.is_empty():
			aviso = (Idioma.t("%s al repuesto; %s entra en el baúl en su lugar.") if de_repuesto
				else Idioma.t("%s a la mano; %s entra en el baúl en su lugar.")) % [Armas.nombre(o.id, o.calidad),
				Armas.nombre(fuera.id, fuera.calidad)]
	else:
		salta = [partida.lanzables.sitio_de(Lanzables.clave(o.id, o.calidad))]
	if ultima:   # (la durabilidad: Armas.nuevas)
		aviso = (aviso + " " if aviso != "" else "") + Idioma.t("%s: es su última partida; al acabarla, se destruye.") % 			Armas.nombre(o.id, o.calidad)
	foco = sel if existe(sel) else ""
	pintar()


# Saca del baúl uno de ese objeto: a la mochila o, si es munición (la gasolina, el bidón de ácido...), a sus huecos (y
# si el arma que la gasta está vacía, se carga). Si no cabe, no sale. La marca se queda en «Sacar uno» mientras queden:
# con el mando, A, A, A... y salen de uno en uno
func sacar_objeto(id: String, de_la_casilla := 0) -> void:   # de_la_casilla: los que hay en la elegida (0: no importa)
	if no_vale(id):
		return
	var johnny: Node2D = partida.johnny
	var municion: bool = id in Armas.MUNICION
	if not (johnny.sitio(id) > 0 if municion else Objetos.cabe(partida.mochila, id)):
		Sonido.tocar("no")
		return
	# cuántos salen: uno, o de la munición, su casilla entera (lo que haya en ella y lo que quepa)
	var cuantos := 1
	if municion:
		cuantos = mini(mini(Objetos.tanda(id), int(Guardado.cargar().baul.get(id, 0))), johnny.sitio(id))
		if de_la_casilla > 0:
			cuantos = mini(cuantos, de_la_casilla)
	Guardado.cambiar(func(g):
		g.baul[id] -= cuantos
		if g.baul[id] <= 0:
			g.baul.erase(id))
	if id in Objetos.NOMBRES or not municion:
		for _v in cuantos:
			partida.mochila.append(id)   # (la gasolina, el bidón de ácido y la batería, también: Johnny los cuenta ahí)
	else:
		johnny.meter_municion(id, cuantos)
	if municion:
		johnny.coger_municion(id)
		johnny.avisar_arma()
	Sonido.tocar("soltar" if con_dedo else "cambiar")
	var i := sel.substr(1).to_int()
	var cosas := cosas_baul(Guardado.cargar())
	foco = "sacar" if i < cosas.size() and cosas[i].id == id else sel
	salta = [donde_esta(id)]
	pintar()


# La casilla de lo que lleva donde está ese objeto: en la munición (el último hueco de los suyos) o en la mochila
func donde_esta(id: String) -> String:
	if id in Armas.MUNICION:
		var tipos: Array = partida.johnny.huecos_municion().map(func(h): return h[0])
		return "u%d" % tipos.rfind(id)
	return "m%d" % Objetos.casillas(partida.mochila).map(func(c): return c[0]).find(id)


# Guarda en el baúl lo de la casilla elegida: todos los de esa casilla de la mochila o de ese hueco de munición (las
# balas, los cartuchos, la gasolina...). La marca se queda en la misma casilla, que ahora es la siguiente: con el mando o las
# flechas, A dos veces y se guarda otra
func guardar() -> void:
	var i := sel.substr(1).to_int()
	var id := ""
	var n := 0
	if sel.begins_with("m"):
		var llenas := Objetos.casillas(partida.mochila)
		if i < llenas.size():
			id = llenas[i][0]
			n = llenas[i][1]
	elif sel.begins_with("u"):
		var huecos: Array = partida.johnny.huecos_municion()
		if i < huecos.size():
			id = huecos[i][0]
			n = huecos[i][1]
	elif sel[0] in ["p", "g", "l", "e"]:
		guardar_equipo()
		return
	var llevaba := lleva(id)
	if not meter_en_baul(id, n):
		Sonido.tocar("no")
		return
	var sobran := n - (llevaba - lleva(id))
	if sobran > 0:   # (no ha cabido todo: la casilla del baúl se llena o no queda sitio)
		aviso = Idioma.t("El baúl no admite más: contigo se quedan %d de %s.") % [sobran, Idioma.minusculas(Objetos.nombre(id))]
	partida.johnny.avisar_arma()
	Sonido.tocar("soltar" if con_dedo else "cambiar")
	salta = ["b%d" % objetos_baul(Guardado.cargar()).map(func(o): return o[0]).find(id)]   # (los objetos van primero)
	foco = sel
	pintar()


# Guarda en el baúl el arma o el montón de arrojables elegido. El arma, en una casilla nueva (al final); si es la de la
# mano, la de repuesto de su tipo pasa a la mano o, si no lleva, la de siempre (la fregona o la pistola, Normales:
# Armas.SIEMPRE). Los arrojables, con los de su clase que ya haya (Objetos.arrojables_al_baul; los que no caben, se quedan)
func guardar_equipo() -> void:
	var i := sel.substr(1).to_int()
	var johnny: Node2D = partida.johnny
	var lz: Lanzables = partida.lanzables
	var s := Guardado.cargar()
	var e := {}
	match sel[0]:
		"p", "g":
			var tipo: String = ("cuerpo" if i == 0 else "fuego") if sel[0] == "p" else Armas.datos(partida.armas_guardadas[i]).tipo
			var id: String = johnny.huecos[tipo] if sel[0] == "p" else partida.armas_guardadas[i]
			if Armas.al_baul(id, johnny.calidad(id)) and not fregona_sola(sel, id) and Objetos.hueco_baul(s):
				# (ha salido en esta partida: "usada", con las partidas que le quedan; la durabilidad, Armas.nuevas)
				e = {"id": id, "calidad": johnny.calidad(id), "quedan": johnny.quedan_de(id), "usada": true}
				johnny.calidades.erase(id)
				johnny.quedan.erase(id)
				johnny.cargadores.erase(id)
				if sel[0] == "g":
					partida.armas_guardadas.remove_at(i)
				else:
					var mano: String = johnny.mano
					var otra: String = partida.repuesto(tipo)
					if otra != "":
						partida.armas_guardadas.erase(otra)
					elif tipo == "fuego":
						otra = ""   # sin otra a distancia: Johnny se queda sin arma a distancia (vaciar_fuego)
					else:
						otra = Armas.SIEMPRE[tipo]   # (la fregona)
					if otra == "":
						johnny.vaciar_fuego()
					else:
						johnny.coger(otra)
					if johnny.mano != mano:
						johnny.sostener(mano)   # (la otra mano sigue con la suya)
					salta_johnny = true
		"l", "e":
			var k := lz.clave_en(sel)
			var caben := caben_lanzables(s, k)
			if caben > 0:
				var n := lz.cuantos_en(sel)
				e = {"id": Lanzables.tipo_de(k), "calidad": Lanzables.calidad_de(k), "quedan": lz.quedan_de(k),
					"n": lz.quitar(sel, caben)}
				if n > caben:
					aviso = Idioma.t("El baúl no admite más: contigo se quedan %d de %s.") % [n - caben, lz.nombre(k)]
	if e.is_empty():
		Sonido.tocar("no")
		return
	var antes: int = cosas_baul(s).size()
	Guardado.cambiar(func(g):
		if e.has("n"):   # (los arrojables, con los de su clase que ya haya)
			Objetos.arrojables_al_baul(g, e.id, e.calidad, e.n, e.quedan, true)
		else:
			g.baul_equipo.append(e))
	johnny.avisar_arma()
	Sonido.tocar("soltar" if con_dedo else "cambiar")
	salta = ["b%d" % antes]
	if e.has("n"):
		var casillas := cosas_baul(Guardado.cargar())
		for j in casillas.size():
			if casillas[j].equipo >= 0 and casillas[j].id == e.id and casillas[j].calidad == e.calidad and casillas[j].n > 0:
				salta = ["b%d" % j]   # (la última de su clase: donde han entrado)
	if sel[0] == "p":
		salta.append(sel)
	foco = sel if existe(sel) else ""
	pintar()


# Los objetos distintos de la mochila que guarda «Guardar todo»: sin la munición (ni la que es un objeto: la gasolina, el
# bidón de ácido...)
func guardables() -> Array:
	return Objetos.casillas(partida.mochila, true).map(func(c): return c[0]).filter(func(id): return not id in Armas.MUNICION)


# Guarda en el baúl todo lo de la mochila que se pueda, menos la munición; lo que no cabe (con el baúl lleno) se queda,
# y se dice
func guardar_todo() -> void:
	var guardados := 0
	var no_caben := []
	for id in guardables():
		if meter_en_baul(id):
			guardados += 1
			if lleva(id) > 0:   # (algo ha entrado, pero no todo: su casilla llena)
				no_caben.append(Idioma.minusculas(Objetos.nombre(id)))
		else:
			no_caben.append(Idioma.minusculas(Objetos.nombre(id)))
	Sonido.tocar("cambiar" if guardados > 0 else "no")
	if not no_caben.is_empty():
		aviso = Idioma.t("El baúl está lleno: contigo se quedan %s.") % (Idioma.t("%s y %s") % [", ".join(no_caben.slice(0, -1)),
			no_caben[-1]] if no_caben.size() > 1 else no_caben[0])
	partida.johnny.avisar_arma()
	sel = ""
	foco = ""
	pintar()


# Cuántos de ese objeto lleva Johnny encima: en la mochila o, la munición, en sus huecos
func lleva(id: String) -> int:
	if id in Armas.MUNICION and not id in Objetos.NOMBRES:
		return partida.johnny.cuanta(id)
	return partida.mochila.count(id)


# Mete en el baúl "cuantos" de ese objeto de la mochila (0: todos), si cabe. Las balas y los cartuchos, de la munición
# de Johnny. Dice si lo ha hecho
func meter_en_baul(id: String, cuantos := 0) -> bool:
	if id == "":
		return false
	var caben := Objetos.caben_baul(Guardado.cargar(), id)   # (las casillas del baúl son de Objetos.monton como mucho: lo que no cabe se queda)
	if caben <= 0:
		return false
	var n := 0
	if id in Armas.MUNICION and not id in Objetos.NOMBRES:
		var johnny: Node2D = partida.johnny
		n = mini(johnny.cuanta(id) if cuantos <= 0 else mini(cuantos, johnny.cuanta(id)), caben)
		if n <= 0:
			return false
		johnny.municion[id] = johnny.cuanta(id) - n
		if johnny.municion[id] <= 0:
			johnny.municion.erase(id)
	else:
		var mochila: Array = partida.mochila
		n = mini(mochila.count(id) if cuantos <= 0 else mini(cuantos, mochila.count(id)), caben)
		for k in n:
			mochila.remove_at(mochila.rfind(id))
	Guardado.cambiar(func(s): s.baul[id] = s.baul.get(id, 0) + n)
	return true


# ── Destruir ──


# Qué se llevaría «Destruir» con lo elegido, dicho como va en la ficha («Pieza especial ×3», «Fregona (Épica)»), o ""
# si no se puede destruir: se puede lo de la mochila y la munición (el hueco), y en el baúl, también sus objetos, armas y
# paquetes de arrojables; no las armas ni los arrojables que lleva Johnny
func que_se_destruye() -> String:
	if sel == "" or not existe(sel):
		return ""
	var i := sel.substr(1).to_int()
	var con_numero := func(id: String, n: int) -> String:
		return "%s ×%d" % [Objetos.nombre(id), n] if n > 1 else Objetos.nombre(id)
	match sel[0]:
		"m":
			var c: Array = Objetos.casillas(partida.mochila)[i]
			return con_numero.call(c[0], c[1])
		"u":
			var h: Array = partida.johnny.huecos_municion()[i]
			return con_numero.call(h[0], h[1])
		"b":
			if abierto == "baul":
				var o: Dictionary = cosas_baul(Guardado.cargar())[i]
				if o.equipo < 0:
					return con_numero.call(o.id, o.n)
				return "%s ×%d" % [Armas.nombre(o.id, o.calidad), o.n] if o.n > 1 else Armas.nombre(o.id, o.calidad)
	return ""


# El botón «Destruir»: sale en el centro «¿Estás seguro?» (confirmar.gd) con lo que se perdería; con Sí, destruir_ya
func destruir() -> void:
	var que := que_se_destruye()
	if que == "":
		Sonido.tocar("no")
		return
	var cual := sel
	Confirmar.preguntar(self, Idioma.t("¿Destruir %s? Se pierde para siempre: no se puede deshacer.") % que).respondido.connect(func(si: bool):
		if si and abierto != "" and sel == cual:
			destruir_ya()
		elif abierto != "":
			foco = "destruir"
			pintar())


# Quita para siempre la casilla elegida entera (la de la mochila, el hueco de munición o la del baúl)
func destruir_ya() -> void:
	var que := que_se_destruye()
	if que == "":
		return
	var i := sel.substr(1).to_int()
	var johnny: Node2D = partida.johnny
	var mochila: Array = partida.mochila
	match sel[0]:
		"m":
			var id: String = Objetos.casillas(mochila)[i][0]
			while mochila.has(id):
				mochila.erase(id)
		"u":
			var h: Array = johnny.huecos_municion()[i]
			if h[0] in Objetos.NOMBRES:   # (la gasolina, el bidón de ácido y la batería van en la mochila)
				for k in h[1]:
					mochila.erase(h[0])
			else:
				johnny.municion[h[0]] = johnny.cuanta(h[0]) - h[1]
				if johnny.municion[h[0]] <= 0:
					johnny.municion.erase(h[0])
			johnny.avisar_arma()
		"b":
			var o: Dictionary = cosas_baul(Guardado.cargar())[i]
			Guardado.cambiar(func(g):
				if o.equipo < 0:
					g.baul[o.id] -= o.n   # (solo la casilla elegida: de 50 balas, 24; o todo lo que haya si cabe en ella)
					if g.baul[o.id] <= 0:
						g.baul.erase(o.id)
				else:
					g.baul_equipo.remove_at(o.equipo))
	Sonido.tocar("crujido")
	aviso = Idioma.t("Destruido: %s.") % que
	foco = sel   # (la marca vuelve a la casilla, no al botón: nada se destruye pulsando dos veces sin mirar)
	pintar()
