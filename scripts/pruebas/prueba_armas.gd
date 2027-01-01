# Pruebas de las armas: la sala de pruebas (--armas), el lanzallamas, el lanza ácido y la pistola
# eléctrica (--lanzallamas, --desintegrador, --pistola-electrica) y el fuego y el ácido en los enemigos (--tintes,
# --fuego-acido), los trucos de las Épicas (--epicas), que golpear se note (--sensacion), el ajuste del temblor
# (--temblor) y la música por capas (--musica). Parte de la cadena de la partida de prueba (ver partida_prueba.gd).
extends "res://scripts/pruebas/prueba_jefes.gd"


# Con "--captura --armas": la sala de pruebas (sala_armas.gd). Desde la sala de mantenimiento, F9 lleva a
# ella: cuenta en la terminal su tamaño, que la diana está en el centro, que hay luz y que se entra con la pistola. La
# pistola, en el modo asistido y a 200 de la diana, desde 72 ángulos (cada 5°; 0° = disparando hacia la derecha, 90° =
# hacia abajo): si la primera bala le da, pasa por el lado (y a cuánto) o choca, y los ángulos desde los que falla
# (desde el 24 oct la bala va de la boca al zombi: ninguno); y a quemarropa, a 40, desde 8 direcciones.
# Luego, que la diana no se ha muerto ni ha perdido vida (y cuántos zombis normales habría matado), que la reserva sigue llena y que ha recargado; que el punto pasa
# a la escopeta y la coma vuelve (con el recuento a cero) y llega a la última de la tienda (el lanza rayos), que el guion esconde las líneas y
# saca el panel; y que F9 vuelve a la sala
# de mantenimiento con las armas y las balas de antes. Fotos: captura-armas.png (la sala con las líneas de ayuda y el
# panel, tras un fallo por el lado), captura-armas-pistola-<e, se, n, o>.png (Johnny disparando con la Beretta hacia cada
# lado, con el fogonazo) y captura-armas-escopeta.png (los perdigones). Cada línea dice lo esperado
func probar_armas() -> void:
	johnny.coger("fregona")   # (entra con la de cuerpo a cuerpo en la mano, para ver que le pone la pistola)
	var antes := [johnny.huecos.duplicate(), johnny.mano, johnny.balas, johnny.reserva()]
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	var sitio: Dictionary = planta.sitios[aqui]
	var centro := Vector2(sitio.ancho, sitio.alto) / 2.0
	print("Sala de pruebas: en «%s» (esperado: armas) · %d × %d · la diana en el centro %s, la única %s (esperado: true, true) · oscuridad %s (esperado: 0) · en la mano: %s (esperado: Pistola)" % [
		sitio.tipo, sitio.ancho, sitio.alto, sala.diana.global_position.distance_to(centro) < 2.0,
		get_tree().get_nodes_in_group("zombis").size() == 1, luz.oscuridad(), johnny.arma().nombre])
	johnny.poner_modo("asistido")
	var recargo := false
	var vida_min: int = sala.diana.vida_max   # la vida más baja que se le ha visto a la diana
	var resultados := []   # [ángulo, fin, pasa, dirección]
	var foto := -1         # el primer ángulo que falla por el lado: su foto
	for grados in range(0, 360, 5):
		var a := deg_to_rad(grados)
		johnny.position = sala.diana.global_position - Vector2.from_angle(a) * 200.0
		johnny.velocity = Vector2.ZERO
		var antes_tiros := sala.tiros
		var espera := 0.0
		while sala.tiros == antes_tiros and espera < 3.0:
			await get_tree().physics_frame
			espera += get_physics_process_delta_time()
			recargo = recargo or johnny.recargando > 0.0
			vida_min = mini(vida_min, sala.diana.vida)
		var b: Dictionary = sala.balas.back()
		while b.fin == "" and espera < 5.0:
			await get_tree().physics_frame
			espera += get_physics_process_delta_time()
			vida_min = mini(vida_min, sala.diana.vida)
		resultados.append([grados, b.fin, b.pasa, johnny.direccion])
		if b.fin == "lado" and foto < 0:
			foto = grados
			await get_tree().create_timer(0.05).timeout
			Captura.foto("captura-armas.png")
	var lineas := []
	var fila := []
	for r in resultados:
		fila.append("%d° %s %s" % [r[0], r[3], "da" if r[1] == "acierto" else "%s a %d" % [r[1], roundi(r[2])]])
		if fila.size() == 6:
			lineas.append(" · ".join(fila))
			fila = []
	print("Pistola desde cada ángulo (dirección de Johnny, si da, o cómo falla y a cuánto pasa del centro; le da a menos de 23):
  " + "
  ".join(lineas))
	var falla := resultados.filter(func(r): return r[1] != "acierto")
	print("Da desde %d de %d ángulos; falla desde: %s" % [resultados.size() - falla.size(), resultados.size(),
		", ".join(falla.map(func(r): return "%d°" % r[0])) if not falla.is_empty() else "ninguno"])
	print("Diana: viva %s · la vida más baja que se le ha visto %d de %d (esperado: true, %d, siempre llena) · habría matado %d zombis normales (esperado: más de 0) · aciertos del recuento %d" % [
		sala.diana.estado != "muerto", vida_min, sala.diana.vida_max, sala.diana.vida_max, sala.abatidos, sala.aciertos])
	print("Munición: reserva %d (esperado: 99, sin fin) · ha recargado %s (esperado: true)" % [johnny.reserva(),
		recargo])
	# A quemarropa: a 40 del centro de la diana, la boca de la Beretta queda más allá del zombi (johnny.gd, tiro)
	var pegado := 0
	for grados in range(0, 360, 45):
		johnny.position = sala.diana.global_position - Vector2.from_angle(deg_to_rad(grados)) * 40.0
		johnny.velocity = Vector2.ZERO
		var tiros_antes := sala.tiros
		var espera := 0.0
		while sala.tiros == tiros_antes and espera < 3.0:
			await get_tree().physics_frame
			espera += get_physics_process_delta_time()
		var b: Dictionary = sala.balas.back()
		while b.fin == "" and espera < 5.0:
			await get_tree().physics_frame
			espera += get_physics_process_delta_time()
		pegado += 1 if b.fin == "acierto" else 0
	print("A quemarropa (a 40 de la diana): da desde %d de 8 direcciones (esperado: 8)" % pegado)
	# La Beretta disparando hacia la derecha, en diagonal hacia abajo, de espaldas y hacia la izquierda, justo al salir la bala
	for d in [["e", 0], ["se", 45], ["n", 270], ["o", 180]]:
		johnny.position = sala.diana.global_position - Vector2.from_angle(deg_to_rad(d[1])) * 140.0
		johnny.velocity = Vector2.ZERO
		var tiros_antes := sala.tiros
		var espera := 0.0
		while sala.tiros == tiros_antes and espera < 3.0:
			await get_tree().physics_frame
			espera += get_physics_process_delta_time()
		await get_tree().create_timer(0.03).timeout
		Captura.foto("captura-armas-pistola-%s.png" % d[0])
	await pulsar_y_esperar(KEY_PERIOD)
	for i in 2:
		await get_tree().physics_frame
	# (Johnny ya ha disparado con ella: lo que cuenta tienen que ser solo sus perdigones, cinco por disparo)
	print("Con el punto: %s (esperado: Escopeta) · recuento a cero: %d disparos y %d balas (esperado: cinco balas por disparo)" % [
		johnny.arma().nombre, johnny.disparos - sala.disparos_desde, sala.tiros])
	johnny.position = sala.diana.global_position - Vector2(150, 0)
	await get_tree().create_timer(1.3).timeout
	Captura.foto("captura-armas-escopeta.png")
	print("Escopeta a 150: balas %d · aciertos %d" % [sala.tiros, sala.aciertos])
	await pulsar_y_esperar(KEY_MINUS)
	await get_tree().physics_frame
	var escondido: bool = not sala.panel.visible and SalaArmas.escondido
	await pulsar_y_esperar(KEY_MINUS)
	await get_tree().physics_frame
	print("Con el guion, las líneas y el panel se esconden %s y vuelven %s (esperado: true, true)" % [escondido,
		sala.panel.visible and not SalaArmas.escondido])
	await pulsar_y_esperar(KEY_COMMA)
	await get_tree().physics_frame
	var vuelta: String = johnny.arma().nombre
	for i in 4:
		await pulsar_y_esperar(KEY_COMMA)
	print("Con la coma: %s (esperado: Pistola) · cuatro más atrás: %s (esperado: la última de la tienda, %s)" % [
		vuelta, johnny.arma().nombre, Armas.DATOS[sala.lista.back()].nombre])
	await pulsar_y_esperar(KEY_F9)
	await get_tree().create_timer(0.3).timeout
	print("De vuelta con F9: en «%s» (esperado: mantenimiento) · armas %s (esperado: true) · balas %d y %d (esperado: %d y %d)" % [
		planta.sitios[aqui].tipo, [johnny.huecos, johnny.mano] == [antes[0], antes[1]], johnny.balas, johnny.reserva(),
		antes[2], antes[3]])
	get_tree().quit()


# Pulsa y suelta una tecla y, si con ella se cambia de sitio, espera a que acabe el fundido
func pulsar_y_esperar(tecla: Key) -> void:
	for pulsada in [true, false]:
		var evento := InputEventKey.new()
		evento.keycode = tecla
		evento.pressed = pulsada
		Input.parse_input_event(evento)
	var espera := 0.0
	while not cambiando and espera < 0.2:
		await get_tree().physics_frame
		espera += get_physics_process_delta_time()
	while cambiando and espera < 3.0:
		await get_tree().physics_frame
		espera += get_physics_process_delta_time()


# Con "--captura --lanzallamas": el lanzallamas de la llamarada continua (Armas.DATOS.lanzallamas, llamarada.gd; la
# hoja de ahora, conserje-48-lanzallamas, en la postura de apuntar). Primero, en la sala de mantenimiento, Johnny lo
# compra en la tienda de armas del ordenador (captura-lanzallamas-tienda.png, con él marcado) y cuenta su hoja, su daño
# por segundo, su alcance (10 casillas), su depósito, su recarga, su empuje, sus pies, su boca hacia el este, que no le
# salen chispitas y que las cajas de munición no le valen. Luego, en la sala de pruebas (F9: cabe la llama
# entera), con el lanzallamas comprado y gastando gasolina de verdad:
#   - la llamarada: 1 s echando fuego hacia la derecha (a la izquierda está el panel de la sala) con tres zombis en la
#     misma línea, a 120 y a 250 (los dos dentro: pierden vida, arden y el primero se va hacia atrás) y a 430 (más allá de las 10 casillas: ni se entera).
#     Johnny no pierde vida, no queda fuego en el suelo y el depósito gasta 1 s; al soltar, se apaga
#     (captura-lanzallamas-llama.png, a media llama, con la barra de gasolina abajo)
#   - a oscuras (Luz.evento, como en el apagón), la llama alumbra alrededor (captura-lanzallamas-oscuro.png); y al
#     soltar, se despega de la boca y se va (captura-lanzallamas-apagando.png); y contra la pared, se corta en ella y se
#     aplasta abriéndose (captura-lanzallamas-pared.png)
#   - hacia zombis entre dos direcciones del dibujo (chorro_torcido): al un poco apartado de la línea, sale recto por
#     donde apunta el tubo y su cono de 45° le da; al del hueco entre la diagonal y abajo, se gira lo justo para que
#     entre por el borde; sin bailar entre dos direcciones (captura-lanzallamas-recto.png y captura-lanzallamas-hueco.png)
#   - el depósito: casi vacío y con una gasolina en la mochila, al vaciarse se llena solo y la gasta; sin gasolina,
#     «¡Sin gasolina!», saca la de cuerpo a cuerpo y la Q no deja volver (captura-lanzallamas-sin-gasolina.png); al coger
#     una gasolina del suelo vuelve a sacar el lanzallamas y lo llena
#   - la llama en las 8 direcciones (captura-lanzallamas-<dirección>.png); andando, anda lo mismo que sin echar fuego
#     (captura-lanzallamas-andando.png); y con las 4 skins, con su hoja
#     (captura-lanzallamas-<skin>.png), con Johnny quieto en la postura de apuntar
# Cada línea dice lo esperado. Deja el guardado como estaba y se cierra
func probar_lanzallamas() -> void:
	var antes := Guardado.cargar()
	Guardado.cambiar(func(g2):
		g2.skins = ["portero", "gloton", "gymbro", "bombero"]
		g2.skin = "")
	johnny.vestir("")
	await comprar_en_tienda("lanzallamas", "captura-lanzallamas-tienda.png")

	# comprado: sus números, su boca y sin chispitas; las balas no le valen
	var id := "lanzallamas"
	var w := Armas.datos(id)
	johnny.modo = "quieto"   # que no eche fuego por su cuenta: aquí lo echa la prueba
	await get_tree().create_timer(0.3).timeout
	print("Lanzallamas en la mano: %s · hoja «%s» · daño %d/s · alcance %.0f (%.0f casillas) · depósito %.0f s (lleno: %.1f) · recarga %.1f s · empuje %.1f · pies %s · boca este %s · chispitas %s · icono «%s» · la caja es para «%s» (esperado: lanzallamas, conserje-48-lanzallamas.tres, 30, 320 (10), 8 (8.0), 1.5, 0.5, (48, 72), (25, -20), false, lanzallamas, pistola: la de repuesto)" % [
		johnny.huecos.fuego, johnny.sprite.sprite_frames.resource_path.get_file(), w.dano, w.alcance, w.alcance / Planta.CASILLA,
		w.deposito, johnny.deposito, w.recarga, w.empuje, w.pies, w.boca.e, w.has("detalle"), Objetos.icono(id), johnny.arma_de_caja()])

	# a la sala de pruebas (allí le ponen la pistola y la gasolina sin fin: se le vuelve a dar este, gastando)
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	johnny.coger(id)
	johnny.municion_sin_fin = false
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no le tape en las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.direccion = "e"
	johnny.get_node("Camara").reset_smoothing()
	var z := []
	for d in [Vector2(120, 0), Vector2(250, 0), Vector2(430, 0)]:
		var zombi: Node2D = meter_zombi("lento", johnny.position + d)
		zombi.vida = 500
		z.append(zombi)
	await get_tree().process_frame
	for zombi in z:
		zombi.aturdido = 30.0   # quietos (los empujones sí les mueven)
	var x0: float = z[0].position.x
	while "gasolina" in mochila:
		mochila.erase("gasolina")
	mochila.append_array(["gasolina", "gasolina"])   # (para que la barra de abajo enseñe dos)
	var deposito0: float = johnny.deposito
	var vida_johnny: int = johnny.vida
	var charcos: int = get_tree().get_nodes_in_group("charcos").size()
	await echar_fuego(0.0, 1.0, "captura-lanzallamas-llama.png")
	var encendida: bool = johnny.llamarada.encendida
	var gastado: float = deposito0 - johnny.deposito
	await get_tree().create_timer(0.3).timeout
	print("Llamarada 1 s hacia la derecha: a 120 pierde %d, arde %s, empujado %.0f · a 250 pierde %d, arde %s (esperado: más de 50 (con lo que arde y los críticos), true, más de 0, y lo mismo)" % [
		500 - z[0].vida, z[0].arder_t > 0.0, z[0].position.x - x0, 500 - z[1].vida, z[1].arder_t > 0.0])
	print("Zombi a 430 (más allá de las 10 casillas): pierde %d · arde %s (esperado: 0 y false)" % [500 - z[2].vida, z[2].arder_t > 0.0])
	print("Depósito gastado %.2f s (esperado: 1.00 más o menos) · Johnny -%d (esperado: 0) · fuego nuevo en el suelo %d (esperado: 0) · encendida mientras %s, al soltar %s (esperado: true, false)" % [
		gastado, vida_johnny - johnny.vida, get_tree().get_nodes_in_group("charcos").size() - charcos, encendida,
		johnny.llamarada.visible])
	for zombi in z:
		zombi.remove_from_group("zombis")
		zombi.queue_free()

	# a oscuras (como en el apagón): la llama alumbra alrededor; y al soltar, se despega de la boca y se va
	Luz.evento = 0.85
	await get_tree().create_timer(0.8).timeout
	await echar_fuego(0.0, 0.6, "captura-lanzallamas-oscuro.png")
	var alumbra: bool = johnny.llamarada.luz.enabled and johnny.llamarada.luz.energy > 0.5
	for i in 4:
		await get_tree().physics_frame
	Captura.foto("captura-lanzallamas-apagando.png")
	print("A oscuras: oscuridad %.2f · la llama alumbra %s · al soltar, despegada de la boca %.0f de %.0f (esperado: 0.85, true, más de 0)" % [
		Luz.nivel, alumbra, johnny.llamarada.cola, johnny.llamarada.largo])
	# y un poco después: la llama que se va, enfriándose y subiendo, y el humo de la boquilla y de la punta
	await get_tree().create_timer(0.18).timeout
	Captura.foto("captura-lanzallamas-apagando2.png")
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-lanzallamas-apagando3.png")
	print("Apagado: humo %.2f s · se ve %s (esperado: entre 0.4 y 0.9, true)" % [johnny.llamarada.apagado,
		johnny.llamarada.visible])
	Luz.evento = 0.0
	await get_tree().create_timer(0.8).timeout
	# contra la pared: la llama se corta en ella y se aplasta abriéndose (captura-lanzallamas-pared.png)
	var puesto: Vector2 = johnny.global_position
	johnny.global_position = sala.diana.global_position + Vector2(380, 200)
	johnny.get_node("Camara").reset_smoothing()
	await echar_fuego(0.0, 0.5, "captura-lanzallamas-pared.png")
	print("Contra la pared: la llama llega a %.0f de %.0f (esperado: menos de 320)" % [johnny.llamarada.tope, johnny.llamarada.alcance])
	johnny.global_position = puesto
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.4).timeout
	# hacia zombis entre dos direcciones del dibujo: sale recto por el tubo y el cono le da al que no está justo en él
	# (al que queda fuera, se gira lo justo)
	johnny.global_position = sala.diana.global_position + Vector2(-150, -100)
	johnny.get_node("Camara").reset_smoothing()
	await chorro_torcido("lanzallamas")
	johnny.global_position = puesto
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.4).timeout

	# el depósito: casi vacío y con una gasolina, se llena solo al vaciarse y la gasta
	while "gasolina" in mochila:
		mochila.erase("gasolina")
	mochila.append("gasolina")
	johnny.deposito = 0.1
	await echar_fuego(PI, 0.3)
	var recarga: bool = johnny.recargando > 0.0
	await get_tree().create_timer(1.7).timeout
	print("Depósito vacío con una gasolina: recarga sola %s · depósito %.1f s · gasolinas que quedan %d (esperado: true, 8.0, 0)" % [
		recarga, johnny.deposito, mochila.count("gasolina")])
	# sin gasolina: se apaga, avisa y saca la de cuerpo a cuerpo, y la Q no deja volver
	johnny.deposito = 0.1
	await echar_fuego(PI, 0.3)
	Captura.foto("captura-lanzallamas-sin-gasolina.png")
	var mano: String = johnny.mano
	johnny.cambiar_mano()
	print("Sin gasolina: en la mano «%s» · después de la Q, «%s» · llama encendida %s (esperado: cuerpo, cuerpo, false)" % [
		mano, johnny.mano, johnny.llamarada.encendida])
	# coge una gasolina del suelo: vuelve a sacar el lanzallamas y lo llena
	soltar_objeto("gasolina", johnny.position + Vector2(30, 0))
	await get_tree().create_timer(2.2).timeout
	print("Coge una gasolina del suelo: en la mano «%s» · depósito %.1f s · gasolinas %d (esperado: fuego, 8.0, 0)" % [
		johnny.mano, johnny.deposito, mochila.count("gasolina")])

	# las 8 direcciones, quieto en la postura de apuntar (con la gasolina sin fin: aquí ya no se cuenta)
	johnny.municion_sin_fin = true
	var posturas := []
	for d in johnny.DIRS:
		johnny.deposito = w.deposito
		johnny.direccion = d
		await echar_fuego(johnny.DIRS.find(d) * PI / 4, 0.4, "captura-lanzallamas-%s.png" % d)
		posturas.append(johnny.sprite.animation)
		await get_tree().create_timer(0.2).timeout
	print("Postura echando fuego en cada dirección: %s (esperado: quieto_<dirección> en las 8)" % ", ".join(posturas))

	# andando: echando fuego anda lo mismo que sin echarlo (0,8 s hacia la derecha cada vez, desde parado), con la llama
	# saliendo del tubo mientras anda (captura-lanzallamas-andando.png)
	var andado := []
	for con_fuego in [false, true]:
		johnny.global_position = sala.diana.global_position + Vector2(-300, 200)
		johnny.velocity = Vector2.ZERO
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.2).timeout
		var desde: Vector2 = johnny.global_position
		Input.action_press("derecha")
		if con_fuego:
			await echar_fuego(0.0, 0.8, "captura-lanzallamas-andando.png")
		else:
			await get_tree().create_timer(0.8).timeout
		Input.action_release("derecha")
		andado.append(johnny.global_position.distance_to(desde))
		await get_tree().create_timer(0.3).timeout
	print("Andando 0,8 s: sin fuego %.0f · echando fuego %.0f (esperado: lo mismo, más o menos)" % andado)

	# con cada skin: su hoja del lanzallamas
	for skin in ["portero", "gloton", "gymbro", "bombero"]:
		Skins.poner(skin)
		johnny.vestir(skin)
		johnny.direccion = "e"
		johnny.deposito = w.deposito
		await echar_fuego(0.0, 0.3, "captura-lanzallamas-%s.png" % skin)
		print("Con %s: hoja «%s» (esperado: conserje-48-lanzallamas-%s.tres)" % [skin, johnny.sprite.sprite_frames.resource_path.get_file(), skin])
		await get_tree().create_timer(0.2).timeout

	Guardado.cambiar(func(g2):
		g2.dolares = antes.dolares
		g2.skins = antes.skins
		g2.skin = antes.skin)
	get_tree().quit()


# Compra un arma en la tienda de armas del ordenador (con dólares de sobra): antes, una foto de la tienda con ella
# marcada y lo que dice de ella. Lo usan probar_lanzallamas, probar_desintegrador y probar_pistola_electrica
func comprar_en_tienda(id: String, foto: String) -> void:
	Guardado.cambiar(func(g2): g2.dolares = maxi(g2.dolares, 200))
	abrir_ordenador()
	await get_tree().create_timer(0.4).timeout
	ordenador.abrir("armas", "b_" + id)
	await get_tree().create_timer(0.3).timeout
	print("En la tienda: %s a la venta por $%d · dice «%s»" % [Armas.DATOS[id].nombre, Armas.PRECIOS[id], ordenador.info.text])
	Captura.foto(foto)
	comprar_y_llevar(id)
	await get_tree().process_frame
	print("Comprado: en la mano %s · dice «%s»" % [johnny.huecos.fuego, ordenador.info.text])
	ordenador.abrir("")
	ordenador.apagar()
	await get_tree().process_frame


# Johnny echa fuego con el lanzallamas (o el chorro del lanza ácido) hacia "angulo" durante "segundos" (en cada paso,
# como si se mantuviera el botón) y, si se pide, saca una foto a la mitad. Lo usan probar_lanzallamas,
# probar_desintegrador y probar_skin_bombero
# Con "-- --rafaga" detrás, a partir de la foto saca además una de cada dos pasos hasta el final (<foto>-01.png,
# -02...: unas 15 a 30 por segundo, para ver cómo se mueve, por ejemplo el rayo del lanza rayos en un GIF)
func echar_fuego(angulo: float, segundos: float, foto := "") -> void:
	var t := 0.0
	var hecha := foto == ""
	var rafaga := "--rafaga" in OS.get_cmdline_user_args() and not hecha
	var pasos := 0
	while t < segundos:
		johnny.intentar_atacar(angulo)
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if not hecha and t >= segundos / 2.0:
			hecha = true
			Captura.foto(foto)
		elif hecha and rafaga:
			pasos += 1
			if pasos % 2 == 0:
				Captura.foto(foto.get_basename() + "-%02d.png" % (pasos / 2))


# El chorro del lanza ácido (o la llama del lanzallamas) hacia zombis que no caen en ninguna de las 8 direcciones del
# dibujo (abajo a la derecha, más hacia abajo que la diagonal, como en la foto del dueño del 25 oct). Johnny mira hacia
# abajo (el tubo de la diagonal va más tumbado y le quedaría más lejos), sin cambiar de dirección mientras. Al zombi un
# poco apartado de la línea del tubo ya le pilla su cono de 45°: el chorro sale recto por el tubo, sin girarse nada, y
# le da (captura-<arma>-recto.png). Al que cae justo en el hueco entre la diagonal y abajo (a unos 36° del tubo), el
# chorro se gira desde el tubo lo justo para que entre por el borde, con el margen (MARGEN_CHORRO: queda a 19,5° del
# chorro), y le da (captura-<arma>-hueco.png). Luego el zombi va de la diagonal a abajo mientras le echa el chorro:
# Johnny pasa de una a otra una sola vez (no baila entre las dos)
func chorro_torcido(arma: String) -> void:
	var w: Dictionary = johnny.arma()
	var borde := rad_to_deg(Llamarada.ABRE - johnny.MARGEN_CHORRO)
	for caso in [["recto", Vector2(25, 160)], ["hueco", Vector2(80, 150)]]:
		var zombi: Node2D = meter_zombi("lento", johnny.position + caso[1])
		zombi.vida = 500
		await get_tree().process_frame
		zombi.aturdido = 30.0   # quieto (los empujones sí le mueven)
		var hacia: Vector2 = zombi.global_position - johnny.global_position
		var cambios := 0
		var antes := ""
		var t := 0.0
		while t < 0.6:
			johnny.intentar_atacar(hacia.angle())
			if antes != "" and johnny.direccion != antes:
				cambios += 1
			antes = johnny.direccion
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
			if t >= 0.3 and t - get_physics_process_delta_time() < 0.3:
				Captura.foto("captura-%s-%s.png" % [arma, caso[0]])
		var l: Llamarada = johnny.llamarada
		var boca: Vector2 = l.global_position - Vector2(0, Llamarada.ALTURA)
		var eje := (Vector2.from_angle(l.angulo) + Vector2(0, (Llamarada.ALTURA - Llamarada.ALTURA_CUERPO) / l.alcance)).normalized()
		var tubo := deg_to_rad(w.cano[johnny.direccion])
		var cuerpo: Vector2 = zombi.global_position - Vector2(0, Llamarada.ALTURA_CUERPO)   # (donde se le ve el cuerpo)
		var de_boca: Vector2 = johnny.global_position + Vector2(w.boca[johnny.direccion].x * 2.0, 16.0 + w.boca[johnny.direccion].y * 2.0)
		var del_tubo := rad_to_deg(absf(angle_difference((cuerpo - boca).angle(), tubo)))
		print("Chorro hacia un zombi %s: mira «%s» (postura «%s») · cambios de dirección %d · sale a %.1f de la boca del dibujo · el zombi, a %.1f° del tubo · entre el tubo y el chorro %.1f° · el zombi, a %.1f° del chorro · le quita %d (esperado: s (quieto_s), 0, 0.0, %s, %s, %s, más de 0)" % [
			"un poco apartado de la línea del tubo (ya dentro del cono)" if caso[0] == "recto" else "en el hueco entre la diagonal y abajo (fuera del cono)",
			johnny.direccion, johnny.sprite.animation, cambios, boca.distance_to(de_boca), del_tubo,
			rad_to_deg(absf(angle_difference(eje.angle(), tubo))), rad_to_deg(absf(angle_difference((cuerpo - boca).angle(), eje.angle()))),
			500 - zombi.vida,
			"menos de %.1f" % borde if caso[0] == "recto" else "más de 22,5",
			"0.0, sin girarse" if caso[0] == "recto" else "%.1f, girado solo lo que se pasa" % (del_tubo - borde),
			"igual que del tubo" if caso[0] == "recto" else "%.1f, al borde con el margen" % borde])
		zombi.remove_from_group("zombis")
		zombi.queue_free()
		await get_tree().create_timer(0.4).timeout
	# el zombi va de la diagonal (abajo a la derecha) a abajo en 1 s, con el chorro encima
	var zombi: Node2D = meter_zombi("lento", johnny.position + Vector2(150, 150))
	await get_tree().process_frame
	zombi.aturdido = 30.0
	var direcciones := []
	var t := 0.0
	while t < 1.0:
		zombi.global_position = johnny.global_position + Vector2(150, 150).lerp(Vector2(10, 170), t)
		johnny.intentar_atacar((zombi.global_position - johnny.global_position).angle())
		if direcciones.is_empty() or direcciones[-1] != johnny.direccion:
			direcciones.append(johnny.direccion)
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	print("El zombi pasa de la diagonal a abajo: Johnny mira %s (esperado: [\"se\", \"s\"], una sola vez cada una)" % [direcciones])
	zombi.remove_from_group("zombis")
	zombi.queue_free()


# Con "--captura --desintegrador": el lanza ácido (Armas.DATOS.desintegrador: en el juego «Lanza ácido» y por dentro
# el desintegrador), un lanzallamas de ácido. Su hoja es la del lanzallamas con las bombonas verdes y sin la llamita
# (tools/hoja_lanza_acido.py; casilla de 96x96 con los pies en 48,72) y su chorro, el de la llamarada con "acido"
# (llamarada.gd y chorro_acido.gdshader). Como el lanzallamas, en la sala de mantenimiento, Johnny lo compra en la
# tienda de armas del ordenador (captura-desintegrador-tienda.png, con él marcado) y cuenta sus números, su boca y que
# las balas no le valen. Luego, en la sala de pruebas (F9), gastando bidones de ácido de verdad:
#   - quieto, sin echar el chorro, la gota de ácido de la boquilla (goteo.gd): se hincha, cuelga entera
#     (captura-desintegrador-gota.png) y se suelta y cae (captura-desintegrador-cae.png)
#   - el chorro: 1 s hacia la derecha con tres zombis en la misma línea, a 120 y a 250 (los dos dentro: pierden vida,
#     se quedan con la herida de ácido y el primero se va hacia atrás) y a 430 (más allá de las 10 casillas: ni se
#     entera). Johnny no pierde vida, no queda ningún charco y no alumbra; al soltar, se apaga
#     (captura-desintegrador-chorro.png, a medio chorro), y la gota que colgaba se ha soltado
#   - al soltar, se despega de la boquilla y se va deshaciendo (captura-desintegrador-soltando.png y, un poco
#     después, captura-desintegrador-soltando2.png); y contra la pared se corta
#     en ella y salpica (captura-desintegrador-pared.png)
#   - hacia zombis entre dos direcciones del dibujo (chorro_torcido): al un poco apartado de la línea, sale recto por
#     donde apunta el tubo y su cono de 45° le da; al del hueco entre la diagonal y abajo, se gira lo justo para que
#     entre por el borde; sin bailar entre dos direcciones (captura-desintegrador-recto.png y
#     captura-desintegrador-hueco.png)
#   - el depósito: casi vacío y con un bidón de ácido en la mochila, al vaciarse se llena solo y lo gasta; sin bidones,
#     «¡Sin ácido!», saca la de cuerpo a cuerpo y la Q no deja volver (captura-desintegrador-sin-acido.png, con la barra
#     verde del depósito vacía; una gasolina no le vale); al coger un bidón del suelo (captura-desintegrador-bidon.png,
#     el bidón en el suelo) vuelve a sacar el lanza ácido y lo llena
#   - el chorro en las 8 direcciones (captura-desintegrador-<dirección>.png), con la gota colgando antes de echarlo
#     (captura-desintegrador-gota-<dirección>.png), y con las 4 skins, con su hoja (captura-desintegrador-<skin>.png),
#     con el depósito sin fin
#   - al jefe de bomberos, al que el fuego no le hace nada, el ácido sí le quita vida (al final: su barra de vida se queda)
#   - los bidones de ácido: de 4000 gordos, cerca de 1 de cada 4 suelta uno (y nada más); ni los otros zombis ni el
#     reparto al azar los dan nunca; y en las Colecciones salen en los dos edificios, con «lo suelta el gordo»
# Cada línea dice lo esperado. Deja el guardado como estaba y se cierra
# El lanza hielo (15 nov): comprarlo, sus números, el chorro de niebla helada con tres zombis en línea (se van poniendo
# azules y lentos y, al segundo de chorro, se congelan; el de más allá de las 9 casillas, nada), cómo se les pasa, el
# chorro contra la pared y al soltarlo, el depósito con la bombona de nitrógeno, dos direcciones y dos skins
func probar_lanza_hielo() -> void:
	Guardado.cambiar(func(g2):
		g2.skins = ["portero", "gymbro"]
		g2.skin = "")
	johnny.vestir("")
	await comprar_en_tienda("lanza_hielo", "captura-lanza-hielo-tienda.png")
	var id := "lanza_hielo"
	var w := Armas.datos(id)
	johnny.modo = "quieto"
	await get_tree().create_timer(0.3).timeout
	print("Lanza hielo en la mano: nombre «%s» · hoja «%s» · efecto %s · alcance %.0f (%.0f casillas) · depósito %.0f s · daño %.0f/s · empuje %.1f · relleno %s · icono «%s» (esperado: Lanza hielo, conserje-48-lanza-hielo.tres, hielo, 288 (9), 8, 0, 0.0, nitrogeno, lanza_hielo)" % [
		w.nombre, johnny.sprite.sprite_frames.resource_path.get_file(), w.efecto, w.alcance, w.alcance / Planta.CASILLA,
		w.deposito, w.dano, w.empuje, w.relleno, Objetos.icono(id)])

	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	johnny.coger(id)
	johnny.municion_sin_fin = false
	while "nitrogeno" in mochila:
		mochila.erase("nitrogeno")
	mochila.append_array(["nitrogeno", "nitrogeno"])
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.direccion = "e"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout

	# el chorro: medio segundo (se enfrían a medias) y otro medio (se congelan)
	var z := []
	for d in [Vector2(110, 0), Vector2(230, 0), Vector2(400, 0)]:
		var zombi: Node2D = meter_zombi("lento", johnny.position + d)
		zombi.vida = 500
		z.append(zombi)
	await get_tree().process_frame
	for zombi in z:
		zombi.aturdido = 30.0   # quietos
	var vida_johnny: int = johnny.vida
	await echar_fuego(0.0, 0.6, "captura-lanza-hielo-chorro.png")
	var helor: Array = z.map(func(zz): return snappedf(zz.helor, 0.01))
	var lento: float = z[0].sprite.speed_scale
	await echar_fuego(0.0, 1.0, "captura-lanza-hielo-congelando.png")
	var congelados: Array = z.map(func(zz): return zz.congelado > 0.0)
	await get_tree().create_timer(0.5).timeout   # (que se vaya la niebla: se ven azules y quietos)
	Captura.foto("captura-lanza-hielo-congelados.png")
	print("Nube 0,6 s: frío %s · el primero anda al %.0f %% (esperado: unos 0.5, 0.5 y 0; menos de 100)" % [helor, lento * 100.0])
	print("Nube 1,6 s: congelados %s · pierden %d, %d y %d · Johnny -%d (esperado: true, true, false; 0, 0, 0; 0)" % [
		congelados, 500 - z[0].vida, 500 - z[1].vida, 500 - z[2].vida, vida_johnny - johnny.vida])
	await get_tree().create_timer(3.8).timeout
	print("A los 4,3 s: siguen congelados %s · frío %s (esperado: false, false, false; 0, 0, 0)" % [
		z.map(func(zz): return zz.congelado > 0.0), z.map(func(zz): return snappedf(zz.helor, 0.01))])
	# se le pasa el frío si deja de darle: medio segundo de chorro y luego 1,5 s sin
	await echar_fuego(0.0, 0.5)
	var con_frio: float = z[0].helor
	await get_tree().create_timer(1.5).timeout
	print("Se le pasa: frío %.2f → %.2f (esperado: unos 0.33 → 0) · hielo en el shader %.2f (esperado: 0)" % [
		con_frio, z[0].helor, z[0].sprite.material.get_shader_parameter("hielo")])
	for zombi in z:
		zombi.remove_from_group("zombis")
		zombi.queue_free()

	# un jefe (el Gymbro, andando sin moverse de su sitio y sin atacar): tarda el doble en congelarse (3 s de nube), se
	# queda congelado 2 s, todo golpe es crítico (amarillo, el doble) y al deshelarse 3 s sin que el frío le haga nada
	var jefe: Node2D = meter_zombi("gymbro", johnny.position + Vector2(170, 0))
	await get_tree().process_frame
	jefe.quieto = true
	jefe.andar(999.0)
	johnny.invulnerable = 60.0
	await echar_fuego(0.0, 1.8)
	var jefe_a_medias: bool = jefe.congelado > 0.0
	await echar_fuego(0.0, 1.5, "captura-lanza-hielo-jefe.png")
	var jefe_congelado: float = jefe.congelado
	await get_tree().create_timer(0.3).timeout
	var vida_jefe: int = jefe.vida
	jefe.recibir_golpe(10, Vector2(50, 0))
	await get_tree().create_timer(0.1).timeout
	Captura.foto("captura-lanza-hielo-jefe-critico.png")
	print("Jefe: a los 1,8 s congelado %s · a los 3,3 s %.1f s · golpe de 10 le quita %d · vivo %s (esperado: false, unos 1.8, %d, true)" % [
		jefe_a_medias, jefe_congelado, vida_jefe - jefe.vida, jefe.estado != "muerto", roundi(10 * johnny.stats.critico_x)])
	await get_tree().create_timer(1.8).timeout
	var tras: float = jefe.congelado
	await echar_fuego(0.0, 1.0)
	print("Jefe deshelado: congelado %.1f · frío tras 1 s de nube %.2f (esperado: 0, 0: aún sin frío)" % [tras, jefe.frio().helor])
	vida_jefe = jefe.vida
	jefe.recibir_golpe(10, Vector2(50, 0))
	print("Jefe sin congelar: golpe de 10 le quita %d (esperado: 10)" % [vida_jefe - jefe.vida])
	jefe.remove_from_group("zombis")
	jefe.queue_free()
	johnny.invulnerable = 0.0
	await get_tree().create_timer(0.5).timeout

	# al soltar, y contra la pared
	await echar_fuego(0.0, 0.6)
	for i in 5:
		await get_tree().physics_frame
	Captura.foto("captura-lanza-hielo-soltando.png")
	await get_tree().create_timer(0.5).timeout
	var puesto: Vector2 = johnny.global_position
	johnny.global_position = sala.diana.global_position + Vector2(380, 200)
	johnny.get_node("Camara").reset_smoothing()
	await echar_fuego(0.0, 0.6, "captura-lanza-hielo-pared.png")
	print("Contra la pared: llega a %.0f de %.0f (esperado: menos de 288)" % [johnny.llamarada.tope, johnny.llamarada.alcance])
	johnny.global_position = puesto
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.5).timeout

	# el depósito: vacío con una bombona, se llena solo y la gasta
	while "nitrogeno" in mochila:
		mochila.erase("nitrogeno")
	mochila.append("nitrogeno")
	johnny.deposito = 0.1
	await echar_fuego(PI, 0.3)
	await get_tree().create_timer(1.7).timeout
	Captura.foto("captura-lanza-hielo-deposito.png")
	print("Depósito vacío con una bombona: depósito %.1f s · bombonas que quedan %d · el texto «%s» (esperado: 8.0, 0, Lanza hielo   8 s · ...x0)" % [
		johnny.deposito, mochila.count("nitrogeno"), texto_del_arma()])

	# dos direcciones más y dos skins
	johnny.municion_sin_fin = true
	for d in ["s", "no"]:
		johnny.direccion = d
		await echar_fuego(johnny.DIRS.find(d) * PI / 4, 0.5, "captura-lanza-hielo-%s.png" % d)
		await get_tree().create_timer(0.4).timeout
	for skin in ["portero", "gymbro"]:
		Skins.poner(skin)
		johnny.vestir(skin)
		johnny.direccion = "e"
		await echar_fuego(0.0, 0.4, "captura-lanza-hielo-%s.png" % skin)
		print("Con %s: hoja «%s» (esperado: conserje-48-lanza-hielo-%s.tres)" % [skin,
			johnny.sprite.sprite_frames.resource_path.get_file(), skin])
		await get_tree().create_timer(0.3).timeout
	get_tree().quit()


# Con "--captura --anicos": el lanza hielo, parte 2 (15 nov). En la sala de pruebas, tres zombis (normal, lento y
# venenoso) se congelan: el bloque de hielo que les envuelve; un golpe de 1 a uno congelado lo mata (revienta en
# añicos, sin cuerpo ni sangre, y deja un charco de agua que no resbala y se seca) y uno a uno sin congelar le quita lo
# normal. Uno sin congelar muere como siempre. Y la portera (jefa, sin Minijefe): congelada, el golpe es crítico
func probar_anicos() -> void:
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
	johnny.global_position = sala.diana.global_position + Vector2(-120, 200)
	johnny.direccion = "e"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	var z := []
	for par in [["normal", Vector2(110, -20)], ["lento", Vector2(210, 30)], ["venenoso", Vector2(330, -10)], ["normal", Vector2(-160, 20)]]:
		var zombi: Node2D = meter_zombi(par[0], johnny.position + par[1])
		zombi.vida = 100
		z.append(zombi)
	await get_tree().process_frame
	for zombi in z:
		zombi.aturdido = 30.0   # quietos
	for i in 3:
		z[i].congelar(8.0)
	await get_tree().create_timer(0.25).timeout
	Captura.foto("captura-anicos-formando.png")
	await get_tree().create_timer(0.9).timeout
	Captura.foto("captura-anicos-bloque.png")
	print("Congelados: bloque %s (esperado: true, true, true, false)" % [z.map(func(zz): return zz.bloque != null)])

	# un golpe de 1 al congelado (muere) y uno de 10 al que no
	z[0].recibir_golpe(1, Vector2(50, 0))
	z[3].recibir_golpe(10, Vector2(-50, 0))
	await get_tree().create_timer(0.15).timeout
	Captura.foto("captura-anicos-golpe.png")
	print("Golpe de 1 al congelado: muerto %s · golpe de 10 al otro: le quita %d (esperado: true, 10)" % [z[0].estado == "muerto", 100 - z[3].vida])

	# los otros dos congelados, también de un golpe de 1; el otro cae como siempre
	z[1].recibir_golpe(1, Vector2(80, 0))
	z[2].recibir_golpe(1, Vector2(80, 0))
	z[3].recibir_golpe(200, Vector2(80, 0))
	await get_tree().create_timer(0.15).timeout
	Captura.foto("captura-anicos-revientan.png")
	await get_tree().create_timer(0.25).timeout
	Captura.foto("captura-anicos-trozos.png")
	var charcos := get_tree().get_nodes_in_group("charcos").filter(func(c): return c.tipo == "deshielo")
	print("Rematados: en añicos %s · se ven %s · bloques %s · charcos de agua %d (esperado: true, true, true, false; false, false, false, true; null x4; 3)" % [
		z.map(func(zz): return zz.en_anicos), z.map(func(zz): return zz.sprite.visible), z.map(func(zz): return zz.bloque), charcos.size()])
	await get_tree().create_timer(1.0).timeout
	Captura.foto("captura-anicos-charco.png")
	var vida_johnny: int = johnny.vida
	johnny.global_position = charcos[0].global_position
	await get_tree().create_timer(0.5).timeout
	print("Johnny en el charco: estados %s · vida -%d (esperado: sin resbaladizo; 0)" % [johnny.get("estados"), vida_johnny - johnny.vida])
	await get_tree().create_timer(4.0).timeout
	print("A los 6 s: charcos de agua %d (esperado: 0)" % get_tree().get_nodes_in_group("charcos").filter(func(c): return is_instance_valid(c) and c.tipo == "deshielo").size())

	# la portera: dos pellizcos de frío de 1 (a la mitad, a los jefes) la congelan; congelada, un golpe es crítico
	johnny.global_position = sala.diana.global_position + Vector2(-120, 200)
	johnny.invulnerable = 60.0
	var portera: Node2D = meter_zombi("portera", johnny.position + Vector2(170, 0))
	await get_tree().process_frame
	portera.quieto = true
	portera.andar(999.0)
	portera.enfriar(1.0, 4.0)
	var medio: bool = portera.congelado > 0.0
	portera.enfriar(1.0, 4.0)
	await get_tree().create_timer(0.8).timeout
	var vida_p: int = portera.vida
	portera.recibir_golpe(10, Vector2(50, 0))
	await get_tree().create_timer(0.1).timeout
	Captura.foto("captura-anicos-portera.png")
	print("Portera: con medio frío congelada %s · luego %.1f s · golpe de 10 le quita %d (esperado: false, unos 1.2, %d)" % [
		medio, portera.congelado, vida_p - portera.vida, roundi(10 * johnny.stats.critico_x)])
	await get_tree().create_timer(1.5).timeout
	print("Portera a los 2,4 s: congelada %s (esperado: false)" % [portera.congelado > 0.0])
	get_tree().quit()


func probar_desintegrador() -> void:
	var antes := Guardado.cargar()
	Guardado.cambiar(func(g2):
		g2.skins = ["portero", "gloton", "gymbro", "bombero"]
		g2.skin = "")
	johnny.vestir("")
	await comprar_en_tienda("desintegrador", "captura-desintegrador-tienda.png")

	# comprado: sus números, su boca y sin chispitas; las balas no le valen
	var id := "desintegrador"
	var w := Armas.datos(id)
	johnny.modo = "quieto"   # que no eche el chorro por su cuenta: aquí lo echa la prueba
	await get_tree().create_timer(0.3).timeout
	print("Lanza ácido en la mano: nombre «%s» · hoja «%s» · efecto %s · alcance %.0f (%.0f casillas) · depósito %.0f s · recarga %.1f s · empuje %.1f · daño %.0f/s · pies %s · boca este %s · chispitas %s · icono «%s» · la caja es para «%s» (esperado: Lanza ácido, conserje-48-desintegrador.tres, acido, 320 (10), 8, 1.5, 0.5, 30, (48, 72), (26, -20), false, desintegrador, pistola: la de repuesto)" % [
		w.nombre, johnny.sprite.sprite_frames.resource_path.get_file(), w.efecto, w.alcance, w.alcance / Planta.CASILLA,
		w.deposito, w.recarga, w.empuje, w.dano, w.pies, w.boca.e, w.has("detalle"), Objetos.icono(id), johnny.arma_de_caja()])

	# a la sala de pruebas (allí le ponen la pistola y el depósito sin fin: se le vuelve a dar este)
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	johnny.coger(id)
	johnny.municion_sin_fin = false
	while "bidon_acido" in mochila:
		mochila.erase("bidon_acido")
	mochila.append_array(["bidon_acido", "bidon_acido"])   # (para que la barra de abajo enseñe dos)
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no le tape en las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.direccion = "e"
	johnny.get_node("Camara").reset_smoothing()

	# la gota de la boquilla: se hincha, cuelga entera (la foto) y se suelta y cae
	await get_tree().create_timer(0.3).timeout
	var hinchandose: bool = johnny.goteo.t > 0.0
	johnny.goteo.t = johnny.goteo.dura * 0.8
	await get_tree().physics_frame
	Captura.foto("captura-desintegrador-gota.png")
	johnny.goteo.t = johnny.goteo.dura + Goteo.CUELGA - 0.01
	await get_tree().physics_frame
	var cae: bool = johnny.goteo.cayendo.size() > 0
	await get_tree().create_timer(0.12).timeout
	Captura.foto("captura-desintegrador-cae.png")
	await get_tree().create_timer(0.5).timeout
	print("La gota de la boquilla: se hincha %s · se suelta y cae %s · ya en el suelo %s (esperado: true, true, true)" % [
		hinchandose, cae, johnny.goteo.cayendo.is_empty()])

	# el chorro: 1 s hacia la derecha con tres zombis en la misma línea
	var z := []
	for d in [Vector2(120, 0), Vector2(250, 0), Vector2(430, 0)]:
		var zombi: Node2D = meter_zombi("lento", johnny.position + d)
		zombi.vida = 500
		z.append(zombi)
	await get_tree().process_frame
	for zombi in z:
		zombi.aturdido = 30.0   # quietos (los empujones sí les mueven)
	var x0: float = z[0].position.x
	var vida_johnny: int = johnny.vida
	var charcos: int = get_tree().get_nodes_in_group("charcos").size()
	johnny.goteo.t = johnny.goteo.dura * 0.8   # (una gota colgando: al echar el chorro se suelta)
	await get_tree().physics_frame
	await echar_fuego(0.0, 1.0, "captura-desintegrador-chorro.png")
	var encendido: bool = johnny.llamarada.encendida
	var alumbra: bool = johnny.llamarada.luz.enabled
	var gota_suelta: bool = johnny.goteo.t == 0.0
	await get_tree().create_timer(0.3).timeout
	print("Chorro 1 s hacia la derecha: a 120 pierde %d, ácido %s, empujado %.0f · a 250 pierde %d, ácido %s (esperado: más de 30 (con los críticos), true, más de 0, y lo mismo)" % [
		500 - z[0].vida, z[0].get_node_or_null("herida_acido") != null, z[0].position.x - x0, 500 - z[1].vida,
		z[1].get_node_or_null("herida_acido") != null])
	print("Zombi a 430 (más allá de las 10 casillas): pierde %d · ácido %s (esperado: 0 y false)" % [500 - z[2].vida,
		z[2].get_node_or_null("herida_acido") != null])
	print("Johnny -%d (esperado: 0) · charcos nuevos %d (esperado: 0) · encendido mientras %s, al soltar %s · alumbra %s · la gota que colgaba, suelta %s (esperado: true, false, false, true)" % [
		vida_johnny - johnny.vida, get_tree().get_nodes_in_group("charcos").size() - charcos, encendido,
		johnny.llamarada.visible, alumbra, gota_suelta])
	for zombi in z:
		zombi.remove_from_group("zombis")
		zombi.queue_free()

	# al soltar, se despega de la boquilla y se va; y contra la pared, se corta en ella y salpica
	await echar_fuego(0.0, 0.6)
	for i in 4:
		await get_tree().physics_frame
	Captura.foto("captura-desintegrador-soltando.png")
	print("Al soltar: despegado de la boquilla %.0f de %.0f (esperado: más de 0)" % [johnny.llamarada.cola, johnny.llamarada.largo])
	# y un poco después: el resto del chorro, deshaciéndose en pegotes, y el chorrito de la boquilla cayendo
	for i in 6:
		await get_tree().physics_frame
	Captura.foto("captura-desintegrador-soltando2.png")
	await get_tree().create_timer(0.5).timeout
	var puesto: Vector2 = johnny.global_position
	johnny.global_position = sala.diana.global_position + Vector2(380, 200)
	johnny.get_node("Camara").reset_smoothing()
	await echar_fuego(0.0, 0.5, "captura-desintegrador-pared.png")
	print("Contra la pared: el chorro llega a %.0f de %.0f (esperado: menos de 320)" % [johnny.llamarada.tope, johnny.llamarada.alcance])
	johnny.global_position = puesto
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.4).timeout
	# hacia zombis entre dos direcciones del dibujo: sale recto por el tubo y el cono le da al que no está justo en él
	# (al que queda fuera, se gira lo justo)
	johnny.global_position = sala.diana.global_position + Vector2(-150, -100)
	johnny.get_node("Camara").reset_smoothing()
	await chorro_torcido("desintegrador")
	johnny.global_position = puesto
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.4).timeout

	# el depósito: casi vacío y con un bidón de ácido, se llena solo al vaciarse y lo gasta
	while "bidon_acido" in mochila:
		mochila.erase("bidon_acido")
	mochila.append("bidon_acido")
	johnny.deposito = 0.1
	await echar_fuego(PI, 0.3)
	var recarga: bool = johnny.recargando > 0.0
	await get_tree().create_timer(1.7).timeout
	print("Depósito vacío con un bidón: recarga sola %s · depósito %.1f s · bidones que quedan %d · el texto «%s» (esperado: true, 8.0, 0, Lanza ácido   8 s · bidón de ácido x0)" % [
		recarga, johnny.deposito, mochila.count("bidon_acido"), texto_del_arma()])
	# sin bidones (con una gasolina en la mochila, que no le vale): se apaga, avisa y saca la de cuerpo a cuerpo, y la Q
	# no deja volver
	mochila.append("gasolina")
	johnny.deposito = 0.1
	await echar_fuego(PI, 0.3)
	var aviso: Array = johnny.get_parent().get_children().filter(
		func(n): return n is Label and n.text.begins_with("¡Sin")).map(func(n): return n.text)
	Captura.foto("captura-desintegrador-sin-acido.png")
	var mano: String = johnny.mano
	johnny.cambiar_mano()
	print("Sin bidones (con una gasolina): aviso %s · en la mano «%s» · después de la Q, «%s» · chorro encendido %s · gasolinas %d (esperado: [\"¡Sin ácido!\"], cuerpo, cuerpo, false, 1)" % [
		aviso, mano, johnny.mano, johnny.llamarada.encendida, mochila.count("gasolina")])
	mochila.erase("gasolina")
	# coge un bidón del suelo (la foto, antes de que vuele hacia él): vuelve a sacar el lanza ácido y lo llena
	soltar_objeto("bidon_acido", johnny.position + Vector2(60, 0))
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-desintegrador-bidon.png")
	await get_tree().create_timer(2.2).timeout
	print("Coge un bidón del suelo: en la mano «%s» · depósito %.1f s · bidones %d · icono «%s» (esperado: fuego, 8.0, 0, obj-bidon_acido)" % [
		johnny.mano, johnny.deposito, mochila.count("bidon_acido"), Objetos.icono("bidon_acido")])

	# las 8 direcciones: la gota colgando antes y el chorro saliendo del tubo, en la postura de apuntar (con el
	# depósito sin fin: aquí ya no se cuenta)
	johnny.municion_sin_fin = true
	var posturas := []
	for d in johnny.DIRS:
		johnny.deposito = w.deposito
		johnny.direccion = d
		await get_tree().physics_frame
		johnny.goteo.t = johnny.goteo.dura * 0.8
		await get_tree().physics_frame
		Captura.foto("captura-desintegrador-gota-%s.png" % d)
		await echar_fuego(johnny.DIRS.find(d) * PI / 4, 0.4, "captura-desintegrador-%s.png" % d)
		posturas.append(johnny.sprite.animation)
		await get_tree().create_timer(0.4).timeout
	print("Postura echando el chorro en cada dirección: %s (esperado: quieto_<dirección> en las 8)" % ", ".join(posturas))

	# con cada skin: su hoja del lanza ácido
	for skin in ["portero", "gloton", "gymbro", "bombero"]:
		Skins.poner(skin)
		johnny.vestir(skin)
		johnny.direccion = "e"
		johnny.deposito = w.deposito
		await echar_fuego(0.0, 0.3, "captura-desintegrador-%s.png" % skin)
		print("Con %s: hoja «%s» · puntas de la gota %s (esperado: conserje-48-desintegrador-%s.tres, true)" % [skin,
			johnny.sprite.sprite_frames.resource_path.get_file(), johnny.sprite.sprite_frames.has_meta("puntas"), skin])
		await get_tree().create_timer(0.2).timeout

	# al jefe de bomberos el fuego no le hace nada; el ácido, sí (quieto: que no ataque)
	var jefe: Node2D = meter_zombi("bombero", johnny.position + Vector2(150, 0))
	await get_tree().process_frame
	jefe.process_mode = Node.PROCESS_MODE_DISABLED
	var vida_jefe: int = jefe.vida
	await echar_fuego(0.0, 1.0)
	print("Jefe de bomberos (inmune al fuego %s): pierde %d con 1 s de ácido (esperado: true, más de 30)" % [
		jefe.get("inmune_fuego"), vida_jefe - jefe.vida])
	jefe.remove_from_group("zombis")
	jefe.queue_free()

	# los bidones de ácido: solo los suelta el gordo, 1 de cada 4 (y entonces nada más), en los dos edificios
	var suelta := {}
	for ed in ["apartamentos", "centro"]:
		for i in 2000:
			var obj := Objetos.que_suelta("venenoso", ed, "ferreteria" if ed == "centro" else "")
			suelta[obj] = suelta.get(obj, 0) + 1
	var otros := 0   # bidones de los demás zombis o del reparto al azar
	for tipo in ["normal", "lento", "rapido", "explosivo", "tentaculos"]:
		for i in 400:
			if Objetos.que_suelta(tipo) == "bidon_acido" or Objetos.que_suelta(tipo, "centro", "restaurante") == "bidon_acido":
				otros += 1
	for i in 2000:
		if Objetos.al_azar() == "bidon_acido" or Objetos.al_azar("centro") == "bidon_acido":
			otros += 1
	print("De 4000 gordos: %s (esperado: cerca de 1000 bidon_acido y el resto \"\", nada más) · bidones de otros zombis o al azar %d (esperado: 0)" % [
		suelta, otros])
	print("Colecciones: en los Apartamentos %s, en el centro %s · «%s» y «%s» · nombre «%s» · al baúl %s (esperado: true, true, lo suelta el gordo dos veces, Bidón de ácido, true)" % [
		"bidon_acido" in Objetos.de_edificio("apartamentos"), "bidon_acido" in Objetos.de_edificio("centro"),
		Objetos.donde("bidon_acido", "apartamentos"), Objetos.donde("bidon_acido", "centro"), Objetos.nombre("bidon_acido"),
		"bidon_acido" in Objetos.todos()])

	Guardado.cambiar(func(g2):
		g2.dolares = antes.dolares
		g2.skins = antes.skins
		g2.skin = antes.skin)
	get_tree().quit()


# El texto del arma que lleva Johnny (el del cartel de la sala de mantenimiento: johnny.avisar_arma), su primera línea
func texto_del_arma() -> String:
	var texto := [""]   # (en una lista: la función de dentro no puede cambiar una variable de fuera)
	var f := func(t): texto[0] = t
	johnny.arma_cambiada.connect(f)
	johnny.avisar_arma()
	johnny.arma_cambiada.disconnect(f)
	return texto[0].get_slice("\n", 0)


# Con "--captura --tintes": el fuego y el ácido de los enemigos, pintados por su shader (zombi.gd, quemaduras;
# escenas/personajes/quemaduras.gdshaderinc; armas_creadas.gd, la herida): llamas que suben desde los pies, lenguas
# por encima y chispas; manchas de ácido con burbujas y gotas. En la sala de pruebas, cuatro zombis quietos
# (como la diana): uno sin nada, uno ardiendo, uno con el ácido del lanza ácido y uno con las dos cosas a la vez, y un
# jefe (el gymbro, quieto) con ácido. Fotos a la luz, otra un poco después (las llamas suben y las manchas han crecido)
# y a oscuras (lo que luce brilla: la copia de brillo.gd; el que arde lleva la luz naranja de sus llamas y el del
# ácido, una verde); luego el jefe con su ácido y su luz verde, que se van al acabarse, y uno que muere ardiendo
# (cae en llamas, se apagan y se vuelve carbón)
func probar_tintes() -> void:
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
	johnny.direccion = "n"
	johnny.get_node("Camara").reset_smoothing()
	var z := []
	for i in 4:
		z.append(meter_zombi("normal", johnny.position + Vector2(-165 + i * 110, -90)))
	await get_tree().process_frame
	for zombi in z:
		zombi.diana = true   # quietos en su sitio y sin perder vida
		zombi.casa = zombi.position
	# lo que tiene puesto: "fuego/ácido", y si brilla a oscuras (la copia de brillo.gd, visible)
	var efecto := func(nodo: Node2D) -> String:
		var s: Node = nodo.get_node("Sprite") if nodo.has_node("Sprite") else nodo.get("sprite")
		var m: Material = s.material
		if not m is ShaderMaterial:
			return "0.00/0.00 sin brillo"
		var b: Node = s.get_node_or_null("Brillo")
		return "%.2f/%.2f %s" % [Brillo.valor(m, "fuego"), Brillo.valor(m, "acido"), "brilla" if b and b.visible else "sin brillo"]
	var luz_acido := func(nodo: Node2D) -> bool:
		return nodo.has_node("LuzAcido") and nodo.get_node("LuzAcido").visible and not nodo.get_node("LuzAcido").is_queued_for_deletion()
	# el fuego y el ácido se renuevan cada medio segundo, mientras se hacen las fotos
	var sigue := [true]
	var renovar := func() -> void:
		while sigue[0]:
			for i in [1, 3]:
				z[i].prender()
			for i in [2, 3]:
				ArmasCreadas.herir(z[i], "acido", 4)
			await get_tree().create_timer(0.5).timeout
	renovar.call()
	await get_tree().create_timer(0.7).timeout
	Captura.foto("captura-tintes-luz.png")
	print("Tintes (fuego/ácido): sin nada %s · ardiendo %s · ácido %s · las dos %s (esperado: 0.00/0.00 sin brillo, 1.00/0.00 brilla, 0.00/más de 0.5 brilla y 1.00/más de 0.5 brilla)" % [
		efecto.call(z[0]), efecto.call(z[1]), efecto.call(z[2]), efecto.call(z[3])])
	print("Tintes: luz del fuego %s · luz verde del ácido: sin nada %s, ardiendo %s, ácido %s, las dos %s (esperado: true; false, false, true y true)" % [
		z[1].llamas.luz.visible, luz_acido.call(z[0]), luz_acido.call(z[1]), luz_acido.call(z[2]), luz_acido.call(z[3])])
	await get_tree().create_timer(0.55).timeout
	Captura.foto("captura-tintes-luz-2.png")
	Luz.evento = 0.85
	await get_tree().create_timer(0.8).timeout
	Captura.foto("captura-tintes-oscuro.png")
	Luz.evento = 0.0
	sigue[0] = false
	for zombi in z:
		zombi.remove_from_group("zombis")
		zombi.queue_free()
	await get_tree().create_timer(0.8).timeout

	# un jefe con ácido: verde mientras le dura, y se le va al acabarse
	var jefe: Node2D = meter_zombi("gymbro", johnny.position + Vector2(0, -150))
	await get_tree().create_timer(0.2).timeout
	jefe.process_mode = Node.PROCESS_MODE_DISABLED   # quieto (la herida sigue: va aparte)
	ArmasCreadas.herir(jefe, "acido", 4)
	var herida: Node = jefe.get_node("herida_acido")
	herida.process_mode = Node.PROCESS_MODE_ALWAYS
	var vida0: int = jefe.vida
	await get_tree().create_timer(0.6).timeout
	Captura.foto("captura-tintes-jefe.png")
	var con: String = efecto.call(jefe)
	var con_luz: bool = luz_acido.call(jefe)
	await get_tree().create_timer(3.0).timeout
	print("Tintes: el jefe con ácido %s y luz verde %s; al acabarse %s y luz verde %s (esperado: 0.00/más de 0.3 brilla, true, 0.00/0.00 sin brillo y false) · pierde %d (esperado: más de 0) · herida acabada %s (esperado: true)" % [
		con, con_luz, efecto.call(jefe), luz_acido.call(jefe), vida0 - jefe.vida, not is_instance_valid(herida)])
	jefe.remove_from_group("zombis")
	jefe.queue_free()
	await get_tree().create_timer(0.3).timeout

	# uno que muere ardiendo: cae teñido de fuego y se vuelve carbón
	var quemado: Node2D = meter_zombi("normal", johnny.position + Vector2(0, -110))
	await get_tree().process_frame
	quemado.aturdido = 30.0
	quemado.vida = 3
	quemado.prender(4.0)
	await get_tree().create_timer(0.55).timeout
	Captura.foto("captura-tintes-cae.png")
	await get_tree().create_timer(1.6).timeout
	Captura.foto("captura-tintes-carbon.png")
	print("Tintes: el quemado, muerto %s · fuego/ácido mientras ennegrece %s (esperado: true y el fuego entre 0 y 0.6: se va apagando)" % [
		quemado.estado == "muerto", efecto.call(quemado)])
	get_tree().quit()


# Con "--captura --impacto": el impacto de Sprite Fusion (impacto.gd) junto al de siempre (bala.gd, chocar). En la
# sala de pruebas, a media luz, una bala de pistola contra la pared de la izquierda: fotos del de siempre y del nuevo en
# los mismos momentos (captura-impacto-viejo-N.png y captura-impacto-nuevo-N.png: 1 la estrella, 2 las medias lunas y
# el anillo, 3 las chispas cayendo y 4 el polvo y el humo), una ráfaga de balas y perdigones (captura-impacto-rafaga.png)
# y los colores de la estela: una crítica (captura-impacto-critico.png) y una de la Épica (captura-impacto-epica.png)
func probar_impacto() -> void:
	await pulsar_y_esperar(KEY_F9)
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	johnny.modo = "quieto"
	johnny.direccion = "o"
	# la pared de la izquierda: Johnny a 120 unidades de ella
	var rayo := PhysicsRayQueryParameters2D.create(johnny.global_position, johnny.global_position + Vector2(-2000, 0), 1)
	var pared := get_world_2d().direct_space_state.intersect_ray(rayo)
	if not pared:
		print("Impacto · no hay pared a la izquierda")
		get_tree().quit()
		return
	johnny.global_position = pared.position + Vector2(260, 0)
	johnny.get_node("Camara").reset_smoothing()
	Luz.evento = 0.5
	await get_tree().create_timer(0.8).timeout
	var disparar := func(angulo: float, radio := 4.0, critico := false, epica := false) -> void:
		var bala: Node2D = load("res://escenas/armas/bala.tscn").instantiate()
		bala.velocidad = Vector2.from_angle(PI + angulo) * 1400.0
		bala.radio = radio
		bala.critico = critico
		bala.atraviesa = 1 if epica else 0
		bala.altura = 22.0
		bala.vida = 1.0
		johnny.get_parent().add_child(bala)
		bala.global_position = pared.position + Vector2(30, 0)   # justo delante: da en la pared en el siguiente paso
	for nuevo in [false, true]:
		Impacto.activo = nuevo   # (el de antes, solo para compararlos)
		var nombre := "nuevo" if nuevo else "viejo"
		disparar.call(0.15)
		await get_tree().physics_frame
		await get_tree().physics_frame
		await get_tree().process_frame
		Captura.foto("captura-impacto-%s-1.png" % nombre)
		var esperas := [0.06, 0.08, 0.25]
		for i in esperas.size():
			await get_tree().create_timer(esperas[i]).timeout
			Captura.foto("captura-impacto-%s-%d.png" % [nombre, i + 2])
		await get_tree().create_timer(1.5).timeout
	print("Impacto · quedan impactos sueltos: %d (esperado: 0)" % get_tree().current_scene.get_children().filter(func(n): return n is Impacto).size())
	# una ráfaga de perdigones (más pequeños) y dos balas, una detrás de otra
	for i in 6:
		disparar.call(randf_range(-0.5, 0.5), 3.0 if i % 3 else 4.0)
		await get_tree().create_timer(0.05).timeout
	Captura.foto("captura-impacto-rafaga.png")
	for cual in ["critico", "epica"]:
		await get_tree().create_timer(1.5).timeout
		disparar.call(0.15, 4.0, cual == "critico", cual == "epica")
		await get_tree().create_timer(0.06).timeout
		Captura.foto("captura-impacto-%s.png" % cual)
	Impacto.activo = true
	Luz.evento = 0.0
	get_tree().quit()


# Con "--captura --recarga-hud" (17 nov): con la pistola y con la gatling vacías, recarga y, al acabar, mira que no
# dispara hasta que las balas han entrado en el HUD (johnny.metiendo) y que luego sí. Foto de las balas entrando:
# captura-recarga-hud.png. Luego se cierra
func probar_recarga_hud() -> void:
	await pulsar_y_esperar(KEY_F9)
	await get_tree().create_timer(0.5).timeout
	johnny.modo = "quieto"
	for id in ["pistola", "gatling"]:
		johnny.coger(id)
		johnny.sostener("fuego")
		var tipo := Armas.municion(id)
		johnny.municion[tipo] = 999
		johnny.balas = 0
		johnny.empezar_recarga()
		var recarga: float = johnny.recargando
		while johnny.recargando > 0.0:
			await get_tree().physics_frame
		var espera: float = johnny.metiendo
		var antes: bool = johnny.lista_para_disparar()
		if id == "gatling":
			await get_tree().create_timer(espera * 0.5, false).timeout
			Captura.foto("captura-recarga-hud.png")
			await get_tree().create_timer(espera * 0.5 + 0.05, false).timeout
		else:
			await get_tree().create_timer(espera + 0.05, false).timeout
		print("Recarga del HUD (%s, %d balas): recarga %.2f s, luego entran en %.2f s · dispara nada más recargar %s (esperado: false) · cuando han entrado %s (esperado: true)" % [
			id, johnny.balas, recarga, espera, antes, johnny.lista_para_disparar()])
	get_tree().quit()


# Con "--captura --bala-pared": Johnny pegado a la pared de la izquierda de la sala de pruebas dispara contra ella con la
# pistola, la MP5 y la escopeta. La boca del arma queda al otro lado de la pared: las balas tienen que nacer delante y
# dar en ella, ninguna puede verse pasada la pared (johnny.ante_pared). Foto: captura-bala-pared.png
func probar_bala_pared() -> void:
	await pulsar_y_esperar(KEY_F9)
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	johnny.modo = "quieto"
	var rayo := PhysicsRayQueryParameters2D.create(johnny.global_position, johnny.global_position + Vector2(-2000, 0), 1)
	var pared := get_world_2d().direct_space_state.intersect_ray(rayo)
	if not pared:
		print("Bala y pared · no hay pared a la izquierda")
		get_tree().quit()
		return
	johnny.global_position = pared.position + Vector2(johnny.RADIO + 1.0, 0)
	johnny.get_node("Camara").reset_smoothing()
	Luz.evento = 0.5
	var balas := func() -> Array:
		return johnny.get_parent().get_children().filter(func(n): return n.get_script() == preload("res://scripts/armas/bala.gd"))
	for id in ["pistola", "mp5", "escopeta"]:
		llevar_arma(id, 0, true, false)
		await get_tree().create_timer(0.5).timeout
		johnny.direccion = "o"
		johnny.balas = johnny.arma().cargador
		var boca: float = johnny.tiro(PI, johnny.arma(), "o")[0].x
		johnny.disparar(PI)
		var nacen: int = balas.call().size()
		var pasadas := 0
		for i in 20:
			for b in balas.call():
				if b.global_position.x < pared.position.x - 0.5:
					pasadas += 1
			if id == "pistola" and i == 1:
				await get_tree().process_frame
				Captura.foto("captura-bala-pared.png")
			await get_tree().physics_frame
		print("Bala y pared · %s: salen de x=%.0f con la pared en x=%.0f (esperado: delante, mayor) | nacen %d | pasadas de la pared: %d (esperado: 0) | quedan: %d (esperado: 0)" % [
			id, boca, pared.position.x, nacen, pasadas, balas.call().size()])
	Luz.evento = 0.0
	get_tree().quit()


# Con "--captura --charcos": los charcos que burbujean (charco.gd: veneno, ácido y vómito) junto a uno de fuego, para
# compararlos. En la sala de pruebas, en fila delante de Johnny: fotos al caer (se extienden), con sus
# burbujas, cuando empiezan a secarse a trozos y con la mancha que dejan. Cuenta si se pisan y se cierra
# El gordo revienta al morir (M38): la corona y las gotas de veneno (captura-reventon-1 y -2), el charco grande con sus
# burbujas gordas (captura-reventon-charco y -charco-2) y cómo se seca (captura-reventon-seca). Lo que comprueba, en la
# terminal
func probar_reventon() -> void:
	await pulsar_y_esperar(KEY_F9)
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	johnny.modo = "quieto"
	johnny.direccion = "n"
	var gordo: Node2D = meter_zombi("venenoso", johnny.position + Vector2(0, -170))
	await get_tree().physics_frame
	gordo.process_mode = Node.PROCESS_MODE_DISABLED   # (que no escupa ni se mueva antes de tiempo)
	await get_tree().create_timer(0.3).timeout
	gordo.process_mode = Node.PROCESS_MODE_INHERIT
	gordo.recibir_golpe(99999, Vector2.UP * 300.0)
	await get_tree().create_timer(0.12).timeout
	Captura.foto("captura-reventon-1.png")
	await get_tree().create_timer(0.25).timeout
	Captura.foto("captura-reventon-2.png")
	var charcos := get_tree().get_nodes_in_group("charcos").filter(func(c): return c.tipo == "reventon")
	var reventones := johnny.get_parent().get_children().filter(func(n): return n is EfectoSuelo and n.tipo == "reventon")
	print("  reventón: charcos grandes %d (esperado: 1) | efecto %d (esperado: 1)" % [charcos.size(), reventones.size()])
	await get_tree().create_timer(1.3).timeout
	Captura.foto("captura-reventon-charco.png")
	await get_tree().create_timer(0.6).timeout
	Captura.foto("captura-reventon-charco-2.png")
	if not charcos.is_empty():
		var c: Node2D = charcos[0]
		print("  charco: radio %d | pisa en el centro %s (esperado: true) | a 90 %s (esperado: true) | a 130 %s (esperado: false) | burbujas gordas %d" % [
			int(c.radio()), c.arde_en(c.global_position, 0.0), c.arde_en(c.global_position + Vector2(90, 0), 0.0),
			c.arde_en(c.global_position + Vector2(130, 0), 0.0), c.gordas.size()])
	print("  el efecto se ha ido: %s (esperado: true)" % johnny.get_parent().get_children().filter(func(n): return n is EfectoSuelo and n.tipo == "reventon").is_empty())
	# M65: Johnny dentro del charco se ve con las manchas de ácido encima, como los zombis
	if not charcos.is_empty():
		var sitio: Vector2 = johnny.global_position
		johnny.global_position = (charcos[0] as Node2D).global_position + Vector2(0, 30)
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(1.6).timeout
		Captura.foto("captura-reventon-johnny.png")
		print("  Johnny en el charco: veneno %s | manchas %.2f (esperado: true | 1.00)" % [johnny.estados.has("veneno"),
			johnny.sprite.material.get_shader_parameter("acido")])
		johnny.global_position = sitio
		johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(3.4).timeout
	print("  Johnny ya sin manchas: %.2f (esperado: 0.00)" % johnny.sprite.material.get_shader_parameter("acido"))
	Captura.foto("captura-reventon-seca.png")
	get_tree().quit()


# Con "--captura --muerto-pared": un gordo y un vecino mueren pegados a una pared de la sala de pruebas (el gordo a la
# izquierda, empujado hacia ella; el vecino a la derecha): nada de lo suyo (el cuerpo, el reventón, el charco, la
# sangre) tiene que pintarse encima de la pared (lo pidió el dueño el 20 nov). Fotos captura-muerto-pared-*.png
func probar_muerto_pared() -> void:
	await pulsar_y_esperar(KEY_F9)
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:
		await pulsar_y_esperar(KEY_MINUS)
	johnny.invencible = true
	johnny.modo = "quieto"
	var espacio: PhysicsDirectSpaceState2D = johnny.get_world_2d().direct_space_state
	var y: float = johnny.global_position.y
	var x0: float = johnny.global_position.x
	var izq: float = espacio.intersect_ray(PhysicsRayQueryParameters2D.create(Vector2(x0, y), Vector2(x0 - 3000, y), 1)).position.x
	var der: float = espacio.intersect_ray(PhysicsRayQueryParameters2D.create(Vector2(x0, y), Vector2(x0 + 3000, y), 1)).position.x
	print("Paredes en x %d y %d" % [izq, der])
	for caso in [["izquierda", "venenoso", Vector2(izq + 34, y), Vector2.LEFT], ["derecha", "normal", Vector2(der - 22, y), Vector2.RIGHT]]:
		zombis_de_prueba([])
		for c in get_tree().get_nodes_in_group("charcos"):
			c.queue_free()
		johnny.global_position = caso[2] - caso[3] * 200.0 + Vector2(0, 60)
		johnny.get_node("Camara").reset_smoothing()
		var z: Node2D = meter_zombi(caso[1], caso[2])
		await get_tree().physics_frame
		z.process_mode = Node.PROCESS_MODE_DISABLED   # (que no se mueva antes de tiempo)
		await get_tree().create_timer(0.3).timeout
		z.process_mode = Node.PROCESS_MODE_INHERIT
		z.recibir_golpe(99999, caso[3] * 300.0)
		await get_tree().create_timer(0.15).timeout
		Captura.foto("captura-muerto-pared-%s-1.png" % caso[0])
		await get_tree().create_timer(1.6).timeout
		Captura.foto("captura-muerto-pared-%s-2.png" % caso[0])
	get_tree().quit()


func probar_charcos() -> void:
	await pulsar_y_esperar(KEY_F9)
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	johnny.modo = "quieto"
	johnny.direccion = "n"
	var charcos := {}
	for i in 4:
		var tipo: String = ["veneno", "acido", "vomito", "fuego"][i]
		var charco: Node2D = load("res://escenas/armas/charco.tscn").instantiate()
		charco.tipo = tipo
		charco.position = johnny.position + Vector2(-100 + i * 140, -110)
		johnny.get_parent().add_child(charco)
		charcos[tipo] = charco
	var lejia: Node2D = load("res://escenas/armas/charco.tscn").instantiate()   # la lejía, en otra fila, más arriba
	lejia.tipo = "lejia"
	lejia.position = johnny.position + Vector2(-30, -250)
	johnny.get_parent().add_child(lejia)
	var agua: Node2D = load("res://escenas/armas/charco.tscn").instantiate()   # y el agua de un cubo, a su lado
	agua.tipo = "agua_cubo"
	agua.position = johnny.position + Vector2(130, -250)
	johnny.get_parent().add_child(agua)
	for k in 2:   # el aceite (a los 2 s arde) y el café, a los lados
		var otro: Node2D = load("res://escenas/armas/charco.tscn").instantiate()
		otro.tipo = ["aceite", "cafe"][k]
		otro.position = johnny.position + Vector2(-190 + k * 480, -250)
		johnny.get_parent().add_child(otro)
	await get_tree().create_timer(0.1).timeout
	Captura.foto("captura-charcos-caen.png")
	await get_tree().create_timer(0.8).timeout
	Captura.foto("captura-charcos.png")
	await get_tree().create_timer(0.35).timeout
	Captura.foto("captura-charcos-2.png")
	var centro: bool = charcos.veneno.arde_en(charcos.veneno.global_position, 0.0)
	var fuera: bool = charcos.veneno.arde_en(charcos.veneno.global_position + Vector2(200, 0), 0.0)
	await get_tree().create_timer(2.25).timeout
	Captura.foto("captura-charcos-secan.png")
	var borde: bool = charcos.veneno.arde_en(charcos.veneno.global_position + Vector2(56, 0), 0.0)
	Luz.evento = 0.85
	await get_tree().create_timer(0.5).timeout
	Captura.foto("captura-charcos-oscuro.png")
	Luz.evento = 0.0
	# lo que cuesta pintarlos (los cuadraditos de un píxel del dibujo son muchos): durante 1 s, con los que quedan
	Charco.medido_us = 0
	Charco.medido_veces = 0
	await get_tree().create_timer(1.0).timeout
	print("Pintar charcos: %d veces en 1 s, %.2f ms cada vez, %.1f ms por segundo (de 1000)" % [Charco.medido_veces,
		Charco.medido_us / 1000.0 / maxi(1, Charco.medido_veces), Charco.medido_us / 1000.0])
	await get_tree().create_timer(3.0).timeout
	Captura.foto("captura-charcos-mancha.png")
	# los mocos en el aire (proyectil.gd): miran hacia donde van, hacia arriba al salir y de cabeza al caer. Tres a la
	# vez, a la derecha, a la izquierda y hacia arriba; fotos al salir, en lo alto y al caer
	# (y dos garrafas de lejía, que van dando vueltas)
	for hacia in [Vector2(260, -40), Vector2(-260, -40), Vector2(30, -260), Vector2(160, -200), Vector2(-160, -200)]:
		var moco: Node2D = load("res://escenas/armas/proyectil.tscn").instantiate()
		moco.tipo = "lejia" if absf(hacia.x) == 160.0 else "veneno"
		moco.desde = johnny.global_position + Vector2(0, -60)
		moco.alto_salida = 30.0
		moco.hasta = moco.desde + hacia
		johnny.get_parent().add_child(moco)
	for i in 3:
		await get_tree().create_timer(0.22).timeout
		Captura.foto("captura-charcos-moco-%d.png" % (i + 1))
	print("Charcos: el veneno se pisa en el centro %s, lejos %s, en el borde al secarse %s · quedan %d (esperado: true, false, false y 0)" % [
		centro, fuera, borde, get_tree().get_nodes_in_group("charcos").size()])
	get_tree().quit()


# Con "--captura --fuego-acido": lo que hacen el fuego y el ácido, además de quitar vida un rato. En la sala de pruebas
# de armas:
#   1) El fuego se contagia (zombi.gd, contagiar): cuatro zombis en fila, pegados, y uno apartado, quietos y sin perder
#      vida (como la diana). Se prende el primero y el fuego pasa de uno a otro cada medio segundo, con la fuerza del
#      primero, hasta el último; el apartado no se prende. Como al apagarse se quedan chamuscados, cada uno arde una vez
#      y el fuego se acaba (no va y vuelve entre dos pegados sin fin). Foto con el fuego a mitad de la fila
#      (captura-fuego-acido-contagio.png).
#   2) El ácido les come la armadura (ArmasCreadas.con_acido): a un zombi, el mismo golpe y el mismo daño sin golpe le
#      quitan un 50 % más con la herida de ácido que sin ella, y al acabarse la herida, lo de siempre; igual con el ácido
#      de un charco de vómito, y al salir de él, lo de siempre. A un jefe (el cocinero, quieto), igual, con una foto de
#      su número (captura-fuego-acido-jefe.png).
# Cada línea dice lo esperado. Se cierra sola
func probar_fuego_acido() -> void:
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
	johnny.direccion = "n"
	johnny.get_node("Camara").reset_smoothing()

	# 1) el contagio: la fila, pegados (entre los bordes, 14: lo que se apartan solos en una horda apretada, y menos de lo
	# que hace falta para contagiarse), y el apartado
	var todos := []
	for i in 5:
		todos.append(meter_zombi("normal", johnny.position + Vector2(-150 + i * 60, -90)))
	await get_tree().process_frame
	var paso: float = todos[0].radio * 2.0 + 14.0
	for i in 5:
		var z: Node2D = todos[i]
		z.position = johnny.position + Vector2(-130 + (i * paso if i < 4 else 3 * paso + 150), -90)
		z.diana = true   # quietos en su sitio y sin perder vida
		z.casa = z.position
	await get_tree().process_frame
	var primera := [-1.0, -1.0, -1.0, -1.0, -1.0]   # cuándo se prende cada uno
	var veces := [0, 0, 0, 0, 0]                    # cuántas veces se prende
	var ardia := [false, false, false, false, false]
	todos[0].prender(2.0)
	var t := 0.0
	var foto := false
	while t < 6.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		for i in 5:
			var arde: bool = todos[i].arder_t > 0.0
			if arde and not ardia[i]:
				veces[i] += 1
				if primera[i] < 0.0:
					primera[i] = t
			ardia[i] = arde
		if not foto and t >= 1.25:
			foto = true
			Captura.foto("captura-fuego-acido-contagio.png")
	var cuando := []
	for s in primera:
		cuando.append("%.2f" % s)
	print("Fuego, contagio: se prenden a los %s s (esperado: 0, 0.5, 1, 1.5 más o menos y -1: el apartado, nunca) · veces %s (esperado: [1, 1, 1, 1, 0]) · el último arde con fuerza %.1f (esperado: 2.0) · a los 6 s arde alguno %s (esperado: false)" % [
		", ".join(cuando), veces, todos[3].arder_dano, todos.any(func(z): return z.arder_t > 0.0)])
	for z in todos:
		z.remove_from_group("zombis")
		z.queue_free()
	await get_tree().create_timer(0.3).timeout

	# 2) el ácido: lo que quitan un golpe de 10 y 10 sin golpe ("golpe/sin golpe"), según lo que lleve
	var zh: Node2D = meter_zombi("normal", johnny.position + Vector2(-90, -90))
	var c: Node2D = meter_zombi("normal", johnny.position + Vector2(90, -90))
	await get_tree().process_frame
	var ultimo := {}
	for zz in [zh, c]:
		zz.diana = true
		zz.casa = zz.position
		zz.herido.connect(func(n: int, _golpe: bool): ultimo[zz] = n)
	var quita := func(zz: Node2D) -> String:
		zz.recibir_golpe(10, Vector2.ZERO)
		var a: int = ultimo[zz]
		zz.herir(10.0)
		return "%d/%d" % [a, ultimo[zz]]
	var sin: String = quita.call(zh)
	ArmasCreadas.herir(zh, "acido", 4)
	var con: String = quita.call(zh)
	await get_tree().create_timer(3.4).timeout
	print("Ácido, herida: sin ácido %s · con la herida %s · al acabarse (herida %s) %s (esperado: 10/10, 15/15, false y 10/10)" % [
		sin, con, zh.has_node("herida_acido"), quita.call(zh)])
	var charco: Node2D = load("res://escenas/armas/charco.tscn").instantiate()
	charco.tipo = "vomito"
	charco.position = johnny.get_parent().to_local(c.global_position)
	johnny.get_parent().add_child(charco)
	await get_tree().create_timer(0.4).timeout
	var en_charco: String = quita.call(c)
	var pisa: bool = c.estados.has("acido")
	c.position += Vector2(110, 0)
	c.casa = c.position
	await get_tree().create_timer(0.3).timeout
	print("Ácido, charco de vómito: dentro (ácido %s) %s · fuera (ácido %s) %s (esperado: true, 15/15, false y 10/10)" % [
		pisa, en_charco, c.estados.has("acido"), quita.call(c)])
	charco.queue_free()
	for zz in [zh, c]:
		zz.remove_from_group("zombis")
		zz.queue_free()
	await get_tree().create_timer(0.3).timeout

	# a un jefe (el cocinero, quieto: la herida sigue, va aparte), lo que le quita un golpe de 20
	var jefe: Node2D = meter_zombi("cocinero", johnny.position + Vector2(0, -150))
	await get_tree().create_timer(0.2).timeout
	jefe.process_mode = Node.PROCESS_MODE_DISABLED
	jefe.invulnerable = false
	var v0: int = jefe.vida
	jefe.recibir_golpe(20, Vector2.ZERO)
	var jefe_sin: int = v0 - jefe.vida
	ArmasCreadas.herir(jefe, "acido", 4)
	jefe.get_node("herida_acido").process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().create_timer(0.6).timeout
	v0 = jefe.vida
	jefe.recibir_golpe(20, Vector2.ZERO)
	var jefe_con: int = v0 - jefe.vida
	await get_tree().create_timer(0.15).timeout
	Captura.foto("captura-fuego-acido-jefe.png")
	print("Ácido, jefe: un golpe de 20 le quita %d sin ácido y %d con él (esperado: 20 y 30)" % [jefe_sin, jefe_con])
	get_tree().quit()


# Con "--captura --pistola-electrica": el lanza rayos (Armas.DATOS.pistola_electrica; llamarada.gd, con su efecto "rayo": un
# rayo continuo como el chorro del lanza ácido, que aturde y salta de un zombi a otro). Como el lanza ácido, en la sala de
# mantenimiento, Johnny lo compra en la tienda de armas del ordenador (captura-pistola-electrica-tienda.png, con él
# marcado) y cuenta su hoja, sus números y su boca. Luego, en la sala de pruebas (F9), gastando baterías de verdad:
#   - el rayo: 1 s hacia la derecha con zombis a 120 y a 230 en la misma línea (los dos pierden vida y se quedan aturdidos,
#     sin empujón), otro cerca del primero pero fuera del rayo (la descarga salta a él: medio daño, aturdido), y otro a
#     430 (más allá de las 8 casillas: ni se entera). Johnny no pierde vida, no queda ningún charco y el rayo alumbra;
#     al soltar se apaga (captura-pistola-electrica-rayo.png, a medio rayo, con el arco hasta el zombi de al lado)
#   - al soltar, se despega de la boca y se va; y contra la pared se corta en ella (captura-pistola-electrica-pared.png)
#   - el depósito: casi vacío y con una batería en la mochila, al vaciarse se llena solo y la gasta; sin baterías,
#     «¡Sin batería!», saca la de cuerpo a cuerpo y la Q no deja volver (una gasolina no le vale); al coger una batería
#     del suelo vuelve a sacar el lanza rayos y lo llena
#   - el rayo en las 8 direcciones (captura-pistola-electrica-<dirección>.png) y con las 4 skins, con su hoja
#     (captura-pistola-electrica-<skin>.png), con el depósito sin fin
#   - las calidades: la Poco común, depósito de 10 s y la descarga salta a 1 + 1 zombis; la Épica lo es (estallido)
#   - al jefe de bomberos, al que el fuego no le hace nada, el rayo sí le quita vida
# Cada línea dice lo esperado. Deja el guardado como estaba y se cierra
func probar_pistola_electrica() -> void:
	var antes := Guardado.cargar()
	Guardado.cambiar(func(g2):
		g2.skins = ["portero", "gloton", "gymbro", "bombero"]
		g2.skin = "")
	johnny.vestir("")
	await comprar_en_tienda("pistola_electrica", "captura-pistola-electrica-tienda.png")

	# comprado: sus números, su boca y sin chispitas; las balas no le valen
	var id := "pistola_electrica"
	var w := Armas.datos(id)
	johnny.modo = "quieto"   # que no eche el rayo por su cuenta: aquí lo echa la prueba
	await get_tree().create_timer(0.3).timeout
	print("Lanza rayos en la mano: nombre «%s» · hoja «%s» · efecto %s · alcance %.0f (%.0f casillas) · depósito %.0f s · recarga %.1f s · daño %.0f/s · saltos %d · pies %s · boca este %s · icono «%s» · caja de munición para «%s» (esperado: Lanza rayos, conserje-48-lanza-rayos.tres, rayo, 256 (8 casillas), 8 s, 1.5 s, 25/s, 0, (48, 80), (26, -30), pistola_electrica, pistola: la de repuesto, al lanza rayos no le vale)" % [
		w.nombre, johnny.sprite.sprite_frames.resource_path.get_file(), w.efecto, w.alcance, w.alcance / Planta.CASILLA,
		w.deposito, w.recarga, w.dano, w.saltos, w.pies, w.boca.e, Objetos.icono(id), johnny.arma_de_caja()])

	# a la sala de pruebas (allí le ponen la pistola y el depósito sin fin: se le vuelve a dar este)
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	johnny.coger(id)
	johnny.municion_sin_fin = false
	while "bateria" in mochila:
		mochila.erase("bateria")
	mochila.append_array(["bateria", "bateria"])   # (para que la barra de abajo enseñe dos)
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no le tape en las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.direccion = "e"
	johnny.get_node("Camara").reset_smoothing()
	johnny.stats.critico = 0.0   # (sin críticos al azar: los números salen redondos)

	# el rayo: 1 s hacia la derecha con dos zombis en la misma línea, uno al lado del primero y otro lejos
	var z := []
	for d in [Vector2(120, 0), Vector2(230, 0), Vector2(120, 90), Vector2(430, 0)]:
		var zombi: Node2D = meter_zombi("lento", johnny.position + d)
		zombi.vida = 500
		z.append(zombi)
	await get_tree().process_frame
	var x0: float = z[0].position.x
	var vida_johnny: int = johnny.vida
	var charcos: int = get_tree().get_nodes_in_group("charcos").size()
	await echar_fuego(0.0, 1.0, "captura-pistola-electrica-rayo.png")
	var encendido: bool = johnny.llamarada.encendida
	var alumbra: bool = johnny.llamarada.luz.enabled
	var arcos: int = johnny.llamarada.arcos.size()
	print("Rayo 1 s hacia la derecha: a 120 pierde %d, aturdido %s, empujado %.0f · a 230 pierde %d, aturdido %s (esperado: unos 25, true, 0, unos 25, true)" % [
		500 - z[0].vida, z[0].aturdido > 0.0, z[0].position.x - x0, 500 - z[1].vida, z[1].aturdido > 0.0])
	print("El de al lado del primero (fuera del rayo): pierde %d, aturdido %s · arcos %d (esperado: unos 12, true, 1 o más)" % [
		500 - z[2].vida, z[2].aturdido > 0.0, arcos])
	print("Zombi a 430 (más allá de las 8 casillas): pierde %d, aturdido %s (esperado: 0 y false)" % [500 - z[3].vida, z[3].aturdido > 0.0])
	print("Johnny -%d (esperado: 0) · charcos nuevos %d (esperado: 0) · encendido mientras %s · alumbra %s (esperado: true, true)" % [
		vida_johnny - johnny.vida, get_tree().get_nodes_in_group("charcos").size() - charcos, encendido, alumbra])
	for zombi in z:
		zombi.remove_from_group("zombis")
		zombi.queue_free()

	# al soltar, se despega de la boca y se va; y contra la pared, se corta en ella
	await echar_fuego(0.0, 0.6)
	for i in 4:
		await get_tree().physics_frame
	print("Al soltar: despegado de la boca %.0f de %.0f (esperado: más de 0)" % [johnny.llamarada.cola, johnny.llamarada.largo])
	await get_tree().create_timer(0.5).timeout
	var puesto: Vector2 = johnny.global_position
	johnny.global_position = sala.diana.global_position + Vector2(380, 200)
	johnny.get_node("Camara").reset_smoothing()
	await echar_fuego(0.0, 0.5, "captura-pistola-electrica-pared.png")
	print("Contra la pared: el rayo llega a %.0f de %.0f (esperado: menos de 256)" % [johnny.llamarada.tope, johnny.llamarada.alcance])
	johnny.global_position = puesto
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.4).timeout

	# el depósito: casi vacío y con una batería, se llena solo al vaciarse y la gasta
	while "bateria" in mochila:
		mochila.erase("bateria")
	mochila.append("bateria")
	johnny.deposito = 0.1
	await echar_fuego(PI, 0.3)
	var recarga: bool = johnny.recargando > 0.0
	await get_tree().create_timer(w.recarga + 0.2).timeout
	print("Depósito vacío con una batería: recarga sola %s · depósito %.1f s · baterías que quedan %d · el texto «%s» (esperado: true, 8.0, 0, Lanza rayos   8 s · batería x0)" % [
		recarga, johnny.deposito, mochila.count("bateria"), texto_del_arma()])
	# sin baterías (con una gasolina en la mochila, que no le vale): se apaga, avisa y saca la de cuerpo a cuerpo, y la Q
	# no deja volver
	mochila.append("gasolina")
	johnny.deposito = 0.1
	await echar_fuego(PI, 0.3)
	var aviso: Array = johnny.get_parent().get_children().filter(
		func(n): return n is Label and n.text.begins_with("¡Sin")).map(func(n): return n.text)
	Captura.foto("captura-pistola-electrica-sin-bateria.png")
	var mano: String = johnny.mano
	johnny.cambiar_mano()
	print("Sin baterías (con una gasolina): aviso %s · en la mano «%s» · después de la Q, «%s» · rayo encendido %s · gasolinas %d (esperado: [\"¡Sin batería!\"], cuerpo, cuerpo, false, 1)" % [
		aviso, mano, johnny.mano, johnny.llamarada.encendida, mochila.count("gasolina")])
	mochila.erase("gasolina")
	# coge una batería del suelo (la foto, antes de que vuele hacia él): vuelve a sacar el lanza rayos y lo llena
	soltar_objeto("bateria", johnny.position + Vector2(60, 0))
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-pistola-electrica-bateria.png")
	await get_tree().create_timer(2.2).timeout
	print("Coge una batería del suelo: en la mano «%s» · depósito %.1f s · baterías %d · icono «%s» (esperado: fuego, 8.0, 0, obj-bateria)" % [
		johnny.mano, johnny.deposito, mochila.count("bateria"), Objetos.icono("bateria")])

	# el rayo en las 8 direcciones, en la postura de apuntar (con el depósito sin fin: aquí ya no se cuenta)
	johnny.municion_sin_fin = true
	var posturas := []
	for d in johnny.DIRS:
		johnny.deposito = w.deposito
		johnny.direccion = d
		await get_tree().physics_frame
		await echar_fuego(johnny.DIRS.find(d) * PI / 4, 0.4, "captura-pistola-electrica-%s.png" % d)
		posturas.append(johnny.sprite.animation)
		await get_tree().create_timer(0.4).timeout
	print("Postura echando el rayo en cada dirección: %s (esperado: quieto_<dirección> en las 8)" % ", ".join(posturas))

	# con cada skin: su hoja del lanza rayos
	for skin in ["portero", "gloton", "gymbro", "bombero"]:
		Skins.poner(skin)
		johnny.vestir(skin)
		johnny.direccion = "e"
		johnny.deposito = w.deposito
		await echar_fuego(0.0, 0.3, "captura-pistola-electrica-%s.png" % skin)
		print("Con %s: hoja «%s» (esperado: conserje-48-lanza-rayos-%s.tres)" % [skin, johnny.sprite.sprite_frames.resource_path.get_file(), skin])
		await get_tree().create_timer(0.2).timeout
	Skins.poner("")
	johnny.vestir("")

	# las calidades: más depósito y la descarga salta a más zombis; la Épica lo es (el zombi que mata revienta)
	for calidad in [1, 3]:
		var wc := Armas.con_calidad(id, calidad)
		print("Calidad %d: depósito %.1f s · saltos %d · «%s» (esperado: %s)" % [calidad, wc.deposito, wc.saltos, Armas.que_da(id, calidad),
			"10 s y 1" if calidad == 1 else "14 s y 3"])
	llevar_arma(id, 3)
	johnny.llamarada.mantener(johnny.global_position, 0.0, johnny.arma())
	print("El rayo del lanza rayos Épico: Épica %s · saltos %d (esperado: true, 3)" % [johnny.llamarada.epica, johnny.llamarada.saltos])
	llevar_arma(id, 0)
	johnny.municion_sin_fin = true
	johnny.deposito = w.deposito

	# al jefe de bomberos el fuego no le hace nada; el rayo, sí (quieto: que no ataque)
	var jefe: Node2D = meter_zombi("bombero", johnny.position + Vector2(150, 0))
	await get_tree().process_frame
	jefe.process_mode = Node.PROCESS_MODE_DISABLED
	var vida_jefe: int = jefe.vida
	await echar_fuego(0.0, 1.0)
	print("Jefe de bomberos (inmune al fuego %s): pierde %d con 1 s de rayo (esperado: true, más de 15)" % [
		jefe.get("inmune_fuego"), vida_jefe - jefe.vida])
	jefe.remove_from_group("zombis")
	jefe.queue_free()

	Guardado.cambiar(func(g2):
		g2.dolares = antes.dolares
		g2.skins = antes.skins
		g2.skin = antes.skin)
	get_tree().quit()


# Para probar_pistola_electrica: quita los zombis y los charcos que haya, cura a Johnny y saca zombis lentos de 500 de
# vida en esos sitios (respecto a Johnny)
func zombis_de_prueba(donde: Array) -> Array:
	for o in get_tree().get_nodes_in_group("zombis") + get_tree().get_nodes_in_group("charcos"):
		o.remove_from_group("zombis")
		o.queue_free()
	johnny.vida = johnny.stats.vida_max
	var lista := []
	for d in donde:
		var zombi := meter_zombi("lento", johnny.position + d)
		zombi.vida = 500
		lista.append(zombi)
	return lista


# Con "--captura --epicas": el truco de la Épica de cada familia (Armas.TRUCO; parte 6 de la tienda y las piezas), en la
# sala de pruebas, con zombis lentos de 500 de vida. Cada línea dice lo esperado. Cuenta: lo que dice la ficha
# de cada Épica; el golpe de gracia (el bate Épico: el 4.º golpe que da hace el doble; captura-epica-gracia.png); las
# balas que atraviesan (la pistola Épica da a los dos zombis en fila, la Normal solo al primero;
# captura-epica-balas.png, con la estela morada); el estallido (el zombi que mata un golpe Épico de fuego, ácido o
# chispa pasa su efecto a uno de al lado y no a uno lejos; sin ser Épico, a nadie; captura-epica-estallido.png) y el
# racimo (lanzados a 180 por encima de Johnny, la granada Épica suelta 2 granaditas y el molotov Épico 2 charcos más
# pequeños; captura-epica-racimo.png y
# captura-epica-molotov.png). Se cierra
func probar_epicas() -> void:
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
	johnny.direccion = "n"
	johnny.get_node("Camara").reset_smoothing()
	johnny.stats.critico = 0.0   # (sin críticos al azar: solo los del truco)
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	print("Fichas de la Épica: «%s» · «%s» · «%s» · «%s»" % [Armas.que_da("bate", 3), Armas.que_da("pistola", 3),
		Armas.que_da("pistola_electrica", 3), Armas.que_da("molotov", 3)])
	print("Precios: un arma %s, un arrojable %s (esperado: [0, 3, 6, 10], [0, 1, 2, 4])" % [
		range(4).map(func(c): return Armas.coste("bate", c)), range(4).map(func(c): return Armas.coste("granada", c))])

	# 1) el golpe de gracia: 4 golpes con el bate Épico al mismo zombi
	llevar_arma("bate", 3)
	johnny.gracia = 0
	var z: Array = zombis_de_prueba([Vector2(0, -50)])
	var quita := []
	for i in 4:
		z[0].position = johnny.position + Vector2(0, -50)
		await get_tree().create_timer(0.25).timeout
		var antes: int = z[0].vida
		johnny.golpear(-PI / 2)
		quita.append(antes - z[0].vida)
		if i == 3:
			await get_tree().create_timer(0.1).timeout
			Captura.foto("captura-epica-gracia.png")
	print("Golpe de gracia: quita %s (esperado: tres iguales y el 4.º el doble: %d, %d, %d, %d)" % [quita,
		roundi(johnny.arma().dano), roundi(johnny.arma().dano), roundi(johnny.arma().dano), roundi(johnny.arma().dano) * 2])

	# 2) las balas que atraviesan: dos zombis quietos en fila, el segundo justo detrás del primero según va la bala (que
	# sale de la boca, a un lado de Johnny); la pistola Épica y luego la Normal. Lo que les quita, por su señal "herido"
	var vidas := []
	for calidad in [3, 0]:
		llevar_arma("pistola", calidad)
		z = zombis_de_prueba([Vector2(0, -110), Vector2(0, -110)])
		var salida: Vector2 = johnny.tiro(-PI / 2, johnny.arma(), johnny.direccion)[0]
		z[1].position = z[0].position + (z[0].position - salida).normalized() * 80.0
		var quitado := [0, 0]
		for i in 2:
			z[i].diana = true   # (quietos en su sitio)
			z[i].casa = z[i].position
			z[i].herido.connect(func(cantidad, _golpe): quitado[i] += cantidad)
		await get_tree().create_timer(0.1).timeout
		johnny.disparar(-PI / 2)
		if calidad == 3:
			await get_tree().create_timer(0.09).timeout
			Captura.foto("captura-epica-balas.png")
		await get_tree().create_timer(0.5).timeout
		vidas.append(quitado)
	print("Balas: la Épica quita %s, la Normal %s (esperado: a los dos · solo al primero, el segundo 0)" % [vidas[0], vidas[1]])

	# 3) el estallido: el de en medio muere de un golpe Épico; el de al lado lo pilla, el lejano no
	for tipo in ["llama", "acido", "chispa", "sin"]:
		z = zombis_de_prueba([Vector2(0, -120), Vector2(55, -120), Vector2(-260, -120)])
		z[0].vida = 1
		await get_tree().create_timer(0.1).timeout
		ArmasCreadas.golpe(z[0], Vector2(0, -1), 10.0, 0.5, "llama" if tipo == "sin" else tipo, 1.0, 0, tipo != "sin")
		var pilla := func(o: Node2D) -> bool:
			return o.arder_t > 0.0 or o.has_node("herida_acido") or o.aturdido > 0.0
		print("Estallido de %s: muere %s · el de al lado %s · el lejano %s (esperado: true · %s · false)" % [
			tipo, z[0].estado == "muerto", pilla.call(z[1]), pilla.call(z[2]), tipo != "sin"])
		if tipo == "llama":
			await get_tree().create_timer(0.12).timeout
			Captura.foto("captura-epica-estallido.png")
	llevar_arma("lanzallamas", 3)
	johnny.llamarada.mantener(johnny.global_position, -PI / 2, johnny.arma())
	print("La llamarada del lanzallamas Épico: Épica %s (esperado: true)" % johnny.llamarada.epica)

	# 4) el racimo: la granada Épica y el molotov Épico, lanzados a 180 por encima de Johnny
	zombis_de_prueba([])
	var cuantas := func(hijas: bool) -> int:
		return johnny.get_parent().get_children().filter(func(n):
			return n.get_script() == Lanzables.BOMBA and n.hija == hijas).size()
	lanzables.meter("granada:3", 2)
	lanzables.tipo = "granada:3"
	lanzables.lanzar(johnny.position + Vector2(0, -180))
	await get_tree().create_timer(Lanzables.GRANADA.mecha + 0.15).timeout
	print("Racimo de la granada: granaditas %d, la grande %d (esperado: %d, 0)" % [cuantas.call(true), cuantas.call(false),
		Armas.TRUCO.racimo])
	await get_tree().create_timer(0.75).timeout
	Captura.foto("captura-epica-racimo.png")
	await get_tree().create_timer(0.4).timeout
	print("Las granaditas, ya: %d (esperado: 0)" % cuantas.call(true))
	for c in get_tree().get_nodes_in_group("charcos"):
		c.queue_free()
	await get_tree().process_frame
	# (las granadas Épicas que quedan, fuera de la mano: con las tres manos llenas, los molotovs irían al repuesto y no
	# se lanzarían)
	if "granada:3" in lanzables.mano:
		lanzables.quitar("l%d" % lanzables.mano.find("granada:3"))
	lanzables.meter("molotov:3", 2)
	lanzables.tipo = "molotov:3"
	lanzables.lanzar(johnny.position + Vector2(0, -180))
	await get_tree().create_timer(1.4).timeout
	var charcos: Array = get_tree().get_nodes_in_group("charcos").map(func(c): return snappedf(c.escala, 0.01))
	print("Racimo del molotov: charcos de tamaño %s (esperado: uno de %.2f y %d de %.2f)" % [charcos,
		Armas.CALIDADES[3].radio, Armas.TRUCO.racimo, Armas.CALIDADES[3].radio * Armas.TRUCO.racimo_tamano])
	Captura.foto("captura-epica-molotov.png")
	get_tree().quit()


# Con "--captura --aura": lo que se ve de la calidad del arma que Johnny lleva en la mano (Armas.AURA; aura_arma.gd, tajo.gd y
# la trazadora de bala.gd), en la sala de pruebas y mirando a la derecha. Con el bate y la pistola de cada calidad: una foto
# recortada de Johnny quieto con luz y otra a oscuras (captura-aura-<arma>-<calidad>-luz.png y -oscuro.png) y, con luz, la
# del golpe del bate o del disparo de la pistola en pleno vuelo (-golpe.png). Cada línea dice lo esperado. Se cierra
func probar_aura() -> void:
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
	johnny.get_node("Camara").reset_smoothing()
	johnny.stats.critico = 0.0
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	var aura: AuraArma = johnny.get_node("Aura")
	for oscuro in [false, true]:
		Luz.evento = 0.85 if oscuro else 0.0
		for id in ["bate", "pistola"]:
			for calidad in 4:
				llevar_arma(id, calidad, true, false)
				johnny.direccion = "e"
				johnny.balas = johnny.arma().cargador if id == "pistola" else 0
				await get_tree().create_timer(1.0 if oscuro and calidad == 0 else 0.7).timeout
				var nombre := "captura-aura-%s-%d" % [id, calidad]
				print("%s (%s), %s: aura de calidad %d · luz %s de color %s, radio %.0f (esperado: %d · %s · %s, %s)" % [
					id, Armas.calidad_nombre(calidad), "a oscuras" if oscuro else "con luz", aura.calidad,
					aura.luz != null and aura.luz.visible, aura.luz.color.to_html(false) if aura.luz else "-",
					aura.luz.radio if aura.luz else 0.0, calidad, calidad > 0, Armas.color(calidad).to_html(false) if calidad > 0 else "-",
					Armas.AURA[calidad].get("luz", 0.0)])
				recorte(nombre + ("-oscuro.png" if oscuro else "-luz.png"))
				if oscuro:
					continue
				if id == "bate":
					johnny.golpear(0.0)
				else:
					johnny.disparar(0.0)
				await get_tree().create_timer(0.07).timeout
				recorte(nombre + "-golpe.png")
				await get_tree().create_timer(0.3).timeout
	Luz.evento = 0.0
	get_tree().quit()


# Con "--captura --disuelto": los zombis que mueren con ácido encima se deshacen (disuelto.gd). En la sala de pruebas,
# a media luz, un zombi normal y uno de tentáculos (el que no tiene animación de caer) con el ácido del lanza ácido, y
# uno que además arde (gana el fuego: se vuelve carbón). Fotos al caer (captura-disuelto-1.png), cubierto de ácido (2),
# a medio deshacerse (3), sin cuerpo (4) y con el charco seco (5)
func probar_disuelto() -> void:
	await pulsar_y_esperar(KEY_F9)
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	johnny.modo = "quieto"
	johnny.direccion = "n"
	johnny.get_node("Camara").reset_smoothing()
	Luz.evento = 0.4
	var z := []
	for tipo in ["normal", "tentaculos", "normal"]:
		z.append(meter_zombi(tipo, johnny.position + Vector2(-130 + z.size() * 130, -110)))
	await get_tree().process_frame
	for zombi in z:
		zombi.aturdido = 30.0
		zombi.vida = 6
		ArmasCreadas.herir(zombi, "acido", 4)
	z[2].prender(4.0)
	# a esperar a que el ácido los mate a los tres
	var reloj := 0.0
	while reloj < 8.0 and z.any(func(x): return x.estado != "muerto"):
		await get_tree().process_frame
		reloj += get_process_delta_time()
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-disuelto-1.png")
	var d: Node = null
	for n in z[0].get_children():
		if n is Disuelto:
			d = n
	var tentaculos: bool = z[1].get_children().any(func(n): return n is Disuelto)
	var quemado: bool = z[2].get_children().any(func(n): return n is Quemado and not n is Disuelto)
	print("Disuelto: muertos %s · el normal se deshace %s · el de tentáculos se deshace %s · el que arde se quema %s · luz verde al caer %s (esperado: true, true, true, true y true)" % [
		z.all(func(x): return x.estado == "muerto"), d != null, tentaculos, quemado, z[0].has_node("LuzAcido")])
	if d == null:
		Luz.evento = 0.0
		get_tree().quit()
		return
	var m: ShaderMaterial = z[0].sprite.material
	var esperar := func(hasta: float) -> void:
		while d.t - d.caida < hasta:
			await get_tree().process_frame
	await esperar.call(0.9)
	Captura.foto("captura-disuelto-2.png")
	print("Disuelto: cubierto · comido %.2f deshecho %.2f (esperado: casi 1 y 0)" % [m.get_shader_parameter("comido"), m.get_shader_parameter("deshecho")])
	await esperar.call(2.1)
	Captura.foto("captura-disuelto-3.png")
	print("Disuelto: a medias · deshecho %.2f (esperado: cerca de 0.5) · brilla %s (esperado: true)" % [
		m.get_shader_parameter("deshecho"), z[0].sprite.has_node("Brillo") and z[0].sprite.get_node("Brillo").visible])
	await esperar.call(3.5)
	Captura.foto("captura-disuelto-4.png")
	print("Disuelto: al acabar · cuerpo visible %s · luz verde %s (esperado: false y false)" % [
		z[0].sprite.visible, z[0].has_node("LuzAcido") and not z[0].get_node("LuzAcido").is_queued_for_deletion()])
	await esperar.call(Disuelto.DESHECHO + Disuelto.SECA - 0.1)
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-disuelto-5.png")
	print("Disuelto: seco · sigue trabajando %s (esperado: false)" % d.is_processing())
	Luz.evento = 0.0
	get_tree().quit()


# Con "--captura --tajos": el haz de color del golpe de las armas cuerpo a cuerpo mejoradas (tajo.gd), que sigue el gesto
# del dibujo de cada una. En la sala de pruebas, con cada arma en Épica, un golpe hacia cada una de las 8
# direcciones, con la foto recortada de Johnny a medio haz (captura-tajo-<arma>-<dirección>.png). Se cierra
func probar_tajos() -> void:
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
	johnny.get_node("Camara").reset_smoothing()
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	var direcciones := {"e": 0.0, "se": PI / 4, "s": PI / 2, "so": 3 * PI / 4, "o": PI, "no": -3 * PI / 4, "n": -PI / 2, "ne": -PI / 4}
	for id in ["fregona", "bate", "cuchillo", "motosierra", "katana"]:
		llevar_arma(id, Armas.EPICA, true, false)
		await get_tree().create_timer(0.5).timeout
		for dir in direcciones:
			johnny.direccion = dir
			johnny.atacar(direcciones[dir])
			while johnny.golpe_pendiente:
				await get_tree().process_frame
			await get_tree().create_timer(0.05).timeout
			var tajos := johnny.get_children().filter(func(n): return n is Tajo)
			print("%s hacia %s: gesto %s, %d haz (esperado: %s, 1)" % [id, dir, tajos[0].gesto if tajos else "-",
				tajos.size(), johnny.arma().gesto])
			recorte("captura-tajo-%s-%s.png" % [id, dir])
			await get_tree().create_timer(0.8).timeout
	get_tree().quit()


# Con "--captura --fogonazos": el fogonazo de pixelfx (fogonazo.gd) en la sala de pruebas, a media luz. Con la pistola,
# la MP5 y la escopeta, un disparo hacia cada una de las 8 direcciones con la foto de la llama recortada alrededor de
# Johnny (captura-fogonazo-<arma>-<dirección>.png); hacia la derecha, también el humo (-humo-1 y -humo-2). Luego una
# ráfaga de la MP5 (captura-fogonazo-mp5-rafaga.png). Lo que comprueba, en la terminal. Se cierra
func probar_fogonazos() -> void:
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
	johnny.get_node("Camara").reset_smoothing()
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	Luz.evento = 0.5
	var fogonazos := func() -> Array:
		return johnny.get_parent().get_children().filter(func(n): return n is Fogonazo and not n.de_calentar)
	var direcciones := {"e": 0.0, "se": PI / 4, "s": PI / 2, "so": 3 * PI / 4, "o": PI, "no": -3 * PI / 4, "n": -PI / 2, "ne": -PI / 4}
	for id in ["pistola", "mp5", "escopeta"]:
		llevar_arma(id, 0, true, false)
		await get_tree().create_timer(0.7).timeout
		print("%s: preparado %s (esperado: true)" % [id, Fogonazo.calentados.has(id)])
		for dir in direcciones:
			johnny.direccion = dir
			johnny.balas = johnny.arma().cargador
			johnny.disparar(direcciones[dir])
			await get_tree().process_frame
			await get_tree().process_frame
			recorte("captura-fogonazo-%s-%s.png" % [id, dir])
			if dir == "e":
				var hay: Array = fogonazos.call()
				print("  %s hacia la derecha: %d fogonazos (esperado: 2, la llama y el humo) | la llama del revés: %s (esperado: false)" % [
					id, hay.size(), hay.any(func(f): return f.tipo.ends_with("-llama") and f.scale.x < 0.0)])
				await get_tree().create_timer(0.3).timeout
				recorte("captura-fogonazo-%s-humo-1.png" % id)
				await get_tree().create_timer(0.6).timeout
				recorte("captura-fogonazo-%s-humo-2.png" % id)
			if dir == "o":
				print("  %s hacia la izquierda: la llama del revés %s (esperado: true)" % [
					id, fogonazos.call().any(func(f): return f.tipo.ends_with("-llama") and f.scale.x < 0.0)])
			await get_tree().create_timer(0.35).timeout
		await get_tree().create_timer(3.0).timeout
		print("  %s: quedan fogonazos sueltos %d (esperado: 0)" % [id, fogonazos.call().size()])
	# una ráfaga de la MP5 hacia la derecha: las llamas se turnan
	llevar_arma("mp5", 0, true, false)
	johnny.direccion = "e"
	johnny.balas = johnny.arma().cargador
	await get_tree().create_timer(0.5).timeout
	var formas := {}
	for i in 6:
		johnny.disparar(0.0)
		for f in fogonazos.call():
			if f.tipo == "mp5-llama":
				formas[floori(f.variante / 9.0)] = true
		await get_tree().create_timer(0.125).timeout
	recorte("captura-fogonazo-mp5-rafaga.png")
	print("  ráfaga de la MP5: formas de llama distintas %d (esperado: 3)" % formas.size())
	Luz.evento = 0.0
	get_tree().quit()


# Con "--captura --reventon-sangre": los zombis que mueren de un golpe fuerte revientan en sangre (M49; efecto_suelo.gd), en la
# sala de pruebas a media luz y sin Johnny en medio. Mueren a la vez: un normal, un venenoso y uno de tentáculos de un crítico
# (sangre roja, verde y morada) y otro normal de un golpe flojo, justo con su vida (ese no revienta). Fotos a los 0,1, 0,3 y
# 0,6 s (captura-reventon-sangre-<segundos>.png). Lo que comprueba, en la terminal. Se cierra
func probar_reventon_sangre() -> void:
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
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.get_node("Camara").reset_smoothing()
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	Luz.evento = 0.5
	var z := []
	for i in 4:
		z.append(meter_zombi(["normal", "venenoso", "tentaculos", "normal"][i], johnny.position + Vector2(-120 + i * 80, -10)))
	await get_tree().create_timer(0.4).timeout
	johnny.visible = false
	var efectos := func() -> Array:
		return johnny.get_parent().get_children().filter(func(n): return n is EfectoSuelo and n.tipo.begins_with("sangre") and not n.de_calentar)
	print("Reventón de sangre: precalentados rojo %s, verde %s, morado %s (esperado: true)" % [EfectoSuelo.calentados.has("sangre"),
		EfectoSuelo.calentados.has("sangre-verde"), EfectoSuelo.calentados.has("sangre-morada")])
	for i in 3:
		Zombi.critico = true
		z[i].recibir_golpe(999, Vector2.UP * 170.0)
		Zombi.critico = false
	z[3].recibir_golpe(z[3].vida, Vector2.UP * 170.0)
	await get_tree().process_frame
	await get_tree().process_frame
	var tipos: Array = efectos.call().map(func(e): return e.tipo)
	tipos.sort()
	print("  revientan %s (esperado: [\"sangre\", \"sangre-morada\", \"sangre-verde\"]: el del golpe flojo, no) | fuerte: %s (esperado: [true, true, true, false])" % [
		tipos, z.map(func(zz): return zz.muerte_fuerte)])
	var antes := 0.0
	for segundos in [0.1, 0.3, 0.6]:
		await get_tree().create_timer(segundos - antes).timeout
		antes = segundos
		Captura.foto("captura-reventon-sangre-%s.png" % str(segundos).replace(".", ","))
	await get_tree().create_timer(1.0).timeout
	print("  al acabar, efectos %d (esperado: 0)" % efectos.call().size())
	Luz.evento = 0.0
	get_tree().quit()


# Con "--captura --recoger-curar": en la sala de pruebas, a media luz, unos billetes caen junto a Johnny y los recoge (en
# cada uno, el destello de pixelfx: EfectoSuelo "recoger", M53); luego la médica le cura (aliado.curar: "curacion", que
# va de hijo de Johnny, M56). Fotos (captura-recoger.png y captura-curar.png). Lo que comprueba, en la terminal. Se cierra
func probar_recoger_curar() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	johnny.modo = "quieto"
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.get_node("Camara").reset_smoothing()
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	Luz.evento = 0.5
	for a in supervivientes.equipo:
		a.queue_free()
	supervivientes.equipo.clear()
	var destellos := 0
	var visto := {}
	soltar_billetes(6, johnny.global_position + Vector2(50, 10))
	var foto := false
	for i in 120:
		for e in johnny.get_parent().get_children():
			if e is EfectoSuelo and e.tipo == "recoger" and not e.de_calentar and not visto.has(e):
				visto[e] = true
				destellos += 1
			if not foto and e is EfectoSuelo and e.tipo == "recoger" and e.t > 0.08:
				foto = true
				Captura.foto("captura-recoger.png")
		await get_tree().process_frame
	print("Recoger: destellos %d (esperado: 6, uno por billete) · precalentado %s (esperado: true)" % [destellos, EfectoSuelo.calentados.has("recoger")])
	var datos: Dictionary = Supervivientes.DATOS.medico.duplicate()
	datos.erase("rescate")
	var medica: Aliado = supervivientes.crear(datos, "equipo")
	medica.idx = 0
	supervivientes.equipo.append(medica)
	johnny.get_parent().add_child(medica)
	medica.global_position = johnny.global_position + Vector2(-50, 40)
	await get_tree().create_timer(0.8).timeout
	johnny.vida = 40
	medica.curar(5)
	await get_tree().process_frame
	await get_tree().process_frame
	var cura: Array = johnny.get_children().filter(func(n): return n is EfectoSuelo and n.tipo == "curacion")
	print("Curar: vida %d (esperado: 45) · curaciones en Johnny %d (esperado: 1) · precalentada %s (esperado: true)" % [johnny.vida, cura.size(), EfectoSuelo.calentados.has("curacion")])
	await get_tree().create_timer(0.25).timeout
	Captura.foto("captura-curar.png")
	johnny.vida = johnny.vida_tope()   # (que la médica no vuelva a curarle)
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-curar-2.png")   # (M66: las cruces subiendo y la columna apagándose)
	await get_tree().create_timer(0.7).timeout
	print("  al acabar, curaciones %d (esperado: 0)" % johnny.get_children().filter(func(n): return n is EfectoSuelo).size())
	Luz.evento = 0.0
	get_tree().quit()

# Con "--captura --desfibrilador": en la sala de pruebas, a media luz, Johnny tiene el talento Desfibrilador y cae: vuelve
# con toda la vida y le salen las dos descargas y el latido (EfectoSuelo "desfibrilador", de hijo de Johnny, M55). Fotos de
# una descarga y del latido (captura-desfibrilador-descarga.png y captura-desfibrilador-latido.png). Lo que comprueba, en
# la terminal. Se cierra
func probar_desfibrilador() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	johnny.modo = "quieto"
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.get_node("Camara").reset_smoothing()
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	Luz.evento = 0.5
	for a in supervivientes.equipo:
		a.queue_free()
	supervivientes.equipo.clear()
	johnny.stats.resucitar = true
	johnny.resucitado = false
	johnny.preparar_fogonazo()
	await get_tree().create_timer(0.3).timeout
	johnny.invulnerable = 0.0
	johnny.recibir_dano(johnny.vida + 10)
	await get_tree().process_frame
	var efectos: Array = johnny.get_children().filter(func(n): return n is EfectoSuelo and n.tipo == "desfibrilador")
	print("Desfibrilador: vivo %s (esperado: true) · vida %d de %d · efectos en Johnny %d (esperado: 1) · precalentado %s (esperado: true)" % [
		johnny.vivo, johnny.vida, johnny.stats.vida_max, efectos.size(), EfectoSuelo.calentados.has("desfibrilador")])
	await get_tree().create_timer(0.05).timeout
	Captura.foto("captura-desfibrilador-descarga.png")
	await get_tree().create_timer(0.8).timeout
	Captura.foto("captura-desfibrilador-latido.png")
	await get_tree().create_timer(0.8).timeout
	print("  al acabar, efectos %d (esperado: 0)" % johnny.get_children().filter(func(n): return n is EfectoSuelo).size())
	Luz.evento = 0.0
	get_tree().quit()


# Con "--captura --tentacular": en la sala de pruebas, a media luz, Johnny con la mutación Tentacular y cinco zombis
# alrededor: los empuja y le salen los tentáculos (EfectoSuelo "tentaculos", de hijo de Johnny, M29). Foto con los
# tentáculos fuera (captura-tentaculos.png). Lo que comprueba, en la terminal. Se cierra
func probar_tentacular() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	johnny.modo = "quieto"
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.get_node("Camara").reset_smoothing()
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	Luz.evento = 0.5
	for a in supervivientes.equipo:
		a.queue_free()
	supervivientes.equipo.clear()
	johnny.vida = 99999   # (que los zombis no lo tiren)
	for i in 5:
		var z: Node2D = meter_zombi("normal", johnny.position + Vector2.from_angle(i * TAU / 5.0 + 0.3) * 60.0)
		z.vida = 9999
	await get_tree().create_timer(0.3).timeout
	mutaciones.tengo.append("tentacular")
	mutaciones.espera["tentacular"] = 0.05
	var efectos: Array = []
	for i in 60:
		await get_tree().process_frame
		efectos = johnny.get_children().filter(func(n): return n is EfectoSuelo and n.tipo == "tentaculos" and not n.de_calentar)
		if not efectos.is_empty():
			break
	print("Tentáculos: efectos en Johnny %d (esperado: 1) · escala %.2f (esperado: 1.00) · precalentado %s (esperado: true)" % [
		efectos.size(), efectos[0].escala if efectos else 0.0, EfectoSuelo.calentados.has("tentaculos")])
	await get_tree().create_timer(0.18).timeout
	Captura.foto("captura-tentaculos.png")
	await get_tree().create_timer(0.8).timeout
	print("  al acabar, efectos %d (esperado: 0)" % johnny.get_children().filter(func(n): return n is EfectoSuelo and n.tipo == "tentaculos").size())
	Luz.evento = 0.0
	get_tree().quit()


# Con "--captura --llamada": la atraedora llamando (M52) en la sala de pruebas, a media luz y sin Johnny en medio: cae
# entre zombis y en cada pitido suelta su onda amarilla (EfectoSuelo "llamada", hija de la granada). Fotos de una onda a
# mitad (captura-llamada-<n>.png, al principio y casi al final, cuando pita más deprisa). Lo que comprueba, en la terminal.
# Se cierra
func probar_llamada() -> void:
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
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.get_node("Camara").reset_smoothing()
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	Luz.evento = 0.5
	var centro: Vector2 = johnny.position + Vector2(0, -20)
	for i in 3:
		var uno: Node2D = meter_zombi("normal", centro + Vector2.from_angle(TAU * i / 3.0 + 0.5) * Vector2(260, 150))
		uno.vida = 9999
	await get_tree().create_timer(0.3).timeout
	johnny.visible = false
	var g: Node2D = Lanzables.BOMBA.new()
	g.tipo = "atraedora"
	g.desde = centro
	g.hasta = centro
	g.radio = Lanzables.DATOS.atraedora.radio
	g.dano_zombis = 0
	johnny.get_parent().add_child(g)
	var ondas := func() -> Array:
		return g.get_children().filter(func(n): return n is EfectoSuelo and n.tipo == "llamada") if is_instance_valid(g) else []
	var vistas := 0
	var fotos := 0
	var ultima: Node = null
	while is_instance_valid(g):
		for o in ondas.call():
			if o != ultima:
				ultima = o
				vistas += 1
			if fotos < 2 and o.t > 0.15 and o.t < 0.25 and (fotos == 0 or g.mecha < 0.8):
				fotos += 1
				Captura.foto("captura-llamada-%d.png" % fotos)
		await get_tree().process_frame
	print("Llamada: ondas %d (esperado: una por pitido, unas 10 o más) · fotos %d (esperado: 2) · precalentada %s (esperado: true)" % [
		vistas, fotos, EfectoSuelo.calentados.has("llamada")])
	Luz.evento = 0.0
	get_tree().quit()


# Con "--captura --impactos": los golpes de los jefes (M58) en la sala de pruebas, a media luz y sin Johnny en medio: el
# pisotón del salto del Gymbro (EfectoSuelo "pisoton", a su escala) y, a la derecha, el golpe de una carga contra la pared
# ("golpe-pared"). Fotos a los 0,1, 0,3 y 0,6 s (captura-golpes-<segundos>.png). Lo que comprueba, en la terminal. Se cierra
func probar_impactos() -> void:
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
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.get_node("Camara").reset_smoothing()
	sala.diana.visible = false
	Luz.evento = 0.5
	await get_tree().create_timer(0.4).timeout
	johnny.visible = false
	var efectos := func() -> Array:
		return johnny.get_parent().get_children().filter(func(n): return n is EfectoSuelo and n.tipo in ["pisoton", "golpe-pared"] and not n.de_calentar)
	var onda: float = load("res://scripts/jefes/gymbro.gd").RADIO_SALTO
	EfectoSuelo.soltar(johnny.get_parent(), "pisoton", johnny.position + Vector2(-110, 0), onda / EfectoSuelo.ONDA_PISOTON)
	EfectoSuelo.soltar(johnny.get_parent(), "golpe-pared", johnny.position + Vector2(190, 0))
	await get_tree().process_frame
	await get_tree().process_frame
	print("Golpes: %s (esperado: [\"pisoton\", \"golpe-pared\"]) · escala del pisotón del Gymbro %.2f (esperado: 1.00)" % [
		efectos.call().map(func(e): return e.tipo), efectos.call()[0].escala])
	var antes := 0.0
	for segundos in [0.1, 0.3, 0.6]:
		await get_tree().create_timer(segundos - antes).timeout
		antes = segundos
		Captura.foto("captura-golpes-%s.png" % str(segundos).replace(".", ","))
	await get_tree().create_timer(1.0).timeout
	print("  al acabar, efectos %d (esperado: 0)" % efectos.call().size())
	Luz.evento = 0.0
	get_tree().quit()


# Con "--captura --escarcha": el hielo (M51) en la sala de pruebas, a media luz y sin Johnny en medio: una congeladora
# explota entre tres zombis (el estallido de escarcha en vez de la bola de fuego, EfectoSuelo "escarcha", y la escarcha
# pequeña en cada uno, "escarcha-zombi"); luego un zombi aparte se congela como en la cámara frigorífica (zombi.congelar).
# Fotos a los 0,1, 0,3 y 0,8 s (captura-escarcha-<segundos>.png). Lo que comprueba, en la terminal. Se cierra
func probar_escarcha() -> void:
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
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.get_node("Camara").reset_smoothing()
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	Luz.evento = 0.5
	var centro: Vector2 = johnny.position + Vector2(-40, -20)
	var z := []
	for i in 3:
		var uno: Node2D = meter_zombi("normal", centro + Vector2.from_angle(TAU * i / 3.0 + 0.4) * Vector2(70, 42))
		uno.vida = 9999
		z.append(uno)
	var suelto: Node2D = meter_zombi("normal", johnny.position + Vector2(170, -10))
	suelto.vida = 9999
	await get_tree().create_timer(0.4).timeout
	johnny.visible = false
	var efectos := func(cual: String) -> int:
		return johnny.get_parent().get_children().filter(func(n): return n is EfectoSuelo and n.tipo == cual and not n.de_calentar).size()
	var fuegos := func() -> int:
		return johnny.get_parent().get_children().filter(func(n): return n.get("helada") != null).size()
	var g: Node2D = Lanzables.BOMBA.new()
	g.tipo = "congeladora"
	g.desde = centro
	g.hasta = centro
	g.radio = Lanzables.DATOS.congeladora.radio
	g.dano_zombis = Lanzables.DATOS.congeladora.dano
	johnny.get_parent().add_child(g)
	g.mecha = 0.1
	await get_tree().process_frame
	print("Escarcha: precalentadas %s y %s (esperado: true y true)" % [EfectoSuelo.calentados.has("escarcha"), EfectoSuelo.calentados.has("escarcha-zombi")])
	while is_instance_valid(g):
		await get_tree().physics_frame
	suelto.congelar(2.0)
	await get_tree().process_frame
	await get_tree().process_frame
	print("  estallidos %d (esperado: 1) · escarchas en zombis %d (esperado: 4) · explosiones de fuego %d (esperado: 0) · congelados %s (esperado: todos)" % [
		efectos.call("escarcha"), efectos.call("escarcha-zombi"), fuegos.call(), z.map(func(zz): return zz.congelado > 0.0)])
	var antes := 0.0
	for segundos in [0.1, 0.3, 0.8]:
		await get_tree().create_timer(segundos - antes).timeout
		antes = segundos
		Captura.foto("captura-escarcha-%s.png" % str(segundos).replace(".", ","))
	# el deshielo: al suelto se le acaba (2 s) y el hielo revienta; uno de los otros muere congelado y también
	await get_tree().create_timer(1.25).timeout
	print("  deshielo: el suelto, congelado %.1f · estallidos de hielo %d (esperado: 0.0 y 1)" % [suelto.congelado, efectos.call("deshielo")])
	z[0].vida = 1
	z[0].recibir_golpe(50, Vector2.ZERO)
	await get_tree().process_frame
	await get_tree().process_frame
	print("  muere congelado: estallidos de hielo %d (esperado: 2)" % efectos.call("deshielo"))
	await get_tree().create_timer(0.15).timeout
	Captura.foto("captura-escarcha-deshielo.png")
	await get_tree().create_timer(2.5).timeout
	print("  al acabar, efectos %d · congelados %s (esperado: 0 y [false, false])" % [efectos.call("escarcha") + efectos.call("escarcha-zombi") + efectos.call("deshielo"),
		[z[1].congelado > 0.0, z[2].congelado > 0.0]])
	Luz.evento = 0.0
	get_tree().quit()


# Con "--captura --chispazos": lo eléctrico (M50) en la sala de pruebas, a media luz y sin Johnny en medio: una descarga
# (ArmasCreadas.descarga, como la del Pararrayos con Alto voltaje) en el primero de cuatro zombis en fila, que salta de uno
# a otro tres veces: en cada salto un relámpago (relampago.gd) y, donde da, un chispazo de pixelfx (EfectoSuelo,
# "chispazo"). Fotos a los 0,03, 0,1 y 0,3 s (captura-chispazos-<segundos>.png). Lo que comprueba, en la terminal. Se cierra
func probar_chispazos() -> void:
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
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.get_node("Camara").reset_smoothing()
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	Luz.evento = 0.5
	var z := []
	for i in 4:
		var uno: Node2D = meter_zombi("normal", johnny.position + Vector2(-150 + i * 95, -20 + (i % 2) * 50))
		uno.vida = 9999
		z.append(uno)
	await get_tree().create_timer(0.4).timeout
	johnny.visible = false
	var cuantos := func(clase) -> int:
		return johnny.get_parent().get_children().filter(func(n): return is_instance_of(n, clase) and not (n is EfectoSuelo and n.de_calentar)).size()
	ArmasCreadas.descarga(z[0], 10.0, 1.0, 2)
	await get_tree().process_frame
	await get_tree().process_frame
	print("Chispazos: relámpagos %d (esperado: 3) · chispazos %d (esperado: 3) · aturdidos %s (esperado: todos)" % [
		cuantos.call(Relampago), cuantos.call(EfectoSuelo), z.map(func(zz): return zz.aturdido > 0.0)])
	var antes := 0.0
	for segundos in [0.03, 0.1, 0.3]:
		await get_tree().create_timer(segundos - antes).timeout
		antes = segundos
		Captura.foto("captura-chispazos-%s.png" % str(segundos).replace(".", ","))
	await get_tree().create_timer(1.0).timeout
	print("  al acabar, relámpagos %d y chispazos %d (esperado: 0 y 0)" % [cuantos.call(Relampago), cuantos.call(EfectoSuelo)])
	Luz.evento = 0.0
	get_tree().quit()


# Con "--captura --molotov": el molotov al romperse (M48: el efecto de pixelfx, efecto_suelo.gd "molotov") en la sala de
# pruebas, a media luz y sin Johnny en medio: un molotov de verdad (el proyectil) lanzado a 30 por encima de Johnny. Fotos
# al romperse y luego (captura-molotov-<segundos>.png: 0,03, 0,15, 0,3, 0,6 y 1). Lo que comprueba, en la terminal. Se cierra
func probar_molotov() -> void:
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
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.get_node("Camara").reset_smoothing()
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	Luz.evento = 0.5
	await get_tree().create_timer(0.3).timeout
	var botella: Node2D = Mutaciones.PROYECTIL.instantiate()
	botella.tipo = "molotov"
	botella.desde = johnny.global_position
	botella.hasta = johnny.global_position + Vector2(0, -30)
	johnny.get_parent().add_child(botella)
	await get_tree().process_frame
	johnny.visible = false
	var efectos := func() -> Array:
		return johnny.get_parent().get_children().filter(func(n): return n is EfectoSuelo and n.tipo == "molotov" and not n.de_calentar)
	print("Molotov: precalentado al lanzarlo %s (esperado: true)" % EfectoSuelo.calentados.has("molotov"))
	while efectos.call().is_empty() and is_instance_valid(botella):
		await get_tree().process_frame
	await get_tree().process_frame
	print("  al romperse, efectos %d (esperado: 1) | charco de fuego %s (esperado: true)" % [efectos.call().size(),
		get_tree().get_nodes_in_group("charcos").any(func(c): return c.get("tipo") == "fuego")])
	var antes := 0.0
	for segundos in [0.03, 0.15, 0.3, 0.6, 1.0]:
		await get_tree().create_timer(segundos - antes).timeout
		antes = segundos
		recorte("captura-molotov-%s.png" % str(segundos).replace(".", ","))
	await get_tree().create_timer(0.5).timeout
	print("  a los 1,5 s, efectos %d (esperado: 0)" % efectos.call().size())
	Luz.evento = 0.0
	get_tree().quit()


# Con "--captura --explosion": la explosión de pixelfx (explosion.gd) en la sala de pruebas, a media luz y sin Johnny
# en medio. Una normal (radio 90) con fotos a los 0,05, 0,2, 0,5, 1 y 2 s (captura-explosion-<segundos>.png) y una
# pequeña (radio 45, la del racimo; captura-explosion-pequena.png). Lo que comprueba, en la terminal. Se cierra
func probar_explosion() -> void:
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
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.get_node("Camara").reset_smoothing()
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	Luz.evento = 0.5
	await get_tree().create_timer(0.3).timeout
	johnny.visible = false
	var escena: PackedScene = load("res://escenas/armas/explosion.tscn")
	var boom: Node2D = escena.instantiate()
	boom.a_johnny = false
	boom.position = johnny.position + Vector2(0, 60)
	johnny.get_parent().add_child(boom)
	var antes := 0.0
	for segundos in [0.05, 0.2, 0.5, 1.0, 2.0]:
		await get_tree().create_timer(segundos - antes).timeout
		antes = segundos
		Captura.foto("captura-explosion-%s.png" % str(segundos).replace(".", ","))
	await get_tree().create_timer(0.3).timeout
	print("Explosión: a los 2,3 s sigue %s con sus capas %d (esperado: true, 2) | apagándose %.2f (esperado: menos de 1)" % [
		is_instance_valid(boom), boom.capas.size() if is_instance_valid(boom) else 0, boom.modulate.a if is_instance_valid(boom) else 0.0])
	await get_tree().create_timer(0.4).timeout
	print("  a los 2,7 s: se ha ido %s (esperado: true)" % (not is_instance_valid(boom)))
	var chica: Node2D = escena.instantiate()
	chica.a_johnny = false
	chica.radio = 45.0
	chica.position = johnny.position + Vector2(0, 60)
	johnny.get_parent().add_child(chica)
	await get_tree().create_timer(0.2).timeout
	print("  la pequeña (radio 45): a escala %.1f (esperado: 1)" % chica.capas[0].scale.x)
	Captura.foto("captura-explosion-pequena.png")
	Luz.evento = 0.0
	get_tree().quit()


# Con "--captura --mecha": el aviso del zombi explosivo (el de los jefes, aviso.gd) en la sala de pruebas. Uno en medio,
# con fotos al empezar la mecha y justo antes de reventar (captura-mecha-medio-0,3.png y -0,9), y otro pegado a la
# pared de la derecha, con el círculo cortado en ella (captura-mecha-pared.png). Lo que comprueba, en la terminal
func probar_mecha() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:   # ni el panel de daño ni las líneas
		await pulsar_y_esperar(KEY_MINUS)
	johnny.invencible = true
	johnny.modo = "quieto"
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	var espacio: PhysicsDirectSpaceState2D = johnny.get_world_2d().direct_space_state
	var y: float = sala.diana.global_position.y + 40.0
	var x0: float = sala.diana.global_position.x
	var pared: float = espacio.intersect_ray(PhysicsRayQueryParameters2D.create(Vector2(x0 + 300, y), Vector2(x0 + 900, y), 1)).position.x
	for sitio in [["medio", Vector2(x0, y)], ["pared", Vector2(pared - 40.0, y)]]:
		johnny.global_position = sitio[1] + Vector2(0, 160)
		johnny.get_node("Camara").reset_smoothing()
		var bum: Node2D = meter_zombi("explosivo", sitio[1])
		bum.position = sitio[1]
		await get_tree().physics_frame
		bum.dormido = false
		bum.estado = "mecha"
		bum.mecha = bum.MECHA
		bum.poner_animacion("ataque")
		for k in [0.3, 0.9]:
			while is_instance_valid(bum) and bum.mecha > bum.MECHA * (1.0 - k):
				await get_tree().physics_frame
			await get_tree().process_frame
			if sitio[0] == "medio":
				Captura.foto("captura-mecha-medio-%s.png" % str(k).replace(".", ","))
			elif k == 0.9:
				Captura.foto("captura-mecha-pared.png")
		var aviso: Aviso = bum.get_node_or_null("Aviso")
		var corto := 0
		for r in aviso.hasta_rayos:
			if r < bum.RADIO_EXPLOSION - 1.0:
				corto += 1
		print("Mecha (%s): aviso visible %s (esperado: true) · forma %d (esperado: 1) · rayos cortados por la pared %d de %d (esperado: %s)" % [
			sitio[0], aviso.visible, aviso.forma, corto, aviso.hasta_rayos.size(), "0" if sitio[0] == "medio" else "alguno"])
		while is_instance_valid(bum) and bum.estado == "mecha":
			await get_tree().physics_frame
		await get_tree().create_timer(0.1).timeout
		print("  al reventar: aviso escondido %s (esperado: true)" % (not is_instance_valid(aviso) or not aviso.visible))
		await get_tree().create_timer(1.5).timeout
	get_tree().quit()


# Con "--captura --cachos": el zombi explosivo revienta en cachos de carne (cachos.gd) en la sala de pruebas, con Johnny
# lejos y sin daño. Una ráfaga de fotos desde que revienta (captura-cachos-00.png a -15, cada 0,06 s; con ellas se hace el
# GIF) y otra con todos ya en el suelo (captura-cachos-suelo.png). Lo que comprueba, en la terminal
func probar_cachos() -> void:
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
	johnny.invencible = true
	johnny.modo = "quieto"
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	var sitio: Vector2 = sala.diana.global_position + Vector2(0, 40)
	johnny.global_position = sitio + Vector2(0, 170)
	johnny.get_node("Camara").reset_smoothing()
	var bum: Node2D = meter_zombi("explosivo", sitio)
	bum.position = sitio
	await get_tree().physics_frame
	bum.dormido = false
	bum.estado = "mecha"
	bum.mecha = bum.MECHA
	bum.poner_animacion("ataque")
	while is_instance_valid(bum) and not bum.reventado:
		await get_tree().physics_frame
	var cachos: Cachos = null
	for n in bum.get_parent().get_children():
		if n is Cachos:
			cachos = n
	for i in 16:
		Captura.foto("captura-cachos-%02d.png" % i)
		await get_tree().create_timer(0.06).timeout
	await get_tree().create_timer(1.5).timeout
	Captura.foto("captura-cachos-suelo.png")
	var lejos := 0.0
	for q in cachos.lista:
		lejos = maxf(lejos, q.p.distance_to(sitio))
	print("Cachos: %d (esperado: 30) · en el suelo %d (esperado: 30) · el más lejos a %d (esperado: más de 80) · cuerpo visible %s (esperado: false)" % [
		cachos.lista.size(), cachos.lista.filter(func(q): return q.quieto).size(), lejos, bum.sprite.visible])
	get_tree().quit()


# Con "--captura --explosivos-carga" (y "--zombis N": 12 si no se dice): lo que tarda cada fotograma cuando revientan N
# zombis explosivos a la vez (20 nov: el juego daba tirones), en la sala de pruebas, dos veces (la primera lleva lo que
# se prepara al usarlo por primera vez). Desde que encienden la mecha hasta 9 s después (lo que tarda en secarse la
# sangre): el fotograma de siempre, la media y el peor, los que pasan de 25 ms y, de esos, cuánto se va en scripts y
# física (lo que falte hasta el total es dibujar), y las celdas de sangre que quedan en el suelo. Se cierra sola
func probar_explosivos_carga() -> void:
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
	johnny.invencible = true
	johnny.modo = "quieto"
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	johnny.global_position = sala.diana.global_position + Vector2(0, 220)
	johnny.get_node("Camara").reset_smoothing()
	var cuantos := int(Captura.dato("--zombis", "12"))
	for ronda in 2:
		var centro: Vector2 = johnny.global_position + Vector2(0, -190)
		var lado := ceili(sqrt(cuantos))
		var bums: Array[Node2D] = []
		for i in cuantos:
			var z: Node2D = meter_zombi("explosivo", centro + Vector2((i % lado - lado / 2.0) * 36.0, (floori(float(i) / lado) - lado / 2.0) * 26.0))
			z.dormido = false
			z.espabilando = 0.0
			bums.append(z)
		await get_tree().create_timer(0.8).timeout
		var base := []
		for _i in 30:
			var a := Time.get_ticks_usec()
			await get_tree().process_frame
			base.append((Time.get_ticks_usec() - a) / 1000.0)
		base.sort()
		# todos encienden la mecha a la vez (el peor caso: revientan juntos y se rematan unos a otros)
		for z in bums:
			if is_instance_valid(z):
				z.estado = "mecha"
				z.mecha = z.MECHA
				z.poner_animacion("ataque")
		var peor := 0.0
		var total := 0.0
		var suma := 0.0
		var cuenta := 0
		var lentos := []
		var empezo := Time.get_ticks_usec()
		var foto := false
		while Time.get_ticks_usec() - empezo < 9000000:
			var a := Time.get_ticks_usec()
			await get_tree().process_frame
			var ms := (Time.get_ticks_usec() - a) / 1000.0
			peor = maxf(peor, ms)
			suma += ms
			cuenta += 1
			if ms >= 25.0:
				total += ms
				lentos.append("%.0f@%.2fs(sc%.0f fis%.0f dib%d)" % [ms, (Time.get_ticks_usec() - empezo) / 1000000.0,
					Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
					Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
					RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
			if not foto and Time.get_ticks_usec() - empezo > 1150000:
				foto = true
				Captura.foto("captura-explosivos-carga-%d.png" % (ronda + 1))
		var gotas: Node = johnny.get_parent().get_node_or_null("Gotas")
		print("Explosivos carga · ronda %d · %d explosivos · normal %.1f ms · media %.1f ms · peor %.0f ms · %d lentos, %.2f s en total · celdas de sangre %d · página %s" % [
			ronda + 1, cuantos, base[15], suma / maxf(1, cuenta), peor, lentos.size(), total / 1000.0,
			gotas.celdas.size() if gotas else 0, Lentos.visibilidad()])
		print("Explosivos carga · lentos: ", " ".join(lentos.slice(0, 24)))
		Captura.foto("captura-explosivos-carga-%d-suelo.png" % (ronda + 1))
	get_tree().quit()


# Con "--captura --vomito": los zombis bañados en vómito (la Gastroenteritis: "vomito" en su shader), en la sala de
# pruebas, con tres zombis quietos (Johnny, escondido): al de la izquierda le roe el ácido del lanza ácido (para comparar), al del medio le
# cae un vómito de Johnny (el proyectil de verdad) y al de la derecha, nada. Fotos: recién bañado
# (captura-vomito.png), al acabarse el charco y escurriéndose (-escurre) y ya limpio (-limpio). Lo que comprueba, en
# la terminal. Se cierra
# Con "--captura --gastro-objetivo": el vómito de Gastroenteritis no va a por los que no se queman con el ácido. En la
# sala de pruebas, el Glotón, el doctor Salas y un gordo pegados a Johnny y un vecino más lejos: el vómito, al vecino
func probar_gastro_objetivo() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	johnny.modo = "quieto"
	johnny.invencible = true
	johnny.global_position = sala.diana.global_position + Vector2(0, 220)
	sala.diana.remove_from_group("zombis")
	var cerca := [meter_zombi("gloton", johnny.position + Vector2(-110, 0)), meter_zombi("cientifico_jefe", johnny.position + Vector2(110, 0)),
		meter_zombi("venenoso", johnny.position + Vector2(0, 100))]
	var vecino: Node2D = meter_zombi("normal", johnny.position + Vector2(0, -260))
	await get_tree().physics_frame
	var antes := johnny.get_parent().get_children().size()
	mutaciones.actuar("gastro")
	var vomito: Node2D = null
	for n in johnny.get_parent().get_children().slice(antes):
		if n.get("tipo") == "vomito":
			vomito = n
	var a_quien := "nadie"
	if vomito:
		var mas_cerca: float = vomito.hasta.distance_to(vecino.global_position)
		a_quien = "vecino"
		for z in cerca:
			if vomito.hasta.distance_to(z.global_position) < mas_cerca:
				a_quien = z.get_meta("tipo")
	print("Gastroenteritis con el Glotón, Salas y el gordo pegados y un vecino lejos: el vómito va a %s (esperado: vecino)" % a_quien)
	get_tree().quit()


func probar_vomito() -> void:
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
	johnny.direccion = "n"
	johnny.get_node("Camara").reset_smoothing()
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	var z := []
	for i in 3:
		z.append(meter_zombi("normal", johnny.position + Vector2(-90 + i * 90, 10)))
	await get_tree().process_frame
	for zombi in z:
		zombi.diana = true   # quietos en su sitio y sin perder vida
		zombi.casa = zombi.position
	var valores := func(zombi: Node2D) -> String:
		var m: ShaderMaterial = zombi.sprite.material
		return "vómito %.2f, ácido %.2f" % [Brillo.valor(m, "vomito"), Brillo.valor(m, "acido")]
	ArmasCreadas.herir(z[0], "acido", 4)
	var vomito: Node2D = Mutaciones.PROYECTIL.instantiate()
	vomito.tipo = "vomito"
	vomito.desde = johnny.global_position
	vomito.alto_salida = 30.0
	vomito.hasta = z[1].global_position + Vector2(0, z[1].radio * 0.5)
	johnny.get_parent().add_child(vomito)
	johnny.visible = false   # (que no tape al del medio en las fotos: el vómito ya ha salido)
	await get_tree().create_timer(1.3).timeout
	recorte("captura-vomito.png")
	print("Vómito: lanza ácido %s · bañado %s · nada %s (esperado: 0 y más de 0.5; 1 y 0; 0 y 0)" % [
		valores.call(z[0]), valores.call(z[1]), valores.call(z[2])])
	# al dejar de pisarlo (el charco se seca), el vómito le dura 2 s más y en el último medio se escurre
	while z[1].estados.has("vomito") and z[1].estados.vomito.t >= Estados.LISTA.vomito.despues:
		await get_tree().process_frame
	await get_tree().create_timer(1.75).timeout
	print("  sin charco: %s (esperado: vómito entre 0 y 1, ácido 0)" % valores.call(z[1]))
	recorte("captura-vomito-escurre.png")
	await get_tree().create_timer(0.6).timeout
	print("  limpio: %s (esperado: 0 y 0)" % valores.call(z[1]))
	recorte("captura-vomito-limpio.png")
	get_tree().quit()


# Con "--captura --johnny-ardiendo": Johnny ardiendo con el fuego de los zombis (su shader, cintura.gdshader con
# quemaduras.gdshaderinc), en la sala de pruebas, al lado de un zombi que arde para compararlos. Fotos: con luz mirando
# hacia abajo, a un lado y hacia arriba (captura-johnny-ardiendo-<s, e, n>.png), a oscuras (-oscuro) y ya apagado
# (-apagado); y partido por la cintura, como al golpear andando (captura-johnny-cintura.png, y -ardiendo). Lo que comprueba, en la terminal. Se cierra
func probar_johnny_ardiendo() -> void:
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
	johnny.get_node("Camara").reset_smoothing()
	var z: Node2D = meter_zombi("normal", johnny.position + Vector2(70, 0))
	await get_tree().process_frame
	z.diana = true
	z.casa = z.position
	var sigue := [true]
	var renovar := func() -> void:
		while sigue[0]:
			z.prender()
			Estados.poner(johnny.estados, "fuego", 1.0, 0.0)   # (sin daño)
			await get_tree().create_timer(0.5).timeout
	renovar.call()
	for dir in ["s", "e", "n"]:
		johnny.direccion = dir
		await get_tree().create_timer(0.6).timeout
		recorte("captura-johnny-ardiendo-%s.png" % dir)
	var m: ShaderMaterial = johnny.sprite.material
	var b: Node = johnny.sprite.get_node_or_null("Brillo")
	print("Johnny ardiendo: fuego en el cuerpo %.2f y en las piernas %.2f (esperado: 1 y 1) | brilla a oscuras %s (esperado: true) | luz naranja %s, llamas dibujadas aparte %s (esperado: true, false)" % [
		Brillo.valor(m, "fuego"), Brillo.valor(johnny.piernas.material, "fuego"), b != null and b.visible,
		johnny.llamas.luz.visible, johnny.llamas.cuerpo])
	Luz.evento = 0.85
	await get_tree().create_timer(0.8).timeout
	recorte("captura-johnny-ardiendo-oscuro.png")
	Luz.evento = 0.0
	sigue[0] = false
	await get_tree().create_timer(1.6).timeout
	print("  apagado: fuego %.2f (esperado: 0) | brilla %s (esperado: false)" % [
		Brillo.valor(m, "fuego"), b != null and b.visible])
	recorte("captura-johnny-ardiendo-apagado.png")
	# partido por la cintura (un golpe dado andando): que el shader nuevo corte igual, sin arder y ardiendo
	z.queue_free()
	johnny.direccion = "e"
	for arde in [false, true]:
		if arde:
			Estados.poner(johnny.estados, "fuego", 1.0, 0.0)
		johnny.sprite.play("ataque_e")
		johnny.sprite.pause()
		johnny.sprite.frame = 2
		johnny.piernas.play("andar_e")
		johnny.piernas.pause()
		johnny.piernas.frame = 2
		johnny.partir_cintura(true)
		await get_tree().process_frame
		await get_tree().process_frame
		recorte("captura-johnny-cintura%s.png" % ("-ardiendo" if arde else ""))
	get_tree().quit()


# Con "--captura --fogonazos-aliados": el fogonazo de pixelfx (fogonazo.gd) de los supervivientes que disparan, en la
# sala de pruebas y a media luz. Primero el policía (el de la pistola) y luego el militar (el de la MP5, en ráfagas de
# 3), solos con Johnny y un zombi quieto a la derecha: la foto, en cuanto sale el primer fogonazo
# (captura-fogonazo-aliado-<id>.png y, un poco después, -humo). Lo que comprueba, en la terminal. Se cierra
func probar_fogonazos_aliados() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	johnny.modo = "quieto"
	johnny.global_position = sala.diana.global_position + Vector2(-120, 200)
	johnny.get_node("Camara").reset_smoothing()
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	Luz.evento = 0.5
	var fogonazos := func() -> Array:
		return johnny.get_parent().get_children().filter(func(n): return n is Fogonazo and not n.de_calentar)
	for id in ["policia", "militar"]:
		# solo él en el equipo
		for a in supervivientes.equipo:
			a.queue_free()
		supervivientes.equipo.clear()
		var datos: Dictionary = Supervivientes.DATOS[id].duplicate()
		datos.erase("rescate")
		var aliado: Aliado = supervivientes.crear(datos, "equipo")
		aliado.idx = 0
		supervivientes.equipo.append(aliado)
		johnny.get_parent().add_child(aliado)
		aliado.global_position = johnny.global_position + Vector2(-40, 60)   # (enseguida vuelve a su sitio en la fila, detrás de Johnny)
		Aliado.borrar_huellas()
		zombis_de_prueba([])   # (sin zombis hasta que esté listo, y sin fogonazos del anterior)
		await get_tree().create_timer(3.0).timeout
		var arma: String = Aliado.FOGONAZO_ARMA[datos.arma]
		print("%s: preparado el fogonazo de %s %s (esperado: true) | fogonazos antes de disparar %d (esperado: 0)" % [
			id, arma, Fogonazo.calentados.has(arma), fogonazos.call().size()])
		zombis_de_prueba([Vector2(220, 80)])
		var visto := false
		var tiempo := 0.0
		var llamas := {}
		while tiempo < 4.0:
			await get_tree().process_frame
			tiempo += get_process_delta_time()
			var hay: Array = fogonazos.call()
			if not visto and hay.any(func(f): return f.tipo == arma + "-llama"):
				visto = true
				print("  %s: fogonazos al disparar %d (esperado: 2, la llama y el humo, de %s) | tipos: %s" % [
					id, hay.size(), arma, hay.map(func(f): return f.tipo)])
				# (lo que se dibuja sale en la foto un par de fotogramas después): la llama y, luego, el humo
				for i in 3:
					await get_tree().process_frame
				recorte("captura-fogonazo-aliado-%s.png" % id)
				await get_tree().create_timer(0.25).timeout
				recorte("captura-fogonazo-aliado-%s-humo.png" % id)
			for f in fogonazos.call():   # (otra vez: tras las fotos, alguno ya no está)
				if f.tipo == arma + "-llama":
					llamas[f.get_instance_id()] = true
		print("  %s: ha salido el fogonazo %s (esperado: true) | llamas en 4 s: %d (esperado: más de 1)" % [id, visto, llamas.size()])
	Luz.evento = 0.0
	get_tree().quit()


# Con "--captura --oido-aliados": el policía dispara a un zombi y se le oye (M43): despierta a un zombi dormido a 300
# de él, y no a otro a 900. Johnny está quieto y no dispara. Lo que comprueba, en la terminal (y captura-oido-aliados.png).
# Se cierra
func probar_oido_aliados() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	johnny.modo = "quieto"
	johnny.global_position = sala.diana.global_position + Vector2(-120, 200)
	johnny.get_node("Camara").reset_smoothing()
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	for a in supervivientes.equipo:
		a.queue_free()
	supervivientes.equipo.clear()
	var datos: Dictionary = Supervivientes.DATOS["policia"].duplicate()
	datos.erase("rescate")
	var aliado: Aliado = supervivientes.crear(datos, "equipo")
	aliado.idx = 0
	supervivientes.equipo.append(aliado)
	johnny.get_parent().add_child(aliado)
	aliado.global_position = johnny.global_position + Vector2(-40, 60)
	Aliado.borrar_huellas()
	zombis_de_prueba([])
	await get_tree().create_timer(2.0).timeout
	# el de la diana (despierto, a tiro) y dos dormidos: uno a 300 del policía y otro a 900
	var zs: Array = zombis_de_prueba([Vector2(220, 80)])
	var desde: Vector2 = aliado.global_position - johnny.position
	var cerca: Node2D = meter_zombi("lento", johnny.position + desde + Vector2(-300, 0))
	var lejos: Node2D = meter_zombi("lento", johnny.position + desde + Vector2(-900, 0))
	for z in [cerca, lejos]:
		z.dormido = true
	await get_tree().physics_frame
	print("Oído · antes de disparar, dormidos: cerca %s, lejos %s (esperado: true, true)" % [cerca.dormido, lejos.dormido])
	var tiempo := 0.0
	var disparo := false
	while tiempo < 4.0 and not disparo:
		await get_tree().process_frame
		tiempo += get_process_delta_time()
		disparo = johnny.get_parent().get_children().any(func(n): return n.get("de_aliado") == true)
	await get_tree().create_timer(0.3).timeout
	recorte("captura-oido-aliados.png")
	print("Oído · el policía ha disparado: %s · zombi a 300, despierto: %s (esperado: true) · zombi a 900, dormido: %s (esperado: true)" % [
		disparo, not cerca.dormido, lejos.dormido])
	print("Oído · %s" % ("BIEN" if disparo and not cerca.dormido and lejos.dormido and zs[0].vida > 0 else "MAL"))
	get_tree().quit()


# Con "--captura --chispas": la chispa de pixelfx (chispa.gd) de las balas al dar a un zombi, en la sala de pruebas y a
# media luz, con un zombi quieto (y que no muere) en el centro. Balas que llegan desde los 8 lados (captura-chispa-<lado>.png,
# en el momento del destello, y -2 un poco después, con las chispas cayendo), una de cada color (captura-chispa-color-<color>.png:
# normal, crítica, poco común, rara y la que atraviesa de la Épica) y una ráfaga de perdigones (captura-chispa-perdigones.png).
# Lo que comprueba, en la terminal. Se cierra
func probar_chispas() -> void:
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
	johnny.get_node("Camara").reset_smoothing()
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	Luz.evento = 0.5
	await get_tree().create_timer(0.5).timeout
	print("chispa preparada: %s (esperado: true)" % Chispa.calentados.has("chispa"))
	# el zombi, un poco más arriba que Johnny (que salga en el centro de los recortes, con sitio para las chispas)
	var zombi: Node2D = meter_zombi("lento", johnny.global_position + Vector2(0, -70))
	await get_tree().process_frame
	zombi.aturdido = 999.0
	zombi.vida = 999999
	var chispas := func() -> Array:
		return johnny.get_parent().get_children().filter(func(n): return n is Chispa and not n.de_calentar)
	# una bala que llega desde "lado" (en radianes, hacia donde va) y da al zombi enseguida
	var disparar := func(angulo: float, radio := 4.0, critico := false, calidad := 0, epica := false) -> void:
		var bala: Node2D = load("res://escenas/armas/bala.tscn").instantiate()
		bala.velocidad = Vector2.from_angle(angulo) * 620.0
		bala.radio = radio
		bala.critico = critico
		bala.calidad = calidad
		bala.atraviesa = 1 if epica else 0
		bala.altura = 22.0
		bala.dano = 1
		bala.vida = 1.0
		johnny.get_parent().add_child(bala)
		bala.global_position = zombi.global_position - Vector2.from_angle(angulo) * (zombi.radio + 12.0)
	var lados := {"e": 0.0, "se": PI / 4, "s": PI / 2, "so": 3 * PI / 4, "o": PI, "no": -3 * PI / 4, "n": -PI / 2, "ne": -PI / 4}
	for lado in lados:
		disparar.call(lados[lado])
		for i in 3:
			await get_tree().physics_frame
		await get_tree().process_frame
		recorte("captura-chispa-%s.png" % lado)
		if lado == "e" or lado == "o":
			var hay: Array = chispas.call()
			print("  bala hacia %s: chispas %d (esperado: 1) | del revés %s (esperado: %s)" % [lado, hay.size(),
				hay.any(func(c): return c.scale.x < 0.0), lado == "o"])
		await get_tree().create_timer(0.15).timeout
		recorte("captura-chispa-%s-2.png" % lado)
		await get_tree().create_timer(0.4).timeout
	print("  quedan chispas sueltas: %d (esperado: 0)" % chispas.call().size())
	# los colores: normal, crítica, poco común, rara y la Épica que atraviesa
	for caso in [["normal", false, 0, false], ["critica", true, 0, false], ["poco_comun", false, 1, false],
			["rara", false, 2, false], ["epica", false, 3, true]]:
		disparar.call(0.0, 4.0, caso[1], caso[2], caso[3])
		for i in 3:
			await get_tree().physics_frame
		await get_tree().process_frame
		recorte("captura-chispa-color-%s.png" % caso[0])
		var hay: Array = chispas.call()
		print("  color %s: fila %d (esperado: %d)" % [caso[0], hay[0].variante if not hay.is_empty() else -1,
			Chispa.COLORES.find(caso[0]) * 5 + 2])
		await get_tree().create_timer(0.6).timeout
	# una ráfaga de perdigones, más pequeños
	for i in 5:
		disparar.call(randf_range(-0.4, 0.4), 3.0)
	for i in 3:
		await get_tree().physics_frame
	await get_tree().process_frame
	recorte("captura-chispa-perdigones.png")
	print("  perdigones: chispas pequeñas %d (esperado: 5)" % chispas.call().filter(func(c): return c.talla == "perdigon").size())
	Luz.evento = 0.0
	get_tree().quit()


# Con "--captura --trazadora": la trazadora de las balas (bala.gd, _draw: el cuerpo, la cola fina que se enfría y las
# chispitas) en pleno vuelo, en la sala de pruebas a media luz y sin la diana. Johnny dispara hacia la derecha la
# pistola de cada calidad (captura-trazadora-pistola-<calidad>.png), una crítica (-critica), la MP5 (-mp5) y la
# escopeta (-escopeta); y la pistola en diagonal hacia arriba (-diagonal). Lo que comprueba, en la terminal. Se cierra
func probar_trazadora() -> void:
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
	johnny.get_node("Camara").reset_smoothing()
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	Luz.evento = 0.5
	var balas := func() -> Array:
		return johnny.get_parent().get_children().filter(func(n): return n.get_script() == preload("res://scripts/armas/bala.gd"))
	# [foto, arma, calidad, crítica, ángulo, dirección]
	var casos := [["pistola-0", "pistola", 0, false, 0.0, "e"], ["pistola-1", "pistola", 1, false, 0.0, "e"],
		["pistola-2", "pistola", 2, false, 0.0, "e"], ["pistola-3", "pistola", 3, false, 0.0, "e"],
		["critica", "pistola", 0, true, 0.0, "e"], ["mp5", "mp5", 0, false, 0.0, "e"],
		["escopeta", "escopeta", 0, false, 0.0, "e"], ["diagonal", "pistola", 0, false, -PI / 4, "ne"]]
	for caso in casos:
		llevar_arma(caso[1], caso[2], true, false)
		johnny.stats.critico = 1.0 if caso[3] else 0.0
		johnny.direccion = caso[5]
		johnny.balas = johnny.arma().cargador
		await get_tree().create_timer(0.4).timeout
		johnny.disparar(caso[4])
		await get_tree().create_timer(0.16).timeout
		recorte("captura-trazadora-%s.png" % caso[0])
		var hay: Array = balas.call()
		if not hay.is_empty():
			var b: Node2D = hay[0]
			print("  %s: balas %d | lleva volado %.0f | chispitas %d (esperado: alguna)" % [caso[0], hay.size(), b.recorrido, b.chispitas.size()])
		await get_tree().create_timer(0.8).timeout
	johnny.stats.critico = 0.0
	Luz.evento = 0.0
	get_tree().quit()


# Una foto de la pantalla recortada alrededor de Johnny (que está en el centro): 300 × 240 unidades
func recorte(archivo: String) -> void:
	var img := get_tree().root.get_texture().get_image()
	var e := img.get_width() / 960.0
	var tam := Vector2i(Vector2(300, 240) * e)
	img.get_region(Rect2i(Vector2i(img.get_size() / 2) - Vector2i(Vector2(150, 140) * e), tam)).save_png("res://" + archivo)


# Con "--captura --sala-pruebas": la sala de pruebas con su panel (sala_armas.gd y ui/panel_dev.gd). Desde la sala
# de mantenimiento, F9 lleva a ella: cuenta en la terminal que hay baúl y que el baúl que se ve es el de pruebas (todas
# las armas y los arrojables en cada calidad), y que Mayús + 1 saca a la portera sin haber abierto antes el panel. La
# P abre el panel; con sus botones, Johnny invencible y, con «Quieto», el
# antidisturbios: que ha salido y que, tras 3 s, sigue en su sitio. Luego apaga los avisos de los jefes y el alcance
# del arma, y los vuelve a encender; y con los atajos (2 y Mayús + 7), un zombi lento y el Glotón
# (captura-sala-pruebas-atajos.png). Al final, F9 vuelve al mismo sitio de la sala de mantenimiento, con el baúl de
# verdad sin tocar. Fotos: captura-sala-pruebas-panel.png (el panel, en Jefes), captura-sala-pruebas-jefe.png (el
# antidisturbios quieto, con sus avisos) y captura-sala-pruebas-sin-ayudas.png (lo mismo, sin avisos ni alcance)
func probar_sala_pruebas() -> void:
	var real: int = Guardado.cargar().baul_equipo.size()
	johnny.position += Vector2(60, -40)
	var desde: Vector2 = johnny.position
	var de: int = aqui
	await pulsar_y_esperar(KEY_F9)
	await get_tree().create_timer(0.3).timeout
	var esperado := (Armas.DATOS.size() + Lanzables.DATOS.size()) * Armas.CALIDADES.size()
	print("Sala de pruebas: en «%s» (esperado: armas) · baúl %s (esperado: true) · en el baúl %d cosas (esperado: %d)" % [
		planta.sitios[aqui].tipo, mapa.baul != null, Guardado.cargar().baul_equipo.size(), esperado])
	# un atajo nada más entrar, sin haber abierto el panel (Mayús + 1, la portera): antes fallaba
	var mayus_1 := InputEventKey.new()
	mayus_1.keycode = KEY_1
	mayus_1.shift_pressed = true
	mayus_1.pressed = true
	Input.parse_input_event(mayus_1)
	await get_tree().create_timer(0.2).timeout
	var portera: Node2D = null
	for z in get_tree().get_nodes_in_group("zombis"):
		if z.scene_file_path.get_file() == "portera.tscn":
			portera = z
	print("Atajo sin abrir el panel (Mayús + 1): portera %s (esperado: true)" % (portera != null))
	if portera:
		portera.queue_free()
		get_node("Pantalla/Jefa").hide()
	await pulsar_y_esperar(KEY_F10)
	await get_tree().create_timer(0.3).timeout
	print("Panel de pruebas: abierto %s, juego parado %s (esperado: true, true)" % [dev.panel.abierto(), get_tree().paused])
	Captura.foto("captura-sala-pruebas-panel.png")
	dev.panel.elegir("Johnny")
	pulsar_en_panel("Invencible")
	dev.panel.elegir("Enemigos")
	if not ModoDev.PANEL.quieto:
		pulsar_en_panel("Quieto")
	pulsar_en_panel("Antidisturbios")
	await get_tree().create_timer(0.2).timeout
	var jefe: Node2D = null
	for z in get_tree().get_nodes_in_group("zombis"):
		if z.scene_file_path.get_file() == "antidisturbios.tscn":
			jefe = z
	var sitio_jefe: Vector2 = jefe.global_position if jefe else Vector2.ZERO
	await get_tree().create_timer(3.0).timeout
	print("Jefe del panel: ha salido %s, el panel se ha cerrado %s · quieto: se ha movido %d (esperado: true, true, 0) · Johnny invencible, vida %d de %d" % [
		jefe != null, not dev.panel.abierto(), roundi(jefe.global_position.distance_to(sitio_jefe)) if jefe else -1,
		johnny.vida, johnny.stats.vida_max])
	Captura.foto("captura-sala-pruebas-jefe.png")
	dev.abrir_panel()
	dev.panel.elegir("Pruebas")
	pulsar_en_panel("Avisos de los jefes")
	pulsar_en_panel("Alcance del arma")
	print("Ayudas apagadas: avisos %s, alcance %s (esperado: true, false)" % [Aviso.apagados, SalaArmas.ayudas.alcance])
	dev.panel.cerrar()
	await get_tree().create_timer(1.0).timeout
	Captura.foto("captura-sala-pruebas-sin-ayudas.png")
	dev.abrir_panel()
	dev.panel.elegir("Pruebas")
	pulsar_en_panel("Avisos de los jefes")
	pulsar_en_panel("Alcance del arma")
	print("Ayudas encendidas: avisos %s, alcance %s (esperado: false, true)" % [Aviso.apagados, SalaArmas.ayudas.alcance])
	dev.panel.cerrar()
	# los atajos, con el panel cerrado: el 2, un zombi lento; Mayús + 7, el Glotón
	var antes := get_tree().get_nodes_in_group("zombis").size()
	for tecla in [[KEY_2, false], [KEY_7, true]]:
		var evento := InputEventKey.new()
		evento.keycode = tecla[0]
		evento.shift_pressed = tecla[1]
		evento.pressed = true
		Input.parse_input_event(evento)
		await get_tree().physics_frame
		evento = evento.duplicate()
		evento.pressed = false
		Input.parse_input_event(evento)
		await get_tree().create_timer(0.2).timeout
	var nuevos := get_tree().get_nodes_in_group("zombis").map(func(z): return z.scene_file_path.get_file().get_basename())
	print("Atajos (2 y Mayús + 7): %d nuevos, lento %s, Glotón %s (esperado: %d, true, true)" % [nuevos.size() - antes,
		"zombi_lento" in nuevos, "gloton" in nuevos, 1 + ModoDev.PANEL.cuantos])
	await get_tree().create_timer(0.5).timeout
	Captura.foto("captura-sala-pruebas-atajos.png")
	# los durmientes de la Sala de especímenes (7 dic), con sus botones de la pestaña «Zombis»
	for tipo in ["gigante", "engendro"]:
		dev.abrir_panel()
		dev.panel.elegir("Enemigos")
		pulsar_en_panel(ModoDev.PANEL.ZOMBIS[tipo])
		await get_tree().create_timer(0.3).timeout
	nuevos = get_tree().get_nodes_in_group("zombis").map(func(z): return z.scene_file_path.get_file().get_basename())
	print("Panel, Zombis: durmiente grande %s, engendro %s (esperado: true, true)" % ["zombi_gigante" in nuevos,
		"zombi_engendro" in nuevos])
	await get_tree().create_timer(0.5).timeout
	Captura.foto("captura-sala-pruebas-especimenes.png")
	dev.poner_letal(true)
	dev.objeto("botiquin", true)
	var con := mochila.size()
	await pulsar_y_esperar(KEY_F9)
	await get_tree().create_timer(0.3).timeout
	print("Fuera de la sala: invencible %s, un golpe mata %s, botiquín de más %s, partida de prueba %s (esperado: todo false)" % [
		johnny.invencible, johnny.golpe_letal, mochila.size() >= con, dev.activo])
	print("De vuelta: al mismo sitio %s, al mismo punto %s · el baúl de verdad, %d cosas (esperado: true, true, %d)" % [
		aqui == de, johnny.position.distance_to(desde) < 2.0, Guardado.cargar().baul_equipo.size(), real])
	get_tree().quit()


# Pulsa el botón del panel de pruebas que empieza por "texto"
# Con "--captura --reto-f9": el Reto del día de prueba desde el panel de F9 (ui/panel_dev.gd, garaje.gd:
# empezar_prueba). Primero, en la sala de pruebas, la pestaña «Viajar» con un botón por condición (foto
# captura-reto-f9-panel.png) y se pulsa «Reto: sin curas». La partida vuelve a empezar en el garaje: que la condición es
# la elegida, que el intento de hoy se ha gastado solo en el guardado de mentira (no en el archivo) y que este lleva una
# partida más que el archivo (foto captura-reto-f9-garaje.png). Y lo que hace el menú al volver: el guardado de
# mentira, fuera. Se cierra
func probar_reto_f9() -> void:
	if not Garaje.prueba:   # 1.ª parte: la partida normal, hasta pulsar el botón
		await pulsar_y_esperar(KEY_F9)
		await get_tree().create_timer(0.3).timeout
		await pulsar_y_esperar(KEY_F10)
		dev.panel.elegir("Viajar")
		await get_tree().create_timer(0.2).timeout
		var retos: Array = dev.panel.botones.filter(func(b): return b.text.begins_with("Reto"))
		print("Reto F9 · botones del reto en «Viajar»: %d (esperado: %d) · el de hoy: %s" % [retos.size(),
			Garaje.CONDICIONES.size(), retos.filter(func(b): return b.text.ends_with("(hoy)")).map(func(b): return b.text)])
		Captura.foto("captura-reto-f9-panel.png")
		pulsar_en_panel("Reto: sin curas")
		return
	# 2.ª parte: ya en el garaje de prueba
	await get_tree().create_timer(0.6).timeout
	var archivo := Guardado.cargar_archivo()
	var memoria := Guardado.cargar()
	print("Reto F9 · garaje: sitio «%s» (esperado: garaje) · condición %s (esperado: curas) · gastado hoy en la memoria %s (esperado: true) y en el archivo %s (esperado: false, si no se jugó hoy el de verdad) · partidas: memoria %d, archivo %d (esperado: una más en la memoria)" % [
		planta.sitios[aqui].tipo, Garaje.condicion, Garaje.jugado(memoria, edificio), Garaje.jugado(archivo, edificio),
		memoria.partidas, archivo.partidas])
	Captura.foto("captura-reto-f9-garaje.png")
	# lo que hace el menú al volver (menu_principal.gd, _ready). No se va de verdad: en las pruebas, el menú empezaría
	# otra partida, y esta prueba otra vez
	Garaje.quitar()
	print("Reto F9 · al volver al menú: reto de prueba %s, guardado de mentira vacío %s, partidas %d = archivo %d (esperado: false, true, iguales)" % [
		Garaje.prueba, Guardado.en_memoria.is_empty(), Guardado.cargar().partidas, archivo.partidas])
	get_tree().quit()


# Con "--captura --guardia-f9": el jefe de seguridad desde el panel de F9 (pestaña Jefes; el dueño lo echó de menos el
# 19 nov): sale con su ronda y, al ver a Johnny, ruge y llama a sus guardias, como en el pasillo (captura-guardia-f9.png;
# antes, de cerca al lado de Johnny: captura-guardia-f9-cerca.png)
func probar_guardia_f9() -> void:
	await pulsar_y_esperar(KEY_F9)
	await get_tree().create_timer(0.3).timeout
	await pulsar_y_esperar(KEY_F10)
	await get_tree().create_timer(0.3).timeout
	dev.panel.elegir("Johnny")
	pulsar_en_panel("Invencible")
	dev.panel.elegir("Enemigos")
	pulsar_en_panel("Jefe de seguridad")
	await get_tree().create_timer(0.3).timeout
	var guardia: Node2D = null
	for z in get_tree().get_nodes_in_group("zombis"):
		if z.scene_file_path.get_file() == "zombi_guardia.tscn":
			guardia = z
	print("Jefe de seguridad desde F9: sale %s · puntas de su ronda %d (esperado: true, 2)" % [
		guardia != null, guardia.puntas.size() if guardia else 0])
	if guardia == null:
		return
	# de cerca, al lado de Johnny y sin las líneas de ayuda: su dibujo con el contorno negro cerrado (19 nov)
	if not SalaArmas.escondido:
		await pulsar_y_esperar(KEY_MINUS)
	guardia.global_position = johnny.global_position + Vector2(-110, 0)
	await get_tree().create_timer(0.15).timeout
	Captura.foto("captura-guardia-f9-cerca.png")
	guardia.rugir_ya = true   # (que ruja ya, como si le hubieran dado)
	await get_tree().create_timer(2.0).timeout
	var vigilantes := 0
	for z in get_tree().get_nodes_in_group("zombis"):
		if z.scene_file_path.get_file() == "zombi_vigilante.tscn":
			vigilantes += 1
	print("Jefe de seguridad desde F9: ha rugido %s · guardias que llama %d (esperado: true, %d)" % [
		guardia.alerta, vigilantes, guardias_del_rugido()])
	Captura.foto("captura-guardia-f9.png")


func pulsar_en_panel(texto: String) -> void:
	for b in dev.panel.botones:
		if b.text.begins_with(texto) or b.text.ends_with("· " + texto):
			b.pressed.emit()
			return
	print("ERROR: en el panel no está el botón «%s»" % texto)


# Con "--captura --sensacion": que golpear se note (el parón de Temblor.parar y los sonidos que cambian de Sonido.tocar),
# en la sala de pruebas con zombis lentos. Cada línea dice lo esperado. Cuenta: lo que dura el parón de un golpe que
# acierta con cada arma de cuerpo a cuerpo (su "parada"), uno que mata, el golpe de gracia, uno que no acierta (ninguno),
# que dos golpes seguidos no se suman, el respiro tras un parón, que la pausa lo corta, el de una explosión que pilla a
# alguien (y el de una que no, ninguno) y el de cuando le hacen daño a Johnny; y, como va sin sonido, el tono y el
# volumen de cada efecto al sonar varias veces: los que cambian (golpe, porrazo),
# los fijos (el clic y comprar) y las versiones grabadas (3 de la pistola, que lleva ruido; 1 del golpe). Foto:
# captura-sensacion.png (el golpe del bate en pleno parón). Se cierra
func probar_sensacion() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no le tape en la foto)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	johnny.modo = "quieto"
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.direccion = "n"
	johnny.get_node("Camara").reset_smoothing()
	johnny.stats.critico = 0.0   # (sin críticos al azar)
	johnny.invulnerable = 1000.0   # (que los zombis no le peguen: su parón se mezclaría con el de los golpes)
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	# lo que dura el parón que hay ahora, en milisegundos (0: ninguno)
	var paron := func() -> int: return Temblor.hasta - Temblor.empezo if Temblor.hasta > 0 else 0

	# 1) un golpe que acierta con cada arma, uno que mata (el bate) y el golpe de gracia (el bate Épico)
	var duran := []
	for prueba in ["cuchillo", "fregona", "bate", "mata", "gracia"]:
		await sin_paron()
		en_la_mano("bate" if prueba in ["mata", "gracia"] else prueba, 3 if prueba == "gracia" else 0)
		johnny.gracia = Armas.TRUCO.gracia - 1   # (el siguiente golpe de un arma Épica es el de gracia)
		var z: Array = zombis_de_prueba([Vector2(0, -50)])
		if prueba == "mata":
			z[0].vida = 1
		await get_tree().create_timer(0.1).timeout
		if prueba == "bate":
			johnny.invulnerable = 0.0   # (sin parpadear en la foto; con el juego parado, nadie le pega)
		johnny.golpear(-PI / 2)
		duran.append(paron.call())
		if prueba == "bate":
			await get_tree().process_frame
			await get_tree().process_frame
			Captura.foto("captura-sensacion.png")
			johnny.invulnerable = 1000.0
	print("Parón al acertar: cuchillo, fregona, bate, bate que mata y golpe de gracia %s ms (esperado: [30, 50, 70, 100, 120])" % [duran])

	# 2) uno que no acierta (de espaldas al zombi), dos seguidos, el respiro y la pausa
	await sin_paron()
	en_la_mano("fregona")
	var zombi: Node2D = zombis_de_prueba([Vector2(0, -50)])[0]
	var acertar := func() -> void:   # (el golpe anterior lo ha echado para atrás: vuelta a su sitio y a pegarle)
		zombi.position = johnny.position + Vector2(0, -50)
		johnny.golpear(-PI / 2)
	await get_tree().create_timer(0.1).timeout
	johnny.golpear(PI / 2)
	var falla: int = paron.call()
	acertar.call()
	var lento := Engine.time_scale
	acertar.call()
	print("Sin acertar: parón %d ms (esperado: 0) · al acertar, el juego va a x%s (esperado: x0.03) · dos golpes seguidos: %d ms (esperado: 50, no se suman)" % [
		falla, lento, paron.call()])
	await sin_paron(false)
	acertar.call()
	var en_respiro: int = paron.call()
	await get_tree().create_timer(0.2).timeout
	acertar.call()
	print("Justo al acabar el parón, otro golpe: %d ms (esperado: 0, es el respiro) · un rato después: %d ms (esperado: 50)" % [
		en_respiro, paron.call()])
	get_tree().paused = true
	await get_tree().process_frame
	await get_tree().process_frame
	var cortado := Temblor.hasta == 0 and Engine.time_scale == 1.0
	await get_tree().create_timer(0.3).timeout
	Temblor.parar(0.05)
	print("Con la pausa: el parón se corta %s (esperado: true) · en pausa no empieza otro: %s (esperado: true)" % [
		cortado, Temblor.hasta == 0 and Engine.time_scale == 1.0])
	get_tree().paused = false

	# 3) una explosión junto a un zombi y otra sin nadie, lejos de Johnny; y cuando le hacen daño a él
	var explota := []
	for junto in [true, false]:
		await sin_paron()
		zombis_de_prueba([Vector2(300, -150)])
		var explosion: Node2D = load("res://escenas/armas/explosion.tscn").instantiate()
		explosion.position = johnny.position + (Vector2(330, -150) if junto else Vector2(-400, -150))
		mapa.add_child(explosion)
		explota.append(paron.call())
	await sin_paron()
	zombis_de_prueba([])
	johnny.invulnerable = 0.0
	johnny.recibir_dano(1)
	var herido: int = paron.call()
	johnny.invulnerable = 1000.0
	print("Explosión que pilla a un zombi, y sin nadie: %s ms (esperado: [60, 0]) · le hacen daño a Johnny: %d ms (esperado: 60)" % [
		explota, herido])

	# 4) los sonidos: el tono (pitch_scale) y el volumen de la voz por la que suena cada vez (sin el "hueco")
	var tonos := func(nombre: String) -> Array:
		var lista := []
		for i in 6:
			Sonido.ultimo.erase(nombre)
			Sonido.tocar(nombre)
			var v: AudioStreamPlayer = Sonido.voces[(Sonido.siguiente + Sonido.VOCES - 1) % Sonido.VOCES]
			lista.append([snappedf(v.pitch_scale, 0.001), snappedf(v.volume_db, 0.1)])
		return lista
	var dentro := func(lista: Array, tono: float) -> bool:
		return lista.all(func(t): return absf(t[0] - 1.0) <= tono + 0.0001 and absf(t[1]) <= Sonido.VOLUMEN + 0.01) \
			and lista.any(func(t): return t[0] != lista[0][0])
	for nombre in ["golpe", "porrazo"]:
		var lista: Array = tonos.call(nombre)
		print("Tono y volumen de «%s»: %s · cambian, entre 0.94 y 1.06 y ±1.5 dB: %s (esperado: true)" % [nombre, lista, dentro.call(lista, Sonido.TONO)])
	for nombre in ["click", "compra"]:
		var lista: Array = tonos.call(nombre)
		print("Tono y volumen de «%s»: %s · siempre igual: %s (esperado: true)" % [nombre, lista[0],
			lista.all(func(t): return t == [1.0, 0.0])])
	for i in 5:
		Sonido.ultimo.erase("pistola_seca")
		Sonido.tocar("pistola_seca")
	print("Versiones grabadas: pistola %d, golpe %d (esperado: 3, 1)" % [Sonido.grabados.pistola_seca.size(), Sonido.grabados.golpe.size()])
	get_tree().quit()


# Con "--captura --temblor": el ajuste «Temblor» de Opciones (pestaña General, botón Pantalla). Cuenta: que el botón pasa de
# Normal a Suave, a No y vuelve a Normal, y que cada paso se guarda (1, 0,5 y 0); y, con cada valor, cuánto
# tiembla la cámara con un temblor de 10 y cuánto dura el parón de un golpe de 0,1 s (Temblor.temblar y Temblor.parar:
# 10 y 100 ms, 5 y 50 ms, 0 y ninguno). Foto: captura-temblor-opciones.png (con «No»). Se cierra
func probar_temblor() -> void:
	var o := Opciones.abrir(self, null, johnny)
	await get_tree().process_frame
	o.ver("pantalla")   # (desde el 8 nov, tras el botón Pantalla de General)
	await get_tree().process_frame
	var boton: Button = null
	for b in o.contenido.get_children():
		if b is Button and not b.is_queued_for_deletion() and b.text.begins_with(Idioma.t("Temblor")):
			boton = b
	if boton == null:
		print("ERROR: en Opciones no está el botón del temblor de pantalla")
		get_tree().quit()
		return
	var pasos := []
	for i in 4:   # Normal -> Suave -> No -> Normal
		if i > 0:
			boton.pressed.emit()
		pasos.append([boton.text, Guardado.cargar().ajustes.temblor])
		if i == 2:
			await get_tree().process_frame
			Captura.foto("captura-temblor-opciones.png")
	print("El botón al pulsarlo: %s (esperado: Normal 1, Suave 0.5, No 0, Normal 1)" % [pasos])
	o.cerrar()
	# en el móvil, General lleva cuatro filas más: que la pantalla de Opciones siga cabiendo en los 640 de alto
	Tactil.activo = true
	var movil := Opciones.abrir(self, null, johnny)
	await get_tree().process_frame
	await get_tree().process_frame
	var alto: float = movil.fondo.get_child(0).get_child(0).size.y
	Captura.foto("captura-temblor-movil.png")
	print("En el móvil el panel de Opciones mide %d de alto (esperado: 640 como mucho)" % roundi(alto))
	movil.cerrar()
	Tactil.activo = false
	for escala in [1.0, 0.5, 0.0]:
		Guardado.cambiar(func(g): g.ajustes.temblor = escala)
		Temblor.cantidad = 0.0
		Temblor.terminar_paron()
		Temblor.acabo = -Temblor.RESPIRO   # (sin el respiro de un parón anterior)
		Temblor.temblar(10.0)
		Temblor.parar(0.1)
		print("Con el temblor a %s: la cámara tiembla %s (esperado: %s) · el parón dura %d ms (esperado: %d)" % [
			escala, Temblor.cantidad, 10.0 * escala, Temblor.hasta - Temblor.empezo if Temblor.hasta > 0 else 0, roundi(100.0 * escala)])
	Temblor.cantidad = 0.0
	Temblor.terminar_paron()
	Guardado.cambiar(func(g): g.ajustes.temblor = 1.0)
	get_tree().quit()


# Le pone a Johnny en la mano esa arma de cuerpo a cuerpo (llevar_arma solo la deja de repuesto si ya la llevaba)
func en_la_mano(id: String, calidad := 0) -> void:
	llevar_arma(id, calidad)
	johnny.coger(id)
	if johnny.arma().nombre != Armas.datos(id).nombre:
		print("ERROR: Johnny no lleva en la mano %s sino %s" % [id, johnny.arma().nombre])


# Espera a que no haya parón y, si "respiro", a que pase también su respiro (Temblor.RESPIRO), para empezar limpio
func sin_paron(respiro := true) -> void:
	while Temblor.hasta > 0:
		await get_tree().process_frame
	if respiro:
		await get_tree().create_timer(Temblor.RESPIRO / 1000.0 + 0.05).timeout


# Con "--captura --musica": la música por capas (Sonido.musica y sus MOMENTOS), en la sala de pruebas con zombis lentos
# que no le hacen nada a Johnny. Como va sin sonido, cada línea dice qué canción suena y qué capas se oyen, con lo
# esperado: explorando los Apartamentos sin zombis despiertos, con uno (entra el ritmo), recién quitado (el ritmo aguanta)
# y al rato (se va); la horda con pocos y con MUCHOS (entra la melodía), y que la canción de antes se ha parado; la del
# jefe antes y después de salir él (entra la capa intensa); que las capas van a la par; las de explorar el Centro
# comercial y Torre Velaria (con su capa de ritmo, y que se sueltan las que ya no tocan); la del menú principal, y que
# al apagarla se para todo. Tarda un minuto. Se cierra
func probar_musica() -> void:
	await pulsar_y_esperar(KEY_F9)
	for n in mapa.get_children():
		if n is SalaArmas:
			n.diana.remove_from_group("zombis")   # (la diana no es un zombi que cuente)
	for a in get_tree().get_nodes_in_group("aliados"):   # (el que le acompaña, quieto)
		a.process_mode = Node.PROCESS_MODE_DISABLED
	johnny.modo = "quieto"
	johnny.invulnerable = 1000.0
	var dice := func(que: String, esperado: String) -> void:
		print("Música, %s: %s %s (esperado: %s)" % [que, Sonido.cancion, Sonido.capas_sonando(), esperado])
	var poner := func(cuantos: int) -> void:   # (deja tantos zombis despiertos alrededor de Johnny; 0, ninguno)
		var donde := []
		for i in cuantos:
			donde.append(Vector2.from_angle(TAU * i / cuantos) * 120.0)
		zombis_de_prueba(donde)
	# dónde va cada capa de la canción, leídas todas a la vez (con el candado, el sonido no avanza entre una y otra)
	var donde_va := func(cancion: String) -> Array:
		AudioServer.lock()
		var pos: Array = Sonido.capas[cancion].values().map(func(r: AudioStreamPlayer): return r.get_playback_position())
		AudioServer.unlock()
		return pos
	var sube := Sonido.MIRAR + Sonido.SUBE + 0.3   # lo que tarda como mucho en entrar una capa

	poner.call(0)
	Sonido.musica("")
	await get_tree().create_timer(2.0).timeout
	Sonido.musica("menu")
	await get_tree().create_timer(Sonido.FUNDIDO + 0.5).timeout
	dice.call("explorando sin zombis despiertos", "planta-por-planta [base]")
	poner.call(1)
	await get_tree().create_timer(sube).timeout
	dice.call("con un zombi despierto", "planta-por-planta [base, ritmo]")
	poner.call(0)
	await get_tree().create_timer(2.0).timeout
	dice.call("recién quitado el zombi", "el ritmo aguanta: planta-por-planta [base, ritmo]")
	await get_tree().create_timer(Sonido.ESPERA + Sonido.BAJA).timeout
	dice.call("al rato", "planta-por-planta [base]")

	poner.call(2)
	Sonido.musica("horda")
	await get_tree().create_timer(Sonido.FUNDIDO + 0.5).timeout
	dice.call("horda con 2 zombis", "turno-de-noche [base]")
	var parada: bool = Sonido.capas["planta-por-planta"].values().all(func(r: AudioStreamPlayer): return not r.playing)
	print("Música, la canción de antes se ha parado: %s (esperado: true)" % parada)
	poner.call(Sonido.MUCHOS)
	await get_tree().create_timer(sube).timeout
	dice.call("horda con %d zombis" % Sonido.MUCHOS, "turno-de-noche [base, melodia]")

	poner.call(0)
	Sonido.musica("jefe")
	await get_tree().create_timer(Sonido.FUNDIDO + 0.5).timeout
	dice.call("en la sala del jefe, antes de que salga", "jefe-de-planta [base]")
	poner.call(1)
	await get_tree().create_timer(sube).timeout
	dice.call("ha salido el jefe", "jefe-de-planta [base, intensa]")
	var pos: Array = donde_va.call("jefe-de-planta")
	print("Música, las capas van a la par: se llevan %d ms (esperado: 0)" % roundi((pos.max() - pos.min()) * 1000.0))

	# Las de explorar de cada edificio (Sonido.EXPLORAR): "menu" pone la del edificio de la partida
	poner.call(0)
	Sonido.edificio = "centro"
	Sonido.musica("menu")
	await get_tree().create_timer(Sonido.FUNDIDO + 0.5).timeout
	dice.call("explorando el centro comercial", "ultimas-rebajas [base]")
	poner.call(1)
	await get_tree().create_timer(sube).timeout
	dice.call("en el centro comercial con un zombi despierto", "ultimas-rebajas [base, ritmo]")
	poner.call(0)
	print("Música, soltadas la de los Apartamentos y la del jefe en el centro comercial: %s (esperado: true)" % (
		not Sonido.capas.has("planta-por-planta") and not Sonido.capas.has("jefe-de-planta")))
	Sonido.edificio = "torre"
	Sonido.musica("horda")
	await get_tree().create_timer(Sonido.FUNDIDO + 0.5).timeout
	Sonido.musica("menu")
	await get_tree().create_timer(Sonido.FUNDIDO + 0.5).timeout
	dice.call("explorando Torre Velaria, después de una horda", "junta-de-accionistas [base]")
	print("Música, canciones guardadas en Torre Velaria: %s (esperado: [turno-de-noche, junta-de-accionistas])" % [
		Sonido.capas.keys()])
	Sonido.edificio = ""
	Sonido.musica("menu")
	await get_tree().create_timer(Sonido.FUNDIDO + 0.5).timeout
	dice.call("en el menú principal", "sin-luz [base]")
	Sonido.edificio = "apartamentos"

	Sonido.musica("")
	await get_tree().create_timer(2.0).timeout
	var suena := []
	for cancion in Sonido.capas:
		for capa in Sonido.capas[cancion]:
			if Sonido.capas[cancion][capa].playing:
				suena.append("%s-%s" % [cancion, capa])
	print("Música, apagada: siguen sonando %s (esperado: [])" % [suena])
	get_tree().quit()


# Con "--captura --molotov-carga" (y "--zombis N": 12 si no se dice): lo que tarda cada fotograma cuando cae un molotov en
# medio de N zombis (F17), dos veces, para separar lo que cuesta la primera (lo que se prepara al usarlo por primera vez)
# de lo que cuesta siempre. Dice el peor fotograma, los que pasan de 25 ms y, de esos, cuánto se va en scripts y física; lo
# que falte hasta el total es dibujar. Se puede correr en la web (docs/WEB.md). Se cierra sola
func probar_molotov_carga() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	johnny.invencible = true
	johnny.modo = "quieto"
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.get_node("Camara").reset_smoothing()
	var cuantos := int(Captura.dato("--zombis", "12"))
	for ronda in 2:
		var centro: Vector2 = johnny.global_position + Vector2(0, -200)
		var lado := ceili(sqrt(cuantos))
		for i in cuantos:
			var z: Node2D = meter_zombi("normal", centro + Vector2((i % lado - lado / 2.0) * 36.0, (floori(float(i) / lado) - lado / 2.0) * 26.0))
			z.dormido = false
			z.espabilando = 0.0
		await get_tree().create_timer(0.8).timeout
		var base := []
		for _i in 30:
			var a := Time.get_ticks_usec()
			await get_tree().process_frame
			base.append((Time.get_ticks_usec() - a) / 1000.0)
		base.sort()
		var p: Node2D = Lanzables.PROYECTIL.instantiate()
		p.tipo = "molotov"
		p.desde = johnny.global_position
		p.alto_salida = 20.0
		p.hasta = centro
		johnny.get_parent().add_child(p)
		var peor := 0.0
		var total := 0.0
		var lentos := []
		var empezo := Time.get_ticks_usec()
		while Time.get_ticks_usec() - empezo < 3000000:
			var a := Time.get_ticks_usec()
			await get_tree().process_frame
			var ms := (Time.get_ticks_usec() - a) / 1000.0
			peor = maxf(peor, ms)
			if ms >= 25.0:
				total += ms
				lentos.append("%.0f@%.2fs(sc%.0f fis%.0f dib%d)" % [ms, (Time.get_ticks_usec() - empezo) / 1000000.0,
					Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
					Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
					RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		print("Molotov carga · ronda %d · %d zombis · normal %.1f ms · peor %.0f ms · %d lentos, %.2f s en total · página %s" % [
			ronda + 1, cuantos, base[15], peor, lentos.size(), total / 1000.0, Lentos.visibilidad()])
		print("Molotov carga · lentos: ", " ".join(lentos.slice(0, 24)))
		print("Molotov carga · hojas leídas de la tarjeta gráfica: %d · dibujos tendidos: %d (cada uno se mira una vez)" % [
			Quemado.hojas.size(), Quemado.tendidos.size()])
		Captura.foto("captura-molotov-carga-%d.png" % (ronda + 1))
		for z in get_tree().get_nodes_in_group("zombis"):
			if z.get("diana") != true:
				z.queue_free()
		await get_tree().create_timer(0.5).timeout
	get_tree().quit()


# Con "--captura --granada-pared": las granadas chocan con las paredes (F20). En la sala de pruebas, contra su pared de la
# derecha: la granada, la atraedora y la congeladora explotan de este lado y no le dan al zombi de lejos del otro, y las
# granaditas de la Épica tampoco pasan. De control, lo mismo en campo abierto y por encima de un mueble: caen en el mismo
# sitio. El molotov se rompe contra la pared, de este lado. Y lanzar de un toque: nada apunta a un zombi tras la pared. La explosión tampoco pasa la
# pared: junto a ella, ni daña ni congela a los zombis ni daña a Johnny al otro lado, pero sí a la misma distancia a este, y
# los muebles no la paran; la del dinamitero, tampoco la pasa (captura-granada-pared.png: la granada parada de este lado).
# Y lo demás (10 nov), con un tabique fino: ni el golpe de la fregona, ni el barrido de Ninja, ni el rayo que salta, ni
# el estallido de la Épica especial, ni el fuego del molotov le dan al de detrás. Cada línea dice lo esperado. Se cierra
func probar_granada_pared() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:   # ni el panel de daño ni las líneas
		await pulsar_y_esperar(KEY_MINUS)
	johnny.invencible = true
	johnny.modo = "quieto"
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	# dónde está la pared de la derecha, de un borde al otro (como en --golpes-pared)
	var espacio: PhysicsDirectSpaceState2D = johnny.get_world_2d().direct_space_state
	var y: float = sala.diana.global_position.y + 40.0
	var x0: float = sala.diana.global_position.x
	var pared_izq: float = espacio.intersect_ray(PhysicsRayQueryParameters2D.create(Vector2(x0 + 300, y), Vector2(x0 + 900, y), 1)).position.x
	var pared_der: float = espacio.intersect_ray(PhysicsRayQueryParameters2D.create(Vector2(x0 + 900, y), Vector2(x0 + 300, y), 1)).position.x
	var sitio := Vector2(pared_izq - 60.0, y)
	var tras_pared := Vector2(pared_der + 100.0, y)
	var abierto := sitio - Vector2(tras_pared.x - sitio.x, 0.0)   # la misma distancia, hacia el otro lado
	print("Pared de %d a %d · Johnny en %d · se lanza a %d de distancia" % [pared_izq, pared_der, sitio.x, tras_pared.x - sitio.x])

	for clave in ["granada", "atraedora", "congeladora"]:
		var detras := zombi_quieto(tras_pared)
		var en: Vector2 = await lanzar_y_esperar(clave, sitio, tras_pared, "captura-granada-pared.png" if clave == "granada" else "")
		print("«%s» contra la pared: explota en x %d, de este lado %s (esperado: true) · al zombi de donde se apuntaba le quita %d (esperado: 0)" % [
			clave, en.x, en.x < pared_izq, 500 - detras.vida])
		zombis_de_prueba([])
		var delante := zombi_quieto(abierto)
		var libre: Vector2 = await lanzar_y_esperar(clave, sitio, abierto)
		print("«%s» en campo abierto: explota en (%.2f, %.2f), %d más allá de donde se apuntaba · al zombi de allí le quita %d (esperado: más de 0)" % [
			clave, libre.x, libre.y, abierto.x - libre.x, 500 - delante.vida])
		zombis_de_prueba([])

	# el molotov tampoco vuela por encima de la pared (hay techo, 10 nov): se rompe contra ella, de este lado
	var quemable := zombi_quieto(tras_pared)
	await get_tree().create_timer(0.4).timeout
	johnny.global_position = sitio
	lanzables.poner("molotov", 2)
	lanzables.tipo = "molotov"
	lanzables.lanzar(tras_pared)
	var botella: Node2D = johnny.get_parent().get_children().filter(func(n): return n.get_script() != null and n.get_script().resource_path.ends_with("proyectil.gd")).back()
	var rota := botella.global_position
	while is_instance_valid(botella):
		rota = botella.global_position
		await get_tree().physics_frame
	await get_tree().create_timer(1.0).timeout   # (que arda un rato su charco)
	print("«molotov» contra la pared: se rompe en x %d, de este lado %s (esperado: true) · al zombi de donde se apuntaba le quita %d (esperado: 0)" % [
		rota.x, rota.x < pared_izq, 500 - quemable.vida])
	zombis_de_prueba([])
	# y lo que lanzan los zombis y los jefes, igual: el moco del venenoso y la sartén del cocinero (con su marca)
	for tipo_lanzado in ["veneno", "sarten"]:
		var lanzado: Node2D = Lanzables.PROYECTIL.instantiate()
		lanzado.tipo = tipo_lanzado
		lanzado.desde = sitio
		lanzado.hasta = tras_pared
		johnny.get_parent().add_child(lanzado)
		var cae := lanzado.global_position
		while is_instance_valid(lanzado):
			cae = lanzado.global_position
			await get_tree().physics_frame
		var charco_x := -INF
		for c in get_tree().get_nodes_in_group("charcos"):
			charco_x = maxf(charco_x, c.global_position.x)
		print("«%s» de un zombi contra la pared: cae en x %d y su charco en x %d, de este lado %s (esperado: true)" % [
			tipo_lanzado, cae.x, charco_x, cae.x < pared_izq and charco_x < pared_izq])
		for c in get_tree().get_nodes_in_group("charcos"):
			c.queue_free()

	# la explosión estalla a 30 de la pared: a la misma distancia, tras la pared no llega y a este lado sí
	var junto := Vector2(pared_izq - 30.0, y)
	var tras_muro := Vector2(pared_der + 16.0, y)
	var a_este_lado := junto + Vector2(junto.x - tras_muro.x, 0.0)
	for clave in ["granada", "atraedora", "congeladora"]:
		var tapado := zombi_quieto(tras_muro)
		var libre := zombi_quieto(a_este_lado)
		await explotar_en(clave, junto)
		print("Explosión de «%s» junto a la pared, a %d de los dos: al zombi tras la pared le quita %d (esperado: 0) y al de este lado %d (esperado: más de 0)" % [
			clave, junto.distance_to(tras_muro), 500 - tapado.vida, 500 - libre.vida])
		if clave == "congeladora":
			print("Congelados: el de tras la pared %.1f s (esperado: 0) y el de este lado %.1f s (esperado: más de 0)" % [tapado.aturdido, libre.aturdido])
		zombis_de_prueba([])
	# a Johnny, igual
	johnny.invencible = false
	for caso in [[tras_muro, "tras la pared", "0"], [a_este_lado, "a este lado", "más de 0"]]:
		johnny.global_position = caso[0]
		johnny.vida = 100
		johnny.escudo = 0.0
		johnny.invulnerable = 0.0
		johnny.esquiva_t = 0.0
		johnny.estados.clear()   # (sin el fuego que lleve encima de lo de antes: solo cuenta la explosión)
		johnny.pisando.clear()
		await explotar_en("granada", junto)
		print("Johnny %s: pierde %d (esperado: %s)" % [caso[1], 100 - johnny.vida, caso[2]])
	johnny.invencible = true
	johnny.vida = johnny.stats.vida_max
	# la del zombi explosivo (y la de Mezcla explosiva, la misma sin dañar a Johnny) tampoco la pasa, desde el 10 nov
	var tras_explosivo := zombi_quieto(tras_muro)
	var bum: Node2D = load("res://escenas/armas/explosion.tscn").instantiate()
	bum.radio = 120.0
	bum.position = junto
	johnny.get_parent().add_child(bum)
	print("Explosión de otro (la del dinamitero), tras la pared: le quita %d (esperado: 0)" % (500 - tras_explosivo.vida))
	zombis_de_prueba([])

	# lo demás tampoco pasa las paredes (10 nov). Con un tabique fino en medio del campo abierto (cuenta como pared: no
	# es un mueble), un zombi a cada lado a la misma distancia: al de detrás no le llega y al de este lado sí
	var tabique := StaticBody2D.new()
	var lado := CollisionShape2D.new()
	lado.shape = RectangleShape2D.new()
	lado.shape.size = Vector2(8, 240)
	tabique.add_child(lado)
	tabique.position = Vector2(sitio.x - 150.0, y)
	mapa.add_child(tabique)
	await get_tree().physics_frame
	var tx := tabique.position.x
	johnny.set_physics_process(false)   # (que el tabique no lo aparte: se queda donde se le pone)
	johnny.global_position = Vector2(tx - 24.0, y)
	if johnny.mano != "cuerpo":
		johnny.cambiar_mano()
	var pares := func(caso: String, detras_x: float, delante_x: float, golpe: Callable) -> void:
		var tapado2 := zombi_quieto(Vector2(tx + detras_x, y))
		var libre2 := zombi_quieto(Vector2(tx + delante_x, y))
		await golpe.call()
		await get_tree().create_timer(0.5).timeout
		var pierde := func(z): return 500 if not is_instance_valid(z) else 500 - maxi(z.vida, 0)
		print("%s con un tabique: al de detrás le quita %d (esperado: 0) y al de este lado %d (esperado: más de 0)" % [
			caso, pierde.call(tapado2), pierde.call(libre2)])
		zombis_de_prueba([])
	await pares.call("Golpe de la fregona (a cada lado)", 24.0, -72.0, func():
		johnny.golpear(0.0)
		johnny.golpear(PI))
	await pares.call("Barrido de Ninja", 24.0, -72.0, func(): johnny.golpe_ninja())
	# (el rayo sale de un zombi pegado al tabique: el de detrás le queda más cerca que el de este lado)
	await pares.call("Rayo que salta (descarga)", 24.0, -80.0, func():
		ArmasCreadas.descarga(zombi_quieto(Vector2(tx - 16.0, y)), 20.0, 0.3))
	await pares.call("Estallido de la Épica especial (calambre)", 24.0, -56.0, func():
		ArmasCreadas.estallido(zombi_quieto(Vector2(tx - 16.0, y)), "chispa", 20.0))
	await pares.call("Fuego del molotov al romperse", 30.0, -50.0, func():
		var p: Node2D = Lanzables.PROYECTIL.instantiate()
		p.tipo = "molotov"
		p.desde = Vector2(tx - 10.0, y)
		p.hasta = p.desde
		johnny.get_parent().add_child(p)
		while is_instance_valid(p):
			await get_tree().physics_frame)
	tabique.queue_free()
	johnny.set_physics_process(true)

	# un mueble en medio: se vuela por encima, así que la granada cae igual que en campo abierto
	var mueble := StaticBody2D.new()
	mueble.add_to_group("muebles")
	var forma := CollisionShape2D.new()
	forma.shape = RectangleShape2D.new()
	forma.shape.size = Vector2(40, 40)
	mueble.add_child(forma)
	mueble.position = sitio + Vector2(-90, 0)
	mapa.add_child(mueble)
	var por_encima: Vector2 = await lanzar_y_esperar("granada", sitio, abierto)
	print("Por encima de un mueble: explota en (%.2f, %.2f) (esperado: lo mismo que en campo abierto)" % [por_encima.x, por_encima.y])
	var tras_mueble := zombi_quieto(mueble.position + Vector2(-60, 0))
	await explotar_en("granada", mueble.position + Vector2(60, 0))
	print("Explosión con el mueble en medio: al zombi de detrás le quita %d (esperado: más de 0, los muebles no la paran)" % (500 - tras_mueble.vida))
	zombis_de_prueba([])
	mueble.queue_free()

	# las granaditas de la Épica (8, para que salgan hacia todos lados)
	var grande: Vector2 = await lanzar_y_esperar("granada:3", sitio, tras_pared, "", 8)
	var mas_lejos := -INF
	for _i in 90:
		await get_tree().physics_frame
		for n in johnny.get_parent().get_children():
			if n.get_script() == Lanzables.BOMBA and n.hija:
				mas_lejos = maxf(mas_lejos, n.global_position.x)
	print("Épica contra la pared: la grande explota en x %d, la granadita que más lejos llega en x %d (esperado: las dos, menos de %d)" % [
		grande.x, mas_lejos, pared_izq])

	# lanzar de un toque, sin apuntar (mas_cercano): a un zombi tras la pared no se le apunta con nada (el molotov, desde
	# el 10 nov, tampoco: ya no vuela por encima)
	johnny.global_position = sitio
	var detras := zombi_quieto(Vector2(pared_der + 40.0, y))
	var nombre := func(z: Node2D) -> String:
		return "nadie" if z == null else ("el de detrás" if z == detras else "el de este lado")
	var apunta := {}
	for clave in ["granada", "atraedora", "congeladora", "molotov"]:
		lanzables.tipo = clave
		apunta[clave] = nombre.call(lanzables.mas_cercano())
	print("De un toque, con un zombi tras la pared: %s (esperado: nadie, con los cuatro)" % apunta)
	zombi_quieto(sitio + Vector2(-200, 0))
	lanzables.tipo = "granada"
	print("De un toque, y con otro más lejos pero a este lado: la granada, a %s (esperado: el de este lado)" % nombre.call(lanzables.mas_cercano()))

	# el rebote cuando el rayo no dice hacia dónde mira la pared (granada.cara_de_la_pared): pegada a la pared de la
	# izquierda, yendo en diagonal hacia ella se da la vuelta solo de lado; alejándose, no choca: vuelve por donde iba
	var g: Node2D = Lanzables.BOMBA.new()
	g.tipo = "granada"
	g.desde = Vector2(pared_izq - 6.0, y)
	g.hasta = g.desde
	g.radio = Lanzables.DATOS.granada.radio
	g.dano_zombis = 0
	johnny.get_parent().add_child(g)
	g.set_physics_process(false)
	g.global_position = Vector2(pared_izq - 6.0, y)
	print("Rebote sin la cara de la pared: hacia ella en diagonal %s (esperado: (-1.0, 0.0)) · alejándose %s (esperado: (1.0, 0.0))" % [
		g.cara_de_la_pared(Vector2(8.0, 3.0)), g.cara_de_la_pared(Vector2(-8.0, 0.0))])
	g.queue_free()
	get_tree().quit()


# Con "--captura --efectos-pared": lo que se ve de cada efecto soltado pegado a la pared de la derecha de la sala de
# pruebas no se pinta encima de la pared ni al otro lado (10 nov). Una foto de cada uno en su mejor momento
# (captura-efectos-pared-<efecto>.png): la explosión, la quemadura que deja, la escarcha de la congeladora, los anillos
# de la atraedora, el molotov al romperse y su fuego, los charcos de veneno, lejía y ácido y la sangre de un zombi que
# muere ahí. Luego, contra la pared de arriba y la de abajo, una explosión y un charco y un molotov de verdad lanzado
# hacia el otro lado (captura-efectos-pared-<arriba|abajo>-molotov.png: se rompe de este lado y su fuego se ve, cortado
# en la pared de abajo y delante de la de arriba). Se cierra sola.
func probar_efectos_pared() -> void:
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
	johnny.invencible = true
	johnny.modo = "quieto"
	sala.diana.visible = false
	sala.diana.remove_from_group("zombis")
	var espacio: PhysicsDirectSpaceState2D = johnny.get_world_2d().direct_space_state
	var y: float = sala.diana.global_position.y + 40.0
	var x0: float = sala.diana.global_position.x
	var pared_izq: float = espacio.intersect_ray(PhysicsRayQueryParameters2D.create(Vector2(x0 + 300, y), Vector2(x0 + 900, y), 1)).position.x
	var junto := Vector2(pared_izq - 24.0, y)
	johnny.global_position = Vector2(pared_izq - 220.0, y)
	johnny.get_node("Camara").reset_smoothing()
	print("Pared en x %d · los efectos, en x %d" % [pared_izq, junto.x])
	var sitio_de := johnny.get_parent()
	var limpiar := func() -> void:
		for g in ["charcos"]:
			for c in get_tree().get_nodes_in_group(g):
				c.queue_free()
		zombis_de_prueba([])
	# la explosión (y la quemadura que deja) y la escarcha de la congeladora
	for helada in [false, true]:
		var bum: Node2D = load("res://escenas/armas/explosion.tscn").instantiate()
		bum.radio = Lanzables.DATOS.granada.radio
		bum.helada = helada
		bum.a_johnny = false
		bum.position = junto
		sitio_de.add_child(bum)
		if not helada:
			Mancha.quemado(sitio_de, junto, bum.radio * 0.5)
		await get_tree().create_timer(0.15).timeout
		Captura.foto("captura-efectos-pared-%s.png" % ("escarcha" if helada else "explosion"))
		await get_tree().create_timer(1.5).timeout
		if not helada:
			Captura.foto("captura-efectos-pared-quemado.png")
	# los anillos de la atraedora
	var g: Node2D = Lanzables.BOMBA.new()
	g.tipo = "atraedora"
	g.desde = junto
	g.hasta = junto
	g.radio = Lanzables.DATOS.atraedora.radio
	g.dano_zombis = 0
	sitio_de.add_child(g)
	g.mecha = 0.05
	while is_instance_valid(g):
		await get_tree().physics_frame
	await get_tree().create_timer(0.12).timeout
	Captura.foto("captura-efectos-pared-atraedora.png")
	await get_tree().create_timer(1.0).timeout
	# el molotov y los charcos de lo que lanzan los zombis
	for tipo in ["molotov", "veneno", "lejia", "acido"]:
		limpiar.call()
		var p: Node2D = Lanzables.PROYECTIL.instantiate()
		p.tipo = tipo
		p.desde = junto
		p.hasta = junto
		sitio_de.add_child(p)
		while is_instance_valid(p):
			await get_tree().physics_frame
		if tipo == "molotov":
			await get_tree().create_timer(0.2).timeout
			Captura.foto("captura-efectos-pared-molotov.png")
		await get_tree().create_timer(1.2).timeout
		Captura.foto("captura-efectos-pared-%s.png" % ("fuego" if tipo == "molotov" else tipo))
	limpiar.call()
	# la sangre de un zombi que muere pegado a la pared, de un golpe hacia ella
	var z := meter_zombi("normal", junto)
	z.set_physics_process(false)
	await get_tree().create_timer(0.2).timeout
	z.recibir_golpe(9999, Vector2(400, 0))
	await get_tree().create_timer(1.2).timeout
	Captura.foto("captura-efectos-pared-sangre.png")
	# contra la pared de arriba (el fuego que sube se sigue viendo delante de ella, como un personaje) y la de abajo
	var arriba: float = espacio.intersect_ray(PhysicsRayQueryParameters2D.create(Vector2(x0 + 300, y), Vector2(x0 + 300, y - 2000), 1)).position.y
	var abajo: float = espacio.intersect_ray(PhysicsRayQueryParameters2D.create(Vector2(x0 + 300, y), Vector2(x0 + 300, y + 2000), 1)).position.y
	for caso in [["arriba", Vector2(x0 + 300, arriba + 24.0)], ["abajo", Vector2(x0 + 300, abajo - 24.0)]]:
		johnny.global_position = caso[1] + Vector2(-160, 0)
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(0.5).timeout
		var bum: Node2D = load("res://escenas/armas/explosion.tscn").instantiate()
		bum.radio = Lanzables.DATOS.granada.radio
		bum.a_johnny = false
		bum.position = caso[1]
		sitio_de.add_child(bum)
		var charco: Node2D = load("res://escenas/armas/charco.tscn").instantiate()
		charco.tipo = "veneno"
		charco.position = caso[1] + Vector2(150, 0)
		sitio_de.add_child(charco)
		await get_tree().create_timer(0.15).timeout
		Captura.foto("captura-efectos-pared-%s.png" % caso[0])
		await get_tree().create_timer(1.0).timeout
		limpiar.call()
		# un molotov de verdad lanzado contra esa pared (apuntando al otro lado): se rompe de este lado y su fuego se ve
		var lejos: Vector2 = caso[1] + Vector2(0, -200 if caso[0] == "arriba" else 200)
		var p: Node2D = Lanzables.PROYECTIL.instantiate()
		p.tipo = "molotov"
		p.desde = caso[1] + Vector2(0, 120 if caso[0] == "arriba" else -120)
		p.hasta = lejos
		sitio_de.add_child(p)
		while is_instance_valid(p):
			await get_tree().physics_frame
		await get_tree().create_timer(0.6).timeout
		for c in get_tree().get_nodes_in_group("charcos"):
			print("Molotov contra la pared de %s: charco %s en y %d (pared en y %d)" % [caso[0], c.tipo, c.global_position.y, arriba if caso[0] == "arriba" else abajo])
		Captura.foto("captura-efectos-pared-%s-molotov.png" % caso[0])
		await get_tree().create_timer(0.5).timeout
		limpiar.call()
	get_tree().quit()


# Con "--captura --efectos-apartamento": lo mismo que --efectos-pared, en un apartamento de verdad (con todas sus
# habitaciones a la vista y sin zombis). Busca en su mapa un tabique de pie (dos habitaciones, una a cada lado), uno
# tumbado (para la pared de abajo, con el efecto encima, y la de arriba, con el efecto debajo) y un hueco de puerta, y
# en cada sitio suelta una explosión y, al lado, un charco de veneno. Fotos captura-efectos-apartamento-<sitio>.png:
# se cortan en el tabique y no pasan a la otra habitación; por la puerta, sí. Se cierra
func probar_efectos_apartamento() -> void:
	await get_tree().create_timer(0.5).timeout
	var destino := -1
	for i in planta.sitios.size():
		if planta.sitios[i].tipo == "apartamento" and not planta.sitios[i].limpio:
			destino = i
			break
	await montar(destino, 0, false)
	johnny.invencible = true
	johnny.modo = "quieto"
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	zombis_de_prueba([])
	for sala in mapa.niebla:   # (todas las habitaciones a la vista, para ver si algo pasa a la de al lado)
		mapa.vistas[sala] = true
	var C: float = mapa.CASILLA
	var suelo := func(c: int, f: int) -> bool: return not mapa.es_muro(c, f) and mapa.dueno_en(c, f) >= 0
	# los sitios: [nombre, dónde va el efecto, hacia dónde queda la pared]
	var sitios := []
	var hay := {}
	for f in range(2, mapa.filas - 2):
		for c in range(2, mapa.cols - 2):
			if not mapa.es_muro(c, f):
				if mapa.dueno_en(c, f) == -2 and not hay.has("puerta"):
					hay.puerta = true
					var de_lado: bool = suelo.call(c - 1, f) and suelo.call(c + 1, f)
					var centro := Vector2(c + 0.5, f + 0.5) * C
					sitios.append(["puerta", centro - (Vector2(48, 0) if de_lado else Vector2(0, 48))])
				continue
			# un tabique de 1 o 2 casillas con habitaciones distintas a cada lado, y largo (la de antes y la de después, también)
			for grueso in [1, 2]:
				if not hay.has("de-pie") and suelo.call(c - 1, f) and suelo.call(c + grueso, f) \
						and mapa.dueno_en(c - 1, f) != mapa.dueno_en(c + grueso, f) \
						and mapa.es_muro(c, f - 1) and mapa.es_muro(c, f + 1) and suelo.call(c - 1, f - 1) and suelo.call(c - 1, f + 1):
					hay["de-pie"] = true
					sitios.append(["de-pie", Vector2(c * C - 24.0, (f + 0.5) * C)])
				if not hay.has("abajo") and suelo.call(c, f - 1) and suelo.call(c, f + grueso) \
						and mapa.dueno_en(c, f - 1) != mapa.dueno_en(c, f + grueso) \
						and mapa.es_muro(c - 1, f) and mapa.es_muro(c + 1, f) and suelo.call(c - 1, f - 1) and suelo.call(c + 1, f - 1) \
						and suelo.call(c - 1, f + grueso) and suelo.call(c + 1, f + grueso):
					hay.abajo = true
					sitios.append(["abajo", Vector2((c + 0.5) * C, f * C - 24.0)])
					sitios.append(["arriba", Vector2((c + 0.5) * C, (f + grueso) * C + 24.0)])
	print("Apartamento %d: %d×%d casillas · sitios: %s" % [destino, mapa.cols, mapa.filas, sitios.map(func(s): return s[0])])
	var sitio_de := johnny.get_parent()
	johnny.visible = false
	for s in sitios:
		johnny.position = s[1]   # (las casillas cuentan desde la esquina del mapa, como la posición de lo de dentro)
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(1.2).timeout   # (que se vaya la niebla)
		var bum: Node2D = load("res://escenas/armas/explosion.tscn").instantiate()
		bum.radio = Lanzables.DATOS.granada.radio
		bum.a_johnny = false
		bum.position = s[1]
		sitio_de.add_child(bum)
		Mancha.quemado(sitio_de, s[1], bum.radio * 0.5)
		var charco: Node2D = load("res://escenas/armas/charco.tscn").instantiate()
		charco.tipo = "veneno"
		charco.position = s[1] + (Vector2(0, 90) if s[0] == "de-pie" else Vector2(110, 0))
		sitio_de.add_child(charco)
		await get_tree().create_timer(0.15).timeout
		var en_pantalla: Vector2 = get_viewport().get_canvas_transform() * bum.global_position
		print("Efectos en «%s»: en la foto, en (%d, %d)" % [s[0], en_pantalla.x, en_pantalla.y])
		Captura.foto("captura-efectos-apartamento-%s.png" % s[0])
		await get_tree().create_timer(1.5).timeout
		Captura.foto("captura-efectos-apartamento-%s-despues.png" % s[0])
		zombis_de_prueba([])
	get_tree().quit()


# Con "--captura --explosivo-pared": el zombi explosivo revienta pegado a los tabiques de un apartamento (con la pared a
# un lado, debajo y encima; los mismos sitios que --efectos-apartamento) y nada suyo pasa al otro lado (20 nov, lo pidió
# el dueño): ni los cachos de carne, ni la sangre (las salpicaduras, las gotas y la mancha), ni la marca negra. Cuenta
# lo que queda tras un muro visto desde donde revienta (andando por las casillas como el recorte, recorte.gdshaderinc)
# y hace una foto de cada uno al reventar y otra con todo ya en el suelo. Se cierra
func probar_explosivo_pared() -> void:
	await get_tree().create_timer(0.5).timeout
	var destino := -1
	for i in planta.sitios.size():
		if planta.sitios[i].tipo == "apartamento" and not planta.sitios[i].limpio:
			destino = i
			break
	await montar(destino, 0, false)
	johnny.invencible = true
	johnny.modo = "quieto"
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	zombis_de_prueba([])
	for sala in mapa.niebla:   # (todas las habitaciones a la vista, para ver si algo pasa a la de al lado)
		mapa.vistas[sala] = true
	var C: float = mapa.CASILLA
	var suelo := func(c: int, f: int) -> bool: return not mapa.es_muro(c, f) and mapa.dueno_en(c, f) >= 0
	# los sitios: un tabique de 1 o 2 casillas con habitaciones distintas a cada lado (como en probar_efectos_apartamento)
	var sitios := []
	var hay := {}
	for f in range(2, mapa.filas - 2):
		for c in range(2, mapa.cols - 2):
			if not mapa.es_muro(c, f):
				continue
			for grueso in [1, 2]:
				if not hay.has("de-pie") and suelo.call(c - 1, f) and suelo.call(c + grueso, f) \
						and mapa.dueno_en(c - 1, f) != mapa.dueno_en(c + grueso, f) \
						and mapa.es_muro(c, f - 1) and mapa.es_muro(c, f + 1) and suelo.call(c - 1, f - 1) and suelo.call(c - 1, f + 1):
					hay["de-pie"] = true
					sitios.append(["de-pie", Vector2(c * C - 24.0, (f + 0.5) * C)])
				if not hay.has("abajo") and suelo.call(c, f - 1) and suelo.call(c, f + grueso) \
						and mapa.dueno_en(c, f - 1) != mapa.dueno_en(c, f + grueso) \
						and mapa.es_muro(c - 1, f) and mapa.es_muro(c + 1, f) and suelo.call(c - 1, f - 1) and suelo.call(c + 1, f - 1) \
						and suelo.call(c - 1, f + grueso) and suelo.call(c + 1, f + grueso):
					hay.abajo = true
					sitios.append(["abajo", Vector2((c + 0.5) * C, f * C - 24.0)])
					sitios.append(["arriba", Vector2((c + 0.5) * C, (f + grueso) * C + 34.0)])
	print("Explosivo en la pared · apartamento %d · sitios: %s" % [destino, sitios.map(func(s): return s[0])])
	# si entre "desde" y "hasta" hay un muro (a pasos de 12, como el recorte); "dentro": si "hasta" cae en uno
	var muro_en := func(q: Vector2) -> bool: return mapa.es_muro(floori(q.x / C), floori(q.y / C))
	var tapado := func(desde: Vector2, hasta: Vector2) -> bool:
		var pasos := clampi(ceili(desde.distance_to(hasta) / 12.0), 1, 40)
		for i in range(1, pasos + 1):
			if muro_en.call(desde.lerp(hasta, float(i) / pasos)):
				return true
		return false
	var sitio_de := johnny.get_parent()
	johnny.visible = false
	for s in sitios:
		for n in sitio_de.get_children():   # (lo del anterior, fuera)
			if n is Mancha or n is Cachos:
				n.queue_free()
		johnny.position = s[1] + Vector2(0, 150)
		johnny.get_node("Camara").reset_smoothing()
		await get_tree().create_timer(1.2).timeout   # (que se vaya la niebla)
		var bum: Node2D = meter_zombi("explosivo", s[1])
		bum.position = s[1]
		await get_tree().physics_frame
		bum.dormido = false
		bum.estado = "mecha"
		bum.mecha = 0.05
		bum.poner_animacion("ataque")
		while is_instance_valid(bum) and not bum.reventado:
			await get_tree().physics_frame
		var centro: Vector2 = s[1] + Vector2(0, 10)   # (donde salen los cachos y la sangre)
		var al_aire := 0   # cachos y gotas que, por el aire, se ven por encima de la pared de detrás (en la habitación de al lado)
		var t := 0.0
		var foto := false
		while t < 3.0:
			await get_tree().process_frame
			t += get_process_delta_time()
			for n in sitio_de.get_children():
				if n is Cachos:
					for q in n.lista:
						if q.p.y - q.z - Cachos.CELDA < Recorte.techo(n.global_position + q.p) - 0.5:
							al_aire += 1
			var capa := get_tree().get_first_node_in_group("particulas")
			if capa:
				for q in capa.lista:
					if q.has("z") and q.p.y - q.z < Recorte.techo(q.p) - 0.5:
						al_aire += 1
			if not foto and t > 0.25:
				foto = true
				Captura.foto("captura-explosivo-pared-%s.png" % s[0])
				var en_pantalla: Vector2 = get_viewport().get_canvas_transform() * (sitio_de as Node2D).to_global(s[1])
				print("Explosivo en la pared «%s»: en la foto, en (%d, %d)" % [s[0], en_pantalla.x, en_pantalla.y])
		Captura.foto("captura-explosivo-pared-%s-suelo.png" % s[0])
		# lo que ha quedado en el suelo, al otro lado (o en un muro: la sangre y los cachos)
		var cachos := 0
		var sangre := 0
		var total := 0
		for n in sitio_de.get_children():
			if n is Cachos:
				for q in n.lista:
					total += 1
					if muro_en.call(q.p) or tapado.call(centro, q.p):
						cachos += 1
			elif n is Mancha:
				if n.material != null:
					continue   # (la que lleva el recorte, la marca negra, solo se ve hasta la pared: se mira en la foto)
				for c in n.celdas:   # (las gotas y salpicaduras: si pisan una casilla de muro o quedan tras una pared)
					var tam: Vector2 = c[2] if c.size() > 2 else Vector2(Mancha.CELDA, Mancha.CELDA)
					var q: Vector2 = n.global_position + c[0] + tam / 2.0
					if Mancha.en_muro(q, tam) or tapado.call(centro, q):
						sangre += 1
		print("Explosivo en la pared «%s»: al otro lado o en el muro: cachos %d de %d · celdas de sangre %d · por el aire, cachos o gotas por encima de la pared %d veces (esperado: 0, 0 y 0)" % [
			s[0], cachos, total, sangre, al_aire])
		zombis_de_prueba([])
	get_tree().quit()


# Para probar_granada_pared: un zombi lento quieto, de 500 de vida, en ese sitio. Tras la pared de la derecha de la sala
# de pruebas ya es fuera del mapa, y meter_zombi lleva al suelo más cercano (a este lado) a quien se pide ahí (10 nov):
# se le vuelve a poner donde se pedía
func zombi_quieto(donde: Vector2) -> Node2D:
	var zombi := meter_zombi("lento", donde)
	zombi.position = donde
	zombi.vida = 500
	zombi.set_physics_process(false)
	return zombi


# Para probar_granada_pared: una granada de "tipo" que estalla justo en "donde", sin lanzarla, y se espera a que explote
func explotar_en(tipo: String, donde: Vector2) -> void:
	await get_tree().create_timer(0.4).timeout   # (que se pase el parón de la anterior)
	var g: Node2D = Lanzables.BOMBA.new()
	g.tipo = tipo
	g.desde = donde
	g.hasta = donde
	g.radio = Lanzables.DATOS[tipo].radio
	g.dano_zombis = Lanzables.DATOS[tipo].dano
	johnny.get_parent().add_child(g)
	g.mecha = 0.1
	while is_instance_valid(g):
		await get_tree().physics_frame


# Para probar_granada_pared: Johnny lanza desde "sitio" hacia "donde" y se espera a que explote; devuelve dónde ha sido.
# "foto": la que hacer poco antes de explotar. "racimo": cuántas granaditas soltará, si no son las de su calidad
func lanzar_y_esperar(clave: String, sitio: Vector2, donde: Vector2, foto := "", racimo := 0) -> Vector2:
	await get_tree().create_timer(0.4).timeout   # (que se pase el parón y la bola de fuego de la anterior)
	johnny.global_position = sitio
	johnny.velocity = Vector2.ZERO
	johnny.get_node("Camara").reset_smoothing()
	lanzables.poner(clave, 2)
	lanzables.tipo = clave
	lanzables.lanzar(donde)
	var g: Node2D = johnny.get_parent().get_children().filter(func(n): return n.get_script() == Lanzables.BOMBA).back()
	g.racimo = maxi(g.racimo, racimo)
	var en := g.global_position
	while is_instance_valid(g):
		en = g.global_position
		if foto != "" and g.mecha < 0.6:
			Captura.foto(foto)
			foto = ""
		await get_tree().physics_frame
	return en


# Con "--captura --motosierra": la motosierra (6 nov). Se compra en la tienda de armas (foto
# captura-motosierra-tienda.png) y pasa a la mano de cuerpo a cuerpo; sus números. En la sala de pruebas:
#   - la gota de sangre de la punta de la espada: se hincha, cuelga (captura-motosierra-gota.png) y cae
#   - el golpe hacia la derecha con tres zombis normales quietos: el de delante cae de un golpe; el de abajo (fuera de
#     su abanico estrecho) y el de lejos (más allá de su alcance) siguen enteros. Fotos con la motosierra arriba
#     (captura-motosierra-arriba.png), al caer (captura-motosierra-golpe.png) y después (captura-motosierra-despues.png)
#   - las 8 direcciones, quieta con la gota (captura-motosierra-<dirección>.png) y en el golpe
#     (captura-motosierra-golpe-<dirección>.png); y con el portero y el gymbro, su hoja
# Cada línea dice lo esperado. Deja el guardado como estaba y se cierra
func probar_motosierra() -> void:
	var antes := Guardado.cargar()
	Guardado.cambiar(func(g2):
		g2.dolares = maxi(g2.dolares, 200)
		g2.skins = ["portero", "gymbro"]
		g2.skin = "")
	johnny.vestir("")
	abrir_ordenador()
	await get_tree().create_timer(0.4).timeout
	ordenador.abrir("armas", "b_motosierra")
	await get_tree().create_timer(0.3).timeout
	print("En la tienda: %s por $%d · dice «%s»" % [Armas.nombre("motosierra"), Armas.PRECIOS.motosierra, ordenador.info.text])
	Captura.foto("captura-motosierra-tienda.png")
	comprar_y_llevar("motosierra")
	await get_tree().process_frame
	ordenador.abrir("")
	ordenador.apagar()
	await get_tree().process_frame
	var w := Armas.datos("motosierra")
	print("Comprada: cuerpo a cuerpo «%s» · familia %s · hoja «%s» · daño %d · %.1f golpes/s · alcance %.0f · abanico %.0f · golpe %.1f s · icono «%s» (esperado: motosierra, cuerpo, conserje-48-motosierra.tres, 34, 0.9, 76, 70, 0.7, motosierra)" % [
		johnny.huecos.cuerpo, Armas.familia("motosierra"), w.hoja.resource_path.get_file(), w.dano, w.ritmo, w.alcance,
		w.arco, w.golpe_dura, Objetos.icono("motosierra")])

	# a la sala de pruebas, con la motosierra en la mano
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	johnny.coger("motosierra")
	if johnny.mano != "cuerpo":
		johnny.cambiar_mano()
	johnny.modo = "quieto"   # que no ataque por su cuenta
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no le tape en las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.direccion = "e"
	johnny.get_node("Camara").reset_smoothing()

	# la gota de sangre de la punta de la espada
	await get_tree().create_timer(0.3).timeout
	var hinchandose: bool = johnny.goteo.t > 0.0
	johnny.goteo.t = johnny.goteo.dura * 0.8
	await get_tree().create_timer(0.1).timeout   # (que llegue a pintarse antes de la foto)
	Captura.foto("captura-motosierra-gota.png")
	johnny.goteo.t = johnny.goteo.dura + Goteo.CUELGA - 0.01
	await get_tree().physics_frame
	await get_tree().physics_frame   # (la señal llega antes del paso: con dos, seguro que ya se ha soltado)
	var cae: bool = johnny.goteo.cayendo.size() > 0
	await get_tree().create_timer(0.6).timeout
	print("La gota de sangre: se hincha %s · es de sangre %s · se suelta y cae %s · ya en el suelo %s (esperado: true, true, true, true)" % [
		hinchandose, johnny.goteo.sangre, cae, johnny.goteo.cayendo.is_empty()])

	# el golpe: tres zombis normales quietos
	var z := []
	for d in [Vector2(60, 0), Vector2(10, 70), Vector2(150, 0)]:
		z.append(meter_zombi("normal", johnny.position + d))
	await get_tree().process_frame
	for zombi in z:
		zombi.aturdido = 30.0
	johnny.intentar_atacar(0.0)
	await get_tree().create_timer(0.2).timeout
	Captura.foto("captura-motosierra-arriba.png")
	await get_tree().create_timer(0.17).timeout
	Captura.foto("captura-motosierra-golpe.png")
	await get_tree().create_timer(0.45).timeout
	Captura.foto("captura-motosierra-despues.png")
	var vivo := func(n): return is_instance_valid(n) and n.vida > 0
	print("Golpe a la derecha: el de delante (a 60) vivo %s · el de abajo (fuera del abanico) vivo %s · el de lejos (a 150) vivo %s (esperado: false, true, true)" % [
		vivo.call(z[0]), vivo.call(z[1]), vivo.call(z[2])])
	for zombi in z:
		if is_instance_valid(zombi):
			zombi.remove_from_group("zombis")
			zombi.queue_free()
	await get_tree().create_timer(0.5).timeout

	# las 8 direcciones: quieta con la gota colgando, y el golpe
	for d in johnny.DIRS:
		johnny.direccion = d
		await get_tree().physics_frame
		johnny.goteo.t = johnny.goteo.dura * 0.8
		await get_tree().create_timer(0.1).timeout
		Captura.foto("captura-motosierra-%s.png" % d)
		johnny.intentar_atacar(johnny.DIRS.find(d) * PI / 4)
		await get_tree().create_timer(0.37).timeout
		Captura.foto("captura-motosierra-golpe-%s.png" % d)
		await get_tree().create_timer(0.8).timeout

	# con dos skins: su hoja de la motosierra
	for skin in ["portero", "gymbro"]:
		Skins.poner(skin)
		johnny.vestir(skin)
		johnny.direccion = "se"
		await get_tree().create_timer(0.2).timeout
		Captura.foto("captura-motosierra-%s.png" % skin)
		print("Con %s: hoja «%s» (esperado: conserje-48-motosierra-%s.tres)" % [skin,
			johnny.sprite.sprite_frames.resource_path.get_file(), skin])

	Guardado.cambiar(func(g2):
		g2.dolares = antes.dolares
		g2.skins = antes.skins
		g2.skin = antes.skin)
	get_tree().quit()


# La katana (6 nov): comprarla, el corte de abajo arriba con la media luna (a quién le da), las 8 direcciones y dos
# skins. Lanzar con: -- --captura --katana
func probar_katana() -> void:
	var antes := Guardado.cargar()
	Guardado.cambiar(func(g2):
		g2.dolares = maxi(g2.dolares, 200)
		g2.skins = ["portero", "gymbro"]
		g2.skin = "")
	johnny.vestir("")
	abrir_ordenador()
	await get_tree().create_timer(0.4).timeout
	ordenador.abrir("armas", "b_katana")
	await get_tree().create_timer(0.3).timeout
	print("En la tienda: %s por $%d · dice «%s»" % [Armas.nombre("katana"), Armas.PRECIOS.katana, ordenador.info.text])
	Captura.foto("captura-katana-tienda.png")
	comprar_y_llevar("katana")
	await get_tree().process_frame
	ordenador.abrir("")
	ordenador.apagar()
	await get_tree().process_frame
	var w := Armas.datos("katana")
	print("Comprada: cuerpo a cuerpo «%s» · familia %s · hoja «%s» · daño %d · %.1f golpes/s · alcance %.0f · abanico %.0f · icono «%s» (esperado: katana, cuerpo, conserje-48-katana.tres, 20, 1.4, 70, 100, katana)" % [
		johnny.huecos.cuerpo, Armas.familia("katana"), w.hoja.resource_path.get_file(), w.dano, w.ritmo, w.alcance,
		w.arco, Objetos.icono("katana")])

	# a la sala de pruebas, con la katana en la mano
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	johnny.coger("katana")
	if johnny.mano != "cuerpo":
		johnny.cambiar_mano()
	johnny.modo = "quieto"   # que no ataque por su cuenta
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no le tape en las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.direccion = "e"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-katana-quieto.png")

	# el corte: tres zombis normales quietos
	var z := []
	for d in [Vector2(55, 0), Vector2(10, 70), Vector2(130, 0)]:
		z.append(meter_zombi("normal", johnny.position + d))
	await get_tree().process_frame
	for zombi in z:
		zombi.aturdido = 30.0
	var vidas := z.map(func(n): return n.vida)
	johnny.intentar_atacar(0.0)
	await get_tree().create_timer(0.12).timeout
	Captura.foto("captura-katana-corte.png")
	await get_tree().create_timer(0.5).timeout
	Captura.foto("captura-katana-despues.png")
	var herido := func(i): return not is_instance_valid(z[i]) or z[i].vida < vidas[i]
	print("Corte a la derecha: el de delante (a 55) herido %s · el de abajo (fuera del abanico) herido %s · el de lejos (a 130) herido %s (esperado: true, false, false)" % [
		herido.call(0), herido.call(1), herido.call(2)])
	for zombi in z:
		if is_instance_valid(zombi):
			zombi.remove_from_group("zombis")
			zombi.queue_free()
	await get_tree().create_timer(0.5).timeout

	# las 8 direcciones: quieta y el corte
	for d in johnny.DIRS:
		johnny.direccion = d
		await get_tree().create_timer(0.1).timeout
		Captura.foto("captura-katana-%s.png" % d)
		johnny.intentar_atacar(johnny.DIRS.find(d) * PI / 4)
		await get_tree().create_timer(0.12).timeout
		Captura.foto("captura-katana-corte-%s.png" % d)
		await get_tree().create_timer(0.8).timeout

	# con dos skins: su hoja de la katana
	for skin in ["portero", "gymbro"]:
		Skins.poner(skin)
		johnny.vestir(skin)
		johnny.direccion = "se"
		await get_tree().create_timer(0.2).timeout
		Captura.foto("captura-katana-%s.png" % skin)
		print("Con %s: hoja «%s» (esperado: conserje-48-katana-%s.tres)" % [skin,
			johnny.sprite.sprite_frames.resource_path.get_file(), skin])

	Guardado.cambiar(func(g2):
		g2.dolares = antes.dolares
		g2.skins = antes.skins
		g2.skin = antes.skin)
	get_tree().quit()


# El bate de metal (7 nov, tools/bate_metal.py): en la sala de pruebas, quieto, el golpe, las 8 direcciones (quieto y
# golpeando) y dos skins. Lanzar con: -- --captura --bate
func probar_bate() -> void:
	var antes := Guardado.cargar()
	Guardado.cambiar(func(g2):
		g2.skins = ["portero", "gymbro"]
		g2.skin = "")
	johnny.vestir("")
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	johnny.coger("bate")
	if johnny.mano != "cuerpo":
		johnny.cambiar_mano()
	johnny.modo = "quieto"   # que no ataque por su cuenta
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no le tape en las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	johnny.global_position = sala.diana.global_position + Vector2(0, 200)
	johnny.direccion = "e"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	print("Con el bate: hoja «%s» (esperado: conserje-48-bate.tres)" % johnny.sprite.sprite_frames.resource_path.get_file())
	Captura.foto("captura-bate-quieto.png")
	for d in johnny.DIRS:
		johnny.direccion = d
		await get_tree().create_timer(0.1).timeout
		Captura.foto("captura-bate-%s.png" % d)
		johnny.intentar_atacar(johnny.DIRS.find(d) * PI / 4)
		await get_tree().create_timer(0.15).timeout
		Captura.foto("captura-bate-golpe-%s.png" % d)
		await get_tree().create_timer(0.8).timeout
	for skin in ["portero", "gymbro"]:
		Skins.poner(skin)
		johnny.vestir(skin)
		johnny.direccion = "se"
		await get_tree().create_timer(0.2).timeout
		Captura.foto("captura-bate-%s.png" % skin)
		print("Con %s: hoja «%s» (esperado: conserje-48-bate-%s.tres)" % [skin,
			johnny.sprite.sprite_frames.resource_path.get_file(), skin])
	Guardado.cambiar(func(g2):
		g2.skins = antes.skins
		g2.skin = antes.skin)
	get_tree().quit()


# La gatling (6 nov): comprarla, su munición nueva (la cinta de balas), el arranque de los cañones (medio segundo sin
# balas), la ráfaga, lo despacio que anda disparando (sin el empujón hacia atrás), las 8 direcciones y dos skins
func probar_gatling() -> void:
	var antes := Guardado.cargar()
	Guardado.cambiar(func(g2):
		g2.dolares = maxi(g2.dolares, 200)
		g2.skins = ["portero", "gymbro"]
		g2.skin = "")
	johnny.vestir("")
	abrir_ordenador()
	await get_tree().create_timer(0.4).timeout
	ordenador.abrir("armas", "b_gatling")
	await get_tree().create_timer(0.3).timeout
	print("En la tienda: %s por $%d · dice «%s»" % [Armas.nombre("gatling"), Armas.PRECIOS.gatling, ordenador.info.text])
	Captura.foto("captura-gatling-tienda.png")
	comprar_y_llevar("gatling")
	await get_tree().process_frame
	ordenador.abrir("")
	ordenador.apagar()
	await get_tree().process_frame
	var w := Armas.datos("gatling")
	print("Comprada: a distancia «%s» · familia %s · hoja «%s» · munición %s («%s», %s) · daño %d · %.0f balas/s · cinta de %d (esperado: gatling, distancia, conserje-48-gatling.tres, cinta, Cinta de balas, la gatling, 6, 12, 100)" % [
		johnny.huecos.fuego, Armas.familia("gatling"), w.hoja.resource_path.get_file(), Armas.municion("gatling"),
		Armas.municion_nombre("cinta"), Armas.municion_para("cinta"), w.dano, w.ritmo, w.cargador])

	# a la sala de pruebas, con la gatling en la mano
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	johnny.coger("gatling")
	if johnny.mano != "fuego":
		johnny.cambiar_mano()
	johnny.meter_municion("cinta", 100)
	johnny.modo = "quieto"   # que no ataque por su cuenta
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no le tape en las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	johnny.global_position = sala.diana.global_position + Vector2(-160, 200)
	johnny.direccion = "e"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-gatling-quieto.png")
	print("Cinta: %d en el arma y %d de reserva, en %d hueco(s) de munición" % [johnny.balas, johnny.cuanta("cinta"),
		johnny.huecos_municion().size()])

	# el arranque y la ráfaga: dispara sin parar hacia la derecha, paso a paso
	var al_empezar: int = johnny.disparos
	var en_arranque := -1
	var t := 0.0
	var foto_giro := false
	var foto_rafaga := false
	while t < 1.5:
		johnny.intentar_atacar(0.0)
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if t >= 0.25 and not foto_giro:
			foto_giro = true
			Captura.foto("captura-gatling-arranque.png")
		if t >= 0.45 and en_arranque < 0:
			en_arranque = johnny.disparos - al_empezar
		if t >= 1.0 and not foto_rafaga:
			foto_rafaga = true
			Captura.foto("captura-gatling-rafaga.png")
	var en_rafaga: int = johnny.disparos - al_empezar - en_arranque
	print("Arranque: %d balas en los primeros 0,45 s · después, %d en 1,05 s (esperado: 0 · unas 10 o 12)" % [en_arranque, en_rafaga])
	await get_tree().create_timer(0.3).timeout
	print("Parado un rato: los cañones %s (esperado: parados)" % ("girando" if johnny.girando() else "parados"))
	for i in 3:   # al volver a disparar, otra vez medio segundo de arranque
		johnny.intentar_atacar(0.0)
		await get_tree().physics_frame
	print("Vuelve a disparar: %d balas en los 3 primeros pasos (esperado: 0)" % (johnny.disparos - al_empezar - en_arranque - en_rafaga))

	# andando: sin disparar y disparando (más despacio y sin empujón hacia atrás)
	await get_tree().create_timer(0.4).timeout
	Input.action_press("abajo")
	await get_tree().create_timer(0.6).timeout
	var sin_disparar: float = johnny.velocity.length()
	t = 0.0
	var empujon := 0.0
	while t < 1.2:
		johnny.intentar_atacar(0.0)
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if t > 0.6:
			empujon = maxf(empujon, absf(johnny.sprite.position.x))
		if t >= 1.0 and t < 1.0 + get_physics_process_delta_time():
			Captura.foto("captura-gatling-andando.png")
	var disparando: float = johnny.velocity.length()
	Input.action_release("abajo")
	print("Andando: %.0f sin disparar, %.0f disparando (esperado: la segunda, un %d %% de la primera) · empujón del dibujo %.1f (esperado: 0)" % [
		sin_disparar, disparando, roundi(w.lenta * 100), empujon])
	await get_tree().create_timer(0.5).timeout

	# las 8 direcciones: quieta y disparando (otra vez donde empezó, que andando ha bajado)
	johnny.meter_municion("cinta", 100)
	johnny.global_position = sala.diana.global_position + Vector2(-160, 200)
	for d in johnny.DIRS:
		johnny.direccion = d
		await get_tree().create_timer(0.1).timeout
		Captura.foto("captura-gatling-%s.png" % d)
		t = 0.0
		while t < 0.62:
			johnny.intentar_atacar(johnny.DIRS.find(d) * PI / 4)
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
		Captura.foto("captura-gatling-disparo-%s.png" % d)
		await get_tree().create_timer(0.4).timeout

	# la caja de munición del suelo: con la gatling en la mano, la de la cinta
	print("Caja del suelo con la gatling: «%s» (esperado: municion-gatling)" % icono_caja().resource_path.get_file().get_basename())

	# con dos skins: su hoja de la gatling
	for skin in ["portero", "gymbro"]:
		Skins.poner(skin)
		johnny.vestir(skin)
		johnny.direccion = "se"
		await get_tree().create_timer(0.2).timeout
		Captura.foto("captura-gatling-%s.png" % skin)
		print("Con %s: hoja «%s» (esperado: conserje-48-gatling-%s.tres)" % [skin,
			johnny.sprite.sprite_frames.resource_path.get_file(), skin])

	Guardado.cambiar(func(g2):
		g2.dolares = antes.dolares
		g2.skins = antes.skins
		g2.skin = antes.skin)
	get_tree().quit()


# El lanzagranadas (6 nov): comprarlo, su munición nueva (las granadas de 40 mm), la granada volando y reventando en la
# diana con la onda de la granada de mano, que también daña a Johnny (como mucho Lanzables.DANO_JOHNNY) si está
# pegado, la recarga de una en una (y disparar a mitad), las 8 direcciones y dos skins
func probar_lanzagranadas() -> void:
	var antes := Guardado.cargar()
	Guardado.cambiar(func(g2):
		g2.dolares = maxi(g2.dolares, 200)
		g2.skins = ["portero", "gymbro"]
		g2.skin = "")
	johnny.vestir("")
	abrir_ordenador()
	await get_tree().create_timer(0.4).timeout
	ordenador.abrir("armas", "b_lanzagranadas")
	await get_tree().create_timer(0.3).timeout
	print("En la tienda: %s por $%d · dice «%s»" % [Armas.nombre("lanzagranadas"), Armas.PRECIOS.lanzagranadas,
		ordenador.info.text])
	Captura.foto("captura-lanzagranadas-tienda.png")
	comprar_y_llevar("lanzagranadas")
	await get_tree().process_frame
	ordenador.abrir("")
	ordenador.apagar()
	await get_tree().process_frame
	var w := Armas.datos("lanzagranadas")
	print("Comprado: a distancia «%s» · familia %s · hoja «%s» · munición %s («%s», %s) · daño %d · %.1f disparos/s · tambor de %d (esperado: lanzagranadas, distancia, conserje-48-lanzagranadas.tres, granadas_40, Granadas de 40 mm, el lanzagranadas, 80, 1, 6)" % [
		johnny.huecos.fuego, Armas.familia("lanzagranadas"), w.hoja.resource_path.get_file(), Armas.municion("lanzagranadas"),
		Armas.municion_nombre("granadas_40"), Armas.municion_para("granadas_40"), w.dano, w.ritmo, w.cargador])

	# a la sala de pruebas, con el lanzagranadas en la mano
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	johnny.coger("lanzagranadas")
	if johnny.mano != "fuego":
		johnny.cambiar_mano()
	johnny.meter_municion("granadas_40", 12)
	johnny.modo = "quieto"   # que no ataque por su cuenta
	for a in get_tree().get_nodes_in_group("aliados"):   # (que el que le acompaña no le tape en las fotos)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	var sitio: Vector2 = sala.diana.global_position + Vector2(-260, 0)
	johnny.global_position = sitio
	johnny.direccion = "e"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-lanzagranadas-quieto.png")
	print("Granadas: %d en el tambor y %d de reserva, en %d hueco(s) de munición" % [johnny.balas,
		johnny.cuanta("granadas_40"), johnny.huecos_municion().size()])

	# un disparo a la diana: la granada vuela despacio y revienta al tocarla (y otra vez fuera los que le acompañan,
	# que alguno llega tarde y la mueve a tiros)
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	print("Acompañantes: %d" % get_tree().get_nodes_in_group("aliados").size())
	var vida: int = johnny.vida
	var golpes: Array[int] = []   # lo que le quita cada golpe a la diana
	sala.diana.herido.connect(func(cuanto: int, _golpe: bool): golpes.append(cuanto))
	johnny.intentar_atacar(0.0)
	await get_tree().physics_frame
	var granada: Granada40 = null
	for n in johnny.get_parent().get_children():
		if n is Granada40:
			granada = n
	var rapidez: float = granada.velocidad.length() if granada else 0.0
	print("Sale una granada: %s · velocidad %.0f · alcance %.0f (esperado: sí, 420, 360)" % [
		"sí" if granada else "no", rapidez, w.alcance])
	await get_tree().create_timer(0.3).timeout
	Captura.foto("captura-lanzagranadas-vuela.png")
	await get_tree().create_timer(0.35).timeout
	Captura.foto("captura-lanzagranadas-revienta.png")
	await get_tree().create_timer(0.3).timeout
	print("Lejos: a la diana, el golpe más fuerte %d, a Johnny %d (esperado: 80, 0) · quedan %d en el tambor (esperado: 5)" % [
		golpes.max(), vida - johnny.vida, johnny.balas])

	# pegado a la diana: la onda también le pilla a él, como mucho DANO_JOHNNY
	await get_tree().create_timer(1.0).timeout
	johnny.global_position = sala.diana.global_position + Vector2(-50, 0)
	await get_tree().create_timer(0.3).timeout
	vida = johnny.vida
	golpes.clear()
	johnny.intentar_atacar(0.0)
	await get_tree().create_timer(0.15).timeout
	Captura.foto("captura-lanzagranadas-pegado.png")
	await get_tree().create_timer(0.4).timeout
	print("Pegado: a la diana %d, a Johnny %d (esperado: 80, %d)" % [golpes.max(), vida - johnny.vida,
		Lanzables.DANO_JOHNNY])

	# al llegar a su alcance sin tocar nada, también revienta (hacia arriba, donde no hay nadie)
	johnny.global_position = sitio
	await get_tree().create_timer(1.2).timeout
	johnny.intentar_atacar(-PI / 2.0)
	await get_tree().create_timer(w.alcance / w.velocidad - 0.05).timeout
	var vuela := false
	for n in johnny.get_parent().get_children():
		if n is Granada40:
			vuela = true
	await get_tree().create_timer(0.15).timeout
	var explota := false
	for n in johnny.get_parent().get_children():
		if n.get_script() == preload("res://scripts/efectos/explosion.gd"):
			explota = true
	print("Al alcance: volaba justo antes %s, explosión después %s (esperado: sí, sí)" % [
		"sí" if vuela else "no", "sí" if explota else "no"])

	# la recarga, de una en una: con el tambor vacío, recarga un rato y dispara a mitad (disparando de uno en uno no
	# se vacía nunca: entre disparo y disparo ya mete una, como la escopeta)
	await get_tree().create_timer(1.0).timeout
	johnny.balas = 0
	johnny.intentar_atacar(PI)   # sin granadas: empieza a recargar
	var en_tambor := []
	for i in 4:
		await get_tree().create_timer(0.6).timeout
		en_tambor.append(johnny.balas)
	Captura.foto("captura-lanzagranadas-recarga.png")
	var a_mitad: int = johnny.balas
	johnny.intentar_atacar(PI)
	await get_tree().physics_frame
	print("Recarga: cada 0,6 s en el tambor %s (esperado: sube de una en una) · dispara a mitad: %d → %d (esperado: una menos)" % [
		str(en_tambor), a_mitad, johnny.balas])
	await get_tree().create_timer(1.2).timeout

	# las 8 direcciones: quieto y disparando
	johnny.meter_municion("granadas_40", 12)
	johnny.global_position = sitio + Vector2(100, 200)
	for d in johnny.DIRS:
		johnny.direccion = d
		await get_tree().create_timer(0.1).timeout
		Captura.foto("captura-lanzagranadas-%s.png" % d)
		johnny.intentar_atacar(johnny.DIRS.find(d) * PI / 4)
		await get_tree().create_timer(0.06).timeout
		Captura.foto("captura-lanzagranadas-disparo-%s.png" % d)
		await get_tree().create_timer(2.6).timeout   # (que se apague la explosión, que dura 2,5 s)

	# la caja de munición del suelo: con el lanzagranadas en la mano, la de las granadas
	print("Caja del suelo con el lanzagranadas: «%s» (esperado: municion-lanzagranadas)" %
		icono_caja().resource_path.get_file().get_basename())

	# con dos skins: su hoja del lanzagranadas
	for skin in ["portero", "gymbro"]:
		Skins.poner(skin)
		johnny.vestir(skin)
		johnny.direccion = "se"
		await get_tree().create_timer(0.2).timeout
		Captura.foto("captura-lanzagranadas-%s.png" % skin)
		print("Con %s: hoja «%s» (esperado: conserje-48-lanzagranadas-%s.tres)" % [skin,
			johnny.sprite.sprite_frames.resource_path.get_file(), skin])

	Guardado.cambiar(func(g2):
		g2.dolares = antes.dolares
		g2.skins = antes.skins
		g2.skin = antes.skin)
	get_tree().quit()


# Con "--captura --luz-verde": en la sala de mantenimiento, el halo de un arma Poco común (verde) se va al guardarla. Johnny lleva
# la pistola Poco común en la mano, anda por el despacho y vuelve a la fregona (con Q): la foto (captura-luz-verde.png) no
# debe tener ninguna mancha verde quieta donde estaba (antes, aura_arma.gd no repintaba al pasar a la Normal y el halo se quedaba
# en el suelo, 16 nov). Dice también si queda alguna luz verde encendida. Se cierra
func probar_luz_verde() -> void:
	var verdes := func() -> Array:
		var lista := []
		for l in get_tree().root.find_children("*", "PointLight2D", true, false):
			var c: Color = l.color
			if l.is_visible_in_tree() and c.g > c.r * 1.15 and c.g > c.b * 1.15:
				lista.append("%s a %s" % [l.name, l.global_position.round()])
		return lista
	await get_tree().create_timer(0.6).timeout
	llevar_arma("pistola", 1, true, false)
	await get_tree().create_timer(0.5).timeout
	print("Luz verde · pistola Poco común en la mano: luces verdes %s (esperado: 1) · halo calidad %d" % [verdes.call().size(), johnny.get_node("Aura").calidad])
	johnny.global_position += Vector2(-120, 70)
	await get_tree().create_timer(0.5).timeout
	johnny.cambiar_mano()
	await get_tree().create_timer(0.8).timeout
	johnny.global_position += Vector2(130, -60)
	await get_tree().create_timer(0.5).timeout
	print("Luz verde · de vuelta a la fregona: luces verdes %s (esperado: 0) · halo calidad %d (esperado: 0) · foto sin mancha verde" % [
		verdes.call().size(), johnny.get_node("Aura").calidad])
	Captura.foto("captura-luz-verde.png")
	get_tree().quit()


# --explosivo-nuevo: el explosivo rehecho el 20 nov (112 px de PixelLab, reducido con su borde negro; un cuarto más alto que Johnny y con la cabeza agrandada).
# Una foto de tamaño (al lado de Johnny, un zombi normal y la dependienta), otra con sus animaciones quietas en las 8
# direcciones (filas: andar, golpe y abrir la gabardina; las del oeste salen en espejo) y una de verdad: cuatro que
# vienen hacia Johnny y abren la gabardina
func probar_explosivo_nuevo() -> void:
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
	johnny.global_position = sala.diana.global_position + Vector2(-200, 230)
	johnny.direccion = "s"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3).timeout
	var quietos := func(zs: Array) -> void:
		for z in zs:
			z.process_mode = Node.PROCESS_MODE_DISABLED
			for hijo in z.get_children():
				if hijo is CanvasItem and hijo != z.sprite:
					hijo.visible = false
			z.sprite.process_mode = Node.PROCESS_MODE_ALWAYS
	# ── el tamaño ──
	var fila: Array = []
	var tipos := ["normal", "explosivo", "dependienta"]
	for i in tipos.size():
		var z: Node2D = meter_zombi(tipos[i], johnny.position + Vector2(70 + i * 75, 0))
		if "gritado" in z:
			z.gritado = true
		fila.append(z)
	quietos.call(fila)
	for z in fila:
		z.sprite.play("quieto_s")
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	Captura.foto("captura-explosivo-nuevo-tamano.png")
	for z in fila:
		z.queue_free()
	# ── sus animaciones, quietas en un fotograma de en medio ──
	var dirs := ["s", "se", "e", "ne", "n", "no", "o", "so"]
	var anims := {"andar": 2, "golpe": 3, "ataque": 7}
	var todos: Array = []
	var y := 0
	for anim in anims:
		for i in dirs.size():
			var z: Node2D = meter_zombi("explosivo", johnny.position + Vector2(-300 + i * 75, -120 + y * 130))
			todos.append(z)
			z.sprite.play(anim + "_" + dirs[i])
			z.sprite.pause()
			z.sprite.frame = anims[anim]
		y += 1
	quietos.call(todos)
	for z in todos:
		z.sprite.pause()
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	Captura.foto("captura-explosivo-nuevo-animaciones.png")
	print("Explosivo nuevo · hoja: casilla %s (esperado: 80x80) · ataque_s %d fotogramas (esperado: 8)" % [
		todos[0].sprite.sprite_frames.get_frame_texture("quieto_s", 0).get_size(),
		todos[0].sprite.sprite_frames.get_frame_count("ataque_s")])
	for z in todos:
		z.queue_free()
	# ── de verdad: cuatro vienen hacia Johnny y abren la gabardina ──
	var lados := [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]
	var ellos: Array = []
	for v in lados:
		ellos.append(meter_zombi("explosivo", johnny.position + v * 200.0))
	for paso in 600:
		await get_tree().physics_frame
		if ellos.any(func(z): return z.estado == "mecha" and z.mecha < 0.35):
			break
	await RenderingServer.frame_post_draw
	print("Explosivo nuevo · %s (esperado: ataque_ en alguno)" % [ellos.map(func(z): return "%s/%d" % [z.sprite.animation, z.sprite.frame])])
	Captura.foto("captura-explosivo-nuevo-gabardina.png")
	# el retrato del bestiario, del tamaño de su recorte
	print("Retrato del bestiario: %s (esperado: (27.0, 60.0))" % Bestiario.retrato("explosivo").get_size())
	get_tree().quit()


# --apunte: lo que se ve en el suelo al apuntar un lanzable (la zona, su borde a trozos, el alcance y la trayectoria),
# a cuadraditos del dibujo como los avisos de los jefes (21 nov: la zona era un círculo liso). Fotos del molotov y la
# granada, con el apunte puesto a mano (sin pulsar nada)
func probar_apunte() -> void:
	await pulsar_y_esperar(KEY_F9)
	var sala: SalaArmas = null
	for n in mapa.get_children():
		if n is SalaArmas:
			sala = n
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	if not SalaArmas.escondido:   # ni el panel de daño ni las líneas
		await pulsar_y_esperar(KEY_MINUS)
	johnny.modo = "quieto"
	sala.diana.visible = false
	johnny.global_position = sala.diana.global_position + Vector2(0, 160)
	johnny.get_node("Camara").reset_smoothing()
	lanzables.set_physics_process(false)   # (si no, borra el apunte en cada fotograma)
	for tipo in ["molotov:2", "granada:2"]:
		lanzables.meter(tipo, 2)
		lanzables.tipo = tipo
		lanzables.apunte = johnny.global_position + Vector2(90, 150)
		for i in 4:
			lanzables.queue_redraw()
			await RenderingServer.frame_post_draw
		Captura.foto("captura-apunte-%s.png" % tipo.get_slice(":", 0))
		print("Apunte de %s: radio %d" % [tipo, roundi(lanzables.radio_zona())])
	get_tree().quit()


# Con "--captura --combate": el «Combate nuevo» (combate_nuevo.gd) en la sala de pruebas. Primero apagado y luego
# encendido: tres clics seguidos a un zombi (cuántos dan y dónde acaba), y encendido, además: el clic que llega pronto,
# la embestida tras esquivar, la fila de bolos (captura-combate-bolos-*.png), la pared y que, al salir de la sala, se quita
func probar_combate() -> void:
	await pulsar_y_esperar(KEY_F9)
	await get_tree().create_timer(0.3).timeout
	for a in get_tree().get_nodes_in_group("aliados"):
		a.process_mode = Node.PROCESS_MODE_DISABLED
		a.visible = false
	var sala: SalaArmas = mapa.get_children().filter(func(n): return n is SalaArmas)[0]
	sala.quitar_diana()
	johnny.invencible = true
	johnny.modo = "quieto"
	johnny.stats.critico = 0.0
	var sitio: Vector2 = Vector2(mapa.sitio.ancho, mapa.sitio.alto) / 2.0
	for si in [false, true]:
		if si:   # (con su botón del panel, como lo hará quien juegue)
			await pulsar_y_esperar(KEY_F10)
			dev.panel.elegir("Pruebas")
			for b in dev.panel.botones:
				if b.text.begins_with("Combate nuevo"):
					b.pressed.emit()
					print("Botón del panel: %s (esperado: true)" % SalaArmas.combate_nuevo)
					break
			await get_tree().process_frame
			# los ajustes: el + de la rapidez, lo que cambia en la fregona, y todo como al principio
			var mas: Array = dev.panel.botones.filter(func(b): return b.text == "+")
			mas[0].pressed.emit()
			mas = dev.panel.botones.filter(func(b): return b.text == "+")
			mas[0].pressed.emit()
			print("Ajustes: %d filas (esperado: %d) · rapidez %.1f y en la fregona %.1f (esperado: 2.8 y 2.8)" % [mas.size(),
				CombateNuevo.AJUSTES.size(), CombateNuevo.valores.ritmo, johnny.arma().ritmo])
			await get_tree().create_timer(0.3, true).timeout
			Captura.foto("captura-combate-panel.png")
			dev.panel.rollo.scroll_vertical = 330
			await get_tree().create_timer(0.3, true).timeout
			Captura.foto("captura-combate-panel-2.png")
			pulsar_en_panel("Todo como al principio")
			print("Como al principio: rapidez %.1f (esperado: 2.4)" % CombateNuevo.valores.ritmo)
			await pulsar_y_esperar(KEY_F10)
		else:
			johnny.coger("fregona")
		print("--- Combate nuevo: %s" % si)
		for hasta_morir in [false, true]:
			var z: Node2D = await zombi_combate(sitio, [Vector2(52, 0)])
			if not hasta_morir:
				z.vida = 500
			var antes: int = z.vida
			var golpes := 0
			var t := 0.0
			while t < 1.5 and z.estado != "muerto":
				# (en asistido Johnny pega sin moverse, siempre que puede y lo tiene a tiro)
				if z.global_position.distance_to(johnny.global_position) - z.radio <= johnny.arma().alcance + 40.0 and johnny.espera <= 0.0:
					johnny.intentar_atacar(0.0)
					golpes += 1
				await get_tree().physics_frame
				t += get_physics_process_delta_time()
			print("  %s: %d golpes al aire o no, le ha quitado %d, muerto: %s a los %.2f s, el zombi a %d de Johnny" % [
				"zombi normal" if hasta_morir else "zombi de 500", golpes, antes - z.vida, z.estado == "muerto", t,
				z.global_position.distance_to(johnny.global_position)])
	var c: CombateNuevo = johnny.combate
	# un golpe normal no mueve a Johnny
	await zombi_combate(sitio, [Vector2(80, 0)])
	johnny.intentar_atacar(0.0)
	await get_tree().create_timer(0.3).timeout
	print("Sin pasito: Johnny se ha movido %.1f (esperado: 0.0)" % johnny.global_position.distance_to(sitio))
	# el clic que llega 0,1 s antes de tiempo
	await zombi_combate(sitio, [])
	johnny.modo = "libre"
	johnny.con_raton = true
	Input.warp_mouse(get_viewport().get_visible_rect().size / 2.0 + Vector2(200, 0))
	await clic("atacar")
	while johnny.espera > 0.1:
		await get_tree().physics_frame
	await clic("atacar")
	await get_tree().create_timer(0.15).timeout
	print("Clic guardado: va por el golpe %d (esperado: 2)" % (c.golpe + 1))
	# esquivar corta el golpe, y la embestida
	await get_tree().create_timer(1.2).timeout
	await clic("atacar")
	await clic("esquivar")
	print("Esquivar corta el golpe: pendiente %s (esperado: false)" % johnny.golpe_pendiente)
	await clic("atacar")
	await get_tree().create_timer(0.25).timeout
	print("Embestida: %s (esperado: true) · entre la esquiva y ella, avanza %d" % [c.embiste, johnny.global_position.distance_to(sitio)])
	johnny.modo = "quieto"
	# los bolos: el tercero del combo contra una fila
	var primero: Node2D = await zombi_combate(sitio, [Vector2(50, 0), Vector2(110, 8), Vector2(165, -14), Vector2(170, 30)])
	primero.vida = 10
	c.bolos = 0
	c.golpe = 1
	c.sigue_t = 1.0
	johnny.intentar_atacar(0.0)
	await get_tree().create_timer(0.25).timeout
	print("Volando: %d, el primero %s con %d de vida" % [c.volando.size(), primero.estado, primero.vida])
	Captura.foto("captura-combate-bolos-1.png")
	await get_tree().create_timer(0.12).timeout
	Captura.foto("captura-combate-bolos-2.png")
	await get_tree().create_timer(1.0).timeout
	Captura.foto("captura-combate-bolos-3.png")
	print("Bolos: %d tirados (esperado: 2 o más), el primero %s (esperado: muerto)" % [c.bolos, primero.estado])
	# la pared
	var rayo := PhysicsRayQueryParameters2D.create(sitio, sitio + Vector2(3000, 0), 1)
	var pared: Vector2 = johnny.get_world_2d().direct_space_state.intersect_ray(rayo).position
	var z: Node2D = await zombi_combate(pared - Vector2(120, 0), [Vector2(50, 0)])
	z.vida = 100
	c.paredes = 0
	c.golpe = 1
	c.sigue_t = 1.0
	johnny.intentar_atacar(0.0)
	await get_tree().create_timer(0.45).timeout
	Captura.foto("captura-combate-pared.png")
	print("Pared: %d choque (esperado: 1), vida %d (esperado: 82), aturdido %.2f" % [c.paredes, z.vida, z.aturdido])
	await get_tree().create_timer(0.6).timeout
	print("Y vuelve a chocar con los demás: %s, volando %d (esperado: true, 0)" % [z.get_collision_mask_value(3), c.volando.size()])
	await pulsar_y_esperar(KEY_F9)
	await get_tree().create_timer(0.5).timeout
	print("Fuera de la sala, combate: %s, ritmo de la fregona %.1f (esperado: null, 1.8)" % [johnny.combate, johnny.arma_de("fregona").ritmo])
	SalaArmas.combate_nuevo = false
	get_tree().quit()


# Johnny en "sitio" y zombis normales en "donde" (desde él), que no atacan ni andan. Devuelve el primero (o null)
func zombi_combate(sitio: Vector2, donde: Array) -> Node2D:
	zombis_de_prueba([])
	johnny.global_position = sitio
	johnny.velocity = Vector2.ZERO
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(1.2).timeout
	var primero: Node2D = null
	for d in donde:
		var z: Node2D = meter_zombi("normal", sitio + d)
		z.velocidad = 0.0
		z.dano = 0
		if primero == null:
			primero = z
	await get_tree().physics_frame
	await get_tree().physics_frame
	return primero


func clic(accion: String) -> void:
	Input.action_press(accion)
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(accion)
	await get_tree().physics_frame
