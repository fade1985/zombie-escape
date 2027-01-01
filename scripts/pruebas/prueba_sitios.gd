# Pruebas de sitios: la sala de mantenimiento (--sala), el ascensor (--ascensor), las viviendas (--viviendas),
# el piso de los apartamentos (--piso), las puertas de dentro (--puertas), el pasillo de la planta y su cartel (--pasillo),
# la joyería (--joyeria) y cómo suena la pistola en cada sitio (--acustica). Parte de la cadena de la partida de prueba (ver partida_prueba.gd).
extends "res://scripts/pruebas/prueba_fotos.gd"


# Con "--captura --muebles-paso" (18 nov): genera muchas plantas de los tres edificios (las cuatro de cada uno, con cada
# minijefe y "--semillas N" semillas, 12 si no se dice) y, en cada sitio, repasa los muebles como al final de
# Planta.generar (Muebles.repasar, sin quitar nada): ningún mueble puede tapar una puerta ni dejar suelo al que no se
# llega. Dice cuántos sitios ha mirado y cada mueble que corta el paso (esperado: ninguno). Luego se cierra
func probar_muebles_paso() -> void:
	var n_semillas := int(Captura.dato("--semillas", "12"))
	var antes := Planta.semilla
	var sitios := 0
	var malos := 0
	var dibujados := {}   # una foto de cada sala con algún mueble mal puesto
	var quitados_al_generar := 0   # los repasos de Planta.generar que han tenido que quitar algo
	Muebles.apuntar = true
	for ed_id in ["apartamentos", "centro", "torre"]:
		var jefes: Array = Edificios.datos(ed_id).get("minijefes", [""])
		for k in n_semillas:
			for num in range(1, Planta.PLANTAS):
				Planta.semilla = 1000 + k * 37
				var su_jefe: String = jefes[(k + num) % jefes.size()]
				Muebles.apuntados = []
				var p := Planta.generar(num, ed_id, su_jefe)
				for ap in Muebles.apuntados:
					quitados_al_generar += 1
					var clave_q := "q-%s-%s" % [ed_id, ap.sitio.get("nombre", "?")]
					if not dibujados.has(clave_q):
						dibujados[clave_q] = true
						var ahora: Array = ap.sitio.muebles
						ap.sitio.muebles = ap.muebles   # (el plano con los muebles de antes del repaso)
						Muebles.repasar(ap.sitio, false)
						dibujar_paso(Muebles.ultimo_paso, ap.sitio, "captura-muebles-paso-%d.png" % dibujados.size())
						ap.sitio.muebles = ahora
				for sitio in p.sitios:
					sitios += 1
					var mal := Muebles.repasar(sitio, false)
					for q in mal:
						malos += 1
						print("Muebles-paso · %s planta %d (semilla %d, %s) «%s»: %s" % [ed_id, num, Planta.semilla, su_jefe,
							sitio.get("nombre", "?"), q])
					var clave := "%s-%s" % [ed_id, sitio.get("nombre", "?")]
					if not mal.is_empty() and not dibujados.has(clave):
						dibujados[clave] = true
						dibujar_paso(Muebles.ultimo_paso, sitio, "captura-muebles-paso-%d.png" % dibujados.size())
	Planta.semilla = antes
	Muebles.apuntar = false
	print("Muebles-paso · %d sitios mirados, %d muebles que cortan el paso (esperado: 0); %d sitios a los que el repaso ha tenido que quitar algún mueble al generarlos (mejor 0: que los puestos a mano no lo necesiten)" % [
		sitios, malos, quitados_al_generar])
	if malos > 0:
		Captura.fallar("hay muebles que cortan el paso")


# Con "--captura --atasco-johnny" (18 nov): la salida de emergencia de Johnny (johnny.gd, desatascar). En un piso:
#   1. Johnny metido a la fuerza dentro de un mueble y queriendo andar 2 s: sale al hueco libre más cercano
#   2. Johnny empujando la pared de arriba del pasillo 2 s: no se le mueve (contra una pared no está atascado)
# Foto: captura-atasco-johnny.png (ya fuera del mueble). Luego se cierra
func probar_atasco_johnny() -> void:
	nueva_planta(2)
	var piso := -1
	for i in planta.sitios.size():
		if planta.sitios[i].tipo == "apartamento" and not planta.sitios[i].muebles.is_empty():
			piso = i
			break
	await montar(piso, 0, false)
	var mueble: Node2D = get_tree().get_nodes_in_group("muebles").reduce(func(a, m): return m if a == null or \
		m.datos.w * m.datos.h > a.datos.w * a.datos.h else a, null)
	var dentro: Vector2 = mueble.global_position + Vector2(0, -mueble.datos.h / 2.0)
	johnny.global_position = dentro
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().physics_frame
	var encerrado_antes: bool = johnny.encerrado()
	Input.action_press("derecha")
	await get_tree().create_timer(2.0).timeout
	Input.action_release("derecha")
	await get_tree().create_timer(0.3).timeout
	print("Atasco (dentro de «%s»): encerrado al meterlo %s · ya fuera %s · se ha ido a %d unidades (esperado: true, true, menos de 120)" % [
		mueble.datos.tipo, encerrado_antes, not johnny.encerrado(), roundi(johnny.global_position.distance_to(dentro))])
	Captura.foto("captura-atasco-johnny.png")
	await montar(0, puerta_de_llegada(), false)
	johnny.global_position = Vector2(mapa.sitio.ancho / 2.0 + 200.0, Planta.MURO + 30.0)
	await get_tree().create_timer(0.3).timeout
	var antes: Vector2 = johnny.global_position
	Input.action_press("arriba")
	await get_tree().create_timer(2.0).timeout
	Input.action_release("arriba")
	print("Atasco (empujando la pared del pasillo): se ha movido %d unidades (esperado: menos de 20)" % roundi(
		johnny.global_position.distance_to(antes)))
	get_tree().quit()


# El plano de un repaso, a 4 píxeles por cuadrito de media casilla: muro en negro, suelo al que se llega en gris, suelo
# sin salida en rojo, los muebles en marrón (el que corta el paso, en amarillo) y los puntos de las puertas en verde
func dibujar_paso(paso: Muebles.Paso, sitio: Dictionary, archivo: String) -> void:
	var img := Image.create(paso.cols * 4, paso.filas * 4, false, Image.FORMAT_RGB8)
	var visto := PackedByteArray()
	visto.resize(paso.libre.size())
	var pila: Array[int] = [paso.metas[0]]
	visto[paso.metas[0]] = 1
	while not pila.is_empty():
		var i: int = pila.pop_back()
		for j in [i - paso.cols, i + paso.cols, i - 1 if i % paso.cols > 0 else -1, i + 1 if i % paso.cols < paso.cols - 1 else -1]:
			if j >= 0 and j < paso.libre.size() and paso.libre[j] == 1 and visto[j] == 0:
				visto[j] = 1
				pila.append(j)
	for i in paso.libre.size():
		var color := Color.BLACK
		if paso.libre[i] == 1:
			color = Color(0.45, 0.45, 0.45) if visto[i] == 1 else Color(0.9, 0.15, 0.15)
		img.fill_rect(Rect2i((i % paso.cols) * 4, (i / paso.cols) * 4, 4, 4), color)
	var malos := Muebles.repasar(sitio, false)
	for m in sitio.muebles:
		var r := Muebles.choque(m)
		var mal := malos.any(func(q): return q.begins_with("%s en %s" % [m.tipo, Vector2(m.x, m.y).round()]))
		img.fill_rect(Rect2i(Vector2i(r.position / 4.0), Vector2i((r.size / 4.0).ceil())),
			Color(1, 0.85, 0.1) if mal else Color(0.55, 0.35, 0.2))
	for meta in paso.metas:
		img.fill_rect(Rect2i((meta % paso.cols) * 4, (meta / paso.cols) * 4, 4, 4), Color(0.1, 0.9, 0.2))
	img.save_png("res://capturas/" + archivo)
	print("Muebles-paso · %s: %s" % [archivo, sitio.get("nombre", "?")])


# Con "--captura --pasillo": el pasillo de las cuatro plantas con ascensor (la baja y la 1ª a la 3ª), con su cartel
# pintado junto al ascensor (el número de la planta, de suelo a moldura) y, de momento, sin muebles. De cada una dice
# cuántos muebles tiene (esperado: 0) y cómo se llaman la planta y dos de sus puertas en el idioma de la prueba (en inglés,
# ruso y chino, un número más que en español: Planta.CALLE_ES_LA_PRIMERA), y saca captura-pasillo-<planta>.png, con Johnny
# delante del ascensor. Luego se cierra
func probar_pasillo() -> void:
	for num in [1, 2, 3, 4]:
		nueva_planta(num)
		await montar(0, 0, false)
		johnny.position = Vector2(planta.sitios[0].ancho / 2.0, planta.sitios[0].alto / 2.0)
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.8).timeout
		print("Pasillo de la planta %d: muebles %d (esperado: 3, las plantas junto al ascensor y junto a los pisos A y B; en la planta baja, la A es la sala de mantenimiento)" % [num - 1,
			get_tree().get_nodes_in_group("muebles").size()])
		print("  [%s] «%s» · puertas «%s» y «%s» (en español: «%s», «%s» y «%s»)" % [Idioma.actual, Planta.nombre_de(planta),
			Planta.nombre_de_sitio({"nombre": Planta.nombre_puerta(num, "A")}),
			Planta.nombre_de_sitio({"nombre": Planta.nombre_puerta(num, "D")}), planta.nombre,
			Planta.nombre_puerta(num, "A"), Planta.nombre_puerta(num, "D")])
		Captura.foto("captura-pasillo-%d.png" % (num - 1))
	get_tree().quit()


# Con "--captura --cartel-sala": la puerta de acero de la sala de mantenimiento en el pasillo de la planta baja (la A, de
# tools/puerta_servicio.py) y su cartel a la derecha (tools/cartel_mantenimiento.py), con Johnny delante: «MANTENIMIENTO»
# escrito en la placa lisa, en español, inglés, francés, ruso y chino. Fotos:
# captura-cartel-sala-<idioma>.png. Luego se cierra
func probar_cartel_sala() -> void:
	var antes := Idioma.actual
	await montar(0, 0, false)
	var puerta: Node2D = mapa.puertas[0]
	johnny.position = puerta.position + Vector2(-60, 90)
	johnny.get_node("Camara").reset_smoothing()
	for codigo in ["es", "en", "fr", "ru", "zh_CN"]:
		Idioma.poner(codigo, false)
		puerta.queue_redraw()
		await get_tree().create_timer(0.5).timeout
		print("Cartel de la sala en %s: «%s»" % [codigo, Idioma.t("Mantenimiento").to_upper()])
		Captura.foto("captura-cartel-sala-%s.png" % codigo)
	Idioma.poner(antes, false)
	get_tree().quit()


# Con "--captura --pasillo-baja" (M95): el pasillo de la planta baja de los Apartamentos con lo que lleva colgado en la pared
# de arriba (cuadros, la manguera de incendios y el extintor) y su alfombra larga, con Johnny a la izquierda, en medio y a la
# derecha (captura-pasillo-baja-izquierda.png, -medio.png y -derecha.png), y el de la 2ª planta, con la misma alfombra (M99,
# captura-pasillo-planta2.png). Dice qué cuelga en cada planta de las cuatro primeras (cuadros distintos en cada una: cuatro
# en la baja y cinco en las demás; la manguera y el extintor, solo en la baja) y si lleva alfombra (todas). Luego se cierra
func probar_pasillo_baja() -> void:
	await montar(0, 0, false)
	for donde in [["izquierda", 260.0], ["medio", 900.0], ["derecha", 1500.0]]:
		johnny.position = Vector2(donde[1], planta.sitios[0].alto / 2.0)
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.5).timeout
		Captura.foto("captura-pasillo-baja-%s.png" % donde[0])
	nueva_planta(2)
	await montar(0, puerta_de_llegada(), false)
	johnny.position = Vector2(900.0, planta.sitios[0].alto / 2.0)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.5).timeout
	Captura.foto("captura-pasillo-planta2.png")
	for num in range(1, 5):
		var pasillo: Dictionary = Planta.generar(num).sitios[0]
		var cuadros: Array = pasillo.colgados.map(func(c): return c.dibujo).filter(func(d): return d.begins_with("cuadro"))
		var otros: Array = pasillo.colgados.map(func(c): return c.dibujo).filter(func(d): return not d.begins_with("cuadro"))
		var distintos := {}
		for d in cuadros:
			distintos[d] = true
		print("Pasillo de la planta %d: %d cuadros (%d distintos) %s · además %s · alfombra %s" % [num, cuadros.size(),
			distintos.size(), cuadros, otros, pasillo.get("alfombra", false)])
	print("(esperado: en la 1, 4 cuadros distintos, manguera y dos extintores; en las demás, 5 distintos y un extintor (M94); alfombra en todas)")
	get_tree().quit()


# Con "--captura --salida": la salida de incendios del fondo del pasillo (la puerta roja de las escaleras, en el muro de la
# derecha, y su cartel EXIT en la pared de arriba), con Johnny delante: primero con la planta sin pasar (cartel apagado) y
# luego, al caer el jefe, con el cartel encendido y alumbrando. Dice si cada cosa está como toca y, al volver al pasillo de una
# planta ya pasada, que el cartel nace encendido y sin parpadeo. Fotos: captura-salida-cerrada.png y captura-salida-abierta.png.
# Luego se cierra
func probar_salida() -> void:
	nueva_planta(2)
	await montar(0, puerta_de_llegada(), false)
	var escaleras: Node2D = mapa.puertas[puerta_de_tipo("escaleras")]
	johnny.position = escaleras.llegada()
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.8).timeout
	print("Salida (planta sin pasar): se puede pasar %s, cartel encendido %s (esperado: false, false)" % [
		escaleras.abierta, escaleras.cartel.luce()])
	Captura.foto("captura-salida-cerrada.png")
	planta.jefa_muerta = true
	actualizar_puertas()
	print("Salida (cae el jefe): se puede pasar %s, cartel encendido %s, arrancando %s (esperado: true, true, true)" % [
		escaleras.abierta, escaleras.cartel.encendido, escaleras.cartel.arrancando >= 0.0])
	await get_tree().create_timer(2.0).timeout
	print("Salida (2 s después): cartel encendido %s, ya fijo %s (esperado: true, true)" % [
		escaleras.cartel.luce(), escaleras.cartel.arrancando < 0.0])
	Captura.foto("captura-salida-abierta.png")
	await montar(0, puerta_de_llegada(), false)
	escaleras = mapa.puertas[puerta_de_tipo("escaleras")]
	print("Salida (al volver al pasillo ya pasado): cartel encendido %s, ya fijo %s (esperado: true, true)" % [
		escaleras.cartel.luce(), escaleras.cartel.arrancando < 0.0])
	get_tree().quit()


# Con "--captura --portal": el felpudo de rejilla metálica del portal de los Apartamentos, de pie delante de la puerta de
# la calle (la de la izquierda de la planta baja; tools/felpudo_portal_gpt.py), con Johnny apartado para que se vea entero.
# Foto: captura-portal.png. Luego se cierra
func probar_portal() -> void:
	nueva_planta(1)
	await montar(0, puerta_de_llegada(), false)
	johnny.position = Vector2(300, planta.sitios[0].alto / 2.0 + 90)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.6).timeout
	Captura.foto("captura-portal.png")
	get_tree().quit()


# Con "--captura --llegada": por dónde se llega a cada planta. La planta baja (el portal del edificio) tiene su puerta de
# llegada a la izquierda; las demás plantas, ninguna: se llega por las escaleras de la derecha, las mismas por las que se
# sale, y la azotea, por la escalera de su derecha (como la salida de incendios). De cada una dice cuántas puertas tiene a la izquierda, por
# cuál se llega y a cuánto de ella aparece Johnny; y subiendo de verdad (subir, de la 1ª a la 2ª y de la 3ª a la azotea) dónde
# aparece. Fotos: captura-llegada-<planta>.png (la planta baja, con la puerta de la calle, y la 1ª y la 2ª, con Johnny recién llegado) y captura-llegada-izquierda.png (el otro extremo del
# pasillo de la 1ª, sin puerta). Luego se cierra
func probar_llegada() -> void:
	for num in [1, 2, 3, 5]:
		nueva_planta(num)
		await montar(0, puerta_de_llegada(), false)
		await get_tree().create_timer(0.6).timeout
		avisar_llegada("Montada")
		if num in [1, 2, 3]:
			Captura.foto("captura-llegada-%d.png" % num)
		if num == 2:
			# y el otro extremo del pasillo, donde estaba la puerta de llegada: ahora, pared lisa
			johnny.position = Vector2(150, planta.sitios[0].alto / 2.0)
			johnny.get_node("Camara").reset_smoothing()
			await get_tree().create_timer(0.6).timeout
			Captura.foto("captura-llegada-izquierda.png")
	for num in [2, 4]:
		nueva_planta(num)
		await montar(0, puerta_de_llegada(), false)
		await subir()
		await get_tree().create_timer(0.6).timeout
		avisar_llegada("Subiendo a la planta %d" % (num + 1))
	get_tree().quit()


# Lo que dice probar_llegada de la planta en la que se está
func avisar_llegada(texto: String) -> void:
	var izquierda: int = planta.sitios[0].salidas.filter(func(s): return s.dir == "izquierda").size()
	var llega: Node2D = mapa.puertas[puerta_de_llegada()]
	var baja: bool = planta.num == 1   # (solo el portal tiene la puerta a la izquierda; la azotea, como las demás, a la derecha)
	print("%s: planta %d, puertas a la izquierda %d (esperado %d), llega por la %s (esperado %s), Johnny a %d de ella (esperado 60)" % [
		texto, planta.num, izquierda, 1 if baja else 0, llega.salida.dir, "izquierda" if baja else "derecha",
		roundi(johnny.position.distance_to(llega.position))])


# Con "--captura --piso": el piso de los apartamentos (apartamento.gd: PLANO_PASILLO), siempre el mismo. Primero lo
# genera con la puerta abajo y con ella arriba y mira que esté bien: la puerta en el centro y justo un salón, una
# cocina, un dormitorio de matrimonio y otro individual, cada uno con su baño dentro (con una sola puerta, a él). Luego,
# en la 1ª planta, entra en uno con la puerta abajo (los de encima del pasillo del edificio) y en otro con ella arriba
# (los de debajo), sin zombis, y de cada uno dice sus habitaciones, si está sin muebles, si la puerta está en el centro
# y si desde ella se llega andando a todas, y dibuja su plano con letras (S salón, C cocina, M dormitorio de
# matrimonio, I individual, B baño, . pasillo, # muro, E la entrada). Fotos: lo que se ve al entrar
# (captura-piso-abajo-entrada.png y -arriba-entrada.png), cada dormitorio, el salón, la cocina y los dos baños con
# Johnny dentro y la penumbra, para ver sus muebles y sus luces (captura-piso-abajo-matrimonio.png, -individual.png,
# -salon.png, -cocina.png, -bano-matrimonio.png, -bano-individual.png, y las mismas con -arriba) y el piso
# entero, sin niebla ni penumbra (captura-piso-abajo.png y -arriba.png). Luego se cierra
func probar_piso() -> void:
	var mal := []
	for lado in ["abajo", "arriba"]:
		var otro := Apartamento.generar(false, lado)
		if otro.get("forma", "") != "pasillo" or otro.entrada.c != (otro.cols - Apartamento.PUERTA) / 2:
			mal.append(lado)
			continue
		var hay: Array = otro.salas.map(func(s): return s.get("tipo", "") if s.uso == "dormitorio" else s.uso)
		hay.sort()
		var banos_bien := true
		for b in otro.salas.filter(func(s): return s.uso == "bano"):
			if b.puertas.size() != 1 or otro.salas[b.dueno_bano].get("bano", -1) != b.id or not b.dueno_bano in [b.puertas[0].a, b.puertas[0].b]:
				banos_bien = false
		if hay != ["bano", "bano", "cocina", "individual", "matrimonio", "pasillo", "salon"] or not banos_bien:
			mal.append(lado)
	print("Piso: con la puerta abajo y arriba, mal %s (esperado: [])" % [mal])
	nueva_planta(2)
	var letra := {"salon": "S", "cocina": "C", "matrimonio": "M", "individual": "I", "bano": "B", "pasillo": "."}
	for lado in ["abajo", "arriba"]:
		var idx := -1
		for i in planta.sitios.size():
			if planta.sitios[i].tipo == "apartamento" and planta.sitios[i].apt.entrada.lado == lado:
				idx = i
				break
		if idx < 0:
			print("Piso: en la 1ª planta no hay ninguno con la puerta %s" % lado)
			continue
		var sitio: Dictionary = planta.sitios[idx]
		var apt: Dictionary = sitio.apt
		sitio.limpio = true   # sin zombis: aquí se mira el piso
		await montar(idx, 0, false)
		await get_tree().create_timer(0.4).timeout
		Captura.foto("captura-piso-%s-entrada.png" % lado)
		# los dos dormitorios, el salón, la cocina y los dos baños, con Johnny dentro: sus muebles y sus luces, con la penumbra
		for s in apt.salas:
			if s.uso in ["dormitorio", "salon", "cocina", "bano"]:
				johnny.position = s.centro
				await get_tree().create_timer(0.8).timeout
				var nombre: String = s.get("tipo", s.uso) if s.uso != "bano" else "bano-" + apt.salas[s.dueno_bano].tipo
				Captura.foto("captura-piso-%s-%s.png" % [lado, nombre])
		# L36: el pasillo, con sus manchas de sangre sueltas (de 6 a 8, distintas, con salpicones alrededor) y el suelo ya sin la mancha pintada; Johnny,
		# junto a la primera, para que se vea con su linterna
		var de_sangre: Array = mapa.restos.filter(func(r): return r.dibujo.resource_path.get_file().begins_with("sangre-suelo"))
		if not de_sangre.is_empty():
			johnny.position = de_sangre[0].pos + Vector2(-50, 0)
			await get_tree().create_timer(0.8).timeout
			Captura.foto("captura-piso-%s-pasillo.png" % lado)
		var sangre: Array = de_sangre.map(func(r): return r.dibujo.resource_path.get_file())
		var distintas := {}
		for n in sangre:
			distintas[n] = true
		print("Piso (puerta %s): manchas de sangre en el pasillo %s, distintas %d (esperado: de 6 a 8, todas distintas) · gotas de salpicón %d (esperado: muchas)" % [
			lado, sangre, distintas.size(), mapa.salpicones.size()])
		print("Piso (puerta %s): %d × %d casillas · %s" % [lado, apt.cols, apt.filas,
			" · ".join(apt.salas.map(func(s): return "%s %d×%d" % [s.nombre, s.ancho, s.fondo]))])
		# (de momento, solo los puestos a mano: los 4 del dormitorio de matrimonio, los 4 del individual, los 7 del salón, los 5
		# de la cocina y los 3 de cada baño)
		print("Piso (puerta %s): muebles %d (esperado: 26, los puestos a mano; Muebles.de_piso)" % [lado,
			get_tree().get_nodes_in_group("muebles").size()])
		# las lámparas encendidas del piso (las de pie y las lamparitas de las mesillas) parpadean todas, como si fallase la luz
		var lamparas := 0
		var parpadean := 0
		for m in get_tree().get_nodes_in_group("muebles"):
			for hijo in m.get_children():
				if hijo.get("parpadea") != null:
					lamparas += 1
					parpadean += 1 if hijo.parpadea else 0
		print("Piso (puerta %s): lámparas encendidas %d, parpadean %d (esperado: las mismas)" % [lado, lamparas, parpadean])
		var salida: Dictionary = sitio.salidas[0]
		print("Piso (puerta %s): la puerta, en la pared de %s %s y en su centro %s (esperado: true y true)" % [
			lado, salida.dir, salida.dir == lado, is_equal_approx(salida.en, sitio.ancho / 2.0)])
		var red: RID = mapa.get_node("Navegacion").get_navigation_map()
		var llega := []
		for s in apt.salas:
			# (al punto andable más cercano a su centro, que puede caer en un mueble; el baño del superviviente, cerrado)
			if planta.superviviente.get("sitio", -1) == idx and planta.superviviente.sala == s.id:
				llega.append("%s cerrado, con el superviviente" % s.nombre)
				continue
			var meta := NavigationServer2D.map_get_closest_point(red, s.centro)
			var camino := NavigationServer2D.map_get_path(red, johnny.position, meta, true)
			llega.append("%s %s" % [s.nombre, mapa.zona_en(meta) == s.id and not camino.is_empty() and camino[-1].distance_to(meta) < 24.0])
		print("Piso (puerta %s): desde la entrada se llega andando a %s (esperado: todas true)" % [lado,
			" · ".join(llega)])
		for f in apt.filas:
			var linea := ""
			for c in apt.cols:
				var v: int = apt.dueno[f * apt.cols + c]
				var entrada: bool = (c - apt.entrada.c) in [0, 1] and (f < Apartamento.BORDE if lado == "arriba" else f >= apt.filas - Apartamento.BORDE)
				var sala: Dictionary = apt.salas[maxi(v, 0)]
				linea += "E" if entrada else "#" if v == -1 else " " if v == -2 else letra[sala.tipo if sala.uso == "dormitorio" else sala.uso]
			print("    " + linea)
		await foto_entera(sitio, "captura-piso-%s.png" % lado)
	get_tree().quit()


# Con "--captura --piso-cazador": el piso del cazador (Apartamento.PLANO_CAZADOR), con la puerta abajo y arriba. En plantas
# con semillas seguidas, hasta tener uno de cada: dice sus habitaciones, que estén todos sus muebles (Muebles.repasar no ha quitado
# ninguno), sus zombis, su tele y si desde la entrada se llega andando a todas. Fotos: captura-cazador-<lado>-<estancia>.png
# y el piso entero (captura-cazador-<lado>.png), sin zombis. Luego se cierra
func probar_piso_cazador() -> void:
	var hechos := []
	for i in 30:
		if hechos.size() == 2:
			break
		Planta.semilla = 500 + i
		Planta.piso_cazador = 2
		nueva_planta(2)
		Planta.piso_cazador = 0
		var idx := -1
		for k in planta.sitios.size():
			if planta.sitios[k].get("apt", {}).get("especial", "") == "cazador":
				idx = k
		if idx < 0:
			print("Cazador: la planta no lo tiene (esperado: siempre)")
			break
		var sitio: Dictionary = planta.sitios[idx]
		var apt: Dictionary = sitio.apt
		var lado: String = apt.entrada.lado
		if lado in hechos or planta.superviviente.get("sitio", -1) == idx:
			continue
		hechos.append(lado)
		print("Cazador (puerta %s): %s" % [lado, " · ".join(apt.salas.map(func(s): return "%s %d×%d" % [s.nombre, s.ancho, s.fondo]))])
		var faltan := []
		var pedidos := 0
		var estan: Array = sitio.muebles.map(func(m): return [m.zona, m.tipo])
		for s in apt.salas:
			pedidos += Catalogo.SALAS["%s-cazador" % s.uso].colocados[lado].size()
			for c in Catalogo.SALAS["%s-cazador" % s.uso].colocados[lado]:
				var en := estan.find([s.id, c[0]])
				if en < 0:
					faltan.append("%s (%s)" % [c[0], s.nombre])
				else:
					estan.remove_at(en)
		print("Cazador (puerta %s): muebles quitados por estorbar %s (esperado: []) · zombis %d (esperado: 1, el cazador) · muebles %d (esperado: %d)" % [
			lado, faltan, sitio.zombis.size(), sitio.muebles.size(), pedidos])
		if lado == "arriba":   # la tele, encendida, como la de las noticias
			for m in sitio.muebles:
				if m.tipo == "cazatele":
					m.tele = true
					sitio.tele = {"estado": "encendida"}
		sitio.limpio = true   # sin zombis: aquí se mira el piso
		planta.cientifico = {}   # (sin la página del dosier, que se abriría y lo dejaría todo en pausa)
		var rescatados: Array = Guardado.cargar().rescatados.duplicate()
		Guardado.cambiar(func(x): x.rescatados = ["policia"])   # (con alguien en los trasteros, la nevera y la encimera se abren)
		await montar(idx, 0, false)
		Guardado.cambiar(func(x): x.rescatados = rescatados)
		print("Cazador (puerta %s): con comida, se pueden abrir %s (esperado: cazanevera y cazafregadero)" % [lado, mapa.muebles.filter(
			func(m): return m.datos.tipo in Objetos.MUEBLES_CON_COMIDA and m.has_node("Zona")).map(func(m): return m.datos.tipo)])
		await get_tree().create_timer(0.4).timeout
		Captura.foto("captura-cazador-%s-entrada.png" % lado)
		var fuegos: int = mapa.muebles.filter(func(m): return m.has_node("Fuego")).size()
		var luces: int = mapa.muebles.filter(func(m): return m.datos.tipo in ["cazalampara", "cazamesilla"] and not m.has_node("Sombra")).size()
		print("Cazador (puerta %s): chimenea con fuego %d, lámparas encendidas %d, tele de las noticias %s (esperado: 1, 5 y %s: si le ha tocado a este piso)" % [
			lado, fuegos, luces, mapa.tele_salon != null, sitio.has("tele")])
		print("Cazador (puerta %s): faroles encendidos %d, botiquín %d, colgados de los otros pisos %d (esperado: 3, 1 y 0)" % [
			lado, mapa.cosas.get_children().filter(func(n): return n.name.begins_with("Farol")).size(), mapa.armaritos.size(), sitio.get("colgados_bano", []).size()])
		var red: RID = mapa.get_node("Navegacion").get_navigation_map()
		var desde: Vector2 = johnny.position
		var llega := []
		for s in apt.salas:
			var meta := NavigationServer2D.map_get_closest_point(red, s.centro)
			var camino := NavigationServer2D.map_get_path(red, desde, meta, true)
			llega.append("%s %s" % [s.nombre, mapa.zona_en(meta) == s.id and not camino.is_empty() and camino[-1].distance_to(meta) < 24.0])
		print("Cazador (puerta %s): desde la entrada se llega andando a %s (esperado: todas true)" % [lado, " · ".join(llega)])
		for s in apt.salas:
			johnny.position = NavigationServer2D.map_get_closest_point(red, s.centro)
			await get_tree().create_timer(0.8).timeout
			Captura.foto("captura-cazador-%s-%s.png" % [lado, s.uso])
		await probar_premios_cazador(lado)
		await foto_entera(sitio, "captura-cazador-%s.png" % lado)
		$Pantalla.show()
		johnny.get_node("Camara").zoom = Vector2.ONE
		Temblor.desplazamiento = Vector2.ZERO
	print("Cazador: probado con la puerta %s (esperado: abajo y arriba)" % [hechos])
	# el botón de F9, «Ir a» → «Piso del cazador»
	await ir_al_cazador()
	print("Cazador: con el botón de F9 se llega a su piso %s y queda apagado para la partida %s (esperado: true y true)" % [
		mapa.sitio.get("apt", {}).get("especial", "") == "cazador", Planta.piso_cazador == 0])
	get_tree().quit()


# El armero y el baúl del dormitorio del cazador, abiertos con la E: la escopeta Poco común y dos montones de cartuchos. Antes, con una
# escopeta mejor encima, o con dos armas a distancia, el armero no se abre
func probar_premios_cazador(lado: String) -> void:
	var de := {}
	for m in mapa.muebles:
		de[m.datos.tipo] = m
	var usar_en := func(m: Node2D, foto: String) -> void:
		johnny.position = m.position + Vector2(0, 24)
		await get_tree().create_timer(0.3).timeout
		pulsar_accion("usar", true)
		await get_tree().physics_frame
		pulsar_accion("usar", false)
		await get_tree().create_timer(0.2).timeout
		Captura.foto(foto)
		await get_tree().create_timer(1.2).timeout
	armas_guardadas.assign([])
	johnny.calidades.clear()
	johnny.municion.clear()
	johnny.cargadores.clear()
	await usar_en.call(de.cazaarmero, "captura-cazador-%s-armero-llave.png" % lado)
	await usar_en.call(de.cazabaul, "captura-cazador-%s-baul-llave.png" % lado)
	print("Cazador (puerta %s): sin su llave se abren el armero %s y el baúl %s (esperado: false y false)" % [lado,
		de.cazaarmero.datos.get("abierto", false), de.cazabaul.datos.get("abierto", false)])
	mapa.sitio.llave_cazador = true
	llevar_arma("escopeta", 2)
	await usar_en.call(de.cazaarmero, "captura-cazador-%s-armero-ya.png" % lado)
	print("Cazador (puerta %s): con una escopeta mejor, el armero se abre %s y la suya sigue siendo de calidad %d (esperado: false y 2)" % [
		lado, de.cazaarmero.datos.get("abierto", false), johnny.calidad("escopeta")])
	johnny.huecos.fuego = ""
	armas_guardadas.assign([])
	johnny.calidades.clear()
	johnny.municion.clear()
	johnny.cargadores.clear()
	llevar_arma("pistola")
	llevar_arma("mp5")
	await usar_en.call(de.cazaarmero, "captura-cazador-%s-armero-dos.png" % lado)
	print("Cazador (puerta %s): con dos armas a distancia, el armero se abre %s y lleva %s y %s (esperado: false, mp5 y [\"pistola\"])" % [
		lado, de.cazaarmero.datos.get("abierto", false), johnny.huecos.fuego, armas_guardadas])
	johnny.huecos.fuego = ""   # (suelta una)
	armas_guardadas.assign([])
	llevar_arma("pistola")
	await usar_en.call(de.cazaarmero, "captura-cazador-%s-armero.png" % lado)
	print("Cazador (puerta %s): del armero, %s de calidad %d, con %d partidas más, de repuesto %s, abierto %s (esperado: escopeta, 1, 1, [\"pistola\"], true)" % [
		lado, johnny.huecos.fuego, johnny.calidad("escopeta"), johnny.quedan_de("escopeta"), armas_guardadas, de.cazaarmero.datos.get("abierto", false)])
	var antes: int = johnny.cuanta("cartuchos")
	await usar_en.call(de.cazaarmero, "captura-cazador-%s-armero-otra.png" % lado)
	await usar_en.call(de.cazabaul, "captura-cazador-%s-baul.png" % lado)
	print("Cazador (puerta %s): del baúl, %d cartuchos (esperado: 24, dos montones de 12)" % [lado, johnny.cuanta("cartuchos") - antes])
	# el armario, las mesillas y el escritorio, que se registran como los de los demás pisos
	var abiertos := []
	for m in mapa.muebles:
		if m.datos.tipo in ["cazaarmario", "cazamesilla", "cazaescritorio"]:
			await usar_en.call(m, "captura-cazador-%s-%s.png" % [lado, m.datos.tipo])
			abiertos.append([m.datos.tipo, m.datos.get("abierto", false)])
	# y dan materiales: el escritorio, cerrado y abierto hasta que suelte uno (la mayoría de las veces está vacío)
	var antes_piezas := mochila.filter(func(id): return id.begins_with("pieza_")).size()
	var veces := 0
	johnny.position = de.cazaescritorio.position + Vector2(0, 24)
	while mochila.filter(func(id): return id.begins_with("pieza_")).size() == antes_piezas and veces < 60:
		veces += 1
		de.cazaescritorio.datos.abierto = false
		abrir_mueble(de.cazaescritorio)
		await get_tree().create_timer(0.1).timeout
		if veces % 10 == 0:
			await get_tree().create_timer(0.8).timeout   # (lo que tarda en llegar a Johnny)
	print("Cazador (puerta %s): registrados %s (esperado: todos true) · el escritorio da material %s (esperado: true; a las %d veces)" % [
		lado, abiertos, mochila.filter(func(id): return id.begins_with("pieza_")).size() > antes_piezas, veces])


# Con "--captura --zombis-sala": cuántos zombis hay en cada habitación de los apartamentos (planta.gd, horda: el reparto
# del presupuesto y, además, EXTRA_POR_SALA de más en cada una). En doce plantas (de la baja a la 5ª) cuenta los
# zombis de cada piso y dice qué habitaciones se quedan con menos de 2 (esperado: ninguna, salvo que no quepan), si hay
# alguno a menos de LEJOS_PUERTA de la puerta de entrada o dos a menos de 60 uno de otro (esperado: 0 y 0), y saca
# captura-zombis-sala.png con el piso con más zombis, entero. Las tiendas del centro comercial no cuentan. Luego se cierra
# Con "--captura --edificio centro --zombis-tienda": cuántos zombis hay en las tiendas del centro comercial (planta.gd,
# horda; M84). En doce plantas (de la baja a la 4ª) cuenta los de cada tienda (sin las de los jefes) y los de cada
# sala, por tipo de sala, y dice si hay alguno a menos de LEJOS_PUERTA de la puerta o dos a menos de 60. Saca
# captura-zombis-tienda.png con la tienda con más zombis, entera y sin penumbra. Luego se cierra
func probar_zombis_tienda() -> void:
	var tiendas := 0
	var total := 0
	var minimo := 999
	var maximo := 0
	var por_uso := {}      # uso de la sala → [salas, zombis]
	var cerca_puerta := 0
	var juntos := 0
	var mejor := {}
	for i in 12:
		Planta.semilla = 1000 + i
		var num := 1 + i % 4
		var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
		for idx in p.sitios.size():
			var s: Dictionary = p.sitios[idx]
			if s.get("tienda", "") == "" or s.tipo == "jefe":
				continue
			tiendas += 1
			var n: int = s.zombis.size()
			total += n
			minimo = mini(minimo, n)
			maximo = maxi(maximo, n)
			if mejor.is_empty() or n > mejor.n:
				mejor = {"n": n, "semilla": 1000 + i, "num": num, "idx": idx}
			var puerta := Vector2(s.salidas[0].en, Planta.MURO + 52 if s.salidas[0].dir == "arriba" else s.alto - Planta.MURO - 52)
			var cuenta := {}
			for z in s.zombis:
				var id: int = s.apt.dueno[int(z.pos.y / Planta.CASILLA) * s.apt.cols + int(z.pos.x / Planta.CASILLA)]
				cuenta[id] = cuenta.get(id, 0) + 1
				if z.pos.distance_to(puerta) < Planta.LEJOS_PUERTA:
					cerca_puerta += 1
			for a in n:
				for b in range(a + 1, n):
					if s.zombis[a].pos.distance_to(s.zombis[b].pos) < 60.0:
						juntos += 1
			for sala in s.apt.salas:
				var u: String = sala.uso
				var par: Array = por_uso.get(u, [0, 0])
				por_uso[u] = [par[0] + 1, par[1] + cuenta.get(sala.id, 0)]
	print("Zombis por tienda: %d tiendas | %d zombis | media %.1f | mínimo %d | máximo %d" % [tiendas, total,
		float(total) / maxi(tiendas, 1), minimo, maximo])
	for u in por_uso:
		print("  sala «%s»: %d salas, media %.1f zombis" % [u, por_uso[u][0], float(por_uso[u][1]) / maxi(por_uso[u][0], 1)])
	print("Cerca de la puerta: %d (esperado 0) | parejas a menos de 60: %d (esperado 0)" % [cerca_puerta, juntos])
	# la foto: la tienda con más zombis, sin penumbra y con todo a la vista
	Planta.semilla = mejor.semilla
	nueva_planta(mejor.num)
	Planta.semilla = 0
	luz.alternar()
	montar(mejor.idx, 0, false)
	for sala in planta.sitios[mejor.idx].apt.salas:
		mapa.vistas[sala.id] = true
	var sitio: Dictionary = planta.sitios[mejor.idx]
	johnny.position = Vector2(sitio.ancho / 2.0, sitio.alto / 2.0)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.8).timeout
	Captura.foto("captura-zombis-tienda.png")
	get_tree().quit()


# Con "--captura --durmientes-planta": cuántos durmientes (zombis que no son jefes) trae cada planta de cada edificio al
# generarse, con 8 semillas por planta (el guardia de la llave maestra, aparte). No cuenta los que llegan luego (la horda del
# rescate, los eventos, los que llama un jefe, los de la alarma). Para saber cuánto mutágeno da una partida
func probar_durmientes_planta() -> void:
	for ed in Edificios.LISTA:
		var linea := []
		var suma := 0.0
		for num in range(1, Planta.PLANTAS + 1):
			var total := 0
			var minimo := 9999
			var maximo := 0
			for i in 8:
				Planta.semilla = 2000 + i * 7 + num
				var minis: Array = Edificios.LISTA[ed].minijefes
				var jefe: String = minis[num - 1] if num <= minis.size() else Edificios.LISTA[ed].final
				var p: Dictionary = Planta.generar(num, ed, jefe)
				var n := 0
				for s in p.sitios:
					for z in s.zombis:
						if not z.tipo in JEFES:
							n += 1
				if p.get("guardia", {}).size() > 0:
					n += 1
				total += n
				minimo = mini(minimo, n)
				maximo = maxi(maximo, n)
			suma += total / 8.0
			linea.append("planta %d: %.0f (%d-%d)" % [num, total / 8.0, minimo, maximo])
		print("Durmientes de %s: %s | partida entera: %.0f" % [ed, " · ".join(linea), suma])
	Planta.semilla = 0
	get_tree().quit()


func probar_zombis_sala() -> void:
	var pisos := 0
	var total := 0
	var mas := 0
	var pocos := {}        # habitaciones con menos de 2 zombis: cuántas veces, por nombre
	var cerca_puerta := 0
	var juntos := 0
	var salas_n := 0
	var tipos := {}   # cuántos de cada tipo (la vecina, desde el 8 nov, en los apartamentos)
	for i in 12:
		Planta.semilla = 1000 + i
		var num := 1 + i % 5
		var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
		for idx in p.sitios.size():
			var s: Dictionary = p.sitios[idx]
			if s.tipo != "apartamento" or s.get("tienda", "") != "":
				continue
			pisos += 1
			total += s.zombis.size()
			var puerta := Vector2(s.salidas[0].en, Planta.MURO + 52 if s.salidas[0].dir == "arriba" else s.alto - Planta.MURO - 52)
			var cuenta := {}
			for z in s.zombis:
				tipos[z.tipo] = tipos.get(z.tipo, 0) + 1
				var c := int(z.pos.x / Planta.CASILLA)
				var f := int(z.pos.y / Planta.CASILLA)
				var id: int = s.apt.dueno[f * s.apt.cols + c]
				cuenta[id] = cuenta.get(id, 0) + 1
				if z.pos.distance_to(puerta) < Planta.LEJOS_PUERTA:
					cerca_puerta += 1
			for a in s.zombis.size():
				for b in range(a + 1, s.zombis.size()):
					if s.zombis[a].pos.distance_to(s.zombis[b].pos) < 60.0:
						juntos += 1
			var cerrada: int = p.superviviente.sala if p.superviviente.get("sitio", -1) == idx else -1
			for sala in s.apt.salas:
				if sala.id == cerrada or sala.uso == "acorazada":
					continue
				salas_n += 1
				if cuenta.get(sala.id, 0) < 2:
					var clave := "%s %d×%d" % [sala.nombre, sala.ancho, sala.fondo]
					pocos[clave] = pocos.get(clave, 0) + 1
	Planta.semilla = 0
	print("Zombis por habitación: %d pisos, %d habitaciones, %d zombis (%.1f por piso, %.1f por habitación)" % [
		pisos, salas_n, total, float(total) / maxi(pisos, 1), float(total) / maxi(salas_n, 1)])
	print("Zombis por habitación: con menos de 2: %s (esperado: ninguna)" % [pocos])
	print("Zombis por habitación: de cada tipo %s (esperado: entre ellos, vecinas)" % [tipos])
	print("Zombis por habitación: a menos de %d de la puerta %d, dos a menos de 60: %d (esperado: 0 y 0)" % [
		int(Planta.LEJOS_PUERTA), cerca_puerta, juntos])
	# la foto: un piso de la 3ª planta, con todos sus zombis a la vista
	nueva_planta(3)
	var mejor := -1
	for idx in planta.sitios.size():
		var s: Dictionary = planta.sitios[idx]
		if s.tipo == "apartamento" and s.get("tienda", "") == "" and (mejor < 0 or s.zombis.size() > planta.sitios[mejor].zombis.size()):
			mejor = idx
	var sitio: Dictionary = planta.sitios[mejor]
	print("Zombis por habitación: foto del piso con %d zombis" % sitio.zombis.size())
	await montar(mejor, 0, false)
	await get_tree().create_timer(0.4).timeout
	await foto_entera(sitio, "captura-zombis-sala.png")
	get_tree().quit()


# ── Volver a un sitio ──

# Cómo está el sitio ahora: cada zombi vivo (dónde, con cuánta vida y si duerme), los cuerpos, lo que hay por el suelo,
# la sangre y cuántos nodos tiene (si al volver se pusiera algo dos veces, aquí se notaría)
func foto_sitio() -> Dictionary:
	var vivos := {}
	for z in get_tree().get_nodes_in_group("zombis"):
		vivos[z.get_instance_id()] = [z.position, z.vida, z.get("dormido")]
	var cosas: Array = mapa.cosas.get_children().filter(func(n): return n != johnny and not n in supervivientes.equipo)
	var sangre := 0
	for n in cosas:
		if n is Mancha:
			sangre += n.celdas.size()
	return {"vivos": vivos, "cuerpos": cosas.filter(func(n): return n.get("estado") == "muerto").size(),
		"suelo": cosas.filter(func(n): return n.get_script() == BILLETE).size(), "sangre": sangre,
		"nodos": cosas.size() + mapa.get_child_count()}


# Va al sitio "fuera", espera un poco, vuelve y dice si lo que había sigue igual
func ida_y_vuelta(que: String, fuera: int) -> void:
	var idx := aqui
	var el_mapa := mapa
	var antes := foto_sitio()
	await montar(fuera, 0, false)
	var parado: bool = mapas.get(idx) == el_mapa and not el_mapa.is_inside_tree()
	var minimapa: int = $Pantalla/Minimapa.zombis_en(idx)
	await get_tree().create_timer(0.4).timeout
	await montar(idx, 0, false)
	var ahora := foto_sitio()
	var distinto: Array = antes.keys().filter(func(k): return antes[k] != ahora[k])
	print("Volver · %s: el mismo mapa %s, parado fuera %s, en el minimapa %d · %d vivos, %d cuerpos, %d por el suelo, %d de sangre, %d nodos · distinto: %s (esperado: true, true, nada)" % [
		que, is_same(mapa, el_mapa), parado, minimapa, ahora.vivos.size(), ahora.cuerpos, ahora.suelo, ahora.sangre, ahora.nodos, distinto])


# Cuántos nodos hay, en la escena y fuera de ella, y la memoria
func nodos_ahora() -> String:
	return "%d nodos (%d fuera de la escena), %.0f MB" % [Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), Performance.get_monitor(Performance.MEMORY_STATIC) / 1000000.0]


# Con "--captura --minimapa": el minimapa (minimapa.gd) en cada sitio: la sala de mantenimiento (captura-minimapa-mant.png),
# el pasillo con todos los pisos del mismo tamaño (-pasillo), un piso al entrar (-piso) y tras pasar a otra habitación
# (-piso2), con las cámaras del técnico (-camaras) y la habitación del jefe, con su barra y sin el nombre del sitio (-jefe) y,
# al quitarse la barra, con él (-jefe-sin-barra). Luego se cierra
func probar_minimapa() -> void:
	johnny.vida = 9999
	var mini = $Pantalla/Minimapa
	await get_tree().create_timer(0.5).timeout
	print("Minimapa · en «%s», plano del sitio: %s (esperado: mantenimiento, true)" % [planta.sitios[aqui].tipo, mini.dentro()])
	Captura.foto("captura-minimapa-mant.png")
	await montar(0, 0, false)
	await get_tree().create_timer(0.5).timeout
	var anchos := {}
	for c in mini.casillas():
		if c.get("sitio", 0) > 0:
			anchos[c.r.size] = true
	print("Minimapa · pasillo, plano del sitio: %s · tamaños de los pisos: %s (esperado: false, uno solo)" % [mini.dentro(), anchos.keys()])
	Captura.foto("captura-minimapa-pasillo.png")
	var piso := eventos.piso(false)
	await montar(piso, 0, false)
	await get_tree().create_timer(1.0).timeout
	Captura.foto("captura-minimapa-piso.png")
	var salas: Array = planta.sitios[piso].apt.salas
	var otra: Dictionary = salas[0]   # (el salón)
	johnny.position = (Vector2(otra.c0, otra.f0) + Vector2(otra.ancho, otra.fondo) / 2.0) * 32.0
	await get_tree().create_timer(1.5).timeout
	print("Minimapa · piso: en la habitación %d (%s), vistas %s" % [mapa.zona_en(johnny.position), otra.uso, planta.sitios[piso].vistas.keys()])
	Captura.foto("captura-minimapa-piso2.png")
	mini.camaras = true
	await get_tree().create_timer(0.2).timeout
	Captura.foto("captura-minimapa-camaras.png")
	mini.camaras = false
	for i in planta.sitios.size():
		if planta.sitios[i].tipo == "jefe":
			await montar(i, 0, false)
			await get_tree().create_timer(1.0).timeout
			Captura.foto("captura-minimapa-jefe.png")
			var con_barra := [$Pantalla/Jefa.visible, lugar.visible]
			$Pantalla/Jefa.hide()   # (como al morir el jefe)
			print("Minimapa · jefe: con su barra %s, el nombre del sitio %s; sin ella, el nombre %s (esperado: true, false; true)" % [
				con_barra[0], con_barra[1], lugar.visible])
			await get_tree().create_timer(0.2).timeout
			Captura.foto("captura-minimapa-jefe-sin-barra.png")
			break
	get_tree().quit()


# Con "--captura --minimapa-hud": dónde va el minimapa (M104): abajo en el medio, con su borde de abajo a la altura del de
# la barra de vida, con dos curas y tres lanzables (captura-minimapa-hud.png); en una pantalla de 960 de ancho, donde no
# cabe en el medio y tiene que correrse o subir (-960); y en el móvil, arriba bajo la vida (-movil, M114). En cada
# una dice si pisa la parte de la vida o la de las armas. Luego se cierra
func probar_minimapa_hud() -> void:
	johnny.vida = 9999
	mochila.append_array(["vendas", "botiquin"])
	for k in ["molotov", "granada", "atraedora"]:
		lanzables.meter(k, 2)
	var hud: Control = $Pantalla/HUD
	var mini: Control = $Pantalla/Minimapa
	var ver := func(que: String) -> void:
		var mapa := mini.get_global_rect()
		var vida: Rect2 = hud.fila.get_global_rect()
		var armas: Rect2 = hud.derecha.get_global_rect()
		var barra_abajo: float = hud.barra.get_global_rect().end.y
		poner_lugar()
		print("Minimapa HUD · %s: pantalla %s, mapa %s · abajo %d, el de la barra %d · pisa la vida %s, pisa las armas %s (esperado: false, false) · arriba «%s» a %d" % [
			que, get_viewport().get_visible_rect().size, mapa, mapa.end.y, barra_abajo, mapa.intersects(vida), mapa.intersects(armas),
			lugar.text, lugar.get_theme_font_size("font_size")])
	await get_tree().create_timer(0.8).timeout
	ver.call("ancha")
	Captura.foto("captura-minimapa-hud.png")
	var ventana := get_window()   # (la pantalla de 960 × 640, con bandas a los lados)
	var antes := [ventana.content_scale_size, ventana.content_scale_aspect, ventana.content_scale_mode]
	ventana.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	ventana.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	ventana.content_scale_size = Vector2i(960, 640)
	await get_tree().create_timer(0.5).timeout
	ver.call("960")
	Captura.foto("captura-minimapa-hud-960.png")
	ventana.content_scale_size = antes[0]
	ventana.content_scale_aspect = antes[1]
	ventana.content_scale_mode = antes[2]
	await get_tree().create_timer(0.5).timeout
	Tactil.activo = true
	Tactil.con_dedo = true
	await get_tree().create_timer(0.3).timeout
	ver.call("móvil")
	Captura.foto("captura-minimapa-hud-movil.png")
	Tactil.activo = false
	get_tree().quit()


# Con "--captura --franja-hud" (19 nov): la franja del HUD del ordenador. En un apartamento con zombis y a 960 de ancho:
# Johnny en medio de lo que se ve del juego (encima de la franja), la franja con su fondo, y con el escudo de Acero lo
# de encima de la barra de vida (las balas) sin salirse de ella; en el móvil, sin franja y la cámara en Johnny
func probar_franja_hud() -> void:
	johnny.vida = 9999
	mochila.append_array(["vendas", "botiquin"])
	for k in ["molotov", "granada", "atraedora"]:
		lanzables.meter(k, 2)
	var hud: Control = $Pantalla/HUD
	nueva_planta(1)
	var idx := 0
	for k in planta.sitios.size():
		if planta.sitios[k].has("apt") and planta.sitios[k].get("zombis", []).size() > 0:
			idx = k
	await montar(idx, 0, false)
	var ventana := get_window()   # (la pantalla de 960 × 640)
	ventana.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	ventana.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	ventana.content_scale_size = Vector2i(960, 640)
	var camara: Camera2D = johnny.get_node("Camara")
	var ver := func(que: String) -> void:
		var pantalla := get_viewport().get_visible_rect().size
		var en: Vector2 = get_viewport().get_canvas_transform() * johnny.global_position
		var arriba: float = pantalla.y - Pantalla.franja_hud
		var balas: float = hud.fila.position.y + (hud.fila.size.y - hud.ALTO - 24.0 - hud.alto_encima()) * hud.escala
		print("Franja HUD · %s: franja %d (esperado: %s), la cámara mira %d más abajo y baja %d más allá del mapa (esperado: la mitad de la franja y la franja), Johnny a %d de alto (lo que se ve del juego: hasta %d, su medio %d, si la cámara no está en un borde), las balas empiezan a %d (la franja, a %d; esperado: más abajo)" % [
			que, Pantalla.franja_hud, "0" if Tactil.activo else "100", roundi(camara.position.y), camara.limit_bottom - roundi(planta.sitios[aqui].alto),
			roundi(en.y), roundi(arriba), roundi(arriba / 2.0), roundi(balas), roundi(arriba)])
	await get_tree().create_timer(1.0).timeout
	camara.reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	ver.call("960")
	Captura.foto("captura-franja-hud.png")
	johnny.escudo = 0.0
	aplicar_talentos({"acero": 1})
	await get_tree().create_timer(1.2).timeout
	ver.call("960 con escudo")
	Captura.foto("captura-franja-hud-escudo.png")
	Tactil.activo = true
	Tactil.con_dedo = true
	await get_tree().create_timer(0.3).timeout
	camara.reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	ver.call("móvil")
	Captura.foto("captura-franja-hud-movil.png")
	Tactil.activo = false
	get_tree().quit()


# Con "--captura --hud-movil" (M114): el HUD del móvil, con los dos modos de atacar (con Disparo asistido y con el joystick
# derecho), en la pantalla de la ventana y en una de 960 × 640, y con la barra de un jefe. Dice dónde quedan la vida (con
# sus balas encima), el minimapa, el nombre del sitio y la barra del jefe, si alguno pisa a otro o a un botón, y que las
# casillas de las armas, los lanzables y las curas no salen (están en los botones). Fotos: captura-hud-movil-<modo>.png,
# captura-hud-movil-960.png y captura-hud-movil-jefe.png. Luego se cierra
func probar_hud_movil() -> void:
	johnny.vida = 9999
	mochila.append_array(["vendas", "botiquin"])
	for k in ["molotov", "granada", "atraedora"]:
		lanzables.meter(k, 2)
	Tactil.activo = true
	Tactil.con_dedo = true
	var hud: Control = $Pantalla/HUD
	var mini: Control = $Pantalla/Minimapa
	var tactil: Tactil = find_children("*", "Tactil", true, false)[0]
	var ver := func(que: String) -> void:
		var vida: Rect2 = hud.barra.get_global_rect()
		vida = vida.grow_side(SIDE_TOP, (24.0 + hud.ALTO_ESCUDO + 6.0) * hud.ESCALA)   # (con las balas encima)
		vida.size.x = hud.ANCHO * hud.ESCALA
		var mapa := mini.get_global_rect()
		var nombre: Label = lugar
		var ancho_nombre: float = nombre.get_theme_font("font").get_string_size(nombre.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
			nombre.get_theme_font_size("font_size")).x
		var texto := Rect2(nombre.global_position + Vector2((nombre.size.x - ancho_nombre) / 2.0, 0), Vector2(ancho_nombre, nombre.size.y))
		var jefa: Control = $Pantalla/Jefa
		var barra_jefe := Rect2(jefa.global_position - Vector2(0, 32), Vector2(BarraJefe.ANCHO, BarraJefe.ALTO + 32))
		var partes := {"vida": vida, "minimapa": mapa}
		if jefa.visible:
			partes["jefe"] = barra_jefe
		else:
			partes["nombre"] = texto
		var pisan := []
		var nombres := partes.keys()
		for i in nombres.size():
			for j in range(i + 1, nombres.size()):
				if partes[nombres[i]].intersects(partes[nombres[j]]):
					pisan.append("%s-%s" % [nombres[i], nombres[j]])
			for b in tactil.botones():
				var c: Vector2 = tactil.botones()[b][0]
				var r: float = tactil.botones()[b][1]
				if partes[nombres[i]].intersects(Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0)):
					pisan.append("%s-botón %s" % [nombres[i], b])
		var fuera := Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size)
		var salen := nombres.filter(func(n): return not fuera.encloses(partes[n]))
		print("HUD móvil · %s: pantalla %s · vida %s · minimapa %s · %s · letra del nombre %d" % [que, fuera.size, vida, mapa,
			("jefe %s" % barra_jefe) if jefa.visible else ("nombre «%s» %s" % [nombre.text, texto]), nombre.get_theme_font_size("font_size")])
		print("HUD móvil · %s: se pisan %s, se salen %s · casillas de armas %s, de curas %s (esperado: [], [], false, false)" % [
			que, pisan, salen, hud.derecha.visible, hud.curas.visible])
	for modo in ["asistido", "libre"]:
		johnny.poner_modo(modo)
		await get_tree().create_timer(0.5).timeout
		ver.call(modo)
		Captura.foto("captura-hud-movil-%s.png" % modo)
	# disparando: el número de balas del botón baja
	var antes: int = johnny.balas
	johnny.balas = maxi(0, antes - 3)
	await get_tree().create_timer(0.2).timeout
	print("HUD móvil · balas en el botón: %d (esperado: %d)" % [johnny.balas, maxi(0, antes - 3)])
	Captura.foto("captura-hud-movil-balas.png")
	johnny.balas = antes
	# la barra de un jefe (en su sitio, sin jefe de verdad)
	var jefa: Control = $Pantalla/Jefa
	$Pantalla/Jefa/Nombre.text = "La portera"
	jefa.show()
	await get_tree().create_timer(0.3).timeout
	ver.call("jefe")
	Captura.foto("captura-hud-movil-jefe.png")
	# en una pantalla de 960 × 640 (una tableta 3:2), también con la barra del jefe
	var ventana := get_window()
	ventana.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	ventana.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	ventana.content_scale_size = Vector2i(960, 640)
	await get_tree().create_timer(0.5).timeout
	ver.call("960 jefe")
	Captura.foto("captura-hud-movil-960-jefe.png")
	jefa.hide()
	await get_tree().create_timer(0.3).timeout
	ver.call("960")
	Captura.foto("captura-hud-movil-960.png")
	Tactil.activo = false
	await get_tree().create_timer(0.3).timeout
	# (en el ordenador, el nombre del sitio va en medio de la franja del HUD, 19 nov: entre las curas y las armas)
	print("HUD ordenador otra vez: casillas de armas %s, franja %d, nombre a %d de alto (la franja empieza a %d), de x %d a %d (las curas acaban a %d y las armas empiezan a %d), jefe en x %d (esperado: true, 100, el nombre dentro de la franja y entre las dos, %d)" % [
		hud.derecha.visible, Pantalla.franja_hud, lugar.position.y, 640 - hud.FRANJA, lugar.position.x, lugar.position.x + lugar.size.x,
		hud.curas.position.x + (2 * (hud.MEDIANA + 10) - 4) * hud.escala, hud.derecha.position.x, jefa.position.x, (960 - BarraJefe.ANCHO) / 2])
	get_tree().quit()


# Con "--captura --volver": salir de un sitio y volver lo deja como estaba (mapas de partida.gd). Un piso a medias, el
# mismo ya limpio cruzando la puerta de verdad, el pasillo, la sala del jefe, la joyería (con --edificio centro --joyeria),
# el superviviente, el incendio, la horda y la sala de pruebas; y lo que ocupa una planta entera y lo que se tarda en
# entrar. Fotos: captura-volver-antes.png y captura-volver-despues.png. Luego se cierra
func probar_volver() -> void:
	johnny.vida = 9999   # (que nadie lo tumbe a media prueba)
	var piso := eventos.piso(false)
	var sitio: Dictionary = planta.sitios[piso]
	await montar(piso, 0, false)
	await get_tree().create_timer(0.3).timeout
	var zombis := get_tree().get_nodes_in_group("zombis")
	for i in zombis.size():
		if i % 2 == 0:
			zombis[i].recibir_golpe(999999, Vector2(200, 0))
	zombis[1].dormido = false   # este va a por Johnny
	soltar_billetes(2, zombis[0].position)
	soltar_objeto("vendas", zombis[0].position + Vector2(30, 0))
	await get_tree().create_timer(1.8).timeout
	await foto_entera(sitio, "captura-volver-antes.png")
	zombis[1].destellar()   # (sale a medio destello: al volver acaba, no se queda blanco)
	await ida_y_vuelta("Piso a medias", 0)
	await get_tree().create_timer(0.3).timeout
	print("Volver · el que estaba a medio destello: %.2f (esperado: 0.00)" % zombis[1].sprite.material.get_shader_parameter("destello"))
	await foto_entera(sitio, "captura-volver-despues.png")
	# la puerta se sigue cerrando al alejarse, y se abre al acabar con todos; luego, por la puerta de verdad, con fundido
	johnny.position = sitio.zombis[0].pos
	await get_tree().create_timer(0.1).timeout
	var se_cierra := cerrada
	for z in get_tree().get_nodes_in_group("zombis"):
		z.recibir_golpe(999999, Vector2.ZERO)
	await get_tree().create_timer(0.3).timeout
	print("Volver · puerta: se cierra al alejarse %s, piso limpio %s, abierta otra vez %s (esperado: true, true, true)" % [
		se_cierra, sitio.limpio, not cerrada])
	johnny.position = mapa.puertas[0].llegada()
	await get_tree().create_timer(1.8).timeout
	var antes := foto_sitio()
	await cruzar(0)
	var fuera := aqui
	await cruzar(sitio.salidas[0].vuelta)
	var ahora := foto_sitio()
	print("Volver · piso limpio, por la puerta: pasó por el sitio %d y volvió al %d · %d vivos, %d cuerpos (antes %d), %d por el suelo (antes %d), %d de sangre (antes %d) (esperado: 0 y %d, 0 vivos, lo demás igual)" % [
		fuera, aqui, ahora.vivos.size(), ahora.cuerpos, antes.cuerpos, ahora.suelo, antes.suelo, ahora.sangre, antes.sangre, piso])
	# el pasillo: uno vivo y uno muerto (en el centro comercial, también el guardia: no puede salir otro)
	await montar(0, 0, false)
	var vivo := meter_zombi("normal", mapa.punto_libre(johnny.position, 500.0))
	var muerto := meter_zombi("normal", mapa.punto_libre(johnny.position, 500.0))
	await get_tree().physics_frame
	muerto.recibir_golpe(999999, Vector2.ZERO)
	await get_tree().create_timer(1.8).timeout
	await ida_y_vuelta("Pasillo", piso)
	vivo.queue_free()
	# el jefe, herido: el mismo, con su barra, y no sale otro ni se presenta otra vez
	var sala := -1
	for i in planta.sitios.size():
		if planta.sitios[i].tipo == "jefe":
			sala = i
	await montar(sala, 0, false)
	await get_tree().create_timer(0.3).timeout   # (jugando no se puede salir nada más aparecer: la presentación lo para)
	var jefe := jefa
	jefe.vida = int(jefe.vida * 0.6)
	await ida_y_vuelta("Jefe herido", 0)
	var barra: bool = $Pantalla/Jefa.visible
	await get_tree().create_timer(JEFE_TARDA + 0.2).timeout
	print("Volver · jefe: el mismo %s, vida %d de %d, barra a la vista %s, ya había salido %s, zombis en la sala %d (esperado: true, 60 %%, true, true, 1)" % [
		is_same(jefa, jefe), jefe.vida, jefe.vida_max, barra, jefa_salio, get_tree().get_nodes_in_group("zombis").size()])
	await probar_volver_joyeria()
	await probar_volver_superviviente()
	# la sala de mantenimiento, con un arma en el suelo (la que cae al comprar otra), y las viviendas: un vecino, no dos
	await montar(planta.mantenimiento, 0, false)
	soltar_arma("bate", johnny.position + Vector2(0, 120))
	await get_tree().process_frame
	await ida_y_vuelta("Sala de mantenimiento", 0)
	var vecino: String = Supervivientes.DATOS.keys().filter(func(id): return not supervivientes.equipo.any(func(a): return a.def.id == id))[0]
	Guardado.cambiar(func(g): g.rescatados = [vecino])
	await montar(planta.viviendas, 0, false)
	await ida_y_vuelta("Viviendas", planta.mantenimiento)
	print("Volver · viviendas: %d vecinos, en el mapa %d (esperado: 1, 1)" % [supervivientes.vecinos.size(),
		mapa.cosas.get_children().filter(func(n): return n is Aliado and n.modo == "vecino").size()])
	await probar_volver_eventos()
	# la sala de pruebas siempre empieza de cero, y F9 vuelve al mismo mapa
	await montar(0, 0, false)
	var pasillo := mapa
	await pruebas()
	var guardada := mapas.has(planta.armas)
	await pruebas()
	print("Volver · sala de pruebas: se guarda %s, de vuelta en el mismo mapa %s (esperado: false, true)" % [guardada, is_same(mapa, pasillo)])
	await probar_volver_planta()
	get_tree().quit()


func probar_volver_joyeria() -> void:
	var d: Dictionary = joyeria.datos()
	if d.is_empty():
		return
	await montar(d.sitio, 0, false)
	joyeria.combinacion()
	d.fijados = 1   # (la rueda a medias: se queda así al volver)
	await get_tree().process_frame
	await ida_y_vuelta("Joyería, cerrada y con la rueda a medias", 0)
	print("Volver · la rueda a medias: fijados %d (esperado: 1)" % d.fijados)
	joyeria.abrir("prueba")
	await get_tree().create_timer(0.6).timeout
	await ida_y_vuelta("Joyería, abierta y con su vitrina", 0)


# El encerrado y su puerta: cerrada (se quitan y se vuelven a poner) y abierta (la puerta se queda en el mapa). Solo en
# los Apartamentos: en el centro comercial cada uno tiene su rescate y sus pruebas (--rescate)
func probar_volver_superviviente() -> void:
	if edificio != "apartamentos":
		return
	await supervivientes.probar_aqui(false)
	var zombi := meter_zombi("normal", mapa.punto_libre(johnny.position, 400.0))
	await get_tree().process_frame
	await ida_y_vuelta("Superviviente, puerta cerrada", 0)
	print("Volver · superviviente: uno encerrado %s, puerta %s (esperado: true, true)" % [
		is_instance_valid(supervivientes.npc), is_instance_valid(supervivientes.puerta)])
	zombi.recibir_golpe(999999, Vector2.ZERO)
	await get_tree().create_timer(1.8).timeout
	await ida_y_vuelta("Superviviente, puerta abierta", 0)


# El incendio no moja dos veces y la horda sigue donde estaba, sin volver a salir por los extremos
func probar_volver_eventos() -> void:
	eventos.forzado = "incendio"
	nueva_planta(2)
	await montar(0, 0, false)
	await montar(eventos.piso(false), 0, false)
	await get_tree().create_timer(0.2).timeout
	await ida_y_vuelta("Incendio", 0)
	eventos.forzado = "horda"
	nueva_planta(2)
	await montar(0, 0, false)
	johnny.position.x = planta.sitios[0].ancho / 2.0
	await get_tree().physics_frame
	await get_tree().physics_frame
	eventos.horda.t = 0.0
	await get_tree().create_timer(1.0).timeout
	await ida_y_vuelta("Horda", eventos.piso(false))
	print("Volver · horda: esperando a salir otra vez %d (esperado: 0)" % eventos.horda.quedan.size())
	eventos.forzado = ""


# Una planta entera guardada: lo que ocupa, lo que se tarda en entrar la primera vez y al volver, y que al subir se va todo
func probar_volver_planta() -> void:
	nueva_planta(3)
	await montar(0, 0, false)
	await get_tree().process_frame
	await get_tree().process_frame
	print("Volver · planta recién llegada: %s" % nodos_ahora())
	var pisos: Array = range(1, planta.sitios.size()).filter(func(i): return planta.sitios[i].tipo == "apartamento")
	var t := Time.get_ticks_usec()
	for i in pisos:
		await montar(i, 0, false)
	var hacer := (Time.get_ticks_usec() - t) / 1000.0 / pisos.size()
	await montar(0, 0, false)
	t = Time.get_ticks_usec()
	for i in pisos:
		await montar(i, 0, false)
	var sacar := (Time.get_ticks_usec() - t) / 1000.0 / pisos.size()
	await get_tree().process_frame
	await get_tree().process_frame
	print("Volver · %d pisos guardados: %s · entrar la primera vez %.1f ms, al volver %.1f ms" % [pisos.size(), nodos_ahora(), hacer, sacar])
	nueva_planta(4)
	await montar(0, 0, false)
	await get_tree().process_frame
	await get_tree().process_frame
	print("Volver · al subir de planta: %s, mapas guardados %d (esperado: como recién llegada, 1)" % [nodos_ahora(), mapas.size()])


# Con "--captura --edificio centro --laberinto" (27 nov, el dueño): la electrónica inundada (Tienda.LABERINTOS), con la puerta
# abajo y arriba. Dice cuántas casillas de agua lleva, si desde la entrada se llega a la puerta de la sala de juegos sin pisar
# agua (y a la del almacén no), si algún mueble suelto tapa el camino seco, si en_agua (agua.gd) dice lo mismo que el dibujo en
# cada casilla de la sala de venta y lo que tarda en montarse la tienda. Saca captura-laberinto-<lado>.png (entera, con la luz
# del juego) y captura-laberinto-<lado>-cerca.png (Johnny en el camino, de cerca) y -cuadro (delante del cuadro, en la sala de juegos). Luego se cierra
func probar_laberinto() -> void:
	for lado in ["abajo", "arriba"]:
		var t := Tienda.generar(0, "electronica", false, lado)
		var venta: Dictionary = t.salas.filter(func(s): return s.uso == "tienda")[0]
		var mojado := {}
		for k in t.get("agua", []):
			mojado[k] = true
		var seco := {}
		for f in t.filas:
			for c in t.cols:
				if t.dueno[f * t.cols + c] != -1 and not mojado.has(Vector2i(c, f)):
					seco[Vector2i(c, f)] = true
		var entrada := Vector2i(t.entrada.c, t.filas - Tienda.BORDE - 1 if t.entrada.lado == "abajo" else Tienda.BORDE)
		var llega := {}
		for p in t.puertas:
			if p.a == venta.id or p.b == venta.id:
				var otra: Dictionary = t.salas[p.b if p.a == venta.id else p.a]
				llega[otra.uso] = not Peligros.camino(seco, entrada, Vector2i(p.c, p.f)).is_empty()
		print("Laberinto (puerta %s): %d casillas de agua, cable en %s · se llega en seco a la sala de juegos %s, al almacén %s (esperado: true, false)" % [
			lado, mojado.size(), t.get("cable", "-"), llega.get("taquillas", false), llega.get("almacen", true)])
		# la tienda montada, en una planta
		var hallada := {}
		for i in 200:
			Planta.semilla = 3000 + i
			var num := 1 + i % 4
			var pl: Dictionary = Planta.generar(num, edificio, jefe_de(num))
			for idx in pl.sitios.size():
				if pl.sitios[idx].get("tienda", "") == "electronica" and pl.sitios[idx].tipo != "jefe" and pl.sitios[idx].apt.entrada.lado == lado:
					hallada = {"semilla": 3000 + i, "num": num, "idx": idx}
					break
			if not hallada.is_empty():
				break
		if hallada.is_empty():
			Planta.semilla = 0
			print("Laberinto (puerta %s): no sale en ninguna planta" % lado)
			continue
		Planta.semilla = hallada.semilla
		nueva_planta(hallada.num)
		Planta.semilla = 0
		var sitio: Dictionary = planta.sitios[hallada.idx]
		sitio.limpio = true   # sin zombis: aquí se mira el agua
		johnny.vida = 999
		# (28 nov) la ventana de la tienda inundada (tutoriales.gd "electronica"), como si no se hubiera visto nunca: solo en la normal
		if lado == "abajo":
			tutoriales_prueba = true
			Tutoriales.apuntar("peligros")   # (la de «Peligros de las tiendas», ya vista: aquí se mira solo la nueva)
			Tutoriales.visto("electronica")
			Tutoriales.vistos.erase("electronica")
			Guardado.cambiar(func(g): g.tutoriales.erase("electronica"))
		var desde := Time.get_ticks_msec()
		await montar(hallada.idx, 0, false)
		var tarda := Time.get_ticks_msec() - desde
		if lado == "abajo":
			await get_tree().create_timer(1.0).timeout
			var ventana: Tutorial = null
			for h in get_children():
				if h is Tutorial and not h.is_queued_for_deletion():
					ventana = h
			print("Laberinto (puerta %s): ventana de la tienda de electrónica al entrar %s · juego parado %s (esperado: true, true)" % [
				lado, ventana != null and ventana.id == "electronica", get_tree().paused])
			Captura.foto("captura-tutorial-electronica.png")
			if ventana:
				ventana.cerrar()
			tutoriales_prueba = false
			# (las que vengan detrás, en cola, también: la del técnico si es el superviviente de esta planta; si no, el juego se
			# quedaría parado y la puerta atascada no se soltaría)
			for i in 5:
				await get_tree().create_timer(0.3).timeout
				for h in get_children():
					if h is Tutorial and not h.is_queued_for_deletion():
						h.cerrar()
			cola_tutoriales.clear()
		var agua: Node = mapa.find_child("Agua", true, false)
		if agua == null:
			agua = get_tree().current_scene.find_child("Agua", true, false)
		if Tienda.SIN_AGUA.has("electronica"):   # (28 nov: el agua, quitada de momento) solo la foto, para ver los muebles
			print("Laberinto (puerta %s): sin agua de momento (Tienda.SIN_AGUA) · montada en %d ms · nodo del agua %s (esperado: null)" % [
				lado, tarda, agua])
			await foto_entera(sitio, "captura-laberinto-%s.png" % lado)   # (sin la corriente del agua, la sala está a oscuras: sin penumbra)
			continue
		# los muebles sueltos de la sala de venta, en el agua (no en el camino)
		var tapan := []
		for m in sitio.muebles:
			if m.zona != venta.id:
				continue
			var h := Muebles.hueco(m)
			for k in seco:
				if h.has_point(Peligros.centro(k)):
					tapan.append(m.tipo)
					break
		# en_agua, casilla a casilla (su centro) y, en las esquinas redondeadas, el pico de fuera
		var mal := 0
		var esquinas := 0
		for f in venta.fondo:
			for c in venta.ancho:
				var k := Vector2i(venta.c0 + c, venta.f0 + f)
				if agua.en_agua(Peligros.centro(k)) != mojado.has(k):
					mal += 1
				if mojado.has(k) and not mojado.has(k + Vector2i.LEFT) and not mojado.has(k + Vector2i.UP):
					esquinas += 1
					if agua.en_agua(Vector2(k) * 32.0 + Vector2(1, 1)):
						mal += 1
		print("Laberinto (puerta %s): montada en %d ms · muebles en el camino %s (esperado: []) · en_agua distinto del dibujo en %d sitios (esperado: 0; %d esquinas redondeadas)" % [
			lado, tarda, tapan, mal, esquinas])
		# el agua echa para atrás: Johnny en seco y, de golpe, dentro del agua (también esquivando)
		var pel: Dictionary = sitio.peligros.filter(func(x): return x.tipo == "agua")[0]
		for esquivando in [false, true]:
			# (28 nov: con el laberinto nuevo) en el pasillo seco junto al hueco entre la caja y la pareja de la derecha, que es agua: dos
			# casillas hacia el hueco (abajo en la normal, arriba en la inversa)
			var seco_k := Vector2i(venta.c0 + 28, venta.f0 + (3 if lado == "abajo" else 8))
			johnny.global_position = Peligros.centro(seco_k)
			johnny.invulnerable = 0.0
			await get_tree().physics_frame
			await get_tree().physics_frame
			var antes: int = johnny.vida
			if esquivando:
				johnny.esquiva_t = 0.16
			johnny.global_position = Peligros.centro(seco_k + Vector2i(0, 2 if lado == "abajo" else -2))   # (dos casillas hacia el hueco: agua)
			await get_tree().physics_frame
			await get_tree().physics_frame
			print("Laberinto (puerta %s): pisa el agua%s: vuelve al seco %s, le quita %d de vida (esperado: true, %d)" % [lado,
				" esquivando" if esquivando else "", not agua.en_agua(johnny.global_position), antes - johnny.vida, Peligros.AGUA.dano])
		print("Laberinto (puerta %s): cuadro eléctrico en %s (esperado: Sala de juegos o Taquillas)" % [lado, sitio.apt.salas[pel.cuadro.sala].nombre])
		# (28 nov) la alarma de incendios: llueve de los aspersores con corriente, y al cortar la luz se para
		var llueve: bool = agua.aspersores.visible
		agua.encender(false, false)
		var cortada: bool = agua.aspersores.visible
		agua.encender(true, false)
		print("Laberinto (puerta %s): aspersores con corriente %s, tras cortar la luz %s, al volver %s (esperado: true, false, true) · %d gotas en la sala" % [
			lado, llueve, cortada, agua.aspersores.visible, agua.aspersores.gotas.size()])
		# (28 nov) la lluvia, en toda la tienda; y los charcos sin corriente de las habitaciones del fondo (agua.gd poner_charcos)
		var por_sala := {}
		for n in mapa.cosas.get_children():
			if n is Charco and n.tipo == "agua":
				var uso: String = sitio.apt.salas[mapa.zona_en(n.position)].uso if mapa.zona_en(n.position) >= 0 else "muro"
				por_sala[uso] = por_sala.get(uso, 0) + 1
		var cubre: bool = sitio.apt.salas.all(func(s): return agua.aspersores.caja.encloses(
			Rect2(Vector2(s.c0, s.f0) * 32.0, Vector2(s.ancho, s.fondo) * 32.0)))
		print("Laberinto (puerta %s): la lluvia cubre toda la tienda %s · charcos sin corriente %s (esperado: true · almacen y taquillas 2-3, bano 1-2, nada más)" % [
			lado, cubre, por_sala])
		await probar_puerta_atascada(lado)
		await get_tree().create_timer(0.6).timeout
		johnny.position = Peligros.centro(Vector2i(venta.c0 + 6, venta.f0 + (3 if lado == "abajo" else 8)))
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(1.0).timeout
		Captura.foto("captura-laberinto-%s-cerca.png" % lado)
		johnny.position = Vector2(pel.cuadro.x, pel.cuadro.y + 50)   # (y Johnny delante del cuadro: captura-laberinto-<lado>-cuadro.png)
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(1.0).timeout
		Captura.foto("captura-laberinto-%s-cuadro.png" % lado)
		await foto_entera(sitio, "captura-laberinto-%s.png" % lado, true)
	get_tree().quit()


# (28 nov, de --laberinto) la puerta del almacén de la electrónica inundada, atascada por el cortocircuito (atasco.gd): con corriente
# no es libre (la navegación no cuenta con ella) y, con Johnny arrimado por el lado del almacén, tiembla y no se abre
# (captura-laberinto-<lado>-atascada.png, con un chispazo); al cortar la luz se desatasca y se abre arrimándose; al volver la luz
# sigue libre
func probar_puerta_atascada(lado: String) -> void:
	var agua: Node = mapa.find_child("Agua", true, false)
	var hoja: Node2D = null
	for n in mapa.cosas.get_children():
		if n.has_node("Atasco"):
			hoja = n
	if hoja == null:
		print("Puerta atascada (puerta %s): no hay ninguna (esperado: la del almacén)" % lado)
		return
	var atasco: Node2D = hoja.get_node("Atasco")
	var caja: Rect2 = hoja.caja
	# Johnny en el almacén, pegado a la puerta (el lado de la puerta que no es la sala de venta, que es agua)
	var arriba := caja.get_center() + Vector2(0, -caja.size.y / 2.0 - 14.0)
	var abajo := caja.get_center() + Vector2(0, caja.size.y / 2.0 + 14.0)
	johnny.global_position = arriba if mapa.zona_en(arriba) != 0 else abajo
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.5).timeout
	print("Puerta atascada (puerta %s): atascada %s, libre %s, la navegación la salta %s, tiembla %s, abierta %.1f (esperado: true, false, true, true, 0.0)" % [
		lado, hoja.hueco.get("atascada", false), hoja.libre, hoja.is_in_group("obstaculos"), hoja.golpes > 0.0, hoja.abierta])
	# la foto, desde el camino seco de la sala de venta, tres casillas por debajo (o por encima) de la puerta
	var hacia_venta := Vector2.DOWN if mapa.zona_en(arriba) != 0 else Vector2.UP
	johnny.global_position = caja.get_center() + hacia_venta * 4.0 * 32.0
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.4).timeout
	print("Puerta atascada (puerta %s): Johnny para la foto en el agua %s (esperado: false)" % [lado, agua.en_agua(johnny.global_position)])
	atasco.chispazo(true)
	await get_tree().create_timer(0.06).timeout
	Captura.foto("captura-laberinto-%s-atascada.png" % lado)
	johnny.global_position = arriba if mapa.zona_en(arriba) != 0 else abajo   # (y otra vez pegado a la puerta, para ver que se abre)
	await get_tree().physics_frame
	agua.encender(false, false)   # (se corta la luz en el cuadro)
	await get_tree().create_timer(0.8).timeout
	# (si en esta planta el superviviente es el técnico, es la puerta de su escondite: se abre sin hacerse libre, supervivientes.gd)
	var escondite: bool = atasco.al_soltar.is_valid()
	print("Puerta atascada (puerta %s): sin luz · atascada %s, libre o escondite del técnico %s, la navegación la salta %s, abierta %.1f (esperado: false, true, false, 1.0)" % [
		lado, hoja.hueco.get("atascada", false), hoja.libre or escondite, hoja.is_in_group("obstaculos"), hoja.abierta])
	# (28 nov) Johnny dentro del almacén, sin luz: sus charcos (captura-laberinto-<lado>-almacen.png)
	var almacen: Dictionary = mapa.sitio.apt.salas.filter(func(s): return s.uso == "almacen")[0]
	johnny.global_position = (Vector2(almacen.c0, almacen.f0) + Vector2(almacen.ancho, almacen.fondo) / 2.0) * 32.0
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.8).timeout
	Captura.foto("captura-laberinto-%s-almacen.png" % lado)
	agua.encender(true, false)
	await get_tree().create_timer(0.3).timeout
	print("Puerta atascada (puerta %s): con la luz otra vez · atascada %s, libre o escondite del técnico %s (esperado: false, true)%s" % [
		lado, hoja.hueco.get("atascada", false), hoja.libre or escondite, " · era el escondite del técnico" if escondite else ""])


# Una foto del sitio montado entero: todo descubierto, sin penumbra y con la cámara alejada para que quepa
func foto_entera(sitio: Dictionary, nombre: String, con_luz := false) -> void:
	for s in sitio.apt.salas:
		mapa.vistas[s.id] = true
		mapa.niebla[s.id] = 0.0
	mapa.actualizar_niebla(0.0)
	var camara: Camera2D = johnny.get_node("Camara")
	var pantalla := get_viewport_rect().size
	var arriba := float(sitio.get("arriba_extra", ARRIBA_EXTRA))   # (con "cajas", también el tabique de encima)
	var zoom := minf(pantalla.x / sitio.ancho, pantalla.y / (sitio.alto + arriba))
	camara.zoom = Vector2(zoom, zoom)
	camara.limit_left = -100000
	camara.limit_top = -100000
	camara.limit_right = 100000
	camara.limit_bottom = 100000
	Temblor.desplazamiento = Vector2(sitio.ancho / 2.0, (sitio.alto - arriba) / 2.0) - johnny.position
	camara.reset_smoothing()
	$Pantalla.hide()
	if not con_luz:
		Luz.apagada = not Luz.apagada   # sin penumbra, para que se vea todo (con_luz: con la luz y la penumbra del juego)
	await get_tree().create_timer(0.6).timeout
	Captura.foto(nombre)
	if not con_luz:
		Luz.apagada = not Luz.apagada
	$Pantalla.show()
	camara.zoom = Vector2.ONE
	Temblor.desplazamiento = Vector2.ZERO
	encuadrar(sitio)


# Con "--captura --edificio centro --escondites" (M81): en 200 plantas sorteadas, sin que le toque su tienda, en qué tienda
# y en qué sala se esconde el superviviente (esperado: en el aseo de cualquier tienda, no solo de las que lo tenían antes).
# Luego se cierra
func probar_escondites() -> void:
	var cuenta := {}
	var fija: Dictionary = Planta.tienda_fija
	Planta.tienda_fija = {}
	for i in 200:
		Planta.semilla = 5000 + i
		var num := 1 + i % 4
		var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
		var s: Dictionary = p.get("superviviente", {})
		var k: String = "(ninguno)" if s.is_empty() else "%s/%s" % [p.sitios[s.sitio].tienda, p.sitios[s.sitio].apt.salas[s.sala].uso]
		cuenta[k] = cuenta.get(k, 0) + 1
	Planta.semilla = 0
	Planta.tienda_fija = fija
	print("Escondites del superviviente: %s" % cuenta)
	get_tree().quit()


# Con "--captura --eventos-planta": en 200 plantas sorteadas (con el superviviente en cada una, menos en la baja), que
# nunca haya dos eventos en el mismo apartamento (superviviente, tele de las noticias y científico muerto) y cuántas
# plantas se quedan sin tele. Esperado: «repetidos 0». Luego se cierra
func probar_eventos_planta() -> void:
	var antes: int = Planta.rescate_planta
	var repetidos := 0
	var sin_tele := 0
	var sin_cientifico := 0
	for i in 200:
		Planta.semilla = 7000 + i
		var num := 1 + i % 4
		Planta.rescate_planta = num if num > 1 else 0
		var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
		var usados := []
		if Planta.rescate_planta == num and not p.superviviente.is_empty():
			usados.append(p.superviviente.sitio)
		var tele := -1
		for k in p.sitios.size():
			if p.sitios[k].has("tele"):
				tele = k
		if tele < 0:
			sin_tele += 1
		else:
			usados.append(tele)
		if p.cientifico.is_empty():
			sin_cientifico += 1
		else:
			usados.append(p.cientifico.sitio)
		var unicos := {}
		for u in usados:
			unicos[u] = true
		if unicos.size() != usados.size():
			repetidos += 1
			print("  repetido en la semilla %d (planta %d): %s" % [7000 + i, num, usados])
	Planta.semilla = 0
	Planta.rescate_planta = antes
	print("Eventos de la planta: repetidos %d · sin tele %d · sin científico %d (de 200)" % [repetidos, sin_tele, sin_cientifico])
	get_tree().quit()


# Con "--captura --edificio centro --galeria" (M77): la galería de las cuatro primeras plantas, entera y sin penumbra,
# con sus muebles puestos a mano (Catalogo.SALAS["galeria"].colocados). De cada una dice cuántos muebles tiene (esperado:
# los puestos a mano), qué hay en la pared de arriba (puertas, escaparates) y saca captura-galeria-<planta>.png (y, con
# la penumbra, para ver la luz de los neones, captura-galeria-<planta>-luz.png)
func probar_galeria() -> void:
	for num in [1, 2, 3, 4]:
		nueva_planta(num)
		await montar(0, 0, false)
		var pasillo: Dictionary = planta.sitios[0]
		johnny.position = Vector2(pasillo.ancho / 2.0, pasillo.alto / 2.0 + 64)
		await get_tree().create_timer(0.4).timeout
		print("Galería de la planta %d: muebles %d (esperado: %d) · puertas %s · escaparates %s" % [num - 1,
			get_tree().get_nodes_in_group("muebles").size(), Catalogo.SALAS.galeria.get("colocados", {}).get("abajo", []).size(),
			pasillo.salidas.map(func(s): return "%s %s %d" % [s.tipo, s.dir, s.en / Planta.CASILLA]),
			pasillo.escaparates.map(func(e): return e.x / Planta.CASILLA)])
		# entera (como foto_entera, que es para los sitios con salas)
		var camara: Camera2D = johnny.get_node("Camara")
		var zoom := minf(get_viewport_rect().size.x / pasillo.ancho, get_viewport_rect().size.y / (pasillo.alto + pasillo.arriba_extra))
		camara.zoom = Vector2(zoom, zoom)
		camara.limit_left = -100000
		camara.limit_right = 100000
		camara.limit_top = -100000
		camara.limit_bottom = 100000
		Temblor.desplazamiento = Vector2(pasillo.ancho / 2.0, (pasillo.alto - pasillo.arriba_extra) / 2.0) - johnny.position
		camara.reset_smoothing()
		# (17 nov) también con su luz, para ver la de los neones de la pared
		await get_tree().create_timer(0.6).timeout
		Captura.foto("captura-galeria-%d-luz.png" % (num - 1))
		$Pantalla.hide()
		Luz.apagada = not Luz.apagada   # sin penumbra
		await get_tree().create_timer(0.6).timeout
		Captura.foto("captura-galeria-%d.png" % (num - 1))
		Luz.apagada = not Luz.apagada
		$Pantalla.show()
		camara.zoom = Vector2.ONE
		Temblor.desplazamiento = Vector2.ZERO
	get_tree().quit()


# Con "--captura --edificio centro --puerta-super [tienda]" (17 nov): la puerta automática del supermercado (o de la tienda
# que se diga detrás: "farmacia"...) de la galería (en la primera planta que la tenga en la pared de arriba), de cerca:
# cerrada con llave (lucecita roja), con Johnny delante aún sin la llave maestra (no se abre), ya con la llave (se abre) y
# al irse (se cierra). Fotos captura-puerta-super-<paso>.png. Luego se cierra
func probar_puerta_super() -> void:
	var tienda := "supermercado"
	var args := OS.get_cmdline_user_args()
	var i_arg: int = args.find("--puerta-super") + 1
	if i_arg < args.size() and not args[i_arg].begins_with("--"):
		tienda = args[i_arg]
	var puerta: Node2D = null
	# (las tiendas salen al azar: se prueban plantas hasta dar con una)
	for intento in 24:
		var num := 1 + intento % 4
		if intento >= 4:   # (las 4 primeras plantas, con la semilla de siempre; si no sale, otras semillas)
			Planta.semilla = 1000 + intento
		if tienda == "joyeria":   # (a la joyería no la sortea nadie: se la pone en esta planta)
			Planta.joyeria_planta = num
		nueva_planta(num)
		if not planta.sitios[0].salidas.any(func(s): return s.dir == "arriba" and s.get("neon", "") == tienda):
			continue
		await montar(0, 0, false)
		for p in mapa.puertas:
			if p.salida.get("neon", "") == tienda and p.salida.dir == "arriba":
				puerta = p
		if puerta:
			print("Puerta automática de «%s»: en la planta %d" % [tienda, num - 1])
			break
	if puerta == null:
		print("ERROR DE LA PRUEBA: ninguna planta tiene «%s» en la pared de arriba" % tienda)
		get_tree().quit(1)
		return
	# (sin zombis, sin penumbra y sin el HUD, para que se vea bien la puerta)
	for z in get_tree().get_nodes_in_group("zombis"):
		z.queue_free()
	$Pantalla.hide()
	Luz.apagada = not Luz.apagada
	var camara: Camera2D = johnny.get_node("Camara")
	var lejos := puerta.position + Vector2(0, 200)
	# la fachada entera con lo que tiene al lado (palmeras, neones de la pared), a tamaño normal
	johnny.position = lejos
	Temblor.desplazamiento = puerta.position + Vector2(0, 40) - johnny.position
	camara.reset_smoothing()
	await get_tree().create_timer(0.6).timeout
	print("Puerta en pantalla (píxeles de la foto): ", puerta.get_global_transform_with_canvas().origin)
	Captura.foto("captura-puerta-super-fachada.png")
	camara.zoom = Vector2(3, 3)
	var delante := puerta.position + Vector2(0, 80)
	var pasos := [["cerrada", lejos, false], ["sin-llave", delante, false], ["abierta", delante, true],
		["se-cierra", lejos, true]]
	for paso in pasos:
		planta.tiene_llave = paso[2]
		actualizar_puertas()
		johnny.position = paso[1]
		Temblor.desplazamiento = puerta.position + Vector2(0, -50) - johnny.position
		camara.reset_smoothing()
		await get_tree().create_timer(0.8).timeout
		print("Puerta del súper · %s: abierta %s · apertura %.2f" % [paso[0], puerta.abierta, puerta.apertura])
		Captura.foto("captura-puerta-super-%s.png" % paso[0])
	# a medio abrir, para ver cómo se corren las hojas
	johnny.position = delante
	Temblor.desplazamiento = puerta.position + Vector2(0, -50) - johnny.position
	await get_tree().create_timer(SUPER_MEDIO).timeout
	Captura.foto("captura-puerta-super-medio.png")
	# los neones de dentro de los escaparates (la farmacia): encendidos, cuántas veces les falla la luz, y luego los dos con
	# la luz ida
	var neones: Array = mapa.cosas.find_children("*", "Node2D", true, false).filter(func(n): return n.get_script() == preload("res://scripts/mapa/neon_galeria.gd") and not n.halo)
	if not neones.is_empty():
		var vista := puerta.position + Vector2(0, -40)
		johnny.position = puerta.position + Vector2(0, 200)
		Temblor.desplazamiento = vista - johnny.position
		camara.zoom = Vector2(2.5, 2.5)
		camara.reset_smoothing()
		await get_tree().create_timer(0.3).timeout
		Captura.foto("captura-puerta-super-neones.png")
		for n in neones:
			var apagones := 0
			var antes_n := 1.0
			var ultimo_n := -99.0
			for i in 6000:
				var b: float = n.luz.brillo(i * 0.01)
				if antes_n >= 0.5 and b < 0.5 and i * 0.01 - ultimo_n > 1.0:
					apagones += 1
					ultimo_n = i * 0.01
				antes_n = b
			print("Neón %s: se le va la luz %d veces en un minuto (esperado: unas 3-6)" % [n.nombre, apagones])
			var mas_oscuro := 0.0   # (el momento del minuto en que luce menos)
			for i in 6000:
				if n.luz.brillo(i * 0.01) < n.luz.brillo(mas_oscuro):
					mas_oscuro = i * 0.01
			n.tiempo = mas_oscuro
			n.luz.tiempo = mas_oscuro
			n.set_process(false)
			n.luz.set_process(false)
			n.queue_redraw()
		await get_tree().create_timer(0.1).timeout
		Captura.foto("captura-puerta-super-neones-apagados.png")
	if not preload("res://scripts/mapa/neon.gd").CHISPAS_EN.has(tienda):   # (sin letrero con chispas: acaba aquí)
		Luz.apagada = not Luz.apagada
		$Pantalla.show()
		camara.zoom = Vector2.ONE
		Temblor.desplazamiento = Vector2.ZERO
		get_tree().quit()
		return
	# el letrero: chispas de la E caída (un chispazo a mano, para la foto) y cuántas veces se le va la luz en un minuto
	var letrero: Node2D = null
	for n in mapa.cosas.get_children():
		if n.get("tipo") == tienda and n.get("chispas") != null:
			letrero = n
	if letrero == null:
		print("ERROR DE LA PRUEBA: el letrero de «%s» no tiene chispas" % tienda)
		get_tree().quit(1)
		return
	letrero.chispazo()
	for i in 8:   # (seguidas, para ver cómo saltan y caen)
		await get_tree().create_timer(0.07).timeout
		Captura.foto("captura-puerta-super-chispas-%d.png" % i)
	var apagones := 0
	var antes := 1.0
	var ultimo := -99.0
	for i in 6000:
		var b: float = letrero.luz.brillo(i * 0.01)
		if antes >= 0.5 and b < 0.5 and i * 0.01 - ultimo > 1.0:   # (los guiños de un mismo fallo, uno solo)
			apagones += 1
			ultimo = i * 0.01
		antes = b
	print("Letrero de «%s»: chispas %d · se le va la luz %d veces en un minuto (esperado: unas 3-6)" % [
		tienda, letrero.chispas.amount, apagones])
	# y con la luz ida: el letrero y su lámpara, llevados a un momento de apagón
	var mas_oscuro := 0.0   # (el momento del minuto en que luce menos)
	for i in 6000:
		if letrero.luz.brillo(i * 0.01) < letrero.luz.brillo(mas_oscuro):
			mas_oscuro = i * 0.01
	letrero.tiempo = mas_oscuro
	letrero.luz.tiempo = mas_oscuro
	letrero.set_process(false)
	letrero.luz.set_process(false)
	letrero.queue_redraw()
	await get_tree().create_timer(0.1).timeout
	Captura.foto("captura-puerta-super-apagon.png")
	letrero.set_process(true)
	letrero.luz.set_process(true)
	Luz.apagada = not Luz.apagada
	$Pantalla.show()
	camara.zoom = Vector2.ONE
	Temblor.desplazamiento = Vector2.ZERO
	get_tree().quit()
const SUPER_MEDIO := 0.17


# Con "--captura --edificio centro --tienda-cerca" (17 nov): Johnny llega delante de cada puerta de tienda de la pared de
# abajo de la galería de la planta baja y dice qué tienda es encima de la cabeza (partida.decir_tienda); una foto por puerta
# (captura-tienda-cerca-<tipo>.png). Luego se cierra
func probar_tienda_cerca() -> void:
	await montar(0, 0, false)
	var pasillo: Dictionary = planta.sitios[0]
	for puerta in mapa.puertas:
		if puerta.salida.dir != "abajo" or puerta.salida.get("tipo", "") != "puerta":
			continue
		johnny.position = Vector2(pasillo.ancho / 2.0, pasillo.alto / 2.0 - 40)   # lejos, en medio
		await get_tree().create_timer(0.3).timeout
		johnny.position = puerta.position + Vector2(0, -70)
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.35).timeout   # (el grito sube y se apaga en 1,4 s: a medio subir)
		var tipo: String = planta.sitios[puerta.salida.a].get("tienda", "")
		print("Puerta de abajo en la casilla %d: %s · dice «%s»" % [puerta.salida.en / Planta.CASILLA, tipo, aviso.text])
		Captura.foto("captura-tienda-cerca-%s.png" % tipo)
	get_tree().quit()


# Con "--captura --edificio centro --tiendas": cada tienda de las cuatro primeras plantas, entera, sin zombis, sin
# penumbra y con todo descubierto (captura-tiendas-<tipo>-<lado de su puerta>.png; la del minijefe de la planta,
# captura-tiendas-jefe-<minijefe>-<lado>.png), para ver sus habitaciones de dentro y lo que tapan sus paredes. La
# joyería, en la 1ª planta. Luego se cierra
func probar_tiendas() -> void:
	Planta.joyeria_planta = 2
	for num in [1, 2, 3, 4]:
		if num > 1:
			nueva_planta(num)
		for i in range(1, planta.sitios.size()):
			var s: Dictionary = planta.sitios[i]
			if s.get("tienda", "") == "" and s.tipo != "jefe":
				continue
			s.limpio = true   # sin zombis: aquí se mira la tienda
			await montar(i, 0, false)
			await get_tree().create_timer(0.4).timeout
			var tipo: String = "jefe-" + planta.jefe if s.tipo == "jefe" else s.tienda
			var nombre := "captura-tiendas-%s-%s.png" % [tipo, s.apt.entrada.lado]
			print("Tienda: ", s.nombre, " -> ", nombre)
			await foto_entera(s, nombre)
	get_tree().quit()


# Con "--captura --edificio centro --tiendas-fijas" (M77): las tiendas que ya tienen plano (Tienda.PLANOS), siempre
# iguales. De cada una, con la puerta abajo y arriba: si el plano está bien (Apartamento.fallos), sus salas, cuántos
# muebles lleva (los puestos a mano) y cuántos armaritos con botiquín tiene su aseo (M81), y su plano con letras. Luego la
# busca en una planta, la monta sin zombis y saca captura-fija-<tipo>-<lado>.png (entera, sin penumbra) y
# captura-fija-<tipo>-<lado>-aseo.png (Johnny en el aseo de empleados; y -almacen, -rebotica y -taller, en esas salas). Con "--tipo X", solo esa. Luego se cierra
func probar_tiendas_fijas() -> void:
	var args := OS.get_cmdline_user_args()
	var solo: String = args[args.find("--tipo") + 1] if "--tipo" in args else ""
	var letra := {}
	for l in Tienda.LETRAS:
		letra[Tienda.LETRAS[l].uso] = l
	for tipo in Tienda.PLANOS:
		if solo != "" and tipo != solo or not Tienda.TIPOS.has(tipo):   # (ropa-antigua: el plano viejo, solo para la torre)
			continue
		for lado in (["abajo"] if tipo in Planta.SOLO_PUERTA_ARRIBA else ["abajo", "arriba"]):   # (el invernadero, nunca del revés)
			var t := Tienda.generar(0, tipo, false, lado)
			var esperado: int = 0
			for s in t.salas:
				esperado += Catalogo.SALAS.get("%s-%s" % [s.uso, tipo], {}).get("colocados", {}).get(lado, []).size()
			print("Fija %s (puerta %s): %d × %d casillas, fallos %s (esperado: []) · %s" % [tipo, lado, t.cols, t.filas,
				Apartamento.fallos(Tienda.generar(0, tipo)),   # (fallos busca la entrada abajo: se mira sin voltear)
				" · ".join(t.salas.map(func(s): return "%s %d×%d" % [s.nombre, s.ancho, s.fondo]))])
			for f in t.filas:
				var linea := ""
				for c in t.cols:
					var v: int = t.dueno[f * t.cols + c]
					var entrada: bool = (c - t.entrada.c) in [0, 1] and (f < Tienda.BORDE if lado == "arriba" else f >= t.filas - Tienda.BORDE)
					linea += "E" if entrada else "#" if v == -1 else " " if v == -2 else letra[t.salas[v].uso]
				print("    " + linea)
			# la busca en una planta (las tiendas de cada puerta se sortean)
			var hallada := {}
			for i in 200:
				Planta.semilla = 3000 + i
				var num := 1 + i % 4
				if tipo == "joyeria":   # (a la joyería no la sortea nadie: se la pone en la planta que se mira, de la 1ª a la 3ª)
					num = 2 + i % 3
					Planta.joyeria_planta = num
				var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
				for idx in p.sitios.size():
					if p.sitios[idx].get("tienda", "") == tipo and p.sitios[idx].tipo != "jefe" and p.sitios[idx].apt.entrada.lado == lado:
						hallada = {"semilla": 3000 + i, "num": num, "idx": idx}
						break
				if not hallada.is_empty():
					break
			if hallada.is_empty():
				Planta.semilla = 0
				print("Fija %s (puerta %s): no sale en ninguna planta" % [tipo, lado])
				continue
			Planta.semilla = hallada.semilla
			nueva_planta(hallada.num)
			Planta.semilla = 0
			var sitio: Dictionary = planta.sitios[hallada.idx]
			sitio.limpio = true   # sin zombis: aquí se mira la tienda
			await montar(hallada.idx, 0, false)
			await get_tree().create_timer(0.4).timeout
			print("Fija %s (puerta %s): muebles %d (esperado: %d, los puestos a mano), armaritos %s" % [tipo, lado,
				get_tree().get_nodes_in_group("muebles").size(), esperado, sitio.get("armaritos", []).map(func(a): return a.dentro)])
			# los peligros: el frío de la cámara; en la electrónica, el charco dibujado en el plano y el cuadro, en el almacén
			for pel in sitio.peligros:
				print("Fija %s (puerta %s): peligro %s%s" % [tipo, lado, pel.tipo, " de %d casillas (en el plano: %d), cuadro en %s" % [
					pel.casillas.size(), sitio.apt.get("agua", []).size(), sitio.apt.salas[pel.cuadro.sala].nombre] if pel.tipo == "agua" else ""])
			for s in sitio.apt.salas:
				if s.uso == "bano":
					johnny.position = s.centro
					johnny.get_node("Camara").reset_smoothing()
					await get_tree().create_timer(0.8).timeout
					Captura.foto("captura-fija-%s-%s-aseo.png" % [tipo, lado])
				# (y, desde el 24 nov, la rebotica de la farmacia y el taller de la ferretería, y el 25, la cámara, y el 26, la sala de juegos de la electrónica (uso "taquillas"):
				# captura-fija-<tipo>-<lado>-<uso>.png)
				if s.uso in ["almacen", "rebotica", "taller", "camara", "taquillas"]:
					# (en la rebotica y el taller, Johnny 3 casillas más arriba: lo alto de la pared de arriba, con sus muebles altos, se salía de la foto)
					johnny.position = s.centro - (Vector2(0, 96) if s.uso != "almacen" else Vector2.ZERO)
					johnny.get_node("Camara").reset_smoothing()
					await get_tree().create_timer(0.8).timeout
					Captura.foto("captura-fija-%s-%s-%s.png" % [tipo, lado, s.uso])
			johnny.position = Vector2(sitio.ancho / 2.0, sitio.alto / 2.0)
			await foto_entera(sitio, "captura-fija-%s-%s.png" % [tipo, lado])
			# y con todas las puertas de dentro abiertas (captura-fija-<tipo>-<lado>-abiertas.png)
			for hoja in mapa.hojas:
				hoja.abrir()
			await get_tree().create_timer(1.0).timeout
			await foto_entera(sitio, "captura-fija-%s-%s-abiertas.png" % [tipo, lado])
			# y la misma con la luz del juego y Johnny delante de la puerta de entrada (captura-fija-<tipo>-<lado>-luz.png; 19 nov, el dueño)
			for p in mapa.puertas:
				johnny.position = p.position + Vector2(0, -90 if p.salida.dir == "abajo" else 150)
			await foto_entera(sitio, "captura-fija-%s-%s-luz.png" % [tipo, lado], true)
			# los muebles que se abren (Objetos.MUEBLES_CON_PIEZA; 19 nov: en la de ropa, todos los de la sala de venta, la taquilla
			# del aseo y las estanterías y cajas del almacén) y Johnny delante de la caja, con su contorno amarillo, y luego abriéndola
			# (captura-fija-<tipo>-<lado>-abrir.png y ...-abierto.png)
			var se_abren: Array = mapa.muebles.filter(func(m): return m.has_node("Zona"))
			print("Fija %s (puerta %s): se abren %d muebles: %s" % [tipo, lado, se_abren.size(),
				", ".join(se_abren.map(func(m): return m.datos.tipo))])
			for m in se_abren:
				if m.datos.tipo == "ropamostrador":
					johnny.position = m.position + Vector2(0, 30)
					johnny.get_node("Camara").reset_smoothing()
					await get_tree().create_timer(0.8).timeout
					Captura.foto("captura-fija-%s-%s-abrir.png" % [tipo, lado])
					m.usar.emit()
					await get_tree().create_timer(0.5).timeout
					Captura.foto("captura-fija-%s-%s-abierto.png" % [tipo, lado])
			# la puerta de entrada vista desde dentro, de cerca, con Johnny delante (captura-fija-<tipo>-<lado>-entrada.png; 19 nov: la
			# de ropa, la de cristal negro desde arriba, puerta.gd ABAJO_ROPA)
			$Pantalla/HUD.hide()   # (sin el marcador ni el minimapa, que tapan la puerta de abajo)
			$Pantalla/Minimapa.hide()
			for p in mapa.puertas:
				johnny.position = p.position + Vector2(0, -90 if p.salida.dir == "abajo" else 150)
				johnny.get_node("Camara").reset_smoothing()
				await get_tree().create_timer(0.8).timeout
				Captura.foto("captura-fija-%s-%s-entrada.png" % [tipo, lado])
			$Pantalla/HUD.show()
			$Pantalla/Minimapa.show()
	get_tree().quit()


# Con "--captura --edificio centro --puerta-dependienta" (--tipo X: otra tienda; si no, la de ropa): la dependienta, de
# 112 px, junto a las puertas de dentro de la tienda, para ver si su altura y la de las puertas casan. En cada puerta de
# frente, una dependienta delante (justo debajo del hueco) y Johnny a su lado, con la puerta cerrada
# (captura-puerta-dependienta-<n>.png) y luego abierta, con ella de pie dentro del hueco (...-<n>-hueco.png)
func probar_puerta_dependienta() -> void:
	var args := OS.get_cmdline_user_args()
	var tipo: String = args[args.find("--tipo") + 1] if "--tipo" in args else "ropa"
	var hallada := {}
	for i in 200:
		Planta.semilla = 3000 + i
		var num := 1 + i % 4
		var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
		for idx in p.sitios.size():
			if p.sitios[idx].get("tienda", "") == tipo and p.sitios[idx].tipo != "jefe" and p.sitios[idx].apt.entrada.lado == "abajo":
				hallada = {"semilla": 3000 + i, "num": num, "idx": idx}
				break
		if not hallada.is_empty():
			break
	if hallada.is_empty():
		Planta.semilla = 0
		print("Puerta y dependienta: %s no sale en ninguna planta" % tipo)
		get_tree().quit()
		return
	Planta.semilla = hallada.semilla
	nueva_planta(hallada.num)
	Planta.semilla = 0
	planta.sitios[hallada.idx].limpio = true   # sin zombis: los pone la prueba
	await montar(hallada.idx, 0, false)
	await get_tree().create_timer(0.4).timeout
	johnny.modo = "quieto"
	johnny.invencible = true
	johnny.direccion = "s"
	for sala in planta.sitios[hallada.idx].apt.salas:   # todo a la vista y sin penumbra, para ver bien las alturas
		mapa.vistas[sala.id] = true
		mapa.niebla[sala.id] = 0.0
	mapa.actualizar_niebla(0.0)
	$Pantalla.hide()
	Luz.apagada = not Luz.apagada
	var de_frente: Array = mapa.hojas.filter(func(h): return h.de_frente)
	print("Puerta y dependienta (%s): %d puertas de frente" % [tipo, de_frente.size()])
	for n in de_frente.size():
		var h: Node2D = de_frente[n]
		var pie := Vector2(h.caja.get_center().x, h.caja.end.y + 6)   # los pies, justo debajo del hueco
		var z: Node2D = meter_zombi("dependienta", pie)
		z.gritado = true
		z.process_mode = Node.PROCESS_MODE_DISABLED   # quieta
		z.global_position = pie
		for hijo in z.get_children():
			if hijo is CanvasItem and hijo != z.sprite and hijo.name != "Sombra":
				hijo.visible = false
		z.sprite.process_mode = Node.PROCESS_MODE_ALWAYS
		z.sprite.play("quieto_s")
		z.visible = true
		z.sprite.visible = true
		if n == 0:   # lo alto de cada uno, en unidades, de los pies a lo más alto de su dibujo
			print("Puerta y dependienta: la hoja %s de alto, hasta el marco %s; dependienta %s; Johnny %s" % [h.alto, h.dintel,
				alto_dibujo(z.sprite), alto_dibujo(johnny.sprite)])
		johnny.position = pie + Vector2(70, 0)
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.4).timeout
		await RenderingServer.frame_post_draw
		Captura.foto("captura-puerta-dependienta-%d.png" % n)
		# abierta, con ella de pie en medio del hueco
		if h.abierta < 1.0:
			h.usar_a_mano()
		await get_tree().create_timer(0.7).timeout
		z.global_position = Vector2(h.caja.get_center().x, h.caja.get_center().y + 4)
		await get_tree().create_timer(0.2).timeout
		await RenderingServer.frame_post_draw
		Captura.foto("captura-puerta-dependienta-%d-hueco.png" % n)
		z.queue_free()
		await get_tree().create_timer(0.2).timeout
	get_tree().quit()


# Lo alto de un personaje (lo que se ve de su dibujo, de lo más alto a la última fila con algo pintado), en unidades del mundo
func alto_dibujo(spr: AnimatedSprite2D) -> String:
	var tex: Texture2D = spr.sprite_frames.get_frame_texture(spr.animation, spr.frame)
	var img: Image = tex.get_image()
	if img.is_compressed():
		img.decompress()
	var usado := img.get_used_rect()
	var escala: float = spr.global_scale.y
	return "%.0f (dibujo %dx%d, con algo %d filas, escala %.1f)" % [usado.size.y * escala, img.get_width(), img.get_height(),
		usado.size.y, escala]


# El sitio de esta planta con más puertas de dentro, si tiene al menos dos (las tiendas se sortean: unas tienen dos y otras más), o -1
func piso_con_mas_puertas() -> int:
	var idx := -1
	var mas := 1
	for i in planta.sitios.size():
		var s: Dictionary = planta.sitios[i]
		var cuantas: int = s.apt.puertas.filter(func(d): return not d.get("cerrada", false)).size() if s.tipo == "apartamento" else 0
		if cuantas > mas:
			idx = i
			mas = cuantas
	return idx


# Con "--captura --puertas": las puertas de dentro (mapa/puerta_bano.gd con "libre"), en el sitio de la 1ª planta que
# más tenga (un piso; con --edificio centro, una tienda), sin zombis: que haya una en cada hueco (menos en los cerrados con llave) y empiecen
# cerradas; Johnny se arrima a una y se abre; un zombi despierto, encerrado en una habitación de una sola puerta, va a
# por Johnny, la empuja y la abre; uno dormido pegado a otra no la abre, ni ve a Johnny a través de ella. Al volver a
# entrar, las abiertas siguen abiertas y las demás, cerradas. Y la sala de mantenimiento, con las suyas. Fotos: el
# sitio entero con todas cerradas (captura-puertas-cerradas.png), Johnny abriendo una (captura-puertas-abriendo.png),
# el zombi empujando (captura-puertas-zombi.png), el sitio entero con todas abiertas (captura-puertas-abiertas.png), de
# cerca con Johnny en una habitación (captura-puertas-cerca.png) y la sala (captura-puertas-sala.png). Luego se cierra
func probar_puertas() -> void:
	nueva_planta(2)
	johnny.invencible = true
	var idx := piso_con_mas_puertas()
	if idx < 0:
		print("Puertas: en la 1ª planta no hay ningún sitio con dos puertas de dentro")
		get_tree().quit()
		return
	var sitio: Dictionary = planta.sitios[idx]
	var apt: Dictionary = sitio.apt
	sitio.limpio = true   # sin zombis: los pone la prueba
	await montar(idx, 0, false)
	await get_tree().create_timer(0.3).timeout
	var libres: Array = apt.puertas.filter(func(d): return not d.get("cerrada", false))
	print("Puertas (%s): %d en %d huecos sin llave, cerradas %d (esperado: las mismas las tres)" % [sitio.nombre,
		mapa.hojas.size(), libres.size(), mapa.hojas.filter(func(h): return h.abierta == 0.0).size()])
	await foto_entera(sitio, "captura-puertas-cerradas.png")
	print("Puertas: cerradas al empezar, con su zona para abrirlas a mano %d de %d (esperado: todas)" % [
		mapa.hojas.filter(func(h): return h.uso != null).size(), mapa.hojas.size()])
	# una cerrada desde el principio, abierta a mano desde lejos (a 50, donde aún no se abre sola al arrimarse)
	var primera: Node2D = mapa.hojas[0]
	var hacia_fuera := Vector2(0, 1) if primera.de_frente else Vector2(1, 0)
	var medio0: float = (primera.caja.size.y if primera.de_frente else primera.caja.size.x) / 2
	johnny.position = primera.caja.get_center() + hacia_fuera * (medio0 + 50.0)
	await get_tree().create_timer(0.3).timeout
	var zona0: Area2D = primera.uso.get_node("Zona") if primera.uso else null
	var delante0: bool = zona0 != null and johnny.ante_mueble == zona0 and zona0.activa() and not zona0.cierra
	if zona0:
		zona0.abrir()
	await get_tree().create_timer(0.6).timeout
	print("Puertas: una cerrada desde el principio, a 50 se puede usar %s y se abre a mano %s (esperado: true las dos)" % [
		delante0, primera.abierta == 1.0])
	# (y se vuelve a cerrar, para que el resto de la prueba empiece como antes)
	primera.usar_a_mano()
	await get_tree().create_timer(0.6).timeout

	# Johnny se arrima a una de frente (o a la primera, si no hay) desde abajo
	var de_frente: Array = mapa.hojas.filter(func(h): return h.de_frente)
	var una: Node2D = de_frente[0] if not de_frente.is_empty() else mapa.hojas[0]
	johnny.position = una.caja.get_center() + (Vector2(0, una.caja.size.y / 2 + 20) if una.de_frente else Vector2(una.caja.size.x / 2 + 20, 0))
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.25).timeout
	Captura.foto("captura-puertas-abriendo.png")
	await get_tree().create_timer(0.6).timeout
	var choca := una.get_children().any(func(h): return h is CollisionShape2D and not h.disabled)
	print("Puertas: Johnny se arrima y se abre %s, ya no choca %s, apuntada en su hueco %s (esperado: true las tres)" % [
		una.abierta == 1.0, not choca, una.hueco.get("abierta", false)])
	await probar_cerrar_puerta(una)
	await probar_atacar_ante_puerta(una)

	# un zombi despierto en una habitación de una sola puerta (cerrada); Johnny, en la de al lado
	var otra: Node2D = null
	var dentro: Dictionary = {}
	for h in mapa.hojas:
		if h.abierta > 0.0:
			continue
		for id in [h.hueco.a, h.hueco.b]:
			if apt.salas[id].puertas.size() == 1:
				otra = h
				dentro = apt.salas[id]
		if otra:
			break
	if otra == null:
		print("Puertas: no hay ninguna habitación de una sola puerta para el zombi")
	else:
		var fuera: Dictionary = apt.salas[otra.hueco.b if otra.hueco.a == dentro.id else otra.hueco.a]
		# el zombi, dentro y a 90 de la puerta (ahí no hay muebles: muebles.gd deja libre delante de cada puerta), y
		# Johnny, al otro lado
		var hacia: Vector2 = dentro.centro - otra.caja.get_center()
		hacia = Vector2(0, signf(hacia.y)) if otra.de_frente else Vector2(signf(hacia.x), 0)
		var zombi: Node2D = meter_zombi("lento", otra.caja.get_center() + hacia * 90.0)
		zombi.zona = dentro.id
		johnny.position = otra.caja.get_center() - hacia * 110.0
		johnny.get_node("Camara").reset_smoothing()
		mapa.vistas[dentro.id] = true   # (para que se vea en la foto)
		var t := 0.0
		var foto := false
		while otra.abierta == 0.0 and t < 10.0:
			await get_tree().create_timer(0.1).timeout
			t += 0.1
			if not foto and otra.empuje >= 0.2:
				foto = true
				Captura.foto("captura-puertas-zombi.png")
		print("Puertas: el zombi de «%s» abre la de «%s» empujando %s, en %.1f s (esperado: true, unos segundos) · foto %s" % [
			dentro.nombre, fuera.nombre, otra.abierta > 0.0, t, foto])
		zombi.queue_free()

	# uno dormido pegado a otra cerrada, por detrás; Johnny, delante, fuera de su alcance
	var tercera: Node2D = null
	for h in mapa.hojas:
		if h.abierta == 0.0:
			tercera = h
			break
	if tercera:
		var hacia := Vector2(0, 1) if tercera.de_frente else Vector2(1, 0)
		var medio: float = (tercera.caja.size.y if tercera.de_frente else tercera.caja.size.x) / 2
		var dormido: Node2D = meter_zombi("lento", tercera.caja.get_center() - hacia * (medio + 20))
		dormido.dormido = true
		dormido.zona = mapa.zona_en(dormido.position)
		johnny.position = tercera.caja.get_center() + hacia * (medio + 70)
		await get_tree().create_timer(1.2).timeout
		print("Puertas: un zombi dormido pegado a una cerrada no la abre %s, ni ve a Johnny a través de ella %s, y sigue dormido %s (esperado: true las tres)" % [
			tercera.abierta == 0.0, not dormido.se_ve(johnny), dormido.dormido])
		dormido.queue_free()

	# al volver a entrar, las abiertas siguen abiertas
	var abiertas: int = mapa.hojas.filter(func(h): return h.abierta > 0.0).size()
	await montar(idx, 0, false)
	await get_tree().create_timer(0.3).timeout
	print("Puertas: al volver a entrar, abiertas %d de %d (esperado: %d)" % [
		mapa.hojas.filter(func(h): return h.abierta == 1.0).size(), mapa.hojas.size(), abiertas])
	for h in mapa.hojas:
		h.abrir()
	await get_tree().create_timer(0.6).timeout
	await foto_entera(sitio, "captura-puertas-abiertas.png")
	var cuarto: Array = apt.salas.filter(func(s): return s.get("tipo", "") == "individual")
	johnny.position = (cuarto[0] if not cuarto.is_empty() else apt.salas[0]).centro
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.8).timeout
	Captura.foto("captura-puertas-cerca.png")

	# la sala de mantenimiento (en la planta baja)
	nueva_planta(1)
	var sala: int = planta.mantenimiento
	await montar(sala, 0, false)
	await get_tree().create_timer(0.3).timeout
	print("Puertas: la sala de mantenimiento, %d en %d huecos (esperado: los mismos)" % [mapa.hojas.size(),
		planta.sitios[sala].apt.puertas.size()])
	# la metálica del taller (de lado): Johnny se arrima, la abre y la cierra a mano como en el piso
	var metal: Array = mapa.hojas.filter(func(h): return h.madera == h.METAL)
	if not metal.is_empty():
		var m: Node2D = metal[0]
		johnny.position = m.caja.get_center() + (Vector2(0, m.caja.size.y / 2 + 20) if m.de_frente else Vector2(m.caja.size.x / 2 + 20, 0))
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.8).timeout
		print("Puertas: la metálica del taller, de lado %s, se abre %s (esperado: true las dos)" % [not m.de_frente, m.abierta == 1.0])
		await probar_cerrar_puerta(m)
		Captura.foto("captura-puertas-metal-abierta.png")
	for h in mapa.hojas:
		h.abrir()
	await get_tree().create_timer(0.6).timeout
	await foto_entera(planta.sitios[sala], "captura-puertas-sala.png")
	get_tree().quit()


# De probar_puertas: Johnny, delante de la puerta que acaba de abrir, la cierra a mano como el baúl (zona_usar.gd:
# contorno amarillo y la acción de atacar); cerrada, aunque siga delante no se vuelve a abrir sola; usándola otra vez,
# se abre; cerrada otra vez, al irse y volver se abre sola; y con un zombi en el hueco no se cierra (tiembla).
# Fotos: captura-puertas-contorno.png (abierta, con el contorno) y captura-puertas-cerrada-a-mano.png
# Con "--captura --puerta-aliado": un acompañante se queda al otro lado de una puerta que Johnny ha cerrado a mano (11 nov, bloque L).
# Johnny la abre, la cierra con la médica detrás (por el lado contrario) y se queda cerca de ella, y la médica, que quiere llegar
# a él, tiene que abrirla ella. Comprueba también que, con la médica del mismo lado que Johnny, no la abre.
func probar_puerta_aliado() -> void:
	nueva_planta(2)
	johnny.invencible = true
	var idx := piso_con_mas_puertas()
	if idx < 0:
		print("Puerta del acompañante: en la 1ª planta no hay ningún sitio con dos puertas de dentro")
		get_tree().quit()
		return
	var sitio: Dictionary = planta.sitios[idx]
	sitio.limpio = true
	await montar(idx, 0, false)
	await get_tree().create_timer(0.3).timeout
	for a in supervivientes.equipo:
		a.queue_free()
	supervivientes.equipo.clear()
	var datos: Dictionary = Supervivientes.DATOS.medico.duplicate()
	datos.erase("rescate")
	var medica: Aliado = supervivientes.crear(datos, "equipo")
	medica.idx = 0
	supervivientes.equipo.append(medica)
	johnny.get_parent().add_child(medica)
	var una: Node2D = mapa.hojas[0]
	var hacia := Vector2(0, 1) if una.de_frente else Vector2(1, 0)
	var medio: float = (una.caja.size.y if una.de_frente else una.caja.size.x) / 2
	var centro: Vector2 = una.caja.get_center()
	# 1) abierta; Johnny y la médica (quieta) del mismo lado, a 20; Johnny la cierra a mano: sigue cerrada
	una.abrir()
	await get_tree().create_timer(0.7).timeout
	johnny.position = centro + hacia * (medio + 20.0)
	medica.set_physics_process(false)
	medica.global_position = centro + hacia * (medio + 14.0) + Vector2(hacia.y, hacia.x) * 14.0
	await get_tree().create_timer(0.3).timeout
	una.usar_a_mano()
	await get_tree().create_timer(1.2).timeout
	print("Puerta del acompañante: la cierra Johnny con la médica de su lado: sigue cerrada %s (esperado: true)" % (una.abierta == 0.0))
	# 2) la médica, al otro lado, pegada a la puerta, con Johnny cerca de ella: la abre ella
	medica.global_position = centro - hacia * (medio + 14.0)
	await get_tree().create_timer(0.8).timeout
	Captura.foto("captura-puerta-aliado.png")
	print("Puerta del acompañante: médica detrás de la puerta, Johnny del otro lado: la abre %s (esperado: true)" % (una.abierta > 0.0))
	get_tree().quit()


# Delante de una puerta Johnny ataca sin tocarla (desde el 13 nov atacar solo ataca; zona_usar.gd): con J o el clic
# encima ataca y la puerta se queda como está; E la cierra y la abre; con el mando, RT solo ataca y B la usa; en
# el móvil, el joystick derecho solo ataca. Cada línea dice lo esperado
func probar_atacar_ante_puerta(una: Node2D) -> void:
	if una.uso == null:
		return
	if una.abierta < 1.0:
		una.usar_a_mano()
		await get_tree().create_timer(0.6).timeout
	johnny.position = una.caja.get_center() + (Vector2(0, una.caja.size.y / 2 + 20) if una.de_frente else Vector2(una.caja.size.x / 2 + 20, 0))
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3, false).timeout
	johnny.modo = "libre"
	johnny.con_raton = true
	Controles.con_mando = false
	# J: ataca y no la toca; E la cierra
	pulsar_accion("atacar", true)
	var al_pulsar := await ataca_en(8)
	await get_tree().create_timer(0.6, false).timeout
	var cerrada: bool = una.abierta == 1.0
	var luego := await ataca_en(10)
	pulsar_accion("atacar", false)
	print("Puertas, atacando · con J no la toca %s, ataca al pulsar %s y sigue atacando %s (esperado: true las tres)" % [
		cerrada, al_pulsar, luego])
	pulsar_accion("usar", true)
	await get_tree().physics_frame
	pulsar_accion("usar", false)
	await get_tree().create_timer(0.6, false).timeout
	print("Puertas, atacando · con E la cierra %s (esperado: true)" % (una.abierta == 0.0))
	await get_tree().create_timer(0.3, false).timeout
	# el clic encima de la puerta (ya cerrada con E): ataca y no la abre
	var zona: Area2D = una.uso.get_node("Zona") if una.uso else null
	var sobre: Vector2 = zona.dibujo.get_global_transform() * zona.dibujo.get_rect().get_center() if zona and zona.dibujo else una.caja.get_center()
	clic_raton(sobre, true)
	al_pulsar = await ataca_en(8)
	await get_tree().create_timer(0.6, false).timeout
	var abierta: bool = una.abierta == 0.0
	luego = await ataca_en(10)
	clic_raton(sobre, false)
	print("Puertas, atacando · con el clic encima no la abre %s, ataca al pulsar %s y sigue atacando %s (esperado: true las tres)" % [
		abierta, al_pulsar, luego])
	pulsar_accion("usar", true)
	await get_tree().physics_frame
	pulsar_accion("usar", false)
	await get_tree().create_timer(0.6, false).timeout
	await get_tree().create_timer(0.3, false).timeout
	# el mando: RT ataca y no la toca; B la cierra
	Controles.con_mando = true
	pulsar_accion("atacar", true)
	al_pulsar = await ataca_en(8)
	await get_tree().create_timer(0.6, false).timeout
	var sin_tocar: bool = una.abierta == 1.0
	pulsar_accion("atacar", false)
	await get_tree().create_timer(0.2, false).timeout
	pulsar_accion("usar", true)
	await get_tree().physics_frame
	pulsar_accion("usar", false)
	await get_tree().create_timer(0.6, false).timeout
	print("Puertas, atacando · con el mando RT ataca %s sin tocarla %s y B la cierra %s (esperado: true las tres)" % [
		al_pulsar, sin_tocar, una.abierta == 0.0])
	Controles.con_mando = false
	# el móvil: el joystick derecho ataca delante de ella (cerrada, y abierta) y no la toca
	var antes := [Tactil.activo, Tactil.con_dedo]
	Tactil.activo = true
	Tactil.con_dedo = true
	johnny.con_raton = false
	una.usar_a_mano()
	await get_tree().create_timer(0.6, false).timeout
	Input.action_press("apuntar_derecha", 1.0)
	al_pulsar = await ataca_en(10)
	sin_tocar = una.abierta == 1.0
	Input.action_release("apuntar_derecha")
	Tactil.activo = antes[0]
	Tactil.con_dedo = antes[1]
	johnny.con_raton = true
	print("Puertas, atacando · en el móvil, delante de ella abierta, el joystick derecho ataca %s y no la toca %s (esperado: true las dos)" % [
		al_pulsar, sin_tocar])
	await get_tree().create_timer(0.3, false).timeout


# Una acción como si se pulsara (o soltara) su tecla o botón: un evento de acción, como los botones del móvil (tactil.gd)
func pulsar_accion(nombre: String, abajo: bool) -> void:
	var e := InputEventAction.new()
	e.action = nombre
	e.pressed = abajo
	e.strength = 1.0 if abajo else 0.0
	Input.parse_input_event(e)


# Si Johnny ataca en los próximos "pasos" pasos de física (el hueco entre ataques, a cero antes, para que se note)
func ataca_en(pasos: int) -> bool:
	johnny.espera = 0.0
	johnny.ataque_t = -1.0
	for n in pasos:
		await get_tree().physics_frame
		if johnny.espera > 0.0 or johnny.ataque_t >= 0.0:
			return true
	return false


func probar_cerrar_puerta(una: Node2D) -> void:
	# (los compañeros de Johnny, quietos y lejos: si se quedan en el hueco al seguirle, con razón no se cierra)
	var aliados := get_tree().get_nodes_in_group("aliados")
	for a in aliados:
		a.set_physics_process(false)
		a.position = johnny.position + (johnny.position - una.caja.get_center()).normalized() * 200.0
	var zona: Area2D = una.uso.get_node("Zona") if una.uso else null
	await get_tree().create_timer(0.2).timeout
	print("Puertas, cerrar: tiene zona %s, Johnny delante %s, se puede usar %s, el botón dice «Cerrar» %s (esperado: true las cuatro)" % [
		zona != null, zona != null and johnny.ante_mueble == zona, zona != null and zona.activa(), zona != null and zona.cierra])
	if zona == null:
		return
	Captura.foto("captura-puertas-contorno.png")
	zona.abrir()   # (lo mismo que el clic, J, RT o el botón del móvil)
	await get_tree().create_timer(0.6).timeout
	var choca := una.get_children().any(func(h): return h is CollisionShape2D and not h.disabled)
	print("Puertas, cerrar: se cierra %s, choca %s, apuntada cerrada en su hueco %s (esperado: true las tres)" % [
		una.abierta == 0.0, choca, not una.hueco.get("abierta", true)])
	Captura.foto("captura-puertas-cerrada-a-mano.png" if una.de_frente else "captura-puertas-metal-cerrada.png")
	await get_tree().create_timer(0.5).timeout
	print("Puertas, cerrar: con Johnny aún delante sigue cerrada %s (esperado: true)" % (una.abierta == 0.0))
	# usarla otra vez, sin moverse: se abre
	zona = una.uso.get_node("Zona") if una.uso else null
	await get_tree().create_timer(0.2).timeout
	if zona:
		zona.abrir()
	await get_tree().create_timer(0.6).timeout
	print("Puertas, cerrar: usándola otra vez se abre %s (esperado: true)" % (una.abierta == 1.0))
	# cerrada otra vez, Johnny se va lejos y vuelve: se abre sola
	await get_tree().create_timer(0.2).timeout
	una.usar_a_mano()
	await get_tree().create_timer(0.6).timeout
	var delante: Vector2 = johnny.position
	johnny.position = delante + (delante - una.caja.get_center()).normalized() * 120.0
	await get_tree().create_timer(0.3).timeout
	var cerrada_lejos: bool = una.abierta == 0.0
	johnny.position = delante
	await get_tree().create_timer(0.6).timeout
	print("Puertas, cerrar: cerrada otra vez %s, al irse y volver se abre sola %s (esperado: true las dos)" % [
		cerrada_lejos, una.abierta == 1.0])
	# un zombi (dormido, quieto) en el hueco: no se cierra, tiembla
	var zombi: Node2D = meter_zombi("lento", una.caja.get_center())
	zombi.dormido = true
	await get_tree().create_timer(0.2).timeout
	una.usar_a_mano()
	var tiembla: bool = una.golpes > 0.0
	await get_tree().create_timer(0.6).timeout
	print("Puertas, cerrar: con un zombi en el hueco sigue abierta %s y tiembla %s (esperado: true las dos)" % [
		una.abierta == 1.0, tiembla])
	zombi.queue_free()
	# más lejos, a 50 del hueco (fuera de donde se abre arrimándose): también se cierra a mano, y se vuelve a abrir
	await get_tree().create_timer(0.2).timeout
	var medio: float = (una.caja.size.y if una.de_frente else una.caja.size.x) / 2
	johnny.position = una.caja.get_center() + (delante - una.caja.get_center()).normalized() * (medio + 50.0)
	await get_tree().create_timer(0.3).timeout
	zona = una.uso.get_node("Zona") if una.uso else null
	var lejos_delante: bool = zona != null and johnny.ante_mueble == zona and zona.activa()
	if zona:
		zona.abrir()
	await get_tree().create_timer(0.6).timeout
	var lejos_cierra: bool = una.abierta == 0.0
	una.usar_a_mano()
	await get_tree().create_timer(0.6).timeout
	print("Puertas, cerrar: a 50 del hueco se puede usar %s, se cierra %s y se vuelve a abrir %s (esperado: true las tres)" % [
		lejos_delante, lejos_cierra, una.abierta == 1.0])
	# la de lado: junto a la parte de arriba de la hoja abierta (que se queda de pie por encima del hueco), también
	if not una.de_frente:
		# (del lado de la hoja: la del taller se abre hacia la izquierda, "al_reves")
		johnny.position = Vector2(una.caja.position.x - 24.0 if una.al_reves else una.caja.end.x + 24.0, una.caja.position.y - 70.0)
		await get_tree().create_timer(0.3).timeout
		zona = una.uso.get_node("Zona") if una.uso else null
		var arriba_delante: bool = zona != null and johnny.ante_mueble == zona and zona.activa()
		if zona:
			zona.abrir()
		await get_tree().create_timer(0.6).timeout
		var arriba_cierra: bool = una.abierta == 0.0
		una.usar_a_mano()
		await get_tree().create_timer(0.6).timeout
		print("Puertas, cerrar: de lado, junto a lo alto de la hoja se puede usar %s, se cierra %s y se vuelve a abrir %s (esperado: true las tres)" % [
			arriba_delante, arriba_cierra, una.abierta == 1.0])
	johnny.position = delante
	for a in aliados:
		a.set_physics_process(true)
	await get_tree().create_timer(0.1).timeout


# Con "--captura --atasco-puertas": varios zombis de cada tipo (--zombis N, 18 si no se dice) salen a la vez por una misma
# puerta de un piso, por cada lado de cada puerta con más salas detrás. Dos vueltas: sin ver a Johnny, que está en la
# sala más lejana (empiezan con la puerta cerrada y la abren ellos; tienen que pasar todos), y viéndole, con la puerta ya
# abierta y él enfrente (el venenoso y el de tentáculos se quedan a distancia a propósito, pero no en el hueco: tienen
# que pasar los demás). Cuenta cuántos pasan y el parón mayor: lo más que está la puerta abierta sin que pase nadie. Foto
# del grupo en la puerta (captura-atasco-puertas.png). Va a toda prisa (ATASCO_RITMO). Luego se cierra
const ATASCO_TIPOS := ["normal", "venenoso", "tentaculos", "lento", "explosivo", "rapido"]
const ATASCO_DE_LEJOS := ["venenoso", "tentaculos"]
const ATASCO_RITMO := 8.0
const ATASCO_TOPE := 40.0

func probar_atasco() -> void:
	nueva_planta(2)
	johnny.invencible = true
	johnny.invulnerable = 1.0   # (quieto, no se le gasta: que sus golpes no paren el tiempo de la prueba)
	johnny.set_physics_process(false)   # (quieto: que no los mate ni gaste las balas él solo en el modo asistido)
	var idx := piso_con_mas_puertas()
	var sitio: Dictionary = planta.sitios[idx]
	var apt: Dictionary = sitio.apt
	sitio.limpio = true   # sin zombis: los pone la prueba
	var cuantos := int(Captura.dato("--zombis", "18"))
	Engine.time_scale = ATASCO_RITMO
	for visto in [false, true]:
		var cuenta := {"total": 0, "pasan": 0, "paron": 0.0, "foto": not visto}
		for n in apt.puertas.size():
			if apt.puertas[n].get("cerrada", false):
				continue
			for lado in [1.0, -1.0]:
				for d in apt.puertas:
					d.abierta = false
				apt.puertas[n].abierta = visto
				await montar(idx, 0, false)
				await get_tree().create_timer(1.0).timeout   # (a que esté listo el mapa de caminos del sitio nuevo)
				var hoja: Node2D = mapa.hojas.filter(func(h): return h.hueco == apt.puertas[n])[0]
				await atasco_en(hoja, lado, cuantos, visto, cuenta)
		print("Atasco, %s: pasan %d de %d, parón mayor %.1f s (esperado: todos, y menos de 6 s)" % [
			"viendo a Johnny" if visto else "sin ver a Johnny", cuenta.pasan, cuenta.total, cuenta.paron])
	Engine.time_scale = 1.0
	get_tree().quit()


# Una tanda de probar_atasco: el grupo, al lado "lado" de la puerta, y los que van pasando al otro se quitan de en medio
func atasco_en(hoja: Node2D, lado: float, cuantos: int, visto: bool, cuenta: Dictionary) -> void:
	var hacia := Vector2(0, lado) if hoja.de_frente else Vector2(lado, 0)
	var a_lo_largo := hacia.orthogonal()
	var medio: float = absf(hoja.caja.size.dot(hacia)) / 2
	var centro: Vector2 = hoja.caja.get_center()
	var red := get_world_2d().navigation_map
	var salas: Array = planta.sitios[aqui].apt.salas
	var aca: int = mapa.zona_en(centro + hacia * (medio + 30))
	var alla: int = mapa.zona_en(centro - hacia * (medio + 30))
	if salas[alla].puertas.size() < 2:
		return   # (un baño: sin más salas detrás, Johnny estaría a la vista)
	var donde: Vector2 = centro - hacia * (medio + 124) if visto else sala_mas_lejana(alla, hoja.hueco, centro)
	johnny.position = NavigationServer2D.map_get_closest_point(red, donde)
	johnny.get_node("Camara").reset_smoothing()
	var puestos := []
	for fila in 8:
		for col in 7:
			var p: Vector2 = centro + hacia * (medio + 44 + fila * 40) + a_lo_largo * ((col - 3) * 40 + (fila % 2) * 12)
			if mapa.zona_en(p) != aca:
				continue
			p = NavigationServer2D.map_get_closest_point(red, p)
			if puestos.size() < cuantos and puestos.all(func(o): return o.distance_to(p) > 36.0):
				puestos.append(p)
	puestos.shuffle()
	var quedan := []
	for i in puestos.size():
		quedan.append(meter_zombi(ATASCO_TIPOS[i % ATASCO_TIPOS.size()], puestos[i]))
	var todos := quedan.duplicate()
	var cuentan := func(z: Node2D) -> bool:
		return not visto or z.get_meta("tipo") not in ATASCO_DE_LEJOS
	var deben := 0
	for z in todos:
		if cuentan.call(z):
			deben += 1
	var t := 0.0
	var ultimo := 0.0   # cuándo ha pasado el último (o cuándo se ha abierto la puerta)
	while t < ATASCO_TOPE and quedan.any(cuentan):
		await get_tree().create_timer(0.2, true, true).timeout   # (en pasos de física: a toda prisa, un fotograma lento no les come tiempo)
		t += 0.2
		if hoja.abierta == 0.0:
			ultimo = t
		cuenta.paron = maxf(cuenta.paron, t - ultimo)
		if not cuenta.foto and t >= 5.0:
			cuenta.foto = true
			for s in salas:
				mapa.vistas[s.id] = true
				mapa.niebla[s.id] = 0.0
			mapa.actualizar_niebla(0.0)
			Captura.foto("captura-atasco-puertas.png")
		for z in quedan.duplicate():
			if z.estado == "muerto":
				quedan.erase(z)
				if cuentan.call(z):
					deben -= 1   # (un explosivo que ha reventado, por ejemplo: ya no tiene que pasar)
			elif mapa.zona_en(z.global_position) == alla and z.global_position.distance_to(centro) > medio + 44:
				quedan.erase(z)
				if cuentan.call(z):
					cuenta.pasan += 1
					ultimo = t
				z.agente.avoidance_enabled = false
				z.position = Vector2(-9000, -9000)
				z.process_mode = Node.PROCESS_MODE_DISABLED
	cuenta.total += deben
	var se_quedan: Array = quedan.filter(cuentan).map(func(z): return "%s %s %s" % [z.get_meta("tipo"), (z.global_position - centro).round(), z.estado])
	if not se_quedan.is_empty():
		print("Atasco: en %s, por el lado %+d, se quedan %s" % [centro, int(lado), se_quedan])
	await get_tree().create_timer(2.0).timeout   # (a que caigan los escupitajos: el charco lleva quién lo escupió)
	for z in todos:
		z.queue_free()


# La sala más lejana a la que se llega desde "sala" sin pasar por el hueco "hueco" (donde se pone a Johnny para que nadie le vea)
func sala_mas_lejana(sala: int, hueco: Dictionary, desde: Vector2) -> Vector2:
	var salas: Array = planta.sitios[aqui].apt.salas
	var mejor: Vector2 = salas[sala].centro
	var pila := [sala]
	var vistas := [sala]
	while not pila.is_empty():
		for d in salas[pila.pop_back()].puertas:
			if d == hueco or d.get("cerrada", false):
				continue
			for otra in [d.a, d.b]:
				if otra not in vistas:
					vistas.append(otra)
					pila.append(otra)
					if salas[otra].centro.distance_to(desde) > mejor.distance_to(desde):
						mejor = salas[otra].centro
	return mejor


# Con "--captura --viviendas": las viviendas de los supervivientes rescatados (mapa/viviendas.gd), detrás de la puerta
# de la derecha de la sala de mantenimiento. Entrar, las puertas cerradas y abiertas, cada uno en su habitación,
# acompañar y volver, y desde la 1ª planta por el ascensor (supervivientes.gd: probar_viviendas); luego los seis a la
# vez. Cada línea de la terminal dice lo esperado. Deja el guardado
# como estaba y se cierra
func probar_viviendas() -> void:
	await get_tree().create_timer(0.3).timeout
	await supervivientes.probar_viviendas()
	await supervivientes.probar_los_seis()
	await supervivientes.averia.probar_mejora()
	get_tree().quit()


# Con "--captura --exposicion": la sala de exposición (mapa.gd, poner_exposicion). Comprueba que están todos los enemigos del
# bestiario y que ninguno se sale de la sala. Fotos: una por fila de enemigos (captura-exposicion-1.png...)
func probar_exposicion() -> void:
	sitio_pruebas()
	await montar(planta.expo, 0, false)
	var puestos: Array = mapa.cosas.get_children().filter(func(c): return c.has_meta("expo"))
	var faltan: Array = Bestiario.LISTA.keys().filter(func(id): return not puestos.any(func(c): return c.get_meta("expo") == id))
	var filas := []
	for c in puestos:
		if c.position.y not in filas:
			filas.append(c.position.y)
	print("Exposición: %d de %d enemigos, en %d filas; la última, a %d de %d · faltan: %s" % [Bestiario.LISTA.size() - faltan.size(),
		Bestiario.LISTA.size(), filas.size(), filas[-1], mapa.sitio.alto, faltan])
	$Pantalla.hide()
	johnny.hide()
	await get_tree().create_timer(0.6).timeout   # (que acabe de montarse: si no, la primera foto sale de otro sitio)
	for i in filas.size():
		for lado in 2:
			johnny.position = Vector2(mapa.sitio.ancho * (0.3 if lado == 0 else 0.7), filas[i] - 60.0)
			johnny.get_node("Camara").reset_smoothing()
			await get_tree().create_timer(0.3).timeout
			Captura.foto("captura-exposicion-%d%s.png" % [i + 1, "ab"[lado]])
	if not faltan.is_empty() or filas[-1] + 40.0 > mapa.sitio.alto - mapa.MURO:
		Captura.fallar("en la exposición faltan enemigos o no caben")
		return
	get_tree().quit()


# Con "--captura --sala": la sala de mantenimiento y sus tres estancias (planta.gd). Cuenta en la terminal las
# estancias, sus puertas y en cuál ha quedado cada mueble, y si desde donde se empieza se llega a todo (por donde andan
# los zombis): a la puerta del pasillo, a la de las viviendas y delante de cada mueble que se usa. Fotos: la sala entera
# (captura-sala.png) y, recortada de la pantalla, cada estancia con Johnny dentro y lo que pone arriba
# (captura-sala-vestuario.png, captura-sala-despacho.png y captura-sala-taller.png). Luego se pone delante del banco, de
# la estantería y del baúl y cuenta cuál se usaría (y, con la puerta del taller abierta, que delante del banco se usa
# el banco); comprueba que los muebles se abren con el clic y no al arrimarse
# (probar_abrir_muebles); cruza la puerta de las viviendas, vuelve y sale al pasillo, y cuenta
# adónde ha llegado cada vez. Luego se cierra
func probar_sala() -> void:
	var sitio: Dictionary = planta.sitios[aqui]
	var apt: Dictionary = sitio.apt
	print("Sala: %d × %d casillas (%d × %d) · estancias: %s · puertas de dentro: %s" % [apt.cols, apt.filas, sitio.ancho,
		sitio.alto, ", ".join(apt.salas.map(func(s): return "%s %d×%d" % [s.nombre, s.ancho, s.fondo])),
		", ".join(apt.puertas.map(func(d): return "%s-%s" % [apt.salas[d.a].nombre, apt.salas[d.b].nombre]))])
	# los que se usan: [nodo, cómo se dice "delante de él"]
	var usables := {"Ordenador": [mapa.ordenador, "del ordenador"], "Banco": [mapa.banco, "del banco"],
		"Baúl": [mapa.baul, "del baúl"], "Taquilla": [mapa.taquilla, "de la taquilla"]}
	var donde := []
	for n in usables:
		donde.append("%s en %s" % [n, mapa.nombre_zona(mapa.zona_en(usables[n][0].position - Vector2(0, 4)))])
	# ninguno lleva ya su nombre escrito debajo
	var con_nombre := usables.keys().filter(func(n): return not usables[n][0].find_children("*", "Label").is_empty())
	print("Muebles de la sala con su nombre escrito: %s (esperado: ninguno)" % ("ninguno" if con_nombre.is_empty() else ", ".join(con_nombre)))
	for m in mapa.muebles:
		donde.append("%s en %s" % [m.datos.tipo, mapa.nombre_zona(m.zona)])
	var corcho: Node2D = mapa.cosas.get_node_or_null("Corcho")
	donde.append("corcho en %s" % (mapa.nombre_zona(mapa.zona_en(corcho.position)) if corcho else "ningún sitio"))
	print("Muebles: " + " · ".join(donde))
	await get_tree().create_timer(0.2).timeout
	var red: RID = mapa.get_node("Navegacion").get_navigation_map()
	var inicio: Vector2 = johnny.position
	var metas := {"la puerta del pasillo": mapa.puertas[0].llegada(), "la de las viviendas": mapa.puertas[1].llegada()}
	for n in usables:
		metas["delante " + usables[n][1]] = usables[n][0].position + Vector2(0, 22)
	var llega := []
	for n in metas:
		var camino := NavigationServer2D.map_get_path(red, inicio, metas[n], true)
		llega.append("%s %s" % [n, not camino.is_empty() and camino[-1].distance_to(metas[n]) < 24.0])
	print("Desde %s (en el %s) se llega a: %s" % [inicio, mapa.nombre_zona(mapa.zona_en(inicio)).to_lower(), " · ".join(llega)])
	johnny.direccion = "s"
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-sala.png")
	# cada estancia, de cerca: Johnny en medio y, de la pantalla, el trozo de la estancia con sus paredes (sin lo de
	# encima de la pantalla: el minimapa y el letrero tapan la esquina del taller)
	$Pantalla.hide()
	for s in apt.salas:
		johnny.position = s.centro + Vector2(0, 40)
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.3).timeout
		print("En el %s, arriba pone «%s»" % [s.nombre.to_lower(), lugar.text])
		var pantalla := get_viewport().get_texture().get_image()
		var escala := Vector2(pantalla.get_size()) / get_viewport().get_visible_rect().size
		var a := get_viewport().get_canvas_transform() * Vector2((s.c0 - 1) * Planta.CASILLA, -48.0) * escala
		var b := get_viewport().get_canvas_transform() * Vector2((s.c0 + s.ancho + 1) * Planta.CASILLA, sitio.alto) * escala
		var trozo := Rect2i(Vector2i(a), Vector2i(b - a)).intersection(Rect2i(Vector2i.ZERO, pantalla.get_size()))
		pantalla.get_region(trozo).save_png(Captura.CARPETA + "captura-sala-%s.png" % s.uso)
	$Pantalla.show()
	# el banco y el baúl, con la estantería en medio: delante de cada sitio, qué se usaría
	var en_zona := func(m: Node) -> bool: return johnny.ante_mueble == m.zona
	for n in [["banco", mapa.banco.position.x], ["estantería", 918.0], ["baúl", mapa.baul.position.x]]:
		johnny.position = Vector2(n[1], mapa.MURO + 36.0 + 22.0)
		await get_tree().create_timer(0.1).timeout
		print("Delante de: %s · se usaría: banco %s, baúl %s" % [n[0], en_zona.call(mapa.banco), en_zona.call(mapa.baul)])
	# con la puerta del despacho al taller abierta (su hoja se queda de pie junto al banco): delante del banco se usa el
	# banco, y apartado del banco, junto a la puerta, la puerta
	var metal: Node = null
	for h in mapa.hojas:
		if h.madera == mapa.PUERTA_BANO.METAL:
			metal = h
	if metal:
		metal.usar_a_mano()
		await get_tree().create_timer(0.8).timeout
		johnny.position = Vector2(mapa.banco.position.x, mapa.MURO + 36.0 + 22.0)
		await get_tree().create_timer(0.1).timeout
		var zona_puerta: Node = metal.uso.get_node("Zona") if metal.uso else null
		print("Puerta del taller abierta, delante del banco · se usaría: banco %s, puerta %s (esperado: true, false)" % [
			en_zona.call(mapa.banco), zona_puerta != null and johnny.ante_mueble == zona_puerta])
		johnny.position = Vector2(metal.caja.position.x - 24.0, metal.caja.get_center().y)   # (del lado del despacho, el de la hoja)
		await get_tree().create_timer(0.1).timeout
		zona_puerta = metal.uso.get_node("Zona") if metal.uso else null
		print("Puerta del taller abierta, junto al hueco · se usaría: banco %s, puerta %s (esperado: false, true)" % [
			en_zona.call(mapa.banco), zona_puerta != null and johnny.ante_mueble == zona_puerta])
		# (y su contorno amarillo, encima de la hoja abierta: captura-sala-puerta-taller.png)
		await get_tree().create_timer(0.2).timeout
		Captura.foto("captura-sala-puerta-taller.png")
		# a 80 del hueco, del lado del taller (con la zona más amplia, también se usa)
		johnny.position = Vector2(metal.caja.end.x + 80.0, metal.caja.get_center().y)
		await get_tree().create_timer(0.1).timeout
		print("Puerta del taller abierta, a 80 del hueco por el taller · se usaría la puerta %s (esperado: true)" % [
			zona_puerta != null and johnny.ante_mueble == zona_puerta])
		metal.usar_a_mano()
		await get_tree().create_timer(0.8).timeout
	await probar_abrir_muebles(usables)
	# las dos puertas de fuera: a las viviendas (y vuelta, por la misma) y al pasillo
	await cruzar(1)
	print("Por la puerta de la derecha: en «%s» (esperado: viviendas)" % planta.sitios[aqui].tipo)
	await cruzar(0)
	print("De vuelta: en «%s», en el %s (esperado: mantenimiento, taller)" % [planta.sitios[aqui].tipo,
		mapa.nombre_zona(mapa.zona_en(johnny.position)).to_lower()])
	await cruzar(0)
	print("Por la puerta de abajo: en «%s» (esperado: pasillo)" % planta.sitios[aqui].tipo)
	get_tree().quit()


# Con "--captura --marcas-sala": los «!» de la sala de mantenimiento en la primera partida (mapa.marcas_sala). Al
# empezar, los cinco a la vista (captura-marcas-sala.png); la puerta del pasillo no deja salir y Johnny dice
# «¡MEJOR INVESTIGO UN POCO MÁS!» (captura-marcas-no-sale.png), sin flecha de la guía. Luego abre la taquilla,
# el banco y el baúl (cada uno, su tutorial; el del banco en captura-marcas-tutorial-banco.png) y el ordenador, cuyo
# «!» sigue mientras haya algo nuevo dentro: abre cada programa, con su tutorial (captura-marcas-escritorio.png y
# captura-marcas-tutorial-talentos.png), hasta que no queda ningún «!» en los iconos; entra en los trasteros (su tutorial nuevo: captura-marcas-trasteros.png) y
# vuelve. Sin ningún «!» que falte, sale la flecha (captura-marcas-flecha.png) y ya se sale al pasillo. Hay un enemigo
# nuevo sin mirar en Sujetos: su «!» se queda en Colecciones y en la mesa del ordenador, pero no impide salir (L37,
# ordenador.falta_ver). Luego se cierra
func probar_marcas_sala() -> void:
	var nuevos_antes: Array = Guardado.cargar().sujetos_nuevos.duplicate()
	Guardado.cambiar(func(g): g.sujetos_nuevos = [Bestiario.LISTA.keys()[0]])
	var nombres := ["taquilla", "ordenador", "banco", "baúl", "trasteros"]
	var activas := func() -> String:
		var lista := []
		for i in mapa.marcas_sala.size():
			mapa.marcas_sala[i].refrescar()
			if mapa.marcas_sala[i].activa:
				lista.append(nombres[i])
		return ", ".join(lista) if not lista.is_empty() else "ninguno"
	await get_tree().create_timer(1.2).timeout
	print("Guía activa: %s · «!» en la sala: %s (esperado: true; los cinco)" % [guia.activa, activas.call()])
	johnny.direccion = "s"
	Captura.foto("captura-marcas-sala.png")
	await cruzar(0)
	await get_tree().create_timer(0.3).timeout
	print("Al ir al pasillo: sigue en «%s» · flecha %s (esperado: mantenimiento, false)" % [planta.sitios[aqui].tipo,
		guia.flecha.visible])
	Captura.foto("captura-marcas-no-sale.png")
	# la taquilla, el banco y el baúl, como con el clic: sale su tutorial y, al cerrarlo, su pantalla
	await usar_con_tutorial(abrir_taquilla, taquilla.cerrar, "taquilla")
	await usar_con_tutorial(abrir_cosas.bind("banco"), inventario.cerrar, "banco", "captura-marcas-tutorial-banco.png")
	await usar_con_tutorial(abrir_cosas.bind("baul"), inventario.cerrar, "baul")
	await usar_con_tutorial(abrir_ordenador, ordenador.apagar, "ordenador")
	print("Tras abrir taquilla, banco, baúl y ordenador, «!»: %s (esperado: ordenador, trasteros: aún hay algo nuevo dentro)" % activas.call())
	# dentro del ordenador: cada icono lleva su «!» hasta ver su tutorial, que sale al abrir el programa la primera vez
	abrir_ordenador()
	await get_tree().create_timer(1.0).timeout
	var con_marca := func() -> String:
		var lista := []
		for i in ordenador.ICONOS:
			var b: Node = ordenador.iconos.get_node_or_null("icono_" + i[0])
			if b and b.get_node_or_null("marca_nuevo"):
				lista.append(i[0])
		return ", ".join(lista) if not lista.is_empty() else "ninguno"
	print("En el escritorio, iconos con «!»: %s (esperado: puntos, armas, logros, dosier, colecciones, videos)" % con_marca.call())
	Captura.foto("captura-marcas-escritorio.png")
	var vistos := []
	for programa in ["puntos", "armas", "logros", "dosier", "colecciones", "videos"]:
		ordenador.abrir(programa)
		await get_tree().create_timer(0.6).timeout
		var tuto := ventana_tutorial()
		vistos.append(tuto.id if tuto else "ninguno")
		if programa == "puntos":
			Captura.foto("captura-marcas-tutorial-talentos.png")
		if tuto:
			tuto.cerrar()
		await get_tree().create_timer(0.6).timeout
		if programa == "puntos":
			print("Visto el de Talentos, iconos con «!»: %s (esperado: armas, logros, dosier, colecciones, videos)" % con_marca.call())
	ordenador.abrir("")
	await get_tree().create_timer(0.3).timeout
	print("Al abrir cada programa, su tutorial: %s (esperado: talentos, tienda, logros, dosier, colecciones, videos) · iconos con «!»: %s (esperado: colecciones, el enemigo sin mirar)" % [
		", ".join(vistos), con_marca.call()])
	Captura.foto("captura-marcas-escritorio-sin.png")
	ordenador.apagar()
	await get_tree().create_timer(0.3).timeout
	print("Visto lo de dentro del ordenador, «!»: %s · ¿le falta ver algo al ordenador? %s (esperado: ordenador, trasteros · false: el de Sujetos no cuenta)" % [
		activas.call(), mapa.ordenador.falta_ver(Guardado.cargar())])
	await cruzar(0)
	print("Al ir al pasillo otra vez: sigue en «%s» (esperado: mantenimiento)" % planta.sitios[aqui].tipo)
	# los trasteros: al entrar, su tutorial
	await cruzar(1)
	await get_tree().create_timer(1.0).timeout
	var ventana := ventana_tutorial()
	print("En «%s»: tutorial «%s» (esperado: viviendas, trasteros)" % [planta.sitios[aqui].tipo, ventana.id if ventana else "ninguno"])
	Captura.foto("captura-marcas-trasteros.png")
	if ventana:
		ventana.cerrar()
	await get_tree().create_timer(0.4).timeout
	await cruzar(0)
	await get_tree().create_timer(1.2).timeout
	print("De vuelta en «%s», «!»: %s · falta algo: %s · flecha %s (esperado: mantenimiento, ordenador (el de Sujetos), false, true)" % [
		planta.sitios[aqui].tipo, activas.call(), falta_sala(), guia.flecha.visible])
	Captura.foto("captura-marcas-flecha.png")
	for i in mini(planta.sitios[aqui].salidas.size(), mapa.puertas.size()):
		if planta.sitios[aqui].salidas[i].get("a", -1) == 0:
			await cruzar(i)
	print("Por la puerta del pasillo: en «%s» (esperado: pasillo)" % planta.sitios[aqui].tipo)
	Guardado.cambiar(func(g): g.sujetos_nuevos = nuevos_antes)
	get_tree().quit()


# Con "--captura --regalo": Johnny empieza solo con la fregona (Armas.SIEMPRE) y sin lanzables (15 nov), y la puerta del
# pasillo no deja salir sin el regalo de bienvenida. En el ordenador, ARMAS.EXE con su «!» (captura-regalo-escritorio.png);
# al abrir la tienda, su tutorial (captura-regalo-tutorial.png); luego la tienda con «¡COMPRA UN ARMA!» y el «!» en la
# pistola, el molotov, la granada y la atraedora (captura-regalo-tienda.png) y la ficha de la pistola, «Regalo de
# bienvenida» (captura-regalo-ficha.png). Se cogen gratis: van al baúl (con el primer lanzable, su tutorial:
# captura-regalo-lanzables.png); ya cuestan lo de siempre (captura-regalo-comprada.png). El baúl, con su «!»; al abrirlo
# se quita y se saca todo; al cerrarlo, «Cambiar de arma» (captura-regalo-cambiar-arma.png). Sin «!», se sale al pasillo
func probar_regalo() -> void:
	var guardado_antes := Guardado.cargar()
	Guardado.cambiar(func(g):   # (con el baúl vacío, como en la primera partida: lo de otras pruebas no cabría)
		g.baul = {}
		g.baul_equipo = [])
	await get_tree().create_timer(1.2).timeout
	print("Al empezar: huecos %s · lanzables %s · regalo cogido %s · «!» del ordenador %s (esperado: fuego vacío, [], false, true)" % [
		johnny.huecos, lanzables.montones(), Guardado.cargar().regalo_cogido, mapa.ordenador.marca.activa])
	await cruzar(0)
	print("Al ir al pasillo sin el regalo: sigue en «%s» (esperado: mantenimiento)" % planta.sitios[aqui].tipo)
	get_tree().paused = true
	ordenador.encender(self)
	await get_tree().create_timer(1.0).timeout
	var icono: Node = ordenador.iconos.get_node_or_null("icono_armas")
	print("ARMAS.EXE con su «!»: %s (esperado: true)" % (icono != null and icono.get_node_or_null("marca_nuevo") != null))
	Captura.foto("captura-regalo-escritorio.png")
	ordenador.abrir("armas")
	await get_tree().create_timer(0.6).timeout
	var ventana := ventana_tutorial()
	print("Al abrir la tienda: tutorial «%s» (esperado: tienda)" % (ventana.id if ventana else "ninguno"))
	Captura.foto("captura-regalo-tutorial.png")
	if ventana:
		ventana.cerrar()
	await get_tree().create_timer(0.6).timeout
	var tienda: Node = ordenador.ventana.find_child("tienda", true, false) if ordenador.ventana else null
	if tienda == null:
		print("ERROR DE LA PRUEBA: no se ha abierto la tienda")
		get_tree().quit(1)
		return
	var marcas: Array = tienda.regalos_a_la_vista()
	marcas.sort()
	print("Tienda sin nada elegido: ficha «%s» · «!» en %s (esperado: «», [atraedora, granada, molotov, pistola])" % [tienda.ficha_id, marcas])
	Captura.foto("captura-regalo-tienda.png")
	tienda.ficha_id = "pistola"
	tienda.comprar.visible = true
	tienda.queue_redraw()
	await get_tree().create_timer(0.3).timeout
	print("Ficha de la pistola: «%s» (esperado: Regalo de bienvenida)" % tienda.texto_comprar("pistola"))
	Captura.foto("captura-regalo-ficha.png")
	var antes: int = Guardado.cargar().dolares
	tienda.comprar_esto("pistola")
	await get_tree().create_timer(0.6).timeout
	ventana = ventana_tutorial()
	print("Coge la pistola: dice «%s» · tutorial «%s» · en el hueco de fuego «%s» (esperado: ¡Regalo! Pistola va al baúl..., ninguno, «»)" % [
		ordenador.info.text, ventana.id if ventana else "ninguno", johnny.huecos.fuego])
	print("ARMAS.EXE aún con «!»: %s (esperado: true, quedan los lanzables)" % (
		ordenador.iconos.get_node_or_null("icono_armas").get_node_or_null("marca_nuevo") != null))
	ordenador.comprar_lanzable("molotov")
	await get_tree().create_timer(0.9, true).timeout
	ventana = ventana_tutorial()
	print("Coge el molotov: tutorial «%s» (esperado: lanzables)" % (ventana.id if ventana else "ninguno"))
	Captura.foto("captura-regalo-lanzables.png")
	if ventana:
		ventana.cerrar()
	await get_tree().create_timer(0.6).timeout
	ordenador.comprar_lanzable("granada")
	await get_tree().process_frame
	ordenador.comprar_lanzable("atraedora")
	await get_tree().create_timer(0.3).timeout
	var s := Guardado.cargar()
	tienda = ordenador.ventana.find_child("tienda", true, false)
	print("Cogido: dólares %d → %d · regalo cogido %s · lanzables del regalo %s · dice «%s» (esperado: iguales, true, los 3, ¡Regalo! Atraedora va al baúl (tienes 1 allí).)" % [
		antes, s.dolares, s.regalo_cogido, s.regalos_lanzables, ordenador.info.text])
	print("En el baúl: %s (esperado: pistola, molotov ×1, granada ×1, atraedora ×1)" % [
		s.baul_equipo.map(func(e): return "%s%s" % [e.id, " ×%d" % e.n if e.has("n") else ""])])
	print("Ahora cuestan: pistola $%d, molotov $%d, atraedora $%d · «!» %s · ARMAS.EXE con «!» %s (esperado: 25, 5, 10, [], false)" % [
		tienda.precio("pistola"), tienda.precio("molotov"), tienda.precio("atraedora"), tienda.regalos_a_la_vista(),
		ordenador.iconos.get_node_or_null("icono_armas").get_node_or_null("marca_nuevo") != null])
	tienda.ficha_id = "atraedora"
	tienda.queue_redraw()
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-regalo-comprada.png")
	ordenador.apagar()
	await get_tree().create_timer(1.2).timeout
	get_tree().paused = false
	for m in mapa.marcas_sala:
		m.refrescar()
	print("Novedades del ordenador: %s · «!» del baúl: %s (esperado: sin «armas» (lo demás, de otras pruebas), true)" % [
		mapa.ordenador.novedades(Guardado.cargar()), mapa.marcas_sala[3].activa])
	# el baúl: al abrirlo se quita su «!»; se saca todo
	abrir_cosas("baul")
	await get_tree().create_timer(0.4).timeout
	for id in ["pistola", "molotov", "granada", "atraedora"]:
		var i: int = inventario.cosas_baul(Guardado.cargar()).map(func(o): return o.id).find(id)
		inventario.tocar("b%d" % i)
		await get_tree().process_frame
		inventario.sacar()
		await get_tree().process_frame
	print("Sacado del baúl: huecos %s · lanzables %s · «!» del baúl apuntado %s (esperado: fregona y pistola, [molotov 1, granada 1, atraedora 1], false)" % [
		johnny.huecos, lanzables.montones(), Guardado.cargar().baul_nuevo])
	inventario.cerrar()
	await get_tree().create_timer(1.5).timeout
	ventana = ventana_tutorial()
	print("Al cerrar el baúl: tutorial «%s» (esperado: cambiar_arma)" % (ventana.id if ventana else "ninguno"))
	Captura.foto("captura-regalo-cambiar-arma.png")
	if ventana:
		ventana.cerrar()
	await get_tree().create_timer(0.6).timeout
	for m in mapa.marcas_sala:
		m.refrescar()
	await cruzar(0)
	print("Por la puerta del pasillo, con el regalo: en «%s» (esperado: pasillo)" % planta.sitios[aqui].tipo)
	Guardado.cambiar(func(g):
		g.baul = guardado_antes.baul
		g.baul_equipo = guardado_antes.baul_equipo)
	get_tree().quit()


# De probar_marcas_sala: abre algo de la sala como con el clic, cuenta qué tutorial sale (y le saca su foto), lo cierra
# y cierra la pantalla que se abre detrás
func usar_con_tutorial(abrir: Callable, cerrar: Callable, id: String, foto := "") -> void:
	abrir.call()
	await get_tree().create_timer(0.5).timeout
	var ventana := ventana_tutorial()
	print("Al abrir: tutorial «%s» (esperado: %s)" % [ventana.id if ventana else "ninguno", id])
	# su «!» se quita ya, con el menú todavía abierto (exclamacion.gd sigue mirando en pausa y apuntar los refresca)
	var con_marca: Array = get_tree().get_nodes_in_group("exclamaciones").filter(func(m): return m.visible).map(
		func(m): return String(m.get_parent().name))
	print("  con el menú abierto, «!» en: %s (esperado: sin el de lo que se acaba de abrir)" % ", ".join(con_marca))
	if foto != "":
		Captura.foto(foto)
	if ventana:
		ventana.cerrar()
	await get_tree().create_timer(0.4).timeout
	cerrar.call()
	await get_tree().create_timer(0.3).timeout


# La ventana de tutorial abierta (ui/tutorial.gd), o null
func ventana_tutorial() -> Tutorial:
	for h in get_children():
		if h is Tutorial and not h.is_queued_for_deletion():
			return h
	return null


# De probar_sala: los muebles ya no se abren solos al arrimarse (zona_usar.gd). Delante de cada uno, sin pulsar nada,
# no se abre; con un clic izquierdo se abre, y Johnny (en el modo libre) no dispara. Lejos de los
# muebles, el clic vuelve a disparar. En el móvil, delante de un mueble sale el botón «Abrir» y tocarlo lo abre. Las
# pantallas no llegan a abrirse: mientras dura, "usar" solo se cuenta. Fotos: captura-sala-ordenador.png (Johnny delante
# del ordenador, sin que se abra) y captura-sala-movil.png (delante de la taquilla, con los botones del móvil)
func probar_abrir_muebles(usables: Dictionary) -> void:
	var antes_modo: String = johnny.modo
	johnny.modo = "libre"
	johnny.con_raton = true
	var veces := {}
	var guardadas := {}
	for n in usables:
		var m: Node = usables[n][0]
		guardadas[n] = m.usar.get_connections().map(func(c): return c.callable)
		for c in guardadas[n]:
			m.usar.disconnect(c)
		veces[n] = 0
		m.usar.connect(func(): veces[n] += 1)
	for n in usables:
		var m: Node = usables[n][0]
		johnny.position = m.position + Vector2(0, 22)
		johnny.espera = 0.0
		await get_tree().create_timer(0.4).timeout
		var sin_clic: int = veces[n]
		if n == "Ordenador":
			Captura.foto("captura-sala-ordenador.png")
		var sobre: Vector2 = m.position + Vector2(0, -30)   # encima del dibujo del mueble
		clic_raton(sobre, true)
		await get_tree().create_timer(0.15).timeout
		clic_raton(sobre, false)
		await get_tree().physics_frame
		print("%s: al arrimarse se abre %d veces (esperado: 0) · con el clic se abre %d (esperado: 1) · dispara %s (esperado: false)"
			% [n, sin_clic, veces[n], johnny.espera > 0.0])
	# en el móvil: delante de la taquilla sale el botón «Abrir», y tocarlo la abre (foto: captura-sala-movil.png)
	var tactil: Tactil = null
	for hijo in get_children():
		if hijo is Tactil:
			tactil = hijo
	Tactil.activo = true
	Tactil.con_dedo = true
	await get_tree().create_timer(0.2).timeout
	var antes: int = veces["Taquilla"]
	var boton: Array = tactil.botones().get("abrir", [])
	Captura.foto("captura-sala-movil.png")
	if not boton.is_empty():
		for pulsado in [true, false]:
			var t := InputEventScreenTouch.new()
			t.position = get_viewport().get_final_transform() * Vector2(boton[0])   # (de la pantalla del juego a la ventana)
			t.pressed = pulsado
			Input.parse_input_event(t)
			await get_tree().physics_frame
	print("Móvil, delante de la taquilla: botón «Abrir» %s (esperado: true) · al tocarlo se abre %d (esperado: 1)"
		% [not boton.is_empty(), veces["Taquilla"] - antes])
	Tactil.activo = false
	tactil.visible = false
	johnny.con_raton = true
	# lejos de los muebles, el clic dispara como siempre
	johnny.position = mapa.ordenador.position + Vector2(0, 140)
	johnny.espera = 0.0
	await get_tree().create_timer(0.3).timeout
	var lejos: Vector2 = johnny.position + Vector2(120, 0)
	clic_raton(lejos, true)
	await get_tree().create_timer(0.15).timeout
	clic_raton(lejos, false)
	print("Lejos de los muebles: delante de alguno %s (esperado: false) · el clic dispara %s (esperado: true)"
		% [johnny.ante_mueble != null, johnny.espera > 0.0 or johnny.ataque_t >= 0.0])
	johnny.modo = antes_modo
	for n in usables:
		var m: Node = usables[n][0]
		for c in m.usar.get_connections():
			m.usar.disconnect(c.callable)
		for c in guardadas[n]:
			m.usar.connect(c)


# Un clic del ratón en "donde" (un punto del mapa): primero lo mueve ahí y luego pulsa o suelta el botón izquierdo
func clic_raton(donde: Vector2, abajo: bool) -> void:
	var en_ventana := get_viewport().get_final_transform() * (get_viewport().get_canvas_transform() * donde)
	var m := InputEventMouseMotion.new()
	m.position = en_ventana
	Input.parse_input_event(m)
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = abajo
	e.position = en_ventana
	Input.parse_input_event(e)


# Con "--captura --contorno-mueble": el contorno amarillo de los muebles de la sala (zona_usar.gd). Con Johnny lejos del
# baúl, el ratón encima ya no lo enciende (captura-contorno-raton.png); con Johnny delante se enciende (captura-contorno-delante.png),
# esté el ratón donde esté (desde el 13 nov, con E no hay que apuntar). Cada línea dice lo esperado
func probar_contorno_mueble() -> void:
	var baul: Node = mapa.baul
	var raton := func(donde: Vector2) -> void:
		var m := InputEventMouseMotion.new()
		m.position = get_viewport().get_final_transform() * (get_viewport().get_canvas_transform() * donde)
		Input.parse_input_event(m)
	johnny.position = baul.position + Vector2(0, 200)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.5).timeout
	raton.call(baul.position + Vector2(0, -30))
	await get_tree().create_timer(0.2).timeout
	print("Contorno: ratón encima del baúl, Johnny lejos · se ve %s (esperado: false) · el del banco %s (esperado: false)" % [
		baul.zona.contorno.visible, mapa.banco.zona.contorno.visible])
	Captura.foto("captura-contorno-raton.png")
	raton.call(johnny.position + Vector2(120, 40))
	await get_tree().create_timer(0.2).timeout
	print("Contorno: ratón fuera · se ve %s (esperado: false)" % baul.zona.contorno.visible)
	johnny.position = baul.position + Vector2(0, 22)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.4).timeout
	raton.call(johnny.position + Vector2(160, 90))   # el ratón lejos del baúl
	await get_tree().create_timer(0.2).timeout
	print("Contorno: Johnny delante con el ratón lejos · se ve %s (esperado: true)" % baul.zona.contorno.visible)
	johnny.con_raton = false   # como si jugara con el mando
	await get_tree().create_timer(0.2).timeout
	print("Contorno: Johnny delante sin ratón · se ve %s (esperado: true)" % baul.zona.contorno.visible)
	Captura.foto("captura-contorno-delante.png")
	get_tree().quit()


# Con "--captura --clic-mueble": con Johnny delante del baúl (zona_usar.gd), un clic lejos del baúl no lo abre y Johnny
# ataca hacia allí; un clic encima del baúl tampoco lo abre y Johnny ataca (desde el 13 nov atacar solo ataca); E lo abre. La pantalla del
# baúl no llega a abrirse: "usar" solo se cuenta. Foto: captura-clic-mueble.png (Johnny delante del baúl). Luego se cierra
func probar_clic_mueble() -> void:
	var baul: Node = mapa.baul
	var guardadas: Array = baul.usar.get_connections().map(func(c): return c.callable)
	for c in guardadas:
		baul.usar.disconnect(c)
	var veces := [0]
	baul.usar.connect(func(): veces[0] += 1)
	johnny.position = baul.position + Vector2(0, 22)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.5).timeout
	johnny.modo = "libre"   # (después de esperar: al empezar, la partida le pone el de Opciones)
	johnny.con_raton = true
	Captura.foto("captura-clic-mueble.png")
	print("Clic mueble: Johnny delante del baúl %s (esperado: true)" % [johnny.ante_mueble == baul.zona])
	# un clic lejos, a la derecha y abajo, en el suelo
	johnny.espera = 0.0
	var lejos: Vector2 = johnny.position + Vector2(160, 90)
	clic_raton(lejos, true)
	await get_tree().create_timer(0.15).timeout
	var ataca: bool = johnny.espera > 0.0 or johnny.ataque_t >= 0.0
	clic_raton(lejos, false)
	await get_tree().create_timer(0.6).timeout
	print("Clic mueble: clic lejos · se abre %d (esperado: 0) · ataca %s (esperado: true)" % [veces[0], ataca])
	# un clic encima del baúl
	johnny.espera = 0.0
	johnny.ataque_t = -1.0
	var sobre: Vector2 = baul.position + Vector2(0, -30)
	clic_raton(sobre, true)
	await get_tree().create_timer(0.15).timeout
	ataca = johnny.espera > 0.0 or johnny.ataque_t >= 0.0
	clic_raton(sobre, false)
	await get_tree().physics_frame
	print("Clic mueble: clic encima · se abre %d (esperado: 0) · ataca %s (esperado: true)" % [veces[0], ataca])
	# J no lo abre; E, sí, aunque el ratón esté lejos
	for abajo in [true, false]:
		var k := InputEventKey.new()
		k.physical_keycode = KEY_J
		k.pressed = abajo
		Input.parse_input_event(k)
		await get_tree().physics_frame
		await get_tree().physics_frame
	print("Clic mueble: con J · se abre %d (esperado: 0)" % veces[0])
	for abajo in [true, false]:
		var k := InputEventKey.new()
		k.physical_keycode = KEY_E
		k.pressed = abajo
		Input.parse_input_event(k)
		await get_tree().physics_frame
		await get_tree().physics_frame
	print("Clic mueble: con E · se abre %d (esperado: 1)" % veces[0])
	get_tree().quit()


# Con "--captura --armarito-clic": delante del armarito de un baño, con el ratón y el clic mantenido encima de él: se abre,
# Johnny no ataca ni mientras sigue pulsado (ya vacío, el armarito deja de valer, y antes ahí disparaba) y al soltar y
# volver a hacer clic en otra parte, ataca como siempre. Y la primera vez que se abre sale el tutorial de las curas
# (captura-armarito-tutorial.png). Luego se cierra
func probar_armarito_clic() -> void:
	var bano := -1
	for j in planta.sitios.size():
		if not planta.sitios[j].get("armaritos", []).is_empty():
			bano = j
			break
	if bano < 0:
		print("Armarito clic · no hay ningún baño en esta planta")
		get_tree().quit()
		return
	await montar(bano, 0, false)
	for z in get_tree().get_nodes_in_group("zombis"):
		z.queue_free()
	var a: Node2D = mapa.armaritos[0]
	a.datos.dentro = "botiquin"
	a.vaciar(false)
	johnny.position = a.position + Vector2(0, 50)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.5, false).timeout
	johnny.modo = "libre"   # (después de esperar: al empezar, la partida le pone el de Opciones)
	johnny.con_raton = true
	mochila.clear()
	# primera parte, sin tutorial (con él el juego se para y no se ve si dispara): el clic se mantiene encima del armarito
	var sobre: Vector2 = a.position + Vector2(0, -56)
	johnny.espera = 0.0
	johnny.ataque_t = -1.0
	var disparos := 0
	clic_raton(sobre, true)
	for n in 20:
		await get_tree().physics_frame
		if johnny.espera > 0.0 or johnny.ataque_t >= 0.0:
			disparos += 1
	print("Armarito clic · abierto con el clic %s (esperado: false) · fotogramas disparando con el clic pulsado %d (esperado: más de 0)" % [a.datos.cogido, disparos])
	clic_raton(sobre, false)
	pulsar_accion("usar", true)
	await get_tree().physics_frame
	pulsar_accion("usar", false)
	await get_tree().create_timer(0.3, false).timeout
	print("Armarito clic · abierto con E %s (esperado: true)" % a.datos.cogido)
	await get_tree().create_timer(0.3, false).timeout
	# un clic lejos, en el suelo: ataca como siempre
	johnny.espera = 0.0
	johnny.ataque_t = -1.0
	var lejos: Vector2 = johnny.position + Vector2(160, 40)
	clic_raton(lejos, true)
	await get_tree().create_timer(0.15, false).timeout
	var ataca: bool = johnny.espera > 0.0 or johnny.ataque_t >= 0.0
	clic_raton(lejos, false)
	print("Armarito clic · el clic lejos después ataca %s (esperado: true)" % ataca)
	await get_tree().create_timer(0.5, false).timeout
	# segunda parte, con tutorial: la primera vez que se abre, sale el de las curas
	a.vaciar(false)
	Tutoriales.olvidar()
	tutoriales_prueba = true
	a.get_node("Zona").abrir()
	await get_tree().create_timer(0.8).timeout
	var ventana: Tutorial = null
	for h in get_children():
		if h is Tutorial and not h.is_queued_for_deletion():
			ventana = h
	print("Armarito clic · tutorial abierto: %s (esperado: curas)" % (ventana.id if ventana else "ninguno"))
	Captura.foto("captura-armarito-tutorial.png")
	if ventana:
		ventana.cerrar()
	await get_tree().create_timer(0.5).timeout
	# y la segunda vez que se abre, no
	a.vaciar(false)
	a.get_node("Zona").abrir()
	await get_tree().create_timer(0.5).timeout
	var otra := "ninguno"
	for h in get_children():
		if h is Tutorial and not h.is_queued_for_deletion():
			otra = h.id
	print("Armarito clic · al abrir otro armarito, tutorial abierto: %s (esperado: ninguno: el de las curas ya salió y es el mismo para vendas y botiquín, M110)" % otra)
	get_tree().quit()


# Con "--captura --ascensor": el ascensor (partida.gd, arreglar_ascensor). En la planta baja no se arregla (la sala
# está ahí mismo); en la 1ª planta está averiado hasta que cae el jefe (se hace como si cayera: Johnny entra en su
# sala y el jefe no llega a salir), y al salir al pasillo Johnny dice que lo ha arreglado. Con cosas en la mochila,
# baja en él a la sala de mantenimiento, las guarda en el baúl y vuelve a la 1ª planta, delante del ascensor. En la
# 2ª planta vuelve a estar averiado, y en la azotea no hay. Cada línea de la terminal dice lo esperado. Saca
# captura-placas.png (antes de nada, el pasillo de la planta baja con las placas de las puertas y el cartel de la
# planta, pintado junto al ascensor), captura-ascensor-averiado.png (el de la 1ª planta antes del jefe, con su cinta), captura-ascensor-arreglado.png (el ascensor ya arreglado, con el aviso de Johnny), captura-ascensor-sala.png (la
# sala, ya abajo) y captura-ascensor-baul.png (lo de la mochila, ya en el baúl). Deja el baúl como estaba y se cierra
func probar_ascensor() -> void:
	var antes := Guardado.cargar()
	# en el pasillo de la planta baja, delante de la sala de mantenimiento (la puerta A): su placa, con la llave
	# inglesa, y junto al ascensor el cartel de la planta, con el 0 (captura-placas.png)
	await montar(0, 0, false)
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-placas.png")
	var sala_de_siempre: int = planta.mantenimiento
	arreglar_ascensor()
	var asc := puerta_de_tipo("ascensor")
	print("Planta baja, como si cayera el jefe: la sala %d (esperado: %d, la de siempre) · el ascensor «%s» (esperado: nunca)" % [
		planta.mantenimiento, sala_de_siempre, planta.sitios[0].salidas[asc].cerrojo])
	# a la 1ª planta, al pasillo (por la llegada, como al subir)
	nueva_planta(2)
	await montar(0, puerta_de_llegada(), false)
	asc = puerta_de_tipo("ascensor")
	cruzar(asc)
	await get_tree().process_frame
	print("1ª planta, antes del jefe: ascensor abierto %s · al empujarlo, sigue en el sitio %d y dice «%s» (esperado: false, 0, El ascensor está averiado)" % [
		mapa.puertas[asc].abierta, aqui, aviso.text])
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-ascensor-averiado.png")
	# en la sala del jefe, como si ya hubiera caído: sin zombis y sin que llegue a salir
	var del_jefe := -1
	for k in planta.sitios.size():
		if planta.sitios[k].tipo == "jefe":
			del_jefe = k
	montar(del_jefe, 0, false)
	jefa_salio = true
	await get_tree().create_timer(0.3).timeout
	var salida: Dictionary = planta.sitios[0].salidas[asc]
	# (la sala es el penúltimo sitio: detrás van sus viviendas)
	print("Cae el jefe: escaleras abiertas %s · el ascensor «%s» lleva al sitio %d, «%s» (esperado: true, «», %d, mantenimiento)" % [
		planta.jefa_muerta, salida.cerrojo, salida.a, planta.sitios[salida.a].tipo, planta.sitios.size() - 2])
	await cruzar(0)
	print("Al salir al pasillo: Johnny dice «%s» (esperado: que ha arreglado el ascensor) · ascensor abierto %s (esperado: true)" % [
		aviso.text, mapa.puertas[asc].abierta])
	johnny.position = mapa.puertas[asc].llegada() + Vector2(0, 40)
	johnny.direccion = "n"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-ascensor-arreglado.png")
	# con cosas en la mochila, abajo
	mochila.clear()
	mochila.append_array(["gasolina", "gasolina", "pieza_cuerpo"])
	Guardado.cambiar(func(g2): g2.baul = {})
	await cruzar(asc)
	var minimapa = $Pantalla/Minimapa
	print("Abajo: en «%s» (esperado: mantenimiento) · arriba pone «%s» (esperado: Planta baja · Mantenimiento) · el minimapa, «%s» (esperado: Planta baja) · la planta sigue siendo la %d (esperado: 2)" % [
		planta.sitios[aqui].tipo, lugar.text, Planta.nombre_planta(1) if minimapa.abajo() else planta.nombre, planta.num])
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-ascensor-sala.png")
	# al baúl: se guarda todo lo de la mochila
	johnny.position = Vector2(mapa.BAUL_X, mapa.MURO + 36.0 + 22.0)
	johnny.direccion = "n"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	mapa.baul.zona.abrir()   # (ya no se abre solo al arrimarse: con el clic, zona_usar.gd)
	await get_tree().create_timer(0.3).timeout
	var abierto: bool = inventario.abierto == "baul"
	if abierto:
		inventario.guardar_todo()
		await get_tree().create_timer(0.3).timeout
		Captura.foto("captura-ascensor-baul.png")
	var g := Guardado.cargar()
	print("Baúl: abierto %s · guardado gasolina %d, pieza_cuerpo %d · en la mochila %d (esperado: true, 2, 1, 0)" % [
		abierto, g.baul.get("gasolina", 0), g.baul.get("pieza_cuerpo", 0), mochila.size()])
	inventario.cerrar()
	await get_tree().process_frame
	# y de vuelta: la puerta de la sala lleva al ascensor de la 1ª planta
	await cruzar(0)
	print("De vuelta: planta %d, en el sitio %d, a %d del ascensor · dice «%s» (esperado: 2, 0, 0, 1ª planta)" % [
		planta.num, aqui, roundi(johnny.position.distance_to(mapa.puertas[asc].llegada())), aviso.text])
	# en la 2ª planta, averiado otra vez (y la sala de la planta baja, como siempre)
	await subir()
	asc = puerta_de_tipo("ascensor")
	print("2ª planta: el ascensor «%s», abierto %s · la puerta de la sala de siempre, «%s» (esperado: nunca, false, puerta)" % [
		planta.sitios[0].salidas[asc].cerrojo, mapa.puertas[asc].abierta, sala_mantenimiento.salidas[0].tipo])
	# en la azotea no hay ascensor: no se arregla nada (ni falla)
	await ir_a_azotea()
	arreglar_ascensor()
	print("Azotea: sala de mantenimiento %d (esperado: -1)" % planta.mantenimiento)
	Guardado.cambiar(func(g2): g2.baul = antes.baul)
	get_tree().quit()


# Con "--captura --edificio centro --joyeria": la prueba de la cámara acorazada (joyeria.gd), con la joyería en la
# planta baja. Johnny delante de la puerta blindada cerrada (captura-joyeria-camara.png); arrimarse: sale la rueda y, con
# tres fallos, la alarma con el cartel y los primeros zombis (captura-joyeria-alarma.png); la cuenta adelantada hasta el
# final: la puerta se abre (a medio abrir, captura-joyeria-media.png, y abierta, captura-joyeria-abierta.png) y el premio.
# Al final, en el pasillo cae el guardia y suelta solo la llave maestra (desde el 1 dic, ya no la dorada: la cámara se
# abre en silencio con la rueda, --rueda). Lo cuenta todo en la terminal
func probar_joyeria() -> void:
	var d: Dictionary = planta.get("joyeria", {})
	print("Joyería en la planta baja: %s · cámara: sala %d, puerta en (%d, %d)" % [not d.is_empty(),
		d.get("sala", -1), d.get("puerta", {}).get("c", -1), d.get("puerta", {}).get("f", -1)])
	if d.is_empty():
		get_tree().quit()
		return
	Luz.apagada = not Luz.apagada
	await montar(d.sitio, 0, false)
	for z in get_tree().get_nodes_in_group("zombis"):
		z.queue_free()
	var sitio: Dictionary = planta.sitios[d.sitio]
	for sala in sitio.apt.salas:
		mapa.vistas[sala.id] = true
	# Johnny delante de la puerta blindada, por el lado de la sala de venta
	var centro: Vector2 = joyeria.puerta.caja.get_center()
	var dentro: Vector2 = sitio.apt.salas[d.sala].centro
	var fuera := Vector2(0, signf(centro.y - dentro.y)) if joyeria.puerta.de_frente else Vector2(signf(centro.x - dentro.x), 0)
	johnny.position = centro + fuera * 52.0
	johnny.get_node("Camara").reset_smoothing()
	print("Puerta blindada: montada %s · choca %s · abierta %s · zombis dentro de la cámara: %d" % [joyeria.puerta != null,
		joyeria.puerta.is_in_group("obstaculos"), d.abierta, sitio.zombis.filter(func(z): return mapa.zona_en(z.pos) == d.sala).size()])
	await get_tree().create_timer(0.5, false).timeout
	Captura.foto("captura-joyeria-camara.png")
	# la rueda: sale al arrimarse y, con tres fallos, salta la alarma
	joyeria.listo = true
	await get_tree().create_timer(0.3, false).timeout
	var rueda: RuedaCaja = joyeria.rueda
	print("Rueda: sale %s · alarma %s (esperado: true, false)" % [rueda.activa, joyeria.alarma()])
	for i in 3:
		rueda.pos = wrapi(rueda.objetivo + 40, 0, RuedaCaja.NUMEROS)
		rueda.fijar()
	print("Tres fallos: fallos %d · alarma %s · rueda fuera %s (quedan %.0f s; esperado: 3, true, true)" % [d.fallos,
		joyeria.alarma(), not rueda.activa, d.alarma])
	joyeria.grupo_t = 0.5
	await get_tree().create_timer(1.6, false).timeout
	print("Alarma: zombis en la tienda %d · quedan %.0f s" % [get_tree().get_nodes_in_group("zombis").size(), d.alarma])
	Captura.foto("captura-joyeria-alarma.png")
	# la cuenta, adelantada hasta el final: se abre
	d.alarma = 1.0
	await get_tree().create_timer(1.6, false).timeout
	print("Al acabar la cuenta: abierta %s · la puerta choca %s · dice «%s»" % [d.abierta,
		joyeria.puerta.is_in_group("obstaculos") if is_instance_valid(joyeria.puerta) else false, aviso.text])
	for z in get_tree().get_nodes_in_group("zombis"):
		z.queue_free()
	# la puerta a medio abrir, con su canto grueso y los cierres (captura-joyeria-media.png); luego sigue abriéndose
	if is_instance_valid(joyeria.puerta):
		joyeria.puerta.abierta = 0.45
		joyeria.puerta.queue_redraw()
		await get_tree().process_frame
		Captura.foto("captura-joyeria-media.png")
	await get_tree().create_timer(0.8, false).timeout
	Captura.foto("captura-joyeria-abierta.png")
	# el premio: la vitrina dentro de la cámara y el logro; al pisarla, el arma a la mano y el fajo
	print("Premio: %s, calidad %d (esperado: un arma de la tienda que no llevas, Épica: 3; manos %s, guardadas %s) · fajo $%d · vitrina en %s · logro Caja fuerte: %s" % [
		d.premio.arma, d.premio.calidad, johnny.huecos, armas_guardadas, d.premio.fajo, d.premio.pos, Logros.estado(Guardado.cargar(), "caja_fuerte")])
	var manos_antes: Dictionary = johnny.huecos.duplicate()
	var dolares_antes := dolares
	var molotovs_antes: int = lanzables.cuantas("molotov")
	johnny.position = d.premio.pos + Vector2(0, 170)   # (más lejos que el imán de las cosas del suelo: que no vuele aún)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.6, false).timeout
	Captura.foto("captura-joyeria-premio.png")
	johnny.position = d.premio.pos
	await get_tree().create_timer(0.6, false).timeout
	print("Cogido: %s · manos %s → %s · guardadas %s · calidad de la nueva %d (esperado: 3) · dólares %d → %d · molotovs %d → %d · dice «%s»" % [d.premio.cogido,
		manos_antes, johnny.huecos, armas_guardadas, johnny.calidad(d.premio.arma), dolares_antes, dolares, molotovs_antes,
		lanzables.cuantas("molotov"), aviso.text])
	# el guardia cae en el pasillo: suelta solo la llave maestra (la dorada ya no existe)
	await montar(0, 0, false)
	print("Guardia en el pasillo: %s" % [guardia != null])
	johnny.position = guardia.position + Vector2(-120, 30)
	guardia.recibir_golpe(9999, Vector2.ZERO)
	for i in 30:   # (la llave cae al acabar de morir: se espera hasta 3 s)
		await get_tree().create_timer(0.1, false).timeout
		if mapa.cosas.has_node("Llave"):
			break
	print("Al caer el guardia: llave maestra en el suelo %s · llaves en el suelo %d (esperado: true, 1)" % [mapa.cosas.has_node("Llave"),
		mapa.cosas.get_children().filter(func(n): return n.name.begins_with("Llave")).size()])
	get_tree().quit()


# Con "--captura --edificio centro --rueda": la rueda de combinación de la cámara acorazada de la joyería (ui/rueda_caja.gd,
# joyeria.gd), con la joyería en la planta baja, en la normal (la puerta de la tienda abajo) y en la inversa (arriba; se
# prueban plantas y semillas hasta dar con las dos). En cada una: Johnny se arrima y sale la rueda (captura-rueda-<lado>.png), quieto;
# girar con la tecla (un toque, un número; mantenida, sola); el clic del número bueno, llegando por el lado que toca
# (captura-rueda-clic-<lado>.png) y fijarlo: una luz; pulsar en otro número: un fallo (captura-rueda-fallo-<lado>.png);
# salir y volver: lo acertado sigue. En la normal, los otros dos números: la puerta se abre sin alarma
# (captura-rueda-abierta-abajo.png); en la inversa, dos fallos más: la alarma (captura-rueda-alarma-arriba.png) y, con la
# cuenta adelantada, la puerta abierta (captura-rueda-abierta-arriba.png). Lo cuenta todo en la terminal
func probar_rueda() -> void:
	var vistos: Array = []
	for intento in 40:
		if intento > 0:   # (la joyería sale en la segunda puerta normal de su planta: otras plantas y semillas hasta dar con las dos)
			var num := 1 + intento % 4
			Planta.semilla = 3000 + intento
			Planta.joyeria_planta = num
			nueva_planta(num)
		var d: Dictionary = planta.get("joyeria", {})
		if d.is_empty():
			continue
		var lado: String = planta.sitios[d.sitio].apt.get("lado", "abajo")
		if lado in vistos:
			continue
		vistos.append(lado)
		await rueda_en(d, lado)
		if vistos.size() == 2:
			break
	print("Rueda · lados probados: %s (esperado: abajo y arriba)" % [vistos])
	get_tree().quit()


func rueda_en(d: Dictionary, lado: String) -> void:
	Luz.apagada = true
	await montar(d.sitio, 0, false)
	for z in get_tree().get_nodes_in_group("zombis"):
		z.queue_free()
	var sitio: Dictionary = planta.sitios[d.sitio]
	for sala in sitio.apt.salas:
		mapa.vistas[sala.id] = true
	var centro: Vector2 = joyeria.puerta.caja.get_center()
	var dentro: Vector2 = sitio.apt.salas[d.sala].centro
	var fuera := Vector2(0, signf(centro.y - dentro.y)) if joyeria.puerta.de_frente else Vector2(signf(centro.x - dentro.x), 0)
	johnny.position = centro + fuera * 52.0
	johnny.get_node("Camara").reset_smoothing()
	joyeria.listo = true
	await get_tree().create_timer(0.5, false).timeout
	var rueda: RuedaCaja = joyeria.rueda
	print("Rueda %s · sale: %s · combinación %s · sentido %d · margen %.1f s · Johnny quieto: %s" % [lado, rueda.activa,
		d.get("combinacion", []), rueda.sentido, rueda.margen, johnny.sin_mandos > 0.0])
	if not rueda.activa:
		print("ERROR DE LA PRUEBA: la rueda no sale")
		get_tree().quit(1)
		return
	Captura.foto("captura-rueda-%s.png" % lado)
	# girar con la tecla: un toque mueve un número; mantenida, gira sola
	var antes := rueda.numero()
	Input.action_press("derecha")
	await get_tree().create_timer(0.1, false).timeout
	Input.action_release("derecha")
	await get_tree().create_timer(0.2, false).timeout
	var tras_toque := rueda.numero()
	Input.action_press("izquierda")
	await get_tree().create_timer(0.8, false).timeout
	Input.action_release("izquierda")
	await get_tree().create_timer(0.2, false).timeout
	print("Rueda %s · girar: %d → %d con un toque a la derecha (esperado: uno menos) → %d mantenida a la izquierda (esperado: varios más)" % [
		lado, antes, tras_toque, rueda.numero()])
	# el número bueno: llegando por el lado que toca, el clic y el temblor; fijarlo enciende una luz
	rueda.pos = wrapi(rueda.objetivo - rueda.sentido, 0, RuedaCaja.NUMEROS)
	rueda.mover(rueda.sentido)
	print("Rueda %s · en el número bueno (%d): a tiempo %.2f s, temblando %s" % [lado, rueda.numero(), rueda.ventana_t, rueda.temblor_t > 0.0])
	await get_tree().create_timer(0.06, false).timeout   # (que se dibuje: la foto es del último fotograma pintado)
	Captura.foto("captura-rueda-clic-%s.png" % lado)
	rueda.fijar()
	print("Rueda %s · acierto: fijados %d · el siguiente %d, girando %d (esperado: 1 y el otro sentido)" % [lado, d.fijados,
		rueda.objetivo, rueda.sentido])
	# llegando por el otro lado no engancha: pulsar ahí es un fallo
	rueda.pos = wrapi(rueda.objetivo + rueda.sentido, 0, RuedaCaja.NUMEROS)
	rueda.mover(-rueda.sentido)
	print("Rueda %s · por el lado malo: a tiempo %.2f s (esperado: 0)" % [lado, rueda.ventana_t])
	rueda.fijar()
	await get_tree().create_timer(0.1, false).timeout
	print("Rueda %s · fallo: fallos %d · alarma %s (esperado: 1, false)" % [lado, d.fallos, joyeria.alarma()])
	Captura.foto("captura-rueda-fallo-%s.png" % lado)
	# salir (arriba o abajo) y volver: lo acertado y los fallos siguen
	rueda.salir.emit()
	await get_tree().create_timer(0.1, false).timeout
	var fuera_ok := not rueda.activa
	johnny.position = centro + fuera * 200.0
	await get_tree().create_timer(0.3, false).timeout
	johnny.position = centro + fuera * 52.0
	await get_tree().create_timer(0.3, false).timeout
	print("Rueda %s · salir y volver: fuera %s · vuelve %s · luces %d · fallos %d (esperado: true, true, 1, 1)" % [lado, fuera_ok,
		rueda.activa, rueda.fijados, rueda.fallos])
	if lado == "abajo":
		# los otros dos números: la puerta se abre sin alarma
		for i in 2:
			rueda.pos = wrapi(rueda.objetivo - rueda.sentido, 0, RuedaCaja.NUMEROS)
			rueda.mover(rueda.sentido)
			rueda.fijar()
		print("Rueda %s · combinación entera: abierta %s · alarma %s · rueda fuera %s · dice «%s» (esperado: true, false, true)" % [
			lado, d.abierta, joyeria.alarma(), not rueda.activa, aviso.text])
	else:
		# dos fallos más: la alarma; la cuenta adelantada hasta el final: abierta
		for i in 2:
			rueda.pos = wrapi(rueda.objetivo + 40, 0, RuedaCaja.NUMEROS)
			rueda.fijar()
		await get_tree().create_timer(0.6, false).timeout
		print("Rueda %s · tres fallos: alarma %s · rueda fuera %s · quedan %.0f s (esperado: true, true)" % [lado, joyeria.alarma(),
			not rueda.activa, d.alarma])
		Captura.foto("captura-rueda-alarma-%s.png" % lado)
		d.alarma = 1.0
		await get_tree().create_timer(1.6, false).timeout
		print("Rueda %s · al acabar la cuenta: abierta %s" % [lado, d.abierta])
		for z in get_tree().get_nodes_in_group("zombis"):
			z.queue_free()
	await get_tree().create_timer(1.0, false).timeout
	Captura.foto("captura-rueda-abierta-%s.png" % lado)


# Con "--captura --acustica" (y "--edificio centro" para las tiendas): cómo suena la pistola en cada sitio de la
# planta baja, habitación a habitación, y en la azotea (mapa.acustica_en); dispara una vez en cada una
func probar_acustica() -> void:
	await get_tree().create_timer(0.3).timeout
	johnny.coger("pistola")
	var vistos := {}
	for i in planta.sitios.size():
		await montar(i, 0, false)
		var s: Dictionary = planta.sitios[i]
		var salas: Array = s.apt.salas if s.has("apt") else [{"id": 0, "uso": "-"}]
		for sala in salas:
			var clave := "%s/%s/%s" % [s.tipo, s.get("tienda", ""), sala.uso]
			if vistos.has(clave):
				continue
			vistos[clave] = true
			# el centro de la primera casilla de suelo de esa habitación
			var pos := Vector2(-1, -1)
			for n in mapa.cols * mapa.filas:
				if mapa.dueno[n] == sala.id:
					pos = Vector2(n % mapa.cols + 0.5, n / mapa.cols + 0.5) * mapa.CASILLA
					break
			print("ACUSTICA %-40s %s" % [clave, mapa.acustica_en(pos)])
			Sonido.tocar("pistola_" + mapa.acustica_en(pos))
	await montar(0, 0, false)   # de vuelta al pasillo: el minimapa no sabría dónde está si salta desde otro sitio
	await ir_a_azotea()
	print("ACUSTICA %-40s %s" % ["azotea", mapa.acustica_en(johnny.global_position)])
	get_tree().quit()


# Con "--captura --dificultad" (M72, el equilibrio): lo que cambia de una planta a otra. Para cada planta (de la baja a
# la 4ª), la vida y el zarpazo de un zombi normal, de un rápido y del guardia (partida.gd, ZOMBI_POR_PLANTA) y la vida
# de la portera (JEFE_POR_PLANTA), con lo que eran antes; y, en doce plantas generadas, cuántos armaritos llevan
# botiquín y cuántos vendas (M12: un solo armarito por apartamento, con botiquín o vendas a medias; planta.gd,
# armaritos). Solo números, sin fotos. Luego se cierra
func probar_dificultad() -> void:
	await get_tree().create_timer(0.3).timeout
	nueva_planta(1)
	await montar(0, 0, false)
	var donde: Vector2 = johnny.position + Vector2(0, 300)
	var antes_zarpazo := {"normal": 10, "rapido": 8, "guardia": 12}
	for num in range(1, Planta.PLANTAS + 1):
		planta.num = num
		var linea := "Dificultad · planta %d:" % (num - 1)
		for tipo in ["normal", "rapido", "guardia"]:
			var z := meter_zombi(tipo, donde)
			linea += " %s vida %d zarpazo %d (antes %d y %d) ·" % [tipo, z.vida_max, z.dano,
				ZOMBIS[tipo].instantiate().vida_max, antes_zarpazo[tipo]]
			z.queue_free()
		var j := meter_zombi("portera", donde)
		var base: int = ZOMBIS["portera"].instantiate().vida_max
		linea += " portera vida %d (antes %d)" % [j.vida_max, int(base * pow(1.25, num - 1))]
		j.queue_free()
		print(linea)
		await get_tree().physics_frame
	var botiquines := 0
	var vendas := 0
	var con_bano := 0
	var mal := 0              # M12: sitios con baño que no tienen justo un armarito
	for i in 12:
		Planta.semilla = 2000 + i
		var p: Dictionary = Planta.generar(1 + i % 5, edificio, jefe_de(1 + i % 5))
		for s in p.sitios:
			var lista: Array = s.get("armaritos", [])
			if not lista.is_empty():
				con_bano += 1
				if lista.size() != 1:
					mal += 1
			for a in lista:
				if a.dentro == "botiquin":
					botiquines += 1
				else:
					vendas += 1
	Planta.semilla = 0
	print("Dificultad · armaritos en 12 plantas: %d botiquines y %d vendas (%.1f armaritos por planta) · sitios con baño: %d" % [
		botiquines, vendas, (botiquines + vendas) / 12.0, con_bano])
	print("M12 · un armarito por apartamento: %d sitios sin justo uno (esperado 0) · botiquines %d y vendas %d (esperado: más o menos a medias)" % [
		mal, botiquines, vendas])
	get_tree().quit()


# Con "--captura --edificio centro --guardia" (M83; 17 nov, el rugido): el guardia de la llave maestra. Primero, de cerca
# junto a Johnny (captura-guardia-de-cerca.png); luego le ve: ruge una sola vez, con el «¡¡¡GRRR!!!» en rojo encima
# (captura-guardia-ruge.png), llegan sus guardias (4 en la planta baja y 2 más por planta) y van todos a por Johnny
# (captura-guardia-persigue.png); al caer, sus guardias no sueltan nada y él, un dólar y un mutágeno por guardia y uno más
func probar_guardia() -> void:
	await montar(0, 0, false)
	if guardia == null:
		print("Guardia: no hay en este pasillo")
		get_tree().quit()
		return
	for z in get_tree().get_nodes_in_group("zombis"):
		if z != guardia:
			z.queue_free()
	var rugidos := [0]
	guardia.rugido.connect(func(): rugidos[0] += 1)
	johnny.vida = 100000   # que no le maten entre todos
	var sitio: Dictionary = planta.sitios[aqui]
	guardia.global_position = Vector2(sitio.ancho / 2.0, sitio.alto / 2.0 + 100)   # (fuera del banco de en medio)
	johnny.position = guardia.global_position + Vector2(-90, 0)
	johnny.get_node("Camara").reset_smoothing()
	guardia.set_physics_process(false)   # (quieto para la foto, mientras se aclara la pantalla)
	await get_tree().create_timer(0.8, false).timeout
	Captura.foto("captura-guardia-de-cerca.png")
	print("Guardia · antes de verle: alerta %s · dibujo %s (esperado: false, zombi-guardia.tres)" % [guardia.alerta,
		guardia.sprite.sprite_frames.resource_path.get_file()])
	# (18 nov) antes de rugir, inmune: ni un golpe ni el fuego le quitan vida (el golpe sí le hace rugir luego)
	var vida0: int = guardia.vida
	guardia.recibir_golpe(50, Vector2(100, 0))
	guardia.herir(20.0)
	print("Guardia · inmune antes de rugir: vida %d → %d tras un golpe de 50 y 20 de fuego (esperado: igual) · rugirá %s (esperado: true)" % [
		vida0, guardia.vida, guardia.rugir_ya])
	guardia.rugir_ya = false   # (que ruja al verle, como siempre en esta prueba)
	await get_tree().create_timer(0.15, false).timeout
	Captura.foto("captura-guardia-inmune.png")
	# le ve: ruge
	johnny.position = guardia.global_position + Vector2(-230, 0)
	johnny.get_node("Camara").reset_smoothing()
	guardia.set_physics_process(true)
	Input.action_press("izquierda")   # (intenta irse: mientras ruge, petrificado)
	await get_tree().create_timer(0.35, false).timeout
	var quieto0: Vector2 = johnny.position
	var grito: Array = guardia.get_parent().get_children().filter(func(n): return n is Label and "GRRR" in n.text)
	print("Guardia · al verle: estado %s · animación %s · rugidos %d · «%s» en %s (esperado: rugido, grito_s, 1, ¡¡¡GRRR!!! en rojo %s)" % [
		guardia.estado, guardia.sprite.animation, rugidos[0], grito[0].text if grito else "nada",
		grito[0].get_theme_color("font_color").to_html(false) if grito else "-", Tema.ROJO.to_html(false)])
	print("Guardia · su sonido: el gruñido del botón JUGAR hace %d ms (esperado: menos de 500)" % (Time.get_ticks_msec() - Sonido.ultimo_grunido))
	Captura.foto("captura-guardia-ruge.png")
	await get_tree().create_timer(0.3, false).timeout
	var vida1: int = guardia.vida
	guardia.recibir_golpe(10, Vector2.ZERO)
	print("Guardia · ya ha rugido: vida %d → %d tras un golpe de 10 (esperado: 10 menos)" % [vida1, guardia.vida])
	print("Guardia · Johnny mientras ruge, pulsando a la izquierda: se mueve %.0f · sin mandos %.2f s más (esperado: 0, algo más de 0)" % [
		johnny.position.distance_to(quieto0), johnny.sin_mandos])
	print("Guardia · encima de Johnny: %s (esperado: ¡¡¡QUÉ SUSTO!!!)" % [johnny.get_parent().get_children().filter(func(n):
		return n is Label and "SUSTO" in n.text).map(func(n): return n.text)])
	var suyos: Array = get_tree().get_nodes_in_group("zombis").filter(func(z): return z != guardia)
	print("Guardia · llegan %d guardias (esperado %d en la planta %d) · todos marcados «llamado»: %s" % [suyos.size(),
		guardias_del_rugido(), planta.num, suyos.all(func(r): return r.has_meta("llamado"))])
	# (los vigilantes salen, al azar, de hombre o de mujer: los dos dibujos de GPT)
	var dibujos := {}
	for r in suyos:
		var hoja: String = r.sprite.sprite_frames.resource_path.get_file()
		dibujos[hoja] = dibujos.get(hoja, 0) + 1
	print("Guardia · sus guardias, por dibujo: %s (esperado: zombi-vigilante.tres y zombi-vigilante-mujer.tres, más o menos mitad y mitad)" % dibujos)
	# (foto con uno de cada, quietos a la derecha de Johnny, en la luz: captura-guardia-vigilantes.png)
	var el: Array = suyos.filter(func(r): return r.sprite.sprite_frames.resource_path.get_file() == "zombi-vigilante.tres")
	var ella: Array = suyos.filter(func(r): return r.sprite.sprite_frames.resource_path.get_file() == "zombi-vigilante-mujer.tres")
	if el and ella:
		for k in 2:
			var r: Node2D = [el[0], ella[0]][k]
			r.set_physics_process(false)
			r.global_position = johnny.position + Vector2(70 + 60 * k, 0)
		await get_tree().create_timer(0.1, false).timeout
		Captura.foto("captura-guardia-vigilantes.png")
		el[0].set_physics_process(true)
		ella[0].set_physics_process(true)
	print("Guardia · cuántos llama en cada planta (baja, 1ª, 2ª, 3ª): %s (esperado: 4, 6, 8, 10)" % [range(1, 5).map(func(n):
		var antes: int = planta.num
		planta.num = n
		var cuantos := guardias_del_rugido()
		planta.num = antes
		return cuantos)])
	# después del rugido, a por Johnny
	quieto0 = johnny.position
	await get_tree().create_timer(1.2, false).timeout
	print("Guardia · Johnny, acabado el rugido: se mueve %.0f (esperado: más de 0, ya anda)" % johnny.position.distance_to(quieto0))
	Input.action_release("izquierda")
	var d0: float = guardia.global_position.distance_to(johnny.position)
	await get_tree().create_timer(0.5, false).timeout
	print("Guardia · tras rugir: estado %s · animación %s a x%.1f · se acerca %.0f (esperado: andar o zarpazo, andar a x2.0, se acerca)" % [
		guardia.estado, guardia.sprite.animation, guardia.sprite.speed_scale, d0 - guardia.global_position.distance_to(johnny.position)])
	Captura.foto("captura-guardia-persigue.png")
	await get_tree().create_timer(4.0, false).timeout
	print("Guardia · en 6 s, rugidos %d (esperado 1: ruge una sola vez)" % rugidos[0])
	# lo que sueltan: sus guardias, nada; él, la llave aparte y un dólar y un mutágeno por guardia y uno más
	var cosas := func() -> int:
		return mapa.cosas.get_children().filter(func(c): return c.has_signal("cogido") and not c.is_queued_for_deletion()).size()
	# (lejos de Johnny, que si no lo recoge todo al momento)
	johnny.position = Vector2(Planta.MURO + 80, sitio.alto / 2.0)
	var lejos := Vector2(sitio.ancho - 300, sitio.alto / 2.0)
	var n0: int = cosas.call()
	suyos = get_tree().get_nodes_in_group("zombis").filter(func(z): return z != guardia and z.estado != "muerto")
	for r in suyos:
		r.global_position = lejos
		r.recibir_golpe(99999, Vector2.ZERO)
	await get_tree().create_timer(0.6, false).timeout
	print("Guardia · sus %d guardias, al caer, sueltan %d cosas (esperado 0)" % [suyos.size(), cosas.call() - n0])
	n0 = cosas.call()
	guardia.global_position = lejos + Vector2(0, 80)
	guardia.recibir_golpe(99999, Vector2.ZERO)
	await get_tree().create_timer(0.8, false).timeout
	print("Guardia · él, al caer, suelta %d cosas (esperado %d: %d dólares y %d mutágenos; la llave aparte)" % [cosas.call() - n0,
		2 * (guardias_del_rugido() + 1), guardias_del_rugido() + 1, guardias_del_rugido() + 1])
	get_tree().quit()


# Con "--captura --edificio centro --maestra" (17 nov): la llave maestra del guardia. En el pasillo de la planta baja,
# todas las puertas cerradas (tiendas, jefe y sala de mantenimiento): Johnny prueba cada una y no pasa, y el mapa con
# sus candados (captura-maestra-antes.png); cae el guardia y suelta la llave (captura-maestra-suelo.png); Johnny la coge:
# el grito y todas las puertas abiertas, con la calavera y el casco en el mapa (captura-maestra-cogida.png); el
# inventario con «Maestra» (captura-maestra-inventario.png); entra en una tienda y en la sala del jefe, y la llave
# sigue; el portal y la salida de incendios dicen lo de los Apartamentos; y en la planta de arriba ya no la tiene
func probar_maestra() -> void:
	await montar(0, 0, false)
	johnny.vida = 100000
	for z in get_tree().get_nodes_in_group("zombis"):
		if z != guardia:
			z.queue_free()
	var sitio: Dictionary = planta.sitios[0]
	var cerradas := []
	for i in sitio.salidas.size():
		var s: Dictionary = sitio.salidas[i]
		if s.tipo == "puerta":
			cerradas.append("%s:%s(luz %s)" % [planta.sitios[s.a].tipo, s.cerrojo, "verde" if mapa.puertas[i].abierta else "roja"])
	print("Maestra · antes: guardia vivo %s · puertas %s" % [planta.guardia.vivo, cerradas])
	# Johnny prueba cada puerta: no pasa y dice la frase de los Apartamentos
	for i in sitio.salidas.size():
		if sitio.salidas[i].tipo == "puerta":
			await cruzar(i)
			print("Maestra · prueba la puerta %d: sigue en %s · lo dicho: %s" % [i, planta.sitios[aqui].nombre, avisos_dichos.keys()])
	print("Maestra · frase: «%s» (esperado: la de los Apartamentos con ¡¡¡ !!!)" % falta_llave())
	# (y los bancos de en medio, delante de las tiendas de abajo: Johnny al lado de uno, y uno que choca)
	var bancos: Array = mapa.muebles.filter(func(c): return c.datos.get("tipo", "") == "bancogaleria")
	print("Maestra · bancos en la galería: %d (esperado: 3)" % bancos.size())
	if not bancos.is_empty():
		johnny.position = bancos[0].position + Vector2(70, 40)
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.4, false).timeout
		Captura.foto("captura-maestra-banco.png")
		# Johnny anda hacia el banco desde abajo: tiene que quedarse fuera
		johnny.position = bancos[0].position + Vector2(0, 60)
		var antes: Vector2 = johnny.position
		for k in 20:
			johnny.velocity = Vector2(0, -200)
			johnny.move_and_slide()
		print("Maestra · contra el banco: de %s a %s, el banco en %s (esperado: no lo atraviesa)" % [antes, johnny.position,
			bancos[0].position])
	johnny.position = Vector2(sitio.ancho / 2.0, sitio.alto / 2.0 + 60)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.5, false).timeout
	Captura.foto("captura-maestra-antes.png")
	# cae el guardia: la llave en el suelo, sin más aviso
	guardia.global_position = johnny.position + Vector2(160, 0)
	guardia.recibir_golpe(99999, Vector2.ZERO)
	await get_tree().create_timer(0.8, false).timeout
	johnny.get_node("Camara").reset_smoothing()
	print("Maestra · al caer: llave en el suelo %s · tiene_llave %s · aviso «%s» (esperado: true, false y nada del guardia)" % [
		mapa.cosas.has_node("Llave"), planta.tiene_llave, aviso.text if aviso.visible else ""])
	Captura.foto("captura-maestra-suelo.png")
	# la coge: el grito y todas las puertas abiertas
	johnny.position = planta.llave.pos
	await get_tree().create_timer(0.35, false).timeout
	var abiertas := []
	for i in sitio.salidas.size():
		if sitio.salidas[i].tipo == "puerta":
			abiertas.append(mapa.puertas[i].abierta)
	print("Maestra · cogida: tiene_llave %s · luces verdes %s · aviso «%s» (esperado: true, todas, nada: solo el grito)" % [
		planta.tiene_llave, abiertas, aviso.text if aviso.visible else ""])
	Captura.foto("captura-maestra-cogida.png")
	abrir_cosas("inventario")
	await get_tree().create_timer(0.4).timeout
	Captura.foto("captura-maestra-inventario.png")
	inventario.cerrar()
	# entra en una tienda y vuelve; luego en la sala del jefe: la llave no se gasta
	for i in sitio.salidas.size():
		var s: Dictionary = sitio.salidas[i]
		if s.tipo == "puerta" and planta.sitios[s.a].tipo == "apartamento":
			await cruzar(i)
			print("Maestra · tienda: dentro de %s (esperado: la tienda)" % planta.sitios[aqui].nombre)
			await montar(0, i, false)
			break
	for i in sitio.salidas.size():
		var s: Dictionary = sitio.salidas[i]
		if s.tipo == "puerta" and planta.sitios[s.a].tipo == "jefe":
			await cruzar(i)
			print("Maestra · jefe: dentro de %s · tiene_llave %s (esperado: la sala del jefe y true)" % [planta.sitios[aqui].nombre,
				planta.tiene_llave])
			for z in get_tree().get_nodes_in_group("zombis"):
				z.queue_free()
			await montar(0, i, false)
			break
	johnny.position = Vector2(sitio.ancho / 2.0, sitio.alto / 2.0 + 60)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.4, false).timeout
	Captura.foto("captura-maestra-despues.png")
	# el portal y la salida de incendios
	avisos_dichos.clear()
	await cruzar(puerta_de_tipo("llegada"))
	await cruzar(puerta_de_tipo("escaleras"))
	print("Maestra · portal y salida de incendios: %s · frases «%s» y «%s»" % [avisos_dichos.keys(), Idioma.t("¡¡¡ESTÁ BLOQUEADO!!!"), falta_llave()])
	# la planta de arriba: la llave se ha quedado abajo
	planta.jefa_muerta = true
	for z in get_tree().get_nodes_in_group("zombis"):
		z.queue_free()
	await cruzar(puerta_de_tipo("escaleras"))
	await get_tree().create_timer(0.5, false).timeout
	print("Maestra · planta %d: tiene_llave %s · guardia vivo %s · puertas %s (esperado: false, true y todas «maestra»/«llave»)" % [
		planta.num, planta.tiene_llave, planta.guardia.vivo,
		planta.sitios[0].salidas.filter(func(s): return s.tipo == "puerta").map(func(s): return s.cerrojo)])
	get_tree().quit()


# Con "--captura --edificio torre --torre" (tercer edificio): de cada planta de Torre Velaria, de arriba abajo (6 dic, el
# dueño), su nombre (esperado: Planta 14, 13, 12, 11 y 10) y sus salas (9 dic: la del jefe, una Sala de especímenes y las
# demás puertas cerradas); luego, en la primera (la 14, con la sala de mantenimiento), las puertas del pasillo con la tarjeta
# de nivel 1 (abiertas, menos las cerradas: captura-torre-pasillo.png) y sin ella (todas cerradas: captura-torre-sin-tarjeta.png,
# y lo que grita Johnny al empujar una). Luego se cierra
func probar_torre() -> void:
	var nombres := []
	for num in range(1, Planta.PLANTAS + 1):
		Planta.semilla = 4100 + num
		var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
		var lista := []
		for s in p.sitios:
			if s.tipo in ["apartamento", "jefe"] and not s.get("azotea", false):
				lista.append("%s%s (%s)" % ["[jefe] " if s.tipo == "jefe" else "", s.nombre, ", ".join(s.apt.salas.map(func(x): return x.nombre))])
		print("Torre, %s (%s): mantenimiento %s · %s · cerradas %d (esperado: el jefe y las de Planta.salas_de_torre: dos en la 14 y tres en las demás; ninguna cerrada)" % [
			Planta.nombre_de(p), p.nombre, p.mantenimiento >= 0, " · ".join(lista) if not lista.is_empty() else "sin salas",
			p.sitios[0].salidas.filter(func(s): return s.get("cerrada_sala", false)).size()])
		nombres.append(Planta.nombre_de(p))
	print("Torre: plantas %s (esperado: Planta 14, Planta 13, Planta 12, Planta 11, Planta 10)" % ", ".join(nombres))
	# (19 dic, el dueño) la alarma, con su luz roja y su sirena, en los pasillos de todas las plantas (la 10 no tiene
	# pasillo: es la sala del jefe final)
	for num in range(1, Planta.PLANTAS):
		Planta.semilla = 4100 + num
		nueva_planta(num)
		Planta.semilla = 0
		Sonido.ultimo.erase("alarma_torre")
		await montar(0, 0, false)
		await get_tree().create_timer(0.4).timeout
		var neon: Node = get_tree().get_first_node_in_group("neon_torre")
		var bien: bool = neon != null and neon.alarma and not neon.alarmas.is_empty() and Sonido.ultimo.has("alarma_torre")
		print("Torre, %s: alarma en marcha %s, luces rojas %d, oscuridad %.2f (esperado: true, alguna y 0.80)" % [Planta.nombre_de(planta), bien,
			neon.alarmas.size() if neon else 0, luz.nivel])
		if not bien:
			Captura.fallar("sin alarma en el pasillo de %s" % Planta.nombre_de(planta))
			return
	Planta.semilla = 4101
	nueva_planta(1)
	Planta.semilla = 0
	await montar(0, 0, false)
	await get_tree().create_timer(0.6).timeout
	var puertas: Array = mapa.puertas.filter(func(p): return planta.sitios[0].salidas[p.indice].tipo == "puerta")
	print("Torre: lugar «%s» (esperado: Planta 14), tiene_llave %s (esperado: true), código %s (esperado: false)" % [lugar.text,
		planta.tiene_llave, planta.has("codigo")])
	print("Torre: con la tarjeta, puertas %s · abiertas %s (esperado: «maestra»/«llave» abiertas y «nunca», las cerradas, no)" % [
		puertas.map(func(p): return planta.sitios[0].salidas[p.indice].cerrojo), puertas.map(func(p): return p.abierta)])
	johnny.position = Vector2(planta.sitios[0].ancho * 0.3, planta.sitios[0].alto / 2.0)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.5).timeout
	Captura.foto("captura-torre-pasillo.png")
	# sin la tarjeta: todas cerradas (luz roja) y Johnny lo grita al empujar una
	planta.tiene_llave = false
	actualizar_puertas()
	print("Torre: sin la tarjeta, abiertas %s (esperado: todas false); Johnny grita «%s» (esperado: ¡¡¡NECESITO UNA TARJETA!!!)" % [
		puertas.map(func(p): return p.abierta), falta_llave()])
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-torre-sin-tarjeta.png")
	get_tree().quit()


# Con "--captura --edificio torre --departamentos" (tercer edificio, parte 2: cómo se ve; --tipo X, solo ese): el pasillo de
# la planta 14 y el de la 13 (desde el 6 dic se baja), enteros y sin penumbra, con sus puertas (la del jefe, la de la Sala de
# especímenes y las demás cerradas con su cartel: 9 dic), y cada sala de la torre, con la puerta abajo y arriba, sin zombis: cuántos
# muebles lleva (esperado: los puestos a mano en Catalogo.SALAS "<sala>-<tipo>"; los "libre" cuentan igual) y su foto
# (captura-torre-<tipo>-<lado>.png); en la planta 13, también las alarmas del ascensor encendidas (captura-torre-pasillo-alarma.png),
# el cartel del HUD delante de cada puerta de arriba (captura-torre-pasillo-cartel.png, delante de una cerrada) y lo que pasa al
# empujar una cerrada (captura-torre-pasillo-cerrada.png). Luego se cierra
func probar_departamentos() -> void:
	var args := OS.get_cmdline_user_args()
	var solo: String = args[args.find("--tipo") + 1] if "--tipo" in args else ""
	if solo == "":
		for num in [1, 2]:
			Planta.semilla = 3300 + num
			nueva_planta(num)
			Planta.semilla = 0
			planta.sitios[0].limpio = true
			await montar(0, 0, false)
			await get_tree().create_timer(0.4).timeout
			print("Pasillo de la torre, %s: estilo %s, muebles %d (esperado: %d)" % [Planta.nombre_de(planta), planta.sitios[0].estilo,
				get_tree().get_nodes_in_group("muebles").size(), Catalogo.SALAS[planta.sitios[0].estilo].colocados.abajo.size()])
			for lado in ["izq", "cen", "der"]:   # (el pasillo es más largo que la pantalla: sus dos puntas y el ascensor, en medio)
				johnny.position = Vector2(planta.sitios[0].ancho * {"izq": 0.2, "cen": 0.5, "der": 0.8}[lado], planta.sitios[0].alto / 2.0)
				johnny.get_node("Camara").reset_smoothing()
				await get_tree().create_timer(0.5).timeout
				Captura.foto("captura-torre-pasillo-%d-%s.png" % [num, lado])
			if num == 2:   # (y las alarmas del ascensor y de los lectores, encendidas: captura-torre-pasillo-alarma.png)
				var neon: Node = get_tree().get_first_node_in_group("neon_torre")
				print("Pasillo de la torre: alarmas %d (esperado: 4) · sirena %s (esperado: true)" % [neon.alarmas.size(),
					neon.suena and Time.get_ticks_msec() - int(Sonido.ultimo.get("alarma_torre", -9999)) < 4000])
				johnny.position = Vector2(planta.sitios[0].ancho * 0.5, planta.sitios[0].alto / 2.0)
				johnny.get_node("Camara").reset_smoothing()
				await get_tree().create_timer(0.3).timeout
				neon.tiempo = 0.0
				await get_tree().create_timer(0.15).timeout   # (encendida hasta los 0,6 s)
				Captura.foto("captura-torre-pasillo-alarma.png")
				# (una planta 13 con alguna puerta cerrada en la pared de arriba, la de cristal con su cartel)
				for i in 60:
					Planta.semilla = 3400 + i
					var con_cerrada: Dictionary = Planta.generar(2, edificio, jefe_de(2))
					if con_cerrada.sitios[0].salidas.any(func(s): return s.get("cerrada_sala", false) and s.dir == "arriba"):
						nueva_planta(2)
						planta.sitios[0].limpio = true
						await montar(0, 0, false)
						await get_tree().create_timer(0.4).timeout
						break
				Planta.semilla = 0
				# (y delante de cada puerta de arriba, el cartel del HUD dice qué hay detrás: la sala, «Cerrado» en las que no se abren
				# o nada en la del jefe; 9 dic. Foto delante de una cerrada: captura-torre-pasillo-cartel.png; y empujarla)
				for puerta in mapa.puertas:
					var salida: Dictionary = planta.sitios[0].salidas[puerta.indice]
					if salida.dir != "arriba" or salida.tipo != "puerta" or salida.get("placa", "") == "llave":
						continue
					var cerrada_sala: bool = salida.get("cerrada_sala", false)
					var dentro: Dictionary = {} if cerrada_sala else planta.sitios[salida.a]
					var esperado: String = "PLANTA 13 · CERRADO" if cerrada_sala else "PLANTA 13" if dentro.tipo == "jefe" \
						else "PLANTA 13 · " + Tienda.nombre(dentro.tienda).to_upper()
					johnny.position = puerta.position + Vector2(0, 60)
					johnny.get_node("Camara").reset_smoothing()
					await get_tree().create_timer(0.3).timeout
					print("Pasillo de la torre: delante de la puerta de %s, el cartel dice «%s» (esperado: %s)" % [
						"una cerrada" if cerrada_sala else dentro.tienda, lugar.text, esperado])
					if cerrada_sala:
						Captura.foto("captura-torre-pasillo-cartel.png")
				# (y una cerrada, de arriba o de abajo, de cerca y al empujarla: captura-torre-pasillo-cerrada.png)
				var cerradas: Array = mapa.puertas.filter(func(p): return planta.sitios[0].salidas[p.indice].get("cerrada_sala", false))
				cerradas.sort_custom(func(p, q): return planta.sitios[0].salidas[p.indice].dir == "arriba" and planta.sitios[0].salidas[q.indice].dir != "arriba")
				print("Pasillo de la torre: puertas cerradas %d (esperado: 0 o 1)" % cerradas.size())
				if not cerradas.is_empty():
					var cerrada: Node2D = cerradas[0]
					var arriba: bool = planta.sitios[0].salidas[cerrada.indice].dir == "arriba"
					johnny.position = cerrada.position + Vector2(0, 60 if arriba else -60)
					johnny.get_node("Camara").reset_smoothing()
					await get_tree().create_timer(0.3).timeout
					cruzar(cerrada.indice)
					await get_tree().create_timer(0.2).timeout
					print("Pasillo de la torre: al empujar una cerrada (%s), sigue en el pasillo %s, cerrojo «%s», dice «%s» (esperado: true, nunca y Cerrado)" % [
						"arriba" if arriba else "abajo", aqui == 0, planta.sitios[0].salidas[cerrada.indice].cerrojo, aviso.text])
					Captura.foto("captura-torre-pasillo-cerrada.png")
				# (y la puerta del laboratorio, con el cartel del matraz a su izquierda si está en la pared de arriba (en la de abajo,
				# sin cartel: 9 dic, el dueño): captura-torre-pasillo-laboratorio.png)
				for puerta in mapa.puertas:
					var salida: Dictionary = planta.sitios[0].salidas[puerta.indice]
					if salida.get("a", 0) > 0 and planta.sitios[salida.a].get("tienda", "") == "laboratorio":
						johnny.position = puerta.position + Vector2(0, 60 if salida.dir == "arriba" else -60)
						johnny.get_node("Camara").reset_smoothing()
						await get_tree().create_timer(0.3).timeout
						print("Pasillo de la torre: la puerta del laboratorio, %s, cartel %s (esperado: el del matraz solo si es la de arriba)" % [
							salida.dir, salida.get("neon", "") in puerta.CARTELES_SALA])
						Captura.foto("captura-torre-pasillo-laboratorio.png")
				johnny.position.x += 200
				await get_tree().create_timer(0.2).timeout
				print("Pasillo de la torre: lejos de las puertas, «%s» (esperado: PLANTA 13)" % lugar.text)
	for tipo in Tienda.de_edificio("torre"):
		if solo != "" and tipo != solo:
			continue
		for lado in (["abajo"] if tipo in Planta.SOLO_PUERTA_ARRIBA else ["abajo", "arriba"]):   # (el invernadero, nunca del revés)
			var t := Tienda.generar(0, tipo, false, lado)
			var esperado: int = 0
			for s in t.salas:
				esperado += Catalogo.SALAS.get("%s-%s" % [s.uso, tipo], {}).get("colocados", {}).get(lado, []).size()
			var hallada := {}
			Planta.departamento_forzado = "" if tipo in Planta.SALAS_TORRE else tipo   # (las que aún no salen en la partida: el animalario)
			for i in 300:
				Planta.semilla = 3500 + i
				var num := 1 + i % 4
				var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
				for idx in p.sitios.size():
					if p.sitios[idx].get("tienda", "") == tipo and p.sitios[idx].tipo != "jefe" and p.sitios[idx].apt.entrada.lado == lado:
						hallada = {"semilla": 3500 + i, "num": num, "idx": idx}
						break
				if not hallada.is_empty():
					break
			if hallada.is_empty():
				Planta.semilla = 0
				print("Departamento %s (puerta %s): no sale en ninguna planta" % [tipo, lado])
				continue
			Planta.semilla = hallada.semilla
			nueva_planta(hallada.num)
			Planta.semilla = 0
			Planta.departamento_forzado = ""
			planta.cientifico = {}   # (sin el muerto de la página: Johnny la cogería y su hoja taparía las fotos)
			var sitio: Dictionary = planta.sitios[hallada.idx]
			sitio.limpio = true
			for pe in sitio.get("peligros", []):   # (sin la cinemática de la fuga, que se llevaría la cámara y la luz: esa, en --fuga)
				if pe.tipo == "personal":
					pe.parada = true
			await montar(hallada.idx, 0, false)
			await get_tree().create_timer(0.4).timeout
			print("Departamento %s (puerta %s): muebles %d (esperado: %d)" % [tipo, lado, get_tree().get_nodes_in_group("muebles").size(), esperado])
			johnny.position = Vector2(sitio.ancho / 2.0, sitio.alto / 2.0)
			var extra = sitio.get("arriba_extra", ARRIBA_EXTRA)
			sitio.arriba_extra = maxf(140.0, get_viewport_rect().size.y * 2.0 - sitio.alto)   # (20 dic: solo para la foto, que salga entera la pared de arriba; y a la mitad justa, sin rayas)
			await foto_entera(sitio, "captura-torre-%s-%s.png" % [tipo, lado])
			sitio.arriba_extra = extra
			if tipo in ["especimenes", "laboratorio", "animalario"]:   # (y de cerca, junto a la pared de arriba: sus neones)
				johnny.position = Vector2(sitio.ancho / 2.0 - 200.0, 64.0 + 150.0)
				johnny.get_node("Camara").reset_smoothing()
				await get_tree().create_timer(0.4).timeout
				Captura.foto("captura-torre-%s-%s-pared.png" % [tipo, lado])
			if sitio.apt.salas.size() > 1:   # (el laboratorio, en siete estancias, 9 dic: si el plano está bien y una foto de cada una, con Johnny en medio)
				print("Departamento %s (puerta %s): fallos %s (esperado: []) · %s" % [tipo, lado, Apartamento.fallos(Tienda.generar(0, tipo)),
					" · ".join(sitio.apt.salas.map(func(s): return "%s %d×%d, %d muebles" % [s.nombre, s.ancho, s.fondo,
						get_tree().get_nodes_in_group("muebles").filter(func(m): return m.zona == s.id).size()]))])
				if tipo == "laboratorio":
					mirar_personal(sitio, lado)
				# (16 dic, el dueño: con "--abiertas", todas las puertas de dentro abiertas, para ver que no chocan con los muebles:
				# las fotos de cada estancia, captura-torre-<tipo>-<lado>-<estancia>-abiertas.png)
				var abiertas := "--abiertas" in OS.get_cmdline_user_args()
				if abiertas:
					for h in mapa.hojas:
						h.abrir()
					await get_tree().create_timer(0.8).timeout
					print("Departamento %s (puerta %s): puertas abiertas %d de %d" % [tipo, lado,
						mapa.hojas.filter(func(h): return h.abierta == 1.0).size(), mapa.hojas.size()])
				for s in sitio.apt.salas:
					johnny.position = s.centro
					johnny.get_node("Camara").reset_smoothing()
					await get_tree().create_timer(0.4).timeout
					Captura.foto("captura-torre-%s-%s-%s%s.png" % [tipo, lado, s.uso, "-abiertas" if abiertas else ""])
	get_tree().quit()


# El personal del laboratorio (19 dic, personal_laboratorio.gd): cuántos hay en cada estancia, si alguno pisa un mueble, una pared o
# el paso de una puerta, y que no cuentan como zombis ni hay horda
func mirar_personal(sitio: Dictionary, lado: String) -> void:
	var personal: Node2D = mapa.peligros.filter(func(p): return p.datos.tipo == "personal")[0]
	var esperados := 0
	for lugares in personal.SITIOS[lado].values():
		esperados += lugares.size()
	var mal := []
	for t in personal.todos:
		var pies: Vector2 = t.position + Vector2(0, 12)   # (su círculo, como el de los zombis: algo por encima de los pies)
		var sala: Dictionary = sitio.apt.salas.filter(func(s): return s.id == t.zona)[0]
		var en := "%s %s" % [sala.uso, ((pies / 32.0) - Vector2(sala.c0, sala.f0)).snapped(Vector2(0.1, 0.1))]
		if not Planta.despejado(sitio.apt, pies, 14.0, t.zona):
			mal.append("pared: " + en)
		if not Planta.lejos_de_muebles(sitio, pies, 10.0):
			mal.append("mueble: " + en)
		for h in mapa.hojas:
			if h.position.distance_to(pies) < 70.0:
				mal.append("puerta: " + en)
	print("Departamento laboratorio (puerta %s): personal %d (esperado: %d) · mal puestos %s (esperado: []) · hablan %d (esperado: 2) · horda %d y zombis %d (esperado: 0 y 0)" % [
		lado, personal.todos.size(), esperados, mal, personal.hablan.size(), sitio.zombis.size(), get_tree().get_nodes_in_group("zombis").size()])


# ── Los peligros de Torre Velaria (parte 3) ──

# Monta una sala de la torre de ese tipo, con la puerta "lado" y sin zombis (busca una planta en la que salga). Devuelve el sitio
# (vacío si no sale en ninguna) y deja todas sus salas vistas
# (con "sin_escena", la de la Sala de especímenes, ya hecha: sin el científico ni los durmientes de los tanques)
# (la cinemática de la sala sale siempre, aunque ya la haya visto otra prueba; con "vista", como si ya se hubiera visto)
func ir_a_departamento(tipo: String, lado := "arriba", sin_escena := false, vista := false) -> Dictionary:
	Guardado.cambiar(func(g): g.cinematicas = ["fuga", "especimenes"] if vista else [])
	for i in 300:
		Planta.semilla = 3500 + i
		var num := 1 + i % 4
		var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
		for idx in p.sitios.size():
			var s: Dictionary = p.sitios[idx]
			if s.get("tienda", "") == tipo and s.tipo != "jefe" and s.apt.entrada.lado == lado:
				nueva_planta(num)
				Planta.semilla = 0
				var sitio: Dictionary = planta.sitios[idx]
				sitio.limpio = not vista   # (ya vista, hay enemigos desde el principio: la puerta, cerrada, como en el juego)
				if sin_escena:
					for pe in sitio.get("peligros", []):
						if pe.tipo == "especimenes":
							pe.hecho = true
				if not "--fuga" in OS.get_cmdline_user_args():   # (en el laboratorio, la cinemática de la fuga, solo en su prueba)
					for pe in sitio.get("peligros", []):
						if pe.tipo == "personal":
							pe.parada = true
				await montar(idx, 0, false)
				for sala in sitio.apt.salas:
					mapa.vistas[sala.id] = true
					mapa.niebla[sala.id] = 0.0
				mapa.actualizar_niebla(0.0)
				await get_tree().create_timer(0.3).timeout
				return sitio
	Planta.semilla = 0
	print("Departamento %s (puerta %s): no sale en ninguna planta" % [tipo, lado])
	return {}


# (19 dic, el dueño) la ducha de aire del laboratorio (ducha_aire.gd), con la puerta abajo y arriba: cerrada; Johnny la cruza del
# vestuario a producción a su paso (se abre, limpia con la luz en rojo y no le frena); al irse, acaba en verde y se cierra sola; y un
# zombi despierto la abre empujando. Fotos: captura-ducha-<lado>-cerrada.png, -cruzando-1..4.png y -despues.png
func probar_ducha() -> void:
	for lado in ["abajo", "arriba"]:
		var sitio := await ir_a_departamento("laboratorio", lado)
		johnny.invencible = true
		var duchas: Array = mapa.hojas.filter(func(h): return h.get("ciclo") != null)
		print("Ducha (puerta %s): %d (esperado: 1) de %d puertas" % [lado, duchas.size(), mapa.hojas.size()])
		if sitio.is_empty() or duchas.is_empty():
			get_tree().quit(1)
			return
		var d: Node2D = duchas[0]
		var medio: Vector2 = d.caja.get_center()
		var hacia := -1.0 if lado == "abajo" else 1.0   # (del vestuario a producción: hacia arriba o hacia abajo)
		johnny.position = medio - Vector2(0, hacia * 95.0)
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.5).timeout
		print("Ducha (puerta %s): cerrada %s, sin nada a mano %s (esperado: true las dos)" % [lado, d.abierta == 0.0, d.uso == null])
		Captura.foto("captura-ducha-%s-cerrada.png" % lado)
		var fotos := 0
		var limpio := false
		var antes: float = johnny.position.y
		var recorre := 0.0
		for i in 70:   # (200 unidades a 170 por segundo, chocando con lo que haya)
			johnny.move_and_collide(Vector2(0, hacia * 170.0 / 60.0))
			await get_tree().physics_frame
			limpio = limpio or d.ciclo > 0.0
			if i in [26, 31, 36, 44]:
				fotos += 1
				Captura.foto("captura-ducha-%s-cruzando-%d.png" % [lado, fotos])
		recorre = absf(johnny.position.y - antes)
		print("Ducha (puerta %s): cruza %.0f (esperado: más de 150), se abre %s, limpia %s (esperado: true las dos)" % [lado, recorre, d.abierta == 1.0, limpio])
		johnny.position = medio + Vector2(0, hacia * 150.0)
		await get_tree().create_timer(3.2).timeout
		print("Ducha (puerta %s): al irse, se cierra sola %s, sin limpiar %s y vuelve a chocar %s (esperado: true las tres)" % [lado, d.abierta == 0.0,
			d.ciclo == 0.0 and not d.foco.enabled, d.get_children().any(func(h): return h is CollisionShape2D and not h.disabled)])
		Captura.foto("captura-ducha-%s-despues.png" % lado)
		var z: Node2D = meter_zombi("lento", medio - Vector2(0, hacia * 24.0))
		z.dormido = false
		await get_tree().create_timer(1.6).timeout
		print("Ducha (puerta %s): un zombi la abre %s (esperado: true)" % [lado, d.abriendo])
		z.queue_free()
	get_tree().quit()


# (6 dic, el dueño) la Sala de especímenes: la escena del científico de Velaria y los tanques de mutágeno (especimenes.gd),
# jugada entera con Johnny quieto (y sin que le hagan daño), con la puerta abajo (con --arriba, arriba). Fotos de cada momento
func probar_especimenes() -> void:
	var args := OS.get_cmdline_user_args()
	var sitio := await ir_a_departamento("especimenes", "arriba" if "--arriba" in args else "abajo")
	sitio.limpio = false   # (ir_a_departamento la deja limpia y con la puerta abierta: en el juego se cierra al entrar)
	var e: Node = peligro_de("especimenes")
	if sitio.is_empty() or e == null or e.cientifico == null:
		print("Especímenes: no se ha montado (sitio %s, escena %s)" % [not sitio.is_empty(), e != null])
		get_tree().quit(1)
		return
	johnny.invencible = true
	var c: Node2D = e.cientifico
	print("Especímenes: %d tanques, durmientes %s, científico %s (esperado: 12, tipos de la torre, teclear)" % [e.tanques.size(),
		e.datos.tipos, c.modo])
	Captura.foto("captura-especimenes-1-teclea.png")
	var neon: Node = get_tree().get_first_node_in_group("neon_torre")
	print("Especímenes: alarmas %d, en marcha %s, con sirena %s y fuerte %s (esperado: 4 y todo true)" % [neon.alarmas.size(), neon.alarma,
		neon.suena, neon.fuerte > 0.0])
	# cada frase, con su foto: se espera a que la diga
	for i in e.FRASES.size():
		var frase: String = Idioma.t(e.FRASES[i]).to_upper()
		await call("hasta_que", func(): return is_instance_valid(c.dicho) and c.dicho.text == frase, 8.0)
		await get_tree().create_timer(0.7).timeout
		print("Especímenes: dice %s, %s, Johnny quieto %s (esperado: %s, %s y true)" % [c.dicho.text if is_instance_valid(c.dicho) else "nada", c.modo,
			johnny.escena, frase, "hablar" if i == 0 else "teclear"])
		Captura.foto("captura-especimenes-2-frase-%d.png" % (i + 1))
	await call("hasta_que", func(): return e.datos.hecho, 8.0)
	await get_tree().create_timer(0.1).timeout
	print("Especímenes: rotos %d, durmientes fuera %d, Johnny quieto %s (esperado: 12, 13 y true: todos a la vez)" % [
		e.tanques.filter(func(t): return t.datos.tipo == "tanque_roto").size(),
		get_tree().get_nodes_in_group("zombis").filter(func(z): return z != c).size(), johnny.escena])
	Captura.foto("captura-especimenes-3-tanques.png")
	await get_tree().create_timer(0.6).timeout
	print("Especímenes: pide ayuda: %s" % (c.dicho.text if is_instance_valid(c.dicho) else "nada"))
	print("Especímenes: rotos %d, durmientes %d, Johnny quieto %s, el científico %s (esperado: 12, 13, true y encogido)" % [
		e.tanques.filter(func(t): return t.datos.tipo == "tanque_roto").size(),
		get_tree().get_nodes_in_group("zombis").filter(func(z): return z != c).size(), johnny.escena, c.modo])
	Captura.foto("captura-especimenes-4-encogido.png")
	# los durmientes, primero a por el científico
	var foto_matando := false
	var vida: int = johnny.vida
	var t := 0.0
	var suelto := false   # (20 dic, el dueño: Johnny no se mueve hasta que le matan)
	while c.estado != "muerto" and t < 14.0:
		suelto = suelto or not johnny.escena
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if t > 2.0 and not foto_matando:
			foto_matando = true
			Captura.foto("captura-especimenes-4b-le-matan.png")
	print("Especímenes: el científico muerto a los %.1f s, Johnny sin tocar %s (esperado: unos segundos y true)" % [t, johnny.vida == vida])
	await get_tree().create_timer(0.6).timeout
	Captura.foto("captura-especimenes-5-muerto.png")
	print("Especímenes: Johnny suelto antes de que muera %s, y después %s (esperado: false y true)" % [suelto, not johnny.escena])
	if suelto or johnny.escena or c.estado != "muerto":
		Captura.fallar("Johnny tenía que estar quieto hasta que mataran al científico, y suelto después")
		return
	await get_tree().create_timer(2.0).timeout
	var a_por: Array = get_tree().get_nodes_in_group("zombis").map(func(z): return z.objetivo() == johnny)
	print("Especímenes: después, a por Johnny %d de %d (esperado: todos)" % [a_por.count(true), a_por.size()])
	print("Especímenes: la puerta cerrada %s; la alarma sigue %s, ya floja %s (esperado: todo true)" % [cerrada, neon.alarma and neon.suena,
		neon.fuerte <= 0.0])
	Captura.foto("captura-especimenes-6-a-por-johnny.png")
	# (20 dic) en otra sala, ya vista: sin escena, los tanques rotos, los durmientes fuera y el científico pidiendo ayuda
	var apuntada := Guardado.cinematica_vista("especimenes")
	# (los durmientes le han empujado contra la puerta y aquí no hay fundido: sin apartarle antes, la de la sala nueva aún le vería encima)
	johnny.set_physics_process(false)
	johnny.position = centro_sala_grande(sitio)
	for i in 3:
		await get_tree().physics_frame
	johnny.set_physics_process(true)
	sitio = await ir_a_departamento("especimenes", "arriba" if "--arriba" in args else "abajo", false, true)
	sitio.limpio = false
	await get_tree().create_timer(0.3).timeout
	e = peligro_de("especimenes")
	c = e.cientifico
	var fuera: int = get_tree().get_nodes_in_group("zombis").filter(func(z): return z != c).size()
	var rotos: int = e.tanques.filter(func(q): return q.datos.tipo == "tanque_roto").size()
	Captura.foto("captura-especimenes-7-ya-vista.png")
	johnny.position = c.position + Vector2(0, 150)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-especimenes-8-ya-vista-cerca.png")
	print("Especímenes, ya vista: apuntada %s, rotos %d, durmientes %d, Johnny quieto %s, el científico %s, cerrada %s (esperado: true, 12, 13, false, encogido y true)" % [
		apuntada, rotos, fuera, johnny.escena, c.modo, cerrada])
	if not apuntada or rotos != 12 or fuera != 13 or johnny.escena or not cerrada:
		Captura.fallar("la Sala de especímenes ya vista")
		return
	get_tree().quit()


# (19 dic, el dueño) la cinemática de la fuga del laboratorio (personal_laboratorio.gd), con la puerta abajo y arriba: Johnny entra
# en producción y se mira cada momento, que mutan todos, que la sala no cuenta como limpia hasta matarlos y que luego vuelve la
# luz. Fotos a 10 por segundo: captura-fuga-<lado>-NNN.png (para un GIF, con --fixed-fps 60 delante del --)
func probar_fuga() -> void:
	var fallos: Array = []
	for lado in ["abajo", "arriba"]:
		var sitio := await ir_a_departamento("laboratorio", lado)
		sitio.limpio = false
		# irse sin haber pisado producción: al volver siguen todos trabajando y sin escena
		var cual: int = aqui
		await montar(0, 0, false)
		await get_tree().create_timer(0.3).timeout
		await montar(cual, 0, false)
		await get_tree().create_timer(0.5).timeout
		var p: Node = peligro_de("personal")
		print("Fuga (%s) · irse y volver: personal %d, limpio %s (esperado: 16 y false)" % [lado,
			p.todos.size(), sitio.limpio])
		if p.todos.size() != 16 or sitio.limpio:
			fallos.append("volver " + lado)
		var gente: int = p.todos.size()
		johnny.invencible = true
		var ducha: Node2D = mapa.hojas.filter(func(h): return h.get_script() == mapa.DUCHA_AIRE)[0]
		var dentro := -1.0 if lado == "abajo" else 1.0
		johnny.position = ducha.position + Vector2(0, -dentro * 70.0)
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(1.0).timeout
		print("Fuga (%s) · antes: limpio %s, cerrada %s, zombis %d, oscuridad %.2f (esperado: false, true, 0, 0.84: la de siempre)" % [lado,
			sitio.limpio, cerrada, get_tree().get_nodes_in_group("zombis").size(), luz.nivel])
		if sitio.limpio or not cerrada or mapa.puertas.any(func(s): return s.abierta):
			fallos.append("antes " + lado)
		Captura.foto("captura-fuga-%s-antes.png" % lado)
		# (20 dic) las puertas de dentro, cerradas hasta que acabe la cinemática, menos la ducha de aire: la del lavado no se abre al arrimarse
		var otras: Array = mapa.hojas.filter(func(h): return h != ducha)
		var lavado: Node2D = otras.filter(func(h): return "esclusa" in [sitio.apt.salas[h.hueco.a].uso, sitio.apt.salas[h.hueco.b].uso])[0]
		var sitio_de_antes: Vector2 = johnny.position
		johnny.position = lavado.caja.get_center() - Vector2(34, 0)
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.6).timeout
		Captura.foto("captura-fuga-%s-puerta-cerrada.png" % lado)
		print("Fuga (%s) · puertas de dentro cerradas: %d de %d, la del lavado se abre %s, la ducha cerrada %s (esperado: todas, false y false)" % [lado,
			otras.filter(func(h): return h.bloqueada).size(), otras.size(), lavado.abriendo, ducha.bloqueada])
		if not lavado.arrimo.has_point(johnny.global_position) or lavado.abriendo or ducha.bloqueada or not otras.all(func(h): return h.bloqueada):
			fallos.append("puertas antes " + lado)
		johnny.position = sitio_de_antes
		johnny.position = ducha.position + Vector2(0, dentro * 44.0)
		var pasos := 0
		var suelta := -1
		while pasos < 260:
			for paso in 6:
				await get_tree().physics_frame
			await RenderingServer.frame_post_draw
			Captura.foto("captura-fuga-%s-%03d.png" % [lado, pasos])
			pasos += 1
			if p.empezada and not johnny.escena and suelta < 0:
				suelta = pasos
			if suelta > 0 and pasos > suelta + 35:
				break
		var durmientes := get_tree().get_nodes_in_group("zombis")
		print("Fuga (%s) · la escena dura %.1f s · durmientes %d (esperado: %d) · despiertos %d · cerrada %s · limpio %s" % [lado, suelta / 10.0,
			durmientes.size(), gente, durmientes.filter(func(z): return not z.dormido).size(), cerrada, sitio.limpio])
		if suelta < 0 or durmientes.size() != gente or not cerrada or sitio.limpio:
			fallos.append("fuga " + lado)
		johnny.position = lavado.caja.get_center() - Vector2(34, 0)
		await get_tree().create_timer(0.6).timeout
		print("Fuga (%s) · después de la escena: la del lavado se abre %s, bloqueadas %d, la salida abierta %s (esperado: true, 0 y false)" % [lado,
			lavado.abriendo, otras.filter(func(h): return h.bloqueada).size(), mapa.puertas.any(func(s): return s.abierta)])
		if not lavado.abriendo or otras.any(func(h): return h.bloqueada) or mapa.puertas.any(func(s): return s.abierta):
			fallos.append("puertas después " + lado)
		for z in durmientes:
			z.recibir_golpe(9999, Vector2(10, 0))
		await get_tree().create_timer(4.0).timeout
		await RenderingServer.frame_post_draw
		get_tree().get_nodes_in_group("neon_torre").map(func(nn): nn.tiempo = 0.0)
		await get_tree().create_timer(0.2).timeout
		Captura.foto("captura-fuga-%s-despues.png" % lado)
		var siguen: bool = get_tree().get_nodes_in_group("neon_torre").all(func(n): return n.alarma or n.alarmas.is_empty())
		print("Fuga (%s) · muertos todos: limpio %s, a oscuras %s, alarmas en marcha %s (esperado: true, false, true)" % [lado, sitio.limpio, p.apagado, siguen])
		if not sitio.limpio or p.apagado or not siguen:
			fallos.append("después " + lado)
		# al volver, las máquinas que reventaron siguen con sus pantallas apagadas y las demás, encendidas (luz_mueble.gd)
		await montar(0, 0, false)
		await get_tree().create_timer(0.3).timeout
		await montar(cual, 0, false)
		await get_tree().create_timer(0.5).timeout
		var luces: Array = mapa.muebles.map(func(m): return m.get_node_or_null("Luz")).filter(func(l): return l != null)
		var apagadas: int = luces.filter(func(l): return not l.visible).size()
		var rotas: int = peligro_de("personal").las_que_revientan().size()
		print("Fuga (%s) · al volver: aparatos con luces %d, apagados %d (esperado: %d)" % [lado, luces.size(), apagadas, rotas])
		if apagadas != rotas or rotas == 0 or luces.size() <= rotas:
			fallos.append("pantallas " + lado)
		# (20 dic) en otro laboratorio, ya vista: sin escena, a oscuras y con los durmientes dormidos en su sitio
		var apuntada := Guardado.cinematica_vista("fuga")
		sitio = await ir_a_departamento("laboratorio", lado, false, true)
		await get_tree().create_timer(1.0).timeout
		p = peligro_de("personal")
		durmientes = get_tree().get_nodes_in_group("zombis")
		Captura.foto("captura-fuga-%s-ya-vista-1.png" % lado)
		print("Fuga (%s) · ya vista: apuntada %s, personal %d, durmientes %d, dormidos %d, cerrada %s, limpio %s, a oscuras %s, bloqueadas %d (esperado: true, 0, %d, %d, true, false, true y 0)" % [
			lado, apuntada, p.todos.size(), durmientes.size(), durmientes.filter(func(z): return z.dormido).size(), cerrada, sitio.limpio, p.apagado,
			mapa.hojas.filter(func(h): return h.bloqueada).size(), gente, gente])
		if not apuntada or not p.todos.is_empty() or durmientes.size() != gente or not durmientes.all(func(z): return z.dormido) or not cerrada \
				or sitio.limpio or not p.apagado or mapa.hojas.any(func(h): return h.bloqueada):
			fallos.append("ya vista " + lado)
		ducha = mapa.hojas.filter(func(h): return h.get_script() == mapa.DUCHA_AIRE)[0]
		johnny.position = ducha.position + Vector2(0, dentro * 60.0)
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.8).timeout
		Captura.foto("captura-fuga-%s-ya-vista-2.png" % lado)
		print("Fuga (%s) · ya vista, en producción: escena %s, despiertos %d (esperado: false y alguno)" % [lado, johnny.escena,
			durmientes.filter(func(z): return is_instance_valid(z) and not z.dormido).size()])
		if johnny.escena or not durmientes.any(func(z): return is_instance_valid(z) and not z.dormido):
			fallos.append("ya vista, producción " + lado)
		for z in durmientes:
			if is_instance_valid(z):
				z.recibir_golpe(9999, Vector2(10, 0))
		await get_tree().create_timer(4.0).timeout
		print("Fuga (%s) · ya vista, muertos todos: limpio %s, cerrada %s, a oscuras %s (esperado: true, false y false)" % [lado, sitio.limpio, cerrada, p.apagado])
		if not sitio.limpio or cerrada or p.apagado:
			fallos.append("ya vista, después " + lado)
	if not fallos.is_empty():
		Captura.fallar("la fuga del laboratorio: %s" % [fallos])
		return
	print("Fuga: TODO BIEN")
	get_tree().quit()


# Con "-- --captura --edificio torre --invernadero" (20 dic): el invernadero, entrando como desde F10 («Viajar»), con la puerta abajo
# (del revés ya no sale). Cuántos enemigos hay en cada estancia; y Johnny en la nave de cultivo. Fotos: captura-invernadero-<lado>-puerta.png (recién
# entrado), -nave.png y -centro.png
func probar_invernadero() -> void:
	for lado in ["abajo"]:   # (desde el 21 dic, nunca del revés: Planta.SOLO_PUERTA_ARRIBA)
		for intento in 60:
			Planta.semilla = 3500 + intento
			await ir_a_sala_de_torre("invernadero")
			if planta.sitios[aqui].get("tienda", "") == "invernadero" and planta.sitios[aqui].apt.entrada.lado == lado:
				break
		Planta.semilla = 0
		var sitio: Dictionary = planta.sitios[aqui]
		johnny.invencible = true
		johnny.modo = "quieto"
		await get_tree().create_timer(0.6).timeout
		var por_sala := {}
		# (22 dic, el dueño) solo durmientes científicos: los que hay y, en 20 hordas de cada planta, los que saldrían
		for num in [1, 2, 3, 4]:
			var n := 0
			for i in 20:
				for z in Planta.horda(sitio, 3, num):
					n += 1
					if z.tipo != "durmiente_cientifico":
						Captura.fallar("invernadero: sale un «%s» (solo científicos)" % z.tipo)
						return
			print("Invernadero: planta %d, %.1f durmientes de media, todos científicos" % [15 - num, n / 20.0])
		var fotografiado := false
		for z in get_tree().get_nodes_in_group("zombis"):
			if z.get_meta("tipo", "") == "durmiente_cientifico" and not fotografiado:
				fotografiado = true
				johnny.position = z.position + Vector2(0, 60)
				johnny.get_node("Camara").reset_smoothing()
				await get_tree().create_timer(0.3).timeout
				Captura.foto("captura-invernadero-cientificos.png")
		for z in get_tree().get_nodes_in_group("zombis"):
			if not Bestiario.de(z) in ["durmiente_cientifico", "planta_madre", ""]:
				Captura.fallar("invernadero: hay un «%s» (solo científicos)" % Bestiario.de(z))
				return
			var uso: String = sitio.apt.salas[mapa.zona_en(z.position)].uso
			por_sala[uso] = por_sala.get(uso, 0) + 1
			z.queue_free()
		print("Invernadero (puerta %s): sitio «%s» (esperado: Invernadero), enemigos %s (esperado: ninguno en trasplantes)" % [lado, sitio.nombre, por_sala])
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.3).timeout
		Captura.foto("captura-invernadero-%s-puerta.png" % lado)
		johnny.position = sitio.apt.salas.filter(func(s): return s.uso == "tienda")[0].centro
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.4).timeout
		Captura.foto("captura-invernadero-%s-nave.png" % lado)
		var nave: Dictionary = sitio.apt.salas.filter(func(s): return s.uso == "tienda")[0]
		johnny.position = Vector2(nave.c0 + nave.ancho / 2.0, nave.f0 + 7.5) * 32.0
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.4).timeout
		Captura.foto("captura-invernadero-%s-centro.png" % lado)
	get_tree().quit()


# Con "-- --captura --edificio torre --dormitorios" o "--quirofano" (25 dic): esa sala de la torre (las que no llevan evento), entrando como
# desde F10 («Viajar»), con la puerta abajo y arriba. Cuántos hay en cada estancia, todos de los suyos (Planta.SOLO_DE). Fotos:
# captura-<tienda>-<lado>-<estancia>.png y, con la cámara alejada, captura-<tienda>-<lado>-entera.png
func probar_sala_normal(tienda: String, estancias: int) -> void:
	Guardado.cambiar(func(g): g.tutoriales = Tutoriales.LISTA.keys())   # (que ninguna ventana pare el juego)
	var args := OS.get_cmdline_user_args()   # (--lado abajo o arriba: solo esa mitad)
	for lado in ([args[args.find("--lado") + 1]] if "--lado" in args else ["abajo"] if tienda in Planta.SOLO_PUERTA_ARRIBA else ["abajo", "arriba"]):
		for intento in 60:
			Planta.semilla = 3500 + intento
			await ir_a_sala_de_torre(tienda)
			if planta.sitios[aqui].get("tienda", "") == tienda and planta.sitios[aqui].apt.entrada.lado == lado:
				break
		Planta.semilla = 0
		var sitio: Dictionary = planta.sitios[aqui]
		if sitio.get("tienda", "") != tienda or sitio.apt.entrada.lado != lado:
			Captura.fallar("no se entra en %s con la puerta %s" % [tienda, lado])
			return
		johnny.invencible = true
		johnny.modo = "quieto"
		planta.cientifico = {}   # (que la página del dosier no se abra encima de las fotos)
		await get_tree().create_timer(0.6).timeout
		var por_sala := {}
		for z in get_tree().get_nodes_in_group("zombis"):
			if not z.get_meta("tipo", "") in Planta.SOLO_DE[tienda]:
				Captura.fallar("%s: hay un «%s» (solo %s)" % [tienda, z.get_meta("tipo", ""), Planta.SOLO_DE[tienda]])
				return
			var uso: String = sitio.apt.salas[mapa.zona_en(z.position)].uso
			por_sala[uso] = por_sala.get(uso, 0) + 1
			z.queue_free()
		print("%s (puerta %s): sitio «%s», %d estancias (esperado: %d), durmientes %s" % [tienda, lado, sitio.nombre,
			sitio.apt.salas.size(), estancias, por_sala])
		if sitio.apt.salas.size() != estancias:
			Captura.fallar("%s: %d estancias en vez de %d" % [tienda, sitio.apt.salas.size(), estancias])
			return
		var camara: Camera2D = johnny.get_node("Camara")
		for s in sitio.apt.salas:
			johnny.position = Vector2(s.c0 + s.ancho / 2.0, s.f0 + s.fondo / 2.0) * 32.0
			camara.reset_smoothing()
			await get_tree().create_timer(0.5).timeout
			Captura.foto("captura-%s-%s-%s.png" % [tienda, lado, s.uso])
		# todo de una vez: sin límites y alejada (dentro solo se ven las estancias por las que ya ha pasado)
		camara.limit_left = -10000
		camara.limit_right = 10000
		camara.limit_top = -10000
		camara.limit_bottom = 10000
		camara.zoom = Vector2(0.55, 0.55)
		johnny.position = Vector2(sitio.apt.cols, sitio.apt.filas) * 16.0
		camara.reset_smoothing()
		await get_tree().create_timer(0.5).timeout
		Captura.foto("captura-%s-%s-entera.png" % [tienda, lado])
		camara.zoom = Vector2.ONE
	get_tree().quit()


# Con "-- --captura --edificio torre --servidores-partida" (31 dic): la Sala de servidores en la partida, sin forzarla. Con el informático
# joven por rescatar, sale en su planta y en ninguna otra; ya rescatado, a sorteo (Planta.sueltas), con la élite electrocutada
# dentro y sin escena. Foto: captura-servidores-suelta.png
func probar_servidores_partida() -> void:
	johnny.invencible = true
	johnny.modo = "quieto"
	var hay := func(p: Dictionary) -> Array: return p.sitios.filter(func(s): return s.get("tienda", "") == "servidores" and s.tipo == "apartamento")
	# quién sale: siempre él, hasta que vive en los trasteros
	for rescatados in [["limpiadora", "recepcionista"], ["limpiadora", "recepcionista", "programador"]]:   # (con las otras dos ya en casa, solo puede tocar él)
		Guardado.cambiar(func(g):
			g.rescatados = rescatados
			g.acompanante = "")
		supervivientes.rescate = {}
		supervivientes.elegir()
		var toca: String = supervivientes.rescate.get("def", {}).get("id", "")
		print("Servidores en la partida: rescatados %s · toca «%s» en la planta %s · suelta %s" % [rescatados, toca, supervivientes.rescate.get("planta", 0), Planta.sueltas])
		if (toca == "programador") != (rescatados.size() == 2) or ("servidores" in Planta.sueltas) != (rescatados.size() == 3):
			Captura.fallar("servidores en la partida: a quién le toca")
			return
	# por rescatar: solo en su planta, una vez y con la tropa (sin durmientes)
	Planta.sueltas = []
	var paginas := 0
	var veces := 0
	for num in [2, 3, 4]:
		supervivientes.poner_rescate(Supervivientes.DATOS.programador, num)
		for i in 7:
			Planta.semilla = 7100 + i * 13
			var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
			var suyas: Array = hay.call(p)
			veces += 1
			paginas += 0 if p.get("cientifico", {}).is_empty() else 1
			if suyas.size() != 1 or not suyas[0].zombis.is_empty() or not suyas[0].get("fuga", false) or p.sitios[p.superviviente.sitio] != suyas[0] \
					or not p.sitios.any(func(s): return s.has("tele")):
				Captura.fallar("servidores en la partida: su sala en la planta %d (semilla %d)" % [num, Planta.semilla])
				return
		Planta.semilla = 7100
		if not hay.call(Planta.generar(num - 1, edificio, jefe_de(num - 1))).is_empty():
			Captura.fallar("servidores en la partida: sale en otra planta")
			return
	print("Servidores en la partida: en su planta %d de %d · con página del dosier %d" % [veces, veces, paginas])
	# en otra planta con aseos no salta su escena; en la suya, sí
	supervivientes.poner_rescate(Supervivientes.DATOS.programador, 3)
	for num in [2, 3]:
		Planta.semilla = 7100
		nueva_planta(num)
		planta.cientifico = {}
		await montar(planta.superviviente.get("sitio", 1), 0, false)
		await get_tree().create_timer(0.4).timeout
		var tropa := get_tree().get_nodes_in_group("elites").size()
		print("Servidores en la partida: planta %d, en «%s», élites %d · escena %s" % [num, planta.sitios[aqui].tienda, tropa, supervivientes.hackeo.es_aqui()])
		if supervivientes.hackeo.es_aqui() != (num == 3) or (num == 3 and tropa != 12):
			Captura.fallar("servidores en la partida: la escena, en la planta que no es")
			return
	# ya rescatado: a sorteo, con los mutados
	supervivientes.rescate = {}
	Planta.tienda_fija = {}
	Planta.rescate_planta = 0
	Planta.sueltas = ["servidores"]
	var con := {}
	var de := {}
	var cuantos := []
	var buena := []
	for num in [1, 2, 3, 4]:
		for i in 12:
			Planta.semilla = 7300 + i * 13
			var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
			de[num] = de.get(num, 0) + 1
			for s in hay.call(p):
				con[num] = con.get(num, 0) + 1
				cuantos.append(s.zombis.size())
				buena = [num, Planta.semilla]
				if s.get("fuga", false) or not s.zombis.all(func(z): return z.tipo == "durmiente_elite"):
					Captura.fallar("servidores en la partida: quién la guarda")
					return
			if not p.sitios.any(func(s): return s.has("tele")):
				Captura.fallar("servidores en la partida: planta %d sin noticias (semilla %d)" % [num, Planta.semilla])
				return
	print("Servidores en la partida, suelta: sale %s de %s · élites %s" % [con, de, cuantos])
	if con.is_empty() or cuantos.min() < 12 or cuantos.max() > 20:
		Captura.fallar("servidores en la partida: a sorteo")
		return
	Planta.semilla = buena[1]
	nueva_planta(buena[0])
	Planta.semilla = 0
	planta.cientifico = {}
	for i in planta.sitios.size():
		if planta.sitios[i].get("tienda", "") == "servidores":
			await montar(i, 0, false)
			break
	await get_tree().create_timer(0.5).timeout
	var nave: Dictionary = planta.sitios[aqui].apt.salas.filter(func(s): return s.uso == "tienda")[0]
	johnny.position = mapa.suelo_cerca(nave.centro + Vector2(0, 150))
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(2.5).timeout
	Captura.foto("captura-servidores-suelta.png")
	var bloqueadas: int = mapa.hojas.filter(func(x): return x.bloqueada).size()
	var habia := get_tree().get_nodes_in_group("zombis").size()
	for z in get_tree().get_nodes_in_group("zombis"):
		z.morir()
	await get_tree().create_timer(1.0).timeout
	print("Servidores en la partida, suelta: %d dentro · puertas bloqueadas %d · limpia %s · en el bestiario %s" % [habia, bloqueadas,
		planta.sitios[aqui].limpio, "durmiente_elite" in Guardado.cargar().bestiario])
	if habia < 12 or bloqueadas > 0 or not planta.sitios[aqui].limpio or not "durmiente_elite" in Guardado.cargar().bestiario:
		Captura.fallar("servidores en la partida: no se limpia")
		return
	print("Servidores en la partida: TODO BIEN")
	get_tree().quit()


# Con "-- --captura --edificio torre --vertedero-partida" (31 dic): la Zona de residuos en la partida. Con la limpiadora de noche por
# rescatar, sale en su planta y en ninguna otra; ya rescatada, a sorteo (Planta.sueltas), con la masa en la nave y sin escena. Siempre
# con noticias y con la página del dosier (genera unas 170 plantas: con --en-su-planta o --suelta, solo esa mitad). Foto: captura-vertedero-suelta.png
func probar_vertedero_partida() -> void:
	johnny.invencible = true
	johnny.modo = "quieto"
	var args := OS.get_cmdline_user_args()
	if (not "--suelta" in args and not await residuos_en_su_planta()) or (not "--en-su-planta" in args and not await residuos_suelta()):
		return
	print("Residuos en la partida: TODO BIEN")
	get_tree().quit()


# Con la limpiadora por rescatar. Devuelve si va bien
func residuos_en_su_planta() -> bool:
	var hay := func(p: Dictionary) -> Array: return p.sitios.filter(func(s): return s.get("tienda", "") == "vertedero" and s.tipo == "apartamento")
	for rescatados in [["programador", "recepcionista"], ["programador", "recepcionista", "limpiadora"]]:
		Guardado.cambiar(func(g):
			g.rescatados = rescatados
			g.acompanante = "")
		supervivientes.rescate = {}
		supervivientes.elegir()
		var toca: String = supervivientes.rescate.get("def", {}).get("id", "")
		print("Residuos en la partida: rescatados %s · toca «%s» · sueltas %s" % [rescatados, toca, Planta.sueltas])
		if (toca == "limpiadora") != (rescatados.size() == 2) or ("vertedero" in Planta.sueltas) != (rescatados.size() == 3):
			Captura.fallar("residuos en la partida: a quién le toca")
			return false
	# por rescatar: solo en su planta, una vez, sin nadie más (la masa la pone su escena)
	for sueltas in [[], ["servidores"]]:
		Planta.sueltas = sueltas
		var veces := 0
		var paginas := 0
		var teles := 0
		for num in [2, 3, 4]:
			supervivientes.poner_rescate(Supervivientes.DATOS.limpiadora, num)
			for i in 12:
				Planta.semilla = 8100 + i * 13
				var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
				var suyas: Array = hay.call(p)
				veces += 1
				paginas += 0 if p.get("cientifico", {}).is_empty() else 1
				teles += 1 if p.sitios.any(func(s): return s.has("tele")) else 0
				if suyas.size() != 1 or not suyas[0].zombis.is_empty() or not suyas[0].get("fuga", false) or p.sitios[p.superviviente.sitio] != suyas[0]:
					Captura.fallar("residuos en la partida: su sala en la planta %d (semilla %d)" % [num, Planta.semilla])
					return false
				if not p.cientifico.is_empty() and p.sitios[p.cientifico.sitio] == suyas[0]:
					var s: Dictionary = suyas[0].apt.salas.filter(func(x): return Rect2(x.c0 * 32, x.f0 * 32, x.ancho * 32, x.fondo * 32).has_point(p.cientifico.pos))[0]
					if s.uso in ["tienda", "utiles"]:
						Captura.fallar("residuos en la partida: la página, en %s" % s.uso)
						return false
			Planta.semilla = 8100
			if not hay.call(Planta.generar(num - 1, edificio, jefe_de(num - 1))).is_empty():
				Captura.fallar("residuos en la partida: sale en otra planta")
				return false
		print("Residuos en la partida, sueltas %s: en su planta %d · con página del dosier %d · con noticias %d" % [sueltas, veces, paginas, teles])
		if paginas != veces or teles != veces:
			Captura.fallar("residuos en la partida: plantas sin página o sin noticias")
			return false
	# entrando en la partida: la masa, en su puerta
	supervivientes.poner_rescate(Supervivientes.DATOS.limpiadora, 3)
	Planta.semilla = 8100
	nueva_planta(3)
	planta.cientifico = {}
	await montar(planta.superviviente.sitio, 0, false)
	await get_tree().create_timer(0.5).timeout
	var masas: Array = get_tree().get_nodes_in_group("zombis")
	print("Residuos en la partida: en «%s», escena %s, masas %d, aporrea %s" % [planta.sitios[aqui].tienda, supervivientes.masa.es_aqui(), masas.size(), masas.size() == 1 and masas[0].aporrea != null])
	if not supervivientes.masa.es_aqui() or masas.size() != 1 or masas[0].aporrea == null:
		Captura.fallar("residuos en la partida: la escena")
		return false
	return true


# Ya rescatada: a sorteo, con la masa. Devuelve si va bien
func residuos_suelta() -> bool:
	var hay := func(p: Dictionary) -> Array: return p.sitios.filter(func(s): return s.get("tienda", "") == "vertedero" and s.tipo == "apartamento")
	supervivientes.rescate = {}
	Planta.tienda_fija = {}
	Planta.rescate_planta = 0
	Planta.sueltas = ["servidores", "vertedero"]
	var con := {}
	var buena := []
	for num in [1, 2, 3, 4]:
		for i in 24:
			Planta.semilla = 8300 + i * 13
			var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
			var salas: Array = p.sitios.filter(func(s): return s.tipo == "apartamento" and s.get("tienda", "") != "").map(func(s): return s.tienda)
			for s in hay.call(p):
				con[num] = con.get(num, 0) + 1
				buena = [num, Planta.semilla]
				if s.get("fuga", false) or s.zombis.size() != 1 or s.zombis[0].tipo != "masa":
					Captura.fallar("residuos en la partida: quién la guarda")
					return false
			if not p.sitios.any(func(s): return s.has("tele")):
				Captura.fallar("residuos en la partida: planta %d sin noticias, %s (semilla %d)" % [num, salas, Planta.semilla])
				return false
	print("Residuos en la partida, suelta: sale %s, de 24 en cada una" % [con])
	if con.size() != 4:
		Captura.fallar("residuos en la partida: a sorteo")
		return false
	Planta.semilla = buena[1]
	nueva_planta(buena[0])
	Planta.semilla = 0
	planta.cientifico = {}
	for i in planta.sitios.size():
		if planta.sitios[i].get("tienda", "") == "vertedero":
			await montar(i, 0, false)
			break
	await get_tree().create_timer(0.5).timeout
	var nave: Dictionary = planta.sitios[aqui].apt.salas.filter(func(s): return s.uso == "tienda")[0]
	johnny.position = mapa.suelo_cerca(nave.centro + Vector2(-240, 60))
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(1.5).timeout
	Captura.foto("captura-vertedero-suelta.png")
	var masas: Array = get_tree().get_nodes_in_group("zombis")
	var sigue: bool = masas.size() == 1 and masas[0].aporrea == null and masas[0].estado != "dormido"
	var cerrada_ya := cerrada
	var muertas := 0
	for paso in 400:
		for z in get_tree().get_nodes_in_group("zombis"):
			if not z.inmune() and z.estado != "muerto":
				muertas += 1 if z.nivel == 3 else 0
				z.morir()
		if planta.sitios[aqui].limpio:
			break
		await get_tree().physics_frame
	print("Residuos en la partida, suelta: va a por él %s · salida cerrada %s · muertas %d · limpia %s · en el bestiario %s" % [sigue, cerrada_ya, muertas,
		planta.sitios[aqui].limpio, "masa" in Guardado.cargar().bestiario])
	if not sigue or not cerrada_ya or muertas != 8 or not planta.sitios[aqui].limpio or not "masa" in Guardado.cargar().bestiario:
		Captura.fallar("residuos en la partida: la masa suelta")
		return false
	return true


# Con "-- --captura --edificio torre --vertedero" (31 dic): el rescate de la limpiadora de noche (masa_residuos.gd), entrando como desde
# F9. La masa aporrea la puerta, pega, sigue a Johnny por las puertas y se divide (1, 2, 4 y 8); al acabar con todas se une, y su lejía.
# Fotos: captura-vertedero-<lado>-<momento>.png
func probar_vertedero() -> void:
	Guardado.cambiar(func(g): g.tutoriales = Tutoriales.LISTA.keys())
	var args := OS.get_cmdline_user_args()
	for lado in ([args[args.find("--lado") + 1]] if "--lado" in args else ["abajo", "arriba"]):
		for intento in 60:
			Planta.semilla = 3500 + intento
			await ir_a_sala_de_torre("vertedero")
			if planta.sitios[aqui].apt.entrada.lado == lado:
				break
		Planta.semilla = 0
		var sitio: Dictionary = planta.sitios[aqui]
		planta.cientifico = {}
		johnny.modo = "quieto"
		johnny.invencible = true
		var m: MasaResiduos = supervivientes.masa
		var camara: Camera2D = johnny.get_node("Camara")
		var masas := func() -> Array: return get_tree().get_nodes_in_group("zombis").filter(func(z): return z is ZombiMasa and z.estado != "muerto")
		var salas := {}
		for s in sitio.apt.salas:
			salas[s.uso] = s
		var centro := func(uso: String) -> Vector2: return Vector2(salas[uso].c0 + salas[uso].ancho / 2.0, salas[uso].f0 + salas[uso].fondo / 2.0) * 32.0
		# aporreando la puerta, sin hacer caso de Johnny
		await get_tree().create_timer(1.0).timeout
		var tiembla := 0
		for i in 90:
			await get_tree().physics_frame
			tiembla += 1 if supervivientes.puerta.golpes > 0.0 else 0
		var masa: ZombiMasa = masas.call()[0]
		var bien: bool = salas.size() == 5 and masas.call().size() == 1 and masa.aporrea != null and tiembla > 0 and cerrada and not sitio.limpio \
			and supervivientes.encerrado() and mapa.zona_en(supervivientes.npc.position) == salas.utiles.id
		print("Vertedero (puerta %s): masas %d · aporrea %s · la puerta tiembla %s · salida cerrada %s · ella encerrada %s" % [lado, masas.call().size(),
			masa.aporrea != null, tiembla > 0, cerrada, supervivientes.encerrado()])
		var delante := signf(centro.call("tienda").x - masa.position.x)
		johnny.position = mapa.suelo_cerca(masa.position + Vector2(delante * 300.0, 20))
		camara.reset_smoothing()
		await get_tree().create_timer(0.7).timeout
		Captura.foto("captura-vertedero-%s-puerta.png" % lado)
		bien = bien and masa.aporrea != null and m.vista
		# se arrima: va a por él y le pega
		johnny.position = mapa.suelo_cerca(masa.position + Vector2(delante * 135.0, 10))
		var golpe := false
		for i in 300:
			await get_tree().physics_frame
			if masa.estado == "latigo" and not golpe:
				golpe = true
				await get_tree().create_timer(0.1).timeout
				Captura.foto("captura-vertedero-%s-latigo.png" % lado)
				break
		johnny.invencible = false
		johnny.vida = 100
		for i in 360:
			await get_tree().physics_frame
			if johnny.vida < 100:
				break
		var quita: int = 100 - int(johnny.vida)
		johnny.invencible = true
		johnny.vida = 100
		bien = bien and masa.aporrea == null and golpe and quita > 0
		print("Vertedero (puerta %s): deja la puerta %s · da un lengüetazo %s · le quita %d" % [lado, masa.aporrea == null, golpe, quita])
		# por la puerta, detrás de él hasta la recogida
		johnny.position = centro.call("recogida")
		var tarda := 0.0
		var foto_puerta := false
		while tarda < 25.0 and mapa.zona_en(masa.position) != salas.recogida.id:
			await get_tree().physics_frame
			if not foto_puerta and masa.lados.x + masa.lados.y < 1.1:
				foto_puerta = true
				Captura.foto("captura-vertedero-%s-pasa.png" % lado)
			tarda += get_physics_process_delta_time()
		print("Vertedero (puerta %s): pasa por la puerta en %.1f s" % [lado, tarda])
		bien = bien and tarda < 25.0
		await get_tree().create_timer(0.5).timeout
		# se divide al perder un cuarto, ni antes ni dos veces de golpe
		johnny.position = centro.call("tienda")
		masa.position = mapa.suelo_cerca(johnny.position + Vector2(0, -150))
		var grande: Node2D = meter_zombi("gigante", johnny.position + Vector2(-230, 0))   # (para comparar)
		grande.set_physics_process(false)
		await get_tree().create_timer(0.3).timeout
		Captura.foto("captura-vertedero-%s-tallas.png" % lado)
		await get_tree().process_frame
		grande.remove_from_group("zombis")
		grande.queue_free()
		camara.reset_smoothing()
		masa.recibir_golpe(99, Vector2.ZERO)
		await get_tree().create_timer(0.1).timeout
		var una: int = masas.call().size() if masa.estado != "partir" else -1
		masa.recibir_golpe(1, Vector2.ZERO)
		masa.recibir_golpe(5000, Vector2.ZERO)   # (dividiéndose: no le entra)
		await get_tree().create_timer(0.32).timeout
		Captura.foto("captura-vertedero-%s-parte.png" % lado)
		await get_tree().create_timer(0.33).timeout
		var pasos := [una, masas.call().size()]
		var antes: int = muertos
		for vuelta in 2:
			await get_tree().create_timer(0.6).timeout
			Captura.foto("captura-vertedero-%s-son-%d.png" % [lado, masas.call().size()])
			for z in masas.call():
				z.recibir_golpe(5000, Vector2(0, 60))
			await get_tree().create_timer(0.7).timeout
			pasos.append(masas.call().size())
		await get_tree().create_timer(0.6).timeout
		Captura.foto("captura-vertedero-%s-son-8.png" % lado)
		var muertos_antes: int = muertos - antes
		var ritmos: Array = ZombiMasa.TAMANOS.map(func(x): return x.velocidad)
		for z in masas.call():
			z.recibir_golpe(5000, Vector2(0, 60))
		await get_tree().create_timer(1.2).timeout
		bien = bien and pasos == [1, 2, 4, 8] and muertos_antes == 0 and muertos - antes == 8 and sitio.limpio and not cerrada and not supervivientes.encerrado()
		print("Vertedero (puerta %s): se divide %s · velocidades %s · muertas %d · limpia %s · su puerta abierta %s" % [lado, pasos, ritmos, muertos - antes,
			sitio.limpio, not supervivientes.encerrado()])
		if not bien:
			Captura.fallar("vertedero (puerta %s)" % lado)
			return
		johnny.position = supervivientes.npc.position + Vector2(30, 0)
		camara.reset_smoothing()
		await get_tree().create_timer(0.6).timeout
		Captura.foto("captura-vertedero-%s-ella.png" % lado)
		# su lejía: a tres de cinco, un 50 % más de daño, y ninguna más hasta un rato después de que caiga el último
		var ella: Array = supervivientes.equipo.filter(func(a): return a.def.id == "limpiadora")
		if ella.is_empty():
			Captura.fallar("vertedero: no se une")
			return
		var a: Aliado = ella[0]
		johnny.position = centro.call("tienda")
		a.position = johnny.position + Vector2(-30, 10)
		camara.reset_smoothing()
		var cinco := []
		for i in 5:
			var z: Node2D = meter_zombi("durmiente_sujeto", johnny.position + Vector2(-140 + i * 70, 130))
			z.vida_max = 500
			z.vida = 500
			z.velocidad = 0.0
			cinco.append(z)
		a.hab_t = 0.0
		await get_tree().create_timer(0.45).timeout
		Captura.foto("captura-vertedero-%s-lejia-vuela.png" % lado)
		await get_tree().create_timer(1.0).timeout
		Captura.foto("captura-vertedero-%s-lejia.png" % lado)
		var con: Array = cinco.filter(func(z): return z.lejia)
		var sin: Array = cinco.filter(func(z): return not z.lejia)
		var quitan := []
		for z in [con[0], sin[0]] if con.size() > 0 and sin.size() > 0 else []:
			var v: int = z.vida
			z.recibir_golpe(20, Vector2.ZERO)
			quitan.append(v - z.vida)
		for z in con.slice(0, 2):
			z.morir()
		a.hab_t = 0.0
		await get_tree().create_timer(1.0).timeout
		var con_uno: int = cinco.filter(func(z): return is_instance_valid(z) and z.lejia).size()
		if con.size() > 2:
			con[2].morir()
		await get_tree().create_timer(1.0).timeout
		var falta: float = a.hab_t
		a.hab_t = 0.05
		await get_tree().create_timer(1.5).timeout
		var otra: int = sin.filter(func(z): return is_instance_valid(z) and z.lejia).size()
		print("Vertedero (puerta %s), lejía: empapados %d de 5 · un golpe de 20 quita %s · con uno vivo no tira más %s · faltan %.1f s · luego, a los otros %d" % [lado,
			con.size(), quitan, con_uno == con.size(), falta, otra])
		if con.size() != 3 or quitan != [30, 20] or con_uno != 3 or falta < 9.0 or otra != 2:
			Captura.fallar("vertedero: la lejía")
			return
		for x in get_tree().get_nodes_in_group("zombis") + supervivientes.equipo:
			x.queue_free()
		supervivientes.equipo = []
	print("Vertedero: TODO BIEN")
	get_tree().quit()


# Con "-- --captura --edificio torre --servidores" (31 dic): el rescate del informático joven (hackeo.gd), entrando como desde F9, con
# la puerta abajo (con toda la charla) y arriba (ya vista: derecho al gas). Fotos: captura-servidores-<lado>-<momento>.png
func probar_servidores() -> void:
	Guardado.cambiar(func(g):
		g.cinematicas = []
		g.tutoriales = Tutoriales.LISTA.keys())
	var args := OS.get_cmdline_user_args()   # (--lado abajo o arriba: solo esa mitad)
	for lado in ([args[args.find("--lado") + 1]] if "--lado" in args else ["abajo", "arriba"]):
		for intento in 60:
			Planta.semilla = 3500 + intento
			await ir_a_sala_de_torre("servidores")
			if planta.sitios[aqui].apt.entrada.lado == lado:
				break
		Planta.semilla = 0
		var sitio: Dictionary = planta.sitios[aqui]
		planta.cientifico = {}   # (sin la página del dosier, que se abriría)
		johnny.invencible = true
		johnny.modo = "quieto"
		var h: Hackeo = supervivientes.hackeo
		var camara: Camera2D = johnny.get_node("Camara")
		var de_nave: Array = mapa.hojas.filter(func(x): return h.nave.id in [x.hueco.a, x.hueco.b])
		await get_tree().create_timer(1.2).timeout
		var bien: bool = sitio.apt.salas.size() == 5 and h.elites.size() == 12 and cerrada and not sitio.limpio \
			and de_nave.size() >= 2 and de_nave.all(func(x): return x.bloqueada) and supervivientes.encerrado()
		print("Servidores (puerta %s): élites %d · salida cerrada %s · puertas de la nave bloqueadas %d · él encerrado %s" % [lado, h.elites.size(),
			cerrada, de_nave.filter(func(x): return x.bloqueada).size(), supervivientes.encerrado()])
		# por debajo del arco se pasa, y contra su columna se choca
		var arcos: Array = get_tree().get_nodes_in_group("muebles").filter(func(m): return "serarco" in m.get_node("Sprite").texture.resource_path)
		var bajo: Vector2 = (arcos[0].global_position + arcos[1].global_position) / 2.0 + Vector2(0, 50)
		var pasa: bool = not johnny.test_move(Transform2D(0.0, bajo), Vector2(0, -90))
		var choca: bool = johnny.test_move(Transform2D(0.0, arcos[0].global_position + Vector2(0, 50)), Vector2(0, -90))
		bien = bien and pasa and choca
		print("Servidores (puerta %s): por el arco se pasa %s · su columna choca %s" % [lado, pasa, choca])
		johnny.position = supervivientes.npc.position + Vector2(90, 60)
		camara.reset_smoothing()
		await get_tree().create_timer(0.5).timeout
		Captura.foto("captura-servidores-%s-informatico.png" % lado)
		johnny.position = h.comunicador.position + Vector2(0, 30)
		camara.reset_smoothing()
		await get_tree().create_timer(0.4).timeout
		bien = bien and johnny.ante_mueble == h.comunicador.zona
		Captura.foto("captura-servidores-%s-comunicador.png" % lado)
		h.comunicador.zona.usar.emit()
		var fotos := {"habla": 1.2, "nave": 11.2} if lado == "abajo" else {}
		var t := 0.0
		while h.en_escena and t < 60.0:
			await get_tree().create_timer(0.1).timeout
			t += 0.1
			for f in fotos.keys():
				if t >= fotos[f]:
					fotos.erase(f)
					Captura.foto("captura-servidores-%s-%s.png" % [lado, f])
			if is_instance_valid(h.humo) and h.humo.t > 1.6 and not fotos.has("x"):
				fotos["x"] = INF
				Captura.foto("captura-servidores-%s-gas.png" % lado)
			if fotos.has("x") and not fotos.has("y") and get_tree().get_nodes_in_group("zombis").filter(func(z): return z.get_meta("tipo", "") == Hackeo.MUTA_EN).size() >= 4:
				fotos["y"] = INF
				Captura.foto("captura-servidores-%s-electrocuta.png" % lado)
		var mutados := get_tree().get_nodes_in_group("zombis")
		bien = bien and mutados.size() == 12 and mutados.all(func(z): return z.get_meta("tipo", "") == Hackeo.MUTA_EN) \
			and not johnny.escena and de_nave.all(func(x): return not x.bloqueada) and not sitio.limpio
		print("Servidores (puerta %s): escena de %.0f s · mutados %d · puertas bloqueadas %d · Johnny suelto %s" % [lado, t, mutados.size(),
			de_nave.filter(func(x): return x.bloqueada).size(), not johnny.escena])
		johnny.position = h.centro_nave() + Vector2(0, 140)
		camara.reset_smoothing()
		await get_tree().create_timer(1.5).timeout
		Captura.foto("captura-servidores-%s-pelea.png" % lado)
		# sus descargas: rebotan dos veces, se apagan y nunca hay más de A_LA_VEZ
		var vistas := {}
		var tope := 0
		var foto_d := 0
		for i in 3:   # (tres que no van hacia Johnny, que está quieto y se las lleva todas: estas tienen que rebotar)
			var suelta := DescargaRebota.new()
			suelta.position = johnny.position + Vector2(0, -60)
			suelta.velocidad = Vector2.from_angle(-PI / 2.0 + (i - 1) * 0.7) * DescargaRebota.VELOCIDAD
			suelta.set_meta("suelta", true)
			mapa.cosas.add_child(suelta)
		for paso in 480:   # 8 s
			await get_tree().physics_frame
			tope = maxi(tope, get_tree().get_nodes_in_group("descargas").filter(func(d): return not d.has_meta("suelta")).size())
			for d in get_tree().get_nodes_in_group("descargas"):
				if d is DescargaRebota:
					vistas[d.get_instance_id()] = maxi(vistas.get(d.get_instance_id(), 0), d.rebotes)
			if foto_d < 6 and paso % 25 == 0 and tope >= 2:
				Captura.foto("captura-servidores-%s-descarga-%d.png" % [lado, foto_d])
				foto_d += 1
		var mas: int = vistas.values().max() if not vistas.is_empty() else 0
		print("Servidores (puerta %s): descargas %d · rebotes como mucho %d · a la vez como mucho %d" % [lado, vistas.size(), mas, tope])
		bien = bien and vistas.size() >= 4 and mas == DescargaRebota.REBOTES and tope <= 4
		for z in get_tree().get_nodes_in_group("zombis"):
			z.queue_free()
		await get_tree().create_timer(1.2).timeout
		bien = bien and sitio.limpio and not cerrada and not supervivientes.encerrado() and supervivientes.npc != null
		if supervivientes.npc == null:
			Captura.fallar("servidores: no está el informático")
			return
		johnny.position = supervivientes.npc.position + Vector2(30, 0)
		camara.reset_smoothing()
		await get_tree().create_timer(0.5).timeout
		bien = bien and supervivientes.equipo.any(func(a): return a.def.id == "programador")
		print("Servidores (puerta %s): limpia %s · salida abierta %s · se une %s" % [lado, sitio.limpio, not cerrada,
			supervivientes.equipo.map(func(a): return a.def.id)])
		if not bien:
			Captura.fallar("servidores (puerta %s)" % lado)
			return
		if lado == "abajo":
			# su cartel, en su puerta del pasillo (la de la pared de arriba)
			var sala: int = aqui
			await montar(0, 0, false)
			for p in mapa.puertas:
				var salida: Dictionary = planta.sitios[0].salidas[p.indice]
				if salida.get("a", 0) == sala:
					johnny.position = p.position + Vector2(40, 70)
					camara = johnny.get_node("Camara")
					camara.reset_smoothing()
					await get_tree().create_timer(0.5).timeout
					print("Servidores: en el pasillo, puerta %s con el cartel de «%s»" % [salida.dir, salida.get("neon", "")])
					if salida.get("neon", "") != "servidores" or not p.CARTELES_SALA.has("servidores"):
						Captura.fallar("servidores: la puerta del pasillo, sin su cartel")
						return
					Captura.foto("captura-servidores-cartel.png")
			await montar(sala, 0, false)
			camara = johnny.get_node("Camara")
			# su dron: atrae a los de alrededor, que lo rompen, y tarda en sacar otro
			johnny.position = h.centro_nave() + Vector2(-60, 160)
			var el: Node2D = supervivientes.equipo.back()
			el.position = johnny.position + Vector2(-40, 0)
			camara.reset_smoothing()
			var van := []
			for tipo in ["durmiente_sujeto", "normal", "unas", "tentaculos", "venenoso"]:
				van.append(meter_zombi(tipo, johnny.position + Vector2(230, -80 + 40 * van.size())))
			el.hab_t = 0.0
			await get_tree().create_timer(0.6).timeout
			var hay: bool = is_instance_valid(el.dron)
			var a_por_el: int = van.filter(func(z): return is_instance_valid(z) and z.objetivo() == el.dron).size() if hay else 0
			await get_tree().create_timer(0.9).timeout
			Captura.foto("captura-servidores-dron.png")
			var dura := 1.5
			var roto := false
			while is_instance_valid(el.dron) and dura < 12.0:
				if not roto and el.dron.vivo and el.dron.roto():   # (a media vida, el dibujo roto)
					roto = true
					await get_tree().process_frame
					await RenderingServer.frame_post_draw
					Captura.foto("captura-servidores-dron-roto.png")
				await get_tree().create_timer(0.1).timeout
				dura += 0.1
			print("Servidores: dron %s · van a por él %d de 5 · dura %.1f s · para el siguiente %.1f s" % [hay, a_por_el, dura, el.hab_t])
			if not hay or not roto or a_por_el < 5 or dura > 8.6 or el.hab_t < 15.0:
				Captura.fallar("servidores: el dron")
				return
		for a in supervivientes.equipo:
			a.queue_free()
		supervivientes.equipo = []
	get_tree().quit()


# Con "-- --captura --edificio torre --morgue" (22 dic): la morgue, entrando como desde F10 («Viajar»), con la puerta abajo y arriba.
# Cuántos hay en cada estancia, todos sujetos de pruebas (Planta.SOLO_DE). Fotos: captura-morgue-<lado>-<estancia>.png y, con la
# cámara alejada, captura-morgue-<lado>-entera.png
func probar_morgue() -> void:
	for lado in ["abajo", "arriba"]:
		for intento in 60:
			Planta.semilla = 3500 + intento
			await ir_a_sala_de_torre("morgue")
			if planta.sitios[aqui].get("tienda", "") == "morgue" and planta.sitios[aqui].apt.entrada.lado == lado:
				break
		Planta.semilla = 0
		var sitio: Dictionary = planta.sitios[aqui]
		if sitio.get("tienda", "") != "morgue":
			Captura.fallar("no se entra en la morgue")
			return
		johnny.invencible = true
		johnny.modo = "quieto"
		await get_tree().create_timer(0.6).timeout
		var por_sala := {}
		for z in get_tree().get_nodes_in_group("zombis"):
			if not z.get_meta("tipo", "") in ["durmiente_secretaria", "durmiente_forense"]:
				Captura.fallar("morgue: hay un «%s» (solo secretarias y forenses)" % z.get_meta("tipo", ""))
				return
			var uso: String = sitio.apt.salas[mapa.zona_en(z.position)].uso
			por_sala[uso] = por_sala.get(uso, 0) + 1
			z.queue_free()
		print("Morgue (puerta %s): sitio «%s» (esperado: Morgue), durmientes %s (en la recepción, solo lejos de la puerta)" % [lado, sitio.nombre, por_sala])
		if "--morgue-evento" in OS.get_cmdline_user_args():
			if not await probar_evento_morgue(sitio, lado):
				return
			continue
		peligro_de("morgue").datos.hecho = true   # (sin el evento, que tiene su prueba)
		sitio.pendiente = false
		var camara: Camera2D = johnny.get_node("Camara")
		for s in sitio.apt.salas:
			johnny.position = Vector2(s.c0 + s.ancho / 2.0, s.f0 + s.fondo / 2.0) * 32.0
			camara.reset_smoothing()
			await get_tree().create_timer(0.5).timeout
			Captura.foto("captura-morgue-%s-%s.png" % [lado, s.uso])
		await probar_fogones_suelo(sitio, camara, lado)
		# todo de una vez: sin límites y alejada (dentro solo se ven las estancias por las que ya ha pasado)
		camara.limit_left = -10000
		camara.limit_right = 10000
		camara.limit_top = -10000
		camara.limit_bottom = 10000
		camara.zoom = Vector2(0.55, 0.55)
		johnny.position = Vector2(sitio.apt.cols, sitio.apt.filas) * 16.0
		camara.reset_smoothing()
		await get_tree().create_timer(0.5).timeout
		Captura.foto("captura-morgue-%s-entera.png" % lado)
		camara.zoom = Vector2.ONE
	get_tree().quit()


# El evento de la morgue (peligros/morgue.gd), con la sala recién vaciada: la puerta sigue cerrada; al probarla, sus dos frases; al entrar en
# el depósito, los doce nomuertos; matarlos (también con el molotov) no sirve: se levantan, y salen las dos pistas; el suelo del incinerador
# acaba con ellos, de pie o tendidos; y al quemar al último, la sala se da por limpia y se abre
func probar_evento_morgue(sitio: Dictionary, lado: String) -> bool:
	var m: Node = peligro_de("morgue")
	var camara: Camera2D = johnny.get_node("Camara")
	var mal := []
	var ver := func(que: String, bien: bool) -> void:
		print("Morgue (puerta %s) · %s: %s" % [lado, que, "BIEN" if bien else "MAL"])
		if not bien:
			mal.append(que)
	johnny.position = mapa.suelo_cerca(johnny.position)
	await get_tree().create_timer(0.5).timeout
	ver.call("vacía, la puerta sigue cerrada", cerrada and not sitio.limpio and m.fase == "investigar")
	cruzar(0)
	await get_tree().create_timer(0.4).timeout
	Captura.foto("captura-morgue-evento-%s-1-puerta.png" % lado)
	await get_tree().create_timer(2.0).timeout
	Captura.foto("captura-morgue-evento-%s-2-algo.png" % lado)
	ver.call("ha probado la puerta", m.extranado and cerrada)
	var s: Dictionary = sitio.apt.salas.filter(func(x): return x.uso == "tienda")[0]
	johnny.position = mapa.suelo_cerca(Vector2(s.c0 + s.ancho / 2.0, s.f0 + s.fondo - 4.0) * 32.0)
	camara.reset_smoothing()
	await get_tree().create_timer(0.75).timeout
	Captura.foto("captura-morgue-evento-%s-3-salen.png" % lado)
	await get_tree().create_timer(3.4).timeout
	Captura.foto("captura-morgue-evento-%s-4-pelea.png" % lado)
	var zs: Array = get_tree().get_nodes_in_group("nomuertos")
	ver.call("salen doce y quedan de pie (%d, %d)" % [zs.size(), zs.filter(func(z): return z.is_in_group("zombis")).size()],
		zs.size() == 12 and zs.all(func(z): return z.is_in_group("zombis") and mapa.zona_en(z.position) >= 0))
	# matarlos no sirve
	var dinero := dolares
	zs[0].prender(5.0)
	for i in 5:
		zs[i].herir(99999.0)
	await get_tree().create_timer(1.6).timeout
	Captura.foto("captura-morgue-evento-%s-5-tendidos.png" % lado)
	ver.call("tendidos cinco, sin premio", zs.slice(0, 5).all(func(z): return z.estado == "muerto" and not z.is_in_group("zombis")) and dolares == dinero and not sitio.limpio)
	await get_tree().create_timer(4.6).timeout
	Captura.foto("captura-morgue-evento-%s-6-pista.png" % lado)
	ver.call("se levantan con toda la vida (%d) y sale la primera pista" % m.levantados,
		m.levantados == 5 and m.pistas == 1 and zs.slice(0, 5).all(func(z): return z.is_in_group("zombis") and z.vida == z.vida_max and z.arder_t <= 0.0))
	for i in [6, 7]:
		zs[i].herir(99999.0)
	await get_tree().create_timer(6.4).timeout
	Captura.foto("captura-morgue-evento-%s-7-pista.png" % lado)
	ver.call("la segunda pista", m.pistas == 2)
	# al incinerador: seis de pie y seis tendidos, y el suelo de verdad
	var inc: Dictionary = sitio.apt.salas.filter(func(x): return x.uso == "incinerador")[0]
	var o := Vector2(inc.c0, inc.f0) * 32.0
	var fogones: Node = peligro_de("fogones_suelo")
	johnny.position = o + Vector2(32 * 7.5, 32 * 5.7)
	camara.reset_smoothing()
	for i in 12:
		zs[i].position = o + Vector2(32 * (2.5 + 1.2 * (i % 10)), 32 * (6.3 if i < 6 else 6.9))
		zs[i].zona = inc.id
	await get_tree().physics_frame
	for i in 6:
		zs[i].herir(99999.0)
	fogones.espera = 0.2
	await get_tree().create_timer(1.75).timeout
	Captura.foto("captura-morgue-evento-%s-8-fuego.png" % lado)
	for i in 14:   # (los que se escapen del primer fuego caen en los siguientes)
		if sitio.limpio:
			break
		for z in zs:
			if is_instance_valid(z) and not z.rematado and mapa.zona_en(z.position) != inc.id:
				z.position = o + Vector2(32 * 7.5, 32 * 6.5)
		fogones.espera = minf(fogones.espera, 0.2)
		await get_tree().create_timer(1.5).timeout
	ver.call("quemados los doce (%d): limpia y abierta" % m.quemados, m.quemados == 12 and sitio.limpio and not cerrada)
	Captura.foto("captura-morgue-evento-%s-9-fin.png" % lado)
	if not mal.is_empty():
		Captura.fallar("evento de la morgue: %s" % [mal])
	return mal.is_empty()


# El suelo del incinerador de la morgue (peligros/fogones_suelo.gd): Johnny quieto dentro y tres sujetos, uno en un cuadro de cada tanda y
# otro en la sala de al lado y otro en la franja de los muebles: a los dos primeros y a Johnny les quema, y a los otros no; y sin Johnny dentro no se enciende
func probar_fogones_suelo(sitio: Dictionary, camara: Camera2D, lado: String) -> void:
	var s: Dictionary = sitio.apt.salas.filter(func(x): return x.uso == "incinerador")[0]
	var o := Vector2(s.c0, s.f0) * 32.0
	johnny.position = o + Vector2(32 * 7.5, 32 * 5.7)
	johnny.invencible = false
	johnny.invulnerable = 0.0
	camara.reset_smoothing()
	var fogones: Node = peligro_de("fogones_suelo")
	print("Morgue: limpia al vaciarla %s (y el suelo, apagado)" % sitio.get("limpio", false))
	sitio.limpio = false   # (la prueba la ha vaciado antes: con la sala limpia, el suelo no quema)
	fogones.espera = 0.3
	var vida: float = johnny.vida
	var zs := []
	for p in [Vector2(4.5, 6.5), Vector2(7.5, 6.5), Vector2(-5.0, 6.5), Vector2(5.0, 1.2)]:
		var z: Node = meter_zombi("durmiente_sujeto", o + p * 32.0)
		z.set_physics_process(false)   # (quietos)
		zs.append(z)
	await get_tree().physics_frame
	var antes := zs.map(func(z): return z.vida)
	await get_tree().create_timer(1.2).timeout
	Captura.foto("captura-morgue-%s-fogones-aviso.png" % lado)
	for i in 2:
		await get_tree().create_timer(0.45 if i == 0 else 1.75).timeout
		Captura.foto("captura-morgue-%s-fogones-%s.png" % [lado, i + 1])
	await get_tree().create_timer(0.7).timeout
	var quita := []
	for i in 4:
		quita.append(antes[i] - zs[i].vida if is_instance_valid(zs[i]) else antes[i])
	print("Morgue (puerta %s): el suelo del incinerador quita %s a Johnny y %s a los sujetos (los dos de dentro, el de la sala de al lado y el de la franja de los muebles)" % [lado, vida - johnny.vida, quita])
	if vida <= johnny.vida or quita[0] < 12 or quita[1] < 12 or quita[2] != 0 or quita[3] != 0:
		Captura.fallar("morgue: el suelo del incinerador no quema como debe")
	for z in zs:
		if is_instance_valid(z):
			z.queue_free()
	johnny.invencible = true
	johnny.position = o + Vector2(-32 * 6, 32 * 7.5)
	fogones.espera = 0.3
	await get_tree().create_timer(0.8).timeout
	if fogones.espera < 0.3 or fogones.espera > 0.3:
		Captura.fallar("morgue: el suelo del incinerador se enciende sin Johnny dentro")


# Con "-- --captura --edificio torre --planta-madre" (21 dic): la planta madre del invernadero (peligros/planta_madre.gd), en la pared de
# arriba de la nave, sin enemigos y con Johnny delante, y cómo se marchita: un estado por cada válvula cerrada, hasta muerta. Y que el
# invernadero nunca sale del revés (Planta.SOLO_PUERTA_ARRIBA): con 30 semillas, siempre con la entrada abajo. Y su pelea
# (probar_planta_madre_pelea). Fotos: captura-planta-madre.png, captura-planta-madre-estado<N>.png y las de la pelea
func probar_planta_madre() -> void:
	var lados := {}
	var valvulas := {}
	for intento in 30:
		Planta.semilla = 3500 + intento
		await ir_a_sala_de_torre("invernadero")
		var lado: String = planta.sitios[aqui].apt.entrada.lado
		lados[lado] = lados.get(lado, 0) + 1
		var n_valvulas: int = peligro_de("planta_madre").valvulas.size()
		valvulas[n_valvulas] = valvulas.get(n_valvulas, 0) + 1
	Planta.semilla = 0
	print("Planta madre: el invernadero, con la entrada %s (esperado: siempre abajo)" % [lados])
	print("Planta madre: cuántas válvulas de riego salen, %s (esperado: siempre 3)" % [valvulas])
	johnny.invencible = true
	johnny.modo = "quieto"
	for z in get_tree().get_nodes_in_group("zombis"):
		if z.get_meta("tipo", "") != "planta_madre":   # (ella misma está en el grupo, para que le den las balas)
			z.queue_free()
	var p: Node = peligro_de("planta_madre")
	if p == null:
		Captura.fallar("no hay planta madre en el invernadero")
		return
	johnny.position = Vector2((p.nave.c0 + p.nave.ancho / 2.0) * 32.0 + 90.0, (p.nave.f0 + 6.5) * 32.0)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.5).timeout
	Captura.foto("captura-planta-madre.png")
	var antes: int = p.dibujo.frame
	await get_tree().create_timer(0.35).timeout
	print("Planta madre: el latido de las raíces, del fotograma %d al %d (esperado: distintos)" % [antes, p.dibujo.frame])
	for e in range(1, 5):
		p.poner_estado(e)
		await get_tree().create_timer(0.1).timeout
		Captura.foto("captura-planta-madre-estado%d.png" % e)
	p.poner_estado(0)
	await probar_planta_madre_pelea(p)
	get_tree().quit()


# (21 dic) La pelea de la planta madre: las balas le quitan, el fuego el doble, al 75 % se vuelve inmune (barra gris) y Johnny grita;
# al cerrar la válvula se marchita un estado; escupe ácido con Johnny en la nave (y no fuera); con las tres cerradas, muere. Fotos:
# captura-planta-madre-golpes.png, -inmune.png, -inmune2.png, -acido.png y -muerta.png
func probar_planta_madre_pelea(p: Node) -> void:
	var b: Node = p.blanco
	var en_zombis: bool = b.is_in_group("zombis")
	print("Planta madre: vida %d de %d, en el grupo zombis: %s (esperado: 360 de 360, true)" % [b.vida, b.vida_max, en_zombis])
	if p.valvulas.size() != 3:
		Captura.fallar("planta madre: %d válvulas de riego (esperadas 3)" % p.valvulas.size())
		return
	p.acido_t = 99.0   # (el ácido y las raíces, luego)
	p.raiz_t = 99.0
	await foto_valvulas_mapa(p)
	for i in 3:
		b.recibir_golpe(10, Vector2(0, -400))
		await get_tree().create_timer(0.12).timeout
	print("Planta madre: tres balas de 10, vida %d (esperado: 330)" % b.vida)
	var antes: int = b.vida
	for i in 4:
		b.herir(5.5, Llamas.FUEGO[2])
	print("Planta madre: fuego 4 × 5,5, le quita %d (esperado: 44, el doble)" % (antes - b.vida))
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-planta-madre-golpes.png")
	b.recibir_golpe(200, Vector2(0, -400))
	print("Planta madre: un golpe de 200, vida %d, inmune %s, válvulas sueltas %d (esperado: 270, true, 1)" % [b.vida, b.inmune, p.liberadas])
	print("Planta madre: las válvulas, %s (esperado: tres, una abierta y dos envueltas)" % [p.valvulas.map(func(v): return v.datos.estado)])
	b.recibir_golpe(50, Vector2(0, -400))
	print("Planta madre: inmune, otro golpe de 50, vida %d (esperado: 270)" % b.vida)
	await get_tree().create_timer(0.4).timeout
	Captura.foto("captura-planta-madre-inmune.png")
	await get_tree().create_timer(0.9).timeout
	Captura.foto("captura-planta-madre-inmune2.png")
	await cerrar_valvula_abierta(p, true)
	print("Planta madre: válvula cerrada, estado %d, inmune %s (esperado: 1, false)" % [p.estado, b.inmune])
	johnny.position = Vector2((p.nave.c0 + p.nave.ancho / 2.0) * 32.0 + 90.0, (p.nave.f0 + 6.5) * 32.0)
	johnny.get_node("Camara").reset_smoothing()
	# el ácido: con Johnny en la nave, escupe y deja su charco; fuera de la nave, no
	var charcos := func() -> int: return get_tree().get_nodes_in_group("charcos").filter(func(c): return c.tipo == "sangre_gloton").size()
	p.acido_t = 0.3
	await get_tree().create_timer(0.75).timeout
	Captura.foto("captura-planta-madre-acido.png")
	await get_tree().create_timer(1.0).timeout
	print("Planta madre: ácido con Johnny en la nave, charcos %d (esperado: 1 o más)" % charcos.call())
	var pequena: Dictionary = {}
	for s in planta.sitios[aqui].apt.salas:
		if s.uso != "tienda":
			pequena = s
			break
	johnny.position = Vector2((pequena.c0 + pequena.ancho / 2.0) * 32.0, (pequena.f0 + pequena.fondo / 2.0) * 32.0)
	for c in get_tree().get_nodes_in_group("charcos"):
		c.queue_free()
	p.acido_t = 0.3
	p.raiz_t = 0.5
	var sacadas: int = p.raices_sacadas
	await get_tree().create_timer(4.0).timeout
	print("Planta madre: con Johnny en %s (fuera de la nave), charcos %d (esperado: 0)" % [pequena.uso, charcos.call()])
	print("Planta madre: con Johnny fuera de la nave, raíces del suelo %d (esperado: 1 o más)" % (p.raices_sacadas - sacadas))
	await probar_raices_suelo(p)
	# hasta matarla: dos umbrales más, cada uno con su válvula
	for v in 2:
		b.recibir_golpe(100, Vector2(0, -400))
		await cerrar_valvula_abierta(p)
	print("Planta madre: tres válvulas cerradas, estado %d, vida %d, válvulas %s (esperado: 3, 90, las tres cerradas)" % [p.estado, b.vida,
		p.valvulas.map(func(v): return v.datos.estado)])
	b.recibir_golpe(100, Vector2(0, -400))
	await get_tree().create_timer(0.5).timeout
	print("Planta madre: muerta, estado %d, en el grupo zombis %s, hecho %s (esperado: 4, false, true)" % [p.estado,
		b.is_in_group("zombis"), p.datos.hecho])
	johnny.position = Vector2((p.nave.c0 + p.nave.ancho / 2.0) * 32.0 + 90.0, (p.nave.f0 + 6.5) * 32.0)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-planta-madre-muerta.png")


# (21 dic, el dueño) Dónde van las tres válvulas de riego: todo el invernadero de una vez (la cámara, alejada y sin límites, con la
# luz a tope) y un aro rojo en cada válvula. captura-planta-madre-valvulas-mapa.png
func foto_valvulas_mapa(p: Node) -> void:
	var camara: Camera2D = johnny.get_node("Camara")
	var antes := {"zoom": camara.zoom, "l": camara.limit_left, "r": camara.limit_right, "t": camara.limit_top, "b": camara.limit_bottom}
	var apt: Dictionary = mapa.sitio.apt
	var x0 := 1 << 30
	var x1 := -(1 << 30)
	var y0 := 1 << 30
	var y1 := -(1 << 30)
	for s in apt.salas:
		x0 = mini(x0, s.c0); x1 = maxi(x1, s.c0 + s.ancho); y0 = mini(y0, s.f0); y1 = maxi(y1, s.f0 + s.fondo)
	var centro: Vector2 = mapa.to_global(Vector2((x0 + x1) / 2.0, (y0 + y1) / 2.0 - 1.5) * 32.0)
	var z: float = minf(960.0 / ((x1 - x0 + 2) * 32.0), 640.0 / ((y1 - y0 + 5) * 32.0))
	camara.limit_left = -100000; camara.limit_right = 100000; camara.limit_top = -100000; camara.limit_bottom = 100000
	camara.zoom = Vector2(z, z)
	var aros := []
	for v in p.valvulas:
		var aro := Line2D.new()
		aro.width = 6.0
		aro.default_color = Color("#ff3030")
		aro.z_index = 50
		for i in 33:
			aro.add_point(Vector2(cos(i * TAU / 32.0), sin(i * TAU / 32.0)) * 62.0 + Vector2(0, -50))
		var luz := CanvasItemMaterial.new()
		luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		aro.material = luz
		v.add_child(aro)
		aros.append(aro)
	var dia: CanvasModulate = get_tree().get_first_node_in_group("ambiente") if get_tree().get_first_node_in_group("ambiente") is CanvasModulate else null
	var color_antes := dia.color if dia else Color.WHITE
	if dia:
		dia.color = Color(0.75, 0.75, 0.8)
	var j_antes: Vector2 = johnny.position
	johnny.global_position = centro
	camara.reset_smoothing()
	await get_tree().create_timer(0.4).timeout
	Captura.foto("captura-planta-madre-valvulas-mapa.png")
	print("Planta madre: las válvulas de riego, en %s (la foto de dónde van)" % [p.valvulas.map(func(v): return apt.salas[v.datos.sala].uso)])
	for a in aros:
		a.queue_free()
	if dia:
		dia.color = color_antes
	camara.zoom = antes.zoom
	camara.limit_left = antes.l; camara.limit_right = antes.r; camara.limit_top = antes.t; camara.limit_bottom = antes.b
	johnny.position = j_antes
	camara.reset_smoothing()


# (21 dic) Johnny va a la válvula de riego que está abierta (valvula_riego.gd) y la usa con la E: se cierra (y no
# solo por ponerse delante; 22 dic). Con "fotos", una
# de una envuelta, otra de la abierta (desde un poco más abajo, sin cerrarla) , otra con Johnny delante (el contorno) y otra de la
# cerrada: captura-planta-madre-valvula-envuelta.png, -valvula-abierta.png, -valvula-delante.png y -valvula-cerrada.png
func cerrar_valvula_abierta(p: Node, fotos := false) -> void:
	var abiertas: Array = p.valvulas.filter(func(v): return v.datos.estado == "abierta")
	if abiertas.size() != 1:
		Captura.fallar("planta madre: %d válvulas abiertas (esperada una)" % abiertas.size())
		return
	var v: Node = abiertas[0]
	if fotos:
		var envuelta: Node = p.valvulas.filter(func(o): return o.datos.estado == "envuelta")[0]
		johnny.position = Vector2(envuelta.datos.x + 60.0, envuelta.datos.y + 150.0)
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.5).timeout
		Captura.foto("captura-planta-madre-valvula-envuelta.png")
		johnny.position = Vector2(v.datos.x + 60.0, v.datos.y + 150.0)
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.5).timeout
		Captura.foto("captura-planta-madre-valvula-abierta.png")
		print("Planta madre: Johnny cerca pero no delante, la válvula sigue %s (esperado: abierta)" % v.datos.estado)
	johnny.position = Vector2(v.datos.x, v.datos.y + 40.0)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	print("Planta madre: Johnny delante de la válvula de %s sin usarla, %s, contorno %s (esperado: abierta, true)" % [
		mapa.sitio.apt.salas[v.datos.sala].uso, v.datos.estado, v.zona.resaltado()])
	if v.datos.estado != "abierta" or not v.zona.resaltado():
		Captura.fallar("planta madre: la válvula se cierra sola o no se puede usar")
		return
	if fotos:
		Captura.foto("captura-planta-madre-valvula-delante.png")
	pulsar_accion("usar", true)
	await get_tree().create_timer(0.1).timeout
	pulsar_accion("usar", false)
	await get_tree().create_timer(0.1).timeout
	print("Planta madre: usada con la E, %s, contorno %s (esperado: cerrada, false)" % [v.datos.estado, v.zona.resaltado()])
	if v.datos.estado != "cerrada":
		Captura.fallar("planta madre: la válvula no se cierra con la E")
		return
	if fotos:
		await get_tree().create_timer(0.3).timeout
		Captura.foto("captura-planta-madre-valvula-cerrada.png")


# (21 dic) Las raíces del suelo de la planta madre (raiz_suelo.gd): salen donde está Johnny avisando antes, le pinchan si se queda
# encima y no si se aparta, y se van solas. Fotos: captura-planta-madre-raiz-aviso.png, -raiz-saliendo.png, -raiz-fuera.png y
# -raiz-hundiendose.png
func probar_raices_suelo(p: Node) -> void:
	for r in get_tree().get_nodes_in_group("raices_suelo"):
		r.queue_free()
	p.acido_t = 99.0
	p.raiz_t = 99.0
	johnny.position = Vector2((p.nave.c0 + p.nave.ancho / 2.0) * 32.0 + 90.0, (p.nave.f0 + 6.5) * 32.0)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	p.sacar_raiz(johnny.global_position)
	await get_tree().create_timer(0.6).timeout
	Captura.foto("captura-planta-madre-raiz-aviso.png")
	var quieto: Node = get_tree().get_nodes_in_group("raices_suelo")[0]
	var antes_pincho: Vector2 = johnny.global_position
	await get_tree().create_timer(0.7).timeout
	Captura.foto("captura-planta-madre-raiz-saliendo.png")
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-planta-madre-raiz-fuera.png")
	print("Planta madre: raíz con Johnny quieto encima, le pincha %s (esperado: true)" % quieto.has_meta("pincho"))
	print("Planta madre: y le aparta de un empujón, %d unidades (esperado: más de 46, fuera de las púas)" %
		roundi(johnny.global_position.distance_to(antes_pincho)))
	johnny.global_position = antes_pincho   # (de vuelta, para las fotos de las púas hundiéndose)
	await get_tree().create_timer(1.0).timeout
	Captura.foto("captura-planta-madre-raiz-hundiendose.png")
	p.sacar_raiz(johnny.global_position)
	var apartado: Node = get_tree().get_nodes_in_group("raices_suelo").back()
	await get_tree().create_timer(0.3).timeout
	johnny.position.x += 120.0
	await get_tree().create_timer(1.2).timeout
	print("Planta madre: raíz con Johnny apartado a tiempo, le pincha %s (esperado: false)" % apartado.has_meta("pincho"))
	await get_tree().create_timer(2.0).timeout
	print("Planta madre: al rato, raíces que quedan %d (esperado: 0)" % get_tree().get_nodes_in_group("raices_suelo").size())


# Con "-- --captura --edificio torre --noticias-torre" (31 dic): las noticias en los ordenadores de las salas de la torre
# (Planta.TELE_EN). Ninguna planta sin el suyo y, en cada sala y con cada puerta: al limpiar se enciende, Johnny llega a él, se abre
# la noticia y, vista, se apaga. Fotos: captura-noticias-torre-<sala>-<puerta>.png
func probar_noticias_torre() -> void:
	johnny.invencible = true
	johnny.modo = "quieto"
	Planta.sueltas = ["servidores", "vertedero", "rrhh"]   # (como con los tres ya rescatados: si no, sus salas no entran en el sorteo y dependía del guardado de la prueba)
	var casos := {}   # "sala-puerta" -> [planta, semilla]
	var miradas := 0
	for i in 18:
		for num in [1, 2, 3, 4]:
			Planta.semilla = 7000 + i * 13
			var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
			var con: Array = p.sitios.filter(func(s): return s.has("tele"))
			miradas += 1
			if con.size() != 1:
				Captura.fallar("noticias de la torre: %d ordenadores en la planta %d (semilla %d)" % [con.size(), num, Planta.semilla])
				return
			var clave := "%s-%s" % [con[0].tienda, con[0].apt.entrada.lado]
			if not casos.has(clave):
				casos[clave] = [num, Planta.semilla]
	print("Noticias torre · %d plantas, todas con un ordenador; salas y puertas: %s" % [miradas, casos.keys()])
	var salas: Dictionary = Planta.TELE_EN.torre.salas
	for sala in salas:
		if not casos.keys().any(func(k): return k.begins_with(sala + "-")):
			Captura.fallar("noticias de la torre: %s no lleva nunca el ordenador" % sala)
			return
	var pagina: String = Historia.dosier(edificio).paginas[0].id
	for clave in casos:
		Guardado.cambiar(func(g):
			g.cinematicas = ["fuga", "especimenes", "reina"]
			g.videos_vistos = []
			g.paginas = [pagina])
		Planta.semilla = casos[clave][1]
		nueva_planta(casos[clave][0])
		var donde := -1
		for j in planta.sitios.size():
			if planta.sitios[j].has("tele"):
				donde = j
		var sitio: Dictionary = planta.sitios[donde]
		sitio.zombis = []
		sitio.peligros = []   # (sin sus eventos: aquí solo el ordenador)
		sitio.fuga = false
		sitio.limpio = true
		planta.cientifico = {}
		await montar(donde, 0, false)
		var tele: Node2D = mapa.tele_salon
		var mueble: Node2D = tele.get_parent()
		encender_tele()
		await get_tree().create_timer(0.3).timeout   # (que la navegación del mapa esté lista: suelo_cerca)
		johnny.con_raton = false
		var llega := []
		for lado in {"delante": Vector2(0, 24), "izquierda": Vector2(-mueble.datos.w / 2.0 - 8, -10), "derecha": Vector2(mueble.datos.w / 2.0 + 8, -10),
				"detras": Vector2(0, -mueble.datos.h - 22)}.values():
			johnny.position = mapa.suelo_cerca(mueble.position + lado)
			for k in 3:
				await get_tree().physics_frame
			if johnny.ante_mueble == tele.zona and tele.zona.activa():
				llega.append(johnny.position)
		if llega.is_empty():
			Captura.fallar("noticias de la torre: a Johnny no le deja usar el ordenador de %s" % clave)
			return
		johnny.position = llega[0]
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.4).timeout
		Captura.foto("captura-noticias-torre-%s.png" % clave)
		var estado: String = sitio.tele.estado
		tele.zona.abrir()
		await get_tree().create_timer(0.4).timeout
		var abierta: bool = menus.abierto == "noticia"
		menus.noticia_vista(true)
		await get_tree().create_timer(0.3).timeout
		var bien: bool = estado == "encendida" and abierta and sitio.tele.estado == "vista" and Guardado.cargar().videos_vistos.size() == 1 and not get_tree().paused
		print("Noticias torre · %s: %s, abierta %s, luego %s, lados desde donde se usa %d" % [clave, estado, abierta, sitio.tele.estado, llega.size()])
		if not bien:
			Captura.fallar("noticias de la torre: el ordenador de %s" % clave)
			return
	get_tree().quit()


# Con "-- --captura --edificio torre --volver-torre" (21 dic): cada sala de Torre Velaria, limpia, se deja como estaba al salir al
# pasillo y volver, con los mapas guardados como en el juego (las demás pruebas rehacen el mapa en cada entrada). Sin cinemáticas
func probar_volver_torre() -> void:
	guarda_mapas = true
	johnny.invencible = true
	johnny.modo = "quieto"
	for tipo in Planta.SALAS_TORRE + ["invernadero"]:
		Guardado.cambiar(func(g): g.cinematicas = ["fuga", "especimenes", "reina"])
		await ir_a_sala_de_torre(tipo, false)
		var idx := aqui
		await get_tree().create_timer(1.0).timeout
		var habia := get_tree().get_nodes_in_group("zombis").size()
		if tipo == "morgue":   # (su evento: caen los primeros, Johnny entra en el depósito y los nomuertos se queman)
			for z in get_tree().get_nodes_in_group("zombis"):
				z.morir()
			await get_tree().create_timer(0.4).timeout
			var dep: Dictionary = planta.sitios[idx].apt.salas.filter(func(x): return x.uso == "tienda")[0]
			johnny.position = mapa.suelo_cerca(dep.centro)
			await get_tree().create_timer(4.0).timeout
			for z in get_tree().get_nodes_in_group("nomuertos"):
				z.quemar_del_todo()
			var vistos: Array = Guardado.cargar().bestiario
			print("Morgue en la partida: forense y nomuerto en el bestiario %s (esperado: true)" % ("durmiente_forense" in vistos and "nomuerto" in vistos))
		for intento in 40:   # (hasta que no quede nadie: la reina, sin sus placas, y el científico, sin su inmunidad)
			for z in get_tree().get_nodes_in_group("zombis"):
				if z.get("placas"):
					z.quedarse_herida()
				if z.get("bajo_tierra"):
					z.salir_a_la_luz()
				z.vida = 0
				z.morir()
			await get_tree().create_timer(0.1).timeout
			if planta.sitios[idx].limpio:
				break
		await get_tree().create_timer(0.5).timeout
		var guardado := mapa
		var antes := como_esta_la_sala(idx)
		await montar(0, 0, false)
		await get_tree().create_timer(0.4).timeout
		await montar(idx, 0, false)
		await get_tree().create_timer(0.6).timeout
		var ahora := como_esta_la_sala(idx)
		var bien: bool = habia > 0 and antes.limpio and mapa == guardado and antes == ahora
		if tipo == "invernadero":   # (la planta madre sigue ahí; desde que pelea, al limpiar la sala muere: sigue muerta y ya no late)
			var p := peligro_de("planta_madre")
			bien = bien and is_instance_valid(p.dibujo) and is_instance_valid(p.raices)
			if p.blanco != null:
				bien = bien and p.estado == 4
			elif bien:
				var latido: float = p.latido
				await get_tree().create_timer(0.35).timeout
				bien = p.latido != latido
		print("Volver a %s: había %d, limpia %s, igual que antes %s (esperado: más de 0, true y true)" % [tipo, habia, antes.limpio, bien])
		if not bien:
			Captura.fallar("al volver a %s no está como se dejó: %s -> %s" % [tipo, antes, ahora])
			return
	print("Volver a las salas de la torre: TODO BIEN")
	get_tree().quit()


# Lo que no puede cambiar en una sala limpia por salir y volver
func como_esta_la_sala(idx: int) -> Dictionary:
	return {"limpio": planta.sitios[idx].limpio, "cerrada": cerrada, "zombis": get_tree().get_nodes_in_group("zombis").size(),
		"muebles": mapa.muebles.map(func(m): return m.datos.tipo), "charcos": get_tree().get_nodes_in_group("charcos").size(),
		"neones": get_tree().get_nodes_in_group("neon_torre").map(func(n): return [n.corte, n.alarma, n.suena]),
		"camara": Temblor.desplazamiento, "escena": johnny.escena}


func peligro_de(tipo: String) -> Node:
	for p in mapa.peligros:
		if p.datos.tipo == tipo:
			return p
	return null


# Un sitio de pelea en la Sala de especímenes (la puerta abajo): en medio de lo ancho y a 5 casillas de la pared de
# abajo, el pasillo libre entre los tanques de abajo y la puerta (en medio están el panel de mandos y el tanque grande)
func centro_sala_grande(sitio: Dictionary) -> Vector2:
	var sala: Dictionary = sitio.apt.salas[0]
	return Vector2((sala.c0 + sala.ancho / 2.0) * 32.0, (sala.f0 + sala.fondo - 5) * 32.0)


# Con "--captura --congelados": los zombis de verdad de los apartamentos de varias plantas (--plantas N, 4, desde la
# --desde N, 1; con --semilla N, siempre las mismas), todos
# despiertos, y Johnny (quieto e invencible) cambiando de habitación cada CONGELADOS_CAMBIO s para que tengan que ir a por
# él por las puertas. Cada medio segundo (en pasos de física) mira quién lleva CONGELADOS_QUIETO s sin moverse estando
# lejos de Johnny: un zombi «congelado». Dice qué le pasa a cada uno (su estado, su animación, su camino, quién tiene
# pegado) y saca una foto de los cuatro primeros (captura-congelados-N.png; sin ninguno, del primer piso al acabar,
# captura-congelados.png). Va a toda prisa (ATASCO_RITMO). Esperado: ninguno. Luego se cierra
const CONGELADOS_CAMBIO := 8.0
const CONGELADOS_QUIETO := 4.0
const CONGELADOS_TIEMPO := 32.0

func probar_congelados() -> void:
	johnny.invencible = true
	johnny.set_physics_process(false)   # (quieto: que no los mate él solo en el modo asistido)
	Engine.time_scale = ATASCO_RITMO
	var total := 0
	var congelados := 0
	var fotos := 0
	Planta.semilla = int(Captura.dato("--semilla", "0"))   # (con --semilla N, las plantas salen siempre iguales)
	var desde := int(Captura.dato("--desde", "1"))
	for num in range(desde, desde + int(Captura.dato("--plantas", "4"))):
		nueva_planta(num)
		for idx in planta.sitios.size():
			var sitio: Dictionary = planta.sitios[idx]
			if sitio.tipo != "apartamento" or sitio.get("tienda", "") != "" or sitio.zombis.is_empty():
				continue
			await montar(idx, 0, false)
			await get_tree().create_timer(1.0, true, true).timeout   # (a que esté listo el mapa de caminos)
			johnny.invulnerable = 999.0
			var red := get_world_2d().navigation_map
			# (las habitaciones a las que se puede llegar: no el baño cerrado del superviviente ni la cámara acorazada)
			var salas: Array = sitio.apt.salas.filter(func(s): return s.puertas.any(func(d): return not d.get("cerrada", false)))
			var zombis: Array = get_tree().get_nodes_in_group("zombis").filter(func(z): return z is Zombi)
			total += zombis.size()
			for z in zombis:
				z.despertar()
			var sitios_de := {}   # dónde estaba cada uno hace CONGELADOS_QUIETO s
			var avisado := {}
			var t := 0.0
			var sala_n := 0
			while t < CONGELADOS_TIEMPO:
				if fmod(t, CONGELADOS_CAMBIO) < 0.01:
					sala_n += 1
					johnny.position = NavigationServer2D.map_get_closest_point(red, salas[sala_n % salas.size()].centro)
					johnny.get_node("Camara").reset_smoothing()
					sitios_de.clear()
				await get_tree().create_timer(0.5, true, true).timeout
				t += 0.5
				for z in zombis:
					if not is_instance_valid(z) or z.estado == "muerto" or avisado.has(z):
						continue
					var hist: Array = sitios_de.get(z, [])
					hist.append(z.global_position)
					if hist.size() > int(CONGELADOS_QUIETO / 0.5):
						hist.pop_front()
					sitios_de[z] = hist
					if hist.size() < int(CONGELADOS_QUIETO / 0.5):
						continue
					var lejos: float = z.global_position.distance_to(johnny.global_position)
					var movido := 0.0
					for p in hist:
						movido = maxf(movido, p.distance_to(z.global_position))
					if movido > 6.0 or lejos < 140.0:
						continue
					avisado[z] = true
					congelados += 1
					var ag: NavigationAgent2D = z.agente
					print("Congelado: planta %d, sitio %d, %s en %s (sala %d, Johnny en la %d, a %d): estado %s, animación %s %s, " % [
						num, idx, z.get_meta("tipo"), z.global_position.round(), mapa.zona_en(z.global_position),
						mapa.zona_en(johnny.global_position), lejos, z.estado, z.sprite.animation,
						"en marcha" if z.sprite.is_playing() else "parada"] +
						"dormido %s, espabilando %.1f, aturdido %.1f, liado %.1f, apretado %s, ve a Johnny %s, " % [
						z.dormido, z.espabilando, z.aturdido, z.liado, z.apretado, z.se_ve(johnny)] +
						"camino: acabado %s, llega %s, siguiente %s, velocidad %s, pedida %s, evitar %s, capa %s" % [
						ag.is_navigation_finished(), ag.is_target_reachable(), (ag.get_next_path_position() - z.global_position).round(),
						z.velocity.round(), ag.velocity.round(), ag.avoidance_enabled, z.get_collision_mask_value(Zombi.CAPA_ZOMBIS)])
					var pegados := []
					for o in zombis:
						if is_instance_valid(o) and o != z and o.estado != "muerto" and o.global_position.distance_to(z.global_position) < 44.0:
							pegados.append("%s %s %s" % [o.get_meta("tipo"), (o.global_position - z.global_position).round(), o.estado])
					var choques := []
					for k in z.get_slide_collision_count():
						var c: KinematicCollision2D = z.get_slide_collision(k)
						choques.append("%s %s" % [c.get_collider().name if c.get_collider() else "?", c.get_normal().round()])
					var puertas := []
					for h in mapa.hojas:
						if h.caja.get_center().distance_to(z.global_position) < 120.0:
							puertas.append("%s abierta %.1f libre %s" % [(h.caja.get_center() - z.global_position).round(), h.abierta, h.libre])
					print("   pegados %s, choca con %s, puertas %s" % [pegados, choques, puertas])
					if fotos < 4:
						# la foto, con la cámara de Johnny sobre el zombi (sin mover a Johnny, que le atacarían)
						fotos += 1
						for s in sitio.apt.salas:
							mapa.vistas[s.id] = true
							mapa.niebla[s.id] = 0.0
						mapa.actualizar_niebla(0.0)
						var cam: Camera2D = johnny.get_node("Camara")
						var antes := cam.offset
						cam.offset = z.global_position - johnny.global_position
						cam.reset_smoothing()
						await get_tree().process_frame
						await get_tree().process_frame
						Captura.foto("captura-congelados-%d.png" % fotos)
						cam.offset = antes
						cam.reset_smoothing()
			if fotos == 0 and num == desde:
				Captura.foto("captura-congelados.png")   # (sin congelados: cómo van a por Johnny al acabar el primer piso)
	print("Congelados: %d de %d zombis (esperado: 0)" % [congelados, total])
	Planta.semilla = 0
	Engine.time_scale = 1.0
	get_tree().quit()


# Con "--captura --cocinas" (17 nov): con alguien viviendo en los trasteros y la ventana de las cocinas sin ver, Johnny
# limpia un apartamento: al acabar, sale la ventana «Las cocinas» (captura-cocinas.png). Luego deja el guardado como
# estaba y se cierra
func probar_cocinas() -> void:
	var antes := Guardado.cargar().duplicate(true)
	tutoriales_prueba = true
	Guardado.cambiar(func(g):
		g.ajustes.tutoriales = true
		g.tutoriales.erase("cocinas")
		if g.rescatados.is_empty():
			g.rescatados.append(Supervivientes.DATOS.keys()[0]))
	Tutoriales.vistos_de = ""   # (que lo vuelva a leer)
	var donde := -1
	for j in planta.sitios.size():
		if planta.sitios[j].tipo == "apartamento" and not planta.sitios[j].limpio:
			donde = j
			break
	if donde < 0:
		Captura.fallar("esta planta no tiene apartamentos sin limpiar")
		return
	await montar(donde, 0, false)
	johnny.invencible = true
	for z in get_tree().get_nodes_in_group("zombis"):
		z.recibir_golpe(9999, Vector2.ZERO)
	var t := 0.0
	while not "cocinas" in cola_tutoriales and not Tutoriales.visto("cocinas") and t < 8.0:
		await get_tree().create_timer(0.2, true).timeout
		t += 0.2
	await get_tree().create_timer(1.0, true).timeout
	print("Las cocinas: piso limpio %s · su ventana %s (esperado: true, sale)" % [planta.sitios[donde].limpio,
		"sale" if "cocinas" in cola_tutoriales or Tutoriales.visto("cocinas") else "no sale"])
	Captura.foto("captura-cocinas.png")
	Guardado.cambiar(func(g):
		g.rescatados = antes.rescatados
		g.tutoriales = antes.tutoriales)
	get_tree().quit()


# Con "--captura --cientifico-durmientes" (17 nov): en 8 plantas de cada edificio, a qué distancia del medio de su
# habitación queda el científico muerto (esperado: casi siempre 0; si hay un mueble en medio, poco más) y cuántos
# durmientes salen sin mejora y con la mejora 2 del VD-7, con la misma semilla (esperado: un 40 % más). Luego se cierra
func probar_cientifico_durmientes() -> void:
	var antes := Alerta.nivel
	for ed in ["apartamentos", "centro", "torre"]:
		var lejos: Array[int] = []
		var sin := 0
		var con := 0
		for k in 8:
			Alerta.nivel = 0
			Planta.rng.seed = 1000 + k
			var p: Dictionary = Planta.generar(1 + k % 4, ed)
			var c: Dictionary = p.get("cientifico", {})
			if not c.is_empty():
				# (la habitación en la que está: de las que lo tienen dentro de su recuadro, la de su medio más cerca; el
				# recuadro del pasillo, con forma de L, tapa los de las demás)
				var cerca := INF
				for s2 in p.sitios[c.sitio].apt.salas:
					var caja := Rect2(s2.c0 * Planta.CASILLA, s2.f0 * Planta.CASILLA, s2.ancho * Planta.CASILLA, s2.fondo * Planta.CASILLA)
					if caja.has_point(c.pos):
						cerca = minf(cerca, c.pos.distance_to(s2.centro))
				lejos.append(int(cerca) if cerca < INF else -1)
			for sitio in p.sitios:
				sin += sitio.zombis.size()
			Alerta.nivel = 2
			Planta.rng.seed = 1000 + k
			p = Planta.generar(1 + k % 4, ed)
			for sitio in p.sitios:
				con += sitio.zombis.size()
		print("Científico y durmientes (%s): el científico, a %s del medio de su habitación · durmientes sin mejora %d, con la mejora 2 %d (+%d %%; esperado: unos +40 %%)" % [
			ed, lejos, sin, con, roundi((float(con) / maxf(sin, 1) - 1.0) * 100.0)])
	Alerta.nivel = antes
	get_tree().quit()


# Con "--captura --vueltas" (F24, 16 nov): los durmientes de los apartamentos de varias plantas (--plantas N, 4, desde la
# --desde N, 1; con --semilla N, siempre las mismas). Johnny (quieto e invencible) entra andando en cada habitación que
# tiene durmientes, por una de sus puertas, hasta el centro, y se queda VUELTAS_TIEMPO s: los despierta y van a por él.
# En cada paso de física mira cuánto gira cada zombi (hacia dónde mira su dibujo): el que en VUELTAS_VENTANA s da más de
# una vuelta entera sin moverse VUELTAS_SITIO del sitio, estando lejos de Johnny, «da vueltas». Dice qué le pasa (su camino, si ve a
# Johnny, si está fuera del mapa de caminos) y saca una foto de los cuatro primeros (captura-vueltas-N.png). Va a toda
# prisa (ATASCO_RITMO). Esperado: ninguno. Luego se cierra
const VUELTAS_TIEMPO := 6.0
const VUELTAS_VENTANA := 2.0
const VUELTAS_SITIO := 40.0

func probar_vueltas() -> void:
	johnny.invencible = true
	johnny.set_physics_process(false)   # (quieto: lo movemos a mano)
	Engine.time_scale = ATASCO_RITMO
	var total := 0
	var dan := 0
	var fotos := 0
	var maximo := {}   # (de cada zombi, lo que más ha girado sin moverse del sitio)
	var paso := 1.0 / Engine.physics_ticks_per_second
	var ventana := int(VUELTAS_VENTANA / paso)
	Planta.semilla = int(Captura.dato("--semilla", "0"))
	var desde := int(Captura.dato("--desde", "1"))
	for num in range(desde, desde + int(Captura.dato("--plantas", "4"))):
		nueva_planta(num)
		for idx in planta.sitios.size():
			var sitio: Dictionary = planta.sitios[idx]
			if sitio.tipo != "apartamento" or sitio.get("tienda", "") != "" or sitio.zombis.is_empty():
				continue
			await montar(idx, 0, false)
			await get_tree().create_timer(1.0, true, true).timeout   # (a que esté listo el mapa de caminos)
			johnny.invulnerable = 999.0
			var red := get_world_2d().navigation_map
			var zombis: Array = get_tree().get_nodes_in_group("zombis").filter(func(z): return z is Zombi)
			total += zombis.size()
			var avisado := {}
			for sala in sitio.apt.salas:
				var dentro: Array = zombis.filter(func(z): return is_instance_valid(z) and z.dormido and z.zona == sala.id)
				var abiertas: Array = sala.puertas.filter(func(d): return not d.get("cerrada", false))
				if dentro.is_empty() or abiertas.is_empty():
					continue
				# Johnny entra por la puerta (desde un poco fuera) hasta el centro, a su paso, y se queda allí
				var d: Dictionary = abiertas[0]
				var hueco := Vector2((d.c + d.ancho / 2.0) * Apartamento.CASILLA, (d.f + d.fondo / 2.0) * Apartamento.CASILLA)
				var meta := NavigationServer2D.map_get_closest_point(red, sala.centro)
				var desde_p := hueco + hueco.direction_to(meta) * -40.0
				var giros := {}   # de cada zombi: [ángulo girado en cada paso], [dónde estaba]
				var t := 0.0
				while t < VUELTAS_TIEMPO:
					var p := desde_p.move_toward(meta, t * 160.0)   # (más o menos a lo que anda Johnny)
					johnny.global_position = p
					johnny.get_node("Camara").reset_smoothing()
					await get_tree().physics_frame
					t += paso
					for z in zombis:
						if not is_instance_valid(z) or z.estado == "muerto" or z.dormido or avisado.has(z):
							continue
						# (lo que se ve: hacia dónde mira su dibujo, una de las 8 direcciones)
						var mira: float = Zombi.DIRS.find(z.direccion) * PI / 4.0
						var g: Array = giros.get(z, [[], [], mira])
						g[0].append(wrapf(mira - g[2], -PI, PI))
						g[1].append(z.global_position)
						g[2] = mira
						if g[0].size() > ventana:
							g[0].pop_front()
							g[1].pop_front()
						giros[z] = g
						if g[0].size() < ventana or z.estado != "andar" or z.espabilando > 0.0:
							continue
						var girado := 0.0
						for a in g[0]:
							girado += a
						var movido := 0.0
						for q in g[1]:
							movido = maxf(movido, q.distance_to(z.global_position))
						var lejos: float = z.global_position.distance_to(johnny.global_position)
						if movido <= VUELTAS_SITIO and absf(girado) > maximo.get(z, [0.0])[0]:
							maximo[z] = [absf(girado), "%s planta %d sitio %d en %s, a %d de Johnny, movido %d, estado %s" % [
								z.get_meta("tipo"), num, idx, z.global_position.round(), lejos, movido, z.estado]]
						if absf(girado) < TAU or movido > VUELTAS_SITIO or lejos < z.radio + johnny.RADIO + z.alcance + 4.0:
							continue
						avisado[z] = true
						dan += 1
						var ag: NavigationAgent2D = z.agente
						var camino := ag.get_current_navigation_path()
						print("Vueltas: planta %d, sitio %d, %s en %s (sala %d, Johnny en la %d, a %d): girado %.1f vueltas, movido %d, " % [
							num, idx, z.get_meta("tipo"), z.global_position.round(), mapa.zona_en(z.global_position),
							mapa.zona_en(johnny.global_position), lejos, girado / TAU, movido] +
							"ve a Johnny %s, fuera del mapa de caminos %d, siguiente %s, acabado %s, punto %d de %d, " % [
							z.se_ve(johnny), z.global_position.distance_to(NavigationServer2D.map_get_closest_point(red, z.global_position)),
							(ag.get_next_path_position() - z.global_position).round(), ag.is_navigation_finished(),
							ag.get_current_navigation_path_index(), camino.size()] +
							"velocidad %s, pedida %s, rumbo %s, apretado %s, sin esquivar %.1f" % [
							z.velocity.round(), ag.velocity.round(), z.rumbo, z.apretado, z.sin_esquivar])
						var choques := []
						for k in z.get_slide_collision_count():
							var c: KinematicCollision2D = z.get_slide_collision(k)
							choques.append("%s %s" % [c.get_collider().name if c.get_collider() else "?", c.get_normal().round()])
						var pegados := []
						for o in zombis:
							if is_instance_valid(o) and o != z and o.estado != "muerto" and o.global_position.distance_to(z.global_position) < 48.0:
								pegados.append("%s %s" % [o.get_meta("tipo"), (o.global_position - z.global_position).round()])
						print("   camino %s, choca con %s, pegados %s" % [
							Array(camino).map(func(v): return (v - z.global_position).round()), choques, pegados])
						if fotos < 4:
							fotos += 1
							for s in sitio.apt.salas:
								mapa.vistas[s.id] = true
								mapa.niebla[s.id] = 0.0
							mapa.actualizar_niebla(0.0)
							var cam: Camera2D = johnny.get_node("Camara")
							var antes := cam.offset
							cam.offset = z.global_position - johnny.global_position
							cam.reset_smoothing()
							await get_tree().process_frame
							Captura.foto("captura-vueltas-%d.png" % fotos)
							cam.offset = antes
							cam.reset_smoothing()
	var peores := maximo.values()
	peores.sort_custom(func(x, y): return x[0] > y[0])
	for w in peores.slice(0, 8):
		print("   lo que más gira sin moverse: %.2f vueltas · %s" % [w[0] / TAU, w[1]])
	print("Vueltas: %d de %d zombis dan vueltas (esperado: 0)" % [dan, total])
	Planta.semilla = 0
	Engine.time_scale = 1.0
	get_tree().quit()


# Con "--captura --cartel" (L41, 16 nov; con --edificio centro o torre): lo que pone el cartel de arriba en el pasillo y en
# cada puerta de las plantas 1 y 2 (en los Apartamentos, «Apartamento 1ºB»; en el centro, el nombre de la tienda; en la
# torre, «Oficina N», de izquierda a derecha). Foto de la primera tienda u oficina de la planta 2
# (captura-cartel-<edificio>.png). Luego se cierra
func probar_cartel() -> void:
	johnny.invencible = true
	var edificio: String = Captura.dato("--edificio", "apartamentos")
	for num in [1, 2]:
		nueva_planta(num)
		var pasillo: int = planta.sitios.find(planta.sitios.filter(func(s): return s.tipo == "pasillo")[0])
		await montar(pasillo, 0, false)
		var puertas := []
		for salida in planta.sitios[pasillo].salidas:
			if salida.tipo == "puerta" and planta.sitios[salida.a].tipo in ["apartamento", "jefe"]:
				puertas.append(salida)
		puertas.sort_custom(func(x, y): return x.en < y.en or (x.en == y.en and x.dir == "arriba"))
		var textos := ["pasillo «%s»" % lugar.text]
		var foto := false
		for salida in puertas:
			var sitio: Dictionary = planta.sitios[salida.a]
			await montar(salida.a, 0, false)
			textos.append("%s %d %s (%s) «%s»" % [salida.dir, salida.en, sitio.tipo, sitio.nombre, lugar.text])
			if num == 2 and not foto:
				foto = true
				await get_tree().create_timer(0.5).timeout
				Captura.foto("captura-cartel-%s.png" % edificio)
		print("Cartel · %s, planta %d: %s" % [edificio, num, " · ".join(textos)])
	get_tree().quit()


# Con "--captura --cama" (F23, 16 nov): el dormitorio de matrimonio de un piso con la puerta abajo y de otro con ella
# arriba (el de la cama en la pared de la izquierda). De la cama y de las mesillas, en la terminal, su choque y su dibujo
# (rectángulos en el mundo), y una foto de cada dormitorio (captura-cama-abajo.png y -arriba.png; con
# --debug-collisions se ven los choques). Luego se cierra
func probar_cama() -> void:
	nueva_planta(1)
	for lado in ["abajo", "arriba"]:
		var idx := -1
		for i in planta.sitios.size():
			if planta.sitios[i].tipo == "apartamento" and planta.sitios[i].apt.entrada.lado == lado:
				idx = i
				break
		if idx < 0:
			print("Cama: en la planta baja no hay ningún piso con la puerta %s" % lado)
			continue
		var sitio: Dictionary = planta.sitios[idx]
		sitio.limpio = true
		await montar(idx, 0, false)
		var sala: Dictionary = sitio.apt.salas.filter(func(s): return s.get("tipo", "") == "matrimonio")[0]
		for s in sitio.apt.salas:
			mapa.vistas[s.id] = true
			mapa.niebla[s.id] = 0.0
		mapa.actualizar_niebla(0.0)
		johnny.position = sala.centro
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.8).timeout
		for m in get_tree().get_nodes_in_group("muebles"):
			if m.datos.zona != sala.id or not m.datos.tipo in ["doublebed", "nightstand"]:
				continue
			var sprite: Sprite2D = m.get_node("Sprite")
			var dib := Rect2(sprite.global_position + sprite.offset * 2.0, sprite.texture.get_size() * 2.0)
			var choque := Rect2(m.position + Vector2(-m.datos.w / 2.0, -m.datos.h), Vector2(m.datos.w, m.datos.h))
			print("Cama (puerta %s, %s): %s en la pared %s · choque %s · dibujo %s" % [lado, sitio.nombre, m.datos.tipo, m.datos.lado, choque, dib])
		# todos los choques (no las zonas) que caen en el dormitorio
		var cuarto := Rect2(sala.c0 * 32.0, sala.f0 * 32.0, sala.ancho * 32.0, sala.fondo * 32.0)
		print("Cama (puerta %s): el dormitorio %s" % [lado, cuarto])
		for f in get_tree().root.find_children("*", "CollisionShape2D", true, false):
			if f.disabled or not f.get_parent() is PhysicsBody2D or not f.shape is RectangleShape2D:
				continue
			var tam: Vector2 = (f.shape as RectangleShape2D).size * f.global_scale
			var r := Rect2(f.global_position - tam / 2.0, tam)
			if r.intersects(cuarto) and not r.encloses(cuarto) and r.size.x < 600 and r.size.y < 600:
				print("   choque de %s (%s): %s" % [f.get_parent().name, f.get_parent().get_class(), r])
		Captura.foto("captura-cama-%s.png" % lado)
	get_tree().quit()


# Con "--captura --mueble-puerta" (F25, 16 nov): un mueble que se abre (Objetos.MUEBLES_CON_PIEZA) cuya zona se pisa con
# la de una puerta de dentro. Johnny donde llegan las dos, más cerca de la puerta pero sin tocarla: la E abre el mueble y
# la puerta se queda como estaba (captura-mueble-puerta.png). Tocando la puerta, la puerta ya no cede. Luego se cierra
func probar_mueble_puerta() -> void:
	var rect_de := func(zona: Area2D) -> Rect2:
		var forma: CollisionShape2D = zona.get_children().filter(func(c): return c is CollisionShape2D)[0]
		var tam: Vector2 = (forma.shape as RectangleShape2D).size
		return Rect2(forma.global_position - tam / 2.0, tam)
	for num in [2, 3, 4]:
		nueva_planta(num)
		for idx in planta.sitios.size():
			var sitio: Dictionary = planta.sitios[idx]
			if not sitio.has("apt") or not sitio.get("muebles", []).any(func(m): return m.tipo in Objetos.MUEBLES_CON_PIEZA):
				continue
			sitio.limpio = true
			await montar(idx, 0, false)
			await get_tree().create_timer(0.2).timeout
			for m in mapa.muebles:
				if not m.datos.tipo in Objetos.MUEBLES_CON_PIEZA or not m.has_node("Zona"):
					continue
				var zm: Area2D = m.get_node("Zona")
				for h in mapa.hojas:
					if h.uso == null:
						continue
					var zp: Area2D = h.uso.get_node("Zona")
					var juntas: Rect2 = rect_de.call(zm).intersection(rect_de.call(zp))
					if juntas.size.x < 8 or juntas.size.y < 8:
						continue
					# el punto de las dos zonas más cerca de la puerta, sin tocarla
					var mejor := Vector2.INF
					for i in 9:
						for j in 9:
							var p := juntas.position + juntas.size * Vector2(0.05 + 0.1125 * i, 0.05 + 0.1125 * j)
							if h.caja.grow(h.ARRIMADO + 4).has_point(p):
								continue
							var ventaja := func(q: Vector2) -> float: return q.distance_to(m.global_position) - q.distance_to(h.caja.get_center())
							if mejor == Vector2.INF or ventaja.call(p) > ventaja.call(mejor):
								mejor = p
					if mejor == Vector2.INF:
						continue
					for z in get_tree().get_nodes_in_group("zombis"):
						z.queue_free()
					johnny.position = mejor
					johnny.get_node("Camara").reset_smoothing()
					await get_tree().create_timer(1.2).timeout   # (que la puerta acabe lo que estuviera haciendo)
					var abierta_antes: float = h.abierta
					var cerca_puerta: bool = zp.distancia() < zm.distancia()
					pulsar_accion("usar", true)
					await get_tree().physics_frame
					pulsar_accion("usar", false)
					await get_tree().create_timer(0.6).timeout
					print("Mueble y puerta (%s, %s): Johnny en las dos zonas, más cerca de la puerta %s · E: mueble abierto %s, puerta igual %s (%.2f → %.2f) (esperado: true, true)" % [
						sitio.nombre, m.datos.tipo, cerca_puerta, m.datos.get("abierto", false), h.abierta == abierta_antes, abierta_antes, h.abierta])
					Captura.foto("captura-mueble-puerta.png")
					# tocando la puerta (pegado al hueco, por fuera), la puerta no cede
					var fuera := Vector2(0, 1) if h.de_frente else Vector2(1, 0)
					var medio: float = (h.caja.size.y if h.de_frente else h.caja.size.x) / 2.0
					johnny.position = h.caja.get_center() + fuera * (medio + h.HOLGURA + 6.0)
					# (arrimado, se abre sola; mientras, no tiene zona: se hace de nuevo cada vez que acaba de abrirse o cerrarse)
					for espera in 40:
						await get_tree().create_timer(0.1).timeout
						if h.uso != null:
							break
					zp = h.uso.get_node("Zona")
					print("Mueble y puerta: tocando la puerta, cede %s (esperado: false)" % zp.cede())
					get_tree().quit()
					return
	print("Mueble y puerta: no se ha encontrado ningún mueble junto a una puerta")
	get_tree().quit()


# Con "--captura --muebles-familias" (16 nov): los muebles solo dan materiales de las familias de las armas que lleva Johnny
# (partida.familias_que_lleva: la de la mano, las de repuesto y los lanzables si lleva alguno). Para cada equipo cuenta, en
# 4000 aperturas, de qué familias salen materiales (cada línea dice lo esperado). Se cierra
func probar_muebles_familias() -> void:
	await get_tree().create_timer(0.5).timeout
	var cuenta := func() -> Dictionary:
		var c := {}
		for i in 4000:
			var p := Objetos.pieza_de_mueble(familias_que_lleva())
			c[p] = c.get(p, 0) + 1
		c.erase("")
		return c
	lanzables.vaciar()
	armas_guardadas.clear()
	johnny.huecos = Armas.SIEMPRE.duplicate()
	print("Muebles familias · solo la fregona: lleva %s, salen %s (esperado: [cuerpo], solo pieza_cuerpo)" % [familias_que_lleva(), cuenta.call().keys()])
	llevar_arma("pistola", 0, true, false)
	print("Muebles familias · fregona y pistola: lleva %s, salen %s (esperado: cuerpo y distancia)" % [familias_que_lleva(), cuenta.call().keys()])
	llevar_arma("lanzallamas", 0, true, false)
	print("Muebles familias · y el lanzallamas (la pistola, de repuesto): lleva %s, salen %s (esperado: cuerpo, distancia y especial)" % [familias_que_lleva(), cuenta.call().keys()])
	lanzables.sumar("molotov")
	print("Muebles familias · y un molotov: lleva %s, salen %s (esperado: las cuatro)" % [familias_que_lleva(), cuenta.call().keys()])
	armas_guardadas.clear()
	johnny.huecos = Armas.SIEMPRE.duplicate()
	print("Muebles familias · fregona y un molotov: lleva %s, salen %s (esperado: cuerpo y arrojable)" % [familias_que_lleva(), cuenta.call().keys()])
	get_tree().quit()


# Con "--captura --muebles-materiales" (Fase 4): los muebles que se abren (el armario, la mesilla, el escritorio y la
# librería, Objetos.MUEBLES_CON_PIEZA). Johnny delante de uno de la pared de arriba: el contorno amarillo
# (captura-mueble-contorno.png); se abre con E y suelta un material (si sale vacío, «Vacío», se cierra a mano y se vuelve
# a abrir hasta que salga uno; captura-mueble-material.png, con Johnny apartado para que se vea en el suelo); ya abierto,
# sin contorno y E no lo vuelve a abrir; al coger el material sale el tutorial de los materiales
# (captura-mueble-tutorial.png). Y cuántos muebles de esos hay en la planta. Luego se cierra
func probar_muebles_materiales() -> void:
	var cuantos := 0
	var sitio := -1
	for j in planta.sitios.size():
		for m in planta.sitios[j].get("muebles", []):
			if m.tipo in Objetos.MUEBLES_CON_PIEZA:
				cuantos += 1
				if sitio < 0 and m.lado == "arriba":
					sitio = j
	print("Muebles materiales · en esta planta se abren %d muebles (con un 35 %% de material, unos %d)" % [cuantos, roundi(cuantos * Objetos.PIEZA_MUEBLE)])
	if sitio < 0:
		print("Muebles materiales · no hay ninguno en la pared de arriba")
		get_tree().quit()
		return
	await montar(sitio, 0, false)
	for z in get_tree().get_nodes_in_group("zombis"):
		z.queue_free()
	var mueble: Node2D = null
	for m in mapa.muebles:
		if m.datos.tipo in Objetos.MUEBLES_CON_PIEZA and m.datos.lado == "arriba":
			mueble = m
			break
	# todo el piso descubierto, para que se vea el mueble
	for s in planta.sitios[sitio].apt.salas:
		mapa.vistas[s.id] = true
		mapa.niebla[s.id] = 0.0
	mapa.actualizar_niebla(0.0)
	johnny.position = mueble.position + Vector2(0, 20)
	johnny.get_node("Camara").reset_smoothing()
	mochila.clear()
	await get_tree().create_timer(0.6, false).timeout
	var zona: Area2D = mueble.get_node("Zona")
	print("Muebles materiales · %s: contorno con Johnny delante %s (esperado: true)" % [mueble.datos.tipo, zona.contorno.visible])
	Captura.foto("captura-mueble-contorno.png")
	# se abre con E; si sale vacío, se cierra a mano y otra vez (hasta 30), para ver un material (sin imán, para que se
	# quede en el suelo y salga en la foto)
	var iman: float = johnny.stats.iman
	johnny.stats.iman = 0.0
	var vacios := 0
	var piezas: Array = []
	for intento in 30:
		mueble.datos.abierto = false
		pulsar_accion("usar", true)
		await get_tree().physics_frame
		pulsar_accion("usar", false)
		if intento == 0:   # el nombre de lo que da, encima de Johnny (17 nov)
			await get_tree().create_timer(0.25, false).timeout
			var avisos := johnny.get_parent().get_children().filter(func(c): return c is Label and c.modulate.a > 0.0 and c.size.y > 30)
			print("Muebles materiales · aviso encima de Johnny: %s (esperado: VACÍO o el nombre del material en mayúsculas)" % [avisos.map(func(c): return c.text)])
			Captura.foto("captura-mueble-aviso.png")
		johnny.position = mueble.position + Vector2(140, 60)   # apartado, para que el material se quede en el suelo
		await get_tree().create_timer(0.15, false).timeout
		piezas = mapa.cosas.get_children().filter(func(c): return c.get("icono") is Texture2D \
			and c.icono.resource_path.contains("obj-pieza") and not c.is_queued_for_deletion())
		if not piezas.is_empty():
			break
		vacios += 1
		if vacios == 1:
			await get_tree().create_timer(0.2, false).timeout
			Captura.foto("captura-mueble-vacio.png")
		johnny.position = mueble.position + Vector2(0, 20)
		await get_tree().create_timer(0.3, false).timeout
	await get_tree().create_timer(0.8, false).timeout
	print("Muebles materiales · vacíos antes del primer material %d · materiales en el suelo %d (esperado: 1) · %s" % [
		vacios, piezas.size(), piezas[0].icono.resource_path.get_file() if piezas else "-"])
	print("Muebles materiales · abierto %s (esperado: true) · contorno %s (esperado: false)" % [mueble.datos.abierto, zona.contorno.visible])
	Captura.foto("captura-mueble-material.png")
	# ya abierto: delante otra vez, E no lo vuelve a abrir
	johnny.position = mueble.position + Vector2(0, 20)
	# solo queda sin ver el tutorial de los materiales (si no, sale antes otro, como el de cambiar de arma)
	Tutoriales.olvidar()
	for id in Tutoriales.LISTA:
		if id != "piezas":
			Tutoriales.apuntar(id)
	tutoriales_prueba = true
	# (desde aquí, relojes que corren también en pausa: si Johnny pisa el material, el tutorial para el juego)
	await get_tree().create_timer(0.3).timeout
	var antes := piezas.size()
	pulsar_accion("usar", true)
	await get_tree().physics_frame
	pulsar_accion("usar", false)
	await get_tree().create_timer(0.3).timeout
	var ahora: int = mapa.cosas.get_children().filter(func(c): return c.get("icono") is Texture2D \
		and c.icono.resource_path.contains("obj-pieza") and not c.is_queued_for_deletion()).size()
	print("Muebles materiales · al pulsar E otra vez, materiales en el suelo %d (esperado: %d o menos)" % [ahora, antes])
	# a coger el material: sale el tutorial
	johnny.stats.iman = iman
	if piezas:
		johnny.position = piezas[0].position
	await get_tree().create_timer(1.0).timeout
	var ventana: Tutorial = null
	for h in get_children():
		if h is Tutorial and not h.is_queued_for_deletion():
			ventana = h
	print("Muebles materiales · en la mochila %s · tutorial: %s (esperado: una pieza_* y piezas)" % [mochila, ventana.id if ventana else "ninguno"])
	Captura.foto("captura-mueble-tutorial.png")
	get_tree().quit()


# Con "--captura --comida" (M124, 16 nov): la comida favorita de los supervivientes. Con la médica y el policía viviendo
# en los trasteros: cuántas neveras y encimeras se abren en la planta; delante de una, su contorno, y con E suelta una
# comida (la manzana o el dónut; si sale vacía, se cierra a mano y otra vez: captura-comida-nevera.png) y su tutorial
# (captura-comida-tutorial.png). Luego en los trasteros: delante de la médica, sin su manzana, «¿NO TENDRÁS POR AHÍ UNA MANZANA?» en blanco
# (captura-comida-debil.png); con el dónut en la mochila, el policía se lo come y te acompaña
# (captura-comida-acompana.png); y con la manzana en el baúl, la médica (y el policía vuelve a su trastero). Al final, el
# guardado como estaba
# --charla (17 nov): en los trasteros, el contorno amarillo del vecino con Johnny delante y la ventana de su vida al pulsar
# la E: con la comida en amarillo, «Seguir» y «Dar de comer» (apagado sin su comida; con ella, te acompaña)
func probar_charla() -> void:
	var g := Guardado.cargar()
	var antes := [g.rescatados.duplicate(), g.acompanante, g.baul.duplicate()]
	Guardado.cambiar(func(x):
		x.rescatados = ["policia", "tecnico", "limpiadora"]
		x.acompanante = ""
		x.baul.erase("donut")
		x.baul.erase("energetica"))
	mochila.clear()
	await montar(planta.viviendas, 0, false)
	var sup: Supervivientes = supervivientes
	var policia: Aliado = sup.vecinos.filter(func(v): return v.def.id == "policia")[0]
	var tecnico: Aliado = sup.vecinos.filter(func(v): return v.def.id == "tecnico")[0]
	var zona: Area2D = policia.get_node("Zona")
	print("Charla · lejos del policía: contorno %s (esperado: false)" % zona.contorno.visible)
	await sup.arrimarse(policia)
	johnny.position = policia.position + (johnny.position - policia.position).normalized() * 60.0   # (que no le tape)
	await get_tree().create_timer(0.2, false).timeout
	print("Charla · delante del policía: contorno %s, mismo fotograma %s (esperado: true, true)" % [zona.contorno.visible,
		zona.contorno.frame == policia.sprite.frame and zona.contorno.animation == policia.sprite.animation])
	Captura.foto("captura-charla-contorno.png")
	# sin su dónut: «Dar de comer», apagado, y la nota de dónde sale
	await sup.usar_delante()
	await get_tree().create_timer(0.7, true).timeout   # (los botones se encienden a las 0,6 s)
	print("Charla · el policía sin dónut: ventana %s · título «%s» · el dónut en amarillo %s · apagado %s · nota «%s» · juego parado %s" % [
		sup.charla != null, sup.charla.titulo if sup.charla else "", sup.charla.texto.contains("[color=") if sup.charla else false,
		sup.charla.apagado(1) if sup.charla else false, sup.charla.nota if sup.charla else "", get_tree().paused])
	print("        (esperado: true, Policía, true, true, No llevas su comida favorita..., true)")
	Captura.foto("captura-charla-sin-comida.png")
	await sup.responder(0)
	print("Charla · tras «Seguir»: ventana %s · juego parado %s · acompaña '%s' (esperado: false, false, '')" % [
		sup.charla != null, get_tree().paused, Guardado.cargar().acompanante])
	# con su bebida energética en la mochila: «Dar de comer» encendido y te acompaña
	mochila.append("energetica")
	await sup.arrimarse(tecnico)
	await sup.usar_delante()
	await get_tree().create_timer(0.7, true).timeout
	print("Charla · el técnico con su bebida: apagado %s · nota «%s» (esperado: false, '')" % [
		sup.charla.apagado(1) if sup.charla else true, sup.charla.nota if sup.charla else "?"])
	Captura.foto("captura-charla-con-comida.png")
	await sup.responder(1)
	await get_tree().create_timer(0.4, false).timeout
	print("Charla · tras «Dar de comer»: acompaña '%s' · mochila %s · contorno del técnico %s (esperado: tecnico, [], false)" % [
		Guardado.cargar().acompanante, mochila, tecnico.get_node("Zona").contorno.visible])
	# los textos de todos, con su comida entre asteriscos (la que sale en amarillo)
	var mal := Supervivientes.DATOS.keys().filter(func(id): return Supervivientes.VIDAS.get(id, "").count("*") != 2)
	print("Charla · vidas sin su comida entre dos asteriscos: %s (esperado: [])" % [mal])
	Guardado.cambiar(func(x):
		x.rescatados = antes[0]
		x.acompanante = antes[1]
		x.baul = antes[2])
	get_tree().quit()


func probar_comida() -> void:
	var g := Guardado.cargar()
	var antes := [g.rescatados.duplicate(), g.acompanante, g.baul.duplicate()]
	Guardado.cambiar(func(x):
		x.rescatados = ["policia", "medico"]
		x.acompanante = ""
		x.baul.erase("manzana")
		x.baul.erase("donut"))
	var cuantos := 0
	var sitio := -1
	for j in planta.sitios.size():
		for m in planta.sitios[j].get("muebles", []):
			if m.tipo in Objetos.MUEBLES_CON_COMIDA:
				cuantos += 1
				if sitio < 0 and m.lado == "arriba":
					sitio = j
	print("Comida · en esta planta, neveras y encimeras %d (con un 35 %% de comida, unas %d)" % [cuantos, roundi(cuantos * Objetos.COMIDA_MUEBLE)])
	var salidas := []
	for i in 400:
		var c := Objetos.comida_de_mueble()
		if c != "":
			salidas.append(c)
	print("Comida · de 400 aperturas, con comida %d (esperado: unas 140) · solo dónut y manzana %s (esperado: true)" % [
		salidas.size(), salidas.all(func(c): return c in ["donut", "manzana"])])
	if sitio < 0:
		print("Comida · no hay ninguna nevera ni encimera en la pared de arriba")
		get_tree().quit()
		return
	await montar(sitio, 0, false)
	for z in get_tree().get_nodes_in_group("zombis"):
		z.queue_free()
	var mueble: Node2D = null
	for m in mapa.muebles:
		if m.datos.tipo in Objetos.MUEBLES_CON_COMIDA and m.datos.lado == "arriba":
			mueble = m
			break
	for s in planta.sitios[sitio].apt.salas:
		mapa.vistas[s.id] = true
		mapa.niebla[s.id] = 0.0
	mapa.actualizar_niebla(0.0)
	johnny.position = mueble.position + Vector2(0, 20)
	johnny.get_node("Camara").reset_smoothing()
	mochila.clear()
	await get_tree().create_timer(0.6, false).timeout
	var zona: Area2D = mueble.get_node_or_null("Zona")
	print("Comida · %s: zona %s, contorno con Johnny delante %s (esperado: true, true)" % [mueble.datos.tipo, zona != null,
		zona.contorno.visible if zona and zona.contorno else false])
	var iman: float = johnny.stats.iman
	johnny.stats.iman = 0.0
	var vacios := 0
	var comidas: Array = []
	for intento in 30:
		mueble.datos.abierto = false
		pulsar_accion("usar", true)
		await get_tree().physics_frame
		pulsar_accion("usar", false)
		johnny.position = mueble.position + Vector2(140, 60)   # apartado, para que la comida se quede en el suelo
		await get_tree().create_timer(0.15, false).timeout
		comidas = mapa.cosas.get_children().filter(func(c): return c.get("icono") is Texture2D \
			and Objetos.COMIDAS.any(func(id): return c.icono.resource_path.ends_with("obj-%s.png" % id)) and not c.is_queued_for_deletion())
		if not comidas.is_empty():
			break
		vacios += 1
		johnny.position = mueble.position + Vector2(0, 20)
		await get_tree().create_timer(0.3, false).timeout
	await get_tree().create_timer(0.5, false).timeout
	print("Comida · vacías antes de la primera %d · en el suelo %s (esperado: obj-donut u obj-manzana)" % [vacios,
		comidas.map(func(c): return c.icono.resource_path.get_file())])
	Captura.foto("captura-comida-nevera.png")
	# su tutorial (sale al abrir la primera que la tiene: partida.abrir_mueble)
	Tutoriales.olvidar()
	for id in Tutoriales.LISTA:
		if id != "comida":
			Tutoriales.apuntar(id)
	tutoriales_prueba = true
	tutorial("comida")
	await get_tree().create_timer(1.0, true).timeout
	var ventana: Tutorial = null
	for h in get_children():
		if h is Tutorial and not h.is_queued_for_deletion():
			ventana = h
	print("Comida · tutorial: %s (esperado: comida)" % [ventana.id if ventana else "ninguno"])
	Captura.foto("captura-comida-tutorial.png")
	if ventana:
		ventana.cerrar()
	await get_tree().create_timer(0.5, true).timeout
	johnny.stats.iman = iman
	# en los trasteros
	mochila.clear()
	await montar(planta.viviendas, 0, false)
	var sup: Supervivientes = supervivientes
	var medica: Aliado = sup.vecinos.filter(func(v): return v.def.id == "medico")[0]
	var policia: Aliado = sup.vecinos.filter(func(v): return v.def.id == "policia")[0]
	await sup.arrimarse(medica)
	await sup.usar_delante()
	print("Comida · la médica sin su manzana: charla %s · «Dar de comer» apagado %s (esperado: true, true)" % [
		sup.charla != null, sup.charla.apagado(1) if sup.charla else false])
	Captura.foto("captura-comida-debil.png")
	await sup.responder(1)   # (apagado: no hace nada más que cerrarla)
	print("Comida · la médica, tras «Dar de comer» sin manzana: acompaña '%s' (esperado: '')" % Guardado.cargar().acompanante)
	mochila.append("donut")
	await sup.arrimarse(policia)
	await sup.usar_delante()
	await sup.responder(1)
	await get_tree().create_timer(0.4, false).timeout
	print("Comida · el policía con el dónut en la mochila: acompaña '%s' · equipo %s · mochila %s (esperado: policia, [Policía], [])" % [
		Guardado.cargar().acompanante, sup.equipo.map(func(a): return a.def.nombre), mochila])
	Captura.foto("captura-comida-acompana.png")
	Guardado.cambiar(func(x): x.baul["manzana"] = 1)
	await sup.arrimarse(medica)
	await sup.usar_delante()
	await sup.responder(1)
	print("Comida · la médica con la manzana en el baúl: acompaña '%s' · manzanas en el baúl %d · el policía, en «%s» (esperado: medico, 0, Policía)" % [
		Guardado.cargar().acompanante, int(Guardado.cargar().baul.get("manzana", 0)), mapa.nombre_zona(mapa.zona_en(policia.position))])
	Guardado.cambiar(func(x):
		x.rescatados = antes[0]
		x.acompanante = antes[1]
		x.baul = antes[2])
	get_tree().quit()


# Con "--captura --edificio centro --rodear-muebles" (19 nov, el dueño): en la sala de venta de la tienda de ropa (--tipo X, otra
# tienda), normal e inversa, que a cada mueble suelto (el que no está pegado a una pared) se llega por sus cuatro lados, para
# rodearlo, y que no hay rincones encerrados entre muebles donde quedarse atascado. Se mira con el cuerpo de Johnny (un círculo de
# 18 de radio) en una rejilla de 8 en 8 unidades: los puntos donde cabe, y cuáles se alcanzan andando desde la entrada. Al final,
# «Rodear: TODO BIEN» o los fallos, y una foto de cada una con los rincones encerrados en rojo (captura-rodear-<tipo>-<lado>.png)
const RODEAR_PASO := 8.0
const RODEAR_RADIO := 18.0

func probar_rodear_muebles() -> void:
	var args := OS.get_cmdline_user_args()
	var tipo: String = args[args.find("--tipo") + 1] if "--tipo" in args else "ropa"
	# (--uso X: otra sala de la tienda en vez de la de venta, como la rebotica de la farmacia; 24 nov)
	var uso: String = args[args.find("--uso") + 1] if "--uso" in args else "tienda"
	var fallos := 0
	for lado in ["abajo", "arriba"]:
		var hallada := {}
		for i in 200:
			Planta.semilla = 3000 + i
			var num := 1 + i % 4
			var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
			for idx in p.sitios.size():
				if p.sitios[idx].get("tienda", "") == tipo and p.sitios[idx].tipo != "jefe" and p.sitios[idx].apt.entrada.lado == lado:
					hallada = {"semilla": 3000 + i, "num": num, "idx": idx}
					break
			if not hallada.is_empty():
				break
		if hallada.is_empty():
			print("Rodear %s (puerta %s): no sale en ninguna planta" % [tipo, lado])
			fallos += 1
			continue
		Planta.semilla = hallada.semilla
		nueva_planta(hallada.num)
		Planta.semilla = 0
		var sitio: Dictionary = planta.sitios[hallada.idx]
		sitio.limpio = true
		await montar(hallada.idx, 0, false)
		await get_tree().create_timer(0.4).timeout
		var sala: Dictionary = {}
		for s in sitio.apt.salas:
			if s.uso == uso:
				sala = s
		# los puntos de la sala de venta donde cabe Johnny
		var espacio: PhysicsDirectSpaceState2D = johnny.get_world_2d().direct_space_state
		var consulta := PhysicsShapeQueryParameters2D.new()
		var circulo := CircleShape2D.new()
		circulo.radius = RODEAR_RADIO
		consulta.shape = circulo
		consulta.collision_mask = johnny.collision_mask
		consulta.exclude = [johnny.get_rid()]
		var cabe := {}
		var ancho := int(sitio.ancho / RODEAR_PASO)
		var alto := int(sitio.alto / RODEAR_PASO)
		for gy in alto:
			for gx in ancho:
				var q := Vector2((gx + 0.5) * RODEAR_PASO, (gy + 0.5) * RODEAR_PASO)
				if mapa.zona_en(q) != sala.id:
					continue
				consulta.transform = Transform2D(0.0, q)
				if espacio.intersect_shape(consulta, 1).is_empty():
					cabe[Vector2i(gx, gy)] = true
		# los que se alcanzan andando desde la entrada (el punto donde cabe más cerca de Johnny, que entra por ella)
		var inicio := Vector2i(-1, -1)
		var mejor := INF
		for k in cabe:
			var d: float = ((Vector2(k) + Vector2(0.5, 0.5)) * RODEAR_PASO).distance_to(johnny.global_position)
			if d < mejor:
				mejor = d
				inicio = k
		var llega := {inicio: true}
		var cola: Array = [inicio]
		while not cola.is_empty():
			var k: Vector2i = cola.pop_back()
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var n: Vector2i = k + d
				if cabe.has(n) and not llega.has(n):
					llega[n] = true
					cola.append(n)
		# los muebles sueltos de la sala de venta: los que tienen sala por sus cuatro lados (a 24 de cada borde)
		var sueltos := []
		for m in mapa.muebles:
			var forma: CollisionShape2D = null
			for h in m.get_children():
				if h is CollisionShape2D:
					forma = h
			if forma == null:
				continue
			var tam: Vector2 = (forma.shape as RectangleShape2D).size
			var caja := Rect2(m.global_position + forma.position - tam / 2.0, tam)
			if mapa.zona_en(caja.get_center()) != sala.id:
				continue
			var suelto := true
			for q in [Vector2(caja.get_center().x, caja.position.y - 24), Vector2(caja.get_center().x, caja.end.y + 24),
					Vector2(caja.position.x - 24, caja.get_center().y), Vector2(caja.end.x + 24, caja.get_center().y)]:
				if mapa.zona_en(q) != sala.id:
					suelto = false
			if suelto:
				sueltos.append({"tipo": m.datos.tipo, "caja": caja})
		# los que están tan juntos que Johnny no pasa entre ellos (menos de su ancho, 36), un solo bloque: se rodean juntos
		var bloques := []
		for s in sueltos:
			var junto: Array = bloques.filter(func(b): return b.any(func(o): return o.caja.grow(RODEAR_RADIO).intersects(s.caja.grow(RODEAR_RADIO))))
			var nuevo := [s]
			for b in junto:
				nuevo += b
				bloques.erase(b)
			bloques.append(nuevo)
		for b in bloques:
			var caja: Rect2 = b[0].caja
			for o in b:
				caja = caja.merge(o.caja)
			var nombre: String = " + ".join(b.map(func(o): return o.tipo))
			# por cada lado, algún punto alcanzable pegado a él (a menos de 34 del borde, a lo largo de todo el lado)
			var sin_llegar := []
			for l in ["arriba", "abajo", "izquierda", "derecha"]:
				var hay := false
				for k in llega:
					var q := (Vector2(k) + Vector2(0.5, 0.5)) * RODEAR_PASO
					var dentro: bool
					match l:
						"arriba":
							dentro = q.x > caja.position.x and q.x < caja.end.x and q.y < caja.position.y and q.y > caja.position.y - RODEAR_RADIO - 16
						"abajo":
							dentro = q.x > caja.position.x and q.x < caja.end.x and q.y > caja.end.y and q.y < caja.end.y + RODEAR_RADIO + 16
						"izquierda":
							dentro = q.y > caja.position.y and q.y < caja.end.y and q.x < caja.position.x and q.x > caja.position.x - RODEAR_RADIO - 16
						_:
							dentro = q.y > caja.position.y and q.y < caja.end.y and q.x > caja.end.x and q.x < caja.end.x + RODEAR_RADIO + 16
					if dentro:
						hay = true
						break
				if not hay:
					sin_llegar.append(l)
			var juntos := " (juntos: Johnny no pasa entre ellos)" if b.size() > 1 else ""
			if sin_llegar.is_empty():
				print("Rodear %s (puerta %s): %s se rodea%s" % [tipo, lado, nombre, juntos])
			else:
				fallos += 1
				print("Rodear %s (puerta %s): FALLO %s en (%d, %d)%s: no se llega por %s" % [tipo, lado, nombre, caja.get_center().x,
					caja.get_center().y, juntos, ", ".join(sin_llegar)])
		# los rincones encerrados: grupos de puntos donde cabe Johnny pero a los que no se llega
		var vistos := {}
		var rincones := []
		for k in cabe:
			if llega.has(k) or vistos.has(k):
				continue
			var grupo := [k]
			vistos[k] = true
			var i := 0
			while i < grupo.size():
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var n: Vector2i = grupo[i] + d
					if cabe.has(n) and not llega.has(n) and not vistos.has(n):
						vistos[n] = true
						grupo.append(n)
				i += 1
			rincones.append(grupo)
		for g in rincones:
			fallos += 1
			var centro := Vector2.ZERO
			for k in g:
				centro += (Vector2(k) + Vector2(0.5, 0.5)) * RODEAR_PASO
			centro /= g.size()
			print("Rodear %s (puerta %s): FALLO rincón encerrado de %d puntos en (%d, %d)" % [tipo, lado, g.size(), centro.x, centro.y])
		print("Rodear %s (puerta %s): %d muebles sueltos (%d bloques), %d puntos donde cabe Johnny, %d alcanzables, %d rincones encerrados" % [
			tipo, lado, sueltos.size(), bloques.size(), cabe.size(), llega.size(), rincones.size()])
		# la foto, con los rincones encerrados en rojo
		var marcas := Node2D.new()
		marcas.z_index = 100
		marcas.draw.connect(func():
			for g in rincones:
				for k in g:
					marcas.draw_rect(Rect2(Vector2(k) * RODEAR_PASO, Vector2(RODEAR_PASO, RODEAR_PASO)), Color(1, 0, 0, 0.6)))
		mapa.add_child(marcas)
		johnny.position = Vector2(sitio.ancho / 2.0, sitio.alto / 2.0)
		await foto_entera(sitio, "captura-rodear-%s-%s.png" % [tipo, lado])
		marcas.queue_free()
	if fallos > 0:   # (así tools/antes_de_version.py la da por mala)
		Captura.fallar("Rodear: %d FALLOS (mira las líneas de «FALLO» de más arriba)" % fallos)
		return
	print("Rodear: TODO BIEN")
	get_tree().quit()


# Con "--captura --edificio centro --dependientas" (19 nov, el dueño: «en todas las tiendas de ropa habrá una dependienta»): en 200
# plantas sorteadas, cuántas dependientas tiene cada tienda de ropa (esperado: siempre una) y, para comparar, las demás tiendas
# (como mucho una, a suertes). Falla (código 1) si alguna tienda de ropa no tiene justo una. Y fotos de una tienda de ropa con sus
# zombis y la dependienta rodeada (captura-dependienta-tienda.png y -cerca.png). Luego se cierra
func probar_dependientas() -> void:
	var ropa := {}
	var otras := {}
	for i in 200:
		Planta.semilla = 7000 + i
		var num := 1 + i % 4
		var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
		for s in p.sitios:
			if s.get("tienda", "") == "" or not s.has("zombis") or s.tipo == "jefe":   # (la del jefe, sin zombis de los de siempre)
				continue
			var n: int = s.zombis.filter(func(z): return z.tipo == "dependienta").size()
			var cuenta: Dictionary = ropa if s.tienda == "ropa" else otras
			cuenta[n] = cuenta.get(n, 0) + 1
	Planta.semilla = 0
	print("Dependientas en las tiendas de ropa (cuántas tiendas con 0, 1, 2...): %s (esperado: todas con 1)" % ropa)
	print("Dependientas en las demás tiendas: %s (como mucho 1, a suertes)" % otras)
	if ropa.is_empty() or ropa.keys() != [1]:
		Captura.fallar("alguna tienda de ropa no tiene justo una dependienta: %s" % ropa)
		return
	# y una tienda de ropa entera con sus zombis dormidos y la dependienta rodeada en amarillo (captura-dependienta-tienda.png; el
	# recorte de cerca, captura-dependienta-cerca.png)
	for i in 200:
		Planta.semilla = 7000 + i
		var num := 1 + i % 4
		var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
		var idx := -1
		for k in p.sitios.size():
			if p.sitios[k].get("tienda", "") == "ropa" and p.sitios[k].tipo != "jefe" and p.sitios[k].apt.entrada.lado == "abajo":
				idx = k
		if idx < 0:
			continue
		nueva_planta(num)
		Planta.semilla = 0
		await montar(idx, 0, false)
		await get_tree().create_timer(0.4).timeout
		var sitio: Dictionary = planta.sitios[idx]
		var ella: Node2D = null
		for z in get_tree().get_nodes_in_group("zombis"):
			if z.get_script().resource_path.ends_with("zombi_dependienta.gd"):
				ella = z
		if ella == null:
			Captura.fallar("la tienda de ropa montada no tiene dependienta")
			return
		var aro := Node2D.new()
		aro.z_index = 100
		aro.draw.connect(func(): aro.draw_arc(ella.global_position + Vector2(0, -50), 75.0, 0.0, TAU, 48, Color(1, 0.85, 0.1), 4.0))
		mapa.add_child(aro)
		for p2 in mapa.puertas:
			johnny.position = p2.position + Vector2(0, -90)
		await foto_entera(sitio, "captura-dependienta-tienda.png")
		aro.queue_free()
		# de cerca: la cámara encima de ella (Johnny lejos, en la entrada: sigue dormida)
		var camara: Camera2D = johnny.get_node("Camara")
		$Pantalla.hide()
		Temblor.desplazamiento = ella.global_position + Vector2(0, -40) - johnny.position
		camara.reset_smoothing()
		Luz.apagada = not Luz.apagada
		await get_tree().create_timer(0.6).timeout
		Captura.foto("captura-dependienta-cerca.png")
		Luz.apagada = not Luz.apagada
		Temblor.desplazamiento = Vector2.ZERO
		$Pantalla.show()
		print("Dependientas: foto de la tienda %d de la planta %d (semilla %d), ella en (%d, %d)" % [idx, num, 7000 + i,
			ella.global_position.x, ella.global_position.y])
		break
	print("Dependientas: TODO BIEN")
	get_tree().quit()


# Con "--captura --edificio torre --rrhh-partida" (31 dic): la secretaria y Recursos Humanos en la partida. A quién le toca según los
# que falten, su planta (la 14, la primera), entrar desde el pasillo por su puerta y que empiece la escena; ya rescatada, la sala a sorteo,
# con sus durmientes y sin escena; y el logro «Horas extra» al tener a los tres. (Las plantas al azar, en --rrhh --lo-demas)
func probar_rrhh_partida() -> void:
	johnny.invencible = true
	johnny.modo = "quieto"
	var toca := func(rescatados: Array) -> String:
		Guardado.cambiar(func(g):
			g.rescatados = rescatados
			g.acompanante = ""
			g.cinematicas = []
			g.tutoriales = Tutoriales.LISTA.keys())
		supervivientes.rescate = {}
		supervivientes.elegir()
		return supervivientes.rescate.get("def", {}).get("id", "")
	# con los tres por rescatar, a sorteo
	var salen := {}
	for i in 60:
		var id: String = toca.call([])
		salen[id] = salen.get(id, 0) + 1
	print("Recursos Humanos en la partida: con los tres por rescatar salen %s, de 60" % [salen])
	if salen.size() != 3 or salen.has(""):
		Captura.fallar("Recursos Humanos en la partida: el sorteo de los tres")
		return
	# solo queda ella: en la primera planta
	var quien: String = toca.call(["programador", "limpiadora"])
	if quien != "recepcionista" or supervivientes.rescate.planta != 1 or "rrhh" in Planta.sueltas:
		Captura.fallar("Recursos Humanos en la partida: toca «%s», sueltas %s" % [quien, Planta.sueltas])
		return
	nueva_planta(1)
	planta.cientifico = {}
	planta.sitios[0].limpio = true
	await montar(0, 0, false)
	var suya: Array = mapa.puertas.filter(func(p): return planta.sitios[0].salidas[p.indice].get("a", 0) == planta.superviviente.sitio)
	if suya.size() != 1:
		Captura.fallar("Recursos Humanos en la partida: %d puertas suyas en el pasillo" % suya.size())
		return
	johnny.position = suya[0].position + Vector2(0, 60)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.8).timeout
	Captura.foto("captura-rrhh-puerta.png")
	cruzar(suya[0].indice)
	await get_tree().create_timer(2.0).timeout
	var aporrean: int = supervivientes.huida.aporrean.size()
	print("Recursos Humanos en la partida: en «%s», es la suya %s, aporrean %d (esperado: rrhh, true, 10)" % [planta.sitios[aqui].tienda,
		supervivientes.huida.es_aqui(), aporrean])
	if not supervivientes.huida.es_aqui() or aporrean != 10:
		Captura.fallar("Recursos Humanos en la partida: la escena")
		return
	supervivientes.huida.soltar()
	johnny.escena = false
	# ya rescatados los tres: el logro, y su sala en el sorteo con la oficina llena y sin escena
	quien = toca.call(["programador", "limpiadora", "recepcionista"])
	var logro: Dictionary = Logros.LISTA.filter(func(l): return l.id == "horas_extra")[0]
	Guardado.cambiar(func(g):
		g.logros = {}
		for a in Logros.AYUDAS:   # (con ellas no hay logros)
			g.ajustes[a] = false)
	logros.repasar = true   # (apagado en las pruebas)
	logros.con_ayudas = false
	logros.revisar()
	logros.repasar = false
	print("Recursos Humanos en la partida: toca «%s», sueltas %s · Horas extra %d de %d, conseguido %s" % [quien, Planta.sueltas,
		Logros.hecho(logro, Guardado.cargar()), Logros.meta(logro), Guardado.cargar().logros.has("horas_extra")])
	if quien != "" or not "rrhh" in Planta.sueltas or not Guardado.cargar().logros.has("horas_extra"):
		Captura.fallar("Recursos Humanos en la partida: con los tres rescatados")
		return
	var con := {}
	var buena := []
	for num in [1, 2, 3, 4]:
		for i in 24:
			Planta.semilla = 8300 + i * 13
			var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
			for k in p.sitios.size():
				if p.sitios[k].get("tienda", "") == "rrhh":
					con[num] = con.get(num, 0) + 1
					buena = [num, Planta.semilla, k]
					if p.sitios[k].zombis.is_empty() or p.sitios[k].get("fuga", false):
						Captura.fallar("Recursos Humanos en la partida: suelta y vacía")
						return
	print("Recursos Humanos en la partida, suelta: sale %s, de 24 en cada una" % [con])
	if con.size() != 4:
		Captura.fallar("Recursos Humanos en la partida: no sale en todas las plantas")
		return
	Planta.semilla = buena[1]
	nueva_planta(buena[0])
	Planta.semilla = 0
	planta.cientifico = {}
	await montar(buena[2], 0, false)
	await get_tree().create_timer(0.6).timeout
	var hay: Array = get_tree().get_nodes_in_group("zombis")
	print("Recursos Humanos en la partida, suelta: %d durmientes, escena %s, ella tras el cristal %s (esperado: varios, false, false)" % [hay.size(),
		supervivientes.huida.es_aqui(), supervivientes.huida.cristal.ella])
	Captura.foto("captura-rrhh-suelta.png")
	if hay.is_empty() or supervivientes.huida.es_aqui() or supervivientes.huida.cristal.ella or not supervivientes.huida.aporrean.is_empty():
		Captura.fallar("Recursos Humanos en la partida: suelta")
		return
	print("Recursos Humanos en la partida: TODO BIEN")
	get_tree().quit()


# Con "--captura --edificio torre --rrhh": la secretaria (supervivientes/huida.gd). Con --persecucion, las cuatro plantas: la cristalera, los
# que la aporrean y van a por Johnny, su puerta, cómo se escapa, sus tres escondites (sin nadie dentro y cerrados hasta limpiar) y que al
# final se una. Con --muebles, solo las fotos de sus seis estancias. Con --lo-demas, perderla si no se la encuentra, 80 plantas (--desde N: otras) con sus noticias y su página, y la durabilidad
func probar_huida() -> void:
	Guardado.cambiar(func(g):
		g.tutoriales = Tutoriales.LISTA.keys()
		g.cinematicas = [])
	var args := OS.get_cmdline_user_args()
	johnny.invencible = true
	if "--muebles" in args:
		await probar_sala_normal("rrhh", 6)
		return
	if "--puestos" in args:
		await probar_noticias_rrhh()
		return
	if not "--lo-demas" in args:
		if not await probar_persecucion():
			return
	if not "--persecucion" in args:
		if not await probar_huida_lo_demas():
			return
	print("Secretaria: TODO BIEN")
	get_tree().quit()


# Con --rrhh --puestos: las noticias en los puestos de la oficina general: que salgan en uno y una foto suya, encendido
func probar_noticias_rrhh() -> void:
	await ir_a_sala_de_torre("rrhh")
	var sitio: Dictionary = planta.sitios[aqui]
	for s in planta.sitios:
		if s.has("tele") and s != sitio:
			s.erase("tele")
	if not sitio.has("tele"):
		Planta.tele_de_la_planta(planta, [aqui], RandomNumberGenerator.new())
	planta.cientifico = {}
	supervivientes.huida.soltar()
	sitio.tele.estado = "encendida"
	sitio.fuga = false
	sitio.zombis = []
	sitio.limpio = true
	olvidar_mapa(aqui)
	await montar(aqui, 0, false)
	for z in get_tree().get_nodes_in_group("zombis"):
		z.queue_free()
	var puesto: Array = sitio.muebles.filter(func(m): return m.get("tele", false))
	print("Noticias: puestos con noticias %d (esperado: 1)" % puesto.size())
	johnny.position = Vector2(puesto[0].x, puesto[0].y + 90.0)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(1.0).timeout
	Captura.foto("captura-huida-noticias.png")
	if puesto.size() != 1:
		Captura.fallar("los puestos de Recursos Humanos no dan las noticias")
		return
	get_tree().quit()


func matar_a_todos() -> void:
	for vuelta in 12:
		var quedan := get_tree().get_nodes_in_group("zombis").filter(func(z): return z.estado != "muerto")
		if quedan.is_empty():
			break
		for z in quedan:
			z.recibir_golpe(9999, Vector2(0, 60))
		await get_tree().create_timer(0.25).timeout
	await get_tree().create_timer(1.3).timeout


func probar_persecucion() -> bool:
	var h: Huida = supervivientes.huida
	var camara: Camera2D = johnny.get_node("Camara")
	await ir_con_la_secretaria()   # (como el botón del panel de pruebas)
	planta.cientifico = {}
	var sitio: Dictionary = planta.sitios[aqui]
	var visitadas := []
	# la cristalera
	await get_tree().create_timer(0.5).timeout
	var bien: bool = h.aporrean.size() == Huida.PUESTOS.size() and cerrada and supervivientes.encerrado() and not sitio.limpio
	await get_tree().create_timer(2.0).timeout
	Captura.foto("captura-huida-1-cristal.png")
	var vio: bool = h.cristal.ella and not h.aporrean.is_empty()
	await get_tree().create_timer(2.4).timeout
	Captura.foto("captura-huida-1-llama.png")
	await get_tree().create_timer(1.6).timeout
	Captura.foto("captura-huida-1-van.png")
	print("Cristalera: aporrean %d y se la ve %s · grietas %d · luego van a por él %s · hay %d durmientes" % [Huida.PUESTOS.size(), vio, h.cristal.grietas.size(),
		h.aporrean.is_empty(), get_tree().get_nodes_in_group("zombis").size()])
	bien = bien and vio and h.aporrean.is_empty() and not johnny.escena and supervivientes.encerrado()
	for num in [1, 2, 3, 4]:
		if num > 1:
			await ir_con_la_secretaria()
			if planta.num != num:
				Captura.fallar("el botón de la secretaria no lleva a su planta")
				return false
			sitio = planta.sitios[aqui]
			await get_tree().create_timer(0.6).timeout
		planta.cientifico = {}
		visitadas.append(sitio.tienda)
		var sup: Dictionary = planta.superviviente
		var suya: int = sup.sala
		var hojas: Array = mapa.hojas.filter(func(x): return suya in [x.hueco.a, x.hueco.b])
		var dentro := get_tree().get_nodes_in_group("zombis").filter(func(z): return mapa.zona_en(z.position) == suya).size()
		var sup_bien: bool = sup.activo and supervivientes.encerrado() and dentro == 0 and hojas.all(func(x): return x.bloqueada) \
			and mapa.zona_en(supervivientes.npc.position) == suya and sitio.apt.salas[suya].uso != "tienda"
		print("Planta %d: en «%s», %s · encerrada %s · otras puertas bloqueadas %d · durmientes con ella %d" % [Planta.numero_torre(num), sitio.nombre,
			sitio.apt.salas[suya].nombre, supervivientes.encerrado(), hojas.size(), dentro])
		if sitio.get("fuga", false):   # (el animalario, hasta su cinemática: aquí, sus ratas como si ya hubiera pasado)
			sitio.fuga = false
			for r in preload("res://scripts/peligros/terrario_reina.gd").obreras(sitio):
				sup_bien = sup_bien and mapa.zona_en(r.pos) != suya
				meter_zombi(r.tipo, r.pos)
		johnny.position = mapa.puertas[0].llegada()
		await matar_a_todos()
		for i in 60:
			if sitio.limpio and not supervivientes.encerrado():
				break
			await get_tree().create_timer(0.1).timeout
		await get_tree().create_timer(0.8).timeout
		sup_bien = sup_bien and sitio.limpio and not supervivientes.encerrado() and hojas.all(func(x): return not x.bloqueada)
		# arrimarse
		var ella: Aliado = supervivientes.npc
		# (hacia el medio de su habitación: pegada a la pared, Johnny caía en la de al lado y ella no se asustaba)
		var medio: float = (sitio.apt.salas[suya].c0 + sitio.apt.salas[suya].ancho / 2.0) * 32.0
		johnny.position = mapa.suelo_cerca(ella.position + Vector2(50 if ella.position.x < medio else -50, 20))
		camara.reset_smoothing()
		await get_tree().create_timer(0.45).timeout
		Captura.foto("captura-huida-%d-encuentro.png" % num)
		if num < 4:
			sup_bien = sup_bien and h.ella == ella and not supervivientes.hay_sos() and supervivientes.rescate.planta == num + 1
			await get_tree().create_timer(1.0).timeout
			Captura.foto("captura-huida-%d-corre.png" % num)
			var tarda := 0.0
			while h.ella != null and tarda < 16.0:
				await get_tree().physics_frame
				tarda += get_physics_process_delta_time()
			sup_bien = sup_bien and h.ella == null and h.corre_t < Huida.TOPE and not supervivientes.rescate.rescatado
			print("Planta %d: se escapa en %.1f s · sigue en la %d · bien %s" % [Planta.numero_torre(num), h.corre_t, Planta.numero_torre(supervivientes.rescate.planta), sup_bien])
		else:
			johnny.position = ella.position + Vector2(30, 0)
			await get_tree().create_timer(0.8).timeout
			sup_bien = sup_bien and supervivientes.rescate.rescatado and ella in supervivientes.equipo and Armas.sin_gasto
			Captura.foto("captura-huida-4-se-une.png")
			print("Planta %d: se une %s · las armas no gastan %s" % [Planta.numero_torre(num), ella in supervivientes.equipo, Armas.sin_gasto])
		bien = bien and sup_bien
	print("Persecución: %s" % [visitadas])
	if not bien or visitadas[0] != "rrhh" or visitadas.any(func(v): return visitadas.count(v) > 1):
		Captura.fallar("la persecución de la secretaria no va como debe")
		return false
	return true


func probar_huida_lo_demas() -> bool:
	# perderla: en la 14 sin encontrarla, en la 13 no está
	supervivientes.equipo = []
	supervivientes.poner_rescate(Supervivientes.DATOS.recepcionista, 1)
	nueva_planta(1)
	var esta: bool = supervivientes.hay_sos()
	nueva_planta(2)
	var perdida: bool = not supervivientes.hay_sos()
	nueva_planta(3)
	perdida = perdida and not supervivientes.hay_sos()
	print("Perderla: en la 14 está %s · sin encontrarla, en la 13 y la 12 ya no %s" % [esta, perdida])
	if not esta or not perdida:
		Captura.fallar("la secretaria no se pierde al saltarse una planta")
		return false
	# plantas al azar, con ella por rescatar y ya rescatada (Recursos Humanos a sorteo): siempre su sala, noticias y página
	var malas := []
	var args := OS.get_cmdline_user_args()   # (--desde N: otras diez semillas)
	var desde: int = args[args.find("--desde") + 1].to_int() if "--desde" in args else 0
	for vuelta in 10:
		Planta.semilla = 7000 + desde + vuelta
		supervivientes.poner_rescate(Supervivientes.DATOS.recepcionista, 1)
		for num in [1, 2, 3, 4]:
			for suelta in [false, true]:
				Planta.sueltas = ["servidores", "vertedero", "rrhh"] if suelta else []
				if suelta:
					Planta.tienda_fija = {}
					Planta.rescate_planta = 0
				else:
					supervivientes.mover_rescate(num)
				var p := Planta.generar(num, "torre", jefe_de(num))
				var tiendas: Array = p.sitios.filter(func(s): return s.tipo == "apartamento").map(func(s): return s.get("tienda", ""))
				var hay_tele: bool = p.sitios.any(func(s): return s.has("tele"))
				var sos: Dictionary = p.superviviente
				var ok: bool = hay_tele and not p.get("cientifico", {}).is_empty()
				# (y las que solo tienen un plano, siempre con la puerta que toca: si no, saldrían sin muebles)
				ok = ok and p.sitios.all(func(s): return not s.get("tienda", "") in Planta.SOLO_PUERTA_ARRIBA or s.apt.entrada.lado == "abajo")
				if ok and not suelta:
					ok = p.sitios[sos.sitio].tienda == Planta.tienda_fija.tienda and p.sitios[sos.sitio].apt.salas[sos.sala].uso == Planta.tienda_fija.sala
					ok = ok and not (p.cientifico.sitio == sos.sitio and Rect2(p.sitios[sos.sitio].apt.salas[sos.sala].c0, p.sitios[sos.sitio].apt.salas[sos.sala].f0,
						p.sitios[sos.sitio].apt.salas[sos.sala].ancho, p.sitios[sos.sitio].apt.salas[sos.sala].fondo).has_point(p.cientifico.pos / 32.0))
				if not ok:
					malas.append([num, suelta, tiendas, hay_tele, p.get("cientifico", {})])
	Planta.semilla = 0
	Planta.sueltas = []
	print("80 plantas: %d mal %s" % [malas.size(), malas.slice(0, 4)])
	if not malas.is_empty():
		Captura.fallar("hay plantas sin noticias, sin página o sin la secretaria")
		return false
	# la durabilidad: sacadas antes de que venga, la recuperan; con ella, no gastan
	Armas.sin_gasto = false
	Armas.gastadas = []
	var bate := {"id": "bate", "calidad": 1}
	var escopeta := {"id": "escopeta", "calidad": 0}
	var normal := Armas.estrenar(bate)
	llevar_arma("bate", 1, true, false, normal)
	Guardado.cambiar(func(g): g.baul_equipo = [{"id": "escopeta", "calidad": 2, "quedan": 2, "usada": true}])
	Armas.gastadas.append({"id": "escopeta", "calidad": 2, "n": false})
	var ella: Aliado = supervivientes.crear(Supervivientes.DATOS.recepcionista, "equipo")
	supervivientes.equipo = [ella]
	supervivientes.mirar_durabilidad()
	supervivientes.mirar_durabilidad()   # (dos veces: no devuelve de más)
	var con_ella := Armas.estrenar(escopeta)
	var otra := Armas.estrenar(escopeta)
	var en_baul: int = Guardado.cargar().baul_equipo[0].quedan
	print("Durabilidad: el bate, sacado antes, %d -> %d (esperado: 1 -> 2) · la del baúl %d (3) · una Normal con ella %d y %d (1 y 1)" % [normal,
		johnny.quedan_de("bate"), en_baul, con_ella, otra])
	supervivientes.equipo = []
	supervivientes.mirar_durabilidad()
	var sin_ella := Armas.estrenar({"id": "escopeta", "calidad": 0})
	ella.free()
	if normal != 1 or johnny.quedan_de("bate") != 2 or en_baul != 3 or con_ella != 1 or otra != 1 or sin_ella != 0:
		Captura.fallar("la durabilidad con la secretaria no va como debe")
		return false
	return true
