# Dónde va cada mueble (como src/furniture.js y src/rooms.js del juego JS). Qué muebles hay y qué lleva cada
# sala, en catalogo.gd; aquí solo se decide el sitio. Lo monta en el mapa mueble.gd.
#
# Los muebles van pegados a las paredes, nunca delante de una puerta, y sin cortar el paso: después de poner
# cada uno se comprueba que se sigue pudiendo andar a todas partes (si no, se quita).
#
# Cada mueble es un diccionario: {tipo, lado ("arriba", "abajo", "izquierda", "derecha": la pared en la que se
# apoya), x, y (el centro del hueco que ocupa en el suelo), w, h (su ancho y su alto en el suelo), zona}.
#
# "geo" es el plano del sitio: {cols, filas, dueno} (de quién es cada casilla: su habitación, -1 muro, -2 hueco
# de puerta; como en apartamento.gd).
class_name Muebles

const CASILLA := 32
const MURO := 64
const PUERTA := 64          # ancho de las puertas
const SEPARA := 8           # separación mínima entre los muebles de una plantilla
const HONDO := 60           # fondo del mueble más hondo: la franja de suelo que se mira para no tapar puertas
const HOLGURA := 20         # lo que necesita un personaje a cada lado para pasar


# ═════════════ Sitios enteros ═════════════

# Los muebles de un apartamento: cada habitación, los suyos
static func de_apartamento(apt: Dictionary, rng: RandomNumberGenerator) -> Array:
	var geo := {"cols": apt.cols, "filas": apt.filas, "dueno": apt.dueno}
	# Lo que tiene que quedar libre: delante de la entrada y los dos lados de cada puerta de dentro
	var fila: int = apt.filas - 3 if apt.entrada.lado == "abajo" else 2
	var en: float = (apt.entrada.c + 1) * CASILLA
	var despejar := [delante_de(geo, apt.entrada.lado, en)]
	var puntos := [Vector2(en, (fila + 0.5) * CASILLA)]
	if apt.entrada.lado == "izquierda":   # (las viviendas, viviendas.gd: se entra por la izquierda y "c" cuenta filas)
		puntos = [Vector2(MURO + 16.0, en)]
	for d in apt.puertas:
		var x: float = (d.c + d.ancho / 2.0) * CASILLA
		var y: float = (d.f + d.fondo / 2.0) * CASILLA
		if d.fondo == 1:   # hueco en un tabique horizontal: se cruza de arriba abajo
			despejar.append(Rect2(x - 64, y - 104, 128, 208))
			puntos += [Vector2(x, y - 56), Vector2(x, y + 56)]
		else:
			despejar.append(Rect2(x - 104, y - 64, 208, 128))
			puntos += [Vector2(x - 56, y), Vector2(x + 56, y)]
	var paso := Paso.new(geo, puntos)

	var lista := []
	for s in apt.salas:
		var uso: String = s.uso
		# en una tienda, primero los de su tipo (la sala de venta del supermercado, la cocina del restaurante...); en las
		# viviendas, cada habitación lleva el suyo (la de cada superviviente)
		var propio := "%s-%s" % [uso, s.get("tipo", apt.get("tipo", ""))]
		if Catalogo.SALAS.has(propio):
			uso = propio
		var datos: Dictionary = Catalogo.SALAS[uso]
		var cuantos: Array = datos.get("cuantos", [0, 0])
		# en las habitaciones grandes cabe algún mueble más
		var extra := mini(2, floori(s.casillas / 220.0))
		var fondo: Array = pared_fondo(uso, rng, geo, s.id, despejar, paso) if datos.has("plantillas") else []
		if not fondo.is_empty():
			lista += fondo
		elif datos.has("fijos"):
			lista += fijos(uso, geo, s.id, {"lado": apt.entrada.lado, "en": en})   # cada pared con sus muebles puestos a mano (el gimnasio)
		else:
			lista += sueltos(uso, rng, geo, cuantos[0] + extra, cuantos[1] + extra,
				{"zona": s.id, "despejar": despejar, "paso": paso})
		if datos.has("islas"):
			lista += islas(datos.islas, rng, geo, s.id, despejar, paso, lista)
		if datos.has("en_medio"):
			lista += en_medio(datos.en_medio, geo, s.id)
	return lista


# Un mueble suelto justo en el centro de la sala (la olla gigante de la cocina del cocinero)
static func en_medio(tipo: String, geo: Dictionary, zona: int) -> Array:
	var c0: int = geo.cols
	var c1 := -1
	var f0: int = geo.filas
	var f1 := -1
	for f in geo.filas:
		for c in geo.cols:
			if geo.dueno[f * geo.cols + c] == zona:
				c0 = mini(c0, c)
				c1 = maxi(c1, c)
				f0 = mini(f0, f)
				f1 = maxi(f1, f)
	if c1 < 0:
		return []
	var centro := Vector2((c0 + c1 + 1) / 2.0, (f0 + f1 + 1) / 2.0) * CASILLA
	var dep: float = Catalogo.MUEBLES[tipo].dep
	return [nuevo(tipo, {"lado": "arriba", "base": roundf((centro.y - dep / 2.0) / 2.0) * 2.0}, roundf(centro.x / 2.0) * 2.0, zona)]


# Los muebles de un piso: los que el dueño ha puesto a mano, siempre en el mismo sitio. Cada habitación lleva los
# "colocados" de su sala en Catalogo.SALAS ("<uso>-<tipo>", p. ej. "dormitorio-matrimonio"), según el lado por el que se
# entra al piso ("abajo" los normales, "arriba" los volteados); la que no tiene, vacía. Cada baño toma el tipo de su
# dormitorio ("bano-matrimonio", "bano-individual"): uno es el espejo del otro.
static func de_piso(apt: Dictionary) -> Array:
	var lista := []
	for s in apt.salas:
		var clave: String = s.uso + ("-" + s.tipo if s.has("tipo") else "")
		if s.uso == "bano" and s.has("dueno_bano") and not s.has("tipo"):   # (el del cazador lleva el suyo)
			clave += "-" + apt.salas[s.dueno_bano].get("tipo", "")
		var datos: Dictionary = Catalogo.SALAS.get(clave, {})
		lista += colocados(datos.get("colocados", {}).get(apt.entrada.lado, []), s)
	return lista


# M77: los muebles de una tienda fija (Tienda.PLANOS): como los de un piso, los que el dueño ha puesto a mano. Cada sala
# lleva los "colocados" de "<uso>-<tipo de tienda>" en Catalogo.SALAS ("tienda-supermercado", "camara-supermercado",
# "bano-supermercado"...), según el lado por el que se entra ("abajo" las normales, "arriba" las volteadas)
static func de_tienda(apt: Dictionary) -> Array:
	var lista := []
	for s in apt.salas:
		var clave := "%s-%s" % [s.uso, apt.tipo]
		var datos: Dictionary = Catalogo.SALAS.get(clave, {})
		lista += colocados(datos.get("colocados", {}).get(apt.entrada.lado, []), s)
	return lista


# Los muebles de una habitación puestos a mano, cada uno en una pared. Cada uno, [tipo, dónde está su centro, pared, extra]: el
# centro, en casillas contadas desde la esquina de arriba a la izquierda de la habitación (2.0 es justo en medio de las
# casillas 2 y 3; 5.5, el centro de la casilla 6), a lo largo de su pared (de izquierda a derecha en la de arriba y la de
# abajo; de arriba abajo en las de los lados); la pared, "arriba" (sin ponerla) "izquierda", "derecha" o "abajo"; y el extra,
# "apagada" si una lámpara o una mesilla con su lamparita no ha de dar luz, o "espejo" para el dibujo del revés (la ducha de
# la esquina de arriba a la derecha, que es la de la izquierda vuelta); se pone un "arriba" si no importa la pared. Un mueble
# suelto, que no va pegado a ninguna pared (la mesa de la cocina en el salón), se pone con [tipo, x, "libre", y, extra]: el
# centro de su hueco, en casillas desde la esquina de arriba a la izquierda, a lo ancho y a lo hondo (también sirve para
# meter uno unos pocos píxeles en el muro, y que su dibujo quede pegado a la pared, sin suelo entre medias).
static func colocados(lista: Array, sala: Dictionary) -> Array:
	var puestos := []
	for c in lista:
		var pared: String = c[2] if c.size() > 2 else "arriba"
		if pared == "libre":
			var p: Dictionary = Catalogo.MUEBLES[c[0]]
			var suelto := {"tipo": c[0], "lado": "arriba", "zona": sala.id, "x": (sala.c0 + c[1]) * float(CASILLA),
				"y": (sala.f0 + c[3]) * float(CASILLA), "w": p.len, "h": p.dep}
			if c.size() > 4 and c[4] == "espejo":
				suelto.espejo = true
			puestos.append(suelto)
			continue
		var base: float
		var a_lo_largo: float
		match pared:
			"arriba":
				base = sala.f0 * float(CASILLA)
				a_lo_largo = (sala.c0 + c[1]) * float(CASILLA)
			"abajo":
				base = (sala.f0 + sala.fondo) * float(CASILLA)
				a_lo_largo = (sala.c0 + c[1]) * float(CASILLA)
			"izquierda":
				base = sala.c0 * float(CASILLA)
				a_lo_largo = (sala.f0 + c[1]) * float(CASILLA)
			_:
				base = (sala.c0 + sala.ancho) * float(CASILLA)
				a_lo_largo = (sala.f0 + c[1]) * float(CASILLA)
		var puesto := nuevo(c[0], {"lado": pared, "base": base}, a_lo_largo, sala.id)
		if c.size() > 3 and c[3] == "apagada":
			puesto.apagada = true
		if c.size() > 3 and c[3] == "espejo":
			puesto.espejo = true
		puestos.append(puesto)
	return puestos


# ═════════════ Filas en medio de la sala ═════════════

# Las salas de venta de las tiendas son grandes: además de los muebles de las paredes, filas de muebles en medio
# (góndolas, estanterías, mesas...) con pasillos entre ellas. "isla" (de Catalogo.SALAS): muebles (de qué tipos,
# al azar), fila (cuántos seguidos como mucho), entre (el hueco entre dos de la misma fila) y cada (cada cuánto va
# una fila, de pie a pie; lo bastante para que el dibujo de una no tape la de detrás y quede pasillo); y, si se pone,
# arriba (lo que se deja de más libre junto a la pared de arriba). Todo lejos de las paredes (MARGEN_ISLA), sin tapar
# puertas ni cortar el paso.
const MARGEN_ISLA := 104.0
const PASILLO_ISLA := 96.0   # el pasillo entre dos tramos de la misma fila

static func islas(isla: Dictionary, rng: RandomNumberGenerator, geo: Dictionary, zona: int, despejar: Array,
		paso: Paso, puestos: Array) -> Array:
	# las casillas de la sala: su rectángulo
	var c0: int = geo.cols
	var c1 := -1
	var f0: int = geo.filas
	var f1 := -1
	for f in geo.filas:
		for c in geo.cols:
			if geo.dueno[f * geo.cols + c] == zona:
				c0 = mini(c0, c)
				c1 = maxi(c1, c)
				f0 = mini(f0, f)
				f1 = maxi(f1, f)
	if c1 < 0:
		return []
	var x0 := c0 * CASILLA + MARGEN_ISLA
	var x1 := (c1 + 1) * CASILLA - MARGEN_ISLA
	var y0 := f0 * CASILLA + MARGEN_ISLA + 40.0   # arriba, más: los muebles de la pared de arriba son altos
	y0 += isla.get("arriba", 0.0)   # (el plató del presentador: el escenario, libre)
	var y1 := (f1 + 1) * CASILLA - MARGEN_ISLA
	var puestas := []
	var pasillo: float = isla.get("pasillo", PASILLO_ISLA)   # (la Oficina de seguridad: taquillas sueltas, muy separadas)
	var libre: float = isla.get("puerta", 0.0)   # lo que se deja de más libre delante de las puertas (la Oficina de seguridad)
	# el centro de la sala, libre: ahí sale el jefe (mapa.centro_libre); un rectángulo más alto por arriba, que es por donde
	# sube su dibujo (la Oficina de seguridad: que no salga tapado por una taquilla)
	var centro := Rect2()
	if isla.has("centro"):
		var c := Vector2((c0 + c1 + 1) / 2.0, (f0 + f1 + 1) / 2.0) * CASILLA
		var m: Vector2 = isla.centro
		centro = Rect2(c.x - m.x, c.y - m.y * 2.0, m.x * 2.0, m.y * 3.0)
	var y := y0 + rng.randf() * 32.0
	while true:
		# los tipos de cada fila, al azar, y cuánto mide
		var tipos := []
		for i in isla.fila:
			tipos.append(isla.muebles[rng.randi() % isla.muebles.size()])
		var fondo := 0.0
		for t in tipos:
			fondo = maxf(fondo, Catalogo.MUEBLES[t].dep)
		if y + fondo > y1:
			break
		var largo: float = -float(isla.entre)
		for t in tipos:
			largo += Catalogo.MUEBLES[t].len + isla.entre
		# cuántos tramos caben a lo ancho (con su pasillo entre uno y otro), centrados
		var tramos := floori((x1 - x0 + pasillo) / (largo + pasillo))
		var x := (x0 + x1) / 2.0 - (tramos * largo + (tramos - 1) * pasillo) / 2.0
		for k in tramos:
			for t in tipos:
				var l: float = Catalogo.MUEBLES[t].len
				var en := roundf((x + l / 2.0) / 2.0) * 2.0
				var m := nuevo(t, {"lado": "arriba", "base": y + fondo - Catalogo.MUEBLES[t].dep}, en, zona)
				var r := hueco(m)
				if en_sala(geo, r.grow(24.0), zona) and not despejar.any(func(d): return d.grow(libre).intersects(r)) \
						and not centro.intersects(r) \
						and not (puestos + puestas).any(func(p): return hueco(p).grow(10).intersects(r)) and paso.cabe(r):
					puestas.append(m)
				x += l + isla.entre
			x += pasillo - isla.entre
		y += isla.cada
	return puestas


# ═════════════ Paredes con sus muebles fijos ═════════════

# Lo que separa, como poco, dos muebles de una pared de muebles fijos (si no caben con ese hueco, se avisa)
const HUECO_FIJOS := 6.0
# Lo que se separa el principio de una pared lateral de lo que sobresale de la fila de arriba en esa esquina
const MARGEN_FIJOS := 8.0

# Las paredes de una sala con sus muebles puestos a mano, siempre iguales (el gimnasio del Gymbro: máquinas por tres
# paredes, que le quitan sitio a la pelea). "fijos" (de Catalogo.SALAS) dice, pared por pared (arriba, izquierda,
# derecha, abajo), qué muebles van y en qué orden (de izquierda a derecha, o de arriba abajo). En cada pared se
# reparten parejos, con el mismo hueco entre todos y el primero y el último pegados a los extremos del tramo. La
# pared de arriba se pone primero y las laterales empiezan justo por debajo de lo que sobresale de ella en la
# esquina (si no, se pisarían). Nada más se aparta de las puertas: lo que se pide es lo que sale. Salvo la de la entrada
# ("puerta": {lado, en}; 18 nov): las salas de los jefes se pensaron con la puerta abajo, pero las de los huecos de abajo
# del pasillo se abren por arriba, y el mueble del medio de la fila del fondo quedaba delante de la puerta (Johnny se
# quedó atrapado entre él y la pared en la Cocina central). Si la puerta está en esa pared, la fila se parte en dos,
# la mitad a cada lado de la puerta, dejando delante de ella lo mismo que Muebles.delante_de
static func fijos(uso: String, geo: Dictionary, zona: int, puerta := {}) -> Array:
	var datos: Dictionary = Catalogo.SALAS[uso]
	var todos := tramos(geo, zona)
	var puestos := []
	for lado in ["arriba", "izquierda", "derecha", "abajo"]:
		var tipos: Array = datos.fijos.get(lado, [])
		if tipos.is_empty():
			continue
		# el tramo más largo de esa pared (en una sala sin tabiques, el único)
		var tramo := {}
		for t in todos:
			if t.lado == lado and (tramo.is_empty() or t.b - t.a > tramo.b - tramo.a):
				tramo = t
		if tramo.is_empty():
			push_error("Muebles.fijos: la sala %d de «%s» no tiene pared «%s»" % [zona, uso, lado])
			continue
		var a: float = tramo.a
		var suma := 0.0
		var fondo := 0.0
		for tipo in tipos:
			if not va_en(tipo, lado):
				push_error("Muebles.fijos: «%s» no va en la pared «%s»" % [tipo, lado])
			suma += Catalogo.MUEBLES[tipo].len
			fondo = maxf(fondo, Catalogo.MUEBLES[tipo].dep)
		if lado == "izquierda" or lado == "derecha":
			# la franja de la sala que ocupa esta pared; lo que sobresale de la fila de arriba dentro de ella
			var x0: float = tramo.base if lado == "izquierda" else tramo.base - fondo
			for p in puestos:
				var r := hueco(p)
				if p.lado == "arriba" and r.position.x < x0 + fondo and r.end.x > x0:
					a = maxf(a, r.end.y + MARGEN_FIJOS)
		# los trozos de pared en los que van: toda, o a cada lado de la puerta
		var trozos := [[a, tramo.b, tipos]]
		var medio := PUERTA / 2.0 + 44.0   # (lo que deja libre Muebles.delante_de a cada lado del centro de la puerta)
		if puerta.get("lado", "") == lado and puerta.en - medio > a and puerta.en + medio < tramo.b:
			var mitad := tipos.size() / 2
			var partes := [tipos.slice(0, mitad), tipos.slice(mitad)]
			var libres := [Vector2(a, puerta.en - medio), Vector2(puerta.en + medio, tramo.b)]
			if not cabe_fila(partes[0], libres[0]) or not cabe_fila(partes[1], libres[1]):
				partes = repartir(tipos, libres)   # (si a medias no caben, los que quepan a la izquierda y el resto a la derecha)
			if not partes.is_empty():
				trozos = [[libres[0].x, libres[0].y, partes[0]], [libres[1].x, libres[1].y, partes[1]]]
		for trozo in trozos:
			var de: float = trozo[0]
			var hasta: float = trozo[1]
			var estos: Array = trozo[2]
			var largos := 0.0
			for tipo in estos:
				largos += Catalogo.MUEBLES[tipo].len
			var entre: float = (hasta - de - largos) / maxf(estos.size() - 1, 1)
			if estos.size() > 1 and entre < HUECO_FIJOS:
				push_warning("Muebles.fijos: en la pared «%s» de «%s» los muebles no caben (hueco %.1f)" % [lado, uso, entre])
			var en: float = de if estos.size() > 1 else (de + hasta - largos) / 2.0
			for tipo in estos:
				var largo: float = Catalogo.MUEBLES[tipo].len
				puestos.append(nuevo(tipo, tramo, roundf((en + largo / 2.0) / 2.0) * 2.0, zona))
				en += largo + entre
	return puestos


# ¿Caben esos muebles en fila, con su hueco entre uno y otro, en el trozo de pared "libre" (de x a y)?
static func cabe_fila(tipos: Array, libre: Vector2) -> bool:
	var largo := HUECO_FIJOS * maxf(tipos.size() - 1, 0)
	for t in tipos:
		largo += Catalogo.MUEBLES[t].len
	return largo <= libre.y - libre.x


# ¿Cae el rectángulo entero en suelo de esa habitación?
static func en_sala(geo: Dictionary, r: Rect2, zona: int) -> bool:
	for f in range(floori(r.position.y / CASILLA), floori((r.end.y - 1) / CASILLA) + 1):
		for c in range(floori(r.position.x / CASILLA), floori((r.end.x - 1) / CASILLA) + 1):
			if c < 0 or f < 0 or c >= geo.cols or f >= geo.filas or geo.dueno[f * geo.cols + c] != zona:
				return false
	return true


# Los muebles de un sitio rectangular (el pasillo). "salidas" son sus puertas (como
# en planta.gd): delante de ellas no se pone nada. "puntos" son los sitios entre los que se tiene que poder andar.
# "reservado": más rectángulos que dejar libres.
static func de_sala(uso: String, geo: Dictionary, salidas: Array, puntos: Array, rng: RandomNumberGenerator,
		reservado := []) -> Array:
	var despejar := reservado.duplicate()
	for s in salidas:
		despejar.append(delante_de(geo, s.dir, s.en))
	var datos: Dictionary = Catalogo.SALAS[uso]
	return sueltos(uso, rng, geo, datos.cuantos[0], datos.cuantos[1], {"despejar": despejar,
		"paso": Paso.new(geo, puntos), "fondo_max": datos.get("fondo_max", 9999)})


# El plano de un sitio rectangular: muros de 2 casillas alrededor y todo el suelo es la "habitación" 0
static func plano_rectangular(cols: int, filas: int) -> PackedInt32Array:
	var dueno := PackedInt32Array()
	dueno.resize(cols * filas)
	dueno.fill(-1)
	for f in range(2, filas - 2):
		for c in range(2, cols - 2):
			dueno[f * cols + c] = 0
	return dueno


# Lo que tiene que quedar libre delante de una puerta
static func delante_de(geo: Dictionary, dir: String, en: float) -> Rect2:
	var medio := PUERTA / 2.0 + 44.0
	var hondo := 130.0
	var ancho: float = geo.cols * CASILLA
	var alto: float = geo.filas * CASILLA
	match dir:
		"arriba": return Rect2(en - medio, MURO, medio * 2.0, hondo)
		"abajo": return Rect2(en - medio, alto - MURO - hondo, medio * 2.0, hondo)
		"izquierda": return Rect2(MURO, en - medio, hondo, medio * 2.0)
	return Rect2(ancho - MURO - hondo, en - medio, hondo, medio * 2.0)


# ═════════════ Piezas ═════════════

static func es_muro(geo: Dictionary, c: int, f: int) -> bool:
	return c < 0 or f < 0 or c >= geo.cols or f >= geo.filas or geo.dueno[f * geo.cols + c] == -1


# En la pared de arriba van todos: se les ve de frente. En las laterales, los que tienen dibujo de lado o se
# ven igual desde cualquier sitio. En la de abajo, solo estos últimos.
static func va_en(tipo: String, lado: String) -> bool:
	var paredes: String = Catalogo.MUEBLES[tipo].paredes
	return lado == "arriba" or paredes == "todas" or (lado != "abajo" and paredes == "lados")


# Tramos de pared: cada borde donde el suelo toca un muro, también los de los tabiques. Cada tramo:
# {lado, a, b (dónde empieza y acaba, a lo largo de la pared), base (la "y" de la pared en las de arriba y
# abajo, la "x" en las laterales)}. Con "zona" (>= 0) solo se miran las casillas de esa habitación.
static func tramos(geo: Dictionary, zona := -99) -> Array:
	var lista := []
	var mia := func(c: int, f: int) -> bool:
		return not es_muro(geo, c, f) and (zona == -99 or geo.dueno[f * geo.cols + c] == zona)
	# recorre una fila (o columna) y junta las casillas seguidas que tienen muro en ese lado
	var recorrer := func(lado: String, largo: int, tiene: Callable, base: float) -> void:
		var i := 0
		while i < largo:
			if not tiene.call(i):
				i += 1
				continue
			var i0 := i
			while i < largo and tiene.call(i):
				i += 1
			if (i - i0) * CASILLA - 8 >= 30:
				lista.append({"lado": lado, "a": i0 * CASILLA + 4.0, "b": i * CASILLA - 4.0, "base": base})
	for f in range(1, geo.filas - 1):
		recorrer.call("arriba", geo.cols, func(c): return mia.call(c, f) and es_muro(geo, c, f - 1), f * CASILLA)
		recorrer.call("abajo", geo.cols, func(c): return mia.call(c, f) and es_muro(geo, c, f + 1), (f + 1) * CASILLA)
	for c in range(1, geo.cols - 1):
		recorrer.call("izquierda", geo.filas, func(f): return mia.call(c, f) and es_muro(geo, c - 1, f), c * CASILLA)
		recorrer.call("derecha", geo.filas, func(f): return mia.call(c, f) and es_muro(geo, c + 1, f), (c + 1) * CASILLA)
	return lista


# ¿Cae el rectángulo entero en el suelo (sin tocar ningún muro)?
static func en_suelo(geo: Dictionary, r: Rect2) -> bool:
	for f in range(floori((r.position.y + 1) / CASILLA), floori((r.end.y - 1) / CASILLA) + 1):
		for c in range(floori((r.position.x + 1) / CASILLA), floori((r.end.x - 1) / CASILLA) + 1):
			if es_muro(geo, c, f):
				return false
	return true


static func hueco(m: Dictionary) -> Rect2:
	return Rect2(m.x - m.w / 2.0, m.y - m.h / 2.0, m.w, m.h)


# Un mueble apoyado en la pared "lado", centrado en "a_lo_largo"
static func nuevo(tipo: String, tramo: Dictionary, a_lo_largo: float, zona: int) -> Dictionary:
	var p: Dictionary = Catalogo.MUEBLES[tipo]
	var m := {"tipo": tipo, "lado": tramo.lado, "zona": zona}
	match tramo.lado:
		"arriba", "abajo":
			m.x = a_lo_largo
			m.w = p.len
			m.h = p.dep
			m.y = tramo.base + p.dep / 2.0 if tramo.lado == "arriba" else tramo.base - p.dep / 2.0
		_:
			m.y = a_lo_largo
			m.w = p.dep
			m.h = p.len
			m.x = tramo.base + p.dep / 2.0 if tramo.lado == "izquierda" else tramo.base - p.dep / 2.0
	return m


# ═════════════ Muebles sueltos ═════════════

# Entre "minimo" y "maximo" muebles al azar por las paredes. Opciones:
#   zona       solo dentro de esa habitación
#   despejar   rectángulos que tienen que quedar libres (delante de las puertas)
#   paso       el comprobador de que se sigue pudiendo pasar (Paso)
#   fondo_max  fondo máximo de los muebles (para sitios estrechos, como el pasillo)
static func sueltos(uso: String, rng: RandomNumberGenerator, geo: Dictionary, minimo: int, maximo: int,
		op: Dictionary) -> Array:
	var datos: Dictionary = Catalogo.SALAS[uso]
	var iguales: Dictionary = datos.get("iguales", {})
	var zona: int = op.get("zona", -99)
	var despejar: Array = op.get("despejar", [])
	var paso: Paso = op.get("paso")
	var surtido: Array = datos.muebles.filter(func(t): return Catalogo.MUEBLES[t].dep <= op.get("fondo_max", 9999))
	var primero: Array = datos.get("primero", []).duplicate()   # los que van antes que los demás (las lámparas de la portera)
	var quiere := minimo + rng.randi() % (maximo - minimo + 1)
	var todos := tramos(geo, zona)
	var de_arriba := todos.filter(func(t): return t.lado == "arriba")
	var puestos := []
	var intento := 0
	while not surtido.is_empty() and not todos.is_empty() and puestos.size() < quiere and intento < 240:
		intento += 1
		# primero la pared (mejor las de arriba, donde cabe cualquier mueble) y luego un mueble que valga para ella
		var de: Array = de_arriba if not de_arriba.is_empty() and rng.randf() < 0.55 else todos
		var tramo: Dictionary = de[rng.randi() % de.size()]
		# (si a los de "primero" no se les encuentra sitio en la mitad de los intentos, se dejan)
		var toca: bool = not primero.is_empty() and intento <= 120
		var valen := ([primero[0]] if toca else surtido).filter(func(t): return va_en(t, tramo.lado) \
			and Catalogo.MUEBLES[t].len <= tramo.b - tramo.a \
			and puestos.filter(func(p): return p.tipo == t).size() < iguales.get(t, 1))
		if valen.is_empty():
			continue
		var tipo: String = valen[rng.randi() % valen.size()]
		var largo: float = Catalogo.MUEBLES[tipo].len
		# en píxeles enteros del dibujo (2 unidades)
		var en := roundf((tramo.a + largo / 2.0 + rng.randf() * (tramo.b - tramo.a - largo)) / 2.0) * 2.0
		var m := nuevo(tipo, tramo, en, zona)
		var r := hueco(m)
		# entero en el suelo, sin tapar una puerta, sin pegarse a otro y sin cortar el paso
		if not en_suelo(geo, r):
			continue
		if despejar.any(func(k): return k.intersects(r)):
			continue
		if puestos.any(func(p): return hueco(p).grow(10).intersects(r)):
			continue
		if paso and not paso.cabe(r):
			continue
		puestos.append(m)
		if toca:
			primero.pop_front()
	return puestos


# ═════════════ Plantillas de la pared del fondo ═════════════

# Amuebla la pared del fondo de una habitación (sus tramos de arriba) con una de sus plantillas. Si la pared
# tiene una puerta, o delante de una puerta lateral hay que dejar sitio, los muebles se reparten por los trozos
# libres que quedan, en el mismo orden.
static func pared_fondo(uso: String, rng: RandomNumberGenerator, geo: Dictionary, zona: int, despejar: Array,
		paso: Paso) -> Array:
	var de_arriba := tramos(geo, zona).filter(func(t): return t.lado == "arriba")
	if de_arriba.is_empty():
		return []
	var base: float = de_arriba[0].base
	for t in de_arriba:
		base = minf(base, t.base)
	# trozos libres de la pared: sus tramos, quitando lo que tiene que quedar despejado
	var libres := []
	for t in de_arriba:
		if t.base == base:
			libres.append(Vector2(t.a, t.b))
	for k in despejar:
		if k.end.y <= base or k.position.y >= base + HONDO:
			continue
		var cortados := []
		for l in libres:
			for trozo in [Vector2(l.x, minf(l.y, k.position.x)), Vector2(maxf(l.x, k.end.x), l.y)]:
				if trozo.y - trozo.x >= 30:
					cortados.append(trozo)
		libres = cortados
	libres.sort_custom(func(p, q): return p.x < q.x)

	var datos: Dictionary = Catalogo.SALAS[uso]
	var plantillas: Array = datos.plantillas.duplicate()
	# barajadas con el dado del mapa (shuffle() usaría otro)
	for i in range(plantillas.size() - 1, 0, -1):
		var j := rng.randi() % (i + 1)
		var t = plantillas[i]
		plantillas[i] = plantillas[j]
		plantillas[j] = t
	for plantilla in plantillas:
		# primero entera; si no cabe, quitando opcionales uno a uno, en el orden de "quitar"
		var tipos: Array = plantilla.map(func(t): return t.trim_suffix("?"))
		var opcionales: Array = plantilla.filter(func(t): return t.ends_with("?")).map(func(t): return t.trim_suffix("?"))
		opcionales.sort_custom(func(p, q): return datos.quitar.find(p) < datos.quitar.find(q))
		var grupos := repartir(tipos, libres)
		while grupos.is_empty() and not opcionales.is_empty():
			var fuera: String = opcionales.pop_front()
			tipos = tipos.filter(func(t): return t != fuera)   # todos los de ese tipo: las dos mesillas a la vez
			grupos = repartir(tipos, libres)
		if grupos.is_empty():
			continue
		# en cada trozo, el sitio que sobra se reparte en huecos al azar (a los lados y entre muebles)
		var puestos := []
		for g in grupos.size():
			var ts: Array = grupos[g]
			if ts.is_empty():
				continue
			var trozo: Vector2 = libres[g]
			var ocupa := 0.0
			for t in ts:
				ocupa += Catalogo.MUEBLES[t].len
			var sobra: float = trozo.y - trozo.x - ocupa - SEPARA * (ts.size() - 1)
			var cortes := []
			for t in ts:
				cortes.append(rng.randf())
			cortes += [rng.randf() * 0.5, rng.randf() * 0.5]
			var suma := 0.0
			for v in cortes:
				suma += v
			var x: float = trozo.x + sobra * cortes[ts.size()] / suma
			for i in ts.size():
				var largo: float = Catalogo.MUEBLES[ts[i]].len
				var cx := roundf((x + largo / 2.0) / 2.0) * 2.0
				puestos.append(nuevo(ts[i], {"lado": "arriba", "base": base}, cx, zona))
				x += largo + SEPARA + (sobra * cortes[i] / suma if i < ts.size() - 1 else 0.0)
		if not puestos.all(func(m): return en_suelo(geo, hueco(m))):
			continue
		# el comprobador deja apuntado cada mueble que acepta: nos quedamos con los que quepan (casi siempre, todos)
		var quedan := puestos.filter(func(m): return paso == null or paso.cabe(hueco(m)))
		if not quedan.is_empty():
			return quedan
	return []


# Reparte los muebles, por orden, en los trozos libres: cada uno en el primero donde aún quepa. Devuelve un
# grupo de tipos por trozo, o [] si no caben todos.
static func repartir(tipos: Array, libres: Array) -> Array:
	var grupos := []
	for l in libres:
		grupos.append([])
	var i := 0
	var usado := 0.0
	for t in tipos:
		var largo: float = Catalogo.MUEBLES[t].len
		while i < libres.size() and usado + (SEPARA if not grupos[i].is_empty() else 0) + largo > libres[i].y - libres[i].x:
			i += 1
			usado = 0.0
		if i >= libres.size():
			return []
		usado += (SEPARA if not grupos[i].is_empty() else 0) + largo
		grupos[i].append(t)
	return grupos


# ═════════════ El repaso final de un sitio ═════════════

# 18 nov (lo pidió el dueño: un mueble le tapó la salida de una estancia y tuvo que empezar de nuevo): con todos los
# muebles del sitio ya puestos, los del sorteo y los puestos a mano (las tiendas, los pisos, las salas de los jefes, la
# galería...), se comprueba que delante de cada puerta queda sitio para Johnny y que desde cualquiera se llega andando
# a todas las demás y a todo el suelo. El mueble que lo estropee se quita (en el orden en que se pusieron: el primero
# que corta el paso). Devuelve lo quitado, como texto ("<tipo> en (x, y)"), para las pruebas. Con "quitar" a false
# solo lo dice, sin tocar nada (la prueba --muebles-paso).
const AISLADO_TOLERA := 4     # rincones sin salida que se aceptan en el repaso (en cuadritos de media casilla): detrás de un
                              # sofá puesto a mano queda a veces uno en el que Johnny no llega a caber de lado a lado
static var ultimo_paso: Paso   # (el del último repaso: la prueba --muebles-paso lo dibuja)
static var apuntar := false   # la prueba --muebles-paso: cada repaso que quita algo se apunta en "apuntados"
static var apuntados: Array = []   # [{sitio, muebles (los de antes), quitados}]

static func repasar(sitio: Dictionary, quitar := true) -> Array:
	var muebles: Array = sitio.get("muebles", [])
	if muebles.is_empty():
		return []
	var geo: Dictionary
	if sitio.has("apt"):
		geo = {"cols": sitio.apt.cols, "filas": sitio.apt.filas, "dueno": sitio.apt.dueno}
	elif sitio.has("dueno"):
		geo = {"cols": int(sitio.ancho / CASILLA), "filas": int(sitio.alto / CASILLA), "dueno": sitio.dueno}
	else:
		return []
	var ancho: float = geo.cols * CASILLA
	var alto: float = geo.filas * CASILLA
	# los puntos a los que hay que poder llegar: delante de cada salida y a los dos lados de cada puerta de dentro
	var salidas: Array = sitio.get("salidas", []).duplicate()
	var entrada: Dictionary = sitio.get("apt", {}).get("entrada", {})
	if not entrada.is_empty():   # (la del pasillo: al repasarse un piso aún no tiene sus salidas)
		salidas.append({"dir": entrada.lado, "en": (entrada.c + 1) * CASILLA})
	var puntos := []
	for s in salidas:
		var hacia: Vector2 = {"arriba": Vector2.DOWN, "abajo": Vector2.UP, "izquierda": Vector2.RIGHT}.get(s.dir, Vector2.LEFT)
		var en_pared: Vector2 = {"arriba": Vector2(s.en, MURO), "abajo": Vector2(s.en, alto - MURO),
			"izquierda": Vector2(MURO, s.en)}.get(s.dir, Vector2(ancho - MURO, s.en))
		puntos.append(punto_libre(geo, en_pared, hacia))
	for d in sitio.get("apt", {}).get("puertas", []):
		var medio := Vector2((d.c + d.ancho / 2.0) * CASILLA, (d.f + d.fondo / 2.0) * CASILLA)
		var cruza := Vector2.DOWN if d.fondo == 1 else Vector2.RIGHT   # (hueco en un tabique horizontal: de arriba abajo)
		puntos.append(punto_libre(geo, medio, cruza))
		puntos.append(punto_libre(geo, medio, -cruza))
	puntos = puntos.filter(func(p): return p != Vector2.INF)
	if puntos.is_empty():
		return []
	var paso := Paso.new(geo, puntos)
	paso.tolera = AISLADO_TOLERA
	ultimo_paso = paso
	if paso.siempre:
		return []   # (el plano, sin muebles, ya no cumple: no es cosa de los muebles)
	var quitados := []
	var quedan := []
	for m in muebles:
		if paso.cabe(choque(m)):
			quedan.append(m)
		else:
			quitados.append("%s en %s (%s)" % [m.tipo, Vector2(m.x, m.y).round(), paso.motivo])
	if quitar and not quitados.is_empty():
		if apuntar:
			apuntados.append({"sitio": sitio, "muebles": muebles, "quitados": quitados})
		sitio.muebles = quedan
		print("Muebles · en «%s» se quitan por cortar el paso: %s" % [sitio.get("nombre", "?"), ", ".join(quitados)])
	return quitados


# Lo que choca de un mueble, en el suelo (como mueble.gd: los de las paredes de los lados, solo "choque_lado" desde su pie)
static func choque(m: Dictionary) -> Rect2:
	var r := hueco(m)
	if m.lado in ["izquierda", "derecha"] and Catalogo.MUEBLES.has(m.tipo):
		var alto: float = minf(r.size.y, Catalogo.MUEBLES[m.tipo].get("choque_lado", r.size.y))
		r = Rect2(r.position.x, r.end.y - alto, r.size.x, alto)
	return r


# El primer sitio, desde "desde" hacia "hacia" (como mucho 160 unidades), donde cabe un personaje entero en el suelo
static func punto_libre(geo: Dictionary, desde: Vector2, hacia: Vector2) -> Vector2:
	for k in range(8, 168, 8):
		var p := desde + hacia * k
		if Muebles.en_suelo(geo, Rect2(p - Vector2(HOLGURA + 8, HOLGURA + 8), Vector2(HOLGURA + 8, HOLGURA + 8) * 2.0)):
			return p
	return Vector2.INF


# ═════════════ ¿Se sigue pudiendo pasar? ═════════════

# Para cada mueble nuevo dice si, después de ponerlo, se sigue pudiendo andar entre todos los "puntos" y no
# queda ningún rincón de suelo aislado (un zombi o la llave podrían caer ahí); si es así, lo da por puesto.
# Trabaja en una cuadrícula fina, de media casilla, con el hueco que necesita un personaje para pasar.
class Paso:
	const LADO := 16.0
	var cols := 0
	var filas := 0
	var libre := PackedByteArray()   # 1 = ahí cabe un personaje
	var quedan := 0                  # cuántas casillas libres hay
	var metas := []
	var siempre := false             # si el plano ya venía raro: mejor muebles de más que ninguno
	var tolera := 0                  # cuántos cuadritos de suelo sin salida se aceptan (el repaso final: AISLADO_TOLERA)
	var motivo := ""                 # por qué no cabe el último mueble que se ha mirado (para las pruebas)

	func _init(geo: Dictionary, puntos: Array) -> void:
		cols = geo.cols * 2
		filas = geo.filas * 2
		libre.resize(cols * filas)
		for f in filas:
			for c in cols:
				var centro := Vector2((c + 0.5) * LADO, (f + 0.5) * LADO)
				if Muebles.en_suelo(geo, Rect2(centro - Vector2(HOLGURA, HOLGURA), Vector2(HOLGURA, HOLGURA) * 2.0)):
					libre[f * cols + c] = 1
					quedan += 1
		for p in puntos:
			metas.append(int(p.y / LADO) * cols + int(p.x / LADO))
		siempre = metas.any(func(m): return libre[m] == 0) or alcanzables() != quedan

	# a cuántas casillas se llega andando desde la primera meta
	func alcanzables() -> int:
		var visto := PackedByteArray()
		visto.resize(libre.size())
		var pila: Array[int] = [metas[0]]
		visto[metas[0]] = 1
		var n := 1
		while not pila.is_empty():
			var i: int = pila.pop_back()
			var c := i % cols
			for j in [i - cols, i + cols, i - 1 if c > 0 else -1, i + 1 if c < cols - 1 else -1]:
				if j >= 0 and j < libre.size() and libre[j] == 1 and visto[j] == 0:
					visto[j] = 1
					n += 1
					pila.append(j)
		return n

	func cabe(r: Rect2) -> bool:
		if siempre:
			return true
		var zona := r.grow(HOLGURA)
		var quitadas: Array[int] = []
		for f in range(maxi(0, floori(zona.position.y / LADO)), mini(filas - 1, floori(zona.end.y / LADO)) + 1):
			for c in range(maxi(0, floori(zona.position.x / LADO)), mini(cols - 1, floori(zona.end.x / LADO)) + 1):
				var i := f * cols + c
				var centro := Vector2((c + 0.5) * LADO, (f + 0.5) * LADO)
				if libre[i] == 1 and zona.has_point(centro):
					libre[i] = 0
					quitadas.append(i)
		var tapa := not metas.all(func(m): return libre[m] == 1)
		var llega := 0 if tapa else alcanzables()
		motivo = "tapa una puerta" if tapa else "deja %d casillas de suelo sin salida" % (quedan - quitadas.size() - llega)
		if not tapa and llega >= quedan - quitadas.size() - tolera:
			quedan -= quitadas.size()
			return true
		for i in quitadas:
			libre[i] = 1
		return false
