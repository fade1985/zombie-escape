# Pruebas sueltas: la mejora del compuesto VD-7 (--alerta N), el reto del día, el garaje (--reto), la caza del acompañante (--caza),
# el vómito de la Gastroenteritis (--gastro), la llave en el suelo (--llave), los números del equilibrio (--equilibrio) y
# la rama Químico de los talentos (--quimico) y el ratón en la partida (--raton).
# Parte de la cadena de la partida de prueba (ver partida_prueba.gd).
extends "res://scripts/pruebas/prueba_sitios.gd"


# Con "--captura --alerta N" (en vez de la prueba larga): comprueba la mejora N del compuesto VD-7 (alerta.gd, M121: más
# vida, velocidad, ataque y daño en los enemigos) con sus números en la terminal y saca captura-alerta.png (el aviso
# del principio), captura-alerta-llave.png (en los Apartamentos, el zombi que lleva la llave (al caer suelta la llave, y al
# salir y volver a entrar no la lleva otra vez; al cogerla, el grito ¡¡¡LA LLAVE!!! encima de Johnny, en
# captura-alerta-llave-cogida.png, y su hueco encendido en el inventario, en captura-alerta-llave-inventario.png; la
# llave en el suelo, con su resplandor, en captura-alerta-llave-suelo.png y, con la penumbra, en
# captura-alerta-llave-suelo-oscuro.png);
# en el centro comercial, el guardia) y captura-alerta-fin.png (el cartel del final con la mejora que se abre). Luego se
# cierra
# Con "--captura --frases": los avisos de Johnny encima de su cabeza (amarillos, como el de la llave). En el pasillo de la
# planta 2, la puerta del jefe sin llave, el ascensor y la salida de incendios: la primera vez, su frase
# (captura-frase-jefe.png, -ascensor.png, -escaleras.png); la segunda, nada. En un apartamento con zombis, «¡SE HA
# ATASCADO!» (captura-frase-atascado.png). Y el superviviente: al entrar Johnny en su baño abierto, «¡NO ME DEJES AQUÍ!»
# encima de él (captura-frase-no-me-dejes.png) y, al segundo de unirse, lo que es (captura-frase-soy.png). Luego se cierra
func probar_frases() -> void:
	var avisos := func() -> Array:
		return johnny.get_parent().get_children().filter(func(n): return n is Label and n.text.begins_with("¡")).map(
			func(n): return n.text)
	nueva_planta(2)
	await montar(0, 0, false)
	var pasillo: Dictionary = planta.sitios[0]
	for que in ["jefe", "ascensor", "escaleras"]:
		var i := -1
		for k in pasillo.salidas.size():
			var sal: Dictionary = pasillo.salidas[k]
			if (que == "jefe" and sal.cerrojo == "llave") or (que != "jefe" and sal.tipo == que):
				i = k
		johnny.position = mapa.puertas[i].llegada()
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.3, false).timeout
		cruzar(i)
		await get_tree().create_timer(0.35, false).timeout
		var primera: Array = avisos.call()
		Captura.foto("captura-frase-%s.png" % que)
		await get_tree().create_timer(1.6, false).timeout
		cruzar(i)
		await get_tree().create_timer(0.3, false).timeout
		print("Frase · %s: la primera vez %s, la segunda %s (esperado: una frase, luego [])" % [que, primera, avisos.call()])
	# un apartamento con zombis: la puerta se cierra al entrar y al empujarla, atascada (cada vez)
	var con_zombis := -1
	for k in planta.sitios.size():
		if planta.sitios[k].tipo == "apartamento" and not planta.sitios[k].zombis.is_empty() and con_zombis < 0:
			con_zombis = k
	await montar(con_zombis, 0, false)
	for z in get_tree().get_nodes_in_group("zombis"):
		z.set_physics_process(false)   # (quietos, que no le peguen)
	await get_tree().create_timer(0.4, false).timeout
	await get_tree().create_timer(2.6, false).timeout   # (que se vaya el «¡La puerta se ha cerrado detrás de ti!»)
	cruzar(0)
	await get_tree().create_timer(0.35, false).timeout
	print("Frase · atascado: %s (esperado: [¡SE HA ATASCADO!])" % [avisos.call()])
	Captura.foto("captura-frase-atascado.png")
	await montar(0, 0, false)   # (de vuelta al pasillo: con la puerta cerrada, probar_aqui no deja)
	# el superviviente, en su baño ya abierto
	await supervivientes.probar_aqui(false)
	await get_tree().create_timer(1.2, false).timeout
	var sup: Dictionary = planta.superviviente
	var npc: Aliado = supervivientes.npc
	var dentro := Vector2.INF
	for k in 30:
		var punto: Vector2 = supervivientes.puerta.position.lerp(npc.position, k / 30.0)
		if mapa.zona_en(punto) == sup.sala and punto.distance_to(npc.position) > 70.0:
			dentro = punto
			break
	print("Frase · superviviente: %s, baño cerrado %s, sitio dentro %s" % [npc.def.id, sup.puerta.get("cerrada"), dentro != Vector2.INF])
	if dentro != Vector2.INF:
		johnny.position = dentro
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.5, false).timeout
		print("Frase · al entrar en su baño: '%s' (esperado: ¡NO ME DEJES AQUÍ!)" % npc.dicho)
		Captura.foto("captura-frase-no-me-dejes.png")
	johnny.position = npc.position + Vector2(0, 30)
	await get_tree().create_timer(1.4, false).timeout
	print("Frase · al unirse: '%s' (esperado: ¡SOY …!) · tutorial en cola %s (esperado: false)" % [npc.dicho,
		"supervivientes" in cola_tutoriales])
	Captura.foto("captura-frase-soy.png")
	get_tree().quit()


# Con "--captura --sujetos-nuevos": un enemigo visto por primera vez (el crío, "rapido") lleva su «!» en el icono de
# Sujetos, en su pestaña y en su casilla; abrir el programa no lo quita (captura-sujetos-nuevo.png), hacer clic en su
# casilla sí, los tres (captura-sujetos-mirado.png). Se cierra
func probar_sujetos_nuevos() -> void:
	await sala_de_talentos()
	var antes := Guardado.cargar()
	Guardado.cambiar(func(g):
		g.bestiario = ["normal", "lento"]
		g.sujetos_nuevos = [])
	Bestiario.apuntar("rapido")   # (como al nacer uno en la partida)
	var marca := func(nombre: String) -> bool:
		var b: Node = ordenador.ventana.find_child(nombre, true, false)
		return b != null and b.get_node_or_null("marca_nuevo") != null
	abrir_ordenador()
	await get_tree().create_timer(0.5).timeout
	print("Sujetos · apuntado el crío: sin mirar %s · el icono avisa %s (esperado: [\"rapido\"] · true)" % [
		Guardado.cargar().sujetos_nuevos, "colecciones" in mapa.ORDENADOR.novedades(Guardado.cargar())])
	ordenador.abrir("colecciones")
	await get_tree().create_timer(0.4).timeout
	print("Sujetos · abierto: «!» en la casilla %s, en la pestaña %s · sin mirar %s (esperado: true, true · [\"rapido\"])" % [
		marca.call("z_rapido"), marca.call("pes_durmientes"), Guardado.cargar().sujetos_nuevos])
	Captura.foto("captura-sujetos-nuevo.png")
	ordenador.ventana.find_child("z_rapido", true, false).pressed.emit()
	await get_tree().create_timer(0.4).timeout
	print("Sujetos · clic en el crío: «!» en la casilla %s, en la pestaña %s · sin mirar %s · el icono avisa %s (esperado: false, false · [] · false)" % [
		marca.call("z_rapido"), marca.call("pes_durmientes"), Guardado.cargar().sujetos_nuevos,
		"colecciones" in mapa.ORDENADOR.novedades(Guardado.cargar())])
	Captura.foto("captura-sujetos-mirado.png")
	Guardado.cambiar(func(g):
		g.bestiario = antes.bestiario
		g.sujetos_nuevos = antes.sujetos_nuevos)
	get_tree().quit()


# Con "--captura --pasillo-sos": el superviviente encerrado en la planta 2. En el pasillo, sin gritos ni ruidos: solo un «!»
# encima de la puerta de su piso y otro, solo, en medio de su cuadrado del minimapa (captura-pasillo-sos.png). Luego, lo que te
# dejas en los apartamentos ya vistos, en medio de su cuadrado del minimapa: la llave, la página del dosier, la tele encendida y
# el superviviente sin rescatar (captura-pasillo-dejado.png y el minimapa ampliado, captura-pasillo-dejado-mapa.png). Se cierra
func probar_pasillo_sos() -> void:
	nueva_planta(2)
	supervivientes.poner_rescate(Supervivientes.DATOS.medico, 2)
	planta.superviviente.activo = true
	planta.superviviente.puerta.cerrada = true
	await montar(0, 0, false)
	var p: Node2D = supervivientes.puerta_del_pasillo()
	johnny.position = p.llegada() + Vector2(120, 40 if p.salida.dir == "arriba" else -40)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(4.0, false).timeout   # (más que lo que tardaba en gritar)
	var marca: Node = mapa.cosas.get_node_or_null("ExclamacionSuperviviente")
	var gritos: Array = mapa.cosas.get_children().filter(func(n): return n is Label)
	print("Pasillo · superviviente (puerta de %s): «!» en su puerta %s · gritos en el pasillo %d (esperado: true · 0)" % [p.salida.dir,
		marca != null and marca.visible, gritos.size()])
	Captura.foto("captura-pasillo-sos.png")
	# al volver al pasillo (se saca su mapa guardado), sigue habiendo un solo «!» (15 nov: se ponía otro cada vez)
	var piso := -1
	for k in planta.sitios.size():
		if planta.sitios[k].tipo == "apartamento":
			piso = k
			break
	for vuelta in 2:
		await montar(piso, 0, false)
		await montar(0, 0, false)
	var marcas: Array = mapa.cosas.get_children().filter(func(n): return str(n.name).begins_with("ExclamacionSuperviviente"))
	print("Pasillo · tras entrar y salir 2 veces: «!» en su puerta %d (esperado: 1)" % marcas.size())
	# lo que se deja: el superviviente con el baño ya abierto, la llave en el suelo, la página y la tele encendida
	planta.superviviente.puerta.cerrada = false
	var otros: Array = []
	for k in planta.sitios.size():
		if planta.sitios[k].tipo == "apartamento":
			planta.sitios[k].visitado = true
			planta.sitios[k].limpio = true
			otros.append(k)
	var c: Dictionary = planta.cientifico
	c.cogida = false
	planta.llave = {"sitio": c.sitio, "pos": Vector2(100, 100)}
	for k in otros:
		if planta.sitios[k].has("tele"):
			planta.sitios[k].tele.estado = "encendida"
	var minimapa: Node = $Pantalla/Minimapa
	minimapa.pagina_t = 0.0
	await get_tree().create_timer(0.5, false).timeout
	var dejado := {}
	for cas in minimapa.casillas():
		if not cas.get("dejado", []).is_empty():
			dejado[planta.sitios[cas.sitio].nombre] = cas.dejado
	print("Pasillo · lo que te dejas: %s (esperado: llave y dosier en uno, tele en otro, carita en el del superviviente)" % dejado)
	Captura.foto("captura-pasillo-dejado.png")
	get_tree().quit()


# Con "--captura --minimapa-cosas" (M111): el minimapa dentro de un apartamento, con cada cosa en su habitación. En el
# de la tele, con la tele encendida, la página del dosier y la llave en el suelo, las tres en la habitación de la tele
# (en fila, sin taparse): captura-minimapa-cosas.png; ya vista la tele y cogidas la página y la llave, ninguna:
# captura-minimapa-cosas-cogidas.png. En el del superviviente, encerrado (su «!»: captura-minimapa-cosas-sos.png) y con
# la puerta ya abierta (su carita: captura-minimapa-cosas-carita.png). Cada icono, en medio de su habitación
func probar_minimapa_cosas() -> void:
	nueva_planta(2)
	supervivientes.poner_rescate(Supervivientes.DATOS.medico, 2)
	planta.superviviente.activo = true
	planta.superviviente.puerta.cerrada = true
	var minimapa: Node = $Pantalla/Minimapa
	var nombres := func() -> Array: return minimapa.cosas_del_sitio(planta.sitios[aqui], mapa).map(func(c): return c.nombre)
	# el apartamento de la tele y la habitación donde está
	var idx := -1
	for k in planta.sitios.size():
		if planta.sitios[k].has("tele"):
			idx = k
	var sitio: Dictionary = planta.sitios[idx]
	var sala_tele: Dictionary = {}
	for m in sitio.muebles:
		if m.get("tele", false):
			for s in sitio.apt.salas:
				if s.id == m.zona:
					sala_tele = s
	sitio.tele.estado = "encendida"
	sitio.zombis = []
	planta.cientifico = {"sitio": idx, "pos": sala_tele.centro + Vector2(40, 0), "cogida": false}
	await montar(idx, 0, false)
	mapa.poner_llave(sala_tele.centro - Vector2(40, 0))
	print("Minimapa cosas · antes de verlas: %s (esperado: [] o solo el «!» si el superviviente está aquí)" % [nombres.call()])
	for s in sitio.apt.salas:
		mapa.vistas[s.id] = true
		mapa.niebla[s.id] = 0.0
	minimapa.pagina_t = 0.0
	await get_tree().create_timer(1.0, false).timeout
	print("Minimapa cosas · en el de la tele: %s (esperado: llave, tele y dosier)" % [nombres.call()])
	Captura.foto("captura-minimapa-cosas.png")
	sitio.tele.estado = "vista"
	planta.cientifico.cogida = true
	mapa.cosas.get_node("Llave").queue_free()
	await get_tree().create_timer(0.5, false).timeout
	print("Minimapa cosas · ya cogidas: %s (esperado: ninguna, salvo el «!» si el superviviente está aquí)" % [nombres.call()])
	Captura.foto("captura-minimapa-cosas-cogidas.png")
	# el superviviente: encerrado y con la puerta ya abierta
	var de_sos: int = planta.superviviente.sitio
	await montar(de_sos, 0, false)   # (con sus zombis: si el piso está limpio, se abre su puerta)
	await get_tree().create_timer(1.0, false).timeout
	print("Minimapa cosas · superviviente encerrado: %s (esperado: !)" % [nombres.call()])
	Captura.foto("captura-minimapa-cosas-sos.png")
	supervivientes.abrir_escondite(de_sos)
	await get_tree().create_timer(1.5, false).timeout
	print("Minimapa cosas · con la puerta abierta: %s (esperado: carita)" % [nombres.call()])
	Captura.foto("captura-minimapa-cosas-carita.png")
	get_tree().quit()


func probar_alerta() -> void:
	var n := Alerta.nivel
	print("Prueba de la %s en %s: %s" % [Alerta.nombre_largo(), ed.el_nombre, Alerta.regla(n, edificio)])
	decir("%s: %s
%s: %s" % [planta.nombre, ed.objetivo, Alerta.nombre_largo(), Alerta.regla(n, edificio)], 4.0)
	await get_tree().create_timer(0.5, false).timeout
	Captura.foto("captura-alerta.png")
	# la mejora del compuesto VD-7 (M121): +20 % por nivel a la vida, la velocidad, el ataque y el daño de todos los
	# enemigos. Un zombi normal, la portera y el antidisturbios, recién sacados, con ella y sin ella
	var esperado := 1.0 + 0.2 * n
	for tipo in ["normal", "portera", "antidisturbios"]:
		Alerta.nivel = 0
		var sin: Node2D = meter_zombi(tipo, Vector2(200, 200))
		Alerta.nivel = n
		var con: Node2D = meter_zombi(tipo, Vector2(300, 200))
		var anda := "velocidad %.0f -> %.0f" % [sin.velocidad, con.velocidad] if "velocidad" in con else "anda x%.2f" % con.rapido
		print("VD-7 · %s: vida %d -> %d (x%.2f) · %s · ataca x%.2f (esperado: todo x%.2f)" % [tipo, sin.vida_max, con.vida_max,
			float(con.vida_max) / sin.vida_max, anda, con.ritmo, esperado])
		# el daño que le hace a Johnny un golpe de 10 de este enemigo
		if tipo == "normal":
			var v0: int = johnny.vida
			johnny.invulnerable = 0.0
			johnny.recibir_dano(10, con)
			print("VD-7 · un golpe de 10 de un durmiente le quita %d a Johnny (esperado: %d, si no tiene armadura ni Durito)" % [
				v0 - johnny.vida, roundi(10 * esperado)])
			johnny.vida = v0
			johnny.invulnerable = 0.0
		sin.queue_free()
		con.queue_free()
	$Pantalla/Jefa.hide()
	print("VD-7 · un botiquín cura %d (esperado: %d, como siempre) · los disparos se oyen a %.0f (esperado: %.0f)" % [
		cura_de("botiquin"), Objetos.USABLES.botiquin.cura + johnny.stats.botiquin_extra, Zombi.OIDO, Zombi.OIDO])
	# el guardia (centro) o el zombi de la llave (Apartamentos), en su sitio y sin penumbra para que se vea bien
	if ed.cerrojo == "maestra":
		await montar(0, 0, false)
		print("A5 · el guardia: vida %d" % guardia.vida_max)
		johnny.position = guardia.position + Vector2(-160, 40)   # (que no se quede en la puerta, que la cruzaría)
	elif ed.cerrojo == "codigo":
		pass   # (la torre no tiene llave: el código. Desde M121 ya no llegan escoltas al leer sus ordenadores)
	else:
		var vecino := -1
		var con_llave := 0
		for i in planta.sitios.size():
			var cuantos: int = planta.sitios[i].get("zombis", []).filter(func(z): return z.get("llave", false)).size()
			con_llave += cuantos
			if cuantos > 0:
				vecino = i
		print("Llave · en el suelo: %s | zombis que la llevan: %d, en %s (esperado: ninguna en el suelo y uno)" % [
			planta.llave.sitio >= 0, con_llave, planta.sitios[vecino].nombre if vecino >= 0 else "ningún sitio"])
		if vecino >= 0:
			await montar(vecino, 0, false)
			for z in get_tree().get_nodes_in_group("zombis"):
				if z.has_meta("llave"):
					print("Llave · el zombi (%s): vida %d" % [
						z.scene_file_path.get_file().get_basename(), z.vida_max])
					johnny.position = z.position + Vector2(0, 90)
					for k in 16:   # Johnny, cerca de él y en su misma habitación
						var p: Vector2 = z.position + Vector2.from_angle(k * TAU / 16.0) * 90.0
						if mapa.zona_en(p) == z.zona:
							johnny.position = p
							break
					luz.alternar()
					johnny.get_node("Camara").reset_smoothing()
					await get_tree().create_timer(0.4, false).timeout
					Captura.foto("captura-alerta-llave.png")
					luz.alternar()
					z.recibir_golpe(9999, Vector2.ZERO)
					await get_tree().create_timer(0.5, false).timeout
					print("Llave · al caer: llave en %s, en el suelo: %s" % [planta.sitios[planta.llave.sitio].nombre
						if planta.llave.sitio >= 0 else "ningún sitio", mapa.cosas.has_node("Llave")])
					# si sale del sitio sin limpiar y vuelve, la llave sigue en el suelo y nadie más la lleva
					await montar(vecino, 0, false)
					await get_tree().create_timer(0.4, false).timeout
					print("Llave · al volver a entrar: zombis con llave %d, llave en el suelo: %s (esperado: 0 y true)" % [
						get_tree().get_nodes_in_group("zombis").filter(func(o): return o.has_meta("llave")).size(),
						mapa.cosas.has_node("Llave")])
					# la llave en el suelo, con Johnny cerca (captura-alerta-llave-suelo.png)
					johnny.position = planta.llave.pos + Vector2(0, 90)
					johnny.get_node("Camara").reset_smoothing()
					await get_tree().create_timer(0.3, false).timeout
					Captura.foto("captura-alerta-llave-suelo-oscuro.png")   # (con la penumbra de siempre: el resplandor)
					luz.alternar()   # (sin penumbra, para que se vea bien)
					await get_tree().create_timer(0.3, false).timeout
					Captura.foto("captura-alerta-llave-suelo.png")
					luz.alternar()
					# y Johnny la coge: sale el grito encima de él (captura-alerta-llave-cogida.png)
					johnny.position = planta.llave.pos
					johnny.get_node("Camara").reset_smoothing()
					await get_tree().create_timer(0.3, false).timeout
					print("Llave · al cogerla: la lleva %s, en el suelo: %s (esperado: true y false)" % [
						planta.tiene_llave, mapa.cosas.has_node("Llave")])
					Captura.foto("captura-alerta-llave-cogida.png")
					# y en el inventario, su hueco encendido (captura-alerta-llave-inventario.png)
					abrir_cosas("inventario")
					await get_tree().create_timer(0.4).timeout   # (con el juego en pausa: el temporizador de siempre)
					Captura.foto("captura-alerta-llave-inventario.png")
					inventario.cerrar()
					break
	if ed.cerrojo == "maestra":
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.4, false).timeout
		Captura.foto("captura-alerta-llave.png")
	# el final: con 50 dólares recogidos (sin premio de más: M121), y la mejora de la partida como la más alta abierta
	Guardado.cambiar(func(g): Guardado.edificio(g, edificio).alerta_max = n)
	dolares = 50
	planta.num = Planta.PLANTAS
	terminar(true)
	await get_tree().create_timer(0.5).timeout
	Captura.foto("captura-alerta-fin.png")
	var e: Dictionary = Guardado.cargar().edificios[edificio]
	print("Final · dólares: 50, sin nada de más · mejora más alta abierta: %d (esperado: %d)" % [e.alerta_max, mini(n + 1, Alerta.MAX)])
	get_tree().quit()


# Con "--captura --reto" (y "--condicion cuerpo", "--condicion curas"..., con esa condición en vez de la de hoy): el reto
# del día, que desde el 16 nov es el garaje (garaje.gd, M125). Lo lanza el botón de «Elige edificio» (menu_principal.gd,
# jugar_reto: antes, sus fotos captura-reto-tarjeta.png, captura-reto-cuadro.png y captura-reto-jugado.png). Aquí: que
# entra en el garaje sin la mejora del VD-7 y con la condición de hoy, y que el intento ya se ha gastado; el tutorial
# (captura-reto-tutorial.png); lo que no vale con cada una de las cinco condiciones (sacarlo del baúl, ponerlo en la
# mano, atacar, lanzar y curarse); con la que se juega, el baúl (captura-reto-baul.png) y arriba la condición
# (captura-reto.png); y al caer con 3 oleadas superadas, el récord nuevo (captura-reto-fin.png) y el logro de las
# condiciones. Cada línea dice lo esperado
func probar_reto() -> void:
	johnny.stats.vida_max = 99999   # (que no le maten en la prueba)
	johnny.vida = 99999
	var s := Guardado.cargar()
	print("Reto del día (%s) en %s: garaje %s · mejora del VD-7 %d · condición «%s» (%s) · jugado hoy %s (esperado: true, 0, la de hoy o la pedida, true)" % [
		Garaje.fecha, ed.el_nombre, Garaje.activo, Alerta.nivel, Garaje.nombre(), Garaje.condicion,
		Garaje.jugado(s, edificio)])
	var dias := {}
	for k in 60:
		var c := Garaje.condicion_de("2026-%02d-%02d" % [11 + k / 30, 1 + k % 30])
		dias[c] = dias.get(c, 0) + 1
	print("Reto del día · condiciones en 60 días: %s (esperado: salen las 5) · la de hoy, dos veces igual: %s" % [
		dias, Garaje.condicion_de(Garaje.hoy()) == Garaje.condicion_de(Garaje.hoy())])
	# el tutorial del garaje, como al entrar
	tutoriales_prueba = true
	Guardado.cambiar(func(g): g.tutoriales.erase("garaje"))
	tutorial("garaje")
	await get_tree().create_timer(0.6, true).timeout
	Captura.foto("captura-reto-tutorial.png")
	var ventana := find_children("*", "", true, false).filter(func(n): return n is Tutorial)
	print("Reto del día · tutorial abierto: %s · juego parado: %s (esperado: true, true)" % [not ventana.is_empty(), get_tree().paused])
	tutoriales_prueba = false   # (antes de cerrarla: si no, sale la siguiente de la cola, «cambiar de arma», y el baúl no se abre)
	for v in ventana:
		v.cerrar()
	await get_tree().create_timer(0.3, true).timeout
	# lo que no vale con cada condición: en el baúl, un arma de cada familia, un lanzable y unas vendas
	var hoy := Garaje.condicion
	Guardado.cambiar(func(g):
		g.baul_equipo = [{"id": "bate", "calidad": 0, "quedan": 3}, {"id": "escopeta", "calidad": 0, "quedan": 3},
			{"id": "lanzallamas", "calidad": 0, "quedan": 3}, {"id": "granada", "calidad": 0, "n": 3, "quedan": 3}]
		g.baul["vendas"] = 2)
	mochila.append("vendas")
	for c in Garaje.CONDICIONES:
		Garaje.condicion = c
		lanzables.poner("molotov", 2)
		lanzables.tipo = "molotov"
		johnny.vida = 50
		abrir_cosas("baul")
		await get_tree().process_frame
		var sale := []
		for o in inventario.cosas_baul(Guardado.cargar()):
			if o.id in ["bate", "escopeta", "lanzallamas", "granada", "vendas"]:
				Garaje.condicion = ""   # (sin condición, ¿cabría? Si no, no sale por eso: «no cabe»)
				var cabria := inventario.se_saca(o)
				Garaje.condicion = c
				sale.append("%s %s" % [o.id, "no cabe" if not cabria else "sí" if inventario.se_saca(o) else "no"])
		inventario.cerrar()
		await get_tree().process_frame
		# atacar con cada mano: la fregona y la pistola (la que lleva al entrar)
		var ataques := []
		for mano_ in ["cuerpo", "fuego"]:
			johnny.mano = mano_
			johnny.espera = 0.0
			johnny.balas = maxi(johnny.balas, 1)
			johnny.recargando = 0.0   # (sin recargas a medias de la vuelta de antes)
			var antes_espera: float = johnny.espera
			johnny.intentar_atacar(0.0)
			ataques.append("%s %s" % [johnny.huecos[mano_], "sí" if johnny.espera != antes_espera else "no"])
			johnny.golpe_pendiente = false   # (el golpe a medias, fuera: si no, al cambiar de mano lo daría la pistola)
			johnny.ataque_t = -1.0
			johnny.recargando = 0.0
		var molotovs: int = lanzables.cuantas("molotov")
		lanzables.lanzar(johnny.position + Vector2(120, 0))
		var lanza := lanzables.cuantas("molotov") < molotovs
		var cura := usar_objeto("vendas")
		if cura == "":
			mochila.append("vendas")
		print("Condición «%s»: del baúl sale %s · ataca %s · lanza %s · se cura «%s» (esperado: solo lo de su familia no, %s; lo que no cabe, da igual)" % [
			Garaje.nombre(), sale, ataques, lanza, cura if cura != "" else "sí", c])
		await get_tree().create_timer(0.3, false).timeout
	Garaje.condicion = hoy
	johnny.recargando = 0.0
	johnny.mano = "cuerpo"
	# con la de hoy: el baúl abierto, con lo que no vale elegido (su ficha lo dice y su botón, apagado) y, arriba, la condición
	abrir_cosas("baul")
	await get_tree().process_frame
	var cosas := inventario.cosas_baul(Guardado.cargar())
	for k in cosas.size():
		if Garaje.prohibido(cosas[k].id):
			inventario.sel = "b%d" % k
			inventario.pintar()
			break
	await get_tree().create_timer(0.3, true).timeout
	Captura.foto("captura-reto-baul.png")
	inventario.cerrar()
	garaje.arrancar()
	await get_tree().create_timer(Garaje.ESPERA + 0.6, false).timeout
	poner_lugar()
	print("Reto del día · arriba: «%s» (esperado: con «%s»)" % [lugar.text, Garaje.nombre()])
	Captura.foto("captura-reto.png")
	# al caer, tras superar 3 oleadas: el récord de este edificio con esta condición, y el logro de las condiciones
	Guardado.cambiar(func(g):
		Garaje.ficha(g, edificio).records.clear()   # (también los de otras pasadas de la prueba con otra condición)
		g.logros_cuentas.condiciones = Garaje.CONDICIONES.keys().filter(func(c): return c != hoy)
		g.logros.erase("todas_reglas"))
	logros.repasar = true   # (la partida de prueba no repasa los logros: aquí, sí; y sin ayudas, que los apagan)
	var ayudas_antes := {}
	Guardado.cambiar(func(g):
		for a in Logros.AYUDAS:
			ayudas_antes[a] = g.ajustes.get(a, false)
			g.ajustes[a] = false)
	logros.con_ayudas = false
	garaje.superadas = 3
	garaje.oleada = 4
	terminar(false)
	await get_tree().create_timer(0.6, true).timeout
	Captura.foto("captura-reto-fin.png")
	s = Guardado.cargar()
	print("Reto del día · al caer: récord %s · otras condiciones sin tocar: %s · jugado hoy %s · Ninguna regla me para %s (esperado: 3, true, true, conseguido)" % [
		Garaje.record(s, edificio, hoy), Garaje.CONDICIONES.keys().all(func(c): return c == hoy or Garaje.record(s, edificio, c) == 0),
		Garaje.jugado(s, edificio), "conseguido" if s.logros.has("todas_reglas") else "no"])
	print("Reto del día · guardado: %s · sin «retos» viejos: %s · condiciones jugadas %s (esperado: las 5) · sin logros %s (esperado: false)" % [s.garajes, not s.has("retos"),
		s.logros_cuentas.get("condiciones"), logros.sin_logros()])
	Guardado.cambiar(func(g):
		for a in ayudas_antes:
			g.ajustes[a] = ayudas_antes[a])
	get_tree().quit()


# Con "--captura --escudo": el escudo de Acero (M23) y su barra en el HUD (M22). Mientras le queda, lo que le quitan
# sale del escudo y la vida no se toca: un golpe de 20, otro de 20 con Durito 3 (al escudo, lo rebajado), el daño poco a
# poco de un charco (quitar_vida) y el golpe que lo rompe (lo que sobra, a la vida). Fotos de la barra, pegada encima
# de la de vida y con las balas encima: llena (captura-escudo.png), recién golpeada, con lo perdido en claro
# (captura-escudo-golpe.png), y ya rota, sin barra y con las balas en su sitio (captura-escudo-roto.png). Se cierra
func probar_escudo() -> void:
	set_process(false)
	var hud: Control = $Pantalla/HUD
	johnny.escudo = 0.0
	aplicar_talentos({"acero": 1})
	johnny.vida = johnny.stats.vida_max
	await get_tree().create_timer(1.5).timeout   # (la barra se llena poco a poco)
	print("Escudo · con Acero: %d (esperado: 25), barra a la vista %s (esperado: true)" % [roundi(johnny.escudo), hud.con_escudo()])
	Captura.foto("captura-escudo.png")
	var vida: int = johnny.vida
	var golpe := func(n: int) -> void:
		johnny.invulnerable = 0.0
		johnny.recibir_dano(n)
	golpe.call(20)
	print("Escudo · golpe de 20: escudo %d, vida -%d (esperado: 5 y 0)" % [roundi(johnny.escudo), vida - johnny.vida])
	await get_tree().create_timer(0.15).timeout
	Captura.foto("captura-escudo-golpe.png")
	aplicar_talentos({"acero": 1, "durito": 3})
	golpe.call(20)
	print("Escudo · golpe de 20 con Durito 3: escudo %d, vida -%d (esperado: 0 y 9: quita 14, 6 menos, y el escudo para 5)" % [roundi(johnny.escudo), vida - johnny.vida])
	johnny.quitar_vida(4)
	print("Escudo · 4 de un charco: escudo %d, vida -%d (esperado: 0 y 13)" % [roundi(johnny.escudo), vida - johnny.vida])
	aplicar_talentos({"acero": 1})
	golpe.call(24)
	print("Escudo · golpe de 24 sin escudo: escudo %d, vida -%d (esperado: 0 y 37)" % [roundi(johnny.escudo), vida - johnny.vida])
	await get_tree().create_timer(3.0).timeout   # (lo perdido, en claro, tarda en bajar como en la de vida)
	print("Escudo · roto: barra a la vista %s (esperado: false)" % hud.con_escudo())
	Captura.foto("captura-escudo-roto.png")
	get_tree().quit()


# Con "--captura --hud": el HUD (hud.gd), con las armas y los lanzables en la esquina de abajo a la derecha. Con
# tres lanzables a mano, saca el HUD quieto (captura-hud.png), la barra con todas las cifras de la vida
# (captura-hud-vida-123.png, -456 y -789), a medio cambiar de arma con la Q (captura-hud-cambio.png), ya cambiada, sin el nombre encima (captura-hud-q.png), a medio cambiar de lanzable con la
# F (captura-hud-f.png), ya cambiado, con la F sobre el siguiente (captura-hud-f-quieto.png), el modo de atacar al cambiar la ayuda «Disparo asistido» (en la terminal) y como va en el móvil, al lado de la barra (captura-hud-movil.png). Se cierra
# --suavidad: Johnny anda 2 s a la derecha y, en cada fotograma, se apunta cuántos píxeles de la pantalla se mueven él y el
# suelo, ya redondeados como los dibuja Godot (snap_2d_transforms_to_pixel), y cuántos pasos de física ha habido. Si van a
# tirones, salen fotogramas en los que uno se mueve y el otro no, o que se mueven distinto. Lo cuenta en la terminal
func probar_suavidad() -> void:
	set_process(false)
	# la cámara sin límites, para que siga a Johnny aunque la habitación sea pequeña; y, con --escala X, la imagen
	# agrandada como en el juego de verdad (pantalla.gd), que las pruebas no lo hacen
	var camara: Camera2D = johnny.get_node("Camara")
	camara.limit_left = -100000
	camara.limit_top = -100000
	camara.limit_right = 100000
	camara.limit_bottom = 100000
	var escala := float(Captura.dato("--escala", "1"))
	if escala != 1.0:
		var ventana := get_window()
		ventana.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
		ventana.content_scale_size = Vector2i.ZERO
		ventana.content_scale_factor = escala
	await get_tree().create_timer(0.5).timeout
	camara.limit_left = -100000   # (al cambiar la escala, la partida vuelve a encuadrar la cámara: otra vez sin límites)
	camara.limit_top = -100000
	camara.limit_right = 100000
	camara.limit_bottom = 100000
	johnny.global_position.x -= 400.0   # sitio para andar 2 s sin chocar con la pared
	camara.reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	var filas: Array = []
	var fisica_antes := Engine.get_physics_frames()
	var j_antes := Vector2.ZERO
	var j_paso: Vector2 = johnny.global_position
	var j_paso_antes: Vector2 = j_paso
	var s_antes := Vector2.ZERO
	Input.action_press("derecha")
	var t := 0.0
	while t < 2.0:
		await get_tree().process_frame
		t += get_process_delta_time()
		var pasos := Engine.get_physics_frames() - fisica_antes
		fisica_antes = Engine.get_physics_frames()
		# con la interpolación (project.godot), Johnny se dibuja entre su sitio del paso de física anterior y el de
		# este: se calcula igual que Godot, porque get_global_transform_with_canvas da el de este paso
		if pasos > 0:
			j_paso_antes = j_paso
			j_paso = johnny.global_position
		var dibujado := j_paso
		if get_tree().physics_interpolation:
			dibujado = j_paso_antes.lerp(j_paso, Engine.get_physics_interpolation_fraction())
		var j: Vector2 = (get_viewport().get_canvas_transform() * dibujado * escala).round()
		var s: Vector2 = (get_viewport().get_canvas_transform().origin * escala).round()
		filas.append([pasos, j.x - j_antes.x, s.x - s_antes.x])
		j_antes = j
		s_antes = s
	Input.action_release("derecha")
	filas = filas.slice(20)   # sin el arranque
	var cuenta := {}
	for f in filas:
		var clave := "pasos %d · Johnny %+d · suelo %+d" % f
		cuenta[clave] = cuenta.get(clave, 0) + 1
	print("SUAVIDAD · escala %s · %d fotogramas, a %d fps" % [escala, filas.size(), Engine.get_frames_per_second()])
	for c in cuenta:
		print("SUAVIDAD · %s: %d" % [c, cuenta[c]])
	get_tree().quit()


func probar_hud() -> void:
	set_process(false)
	for t in ["granada", "atraedora"]:
		lanzables.meter(t, 2)
		lanzables.a_la_mano(lanzables.repuesto.find(t))
	await get_tree().create_timer(0.5).timeout
	print("HUD · lanzables a mano: %s, el de ahora: %s" % [lanzables.tipos(), lanzables.tipo])
	Captura.foto("captura-hud.png")
	# las cifras de la vida, todas (hud.gd, CIFRAS)
	var vida_antes: int = johnny.vida
	for v in [123, 456, 789]:
		johnny.vida = v
		await get_tree().create_timer(0.3).timeout
		Captura.foto("captura-hud-vida-%d.png" % v)
	johnny.vida = vida_antes
	johnny.cambiar_mano()
	await get_tree().create_timer(0.1).timeout
	Captura.foto("captura-hud-cambio.png")
	await get_tree().create_timer(0.4).timeout
	Captura.foto("captura-hud-q.png")
	lanzables.cambiar()
	await get_tree().create_timer(0.08).timeout
	Captura.foto("captura-hud-f.png")
	await get_tree().create_timer(0.4).timeout
	Captura.foto("captura-hud-f-quieto.png")
	# el modo de atacar cambia con la ayuda "Disparo asistido" (ya no tiene tecla; la partida de prueba la lleva puesta)
	var modo_antes: String = johnny.modo
	var ayuda_antes: bool = Guardado.ajuste("disparo_asistido")
	Guardado.cambiar(func(g): g.ajustes.disparo_asistido = not ayuda_antes)
	await get_tree().create_timer(0.1).timeout
	var modo_con: String = johnny.modo
	Guardado.cambiar(func(g): g.ajustes.disparo_asistido = ayuda_antes)
	await get_tree().create_timer(0.1).timeout
	print("HUD · modo de atacar: %s → al cambiar la ayuda %s → al dejarla como estaba %s · tecla cambiar_modo: %s (esperado: asistido → libre → asistido, false)" % [
		modo_antes, modo_con, johnny.modo, InputMap.has_action("cambiar_modo")])
	await get_tree().create_timer(0.5).timeout
	Tactil.activo = true   # (solo el HUD: los botones del móvil no se montan a mitad de partida)
	await get_tree().create_timer(0.1).timeout
	Captura.foto("captura-hud-movil.png")
	Tactil.activo = false
	get_tree().quit()


# Con "--captura --hudmando": las teclas pegadas a las casillas del HUD (cambiar de arma, cambiar de lanzable y las dos
# curas) según con qué se juegue (Controles.con_mando, M44). Con una tecla pulsada, las del teclado
# (captura-hudmando-teclado.png); con un botón del mando, los dibujos de sus botones (captura-hudmando-mando.png); con los
# botones cambiados a LB, LT, A y la cruceta arriba, esos (captura-hudmando-otros.png); y al mover el ratón, otra vez las
# teclas. Deja los controles de serie y se cierra
func probar_hud_mando() -> void:
	var antes := Guardado.cargar()
	for t in ["granada", "atraedora"]:
		lanzables.meter(t, 2)
		lanzables.a_la_mano(lanzables.repuesto.find(t))
	mochila.clear()
	mochila.append_array(["vendas", "vendas", "botiquin"])
	var tecla := InputEventKey.new()
	tecla.keycode = KEY_CTRL
	tecla.physical_keycode = KEY_CTRL
	tecla.pressed = true
	Input.parse_input_event(tecla)
	await get_tree().create_timer(0.5).timeout
	print("HUD mando · tras una tecla: con mando %s (esperado: false) · teclas %s, %s, %s, %s" % [Controles.con_mando,
		Controles.tecla_de("cambiar_arma"), Controles.tecla_de("cambiar_lanzable"), Controles.tecla_de("usar_vendas"),
		Controles.tecla_de("usar_botiquin")])
	Captura.foto("captura-hudmando-teclado.png")
	Input.parse_input_event(PruebaMando.boton(JOY_BUTTON_GUIDE))
	Input.parse_input_event(PruebaMando.boton(JOY_BUTTON_GUIDE, false))
	await get_tree().create_timer(0.3).timeout
	print("HUD mando · tras un botón del mando: con mando %s (esperado: true) · botones %s, %s, %s, %s (esperado: Y, RB, Cruceta izq., Cruceta dcha.) · el tutorial diría «%s»" % [
		Controles.con_mando, Opciones.nombre_evento(Controles.boton_de("cambiar_arma")),
		Opciones.nombre_evento(Controles.boton_de("cambiar_lanzable")), Opciones.nombre_evento(Controles.boton_de("usar_vendas")),
		Opciones.nombre_evento(Controles.boton_de("usar_botiquin")), Tutoriales.tecla("cambiar_arma")])
	Captura.foto("captura-hudmando-mando.png")
	# otros botones: los demás dibujos (alargado, gatillo, redondo de color, cruceta hacia arriba)
	var gatillo := InputEventJoypadMotion.new()
	gatillo.axis = JOY_AXIS_TRIGGER_LEFT
	gatillo.axis_value = 1.0
	Controles.cambiar("cambiar_arma", Controles.de_texto({"t": "jb", "b": JOY_BUTTON_LEFT_SHOULDER}))
	Controles.cambiar("cambiar_lanzable", Controles.de_texto({"t": "ja", "e": JOY_AXIS_TRIGGER_LEFT, "v": 1}))
	Controles.cambiar("usar_vendas", Controles.de_texto({"t": "jb", "b": JOY_BUTTON_A}))
	Controles.cambiar("usar_botiquin", Controles.de_texto({"t": "jb", "b": JOY_BUTTON_DPAD_UP}))
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-hudmando-otros.png")
	var raton := InputEventMouseMotion.new()
	raton.relative = Vector2(20, 0)
	Input.parse_input_event(raton)
	await get_tree().process_frame
	print("HUD mando · tras mover el ratón: con mando %s (esperado: false)" % Controles.con_mando)
	Controles.restablecer()
	Guardado.escribir(antes)
	get_tree().quit()


# Con "--captura --llave": la llave de la jefa en el suelo (mapa.poner_llave), en la habitación más grande de un
# apartamento sin zombis y con la penumbra de siempre, con un arma épica al lado (soltar_arma: su luz morada también
# alumbra el suelo). Tres fotos: con la luz blanca de la llave (captura-llave-con.png), sin ella, oculta
# (captura-llave-sin.png), y con todo iluminado (captura-llave-luz.png). Se cierra
func probar_llave() -> void:
	set_process(false)
	var i := 1   # el apartamento con más habitaciones
	for j in range(1, planta.sitios.size()):
		if planta.sitios[j].has("apt") and planta.sitios[j].tipo != "viviendas" and (not planta.sitios[i].has("apt")
				or planta.sitios[j].apt.salas.size() > planta.sitios[i].apt.salas.size()):
			i = j
	await montar(i, 0, false)
	var apt: Dictionary = planta.sitios[i].apt
	for sala in apt.salas:
		mapa.vistas[sala.id] = true   # todo descubierto: sin niebla
		mapa.niebla[sala.id] = 0.0
	for z in get_tree().get_nodes_in_group("zombis"):
		z.queue_free()
	var grande: Dictionary = apt.salas[0]
	for s in apt.salas:
		if s.casillas > grande.casillas:
			grande = s
	# Johnny en medio de la habitación y la llave a 90 de él (donde siga siendo la misma habitación), con el bidón al lado
	var llave_en: Vector2 = grande.centro + Vector2(0, -90)
	for d in [Vector2(0, -90), Vector2(0, 90), Vector2(-90, 0), Vector2(90, 0)]:
		if mapa.zona_en(grande.centro + d) == grande.id:
			llave_en = grande.centro + d
			break
	johnny.position = grande.centro
	mapa.poner_llave(llave_en)
	soltar_arma("bate", llave_en + Vector2(70, 0), 3)   # y un arma épica al lado: su luz morada, como la de la llave pero de su color
	# y, al otro lado, un científico muerto con su página del dosier: su resplandor, el mismo que el de la llave (M14)
	var cientifico := CIENTIFICO.new()
	cientifico.mapa = mapa
	cientifico.zona = grande.id
	cientifico.montar(Historia.dosier(edificio).paginas[0], llave_en + Vector2(230, 0))
	mapa.cosas.add_child(cientifico)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.7, false).timeout
	print("Llave en el suelo: la llave existe %s · su resplandor %s (esperado: true y true)" % [
		mapa.cosas.has_node("Llave"), mapa.cosas.get_node("Llave").has_node("Resplandor")])
	Captura.foto("captura-llave-con.png")
	var resplandor: PointLight2D = mapa.cosas.get_node("Llave/Resplandor")
	resplandor.visible = false
	await get_tree().create_timer(0.3, false).timeout
	Captura.foto("captura-llave-sin.png")
	resplandor.visible = true
	luz.alternar()   # (sin penumbra)
	await get_tree().create_timer(0.3, false).timeout
	Captura.foto("captura-llave-luz.png")
	get_tree().quit()


# Con "--captura --caza": el acompañante va a por los zombis que ve (aliado.gd, cazar). En un apartamento con todo
# descubierto, solo el ferretero (martillo, alcance 80) acompaña a Johnny, quieto en lo más despejado de la habitación
# más grande. Un zombi en otra habitación, con pared en medio: el ferretero se queda en la fila. Otro despierto y
# quieto a unos 250, a la vista: deja la fila y va a por él (captura-caza-va.png), le da martillazos hasta matarlo y
# vuelve a su puesto junto a Johnny (captura-caza-vuelve.png). Cuenta en la terminal distancias y vida, con lo esperado
func probar_caza() -> void:
	set_process(false)
	var i := 1   # el apartamento con más habitaciones
	for j in range(1, planta.sitios.size()):
		if planta.sitios[j].has("apt") and planta.sitios[j].tipo != "viviendas" and (not planta.sitios[i].has("apt")
				or planta.sitios[j].apt.salas.size() > planta.sitios[i].apt.salas.size()):
			i = j
	await montar(i, 0, false)
	var sitio: Dictionary = planta.sitios[i]
	var apt: Dictionary = sitio.apt
	for sala in apt.salas:
		mapa.vistas[sala.id] = true   # todo descubierto: nada a oscuras
		mapa.niebla[sala.id] = 0.0
	for z in get_tree().get_nodes_in_group("zombis"):
		z.queue_free()
	# solo el ferretero en el equipo (el guardado de la prueba trae al policía, que mataría al zombi a tiros desde la fila)
	for a in supervivientes.equipo:
		a.queue_free()
	supervivientes.equipo.clear()
	var datos: Dictionary = Supervivientes.DATOS.ferretero.duplicate()
	datos.erase("rescate")
	var ferre: Aliado = supervivientes.crear(datos, "equipo")
	ferre.idx = 0
	supervivientes.equipo.append(ferre)
	mapa.cosas.add_child(ferre)
	# Johnny, quieto en lo más despejado de la habitación más grande; el ferretero, a su lado
	var grande: Dictionary = apt.salas[0]
	for s in apt.salas:
		if s.casillas > grande.casillas:
			grande = s
	johnny.position = grande.centro
	johnny.direccion = "e"
	johnny.get_node("Camara").reset_smoothing()
	ferre.position = johnny.position + Vector2(-40, 20)
	Aliado.borrar_huellas()
	await get_tree().create_timer(0.8).timeout
	var d_fila: float = ferre.position.distance_to(johnny.position)
	# 1) un zombi en otra habitación, con pared en medio: no lo ve, así que se queda en la fila
	var otra: Dictionary = {}
	for s in apt.salas:
		if s.id != grande.id and not mapa.muro_entre(ferre.position, s.centro).is_empty() and otra.is_empty():
			otra = s
	if otra.is_empty():
		print("Caza: ninguna habitación con pared en medio (no se prueba lo de no verlo)")
	else:
		var tras := meter_zombi("normal", otra.centro)
		tras.dormido = false
		tras.set_physics_process(false)
		await get_tree().create_timer(1.5).timeout
		print("Caza, zombi en otra habitación (a %d, con pared): el ferretero sigue en la fila, a %d de Johnny (esperado: menos de 80) · de caza %s (esperado: false)" % [
			roundi(ferre.position.distance_to(tras.position)), roundi(ferre.position.distance_to(johnny.position)), ferre.cazando])
		tras.queue_free()
		await get_tree().process_frame
	# 2) un zombi despierto y quieto a unos 250, a la vista, en la misma habitación
	var donde := Vector2.INF
	for lejos in [250.0, 200.0, 160.0]:
		for k in 64:
			var pos: Vector2 = johnny.position + Vector2.from_angle(k * TAU / 64.0) * lejos
			if donde == Vector2.INF and Planta.despejado(apt, pos, 20.0, grande.id) and Planta.lejos_de_muebles(sitio, pos, 34.0) \
					and mapa.muro_entre(ferre.position, pos).is_empty():
				donde = pos
		if donde != Vector2.INF:
			break
	if donde == Vector2.INF:
		print("Caza: no hay sitio para el zombi a la vista (¡mal!)")
		get_tree().quit()
		return
	var z := meter_zombi("normal", donde)
	z.dormido = false
	z.set_physics_process(false)   # quieto: ni anda ni ataca, para medir
	var d0: float = ferre.position.distance_to(z.position)
	await get_tree().create_timer(0.7).timeout
	print("Caza, zombi a la vista a %d de Johnny: el ferretero va a por él, de %d a %d (esperado: baja) · a %d de Johnny (esperado: más de %d) · de caza %s (esperado: true)" % [
		roundi(johnny.position.distance_to(z.position)), roundi(d0), roundi(ferre.position.distance_to(z.position)),
		roundi(ferre.position.distance_to(johnny.position)), roundi(d_fila), ferre.cazando])
	Captura.foto("captura-caza-va.png")
	var t := 0.0
	var foto_golpe := false   # (el martillazo, cuando el martillo da abajo: captura-caza-martillazo.png)
	while is_instance_valid(z) and z.estado != "muerto" and t < 8.0:
		await get_tree().create_timer(0.1).timeout
		t += 0.1
		if not foto_golpe and ferre.accion_t >= 0.3 and ferre.accion_t < 0.5:
			foto_golpe = true
			Captura.foto("captura-caza-martillazo.png")
	var como: String = "muerto" if not is_instance_valid(z) or z.estado == "muerto" else "vivo con %d" % z.vida
	print("Caza: a los %.1f s el zombi está %s (esperado: muerto) · el ferretero a %d de donde estaba el zombi (esperado: menos de 100)" % [
		t, como, roundi(ferre.position.distance_to(donde))])
	await get_tree().create_timer(2.5).timeout
	print("Caza: sin zombis a la vista, vuelve a la fila: a %d de Johnny (esperado: menos de 80) · de caza %s (esperado: false)" % [
		roundi(ferre.position.distance_to(johnny.position)), ferre.cazando])
	Captura.foto("captura-caza-vuelve.png")
	get_tree().quit()


# Con "--captura --gastro": el vómito de Gastroenteritis (mutaciones.gd) no cruza las paredes. En un apartamento,
# Johnny pegado a un tabique con un zombi justo detrás: el vómito no sale (no lo ve). El charco del vómito junto al
# tabique no quema a ese zombi, pero sí a otro de este lado. Y con otro zombi más lejos pero a la vista, el vómito
# sale a ese (captura-gastro-vuelo.png, captura-gastro-charco.png). Cuenta todo en la terminal y se cierra
func probar_gastro() -> void:
	set_process(false)
	var i := 1   # el apartamento con más habitaciones
	for j in range(1, planta.sitios.size()):
		if planta.sitios[j].has("apt") and planta.sitios[j].tipo != "viviendas" and (not planta.sitios[i].has("apt")
				or planta.sitios[j].apt.salas.size() > planta.sitios[i].apt.salas.size()):
			i = j
	await montar(i, 0, false)
	var sitio: Dictionary = planta.sitios[i]
	for sala in sitio.apt.salas:
		mapa.vistas[sala.id] = true   # todo descubierto: nada a oscuras
		mapa.niebla[sala.id] = 0.0
	for z in get_tree().get_nodes_in_group("zombis"):
		z.queue_free()
	await get_tree().process_frame
	# un tabique de una casilla con una habitación a cada lado, a la altura de una fila (Johnny a un lado, el zombi al otro)
	var johnny_en := Vector2.INF
	var tras_en := Vector2.INF
	var dc := 1
	for f in range(3, mapa.filas - 3):
		for c in range(3, mapa.cols - 3):
			for d in [1, -1]:
				var a: int = mapa.dueno[f * mapa.cols + c]
				var b: int = mapa.dueno[f * mapa.cols + c + 2 * d]
				if a >= 0 and b >= 0 and a != b and mapa.dueno[f * mapa.cols + c + d] == -1 and johnny_en == Vector2.INF \
						and mapa.dueno[f * mapa.cols + c - d] == a and mapa.dueno[f * mapa.cols + c + 3 * d] == b:
					dc = d
					johnny_en = Vector2(c + 0.5, f + 0.5) * 32.0
					tras_en = johnny_en + Vector2(52.0 * d, 0)   # 4 de la pared hacia dentro: dentro del charco
	if johnny_en == Vector2.INF:
		print("Gastro: no he encontrado ningún tabique (¡mal!)")
		get_tree().quit()
		return
	johnny.position = johnny_en
	johnny.get_node("Camara").reset_smoothing()
	var tras := meter_zombi("normal", tras_en)
	tras.set_physics_process(false)   # quietos, para la prueba
	var vomitos := func() -> Array:
		return johnny.get_parent().get_children().filter(func(n): return n.get("tipo") == "vomito" and not n.is_in_group("charcos"))
	# 1) solo hay un zombi, y está tras la pared (a unos 52 de Johnny, muy a tiro): no debe lanzar
	var lanzo: bool = mutaciones.actuar("gastro")
	print("Gastro, un zombi tras la pared (a %d): ¿lanza? %s (esperado: false) · vómitos en el aire %d (esperado: 0)" % [
		roundi(johnny.position.distance_to(tras.position)), lanzo, vomitos.call().size()])
	# 2) un charco de vómito en los pies de Johnny, pegado al tabique: no quema al de detrás pero sí a uno de este lado
	var cerca := meter_zombi("normal", johnny_en - Vector2(28.0 * dc, 0))
	cerca.set_physics_process(false)
	var charco: Node2D = load("res://escenas/armas/charco.tscn").instantiate()
	charco.tipo = "vomito"
	charco.position = johnny_en
	johnny.get_parent().add_child(charco)
	await get_tree().create_timer(0.4).timeout
	print("Gastro, charco pegado al tabique: el de este lado lo pisa %s (esperado: true) · el de detrás lo pisa %s (esperado: false)" % [
		cerca.pisando.has("acido"), tras.pisando.has("acido")])
	Captura.foto("captura-gastro-charco.png")
	charco.queue_free()
	# 3) otro zombi, más lejos que el de detrás pero a la vista: el vómito sale a ese y cae en él, no en la pared
	var lejos_en := Vector2.INF
	for f in range(2, mapa.filas - 2):
		for c in range(2, mapa.cols - 2):
			var pos := Vector2(c + 0.5, f + 0.5) * 32.0
			var dist := pos.distance_to(johnny_en)
			if dist > 110.0 and dist < 260.0 and mapa.dueno[f * mapa.cols + c] == mapa.dueno[int(johnny_en.y / 32.0) * mapa.cols + int(johnny_en.x / 32.0)] \
					and mapa.muro_entre(johnny_en, pos).is_empty() and Planta.lejos_de_muebles(sitio, pos, 34.0) and lejos_en == Vector2.INF:
				lejos_en = pos
	if lejos_en == Vector2.INF:
		print("Gastro: no he encontrado sitio para el zombi lejano (¡mal!)")
		get_tree().quit()
		return
	var lejos := meter_zombi("normal", lejos_en)
	lejos.set_physics_process(false)
	cerca.queue_free()
	await get_tree().process_frame   # que ya no esté en el grupo: si no, el vómito iría a él (el más cercano)
	lanzo = mutaciones.actuar("gastro")
	var aire: Array = vomitos.call()
	var cae := Vector2.INF
	if not aire.is_empty():
		cae = aire[0].hasta
	print("Gastro, con otro zombi a %d a la vista: ¿lanza? %s (esperado: true) · cae a %d de ese zombi y a %d del de detrás de la pared" % [
		roundi(johnny.position.distance_to(lejos.position)), lanzo, roundi(cae.distance_to(lejos.position)), roundi(cae.distance_to(tras.position))])
	await get_tree().create_timer(0.2).timeout
	Captura.foto("captura-gastro-vuelo.png")
	await get_tree().create_timer(0.6).timeout
	print("Gastro: el charco cae sobre el zombi a la vista, que lo pisa %s (esperado: true) · el de detrás de la pared %s (esperado: false)" % [
		lejos.pisando.has("acido"), tras.pisando.has("acido")])
	get_tree().quit()


# Con "--captura --equilibrio": los números del equilibrio del 27 oct, contados en la terminal con lo esperado. En el
# apartamento más grande, sin zombis: los talentos y la skin se suman (Ataque 5 y Camorrista 5 con el gymbro y con el
# portero); el daño mínimo de un golpe (Durito 3 con Insensible); Ninja (mata al zombi de al lado, pero como mucho una
# vez cada 5 s; lo que le quitaría a un jefe); Ajolote (1 cada 5 s); la fregona, el
# cuchillo, la MP5 y la cura de la médica; su propia granada a los pies (como mucho 25); los premios del reto
# del día y los billetes de los jefes. La segunda parte (27 oct, tarde): el tope de curas (2 botiquines y 3 vendas; un
# armarito abierto con la mochila llena deja el botiquín en el suelo y Johnny grita «¡NO PUEDO LLEVAR MÁS!», captura-equilibrio-tope.png) y
# qué hay en los armaritos de la planta; Ninja con el guardia o el zombi de la llave (un 25 %); los números de los
# jefes, las mutaciones y los aliados; el reto «Sin curas» en la farmacia. Al final sube a la planta 2 con el incendio
# superado: el aviso con su premio (captura-equilibrio-incendio.png). Se cierra
func probar_equilibrio() -> void:
	set_process(false)
	var i := 1   # el apartamento con más habitaciones
	for j in range(1, planta.sitios.size()):
		if planta.sitios[j].has("apt") and planta.sitios[j].tipo != "viviendas" and (not planta.sitios[i].has("apt")
				or planta.sitios[j].apt.salas.size() > planta.sitios[i].apt.salas.size()):
			i = j
	await montar(i, 0, false)
	for z in get_tree().get_nodes_in_group("zombis"):
		z.queue_free()
	var grande: Dictionary = planta.sitios[i].apt.salas[0]
	for s in planta.sitios[i].apt.salas:
		if s.casillas > grande.casillas:
			grande = s
	johnny.position = grande.centro
	johnny.modo = "quieto"   # que no pegue ni dispare solo
	var antes: Dictionary = johnny.stats.duplicate()
	var skin_antes: String = johnny.skin

	# ── Los talentos y la skin se suman ──
	johnny.stats.dano = 1.5
	johnny.stats.dano_cuerpo = 1.5
	johnny.coger("cuchillo")
	johnny.vestir("gymbro")
	var cuchillo: float = johnny.arma().dano
	johnny.coger("fregona")
	johnny.vestir("portero")
	var fregona: float = johnny.arma().dano
	print("Ataque 5 + Camorrista 5: cuchillo con el gymbro %.1f (esperado: 9 × 2,5 = 22,5) · fregona con el portero %.1f (esperado: 10 × 3 = 30)" % [
		cuchillo, fregona])
	johnny.vestir(skin_antes)

	# ── El daño mínimo de un golpe ──
	johnny.stats.esquiva_sola = 0
	johnny.escudo = 0.0
	johnny.stats.armadura = 6   # (Durito al máximo: 6 desde el 15 nov, 2 por punto)
	johnny.stats.dano_recibido = 0.5
	johnny.invulnerable = 0.0
	var v0: int = johnny.vida
	johnny.recibir_dano(10)
	var con_las_dos: int = v0 - johnny.vida
	johnny.stats.dano_recibido = 1.0
	johnny.invulnerable = 0.0
	v0 = johnny.vida
	johnny.recibir_dano(10)
	print("Un golpe de 10 con Durito 3 e Insensible quita %d (esperado: 3, el mínimo) · con Durito 3 solo, %d (esperado: 4)" % [
		con_las_dos, v0 - johnny.vida])

	# ── Ninja: sin moverse en la esquiva (velocidad 0), un zombi duro pegado a Johnny ──
	johnny.invencible = true
	johnny.stats.ninja = true
	johnny.stats.velocidad = 0.0
	johnny.ninja_t = 0.0
	var muere := []
	for espera in [0.0, 1.2, 3.5]:   # esquivas a 0, ~1,5 y ~5,3 s: la del medio cae dentro de los 5 s
		await get_tree().create_timer(espera, false).timeout
		var zombi: Node2D = meter_zombi("normal", johnny.position + Vector2(40, 0))
		zombi.vida = 500
		await get_tree().process_frame
		johnny.esquiva_espera = 0.0
		johnny.esquivar(Vector2.RIGHT)
		await get_tree().create_timer(0.3, false).timeout
		muere.append(not is_instance_valid(zombi) or zombi.estado == "muerto")
		if is_instance_valid(zombi):
			zombi.queue_free()
	print("Ninja: el zombi de al lado muere en cada esquiva %s (esperado: [true, false, true]) · a un jefe de 1500 le quitaría %d (esperado: 30)" % [
		muere, ceili(1500 * johnny.NINJA_JEFE)])
	johnny.invencible = false

	# ── Ajolote: 1 punto, por debajo de la mitad de la vida (hasta donde cura) ──
	johnny.stats.regenera = 1
	johnny.vida = roundi(johnny.stats.vida_max * johnny.REGENERA_TOPE) - 10
	johnny.regenera_t = 0.0
	v0 = johnny.vida
	await get_tree().create_timer(5.3, false).timeout
	print("Ajolote 1: en 5,3 s cura %d (esperado: 1)" % (johnny.vida - v0))
	johnny.stats = antes

	# ── Las armas, la médica y la granada propia ──
	var fr: Dictionary = Armas.datos("fregona")
	var cu: Dictionary = Armas.datos("cuchillo")
	var mp: Dictionary = Armas.datos("mp5")
	var med: Dictionary = Supervivientes.DATOS.medico.habilidad
	print("Fregona %d por golpe (esperado: 10) · cuchillo %.1f golpes por segundo (esperado: 3.0) · MP5 %d por bala (esperado: 5) · la médica cura %d cada %.1f s (esperado: 5 cada 6.0)" % [
		fr.dano, cu.ritmo, mp.dano, med.cura, med.cada])
	# una granada a los pies de Johnny: le quita como mucho 25 (menos, si lleva Durito)
	johnny.invulnerable = 0.0
	johnny.escudo = 0.0
	lanzables.poner("granada", maxi(lanzables.cuantas("granada"), 1))
	lanzables.tipo = "granada"
	lanzables.lanzar(johnny.global_position)
	v0 = johnny.vida
	await get_tree().create_timer(2.8, false).timeout
	print("Su propia granada, a sus pies, le quita %d (esperado: 25 o menos, y más de 0; Durito del guardado %d)" % [
		v0 - johnny.vida, johnny.stats.armadura])

	# ── El tope de curas y los armaritos ──
	print("Tope: con 1 botiquín cabe otro %s, con 2 %s · con 2 vendas cabe otra %s, con 3 %s (esperado: true, false, true, false)" % [
		Objetos.cabe(["botiquin"], "botiquin"), Objetos.cabe(["botiquin", "botiquin"], "botiquin"),
		Objetos.cabe(["vendas", "vendas"], "vendas"), Objetos.cabe(["vendas", "vendas", "vendas"], "vendas")])
	var dentro := []
	for sitio in planta.sitios:
		if not sitio.get("armaritos", []).is_empty():
			dentro.append(sitio.armaritos.map(func(a): return a.dentro))
	print("Los armaritos de la planta, piso a piso: %s (esperado, M78: en cada piso, un botiquin en un baño al azar y vendas en los demás)" % [dentro])
	if not mapa.armaritos.is_empty():
		var armarito: Node2D = mapa.armaritos[0]
		mochila.assign(["botiquin", "botiquin"])
		johnny.position = armarito.position + Vector2(0, 70)
		armarito.datos.dentro = "botiquin"
		abrir_armarito(armarito)
		await get_tree().create_timer(1.0, false).timeout
		var en_el_suelo: Array = mapa.cosas.get_children().filter(func(c): return c.get("al_no_caber") is Callable and c.al_no_caber.is_valid())
		if not en_el_suelo.is_empty():
			johnny.position = en_el_suelo[0].position   # lo pisa: no le cabe y lo dice
		await get_tree().create_timer(0.4, false).timeout
		Captura.foto("captura-equilibrio-tope.png")
		print("Armarito con 2 botiquines en la mochila: sigue habiendo %d (esperado: 2) · el botiquín se queda en el suelo %s (esperado: true)" % [
			mochila.count("botiquin"), not en_el_suelo.is_empty() and is_instance_valid(en_el_suelo[0])])
		mochila.clear()

	# ── Ninja con el guardia (o el zombi de la llave): un 25 % de su vida por golpe, no de un golpe ──
	var stats_antes: Dictionary = johnny.stats.duplicate()
	johnny.invencible = true
	johnny.stats.ninja = true
	johnny.stats.velocidad = 0.0
	johnny.ninja_t = 0.0
	var guardia_n: Node2D = meter_zombi("normal", johnny.position + Vector2(40, 0))
	guardia_n.vida_max = 180   # como el zombi de la llave con la Alerta 5 (el guardia, igual: Zombi.importante)
	guardia_n.vida = 180
	guardia_n.importante = true
	await get_tree().process_frame
	johnny.esquiva_espera = 0.0
	johnny.esquivar(Vector2.RIGHT)
	await get_tree().create_timer(0.3, false).timeout
	print("Ninja al zombi de la llave de 180: le deja %d (esperado: 135)" % (guardia_n.vida if is_instance_valid(guardia_n) else -1))
	if is_instance_valid(guardia_n):
		guardia_n.queue_free()
	johnny.invencible = false
	johnny.stats = stats_antes

	# ── Los jefes, las mutaciones y los aliados ──
	var vidas := {}
	for jefe in ["bombero", "cocinero", "modista", "mascota"]:
		var uno: Node = ZOMBIS[jefe].instantiate()
		vidas[jefe] = uno.vida_max
		uno.free()
	print("Vidas: %s (esperado: bombero 500, cocinero 500, modista 480, mascota 480)" % vidas)
	print("Bombero gira cada %s s (esperado: [22, 18]) · ácido del Glotón cada %.1f s (esperado: 1.0) · salto del Gymbro %s s (esperado: [1.1, 0.7]) · aviso del rebote de la mascota %.1f s (esperado: 0.3)" % [
		load("res://scripts/jefes/bombero.gd").ESPERA_GIRO, load("res://scripts/jefes/gloton.gd").ACIDO_CADA,
		load("res://scripts/jefes/gymbro.gd").VUELO, load("res://scripts/jefes/mascota.gd").AVISO_REBOTE])
	var mut: Dictionary = Mutaciones.MUT
	print("Mutaciones: Caníbal %.2f · Insensible %.2f · Endurecimiento %d · Ansiedad +%d %% por zombi · Locura cada %.0f s a %.0f (esperado: 0.02, 0.75, 50, 10, 6 y 200)" % [
		mut.canibal.cura, mut.insensible.dano, mut.endurecimiento.escudo, roundi(mut.ansiedad.cada_zombi * 100),
		mut.locura.cada, mut.locura.radio])
	var poli: Dictionary = Supervivientes.DATOS.policia.habilidad
	var tec: Dictionary = Supervivientes.DATOS.tecnico.habilidad
	print("Policía dispara cada %.1f s (esperado: 0.8) · el técnico aturde %.1f s cada %.1f s (esperado: 1.5 cada 3.0)" % [
		poli.cada, tec.segundos, tec.cada])

	# ── El dinero ──
	print("Billetes de un jefe %d (esperado: 10)" % BILLETES_JEFA)
	eventos.evento = "incendio"
	eventos.empezado = true
	var d0: int = dolares
	await subir()
	print("Subiendo con el incendio superado: dólares %d → %d (esperado: +3) · planta %d (esperado: 2) · dice «%s»" % [
		d0, dolares, planta.num, aviso.text])
	await get_tree().create_timer(0.4, false).timeout
	Captura.foto("captura-equilibrio-incendio.png")
	get_tree().quit()


# Con "--captura --relato": los textos de la historia (historia.gd, RELATOS; ui/relato.gd), en el idioma de la prueba.
# La introducción, por su camino de verdad (el _ready de partida.gd, con la sala en negro desde el primer fotograma), y
# con todas las formas de pasar de línea; el final de los Apartamentos, agarrando la escalera, y que después sale el
# cartel (captura-relato-cartel-<idioma>.png); el del centro comercial, y saltarlo con B. Una foto de cada uno
# (captura-relato-<id>-<idioma>.png). Que quedan apuntados, que no se repiten, que no salen en el reto y que el guardado
# de verdad sigue igual. Lo que comprueba lo escribe en la terminal
func probar_relato() -> void:
	var abierto := func() -> Relato:
		for h in get_children():
			if h is Relato and h.is_processing_input():
				return h
		return null
	var pulsar := func(evento: InputEvent) -> void:
		Input.parse_input_event(evento)
		await get_tree().create_timer(0.25).timeout
	var tecla := func(codigo: Key) -> InputEventKey:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.pressed = true
		return e
	var clic := func(boton: MouseButton) -> InputEventMouseButton:
		var e := InputEventMouseButton.new()
		e.button_index = boton
		e.pressed = true
		return e
	var mando := func(boton: JoyButton) -> InputEventJoypadButton:
		var e := InputEventJoypadButton.new()
		e.button_index = boton
		e.pressed = true
		return e
	var toque := InputEventScreenTouch.new()
	toque.pressed = true
	var guardado_real := FileAccess.get_modified_time("user://guardado.json")
	# la introducción: ya está abierta desde el _ready, y lo primero que se dibuja es negro (el pie, abajo, aparte)
	await RenderingServer.frame_post_draw
	var foto := get_viewport().get_texture().get_image()
	var encendidos := 0
	for x in range(0, foto.get_width(), 4):
		for y in range(0, foto.get_height() - 60, 4):
			if foto.get_pixel(x, y).v > 0.02:
				encendidos += 1
	var r: Relato = abierto.call()
	print("Relato · intro: abierta %s · juego parado %s · cambiando %s · píxeles encendidos en el primer fotograma %d (esperado: true, true, false, 0)" % [
		r != null, get_tree().paused, cambiando, encendidos])
	var paso_antes := guia.paso
	# sola: la primera línea al cabo de ESPERA y la segunda cuando toca
	await get_tree().create_timer(Relato.ESPERA + 0.1).timeout
	var sola := r.vistas
	await get_tree().create_timer(Relato.POR_LINEA + r.lineas[0].text.length() * Relato.POR_LETRA + 0.1).timeout
	print("Relato · sin tocar nada: %d línea y luego %d (esperado: 1, 2)" % [sola, r.vistas])
	# lo que no pasa de línea
	var antes := r.vistas
	for evento: InputEvent in [InputEventMouseMotion.new(), clic.call(MOUSE_BUTTON_WHEEL_UP), tecla.call(KEY_ALT), tecla.call(KEY_F11)]:
		await pulsar.call(evento)
	print("Relato · ratón movido, rueda, Alt y F11: %d líneas (esperado: %d)" % [r.vistas, antes])
	await pulsar.call(tecla.call(KEY_SPACE))
	var con_tecla := r.vistas
	await pulsar.call(clic.call(MOUSE_BUTTON_LEFT))
	var con_clic := r.vistas
	await pulsar.call(toque)
	print("Relato · tecla %d, clic %d, toque %d (esperado: %d, %d, %d; el toque, una sola)" % [con_tecla, con_clic, r.vistas, antes + 1, antes + 2, antes + 3])
	await pulsar.call(mando.call(JOY_BUTTON_A))
	while r.vistas < r.lineas.size():   # (las que queden, también con el mando)
		await pulsar.call(mando.call(JOY_BUTTON_A))
	await get_tree().create_timer(Relato.FUNDIDO).timeout
	print("Relato · botón del mando: %d de %d líneas · alto del texto %d de %d · sigue abierta %s (esperado: todas, true)" % [
		r.vistas, r.lineas.size(), r.columna.size.y, get_viewport().get_visible_rect().size.y, abierto.call() != null])
	Captura.foto("captura-relato-intro-%s.png" % Idioma.actual)
	await pulsar.call(mando.call(JOY_BUTTON_A))
	await get_tree().create_timer(Relato.FUNDIDO).timeout
	print("Relato · otra pulsación la cierra: abierta %s · juego parado %s · apuntada %s (esperado: false, false, true)" % [
		abierto.call() != null, get_tree().paused, "intro" in Guardado.cargar().relatos])
	# Al cerrarla, Johnny no hace caso a los mandos mientras se va el negro y medio segundo más: el clic izquierdo (que la
	# prueba deja pulsado desde antes) no le hace atacar
	var ataca_al_cerrar: bool = johnny.ataque_t >= 0.0
	print("Relato · al cerrarla, Johnny sin mandos %s · atacando con el clic pulsado %s (esperado: true, false)" % [johnny.sin_mandos > 0.0, ataca_al_cerrar])
	# (con --guiado, la guía de la primera partida espera a que se cierre y entonces empieza)
	print("Relato · guía activa %s: paso durante la intro «%s», al cerrarla «%s» (con --guiado: «», «»)" % [guia.activa, paso_antes, guia.paso])
	Captura.foto("captura-relato-sala.png")   # (la sala de siempre)
	# el final de los Apartamentos, agarrando la escalera: desde el 16 nov ya no sale su relato (sale al empezar en el centro
	# comercial por primera vez), solo el cartel del final
	planta.num = Planta.PLANTAS
	subir_al_helicoptero()
	await get_tree().create_timer(Relato.FUNDIDO + 0.5).timeout
	print("Relato · al agarrar la escalera de los Apartamentos: abierta %s · acabada %s · abierto «%s» · apuntado %s (esperado: false, true, fin, false)" % [
		abierto.call() != null, terminada, menus.abierto, "apartamentos" in Guardado.cargar().relatos])
	Captura.foto("captura-relato-cartel-%s.png" % Idioma.actual)
	# (18 nov) el del centro comercial tampoco sale al irse en su helicóptero: sale al empezar la Torre por primera vez
	print("Relato · el del centro comercial: sale al empezar «%s» · al irse del centro, nada: %s (esperado: «torre», true)" % [
		RELATO_AL_EMPEZAR.find_key("centro"), "centro" in RELATO_AL_EMPEZAR.values()])
	# y su relato, como sale al elegir el centro comercial por primera vez (partida._ready: ver_relato("apartamentos"))
	ver_relato("apartamentos")
	await get_tree().create_timer(Relato.ESPERA + 0.1).timeout
	r = abierto.call()
	while r.vistas < r.lineas.size():
		await pulsar.call(tecla.call(KEY_SPACE))
	await get_tree().create_timer(Relato.FUNDIDO).timeout
	print("Relato · apartamentos: alto del texto %d" % r.columna.size.y)
	Captura.foto("captura-relato-apartamentos-%s.png" % Idioma.actual)
	await pulsar.call(tecla.call(KEY_SPACE))
	await get_tree().create_timer(Relato.FUNDIDO + 0.5).timeout
	print("Relato · apartamentos cerrado: abierta %s · apuntado %s · otra vez: %s (esperado: false, true, false)" % [
		abierto.call() != null, "apartamentos" in Guardado.cargar().relatos, puede_relato("apartamentos")])
	# el del centro comercial; luego, otra vez, saltándolo con B a la primera
	ver_relato("centro")
	await get_tree().create_timer(Relato.ESPERA + 0.1).timeout
	r = abierto.call()
	while r.vistas < r.lineas.size():
		await pulsar.call(tecla.call(KEY_ENTER))
	await get_tree().create_timer(Relato.FUNDIDO).timeout
	print("Relato · centro: alto del texto %d" % r.columna.size.y)
	Captura.foto("captura-relato-centro-%s.png" % Idioma.actual)
	await pulsar.call(tecla.call(KEY_ENTER))
	var repetir := puede_relato("centro")
	Guardado.cambiar(func(g): g.relatos.erase("centro"))
	Garaje.activo = true
	var en_el_reto := puede_relato("centro")
	Garaje.activo = false
	ver_relato("centro")
	await get_tree().create_timer(Relato.ESPERA + 0.1).timeout
	await pulsar.call(mando.call(JOY_BUTTON_B))
	await get_tree().create_timer(Relato.FUNDIDO).timeout
	print("Relato · ya salido, otra vez: %s · en el garaje del reto: %s · saltado con B: abierta %s (esperado: false, false, false)" % [
		repetir, en_el_reto, abierto.call() != null])
	print("Relato · apuntados: %s · guardado de prueba: %s · el de verdad sin tocar: %s" % [Guardado.cargar().relatos, Guardado.archivo,
		FileAccess.get_modified_time("user://guardado.json") == guardado_real])
	get_tree().quit()


# Con "--captura --tutorial": los tutoriales (tutoriales.gd, ui/tutorial.gd). Empieza con todos sin ver: la ventana de
# «Cómo se juega» con el juego parado (captura-tutorial-ventana.png); otro pedido mientras está abierta sale detrás
# (captura-tutorial-cola.png); al cerrarlos, el juego sigue y no se repiten. La lista del apartado Tutorial desde la
# pausa (con su botón: captura-tutorial-pausa.png), con los vistos y los «???» (captura-tutorial-lista.png). El del
# baúl sale antes de abrirlo y, al cerrarlo, se abre el baúl; con la casilla de Ayudas apagada no sale ninguno. Y el
# texto de una ficha con teclado y en el móvil
# Con "--captura --edificio torre --tutoriales-torre": la ficha «Torre Velaria» (captura-tutorial-torre.png). Luego se cierra
func probar_tutoriales_torre() -> void:
	Tutoriales.olvidar()
	tutoriales_prueba = true
	var ventana := func() -> Tutorial:
		for h in get_children():
			if h is Tutorial and not h.is_queued_for_deletion():
				return h
		return null
	await get_tree().create_timer(0.3).timeout
	tutorial("torre")
	await get_tree().create_timer(0.8).timeout
	var t: Tutorial = ventana.call()
	# (los que ya estaban en la cola, como «Cambiar de arma» al coger la pistola, salen antes: se cierran)
	while t and t.id != "torre":
		t.cerrar()
		await get_tree().create_timer(0.6).timeout
		t = ventana.call()
	print("Tutorial torre · abierta: %s (esperado: torre)" % (t.id if t else "ninguna"))
	Captura.foto("captura-tutorial-torre.png")
	if t:
		t.cerrar()
	await get_tree().create_timer(0.5).timeout
	# (hasta el 9 dic, también el de «Peligros de la torre» al entrar en el primer departamento con viento, cámaras o gas:
	# dormido desde que se quitaron los departamentos)
	get_tree().quit()


# Con "--captura --tutoriales-alto" (y --lang para otro idioma): abre la ventana de cada tutorial, una a una, y mide cuál es la
# más alta, para ver que con la letra lisa (más grande que la pixelada) ninguna se sale de la pantalla. Foto de la más alta:
# captura-tutorial-mas-alto.png. Luego se cierra
func probar_tutoriales_alto() -> void:
	Tutoriales.olvidar()
	tutoriales_prueba = true
	guia.activa = false
	var alto_pantalla := get_viewport().get_visible_rect().size.y
	var mas_alto := ""
	var maximo := 0.0
	for id: String in Tutoriales.LISTA:
		var t := Tutorial.ventana(self, id)
		await get_tree().process_frame
		await get_tree().process_frame
		var panel: Control = t.get_child(0).get_child(0).get_child(0)
		if panel.size.y > maximo:
			maximo = panel.size.y
			mas_alto = id
		t.queue_free()
		await get_tree().process_frame
	print("Tutorial · el más alto: «%s», %d de %d de alto · cabe: %s (esperado: true)" % [mas_alto, maximo, alto_pantalla,
		maximo <= alto_pantalla])
	Tutorial.ventana(self, mas_alto)
	await get_tree().create_timer(0.8).timeout
	Captura.foto("captura-tutorial-mas-alto.png")
	get_tree().quit()


# Con --tutorial-rescate: al entrar donde está el superviviente encerrado sale la ventana de su rescate
# (rescate_<el suyo>: en los Apartamentos, rescate_horda) y, al salir al pasillo de su planta, la de los supervivientes
# (16 nov; con --edificio centro o torre, las de allí; captura-tutorial-rescate.png)
func probar_tutorial_rescate() -> void:
	Tutoriales.olvidar()
	tutoriales_prueba = true
	guia.activa = false
	Guardado.cambiar(func(g): g.ajustes.tutoriales = true)
	for id in Tutoriales.LISTA:   # (que no se cuelen las de siempre: Cómo se juega, la del edificio, la pistola...)
		if not id.begins_with("rescate_") and id != "supervivientes":
			Tutoriales.apuntar(id)
	var ventana := func() -> Tutorial:
		for h in get_children():
			if h is Tutorial and not h.is_queued_for_deletion():
				return h
		return null
	await get_tree().create_timer(0.5).timeout
	if ventana.call():
		ventana.call().cerrar()
	await supervivientes.probar_aqui(false)
	await get_tree().create_timer(1.2).timeout
	var t: Tutorial = ventana.call()
	var tipo: String = supervivientes.rescate.def.get("rescate", "horda")
	print("Tutorial del rescate · %s · ventana %s (esperado: rescate_%s)" % [supervivientes.rescate.def.id, t.id if t else "ninguna", tipo])
	Captura.foto("captura-tutorial-rescate.png")
	if t:
		t.cerrar()
	await get_tree().create_timer(0.5).timeout
	await montar(0, 0, false)
	await get_tree().create_timer(1.2).timeout
	t = ventana.call()
	print("Tutorial del rescate · en el pasillo: %s (esperado: supervivientes)" % (t.id if t else "ninguna"))
	Captura.foto("captura-tutorial-supervivientes.png")
	var escena := get_tree()
	if t:
		t.cerrar()
	await escena.create_timer(0.5).timeout
	escena.quit()


# Con --tutorial-mutageno: el primer mutágeno que consigue Johnny (al llenar la barra: llenar_mutageno, 19 nov) trae su
# tutorial (la parte 3 del mutágeno, 15 nov; captura-tutorial-mutageno.png)
func probar_tutorial_mutageno() -> void:
	Tutoriales.olvidar()
	for otro in ["cambiar_arma", "lanzables", "armas"]:   # (lleva pistola y lanzables: que no salgan antes los suyos)
		Tutoriales.apuntar(otro)
	tutoriales_prueba = true
	guia.activa = false
	Guardado.cambiar(func(g): g.ajustes.tutoriales = true)
	await get_tree().create_timer(0.5).timeout
	llenar_mutageno(MUTAGENO_BARRA)
	await get_tree().create_timer(1.5).timeout
	var t: Tutorial = null
	for h in get_children():
		if h is Tutorial and not h.is_queued_for_deletion():
			t = h
	print("Tutorial del mutágeno · mutágeno %d · ventana %s (esperado: 1 · mutageno)" % [mutageno, t.id if t else "ninguna"])
	Captura.foto("captura-tutorial-mutageno.png")
	var escena := get_tree()
	if t:
		t.cerrar()
	await escena.create_timer(0.5).timeout
	escena.quit()


func probar_tutorial() -> void:
	Tutoriales.olvidar()
	Tutoriales.apuntar("cambiar_arma")   # (Johnny lleva la pistola y lanzables: si no, sus ventanas se cuelan las
	Tutoriales.apuntar("lanzables")      # primeras, M97; para la cola, la de la horda)
	tutoriales_prueba = true
	guia.activa = false   # (la guía de la primera partida tapa «Cómo se juega» y otros: tiene su prueba, --guiado)
	Guardado.cambiar(func(g): g.ajustes.tutoriales = true)   # (por si el guardado de prueba los tiene apagados)
	var ventana := func() -> Tutorial:
		for h in get_children():
			if h is Tutorial and not h.is_queued_for_deletion():
				return h
		return null
	await get_tree().create_timer(0.3).timeout
	tutorial("jugar")
	await get_tree().create_timer(0.8).timeout
	print("Tutorial · «Cómo se juega» abierta: %s · juego parado: %s (esperado: true, true)" % [ventana.call() != null, get_tree().paused])
	Captura.foto("captura-tutorial-ventana.png")
	tutorial("horda")
	tutorial("jugar")   # (repetido: no se pone dos veces en la cola)
	print("Tutorial · en la cola: %s (esperado: jugar y horda)" % [cola_tutoriales])
	ventana.call().cerrar()
	await get_tree().create_timer(1.2).timeout
	var t: Tutorial = ventana.call()
	print("Tutorial · al cerrar, la siguiente: %s (esperado: horda)" % (t.id if t else "ninguna"))
	Captura.foto("captura-tutorial-cola.png")
	t.cerrar()
	await get_tree().create_timer(0.5).timeout
	print("Tutorial · cerrados: juego parado %s, cola %s · vistos jugar %s, horda %s (esperado: false, [], true, true)" % [
		get_tree().paused, cola_tutoriales, Tutoriales.visto("jugar"), Tutoriales.visto("horda")])
	tutorial("jugar")
	await get_tree().create_timer(0.5).timeout
	print("Tutorial · «Cómo se juega» otra vez: %s (esperado: no sale)" % ("sale" if ventana.call() else "no sale"))
	# el primer botiquín en la mochila trae la ventana de las curas, la misma que las vendas: uno solo para las dos (M110)
	mochila.append("botiquin")
	await get_tree().create_timer(0.8).timeout
	t = ventana.call()
	print("Tutorial · al coger un botiquín: %s (esperado: curas)" % (t.id if t else "ninguna"))
	Captura.foto("captura-tutorial-curas.png")
	if t:
		t.cerrar()
	# y detrás, la del inventario: con lo primero que entra en la mochila, sea lo que sea (16 nov)
	await get_tree().create_timer(1.2).timeout
	t = ventana.call()
	print("Tutorial · después, la del inventario: %s (esperado: inventario)" % (t.id if t else "ninguna"))
	if t:
		t.cerrar()
	mochila.erase("botiquin")
	await get_tree().create_timer(0.5).timeout
	# el texto, con las teclas del jugador y con los botones del móvil
	var limpio := func(texto: String) -> String:
		var r := RegEx.create_from_string(r"\[/?color[^\]]*\]")
		return r.sub(texto, "", true)
	print("Tutorial · texto con teclado:\n" + limpio.call(Tutoriales.texto("jugar")))
	Tactil.activo = true
	print("Tutorial · texto en el móvil:\n" + limpio.call(Tutoriales.texto("lanzables")))
	Tactil.activo = false
	# la lista, desde la pausa
	pausar()
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-tutorial-pausa.png")
	for b: Button in menus.fondo.find_children("*", "Button", true, false):
		if b.text == Idioma.t("Tutorial"):   # (en francés es «Tutoriel»)
			b.pressed.emit()
	await get_tree().create_timer(0.4).timeout
	var lista: Tutorial = null
	for h in menus.get_children():
		if h is Tutorial:
			lista = h
	print("Tutorial · lista abierta desde la pausa: %s · pausa escondida: %s · ??? : %d de %d (esperado: true, true, %d)" % [
		lista != null, not menus.fondo.visible, lista.botones.values().filter(func(b): return b.disabled).size(),
		Tutoriales.LISTA.size(), Tutoriales.LISTA.size() - 7])   # (a la vista: jugar, siempre; atacar, que lo apunta jugar; cambiar_arma, lanzables, horda, curas e inventario)
	lista.ver("lanzables")
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-tutorial-lista.png")
	lista.cerrar()
	await get_tree().create_timer(0.2).timeout
	print("Tutorial · lista cerrada: pausa a la vista %s, abierto «%s» (esperado: true, pausa)" % [menus.fondo.visible, menus.abierto])
	seguir()
	await get_tree().create_timer(0.3).timeout
	# el del baúl, antes del baúl
	abrir_cosas("baul")
	await get_tree().create_timer(0.8).timeout
	t = ventana.call()
	print("Tutorial · al abrir el baúl, primero su ficha: %s · baúl abierto: «%s» (esperado: baul, «»)" % [
		t.id if t else "ninguna", inventario.abierto])
	t.cerrar()
	await get_tree().create_timer(0.3).timeout
	print("Tutorial · cerrada la ficha, abierto: «%s» · juego parado %s (esperado: «baul», true)" % [
		inventario.abierto, get_tree().paused])
	inventario.cerrar()
	await get_tree().create_timer(0.3).timeout
	# apagados en Opciones → Ayudas
	Guardado.cambiar(func(g): g.ajustes.tutoriales = false)
	tutorial("dolares")
	await get_tree().create_timer(0.5).timeout
	print("Tutorial · con la casilla de Ayudas apagada: %s (esperado: no sale)" % ("sale" if ventana.call() else "no sale"))
	Guardado.cambiar(func(g): g.ajustes.tutoriales = true)
	get_tree().quit()


# Con "--captura --logros": las ayudas de Opciones apagan los logros (logros.gd, AYUDAS). Sin ayudas, se consigue Manitas;
# con cada una de las tres encendida, no. Si se enciende a media partida sale el aviso y, aunque se apague luego, esa
# partida ya no da logros (la siguiente, sí). Con ayudas, los logros que ya se tenían se siguen cobrando, el ordenador lo
# avisa y los zombis matados no suman para Exterminador (ni en el guardado). Fotos: el aviso en pantalla
# (captura-logros-aviso.png), Opciones → Ayudas (captura-logros-opciones.png) y el programa Logros del ordenador
# (captura-logros-ordenador.png). Cuenta todo en la terminal, con lo esperado, y se cierra
func probar_logros() -> void:
	set_process(false)
	await get_tree().create_timer(0.3).timeout
	var limpiar := func() -> void:
		Guardado.cambiar(func(g):
			for a in Logros.AYUDAS:
				g.ajustes[a] = false
			g.logros = {}
			g.dolares = 100
			g.muertos = 0
			g.muertos_con_ayudas = 0)
		logros.con_ayudas = false
	var poner := func(ayuda: String, valor: bool) -> void:
		Guardado.cambiar(func(g): g.ajustes[ayuda] = valor)
	var estado := func(id: String) -> String:
		return Logros.estado(Guardado.cargar(), id)
	limpiar.call()
	# 1) sin ayudas se consigue
	logros.cumplir("manitas")
	print("Logros · sin ayudas, Manitas: %s · sin_logros: %s (esperado: conseguido, false)" % [estado.call("manitas"), logros.sin_logros()])
	# 2) con cada ayuda por separado, no
	for a in Logros.AYUDAS:
		limpiar.call()
		poner.call(a, true)
		logros.cumplir("manitas")
		print("Logros · con %s, Manitas: %s · sin_logros: %s (esperado: pendiente, true)" % [a, estado.call("manitas"), logros.sin_logros()])
	# 3) encendida a media partida: avisa, y apagada otra vez la partida sigue sin logros
	limpiar.call()
	await get_tree().process_frame
	poner.call("vida_entera", true)
	await get_tree().create_timer(0.3).timeout
	print("Logros · encendida a media partida: con_ayudas %s · aviso «%s» (esperado: true, «Con ayudas encendidas, en esta partida ya no se consiguen logros»)" % [
		logros.con_ayudas, aviso.text])
	Captura.foto("captura-logros-aviso.png")
	poner.call("vida_entera", false)
	logros.cumplir("manitas")
	print("Logros · apagada otra vez, Manitas: %s · sin_logros: %s (esperado: pendiente, true: toda la partida)" % [estado.call("manitas"), logros.sin_logros()])
	# 4) los conseguidos antes se cobran igual, y el ordenador avisa
	Guardado.cambiar(func(g): g.logros = {"desahucio": "conseguido"})
	var antes: int = Guardado.cargar().dolares
	abrir_ordenador()
	await get_tree().create_timer(0.4).timeout
	ordenador.abrir("logros")
	await get_tree().create_timer(0.3).timeout
	for sc in ordenador.ventana.find_children("*", "ScrollContainer", true, false):
		sc.scroll_vertical = 0   # la lista arriba del todo, para que se vea la nota
	await get_tree().process_frame
	Captura.foto("captura-logros-ordenador.png")
	ordenador.cobrar_logro("desahucio")
	print("Logros · con ayudas, cobrar Desahucio: %s · dólares +%d (esperado: cobrado, +20)" % [
		estado.call("desahucio"), Guardado.cargar().dolares - antes])
	await get_tree().create_timer(0.3).timeout   # (cobrar abre la ventana otra vez: que se pinte antes de cerrarla)
	ordenador.abrir("")
	ordenador.apagar()
	# 5) Exterminador: los zombis de una partida con ayudas no suman
	logros.muertos_antes = 10
	muertos = 5
	var con: int = logros.progreso("exterminador")
	logros.con_ayudas = false
	var sin: int = logros.progreso("exterminador")
	print("Logros · Exterminador, 10 de otras partidas y 5 de esta: con ayudas %d, sin ellas %d (esperado: 10, 15)" % [con, sin])
	await probar_logros_nuevos(limpiar)
	# 6) las partidas siguientes: a quien jugó con ayudas no se le cuentan en el guardado
	Guardado.cambiar(func(g): g.muertos = 20)
	logros.con_ayudas = true
	terminar(false)
	var fin := Guardado.cargar()
	print("Logros · al acabar con ayudas, 5 zombis: muertos %d, de ellos con ayudas %d · al empezar otra partida contarían %d (esperado: 25, 5, 20)" % [
		fin.muertos, fin.muertos_con_ayudas, fin.muertos - fin.muertos_con_ayudas])
	await get_tree().create_timer(0.5).timeout
	# 7) la advertencia, en Opciones → Ayudas
	var o := Opciones.abrir(self, null, johnny)
	o.ver("ayudas")
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-logros-opciones.png")
	o.cerrar()
	limpiar.call()
	get_tree().quit()


# Parte de --logros: los logros del M17 (28 oct). Lo que piden los que salen del guardado (meta) y el repaso que los da
# por conseguidos (revisar), con un solo aviso para todos (captura-logros-varios.png); los de los jefes (Desahucio solo
# con la portera, Sin un rasguño, Por los pelos, Visto y no visto y Cazajefes); Racha imparable (y que un golpe la
# corta); Arsenal completo; los de ganar (Jornada exprés, Sin tiritas, las alertas, Buena compañía, Empleado del mes y,
# en el garaje del reto del día, Reto aceptado y Ninguna regla me para); Contra la marea, y el programa Logros del ordenador por
# apartados (captura-logros-temas.png, arriba, y captura-logros-temas-abajo.png). Deja el guardado como estaba
func probar_logros_nuevos(limpiar: Callable) -> void:
	var copia := Guardado.cargar()
	var claves := ["skins", "skin", "bestiario", "paginas", "encontrados", "rescatados", "talentos", "edificios",
		"logros_cuentas", "dolares"]
	limpiar.call()
	logros.repasar = true
	var estados := func(ids: Array) -> String:
		var s := Guardado.cargar()
		return ", ".join(ids.map(func(id): return "%s %s" % [id, Logros.estado(s, id)]))
	var conseguidos := func() -> Array:
		var s := Guardado.cargar()
		return Logros.LISTA.filter(func(l): return Logros.estado(s, l.id) != "pendiente").map(func(l): return l.id)
	# 1) lo que piden los que salen del guardado
	var metas := {}
	for l in Logros.LISTA:
		if l.has("mira"):
			metas[l.id] = Logros.meta(l)
	print("Logros nuevos · %d en total · metas %s (esperado: 84, 42 y los 42 de las armas; comunidad 3, plantilla 3, horas_extra 3, reestructuracion 1, vestuario 4, naturalista 22, investigador 10, chatarrero 8, especialista 36, conserje_total 108, arsenal 9, todas_reglas 7, cazajefes 25, empleado_mes 10, liquidacion 1, cambio_look 1)" % [
		Logros.LISTA.size(), metas])
	# 2) el repaso: con todo eso en el guardado, conseguidos de golpe y en un solo aviso
	Guardado.cambiar(func(g):
		g.skins = Skins.LISTA.keys()
		g.skin = "gymbro"
		g.bestiario = Bestiario.LISTA.keys()
		g.paginas = []
		for id in Historia.DOSIERES:
			g.paginas.append_array(Historia.DOSIERES[id].paginas.map(func(p): return p.id))
		g.encontrados = Objetos.NOMBRES.keys()
		g.rescatados = supervivientes.de_edificio("apartamentos")
		g.talentos = {}
		for t in Talentos.LISTA:
			if t.rama == "militar":
				g.talentos[t.id] = t.max
		Guardado.edificio(g, "centro").completado = true
		g.logros_cuentas = {})
	logros.revisar()
	print("Logros nuevos · repaso: %s (esperado: liquidacion, reestructuracion, especialista, comunidad, cambio_look, vestuario, naturalista, investigador, chatarrero)" % [
		conseguidos.call()])
	await get_tree().create_timer(0.3).timeout
	print("Logros nuevos · el aviso: «%s» (esperado: ¡9 logros conseguidos! Míralos y cobra los premios en el ordenador)" % aviso.text)
	Captura.foto("captura-logros-varios.png")
	# 3) los jefes
	Guardado.cambiar(func(g): g.logros = {})
	var jefes := ["desahucio", "sin_rasguno", "por_los_pelos", "visto_y_no_visto"]
	var z1 := Node2D.new()
	johnny.vida = johnny.stats.vida_max
	logros.jefe_sale(z1)
	logros.pelea_t = 40.0
	logros.tocado_jefe = true
	logros.jefe_muerto("gloton", z1)
	print("Logros nuevos · el Glotón, 40 s de pelea, tocado y con toda la vida: %s (esperado: los cuatro pendientes)" % estados.call(jefes))
	var z2 := Node2D.new()
	johnny.vida = int(johnny.stats.vida_max * 0.05)
	logros.jefe_sale(z2)
	logros.pelea_t = 10.0
	logros.jefe_muerto("portera", z2)
	johnny.vida = johnny.stats.vida_max
	print("Logros nuevos · la portera, 10 s de pelea, sin tocar y con el 5 %% de vida: %s (esperado: los cuatro conseguidos)" % estados.call(jefes))
	z1.free()
	z2.free()
	var jefes_contados := int(Guardado.cargar().logros_cuentas.get("jefes", 0))
	Guardado.cambiar(func(g): g.logros_cuentas.jefes = 24)
	logros.jefe_muerto("gymbro", null)
	logros.revisar()
	print("Logros nuevos · jefes contados %d; con 24 y uno más: %s (esperado: 2, cazajefes conseguido)" % [
		jefes_contados, estados.call(["cazajefes"])])
	# 4) la racha: 29 seguidos no, 30 sí; un golpe la corta
	logros.racha = 0
	logros.mejor_racha = 0
	for i in 29:
		logros.zombi_muerto("pistola", false)
	var con_29 := estados.call(["racha"]) as String
	logros.zombi_muerto("pistola", false)
	logros.vida_antes = 100
	johnny.vida_cambiada.emit(90, 100)
	print("Logros nuevos · racha: con 29 %s, con 30 %s · tras un golpe racha %d, la mejor %d (esperado: pendiente, conseguido, 0, 30)" % [
		con_29, estados.call(["racha"]), logros.racha, logros.mejor_racha])
	# 5) el arsenal: con todas menos el MP5, el rifle no cuenta y el MP5 lo completa
	var sin_mp5: Array = Logros.arsenal().filter(func(id): return id != "mp5")
	Guardado.cambiar(func(g): g.logros_cuentas.armas = sin_mp5)
	logros.armas_usadas = sin_mp5.duplicate()
	logros.zombi_muerto("rifle", false)
	logros.revisar()
	var con_rifle := estados.call(["arsenal"]) as String
	logros.zombi_muerto("mp5", false)
	logros.revisar()
	print("Logros nuevos · arsenal: tras el rifle %s, tras el MP5 %s (esperado: pendiente, conseguido)" % [con_rifle, estados.call(["arsenal"])])
	# los de cada arma (M122): 3 niveles por arma (10, 50 y 200 durmientes con ella en la mano, sumando partidas); quemados
	# no cuentan, salvo con el lanzallamas. Con 9 guardados de la katana y uno más en esta partida, el primer nivel
	Guardado.cambiar(func(g):
		g.logros_cuentas.con_arma = {"katana": 9}
		for id in ["arma_katana_1", "arma_katana_2", "arma_bate_1", "arma_lanzallamas_1"]:
			g.logros.erase(id))
	logros.con_arma = {"katana": 9}
	logros.por_arma = {}
	logros.armas_avisadas = []
	var katana_9 := estados.call(["arma_katana_1"]) as String
	logros.zombi_muerto("katana", true)   # (quemado: no cuenta)
	var katana_quemado := estados.call(["arma_katana_1"]) as String
	logros.zombi_muerto("katana", false)
	print("Logros por arma · katana con 9: %s, con uno quemado: %s, con uno más: %s · progreso del nivel 2: %d/%d (esperado: pendiente, pendiente, conseguido · 10/50)" % [
		katana_9, katana_quemado, estados.call(["arma_katana_1"]), logros.progreso("arma_katana_2"), Logros.datos("arma_katana_2").meta])
	for i in 10:
		logros.zombi_muerto("lanzallamas", true)   # (con el lanzallamas, los quemados sí)
	print("Logros por arma · 10 quemados con el lanzallamas: %s · nombre «%s» · «%s» · apartado %s (esperado: conseguido · Lanzallamas: novato · Mata 10 sleepers con esta arma, sumando todas tus partidas. · arsenal_especial)" % [
		estados.call(["arma_lanzallamas_1"]), Logros.nombre_de("arma_lanzallamas_1"), Logros.desc_de("arma_lanzallamas_1"), Logros.datos("arma_lanzallamas_1").tema])
	logros.guardar_armas()
	print("Logros por arma · al guardarlos: %s (esperado: katana 10, lanzallamas 10) · en el ordenador se ve el de la katana: nivel 1 %s, nivel 2 %s (esperado: true, false: el 1 está sin cobrar)" % [
		Guardado.cargar().logros_cuentas.con_arma, Logros.toca_ver(Logros.datos("arma_katana_1"), Guardado.cargar()),
		Logros.toca_ver(Logros.datos("arma_katana_2"), Guardado.cargar())])
	Guardado.cambiar(func(g): g.logros["arma_katana_1"] = "cobrado")
	print("Logros por arma · cobrado el 1: nivel 1 %s, nivel 2 %s (esperado: false, true)" % [
		Logros.toca_ver(Logros.datos("arma_katana_1"), Guardado.cargar()), Logros.toca_ver(Logros.datos("arma_katana_2"), Guardado.cargar())])
	# 6) ganar: con la Alerta 5, en 100 s, sin curarse, con un vecino y con 9 ganadas antes
	var ganar := ["fin_jornada", "jornada_expres", "sin_tiritas", "alerta_naranja", "alerta_maxima", "buena_compania",
		"empleado_mes", "reto_aceptado", "todas_reglas"]
	Guardado.cambiar(func(g):
		g.logros = {}
		g.logros_cuentas.victorias = 9)
	var vecino: Aliado = supervivientes.crear(Supervivientes.DATOS.policia, "equipo")
	vecino.es_vecino = true
	supervivientes.equipo.append(vecino)
	var duracion_antes := duracion
	Alerta.nivel = 5
	duracion = 100.0
	logros.curado = false
	logros.partida_ganada()
	logros.revisar()
	print("Logros nuevos · ganar con la Alerta 5: %s (esperado: los 7 primeros conseguidos, reto_aceptado y todas_reglas pendientes)" % estados.call(ganar))
	supervivientes.equipo.erase(vecino)
	vecino.free()
	# y el garaje del reto del día (M125): superadas sus 25 oleadas con «Sin cuerpo a cuerpo», Reto aceptado; jugado con
	# las 5 condiciones, Ninguna regla me para
	Guardado.cambiar(func(g):
		g.logros = {}
		g.logros_cuentas.victorias = 0
		g.logros_cuentas.erase("condiciones"))
	Alerta.nivel = 0
	logros.garaje_jugado("cuerpo", true)
	var condiciones: Array = Guardado.cargar().logros_cuentas.get("condiciones", [])
	Guardado.cambiar(func(g): g.logros_cuentas.condiciones = Garaje.CONDICIONES.keys())
	logros.revisar()
	print("Logros nuevos · el garaje con «cuerpo», superado: condiciones %s · %s (esperado: [cuerpo]; reto_aceptado y, con las 5 condiciones, todas_reglas conseguidos; los demás pendientes)" % [
		condiciones, estados.call(ganar)])
	duracion = duracion_antes
	logros.curado = false
	# 7) la horda del pasillo: el logro, cuando ya se ha leído lo del premio
	Guardado.cambiar(func(g): g.logros = {})
	eventos.premio()
	var al_momento := estados.call(["contra_marea"]) as String
	await get_tree().create_timer(3.8, false).timeout
	print("Logros nuevos · horda vencida: al momento %s, a los 3,8 s %s (esperado: pendiente, conseguido)" % [al_momento, estados.call(["contra_marea"])])
	# 8) el ordenador, por apartados (con unos cuantos conseguidos, cobrados y a medias)
	Guardado.cambiar(func(g):
		g.logros = {"primer_turno": "cobrado", "fin_jornada": "cobrado", "desahucio": "conseguido", "vestuario": "conseguido"}
		g.logros_cuentas = {"jefes": 7, "victorias": 3, "armas": ["fregona", "pistola", "bate"]}
		g.skins = ["portero", "gloton"]
		g.skin = ""
		g.rescatados = ["policia"]
		g.talentos = {}
		g.edificios.erase("centro"))
	logros.repasar = false   # (para que se vea a medias lo que ya tiene en el guardado)
	abrir_ordenador()
	await get_tree().create_timer(0.4).timeout
	ordenador.abrir("logros")
	await get_tree().create_timer(0.3).timeout
	for sc in ordenador.ventana.find_children("*", "ScrollContainer", true, false):
		sc.scroll_vertical = 0
	await get_tree().process_frame
	Captura.foto("captura-logros-temas.png")
	print("Logros nuevos · ordenador: apartados %s (esperado: resumen, edificios, jefes, combate, armas, arsenal_cuerpo, arsenal_distancia, arsenal_especial, supervivientes, sorpresas, colecciones)" % [
		ordenador.ventana.find_child("archivador", true, false).temas.keys()])
	for sc in ordenador.ventana.find_children("*", "ScrollContainer", true, false):
		sc.scroll_vertical = 100000
	await get_tree().process_frame
	Captura.foto("captura-logros-temas-abajo.png")
	ordenador.abrir("")
	ordenador.apagar()
	# el guardado, como estaba
	Guardado.cambiar(func(g):
		for k in claves:
			g[k] = copia[k])
	limpiar.call()


# Con "--captura --flatulento": el alcance de la mutación Flatulento (mutaciones.gd, MUT; antes 70, ahora 140). En
# un apartamento con todo descubierto, Johnny en medio de su habitación más grande y tres zombis quietos en fila: a 50
# (dentro del alcance de antes), a 110 (solo dentro del de ahora) y a 190 (fuera de los dos). Al soltar los gases,
# los dos primeros se quedan paralizados 2 s y con el estado de gases (queman); el tercero, nada. Fotos de la nube (M37)
# saliendo (captura-flatulento-1.png), abierta hasta el radio (captura-flatulento.png) y deshaciéndose (-2); al final,
# que se ha ido. Cuenta todo en la terminal, con lo esperado, y se cierra
func probar_flatulento() -> void:
	set_process(false)
	var i := 1   # el apartamento con más habitaciones
	for j in range(1, planta.sitios.size()):
		if planta.sitios[j].has("apt") and planta.sitios[j].tipo != "viviendas" and (not planta.sitios[i].has("apt")
				or planta.sitios[j].apt.salas.size() > planta.sitios[i].apt.salas.size()):
			i = j
	await montar(i, 0, false)
	var apt: Dictionary = planta.sitios[i].apt
	for sala in apt.salas:
		mapa.vistas[sala.id] = true   # todo descubierto: sin niebla
		mapa.niebla[sala.id] = 0.0
	for z in get_tree().get_nodes_in_group("zombis"):
		z.queue_free()
	var grande: Dictionary = apt.salas[0]
	for s in apt.salas:
		if s.casillas > grande.casillas:
			grande = s
	johnny.position = grande.centro
	johnny.get_node("Camara").reset_smoothing()
	luz.alternar()   # (sin penumbra, para ver la nube)
	await get_tree().process_frame
	var zombis := []
	for d in [50.0, 110.0, 190.0]:
		var z := meter_zombi("normal", johnny.position + Vector2(d, 0))
		z.set_physics_process(false)   # quietos, para la prueba
		z.vida = 100000
		zombis.append(z)
	var lanzo: bool = mutaciones.actuar("flatulento")
	# la nube (M37): saliendo, del todo abierta (hasta el radio: el zombi de 110 dentro, el de 190 fuera) y deshaciéndose
	await get_tree().create_timer(0.15).timeout
	Captura.foto("captura-flatulento-1.png")
	await get_tree().create_timer(0.45).timeout
	Captura.foto("captura-flatulento.png")
	await get_tree().create_timer(0.6).timeout
	Captura.foto("captura-flatulento-2.png")
	var nube := func(): return johnny.get_parent().get_children().filter(func(n): return n is EfectoSuelo and n.tipo == "gases" and not n.de_calentar)
	print("Flatulento · nubes: %d (esperado: 1)" % nube.call().size())
	await get_tree().create_timer(0.6).timeout
	print("Flatulento · la nube se ha ido: %s (esperado: true)" % nube.call().is_empty())
	print("Flatulento · alcance %d · ¿suelta los gases? %s (esperado: 140 y true)" % [roundi(Mutaciones.MUT.flatulento.radio), lanzo])
	for k in zombis.size():
		print("Flatulento · zombi a %d: paralizado %s, con gases %s (esperado: %s)" % [
			roundi(johnny.position.distance_to(zombis[k].position)), zombis[k].aturdido > 0.0,
			zombis[k].estados.has("gases"), "true, true" if k < 2 else "false, false"])
	get_tree().quit()


# Con "--captura --dinero": genera muchas plantas de cada edificio (sin montarlas) y cuenta los durmientes que salen de
# media en cada una, sin el jefe (para echar la cuenta del dinero por planta y por partida: 16 nov). Solo la terminal
func probar_dinero() -> void:
	set_process(false)
	var veces := 40
	var semilla_antes := Planta.semilla
	for edificio in ["apartamentos", "centro", "torre"]:
		var linea := []
		var tipos := {}   # los muebles de cada tipo (sin los del pasillo), en todas las plantas
		for num in range(1, Planta.PLANTAS + 1):
			var suma := 0
			for k in veces:
				Planta.semilla = 1000 + k * 37
				var pl := Planta.generar(num, edificio, "")
				for sitio in pl.sitios:
					for z in sitio.get("zombis", []):
						suma += 1
					if sitio.tipo == "pasillo":
						continue
					for m in sitio.get("muebles", []):
						tipos[m.tipo] = tipos.get(m.tipo, 0) + 1
			linea.append("planta %d: %.1f" % [num, suma / float(veces)])
		print("Dinero · %s · durmientes de media: %s" % [edificio, " · ".join(linea)])
		var muebles: Array = tipos.keys()
		muebles.sort_custom(func(a, b): return tipos[a] > tipos[b])
		print("Muebles · %s · por planta: %s" % [edificio, ", ".join(muebles.map(func(t): return "%s %.1f" % [t, tipos[t] / float(veces * Planta.PLANTAS)]))])
	Planta.semilla = semilla_antes
	get_tree().quit()


# Con "--captura --endurecimiento": la mutación Endurecimiento (16 nov) da su escudo de 50 una sola vez. Se elige,
# un golpe de 30 se come parte, al subir de planta solo vuelve lo de Acero (si lo tiene) más lo que quedaba (20), y gastado
# entero, en la siguiente ya no hay nada suyo. Solo números en la terminal, con lo esperado al lado. Se cierra sola
func probar_endurecimiento() -> void:
	set_process(false)
	await get_tree().create_timer(0.5).timeout
	elegir_mutacion("endurecimiento")
	var acero: float = johnny.stats.escudo
	print("Endurecimiento · al elegirla: escudo %d, suyo %d (esperado: %d y 50)" % [roundi(johnny.escudo), roundi(johnny.escudo_mut), roundi(johnny.escudo)])
	johnny.quitar_vida(roundi(acero) + 30)
	print("Endurecimiento · tras un golpe de %d: suyo %d (esperado: 20)" % [roundi(acero) + 30, roundi(johnny.escudo_mut)])
	await subir()
	print("Endurecimiento · planta %d: escudo %d, suyo %d, barra llena %d (esperado: %d, 20 y %d)" % [planta.num, roundi(johnny.escudo),
		roundi(johnny.escudo_mut), roundi(johnny.escudo_tope), roundi(acero) + 20, roundi(acero) + 20])
	johnny.quitar_vida(roundi(acero) + 20)
	await subir()
	print("Endurecimiento · planta %d tras gastarlo: escudo %d, suyo %d (esperado: %d y 0)" % [planta.num, roundi(johnny.escudo),
		roundi(johnny.escudo_mut), roundi(acero)])
	get_tree().quit()


# Con "--captura --quimico": la rama Químico del árbol de talentos (M14), con sus números en la terminal y lo esperado
# al lado. En la sala más grande del apartamento más grande, sin zombis y con todos los de Químico al máximo: Catalizador
# (el lanzallamas y la congeladora), Guantes de goma (lo que quita un segundo de fuego), Incendiario, Desatascador,
# Criogenia (las congeladoras del principio, las que caben y lo que dejan quietos) y los tres del nivel 3 con su foto:
# Reacción en cadena (captura-quimico-reaccion.png), Residuo tóxico (captura-quimico-residuo.png) y Pararrayos
# (captura-quimico-pararrayos.png). Al final, el árbol en el ordenador, con las tres ramas a la vez y la ficha de
# Incendiario (captura-quimico-arbol.png). Se cierra
func probar_quimico() -> void:
	var centro: Vector2 = await sala_de_talentos()
	var todos := {"catalizador": 5, "guantes_goma": 5, "incendiario": 5, "desatascador": 5, "criogenia": 3, "reaccion": 1,
		"residuo": 1, "pararrayos": 1}

	# ── Catalizador: el lanzallamas, sin y con ──
	aplicar_talentos({})
	johnny.coger("lanzallamas")
	var sin: float = johnny.arma().dano
	aplicar_talentos(todos)
	print("Catalizador 5: el lanzallamas quita %.0f (sin él, %.0f; esperado: 30 y 37,5) y lo que arde el prendido × %.2f (esperado: 1.25)" % [
		johnny.arma().dano, sin, johnny.arma().get("quema", 1.0)])

	# ── Criogenia: desde el 15 nov ya no da congeladoras (solo las deja congelados más tiempo) ──
	lanzables.reiniciar(johnny.stats)
	print("Criogenia 3: empieza con %d congeladoras (esperado: 0), a mano %s (esperado: sin la congeladora) y caben %d (esperado: %d, las de un montón)" % [
		lanzables.cuantas("congeladora"), lanzables.mano, lanzables.maximo("congeladora"), Lanzables.MONTON])

	# ── Guantes de goma: un segundo dentro del fuego (y los 2 s que sigue quemando al salir) ──
	johnny.vida = johnny.stats.vida_max
	var v0: int = johnny.vida
	for k in 60:
		johnny.pisar({"fuego": {"dps": 12.0}})
		await get_tree().physics_frame
	await get_tree().create_timer(2.3, false).timeout
	print("Guantes de goma 5: un segundo de fuego (12 por segundo, y 2 s más al salir) quita %d (esperado: unos 27; sin guantes, 36)" % [
		v0 - johnny.vida])

	# ── Incendiario y Desatascador ──
	var z1: Node2D = meter_zombi("normal", centro + Vector2(-200, 0))
	await get_tree().process_frame
	z1.vida = 9999
	z1.aturdido = 30.0
	z1.prender()
	ArmasCreadas.herir(z1, "acido", 10)
	print("Incendiario 5: el zombi prendido arde %.1f s (esperado: 2 + 1,25 = 3,25) · Desatascador 5: con ácido, un golpe de 100 le quita %d (esperado: 175; sin el talento, 150)" % [
		z1.arder_t, ArmasCreadas.con_acido(z1, 100)])
	z1.queue_free()

	# ── Criogenia y Catalizador en la congeladora: lanzada a un zombi duro, lejos de Johnny ──
	var z2: Node2D = meter_zombi("normal", centro + Vector2(170, 0))
	await get_tree().process_frame
	z2.vida = 500
	z2.aturdido = 30.0   # quieto hasta justo antes de que explote (a los 2 s), y entonces se suelta para medir lo suyo
	lanzables.sumar("congeladora")   # (desde el 15 nov Criogenia ya no da congeladoras: se le da una)
	lanzables.tipo = "congeladora"
	lanzables.lanzar(z2.position)
	await get_tree().create_timer(1.95, false).timeout
	z2.aturdido = 0.0
	var vida_antes: int = z2.vida
	await get_tree().create_timer(0.15, false).timeout
	print("Criogenia 3 y Catalizador 5: la congeladora le quita %d (esperado: 50 × 1,25 = 63; antes de explotar había perdido %d, esperado: 0) y lo deja quieto %.1f s (esperado: unos 3,75)" % [
		vida_antes - z2.vida, 500 - vida_antes, z2.aturdido])
	z2.queue_free()
	await get_tree().create_timer(0.8, false).timeout   # (que se apague la explosión antes de la foto siguiente)

	# ── Reacción en cadena: muere ardiendo; uno a 40 y otro a 70 (el estallido llega a 80; muere antes de contagiar) ──
	var a: Node2D = meter_zombi("normal", centro + Vector2(110, 0))
	var b: Node2D = meter_zombi("normal", centro + Vector2(150, 0))
	var c: Node2D = meter_zombi("normal", centro + Vector2(180, 0))
	await get_tree().process_frame
	for z in [a, b, c]:
		z.vida = 500
		z.aturdido = 30.0
	# los otros, desde donde ha quedado el primero (puede haber chocado con la pared) y sin moverse ni empujarse entre ellos
	for k in 2:
		var otro: Node2D = [b, c][k]
		otro.position = a.position + Vector2([40, 70][k], 0)
		otro.set_physics_process(false)
	a.prender()
	await get_tree().create_timer(0.1, false).timeout
	print("Reacción en cadena: antes de morir, los de al lado arden %s y %s (esperado: false y false)" % [b.arder_t > 0.0, c.arder_t > 0.0])
	a.recibir_golpe(9999, Vector2.ZERO)
	await get_tree().create_timer(0.12, false).timeout
	print("Reacción en cadena: al morir ardiendo, los de al lado arden %s y %s (esperado: true y true)" % [b.arder_t > 0.0, c.arder_t > 0.0])
	for z in [b, c]:
		z.set_physics_process(true)   # (para que se les pinten las llamas)
	await get_tree().create_timer(0.1, false).timeout
	Captura.foto("captura-quimico-reaccion.png")
	for z in [a, b, c]:
		z.queue_free()

	# ── Residuo tóxico: muere con ácido; uno encima del charco y Johnny encima ──
	var d: Node2D = meter_zombi("normal", centro + Vector2(150, 0))
	await get_tree().process_frame
	d.aturdido = 30.0
	ArmasCreadas.herir(d, "acido", 10)
	d.recibir_golpe(9999, Vector2.ZERO)
	await get_tree().create_timer(0.4, false).timeout
	var residuos := get_tree().get_nodes_in_group("charcos").filter(func(ch): return ch.tipo == "residuo")
	var e: Node2D = meter_zombi("normal", d.position + Vector2(8, 0))
	await get_tree().process_frame
	e.vida = 500
	e.aturdido = 30.0
	johnny.position = d.position + Vector2(-8, 0)
	for k in 6:
		await get_tree().physics_frame
	print("Residuo tóxico: deja %d charco (esperado: 1); el zombi de encima lleva ácido %s (esperado: true) y Johnny encima %s (esperado: true: desde el 15 nov afecta a todos)" % [
		residuos.size(), e.estados.has("acido"), johnny.estados.has("acido")])
	johnny.position = centro
	await get_tree().create_timer(0.3, false).timeout
	Captura.foto("captura-quimico-residuo.png")
	e.queue_free()
	for ch in residuos:
		ch.queue_free()

	# ── Pararrayos: el que pega, pegado a Johnny, y otro a 70 de él ──
	var f: Node2D = meter_zombi("normal", centro + Vector2(40, 0))
	var g: Node2D = meter_zombi("normal", centro + Vector2(110, 0))
	await get_tree().process_frame
	for z in [f, g]:
		z.vida = 500
		z.aturdido = 0.0
	johnny.invulnerable = 0.0
	johnny.pararrayos_t = 0.0
	johnny.recibir_dano(10, f)
	await get_tree().process_frame
	Captura.foto("captura-quimico-pararrayos.png")
	print("Pararrayos: al que pega le quita %d (esperado: 10 × 1,25 = 13) y lo aturde %s (esperado: true); al de al lado le quita %d (esperado: 7)" % [
		500 - f.vida, f.aturdido > 0.0, 500 - g.vida])
	var antes: int = f.vida
	johnny.invulnerable = 0.0
	johnny.recibir_dano(10, f)
	print("Pararrayos: otra vez al momento le quita %d (esperado: 0: como mucho cada 3 s)" % [antes - f.vida])
	f.queue_free()
	g.queue_free()

	# ── El árbol con las tres ramas en el ordenador ──
	var guardado_antes := Guardado.cargar()
	Guardado.cambiar(func(gu):
		gu.talentos = {"ataque": 5, "punteria": 2, "corpulento": 5, "durito": 3, "catalizador": 5, "guantes_goma": 2,
			"incendiario": 3})
	mutageno = 500   # (que se vea lo que se puede comprar)
	abrir_ordenador()
	await get_tree().create_timer(0.4).timeout
	ordenador.abrir("puntos", "b_incendiario")
	await ensenar_ficha("incendiario")
	Captura.foto("captura-quimico-arbol.png")
	print("Árbol: %d hexágonos (esperado: 36, las tres ramas a la vez) · ficha de Incendiario «%s» (esperado: ... Ahora: ..., sin «Con otro»)" % [
		ordenador.ventana.find_child("arbol", true, false).botones.size(), ficha_de("incendiario")])
	Guardado.cambiar(func(gu): gu.talentos = guardado_antes.talentos)
	get_tree().quit()


# Para las pruebas del árbol de talentos del ordenador (arbol_talentos.gd): marca ese talento como con el teclado o el
# mando, para que salga su ficha, y espera a que se vea
func ensenar_ficha(id: String) -> void:
	await get_tree().create_timer(0.3).timeout
	ordenador.ARBOL.modo = "foco"
	ordenador.ventana.find_child("b_" + id, true, false).grab_focus()
	ordenador.ventana.find_child("arbol", true, false).actualizar_ficha()   # (si ya estaba marcado, no se entera)
	await get_tree().create_timer(0.2).timeout


# Lo que pone la ficha de ese talento, con su pie
func ficha_de(id: String) -> String:
	var arbol: Control = ordenador.ventana.find_child("arbol", true, false)
	return " | ".join(arbol.lineas_ficha(id).map(func(l): return l[0]) + [arbol.pie_ficha(id)])


# Para las pruebas de talentos: Johnny en la sala más grande del apartamento más grande, sin zombis, quieto (que no pegue
# ni dispare solo), con la skin de siempre y sin el acompañante de la partida de prueba (quieto: que no pegue).
# Devuelve el centro de la sala, donde está Johnny
func sala_de_talentos() -> Vector2:
	set_process(false)
	var i := 1   # el apartamento con más habitaciones
	for j in range(1, planta.sitios.size()):
		if planta.sitios[j].has("apt") and planta.sitios[j].tipo != "viviendas" and (not planta.sitios[i].has("apt")
				or planta.sitios[j].apt.salas.size() > planta.sitios[i].apt.salas.size()):
			i = j
	await montar(i, 0, false)
	for z in get_tree().get_nodes_in_group("zombis"):
		z.queue_free()
	var grande: Dictionary = planta.sitios[i].apt.salas[0]
	for s in planta.sitios[i].apt.salas:
		if s.casillas > grande.casillas:
			grande = s
	johnny.position = grande.centro
	johnny.modo = "quieto"
	johnny.vestir("conserje")
	for aliado in get_tree().get_nodes_in_group("aliados"):
		aliado.process_mode = Node.PROCESS_MODE_DISABLED
	return grande.centro


# Con "--captura --equilibrio-talentos": los cambios de las ramas Militar y Superviviente (M15), con sus números en la
# terminal y lo esperado al lado: Durito llega a 3 (y a quien tenía más se le devuelven los puntos), Ajolote cura solo
# hasta la mitad, Puntería lanza más lejos y Mirilla da un crítico de cada 6 disparos, con su número en amarillo
# (captura-talentos-critico.png). Al final, las fichas del ordenador con lo que dan ahora y con otro punto
# (captura-talentos-militar.png y captura-talentos-superviviente.png). Ninja cada 5 s: en --equilibrio. Se cierra
func probar_equilibrio_talentos() -> void:
	var centro: Vector2 = await sala_de_talentos()
	var guardado_antes := Guardado.cargar()

	# ── Durito: como mucho 3, y los puntos de más vuelven (en dólares, a lo que costaban: $10) ──
	Guardado.cambiar(func(g):
		g.talentos.durito = 5
		g.dolares = 0)
	var leido := Guardado.cargar()
	print("Durito: con 5 puestos en un guardado viejo, al cargar se queda en %d y los dólares pasan de 0 a %d (esperado: 3 y 20)" % [
		leido.talentos.durito, leido.dolares])
	aplicar_talentos({"corpulento": 5, "durito": 3})
	johnny.escudo = 0.0
	johnny.invulnerable = 0.0
	var v0: int = johnny.vida
	johnny.recibir_dano(10)
	print("Durito 3: un zarpazo de 10 quita %d (esperado: 4: con 3 puntos, 6 menos; antes del 15 nov, 9) · vida máxima con Corpulento 5: %d (esperado: 125)" % [
		v0 - johnny.vida, johnny.stats.vida_max])

	# ── Ajolote: cura hasta la mitad, no más ──
	aplicar_talentos({"corpulento": 5, "lobezno": 5})
	johnny.vida = 60
	johnny.regenera_t = 0.0
	await get_tree().create_timer(5.3, false).timeout
	var a_los_5: int = johnny.vida
	await get_tree().create_timer(5.3, false).timeout
	print("Ajolote 5 con 125 de vida: de 60, a los 5 s %d y a los 10 s %d (esperado: 60 y 63: la mitad de 125, sin pasarse)" % [
		a_los_5, johnny.vida])
	johnny.vida = 100
	await get_tree().create_timer(5.3, false).timeout
	print("Ajolote 5: con 100 de 125 (más de la mitad), a los 5 s %d (esperado: 100)" % johnny.vida)

	# ── Puntería: lanza más lejos ──
	aplicar_talentos({})
	var sin_punteria: float = lanzables.alcance()
	aplicar_talentos({"ataque": 5, "punteria": 5})
	print("Puntería 5: se lanza hasta %.0f (sin ella, %.0f; esperado: 375 y 300) · el molotov quema × %.2f (esperado: 1.25)" % [
		lanzables.alcance(), sin_punteria, johnny.stats.dano_lanzar])

	# ── Mirilla: uno de cada 6 disparos, crítico (sin críticos al azar) ──
	aplicar_talentos({})
	johnny.stats.mirilla = true
	johnny.stats.critico = 0.0
	johnny.coger("pistola")
	johnny.disparos = 0
	var diana: Node2D = meter_zombi("normal", centro + Vector2(120, 0))
	await get_tree().process_frame
	diana.vida = 9999
	diana.aturdido = 60.0
	var golpes := []
	diana.herido.connect(func(n, _golpe): golpes.append(n))
	for k in 6:
		johnny.balas = 10
		johnny.disparar((diana.global_position - johnny.global_position).angle())
		if k < 5:
			await get_tree().create_timer(0.35, false).timeout
	for espera in 30:   # la 6.ª: la foto, con su número recién salido
		if golpes.size() >= 6:
			break
		await get_tree().physics_frame
	await get_tree().create_timer(0.1, false).timeout
	Captura.foto("captura-talentos-critico.png")
	print("Mirilla: lo que quitan 6 balas seguidas %s (esperado: solo la 6.ª, el doble; esos números, en amarillo)" % [golpes])
	diana.queue_free()

	# ── Las tarjetas del ordenador: lo que dan ahora y con otro punto ──
	Guardado.cambiar(func(g):
		g.talentos = {"ataque": 5, "punteria": 3, "camorrista": 2, "corpulento": 5, "lobezno": 2, "durito": 1})
	mutageno = 500   # (que se vea lo que se puede comprar)
	abrir_ordenador()
	await get_tree().create_timer(0.4).timeout
	ordenador.abrir("puntos", "b_punteria")
	await ensenar_ficha("punteria")
	Captura.foto("captura-talentos-militar.png")
	print("Ficha: Puntería 3 «%s» (esperado: ... Ahora: %s, sin «Con otro»)" % [ficha_de("punteria"),
		Talentos.efecto("punteria", 3)])
	await ensenar_ficha("durito")
	Captura.foto("captura-talentos-superviviente.png")
	print("Ficha: Durito 1 «%s» (esperado: ... Ahora: %s, sin «Con otro»)" % [ficha_de("durito"),
		Talentos.efecto("durito", 1)])
	Guardado.cambiar(func(g):
		g.dolares = guardado_antes.dolares
		g.talentos = guardado_antes.talentos)
	get_tree().quit()


# Con "--captura --comprar-talentos": los talentos se compran con el mutágeno de la partida, punto a punto, en el
# ordenador (15 nov; antes, con dólares), y el botón «Resetear mutaciones» (M32) no devuelve lo gastado. Primero, los
# precios (19 nov, entre 40): 1, 1, 2, 2 y 3 dentro de cada talento, 3 los de un solo punto, 192 el árbol entero. Con 15:
# Ataque 5 (9), Camorrista 2 (1 + 1) y Corpulento 1 (1); los dólares ahorrados no se tocan. Lo gastado se le quita
# también a la partida a medias (si no, cerrar el juego lo devolvería). Luego, con 0, Puntería no se puede. El reseteo
# saca una ventanita que pregunta («¿Seguro? Perderás todo el mutágeno…»); Esc la cierra y «Sí, resetear» quita los
# puntos sin devolver nada, y Johnny vuelve a su vida de siempre. Al final, un guardado de antes del mutágeno (con
# Ataque 3 y 7 puntos de los de antes del 6 nov) empieza el árbol de cero, una sola vez. Cada línea dice lo esperado.
# Fotos: captura-talentos-precios.png, captura-talentos-sin-dinero.png, captura-resetear-seguro.png y
# captura-resetear-hecho.png. Deja el guardado como estaba
func probar_comprar_talentos() -> void:
	var antes := Guardado.cargar()
	# los precios
	var vacio := {"talentos": {}}
	var por_puntos := []
	for n in 5:
		por_puntos.append(Talentos.precio({"talentos": {"ataque": n}}, "ataque"))
	var arbol_entero := 0
	for t in Talentos.LISTA:
		for n in t.max:
			arbol_entero += Talentos.precio({"talentos": {t.id: n}}, t.id)
	print("Precios: Ataque punto a punto %s · Artificiero (3) %d · Larguirucho (1) %d · Veterano (1) %d · el árbol entero %d (esperado: [1, 1, 2, 2, 3] · 1 · 3 · 3 · 192)" % [
		por_puntos, Talentos.precio(vacio, "artificiero"), Talentos.precio(vacio, "larguirucho"),
		Talentos.precio(vacio, "veterano"), arbol_entero])
	Guardado.cambiar(func(g):
		g.dolares = 100
		g.mutageno = 0
		g.talentos = {})
	ahorrados = 100
	mutageno = 15
	mutageno_ahorrado = 0
	aplicar_talentos({})
	PartidaGuardada.apuntar(self, 1)   # una partida a medias, con los 15 (la prueba no la apunta sola)
	await get_tree().create_timer(0.3).timeout
	abrir_ordenador()
	ordenador.abrir("puntos", "b_ataque")
	await get_tree().create_timer(0.4).timeout
	var tarjeta := func(nombre: String) -> String:   # lo que pone en el botón de Resetear, o en la ficha de un talento
		if nombre != "b_resetear":
			return ficha_de(nombre.trim_prefix("b_"))
		var b: Button = ordenador.ventana.find_child(nombre, true, false)
		return " | ".join(b.get_parent().find_children("*", "Label", true, false).map(func(l): return l.text)) if b else "no está"
	await ensenar_ficha("ataque")
	print("Fichas: Ataque «%s» · Camorrista «%s» · arriba, %d de mutágeno (esperado: ... | 1 · Necesitas Ataque al máximo ... Bloqueado · 15)" % [
		tarjeta.call("b_ataque"), tarjeta.call("b_camorrista"), ordenador.ventana.find_child("arbol", true, false).mutageno])
	Captura.foto("captura-talentos-precios.png")
	for i in 5:
		ordenador.subir("ataque")
	ordenador.subir("camorrista")
	ordenador.subir("camorrista")
	ordenador.subir("corpulento")
	await get_tree().create_timer(0.4).timeout
	var s := Guardado.cargar()
	print("Comprados: talentos %s · mutágeno %d · dólares %d · en la partida a medias %d (esperado: ataque 5, camorrista 2, corpulento 1 · 15 - 9 - 2 - 1 = 3 · 100 · 3)" % [
		s.talentos, mutageno, s.dolares, PartidaGuardada.guardada().get("mutageno", -1)])
	mutageno = 0
	ordenador.subir("punteria")
	ordenador.abrir("puntos", "b_punteria")
	await get_tree().create_timer(0.4).timeout
	ordenador.ventana.find_child("b_punteria", true, false).grab_focus()   # (por si el ratón de la ventana está encima de otra tarjeta)
	await get_tree().create_timer(0.1).timeout
	s = Guardado.cargar()
	print("Con 0: Puntería %d · mutágeno %d · motivo «%s» · info «%s» · ficha «%s» (esperado: 0 · 0 · sin_mutageno · ... Cuesta 1 de mutágeno. · ... 1)" % [
		Talentos.nivel_de(s, "punteria"), mutageno, Talentos.motivo(s, "punteria", mutageno), ordenador.info.text, ficha_de("punteria")])
	Captura.foto("captura-talentos-sin-dinero.png")
	# primero se gasta el de la partida y, si no llega, el guardado: con 3 guardados y 2 de la partida, Puntería
	# 1, 2 y 3 (1 + 1 + 2 = 4) gastan los 2 de la partida y 2 del guardado
	Guardado.cambiar(func(g): g.mutageno = 3)
	mutageno_ahorrado = 3
	mutageno = 2
	for i in 3:
		ordenador.subir("punteria")
	await get_tree().create_timer(0.3).timeout
	s = Guardado.cargar()
	print("Gastar 4 con 3 guardados y 2 de la partida: Puntería %d · de la partida %d · guardado %d (en la partida %d) · total %d · arriba %d (esperado: 3 · 0 · 1 · 1 · 1 · 1)" % [
		Talentos.nivel_de(s, "punteria"), mutageno, s.mutageno, mutageno_ahorrado, mutageno_total(),
		ordenador.ventana.find_child("arbol", true, false).mutageno])
	Captura.foto("captura-talentos-guardado.png")
	Guardado.cambiar(func(g): g.mutageno = 0)
	mutageno_ahorrado = 0
	mutageno = 2
	var vida_con: int = johnny.stats.vida_max
	print("Resetear: botón «%s» (esperado: Resetear mutaciones)" % tarjeta.call("b_resetear"))
	ordenador.resetear_talentos()
	await get_tree().create_timer(0.4).timeout
	var foco := get_viewport().gui_get_focus_owner()
	var aviso_texto: String = ordenador.aviso.find_child("texto", true, false).text if ordenador.aviso else "no está"
	print("Al pulsarlo: ventanita «%s» · marcado %s · mutágeno %d (esperado: ¿Seguro? Perderás todo el mutágeno... (sin decir cuánto) · b_cancelar · 2)" % [
		aviso_texto, foco.name if foco else "nada", mutageno])
	Captura.foto("captura-resetear-seguro.png")
	# Esc (o B) la cierra sin tocar nada
	for pulsado in [true, false]:
		var esc := InputEventAction.new()
		esc.action = "ui_cancel"
		esc.pressed = pulsado
		Input.parse_input_event(esc)
		await get_tree().create_timer(0.1).timeout
	foco = get_viewport().gui_get_focus_owner()
	print("Esc: ventanita %s · programa abierto «%s» · marcado %s · Ataque %d (esperado: cerrada, puntos, b_resetear, 5)" % [
		"abierta" if ordenador.aviso else "cerrada", ordenador.abierta, foco.name if foco else "nada", Talentos.nivel_de(Guardado.cargar(), "ataque")])
	ordenador.resetear_talentos()
	await get_tree().create_timer(0.3).timeout
	ordenador.aviso.find_child("b_si", true, false).emit_signal("pressed")
	await get_tree().create_timer(0.4).timeout
	s = Guardado.cargar()
	print("«Sí, resetear»: talentos %s · mutágeno %d · dólares %d · info «%s» (esperado: {} · 2 · 100 · ¡Hecho! Las mutaciones están vacías... Tienes 2 de mutágeno.)" % [
		s.talentos, mutageno, s.dolares, ordenador.info.text])
	print("Johnny: vida máxima %d (con Corpulento 1, %d; esperado: la de siempre, %d) · vida %d (esperado: no más que la máxima)" % [
		johnny.stats.vida_max, vida_con, Mejoras.base().vida_max, johnny.vida])
	ordenador.resetear_talentos()
	await get_tree().create_timer(0.2).timeout
	print("Ya sin puntos puestos: ventanita %s · info «%s» (esperado: no sale · No tienes ningún punto puesto.)" % [
		"sale" if ordenador.aviso else "no sale", ordenador.info.text])
	Captura.foto("captura-resetear-hecho.png")
	PartidaGuardada.borrar()
	# un guardado de antes del mutágeno (15 nov): sin "talentos_mutageno", con Ataque 3 y, de antes del 6 nov, 7 puntos
	var viejo := Guardado.cargar()
	viejo.dolares = 5
	viejo.puntos = 7
	viejo.talentos = {"ataque": 3}
	viejo.erase("talentos_mutageno")
	Guardado.escribir(viejo)   # (tal cual: sin la marca)
	s = Guardado.cargar()
	print("Guardado viejo: talentos %s · marca %s · dólares %d · puntos %d (esperado: {} · true · 5 + 70 = 75 · 0)" % [
		s.talentos, s.talentos_mutageno, s.dolares, s.puntos])
	Guardado.escribir(s)
	Guardado.cambiar(func(g): g.talentos = {"ataque": 3})
	print("Ya convertido, con Ataque 3 otra vez: al cargarlo, Ataque %d (esperado: 3: solo se vacía una vez)" % Talentos.nivel_de(Guardado.cargar(), "ataque"))
	Guardado.escribir(antes)


# Con "--captura --mutageno-guardado": el mutágeno de la partida pasa al guardado solo si completas el edificio. Con
# 100 guardados y 80 cogidos: al caer se queda en 100; al completarlo, 180 (captura-mutageno-fin.png); al abandonar
# con otros 80, sigue en 180. El
# inventario enseña el guardado más el de la partida. Deja el guardado como estaba
func probar_mutageno_guardado() -> void:
	var antes := Guardado.cargar()
	Guardado.cambiar(func(g): g.mutageno = 100)
	mutageno_ahorrado = 100
	mutageno = 80
	await get_tree().create_timer(0.3).timeout
	abrir_cosas("inventario")
	await get_tree().create_timer(0.4).timeout
	print("Inventario: mutágeno %d (esperado: 100 + 80 = 180)" % mutageno_total())
	Captura.foto("captura-mutageno-inventario.png")
	inventario.cerrar()
	await get_tree().create_timer(0.2).timeout
	terminar(false)
	await get_tree().create_timer(0.5).timeout
	print("Al caer: guardado %d (esperado: 100)" % Guardado.cargar().mutageno)
	terminada = false
	planta.num = Planta.PLANTAS
	terminar(true)
	await get_tree().create_timer(0.5).timeout
	print("Al completar el edificio: guardado %d (esperado: 180)" % Guardado.cargar().mutageno)
	Captura.foto("captura-mutageno-fin.png")
	# abandonar, lo último: se va al menú (sin esperar nada después, que la prueba ya no está en la escena)
	terminada = false
	mutageno = 80
	terminar(false, true)
	print("Al abandonar con otros 80: guardado %d (esperado: 180)" % Guardado.cargar().mutageno)
	Guardado.escribir(antes)


# Con "--captura --talentos-altos": los niveles 4 y 5 de las tres ramas (M16), con sus números en la terminal y lo
# esperado al lado. Militar: Frenesí y Gatillo fácil (rapidez y recarga), Racimo (lo que sueltan el molotov y la
# granada, con la foto de las granaditas: captura-altos-racimo.png) y Veterano. Superviviente: Blindaje, Sombra, Segundo
# aliento (una vez por planta: captura-altos-aliento.png) y Adrenalina (daño y velocidad: captura-altos-adrenalina.png).
# Químico: Napalm, Pegajoso, Alto voltaje (el rayo de Pararrayos salta a 4 más: captura-altos-voltaje.png) y Mezcla
# explosiva (captura-altos-mezcla.png). Al final, en el ordenador, la corona de Militar bloqueada y la de Superviviente
# comprada, con sus fichas (captura-altos-arbol-militar.png, captura-altos-arbol-superviviente.png y captura-altos-arbol-quimico.png). Se cierra
func probar_talentos_altos() -> void:
	var centro: Vector2 = await sala_de_talentos()
	var guardado_antes := Guardado.cargar()
	var sala: Node = johnny.get_parent()

	# ── Frenesí y Gatillo fácil ──
	aplicar_talentos({})
	var fregona: Dictionary = johnny.arma_de("fregona")
	var pistola: Dictionary = johnny.arma_de("pistola")
	aplicar_talentos({"frenesi": 3, "gatillo": 3})
	print("Frenesí 3: la fregona da %.2f golpes por segundo (sin él, %.2f; esperado: × 1,15) · Gatillo fácil 3: la pistola dispara %.2f por segundo (sin él, %.2f; esperado: × 1,15) y recarga en %.2f s (sin él, %.2f; esperado: × 0,85)" % [
		johnny.arma_de("fregona").ritmo, fregona.ritmo, johnny.arma_de("pistola").ritmo, pistola.ritmo,
		johnny.arma_de("pistola").recarga, pistola.recarga])

	# ── Artificiero (15 nov): 1 más de cada lanzable por punto, en cada montón; al empezar, molotovs y granadas ──
	aplicar_talentos({"artificiero": 3})
	lanzables.reiniciar(johnny.stats)
	print("Artificiero 3: empieza con %d molotovs, %d granadas y %d congeladoras (esperado: 5, 5 y 0) · en un montón caben %d atraedoras y %d congeladoras (esperado: %d y %d)" % [
		lanzables.cuantas("molotov"), lanzables.cuantas("granada"), lanzables.cuantas("congeladora"),
		lanzables.maximo("atraedora"), lanzables.maximo("congeladora"), Lanzables.MONTON + 3, Lanzables.MONTON + 3])

	# ── Racimo: el molotov y la granada, 3 pequeños más cada uno (lanzados lejos de Johnny) ──
	aplicar_talentos({"racimo": 3})
	lanzables.reiniciar(johnny.stats)
	lanzables.tipo = "molotov"
	lanzables.lanzar(centro + Vector2(-220, 0))
	var botella: Node = sala.get_child(-1)
	lanzables.tipo = "granada"
	lanzables.lanzar(centro + Vector2(220, 0))
	var granada: Node = sala.get_child(-1)
	print("Racimo 3: el molotov soltará %d botellitas y la granada %d granaditas (esperado: 3 y 3; sin el talento, 0 si no son Épicas)" % [
		botella.racimo, granada.racimo])
	var hijas := []
	for espera in 200:   # hasta que la granada explota y salen sus granaditas
		hijas = sala.get_children().filter(func(n): return n.get("hija") == true)
		if not hijas.is_empty():
			break
		await get_tree().physics_frame
	await get_tree().create_timer(0.8, false).timeout   # (las granaditas explotan a los 0,7 s)
	Captura.foto("captura-altos-racimo.png")
	print("Racimo 3: al explotar la granada salen %d granaditas (esperado: 3)" % hijas.size())
	await get_tree().create_timer(0.7, false).timeout
	for ch in get_tree().get_nodes_in_group("charcos"):
		ch.queue_free()

	# ── Veterano ──
	aplicar_talentos({"veterano": 1})
	print("Veterano: críticos el %d %% de las veces (esperado: 10) y un crítico de un golpe de 10 quita %d (esperado: 25; sin él, 20)" % [
		roundi(johnny.stats.critico * 100.0), johnny.con_critico(10, true)])

	# ── Blindaje y Sombra ──
	aplicar_talentos({})
	johnny.escudo = 0.0
	aplicar_talentos({"acero": 1, "blindaje": 3, "sombra": 3})
	print("Blindaje 3: escudo de %d al comprarlo (esperado: 25 + 15 = 40) · Sombra 3: la esquiva se recarga en %.2f s (esperado: 0,9 × 0,775 = 0,70)" % [
		roundi(johnny.escudo), johnny.stats.esquiva_espera])

	# ── Segundo aliento: de 40, un golpe de 15; y otra vez en la misma planta ──
	aplicar_talentos({"aliento": 3})
	johnny.escudo = 0.0
	johnny.vida = 40
	johnny.tercios = 3
	johnny.aliento_usado = false
	johnny.invulnerable = 0.0
	johnny.recibir_dano(15)
	var tras_aliento: int = johnny.vida
	await get_tree().create_timer(0.25, false).timeout
	Captura.foto("captura-altos-aliento.png")
	johnny.vida = 40
	johnny.tercios = 3
	johnny.invulnerable = 0.0
	johnny.recibir_dano(15)
	print("Segundo aliento 3: de 40, un golpe de 15 lo deja en 25 y se cura hasta %d (esperado: 46: +21, sin pasar de los dos tercios, que recupera uno) · otra vez en la misma planta: %d (esperado: 25)" % [
		tras_aliento, johnny.vida])

	# ── Adrenalina: por debajo de la mitad, más daño y más velocidad ──
	aplicar_talentos({"adrenalina": 1})
	johnny.vida = 100
	johnny.tercios = 3
	johnny.con_adrenalina = false
	var golpe_lleno: float = johnny.arma_de("fregona").dano
	var corre_lleno: float = await correr_un_rato(centro)
	johnny.invulnerable = 0.0
	johnny.vida = 55
	johnny.recibir_dano(15)
	johnny.tercios = 3   # (para medir solo la Adrenalina: sin el tercio perdido, que le hace ir más lento)
	await get_tree().create_timer(0.25, false).timeout
	Captura.foto("captura-altos-adrenalina.png")
	var corre_bajo: float = await correr_un_rato(centro)
	print("Adrenalina: con 100 de vida la fregona quita %.1f y con 40, %.1f (esperado: × 1,15) · corre a %.0f y a %.0f (esperado: 210 y 231)" % [
		golpe_lleno, johnny.arma_de("fregona").dano, corre_lleno, corre_bajo])
	johnny.vida = 100

	# ── Napalm: el fuego del molotov dura 3 s más ──
	aplicar_talentos({"napalm": 3})
	lanzables.reiniciar(johnny.stats)
	lanzables.tipo = "molotov"
	lanzables.lanzar(centro + Vector2(-220, 0))
	var fuego: Node = null
	for espera in 200:
		var fuegos := get_tree().get_nodes_in_group("charcos").filter(func(ch): return ch.tipo == "fuego")
		if not fuegos.is_empty():
			fuego = fuegos[0]
			break
		await get_tree().physics_frame
	print("Napalm 3: el fuego del molotov dura %.1f s (esperado: 4 + 1,5 = 5,5)" % (fuego.vida_max if fuego else -1.0))
	for ch in get_tree().get_nodes_in_group("charcos"):
		ch.queue_free()

	# ── Pegajoso: lo rápido que anda un zombi, sin ácido y con ácido ──
	aplicar_talentos({"pegajoso": 3})
	johnny.position = centro + Vector2(300, 0)   # (lejos: que el zombi no llegue a Johnny y se pare a darle zarpazos)
	var lento: Node2D = meter_zombi("normal", centro + Vector2(-300, 0))
	await get_tree().process_frame
	lento.vida = 9999
	await get_tree().create_timer(0.3, false).timeout   # (que eche a andar)
	var sin_acido: float = await rapidez_media(lento)
	ArmasCreadas.herir(lento, "acido", 1)
	var con_acido: float = await rapidez_media(lento)
	print("Pegajoso 3: el zombi anda a %.0f sin ácido y a %.0f con ácido (esperado: el 85 %%, unos %.0f; lleva ácido: %s)" % [
		sin_acido, con_acido, sin_acido * 0.85, lento.con_acido()])
	lento.queue_free()

	# ── Alto voltaje: el rayo de Pararrayos, del que pega a 4 más en fila (a 70 uno de otro) ──
	aplicar_talentos({"pararrayos": 1, "voltaje": 3})
	var fila := []
	for k in 6:
		var z: Node2D = meter_zombi("normal", centro + Vector2(40 + 70 * k, 0))
		fila.append(z)
	await get_tree().process_frame
	for k in fila.size():
		fila[k].vida = 500
		fila[k].aturdido = 30.0
		fila[k].position = centro + Vector2(40 + 70 * k, 0)
		fila[k].set_physics_process(false)
	johnny.position = centro   # (lo de antes lo ha movido: el rayo solo salta al que está cerca)
	johnny.invulnerable = 0.0
	johnny.pararrayos_t = 0.0
	johnny.recibir_dano(10, fila[0])
	await get_tree().process_frame
	Captura.foto("captura-altos-voltaje.png")
	print("Alto voltaje 3: lo que quita el rayo a los 6 de la fila %s (esperado: 10 al que pega, 5 a los 4 siguientes y 0 al último: con 3 puntos salta a 3 más)" % [
		fila.map(func(z): return 500 - z.vida)])
	for z in fila:
		z.queue_free()
	await get_tree().create_timer(0.3, false).timeout

	# ── Mezcla explosiva: uno con un solo efecto (nada) y otro con dos (explota, y desde el 15 nov a Johnny también le hace daño) ──
	aplicar_talentos({"mezcla": 1})
	johnny.vida = 100
	johnny.position = centro
	johnny.invulnerable = 0.0
	var m: Node2D = meter_zombi("normal", centro + Vector2(60, 0))
	var vecinos := [meter_zombi("normal", centro + Vector2(120, 0)), meter_zombi("normal", centro + Vector2(60, 60))]
	await get_tree().process_frame
	for z in [m] + vecinos:
		z.vida = 500
		z.aturdido = 30.0
		z.set_physics_process(false)
	m.position = centro + Vector2(60, 0)
	vecinos[0].position = centro + Vector2(120, 0)
	vecinos[1].position = centro + Vector2(60, 60)
	ArmasCreadas.aturdir(m, 0.5)   # solo el rayo
	m.recibir_golpe(9999, Vector2.ZERO)
	await get_tree().create_timer(0.1, false).timeout
	print("Mezcla explosiva: el que muere solo con el rayo no explota: a los de al lado les quita %s (esperado: [0, 0])" % [
		vecinos.map(func(z): return 500 - z.vida)])
	var m2: Node2D = meter_zombi("normal", centro + Vector2(60, 0))
	await get_tree().process_frame
	m2.vida = 500
	m2.set_physics_process(false)
	m2.position = centro + Vector2(60, 0)
	m2.prender()
	ArmasCreadas.herir(m2, "acido", 1)   # fuego y ácido
	print("Mezcla explosiva: lleva %d efectos (esperado: 2)" % m2.efectos_puestos())
	m2.recibir_golpe(9999, Vector2.ZERO)
	await get_tree().create_timer(0.15, false).timeout
	Captura.foto("captura-altos-mezcla.png")
	print("Mezcla explosiva: el que muere con fuego y ácido explota: a los de al lado les quita %s (esperado: [15, 15]) y a Johnny, a 60, %d (esperado: 15)" % [
		vecinos.map(func(z): return 500 - z.vida), 100 - johnny.vida])
	for z in [m, m2] + vecinos:
		z.queue_free()

	# ── El ordenador: 36 puntos por rama, la corona de Militar bloqueada y la de Superviviente comprada ──
	var por_rama := {}
	for t in Talentos.LISTA:
		por_rama[t.rama] = por_rama.get(t.rama, 0) + t.max
	var casi := {"ataque": 5, "punteria": 5, "camorrista": 5, "tirador": 5, "artificiero": 3, "larguirucho": 1,
		"mirilla": 1, "fabricante": 1, "frenesi": 3, "gatillo": 3, "racimo": 1}
	var prueba := {"talentos": casi}
	print("Árbol: puntos por rama %s (esperado: 36 cada una) · Veterano con Racimo a 1: %s, falta %s (esperado: bloqueado y Racimo); con Racimo a 3: «%s» (esperado: «»)" % [
		por_rama, Talentos.motivo(prueba, "veterano", 1000), Talentos.nombres(Talentos.faltan(prueba, "veterano")),
		Talentos.motivo({"talentos": casi.merged({"racimo": 3}, true)}, "veterano", 1000)])
	mutageno = 500   # (que se vea lo que se puede comprar)
	Guardado.cambiar(func(g):
		g.talentos = casi.merged({"corpulento": 5, "lobezno": 5, "durito": 3, "reflejos": 5, "sanitario": 5, "acero": 1,
			"ninja": 1, "desfibrilador": 1, "blindaje": 3, "sombra": 3, "aliento": 3, "adrenalina": 1}))
	abrir_ordenador()
	await get_tree().create_timer(0.4).timeout
	ordenador.abrir("puntos", "b_veterano")
	await ensenar_ficha("veterano")
	Captura.foto("captura-altos-arbol-militar.png")
	print("Ficha: Veterano «%s» (esperado: Necesitas Racimo al máximo · Bloqueado)" % ficha_de("veterano"))
	await ensenar_ficha("adrenalina")
	Captura.foto("captura-altos-arbol-superviviente.png")
	print("Ficha: Adrenalina «%s» (esperado: ¡Al máximo! · MÁX)" % ficha_de("adrenalina"))
	# Militar entera, con su corona (Veterano) comprada, para ver todos sus iconos sin candados
	Guardado.cambiar(func(g): g.talentos = g.talentos.merged({"racimo": 3, "veterano": 1}, true))
	ordenador.abrir("puntos", "b_ataque")
	await ensenar_ficha("ataque")
	Captura.foto("captura-altos-arbol-corona.png")
	# Químico entero (todos a su máximo), para ver todos sus iconos sin candados
	var quimico := {}
	for t in Talentos.LISTA:
		if t.rama == "quimico":
			quimico[t.id] = t.max
	Guardado.cambiar(func(g): g.talentos = g.talentos.merged(quimico, true))
	ordenador.abrir("puntos", "b_catalizador")
	await ensenar_ficha("mezcla")
	Captura.foto("captura-altos-arbol-quimico.png")
	await ensenar_ficha("catalizador")
	Captura.foto("captura-altos-arbol-quimico2.png")
	Guardado.cambiar(func(g):
		g.dolares = guardado_antes.dolares
		g.talentos = guardado_antes.talentos)
	get_tree().quit()


# Para Pegajoso: lo rápido que va un zombi, de media, durante un segundo
func rapidez_media(z: Node2D) -> float:
	var suma := 0.0
	for k in 60:
		await get_tree().physics_frame
		suma += z.velocity.length()
	return suma / 60.0


# Para Adrenalina: Johnny corre hacia la derecha medio segundo (como con la flecha) y devuelve lo rápido que iba. Vuelve
# a dejarlo en "centro"
func correr_un_rato(centro: Vector2) -> float:
	johnny.position = centro + Vector2(-120, 0)
	johnny.velocity = Vector2.ZERO
	Input.action_press("derecha")
	await get_tree().create_timer(0.5, false).timeout
	var rapidez: float = johnny.velocity.length()
	Input.action_release("derecha")
	await get_tree().create_timer(0.2, false).timeout
	johnny.position = centro
	return rapidez


# Con "--captura --vecina": la vecina, el zombi de la prueba hecho entero con GPT (tools/zombi_gpt.py), al lado del
# vecino de siempre, para comparar. En la sala de pruebas, la vecina y el vecino bajan hacia Johnny y otras vecinas le
# llegan desde todas las vistas que se dibujaron: de lado, una por cada lado (de perfil a la derecha y, en espejo, a la
# izquierda), en diagonal desde arriba a la izquierda, desde abajo (de espaldas) y en diagonal desde abajo a la
# izquierda (de espaldas en diagonal) (captura-vecina-andar.png), le atacan (captura-vecina-ataque.png), reciben un golpe
# (captura-vecina-golpe.png) y mueren (captura-vecina-muerte.png, ya tendidos). En la terminal, la animación y el
# fotograma de cada uno en cada momento
func probar_vecina() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no tape las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:   # ni el panel de daño ni las líneas
		await pulsar_y_esperar(KEY_MINUS)
	johnny.modo = "quieto"
	johnny.invencible = true
	johnny.global_position = sala.diana.global_position + Vector2(260, 200)
	johnny.direccion = "n"
	johnny.get_node("Camara").reset_smoothing()
	var que_hace := func(z: Node2D) -> String:
		return "%s %s/%d" % [z.estado, z.sprite.animation, z.sprite.frame]
	await get_tree().create_timer(0.2).timeout
	johnny.get_node("Sprite").visible = false   # (que no tape a la vecina cuando le ataca desde arriba)
	print("Johnny en pantalla: %s" % johnny.get_global_transform_with_canvas().origin)
	var ella: Node2D = meter_zombi("vecina", johnny.position + Vector2(0, -230))   # justo encima: le ataca de frente
	var el: Node2D = meter_zombi("normal", johnny.position + Vector2(200, -230))
	var izquierda: Node2D = meter_zombi("vecina", johnny.position + Vector2(-230, 0))   # (le llega mirando a la derecha)
	var derecha: Node2D = meter_zombi("vecina", johnny.position + Vector2(230, 0))
	var diagonal: Node2D = meter_zombi("vecina", johnny.position + Vector2(-170, -170))   # (le llega mirando abajo a la derecha)
	var abajo: Node2D = meter_zombi("vecina", johnny.position + Vector2(0, 230))   # (de espaldas)
	var abajo_diagonal: Node2D = meter_zombi("vecina", johnny.position + Vector2(-170, 170))   # (mirando arriba a la derecha)
	var de_lado := func() -> String:
		return "de lado: %s y %s · en diagonal: %s · de espaldas: %s · en diagonal de espaldas: %s" % [que_hace.call(izquierda),
				que_hace.call(derecha), que_hace.call(diagonal), que_hace.call(abajo), que_hace.call(abajo_diagonal)]
	await get_tree().create_timer(0.7).timeout
	Captura.foto("captura-vecina-andar.png")
	print("Vecina andando: %s · vecino %s (esperado: andar andar_s los dos) · %s (esperado: andar_e, andar_o, andar_se, andar_n y andar_ne)" % [que_hace.call(ella), que_hace.call(el), de_lado.call()])
	# que lleguen y ataquen
	var esperado := 0.0
	while (ella.estado != "zarpazo" or ella.sprite.frame < 6) and esperado < 6.0:
		await get_tree().physics_frame
		esperado += 1.0 / 60
	await RenderingServer.frame_post_draw
	Captura.foto("captura-vecina-ataque.png")
	print("Vecina atacando: %s · vecino %s (esperado: zarpazo ataque_s) · %s (esperado: ataque_e, ataque_o, ataque_se, ataque_n y ataque_ne)" % [que_hace.call(ella), que_hace.call(el), de_lado.call()])
	await get_tree().create_timer(1.0).timeout
	for z in [ella, el, izquierda, derecha, diagonal, abajo, abajo_diagonal]:   # (empujados hacia fuera: cada una sigue mirando a Johnny)
		z.recibir_golpe(5, Vector2(-60, 0) if z == izquierda else Vector2(60, 0) if z == derecha
				else Vector2(-42, -42) if z == diagonal else Vector2(0, 60) if z == abajo
				else Vector2(-42, 42) if z == abajo_diagonal else Vector2(0, -60))
	await get_tree().create_timer(0.12).timeout
	Captura.foto("captura-vecina-golpe.png")
	print("Vecina con el golpe: %s · vecino %s (esperado: golpe golpe_s) · %s" % [que_hace.call(ella), que_hace.call(el), de_lado.call()])
	await get_tree().create_timer(0.6).timeout
	for z in [ella, el, izquierda, derecha, diagonal, abajo, abajo_diagonal]:   # (justo la vida que le queda: muerte normal, sin el reventón del golpe fuerte)
		z.recibir_golpe(z.vida, Vector2(-60, 0) if z == izquierda else Vector2(60, 0) if z == derecha
				else Vector2(-42, -42) if z == diagonal else Vector2(0, 60) if z == abajo
				else Vector2(-42, 42) if z == abajo_diagonal else Vector2(0, -60))
	# al morir, ni las vecinas ni el vecino revientan: solo la sangre del golpe, hacia donde va: captura-vecina-reventon.png
	await get_tree().create_timer(0.15).timeout
	Captura.foto("captura-vecina-reventon.png")
	await get_tree().create_timer(1.45).timeout
	Captura.foto("captura-vecina-muerte.png")
	print("Vecina muerta: %s · vecino %s (esperado: muerto muerte_s en el último fotograma) · %s (esperado: muerte_e, muerte_o, muerte_se, muerte_n y muerte_ne)" % [que_hace.call(ella), que_hace.call(el), de_lado.call()])
	# la sangre del suelo, ya seca: más oscura que recién caída (Mancha.SECADO) (captura-vecina-sangre-seca.png)
	await get_tree().create_timer(Mancha.SECADO).timeout
	Captura.foto("captura-vecina-sangre-seca.png")
	# la sangre no atraviesa las paredes: una vecina pegada a la pared de arriba recibe golpes hacia la pared; ninguna
	# mancha queda dentro del muro, pasado su borde de choque (captura-vecina-pared.png)
	var junto: Vector2 = johnny.position
	while mapa.zona_en(mapa.to_local(mapa.get_parent().to_global(junto + Vector2(0, -44)))) >= 0 and junto.y > 0:
		junto.y -= 8
	var pegada: Node2D = meter_zombi("vecina", junto)
	johnny.position = junto + Vector2(0, 160)   # (la cámara, con él: que se vea la pared)
	johnny.get_node("Camara").reset_smoothing()
	var gotas: Mancha = pegada.get_parent().get_node_or_null("Gotas")
	var ya := gotas.celdas.size() if gotas else 0
	for i in 4:
		pegada.recibir_golpe(1 if i < 3 else pegada.vida, Vector2(randf_range(-20, 20), -60))
		await get_tree().create_timer(0.15).timeout
	await get_tree().create_timer(1.5).timeout
	Captura.foto("captura-vecina-pared.png")
	gotas = pegada.get_parent().get_node_or_null("Gotas")
	var dentro := 0
	for c in (gotas.celdas.slice(ya) if gotas else []):
		var punto := PhysicsPointQueryParameters2D.new()   # dentro de una pared o un mueble (capa de choque 1)
		punto.position = gotas.to_global(c[0] + c[2] / 2.0)
		punto.collision_mask = 1
		if not get_world_2d().direct_space_state.intersect_point(punto).is_empty():
			dentro += 1
	print("Sangre en la pared: %d manchas dentro del muro de las %d suyas (esperado: 0) · la vecina en %s" % [dentro,
		(gotas.celdas.size() - ya) if gotas else 0, junto])
	# el panel de pruebas, en Zombis: la vecina, el último botón (captura-vecina-panel.png), y que sale con él
	await pulsar_y_esperar(KEY_F10)
	dev.panel.elegir("Enemigos")
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-vecina-panel.png")
	var antes := get_tree().get_nodes_in_group("zombis").size()
	dev.panel.sacar_zombis("vecina")
	await get_tree().create_timer(0.3).timeout
	print("Vecina desde el panel: %d zombis más (esperado: 1)" % (get_tree().get_nodes_in_group("zombis").size() - antes))
	get_tree().quit()


# Con "--captura --vecino-gpt": el vecino rehecho con GPT (assets/sprites/zombi-normal-gpt, 8 nov; el del juego desde
# que lo eligió el dueño) junto al de PixelLab. En la sala de pruebas, vecinos quietos en sus 8 direcciones, por parejas (a la izquierda el
# de PixelLab y a su lado el de GPT; arriba, de frente a de espaldas en diagonal; abajo, el resto), a la vez: andar (captura-vecino-gpt-andar.png), atacar (-ataque),
# recibir un golpe (-golpe) y morir (-muerte). Son vecinos de siempre con la hoja cambiada y sin moverse (ni pensar)
#
# Con "--captura --crio-gpt" lo mismo con el crío (zombi rápido): por ahora solo el de PixelLab, ya con el contorno suave
# y sin el mechón de la nuca (8 nov), y a su lado el de GPT cuando esté su hoja (zombi-rapido-gpt). Fotos captura-crio-gpt-*.png
#
# Con "--captura --lento-gpt" lo mismo con el arrastrado de GPT (zombi lento, el del juego) y, a su izquierda, el
# vecino: para ver su tamaño (9 nov: al 80 %, tendido medía casi lo que el vecino de pie; 19 nov: al 90 % y todas las vistas igualadas). Fotos captura-lento-gpt-*.png
#
# Con "--captura --gordo-real" lo mismo con el gordo (venenoso), solo él: el de PixelLab más real ("suave" en su zombi.json,
# como el crío; lo eligió el dueño el 8 nov). Fotos captura-gordo-gpt-*.png
#
# Con "--captura --tres-zombis" lo mismo con la vecina, el vecino y el crío juntos (los tres más reales), por tríos en
# cada dirección: fotos captura-tres-gpt-*.png
func probar_vecino_gpt(tipo := "normal", nombre := "vecino", otras: Array = []) -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no tape las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:   # ni el panel de daño ni las líneas
		await pulsar_y_esperar(KEY_MINUS)
	johnny.modo = "quieto"
	johnny.invencible = true
	johnny.global_position = sala.diana.global_position + Vector2(260, 200)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.2).timeout
	johnny.get_node("Sprite").visible = false   # (la cámara va con él: los vecinos, alrededor)
	var hojas: Array[SpriteFrames] = [load("res://assets/sprites/zombi-%s.tres" % tipo)]
	if ResourceLoader.exists("res://assets/sprites/zombi-%s-gpt.tres" % tipo):
		hojas.append(load("res://assets/sprites/zombi-%s-gpt.tres" % tipo))
	if not otras.is_empty():
		hojas.clear()
		for o in otras:
			hojas.append(load("res://assets/sprites/%s.tres" % o))
	var direcciones := ["s", "se", "e", "ne", "n", "no", "o", "so"]
	var todos: Array = []
	for d in direcciones.size():
		for fila in hojas.size():   # (cada dirección, el de PixelLab y a su lado el de GPT: con la misma luz)
			var i := (d % 4) * hojas.size() + fila
			var paso := 95.0 if hojas.size() <= 2 else 62.0   # (de tres en tres, más juntos para que quepan)
			var z: Node2D = meter_zombi(tipo, johnny.position + Vector2(-150 + (i - (4 * hojas.size() - 1) / 2.0) * paso, -60 + (d / 4) * 170))
			z.process_mode = Node.PROCESS_MODE_DISABLED   # (quieto: ni anda ni ataca)
			for hijo in z.get_children():   # (parado así, su sombra y lo demás no se ponen en su sitio: solo el dibujo)
				if hijo is CanvasItem and hijo != z.sprite:
					hijo.visible = false
			z.sprite.sprite_frames = hojas[fila]
			z.sprite.offset.x = -56.0 if hojas[fila].resource_path.get_file() in ["zombi-vecino.tres", "zombi-vecina.tres", "zombi-militar.tres", "zombi-policia.tres"] else -48.0   # (el medio de su casilla)
			z.sprite.set_meta("dir", direcciones[d])
			todos.append(z)
	for anim in ["andar", "ataque", "golpe", "muerte"]:
		for z in todos:
			z.sprite.process_mode = Node.PROCESS_MODE_ALWAYS   # (el dibujo sí se mueve)
			z.sprite.play(anim + "_" + z.sprite.get_meta("dir"))
		await get_tree().create_timer(1.6 if anim == "muerte" else 0.3 if anim == "golpe" else 0.45).timeout
		await RenderingServer.frame_post_draw
		Captura.foto("captura-%s-gpt-%s.png" % [nombre, anim])
		var t: Array = []
		for z in todos:
			t.append("%s/%d" % [z.sprite.animation, z.sprite.frame])
		print("Vecinos (%s; por parejas, PixelLab y GPT): %s" % [anim, " · ".join(t)])
		await get_tree().create_timer(0.3).timeout
	get_tree().quit()


# Con "--captura --durmientes": los doce durmientes normales en fila, con la piel del mismo verde (20 nov, "piel_verde"
# en su ficha: tools/piel_verde.py): el vecino (la referencia), la vecina, el arrastrado, el crío, el dinamitero, el de
# tentáculos, la dependienta, el vigilante, la vigilante, el guardia, la secretaria y el directivo. Quietos (solo se mueve
# el dibujo), de frente: reposo, andar, atacar, golpe y muerte, y andando de lado. Fotos captura-durmientes-*.png
func probar_durmientes() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no tape las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:   # ni el panel de daño ni las líneas
		await pulsar_y_esperar(KEY_MINUS)
	johnny.modo = "quieto"
	johnny.invencible = true
	johnny.global_position = sala.diana.global_position + Vector2(260, 200)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.2).timeout
	johnny.get_node("Sprite").visible = false   # (la cámara va con él: los zombis, alrededor)
	var tipos := ["normal", "vecina", "lento", "rapido", "explosivo", "tentaculos", "dependienta", "vigilante", "vigilante",
		"guardia", "durmiente_secretaria", "durmiente_directivo"]
	var todos: Array = []
	for i in tipos.size():
		# (en dos filas de seis: en una no caben en la sala)
		var z: Node2D = meter_zombi(tipos[i], johnny.position + Vector2(-475 + (i % 6) * 90, -70 + (i / 6) * 150))
		z.process_mode = Node.PROCESS_MODE_DISABLED   # (quieto: ni anda ni ataca)
		for hijo in z.get_children():   # (parado así, su sombra y lo demás no se ponen en su sitio: solo el dibujo)
			if hijo is CanvasItem and hijo != z.sprite:
				hijo.visible = false
		if i == 7:   # (los vigilantes salen de hombre o de mujer al azar: uno de cada)
			z.sprite.sprite_frames = load("res://assets/sprites/zombi-vigilante.tres")
		elif i == 8:
			z.sprite.sprite_frames = load("res://assets/sprites/zombi-vigilante-mujer.tres")
		todos.append(z)
	for foto in [["reposo", "s"], ["andar", "s"], ["ataque", "s"], ["golpe", "s"], ["muerte", "s"], ["andar", "e"]]:
		for z in todos:
			z.sprite.process_mode = Node.PROCESS_MODE_ALWAYS   # (el dibujo sí se mueve)
			if z.sprite.sprite_frames.has_animation(foto[0] + "_" + foto[1]):   # (el dinamitero no muere: revienta)
				z.sprite.play(foto[0] + "_" + foto[1])
		await get_tree().create_timer(1.6 if foto[0] == "muerte" else 0.3 if foto[0] == "golpe" else 0.45).timeout
		await RenderingServer.frame_post_draw
		Captura.foto("captura-durmientes-%s-%s.png" % foto)
		var t: Array = []
		for z in todos:
			t.append("%s:%s/%d" % [z.sprite.sprite_frames.resource_path.get_file().get_basename(), z.sprite.animation, z.sprite.frame])
		print("Durmientes (%s): %s" % [foto[0] + "_" + foto[1], " · ".join(t)])
		await get_tree().create_timer(0.3).timeout
	get_tree().quit()

# Con "--captura --puerta-cierra": Johnny entra del pasillo en el primer apartamento y, nada más entrar (sin moverse
# de donde aparece), la puerta se cierra detrás de él. Foto captura-puerta-cierra.png
func probar_puerta_cierra() -> void:
	await get_tree().create_timer(0.5).timeout
	var destino := -1
	for i in planta.sitios.size():
		var s: Dictionary = planta.sitios[i]
		if s.tipo == "apartamento" and not s.limpio:
			destino = i
			break
	var vuelta := 0
	if destino < 0:
		print("Puerta al entrar: no hay ningún apartamento sin limpiar en esta planta (¡mal!)")
		get_tree().quit()
		return
	await montar(destino, vuelta, false)
	var sitio_entrada: Vector2 = johnny.position
	johnny.modo = "quieto"
	await get_tree().create_timer(0.3).timeout
	print("Puerta al entrar: Johnny se ha movido %.0f, puerta cerrada %s, la de entrada abierta %s (esperado: 0, true, false)" % [
		johnny.position.distance_to(sitio_entrada), cerrada, mapa.puertas[0].abierta])
	Captura.foto("captura-puerta-cierra.png")
	get_tree().quit()


# Con "--captura --disparo-alerta": en el primer apartamento, Johnny quieto en la entrada dispara una vez. Antes del
# disparo, cuántos zombis duermen y en cuántas habitaciones; después, cuántos siguen dormidos (esperado: ninguno) y,
# 3 s más tarde, cuántos se le han acercado. Foto captura-disparo-alerta.png
func probar_disparo_alerta() -> void:
	await get_tree().create_timer(0.5).timeout
	var destino := -1
	for i in planta.sitios.size():
		if planta.sitios[i].tipo == "apartamento" and not planta.sitios[i].limpio:
			destino = i
			break
	await montar(destino, 0, false)
	johnny.invencible = true
	johnny.modo = "quieto"
	await get_tree().create_timer(0.3).timeout
	var zombis := get_tree().get_nodes_in_group("zombis")
	var dormidos := zombis.filter(func(z): return z.get("dormido"))
	var habitaciones := {}
	for z in dormidos:
		habitaciones[z.zona] = true
	var lejos := zombis.map(func(z): return z.global_position.distance_to(johnny.global_position))
	print("Disparo en un apartamento · antes: %d zombis, %d dormidos en %d habitaciones, el más lejos a %.0f" % [
		zombis.size(), dormidos.size(), habitaciones.size(), lejos.max() if not lejos.is_empty() else 0.0])
	johnny.oir_disparo()
	await get_tree().physics_frame
	print("Disparo en un apartamento · después: %d siguen dormidos (esperado: 0)" % zombis.filter(
		func(z): return is_instance_valid(z) and z.get("dormido")).size())
	await get_tree().create_timer(3.0).timeout
	var cerca := 0.0
	for i in zombis.size():
		if is_instance_valid(zombis[i]):
			cerca += lejos[i] - zombis[i].global_position.distance_to(johnny.global_position)
	print("Disparo en un apartamento · en 3 s se han acercado a Johnny %.0f de media (esperado: bastante más de 0)" % (cerca / maxf(1, zombis.size())))
	Captura.foto("captura-disparo-alerta.png")
	get_tree().quit()


# Con "--captura --reglas-t2" (16 nov, la Tanda 2): cada línea dice lo esperado.
#   M119: un durmiente que llama la portera no suelta nada al caer; uno normal, sí (su mutágeno y una cosa más).
#   M118: en un apartamento con todos dormidos, el dinamitero revienta (lo mata Johnny) y despierta a todos.
#   M123: las ventanas nuevas, con su disparador de verdad: «Lleva lanzables» al salir de la sala de mantenimiento sin
#   ninguno (captura-t2-lanzables.png), «Antes del jefe» al salir de un apartamento al pasillo de la planta baja con la
#   llave (captura-t2-antes-jefe.png) y «Guarda las balas», detrás de «Jefes» (captura-t2-balas.png).
# Deja el guardado como estaba y se cierra
func probar_reglas_t2() -> void:
	var antes := Guardado.cargar()
	await get_tree().create_timer(0.5).timeout
	johnny.invencible = true
	johnny.modo = "quieto"
	var cosas := func() -> int:   # lo que hay para coger en el suelo (billetes, mutágeno, munición)
		return mapa.cosas.get_children().filter(func(c): return c.has_signal("cogido")).size()
	# ── M119: los que llama un jefe no sueltan nada ──
	var jefe: Node2D = meter_zombi("portera", johnny.position + Vector2(400, 0))
	jefe.quieto = true
	var llamado := [null]
	jefe.pide_zombi.emit("normal", johnny.position + Vector2(150, 60))
	for z in get_tree().get_nodes_in_group("zombis"):
		if z.has_meta("llamado"):
			llamado[0] = z
	await get_tree().create_timer(0.3).timeout
	var n0: int = cosas.call()
	if llamado[0]:
		llamado[0].recibir_golpe(9999, Vector2.ZERO)
	await get_tree().create_timer(0.5).timeout
	print("M119 · el llamado por la portera: marcado %s · al caer suelta %d cosas (esperado: true · 0)" % [llamado[0] != null, cosas.call() - n0])
	var normal: Node2D = meter_zombi("normal", johnny.position + Vector2(-150, 60))
	await get_tree().create_timer(0.3).timeout
	n0 = cosas.call()
	normal.recibir_golpe(9999, Vector2.ZERO)
	await get_tree().create_timer(0.5).timeout
	print("M119 · un durmiente normal: al caer suelta %d cosas (esperado: 2 o más: su mutágeno y otra)" % (cosas.call() - n0))
	jefe.queue_free()
	$Pantalla/Jefa.hide()
	# ── M118: el dinamitero despierta a todo el apartamento ──
	var destino := -1
	for i in planta.sitios.size():
		if planta.sitios[i].tipo == "apartamento" and not planta.sitios[i].limpio:
			destino = i
			break
	await montar(destino, 0, false)
	johnny.modo = "quieto"
	await get_tree().create_timer(0.3).timeout
	var zombis := get_tree().get_nodes_in_group("zombis")
	var dormidos_antes := zombis.filter(func(z): return z.get("dormido")).size()
	var bum: Node2D = meter_zombi("explosivo", johnny.position + Vector2(0, 40))
	await get_tree().physics_frame
	bum.dormido = false
	bum.recibir_golpe(9999, Vector2.ZERO)
	await get_tree().physics_frame
	await get_tree().physics_frame
	print("M118 · el dinamitero revienta: dormidos antes %d, después %d (esperado: alguno y 0)" % [dormidos_antes,
		zombis.filter(func(z): return is_instance_valid(z) and z.get("dormido")).size()])
	# ── M123: las ventanas nuevas, con su disparador ──
	tutoriales_prueba = true
	Guardado.cambiar(func(g):
		g.ajustes.tutoriales = true
		g.tutoriales = Tutoriales.LISTA.keys().filter(func(id): return not id in ["antes_jefe", "lanzables_siempre", "balas_jefes"]))
	Tutoriales.vistos_de = ""
	var ventana := func() -> String:   # la ventana de tutorial abierta ("" si no hay)
		for h in get_children():
			if h is Tutorial:
				return h.id
		return ""
	var cerrar := func():
		for h in get_children():
			if h is Tutorial:
				h.cerrar()
	var salida_a := func(a: int) -> int:   # la salida del sitio de ahora que lleva a "a"
		var salidas: Array = planta.sitios[aqui].salidas
		for i in salidas.size():
			if salidas[i].get("a", -1) == a:
				return i
		return 0
	# sin lanzables, de la sala de mantenimiento al pasillo
	for z in get_tree().get_nodes_in_group("zombis"):
		z.queue_free()
	lanzables.vaciar()
	await montar(planta.mantenimiento, 0, false)
	await get_tree().create_timer(0.3).timeout
	cruzar(salida_a.call(0))
	await get_tree().create_timer(1.2, true).timeout
	Captura.foto("captura-t2-lanzables.png")
	print("M123 · al salir de la sala sin lanzables: ventana «%s» (esperado: lanzables_siempre)" % ventana.call())
	cerrar.call()
	await get_tree().create_timer(0.5, true).timeout
	# con la llave, de un apartamento al pasillo de la planta baja
	planta.tiene_llave = true
	await montar(destino, 0, false)
	for z in get_tree().get_nodes_in_group("zombis"):
		z.queue_free()
	await get_tree().create_timer(0.3).timeout
	cruzar(salida_a.call(0))
	await get_tree().create_timer(1.2, true).timeout
	Captura.foto("captura-t2-antes-jefe.png")
	print("M123 · al salir al pasillo con la llave: ventana «%s» (esperado: antes_jefe)" % ventana.call())
	cerrar.call()
	await get_tree().create_timer(0.5, true).timeout
	# «Guarda las balas», al coger la primera caja de munición (16 nov; antes, detrás de «Jefes»)
	johnny.coger("pistola")
	johnny.municion["balas"] = 0
	soltar_municion(johnny.position + Vector2(60, 0))
	await get_tree().create_timer(1.5, true).timeout
	Captura.foto("captura-t2-balas.png")
	print("M123 · al coger la primera caja de munición: ventana «%s» (esperado: balas_jefes)" % ventana.call())
	cerrar.call()
	Guardado.escribir(antes)
	get_tree().quit()


# Con "--captura --arrojable-alerta" (M107): en el primer apartamento, Johnny quieto en la entrada lanza de verdad un
# molotov y, con todos dormidos otra vez, una granada, cerca y sin dar a nadie. Tras cada uno, cuántos siguen dormidos
# (esperado: ninguno). Foto captura-arrojable-alerta.png
func probar_arrojable_alerta() -> void:
	await get_tree().create_timer(0.5).timeout
	var destino := -1
	for i in planta.sitios.size():
		if planta.sitios[i].tipo == "apartamento" and not planta.sitios[i].limpio:
			destino = i
			break
	await montar(destino, 0, false)
	johnny.invencible = true
	johnny.modo = "quieto"
	await get_tree().create_timer(0.3).timeout
	var zombis := get_tree().get_nodes_in_group("zombis")
	var dormidos := func() -> int: return zombis.filter(func(z): return is_instance_valid(z) and z.get("dormido")).size()
	for clave in ["molotov", "granada"]:
		for z in zombis:   # (todos dormidos otra vez, para el segundo)
			if is_instance_valid(z) and "dormido" in z:
				z.dormido = true
		var antes: int = dormidos.call()
		lanzables.tipo = clave
		lanzables.lanzar(johnny.position + Vector2(40, 0))
		await get_tree().create_timer(2.6).timeout   # (la granada explota a los 2 s)
		print("Arrojable en un apartamento · %s: antes %d dormidos de %d, después %d (esperado: más de 0 y luego 0)" % [
			clave, antes, zombis.size(), dormidos.call()])
	Captura.foto("captura-arrojable-alerta.png")
	get_tree().quit()


# Con "--captura --atontado-pared": los jefes que cargan (antidisturbios, Gymbro, mascota, becario y gerente), en la
# sala de pruebas, se estrellan (estrellarse, a mano) y se mide cuánto se quedan atontados: 3 s. Luego lo mismo
# haciendo como que la sala es la azotea: lo suyo de siempre (entre 1,4 y 2,2 s). Foto captura-atontado-pared.png
func probar_atontado_pared() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	johnny.modo = "quieto"
	johnny.invencible = true
	johnny.global_position = sala.diana.global_position + Vector2(0, 300)
	johnny.get_node("Camara").reset_smoothing()
	var tipos := ["antidisturbios", "gymbro", "mascota", "becario", "gerente", "portera"]
	for azotea in [false, true]:
		mapa.sitio["azotea"] = azotea
		var jefes := []
		for i in tipos.size():
			var j: Node2D = meter_zombi(tipos[i], johnny.position + Vector2(-450 + i * 180, -200))
			jefes.append(j)
		await get_tree().create_timer(0.3).timeout
		jefes[4].mutar()   # (el gerente solo carga ya mutado)
		await get_tree().create_timer(1.5).timeout
		for j in jefes:
			j.estrellarse()
		var cuanto := {}
		var t := 0.0
		var foto := false
		while cuanto.size() < jefes.size() and t < 8.0:
			await get_tree().physics_frame
			t += 1.0 / 60.0
			for i in jefes.size():
				if not cuanto.has(i) and jefes[i].estado != "atontado":
					cuanto[i] = t
			if not azotea and not foto and t >= 2.5:
				Captura.foto("captura-atontado-pared.png")
				foto = true
		var lineas := PackedStringArray()
		for i in jefes.size():
			lineas.append("%s %.1f s" % [tipos[i], cuanto.get(i, -1.0)])
		print("Atontado contra la pared%s: %s (esperado: %s)" % [" en la azotea" if azotea else "", ", ".join(lineas),
			"lo de siempre, entre 1,4 y 2,2" if azotea else "3,0 todos"])
		for j in jefes:
			j.queue_free()
		await get_tree().process_frame
	mapa.sitio.erase("azotea")
	# Y la portera de verdad contra una pared: embiste hacia abajo desde 3 casillas de la pared de la sala (foto:
	# captura-atontado-portera.png, al segundo de estrellarse)
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	var portera: Node2D = meter_zombi("portera", johnny.position)
	portera.quieto = false
	var rayo := PhysicsRayQueryParameters2D.create(johnny.global_position, johnny.global_position + Vector2(0, 2000), 1)
	var pared: Dictionary = portera.get_world_2d().direct_space_state.intersect_ray(rayo)
	portera.global_position = pared.position - Vector2(0, 96 + portera.radio)
	johnny.global_position = portera.global_position + Vector2(230, -40)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().physics_frame
	portera.mirada = Vector2.DOWN
	portera.cambiar("embestida", {"angulo": PI / 2, "quedan": 0})
	var en := -1.0
	var atontada := -1.0
	for paso in 600:
		await get_tree().physics_frame
		if en < 0.0 and portera.estado == "atontado":
			en = paso / 60.0
		if en >= 0.0 and portera.estado != "atontado":
			atontada = paso / 60.0 - en
			break
		if en >= 0.0 and paso / 60.0 - en >= 1.0 and paso / 60.0 - en < 1.02:
			Captura.foto("captura-atontado-portera.png")
	print("La portera embiste contra la pared: se estrella a los %.2f s y se queda atontada %.1f s (esperado: 5,0)" % [en, atontada])
	portera.queue_free()
	await get_tree().process_frame
	# Y el antidisturbios cargando contra la misma pared: de frente y casi de lado (a 12 grados, rozándola), que antes
	# no le paraba porque resbalaba sin frenar (fotos: captura-atontado-frente.png y captura-atontado-lado.png)
	for de_lado in [false, true]:
		var poli: Node2D = meter_zombi("antidisturbios", johnny.position)
		poli.quieto = false
		var dir := Vector2.DOWN
		if de_lado:
			# hacia el lado con más sitio a lo largo de la pared
			var suelo: Vector2 = pared.position - Vector2(0, poli.radio + 40)
			var sitio := {}
			for x in [-1, 1]:
				var r := PhysicsRayQueryParameters2D.create(suelo, suelo + Vector2(x * 2000, 0), 1)
				var choque: Dictionary = poli.get_world_2d().direct_space_state.intersect_ray(r)
				sitio[x] = suelo.distance_to(choque.position) if choque else 2000.0
			var x: int = 1 if sitio[1] >= sitio[-1] else -1
			dir = Vector2(x, 0).rotated(deg_to_rad(12) * x)
			poli.global_position = suelo
		else:
			# (más lejos que media carga: antes de correr la mitad no se estrella, 21 nov)
			poli.global_position = pared.position - Vector2(0, 300 + poli.radio)
		johnny.global_position = poli.global_position + Vector2(0, -260)
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().physics_frame
		poli.mirada = dir
		poli.cambiar("carga", {"quedan": 0})
		var cuando := -1.0
		var dura := -1.0
		var rapidez := 0.0
		var contra := ""
		for paso in 600:
			await get_tree().physics_frame
			if poli.estado != "carga" and cuando < 0.0:
				cuando = paso / 60.0
				var ultimo: KinematicCollision2D = poli.get_last_slide_collision()
				contra = ultimo.get_collider().name if ultimo else "nada"
				if poli.estado != "atontado":
					break
			if cuando < 0.0:
				rapidez = poli.get_real_velocity().length()   # (lo que corría justo antes de acabar la carga)
			if cuando >= 0.0 and poli.estado != "atontado":
				dura = paso / 60.0 - cuando
				break
			if cuando >= 0.0 and paso / 60.0 - cuando >= 1.0 and paso / 60.0 - cuando < 1.02:
				Captura.foto("captura-atontado-%s.png" % ("lado" if de_lado else "frente"))
		print("El antidisturbios carga contra la pared %s: acaba la carga a los %.2f s (%s, contra %s, corría a %d de 400) y se queda atontado %.1f s (esperado: atontado, 5,0)" % [
			"de lado" if de_lado else "de frente", cuando, poli.estado if dura < 0.0 else "atontado", contra, rapidez, dura])
		poli.queue_free()
		await get_tree().process_frame
	get_tree().quit()


# Con "--captura --ritmo-bombero": el jefe de bomberos en la sala de pruebas, 30 s con Johnny quieto a 5 casillas (sin
# que le quite vida), normal y luego enfadado: cuántos ataques empieza (bolas, molotovs, hachazo y giro) y cada cuánto
func probar_ritmo_bombero() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	johnny.modo = "quieto"
	johnny.invencible = true
	johnny.global_position = sala.diana.global_position + Vector2(0, 260)
	johnny.get_node("Camara").reset_smoothing()
	for fase in [1, 2]:
		var b: Node2D = meter_zombi("bombero", johnny.position + Vector2(0, -160))
		b.fase = fase
		await get_tree().create_timer(0.2).timeout
		var ataques := 0
		var antes := ""
		var t := 0.0
		while t < 30.0:
			b.global_position = b.global_position.lerp(johnny.position + Vector2(0, -160), 0.02)   # (que no se aleje ni se pegue)
			if b.estado != antes and b.estado in ["bolas", "molotov", "aviso_hacha", "ir_centro", "aviso_giro"]:
				if not (b.estado == "aviso_giro" and antes == "ir_centro"):
					ataques += 1
			antes = b.estado
			await get_tree().physics_frame
			t += 1.0 / 60.0
		print("Ritmo del bombero (%s, 30 s): %d ataques, uno cada %.1f s" % ["normal" if fase == 1 else "enfadado", ataques, 30.0 / maxf(1, ataques)])
		b.queue_free()
		await get_tree().process_frame
	get_tree().quit()


# Con "--captura --acido-zombis": cada zombi, quieto encima de un charco de ácido (el de la portera) en la sala de
# pruebas, y cuánta vida pierde en 2 s: todos se queman menos el gordo (venenoso: aguanta_acido); y debajo, todos los
# jefes: se queman todos menos el Glotón y el doctor Salas. Foto
# captura-acido-zombis.png
func probar_acido_zombis() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	johnny.modo = "quieto"
	johnny.invencible = true
	johnny.global_position = sala.diana.global_position + Vector2(260, 260)
	johnny.get_node("Camara").reset_smoothing()
	var tipos := ["normal", "vecina", "lento", "rapido", "explosivo", "tentaculos", "venenoso", "gloton"]
	var jefes := ["portera", "antidisturbios", "cocinero", "gymbro", "bombero", "directora", "mascota", "cientifico_jefe",
		"modista", "gerente", "informatico", "presentador", "becario", "sujeto_1"]
	tipos.append_array(jefes)
	var zombis := {}
	for i in tipos.size():
		var donde: Vector2 = sitio_acido(i)
		var z: Node2D = meter_zombi(tipos[i], donde)
		if "velocidad" in z and not (z.get("velocidad") is Array or z.get("velocidad") is Dictionary):
			z.set("velocidad", 0.0)
		var charco: Node2D = preload("res://escenas/armas/charco.tscn").instantiate()
		charco.tipo = "vomito" if "--con-vomito" in OS.get_cmdline_user_args() else "acido"   # (con --con-vomito, el de Gastroenteritis)
		charco.duracion = 3.0
		charco.position = donde
		z.get_parent().add_child(charco)
		zombis[tipos[i]] = [z, 0]
	await get_tree().create_timer(0.5).timeout
	for t in zombis:
		zombis[t][0].global_position = sitio_acido(tipos.find(t))
		zombis[t][1] = zombis[t][0].vida
	for paso in 120:   # 2 s, cada uno sujeto encima de su charco (los jefes andan y atacan)
		for tt in zombis:
			zombis[tt][0].global_position = sitio_acido(tipos.find(tt))
		await get_tree().physics_frame
	var lineas := PackedStringArray()
	for t in zombis:
		var z: Node2D = zombis[t][0]
		lineas.append("%s -%d" % [t, zombis[t][1] - z.vida])
	print("Ácido en los zombis y los jefes (2 s encima del charco): %s (esperado: todos pierden vida menos venenoso, gloton y cientifico_jefe, -0)" % " · ".join(lineas))
	Captura.foto("captura-acido-zombis.png")
	get_tree().quit()


# Dónde va el zombi "i" de probar_acido_zombis: los zombis en una fila y los jefes, más separados, en otra debajo
func sitio_acido(i: int) -> Vector2:
	if i < 8:
		return johnny.position + Vector2(-420 + i * 120, -170)
	return johnny.position + Vector2(-480 + (i - 8) % 8 * 140, 120 + (i - 8) / 8 * 200)


# Con "--captura --tentaculos": el zombi de tentáculos con su hoja de PixelLab (zombi_tentaculos.gd). En la sala de
# pruebas, dos vienen andando hacia Johnny, uno por cada lado (captura-tentaculos-andar.png); luego uno, ya cerca,
# avisa del latigazo encendiendo los tentáculos y echándolos atrás (captura-tentaculos-aviso.png) y los lanza al dar el golpe
# (captura-tentaculos-latigazo.png); luego se queda parado a su distancia, con el reposo que mueve los tentáculos
# (captura-tentaculos-reposo.png); se le pega (captura-tentaculos-golpe.png) y se le mata
# (captura-tentaculos-muerte.png, ya tendido). Luego, el latigazo con Johnny abajo,
# arriba, de lado, en diagonal, apartándose a un lado y alejándose (ahí no le da): avisando
# (captura-tentaculos-aviso-abajo.png, -arriba, -lado, -diagonal, -se-aparta, -se-aleja) y dando el latigazo
# (captura-tentaculos-latigazo-abajo.png...). En la terminal, la animación y el fotograma de cada momento
func probar_tentaculos() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no tape las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:   # ni el panel de daño ni las líneas, que taparían al de la izquierda
		await pulsar_y_esperar(KEY_MINUS)
	johnny.modo = "quieto"
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.direccion = "s"
	johnny.get_node("Camara").reset_smoothing()
	var que_hace := func(z: Node2D) -> String:
		return "%s %s/%d" % [z.estado, z.sprite.animation, z.sprite.frame]

	# andando: uno desde la izquierda (andar_e) y otro desde la derecha (andar_o, el mismo en espejo)
	var z: Node2D = meter_zombi("tentaculos", johnny.position + Vector2(-330, -20))
	var otro: Node2D = meter_zombi("tentaculos", johnny.position + Vector2(330, -20))
	z.espera = 99.0   # que no ataquen todavía
	otro.espera = 99.0
	var visto := []
	for i in 8:
		await get_tree().create_timer(0.1).timeout
		visto.append("%s | %s" % [que_hace.call(z), que_hace.call(otro)])
	Captura.foto("captura-tentaculos-andar.png")
	print("Tentáculos andando: %s (esperado: andar andar_e y andar andar_o, con el fotograma cambiando)" % [visto])
	otro.remove_from_group("zombis")
	otro.queue_free()

	# el latigazo: a tiro y sin esperar, avisa (fotogramas 0 a 3 del ataque) y lo da (del 4 en adelante)
	z.position = johnny.position + Vector2(-80, 0)
	z.espera = 0.0
	await get_tree().create_timer(0.2).timeout
	var en_aviso: String = que_hace.call(z)
	Captura.foto("captura-tentaculos-aviso.png")
	while z.estado == "aviso":
		await get_tree().physics_frame
	await RenderingServer.frame_post_draw
	var en_latigazo: String = que_hace.call(z)
	Captura.foto("captura-tentaculos-latigazo.png")
	while z.estado == "latigazo":
		await get_tree().physics_frame
	await get_tree().physics_frame
	print("Tentáculos: avisando %s · al dar el latigazo %s · después %s (esperado: aviso ataque_e/1 a 3, latigazo ataque_e/4 y andar o reposo)" % [
		en_aviso, en_latigazo, que_hace.call(z)])

	# parado a su distancia (más cerca que PARARSE), esperando: el reposo va cambiando de fotograma
	z.espera = 99.0
	var reposo := []
	for i in 40:
		await get_tree().create_timer(0.1).timeout
		if z.sprite.animation.begins_with("reposo"):
			reposo.append(z.sprite.frame)
		if reposo.size() >= 10:
			break
	Captura.foto("captura-tentaculos-reposo.png")
	print("Tentáculos parados: fotogramas del reposo %s (esperado: diez, cambiando entre el 0 y el 1)" % [reposo])

	# un golpe (se encoge) y luego otro que lo mata (se cae y se queda tendido)
	z.recibir_golpe(5, Vector2(-60, 0))
	await get_tree().create_timer(0.12).timeout
	var en_golpe: String = que_hace.call(z)
	Captura.foto("captura-tentaculos-golpe.png")
	await get_tree().create_timer(0.6).timeout
	var tras_golpe: String = que_hace.call(z)
	z.recibir_golpe(999, Vector2(-60, 0))
	await get_tree().create_timer(1.4).timeout
	Captura.foto("captura-tentaculos-muerte.png")
	print("Tentáculos: con el golpe %s, luego %s · muerto %s (esperado: golpe golpe_e, andar o reposo, muerto muerte_e/11)" % [
		en_golpe, tras_golpe, que_hace.call(z)])

	# el latigazo en otras direcciones, con los tentáculos de su espalda: con Johnny a tiro le da, y si se aparta durante el aviso (a un
	# lado o más lejos), no. Cada caso: nombre, dónde está el zombi (desde Johnny) y hacia dónde se aparta Johnny (nada: se queda)
	johnny.invencible = false
	johnny.global_position = sala.diana.global_position + Vector2(260, 60)
	johnny.get_node("Camara").reset_smoothing()
	for caso in [["abajo", Vector2(0, -80), Vector2.ZERO], ["arriba", Vector2(0, 80), Vector2.ZERO], ["lado", Vector2(-80, 0), Vector2.ZERO],
			["diagonal", Vector2(58, -58), Vector2.ZERO], ["se-aparta", Vector2(-80, 0), Vector2(0, 110)], ["se-aleja", Vector2(-80, 0), Vector2(60, 0)]]:
		var aqui: Vector2 = johnny.global_position
		var t: Node2D = meter_zombi("tentaculos", johnny.position + caso[1])
		t.espera = 0.0
		johnny.vida = 100
		johnny.invulnerable = 0.0
		var esperado := 0
		while not (t.estado == "aviso" and t.t_ataque >= 0.2) and esperado < 300:
			await get_tree().physics_frame
			esperado += 1
		await RenderingServer.frame_post_draw
		Captura.foto("captura-tentaculos-aviso-%s.png" % caso[0])
		johnny.global_position += caso[2]
		while not (t.estado == "latigazo" and t.t_ataque >= 0.05) and esperado < 400:
			await get_tree().physics_frame
			esperado += 1
		await RenderingServer.frame_post_draw
		Captura.foto("captura-tentaculos-latigazo-%s.png" % caso[0])
		var le_da: bool = johnny.vida < 100
		print("Tentáculos, %s: Johnny pierde %d (esperado: %s)" % [caso[0], 100 - johnny.vida, "más de 0" if caso[2] == Vector2.ZERO else "0"])
		if le_da != (caso[2] == Vector2.ZERO):
			Captura.fallar("el latigazo de los tentáculos no va bien: %s" % caso[0])
			return
		johnny.global_position = aqui
		t.remove_from_group("zombis")
		t.queue_free()
		await get_tree().create_timer(1.2).timeout
	# andando a su velocidad (sin esquiva), ¿le da tiempo a salir desde lo más cerca que se para? Reacciona a las 0,15 del aviso. Hacia atrás y de lado
	for caso in [["atrás", Vector2(1, 0)], ["de lado", Vector2(0, 1)], ["en diagonal", Vector2(1, 1).normalized()]]:
		var aqui: Vector2 = johnny.global_position
		var t: Node2D = meter_zombi("tentaculos", johnny.position + Vector2(-60.0, 0))
		t.espera = 0.0
		johnny.vida = 100
		johnny.invulnerable = 0.0
		var pasos := 0
		while t.estado != "latigazo" and pasos < 300:
			await get_tree().physics_frame
			pasos += 1
			if t.estado == "aviso" and t.t_ataque >= 0.15:
				johnny.global_position += caso[1] * johnny.stats.velocidad * get_physics_process_delta_time()
		print("Tentáculos, Johnny sale andando %s a %.0f por segundo: pierde %d" % [caso[0], johnny.stats.velocidad, 100 - johnny.vida])
		johnny.global_position = aqui
		t.remove_from_group("zombis")
		t.queue_free()
		await get_tree().create_timer(0.6).timeout
	# uno solo, dos golpes seguidos (captura-tentaculos-ritmo-NN.png, una cada 0,1 s)
	johnny.invencible = true
	var solo: Node2D = meter_zombi("tentaculos", johnny.position + Vector2(-80, 0))
	solo.espera = 0.3
	for k in 32:
		await get_tree().create_timer(0.1).timeout
		await RenderingServer.frame_post_draw
		Captura.foto("captura-tentaculos-ritmo-%02d.png" % k)
	get_tree().quit()


# --latigazos: los tres latigazos del gerente mutado (tentaculo.gd), en la sala de pruebas (F9), con Johnny abajo,
# arriba, de lado, en diagonal, en diagonal por detrás (de espaldas) y junto a la pared de la derecha (que los corta):
# avisando (captura-latigazos-aviso-abajo.png, -arriba, -lado, -diagonal, -espalda, -pared) y dando el latigazo
# (captura-latigazos-latigazo-abajo.png...). La cámara, algo más lejos, sin los límites de la sala y centrada en el
# gerente y sus latigazos. En la terminal, la animación y hasta dónde llega cada tentáculo (y si choca)
func probar_latigazos() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no tape las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:   # ni el panel de daño ni las líneas
		await pulsar_y_esperar(KEY_MINUS)
	johnny.modo = "quieto"
	johnny.invencible = true
	var camara: Camera2D = johnny.get_node("Camara")
	camara.zoom = Vector2(0.85, 0.85)   # (de los tentáculos levantados a las puntas no cabe a tamaño normal)
	camara.limit_left = -100000
	camara.limit_top = -100000
	camara.limit_right = 100000
	camara.limit_bottom = 100000
	print("Latigazos: la sala mide %d x %d" % [mapa.sitio.ancho, mapa.sitio.alto])
	var gerente: Node2D = meter_zombi("gerente", sala.diana.global_position + Vector2(200, -60))
	await get_tree().create_timer(0.2).timeout
	gerente.mutar()
	await get_tree().create_timer(1.5).timeout
	# Cada caso: nombre, dónde está Johnny (desde la diana), dónde el gerente (desde Johnny) y hacia dónde mira
	for caso in [["abajo", Vector2(200, 160), Vector2(0, -220), "s"],
			["arriba", Vector2(200, -160), Vector2(0, 220), "n"], ["lado", Vector2(300, 40), Vector2(-240, 0), "e"],
			["diagonal", Vector2(120, 140), Vector2(170, -170), "so"],
			["espalda", Vector2(100, -160), Vector2(160, 170), "no"],
			["pared", Vector2(430, 40), Vector2(-200, 0), "e"]]:
		johnny.global_position = sala.diana.global_position + caso[1]
		gerente.global_position = johnny.global_position + caso[2]
		gerente.velocity = Vector2.ZERO
		gerente.marcha = Vector2.ZERO
		gerente.espera_mutado.embestida = 99.0   # (que solo dé latigazos, y cuando se le dice)
		gerente.espera_mutado.latigazo = 99.0
		Temblor.desplazamiento = caso[2] + (-caso[2].normalized() * 340.0 + Vector2(0, -350)) / 2.0
		camara.reset_smoothing()
		gerente.empezar("aviso_latigazo", (johnny.global_position - gerente.global_position).angle())
		while not (gerente.estado == "aviso_latigazo" and gerente.t >= 0.55):
			await get_tree().physics_frame
		await RenderingServer.frame_post_draw
		Captura.foto("captura-latigazos-aviso-%s.png" % caso[0])
		var avisando := "%s/%d" % [gerente.sprite.animation, gerente.sprite.frame]
		while not (gerente.estado == "latigazo" and gerente.t >= 0.08):
			await get_tree().physics_frame
		await RenderingServer.frame_post_draw
		Captura.foto("captura-latigazos-latigazo-%s.png" % caso[0])
		var llegan := []
		for tentaculo in gerente.tentaculos:
			llegan.append("%d%s" % [tentaculo.llega, " (choca)" if tentaculo.choca else ""])
		print("Latigazos con Johnny %s: avisando %s · latigazo %s/%d · llegan a %s (esperado: latigazo_%s; %s)" % [
			caso[0], avisando, gerente.sprite.animation, gerente.sprite.frame, ", ".join(llegan), caso[3],
			"chocan antes de 340" if caso[0] == "pared" else "340 sin chocar"])
		while gerente.estado == "latigazo":
			await get_tree().physics_frame
	Temblor.desplazamiento = Vector2.ZERO
	get_tree().quit()


# --lenguas: las lenguas del Glotón y de la criatura del científico mutado (lengua.gd), en la sala de pruebas (F9):
# avisando (captura-lenguas-<quién>-aviso-<caso>.png) y dando el golpe (captura-lenguas-<quién>-golpe-<caso>.png), con
# Johnny abajo, arriba, de lado, en diagonal y junto a la pared de la derecha (que las corta: el aviso acaba en
# estrella); el Glotón, también enfadado (seis lenguas). La cámara, algo más lejos, sin los límites de la sala y
# centrada entre el jefe y sus lenguas; y, de cerca (a 2, -cerca), la boca y el principio de las lenguas abajo y de
# lado. En la terminal, la animación y hasta dónde llega cada lengua (y si choca)
# --lenguas-bocas: el Glotón de cerca dando el latigazo en las 8 direcciones, para ver que las lenguas salen de su
# boca (BOCAS, una por fotograma del golpe) y que se ven a la medida de sus píxeles (lienzo_pixelado.gd). Dos fotos
# por dirección: saliendo (captura-bocas-<dir>-sale.png) y ya tendidas, con la cabeza en otro fotograma (-tendidas).
# Con --de-criatura, lo mismo con la criatura del científico (captura-bocas-criatura-<dir>-...)
func probar_lenguas_bocas() -> void:
	var criatura := "--de-criatura" in OS.get_cmdline_user_args()
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:
		await pulsar_y_esperar(KEY_MINUS)
	johnny.modo = "quieto"
	johnny.invencible = true
	var camara: Camera2D = johnny.get_node("Camara")
	camara.zoom = Vector2(2, 2)
	camara.limit_left = -100000
	camara.limit_top = -100000
	camara.limit_right = 100000
	camara.limit_bottom = 100000
	var centro: Vector2 = sala.diana.global_position + Vector2(200, 40)
	var gloton: Node2D = meter_zombi("cientifico_jefe" if criatura else "gloton", centro)
	await get_tree().create_timer(0.2).timeout
	if criatura:
		gloton.mutar()
		await get_tree().create_timer(1.6).timeout
		camara.zoom = Vector2(1.5, 1.5)
	var aviso := "aviso_lenguas" if criatura else "aviso_latigazo"
	var golpe := "lenguas" if criatura else "latigazo"
	var nombre := "criatura-" if criatura else ""
	for i in 8:
		var angulo := i * PI / 4.0
		var dir: String = gloton.DIRS[i]
		gloton.global_position = centro
		gloton.velocity = Vector2.ZERO
		gloton.marcha = Vector2.ZERO
		johnny.global_position = centro + Vector2.from_angle(angulo) * 260.0
		gloton.mirada = Vector2.from_angle(angulo)
		if criatura:
			for k in gloton.espera_criatura:
				gloton.espera_criatura[k] = 99.0
			gloton.empezar(aviso, angulo)
		else:
			gloton.espera_latigazo = 99.0
			gloton.espera_aspirar = 99.0
			gloton.cambiar(aviso, {"angulo": angulo})
		Temblor.desplazamiento = centro - johnny.global_position + Vector2.from_angle(angulo) * 40.0 + Vector2(0,
			-110 if criatura else -40)
		camara.reset_smoothing()
		for momento in [["sale", 0.035], ["tendidas", 0.25]]:
			while not (gloton.estado == golpe and gloton.t >= momento[1]):
				await get_tree().physics_frame
			await RenderingServer.frame_post_draw
			Captura.foto("captura-bocas-%s%s-%s.png" % [nombre, dir, momento[0]])
			print("Bocas: %s%s %s, fotograma %d" % [nombre, dir, momento[0], gloton.sprite.frame])
		while gloton.estado == golpe:
			await get_tree().physics_frame
	Temblor.desplazamiento = Vector2.ZERO
	get_tree().quit()


func probar_lenguas() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no tape las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:   # ni el panel de daño ni las líneas
		await pulsar_y_esperar(KEY_MINUS)
	johnny.modo = "quieto"
	johnny.invencible = true
	var camara: Camera2D = johnny.get_node("Camara")
	camara.zoom = Vector2(0.85, 0.85)
	camara.limit_left = -100000
	camara.limit_top = -100000
	camara.limit_right = 100000
	camara.limit_bottom = 100000
	var gloton: Node2D = meter_zombi("gloton", sala.diana.global_position + Vector2(200, -60))
	var criatura: Node2D = meter_zombi("cientifico_jefe", sala.diana.global_position + Vector2(-200, -300))
	await get_tree().create_timer(0.2).timeout
	criatura.mutar()
	await get_tree().create_timer(1.6).timeout
	criatura.global_position = sala.diana.global_position + Vector2(-2000, 0)   # (fuera y quieta, mientras va el Glotón)
	criatura.process_mode = Node.PROCESS_MODE_DISABLED
	# Cada caso: quién, nombre, dónde está Johnny (desde la diana), dónde el jefe (desde Johnny) y hacia dónde mira
	for caso in [["gloton", "abajo", Vector2(200, 160), Vector2(0, -220), "s"],
			["gloton", "arriba", Vector2(200, -160), Vector2(0, 220), "n"],
			["gloton", "lado", Vector2(300, 40), Vector2(-220, 0), "e"],
			["gloton", "diagonal", Vector2(120, 140), Vector2(160, -160), "so"],
			["gloton", "enfadado", Vector2(200, 160), Vector2(-150, -160), "se"],
			["gloton", "pared", Vector2(430, 40), Vector2(-180, 0), "e"],
			["gloton", "abajo-cerca", Vector2(200, 160), Vector2(0, -220), "s"],
			["gloton", "lado-cerca", Vector2(300, 40), Vector2(-220, 0), "e"],
			["criatura", "abajo", Vector2(200, 160), Vector2(0, -240), "s"],
			["criatura", "arriba", Vector2(200, -160), Vector2(0, 240), "n"],
			["criatura", "lado", Vector2(300, 40), Vector2(-240, 0), "e"],
			["criatura", "espalda", Vector2(100, -160), Vector2(170, 170), "no"],
			["criatura", "pared", Vector2(430, 40), Vector2(-200, 0), "e"],
			["criatura", "abajo-cerca", Vector2(200, 160), Vector2(0, -240), "s"],
			["criatura", "lado-cerca", Vector2(300, 40), Vector2(-240, 0), "e"]]:
		var jefe: Node2D = gloton if caso[0] == "gloton" else criatura
		if caso[0] == "criatura" and gloton != null:
			gloton.global_position = sala.diana.global_position + Vector2(-2000, 400)
			gloton.process_mode = Node.PROCESS_MODE_DISABLED
			gloton = null
			criatura.process_mode = Node.PROCESS_MODE_INHERIT
		johnny.global_position = sala.diana.global_position + caso[2]
		jefe.global_position = johnny.global_position + caso[3]
		jefe.velocity = Vector2.ZERO
		jefe.marcha = Vector2.ZERO
		var angulo: float = (johnny.global_position - jefe.global_position).angle()
		var cerca: bool = caso[1].ends_with("cerca")
		camara.zoom = Vector2(2, 2) if cerca else Vector2(0.85, 0.85)
		Temblor.desplazamiento = caso[3] - caso[3].normalized() * (70.0 if cerca else 150.0) + Vector2(0,
			-60 if caso[0] == "gloton" else -110)
		camara.reset_smoothing()
		var aviso := "aviso_latigazo" if caso[0] == "gloton" else "aviso_lenguas"
		var golpe := "latigazo" if caso[0] == "gloton" else "lenguas"
		if caso[0] == "gloton":
			jefe.fase = 2 if caso[1] == "enfadado" else 1
			jefe.espera_latigazo = 99.0   # (que solo dé latigazos, y cuando se le dice)
			jefe.espera_aspirar = 99.0
			jefe.mirada = Vector2.from_angle(angulo)
			jefe.cambiar(aviso, {"angulo": angulo})
		else:
			for k in jefe.espera_criatura:
				jefe.espera_criatura[k] = 99.0
			jefe.empezar(aviso, angulo)
		while not (jefe.estado == aviso and jefe.t >= 0.42):   # (el aviso de la criatura dura 0,5 desde M69)
			await get_tree().physics_frame
		await RenderingServer.frame_post_draw
		Captura.foto("captura-lenguas-%s-aviso-%s.png" % [caso[0], caso[1]])
		var avisando := "%s/%d" % [jefe.sprite.animation, jefe.sprite.frame]
		while not (jefe.estado == golpe and jefe.t >= 0.12):
			await get_tree().physics_frame
		await RenderingServer.frame_post_draw
		Captura.foto("captura-lenguas-%s-golpe-%s.png" % [caso[0], caso[1]])
		var llegan := []
		for lengua in jefe.lenguas.slice(0, jefe.angulos_lenguas().size()):
			llegan.append("%d%s" % [lengua.llega, " (choca)" if lengua.choca else ""])
		print("Lenguas del %s con Johnny %s: avisando %s · golpe %s/%d · llegan a %s (esperado: mirando al %s; %s)" % [
			caso[0], caso[1], avisando, jefe.sprite.animation, jefe.sprite.frame, ", ".join(llegan), caso[4],
			"chocan antes de su largo" if caso[1] == "pared" else "todas a su largo, sin chocar"])
		while jefe.estado == golpe:
			await get_tree().physics_frame
	Temblor.desplazamiento = Vector2.ZERO
	get_tree().quit()


# --disparos: las barras de aviso de los disparos de los jefes (aviso.gd, barra) en la sala de pruebas (F9): los
# contratos del gerente, los alfileres de la modista, los cuchillos del cocinero y las bolas de fuego de la criatura del
# científico, junto a la pared de la derecha (que las corta, como corta a los disparos) y en campo abierto
# (captura-disparos-<quién>-<caso>.png). Cada jefe, quieto y con el aviso casi lleno. En la terminal, hasta dónde llega
# cada barra, a cuánto queda la pared de verdad (un rayo de la capa 1) y lo largas que serían sin pared
func probar_disparos() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no tape las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:   # ni el panel de daño ni las líneas
		await pulsar_y_esperar(KEY_MINUS)
	johnny.modo = "quieto"
	johnny.invencible = true
	var camara: Camera2D = johnny.get_node("Camara")
	camara.zoom = Vector2(0.85, 0.85)
	camara.limit_left = -100000
	camara.limit_top = -100000
	camara.limit_right = 100000
	camara.limit_bottom = 100000
	print("Sala de pruebas: %d x %d" % [mapa.sitio.ancho, mapa.sitio.alto])
	# Cada caso: quién, nombre, dónde está Johnny (desde la diana) y dónde el jefe (desde Johnny)
	for caso in [["gerente", "pared", Vector2(430, 40), Vector2(-200, 0)],
			["gerente", "libre", Vector2(200, 160), Vector2(0, -220)],
			["modista", "pared", Vector2(430, 40), Vector2(-200, 0)],
			["modista", "libre", Vector2(200, 160), Vector2(0, -220)],
			["cocinero", "pared", Vector2(430, 40), Vector2(-200, 0)],
			["cocinero", "libre", Vector2(200, 160), Vector2(0, -220)],
			["cientifico_jefe", "pared", Vector2(430, 40), Vector2(-200, 0)],
			["cientifico_jefe", "libre", Vector2(200, 160), Vector2(0, -220)]]:
		johnny.global_position = sala.diana.global_position + caso[2]
		var jefe: Node2D = meter_zombi(caso[0], johnny.global_position + caso[3])
		await get_tree().create_timer(0.2).timeout
		if caso[0] == "cientifico_jefe":
			jefe.mutar()
			await get_tree().create_timer(1.6).timeout
		jefe.global_position = johnny.global_position + caso[3]
		jefe.velocity = Vector2.ZERO
		jefe.marcha = Vector2.ZERO
		var angulo: float = (johnny.global_position - jefe.global_position).angle()
		Temblor.desplazamiento = caso[3] - caso[3].normalized() * 150.0 + Vector2(0, -60)
		camara.reset_smoothing()
		var dura := 0.5
		var entero := 0.0   # lo larga que sería la barra sin pared
		match caso[0]:
			"gerente":
				dura = jefe.AVISO_CONTRATOS[0]
				entero = jefe.radio + jefe.LARGO_RAYAS
				jefe.empezar("aviso_contratos", angulo)
			"modista":
				dura = jefe.AVISO_ALFILERES[0]
				entero = jefe.radio + jefe.ALCANCE_ALFILERES
				jefe.apuntar_alfileres(Vector2.from_angle(angulo))
			"cocinero":
				dura = jefe.AVISO_ABANICO
				entero = jefe.radio + jefe.LARGO_RAYAS
				jefe.empezar("aviso_abanico", angulo)
			"cientifico_jefe":
				dura = jefe.AVISO_FUEGO
				entero = jefe.radio + 320.0
				jefe.empezar("aviso_fuego", angulo)
		jefe.set_physics_process(false)   # quieto, con el aviso a mano
		jefe.t = dura * 0.9
		for i in 6:   # (sin pensar, el jefe no se repinta solo)
			jefe.queue_redraw()
			await RenderingServer.frame_post_draw
		Captura.foto("captura-disparos-%s-%s.png" % [caso[0], caso[1]])
		var barras := []
		for hijo in jefe.get_children():
			if hijo is Aviso and hijo.forma in [0, 2] and hijo.visible:   # (las bolas de la criatura, franjas)
				var origen: Vector2 = jefe.to_global(hijo.desde)
				var rayo := PhysicsRayQueryParameters2D.create(origen, origen + Vector2.from_angle(hijo.angulo) * 3000.0, 1)
				var choque := jefe.get_world_2d().direct_space_state.intersect_ray(rayo)
				barras.append("%d%s (pared a %s)" % [roundi(hijo.largo), " con estrella" if hijo.choca else "",
					str(roundi(origen.distance_to(choque.position))) if not choque.is_empty() else "ninguna"])
		print("Disparos del %s, caso %s: %d barras, llegan a %s · sin pared serían de %d (esperado: a 1 o 2 de la pared y con estrella si queda antes; si no, enteras y sin ella)" % [
			caso[0], caso[1], barras.size(), ", ".join(barras), roundi(entero)])
		jefe.queue_free()
		await get_tree().create_timer(0.2).timeout
	Temblor.desplazamiento = Vector2.ZERO
	get_tree().quit()


# Con "--captura --cuerpo-pared": el cuerpo de un enemigo que muere pegado a una pared se queda sobre el suelo (F12). En el
# piso de siempre, zombis cayendo en todas las direcciones contra la pared de arriba del pasillo, las dos de los lados del
# recibidor, la de abajo de la cocina y la de abajo del pasillo; luego los grandes, algunos jefes y los maniquíes. De cada uno
# dice cuántos píxeles de su cuerpo tendido quedan sobre el muro y, de control, los que mueren en campo abierto no se mueven
# del sitio. Fotos: captura-cuerpo-arriba.png, -lados.png, -abajo.png, -pasillo.png, -grandes.png y -abierto.png, y de las
# cinco primeras también -cayendo.png, a media caída (en la pared de arriba, por delante de su cara). Se cierra
func probar_cuerpo_pared() -> void:
	nueva_planta(2)
	var idx := -1
	for i in planta.sitios.size():
		if planta.sitios[i].tipo == "apartamento" and planta.sitios[i].apt.entrada.lado == "abajo":
			idx = i
			break
	planta.sitios[idx].limpio = true   # sin zombis: solo los de la prueba
	await montar(idx, 0, false)
	johnny.invencible = true
	johnny.modo = "quieto"
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no tape las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	var c: float = mapa.CASILLA
	var mal := 0
	# foto, dónde está Johnny y cada zombi: quién es, de dónde sale, hacia qué pared va y hacia dónde mira al caer
	var escenas := [
		["arriba", Vector2(9, 16), [["normal", Vector2(4, 14), Vector2.UP, 6], ["normal", Vector2(6.5, 14), Vector2.UP, 7],
			["normal", Vector2(9, 14), Vector2.UP, 5], ["rapido", Vector2(11.5, 14), Vector2.UP, 0], ["lento", Vector2(14, 14), Vector2.UP, 2]]],
		["lados", Vector2(23, 24), [["normal", Vector2(22, 21), Vector2.LEFT, 4], ["normal", Vector2(22, 23.5), Vector2.LEFT, 5],
			["normal", Vector2(22, 26), Vector2.LEFT, 3], ["normal", Vector2(24, 21), Vector2.RIGHT, 0],
			["normal", Vector2(24, 23.5), Vector2.RIGHT, 7], ["rapido", Vector2(24, 26), Vector2.RIGHT, 1]]],
		["abajo", Vector2(10, 23), [["normal", Vector2(5, 25), Vector2.DOWN, 2], ["normal", Vector2(7.5, 25), Vector2.DOWN, 1],
			["normal", Vector2(10, 25), Vector2.DOWN, 3], ["rapido", Vector2(12.5, 25), Vector2.DOWN, 0], ["lento", Vector2(15, 25), Vector2.DOWN, 4]]],
		["pasillo", Vector2(9, 14), [["normal", Vector2(5, 17), Vector2.DOWN, 2], ["normal", Vector2(9, 17), Vector2.DOWN, 0],
			["normal", Vector2(13, 17), Vector2.DOWN, 4]]],
		["grandes", Vector2(35, 24), [["venenoso", Vector2(29, 24), Vector2.LEFT, 4], ["tentaculos", Vector2(35, 25), Vector2.DOWN, 2],
			["portera", Vector2(41, 24), Vector2.RIGHT, 0], ["gloton", Vector2(32, 21.5), Vector2.UP, 6], ["gerente", Vector2(39, 21.5), Vector2.UP, 6]]],
		# la dependienta, de 112 px y con la hoja apretada (tools/hoja_112.py: cada trozo en su sitio de la casilla)
		["dependienta", Vector2(10, 23), [["dependienta", Vector2(6.25, 25), Vector2.DOWN, 2],
			["dependienta", Vector2(8.75, 25), Vector2.DOWN, 3], ["dependienta", Vector2(11.25, 25), Vector2.DOWN, 4]]]]
	for e in escenas:
		johnny.position = e[1] * c
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.3).timeout
		var caidos := []
		for z in e[2]:
			caidos.append(await matar_pegado(z[0], z[1] * c, z[2], z[3]))
		await get_tree().create_timer(0.1).timeout
		Captura.foto("captura-cuerpo-%s-cayendo.png" % e[0])   # (por delante de la cara de la pared, no detrás)
		await get_tree().create_timer(1.5).timeout
		for z in caidos:
			var n := pixeles_en_muro(z[0])
			mal += 1 if n > 0 else 0
			print("Cuerpo (%s) %s: %d píxeles sobre el muro, movido %.0f (esperado: 0 píxeles)" % [e[0], z[0].sprite.animation, n,
				z[0].position.distance_to(z[1])])
		Captura.foto("captura-cuerpo-%s.png" % e[0])
	# los maniquíes de la modista se desmoronan en un montón a los lados de sus pies (M89: 74 × 16 píxeles del dibujo, el
	# mismo rectángulo que mira maniqui_vivo.morir): contra las dos paredes del salón
	var maniquies := []
	for x in [27.0, 27.0, 27.0, 43.0, 43.0, 43.0]:
		var m: Node2D = load("res://scripts/jefes/maniqui_vivo.gd").new()
		m.position = Vector2(x, 21 + maniquies.size()) * c
		mapa.cosas.add_child(m)
		await get_tree().physics_frame
		m.move_and_collide(Vector2(signf(35.0 - x) * -400.0, 0.0))
		m.morir()
		maniquies.append(m)
	await get_tree().create_timer(load("res://scripts/jefes/maniqui_vivo.gd").ROMPER + 0.3).timeout
	var pisan := 0
	for m in maniquies:
		var pies: Vector2 = m.global_position + m.sprite.position
		if mapa.pisa_muro(Rect2(pies + Vector2(-74, -30), Vector2(148, 32))):
			pisan += 1
	print("Cuerpo: %d de 6 maniquíes sobre el muro (esperado: 0)" % pisan)
	# de control: en medio del pasillo, sin pared cerca, cae donde estaba
	johnny.position = Vector2(30, 15) * c
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	var control := []
	for i in 8:
		control.append(await matar_pegado("normal", Vector2(26 + 2.5 * (i % 4), 14 + 2.0 * (i / 4)) * c, Vector2.ZERO, i))
	await get_tree().create_timer(1.6).timeout
	print("Cuerpo en campo abierto: se han movido %d de 8 (esperado: 0)" % control.filter(func(z): return z[0].position != z[1]).size())
	print("Cuerpo junto a las paredes: %d con píxeles sobre el muro (esperado: 0)" % mal)
	Captura.foto("captura-cuerpo-abierto.png")
	get_tree().quit()


# Saca un enemigo, lo lleva hasta topar con la pared ("hacia"; sin ella, se queda donde sale) y lo mata mirando al rumbo que
# se pida (de 0 a 7, en octavos de vuelta desde el este). Devuelve [el enemigo, dónde estaba al morir]
func matar_pegado(tipo: String, desde: Vector2, hacia: Vector2, rumbo: int) -> Array:
	var z := meter_zombi(tipo, desde)
	await get_tree().physics_frame
	if tipo == "gerente":   # (el que cae es el mutado: sin mutar no tiene animación de morir)
		z.mutar()
		await get_tree().create_timer(1.0).timeout
	if tipo in JEFES:   # (al caer, sus avisos y el final del edificio pararían el juego a mitad de prueba)
		for c in z.murio.get_connections():
			z.murio.disconnect(c.callable)
	if hacia != Vector2.ZERO:
		z.move_and_collide(hacia * 400.0)
	var donde := z.position
	if z is Zombi:
		z.recibir_golpe(99999, -Vector2.from_angle(rumbo * PI / 4.0) * 300.0)
	else:
		z.morir()
	return [z, donde]


# Cuántos píxeles de su cuerpo tendido (el último fotograma de su animación de morir) caen sobre una casilla de muro
func pixeles_en_muro(z: Node2D) -> int:
	var s: AnimatedSprite2D = z.sprite
	var hoja := s.sprite_frames
	var n := 0
	for p in Quemado.solidos_de(hoja.get_frame_texture(s.animation, hoja.get_frame_count(s.animation) - 1)):
		var en: Vector2 = z.global_position + s.position + (s.offset + p) * s.scale
		if mapa.es_muro(int(en.x / mapa.CASILLA), int(en.y / mapa.CASILLA)):
			n += 1
	return n


# --golpes-pared: ¿los golpes de los jefes (porrazo, fregonazo, tijeretazo, cuchillazo, maletinazo y hachazo, y los de
# área: el círculo de la portera, los saltos de la mascota y del Gymbro y la onda de la criatura) atraviesan las
# paredes? En la sala de pruebas (F9), cada jefe pegando (se llama a su golpe) con Johnny justo al otro lado de la
# pared de la derecha, a su alcance, y, de control, con Johnny a la misma distancia en campo abierto. En la terminal,
# si el golpe le quita vida y si hay pared entre los dos (un rayo de la capa 1); y, con fotos, el aviso de cada uno a
# 45 de la pared (captura-golpes-pared-<nombre>.png): cortado donde el golpe se pararía
func probar_golpes_pared() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no tape las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:   # ni el panel de daño ni las líneas
		await pulsar_y_esperar(KEY_MINUS)
	johnny.modo = "quieto"
	johnny.invencible = false   # (que se le quite vida de verdad)
	var camara: Camera2D = johnny.get_node("Camara")
	camara.zoom = Vector2(2, 2)
	camara.limit_left = -100000
	camara.limit_top = -100000
	camara.limit_right = 100000
	camara.limit_bottom = 100000
	# dónde está la pared de la derecha, de un borde al otro (un rayo desde cada lado)
	var espacio: PhysicsDirectSpaceState2D = johnny.get_world_2d().direct_space_state
	var y := sala.diana.global_position.y + 40.0
	var x0 := sala.diana.global_position.x
	var izq: Dictionary = espacio.intersect_ray(PhysicsRayQueryParameters2D.create(Vector2(x0 + 300, y), Vector2(x0 + 900, y), 1))
	var der: Dictionary = espacio.intersect_ray(PhysicsRayQueryParameters2D.create(Vector2(x0 + 900, y), Vector2(x0 + 300, y), 1))
	var borde_izq: float = izq.position.x
	var borde_der: float = der.position.x
	print("Pared de la derecha: de %d a %d (grosor %d)" % [borde_izq, borde_der, borde_der - borde_izq])
	for tipo in ["antidisturbios", "portera", "modista", "cocinero", "gerente", "bombero", "portera_circulo", "mascota_salto",
			"gymbro_salto", "criatura_onda"]:
		for caso in ["pared", "abierto"]:
			var sitio_jefe := Vector2(borde_izq - 4.0, y)
			var sitio_johnny := Vector2(borde_der + 6.0, y)
			if caso == "abierto":
				sitio_johnny.x = sitio_jefe.x - (sitio_johnny.x - sitio_jefe.x)
			var clase: String = {"portera_circulo": "portera", "mascota_salto": "mascota", "gymbro_salto": "gymbro",
					"criatura_onda": "cientifico_jefe"}.get(tipo, tipo)
			var jefe: Node2D = meter_zombi(clase, sitio_jefe)
			await get_tree().create_timer(0.2).timeout
			if tipo == "criatura_onda":
				jefe.mutar()
				await get_tree().create_timer(1.6).timeout
			jefe.set_physics_process(false)   # quieto: el golpe se le pide a mano
			jefe.global_position = sitio_jefe
			johnny.global_position = sitio_johnny
			johnny.velocity = Vector2.ZERO
			johnny.vida = 100
			johnny.escudo = 0.0
			johnny.invulnerable = 0.0
			johnny.esquiva_t = 0.0
			var angulo: float = (sitio_johnny - sitio_jefe).angle()
			jefe.mirada = Vector2.from_angle(angulo)
			jefe.datos = {"angulo": angulo, "hasta": sitio_jefe}
			camara.reset_smoothing()
			match tipo:
				"antidisturbios":
					jefe.porrazo(johnny)
				"portera":
					jefe.fregonazo(johnny)
				"modista":
					jefe.tijeretazo(johnny)
				"cocinero":
					jefe.cuchillazo(johnny)
				"gerente":
					jefe.maletinazo(johnny)
				"bombero":
					jefe.dar_hachazo(johnny)
				"portera_circulo":
					jefe.fregonazo_circulo(johnny)
				"mascota_salto", "gymbro_salto":
					jefe.aterrizar(johnny)
				"criatura_onda":
					jefe.t = jefe.DURA_ONDA
					jefe.onda(johnny)
			var tapado: bool = not espacio.intersect_ray(PhysicsRayQueryParameters2D.create(sitio_jefe, sitio_johnny, 1)).is_empty()
			print("Ataque «%s», caso %s: a %d de Johnny, con pared en medio %s · le quita %d de vida (si no atraviesa: con pared, 0; en abierto, más de 0)" % [
				tipo, caso, sitio_jefe.distance_to(sitio_johnny), "sí" if tapado else "no", 100 - johnny.vida])
			jefe.queue_free()
			await get_tree().create_timer(0.1).timeout
	# Y el aviso de cada golpe, a 45 de la pared de la derecha y mirando hacia ella: cortado donde el golpe se pararía
	# (captura-golpes-pared-<nombre>.png). Cada caso: nombre, jefe, estado del aviso, constante de lo que dura y zoom
	for g in [["antidisturbios", "antidisturbios", "aviso_porrazo", "AVISO_PORRAZO", 2.0],
			["portera", "portera", "aviso_fregonazo", "AVISO_FREGONAZO", 2.0],
			["modista", "modista", "aviso_tijeretazo", "AVISO_TIJERETAZO", 2.0],
			["cocinero", "cocinero", "aviso_cuchillazo", "AVISO_CUCHILLAZO", 2.0],
			["gerente", "gerente", "aviso_maletinazo", "AVISO_MALETINAZO", 2.0],
			["bombero", "bombero", "aviso_hacha", "AVISO_HACHA", 2.0],
			["portera-circulo", "portera", "aviso_circulo", "AVISO_CIRCULO", 1.2],
			["mascota-salto", "mascota", "salto", "VUELO", 1.2],
			["gymbro-salto", "gymbro", "salto", "VUELO", 1.2],
			["criatura-onda", "cientifico_jefe", "aviso_punetazo", "AVISO_PUNETAZO", 1.2]]:
		var sitio_jefe := Vector2(borde_izq - 45.0, y)
		var jefe: Node2D = meter_zombi(g[1], sitio_jefe)
		await get_tree().create_timer(0.2).timeout
		jefe.set_physics_process(false)   # quieto, con el aviso a mano
		jefe.global_position = sitio_jefe
		johnny.global_position = sitio_jefe + Vector2(-120, 0)
		var dura = jefe.get_script().get_script_constant_map()[g[3]]
		if dura is Array:
			dura = dura[0]
		jefe.mirada = Vector2.RIGHT
		jefe.cambiar(g[2], {"angulo": 0.0, "desde": sitio_jefe, "hasta": sitio_jefe, "vuelo": dura, "quedan": 0})
		jefe.t = dura * 0.9
		camara.zoom = Vector2(g[4], g[4])
		Temblor.desplazamiento = Vector2(150, -20) if g[4] > 1.5 else Vector2(120, 0)
		camara.reset_smoothing()
		for i in 6:   # (sin pensar, el jefe no se repinta solo)
			jefe.queue_redraw()
			await RenderingServer.frame_post_draw
		Captura.foto("captura-golpes-pared-%s.png" % g[0])
		jefe.queue_free()
		await get_tree().create_timer(0.1).timeout
	Temblor.desplazamiento = Vector2.ZERO
	get_tree().quit()


# Con "--captura --despertar": el despertar tras una derrota (partida.despertar, M31): saliendo de negro y tumbado
# (captura-despertar-1.png), levantándose con su frase (captura-despertar-2.png) y ya de pie (captura-despertar-3.png)
func probar_despertar() -> void:
	await get_tree().create_timer(0.3).timeout
	despertar()
	await get_tree().create_timer(0.5).timeout
	Captura.foto("captura-despertar-1.png")
	await get_tree().create_timer(1.4).timeout
	Captura.foto("captura-despertar-2.png")
	await get_tree().create_timer(1.6).timeout
	Captura.foto("captura-despertar-3.png")
	if johnny.dormido or johnny.caido_t > 0.0:
		Captura.fallar("Johnny no se ha levantado")
	await get_tree().create_timer(0.5).timeout
	get_tree().quit()


# Con "--captura --morir": Johnny se muere y se cae de espaldas (johnny.gd, quitar_vida: los dibujos del tropezón),
# antes del cartel de derrota: empezando a caer, a medias y tumbado
func probar_morir() -> void:
	await get_tree().create_timer(0.5).timeout
	johnny.stats.resucitar = false
	johnny.invulnerable = 0.0
	johnny.quitar_vida(johnny.vida)
	for i in 3:
		await get_tree().create_timer([0.08, 0.2, 0.5][i]).timeout
		Captura.foto("captura-morir-%d.png" % (i + 1))
	if johnny.vivo or not johnny.sprite.animation.begins_with("caer_"):
		Captura.fallar("Johnny no se ha caído al morir")
	get_tree().quit()


# Con "--captura --derrota": el cartel de derrota (menus.gd, fin). Primero, quién le pega a Johnny (johnny.gd,
# golpe_de): un zombi, la explosión del dinamitero, su propia granada y el fuego del suelo. Luego cae de verdad por
# un crío, con un logro, una skin, una página, un enemigo y un objeto nuevos y su mejor marca (captura-derrota.png);
# sus dos botones, «Jugar otra vez» (marcado) y «Menú principal», no hacen caso el primer medio segundo y luego sí (la R,
# nada). Y el cartel otra vez: por el fuego y sin nada
# nuevo (captura-derrota-fuego.png), por cada uno de los durmientes de la torre (captura-derrota-durmiente_cientifico.png...), por un jefe grande (captura-derrota-jefe.png) y ganando (captura-derrota-gana.png,
# solo con «Menú principal»: L43)
func probar_derrota() -> void:
	await get_tree().create_timer(0.5).timeout
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no se meta)
		a.process_mode = Node.PROCESS_MODE_DISABLED
	johnny.resucitado = true   # (sin el Desfibrilador, por si lo tiene el guardado de prueba)
	johnny.copia_usada = true  # (ni la segunda vida de la skin del becario, por si la lleva puesta)
	johnny.vida = 99999        # (que los golpes de prueba no lo tiren)
	# 1) quién le pega: cada golpe apunta quién ha sido
	var quien: Array = []
	for de in ["explosivo", "granada"]:
		johnny.invulnerable = 0.0
		var bum: Node2D = load("res://escenas/armas/explosion.tscn").instantiate()
		bum.de = de
		bum.position = johnny.global_position - mapa.cosas.global_position
		mapa.cosas.add_child(bum)
		await get_tree().process_frame
		quien.append(johnny.golpe_de)
	var paso := 0.0
	while paso < 0.5:   # el fuego del suelo, medio segundo
		johnny.pisar({"fuego": {}})
		await get_tree().physics_frame
		paso += get_physics_process_delta_time()
	quien.append(johnny.golpe_de)
	johnny.estados.clear()
	var crio: Node2D = meter_zombi("rapido", johnny.position + Vector2(120, 0))
	johnny.invulnerable = 0.0
	johnny.recibir_dano(1, crio)
	quien.append(johnny.golpe_de)
	print("Quién le pega: %s (esperado: [\"explosivo\", \"granada\", \"fuego\", \"rapido\"])" % [quien])
	# 2) lo conseguido: que al empezar le faltasen un logro, una skin, una página, un enemigo y un objeto, y que esta
	# sea su planta más alta
	Guardado.cambiar(func(g):
		g.logros["primer_turno"] = "conseguido"
		for par in [["skins", "portero"], ["paginas", "vd7_protocolo"], ["bestiario", "rapido"], ["encontrados", "vendas"]]:
			if not par[1] in g[par[0]]:
				g[par[0]].append(par[1]))
	al_empezar.logros.erase("primer_turno")
	for par in [["skins", "portero"], ["paginas", "vd7_protocolo"], ["bestiario", "rapido"], ["encontrados", "vendas"]]:
		al_empezar[par[0]].erase(par[1])
	al_empezar.mejor_planta = 2
	var empezo := al_empezar.duplicate(true)
	planta.num = 3
	planta.nombre = Planta.nombre_planta_es(3)
	# 3) cae por el crío: el cartel sale solo, al segundo
	johnny.invulnerable = 0.0
	johnny.vida = 10
	johnny.recibir_dano(9999, crio)
	while menus.abierto != "fin":
		await get_tree().process_frame
	# «Jugar otra vez» y «Menú principal»: sin irse de verdad, se cuenta cuántas veces se pide cada uno. La R no hace nada
	for senal in [menus.reintentar, menus.menu_principal]:
		for c in senal.get_connections():
			senal.disconnect(c.callable)
	var al_menu := [0]
	var otra_vez := [0]
	menus.menu_principal.connect(func(): al_menu[0] += 1)
	menus.reintentar.connect(func(): otra_vez[0] += 1)
	var los_botones: Array = menus.fondo.find_children("*", "Button", true, false)
	var boton: Button = los_botones[0]
	var al_principal: Button = los_botones[1]
	boton.pressed.emit()
	al_principal.pressed.emit()
	await get_tree().create_timer(0.1).timeout
	var antes: int = otra_vez[0] + al_menu[0]
	await get_tree().create_timer(0.6).timeout
	print("Cae por «%s» · botones: %d, «%s» y «%s», marcado el primero %s (esperado: 2, Jugar otra vez y Menú principal, true) · conseguido: %d filas · al abrirse, los botones: %d veces (esperado: 0)" % [
		johnny.golpe_de, los_botones.size(), boton.text, al_principal.text, boton.has_focus(), conseguido(Guardado.cargar()).size(), antes])
	Captura.foto("captura-derrota.png")
	pulsar_r()
	await get_tree().create_timer(0.1).timeout
	print("Con la R: %d veces · cartel abierto %s (esperado: 0, true)" % [otra_vez[0] + al_menu[0], menus.abierto == "fin"])
	boton.pressed.emit()
	al_principal.pressed.emit()
	await get_tree().create_timer(0.1).timeout
	print("Pasado medio segundo, «Jugar otra vez»: %d veces y «Menú principal»: %d (esperado: 1 y 1)" % [otra_vez[0], al_menu[0]])
	# 4) por el fuego y sin nada nuevo; por un jefe grande (con todo lo nuevo); y ganando (con todo lo nuevo)
	for caso in [["fuego", false, false], ["cazador", false, false], ["durmiente_cientifico", false, false],
			["durmiente_sujeto", false, false], ["durmiente_secretaria", false, false], ["durmiente_directivo", false, false], ["durmiente_fuego", false, false], ["engendro", false, false], ["gigante", false, false],
			["gloton", true, false], ["", true, true]]:
		terminada = false
		al_empezar = empezo.duplicate(true) if caso[1] else {}
		johnny.golpe_de = caso[0]
		if caso[2]:
			planta.num = Planta.PLANTAS
			planta.nombre = Planta.nombre_planta_es(Planta.PLANTAS)
		terminar(caso[2])
		await get_tree().create_timer(0.5).timeout
		Captura.foto("captura-derrota-%s.png" % ("gana" if caso[2] else "jefe" if caso[1] else caso[0]))
		if caso[2]:   # (L43: con el edificio completado, solo «Menú principal», y marcado)
			var al_ganar: Array = menus.fondo.find_children("*", "Button", true, false)
			print("Gana · botones: %d, «%s», marcado %s (esperado: 1, Menú principal, true)" % [al_ganar.size(),
				al_ganar[0].text if al_ganar.size() > 0 else "", al_ganar.size() > 0 and al_ganar[0].has_focus()])
	get_tree().quit()


# Pulsa y suelta la R (la que antes volvía a empezar desde el cartel de derrota: ya no tiene que hacer nada)
func pulsar_r() -> void:
	for pulsada in [true, false]:
		var evento := InputEventKey.new()
		evento.keycode = KEY_R
		evento.physical_keycode = KEY_R
		evento.pressed = pulsada
		Input.parse_input_event(evento)


# Con "--captura --continuar": la partida a medias (partida_guardada.gd). Primero, con Johnny cambiado (menos vida, un
# bate Raro, vendas, una mutación, dólares y molotov), sube a la 1ª planta: se guarda. Luego, como si se cerrara el
# juego, al menú (captura-menu.png, con «Continuar partida») y de él a la partida guardada, que tiene que salir en la
# misma planta, igual, y con lo mismo encima (captura-continuar.png). Se borra la guardada y se cierra
static var continuar_antes := {}   # lo de la primera vuelta, para compararlo en la segunda

func probar_continuar() -> void:
	var firma := func() -> String:
		return str(planta.sitios.map(func(x): return [x.get("nombre", ""), x.get("ancho", 0), x.get("alto", 0)]))
	var lleva := func() -> Dictionary:
		return {"planta": planta.num, "firma": firma.call(), "vida": johnny.vida, "huecos": johnny.huecos.duplicate(),
			"calidades": johnny.calidades.duplicate(), "mochila": mochila.duplicate(), "dolares": dolares,
			"mutaciones": mutaciones.tengo.duplicate(), "molotov": lanzables.cuantas("molotov"),
			"jefes": orden_jefes.duplicate(), "partidas": Guardado.cargar().partidas,
			# la sala de mantenimiento y las viviendas de la planta baja (las del ascensor): al continuar se hacen solas
			"baja": [sala_mantenimiento.surtido, sala_mantenimiento.apt.dueno, sala_mantenimiento.muebles.size(),
				sala_viviendas.surtido, sala_viviendas.apt.dueno, str(sala_viviendas.muebles)]}
	await get_tree().create_timer(0.5).timeout
	if continuar_antes.is_empty():
		johnny.vida = 40
		llevar_arma("bate", 2, true, false)
		mochila.append("vendas")
		elegir_mutacion(Mutaciones.LISTA[0].id)
		dolares = 12
		lanzables.poner("molotov", 5)
		await subir()
		await get_tree().create_timer(0.5).timeout
		continuar_antes = lleva.call()
		var foto := PartidaGuardada.guardada()
		print("Continuar · guardada al subir: %s, en la planta %d (esperado: true y 2)" % [not foto.is_empty(), foto.get("planta", 0)])
		# como si se cerrara el juego: de vuelta al menú, que la abre él solo (menu_principal.gd)
		get_tree().change_scene_to_file("res://escenas/menu_principal.tscn")
		return
	var ahora: Dictionary = lleva.call()
	for clave in continuar_antes:
		if clave != "vida":
			print("Continuar · %s igual: %s (esperado: true)" % [clave, ahora[clave] == continuar_antes[clave]])
	# (la vida es la de la foto, tomada antes de subir: subir no cura)
	print("Continuar · vida %d (esperado: %d)" % [ahora.vida, continuar_antes.vida])
	Captura.foto("captura-continuar.png")
	PartidaGuardada.borrar()
	print("Continuar · borrada al acabar: %s (esperado: true)" % PartidaGuardada.guardada().is_empty())
	get_tree().quit()


# Con "--captura --relieve": el relieve con la luz (relieve.gd, los mapas de normales de Sprite Fusion). En la sala de
# pruebas, a media luz, Johnny con la fregona entre dos zombis normales quietos y una lámpara de prueba a un lado.
# Fotos sin relieve (captura-relieve-sin.png), con relieve y la luz a la izquierda (captura-relieve-izquierda.png) y
# a la derecha (captura-relieve-derecha.png), y con la luz más alta (captura-relieve-alta.png)
func probar_relieve() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no le tape en las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	johnny.modo = "quieto"
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.direccion = "s"
	johnny.get_node("Camara").reset_smoothing()
	var z := [meter_zombi("normal", johnny.position + Vector2(-70, 0)), meter_zombi("normal", johnny.position + Vector2(70, 0))]
	await get_tree().process_frame
	var normal: SpriteFrames = load("res://assets/sprites/zombi-normal.tres")
	for zombi in z:
		zombi.diana = true   # quietos en su sitio y sin perder vida
		zombi.casa = zombi.position
		zombi.sprite.sprite_frames = normal   # (la ropa de siempre: las otras no tienen mapa)
	# Johnny con la hoja de la fregona (la única suya con mapa), lleve lo que lleve
	var fregona: Dictionary = Armas.DATOS.fregona
	for s in [johnny.sprite, johnny.efectos, johnny.piernas]:
		s.sprite_frames = fregona.hoja
		s.offset = -fregona.pies
	johnny.sprite.play("reposo_s")
	var lampara := PointLight2D.new()
	lampara.texture = Luz.TEXTURA
	lampara.texture_scale = 1.2
	lampara.energy = 1.3
	lampara.color = Color(1.0, 0.85, 0.6)
	lampara.range_item_cull_mask = Luz.TODAS
	lampara.height = 24.0
	add_child(lampara)
	lampara.global_position = johnny.global_position + Vector2(-110, -30)
	Luz.evento = 0.6
	await get_tree().create_timer(0.8).timeout
	Captura.foto("captura-relieve-sin.png")
	# el relieve: Johnny (el cuerpo, las piernas y los efectos van en la misma hoja) y los zombis
	for s in [johnny.sprite, johnny.efectos, johnny.piernas]:
		s.sprite_frames = Relieve.poner(s.sprite_frames)
	for zombi in z:
		zombi.sprite.sprite_frames = Relieve.poner(zombi.sprite.sprite_frames)
	print("Relieve · con mapa: Johnny %s, zombi %s (esperado: true y true)" % [
		johnny.sprite.sprite_frames.get_frame_texture(johnny.sprite.animation, 0).atlas is CanvasTexture,
		z[0].sprite.sprite_frames.get_frame_texture(z[0].sprite.animation, 0).atlas is CanvasTexture])
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-relieve-izquierda.png")
	lampara.global_position = johnny.global_position + Vector2(110, -30)
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-relieve-derecha.png")
	lampara.height = 80.0
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-relieve-alta.png")
	Luz.evento = 0.0
	get_tree().quit()


# --guiado: el tutorial disimulado de la primera partida (guia.gd): sus ventanas en orden («Atacar»; «Lanzables», al coger
# el primero,
# «Cambiar de arma», «Munición y recarga»: ya no hay letreros encima de Johnny, M109), el latido del HUD tras cada una,
# la flecha del suelo, el apartamento fácil y la llavecita del zombi de la llave
# Con "--captura --guiado --tercios": en la primera partida (con la guía), el primer tercio perdido saca la ventana de
# «La vida en tercios» (M35; antes, solo una frase en la línea de abajo). Foto: captura-tutorial-tercios.png. Se cierra
func probar_guiado_tercios() -> void:
	await get_tree().create_timer(1.0).timeout
	johnny.invulnerable = 0.0
	johnny.quitar_vida(roundi(johnny.stats.vida_max * 0.4))
	var ventana: Tutorial = null
	var tiempo := 0.0
	while ventana == null and tiempo < 4.0:
		await get_tree().create_timer(0.2, true, false, true).timeout
		tiempo += 0.2
		for h in get_children():
			if h is Tutorial and not h.is_queued_for_deletion():
				ventana = h
	await get_tree().create_timer(0.6, true, false, true).timeout
	Captura.foto("captura-tutorial-tercios.png")
	print("Tercios · guía activa %s · tercios %d · ventana: %s (esperado: true, 2, tercios)" % [guia.activa, johnny.tercios,
		ventana.id if ventana else "ninguna"])
	print("Tercios · %s" % ("BIEN" if guia.activa and ventana and ventana.id == "tercios" else "MAL"))
	get_tree().quit()


func probar_guiado() -> void:
	johnny.invencible = true
	# sin el superviviente que acompaña a Johnny (si lo hay): mataría él a los zombis antes de tiempo
	for a in supervivientes.equipo:
		a.queue_free()
	supervivientes.equipo.clear()
	var ventanas := func() -> int:
		return get_children().filter(func(h): return h is Tutorial).size()
	var latido := func() -> String:
		return get_node("Pantalla/HUD").latido
	# espera a que salga la ventana del tutorial "id", le saca su foto y la cierra
	var ventana_de := func(id: String) -> void:
		var v: Tutorial = null
		for _i in 40:
			for h in get_children():
				if h is Tutorial and not h.is_queued_for_deletion():
					v = h
			if v:
				break
			await get_tree().create_timer(0.1, true, false, true).timeout
		await get_tree().create_timer(0.9, true, false, true).timeout
		print("Guía · ventana «%s» (esperado: %s) · juego parado %s (esperado: true)" % [v.id if v else "ninguna", id, get_tree().paused])
		Captura.foto("captura-guiado-ventana-%s.png" % id)
		if v:
			v.cerrar()
		await get_tree().create_timer(0.3).timeout
	await get_tree().create_timer(0.5).timeout
	print("Guía · activa (no es la primera partida, pero se pidió repetirla): %s · pedida aún: %s (esperado: true, false)" % [
		guia.activa, Guardado.cargar().guia_otra_vez])
	# al empezar, la ventana «Cómo se juega» sin la línea de atacar (17 nov: antes, «Moverse y esquivar»; en la partida de
	# prueba no sale sola: se abre aquí)
	ver_tutorial("jugar")
	await get_tree().create_timer(0.9, true, false, true).timeout
	var primera: Tutorial = null
	for h in get_children():
		if h is Tutorial:
			primera = h
	print("Guía · ventana al empezar «%s», sin atacar %s · «Atacar» aún no visto %s (esperado: jugar, true, true)" % [
		primera.id if primera else "ninguna", primera.sin_atacar if primera else false, not Tutoriales.visto("atacar")])
	Captura.foto("captura-guiado-ventana-%s.png" % Idioma.actual)
	for h in get_children():
		if h is Tutorial:
			h.cerrar()
	johnny.position += Vector2(120, 0)
	await get_tree().create_timer(1.8).timeout
	print("Guía · tras la ventana, sin zombis: paso «%s» · otra ventana %d · juego parado %s (esperado: «», 0, false)" % [
		guia.paso, ventanas.call(), get_tree().paused])
	# la flecha hacia la puerta del pasillo: mientras quede algún «!» en la sala (la taquilla, el ordenador...), no;
	# mirados todos, sí
	var marcas: int = mapa.marcas_sala.filter(func(m): return m.activa).size()
	var con_marcas: bool = guia.flecha.visible
	for m in mapa.marcas_sala:
		m.condicion = func() -> bool: return false   # (como si ya se hubiera mirado)
		m.refrescar()
	await get_tree().create_timer(0.3).timeout
	print("Guía · flecha en la sala de mantenimiento: con %d «!» %s · sin ellos %s (esperado: >0, false, true)" % [
		marcas, con_marcas, guia.flecha.visible])
	Captura.foto("captura-guiado-flecha.png")
	# el pasillo: la ventana «Limpia los apartamentos» y la flecha hacia el apartamento fácil
	await montar(0, planta.sitios[aqui].salidas[0].vuelta)
	# (16 nov: en su ventana, como en las demás partidas, que la guía ya no tapa; antes, un aviso de abajo. La pide
	# partida.gd al cruzar la puerta del pasillo: montar a secas, como aquí, no)
	tutorial("apartamentos")
	await ventana_de.call("apartamentos")
	var facil: Dictionary = planta.sitios[guia.facil]
	var puerta_facil := -1
	for i in planta.sitios[0].salidas.size():
		if planta.sitios[0].salidas[i].get("a", -1) == guia.facil:
			puerta_facil = i
	print("Guía · en el pasillo la flecha lleva al fácil: %s · visto «apartamentos»: %s (esperado: true, true)" % [
		guia.destino() == mapa.puertas[puerta_facil], Tutoriales.visto("apartamentos")])
	Captura.foto("captura-guiado-pasillo.png")
	print("Guía · el fácil: %d zombis, con la llave %s, armarito %s (esperado: ≤%d, false, vendas)" % [facil.zombis.size(),
		facil.zombis.any(func(z): return z.get("llave", false)),
		facil.armaritos[0].dentro if not facil.get("armaritos", []).is_empty() else "sin baño", Guia.FACIL])
	# el apartamento fácil: al cerrarse la puerta (la primera pelea), la ventana «Atacar»; con el primer lanzable encima,
	# la de los lanzables (15 nov: ya no sale en la primera pelea, y Johnny no empieza con ninguno); luego los zombis,
	# despiertos y quietos, a la vista
	await montar(guia.facil, 0)
	await ventana_de.call("atacar")
	lanzables.sumar("molotov")
	await ventana_de.call("lanzables")
	var zombis := get_tree().get_nodes_in_group("zombis")
	# hacia el centro de la habitación (Johnny entra por la puerta, que puede estar arriba o abajo): si quedaran fuera,
	# el mapa los metería dentro, más cerca (y saldrían de la foto)
	var hacia: Vector2 = (Vector2(planta.sitios[aqui].ancho, planta.sitios[aqui].alto) / 2.0 - johnny.position).normalized()
	var lado := hacia.orthogonal()
	for i in zombis.size():
		zombis[i].dormido = false
		zombis[i].set_physics_process(false)
		zombis[i].position = johnny.position + hacia * 330.0 + lado * (-200.0 + 200.0 * i)
	johnny.set_physics_process(false)   # (quieto: que no los mate ni gaste las balas él solo en el modo asistido)
	# con la fregona en la mano y la pistola guardada: «Cambiar de arma» (no salió en la tienda) y luego late la casilla
	# de las armas, hasta cambiar
	await ventana_de.call("cambiar_arma")
	await get_tree().create_timer(0.6).timeout
	print("Guía · tras «Cambiar de arma», late «%s» (esperado: armas) · letrero encima de Johnny: ninguno" % latido.call())
	Captura.foto("captura-guiado-latido-armas.png")
	johnny.cambiar_mano()
	await get_tree().create_timer(0.4).timeout
	print("Guía · al sacar la pistola, late «%s» (esperado: «»)" % latido.call())
	# con medio cargador: «Munición y recarga» y luego late la casilla de las balas, hasta recargar
	johnny.balas = 2
	await ventana_de.call("municion")
	await get_tree().create_timer(0.6).timeout
	print("Guía · tras «Munición y recarga», late «%s» (esperado: balas)" % latido.call())
	Captura.foto("captura-guiado-latido-balas.png")
	johnny.empezar_recarga()
	await get_tree().create_timer(0.4).timeout
	print("Guía · al recargar, late «%s» (esperado: «»)" % latido.call())
	await get_tree().create_timer(1.3).timeout
	# herido y con vendas: sin pista de curarse (sale la ventana de las vendas al cogerlas); con tres zombis cerca, sin
	# pista de lanzar
	johnny.vida = johnny.stats.vida_max - 30
	mochila.append("vendas")
	await ventana_de.call("curas")
	await ventana_de.call("inventario")   # (detrás, la del inventario: con lo primero que entra en la mochila, 16 nov)
	for i in zombis.size():
		zombis[i].position = johnny.position + hacia * 150.0 + lado * (-120.0 + 120.0 * i)
	await get_tree().create_timer(1.5).timeout
	print("Guía · herido, con vendas y zombis cerca: paso «%s» · ventanas abiertas %d (esperado: «», 0)" % [guia.paso, ventanas.call()])
	print("Guía · vistos jugar %s, atacar %s, cambiar_arma %s, municion %s, curas %s, lanzables %s (esperado: true ×6)" % [
		Tutoriales.visto("jugar"), Tutoriales.visto("atacar"), Tutoriales.visto("cambiar_arma"), Tutoriales.visto("municion"),
		Tutoriales.visto("curas"), Tutoriales.visto("lanzables")])
	# el zombi de la llave, en otro apartamento: su llavecita y el aviso al despertar
	for z in zombis:
		z.queue_free()
	johnny.set_physics_process(true)
	var con_llave := -1
	for i in planta.sitios.size():
		if planta.sitios[i].tipo == "apartamento" and planta.sitios[i].zombis.any(func(z): return z.get("llave", false)):
			con_llave = i
	await montar(con_llave, 0)
	await get_tree().create_timer(0.3).timeout
	for z in get_tree().get_nodes_in_group("zombis"):
		if z.has_meta("llave"):
			z.dormido = false
			z.set_physics_process(false)
			z.position = johnny.position + Vector2(0, -170)
			print("Guía · el zombi de la llave lleva su llavecita: %s (esperado: true)" % (z.get_node_or_null("MarcaLlave") != null))
			z.morir()
			await get_tree().process_frame
			await get_tree().process_frame
			print("Guía · al caer el zombi, la llavecita se va: %s (esperado: true)" % (z.get_node_or_null("MarcaLlave") == null))
	await get_tree().create_timer(0.6).timeout
	Captura.foto("captura-guiado-llave.png")
	# con la llave y la página cogidas, la tele de las noticias encendida: la flecha lleva antes a la tele; vista, al jefe
	var con_tele := -1
	for i in planta.sitios.size():
		if planta.sitios[i].has("tele"):
			con_tele = i
	if con_tele < 0:
		print("Guía · tele: esta planta no tiene tele (no se puede probar)")
	else:
		planta.tiene_llave = true
		planta.sitios[con_tele].limpio = true
		planta.sitios[con_tele].tele.estado = "encendida"
		await montar(0, 0, false)
		var puerta_de := func(a: int) -> Node2D:
			for i in planta.sitios[0].salidas.size():
				if planta.sitios[0].salidas[i].get("a", -1) == a:
					return mapa.puertas[i]
			return null
		var al_jefe: Node2D = null
		for i in planta.sitios[0].salidas.size():
			if planta.sitios[0].salidas[i].get("cerrojo", "") == "llave":
				al_jefe = mapa.puertas[i]
		print("Guía · con la llave y la tele encendida, la flecha va a la tele: %s (esperado: true)" % (guia.destino() == puerta_de.call(con_tele)))
		johnny.position = mapa.puertas[0].llegada()
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.6).timeout
		Captura.foto("captura-guiado-tele.png")
		planta.sitios[con_tele].tele.estado = "vista"
		print("Guía · vista la tele, la flecha va al jefe: %s (esperado: true)" % (guia.destino() == al_jefe and al_jefe != null))
	# al subir a la planta siguiente, se apaga
	nueva_planta(2)
	print("Guía · en la 1ª planta: activa %s (esperado: false)" % guia.activa)
	Tutoriales.olvidar()
	print("Guía · tras «Que vuelvan a salir todos»: pedida %s (esperado: true)" % Guardado.cargar().guia_otra_vez)
	get_tree().quit()


# --guiado --sin-hacer: un jugador que no hace lo que le pide la guía: la casilla que late se cansa a los DURA segundos;
# «Jefes» ya no lo tapa la guía (sale su ventana) y, en la partida siguiente (ya sin guía), lo ya enseñado no se repite y
# lo que nunca salió, sí
func probar_guia_sin_hacer() -> void:
	johnny.invencible = true
	var ventanas := func() -> int:
		return get_children().filter(func(h): return h is Tutorial and not h.is_queued_for_deletion()).size()
	var cerrar := func() -> void:
		for h in get_children():
			if h is Tutorial:
				h.cerrar()
		await get_tree().create_timer(0.3).timeout
	Tutoriales.apuntar("jugar")   # (como si ya hubiera salido «Cómo se juega», al empezar)
	tutorial("jefes")
	await get_tree().create_timer(0.5).timeout
	print("Guía sin hacer · con la guía, la ventana «Jefes»: %d (esperado: 1)" % ventanas.call())
	await cerrar.call()
	# «Munición y recarga» y, sin recargar, la casilla de las balas late hasta cansarse
	guia.mostrar("recargar")
	await get_tree().create_timer(0.5).timeout
	await cerrar.call()
	var latia: String = get_node("Pantalla/HUD").latido
	guia.desde = Guia.DURA - 0.1
	await get_tree().create_timer(0.4).timeout
	print("Guía sin hacer · sin recargar, latía «%s» y a los %d s «%s» (esperado: balas, «»)" % [latia, Guia.DURA,
		get_node("Pantalla/HUD").latido])
	print("Guía sin hacer · vistos jugar %s, jefes %s, municion %s · sin salir aún: lanzables %s (esperado: true, true, true, false)" % [
		Tutoriales.visto("jugar"), Tutoriales.visto("jefes"), Tutoriales.visto("municion"), Tutoriales.visto("lanzables")])
	# la partida siguiente, ya sin guía (lleva la pistola: sin guía saldría «Cambiar de arma», que aquí no se mira; M97)
	Tutoriales.apuntar("cambiar_arma")
	guia.apagar()
	tutorial("jugar")
	tutorial("jefes")
	tutorial("municion")
	await get_tree().create_timer(0.5).timeout
	print("Guía sin hacer · ventanas de lo ya enseñado: %d %s (esperado: 0)" % [ventanas.call(),
		get_children().filter(func(h): return h is Tutorial and not h.is_queued_for_deletion()).map(func(h): return h.id)])
	tutorial("lanzables")
	await get_tree().create_timer(0.5).timeout
	print("Guía sin hacer · ventanas de lo que nunca salió: %d (esperado: 1)" % ventanas.call())
	get_tree().quit()


# --pantalla: la pantalla completa del ordenador (pantalla.gd): F11 y Alt+Intro la ponen y la quitan, el ajuste se guarda
# y F9 (la sala de pruebas) sigue yendo aparte
# La imagen llena la ventana (Pantalla): la escala de cada tamaño de pantalla, que no quedan bordes y que al cambiar de
# tamaño la ventana se ajustan la escala y la cámara
func probar_escala() -> void:
	for caso: Array in [[1920, 1080, 1.5], [1920, 991, 1.5], [1280, 720, 1.125], [1280, 800, 1.25], [1366, 768, 1.2], [1920, 1200, 1.5], [1024, 700, 1.0],
			[2560, 1440, 2.0], [3840, 2160, 3.0], [2560, 1080, 1.5], [1920, 914, 1.428], [1600, 900, 1.406], [800, 500, 0.781]]:
		var escala := Pantalla.escala_para(Vector2(caso[0], caso[1]))
		print("Escala · %d×%d → ×%.3f, se ve %d×%d (esperado: ×%.3f)" % [caso[0], caso[1], escala, caso[0] / escala,
			caso[1] / escala, caso[2]])
	var ventana := get_window()
	var camara: Camera2D = johnny.get_node("Camara")
	get_viewport().size_changed.connect(Pantalla.ajustar_escala)
	var ver := func(cuando: String) -> void:
		await get_tree().create_timer(0.6).timeout
		var se_ve := get_viewport_rect().size
		print("Escala · %s: ventana %s, ×%.3f, se ve %s, pintado %s (ha de ser la ventana), cámara %d a %d" % [cuando, ventana.size,
			ventana.content_scale_factor, se_ve, ventana.get_texture().get_image().get_size(), camara.limit_left, camara.limit_right])
	await get_tree().create_timer(0.5).timeout
	Pantalla.ajustar_escala()
	await ver.call("al empezar")
	Captura.foto("captura-escala.png")
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1500, 960))
	await ver.call("a 1500×960")
	DisplayServer.window_set_size(Vector2i(1200, 860))
	await ver.call("a 1200×860")
	Captura.foto("captura-escala-justa.png")
	Tactil.activo = true
	Tactil.preparar()
	print("Escala · móvil: base %s, ×%.3f, sin redondear %s (esperado: (960, 640), ×1.000, true)" % [ventana.content_scale_size,
		ventana.content_scale_factor, ventana.content_scale_stretch == Window.CONTENT_SCALE_STRETCH_FRACTIONAL])
	Tactil.activo = false
	get_tree().quit()


func probar_pantalla() -> void:
	var pulsar := func(tecla: Key, alt := false) -> void:
		for pulsada in [true, false]:
			var evento := InputEventKey.new()
			evento.keycode = tecla
			evento.physical_keycode = tecla
			evento.alt_pressed = alt
			evento.pressed = pulsada
			Input.parse_input_event(evento)
		await get_tree().create_timer(0.6).timeout
	var estado := func() -> String:
		return "completa" if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else "ventana"
	await get_tree().create_timer(0.5).timeout
	Guardado.cambiar(func(g): g.ajustes.pantalla_completa = false)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	await get_tree().create_timer(0.3).timeout
	print("Pantalla · al empezar: %s (esperado: ventana)" % estado.call())
	await pulsar.call(KEY_F11)
	print("Pantalla · tras F11: %s · guardado %s (esperado: completa, true)" % [estado.call(), Guardado.ajuste("pantalla_completa")])
	await pulsar.call(KEY_ENTER, true)
	print("Pantalla · tras Alt+Intro: %s · guardado %s (esperado: ventana, false)" % [estado.call(), Guardado.ajuste("pantalla_completa")])
	await pulsar.call(KEY_ENTER)
	print("Pantalla · Intro sin Alt: %s (esperado: ventana)" % estado.call())
	await pulsar.call(KEY_F11)
	await pulsar.call(KEY_F11)
	print("Pantalla · F11 dos veces: %s (esperado: ventana)" % estado.call())
	await pulsar.call(KEY_F11)
	await pulsar.call(KEY_ESCAPE)
	print("Pantalla · Esc con la pantalla completa: %s, menú «%s» (esperado: completa, pausa)" % [estado.call(), menus.abierto])
	await pulsar.call(KEY_ESCAPE)
	print("Pantalla · otro Esc: %s, menú «%s» (esperado: completa y ninguno)" % [estado.call(), menus.abierto])
	await pulsar.call(KEY_F11)
	get_tree().quit()


# --rendimiento: cuánto tarda cada fotograma durante el latigazo del Glotón (normal y enfadado, con 3 y 6 lenguas), contra
# el fotograma de siempre. Se corre también en la web (en "args" de GODOT_CONFIG del index.html; ver docs/WEB.md):
# imprime el peor fotograma y la media en milisegundos. Vale 16 ms a 60 fps; con más de 50 ms, el juego se nota parado
func probar_rendimiento() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	johnny.modo = "quieto"
	johnny.invencible = true
	var gloton: Node2D = meter_zombi("gloton", sala.diana.global_position + Vector2(200, -60))
	johnny.global_position = sala.diana.global_position + Vector2(200, 160)
	gloton.global_position = johnny.global_position + Vector2(-150, -160)
	gloton.velocity = Vector2.ZERO
	gloton.marcha = Vector2.ZERO
	gloton.espera_latigazo = 99.0
	gloton.espera_aspirar = 99.0
	await get_tree().create_timer(1.0).timeout
	# lo que mide cada fotograma, hasta que "acaba" devuelve cierto
	var medir := func(nombre: String, acaba: Callable) -> void:
		var tiempos: Array[float] = []
		var antes := Time.get_ticks_usec()
		var lento := 1.0
		while not acaba.call():
			await get_tree().process_frame
			var ahora := Time.get_ticks_usec()
			tiempos.append((ahora - antes) / 1000.0)
			antes = ahora
			lento = minf(lento, Engine.time_scale)
		var peor := 0.0
		var suma := 0.0
		for ms in tiempos:
			peor = maxf(peor, ms)
			suma += ms
		print("Rendimiento · %s: %d fotogramas · media %.1f ms · peor %.1f ms · velocidad mínima del juego %.2f · página %s" % [
			nombre, tiempos.size(), suma / maxf(1.0, tiempos.size()), peor, lento, Lentos.visibilidad()])
	var hasta := Time.get_ticks_msec() + 2000
	await medir.call("de siempre (2 s)", func(): return Time.get_ticks_msec() >= hasta)
	for fase in [1, 2, 2]:
		gloton.fase = fase
		gloton.espera_latigazo = 99.0
		var angulo: float = (johnny.global_position - gloton.global_position).angle()
		gloton.mirada = Vector2.from_angle(angulo)
		gloton.cambiar("aviso_latigazo", {"angulo": angulo})
		var como := "%d lenguas" % (3 if fase == 1 else 6)
		await medir.call("aviso del latigazo (%s)" % como, func(): return gloton.estado != "aviso_latigazo")
		await medir.call("latigazo (%s)" % como, func(): return gloton.estado != "latigazo")
		await get_tree().create_timer(0.5).timeout
	get_tree().quit()


# --dibujos: lo que cuesta cada tipo de dibujo (pruebas/dibujos.gd) con distintas cantidades por fotograma: imprime la
# media y el peor fotograma en milisegundos, las llamadas y los triángulos, y si la página estaba a la vista (en la web).
# Se corre en la web (docs/WEB.md): ahí 200 círculos tardan un segundo y 12 800 rectángulos, 17 ms
func probar_dibujos() -> void:
	await get_tree().create_timer(1.0).timeout
	var lienzo := preload("res://scripts/pruebas/dibujos.gd").new()
	$Pantalla.add_child(lienzo)
	for tipo in ["rect", "circulo", "abanico", "anillo"]:
		var fila := []
		for n in ([100, 128, 200, 400] if tipo == "circulo" else [800, 3200, 12800] if tipo == "rect" else [200, 400, 800]):
			lienzo.tipo = tipo
			lienzo.n = n
			await get_tree().process_frame
			await get_tree().process_frame
			var tiempos: Array[float] = []
			var antes := Time.get_ticks_usec()
			var hasta := Time.get_ticks_msec() + 1200
			while Time.get_ticks_msec() < hasta:
				await get_tree().process_frame
				var ahora := Time.get_ticks_usec()
				tiempos.append((ahora - antes) / 1000.0)
				antes = ahora
			var suma := 0.0
			var peor := 0.0
			for ms in tiempos:
				suma += ms
				peor = maxf(peor, ms)
			fila.append("%d: %.1f ms (peor %.0f; %d llamadas, %d triángulos)" % [n, suma / maxf(1.0, tiempos.size()), peor,
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
		print("Dibujos · %s · %s · página %s" % [tipo, " · ".join(fila), Lentos.visibilidad()])
	lienzo.queue_free()
	get_tree().quit()


# --formas: las formas de formas.gd contra las de CanvasItem: pinta las mismas con cada una, saca las dos fotos
# (captura-formas-antes.png y captura-formas-ahora.png) y cuenta los píxeles que cambian (más de 40 de 255 en algún canal)
func probar_formas() -> void:
	await get_tree().create_timer(0.5).timeout
	var lienzo := preload("res://scripts/pruebas/dibujos.gd").new()
	lienzo.tipo = "comparar"
	lienzo.position = Vector2(100, 100)
	$Pantalla.add_child(lienzo)
	var fotos := []
	for nuevo in [false, true]:
		lienzo.nuevo = nuevo
		lienzo.queue_redraw()
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var imagen := get_viewport().get_texture().get_image().get_region(Rect2i(100, 100, 640, 400))
		imagen.save_png("res://capturas/captura-formas-%s.png" % ("ahora" if nuevo else "antes"))
		fotos.append(imagen)
	var distintos := 0
	for y in 400:
		for x in 640:
			var a: Color = fotos[0].get_pixel(x, y)
			var b: Color = fotos[1].get_pixel(x, y)
			if maxf(maxf(absf(a.r - b.r), absf(a.g - b.g)), absf(a.b - b.b)) > 40.0 / 255.0:
				distintos += 1
	print("Formas · píxeles distintos: %d de %d (%.2f %%)" % [distintos, 640 * 400, distintos * 100.0 / (640 * 400)])
	get_tree().quit()


# Con "--captura --mando": A confirma y B vuelve en los menús (project.godot pone el A en ui_accept y el B en ui_cancel;
# Godot, de serie, no). Con botones del mando de verdad (pruebas/prueba_mando.gd): la pausa, Opciones (y poner B a una casilla
# sin que cierre nada), un tutorial (que con prisa no se cierra), el inventario, la taquilla, el ordenador, una página del
# dosier, el panel de pruebas y, al final, el cartel del final. Que A siga esquivando y que B sin ningún menú no haga nada.
# El menú principal lo prueba menu_principal.gd antes de llegar aquí. Lo que comprueba lo escribe en la terminal
# El stick derecho del mando solo apunta; RT ataca. Con eventos de verdad (acciones), sin mando físico
func probar_apuntar_mando() -> void:
	var jug = johnny
	var mando_antes := Controles.con_mando
	var ayuda_antes: bool = Guardado.ajuste("disparo_asistido")
	Controles.con_mando = true
	Guardado.cambiar(func(g): g.ajustes.disparo_asistido = false)   # (la partida de prueba lleva el disparo asistido puesto)
	await get_tree().create_timer(0.2).timeout
	jug.con_raton = false
	var esperar := func() -> void:
		for i in 8:
			await get_tree().physics_frame
	jug.espera = 0.0
	Input.action_press("apuntar_derecha", 1.0)
	await esperar.call()
	jug.apuntar_libre()
	print("Mando · solo el stick derecho: mira %s, ha atacado %s (esperado: e, false)" % [jug.direccion, jug.espera > 0.0])
	Input.action_press("atacar")
	await esperar.call()
	print("Mando · stick + RT: ha atacado %s (esperado: true)" % [jug.espera > 0.0])
	Input.action_release("apuntar_derecha")
	Input.action_release("atacar")
	await get_tree().create_timer(1.5).timeout
	jug.espera = 0.0
	Input.action_press("atacar")
	await esperar.call()
	print("Mando · RT con el stick suelto: ha atacado %s, mira %s (esperado: true, e)" % [jug.espera > 0.0, jug.direccion])
	Input.action_release("atacar")
	await get_tree().create_timer(1.5).timeout
	# delante de una puerta o un mueble (zona_usar.gd): con el mando RT ataca y B abre; con el teclado, E abre y J solo ataca
	var padre := Node2D.new()
	var dibujo := Sprite2D.new()
	dibujo.texture = load("res://assets/sprites/felpudo.png")
	padre.add_child(dibujo)
	var zona: Area2D = load("res://scripts/mapa/zona_usar.gd").new()
	padre.add_child(zona)
	add_child(padre)
	zona.montar(40)
	zona.johnny = jug
	jug.ante_mueble = zona
	var abierto := [0]
	zona.usar.connect(func(): abierto[0] += 1)
	Controles.con_mando = true
	jug.espera = 0.0
	Input.action_press("apuntar_derecha", 1.0)
	Input.action_press("atacar")
	await esperar.call()
	print("Mando · RT delante de una puerta: ha atacado %s, se ha abierto %d veces (esperado: true, 0)" % [jug.espera > 0.0, abierto[0]])
	Input.action_release("atacar")
	await get_tree().create_timer(1.0).timeout
	var b_abajo := PruebaMando.boton(JOY_BUTTON_B)
	Input.parse_input_event(b_abajo)
	Input.action_press("usar")
	await esperar.call()
	Input.action_release("usar")
	print("Mando · B delante de una puerta: se ha abierto %d veces (esperado: 1)" % abierto[0])
	Input.action_release("apuntar_derecha")
	Controles.con_mando = false
	jug.con_raton = true   # (con el teclado se apunta con el ratón)
	jug.espera = 0.0
	Input.action_press("atacar")
	await esperar.call()
	Input.action_release("atacar")
	jug.con_raton = false
	print("Teclado · J delante de una puerta: se ha abierto %d veces, ha atacado %s (esperado: 1, true)" % [abierto[0], jug.espera > 0.0])
	jug.ante_mueble = null
	padre.queue_free()
	await get_tree().create_timer(1.0).timeout
	Controles.con_mando = true
	# el móvil: su joystick derecho es el único botón de atacar, así que sí ataca
	Tactil.activo = true
	Tactil.con_dedo = true
	jug.espera = 0.0
	Input.action_press("apuntar_abajo", 1.0)
	await esperar.call()
	print("Móvil · joystick derecho: ha atacado %s (esperado: true)" % [jug.espera > 0.0])
	Input.action_release("apuntar_abajo")
	Tactil.activo = false
	Controles.con_mando = mando_antes
	Guardado.cambiar(func(g): g.ajustes.disparo_asistido = ayuda_antes)
	get_tree().quit()


func probar_mando() -> void:
	var pulsar_a := func() -> void: await PruebaMando.pulsar(get_tree(), JOY_BUTTON_A)
	var pulsar_b := func() -> void: await PruebaMando.pulsar(get_tree(), JOY_BUTTON_B)
	var marcado := func() -> String: return PruebaMando.marcado(self)
	var botones := func(accion: String) -> Array:
		return InputMap.action_get_events(accion).filter(func(e): return e is InputEventJoypadButton).map(func(e): return e.button_index)
	var estado := func() -> String: return "«%s», juego parado %s" % [menus.abierto, get_tree().paused]
	var ventana := func() -> Tutorial:
		for h in get_children():
			if h is Tutorial and not h.is_queued_for_deletion():
				return h
		return null
	var cuenta := func(b: Button) -> Array:   # cuántas veces se pulsa ese botón
		var n := [0]
		b.pressed.connect(func(): n[0] += 1)
		return n
	await get_tree().create_timer(1.0).timeout
	# lo que hay en las dos acciones (también tras «Restablecer controles» de Opciones) y que A siga esquivando
	Controles.restablecer()
	print("Mando · botones de ui_accept %s, de ui_cancel %s y de esquivar %s, tras restablecer (esperado: [0], [1], [0, 9])" % [
		botones.call("ui_accept"), botones.call("ui_cancel"), botones.call("esquivar")])
	Input.parse_input_event(PruebaMando.boton(JOY_BUTTON_A))
	await get_tree().process_frame
	await get_tree().process_frame
	var esquiva := Input.is_action_pressed("esquivar")
	Input.parse_input_event(PruebaMando.boton(JOY_BUTTON_A, false))
	await get_tree().process_frame
	await pulsar_b.call()
	print("Mando · jugando, A esquiva %s · B sin ningún menú no abre nada: %s (esperado: true, «», false)" % [esquiva, estado.call()])
	# la pausa: B sigue jugando; A en «Continuar» también
	pausar()
	await get_tree().create_timer(0.3).timeout
	print("Mando · pausa abierta: %s · marcado «%s» (esperado: «pausa», true · Continuar)" % [estado.call(), marcado.call()])
	Captura.foto("captura-mando-pausa.png")
	await pulsar_b.call()
	print("Mando · pausa, B: %s (esperado: «», false)" % estado.call())
	pausar()
	await get_tree().create_timer(0.3).timeout
	await pulsar_a.call()
	print("Mando · pausa, A en «Continuar»: %s (esperado: «», false)" % estado.call())
	# Opciones desde la pausa: A la abre; en Controles, A elige una casilla del mando y B se queda de botón nuevo (no cierra
	# nada); B la cierra y B sigue jugando
	pausar()
	await get_tree().create_timer(0.3).timeout
	PruebaMando.buscar(menus.fondo, Idioma.t("Opciones")).grab_focus()
	await pulsar_a.call()
	var o: Opciones = null
	for h in menus.get_children():
		if h is Opciones:
			o = h
	print("Mando · pausa, A en «Opciones»: %s · abierta %s (esperado: «opciones», true, true)" % [estado.call(), o != null])
	o.ver("controles")
	await get_tree().create_timer(0.3).timeout
	var casilla: Button = o.casillas.filter(func(c): return c[1] == "recargar" and c[2])[0][0]
	casilla.grab_focus()
	await pulsar_a.call()
	await get_tree().create_timer(0.3).timeout
	var esperaba: bool = o.esperando == casilla
	await pulsar_b.call()
	print("Mando · Opciones, A en la casilla de Recargar del mando: esperaba un botón %s · B lo pone: recargar %s, esperando %s, Opciones abierta %s (esperado: true, [1], false, true)" % [
		esperaba, botones.call("recargar"), o.esperando != null, is_instance_valid(o) and not o.is_queued_for_deletion()])
	Captura.foto("captura-mando-opciones.png")
	await pulsar_b.call()
	print("Mando · Opciones, B: %s (esperado: «pausa», true)" % estado.call())
	Controles.restablecer()
	await pulsar_b.call()
	print("Mando · pausa, B otra vez: %s (esperado: «», false)" % estado.call())
	# un tutorial: A en «Entendido» o B lo cierran; con prisa (el botón no hace caso las primeras décimas) no se cierra
	ver_tutorial("jugar")   # (la ficha directa, sin la cola: así no se cuela ningún otro tutorial)
	await get_tree().create_timer(0.2).timeout
	await pulsar_a.call()
	await pulsar_b.call()
	print("Mando · tutorial, A y B con prisa: sigue abierto %s (esperado: true)" % (ventana.call() != null))
	await get_tree().create_timer(0.8).timeout
	print("Mando · tutorial abierto %s · marcado «%s» (esperado: true · Entendido)" % [ventana.call() != null, marcado.call()])
	await pulsar_a.call()
	await get_tree().create_timer(0.3).timeout
	print("Mando · tutorial, A en «Entendido»: abierto %s · juego parado %s (esperado: false, false)" % [ventana.call() != null, get_tree().paused])
	ver_tutorial("lanzables")
	await get_tree().create_timer(1.0).timeout
	await pulsar_b.call()
	await get_tree().create_timer(0.3).timeout
	print("Mando · tutorial, B: abierto %s · juego parado %s (esperado: false, false)" % [ventana.call() != null, get_tree().paused])
	# el inventario: la cruceta baja a otra casilla, A salta al botón de la ficha y B cierra
	abrir_cosas("inventario")
	await get_tree().create_timer(0.4).timeout
	await PruebaMando.pulsar(get_tree(), JOY_BUTTON_DPAD_DOWN)
	var antes: String = marcado.call()
	await pulsar_a.call()
	print("Mando · inventario, cruceta abajo: marca «%s» · A: ahora marca «%s» (esperado: una casilla, el botón principal de la ficha)" % [antes, marcado.call()])
	Captura.foto("captura-mando-inventario.png")
	await pulsar_b.call()
	print("Mando · inventario, B: abierto «%s» · juego parado %s (esperado: «», false)" % [inventario.abierto, get_tree().paused])
	# la taquilla: A pulsa la carta marcada; B cierra
	abrir_taquilla()
	await get_tree().create_timer(0.4).timeout
	var carta := get_viewport().gui_get_focus_owner() as Button
	var veces: Array = cuenta.call(carta)
	await pulsar_a.call()
	print("Mando · taquilla abierta %s · A en la carta marcada: %d pulsación (esperado: true, 1)" % [taquilla.fondo != null, veces[0]])
	await pulsar_b.call()
	print("Mando · taquilla, B: abierta %s · juego parado %s (esperado: false, false)" % [taquilla.fondo != null, get_tree().paused])
	# el ordenador: A abre el programa marcado; B vuelve al escritorio y B apaga
	abrir_ordenador()
	await get_tree().create_timer(0.6).timeout
	var icono := get_viewport().gui_get_focus_owner() as Button
	print("Mando · ordenador encendido %s · marcado «%s»" % [ordenador.fondo != null, marcado.call()])
	await pulsar_a.call()
	var programa: String = ordenador.abierta
	await pulsar_b.call()
	print("Mando · ordenador, A en el icono: programa «%s» · B: vuelve al escritorio %s (esperado: un programa, true)" % [programa, ordenador.abierta == ""])
	await pulsar_b.call()
	print("Mando · ordenador, B en el escritorio: encendido %s · juego parado %s (esperado: false, false)" % [ordenador.fondo != null, get_tree().paused])
	# una página del dosier: A en «Seguir» o B la cierran
	var pagina: Dictionary = Historia.dosier(edificio).paginas[0]
	leer_pagina(pagina)
	await get_tree().create_timer(0.4).timeout
	print("Mando · página abierta: %s · marcado «%s» (esperado: «pagina», true · Seguir)" % [estado.call(), marcado.call()])
	await pulsar_a.call()
	print("Mando · página, A en «Seguir»: %s (esperado: «», false)" % estado.call())
	leer_pagina(pagina)
	await get_tree().create_timer(0.4).timeout
	await pulsar_b.call()
	print("Mando · página, B: %s (esperado: «», false)" % estado.call())
	# el panel de pruebas: B lo cierra
	var espera := 0   # (si Johnny está cruzando una puerta, el panel no se abre: se espera a que acabe)
	while cambiando and espera < 300:
		await get_tree().process_frame
		espera += 1
	dev.abrir_panel()
	await get_tree().create_timer(0.3).timeout
	var abierto := dev.panel.abierto()
	await pulsar_b.call()
	print("Mando · panel de pruebas abierto %s · B: abierto %s · juego parado %s (esperado: true, false, false)" % [abierto, dev.panel.abierto(), get_tree().paused])
	# el cartel del final: con prisa (medio segundo) no hace caso; luego A pulsa el botón marcado
	al_empezar = {}
	johnny.golpe_de = ""
	terminar(false)
	var tope := 0
	while menus.abierto != "fin" and tope < 120:
		await get_tree().process_frame
		tope += 1
	for c in menus.reintentar.get_connections():   # (que no vuelva a cargar el edificio: la prueba se repetiría)
		menus.reintentar.disconnect(c.callable)
	var otra_vez := [0]   # (las veces que el botón marcado, «Jugar otra vez», hace caso)
	menus.reintentar.connect(func(): otra_vez[0] += 1)
	await get_tree().create_timer(0.05).timeout
	var rapido := PruebaMando.marcado(self)
	await pulsar_a.call()
	var con_prisa: int = otra_vez[0]
	await get_tree().create_timer(0.6).timeout
	Captura.foto("captura-mando-final.png")
	await pulsar_a.call()
	print("Mando · cartel del final: marcado «%s» · A con prisa: %d veces · A pasado medio segundo: %d (esperado: Jugar otra vez, 0, 1)" % [rapido, con_prisa, otra_vez[0]])
	get_tree().quit()


# Ratón en el móvil (Android con ratón y teclado): con la pantalla táctil, al mover el ratón se esconden los botones y
# se apunta con él (y sigue apuntando con el ratón quieto: antes se olvidaba en cada fotograma y el clic no atacaba);
# al tocar la pantalla vuelven los botones. El ratón que el navegador manda justo después de un toque no cuenta.
# Fotos: captura-raton-movil-{dedo,raton}.png
func probar_raton_movil() -> void:
	await get_tree().create_timer(0.5).timeout
	var tactil: Tactil = null
	for hijo in get_children():
		if hijo is Tactil:
			tactil = hijo
	Tactil.activo = true
	Tactil.con_dedo = true
	johnny.modo = "libre"
	var tocar := func(donde: Vector2) -> void:
		for pulsado in [true, false]:
			var t := InputEventScreenTouch.new()
			t.position = donde
			t.pressed = pulsado
			Input.parse_input_event(t)
	var mover := func() -> void:
		var m := InputEventMouseMotion.new()
		m.position = Vector2(700, 300)
		m.relative = Vector2(5, 0)
		Input.parse_input_event(m)
	await get_tree().process_frame
	await get_tree().process_frame
	var al_empezar := tactil.visible
	Captura.foto("captura-raton-movil-dedo.png")
	tocar.call(Vector2(800, 200))
	await get_tree().process_frame
	mover.call()   # justo tras el toque: es del navegador, no cuenta
	await get_tree().process_frame
	var tras_toque := tactil.visible
	await get_tree().create_timer(0.6).timeout
	mover.call()
	for i in 10:   # unos fotogramas con el ratón quieto
		await get_tree().process_frame
	var con_raton := [tactil.visible, johnny.con_raton]
	Captura.foto("captura-raton-movil-raton.png")
	tocar.call(Vector2(800, 200))
	await get_tree().process_frame
	await get_tree().process_frame
	print("Ratón en el móvil · botones al empezar %s, tras un toque y su ratón %s · con ratón: botones %s, apunta con él %s · tras tocar: botones %s, apunta con él %s (esperado: true, true · false, true · true, false)" % [
		al_empezar, tras_toque, con_raton[0], con_raton[1], tactil.visible, johnny.con_raton])
	Tactil.activo = false
	Tactil.con_dedo = true
	get_tree().quit()


# Con "--captura --raton": el ratón en la partida (ui/raton.gd), en la sala de mantenimiento. Jugando en el modo asistido,
# escondido (salvo apuntando un lanzable con el ratón: la mirilla); en el libre, la mirilla; con la pausa abierta, la flecha, y al cerrarla vuelve. Lo que comprueba, en la
# terminal. Como el ratón no sale en las fotos, la mirilla se pinta encima de una (captura-raton-mirilla.png, a la escala de
# la prueba y en el centro de la pantalla) y sola, en grande (captura-raton-mirilla-grande.png). Se cierra
func probar_raton() -> void:
	await get_tree().create_timer(1.0).timeout
	var estado := func() -> String:
		var modos := {Input.MOUSE_MODE_HIDDEN: "escondido", Input.MOUSE_MODE_VISIBLE: "visible"}
		return "%s, %s" % [raton.puesto, modos.get(Input.mouse_mode, "otro")]
	johnny.modo = "asistido"
	await get_tree().process_frame
	print("Ratón: asistido %s (esperado: oculto, escondido)" % estado.call())
	lanzables.apuntando = true
	johnny.con_raton = true
	await get_tree().process_frame
	print("  asistido, apuntando un lanzable con el ratón %s (esperado: mirilla, visible)" % estado.call())
	lanzables.apuntando = false
	await get_tree().process_frame
	johnny.modo = "libre"
	await get_tree().process_frame
	print("  libre %s (esperado: mirilla, visible)" % estado.call())
	pausar()
	await get_tree().process_frame
	print("  con la pausa %s (esperado: flecha, visible)" % estado.call())
	seguir()
	await get_tree().process_frame
	print("  al cerrarla %s (esperado: mirilla, visible)" % estado.call())
	johnny.modo = "asistido"
	await get_tree().process_frame
	print("  otra vez asistido %s (esperado: oculto, escondido)" % estado.call())
	# las fotos de la mirilla
	var foto := get_viewport().get_texture().get_image()
	foto.convert(Image.FORMAT_RGBA8)
	var px := maxi(1, roundi(2.0 * get_window().content_scale_factor * foto.get_width() / get_viewport().get_visible_rect().size.x))
	var mirilla := Raton.dibujar(px).get_image()
	foto.blend_rect(mirilla, Rect2i(Vector2i.ZERO, mirilla.get_size()), foto.get_size() / 2 - mirilla.get_size() / 2)
	DirAccess.make_dir_recursive_absolute(Captura.CARPETA)
	foto.save_png(Captura.CARPETA + "captura-raton-mirilla.png")
	Raton.dibujar(12).get_image().save_png(Captura.CARPETA + "captura-raton-mirilla-grande.png")
	get_tree().quit()


# Con "--captura --edificio X --muertos-dosier": los muertos que llevan las páginas del dosier de ese edificio (los de
# las plantas, no la del jefe), en fila sobre un fondo liso, por encima de todo (sin penumbra ni paredes). Desde la M86,
# también en el centro comercial son todos científicos de Velaria con su bata. Foto: captura-muertos-dosier.png
func probar_muertos_dosier() -> void:
	await get_tree().create_timer(0.5).timeout
	var muertos: Array = Historia.dosier(edificio).paginas
	var capa := CanvasLayer.new()
	capa.layer = 50
	add_child(capa)
	var fondo := ColorRect.new()
	fondo.color = Color("#5a5d66")
	fondo.position = Vector2(40, 230)
	fondo.size = Vector2(880, 180)
	capa.add_child(fondo)
	for i in muertos.size():
		var cuerpo := CIENTIFICO.new()
		cuerpo.montar(muertos[i], Vector2(130 + i * 170, 320))
		cuerpo.z_index = 0
		capa.add_child(cuerpo)
		print("Muerto del dosier %d: %s · con bata: %s" % [i + 1, muertos[i].cuerpo, not muertos[i].look.has("ropa")])
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-muertos-dosier.png")


# --archivador-logros: el programa Logros del ordenador como un archivador (archivador_logros.gd). El Resumen con tres por
# cobrar (captura-archivador-resumen.png); la página Jefes (captura-archivador-jefes.png) y Edificios, la de más logros,
# que caben todos (captura-archivador-edificios.png); cobrar uno con el teclado (sigue en su página, ya «Hecho»); el
# Resumen sin nada por cobrar («Casi lo tienes», captura-archivador-casi.png); con muchos por cobrar, los que no caben
# (captura-archivador-muchos.png), y con una ayuda puesta, su aviso (captura-archivador-ayudas.png). Deja el guardado
# como estaba
func probar_archivador_logros() -> void:
	set_process(false)
	await get_tree().create_timer(0.3).timeout
	var copia := Guardado.cargar()
	var claves := ["logros", "logros_cuentas", "dolares", "muertos", "ajustes"]
	var poner := func(estados: Dictionary) -> void:
		Guardado.cambiar(func(g):
			for a in Logros.AYUDAS:
				g.ajustes[a] = false
			g.logros = estados
			g.dolares = 60
			g.muertos = 64
			g.logros_cuentas["jefes"] = 9)
	poner.call({"primer_turno": "cobrado", "sube_conserje": "cobrado", "desahucio": "cobrado", "manitas": "cobrado",
		"buen_vecino": "cobrado", "fregona_oro": "cobrado", "por_los_pelos": "cobrado", "sin_rasguno": "conseguido",
		"joya_corona": "conseguido", "caja_fuerte": "conseguido"})
	logros.repasar = false
	logros.con_ayudas = false
	logros.mejor_racha = 18
	logros.fregonazos = 0
	ahorrados = 60   # (lo de poner, que la partida leyó al empezar)
	dolares = 25   # (con dólares de esta partida: el marcador enseña lo que se puede gastar, 60 + 25 = 85, como la tienda)
	abrir_ordenador()
	await get_tree().create_timer(0.4).timeout
	ordenador.abrir("logros")
	await get_tree().create_timer(0.4).timeout
	var archivador: Control = ordenador.ventana.find_child("archivador", true, false)
	print("Archivador · dinero: %d (esperado 85, lo mismo que la tienda de armas y el inventario)" % cartera())
	print("Archivador · al abrir: página %s, filas %s, marcado %s (esperado: resumen, [sin_rasguno, joya_corona, caja_fuerte], b_tema_resumen)" % [
		archivador.pagina, archivador.visibles, get_viewport().gui_get_focus_owner().name])
	Captura.foto("captura-archivador-resumen.png")
	archivador.temas["jefes"].pressed.emit()
	await get_tree().create_timer(0.4).timeout
	archivador = ordenador.ventana.find_child("archivador", true, false)
	print("Archivador · Jefes: filas %s, marcado %s (esperado: los 5 de jefes, b_tema_jefes)" % [archivador.visibles, get_viewport().gui_get_focus_owner().name])
	archivador.botones["sin_rasguno"].grab_focus()
	await get_tree().create_timer(0.2).timeout
	Captura.foto("captura-archivador-jefes.png")
	# cobrar con el teclado: Intro en la fila
	var antes: int = Guardado.cargar().dolares
	await pulsar_evento(accion("ui_accept"))
	await get_tree().create_timer(0.3).timeout
	archivador = ordenador.ventana.find_child("archivador", true, false)
	print("Archivador · Intro en Sin un rasguño: %s, +$%d, página %s, marcado %s (esperado: cobrado, +15, jefes, b_sin_rasguno)" % [
		Logros.estado(Guardado.cargar(), "sin_rasguno"), Guardado.cargar().dolares - antes, archivador.pagina,
		get_viewport().gui_get_focus_owner().name])
	# cobrar con el mando: con la cruceta, del Resumen a la segunda fila, y A (botones del mando de verdad, no la acción)
	archivador.temas["resumen"].pressed.emit()
	await get_tree().create_timer(0.4).timeout
	archivador = ordenador.ventana.find_child("archivador", true, false)
	# el ratón, quieto encima de la primera fila (con el mando, ya no se ilumina: solo lo que marca el mando)
	var raton := InputEventMouseMotion.new()
	raton.position = archivador.get_viewport().get_screen_transform() * archivador.botones["joya_corona"].get_global_rect().get_center()
	raton.relative = Vector2(20, 0)
	Input.parse_input_event(raton)
	await get_tree().process_frame
	var con_raton: bool = archivador.encima(archivador.botones["joya_corona"])
	await PruebaMando.pulsar(get_tree(), JOY_BUTTON_DPAD_RIGHT)   # (de Resumen a la primera fila, Joya de la corona)
	await PruebaMando.pulsar(get_tree(), JOY_BUTTON_DPAD_DOWN)    # (y a la de abajo, Caja fuerte)
	print("Archivador · ratón quieto en Joya de la corona: iluminada con el ratón %s, y al usar el mando %s (esperado: true, false)" % [
		con_raton, archivador.encima(archivador.botones["joya_corona"])])
	antes = Guardado.cargar().dolares
	await PruebaMando.pulsar(get_tree(), JOY_BUTTON_A)
	await get_tree().create_timer(0.3).timeout
	archivador = ordenador.ventana.find_child("archivador", true, false)
	print("Archivador · mando, derecha, abajo y A en el Resumen: Caja fuerte %s, +$%d (esperado: cobrado, +20)" % [
		Logros.estado(Guardado.cargar(), "caja_fuerte"), Guardado.cargar().dolares - antes])
	archivador.temas["edificios"].pressed.emit()
	await get_tree().create_timer(0.4).timeout
	archivador = ordenador.ventana.find_child("archivador", true, false)
	var dentro: bool = archivador.filas.values().all(func(r: Rect2): return r.end.y <= archivador.size.y - 8)
	print("Archivador · Edificios: %d filas, todas dentro: %s (esperado: 9, true)" % [archivador.filas.size(), dentro])
	Captura.foto("captura-archivador-edificios.png")
	# el resto de apartados, una foto de cada uno (captura-archivador-<apartado>.png), para ver todos los iconos
	for tema in ["combate", "armas", "arsenal_cuerpo", "arsenal_distancia", "arsenal_especial", "supervivientes", "sorpresas", "colecciones"]:
		archivador.temas[tema].pressed.emit()
		await get_tree().create_timer(0.4).timeout
		archivador = ordenador.ventana.find_child("archivador", true, false)
		Captura.foto("captura-archivador-%s.png" % tema)
	archivador.temas["edificios"].pressed.emit()
	await get_tree().create_timer(0.4).timeout
	archivador = ordenador.ventana.find_child("archivador", true, false)
	# el Resumen sin nada por cobrar
	poner.call({"primer_turno": "cobrado", "desahucio": "cobrado"})
	ordenador.abrir("")
	ordenador.abrir("logros")
	await get_tree().create_timer(0.4).timeout
	archivador = ordenador.ventana.find_child("archivador", true, false)
	print("Archivador · sin nada por cobrar: casi %s, filas %s (esperado: true, los que van más avanzados)" % [archivador.casi, archivador.visibles])
	Captura.foto("captura-archivador-casi.png")
	# muchos por cobrar
	var muchos := {}
	for l in Logros.LISTA.slice(0, 9):
		muchos[l.id] = "conseguido"
	poner.call(muchos)
	ordenador.abrir("")
	ordenador.abrir("logros")
	await get_tree().create_timer(0.4).timeout
	archivador = ordenador.ventana.find_child("archivador", true, false)
	print("Archivador · 9 por cobrar: se ven %d, sobran %d" % [archivador.filas.size(), archivador.sobran])
	Captura.foto("captura-archivador-muchos.png")
	# con una ayuda
	Guardado.cambiar(func(g): g.ajustes["vida_entera"] = true)
	logros.con_ayudas = true
	ordenador.abrir("")
	ordenador.abrir("logros")
	await get_tree().create_timer(0.4).timeout
	Captura.foto("captura-archivador-ayudas.png")
	ordenador.abrir("")
	ordenador.apagar()
	logros.con_ayudas = false
	Guardado.cambiar(func(g):
		for k in claves:
			g[k] = copia[k])
	get_tree().quit()


# --dosier-carpeta: el Dosier del ordenador como una carpeta (carpeta_dosier.gd) con la hoja de expediente
# (hoja_dosier.gd). Con la 1 y la 3 de los Apartamentos y la 1 del centro: al abrir, la pestaña de los Apartamentos y
# la página 1 (captura-dosier-carpeta.png); al pasar por la 2, la hoja arrancada (captura-dosier-carpeta-falta.png);
# la pestaña del centro (captura-dosier-carpeta-centro.png) y por dónde va el teclado. Luego, con todas encontradas y en
# español, alemán, ruso y chino, si cada hoja cabe en la carpeta y en la ventanita de la partida (y con qué letra); la
# más apretada en ruso y en chino, en foto (captura-dosier-carpeta-<idioma>.png), y una con la cabecera compacta
# (captura-dosier-carpeta-compacta.png). Deja el guardado como estaba
func probar_dosier_carpeta() -> void:
	set_process(false)
	await get_tree().create_timer(0.3).timeout
	var copia: Array = Guardado.cargar().paginas.duplicate()
	Guardado.cambiar(func(g): g.paginas = ["vd7_protocolo", "vd7_correo", Historia.dosier("centro").paginas[0].id])
	abrir_ordenador()
	await get_tree().create_timer(0.4).timeout
	ordenador.CARPETA_DOSIER.recordado = "apartamentos"
	ordenador.abrir("dosier")
	await get_tree().create_timer(0.4).timeout
	var carpeta: Control = ordenador.ventana.find_child("carpeta", true, false)
	var marcado := func() -> String:
		var f := get_viewport().gui_get_focus_owner()
		return f.name if f else "nada"
	print("Carpeta · al abrir: %s, mira %s, marcado %s (esperado: apartamentos, vd7_protocolo, b_vd7_protocolo)" % [
		carpeta.edificio, carpeta.vista, marcado.call()])
	Captura.foto("captura-dosier-carpeta.png")
	carpeta.botones["vd7_diario"].grab_focus()
	await get_tree().create_timer(0.3).timeout
	print("Carpeta · en la 2: mira %s, arrancada %s, info «%s»" % [carpeta.vista, carpeta.hoja.arrancada, ordenador.info.text])
	Captura.foto("captura-dosier-carpeta-falta.png")
	# el teclado: arriba, a la pestaña; a la derecha, la siguiente; abajo, a la primera ficha
	var pasos := []
	for a in ["ui_up", "ui_up", "ui_up", "ui_right", "ui_down", "ui_down"]:
		await pulsar_evento(accion(a))
		await get_tree().create_timer(0.15).timeout
		pasos.append(marcado.call())
	print("Carpeta · teclado desde la 2 (arriba ×3, derecha, abajo ×2): %s (esperado: b_vd7_protocolo, b_edificio_apartamentos, b_edificio_apartamentos, b_edificio_centro, b_vd7_protocolo, b_vd7_diario)" % [pasos])
	await call("clic_en", carpeta.pestanas["centro"])   # (clic_en está en prueba_larga.gd)
	await get_tree().create_timer(0.4).timeout
	carpeta = ordenador.ventana.find_child("carpeta", true, false)
	print("Carpeta · clic en el centro: %s, mira %s, marcado %s (esperado: centro, su página 1, b_edificio_centro)" % [
		carpeta.edificio, carpeta.vista, marcado.call()])
	Captura.foto("captura-dosier-carpeta-centro.png")
	# ¿cabe cada hoja? Todas encontradas, en cada idioma
	Guardado.cambiar(func(g):
		g.paginas = []
		for e in Historia.DOSIERES:
			for p in Historia.DOSIERES[e].paginas:
				g.paginas.append(p.id))
	for codigo in ["es", "de", "ru", "zh_CN"]:
		Idioma.poner(codigo, false)
		var peor := ["", 0.0, 0.0, 0]   # la página, lo que le sobra a su hoja, lo alto que es, su letra
		var letras := {}
		var no_caben := []
		var compacta := ""   # la primera con la cabecera compacta (en español, se le hace una foto)
		for e in Historia.DOSIERES:
			ordenador.abrir("dosier", "b_edificio_" + e)
			await get_tree().create_timer(0.15).timeout
			carpeta = ordenador.ventana.find_child("carpeta", true, false)
			for p in Historia.DOSIERES[e].paginas:
				carpeta.ver(p.id)
				var alto_max: float = carpeta.alto_hoja()
				var h: Control = carpeta.hoja
				var clave := "%d%s" % [h.tam, " compacta" if h.compacta else ""]
				letras[clave] = letras.get(clave, 0) + 1
				if h.compacta and compacta == "":
					compacta = p.id
				if h.size.y > alto_max + 0.5:
					no_caben.append(p.id)
				if h.size.y - alto_max > peor[1] or peor[0] == "":
					peor = [p.id, h.size.y - alto_max, h.size.y, h.tam]
		var en_ventana := {}
		var mas_alta := 0.0
		for e in Historia.DOSIERES:
			for p in Historia.DOSIERES[e].paginas:
				var h: Control = Historia.hoja(p, 720.0, 420.0)   # (como en menus.pagina)
				en_ventana[h.tam] = en_ventana.get(h.tam, 0) + 1
				mas_alta = maxf(mas_alta, h.size.y)
				h.free()
		print("Hojas en %s · carpeta: letras %s, no caben %s, la más apretada %s (%d de alto, le sobran %d, letra %d) · ventanita: letras %s, la más alta %d (caben 420)" % [
			codigo, letras, no_caben, peor[0], peor[2], peor[1], peor[3], en_ventana, mas_alta])
		if codigo == "es" and compacta != "":
			ordenador.abrir("dosier", "b_" + compacta)
			await get_tree().create_timer(0.3).timeout
			Captura.foto("captura-dosier-carpeta-compacta.png")
		if codigo in ["ru", "zh_CN"]:
			ordenador.abrir("dosier", "b_" + peor[0])
			await get_tree().create_timer(0.3).timeout
			Captura.foto("captura-dosier-carpeta-%s.png" % codigo)
	Idioma.poner(Idioma.ORIGEN, false)
	ordenador.abrir("")
	ordenador.apagar()
	Guardado.cambiar(func(g): g.paginas = copia)
	get_tree().quit()


# Con "--captura --crio-carrera": cómo corre el crío (zombi rápido) hacia Johnny en la sala de pruebas. Primero
# como era antes (giro 2,2 y sin ir directo), luego como es ahora. Johnny, invencible, espera quieto y, cuando el crío
# está a punto de llegar, se aparta de lado (a su velocidad, 210) para esquivarlo. Se apunta dónde está el crío en cada
# paso de física y se dibuja su camino (rojo, antes; verde, ahora; en blanco, el paso de Johnny). En la terminal, lo
# que tarda en llegar y lo que anda. Foto: captura-crio-carrera.png
func probar_crio_carrera() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	sala.diana.process_mode = Node.PROCESS_MODE_DISABLED
	sala.diana.visible = false
	johnny.modo = "quieto"
	johnny.invencible = true
	var base := sala.diana.global_position + Vector2(200, 120)
	var lineas := PackedStringArray()
	for como in ["antes", "ahora"]:
		johnny.global_position = base
		johnny.get_node("Camara").reset_smoothing()
		var z: Node2D = meter_zombi("rapido", base + Vector2(-420, 0))
		if como == "antes":
			z.giro = 2.2
			z.directo = false
		var rastro := Line2D.new()
		rastro.width = 4.0
		rastro.default_color = Color(1, 0.2, 0.2, 0.9) if como == "antes" else Color(0.2, 1, 0.3, 0.9)
		rastro.z_index = 50
		z.get_parent().add_child(rastro)
		var paso_johnny := Line2D.new()
		paso_johnny.width = 3.0
		paso_johnny.default_color = Color(1, 1, 1, 0.8)
		paso_johnny.z_index = 50
		z.get_parent().add_child(paso_johnny)
		var andado := 0.0
		var llega := -1
		var esquiva := -1
		var antes := z.global_position
		for paso in 300:   # 5 s como mucho
			if esquiva < 0 and z.global_position.distance_to(johnny.global_position) < 70.0:   # en el último momento
				esquiva = paso
			if esquiva >= 0 and paso - esquiva < 40:   # se aparta 140 hacia abajo en 0,67 s
				johnny.global_position += Vector2(0, 210.0 / 60.0)
				paso_johnny.add_point(johnny.global_position)
			await get_tree().physics_frame
			andado += antes.distance_to(z.global_position)
			antes = z.global_position
			rastro.add_point(z.global_position)
			if esquiva >= 0 and paso - esquiva >= 40 and z.global_position.distance_to(johnny.global_position) < 50.0:
				llega = paso
				break
		lineas.append("%s: le alcanza en %s pasos, anda %d" % [como, str(llega) if llega >= 0 else "nunca (300)", int(andado)])
		z.queue_free()
	johnny.global_position = base + Vector2(-200, -40)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.2).timeout
	print("Carrera del crío con esquiva de Johnny: %s" % " · ".join(lineas))
	Captura.foto("captura-crio-carrera.png")
	get_tree().quit()


# --registro: el registro de errores (registro.gd). La cabecera con el equipo, la miga de la planta, un aviso que se
# cuenta y sale en el texto con su archivo, «Copiar» deja ese texto en el portapapeles y el archivo godot.log lo tiene. Y que
# en Opciones → General ya no está su botón, sino «Contáctanos» (captura-registro-opciones.png)
func probar_registro() -> void:
	await get_tree().create_timer(1.0).timeout
	var avisos_antes: int = Registro.avisos
	push_warning("aviso de prueba del registro")
	await get_tree().process_frame
	var t: String = Registro.texto()
	print("Registro · cabecera: %s · planta: %s · aviso contado: %s · aviso en el texto con su sitio: %s (esperado: sí, sí, sí, sí)" % [
		"sí" if t.begins_with("=== Johnny Rush") else "NO", "sí" if "Planta 1 de" in t else "NO",
		"sí" if Registro.avisos == avisos_antes + 1 else "NO",
		"sí" if "AVISO: aviso de prueba del registro" in t and "prueba_varias.gd" in t else "NO"])
	print("Registro · la cabecera:\n" + Registro.cabecera())
	var copiado: String = Registro.texto()
	Registro.copiar()
	var pegado := DisplayServer.clipboard_get().replace("
", "
")   # (Windows guarda los saltos de línea a su manera)
	print("Registro · copiar deja el texto en el portapapeles: %s (esperado: sí)" % ("sí" if pegado.begins_with(copiado.left(2000)) else "NO (%d letras de %d)" % [pegado.length(), copiado.length()]))
	var log := FileAccess.get_file_as_string("user://logs/godot.log")
	print("Registro · godot.log en %s: %s (esperado: sí)" % [Registro.carpeta(), "sí" if "=== Johnny Rush" in log else "NO"])
	var o := Opciones.abrir(self, null, johnny)
	await get_tree().create_timer(0.3).timeout
	var b := o.find_child("contacto", true, false) as Button
	print("Registro · en Opciones, sin el botón del registro y con Contáctanos: %s, %s (esperado: sí, Contáctanos)" % [
		"sí" if o.find_child("registro", true, false) == null else "NO", b.text if b else "NO HAY"])
	Captura.foto("captura-registro-opciones.png")
	o.cerrar()
	await get_tree().create_timer(0.3).timeout
	get_tree().quit()


# --brillo: el «Brillo» de Opciones → Pantalla (opciones.gd, barra_brillo, y pantalla.gd, poner_brillo). La barra: dice
# «Brillo: 50» con el punto en la mitad, va de 0 a 100 de 5 en 5, al moverla se pone y se guarda, y con ella elegida las
# flechas bajan y suben sin pasar de 0 ni de 100. Y la pantalla: lo clara que sale (la media de luz de la foto) a 0, 50 y
# 100, que tiene que ir de menos a más.
# La chapa que la rodea hace como la de los botones: se ilumina con el ratón encima o con la barra elegida y se aprieta
# mientras se arrastra el punto.
# Fotos: captura-brillo-opciones.png (Pantalla, con el brillo a 50), -elegida.png (la barra elegida), -arrastrando.png
# (arrastrando el punto) y captura-brillo-80.png (a 80), y
# captura-brillo-0.png, -50.png y -100.png (la partida)
func probar_brillo() -> void:
	await get_tree().create_timer(0.5, true).timeout
	var o := Opciones.abrir(self, null, johnny)
	o.ver("pantalla")
	await get_tree().create_timer(0.3, true).timeout
	var barra := o.find_child("brillo", true, false) as HSlider
	if barra == null:
		print("ERROR: en Opciones → Pantalla no está la barra del brillo")
		get_tree().quit(1)
		return
	var titulo := barra.get_parent().get_child(0) as Label
	print("Brillo · la barra: «%s», en %d, de %d a %d de %d en %d, punto en la mitad %s (esperado: Brillo: 50, 50, 0 a 100 de 5 en 5, sí)" % [
		titulo.text, barra.value, barra.min_value, barra.max_value, barra.step, barra.step, "sí" if is_equal_approx(barra.ratio, 0.5) else "NO"])
	print("Brillo · la primera de la página: %s, con el foco: %s (esperado: sí, sí; desde el 12 nov, encima de Pantalla completa y Temblor)" % [
		"sí" if barra.get_parent().get_parent().get_index() == 0 else "NO", "sí" if barra.has_focus() else "NO"])
	# La chapa, como la de los botones: normal, iluminada con el ratón encima o la barra elegida y apretada al arrastrar
	var marco := o.find_child("marco_brillo", true, false) as PanelContainer
	var chapa := func() -> String:
		for estado in ["normal", "hover", "pressed"]:
			if marco.get_theme_stylebox("panel") == marco.get_theme_stylebox(estado, "Button"):
				return estado
		return "otra"
	await get_tree().create_timer(0.3, true).timeout
	Captura.foto("captura-brillo-opciones.png")
	# (la barra empieza elegida, por ser lo primero de la página: se suelta para ver la chapa normal)
	barra.release_focus()
	await get_tree().process_frame
	var estados := [chapa.call()]
	for donde in [marco.get_global_rect().get_center(), barra.get_global_rect().get_center(), Vector2(10, 10)]:   # encima de la chapa, del punto y fuera
		var sitio: Vector2 = get_viewport().get_screen_transform() * donde
		Input.warp_mouse(sitio)
		var raton := InputEventMouseMotion.new()
		raton.position = sitio
		raton.global_position = sitio
		raton.relative = Vector2(1, 1)
		Input.parse_input_event(raton)
		await get_tree().process_frame
		await get_tree().process_frame
		estados.append(chapa.call())
	barra.grab_focus()
	await get_tree().process_frame
	estados.append(chapa.call())
	barra.drag_started.emit()
	await get_tree().create_timer(0.03, true).timeout
	estados.append(chapa.call())
	Captura.foto("captura-brillo-arrastrando.png")
	barra.drag_ended.emit(true)
	estados.append(chapa.call())
	print("Brillo · la chapa: %s (esperado: normal; hover con el ratón encima y encima del punto; normal al irse; hover elegida; pressed arrastrando; hover al soltar)" % [estados])
	await get_tree().create_timer(0.3, true).timeout
	Captura.foto("captura-brillo-elegida.png")
	var movida := []
	for v in [30, 100, 0]:   # arrastrar el punto
		barra.value = v
		movida.append([titulo.text, int(Guardado.cargar().ajustes.brillo)])
	print("Brillo · al moverla a 30, 100 y 0: %s (esperado: el texto y lo guardado, iguales)" % [movida])
	var flechas := []
	for accion in ["ui_left", "ui_right", "ui_right", "ui_left"]:   # en 0: no baja de 0; sube a 5, a 10 y baja a 5
		var ev := InputEventAction.new()
		ev.action = accion
		ev.pressed = true
		get_viewport().push_input(ev)
		await get_tree().process_frame
		flechas.append(int(Guardado.cargar().ajustes.brillo))
	print("Brillo · con las flechas: %s, «%s» (esperado: [0, 5, 10, 5], Brillo: 5)" % [flechas, titulo.text])
	barra.value = 80
	await get_tree().create_timer(0.3, true).timeout
	Captura.foto("captura-brillo-80.png")
	print("Brillo · en la barra: %s, guardado %s (esperado: Brillo: 80, 80)" % [titulo.text, Guardado.cargar().ajustes.brillo])
	o.cerrar()
	var luces := []
	for v in [0, 50, 100]:
		Pantalla.poner_brillo(v)
		await get_tree().create_timer(0.3, true).timeout
		var imagen := get_viewport().get_texture().get_image()
		imagen.resize(imagen.get_width() / 8, imagen.get_height() / 8, Image.INTERPOLATE_BILINEAR)
		var suma := 0.0
		for y in imagen.get_height():
			for x in imagen.get_width():
				suma += imagen.get_pixel(x, y).get_luminance()
		luces.append(snappedf(suma / (imagen.get_width() * imagen.get_height()), 0.001))
		Captura.foto("captura-brillo-%d.png" % v)
	print("Brillo · luz media de la pantalla a 0, 50 y 100: %s (esperado: de menos a más) → %s" % [
		luces, "BIEN" if luces[0] < luces[1] and luces[1] < luces[2] else "MAL"])
	Guardado.cambiar(func(g): g.ajustes.brillo = 50)
	Pantalla.poner_brillo()
	get_tree().quit()


# --volumen: el «Volumen» de Opciones → Audio, una barra como la del brillo (de 0 a 100 de 5 en 5, a 100 al empezar) que se
# guarda y cambia el volumen de todo; a 0, Música y Sonido en No y nada se oye; al subirlo de nuevo, a 5 siguen en No y a
# 10, los dos en Sí. Fotos: captura-volumen.png (a 100, con Sonido en No: la prueba va callada), captura-volumen-0.png y
# captura-volumen-50.png
func probar_volumen() -> void:
	await get_tree().create_timer(0.5, true).timeout
	var o := Opciones.abrir(self, null, johnny)
	o.ver("audio")
	await get_tree().create_timer(0.3, true).timeout
	var barra := o.find_child("volumen", true, false) as HSlider
	if barra == null:
		print("ERROR: en Opciones → Audio no está la barra del volumen")
		get_tree().quit(1)
		return
	var titulo := barra.get_parent().get_child(0) as Label
	var botones := o.find_children("*", "Button", true, false).filter(func(b): return b.theme_type_variation == "BotonGrande")
	var textos := func() -> String:
		return " · ".join(botones.map(func(b): return b.text))
	var db := func() -> float:
		return snappedf(AudioServer.get_bus_volume_db(0), 0.1)
	print("Volumen · la barra: «%s», de %d a %d de %d en %d · volumen %s dB · %s (esperado: Volumen: 100, 0 a 100 de 5 en 5, 0 dB, Música: Sí · Sonido: No)" % [
		titulo.text, barra.min_value, barra.max_value, barra.step, barra.step, db.call(), textos.call()])
	Captura.foto("captura-volumen.png")
	barra.value = 50
	await get_tree().create_timer(0.3, true).timeout
	print("Volumen · a 50: %s dB, guardado %s (esperado: -12 dB, 50)" % [db.call(), Guardado.cargar().ajustes.volumen])
	Captura.foto("captura-volumen-50.png")
	barra.value = 0
	await get_tree().create_timer(0.3, true).timeout
	print("Volumen · a 0: %s dB · %s · música guardada %s, sonido quitado %s (esperado: -80 dB, Música: No · Sonido: No, false, true)" % [
		db.call(), textos.call(), Guardado.cargar().ajustes.musica, Sonido.silenciado()])
	Captura.foto("captura-volumen-0.png")
	barra.value = 5
	var a_5: String = textos.call()
	barra.value = 10
	print("Volumen · a 5: %s · a 10: %s, música guardada %s, sonido quitado %s (esperado: los dos No · los dos Sí, true, false)" % [
		a_5, textos.call(), Guardado.cargar().ajustes.musica, Sonido.silenciado()])
	Sonido.silenciar(false)
	barra.value = 60
	var musica: Button = botones[0]
	musica.pressed.emit()   # (la música, apagada a mano: al mover el volumen por encima de 10, no se vuelve a encender)
	barra.value = 80
	print("Volumen · música apagada a mano y el volumen de 60 a 80: %s (esperado: Música: No · Sonido: Sí)" % textos.call())
	# La barra, la primera de Audio y con el foco al entrar; y a la misma altura que la del brillo en Pantalla (12 nov)
	var marco := barra.get_parent().get_parent() as Control
	var y_volumen := marco.global_position.y
	print("Volumen · la primera de la página: %s, con el foco: %s" % [
		"sí" if marco.get_index() == 0 else "NO", "sí" if barra.has_focus() else "NO"])
	o.ver("pantalla")
	await get_tree().create_timer(0.3, true).timeout
	var marco_brillo := o.find_child("marco_brillo", true, false) as Control
	print("Volumen · a la altura del brillo: %s y %s → %s" % [y_volumen, marco_brillo.global_position.y,
		"BIEN" if is_equal_approx(y_volumen, marco_brillo.global_position.y) else "MAL"])
	o.cerrar()
	Guardado.cambiar(func(g):
		g.ajustes.volumen = 100
		g.ajustes.musica = true)
	Sonido.poner_volumen()
	Sonido.silenciar(true)
	get_tree().quit()


# --contacto: «Contáctanos» de Opciones → General (contacto.gd). La página vacía y con un mensaje, que no deja pasar de
# MAX_LETRAS, que sin escribir nada no se manda, que solo va el texto (sin datos técnicos) y el envío: sin más, no sale nada del ordenador (dice lo que mandaría); con --contacto-url URL se
# manda de verdad allí (para probarlo contra un servidor de prueba). Esc vuelve a General, al botón Contáctanos.
# Fotos: captura-contacto.png (vacía), captura-contacto-escrito.png y captura-contacto-enviado.png
func probar_contacto() -> void:
	await get_tree().create_timer(0.5, true).timeout
	var o := Opciones.abrir(self, null, johnny)
	await get_tree().create_timer(0.3, true).timeout
	var boton := o.find_child("contacto", true, false) as Button
	print("Contacto · botón en General: %s (esperado: Contáctanos)" % (boton.text if boton else "NO HAY"))
	boton.pressed.emit()
	await get_tree().create_timer(0.3, true).timeout
	var cuadro := o.find_child("mensaje", true, false) as TextEdit
	var enviar := o.find_child("enviar", true, false) as Button
	var estado := o.find_child("estado", true, false) as Label
	print("Contacto · la página: cuadro %s, con el foco %s, Enviar %s, sin casilla de datos %s (esperado: sí, sí, sí, sí)" % [
		"sí" if cuadro else "NO", "sí" if cuadro and cuadro.has_focus() else "NO", "sí" if enviar else "NO",
		"sí" if o.find_child("datos", true, false) == null else "NO"])
	Captura.foto("captura-contacto.png")
	enviar.pressed.emit()
	await get_tree().process_frame
	print("Contacto · vacío no se manda: «%s» (esperado: Escribe tu mensaje antes de enviarlo.)" % estado.text)
	cuadro.insert_text_at_caret("x".repeat(Contacto.MAX_LETRAS + 100))
	await get_tree().process_frame   # (el cuadro avisa de que ha cambiado al acabar el fotograma)
	await get_tree().process_frame
	print("Contacto · no pasa del máximo: %d letras (esperado: %d)" % [cuadro.text.length(), Contacto.MAX_LETRAS])
	cuadro.text = ""
	cuadro.insert_text_at_caret("El jefe bombero se queda quieto en la esquina y no hay forma de que salga. Por lo demás, me encanta.")
	await get_tree().process_frame
	Captura.foto("captura-contacto-escrito.png")
	print("Contacto · solo va el texto: %s (esperado: mensaje)" % ", ".join(Contacto.datos(cuadro.text).keys()))
	enviar.pressed.emit()
	print("Contacto · mandando: «%s», Enviar apagado %s (esperado: Enviando…, sí)" % [estado.text, "sí" if enviar.disabled else "NO"])
	var hasta := Time.get_ticks_msec() + 16000
	while enviar.disabled and Time.get_ticks_msec() < hasta:
		await get_tree().process_frame
	print("Contacto · enviado: «%s», cuadro vacío %s (esperado: ¡Gracias! Tu mensaje nos ha llegado., sí)" % [estado.text, "sí" if cuadro.text == "" else "NO"])
	Captura.foto("captura-contacto-enviado.png")
	o.atras()
	await get_tree().create_timer(0.2, true).timeout
	var vuelta := o.find_child("contacto", true, false) as Button
	print("Contacto · Volver lleva a General, con el foco en Contáctanos: %s, %s (esperado: general, sí)" % [o.pestana, "sí" if vuelta and vuelta.has_focus() else "NO"])
	o.cerrar()
	await get_tree().create_timer(0.3, true).timeout
	get_tree().quit()


# --horda-grande: cuánto cuesta una horda (Robustez, LANZAMIENTO.md). En la sala de pruebas, N zombis (normales, rápidos y
# lentos) salen en corro alrededor de Johnny (invencible, dando vueltecitas para que tengan que rehacer el camino) y se
# mide durante 4 s: el fotograma entero (mejor con --disable-vsync delante, para que no espere a la pantalla), el
# proceso y la física (los monitores de Godot). Con 50, 100, 150 y 200; y con 150, también sin esquivarse entre ellos
# (avoidance), con todos quietos (lo que cuesta solo dibujarlos), sin dibujarlos (lo que cuesta solo pensar) y sin sus
# sombras; y sin
# ninguno, la base. --zombis N mide solo con N
func probar_horda_grande() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	# las ayudas de la sala (los círculos rojos de cada zombi, el alcance...) no salen en la partida de verdad, y con 150
	# zombis costaban 3 ms: fuera mientras se mide
	for k in SalaArmas.ayudas:
		SalaArmas.ayudas[k] = false
	johnny.invencible = true
	johnny.modo = "quieto"
	var casa: Vector2 = sala.diana.global_position + Vector2(0, 160)
	var tandas := [[0, ""], [50, ""], [100, ""], [150, ""], [200, ""], [150, "sin esquivar"], [150, "quietos"], [150, "sin dibujar"], [150, "sin sombra"]]
	if Captura.dato("--zombis", "") != "":
		tandas = [[int(Captura.dato("--zombis", "150")), ""]]
	var tipos := ["normal", "normal", "rapido", "lento"]
	for tanda in tandas:
		var n: int = tanda[0]
		var como: String = tanda[1]
		johnny.global_position = casa
		for i in n:
			var ang := TAU * i / n
			var z: Node2D = meter_zombi(tipos[i % tipos.size()], casa + Vector2.from_angle(ang) * (220.0 + 60.0 * (i % 4)))
			z.dormido = false
			z.espabilando = 0.0
			if como == "sin esquivar":
				z.agente.avoidance_enabled = false
			elif como == "quietos":
				z.process_mode = Node.PROCESS_MODE_DISABLED
			elif como == "sin dibujar":
				z.visible = false
			elif como == "sin sombra":
				z.get_node("Sombra").visible = false
		await get_tree().create_timer(1.0).timeout
		var fotogramas: Array[float] = []
		var proceso := 0.0
		var fisica := 0.0
		var peor_fisica := 0.0
		var empezo := Time.get_ticks_usec()
		var antes := empezo
		while Time.get_ticks_usec() - empezo < 4000000:
			var t := (Time.get_ticks_usec() - empezo) / 1000000.0
			johnny.global_position = casa + Vector2(cos(t * 2.0), sin(t * 2.0)) * 70.0
			await get_tree().process_frame
			var ahora := Time.get_ticks_usec()
			fotogramas.append((ahora - antes) / 1000.0)
			antes = ahora
			proceso += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
			var f := Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
			fisica += f
			peor_fisica = maxf(peor_fisica, f)
		var cuantos := fotogramas.size()
		var media: float = fotogramas.reduce(func(a, b): return a + b, 0.0) / cuantos
		fotogramas.sort()
		print("Horda grande · %d zombis%s · fotograma: medio %.1f ms (%.0f fps), el 95%% por debajo de %.1f ms, peor %.1f · proceso %.1f ms · física %.1f ms (peor %.1f) · llamadas de dibujo %d" % [
			n, (" " + como) if como else "", media, 1000.0 / media, fotogramas[int(cuantos * 0.95)], fotogramas[-1],
			proceso / cuantos, fisica / cuantos, peor_fisica,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		Captura.foto("captura-horda-grande-%d%s.png" % [n, ("-" + como.replace(" ", "-")) if como else ""])
		for z in get_tree().get_nodes_in_group("zombis"):
			if z.get("diana") != true:
				z.queue_free()
		await get_tree().create_timer(0.5).timeout
	get_tree().quit()


# --garaje: el garaje del reto del día (M125, garaje.gd). Preparar: se juega el garaje en lugar de la partida normal
func preparar_prueba() -> void:
	super()
	if "--garaje" in OS.get_cmdline_user_args():
		Garaje.empezar()


# Johnny junto al baúl del centro (captura-garaje.png); el baúl para el juego; lo que trae cada oleada (jefes en la
# 5, 10, 15, 20 y 25); la oleada 1 sale, se mata entera y da $1 con 5 s de descanso (captura-garaje-oleada.png); la 5
# trae su jefe (captura-garaje-jefe.png), da $5 y 10 s de descanso; y al caer, el cartel del final con las oleadas y los
# dólares, que se quedan en la cartera (captura-garaje-fin.png). Cada línea dice lo esperado
func probar_garaje() -> void:
	johnny.stats.vida_max = 99999   # (que no le maten en la prueba)
	johnny.vida = 99999
	await get_tree().create_timer(0.5).timeout
	var s: Dictionary = planta.sitios[aqui]
	print("Garaje: sitio %s, lugar «%s» (esperado: garaje, «Garaje») | baúl en %s (esperado: el centro, %s)" % [
		s.tipo, lugar.text, mapa.baul.position if mapa.baul else "ninguno", Vector2(s.ancho / 2.0, s.alto / 2.0)])
	Captura.foto("captura-garaje.png")
	# y entero, con la cámara lejos (captura-garaje-entero.png): las columnas y los coches sobre el dibujo de GPT
	var camara: Camera2D = johnny.get_node("Camara")
	camara.zoom = Vector2(0.62, 0.62)
	Temblor.desplazamiento = Vector2(s.ancho / 2.0, s.alto / 2.0) - johnny.position
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-garaje-entero.png")
	camara.zoom = Vector2.ONE
	Temblor.desplazamiento = Vector2.ZERO
	abrir_cosas("baul")
	await get_tree().process_frame
	print("Garaje: al abrir el baúl, el juego parado: %s (esperado: true)" % get_tree().paused)
	inventario.cerrar()
	await get_tree().process_frame
	print("Garaje: al cerrarlo, sigue: %s (esperado: true)" % (not get_tree().paused))
	var jefes := []
	for n in range(1, Garaje.OLEADAS + 1):
		if garaje.jefe_de(n) != "":
			jefes.append("%d: %s" % [n, garaje.jefe_de(n)])
	print("Garaje: jefes %s (esperado: los 4 minijefes en la 5, 10, 15 y 20 y el final en la 25) | durmientes 1ª %d, 25ª %d (esperado: 4, 52)" % [
		jefes, Garaje.durmientes(1), Garaje.durmientes(Garaje.OLEADAS)])
	for n in [1, 7, 12, Garaje.OLEADAS]:   # quién puede salir (en la torre, solo los suyos: 22 dic)
		var salen := {}
		for id in garaje.tipos(n):
			salen[id] = true
		print("Garaje: en la oleada %d pueden salir %s%s" % [n, ", ".join(salen.keys()), "" if edificio != "torre" or salen.keys().all(
			func(id): return Bestiario.LISTA[id].edificios == ["torre"]) else " · MAL: hay de otros edificios"])
	var antes := dolares
	garaje.arrancar()
	await get_tree().create_timer(Garaje.ESPERA + 1.0, false).timeout
	print("Garaje: oleada %d, %d vivos (esperado: 1, 4)" % [garaje.oleada, garaje.vivos_ahora()])
	Captura.foto("captura-garaje-oleada.png")
	await matar_garaje()
	print("Garaje: tras matarlos, superadas %d, +$%d, descanso %.1f s (esperado: 1, +$1, 5 s) | cartel «%s»" % [
		garaje.superadas, dolares - antes, garaje.descanso, lugar.text])
	# derecho a la 5: su jefe
	garaje.oleada = 4
	garaje.descanso = 0.01
	await get_tree().create_timer(1.5, false).timeout
	print("Garaje: oleada %d, jefe %s (esperado: 5, %s)" % [garaje.oleada, Bestiario.de(jefa) if is_instance_valid(jefa) else "ninguno",
		ed.minijefes[0]])
	if is_instance_valid(jefa):
		Temblor.desplazamiento = jefa.position - johnny.position
	await get_tree().process_frame
	Captura.foto("captura-garaje-jefe.png")
	Temblor.desplazamiento = Vector2.ZERO
	antes = dolares
	await matar_garaje()
	print("Garaje: tras el jefe, superadas %d, +$%d, descanso %.1f s (esperado: 5, +$5, 10 s)" % [
		garaje.superadas, dolares - antes, garaje.descanso])
	var cartera_antes: int = Guardado.cargar().dolares
	terminar(false)
	await get_tree().create_timer(0.6, true).timeout
	print("Garaje: al caer, cartera +$%d (esperado: +$%d, todos los de las oleadas)" % [Guardado.cargar().dolares - cartera_antes, dolares])
	Captura.foto("captura-garaje-fin.png")
	get_tree().quit()


# Mata a todos los de la oleada (también a los que esperan su turno) y espera a que se acabe
func matar_garaje() -> void:
	for i in 80:
		for z in get_tree().get_nodes_in_group("zombis"):
			if z.estado != "muerto":
				z.recibir_golpe(99999, Vector2.UP * 100.0)
		await get_tree().create_timer(0.25, false).timeout
		if garaje.descanso >= 0.0:
			return


# --vida-colores: la barra de vida del HUD por tercios (hud.gd, 16 nov): con los tres, verde; con dos, amarillo; con
# uno, rojo. Una foto con la vida llena, otra a la mitad y otra a un quinto (captura-vida-verde/amarilla/roja.png)
func probar_vida_colores() -> void:
	set_process(false)
	await get_tree().create_timer(0.5).timeout
	var maxima: int = johnny.stats.vida_max
	for paso in [[3, maxima, "verde"], [2, roundi(maxima * 0.5), "amarilla"], [1, roundi(maxima * 0.2), "roja"]]:
		johnny.tercios = paso[0]
		johnny.vida = paso[1]
		await get_tree().create_timer(1.2).timeout
		print("Vida %d/%d, tercios %d → barra %s" % [johnny.vida, maxima, johnny.tercios, paso[2]])
		Captura.foto("captura-vida-%s.png" % paso[2])
	get_tree().quit()


# Con "-- --captura --dependienta": la dependienta nueva (18 nov, el dibujo de 112 px a escala 1; tools/hoja_112.py).
# Primero, quieta de frente al lado de Johnny, el vecino, el vigilante y el guardia, para ver su tamaño
# (captura-dependienta-tamano.png). Luego seis dependientas que van andando hacia Johnny desde seis lados (sin gritar,
# para que no ardan en rojo): captura-dependienta-andar-NN.png, una foto cada 3 pasos de física (0,05 s), para el GIF.
# Y, como su hoja va apretada, una muerta ardiendo y otra a secas (captura-dependienta-muertas.png) y su retrato del
# bestiario (captura-dependienta-retrato.png)
func probar_dependienta_nueva() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no tape las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:   # ni el panel de daño ni las líneas
		await pulsar_y_esperar(KEY_MINUS)
	johnny.modo = "quieto"
	johnny.invencible = true
	johnny.global_position = sala.diana.global_position + Vector2(0, 230)
	johnny.direccion = "s"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	# ── el tamaño: en fila, todos de frente ──
	var fila: Array = []
	var tipos := ["normal", "vigilante", "guardia", "dependienta"]
	for i in tipos.size():
		var z: Node2D = meter_zombi(tipos[i], johnny.position + Vector2(70 + i * 75, 0))
		if "gritado" in z:
			z.gritado = true   # (que no grite: los pondría a todos rojos de furia)
		z.process_mode = Node.PROCESS_MODE_DISABLED   # (quietos: ni andan ni atacan)
		fila.append(z)
	for z in fila:
		for hijo in z.get_children():   # (parado así, su sombra y lo demás no se ponen en su sitio: solo el dibujo)
			if hijo is CanvasItem and hijo != z.sprite:
				hijo.visible = false
		z.sprite.process_mode = Node.PROCESS_MODE_ALWAYS
		z.sprite.play("quieto_s")
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	print("Johnny en pantalla: %s" % johnny.get_global_transform_with_canvas().origin)
	Captura.foto("captura-dependienta-tamano.png")
	for z in fila:
		z.queue_free()
	await get_tree().create_timer(0.2).timeout
	# ── andando hacia Johnny desde seis lados ──
	var lados := [Vector2(0, -1), Vector2(1, -1), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Vector2(-1, 0)]
	var ellas: Array = []
	for v in lados:
		var z: Node2D = meter_zombi("dependienta", johnny.position + v.normalized() * 280.0)
		z.gritado = true   # (sin el grito ni la furia: solo se mira el andar)
		ellas.append(z)
	var fotos: Array[Image] = []
	for paso in 72:
		await get_tree().physics_frame
		if paso % 3 == 0:
			await RenderingServer.frame_post_draw
			fotos.append(get_tree().root.get_texture().get_image())
	var que_hacen := ellas.map(func(z): return "%s/%d" % [z.sprite.animation, z.sprite.frame])
	print("Dependientas: %s (esperado: andar_ en todas)" % [que_hacen])
	DirAccess.make_dir_recursive_absolute(Captura.CARPETA)
	for i in fotos.size():
		fotos[i].save_png(Captura.CARPETA + "captura-dependienta-andar-%02d.png" % i)
	# ── su hoja va apretada (tools/hoja_112.py): lo que lee los dibujos tiene que contar con el sitio de cada trozo ──
	# una muere ardiendo (quemado.gd: el carbón y la ceniza, sobre su cuerpo tendido) y otra a secas (cuerpo.gd)
	ellas[0].prender()
	await get_tree().create_timer(0.2).timeout
	ellas[0].herir(999.0)
	ellas[3].herir(999.0)
	await get_tree().create_timer(2.5).timeout
	Captura.foto("captura-dependienta-muertas.png")
	# el retrato del bestiario (bestiario.gd, retrato): el trozo de frente, del tamaño de su recorte
	var retrato := Bestiario.retrato("dependienta")
	print("Retrato del bestiario: %s (esperado: (18.0, 46.0))" % retrato.get_size())
	retrato.get_image().save_png(Captura.CARPETA + "captura-dependienta-retrato.png")
	get_tree().quit()


# Con "-- --captura --unas": el de las uñas (23 nov). En la sala de pruebas: primero, quieto de frente al lado de Johnny,
# el vecino, el gordo y el dinamitero, para ver su tamaño (captura-unas-tamano.png). Luego tres que guardan las
# distancias y disparan a Johnny (quieto e invencible): cuenta las uñas de cada disparo (esperado: 3 en abanico, unos 12°
# entre una y otra), cuántas le dan y cuántas se paran antes de tiempo (en una pared o en Johnny), con fotos de las uñas
# volando (captura-unas-tiro-N.png). Y uno muerto (captura-unas-muerto.png) y su retrato del bestiario
# (captura-unas-retrato.png)
func probar_unas() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no tape las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:   # ni el panel de daño ni las líneas
		await pulsar_y_esperar(KEY_MINUS)
	johnny.modo = "quieto"
	johnny.invencible = true
	johnny.global_position = sala.diana.global_position + Vector2(0, 230)
	johnny.direccion = "s"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	# ── el tamaño: en fila, todos de frente ──
	var fila: Array = []
	var tipos := ["normal", "venenoso", "explosivo", "unas"]
	for i in tipos.size():
		var z: Node2D = meter_zombi(tipos[i], johnny.position + Vector2(70 + i * 80, 0))
		z.process_mode = Node.PROCESS_MODE_DISABLED   # (quietos: ni andan ni atacan)
		fila.append(z)
	for z in fila:
		for hijo in z.get_children():   # (parado así, su sombra y lo demás no se ponen en su sitio: solo el dibujo)
			if hijo is CanvasItem and hijo != z.sprite:
				hijo.visible = false
		z.sprite.process_mode = Node.PROCESS_MODE_ALWAYS
		z.sprite.play("quieto_s" if z.sprite.sprite_frames.has_animation("quieto_s") else "reposo_s")
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	Captura.foto("captura-unas-tamano.png")
	for z in fila:
		z.queue_free()
	await get_tree().create_timer(0.2).timeout
	# ── tres disparando a Johnny ──
	var ellos: Array = []
	for v in [Vector2(1, -0.4), Vector2(-1, -0.6), Vector2(0.3, 1)]:
		ellos.append(meter_zombi("unas", johnny.position + v.normalized() * 240.0))
	var vistas := {}          # cada uña, la primera vez que se ve
	var disparos: Array = []  # [cuántas, grados entre la primera y la última] de cada disparo
	var acabadas := [0, 0]    # [antes de tiempo (pared o Johnny), en total]
	var golpes := 0
	var fotos := 0
	var gesto := {}           # desde cuándo está cada una lanzando (en pasos de física)
	var ultimo := {}          # cuándo soltó cada una las últimas
	var entre: Array = []     # lo que pasa entre un disparo y el siguiente de la misma, en segundos
	var tardan: Array = []    # lo que tarda cada una en soltar las uñas, en segundos
	for paso in 420:   # 7 s
		await get_tree().physics_frame
		for z in ellos:
			if z.estado != "tirar":
				gesto.erase(z)
			elif not gesto.has(z):
				gesto[z] = paso
			elif z.tirado and gesto[z] >= 0:
				tardan.append(snappedf((paso - gesto[z]) / float(Engine.physics_ticks_per_second), 0.01))
				gesto[z] = -1
				if ultimo.has(z):
					entre.append(snappedf((paso - ultimo[z]) / float(Engine.physics_ticks_per_second), 0.01))
				ultimo[z] = paso
		var nuevas: Array = []
		for b in get_tree().get_nodes_in_group("balas_zombi"):
			if not vistas.has(b):
				vistas[b] = true
				nuevas.append(b)
				b.tree_exiting.connect(func():
					acabadas[1] += 1
					if b.vida > 0.0:
						acabadas[0] += 1)
		if not nuevas.is_empty():
			var angulos: Array = nuevas.map(func(b): return rad_to_deg(b.velocidad.angle()))
			disparos.append([nuevas.size(), absf(angle_difference(deg_to_rad(angulos.min()), deg_to_rad(angulos.max()))) * 180.0 / PI,
				nuevas[0].forma])
		if johnny.invulnerable > 0.0:   # le ha dado una: se cuenta y se le quita el rato sin daño, para contar la siguiente
			golpes += 1
			johnny.invulnerable = 0.0
		johnny.global_position = sala.diana.global_position + Vector2(0, 230)   # quieto, que no le empujen
		if fotos < 3 and paso % 6 == 0 and get_tree().get_nodes_in_group("balas_zombi").size() >= 2:
			fotos += 1
			await RenderingServer.frame_post_draw
			Captura.foto("captura-unas-tiro-%d.png" % fotos)
	print("Uñas: disparos %s (esperado: [3, ~24°, una] en cada uno)" % [disparos])
	print("Uñas: tarda en soltarlas %s s (esperado: unos %.2f, 0,3 entre su ritmo de ataque, que sube con la alerta)" % [tardan, 0.3 / Alerta.ataque()])
	print("Uñas: entre disparo y disparo %s s (esperado: de %.1f a %.1f)" % [entre, 1.0 / Alerta.ataque(), 1.3 / Alerta.ataque()])
	print("Uñas: %d le dan a Johnny; %d de %d se paran antes de tiempo (pared o Johnny)" % [golpes, acabadas[0], acabadas[1]])
	# ── uno muerto ──
	ellos[0].herir(999.0)
	await get_tree().create_timer(2.5).timeout
	Captura.foto("captura-unas-muerto.png")
	var retrato := Bestiario.retrato("unas")
	print("Retrato del bestiario: %s (esperado: (46.0, 52.0))" % retrato.get_size())
	retrato.get_image().save_png(Captura.CARPETA + "captura-unas-retrato.png")
	get_tree().quit()


# Con "-- --captura --engendro": el engendro de la Sala de especímenes (7 dic, de prueba; zombi_engendro.tscn). En la sala
# de pruebas, con Johnny quieto e invencible: su tamaño, quieto de frente al lado de Johnny, del vecino y de la vecina
# (captura-engendro-tamano.png); seis andando hacia Johnny desde seis lados (captura-engendro-andar-N.png); dándole
# zarpazos (captura-engendro-ataque-N.png, sin las rayas blancas que pintó PixelLab); cayendo (captura-engendro-muriendo-N.png,
# sin el chorro de sangre) y ya muertos (captura-engendro-muertos.png). Con "--durmiente-cientifico", lo mismo con el
# durmiente científico (20 dic; captura-durmiente_cientifico-...) con "--durmiente-sujeto", con el sujeto de pruebas (22 dic)
# con "--durmiente-secretaria", con la secretaria (22 dic) y con "--durmiente-directivo", con el directivo (22 dic)
func probar_engendro(tipo := "engendro") -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no tape las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:   # ni el panel de daño ni las líneas
		await pulsar_y_esperar(KEY_MINUS)
	johnny.modo = "quieto"
	johnny.invencible = true
	johnny.global_position = sala.diana.global_position + Vector2(0, 230)
	johnny.direccion = "s"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	# ── el tamaño: en fila, todos de frente ──
	var fila: Array = []
	var tipos := ["normal", "vecina", tipo, tipo]
	for i in tipos.size():
		var z: Node2D = meter_zombi(tipos[i], johnny.position + Vector2(70 + i * 75, 0))
		z.process_mode = Node.PROCESS_MODE_DISABLED   # (quietos: ni andan ni atacan)
		fila.append(z)
	for i in fila.size():
		var z: Node2D = fila[i]
		for hijo in z.get_children():   # (parado así, su sombra y lo demás no se ponen en su sitio: solo el dibujo)
			if hijo is CanvasItem and hijo != z.sprite:
				hijo.visible = false
		z.sprite.process_mode = Node.PROCESS_MODE_ALWAYS
		z.sprite.play("quieto_e" if i == 3 else "quieto_s")   # (el último, de perfil)
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	Captura.foto("captura-%s-tamano.png" % tipo)
	for z in fila:
		z.queue_free()
	await get_tree().create_timer(0.2).timeout
	# ── a oscuras, los ojos de los de 48 px, que lucen como el mutágeno (captura-<tipo>-oscuras-N.png) ──
	if tipo in ["normal", "vecina", "durmiente_policia", "durmiente_militar", "rapido", "lento", "venenoso", "explosivo", "tentaculos", "unas", "durmiente_cientifico"]:
		var antes := Luz.apagada
		Luz.apagada = false
		Luz.evento = 0.85
		var tres: Array = []
		for v in [Vector2(90, -120), Vector2(200, -30), Vector2(-190, 40)]:
			var z: Node2D = meter_zombi(tipo, johnny.position + v)
			z.dormido = false
			z.velocidad = 20.0
			if tipo in ["venenoso", "tentaculos", "unas"]:
				z.espera = 99.0   # (escupiendo no se gira: aquí, que no escupa)
			tres.append(z)
		await get_tree().create_timer(1.2).timeout
		for k in 3:
			await get_tree().create_timer(0.25).timeout
			await RenderingServer.frame_post_draw
			Captura.foto("captura-%s-oscuras-%d.png" % [tipo, k])
		# dos segundos, fotograma a fotograma, dando vueltas alrededor de Johnny: encendidos siempre, menos de espaldas (no se le ven)
		var mal := {}
		var vistos := {true: 0, false: 0}
		for paso in 120:
			for i in 3:
				tres[i].global_position = johnny.global_position + Vector2.from_angle(TAU * (i / 3.0 + paso / 120.0)) * 170.0
			await RenderingServer.frame_post_draw
			for z in tres:
				var luce: bool = z.has_node("Sprite/Ojos") and z.get_node("Sprite/Ojos").visible
				var espaldas := str(z.sprite.animation).get_slice("_", 1).begins_with("n")
				vistos[espaldas] += 1
				if luce == (espaldas and tipo not in ["venenoso", "tentaculos"]):   # (al gordo le lucen también las ampollas, y a este los tentáculos: por todos lados)
					mal[str(z.sprite.animation)] = mal.get(str(z.sprite.animation), 0) + 1
		print("%s: ojos mirados %d veces de cara y %d de espaldas; mal: %s (esperado: {})" % [tipo, vistos[false], vistos[true], mal])
		if not mal.is_empty() or vistos[true] == 0 or vistos[false] == 0:
			Captura.fallar("a algún %s no le lucen bien los ojos" % tipo)
			return
		for z in tres:
			z.queue_free()
		Luz.evento = 0.0
		Luz.apagada = antes
		await get_tree().create_timer(1.0).timeout
	# ── andando hacia Johnny desde seis lados, y luego dándole zarpazos ──
	var lados := [Vector2(0, -1), Vector2(1, -1), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Vector2(-1, 0)]
	var ellos: Array = []
	for v in lados:
		var z: Node2D = meter_zombi(tipo, johnny.position + v.normalized() * (150.0 if tipo in ["lento", "tentaculos"] else 260.0))   # (el arrastrado, más cerca: no le daba tiempo a llegar)
		if tipo == "unas":   # (guarda las distancias: las de los lados, lejos, se acercan; las demás, cerca, se apartan)
			z.global_position = johnny.global_position + v.normalized() * (400.0 if v.y == 0.0 else 150.0)
			z.espera = 1.5
		z.dormido = false
		ellos.append(z)
	if tipo == "unas":
		for k in 75:   # (captura-unas-ritmo-NN.png, una cada 0,06 s)
			await get_tree().create_timer(0.06).timeout
			await RenderingServer.frame_post_draw
			Captura.foto("captura-unas-ritmo-%02d.png" % k)
	var vistas := {}
	var andar := 0
	var ataque := 0
	for paso in 360:   # 6 s
		await get_tree().physics_frame
		for z in ellos:
			vistas[str(z.sprite.animation).get_slice("_", 0)] = true
		var andando := ellos.any(func(z): return str(z.sprite.animation).begins_with("andar"))
		var atacando := ellos.any(func(z): return str(z.sprite.animation).begins_with("ataque"))
		if andando and andar < 4 and paso % 12 == 0:
			await RenderingServer.frame_post_draw
			Captura.foto("captura-%s-andar-%d.png" % [tipo, andar])
			andar += 1
		elif atacando and ataque < 4 and paso % 4 == 0:
			await RenderingServer.frame_post_draw
			Captura.foto("captura-%s-ataque-%d.png" % [tipo, ataque])
			ataque += 1
		if ataque >= 4:
			break
	print("%s: animaciones vistas %s (esperado: andar y ataque)" % [tipo, vistas.keys()])
	if ataque == 0:
		Captura.fallar("ningún %s ha atacado a Johnny" % tipo)
		return
	if tipo == "explosivo":
		await probar_inestable(ellos)
		return
	# ── el gordo: que el moco le salga de la boca, mire hacia donde mire (captura-venenoso-moco-<lado>.png) ──
	if tipo == "venenoso":
		# primero, sin fotos (que lo retrasan): cuando sale el moco ya tiene la boca abierta (del cuarto fotograma en adelante)
		var fotogramas := []
		var ya := {}
		for paso in 240:
			await get_tree().process_frame
			for z in ellos:
				if z.estado == "escupir" and z.escupido and not ya.has(z):
					ya[z] = true
					fotogramas.append(z.sprite.frame)
				elif z.estado != "escupir":
					ya.erase(z)
		print("venenoso: fotograma al salir el moco: %s (esperado: todos 3 o 4)" % [fotogramas])
		if fotogramas.is_empty() or fotogramas.any(func(f): return f < 3 or f > 4):
			Captura.fallar("el moco no sale con la boca abierta")
			return
		var fotos := {}
		for paso in 400:
			await get_tree().physics_frame
			for z in ellos:
				if z.estado == "escupir" and z.escupido and z.t_escupir < z.PREPARAR + 0.05 and not fotos.has(z.direccion):
					fotos[z.direccion] = true
					await RenderingServer.frame_post_draw
					Captura.foto("captura-venenoso-moco-%s.png" % z.direccion)
					print("moco %s en %s" % [z.direccion, z.get_global_transform_with_canvas().origin])
			if fotos.size() >= 6:
				break
	if tipo == "tentaculos" and not await probar_carga(ellos):
		return
	# ── un golpe que no los mata: cada uno, el gesto de recibirlo hacia donde mira (captura-<tipo>-golpe-N.png) ──
	if ellos[0].sprite.sprite_frames.has_animation("golpe_n"):
		for z in ellos:
			z.recibir_golpe(1, (z.global_position - johnny.global_position).normalized() * 60.0)
		for k in 4:
			await get_tree().create_timer(0.08).timeout
			if k == 0:
				print("%s: al golpe, %s (esperado: golpe_...)" % [tipo, ellos.map(func(z): return str(z.sprite.animation))])
			await RenderingServer.frame_post_draw
			Captura.foto("captura-%s-golpe-%d.png" % [tipo, k])
	# ── cayendo y muertos ──
	for z in ellos:
		z.herir(999.0)
	for k in 4:
		await get_tree().create_timer(0.18).timeout
		await RenderingServer.frame_post_draw
		Captura.foto("captura-%s-muriendo-%d.png" % [tipo, k])
	await get_tree().create_timer(2.0).timeout
	Captura.foto("captura-%s-muertos.png" % tipo)
	if tipo in Planta.UNIFORMADOS and not await probar_uniformado(tipo):
		return
	if tipo in ["normal", "vecina", "rapido", "lento", "venenoso", "tentaculos"]:
		await foto_bestiario(tipo)
	print("%s: TODO BIEN" % tipo)
	get_tree().quit()


# --campo-fuerza: el campo de fuerza del de los tentáculos (1 ene), en la sala de pruebas (F9): se le dispara con todas las armas a distancia y las
# especiales (ni vida, ni fuego, ni ácido, ni frío, ni empujón) y el campo se enciende; a un vecino, con las mismas, sí. Y los golpes y los
# arrojables sí le quitan vida. Fotos: captura-campo-<arma>-N.png
func probar_campo_fuerza() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:
		await pulsar_y_esperar(KEY_MINUS)
	johnny.modo = "quieto"
	johnny.invencible = true
	johnny.municion_sin_fin = true
	johnny.global_position = sala.diana.global_position + Vector2(-120, 200)
	johnny.direccion = "e"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	for id in Armas.DATOS:
		if Armas.datos(id).tipo != "fuego":
			continue
		johnny.coger(id)
		await get_tree().create_timer(0.2).timeout
		for tipo in ["tentaculos", "normal"]:
			var z: Node2D = meter_zombi(tipo, johnny.position + Vector2(170, 0))
			z.dormido = false
			z.vida_max = 5000
			z.vida = 5000
			z.velocidad = 0.0
			z.aturdido = 30.0
			await get_tree().create_timer(0.1).timeout
			var antes := z.global_position
			if Armas.familia(id) == "especial":
				if tipo == "tentaculos":
					await echar_fuego(0.0, 0.7, "captura-campo-%s-0.png" % id)
					await echar_fuego(0.0, 0.8, "captura-campo-%s-1.png" % id)
				else:
					await echar_fuego(0.0, 1.5)
			else:
				for k in 3:
					johnny.disparar(0.0)
					for paso in 40:
						await get_tree().physics_frame
						if tipo == "tentaculos" and z.campo != null and z.campo.visible and not z.campo.golpes.is_empty() and z.campo.golpes[-1].t > 0.04:
							break
					await RenderingServer.frame_post_draw
					if tipo == "tentaculos":
						Captura.foto("captura-campo-%s-%d.png" % [id, k])
					await get_tree().create_timer(0.15).timeout
			await get_tree().create_timer(0.4).timeout
			var limpio: bool = z.vida == 5000 and z.arder_t <= 0.0 and z.helor <= 0.0 and z.congelado <= 0.0 and not z.has_node("herida_acido") \
				and z.global_position.distance_to(antes) < 1.0
			var visto: bool = tipo == "tentaculos" and z.campo != null
			print("campo · %s contra %s: pierde %d, arde %.1f, frío %.2f, movido %.0f, campo %s" % [id, tipo, 5000 - z.vida, z.arder_t,
				z.helor, z.global_position.distance_to(antes), visto])
			if limpio != (tipo == "tentaculos") or visto != (tipo == "tentaculos"):
				Captura.fallar("el campo de fuerza no va bien con %s contra %s" % [id, tipo])
				return
			z.remove_from_group("zombis")
			z.queue_free()
			await get_tree().create_timer(0.3).timeout
	# los golpes y los arrojables, sí
	var z: Node2D = meter_zombi("tentaculos", johnny.position + Vector2(50, 0))
	z.vida_max = 5000
	z.vida = 5000
	z.velocidad = 0.0
	z.espera = 99.0
	johnny.coger("pistola")
	johnny.disparar(0.0)
	await get_tree().create_timer(0.3).timeout
	var pegado: int = 5000 - z.vida
	johnny.sostener("cuerpo")
	johnny.golpear(0.0)
	await get_tree().create_timer(0.4).timeout
	var de_golpe: int = 5000 - z.vida - pegado
	print("campo · pistola pegado a él: pierde %d · un golpe: pierde %d (esperado: 0 y más de 0)" % [pegado, de_golpe])
	if pegado != 0 or de_golpe <= 0:
		Captura.fallar("el campo de fuerza no va bien de cerca")
		return
	z.global_position = johnny.global_position + Vector2(190, 0)
	for tipo in ["granada", "molotov", "congeladora"]:
		z.vida = 5000
		z.aturdido = 30.0
		lanzables.meter(tipo, 1)
		lanzables.tipo = tipo
		lanzables.lanzar(z.global_position)
		await get_tree().create_timer(3.0).timeout
		print("campo · %s: pierde %d, congelado %.1f (esperado: más de 0, o congelado)" % [tipo, 5000 - z.vida, z.congelado])
		if z.vida == 5000 and z.congelado <= 0.0:
			Captura.fallar("un arrojable (%s) no le hace nada al de los tentáculos" % tipo)
			return
	# en el garaje del reto del día «Sin cuerpo a cuerpo», sin campo: las balas sí le dan
	z.vida = 5000
	Garaje.activo = true
	Garaje.condicion = "cuerpo"
	johnny.coger("pistola")
	johnny.disparar(0.0)
	await get_tree().create_timer(0.6).timeout
	Garaje.activo = false
	Garaje.condicion = ""
	print("campo · con «Sin cuerpo a cuerpo», la pistola: pierde %d (esperado: más de 0)" % (5000 - z.vida))
	if z.vida == 5000:
		Captura.fallar("con «Sin cuerpo a cuerpo» no se puede matar al de los tentáculos")
		return
	print("campo: TODO BIEN")
	get_tree().quit()


# La luz de los tentáculos, que es su aviso (1 ene; lo llama probar_engendro): a oscuras y con luz, los seis alrededor de Johnny a la vez,
# de apagados al golpe y otra vez apagados (captura-tentaculos-carga-<oscuras|luz>-NN.png). Que solo crezca hasta el golpe, que esté a tope
# al darlo, que después se apague, y que no quede ningún aviso rojo en el suelo
func probar_carga(ellos: Array) -> bool:
	var antes := Luz.apagada
	for oscuras in [true, false]:
		Luz.apagada = not oscuras
		Luz.evento = 0.85 if oscuras else 0.0
		for z in ellos:
			while z.estado in ["aviso", "latigazo"]:
				await get_tree().physics_frame
			z.global_position = johnny.global_position + (z.global_position - johnny.global_position).normalized() * 82.0
			z.espera = z.ESPERA
		await get_tree().create_timer(0.1).timeout
		var z0: Node2D = ellos[0]
		var t := 0.0
		var n := 0
		var anterior := 0.0
		var al_golpe := -1.0
		var despues := 1.0
		var toca := [0.03, 0.1, 0.2, 0.28, 0.35, 0.43, 0.5, 0.57, 0.7, 0.88]
		while t < 1.1:
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
			if z0.estado == "latigazo":
				al_golpe = maxf(al_golpe, z0.carga)
				despues = minf(despues, z0.carga)
			elif al_golpe < 0.0 and z0.carga < anterior - 0.001:
				Captura.fallar("la luz de los tentáculos baja antes del golpe")
				return false
			elif al_golpe >= 0.0:
				despues = minf(despues, z0.carga)
			anterior = z0.carga
			for z in ellos:
				for hijo in z.get_children():
					if hijo is Aviso:
						Captura.fallar("el de los tentáculos sigue avisando en rojo")
						return false
			if n < toca.size() and t >= toca[n]:
				await RenderingServer.frame_post_draw
				Captura.foto("captura-tentaculos-carga-%s-%02d.png" % ["oscuras" if oscuras else "luz", n])
				n += 1
		print("tentaculos: carga en el golpe %.2f y después %.2f (esperado: 1.00 y 0.00)" % [al_golpe, despues])
		if al_golpe < 0.99 or despues > 0.08:
			Captura.fallar("la luz de los tentáculos no va con el golpe")
			return false
	Luz.evento = 0.0
	Luz.apagada = antes
	return true


# El inestable (1 ene; lo llama probar_engendro, con los seis ya con la gabardina abierta): que revientan y no dejan cuerpo; el golpe
# (captura-explosivo-golpe-N.png); y a oscuras y con luz, uno de frente y otro de espaldas, del núcleo encendiéndose a la explosión
# morada (captura-explosivo-<oscuras|luz>-<s|n>-NN.png). Y que otra explosión (la de una granada) sigue siendo naranja
func probar_inestable(ellos: Array) -> void:
	await get_tree().create_timer(3.0).timeout
	var enteros := ellos.filter(func(z): return is_instance_valid(z) and z.sprite.visible).size()
	print("explosivo: quedan enteros %d (esperado: 0)" % enteros)
	if enteros > 0:
		Captura.fallar("algún inestable no ha reventado")
		return
	var cuatro: Array = []
	for v in [Vector2(0, -1), Vector2(1, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 1)]:
		var z: Node2D = meter_zombi("explosivo", johnny.position + v.normalized() * 190.0)
		z.dormido = false
		z.velocidad = 1.0
		cuatro.append(z)
	await get_tree().create_timer(0.8).timeout
	for z in cuatro:
		z.recibir_golpe(1, (z.global_position - johnny.global_position).normalized() * 60.0)
	for k in 4:
		await get_tree().create_timer(0.08).timeout
		if k == 0:
			print("explosivo: al golpe, %s (esperado: golpe_...)" % [cuatro.map(func(z): return str(z.sprite.animation))])
		await RenderingServer.frame_post_draw
		Captura.foto("captura-explosivo-golpe-%d.png" % k)
	for z in cuatro:
		z.queue_free()
	await get_tree().create_timer(0.3).timeout
	var antes := Luz.apagada
	for oscuras in [true, false]:
		Luz.apagada = not oscuras
		Luz.evento = 0.85 if oscuras else 0.0
		for lado in {"s": -1.0, "n": 1.0}:
			var y: float = {"s": -1.0, "n": 1.0}[lado]
			var z: Node2D = meter_zombi("explosivo", johnny.position + Vector2(0, 100.0 * y))
			z.dormido = false
			var t := 0.0
			var n := 0
			var abierto := false
			while t < 3.5 and n < 9:
				await get_tree().physics_frame
				t += get_physics_process_delta_time()
				abierto = abierto or z.estado == "mecha"
				if not abierto:
					t = minf(t, 1.0)
					continue
				var toca: float = [1.05, 1.35, 1.5, 1.7, 1.85, 1.95, 2.1, 2.4, 3.0][n]
				if t >= toca:
					await RenderingServer.frame_post_draw
					Captura.foto("captura-explosivo-%s-%s-%02d.png" % ["oscuras" if oscuras else "luz", lado, n])
					n += 1
			if is_instance_valid(z) and z.sprite.visible:
				Captura.fallar("el inestable no revienta")
				return
			await get_tree().create_timer(1.0).timeout
	Luz.evento = 0.0
	Luz.apagada = antes
	var boom: Node2D = load("res://escenas/armas/explosion.tscn").instantiate()
	boom.position = johnny.position + Vector2(200, -60)
	boom.a_johnny = false
	johnny.get_parent().add_child(boom)
	await get_tree().create_timer(0.25).timeout
	await RenderingServer.frame_post_draw
	Captura.foto("captura-explosivo-otra-explosion.png")
	await foto_bestiario("explosivo")
	print("explosivo: TODO BIEN")
	get_tree().quit()


# Los de uniforme (31 dic; lo llama probar_engendro): cuántos salen de cada tipo en 40 plantas bajas de los Apartamentos, que en los
# otros edificios no sale ninguno, y su ficha del bestiario
func probar_uniformado(tipo: String) -> bool:
	for edificio in ["apartamentos", "centro", "torre"]:
		var cuenta := {}
		for k in 40:
			for sitio in Planta.generar(1, edificio).sitios:
				for z in sitio.get("zombis", []):
					cuenta[z.tipo] = cuenta.get(z.tipo, 0) + 1
		print("En 40 plantas de %s: %s" % [edificio, cuenta])
		if edificio == "torre" and tipo in Planta.GENTE_TORRE:   # (el científico sale en los dos)
			continue
		if (cuenta.get(tipo, 0) > 0) != (edificio == "apartamentos"):
			Captura.fallar("%s en %s: %d" % [tipo, edificio, cuenta.get(tipo, 0)])
			return false
	await foto_bestiario(tipo)
	return true


# La ficha de un zombi en el bestiario del ordenador (captura-bestiario-<tipo>.png)
func foto_bestiario(tipo: String) -> void:
	Guardado.cambiar(func(g): g.bestiario = [tipo])
	abrir_ordenador()
	await get_tree().create_timer(0.5, true).timeout
	ordenador.abrir("colecciones", "z_" + tipo)
	await get_tree().create_timer(0.5, true).timeout
	Captura.foto("captura-bestiario-%s.png" % tipo)


# Con "-- --captura --durmiente-fuego": el durmiente de fuego del laboratorio (19 dic; zombi_fuego.tscn), en la sala de pruebas:
# su tamaño (captura-fuego-tamano.png), lanzándole bolas de fuego a Johnny desde los 8 lados (captura-fuego-<lado>-N.png) y lo que
# le quitan, también pegado a él; que apartándose a tiempo no le dan, que la pared las para (captura-fuego-pared-N.png), que el fuego
# no le hace nada, y cayendo
func probar_durmiente_fuego() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no tape las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:   # ni el panel de daño ni las líneas
		await pulsar_y_esperar(KEY_MINUS)
	johnny.modo = "quieto"
	var centro := sala.diana.global_position + Vector2(0, 230)
	johnny.global_position = centro
	johnny.direccion = "s"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	var fila: Array = []
	for i in 3:
		var z: Node2D = meter_zombi(["normal", "vecina", "durmiente_fuego"][i], johnny.position + Vector2(70 + i * 75, 0))
		z.process_mode = Node.PROCESS_MODE_DISABLED
		fila.append(z)
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	Captura.foto("captura-fuego-tamano.png")
	for z in fila:
		z.queue_free()
	await get_tree().create_timer(0.2).timeout
	var fallos: Array = []
	# ── lanzándole bolas a Johnny desde los 8 lados: quieto; pegado a él; y apartándose cuando el otro ya no gira ──
	# (y "lejos", casi a su alcance, solo de lado: hacia arriba y hacia abajo no cabe en la sala)
	for modo in ["quieto", "pegado", "aparta", "lejos"]:
		for i in ([0, 4] if modo == "lejos" else range(8)):
			var lado := Vector2.from_angle(i * PI / 4.0)
			johnny.global_position = centro
			johnny.vida = 100
			johnny.invulnerable = 0.0
			johnny.estados.clear()
			var z: Node2D = meter_zombi("durmiente_fuego", johnny.position - lado * {"pegado": 40.0, "lejos": 440.0}.get(modo, 190.0))
			z.dormido = false
			z.espera = 0.0
			var antes: int = johnny.vida
			var bola: BolaMascara = null
			var pasos := 0
			for paso in 200:
				await get_tree().physics_frame
				if modo == "lejos" and pasos == 0 and z.estado == "andar" and paso > 5:   # (tiene que tirar desde ahí, sin acercarse)
					break
				if modo == "aparta" and (bola or (z.estado == "coger" and z.t_ataque > z.APUNTA)) and pasos < 20:
					johnny.global_position += lado.orthogonal() * 190.0 / 60.0   # (a paso de Johnny)
				if not is_instance_valid(bola):
					if pasos > 0:   # (ya ha reventado)
						break
					for n in get_tree().get_nodes_in_group("balas_zombi"):
						if n is BolaMascara:
							bola = n
					continue
				pasos += 1
				if modo in ["quieto", "lejos"] and (pasos in [2, 8, 20] or (bola.reventando and bola.t < 0.1)):
					await RenderingServer.frame_post_draw
					Captura.foto("captura-fuego-%s%s-%s.png" % ["lejos-" if modo == "lejos" else "", z.direccion, "estallido" if bola.reventando else str(pasos)])
			print("Fuego · %s hacia %s: la bola dura %d pasos, quita %d · arde %s" % [modo, z.direccion, pasos, antes - johnny.vida,
				johnny.estados.has("fuego")])
			if pasos == 0 or (johnny.vida < antes) == (modo == "aparta") or johnny.estados.has("fuego") == (modo == "aparta"):
				fallos.append("%s %s" % [z.direccion, modo])
			z.queue_free()
			for n in get_tree().get_nodes_in_group("balas_zombi"):
				n.queue_free()
			await get_tree().physics_frame
	# ── la pared para la bola: cerca de la de la derecha, hacia ella; y con la máscara metida en la pared, también ──
	johnny.invencible = true
	johnny.global_position = centro
	await get_tree().physics_frame
	var rayo := PhysicsRayQueryParameters2D.create(centro + Vector2(60, 0), centro + Vector2(2000, 0), 1)
	var pared: Vector2 = get_world_2d().direct_space_state.intersect_ray(rayo).get("position", centro)
	johnny.global_position = pared - Vector2(230, 0)
	for lejos in [90.0, 24.0]:
		var z2: Node2D = meter_zombi("durmiente_fuego", pared - Vector2(lejos, 0))
		z2.process_mode = Node.PROCESS_MODE_DISABLED
		z2.direccion = "e"
		z2.angulo = 0.0
		z2.sprite.play("ataque_e")
		z2.sprite.pause()
		z2.sprite.frame = z2.SOPLA
		await get_tree().physics_frame
		z2.escupir(null)
		var de_pared: BolaMascara = get_tree().get_nodes_in_group("balas_zombi").filter(func(n): return n is BolaMascara)[0]
		for paso in 60:
			await get_tree().physics_frame
			if de_pared.reventando:
				break
		print("Fuego · contra la pared, a %.0f: revienta %s, a %.0f de ella (esperado: true, entre 0 y 30)" % [lejos,
			de_pared.reventando, pared.x - de_pared.global_position.x])
		if not de_pared.reventando or pared.x - de_pared.global_position.x < 0.0 or pared.x - de_pared.global_position.x > 30.0:
			fallos.append("pared a %.0f" % lejos)
		await get_tree().create_timer(0.08).timeout
		await RenderingServer.frame_post_draw
		Captura.foto("captura-fuego-pared-%.0f.png" % lejos)
		z2.queue_free()
		await get_tree().create_timer(0.5).timeout
	# ── el fuego no le hace nada, y cae ──
	johnny.global_position = centro
	var z3: Node2D = meter_zombi("durmiente_fuego", centro + Vector2(110, -20))
	z3.dormido = false
	z3.espera = 9.0
	z3.prender()
	for k in 60:
		z3.pisar({"fuego": {}})
		await get_tree().physics_frame
	print("Fuego · vida tras pisar fuego un segundo: %d de %d" % [z3.vida, z3.vida_max])
	if z3.vida < z3.vida_max or z3.arder_t > 0.0:
		fallos.append("se quema")
	z3.recibir_golpe(999, Vector2(100, 0))
	for k in 12:
		await get_tree().create_timer(0.3 if k < 8 else 1.5).timeout
		await RenderingServer.frame_post_draw
		Captura.foto("captura-fuego-cae-%02d.png" % k)
	# ── a oscuras, en el laboratorio de la torre (con --edificio torre) ──
	if edificio == "torre":
		var sitio: Dictionary = await ir_a_departamento("laboratorio")
		var cuarto: Dictionary = sitio.apt.salas.filter(func(s): return s.uso == "tienda")[0]   # (producción)
		var medio := Vector2(cuarto.c0 + 10, cuarto.f0 + 11) * 32.0
		johnny.global_position = mapa.suelo_cerca(medio)
		johnny.get_node("Camara").reset_smoothing()
		for v in [Vector2(150, 90), Vector2(0, -110)]:
			var z: Node2D = meter_zombi("durmiente_fuego", johnny.global_position + v)
			z.dormido = false
		for k in 56:   # (a 10 por segundo, para un GIF: lanzarla con --fixed-fps 60 delante del --)
			if k == 46:
				for z in get_tree().get_nodes_in_group("zombis"):
					z.recibir_golpe(999, Vector2(60, 0))
			for paso in 6:
				await get_tree().physics_frame
			await RenderingServer.frame_post_draw
			Captura.foto("captura-fuego-laboratorio-%02d.png" % k)
	if not fallos.is_empty():
		Captura.fallar("durmiente de fuego: %s" % [fallos])
		return
	print("Fuego: TODO BIEN")
	get_tree().quit()


# Con "-- --captura --edificio torre --sala-entera": la Sala de especímenes entera, con la puerta abajo y con la puerta
# arriba, antes y después de que revienten los tanques (el durmiente grande ya fuera): captura-sala-<lado>-antes.png y
# captura-sala-<lado>-despues.png, y antes, con la penumbra del juego: captura-sala-<lado>-oscuras.png
func probar_sala_entera() -> void:
	for num in [1, 2, 3]:
		var pl: Dictionary = Planta.generar(num, edificio, jefe_de(num))
		for sit in pl.sitios:
			if sit.tipo == "pasillo":
				var xs: Array = sit.salidas.filter(func(q): return q.dir == "arriba").map(func(q): return [q.tipo, q.en])
				var ws: Array = sit.escaparates.map(func(q): return q.x)
				print("PASILLO planta %d: ancho %s; salidas arriba %s; cristaleras %s" % [num, sit.ancho, xs, ws])
	Planta.departamento_forzado = "especimenes"
	for lado in ["abajo", "arriba"]:
		var sitio := await ir_a_departamento("especimenes", lado)
		if sitio.is_empty():
			continue
		var e: Node = peligro_de("especimenes")
		johnny.invencible = true
		print("Sala entera (%s): Johnny en %s, sala %s x %s" % [lado, johnny.position, sitio.ancho, sitio.alto])
		for sal in sitio.salidas:
			print("Sala entera (%s): puerta en %s (%s)" % [lado, sal.en, sal.dir])
		for m in mapa.muebles:
			if m.datos.tipo == "armariodatos":
				print("Sala entera (%s): armario en x=%s" % [lado, m.position.x])
			if m.datos.tipo in ["panelmandos", "panelmandos_detras", "tanque_ancho"]:
				print("Sala entera (%s): %s en x=%s, ancho %s (centro %s)" % [lado, m.datos.tipo, m.position.x, m.datos.get("len", 0), m.position.x])
		for tw in get_tree().get_processed_tweens():   # (el viaje de la cámara hasta el científico, que si no desencuadra la foto)
			tw.kill()
		await get_tree().create_timer(1.5).timeout
		print("Sala entera (%s): puerta cerrada %s, limpio %s, puertas abiertas %s" % [lado, cerrada, sitio.limpio, mapa.puertas.map(func(p): return p.abierta)])
		sitio["arriba_extra"] = 140.0   # (la sala entera, con la pared que sube por encima de la de arriba)
		await foto_entera(sitio, "captura-sala-%s-antes.png" % lado)
		await foto_entera(sitio, "captura-sala-%s-oscuras.png" % lado, true)   # (9 dic: con la penumbra del juego, lo que luce)
		var t := 0.0
		while not e.datos.hecho and t < 15.0:
			await get_tree().create_timer(0.2).timeout
			t += 0.2
		await get_tree().create_timer(1.5).timeout
		await foto_entera(sitio, "captura-sala-%s-despues.png" % lado)
	Planta.departamento_forzado = ""
	get_tree().quit()


# Con "-- --captura --boca-gatling" (7 dic): la gatling disparando hacia los 8 lados, con Johnny quieto en la sala de pruebas: una
# foto en el primer disparo de cada dirección (captura-boca-<dir>.png) para ver que el fogonazo y la bala salen por la boca del
# cañón, y en la terminal dónde sale (Johnny, boca de la tabla y salida real)
func probar_boca_gatling() -> void:
	await pulsar_y_esperar(KEY_F9)
	await get_tree().create_timer(0.5).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	llevar_arma("gatling", 0, true, true, 9999)
	johnny.municion["cinta"] = 5000
	johnny.balas = johnny.base("gatling").cargador
	johnny.modo = "quieto"
	johnny.invencible = true
	var dirs := ["e", "se", "s", "so", "o", "no", "n", "ne"]
	for k in 8:
		var ang := k * PI / 4.0
		var antes: int = johnny.disparos
		var t := 0.0
		while johnny.disparos < antes + 3 and t < 3.0:
			johnny.intentar_atacar(ang)
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
		await RenderingServer.frame_post_draw
		Captura.foto("captura-boca-%s.png" % dirs[k])
		print("Boca gatling %s: Johnny mira %s (esperado %s), boca de la tabla %s" % [dirs[k], johnny.direccion, dirs[k], Armas.datos("gatling").boca[johnny.direccion]])
		await get_tree().create_timer(0.4).timeout
	get_tree().quit()


# Con "-- --captura --gigante": el durmiente grande de la Sala de especímenes (6 dic, zombi_gigante.gd). En la sala de
# pruebas, con Johnny quieto e invencible: primero su tamaño (al lado del vecino, el gordo y el de las uñas:
# captura-gigante-tamano.png); luego uno pegado a Johnny que le suelta el puñetazo (el aviso rojo y el golpe: fotos
# captura-gigante-puno-N.png; esperado: aviso_puno, puno, y un golpe a Johnny); otro lejos que salta (en el aire, sin
# poder pegarle, y al caer; captura-gigante-salto-N.png); y las ampollas: un tiro le quita vida y salpica ácido hacia
# Johnny, con su charco (captura-gigante-acido.png)
func probar_gigante() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:
		await pulsar_y_esperar(KEY_MINUS)
	johnny.modo = "quieto"
	johnny.invencible = true
	var sitio: Vector2 = sala.diana.global_position + Vector2(0, 230)
	johnny.global_position = sitio
	johnny.direccion = "s"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	# ── el tamaño: en fila, todos de frente ──
	var fila: Array = []
	var tipos := ["normal", "venenoso", "unas", "gigante"]
	for i in tipos.size():
		var z: Node2D = meter_zombi(tipos[i], sitio + Vector2(70 + i * 100, 0))
		z.process_mode = Node.PROCESS_MODE_DISABLED
		fila.append(z)
	for z in fila:
		for hijo in z.get_children():
			if hijo is CanvasItem and hijo != z.sprite:
				hijo.visible = false
		z.sprite.process_mode = Node.PROCESS_MODE_ALWAYS
		z.sprite.play("quieto_s" if z.sprite.sprite_frames.has_animation("quieto_s") else "reposo_s")
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	Captura.foto("captura-gigante-tamano.png")
	for z in fila:
		z.queue_free()
	await get_tree().create_timer(0.2).timeout
	# ── el puñetazo ──
	var g: Node2D = meter_zombi("gigante", sitio + Vector2(90, -20))
	g.espera_salto = 99.0   # (solo el puñetazo)
	var estados: Array = []
	var golpes := 0
	var fotos := 0
	for paso in 300:   # 5 s
		await get_tree().physics_frame
		if estados.is_empty() or estados[-1] != g.estado:
			estados.append(g.estado)
		if johnny.invulnerable > 0.0:
			golpes += 1
			johnny.invulnerable = 0.0
		johnny.global_position = sitio
		if fotos < 4 and ((g.estado == "aviso_puno" and g.t > 0.5 and fotos == 0) or (g.estado == "puno" and g.t > 0.12 and fotos == 1)
				or (g.estado == "puno" and g.t > 0.35 and fotos == 2)):
			fotos += 1
			await RenderingServer.frame_post_draw
			Captura.foto("captura-gigante-puno-%d.png" % fotos)
	print("Gigante, puñetazo: estados %s, golpes a Johnny %d (esperado: andar, aviso_puno, puno..., y al menos 1 golpe)" % [estados, golpes])
	g.queue_free()
	await get_tree().create_timer(0.2).timeout
	# ── el salto ──
	g = meter_zombi("gigante", sitio + Vector2(380, -60))
	g.espera_salto = 0.0
	g.espera_puno = 99.0
	estados = []
	golpes = 0
	fotos = 0
	var en_aire := 0.0
	for paso in 360:   # 6 s
		await get_tree().physics_frame
		if estados.is_empty() or estados[-1] != g.estado:
			estados.append(g.estado)
		if g.estado == "salto":
			en_aire += 1.0 / 60.0
		if johnny.invulnerable > 0.0:
			golpes += 1
			johnny.invulnerable = 0.0
		johnny.global_position = sitio
		if fotos < 3 and ((g.estado == "agacharse" and g.t > 0.3 and fotos == 0) or (g.estado == "salto" and g.t > 0.4 and fotos == 1)
				or (g.estado == "aterrizar" and g.t > 0.1 and fotos == 2)):
			fotos += 1
			await RenderingServer.frame_post_draw
			Captura.foto("captura-gigante-salto-%d.png" % fotos)
	print("Gigante, salto: estados %s, %.1f s en el aire (esperado: ~0,9), golpes a Johnny %d" % [estados, en_aire, golpes])
	g.queue_free()
	await get_tree().create_timer(0.2).timeout
	# ── aturdido (y luego congelado) en pleno salto: cae igual y vuelve a chocar (21 dic: atravesaba las paredes) ──
	for como in ["aturdido", "congelado"]:
		g = meter_zombi("gigante", sitio + Vector2(380, -60))
		g.espera_salto = 0.0
		g.espera_puno = 99.0
		estados = []
		var parado := false
		for paso in 360:
			await get_tree().physics_frame
			johnny.global_position = sitio
			johnny.invulnerable = 0.0
			if estados.is_empty() or estados[-1] != g.estado:
				estados.append(g.estado)
				if g.estado == "aterrizar":
					g.espera_salto = 99.0
			if g.estado == "salto" and g.t > 0.3 and not g.has_meta("dado"):
				g.set_meta("dado", true)
				if como == "aturdido":
					ArmasCreadas.aturdir(g, 1.5)
				else:
					g.congelar(1.5)
			parado = parado or (g.estado == "andar" and g.aturdido > 0.0 and "aterrizar" in estados)
		var choca: bool = not g.get_node("Choque").disabled
		print("Gigante, %s en el aire: estados %s, parado al caer %s, vuelve a chocar %s (esperado: aterriza, true y true)" % [como, estados, parado, choca])
		if not "aterrizar" in estados or not parado or not choca:
			Captura.fallar("el gigante, %s en pleno salto, no cae bien" % como)
			return
		g.queue_free()
		await get_tree().create_timer(0.2).timeout
	# ── las ampollas ──
	g = meter_zombi("gigante", sitio + Vector2(0, -190))
	g.process_mode = Node.PROCESS_MODE_DISABLED
	var charcos_antes := get_tree().get_nodes_in_group("charcos").size()
	var vida_antes: int = g.vida
	g.process_mode = Node.PROCESS_MODE_INHERIT
	g.recibir_golpe(5, Vector2(0, 100))
	await get_tree().create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	Captura.foto("captura-gigante-acido-1.png")
	await get_tree().create_timer(0.9).timeout
	Captura.foto("captura-gigante-acido-2.png")
	print("Gigante, ampollas: vida %d -> %d; charcos %d -> %d (esperado: menos vida y un charco más)" % [vida_antes, g.vida,
		charcos_antes, get_tree().get_nodes_in_group("charcos").size()])
	g.herir(9999.0)
	for k in 3:   # (cayendo, y en el suelo: captura-gigante-muerto-N.png)
		await get_tree().create_timer(0.35 if k < 2 else 1.5).timeout
		await RenderingServer.frame_post_draw
		Captura.foto("captura-gigante-muerto-%d.png" % (k + 1))
	print("Gigante, muerte: animación %s (esperado: muerte_*)" % g.sprite.animation)
	get_tree().quit()


# Con "--captura --edificio torre --llegada": la primera llegada a Torre Velaria (llegada_torre.gd), entera y sola, con
# fotos de cada momento (captura-llegada-*.png). Johnny, una vez suelto, ataca solo (el disparo asistido de las pruebas);
# si a los 45 s aún queda alguien en pie, se le tumba para ver el final. Luego se cierra
# (16 dic) Abandonar la partida en plena cinemática de la llegada a la torre, con la fila andando hacia la escalera de incendios:
# la partida se va sin errores (antes, get_tree() era null en llegada_torre.gd y el juego se paraba en negro: partida.gd,
# ir_al_menu) y la prueba se cierra sola al momento (lo apunta el árbol, que la partida ya no está)
func probar_abandonar_llegada() -> void:
	llegada.jugar()
	await hasta_que(func(): return llegada.elites.size() >= 6, 15.0)
	await get_tree().create_timer(9.0).timeout
	var escena := get_tree()
	escena.create_timer(1.5, true, false, true).timeout.connect(escena.quit)
	print("Abandonar en la llegada: se abandona en %s con la fila andando %s (esperado: true)" % [
		Planta.nombre_de_sitio(mapa.sitio), llegada.en_cinematica])
	terminar(false, true)


func probar_llegada_torre() -> void:
	print("Llegada: empieza en %s (esperado: la azotea), Johnny esposado %s, tarjeta %s (esperado: true, false)" % [
		Planta.nombre_de_sitio(mapa.sitio), johnny.esposado, tiene_tarjeta()])
	llegada.jugar()
	await get_tree().create_timer(3.0).timeout
	Captura.foto("captura-llegada-1-helicoptero.png")
	await hasta_que(func(): return llegada.elites.size() >= 6, 15.0)
	await get_tree().create_timer(1.5).timeout
	Captura.foto("captura-llegada-2-bajan.png")
	await get_tree().create_timer(1.6).timeout
	Captura.foto("captura-llegada-3-no-te-muevas.png")
	await get_tree().create_timer(5.5).timeout
	Captura.foto("captura-llegada-4-escalera.png")
	await hasta_que(func(): return not mapa.sitio.get("azotea", false), 20.0)
	print("Llegada: ya en %s (esperado: Planta 14), élites %d (esperado: 6), azotea vista %s (esperado: true)" % [
		Planta.nombre_de(planta), llegada.elites.size(), Guardado.cargar().llegada_azotea])
	await get_tree().create_timer(2.0).timeout
	Captura.foto("captura-llegada-5-ni-una-tonteria.png")
	await get_tree().create_timer(3.4).timeout
	Captura.foto("captura-llegada-6-alarma.png")
	await hasta_que(func(): return llegada.elites[0].modo == "combate", 15.0)
	await get_tree().create_timer(0.5).timeout
	Captura.foto("captura-llegada-7-disparad.png")
	await hasta_que(func(): return llegada.soltado, 60.0)
	print("Llegada: cae la primera élite; Johnny esposado %s (esperado: true), vida %d/%d" % [johnny.esposado, johnny.vida,
		johnny.vida_tope()])
	await get_tree().create_timer(0.35).timeout
	Captura.foto("captura-llegada-8-llave.png")
	await hasta_que(func(): return llegada.liberado, 10.0)
	await get_tree().create_timer(0.5).timeout
	Captura.foto("captura-llegada-9-libre.png")
	await get_tree().create_timer(1.5).timeout
	print("Llegada: suelto %s; lleva %s (esperado: mp5 y bate, Normal); élites en pie %d; vecinos %d" % [llegada.liberado,
		johnny.huecos, llegada.elites.filter(func(e): return e.estado != "muerto").size(),
		get_tree().get_nodes_in_group("zombis").filter(func(z): return not z.is_in_group("elites")).size()])
	print("Llegada: la MP5 con %d balas en el cargador y reserva %s (esperado: solo el cargador, reserva vacía)" % [
		johnny.balas, johnny.municion])
	print("Llegada: skin «%s», guardada «%s» (esperado: ninguna, «» y «», hasta la taquilla; se empezó con la del portero)" % [
		johnny.skin, Guardado.cargar().skin])
	# Johnny, quieto detrás: mientras quede una élite en pie, la horda va a por ellas, no a por él
	await hasta_que(func(): return llegada.elites.all(func(e): return e.estado == "muerto"), 30.0)
	print("Llegada: élites en pie %d; Johnny, vida %d/%d (esperado: entera, nadie va a por él mientras haya élites)" % [
		llegada.elites.filter(func(e): return e.estado != "muerto").size(), johnny.vida, johnny.vida_tope()])
	johnny.invulnerable = 999.0   # (en la prueba no se mueve: que aguante hasta el final)
	await hasta_que(func(): return llegada.acabado, 45.0)
	if not llegada.acabado:
		print("Llegada: a los 45 s quedan %d en pie: se les tumba" % get_tree().get_nodes_in_group("zombis").size())
		for z in get_tree().get_nodes_in_group("zombis"):
			z.recibir_golpe(9999, Vector2.ZERO)
		await hasta_que(func(): return llegada.acabado, 5.0)
	await get_tree().create_timer(1.6).timeout
	Captura.foto("captura-llegada-10-tarjeta.png")
	print("Llegada: acabada %s, guardado llegada_torre %s (esperado: true), tarjeta en el suelo %s, Johnny vivo %s" % [
		llegada.acabado, Guardado.cargar().llegada_torre, planta.llave.get("sitio", -1) == aqui, johnny.vivo])
	# (19 dic, el dueño) la alarma ya no se apaga: ni al acabar ni al entrar en una sala y volver al pasillo
	var sigue := func():
		return get_tree().get_nodes_in_group("neon_torre").all(func(n): return n.alarma and n.suena) \
			and Time.get_ticks_msec() - int(Sonido.ultimo.get("alarma_torre", -9999)) < 2500
	var al_acabar: bool = sigue.call()
	await montar(1, 0, false)
	await get_tree().create_timer(0.5, true).timeout
	await montar(0, 0, false)
	await get_tree().create_timer(2.0, true).timeout
	print("Llegada: la alarma sigue al acabar %s y al volver al pasillo %s, oscuridad %.2f (esperado: true, true y 0.80)" % [al_acabar,
		sigue.call(), luz.nivel])
	get_tree().get_first_node_in_group("neon_torre").tiempo = 0.0
	await get_tree().create_timer(0.2, true).timeout
	Captura.foto("captura-llegada-11-alarma-sigue.png")
	get_tree().quit()


# Espera a que se cumpla algo, como mucho "tope" segundos
func hasta_que(cond: Callable, tope: float) -> void:
	var t := 0.0
	while t < tope and not cond.call():
		await get_tree().create_timer(0.1).timeout
		t += 0.1


# --camara-abajo: Johnny anda a la derecha por el medio de un piso y luego pegado a su pared de abajo, y en cada
# fotograma se apunta dónde cae, en píxeles de la pantalla, el mapa (el origen del lienzo) y Johnny. Andando de lado,
# el mapa ha de correr siempre hacia el mismo lado y Johnny no ha de subir ni bajar: si no, vibra. Se mira con la
# ventana de un ordenador con barra de tareas (1920×1009, la escala de verdad del juego: ×1,5)
func probar_camara_abajo() -> void:
	johnny.vida = 9999
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(int(Captura.dato("--ancho", "1920")), int(Captura.dato("--alto", "1009"))))
	await get_tree().create_timer(0.3).timeout
	Pantalla.ajustar_escala()
	var escala := get_window().content_scale_factor
	var piso := eventos.piso(false)
	for i in range(1, planta.sitios.size()):   # el piso más ancho: que la cámara tenga que correr de lado
		var s: Dictionary = planta.sitios[i]
		if s.has("apt") and s.tipo != "jefe" and not s.tipo in ["viviendas", "mantenimiento"] and s.ancho > planta.sitios[piso].ancho:
			piso = i
	var sitio: Dictionary = planta.sitios[piso]
	await montar(piso, 0, false)
	await get_tree().create_timer(0.3).timeout
	print("Cámara abajo · piso de %d×%d" % [sitio.ancho, sitio.alto])
	print("Cámara abajo · ventana %s, ×%.3f, se ve %s" % [get_window().size, escala, get_viewport_rect().size])
	var camara: Camera2D = johnny.get_node("Camara")
	var tramo := func(nombre: String, y: float, bajar: bool, tecla := "derecha", x := -1.0) -> void:
		johnny.position = Vector2(sitio.ancho * 0.4 if x < 0.0 else x, y)
		johnny.reset_physics_interpolation()
		camara.reset_smoothing()
		if bajar:   # contra la pared de abajo
			Input.action_press("abajo")
			await get_tree().create_timer(1.2).timeout
			if "--suelto" in OS.get_cmdline_user_args():   # (de lado sin seguir empujando hacia abajo)
				Input.action_release("abajo")
		await get_tree().create_timer(0.5).timeout
		Input.action_press(tecla)
		await get_tree().create_timer(0.8 if tecla == "derecha" else 0.05).timeout   # (que la cámara coja el paso)
		var mapa_x: Array = []
		var mapa_y: Array = []
		var johnny_y: Array = []
		var centro_y: Array = []
		var ms: Array = []
		var reloj := Time.get_ticks_usec()
		for i in 120:
			await RenderingServer.frame_pre_draw   # (justo antes de dibujar: lo que se ve de verdad)
			var o := get_viewport().canvas_transform.origin * escala
			mapa_x.append(roundi(o.x))
			mapa_y.append(get_viewport().canvas_transform.origin.y)
			johnny_y.append(snappedf(johnny.get_global_transform_with_canvas().origin.y * escala, 0.01))
			centro_y.append(snappedf(camara.get_screen_center_position().y, 0.01))
			ms.append(snappedf((Time.get_ticks_usec() - reloj) / 1000.0, 0.1))
			reloj = Time.get_ticks_usec()
			if i < 40:   # unas cuantas imágenes seguidas, tal cual se ven (para compararlas con tools: ¿se mueve el mapa en vertical?)
				get_viewport().get_texture().get_image().save_png("res://capturas/camara-%s-%02d.png" % [nombre.replace(" ", "-"), i])
		Input.action_release(tecla)
		Input.action_release("abajo")
		var atras := 0
		for i in range(1, mapa_x.size()):
			if mapa_x[i] > mapa_x[i - 1]:
				atras += 1
		var sube_baja := 0
		for i in range(1, mapa_y.size()):
			if roundi(mapa_y[i]) != roundi(mapa_y[i - 1]) or roundi(johnny_y[i]) != roundi(johnny_y[i - 1]):
				sube_baja += 1
		print("Cámara abajo · %s: Johnny en y %.2f (límite de abajo %d), %d fps · de 120 fotogramas, %d con el mapa hacia atrás y %d con el mapa o Johnny subiendo o bajando un píxel (esperado: 0 y 0)" % [
			nombre, johnny.position.y, camara.limit_bottom, Engine.get_frames_per_second(), atras, sube_baja])
		var distintos := func(lista: Array) -> Array:
			var d := []
			for v in lista:
				if d.is_empty() or d[-1] != v:
					d.append(v)
			return d
		print("Cámara abajo · %s, distintos: mapa y %s · Johnny y %s · centro y %s" % [nombre, distintos.call(mapa_y), distintos.call(johnny_y), distintos.call(centro_y)])
		print("Cámara abajo · %s, mapa x (px): %s" % [nombre, mapa_x.slice(0, 50)])
		print("Cámara abajo · %s, Johnny x al acabar %.1f · ms por fotograma: %s" % [nombre, johnny.position.x, ms.slice(12)])
		print("Cámara abajo · %s, mapa y (px): %s" % [nombre, mapa_y.slice(0, 50)])
		print("Cámara abajo · %s, Johnny y (px): %s" % [nombre, johnny_y.slice(0, 50)])
		print("Cámara abajo · %s, centro de la cámara y: %s" % [nombre, centro_y.slice(0, 50)])
	# un sitio pegado a la pared de abajo con 300 unidades libres a la derecha
	var abajo := Vector2(sitio.ancho * 0.4, sitio.alto - 70.0)
	for x in range(96, int(sitio.ancho) - 400, 16):
		for y in range(int(sitio.alto) - 30, int(sitio.alto) - 200, -2):
			var t := Transform2D(0.0, Vector2(x, y))
			if not johnny.test_move(t, Vector2(0, -1)) and not johnny.test_move(t, Vector2(300, 0)) and johnny.test_move(t, Vector2(0, 4)):
				abajo = Vector2(x, y)
				break
		if abajo.x == x:
			break
	print("Cámara abajo · sitio libre abajo: %s" % abajo)
	# los cadáveres: los zombis del piso, tumbados en fila por donde va a andar Johnny, abajo (el dueño lo nota al pisarlos)
	var zombis := get_tree().get_nodes_in_group("zombis")
	for i in zombis.size():
		var z: Node2D = zombis[i]
		if i < 6:
			z.global_position = abajo + Vector2(70 + i * 26, -6 + (i % 2) * 10)
			z.recibir_golpe(z.vida, Vector2.ZERO)   # (justo lo que le queda: cae entero, sin reventar)
		else:
			z.queue_free()
	await get_tree().create_timer(1.5).timeout
	for z in zombis.slice(0, 6):
		if is_instance_valid(z):
			print("Cámara abajo · cadáver en %s, %s, se ve %s" % [z.global_position.round(), z.estado, z.sprite.visible])
	await tramo.call("por el medio", sitio.alto * 0.5, false)
	Captura.foto("captura-camara-medio.png")
	await tramo.call("por abajo", abajo.y, true, "derecha", abajo.x)
	Captura.foto("captura-camara-abajo.png")
	await tramo.call("bajando", abajo.y - 260.0, false, "abajo", abajo.x)
	await tramo.call("quieto abajo", abajo.y, true, "abajo", abajo.x)
	get_tree().quit()


# Con "-- --captura --edificio torre --rata" (20 dic): la rata topo del animalario (zombi_rata.gd), en su sala de colonias. Su
# tamaño al lado de Johnny y del vecino (captura-rata-tamano.png); un ataque entero con Johnny quieto, con una foto de cada
# parte (captura-rata-<parte>.png) y que muerde; apartándose mientras tiembla el suelo, que no; que bajo tierra no se le puede
# hacer nada y olisqueando sí; cinco a la vez, que nunca atacan más de las que toca ("turnos") ni se meten en una pared; y cómo caen. Con
# "--gif", además, fotos seguidas del ataque (captura-rata-gif-NNN.png)
func probar_rata() -> void:
	Planta.departamento_forzado = "animalario"
	var sitio := await ir_a_departamento("animalario", "abajo")
	Planta.departamento_forzado = ""
	if sitio.is_empty():
		print("ERROR DE LA PRUEBA: no sale el animalario")
		get_tree().quit()
		return
	for z in get_tree().get_nodes_in_group("zombis") + get_tree().get_nodes_in_group("aliados"):
		z.queue_free()
	var colonias: Dictionary = sitio.apt.salas.filter(func(s): return s.uso == "tienda")[0]
	var centro: Vector2 = mapa.suelo_cerca(colonias.centro + Vector2(30, -120))
	Luz.apagada = true   # (sin la penumbra, para que se vea todo; una foto del grupo, con ella)
	johnny.modo = "quieto"
	johnny.global_position = centro
	johnny.direccion = "s"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.5).timeout
	var fila: Array = []
	for i in 4:
		var z: Node2D = meter_zombi(["normal", "rata", "rata", "rata"][i], johnny.position + Vector2([-65, 75, 160, 245][i], 0))
		z.process_mode = Node.PROCESS_MODE_DISABLED
		z.sprite.play("reposo_" + ["s", "s", "e", "ne"][i])
		for hijo in z.get_children():   # (parado así, la barra de vida y lo demás no se ponen en su sitio: solo el dibujo)
			if hijo is CanvasItem and not hijo in [z.sprite, z.get_node("Sombra")]:
				hijo.visible = false
		fila.append(z)
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	Captura.foto("captura-rata-tamano.png")
	for z in fila:
		z.queue_free()
	await get_tree().create_timer(0.2).timeout
	# ── un ataque entero: quieto (muerde), apartándose (no) y pegándole ──
	var gif := "--gif" in OS.get_cmdline_user_args()
	var cuantas_gif := 0
	for aparta in [false, true]:
		var rata: Node2D = meter_zombi("rata", centro + Vector2(230, 10))
		rata.vida_max = 60
		rata.vida = 60
		rata.espera = 0.3
		johnny.vida = 100
		johnny.global_position = centro
		var partes: Array = []
		var golpes := 0
		var bajo_dano := 0
		var fuera_dano := 0
		for paso in 600:
			await get_tree().physics_frame
			if not aparta and gif and paso % 5 == 0:
				await RenderingServer.frame_post_draw
				Captura.foto("captura-rata-gif-%03d.png" % cuantas_gif)
				cuantas_gif += 1
			if partes.is_empty() or partes[-1] != rata.estado:
				partes.append(rata.estado)
			if rata.t > 0.25 and not aparta and rata.estado in rata.PROPIOS and not rata.has_meta(rata.estado):
				rata.set_meta(rata.estado, true)
				await RenderingServer.frame_post_draw
				Captura.foto("captura-rata-%s.png" % rata.estado)
			if johnny.invulnerable > 0.0:
				golpes += 1
				johnny.invulnerable = 0.0
			johnny.global_position = centro + (Vector2(-120, 0) if aparta and rata.estado in ["temblor", "salir", "olisquear"] else Vector2.ZERO)
			var antes: int = rata.vida
			if rata.estado == "bajo":
				rata.recibir_golpe(5, Vector2.RIGHT * 100.0)
				rata.herir(5.0)
				bajo_dano += antes - rata.vida
			if aparta and rata.estado == "olisquear" and rata.t > 0.5:
				rata.recibir_golpe(5, Vector2.RIGHT * 100.0)
				fuera_dano += antes - rata.vida
				await get_tree().create_timer(0.15).timeout
				Captura.foto("captura-rata-golpe.png")
				break
			if rata.estado == "andar" and partes.size() > 2:
				break
		print("Rata (%s): %s; muerde %d (esperado: %d); bajo tierra le quitan %d (esperado: 0); olisqueando, %d%s" % [
			"se aparta" if aparta else "quieto", partes, golpes, 0 if aparta else 1, bajo_dano, fuera_dano, " (esperado: 5)" if aparta else ""])
		rata.queue_free()
		await get_tree().create_timer(0.2).timeout
	# ── el aviso: la tierra removida (22 dic), al empezar, a medias y al rojo; con luz, en la penumbra y con la alarma ──
	for luz in ["luz", "penumbra", "alarma"]:
		Luz.apagada = luz == "luz"
		if luz == "alarma":
			peligro_de("terrario").poner_alarma(true)
		await get_tree().create_timer(0.6).timeout
		var rata: Node2D = meter_zombi("rata", centro + Vector2(10, 14))
		for n in get_tree().get_nodes_in_group("tierra_topo"):
			n.queue_free()
		johnny.vida = 100
		rata.brotar("temblor")
		var hechas := 0
		while is_instance_valid(rata) and rata.estado == "temblor":
			await get_tree().physics_frame
			if hechas < 3 and rata.t >= [0.15, 0.36, 0.54][hechas]:
				hechas += 1
				await RenderingServer.frame_post_draw
				Captura.foto("captura-rata-aviso-%s-%d.png" % [luz, hechas])
		var aviso_: Node = rata.get_node_or_null("Aviso")
		print("Rata, el aviso (%s): %d fotos (esperado: 3); el círculo, sin pintar %s y para el bot %s (esperado: true las dos)" % [
			luz, hechas, aviso_ != null and aviso_.oculto, aviso_ != null and aviso_.largo == rata.mordisco])
		rata.queue_free()
	peligro_de("terrario").poner_alarma(false)
	Luz.apagada = true
	await get_tree().create_timer(1.5).timeout
	print("Rata, avisos que quedan al rato: %d (esperado: 0)" % get_tree().get_nodes_in_group("suelo_topo").size())
	# ── cinco a la vez, 14 s ──
	johnny.global_position = centro
	johnny.vida = 100
	var grupo: Array = []
	for i in 5:
		var donde: Vector2 = centro + Vector2.from_angle(TAU * i / 5.0) * 210.0
		grupo.append(meter_zombi("rata", mapa.suelo_cerca(donde)))
	var mas := 0
	var golpes_grupo := 0
	var en_pared := 0
	var atacaron := {}
	for paso in 840:
		await get_tree().physics_frame
		mas = maxi(mas, grupo[0].atacando())
		for z in grupo:
			if mapa.zona_en(z.global_position) < 0:
				en_pared += 1
				print("Rata en una pared: %s, %s" % [z.estado, z.global_position])
			if z.estado == "bajo":
				atacaron[z] = true
		if johnny.invulnerable > 0.0:
			golpes_grupo += 1
			johnny.invulnerable = 0.0
		johnny.vida = 100
		johnny.global_position = centro
		Luz.apagada = not paso in range(300, 331)
		if paso in [150, 330, 510]:
			await RenderingServer.frame_post_draw
			Captura.foto("captura-rata-grupo-%d.png" % paso)
	print("Ratas en grupo: atacando a la vez, como mucho %d (esperado: 4); han atacado %d de 5; mordiscos en 14 s, %d; en una pared, %d (esperado: 0)" % [
		mas, atacaron.size(), golpes_grupo, en_pared])
	# ── y cómo caen ──
	for z in grupo:
		if z.bajo_tierra:
			z.salir_a_la_luz()
		z.recibir_golpe(999, Vector2.RIGHT * 120.0)
	await get_tree().create_timer(0.25).timeout
	Captura.foto("captura-rata-cayendo.png")
	await get_tree().create_timer(1.5).timeout
	Captura.foto("captura-rata-muertas.png")
	print("Ratas muertas: %d de 5; siguen contando %d (esperado: 0)" % [grupo.filter(func(z): return z.estado == "muerto").size(),
		get_tree().get_nodes_in_group("zombis").size()])
	get_tree().quit()


# Con "-- --captura --edificio torre --tabiques" (20 dic; con --arriba, la puerta arriba): las ratas topo, por debajo de los tabiques.
# Johnny, quieto en el vestuario con las puertas cerradas y la cinemática ya vista: recién entrado, todas duermen; dispara y cuándo llega la primera y cuántas acaban
# en su sala, si alguna sale dentro de una pared, los mordiscos en 25 s y los milisegundos por paso; y luego, en ensayos y en la
# cuarentena, que le siguen. Fotos: captura-tabiques-<lado>-<sala>-<segundos>.png
func probar_tabiques() -> void:
	var lado := "arriba" if "--arriba" in OS.get_cmdline_user_args() else "abajo"
	Guardado.cambiar(func(g): g.cinematicas = ["reina"])
	for intento in 60:
		Planta.semilla = 3500 + intento
		await ir_al_animalario(false)
		if planta.sitios[aqui].apt.entrada.lado == lado:
			break
	Planta.semilla = 0
	var sitio: Dictionary = planta.sitios[aqui]
	johnny.modo = "quieto"
	peligro_de("terrario").set_physics_process(false)   # (que no vengan más)
	for z in get_tree().get_nodes_in_group("zombis"):
		if z.get_meta("tipo") == "reina":
			z.free()
	# (sin el científico muerto: si cae donde se pone Johnny, se abre su página y el juego se queda en pausa; 21 dic)
	for n in mapa.cosas.get_children():
		if n.get_script() == CIENTIFICO:
			n.queue_free()
	await get_tree().create_timer(1.5).timeout
	var ratas: Array = get_tree().get_nodes_in_group("zombis")
	var despiertas := ratas.filter(func(z): return not z.dormido).size()
	var por_sala := {}
	for z in ratas:
		var uso: String = sitio.apt.salas[mapa.zona_en(z.position)].uso
		por_sala[uso] = por_sala.get(uso, 0) + 1
	print("Tabiques (%s): %d ratas, %s; despiertas antes de disparar, %d (esperado: 0)" % [lado, ratas.size(), por_sala, despiertas])
	johnny.oir_disparo()
	for uso in ["vestuario", "ensayos", "cuarentena"]:
		var sala: Dictionary = sitio.apt.salas.filter(func(s): return s.uso == uso)[0]
		var puesto: Vector2 = mapa.suelo_cerca(sala.centro)
		var primera := -1.0
		var llegadas := {}
		var mal := 0
		var bajo_pared := 0
		var mordiscos := 0
		var atacan := 0
		var lento := 0.0
		for paso in 1500 if uso == "vestuario" else 900:
			johnny.global_position = puesto
			johnny.vida = 100
			await get_tree().physics_frame
			lento = maxf(lento, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
			if johnny.invulnerable > 0.0:
				mordiscos += 1
				johnny.invulnerable = 0.0
			for z in ratas:
				var zona: int = mapa.zona_en(z.global_position)
				if zona < 0:
					bajo_pared += 1
					if not z.bajo_tierra:
						mal += 1
				elif zona == sala.id:
					llegadas[z] = true
					if primera < 0.0:
						primera = paso / 60.0
			atacan = maxi(atacan, ratas[0].atacando())
			if paso in [120, 240, 420, 720]:
				await RenderingServer.frame_post_draw
				Captura.foto("captura-tabiques-%s-%s-%d.png" % [lado, uso, paso / 60])
		print("   en %s: despiertas %d de %d; la primera llega a los %.1f s y llegan %d; cruzando paredes, %d pasos; fuera de la tierra en una pared, %d (esperado: 0); atacando a la vez, como mucho %d; mordiscos %d; el paso más lento, %.1f ms" % [
			uso, ratas.filter(func(z): return not z.dormido).size(), ratas.size(), primera, llegadas.size(), bajo_pared, mal, atacan, mordiscos, lento])
		if llegadas.is_empty() or mal > 0 or get_tree().paused:
			Captura.fallar("las ratas no llegan a %s o salen dentro de una pared (el juego en pausa: %s)" % [uso, get_tree().paused])
			return
	# apretadas contra la pared de abajo de las colonias: diez salen del suelo a la vez en el mismo sitio, con la reina encima; ninguna
	# puede acabar al otro lado de la pared
	var abajo: Dictionary = sitio.apt.salas.filter(func(s): return s.uso == "tienda")[0]
	var rincon: Vector2 = mapa.suelo_cerca(Vector2(abajo.centro.x, (abajo.f0 + abajo.fondo) * 32.0 - 10.0))
	johnny.global_position = rincon + Vector2(0, -60)
	var gorda: Node2D = meter_zombi("reina", rincon)
	var salidas := 0
	for tanda in 6:
		for z in ratas.slice(0, 10):
			z.global_position = rincon + Vector2(randf_range(-6, 6), 0)
			z.esconderse()
			z.salir_a_la_luz()
			z.estado = "olisquear"
			z.t = 0.0
		gorda.global_position = rincon + Vector2(0, -12)
		for paso in 50:
			johnny.vida = 100
			await get_tree().physics_frame
			for z in ratas:
				if not z.bajo_tierra and mapa.zona_en(z.global_position) < 0:
					salidas += 1
	print("   apretadas contra la pared: fuera de la sala, %d pasos (esperado: 0)" % salidas)
	gorda.queue_free()
	# y la reina, de las colonias a la cuarentena; y las alarmas de todas las estancias, encendidas (captura-tabiques-<lado>-alarmas.png)
	for z in ratas:
		z.queue_free()
	var colonias: Dictionary = sitio.apt.salas.filter(func(s): return s.uso == "tienda")[0]
	var reina: Node2D = meter_zombi("reina", mapa.suelo_cerca(colonias.centro + Vector2(0, 110)))
	var donde: Vector2 = johnny.global_position
	var tarda := -1.0
	for paso in 1200:
		johnny.global_position = donde
		johnny.vida = 100
		await get_tree().physics_frame
		if reina.estado == "olisquear" and mapa.zona_en(reina.global_position) == mapa.zona_en(donde):
			tarda = paso / 60.0
			break
	print("   la reina llega de las colonias a la cuarentena y muerde a los %.1f s (esperado: más de 0)" % tarda)
	if tarda < 0.0 or salidas > 0:
		Captura.fallar("la reina no llega a la cuarentena o alguna rata se sale de la sala")
		return
	reina.queue_free()
	peligro_de("terrario").poner_alarma(true)
	for n in get_tree().get_nodes_in_group("neon_torre"):
		n.suena = false
	sitio.arriba_extra = maxf(140.0, get_viewport_rect().size.y * 2.0 - sitio.alto)
	for n in get_tree().get_nodes_in_group("neon_torre"):
		n.tiempo = 0.6   # (la foto, 0,6 s después: encendidas)
	await foto_entera(sitio, "captura-tabiques-%s-alarmas.png" % lado, true)
	get_tree().quit()


# Con "-- --captura --edificio torre --reina" (20 dic): la reina de las ratas topo, mutada (zombi_reina.gd), en la sala de
# colonias. Su tamaño al lado de Johnny y de las obreras (captura-reina-tamano.png); un ataque con cada parte
# (captura-reina-<parte>.png; herida, captura-reina-herida-<parte>.png), quieto (muerde) y apartándose (no); lo que le quita un
# golpe andando y olisqueando; que ni un golpe de 999 la mata con placas, sino que se le rompen; y cómo muere. Con "--gif", además,
# fotos seguidas (captura-reina-gif-NNN.png)
func probar_reina() -> void:
	Planta.departamento_forzado = "animalario"
	var sitio := await ir_a_departamento("animalario", "abajo")
	Planta.departamento_forzado = ""
	if sitio.is_empty():
		print("ERROR DE LA PRUEBA: no sale el animalario")
		get_tree().quit()
		return
	for z in get_tree().get_nodes_in_group("zombis") + get_tree().get_nodes_in_group("aliados"):
		z.queue_free()
	var colonias: Dictionary = sitio.apt.salas.filter(func(s): return s.uso == "tienda")[0]
	var centro: Vector2 = mapa.suelo_cerca(colonias.centro + Vector2(30, -120))
	Luz.apagada = true
	johnny.modo = "quieto"
	johnny.global_position = centro
	johnny.direccion = "s"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.5).timeout
	var fila: Array = []
	for i in 4:
		var z: Node2D = meter_zombi(["rata", "reina", "reina", "reina"][i], johnny.position + Vector2([-75, 120, -240, 300][i], 0))
		z.process_mode = Node.PROCESS_MODE_DISABLED
		z.mirar_hacia([Vector2.DOWN, Vector2.DOWN, Vector2.RIGHT, Vector2.LEFT][i])
		z.poner_animacion("reposo")
		for hijo in z.get_children():
			if hijo is CanvasItem and not hijo in [z.sprite, z.get_node("Sombra")]:
				hijo.visible = false
		fila.append(z)
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	Captura.foto("captura-reina-tamano.png")
	for z in fila:
		z.queue_free()
	await get_tree().create_timer(0.2).timeout
	var gif := "--gif" in OS.get_cmdline_user_args()
	# ── el aviso: el montón de tierra (22 dic), al empezar, a medias y al rojo; con luz y con la alarma ──
	for luz in ["luz", "alarma"]:
		Luz.apagada = luz == "luz"
		peligro_de("terrario").poner_alarma(luz == "alarma")
		await get_tree().create_timer(0.6).timeout
		var tiembla: Node2D = meter_zombi("reina", centro + Vector2(10, 14))
		for n in get_tree().get_nodes_in_group("tierra_topo"):   # (el agujero de la anterior)
			n.queue_free()
		tiembla.brotar("temblor")
		var hechas := 0
		while is_instance_valid(tiembla) and tiembla.estado == "temblor":
			await get_tree().physics_frame
			johnny.vida = 100
			if hechas < 3 and tiembla.t >= [0.2, 0.57, 0.85][hechas]:
				hechas += 1
				await RenderingServer.frame_post_draw
				Captura.foto("captura-reina-aviso-%s-%d.png" % [luz, hechas])
		var aviso_: Node = tiembla.get_node_or_null("Aviso")
		print("Reina, el aviso (%s): %d fotos (esperado: 3); el círculo, sin pintar %s y para el bot %s (esperado: true las dos)" % [
			luz, hechas, aviso_ != null and aviso_.oculto, aviso_ != null and aviso_.largo == tiembla.mordisco])
		tiembla.queue_free()
	peligro_de("terrario").poner_alarma(false)
	Luz.apagada = true
	await get_tree().create_timer(1.5).timeout
	print("Reina, avisos que quedan al rato: %d (esperado: 0)" % get_tree().get_nodes_in_group("suelo_topo").size())
	johnny.invulnerable = 0.0
	var cuenta := [0]
	var foto_gif := func(paso: int) -> void:
		if gif and paso % 5 == 0:
			await RenderingServer.frame_post_draw
			Captura.foto("captura-reina-gif-%03d.png" % cuenta[0])
			cuenta[0] += 1
	johnny.vida = 100
	var reina: Node2D = meter_zombi("reina", centro + Vector2(260, 10))
	reina.espera = 0.6
	for herida in [false, true]:
		for aparta in [false, true]:
			reina.espera = 0.6
			johnny.global_position = centro
			var antes: int = reina.vida
			if reina.estado == "andar":
				reina.recibir_golpe(20, Vector2.RIGHT * 100.0)
			var andando: int = antes - reina.vida
			var partes: Array = []
			var golpes := 0
			var enterrada := 0
			var fuera := 0
			for paso in 900:
				await get_tree().physics_frame
				await foto_gif.call(paso)
				if partes.is_empty() or partes[-1] != reina.estado:
					partes.append(reina.estado)
				var marca := "foto_%s_%s" % [herida, reina.estado]
				if reina.t > 0.3 and not aparta and reina.estado in reina.PROPIOS and not reina.has_meta(marca):
					reina.set_meta(marca, true)
					await RenderingServer.frame_post_draw
					Captura.foto("captura-reina-%s%s.png" % ["herida-" if herida else "", reina.estado])
				if johnny.invulnerable > 0.0:
					golpes += 1
					johnny.invulnerable = 0.0
				johnny.vida = 100
				if aparta:
					johnny.global_position = centro + (Vector2(-150, 0) if reina.estado in ["temblor", "salir", "olisquear"] else Vector2.ZERO)
				antes = reina.vida
				if reina.estado == "bajo":
					reina.recibir_golpe(20, Vector2.RIGHT * 100.0)
					reina.herir(5.0)
					enterrada += antes - reina.vida
				if reina.estado == "olisquear" and reina.t > 0.5 and fuera == 0:
					reina.recibir_golpe(20, Vector2.RIGHT * 100.0)
					fuera = antes - reina.vida
				if reina.estado == "andar" and "olisquear" in partes:
					break
				if mapa.zona_en(reina.global_position) < 0:
					print("ERROR: la reina, en una pared (%s, %s)" % [reina.estado, reina.global_position])
			print("Reina %s (%s): %s; muerde %d (esperado: %d); un golpe de 20, andando: %d (%s); bajo tierra: %d (esperado: 0); olisqueando: %d (esperado: 20)" % [
				"herida" if herida else "con placas", "se aparta" if aparta else "quieto", partes, golpes, 0 if aparta else 1,
				andando, "esperado: 20" if herida else "esperado: 2", enterrada, fuera])
		if not herida:
			reina.recibir_golpe(999, Vector2.RIGHT * 100.0)
			print("Reina, golpe de 999 con placas: vida %d de %d, %s (esperado: se queda en más de la mitad o romperse)" % [reina.vida, reina.vida_max, reina.estado])
			if reina.placas and reina.estado != "romperse":
				reina.recibir_golpe(9999, Vector2.RIGHT * 100.0)
			var fotos := 0
			for paso in 200:
				await get_tree().physics_frame
				await foto_gif.call(paso)
				if paso in [10, 34, 42, 60]:
					fotos += 1
					await RenderingServer.frame_post_draw
					Captura.foto("captura-reina-romperse-%d.png" % fotos)
				if reina.estado != "romperse":
					break
			print("Reina, rota: placas %s (esperado: false); vida %d de %d (esperado: la mitad); %s" % [reina.placas, reina.vida, reina.vida_max, reina.estado])
	reina.recibir_golpe(999, Vector2.RIGHT * 120.0)
	for paso in 130:
		await get_tree().physics_frame
		await foto_gif.call(paso)
		if paso == 30:
			Captura.foto("captura-reina-cayendo.png")
	Captura.foto("captura-reina-muerta.png")
	print("Reina, al final: %s (esperado: muerto); siguen contando %d (esperado: 0)" % [reina.estado, get_tree().get_nodes_in_group("zombis").size()])
	# dormida, un golpe que le rebota la despierta; y si se le rompen las placas a medio despertar, acaba de romperse (21 dic: se quedaba
	# rompiéndose para siempre, sin que se le pudiera hacer nada, y la puerta no se abría)
	johnny.global_position = centro
	reina = meter_zombi("reina", centro + Vector2(260, 10))
	reina.dormido = true
	reina.recibir_golpe(20, Vector2.RIGHT * 100.0)
	var despierta: bool = not reina.dormido
	reina.espabilando = 2.0
	reina.recibir_golpe(99999, Vector2.RIGHT * 100.0)
	for paso in 300:
		await get_tree().physics_frame
		johnny.vida = 100
		if not reina.placas:
			break
	print("Reina dormida: un golpe la despierta %s; rota a medio despertar, placas %s, %s (esperado: true, false y andar)" % [despierta, reina.placas, reina.estado])
	if not despierta or reina.placas:
		Captura.fallar("la reina, golpeada dormida o a medio despertar, se queda atascada")
		return
	get_tree().quit()


# Con "-- --captura --edificio torre --terrario" (20 dic; con --arriba, la puerta arriba): la escena de la reina de las ratas topo
# (peligros/terrario_reina.gd). La primera vez: al entrar no hay ratas y las puertas no se abren, menos la de las colonias; al pasar,
# la escena; salen todas, las de las demás estancias dormidas, que con la fregona siguen durmiendo y con un tiro van a por él; por cada una que cae
# viene otra, hasta que cae la reina. La segunda: sin escena, como queda al acabar. Fotos: captura-terrario-<momento>.png; con "--gif",
# además, seguidas (captura-terrario-gif-NNN.png)
func probar_terrario() -> void:
	var lado := "arriba" if "--arriba" in OS.get_cmdline_user_args() else "abajo"
	var gif := "--gif" in OS.get_cmdline_user_args()
	var n_gif := 0
	Guardado.cambiar(func(g): g.cinematicas = [])
	var cuantas := func() -> Dictionary:
		var r := {"ratas": 0, "dormidas": 0, "reinas": 0, "nuevas": 0}
		for z in get_tree().get_nodes_in_group("zombis"):
			if z.get_meta("tipo") == "reina":
				r.reinas += 1
				continue
			r.ratas += 1
			r.dormidas += int(z.dormido)
			r.nuevas += int(z.has_meta("llamado"))
		return r
	var cerradas := func() -> int: return mapa.hojas.filter(func(h): return h.bloqueada).size()
	for vez in ["primera", "segunda"]:
		for intento in 60:
			Planta.semilla = 3500 + intento
			await ir_al_animalario(false)
			if planta.sitios[aqui].apt.entrada.lado == lado:
				break
		Planta.semilla = 0
		var sitio: Dictionary = planta.sitios[aqui]
		if sitio.get("tienda", "") != "animalario" or sitio.apt.entrada.lado != lado:
			print("ERROR DE LA PRUEBA: no sale el animalario con la puerta %s" % lado)
			break
		var e: Node = peligro_de("terrario")
		johnny.invencible = true
		johnny.modo = "quieto"
		await get_tree().create_timer(1.0).timeout
		Captura.foto("captura-terrario-entrar-%s.png" % vez)
		print("Terrario (%s, puerta %s): al entrar, %s; puertas que no se abren %d de %d; la salida cerrada %s; terrario %s" % [vez, lado, cuantas.call(),
			cerradas.call(), mapa.hojas.size(), cerrada, e.terrario.datos.tipo])
		print("   (esperado: %s)" % ("0 ratas y 0 reinas; 4 de 5; true; animterrario" if vez == "primera" else "18 ratas dormidas y 1 reina; 0 de 5; true; animterrario_rota"))
		var ficha: Dictionary = sitio.apt.salas[e.datos.sala]
		for hoja in mapa.hojas:
			var usos: Array = [sitio.apt.salas[hoja.hueco.a].uso, sitio.apt.salas[hoja.hueco.b].uso]
			if "vestuario" in usos and "tienda" in usos:
				johnny.global_position = mapa.suelo_cerca(hoja.caja.get_center() + Vector2(0, 50 if ficha.centro.y > hoja.caja.get_center().y else -50))
		johnny.get_node("Camara").reset_smoothing()
		if vez == "segunda":
			await get_tree().create_timer(2.5).timeout
			Captura.foto("captura-terrario-segunda-dentro.png")
			print("   dentro de las colonias: %s, Johnny parado %s (esperado: 10 dormidas, false)" % [cuantas.call(), johnny.escena])
			break
		var t0 := Time.get_ticks_msec()
		var hechas := {}
		var mordido_en_escena := 0
		for paso in 1500:
			await get_tree().physics_frame
			if gif and paso % 5 == 0:
				await RenderingServer.frame_post_draw
				Captura.foto("captura-terrario-gif-%03d.png" % n_gif)
				n_gif += 1
			if johnny.escena and johnny.invulnerable > 0.0:
				mordido_en_escena += 1
			var momento := ""
			if e.datos.hecho:
				if not hechas.has("fuera"):
					print("   revienta a los %.1f s: %s; puertas que no se abren %d (esperado: 18 ratas, 10 dormidas, 1 reina; 0)" % [
						(Time.get_ticks_msec() - t0) / 1000.0, cuantas.call(), cerradas.call()])
					hechas["fuera"] = true
				var reina: Node2D = get_tree().get_nodes_in_group("zombis").filter(func(z): return z.get_meta("tipo") == "reina")[0]
				momento = reina.estado if reina.estado != "cayendo" or reina.t > 0.25 else ""
			elif e.rajas > 0:
				momento = "rajas-%d" % e.rajas
			elif e.mutada > 0.5:
				momento = "mutando"
			elif e.lleno > 0.3:
				momento = "llenando"
			elif e.empezada and e.alarma:
				momento = "alarma" if hechas.has("empieza") else "empieza"
			if momento != "" and not hechas.has(momento):
				hechas[momento] = true
				await get_tree().create_timer(1.0 if momento == "empieza" else 0.12).timeout
				Captura.foto("captura-terrario-%s.png" % momento)
			if e.datos.hecho and not johnny.escena and Temblor.desplazamiento.length() < 1.0:
				break
		print("   %s; al final, Johnny libre %s; vista %s; mordiscos en la escena %d (esperado: true, true, 0)" % [hechas.keys(), not johnny.escena,
			Guardado.cinematica_vista("reina"), mordido_en_escena])
		# a golpes: las de las demás estancias siguen dormidas, y por cada una que cae viene otra
		for tanda in 3:
			for z in get_tree().get_nodes_in_group("zombis").filter(func(q): return q.get_meta("tipo") == "rata" and not q.dormido):
				z.recibir_golpe(999, Vector2.RIGHT * 100.0)
			await get_tree().create_timer(0.3).timeout
			var quedan: Dictionary = cuantas.call()
			await get_tree().create_timer(6.0).timeout
			print("   a golpes, %d: quedan %s y, a los 6 s, %s (esperado: otra vez 18, 10 dormidas)" % [tanda + 1, quedan, cuantas.call()])
		Captura.foto("captura-terrario-nuevas.png")
		johnny.oir_disparo()
		await get_tree().create_timer(6.0).timeout
		var cerca: int = get_tree().get_nodes_in_group("zombis").filter(func(z): return mapa.zona_en(z.position) == e.datos.sala).size()
		print("   tras un tiro: %s, y en la sala de Johnny %d de 19 (esperado: 0 dormidas)" % [cuantas.call(), cerca])
		Captura.foto("captura-terrario-tiro.png")
		for golpe in 2:
			for z in get_tree().get_nodes_in_group("zombis"):
				if z.get_meta("tipo") == "reina":
					if z.bajo_tierra:
						z.salir_a_la_luz()
					z.recibir_golpe(99999, Vector2.RIGHT)
			await get_tree().create_timer(2.2).timeout
		var sin_reina: Dictionary = cuantas.call()
		await get_tree().create_timer(6.0).timeout
		print("   sin la reina: %s; a los 6 s, %s (esperado: 0 reinas y las mismas ratas); limpia %s (esperado: false)" % [sin_reina, cuantas.call(), sitio.limpio])
		for z in get_tree().get_nodes_in_group("zombis"):
			if z.bajo_tierra:
				z.salir_a_la_luz()
			z.recibir_golpe(999, Vector2.RIGHT)
		await get_tree().create_timer(6.0).timeout
		print("   muertas todas: %s; limpia %s, la salida cerrada %s (esperado: 0 y 0; true, false)" % [cuantas.call(), sitio.limpio, cerrada])
	get_tree().quit()


# Con "-- --captura --edificio torre --salas-torre" (20 dic): las salas de cada planta de la torre, con el animalario ya en la partida
# (Planta.salas_de_torre). Cuántas veces sale cada una, dónde cae la página del científico muerto, entrar en el animalario por su puerta,
# matar a todos y volver a salir, y las fichas de la rata y la reina en el ordenador. Fotos: captura-salas-torre-<puerta, ficha-X>.png
func probar_salas_torre() -> void:
	# (sin nadie por rescatar: con la secretaria, que toca al azar, la planta 14 lleva siempre Recursos Humanos y nunca el invernadero)
	supervivientes.rescate = {}
	Planta.tienda_fija = {}
	Planta.rescate_planta = 0
	for num in [1, 2, 3, 4]:   # (pocas: generar una planta tarda más de medio segundo)
		var t0 := Time.get_ticks_msec()
		var veces := {}
		var puertas := {}
		var paginas := {}
		var arriba := 0
		for i in (24 if num == 1 else 14):
			Planta.semilla = 5000 + i * 7
			var p: Dictionary = Planta.generar(num, edificio, jefe_de(num))
			var tipos: Array = p.sitios.filter(func(s): return s.tipo == "apartamento").map(func(s): return s.tienda)
			if p.sitios.any(func(s): return s.get("tienda", "") == "animalario" and s.apt.entrada.lado == "abajo"):
				arriba += 1
			if p.sitios.any(func(s): return s.get("tienda", "") == "invernadero" and s.apt.entrada.lado != "abajo"):
				Captura.fallar("salas de la torre: el invernadero, del revés (planta %d, semilla %d)" % [num, Planta.semilla])
			for t in tipos:
				veces[t] = veces.get(t, 0) + 1
			puertas[tipos.size()] = puertas.get(tipos.size(), 0) + 1
			for t in tipos:
				if tipos.count(t) > 1:
					Captura.fallar("salas de la torre: %s, repetida en la planta %d" % [t, num])
			if not p.get("cientifico", {}).is_empty():
				var s: Dictionary = p.sitios[p.cientifico.sitio]
				for sala in s.apt.salas:
					if Rect2(sala.c0 * 32, sala.f0 * 32, sala.ancho * 32, sala.fondo * 32).has_point(p.cientifico.pos):
						paginas[s.tienda + "/" + sala.uso] = paginas.get(s.tienda + "/" + sala.uso, 0) + 1
		for t in Planta.SALAS_TORRE:   # (cualquiera puede tocar en cualquier planta)
			if not veces.has(t):
				Captura.fallar("salas de la torre: %s no sale nunca en la planta %d" % [t, num])
		print("Salas de la planta %d (%d ms): %s; salas por planta %s (esperado: 2 en la 1 y 3 en las demás); páginas %s (esperado: nunca en animalario/tienda, invernadero/tienda ni morgue/tienda); el animalario, en una puerta de arriba, %d" % [
			num, Time.get_ticks_msec() - t0, veces, puertas, paginas, arriba])
	# la puerta del animalario en la pared de arriba, con su cartel, y entrar por ella
	for i in 60:
		Planta.semilla = 6000 + i
		var p: Dictionary = Planta.generar(2, edificio, jefe_de(2))
		if p.sitios.any(func(s): return s.get("tienda", "") == "animalario" and s.apt.entrada.lado == "abajo"):
			break
	Guardado.cambiar(func(g):
		g.cinematicas = ["reina"]
		g.bestiario = [])
	nueva_planta(2)
	Planta.semilla = 0
	planta.sitios[0].limpio = true
	planta.cientifico = {}
	await montar(0, 0, false)
	await get_tree().create_timer(0.4).timeout
	johnny.invencible = true
	for puerta in mapa.puertas:
		var salida: Dictionary = planta.sitios[0].salidas[puerta.indice]
		if salida.get("a", 0) > 0 and planta.sitios[salida.a].get("tienda", "") == "animalario":
			johnny.position = puerta.position + Vector2(0, 60)
			johnny.get_node("Camara").reset_smoothing()
			await get_tree().create_timer(0.4).timeout
			Captura.foto("captura-salas-torre-puerta.png")
			cruzar(puerta.indice)
			break
	await get_tree().create_timer(2.0).timeout
	var sitio: Dictionary = planta.sitios[aqui]
	print("Salas: dentro de «%s», cerrada %s (esperado: animalario, true); vistos %s (esperado: las dos)" % [sitio.get("tienda", ""), cerrada, Guardado.cargar().bestiario])
	for z in get_tree().get_nodes_in_group("zombis"):
		z.recibir_golpe(999, Vector2.RIGHT)
	var sala: int = peligro_de("terrario").datos.sala
	for s in sitio.apt.salas:
		if s.id == sala:
			johnny.position = mapa.suelo_cerca(s.centro + Vector2(0, 130))
	await get_tree().create_timer(8.0).timeout
	for vez in 12:
		for z in get_tree().get_nodes_in_group("zombis"):
			z.recibir_golpe(9999, Vector2.RIGHT)
		await get_tree().create_timer(1.6).timeout
		if sitio.limpio:
			break
	print("Salas: al final, limpio %s, cerrada %s (esperado: true, false); vistos %s; matados %s (esperado: 18 o más y 1)" % [sitio.limpio, cerrada,
		Guardado.cargar().bestiario, matados])
	# sus fichas, en el ordenador
	Guardado.cambiar(func(g): g.matados = matados.duplicate())
	ordenador.encender(self)
	for id in ["rata", "reina"]:
		ordenador.abrir("colecciones", "z_" + id)
		await get_tree().create_timer(0.6, true).timeout
		Captura.foto("captura-salas-torre-ficha-%s.png" % id)
	get_tree().quit()


# Con "-- --captura --edificio torre --entrar-morgue" (23 dic), "--entrar-dormitorios" (25 dic) o "--entrar-quirofano" (26 dic): la puerta de esa sala en el pasillo, con su cartel, y
# entrar por ella. Foto: captura-entrar-<sala>-puerta.png
func probar_entrar_sala(tipo: String) -> void:
	for i in 60:
		Planta.semilla = 7000 + i
		var p: Dictionary = Planta.generar(2, edificio, jefe_de(2))
		if p.sitios.any(func(s): return s.get("tienda", "") == tipo and s.apt.entrada.lado == "abajo"):
			break
	nueva_planta(2)
	Planta.semilla = 0
	planta.sitios[0].limpio = true
	await montar(0, 0, false)
	await get_tree().create_timer(0.4).timeout
	johnny.invencible = true
	for puerta in mapa.puertas:
		var salida: Dictionary = planta.sitios[0].salidas[puerta.indice]
		if salida.get("a", 0) > 0 and planta.sitios[salida.a].get("tienda", "") == tipo:
			johnny.position = puerta.position + Vector2(0, 60)
			johnny.get_node("Camara").reset_smoothing()
			await get_tree().create_timer(0.4).timeout
			Captura.foto("captura-entrar-%s-puerta.png" % tipo)
			cruzar(puerta.indice)
			break
	await get_tree().create_timer(2.0).timeout
	print("%s: por su puerta se llega a «%s», cerrada %s (esperado: %s, true)" % [tipo.capitalize(), planta.sitios[aqui].get("tienda", ""), cerrada, tipo])
	if planta.sitios[aqui].get("tienda", "") != tipo:
		Captura.fallar("%s: su puerta no lleva a ella" % tipo)
		return
	get_tree().quit()


# Con "-- --captura --edificio torre --entrar-invernadero" (22 dic): el invernadero en la partida, de principio a fin, entrando por su
# puerta del pasillo. Fotos: captura-entrar-invernadero-<puerta, dentro, nave, ficha>.png
func probar_entrar_invernadero() -> void:
	for i in 60:
		Planta.semilla = 7000 + i
		var p: Dictionary = Planta.generar(2, edificio, jefe_de(2))
		if p.sitios.any(func(s): return s.get("tienda", "") == "invernadero"):
			break
	Guardado.cambiar(func(g): g.bestiario = [])
	nueva_planta(2)
	Planta.semilla = 0
	planta.sitios[0].limpio = true
	planta.cientifico = {}
	await montar(0, 0, false)
	await get_tree().create_timer(0.4).timeout
	johnny.invencible = true
	for puerta in mapa.puertas:
		var salida: Dictionary = planta.sitios[0].salidas[puerta.indice]
		if salida.get("a", 0) > 0 and planta.sitios[salida.a].get("tienda", "") == "invernadero":
			johnny.position = puerta.position + Vector2(0, 60)
			johnny.get_node("Camara").reset_smoothing()
			await get_tree().create_timer(0.4).timeout
			Captura.foto("captura-entrar-invernadero-puerta.png")
			cruzar(puerta.indice)
			break
	await get_tree().create_timer(2.0).timeout
	var sitio: Dictionary = planta.sitios[aqui]
	if sitio.get("tienda", "") != "invernadero":
		Captura.fallar("invernadero: al cruzar su puerta se llega a «%s»" % sitio.get("tienda", ""))
		return
	Captura.foto("captura-entrar-invernadero-dentro.png")
	var p: Node = peligro_de("planta_madre")
	print("Invernadero: cerrada %s, vista la planta %s (esperado: true, false: aún no ha entrado en la nave)" % [cerrada,
		"planta_madre" in Guardado.cargar().bestiario])
	for z in get_tree().get_nodes_in_group("zombis"):
		if z != p.blanco:
			z.recibir_golpe(9999, Vector2.RIGHT)
	johnny.position = Vector2((p.nave.c0 + p.nave.ancho / 2.0) * 32.0 + 90.0, (p.nave.f0 + 6.5) * 32.0)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(1.6).timeout
	Captura.foto("captura-entrar-invernadero-nave.png")
	print("Invernadero: sin durmientes y con la planta viva, limpio %s, vista %s (esperado: false, true)" % [sitio.limpio,
		"planta_madre" in Guardado.cargar().bestiario])
	var antes := [muertos, mutageno_barra]
	for vez in 3:
		p.blanco.recibir_golpe(9999, Vector2.RIGHT)
		await cerrar_valvula_abierta(p)
	p.blanco.recibir_golpe(9999, Vector2.RIGHT)
	await get_tree().create_timer(2.0).timeout
	print("Invernadero: muerta, limpio %s, cerrada %s, matados %s, muertos +%d, mutágeno +%d (esperado: true, false, la planta 1, +1, +20)" % [
		sitio.limpio, cerrada, matados.get("planta_madre", 0), muertos - antes[0], mutageno_barra - antes[1]])
	if not sitio.limpio or cerrada or matados.get("planta_madre", 0) != 1:
		Captura.fallar("invernadero: la planta madre no cuenta o la sala no se abre")
		return
	Guardado.cambiar(func(g): g.matados = matados.duplicate())
	ordenador.encender(self)
	ordenador.abrir("colecciones", "z_planta_madre")
	await get_tree().create_timer(0.6, true).timeout
	Captura.foto("captura-entrar-invernadero-ficha.png")
	get_tree().quit()

# El modo dev (F10: nucleo/modo_dev.gd y ui/panel_dev.gd): se abre con su tecla y se pulsan sus botones de verdad. Viaja a
# todos los sitios de una planta de cada edificio y a las azoteas, pide salas concretas, prueba los trucos y el inventario
# y mira que el archivo del guardado se queda como estaba. Al primer fallo, se cierra diciendo cuál. Va en dos partes:
# «--dev viajar» y «--dev trucos» (los trucos, el inventario y la sala de F9)
func probar_dev() -> void:
	var antes := FileAccess.get_file_as_string(Guardado.archivo)
	await get_tree().create_timer(0.5).timeout
	await tecla_dev()
	esperar_que(dev.panel.fondo != null and get_tree().paused, "F10 abre el panel")
	esperar_que(not dev.activo, "abrirlo no activa nada")
	await foto_dev("viajar")
	await tecla_dev()
	esperar_que(dev.panel.fondo == null and not get_tree().paused, "F10 lo cierra")
	# con el mando, L3 + R3 (22 dic): uno solo no hace nada
	await sticks_dev([JOY_BUTTON_LEFT_STICK])
	esperar_que(dev.panel.fondo == null, "L3 solo no lo abre")
	await sticks_dev([JOY_BUTTON_LEFT_STICK, JOY_BUTTON_RIGHT_STICK])
	esperar_que(dev.panel.fondo != null and get_tree().paused, "L3 + R3 lo abre")
	await sticks_dev([JOY_BUTTON_RIGHT_STICK, JOY_BUTTON_LEFT_STICK])
	esperar_que(dev.panel.fondo == null and not get_tree().paused, "R3 + L3 lo cierra")
	if Captura.dato("--dev") == "trucos":
		await probar_dev_trucos()
	else:
		await probar_dev_viajar()
	esperar_que(FileAccess.get_file_as_string(Guardado.archivo) == antes, "el archivo del guardado no ha cambiado")
	dev.al_salir()
	esperar_que(Guardado.en_memoria.is_empty(), "al salir vuelve el guardado de verdad")
	print("Dev: todo bien")
	get_tree().quit()


func probar_dev_viajar() -> void:
	# el panel: cada sala y cada minijefe de la torre, una sola vez (22 dic)
	await tecla_dev()
	for num in [2, Planta.PLANTAS]:
		dev.panel.mirar("torre", num)
		await foto_dev("torre-%d" % num)
		var textos: Array = dev.panel.botones.map(func(b): return b.text)
		for t in Tienda.de_edificio("torre"):
			esperar_que(textos.count(Tienda.TIPOS[t].nombre) == 1, "%s, una vez en el panel" % t)
		for j in Edificios.LISTA.torre.minijefes:
			esperar_que(textos.count("Jefe: " + ModoDev.PANEL.JEFES.get(j, j)) == 1, "el jefe %s, una vez en el panel" % j)
	dev.panel.rollo.scroll_vertical = 10000
	await foto_dev("torre-abajo")
	# lo de la sala de pruebas (23 dic, un solo panel): fuera de ella, el botón que lleva; dentro, los jefes
	dev.panel.elegir("Enemigos")
	esperar_que(dev.panel.botones.size() == 2, "fuera de la sala, Enemigos solo mata a los que hay o lleva a ella")
	dev.panel.boton_sala.pressed.emit()
	await get_tree().create_timer(1.0).timeout
	esperar_que(dev.en_sala() and not dev.activo, "el botón lleva a la sala de pruebas sin tocar la partida")
	for nombre in ["Viajar", "Johnny", "Enemigos", "Pruebas"]:
		await pulsar_y_esperar(KEY_F10)
		dev.panel.elegir(nombre)
		await foto_dev("sala-" + nombre.to_lower())
		await pulsar_y_esperar(KEY_F10)
		esperar_que(not dev.panel.abierto() and not get_tree().paused, "en la sala, F10 abre y cierra %s" % nombre)
	await ir_a_expo()
	esperar_que(planta.sitios[aqui].tipo == "expo", "la exposición")
	await tecla_dev()
	dev.panel.boton_sala.pressed.emit()
	await get_tree().create_timer(1.0).timeout
	esperar_que(not en_pruebas() and not dev.activo, "«Volver» vuelve de la exposición")
	await tecla_dev()
	await tecla_dev()
	for id in ["torre", "centro", "apartamentos"]:
		for num in [2, Planta.PLANTAS]:
			var vista := dev.mirar(id, num)
			for i in vista.planta.sitios.size():
				await dev_viaja(vista, i)
				esperar_que(edificio == id and planta.num == num and aqui == i, "viaje a %s, planta %d, sitio %d" % [id, num, i])
	for pedido in [["centro", "joyeria"], ["centro", "farmacia"], ["torre", "invernadero"], ["torre", "animalario"]]:
		var vista := dev.mirar(pedido[0], 1, {"tienda": pedido[1]})
		await dev_viaja(vista, dev.sitio_de(vista.planta, {"tienda": pedido[1]}))
		esperar_que(planta.sitios[aqui].get("tienda", "") == pedido[1], "pedir " + pedido[1])
	var con_jefe := dev.mirar("centro", 3, {"jefe": "mascota"})
	await dev_viaja(con_jefe, dev.sitio_de(con_jefe.planta, {"jefe": "mascota"}))
	esperar_que(planta.jefe == "mascota" and planta.sitios[aqui].tipo == "jefe", "pedir el jefe mascota")
	Captura.foto("captura-dev-letrero.png")
	# los botones de «Para probar» que montan la planta ellos mismos (1 ene)
	await dev_viaja(dev.mirar("apartamentos", 2), 0)   # (fuera de la sala del jefe: en su presentación, F10 no abre)
	await get_tree().create_timer(0.5).timeout
	for boton in ["Piso del cazador", "Informático (servidores)", "Limpiadora (residuos)", "Secretaria: su escondite"]:
		await tecla_dev()
		dev.panel.elegir("Viajar")
		if boton == "Piso del cazador":
			dev.panel.rollo.scroll_vertical = 10000
			await foto_dev("para-probar")
		pulsar_en_panel(boton)
		await get_tree().create_timer(1.5).timeout
		var s: Dictionary = planta.sitios[aqui]
		var donde: String = s.get("apt", {}).get("especial", "") if boton == "Piso del cazador" else s.get("tienda", "")
		var toca: String = {"Piso del cazador": "cazador", "Informático (servidores)": "servidores",
			"Limpiadora (residuos)": "vertedero", "Secretaria: su escondite": "rrhh"}[boton]
		esperar_que(donde == toca and not dev.panel.abierto() and not get_tree().paused, "el botón «%s» lleva a %s (%s)" % [boton, toca, donde])


func probar_dev_trucos() -> void:
	# en un piso con zombis
	var piso := dev.mirar("apartamentos", 3)
	for i in piso.planta.sitios.size():
		if piso.planta.sitios[i].tipo == "apartamento":
			await dev_viaja(piso, i)
			break
	await get_tree().create_timer(0.3).timeout
	esperar_que(cerrada and planta.sitios[aqui].zombis.size() > 0, "la puerta se cierra con zombis dentro")
	dev.poner_puertas(true)
	await get_tree().create_timer(0.3).timeout
	esperar_que(not cerrada, "puertas abiertas")
	dev.poner_invencible(true)
	var vida: int = johnny.vida
	johnny.quitar_vida(30)
	esperar_que(johnny.vida == vida, "invencible")
	dev.poner_invencible(false)
	johnny.quitar_vida(30)
	esperar_que(johnny.vida == vida - 30, "sin invencible, pierde vida")
	dev.curar()
	esperar_que(johnny.vida == johnny.stats.vida_max, "curar")
	dev.poner_letal(true)
	esperar_que(johnny.arma().dano > 9999, "un golpe mata")
	dev.poner_letal(false)
	dev.poner_atravesar(true)
	johnny.position = Vector2(-60, -60)
	dev.poner_atravesar(false)
	esperar_que(mapa.zona_en(johnny.position) >= 0 and johnny.collision_mask != 0, "al dejar de atravesar, vuelve al suelo")
	dev.matar_todos()
	await get_tree().create_timer(0.5).timeout
	esperar_que(planta.sitios[aqui].limpio, "matar a todos limpia el piso")
	# el inventario
	dev.vaciar()
	dev.arma("escopeta", 3, true)
	dev.arma("katana", 2, true)
	esperar_que(johnny.huecos == {"cuerpo": "katana", "fuego": "escopeta"} and johnny.calidad("escopeta") == 3, "dar armas")
	dev.arma("katana", 0, false)
	esperar_que(johnny.huecos.cuerpo == "fregona", "quitar un arma")
	dev.lanzable("molotov", 1, true)
	esperar_que(lanzables.total("molotov") == 1, "dar un lanzable")
	dev.lanzable("molotov", 0, false)
	esperar_que(lanzables.total("molotov") == 0, "quitarlo")
	for id in ["cinta", "gasolina", "botiquin", "pizza", "pieza_especial"]:
		var n := dev.cuantos(id)
		dev.objeto(id, true)
		esperar_que(dev.cuantos(id) > n, "dar " + id)
		dev.objeto(id, false)
		esperar_que(dev.cuantos(id) == n, "quitar " + id)
	dev.dinero(0)
	dev.dinero(1000)
	dev.mutageno(0)
	dev.mutageno(10)
	esperar_que(cartera() == 1000 and Guardado.cargar().dolares == 1000 and mutageno_total() == 10, "dólares y mutágeno")
	await tecla_dev()
	dev.panel.elegir("Johnny")
	await foto_dev("johnny")
	await tecla_dev()
	# la sala de F9, con el baúl de pruebas encima de la copia
	await pulsar_y_esperar(KEY_F9)
	var de_prueba := Guardado.cargar()
	Guardado.cambiar(func(g): g.baul["pizza"] = 77)
	esperar_que(Guardado.cargar().baul.get("pizza", 0) == 77 and Guardado.en_memoria.baul.get("pizza", 0) != 77, "el baúl de F9, aparte")
	esperar_que(not de_prueba.baul_equipo.is_empty(), "el baúl de F9 tiene sus armas")
	await pulsar_y_esperar(KEY_F9)


func esperar_que(si: bool, que: String) -> void:
	if si:
		print("Dev: bien, ", que)
	else:
		Captura.fallar("modo dev: " + que)


func tecla_dev() -> void:
	var t := InputEventKey.new()
	t.keycode = KEY_F10
	t.pressed = true
	Input.parse_input_event(t)
	await get_tree().create_timer(0.2, true).timeout


# Pulsa esos botones del mando, uno detrás de otro sin soltar, y luego los suelta
func sticks_dev(cuales: Array) -> void:
	for pulsado in [true, false]:
		for b in cuales:
			var e := InputEventJoypadButton.new()
			e.button_index = b
			e.pressed = pulsado
			Input.parse_input_event(e)
			await get_tree().create_timer(0.1, true).timeout


func foto_dev(cual: String) -> void:
	await get_tree().create_timer(0.3, true).timeout
	Captura.foto("captura-dev-%s.png" % cual)


func dev_viaja(vista: Dictionary, sitio: int) -> void:
	await dev.viajar(vista, sitio)
	await get_tree().physics_frame
