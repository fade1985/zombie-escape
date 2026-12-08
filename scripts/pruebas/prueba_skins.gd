# Prueba de las skins de Johnny (--skins). Parte de la cadena de la partida de prueba (ver partida_prueba.gd).
extends "res://scripts/pruebas/prueba_armas.gd"


# Con "--captura --skins": las skins de Johnny (skins.gd). En la sala de mantenimiento, sin ninguna skin:
#   - sin desbloquear, la taquilla no deja ponérsela (y dice cómo se consigue; captura-skins-taquilla-sin.png)
#   - la portera cae y desbloquea el portero (se guarda; no se pone sola), con su aviso (captura-skins-desbloqueo.png);
#     una segunda vez ya no es nueva. Y el Glotón, el glotón (captura-skins-desbloqueo-gloton.png), el Gymbro, el
#     gymbro (captura-skins-desbloqueo-gymbro.png), y el jefe de bomberos, el bombero (captura-skins-desbloqueo-bombero.png)
#   - el doctor Salas: suelta un objeto de más la mitad de las veces (Skins.doble) y lo consigue el científico jefe
#   - el cocinero (M90): las vendas y el botiquín curan un 50 % más (Skins.cura, partida.cura_de), contado y usando unas
#     vendas de verdad; lo consigue el cocinero del centro comercial
#   - el antidisturbios (M90): tras un golpe, 1,2 s sin recibir otro (y no 0,7), de verdad: un segundo golpe a los 0,9 s
#     no le quita nada con la skin y sin ella sí; y nada le tira (ni "tirado" al pisar ni caer()); lo consigue el
#     antidisturbios del centro comercial; su carta en la taquilla (captura-skins-taquilla-antidisturbios.png)
#   - la modista (M90): un zombi dormido no se despierta porque Johnny entre en su habitación, y le ve a la mitad de
#     distancia (de verdad, con un zombi dormido a 200 y luego a 120, con y sin la skin); lo consigue la modista; su
#     carta en la taquilla (captura-skins-taquilla-modista.png)
#   - la mascota (M90): anda un 15 % más rápido, de verdad (andando 0,4 s); lo consigue la mascota; su carta en la
#     taquilla (captura-skins-taquilla-mascota.png)
#   - el gerente (M90): la mitad de los billetes valen $2 (valor_billete, contado 2000 veces, y uno cogido de verdad);
#     lo consigue el gerente; su carta en la taquilla (captura-skins-taquilla-gerente.png)
#   - la taquilla: se abre al arrimarse, enseña el portero y se elige (captura-skins-taquilla.png); Johnny cambia de
#     hoja en el acto y se guarda; uno que no existe no se puede; lo mismo con el glotón, el gymbro y el bombero
#     (captura-skins-taquilla-<id>.png); «Siguiente skin» del panel de pruebas da la vuelta sin guardar
#   - la cara en las 8 direcciones (con la fregona) y con las otras cinco armas, mirando al sur, al lado del
#     conserje de siempre (captura-skins-caras.png, el portero; captura-skins-caras-<id>.png, las demás); y Johnny
#     andando con la skin, que sigue con su paso
#   - el daño de la fregona: × 2 con el portero (con el bate, igual), contado y con un golpe de verdad
#   - el daño cuerpo a cuerpo: × 1,5 con el gymbro con todas (la fregona, el bate y el cuchillo) y las de fuego, igual;
#     contado y con un golpe de verdad (con el bate)
#   - el daño de las armas que queman: × 1,5 con el bombero (el lanzallamas y el molotov) y las demás, igual; contado y de verdad, con el golpe, el disparo o la llama y lo que
#     sigue ardiendo el zombi (y un molotov de verdad); con la pistola y el bate, igual
#   - el bombero, inmune al fuego: el fuego del suelo, un charco de molotov, los molotovs, el cono y las bolas del jefe
#     de bomberos, de verdad: sin la skin Johnny pierde vida y sigue ardiendo; con ella, nada; el hachazo, sí le quita
#   - el poder del glotón: un zombi normal que le da un zarpazo de verdad muere; el Gymbro (con su armadura) pierde
#     un 3 % de su vida con un golpe suyo y con una pesa suya, y la armadura no se lo para; sin la skin, nada; y nada
#     si Johnny es invulnerable o si el daño no es de nadie
# Cada línea dice lo esperado. Deja el guardado de la prueba sin skins y se cierra
func probar_skins() -> void:
	set_process(false)
	Guardado.cambiar(func(g): g.skins = []; g.skin = "")
	johnny.vestir("")
	johnny.coger("fregona")
	print("Al empezar: skins %s · puesta «%s» · Johnny lleva «%s» (esperado: [], «», «»)" % [Skins.tenidas(),
		Skins.puesta(), johnny.skin])
	# sin desbloquear: la taquilla no deja
	johnny.position = Vector2(mapa.TAQUILLA_X, mapa.MURO + 36.0 + 22.0)
	johnny.direccion = "n"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.5).timeout
	mapa.taquilla.zona.abrir()   # (ya no se abre solo al arrimarse: con el clic, zona_usar.gd)
	await get_tree().create_timer(0.3).timeout
	if taquilla.abierta():
		var puesto: bool = taquilla.elegir("portero")
		# (la foto con todas en «???»: que su pista quepa en la carta, también la larga del jefe de bomberos; en la
		# vista, la interrogación en vez de Johnny: sin pistas, 12 nov)
		taquilla.marcar("portero")
		await get_tree().create_timer(0.2).timeout
		Captura.foto("captura-skins-taquilla-sin.png")
		print("Sin desbloquear: en la vista, la interrogación %s y Johnny escondido %s (esperado: true, true)" % [
			taquilla.signo.visible, not taquilla.vista.visible])
		print("Sin desbloquear: ¿puesto? %s (esperado: false) · Johnny lleva «%s» · dice «%s»" % [
			puesto, johnny.skin, taquilla.info.text])
		taquilla.cerrar()
	johnny.position = Vector2(690, 300)   # (en el despacho)
	johnny.direccion = "e"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout

	# ── El desbloqueo: cae la portera ──
	var portera: Node2D = meter_zombi("portera", johnny.position + Vector2(220, 0))
	await get_tree().create_timer(0.2).timeout
	for i in 20:
		if portera.estado == "muerto":
			break
		portera.recibir_golpe(99999, Vector2.ZERO)
		await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout
	Captura.foto("captura-skins-desbloqueo.png")
	print("Cae la portera (muerta: %s): skins %s · puesta «%s» (esperado: [\"portero\"], «»: no se pone sola)" % [
		portera.estado == "muerto", Skins.tenidas(), Skins.puesta()])
	print("Otra vez: ¿nueva? %s (esperado: false) · skins %s" % [Skins.desbloquear("portero"), Skins.tenidas()])
	# las mutaciones que salen al caer la portera: se elige una y sigue
	await get_tree().create_timer(2.0).timeout
	if menus.abierto == "mutacion":
		menus.elegir("insensible")
	get_tree().paused = false
	$Pantalla/Jefa.hide()
	# y el Glotón (le pega un aliado: que su ácido no salpique a Johnny)
	var gloton: Node2D = meter_zombi("gloton", johnny.position + Vector2(220, 0))
	await get_tree().create_timer(0.2).timeout
	for i in 20:
		if gloton.estado == "muerto":
			break
		gloton.recibir_golpe(99999, Vector2.ZERO, false, true)
		await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout
	Captura.foto("captura-skins-desbloqueo-gloton.png")
	print("Cae el Glotón (muerto: %s): skins %s · puesta «%s» (esperado: [\"portero\", \"gloton\"], «»)" % [
		gloton.estado == "muerto", Skins.tenidas(), Skins.puesta()])
	print("Otra vez: ¿nueva? %s (esperado: false) · uno que no es jefe (el vigilante): «%s» (esperado: «»)" % [
		Skins.desbloquear("gloton"), Skins.de_jefe("vigilante")])
	await get_tree().create_timer(2.0).timeout
	if menus.abierto == "mutacion":
		menus.elegir("canibal")
	get_tree().paused = false
	$Pantalla/Jefa.hide()
	# y el Gymbro
	var jefe_gymbro: Node2D = meter_zombi("gymbro", johnny.position + Vector2(220, 0))
	await get_tree().create_timer(0.2).timeout
	for i in 60:
		if jefe_gymbro.estado == "muerto":
			break
		jefe_gymbro.recibir_golpe(99999, Vector2.ZERO, false, true)
		await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout
	Captura.foto("captura-skins-desbloqueo-gymbro.png")
	print("Cae el Gymbro (muerto: %s): skins %s · puesta «%s» (esperado: [\"portero\", \"gloton\", \"gymbro\"], «»)" % [
		jefe_gymbro.estado == "muerto", Skins.tenidas(), Skins.puesta()])
	print("Otra vez: ¿nueva? %s (esperado: false)" % Skins.desbloquear("gymbro"))
	await get_tree().create_timer(2.0).timeout
	if menus.abierto == "mutacion":
		menus.elegir("insensible")
	get_tree().paused = false
	$Pantalla/Jefa.hide()
	# y el jefe de bomberos (le pega un aliado, como al Glotón)
	var jefe_bombero: Node2D = meter_zombi("bombero", johnny.position + Vector2(220, 0))
	await get_tree().create_timer(0.2).timeout
	for i in 60:
		if jefe_bombero.estado == "muerto":
			break
		jefe_bombero.recibir_golpe(99999, Vector2.ZERO, false, true)
		await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout
	Captura.foto("captura-skins-desbloqueo-bombero.png")
	print("Cae el jefe de bomberos (muerto: %s): skins %s · puesta «%s» (esperado: [\"portero\", \"gloton\", \"gymbro\", \"bombero\"], «»)" % [
		jefe_bombero.estado == "muerto", Skins.tenidas(), Skins.puesta()])
	print("Otra vez: ¿nueva? %s (esperado: false)" % Skins.desbloquear("bombero"))
	await get_tree().create_timer(2.0).timeout
	if menus.abierto == "mutacion":
		menus.elegir("canibal")
	get_tree().paused = false
	$Pantalla/Jefa.hide()
	# (lo que haya dejado ardiendo al caer: fuera)
	for c in get_tree().get_nodes_in_group("charcos"):
		c.queue_free()

	# ── La taquilla ──
	johnny.position = Vector2(mapa.TAQUILLA_X, mapa.MURO + 36.0 + 22.0)
	johnny.direccion = "n"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.5).timeout
	mapa.taquilla.zona.abrir()   # (ya no se abre solo al arrimarse: con el clic, zona_usar.gd)
	await get_tree().create_timer(0.3).timeout
	print("Taquilla: abierta al arrimarse y pulsar %s · juego en pausa %s (esperado: true, true)" % [taquilla.abierta(), get_tree().paused])
	if taquilla.abierta():
		taquilla.marcar("portero")
		await get_tree().create_timer(0.4).timeout
		Captura.foto("captura-skins-taquilla.png")
		taquilla.elegir("portero")
		print("Elegido el portero: Johnny lleva «%s» · guardado «%s» · su hoja %s · dice «%s»" % [johnny.skin,
			Guardado.cargar().skin, johnny.sprite.sprite_frames.resource_path.get_file(), taquilla.info.text])
		print("Uno que no existe: ¿puesto? %s (esperado: false) · Johnny sigue con «%s»" % [taquilla.elegir("astronauta"),
			johnny.skin])
		# (las fotos del glotón, del gymbro y del bombero, ya puestas: que su efecto quepa también con «Puesta»)
		taquilla.marcar("gloton")
		taquilla.elegir("gloton")
		await get_tree().create_timer(0.4).timeout
		Captura.foto("captura-skins-taquilla-gloton.png")
		print("Elegido el glotón: Johnny lleva «%s» · guardado «%s» · su hoja %s · dice «%s»" % [johnny.skin,
			Guardado.cargar().skin, johnny.sprite.sprite_frames.resource_path.get_file(), taquilla.info.text])
		taquilla.marcar("gymbro")
		taquilla.elegir("gymbro")
		await get_tree().create_timer(0.4).timeout
		Captura.foto("captura-skins-taquilla-gymbro.png")
		print("Elegido el gymbro: Johnny lleva «%s» · guardado «%s» · su hoja %s · dice «%s»" % [johnny.skin,
			Guardado.cargar().skin, johnny.sprite.sprite_frames.resource_path.get_file(), taquilla.info.text])
		taquilla.marcar("bombero")
		taquilla.elegir("bombero")
		await get_tree().create_timer(0.4).timeout
		Captura.foto("captura-skins-taquilla-bombero.png")
		print("Elegido el bombero: Johnny lleva «%s» · guardado «%s» · su hoja %s · dice «%s»" % [johnny.skin,
			Guardado.cargar().skin, johnny.sprite.sprite_frames.resource_path.get_file(), taquilla.info.text])
		# el cocinero (M90), ya conseguido: la lista no cabe entera y baja sola hasta su carta al elegirla con el
		# teclado o el mando (captura-skins-taquilla-cocinero.png)
		Skins.desbloquear("cocinero")
		taquilla.abrir(self)
		await get_tree().process_frame
		(taquilla.cartas["cocinero"] as Button).grab_focus()
		taquilla.elegir("cocinero")
		await get_tree().create_timer(0.5).timeout
		Captura.foto("captura-skins-taquilla-cocinero.png")
		print("Elegido el cocinero: Johnny lleva «%s» · su hoja %s · su carta a la vista %s (esperado: true)" % [johnny.skin,
			johnny.sprite.sprite_frames.resource_path.get_file(),
			(taquilla.cartas["cocinero"] as Button).get_global_rect().end.y <= get_viewport().get_visible_rect().size.y])
		# el antidisturbios (M90), igual: el último de la lista (captura-skins-taquilla-antidisturbios.png)
		Skins.desbloquear("antidisturbios")
		taquilla.abrir(self)
		await get_tree().process_frame
		(taquilla.cartas["antidisturbios"] as Button).grab_focus()
		taquilla.elegir("antidisturbios")
		await get_tree().create_timer(0.5).timeout
		Captura.foto("captura-skins-taquilla-antidisturbios.png")
		print("Elegido el antidisturbios: Johnny lleva «%s» · su hoja %s · su carta a la vista %s (esperado: true)" % [
			johnny.skin, johnny.sprite.sprite_frames.resource_path.get_file(),
			(taquilla.cartas["antidisturbios"] as Button).get_global_rect().end.y <= get_viewport().get_visible_rect().size.y])
		# la modista (M90), igual (captura-skins-taquilla-modista.png)
		Skins.desbloquear("modista")
		taquilla.abrir(self)
		await get_tree().process_frame
		(taquilla.cartas["modista"] as Button).grab_focus()
		taquilla.elegir("modista")
		await get_tree().create_timer(0.5).timeout
		Captura.foto("captura-skins-taquilla-modista.png")
		print("Elegida la modista: Johnny lleva «%s» · su hoja %s · su carta a la vista %s (esperado: true)" % [
			johnny.skin, johnny.sprite.sprite_frames.resource_path.get_file(),
			(taquilla.cartas["modista"] as Button).get_global_rect().end.y <= get_viewport().get_visible_rect().size.y])
		# la mascota (M90), igual (captura-skins-taquilla-mascota.png)
		Skins.desbloquear("mascota")
		taquilla.abrir(self)
		await get_tree().process_frame
		(taquilla.cartas["mascota"] as Button).grab_focus()
		taquilla.elegir("mascota")
		await get_tree().create_timer(0.5).timeout
		Captura.foto("captura-skins-taquilla-mascota.png")
		print("Elegida la mascota: Johnny lleva «%s» · su hoja %s · su carta a la vista %s (esperado: true)" % [
			johnny.skin, johnny.sprite.sprite_frames.resource_path.get_file(),
			(taquilla.cartas["mascota"] as Button).get_global_rect().end.y <= get_viewport().get_visible_rect().size.y])
		# el gerente (M90), igual: el último (captura-skins-taquilla-gerente.png)
		Skins.desbloquear("gerente")
		taquilla.abrir(self)
		await get_tree().process_frame
		(taquilla.cartas["gerente"] as Button).grab_focus()
		taquilla.elegir("gerente")
		await get_tree().create_timer(0.5).timeout
		Captura.foto("captura-skins-taquilla-gerente.png")
		print("Elegido el gerente: Johnny lleva «%s» · su hoja %s · su carta a la vista %s (esperado: true)" % [
			johnny.skin, johnny.sprite.sprite_frames.resource_path.get_file(),
			(taquilla.cartas["gerente"] as Button).get_global_rect().end.y <= get_viewport().get_visible_rect().size.y])
		taquilla.cerrar()
	print("Taquilla cerrada: juego en pausa %s (esperado: false)" % get_tree().paused)
	var vuelta := []
	var s := ""
	for i in Skins.LISTA.size() + 1:
		s = Skins.siguiente(s)
		vuelta.append(Skins.nombre(s))
	print("Siguiente skin (panel de pruebas): %s (esperado: El portero > El glotón > El gymbro > El bombero > El doctor Salas > El cocinero > El antidisturbios > La modista > La mascota > El gerente > La directora > El informático > El presentador > El becario > El Sujeto 1 > Conserje)" % " > ".join(vuelta))
	# el doctor Salas (M36): la mitad de las veces, un objeto más; las demás skins, nunca
	print("Objeto de más: salas %s · bombero %s · conserje %s · lo consigue «%s» (esperado: 0.5, 0, 0, «salas»)" % [
		Skins.doble("salas"), Skins.doble("bombero"), Skins.doble(""), Skins.de_jefe("cientifico_jefe")])
	# el cocinero (M90): las vendas y el botiquín curan un 50 % más; y de verdad, usando unas vendas
	var curas := []
	for skin in ["", "cocinero", "salas"]:
		johnny.skin = skin
		curas.append("%s: vendas %d, botiquín %d" % [Skins.nombre(skin), cura_de("vendas"), cura_de("botiquin")])
	johnny.skin = "cocinero"
	johnny.vida = 10
	mochila.append("vendas")
	var antes: int = johnny.vida
	usar_objeto("vendas")
	print("Curas: %s · usadas unas vendas con el cocinero: +%d · lo consigue «%s» (esperado: 25 y 40, 38 y 60, 25 y 40; +38; «cocinero»)" % [
		" · ".join(curas), johnny.vida - antes, Skins.de_jefe("cocinero")])
	johnny.skin = ""
	johnny.vida = johnny.vida_tope()
	# el antidisturbios (M90): tras un golpe, más rato sin recibir otro; de verdad, con dos golpes a 0,9 s
	var aguante := []
	for skin in ["", "antidisturbios", "cocinero"]:
		johnny.skin = skin
		johnny.invulnerable = 0.0
		var vida_antes: int = johnny.vida
		johnny.recibir_dano(5)
		var tras_uno: float = johnny.invulnerable
		var primero: int = vida_antes - johnny.vida
		await get_tree().create_timer(0.9).timeout
		vida_antes = johnny.vida
		johnny.recibir_dano(5)
		aguante.append("%s: %.1f s, 1º -%d, 2º -%d" % [Skins.nombre(skin), tras_uno, primero, vida_antes - johnny.vida])
		johnny.vida = johnny.vida_tope()
	johnny.invulnerable = 0.0
	# y nada le tira: ni lo que ponen las cargas ("tirado") ni los tropiezos (caer())
	johnny.skin = "antidisturbios"
	johnny.pisando.clear()
	johnny.pisar({"tirado": {}})
	var tirado_con: bool = johnny.pisando.has("tirado")
	var cae_con: bool = johnny.caer(1.0)
	johnny.skin = ""
	johnny.pisando.clear()
	johnny.pisar({"tirado": {}})
	var tirado_sin: bool = johnny.pisando.has("tirado")
	johnny.pisando.clear()
	print("Aguante: %s · con la skin, tirado %s y se cae %s · sin ella, tirado %s · lo consigue «%s» (esperado: 0,7 s y el 2º quita lo mismo que el 1º; 1,2 s y el 2º, nada; 0,7 s y lo mismo; false, false; true; «antidisturbios»)" % [
		" · ".join(aguante), tirado_con, cae_con, tirado_sin, Skins.de_jefe("antidisturbios")])
	# la modista (M90): un zombi dormido en la misma habitación que Johnny, a 200 y luego a 120 (le ve a 330; con la
	# skin, a 165). Sin la skin se despierta siempre (está en su habitación y le ve); con ella, solo a 120
	var camuflaje := []
	var sitio: Vector2 = johnny.position
	# un sitio con 200 de suelo despejado a su derecha (sin muros ni muebles en medio), en la misma habitación
	var espacio := get_world_2d().direct_space_state
	var libre := Vector2(690, 330)
	for y in range(120, 600, 20):
		for x in range(100, 1400, 20):
			var desde := Vector2(x, y)
			if mapa.zona_en(desde) >= 0 and mapa.zona_en(desde) == mapa.zona_en(desde + Vector2(200, 0)) 					and espacio.intersect_ray(PhysicsRayQueryParameters2D.create(desde + Vector2(0, -20), desde + Vector2(220, -20), 1)).is_empty() 					and espacio.intersect_ray(PhysicsRayQueryParameters2D.create(desde + Vector2(0, 20), desde + Vector2(220, 20), 1)).is_empty():
				libre = desde
				break
		if libre != Vector2(690, 330):
			break
	johnny.position = libre
	for skin in ["", "modista"]:
		johnny.skin = skin
		for lejos in [200.0, 120.0]:
			var dormilon: Node2D = meter_zombi("normal", johnny.position + Vector2(lejos, 0))
			dormilon.dormido = true
			dormilon.zona = mapa.zona_en(johnny.global_position)
			await get_tree().physics_frame
			await get_tree().physics_frame
			camuflaje.append("%s a %d: %s (se ven %s)" % [Skins.nombre(skin), lejos, "despierto" if not dormilon.dormido else "dormido", dormilon.se_ve(johnny)])
			dormilon.queue_free()
	# la mascota (M90): anda un 15 % más rápido; de verdad, andando hacia la derecha 0,4 s desde ese mismo sitio
	var rapideces := []
	for skin in ["", "mascota", "modista"]:
		johnny.skin = skin
		johnny.position = libre
		johnny.velocity = Vector2.ZERO
		Input.action_press("derecha")
		await get_tree().create_timer(0.4).timeout
		rapideces.append(johnny.velocity.length())
		Input.action_release("derecha")
		await get_tree().create_timer(0.3).timeout
	print("Rapidez andando: conserje %.0f · mascota %.0f (× %.2f) · modista %.0f · lo consigue «%s» (esperado: × 1.15, la modista como el conserje; «mascota»)" % [
		rapideces[0], rapideces[1], rapideces[1] / rapideces[0], rapideces[2], Skins.de_jefe("mascota")])
	# el gerente (M90): la mitad de los billetes valen $2; contado 2000 veces y, de verdad, cogiendo uno
	var billetes := []
	for skin in ["", "gerente", "mascota"]:
		johnny.skin = skin
		var suma := 0
		for i in 2000:
			suma += valor_billete()
		billetes.append("%s: $%.2f" % [Skins.nombre(skin), suma / 2000.0])
	johnny.skin = "gerente"
	var cogidos := 0
	var antes_dolares := dolares
	for i in 20:   # (20 billetes encima de Johnny: se cogen solos)
		soltar_billetes(1, johnny.position)
	await get_tree().create_timer(2.5).timeout
	cogidos = dolares - antes_dolares
	print("Billetes: de media %s · 20 cogidos con el gerente: $%d · lo consigue «%s» (esperado: $1.00, unos $1.50, $1.00; entre 20 y 40, unos 30; «gerente»)" % [
		" · ".join(billetes), cogidos, Skins.de_jefe("gerente")])
	dolares = antes_dolares
	johnny.skin = ""
	johnny.position = sitio
	print("Camuflaje (en %s, habitación %d): %s · lo consigue «%s» (esperado: Conserje despierto y despierto; La modista dormido a 200 y despierto a 120, y se ven siempre; «modista»)" % [
		libre, mapa.zona_en(libre), " · ".join(camuflaje), Skins.de_jefe("modista")])

	# ── La cara: las 8 direcciones con la fregona, y las otras armas mirando al sur (una foto por skin) ──
	johnny.position = Vector2(690, 330)
	johnny.get_node("Camara").reset_smoothing()
	johnny.hide()
	for skin in ["portero", "gloton", "gymbro", "bombero", "salas", "cocinero", "antidisturbios", "modista", "mascota", "gerente"]:
		await foto_caras(skin)
	johnny.show()
	# andando: ponerse la skin no le corta el paso (sigue con la misma animación, en el mismo dibujo)
	johnny.vestir("")
	johnny.sprite.play("andar_e")
	johnny.sprite.set_frame_and_progress(3, 0.5)
	johnny.vestir("portero")
	print("Andando: después de ponérsela «%s», dibujo %d, en marcha %s (esperado: andar_e, 3, true) · hoja %s" % [
		johnny.sprite.animation, johnny.sprite.frame, johnny.sprite.is_playing(),
		johnny.sprite.sprite_frames.resource_path.get_file()])

	# ── El daño de la fregona ──
	johnny.coger("fregona")
	johnny.vestir("")
	var de_siempre: float = johnny.arma().dano
	johnny.vestir("portero")
	var con_portero: float = johnny.arma().dano
	johnny.coger("bate")
	var bate_portero: float = johnny.arma().dano
	johnny.vestir("")
	var bate_siempre: float = johnny.arma().dano
	# (el +100 % del portero se suma a lo de los talentos de daño: × 2 sin ellos, algo menos con ellos)
	var talentos: float = johnny.stats.dano - 1.0 + johnny.stats.dano_cuerpo - 1.0
	print("Daño de la fregona: conserje %.1f · portero %.1f (× %.2f; esperado: × %.2f) · bate: conserje %.1f, portero %.1f (esperado: igual)" % [
		de_siempre, con_portero, con_portero / de_siempre, (2.0 + talentos) / (1.0 + talentos), bate_siempre, bate_portero])
	# un golpe de verdad, sin críticos, a un zombi delante
	johnny.coger("fregona")
	var critico: float = johnny.stats.critico
	johnny.stats.critico = 0.0
	var quitado := {}
	for skin in ["", "portero"]:
		johnny.vestir(skin)
		var zombi: Node2D = meter_zombi("normal", johnny.position + Vector2(40, 0))
		zombi.vida = 500
		await get_tree().process_frame
		var vida_antes: float = zombi.vida
		johnny.golpear(0.0)
		quitado[skin] = vida_antes - zombi.vida
		zombi.queue_free()
		await get_tree().process_frame
	johnny.stats.critico = critico
	print("Un golpe de fregona a un zombi: conserje le quita %d · portero %d (esperado: el doble, algo menos con talentos de daño)" % [
		quitado[""], quitado["portero"]])

	# ── El daño cuerpo a cuerpo del gymbro: × 1,5 con todas; las de fuego, igual ──
	var cuentas := []
	for arma in ["fregona", "bate", "cuchillo", "pistola", "escopeta", "mp5"]:
		johnny.coger(arma)
		johnny.vestir("")
		var siempre: float = johnny.arma().dano
		johnny.vestir("gymbro")
		cuentas.append("%s × %.1f" % [Objetos.nombre(arma), johnny.arma().dano / siempre])
	print("Daño con el gymbro: %s (esperado: × 1,5 las tres primeras, algo menos con talentos de daño; × 1 las de fuego)" % " · ".join(cuentas))
	# golpes de verdad, sin críticos, con el bate
	johnny.stats.critico = 0.0
	var golpes := []
	for arma in ["bate"]:
		johnny.coger(arma)
		var quita := {}
		for skin in ["", "gymbro"]:
			johnny.vestir(skin)
			var zombi: Node2D = meter_zombi("normal", johnny.position + Vector2(40, 0))
			zombi.vida = 500
			await get_tree().process_frame
			var vida_antes: float = zombi.vida
			johnny.golpear(0.0)
			quita[skin] = vida_antes - zombi.vida
			zombi.queue_free()
			await get_tree().process_frame
		golpes.append("%s: conserje %d, gymbro %d" % [Objetos.nombre(arma), quita[""], quita["gymbro"]])
	johnny.stats.critico = critico
	print("Un golpe a un zombi: %s (esperado: el triple)" % " · ".join(golpes))
	johnny.coger("fregona")
	johnny.coger("pistola")
	johnny.vestir("")

	await probar_skin_bombero()

	# ── El poder del glotón: quien le hace daño lo paga ──
	var modo: String = johnny.modo
	johnny.modo = "quieto"   # que Johnny no pegue solo
	var a_punto := func() -> void:   # con toda la vida y sin el parpadeo de invulnerable, para que el golpe entre
		johnny.vida = johnny.stats.vida_max
		johnny.invulnerable = 0.0
	for skin in ["", "gloton"]:
		johnny.vestir(skin)
		# un zombi normal, al lado: le da un zarpazo de verdad
		# (se sabe que le ha dado porque se queda un rato invulnerable: Caníbal le cura al morir el zombi)
		var zombi: Node2D = meter_zombi("normal", johnny.position + Vector2(46, 0))
		a_punto.call()
		for i in 300:
			if johnny.invulnerable > 0.0:
				break
			await get_tree().physics_frame
		await get_tree().process_frame
		var pego: bool = johnny.invulnerable > 0.0
		var muerto: bool = not is_instance_valid(zombi) or zombi.estado == "muerto"
		if is_instance_valid(zombi):
			zombi.queue_free()   # (que no le siga pegando)
		# el Gymbro, quieto y con su armadura: un golpe suyo y una pesa suya que le cae encima
		var gymbro: Node2D = meter_zombi("gymbro", johnny.position + Vector2(200, 0))
		await get_tree().process_frame
		gymbro.process_mode = Node.PROCESS_MODE_DISABLED
		gymbro.armadura_max = int(gymbro.vida_max * gymbro.ARMADURA)
		gymbro.armadura = gymbro.armadura_max
		var v0: int = gymbro.vida
		a_punto.call()
		johnny.recibir_dano(20, gymbro)
		var v1: int = gymbro.vida
		a_punto.call()
		var pesa := Pesa.new()
		pesa.dueno = gymbro
		pesa.desde = johnny.global_position + Vector2(80, 0)
		pesa.hasta = johnny.global_position
		pesa.vuelo = 0.2
		gymbro.get_parent().add_child(pesa)
		await get_tree().create_timer(0.5).timeout
		var v2: int = gymbro.vida
		var diez := ceili(gymbro.vida_max * Skins.mordisco("gloton"))   # (el 3 %; el nombre es de cuando era el 10 %)
		print("Poder del glotón, con «%s»: el zombi le pega %s y muere %s · el Gymbro (vida %d) pierde %d con su golpe y %d con su pesa, armadura %d de %d (esperado: %s)" % [
			skin, pego, muerto, gymbro.vida_max, v0 - v1, v1 - v2, gymbro.armadura, gymbro.armadura_max,
			"true, true · %d y %d, armadura entera" % [diez, diez] if skin == "gloton" else "true, false · 0 y 0, armadura entera"])
		gymbro.queue_free()
		await get_tree().process_frame
	# con el glotón, invulnerable o sin dueño: nada
	var otro: Node2D = meter_zombi("normal", johnny.position + Vector2(300, 0))
	await get_tree().process_frame
	johnny.invulnerable = 1.0
	johnny.recibir_dano(10, otro)
	var tras_invulnerable: bool = otro.estado != "muerto"
	a_punto.call()
	johnny.recibir_dano(10)
	print("Poder del glotón, invulnerable: el zombi sigue vivo %s · sin dueño (una explosión): Johnny pierde %d y nada más (esperado: true, 10 o menos)" % [
		tras_invulnerable, johnny.stats.vida_max - johnny.vida])
	otro.queue_free()
	johnny.modo = modo
	Guardado.cambiar(func(g): g.skins = []; g.skin = "")
	get_tree().quit()


# La skin del bombero (skins.gd), dentro de probar_skins(). Johnny en el despacho, sin pegar ni disparar solo y sin
# críticos:
#   - el daño contado: × 1,5 las armas que queman (el lanzallamas, y lo que quema el molotov) y × 1 las seis de siempre
#   - de verdad, a un zombi quieto delante: el disparo o la llama (0,3 s) y lo que sigue ardiendo después, sin
#     la skin y con ella (con el bate y la pistola, igual y sin arder); y un molotov de verdad
#   - inmune al fuego, de verdad, sin la skin y con ella: el fuego del suelo (lo que hace cada paso al pisarlo) y lo
#     que sigue ardiendo al salir, un charco de molotov a sus pies (con la skin, captura-skins-bombero-fuego.png), los
#     molotovs, el cono y las bolas de fuego del jefe de bomberos; y su hachazo, que sí le quita
func probar_skin_bombero() -> void:
	var modo: String = johnny.modo
	johnny.modo = "quieto"   # que Johnny no pegue ni dispare solo
	var critico: float = johnny.stats.critico
	johnny.stats.critico = 0.0
	johnny.direccion = "e"
	# ── contado ──
	var cuentas := []
	for arma in ["fregona", "bate", "cuchillo", "pistola", "escopeta", "mp5", "lanzallamas"]:
		johnny.coger(arma)
		johnny.vestir("")
		var siempre: float = johnny.arma().dano
		johnny.vestir("bombero")
		cuentas.append("%s × %.1f" % [Objetos.nombre(arma), johnny.arma().dano / siempre])
	print("Daño con el bombero: %s (esperado: × 1 las seis de siempre, × 1,5 la que quema)" % " · ".join(cuentas))
	var lanzados := []
	for tipo in ["molotov"]:
		var cuanto := {}
		for skin in ["", "bombero"]:
			johnny.vestir(skin)
			lanzables.poner("molotov", maxi(lanzables.cuantas("molotov"), 1))
			lanzables.tipo = tipo
			lanzables.lanzar(johnny.global_position + Vector2(-200, 100))
			var p: Node = johnny.get_parent().get_children().filter(func(n): return n.get("hasta") != null and n.get("dano_lanzar") != null).back()
			cuanto[skin] = p.dano_lanzar
			p.queue_free()   # (que no caiga: solo se mira lo que quemará)
		lanzados.append("%s × %.1f" % [lanzables.nombre(tipo), cuanto.bombero / cuanto[""]])
	lanzables.tipo = "molotov"
	print("Lo que quema lo que se lanza, con el bombero: %s (esperado: × 1,5)" % " · ".join(lanzados))

	# ── de verdad: el golpe o el disparo, y lo que sigue ardiendo el zombi ──
	var de_verdad := []
	for arma in ["lanzallamas", "bate", "pistola"]:
		johnny.coger(arma)
		var cuerpo: bool = Armas.datos(arma).tipo == "cuerpo"
		var quita := {}
		# el lanzallamas, más a la izquierda: a 46 por la derecha está el tabique del taller, y la llama no lo cruza (las
		# balas y las gotas sí llegan: nacen en la boca, que ya está al otro lado)
		var sitio: Vector2 = johnny.position
		if Armas.datos(arma).has("deposito"):
			johnny.position.x -= 200.0
		for skin in ["", "bombero"]:
			johnny.vestir(skin)
			johnny.balas = 50
			var zombi: Node2D = meter_zombi("normal", johnny.position + Vector2(50 if cuerpo else 80, 0))
			zombi.vida = 2000
			await get_tree().process_frame
			zombi.aturdido = 5.0   # quieto, delante
			var vida_antes: int = zombi.vida
			johnny.direccion = "e"
			if cuerpo:
				johnny.golpear(0.0)
			elif Armas.datos(arma).has("deposito"):
				# el lanzallamas: 0,3 s de llama, dos pellizcos (el primero, al salir), igual con la skin y sin ella
				johnny.deposito = 8.0
				johnny.llamarada.tick_t = Llamarada.TICK
				await echar_fuego(0.0, 0.3)
				await get_tree().create_timer(0.1).timeout
			else:
				johnny.disparar(0.0)
				await get_tree().create_timer(0.3).timeout   # (lo que tarda en llegar)
			var golpe: int = vida_antes - zombi.vida
			zombi.position = johnny.position + Vector2(220, 0)   # lejos mientras arde (pegado a Johnny, algo le pellizca)
			await get_tree().create_timer(2.6).timeout
			quita[skin] = [golpe, vida_antes - zombi.vida - golpe]
			zombi.queue_free()
			await get_tree().process_frame
		johnny.position = sitio
		de_verdad.append("%s: golpe %d → %d, ardiendo %d → %d" % [Objetos.nombre(arma), quita[""][0], quita.bombero[0],
			quita[""][1], quita.bombero[1]])
	print("De verdad a un zombi, sin la skin → con el bombero: %s (esperado: la mitad más el que quema, redondeando cada pellizco; el bate y la pistola, igual y sin arder)" % " · ".join(de_verdad))
	var molotov := {}
	for skin in ["", "bombero"]:
		johnny.vestir(skin)
		var zombi: Node2D = meter_zombi("normal", johnny.position + Vector2(170, 0))
		zombi.vida = 2000
		await get_tree().process_frame
		zombi.aturdido = 6.0
		lanzables.poner("molotov", maxi(lanzables.cuantas("molotov"), 1))
		lanzables.tipo = "molotov"
		var vida_antes: int = zombi.vida
		lanzables.lanzar(zombi.global_position)
		await get_tree().create_timer(3.0).timeout
		molotov[skin] = vida_antes - zombi.vida
		zombi.queue_free()
		for c in get_tree().get_nodes_in_group("charcos"):
			c.queue_free()
		await get_tree().process_frame
	print("Un molotov de verdad a un zombi quieto: en 3 s le quita %d sin la skin y %d con el bombero (× %.1f; esperado: × 1,5, más o menos)" % [
		molotov[""], molotov.bombero, molotov.bombero / maxf(1.0, molotov[""])])

	# ── inmune al fuego (que los que le acompañan no le disparen al jefe) ──
	var aliados: Array = get_tree().get_nodes_in_group("aliados")
	for a in aliados:
		a.process_mode = Node.PROCESS_MODE_DISABLED
	var puesto: Vector2 = johnny.position
	var jefe: Node2D = meter_zombi("bombero", puesto + Vector2(-160, 0))   # (en el despacho: a la derecha está la pared)
	await get_tree().create_timer(0.2).timeout
	jefe.process_mode = Node.PROCESS_MODE_DISABLED   # quieto: lo que hace, se le manda
	$Pantalla/Jefa.hide()
	var a_punto := func() -> void:   # en su sitio, con toda la vida, sin parpadeo y sin arder
		johnny.position = puesto
		johnny.velocity = Vector2.ZERO
		johnny.vida = johnny.stats.vida_max
		johnny.invulnerable = 0.0
		johnny.estados.clear()
		johnny.estado_dano = 0.0
	var pierde := func() -> int:
		return johnny.stats.vida_max - johnny.vida
	for skin in ["", "bombero"]:
		johnny.vestir(skin)
		var r := {}
		# el fuego del suelo (la cocina, el cerco de la sala del jefe): lo que le hace a cada paso mientras lo pisa
		a_punto.call()
		for i in 60:
			johnny.pisar({"fuego": {"dps": Peligros.FUEGO.dps}})
			await get_tree().physics_frame
		r.suelo = pierde.call()
		r.ardiendo = johnny.estados.has("fuego")
		await get_tree().create_timer(1.0).timeout
		r.sigue = pierde.call() - r.suelo
		# un charco de fuego de molotov a sus pies
		a_punto.call()
		var charco: Node2D = load("res://escenas/armas/charco.tscn").instantiate()
		charco.tipo = "fuego"
		charco.position = johnny.position
		johnny.get_parent().add_child(charco)
		await get_tree().create_timer(1.5).timeout
		if skin == "bombero":
			Captura.foto("captura-skins-bombero-fuego.png")
		r.charco = pierde.call()
		charco.queue_free()
		# los molotovs del jefe, encima (la botella y su fuego)
		a_punto.call()
		jefe.lanzar_molotovs(johnny)
		await get_tree().create_timer(1.8).timeout
		r.molotov = pierde.call()
		for c in get_tree().get_nodes_in_group("charcos"):
			c.queue_free()
		# su cono, 1 s apuntándole
		a_punto.call()
		var a: float = (johnny.global_position - jefe.global_position).angle()
		var puntas := []
		puntas.resize(jefe.RAYOS + 1)
		puntas.fill(150.0)
		for i in 60:
			jefe.quemar_cono(a, johnny, puntas)
			await get_tree().physics_frame
		r.cono = pierde.call()
		# sus bolas de fuego
		a_punto.call()
		jefe.mirada = (johnny.global_position - jefe.global_position).normalized()
		jefe.lanzar_bolas(johnny)
		await get_tree().create_timer(1.2).timeout
		r.bolas = pierde.call()
		# y su hachazo, de cerca
		a_punto.call()
		jefe.position = puesto + Vector2(-50, 0)
		jefe.mirada = Vector2.RIGHT
		jefe.dar_hachazo(johnny)
		r.hacha = pierde.call()
		jefe.position = puesto + Vector2(-160, 0)
		print("Inmune al fuego, con «%s»: pisando fuego 1 s pierde %d · ardiendo %s, y al salir %d más en 1 s · un charco de molotov 1,5 s, %d · los molotovs del jefe, %d · su cono 1 s, %d · sus bolas, %d · su hachazo, %d (esperado: %s)" % [
			skin, r.suelo, r.ardiendo, r.sigue, r.charco, r.molotov, r.cono, r.bolas, r.hacha,
			"0 · false, 0 · 0 · 0 · 0 · 0 · más de 0" if skin == "bombero" else "más de 0 en todo y ardiendo true"])
	a_punto.call()
	jefe.queue_free()
	for a in aliados:
		if is_instance_valid(a):
			a.process_mode = Node.PROCESS_MODE_INHERIT
	johnny.stats.critico = critico
	johnny.modo = modo
	johnny.coger("fregona")
	johnny.coger("pistola")
	johnny.vestir("")
	await get_tree().process_frame


# La foto de la cara de una skin (probar_skins y probar_skins_torre): arriba, las 8 direcciones con la fregona;
# abajo, el conserje de siempre y la skin con las otras armas, mirando al sur. Johnny, escondido
func foto_caras(skin: String) -> void:
	var dirs := ["s", "se", "e", "ne", "n", "no", "o", "so"]
	var armas := ["fregona", "bate", "cuchillo", "pistola", "escopeta", "mp5"]
	var copias := []
	var hojas_bien := 0
	for i in dirs.size() + armas.size() + 1:
		var arma: String = "fregona" if i < dirs.size() else ("fregona" if i == dirs.size() else armas[i - dirs.size() - 1])
		var w: Dictionary = Armas.datos(arma)
		var copia := Node2D.new()   # los pies, como el dibujo de Johnny (sprite.position)
		if i < dirs.size():
			copia.position = johnny.position + Vector2(-350 + 100 * i, -40)
		else:
			copia.position = johnny.position + Vector2(-350 + 100 * (i - dirs.size()), 110)
		var dibujo := AnimatedSprite2D.new()
		# el último de la segunda fila, el conserje de siempre, para comparar
		dibujo.sprite_frames = Skins.hoja(w.hoja, "" if i == dirs.size() else skin)
		if dibujo.sprite_frames.resource_path.ends_with("-%s.tres" % skin):
			hojas_bien += 1
		dibujo.centered = false
		dibujo.offset = -w.pies
		dibujo.scale = Vector2(2, 2)
		dibujo.material = johnny.sprite.material.duplicate()
		copia.add_child(dibujo)
		dibujo.play("reposo_" + (dirs[i] if i < dirs.size() else "s"))
		mapa.cosas.add_child(copia)
		copias.append(copia)
	await get_tree().create_timer(0.6).timeout
	Captura.foto("captura-skins-caras.png" if skin == "portero" else "captura-skins-caras-%s.png" % skin)
	print("Foto caras: arriba %s en %s; abajo el conserje y %s con %s · sus hojas %d de %d (esperado: 14 de 14)" % [
		Skins.nombre(skin), ", ".join(dirs), Skins.nombre(skin), ", ".join(armas), hojas_bien, dirs.size() + armas.size()])
	for c in copias:
		c.queue_free()


# Con "--captura --skins-torre": las cinco skins de Torre Velaria (parte 9 del tercer edificio; skins.gd). En la sala
# de mantenimiento, sin ninguna skin:
#   - cae la directora y desbloquea la suya, con su aviso (captura-skins-torre-desbloqueo.png); cada jefe de la torre
#     suelta la suya (de_jefe)
#   - la taquilla: se elige cada una, Johnny cambia de hoja y su carta se ve entera (captura-skins-taquilla-<id>.png)
#   - la cara de cada una en las 8 direcciones y con las otras armas (captura-skins-caras-<id>.png)
#   - la directora («Despido»): un zombi dormido muere del primer golpe, también uno dormido por el gas
#     (captura-skins-torre-despido.png); sin la skin, o despierto, no
#   - el informático: la linterna llega un 50 % más lejos (las cámaras que no le ven: dormidas desde el 9 dic)
#   - el presentador: una caja de munición da un 30 % más, de verdad
#   - el becario («Copia de seguridad»): al caer se levanta con 25 de vida, una sola vez
#     (captura-skins-torre-copia.png); sin la skin, no
#   - el Sujeto 1: al empezar, el recuadro de las mutaciones (captura-skins-torre-mutacion.png) y se elige una; sin la
#     skin, nada
# Cada línea dice lo esperado. Deja el guardado de la prueba sin skins y se cierra
func probar_skins_torre() -> void:
	set_process(false)
	Guardado.cambiar(func(g): g.skins = []; g.skin = "")
	johnny.vestir("")
	johnny.coger("fregona")
	var modo: String = johnny.modo
	johnny.modo = "quieto"   # que Johnny no pegue ni dispare solo
	johnny.position = Vector2(690, 300)   # (en el despacho)
	johnny.direccion = "e"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout

	# ── El desbloqueo: cae la directora ──
	var directora: Node2D = meter_zombi("directora", johnny.position + Vector2(220, 0))
	await get_tree().create_timer(0.2).timeout
	for i in 20:
		if directora.estado == "muerto":
			break
		directora.recibir_golpe(99999, Vector2.ZERO, false, true)
		await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout
	Captura.foto("captura-skins-torre-desbloqueo.png")
	print("Cae la directora (muerta: %s): skins %s · puesta «%s» (esperado: [\"directora\"], «»: no se pone sola)" % [
		directora.estado == "muerto", Skins.tenidas(), Skins.puesta()])
	print("Cada jefe de la torre, su skin: %s (esperado: directora, informatico, presentador, becario, sujeto)" % ", ".join(
		["directora", "informatico", "presentador", "becario", "sujeto_1"].map(func(t): return Skins.de_jefe(t))))
	await get_tree().create_timer(2.0).timeout
	if menus.abierto == "mutacion":
		menus.elegir(menus.cartas[0].id)
	get_tree().paused = false
	$Pantalla/Jefa.hide()

	# ── La taquilla: cada una, puesta ──
	var torre := ["directora", "informatico", "presentador", "becario", "sujeto"]
	for id in torre:
		Skins.desbloquear(id)
	for id in torre:
		taquilla.abrir(self)
		await get_tree().process_frame
		(taquilla.cartas[id] as Button).grab_focus()
		taquilla.elegir(id)
		await get_tree().create_timer(0.5).timeout
		Captura.foto("captura-skins-taquilla-%s.png" % id)
		print("Elegido %s: Johnny lleva «%s» · su hoja %s · su carta a la vista %s (esperado: true) · dice «%s»" % [
			Skins.nombre(id), johnny.skin, johnny.sprite.sprite_frames.resource_path.get_file(),
			(taquilla.cartas[id] as Button).get_global_rect().end.y <= get_viewport().get_visible_rect().size.y,
			taquilla.info.text.replace("\n", " / ")])
	taquilla.cerrar()
	get_tree().paused = false

	# ── Las caras ──
	johnny.position = Vector2(690, 330)
	johnny.get_node("Camara").reset_smoothing()
	johnny.hide()
	for id in torre:
		await foto_caras(id)
	johnny.show()
	johnny.vestir("")

	# ── La directora: «Despido» ──
	var despidos := []
	for caso in [["", "dormido"], ["directora", "despierto"], ["directora", "gas"], ["directora", "dormido"]]:
		johnny.skin = caso[0]
		var z: Node2D = meter_zombi("normal", johnny.position + Vector2(90, 0))
		await get_tree().process_frame
		z.vida = 500
		z.dormido = caso[1] == "dormido"
		if caso[1] == "gas":
			z.gaseado = Peligros.GAS.duerme + 5.0
		z.recibir_golpe(10, Vector2.ZERO)
		await get_tree().create_timer(0.25).timeout
		despidos.append("%s, %s: %s" % [Skins.nombre(caso[0]), caso[1],
			"muerto" if z.estado == "muerto" else "vida %d" % z.vida])
		if caso == ["directora", "dormido"]:
			Captura.foto("captura-skins-torre-despido.png")
		if z.estado != "muerto":
			z.queue_free()
	# (los jefes no duermen nunca: no tienen "dormido"; y si lo tuvieran, recibir_golpe() se los salta)
	print("Despido: %s (esperado: Conserje dormido, vida 490; despierto, vida 490; gas y dormido, muerto)" % " · ".join(despidos))

	# ── El informático: la linterna ──
	var alcances := []
	for id in ["", "informatico", "presentador"]:
		johnny.skin = id
		await get_tree().process_frame
		await get_tree().process_frame
		alcances.append("%s %.0f" % [Skins.nombre(id), luz.linterna_suelo.texture_scale * 128.0])
	print("Linterna: %s (esperado: 330, 495, 330)" % " · ".join(alcances))

	# ── El presentador: las cajas de munición ──
	johnny.coger("pistola")
	var cajas := []
	for id in ["", "presentador"]:
		johnny.skin = id
		johnny.municion.clear()
		johnny.sumar_municion()
		cajas.append("%s %d" % [Skins.nombre(id), johnny.cuanta(Armas.municion("pistola"))])
	print("Una caja de munición de la pistola (cargador %d): %s (esperado: el cargador; × 1,3 hacia arriba)" % [
		Armas.datos("pistola").cargador, " · ".join(cajas)])
	johnny.coger("fregona")

	# ── El becario: «Copia de seguridad» ──
	johnny.vestir("becario")
	johnny.invulnerable = 0.0
	johnny.escudo = 0.0   # (sin el escudo de Acero: que el golpe llegue a la vida)
	johnny.vida = 10
	johnny.recibir_dano(50)
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-skins-torre-copia.png")
	var primera := "vivo %s, vida %d, usada %s" % [johnny.vivo, johnny.vida, johnny.copia_usada]
	var segunda: bool = Skins.copia("becario") > 0 and not johnny.copia_usada
	johnny.copia_usada = false
	johnny.vestir("")
	johnny.invulnerable = 0.0
	johnny.vida = johnny.stats.vida_max
	print("Copia de seguridad: al caer, %s · ¿otra vez? %s · desfibrilador %s (esperado: vivo true, vida 25, usada true; false; false)" % [
		primera, segunda, johnny.stats.resucitar])

	# ── El Sujeto 1: una mutación al empezar ──
	mutaciones.tengo.clear()
	aplicar_talentos(Guardado.cargar().talentos)
	johnny.skin = ""
	await mutacion_al_empezar()
	var sin := "recuadro %s, mutaciones %d" % [menus.abierto == "mutacion", mutaciones.tengo.size()]
	johnny.skin = "sujeto"
	mutacion_al_empezar()   # (espera a que se elija: no se le espera aquí)
	for i in 60:
		if menus.abierto == "mutacion":
			break
		await get_tree().create_timer(0.1, true).timeout
	await get_tree().create_timer(0.4, true).timeout
	Captura.foto("captura-skins-torre-mutacion.png")
	var abierto: bool = menus.abierto == "mutacion"
	if abierto:
		menus.elegir(menus.cartas[0].id)
	await get_tree().create_timer(0.3, true).timeout
	print("Mutación al empezar: sin la skin, %s · con el Sujeto 1, recuadro %s y luego %d mutación, juego en pausa %s (esperado: false, 0; true, 1, false)" % [
		sin, abierto, mutaciones.tengo.size(), get_tree().paused])
	johnny.vestir("")
	johnny.modo = modo
	Guardado.cambiar(func(g): g.skins = []; g.skin = "")
	get_tree().quit()


# Con "--captura --taquilla-scroll" (M112): la lista de la taquilla, sin cartas cortadas por la mitad. Con unas skins
# conseguidas y otras no (como en la foto del dueño), en cada idioma: la caja mide justo un número de cartas enteras y,
# con la rueda (de verdad, con el ratón encima), con la barra arrastrada a medias y con la cruceta del mando bajando y
# subiendo hasta los dos extremos, ninguna carta se ve a medias. Fotos: captura-taquilla-scroll-<idioma>-arriba.png,
# -rueda.png (dos golpes de rueda), -abajo.png (la cruceta hasta la última). Deja el idioma y las skins como estaban
func probar_taquilla_scroll() -> void:
	set_process(false)
	var antes_idioma: String = Idioma.actual
	Guardado.cambiar(func(g): g.skins = ["gloton", "gymbro", "bombero", "cocinero"]; g.skin = "")
	johnny.vestir("")
	await get_tree().create_timer(0.3).timeout
	var fallos := 0
	for codigo in Idioma.codigos():
		Idioma.poner(codigo, false)
		get_tree().paused = true
		taquilla.abrir(self)
		await get_tree().create_timer(0.4).timeout   # (que acabe el saltito de entrada)
		var d: ScrollContainer = taquilla.desliza
		var info := "%s: caja %d de alto, paso %.0f, %d cartas a la vista de %d" % [codigo, d.size.y, taquilla.paso,
			roundi((d.size.y + 6) / taquilla.paso), taquilla.cartas.size()]
		fallos += contar_cortadas(codigo + " al abrir")
		if codigo in ["es", "de", "ru"]:
			Captura.foto("captura-taquilla-scroll-%s-arriba.png" % codigo)
		# la rueda, de verdad: dos golpes con el ratón encima de la lista
		var sitio: Vector2 = get_viewport().get_screen_transform() * d.get_global_rect().get_center()
		Input.warp_mouse(sitio)
		await get_tree().process_frame
		for i in 2:
			for pulsado in [true, false]:
				var e := InputEventMouseButton.new()
				e.button_index = MOUSE_BUTTON_WHEEL_DOWN
				e.pressed = pulsado
				e.position = sitio
				e.global_position = sitio
				Input.parse_input_event(e)
				await get_tree().process_frame
		await get_tree().process_frame
		info += " · tras 2 golpes de rueda, bajada %d (esperado: %.0f)" % [d.scroll_vertical, minf(2 * taquilla.paso,
			d.get_v_scroll_bar().max_value - d.get_v_scroll_bar().page)]
		fallos += contar_cortadas(codigo + " tras la rueda")
		if codigo in ["es", "de", "ru"]:
			Captura.foto("captura-taquilla-scroll-%s-rueda.png" % codigo)
		# la barra arrastrada a medias (a 1,4 cartas): se queda en una carta entera
		d.get_v_scroll_bar().value = taquilla.paso * 1.4
		await get_tree().process_frame
		info += " · barra a 1,4 cartas → %d" % d.scroll_vertical
		fallos += contar_cortadas(codigo + " con la barra")
		# la cruceta del mando: desde la primera carta, hasta abajo del todo y otra vez arriba
		(taquilla.cartas[""] as Button).grab_focus()
		await get_tree().process_frame
		for i in taquilla.cartas.size() - 1:
			await PruebaMando.pulsar(get_tree(), JOY_BUTTON_DPAD_DOWN)
			fallos += contar_cortadas("%s cruceta abajo %d" % [codigo, i + 1])
		var foco: Control = get_viewport().gui_get_focus_owner()
		info += " · con la cruceta abajo del todo, marcada la última %s, bajada %d de %d (esperado: true, la misma)" % [
			foco == taquilla.cartas[taquilla.ids()[-1]], d.scroll_vertical,
			d.get_v_scroll_bar().max_value - d.get_v_scroll_bar().page]
		if codigo in ["es", "de", "ru"]:
			Captura.foto("captura-taquilla-scroll-%s-abajo.png" % codigo)
		for i in taquilla.cartas.size() - 1:
			await PruebaMando.pulsar(get_tree(), JOY_BUTTON_DPAD_UP)
			fallos += contar_cortadas("%s cruceta arriba %d" % [codigo, i + 1])
		info += " · y arriba otra vez, bajada %d (esperado: 0)" % d.scroll_vertical
		print(info)
		taquilla.cerrar()
	print("Taquilla con scroll: cartas cortadas %d veces (esperado: 0)" % fallos)
	Idioma.poner(antes_idioma, false)
	Guardado.cambiar(func(g): g.skins = []; g.skin = "")
	get_tree().quit()


# Cuántas cartas de la taquilla se ven a medias (ni enteras ni fuera de la caja); las dice si hay alguna
func contar_cortadas(cuando: String) -> int:
	var caja: Rect2 = taquilla.desliza.get_global_rect()
	var cortadas := []
	for id in taquilla.cartas:
		var r: Rect2 = (taquilla.cartas[id] as Button).get_global_rect()
		var dentro := r.position.y >= caja.position.y - 0.5 and r.end.y <= caja.end.y + 0.5
		var fuera := r.end.y <= caja.position.y + 0.5 or r.position.y >= caja.end.y - 0.5
		if not dentro and not fuera:
			cortadas.append(id if id != "" else "conserje")
	if cortadas:
		print("  ¡Cortadas! %s: %s (bajada %d)" % [cuando, cortadas, taquilla.desliza.scroll_vertical])
	return 1 if cortadas else 0
