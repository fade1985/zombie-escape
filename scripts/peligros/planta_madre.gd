# La planta madre del invernadero de Torre Velaria (20-21 dic, la pensó el dueño): una flor monstruosa, la madre de todas las del
# invernadero, pegada a la pared en el medio de la nave de cultivo, con sus raíces en estrella por la pared. Es un enemigo fuerte de la
# sala, con su barra de vida, como la reina del animalario; no el jefe de la planta.
# Dónde: en el centro de la pared de arriba de la nave, que no tiene puertas. El invernadero siempre tiene la entrada abajo: del revés
# (con la planta en la pared de abajo) no quedaba bien y el dueño lo quitó (21 dic; Planta.SOLO_PUERTA_ARRIBA).
# Los dibujos son de GPT (assets/sources/planta-madre-gpt, reducidos con tools/muebles_gpt.py): viva y marchitándose, un estado por
# cada válvula de riego cerrada, hasta muerta. Todos del mismo tamaño y encajados uno encima de otro. La flor no se mueve nunca: solo
# laten sus raíces, que se hinchan y se deshinchan como venas (21 dic, el dueño). Ese latido, de PixelLab, con la flor del dibujo
# pegada encima, en una hoja de 8 fotogramas por estado (tools/planta_madre.py), que va de ida y vuelta; la muerta, quieta.
# Lo monta mapa.gd (PELIGROS) con los datos que le pone peligros.gd: {tipo, sala, hecho}. Sus dibujos van en "cosas" y se van con el
# mapa: aquí no se borran al salir de la escena, porque el mapa se guarda y se vuelve a él (partida.gd, dejar_mapa).
# Cómo pelea (21 dic, el dueño): se le puede disparar y pegar siempre, menos cuando es inmune, y el fuego le hace el doble. Lo que
# recibe los golpes es su "blanco" (Blanco, abajo): un cuerpo en el grupo "zombis", en el suelo justo delante de la flor, como los
# sacos del cocinero, con su barra de vida (barra_zombi.gd, más ancha). Mientras quede, la sala no está limpia. Ataca:
#   - escupiendo ácido, el del Glotón y el engendro: el chorro verde (Particulas.salpicar_hasta) hasta donde está Johnny y allí un
#     charco "sangre_gloton". Solo con Johnny dentro de la nave (desde la pared no ve las otras estancias). La flor no se mueve.
#   - con raíces del suelo (raiz_suelo.gd): revientan el suelo donde está Johnny, avisando antes. Esté en la estancia que esté.
# Al bajarle al 75, al 50 y al 25 % de la vida se suelta una válvula de riego (valvula_riego.gd: una en cada estancia pequeña, se
# suelta una al azar) y se vuelve INMUNE (la barra, gris) hasta que Johnny la cierra; la primera vez, Johnny grita que algo anda mal y que debería revisar las
# válvulas. Cada válvula cerrada la deja un estado más marchita, y con las tres cerradas ya se la puede matar.
extends Node2D

const ESTADOS := [preload("res://assets/sprites/planta-madre-viva-latido.png"),
	preload("res://assets/sprites/planta-madre-marchita1-latido.png"), preload("res://assets/sprites/planta-madre-marchita2-latido.png"),
	preload("res://assets/sprites/planta-madre-marchita3-latido.png"), preload("res://assets/sprites/planta-madre-muerta.png")]
const FOTOGRAMAS := 8
# La tira de raíces que cubre la pared de arriba de la nave, de punta a punta, por detrás de la planta y de los muebles (se repite: sus
# dos puntas casan). Late a la vez que la planta: sus 8 fotogramas, uno debajo de otro (tools/planta_madre.py). Al morir, seca y quieta
const RAICES := preload("res://assets/sprites/planta-madre-raices-pared-latido.png")
const RAICES_SECAS := preload("res://assets/sprites/planta-madre-raices-pared-secas.png")
const RAICES_BAJO := 4.0       # lo que baja la tira por debajo del pie del muro (el resto, en la cara de la pared)
# Lo que dura cada fotograma del latido: más despacio cuanto más marchita
const LATIDO := [0.11, 0.13, 0.16, 0.2]
# Lo que sube el dibujo por encima del pie del muro (21 dic, el dueño: la flor, en la pared y no en el suelo): la flor queda a caballo
# del pie del muro, más en la cara de la pared que en el suelo; las raíces de arriba se salen por lo alto del mapa
const SOBRE_PARED := 110.0

var datos: Dictionary
var mapa: Node
var nave: Dictionary
var dibujo: Sprite2D
var raices: Sprite2D
var estado := 0                # 0, viva; 1 a 3, marchita (las válvulas cerradas); 4, muerta
var latido := 0.0              # por dónde va el latido, en fotogramas (de ida y vuelta: 0 a 14)

# ── La pelea ── (números provisionales: se ajustan jugando)
const VIDA := 360
const UMBRALES := [0.75, 0.5, 0.25]   # al bajar de aquí se suelta una válvula y se vuelve inmune
const RADIO := 56.0           # lo ancho de su blanco
const DELANTE := 26.0         # su blanco, por delante del pie del muro (en el suelo, donde le llegan las balas)
const BOCA := 40.0            # lo alta que está la boca de la flor sobre su blanco (los números salen ahí: más arriba no se ven)
const FUEGO_X := 2.0          # lo que le hace el fuego, veces
const ACIDO_CADA := [2.2, 3.2]   # entre dos escupitajos (cada válvula cerrada, un poco más deprisa)
const RAIZ := preload("res://scripts/peligros/raiz_suelo.gd")
const VALVULA := preload("res://scripts/peligros/valvula_riego.gd")
const RAIZ_CADA := [3.4, 4.8]    # entre dos raíces del suelo (igual: más deprisa cuanto más marchita)
const VERDE := Color("#b9d12b")  # el ácido, como el del engendro (zombi_gigante.gd)
const SAVIA := [Color("#7a2f8f"), Color("#b04fc4"), Color("#5f8f3a")]   # lo que salta al darle

var blanco: Blanco
var valvulas: Array = []      # sus tres válvulas de riego (valvula_riego.gd)
var dibujo_x := 0.0
var liberadas := 0            # válvulas soltadas (la última sigue abierta hasta que Johnny la cierra)
var acido_t := 1.5
var raiz_t := 2.5
var raices_sacadas := 0       # (las que lleva: para las pruebas)
var sacude := 0.0
var destello := 0.0
var llamas: Llamas
var llamas_t := 0.0
var fuego_acc := 0.0          # el fuego, en pellizcos: el número sale cada medio segundo
var fuego_texto := 0.0
var fuego_resto := 0.0
var inmune_avisado := 0.0
var tiempo := 0.0
var vista := false            # ya apuntada en el bestiario (al entrar Johnny en la nave)


func montar(d: Dictionary, m: Node) -> void:
	datos = d
	mapa = m
	name = "PlantaMadre"   # no-tr (nombre de nodo)
	nave = m.sitio.apt.salas[d.sala]
	var c: float = m.CASILLA
	var x: float = (nave.c0 + nave.ancho / 2.0) * c
	var pared: float = nave.f0 * c
	# las raíces de la pared, justo por detrás de la planta
	raices = Sprite2D.new()
	raices.texture = RAICES
	raices.centered = false
	raices.scale = Vector2(2, 2)
	raices.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	raices.region_enabled = true
	raices.region_rect = Rect2(0, 0, nave.ancho * c / 2.0, RAICES_SECAS.get_height())
	raices.position = Vector2(nave.c0 * c, pared + 1.0)
	raices.offset = Vector2(0, -(RAICES_SECAS.get_height() * 2.0 - RAICES_BAJO + 1.0) / 2.0)
	m.cosas.add_child(raices)
	raices.set_meta("sala", d.sala)
	dibujo = Sprite2D.new()
	dibujo.centered = false
	dibujo.scale = Vector2(2, 2)
	poner_estado(estado)
	var ancho := dibujo.texture.get_width() * 2.0 / dibujo.hframes
	# Va en "cosas" (ordenadas por su "y") justo por delante del pie del muro, para que la cara de la pared no la corte: los muebles
	# de los lados, que están más abajo, le tapan las raíces, y Johnny pasa siempre por delante
	dibujo.position = Vector2(roundf((x - ancho / 2.0) / 2.0) * 2.0, pared + 2.0)
	dibujo.offset = Vector2(0, -(SOBRE_PARED + 2.0) / 2.0)
	dibujo_x = dibujo.position.x
	m.cosas.add_child(dibujo)
	# (y con la luz de lo que está en un muro, como las caras de muro: la de su habitación solo alumbra del pie del muro para abajo,
	# y la dejaba a oscuras. mapa.separar_salas no la cambia si ya lleva su sala)
	dibujo.set_meta("sala", d.sala)
	for v in d.get("valvulas", []):
		var nodo: Node2D = VALVULA.new()
		nodo.montar(v, self, m)
		m.cosas.add_child(nodo)
		valvulas.append(nodo)
	if d.get("hecho", false):   # (ya muerta, de otra vez)
		poner_estado(4)
		return
	# lo que recibe los golpes, en el suelo delante de la flor
	blanco = Blanco.new()
	blanco.planta = self
	blanco.position = Vector2(x, pared + DELANTE)
	m.cosas.add_child(blanco)
	var barra := Zombi.BARRA.new()
	barra.zombi = blanco
	barra.alto = -30.0   # (justo debajo de los pétalos: por encima de la flor ya no llega la cámara, que no pasa de lo alto del muro)
	barra.ancho = 41
	var sin_luz := CanvasItemMaterial.new()   # (que no la apague la penumbra del pie del muro)
	sin_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	barra.material = sin_luz
	blanco.add_child(barra)


# Un estado de la planta (marchitándose con cada válvula cerrada; 4, muerta), con su dibujo
func poner_estado(e: int) -> void:
	estado = e
	dibujo.texture = ESTADOS[e]
	dibujo.hframes = FOTOGRAMAS if e < 4 else 1
	dibujo.frame = 0
	if is_instance_valid(raices):
		raices.texture = RAICES if e < 4 else RAICES_SECAS
		raices.region_rect.position.y = 0


func _process(delta: float) -> void:
	if estado >= 4:
		return
	tiempo += delta
	pelear(delta)
	var vuelta := FOTOGRAMAS * 2 - 2
	latido = fmod(latido + delta / LATIDO[estado], vuelta)
	var f := int(latido)
	dibujo.frame = f if f < FOTOGRAMAS else vuelta - f
	raices.region_rect.position.y = dibujo.frame * RAICES_SECAS.get_height()


# ── La pelea ──

func inmune() -> bool:
	return blanco != null and blanco.inmune


# Cada paso: cómo tiembla y brilla al darle, sus llamas, y sus ataques
func pelear(delta: float) -> void:
	if not is_instance_valid(blanco):
		return
	sacude = maxf(0.0, sacude - delta)
	dibujo.position.x = dibujo_x + (2.0 if sacude > 0.0 and int(tiempo * 30.0) % 2 == 0 else 0.0)
	destello = maxf(0.0, destello - delta)
	dibujo.self_modulate = Color.WHITE.lerp(Color(1.6, 1.35, 1.6), destello / 0.1)
	llamas_t = maxf(0.0, llamas_t - delta)
	if llamas:
		llamas.fuerza = clampf(llamas_t / 0.4, 0.0, 1.0)
	fuego_texto += delta
	if fuego_acc >= 1.0 and fuego_texto >= 0.5:
		fuego_texto = 0.0
		Zombi.texto_flotante(blanco.get_parent(), blanco.global_position + Vector2(randf_range(-20, 10), -BOCA), str(roundi(fuego_acc)),
			Llamas.FUEGO[2], 16)
		fuego_acc = 0.0
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	if johnny == null or not johnny.vivo or johnny.get("escena"):
		return
	# las raíces del suelo, esté donde esté (dentro del invernadero)
	var zona: int = mapa.zona_en(mapa.to_local(johnny.global_position))
	if zona >= 0:
		raiz_t -= delta
		if raiz_t <= 0.0:
			raiz_t = randf_range(RAIZ_CADA[0], RAIZ_CADA[1]) * (1.0 - 0.1 * estado)
			sacar_raiz(johnny.global_position)
	# el ácido, solo con Johnny dentro de la nave
	if zona != datos.sala:
		acido_t = maxf(acido_t, 1.0)
		return
	if not vista:
		vista = true
		Bestiario.apuntar("planta_madre")
	acido_t -= delta
	if acido_t <= 0.0:
		acido_t = randf_range(ACIDO_CADA[0], ACIDO_CADA[1]) * (1.0 - 0.12 * estado)
		escupir(johnny.global_position)


# Unas raíces del suelo que revientan en "donde" (donde está Johnny), avisando antes
func sacar_raiz(donde: Vector2) -> void:
	raices_sacadas += 1
	var raiz: Node2D = RAIZ.new()
	raiz.quien = blanco
	raiz.position = (mapa.cosas.to_local(donde) / 2.0).round() * 2.0 - Vector2(0, RAIZ.ORDEN)   # (en píxel entero; ORDEN: nunca tapa a Johnny)
	mapa.cosas.add_child(raiz)


# Un escupitajo de ácido desde la boca de la flor hasta "hasta" (donde está Johnny), y allí su charco, como el del engendro
func escupir(hasta: Vector2) -> void:
	Sonido.tocar("chisporroteo")
	Sonido.tocar("chof")
	var desde: Vector2 = blanco.global_position
	var sitio := blanco.get_parent()
	var vuelo := lerpf(0.55, 0.95, clampf(desde.distance_to(hasta) / 500.0, 0.0, 1.0))
	Particulas.salpicar_hasta(blanco, sitio, desde, BOCA, hasta, VERDE, 50, vuelo)
	await get_tree().create_timer(vuelo, false).timeout
	if not is_instance_valid(sitio) or not sitio.is_inside_tree():
		return
	var charco: Node2D = Zombi.CHARCO.instantiate()
	charco.tipo = "sangre_gloton"
	charco.dueno = blanco if is_instance_valid(blanco) else null
	charco.position = ((hasta - sitio.global_position) / 2.0).round() * 2.0   # (en píxel entero del dibujo)
	sitio.add_child(charco)


# Un golpe (o una bala, o una explosión, o el fuego, si "fuego"): le quita vida, salvo inmune. Al llegar a un umbral se suelta una
# válvula y se vuelve inmune; no baja de ahí por mucho que le quite un golpe
func recibir(cuanto: float, fuerza: Vector2, color := Color.WHITE) -> void:
	if not is_instance_valid(blanco) or blanco.estado == "muerto":
		return
	var fuego := color == Llamas.FUEGO[2]
	if blanco.inmune:
		if tiempo - inmune_avisado >= 0.5:
			inmune_avisado = tiempo
			Zombi.texto_flotante(blanco.get_parent(), blanco.global_position + Vector2(0, -BOCA), Idioma.t("¡INMUNE!"),
				Color("#c8c8c8"), 16, true, 0.8)
		return
	var cantidad := maxi(1, roundi(cuanto))
	if fuego:
		# (el fuego llega a pellizcos pequeños: se le van sumando y se quita la parte entera)
		fuego_resto += cuanto * FUEGO_X
		cantidad = floori(fuego_resto)
		fuego_resto -= cantidad
		llamas_t = 0.6
		if llamas == null:
			llamas = Llamas.new()
			llamas.alto = BOCA + 50.0
			llamas.ancho = RADIO * 0.8
			blanco.add_child(llamas)
		if cantidad <= 0:
			return
	cantidad = ArmasCreadas.con_acido(blanco, cantidad)
	blanco.vida -= cantidad
	sacude = 0.2
	destello = 0.1
	if fuego:
		fuego_acc += cantidad
	else:
		Sonido.tocar("golpe")
		if color == Color.WHITE:
			Zombi.numero_golpe(blanco.get_parent(), blanco.global_position + Vector2(randf_range(-20, 10), -BOCA), cantidad)
		else:
			Zombi.texto_flotante(blanco.get_parent(), blanco.global_position + Vector2(randf_range(-20, 10), -BOCA), str(cantidad), color, 16)
		var hacia := -fuerza.normalized() if fuerza != Vector2.ZERO else Vector2.DOWN
		for i in 4:
			Particulas.soltar(blanco, blanco.global_position + Vector2(randf_range(-30, 30), -BOCA + randf_range(-20, 20)),
				hacia.rotated(randf_range(-0.9, 0.9)) * randf_range(60, 150), SAVIA[i % 3], 3, 0.4)
	if liberadas < UMBRALES.size() and blanco.vida <= ceili(VIDA * UMBRALES[liberadas]):
		blanco.vida = ceili(VIDA * UMBRALES[liberadas])
		soltar_valvula()
	elif blanco.vida <= 0:
		morir()


# Al llegar a un umbral: se suelta una válvula al azar de las que siguen envueltas y se vuelve inmune hasta que Johnny la cierra. La
# primera vez, Johnny grita. (Si no hubiera ninguna, que no pasa, se marchita sin más: nunca se queda inmune para siempre)
func soltar_valvula() -> void:
	liberadas += 1
	var envueltas := valvulas.filter(func(v): return is_instance_valid(v) and v.datos.estado == "envuelta")
	if envueltas.is_empty():
		poner_estado(mini(estado + 1, 3))
		return
	blanco.inmune = true
	envueltas.pick_random().soltar()
	Sonido.tocar("rugido")
	Temblor.temblar(8.0)
	if liberadas == 1:
		gritar()


func gritar() -> void:
	var partida := get_tree().current_scene
	if not partida.has_method("gran_aviso"):
		return
	partida.gran_aviso(Idioma.t("¡¡¡ALGO ANDA MAL!!!"), Tema.AMARILLO, 110.0, 0.95)
	await get_tree().create_timer(1.0, false).timeout
	if is_instance_valid(partida) and partida.is_inside_tree():
		partida.gran_aviso(Idioma.t("¡¡¡DEBERÍA REVISAR LAS VÁLVULAS!!!"), Tema.AMARILLO, 110.0, 2.4)


# Johnny ha cerrado la válvula que estaba suelta: un estado más marchita y ya se le puede volver a hacer daño
func valvula_cerrada() -> void:
	if not is_instance_valid(blanco) or not blanco.inmune:
		return
	blanco.inmune = false
	poner_estado(mini(estado + 1, 3))
	Sonido.tocar("siseo")


func morir() -> void:
	blanco.estado = "muerto"
	blanco.vida = 0
	blanco.remove_from_group("zombis")
	blanco.get_node("Choque").set_deferred("disabled", true)
	datos.hecho = true
	poner_estado(4)
	contar()
	dibujo.position.x = dibujo_x
	dibujo.self_modulate = Color.WHITE
	if llamas:
		llamas.fuerza = 0.0
	Sonido.tocar("rugido")
	Sonido.tocar("chof")
	Temblor.temblar(14.0)
	for i in 30:
		Particulas.soltar(blanco, blanco.global_position + Vector2(randf_range(-60, 60), -BOCA + randf_range(-40, 30)),
			Vector2.from_angle(randf() * TAU) * randf_range(60, 200), SAVIA[i % 3], randf_range(3, 5), 0.7)


# Muerta: cuenta como un durmiente más (no nace por partida.meter_zombi, que es quien los cuenta): a los matados de su ficha, y da su
# mutágeno y su premio, que cae delante de ella
func contar() -> void:
	var partida := get_tree().current_scene
	if partida == null or not partida.has_method("contar_matado") or partida.en_pruebas():
		return
	partida.muertos += 1
	partida.contar_matado("planta_madre")
	partida.llenar_mutageno(partida.mutageno_de("planta_madre"))
	partida.soltar_premio_durmiente(blanco.position + Vector2(0, 40))


# Lo que reciben los golpes: en el grupo "zombis" (con radio, vida y recibir_golpe), para que las balas, los golpes, las
# explosiones y el fuego le den. No se mueve. Lo que pasa al darle lo decide la planta (recibir)
class Blanco extends CharacterBody2D:
	var planta: Node
	var radio := RADIO
	var vida := VIDA
	var vida_max := VIDA
	var estado := "quieta"    # o "muerto"
	var inmune := false

	func _ready() -> void:
		add_to_group("zombis")
		set_meta("tipo", "planta_madre")
		collision_layer = 4    # como los zombis: choca con Johnny y no tapa la vista
		collision_mask = 0
		var choque := CollisionShape2D.new()
		choque.name = "Choque"
		var circulo := CircleShape2D.new()
		circulo.radius = radio
		choque.shape = circulo
		add_child(choque)

	func recibir_golpe(cantidad: int, fuerza: Vector2, _de_lleno := false, _de_aliado := false) -> void:
		planta.recibir(cantidad, fuerza)

	# (como un zombi: lo usan las pruebas para limpiar la sala de golpe)
	func morir() -> void:
		if estado != "muerto":
			planta.morir()

	# Daño sin golpe (el fuego, que llega con su color, y los estados)
	func herir(cantidad: float, color := Color.WHITE) -> void:
		planta.recibir(cantidad, Vector2.ZERO, color)
