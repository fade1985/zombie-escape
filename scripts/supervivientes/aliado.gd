# Un superviviente (SurvivorNPC y Ally del JS: src/props.js y src/entities.js). Según "modo":
#   - "encerrado": en el baño de su apartamento, temblando, hasta que Johnny limpia el piso y se le arrima.
#   - "equipo": sigue a Johnny en fila india por donde él ha pasado (sus huellas: seguir) y usa lo suyo: el policía y
#     el militar disparan al zombi más cercano; la médica cura a Johnny cada pocos segundos y al limpiar cada piso.
#     Los que atacan van a por los zombis que ven (cazar): si ven uno y no lo tienen a tiro, dejan la fila y se le
#     acercan; cuando no queda ninguno a la vista, vuelven a su puesto.
#     Los del centro comercial: el ferretero da martillazos a los que se le acercan, el técnico suelta
#     una descarga que deja quieto al zombi más cercano y, con la farmacéutica, los charcos de veneno y ácido le
#     hacen a Johnny la mitad (eso lo mira johnny.gd: charcos_a_medias).
#     En la horda (supervivientes.gd) se queda delante de la puerta forzando la cerradura ("forzando"): tiene
#     vida, los zombis van a por él y, si cae, se queda tumbado hasta que Johnny lo levanta.
#     La farmacéutica, en su rescate (escolta.gd), va herida ("herida"): cojea detrás de Johnny, despacio, con su
#     vida encima; los zombis van a por ella como en la horda y, si cae, igual.
#   - "vecino": rescatado en otra partida, espera en su habitación de las viviendas a que Johnny se le arrime.
# Los seis (policía, médica y militar de los Apartamentos; ferretero, farmacéutica y técnico del centro comercial) se
# dibujan con su hoja de PixelLab (HOJAS: assets/sprites/superviviente-<id>, hechas con tools/superviviente.py al
# tamaño y estilo de Johnny). El dibujo con formas del JS (persona.gd) queda para quien no tenga hoja.
class_name Aliado
extends CharacterBody2D

signal herido(cae: bool)   # en la horda: le han dado (y si se ha caído)

const RADIO := 14.0        # para los zombis: a qué distancia le alcanzan
# La fila india (seguir): cada uno va SEPARACION unidades por detrás del anterior, siguiendo las huellas de Johnny
const SEPARACION := 52.0   # Johnny → primero, primero → segundo... (radios: Johnny 18 + aliado 14, y un poco de aire)
const HUELLA_CADA := 12.0  # Johnny deja una huella cada tantas unidades que anda
const HUELLAS_TOPE := 40   # huellas que se guardan: 40 × 12 = 480 unidades, de sobra para 4 aliados (el último a 208)
const CERCA := 36.0        # si su huella cae a menos de esto de Johnny (ha vuelto sobre sus pasos), espera
const SALTO := 60.0        # Johnny más lejos de esto de su última huella (nadie seguía, o un teletransporte): rastro nuevo
const SIN_RASTRO := 45.0   # sin rastro aún para su puesto, espera a esta distancia de Johnny, cada uno en su ángulo
# Las huellas de Johnny, de la más vieja a la más nueva. Es una sola lista para todos los aliados (static): la apunta el
# primero que pasa por seguir() en cada fotograma (los demás ven que Johnny no ha andado HUELLA_CADA desde la última y
# no repiten) y se borra al montar otra sala (supervivientes.al_montar)
static var huellas := PackedVector2Array()
const BALA := preload("res://escenas/armas/bala.tscn")
const CHARCOS := ["veneno", "acido", "toxico", "porqueria"]   # los que la farmacéutica deja a medias (la porquería del Glotón lleva ácido)
const RUMBOS := ["e", "se", "s", "so", "o", "no", "n", "ne"]
const LINEA := Color("#1d1b2c")
const PAPEL := Color("#fff8ea")
const ALCANCE := 400.0     # a qué distancia disparan el policía y el militar (los demás llevan el suyo: "alcance")
# La caza (cazar): a qué distancia ve a los zombis, a cuánto de Johnny deja de ir a por ellos, y lo rápido que va
const VISTA := 460.0       # (algo menos de media pantalla)
const CORREA := 420.0
const CAZA_RAPIDEZ := 190.0   # un poco menos que Johnny (210): no se le adelanta
const VIDA := 100          # la vida en la horda (HORDA.vida en el JS)
const DESTELLO := preload("res://escenas/personajes/destello.gdshader")   # el blanco al recibir un golpe (como los zombis)
# Los que tienen hoja de PixelLab (tools/superviviente.py). "boca": dónde está la boca del arma en cada dirección, en
# píxeles del dibujo desde los pies (como en armas.gd; lo dice la herramienta al montar la hoja). "fogonazo": a los
# cuántos segundos de empezar lo suyo sale el fogonazo (ahí sale la bala), llega el pinchazo de la jeringa (ahí cura),
# el martillo da en el suelo (ahí pega) o salta el chispazo del aparato (ahí sale la descarga): la acción son 8
# fotogramas a 15 por segundo y el fogonazo está en el 4º. La farmacéutica no tiene acción (lo suyo no tiene gesto)
const HOJAS := {
	"policia": {"hoja": preload("res://assets/sprites/superviviente-policiagpt.tres"), "fogonazo": 0.2,
		"boca": {"s": Vector2(2, -32), "se": Vector2(10, -35), "e": Vector2(22, -33), "ne": Vector2(17, -35),
			"n": Vector2(12, -36), "no": Vector2(-19, -34), "o": Vector2(-23, -33), "so": Vector2(-11, -35)}},
	"medico": {"hoja": preload("res://assets/sprites/superviviente-medicagpt.tres"), "fogonazo": 0.27},
	"militar": {"hoja": preload("res://assets/sprites/superviviente-militargpt.tres"), "fogonazo": 0.2,
		"boca": {"s": Vector2(-4, -32), "se": Vector2(16, -34), "e": Vector2(22, -34), "ne": Vector2(15, -36),
			"n": Vector2(7, -35), "no": Vector2(-16, -36), "o": Vector2(-23, -34), "so": Vector2(-18, -34)}},
	# (el ferretero, desde el 1 dic, el de PixelLab a 160 reducido, como el técnico: su martillo da en el suelo en el
	# 6º fotograma, no en el 4º)
	"ferretero": {"hoja": preload("res://assets/sprites/superviviente-ferretero160.tres"), "fogonazo": 0.33},
	# (la farmacéutica, desde el 1 dic, la de PixelLab a 160 reducida, con su cojera dibujada: "cojear_<dir>")
	"farmaceutica": {"hoja": preload("res://assets/sprites/superviviente-farmaceutica160.tres")},
	# (el técnico, desde el 1 dic, el de PixelLab a 160 reducido: tools/superviviente_160_montar.py)
	"tecnico": {"hoja": preload("res://assets/sprites/superviviente-tecnico160.tres"), "fogonazo": 0.2},
	# (el informático joven, desde el 31 dic, el de PixelLab a 160 reducido, piloto de drones: al levantar el mando, en el
	# 4º fotograma, sale el dron)
	"programador": {"hoja": preload("res://assets/sprites/superviviente-programador160.tres"), "fogonazo": 0.2},
	# (la limpiadora de noche, desde el 31 dic, la de PixelLab a 160 reducida: con el brazo estirado, en el 5º fotograma, sale la lejía)
	"limpiadora": {"hoja": preload("res://assets/sprites/superviviente-limpiadora160.tres"), "fogonazo": 0.27},
	"recepcionista": {"hoja": preload("res://assets/sprites/superviviente-recepcionista.tres"), "fogonazo": 0.4},
}
# El fogonazo de pixelfx (fogonazo.gd) de cada arma de los que disparan: el policía, el de la pistola, y el militar,
# que dispara en ráfagas, el de la MP5 (sus llamas se van turnando)
const FOGONAZO_ARMA := {"pistola": "pistola", "rifle": "mp5"}

var def: Dictionary
var modo := "equipo"
var johnny: Node2D
var partida: Node
var idx := 0               # su puesto en la fila (0, el que va justo detrás de Johnny)
var es_vecino := false     # viene de las viviendas (y "casa" es su sitio en su habitación: Viviendas.casa)
var casa := Vector2.ZERO
var asustado := true       # encerrado: mientras quedan zombis en el piso
var tiempo := 0.0
var direccion := "s"
var hab_t := 0.0           # lo que falta para usar lo suyo
var calma := 0.0           # recién acabada la presentación de un jefe, lo que le falta para poder atacar (la pone
                           # ui/presentacion.gd: Mutaciones.TRAS_PRESENTACION, el mismo respiro que las mutaciones)
var rafaga := 0            # balas que quedan de la ráfaga
var rafaga_t := 0.0
var rayo_t := 0.0          # la descarga del técnico (lo que le queda por verse) y adónde va
var rayo_a := Vector2.ZERO
var forzando := false
var sitio_forzar := Vector2.ZERO
var mira_forzar := Vector2.UP
var con_tarjeta := false   # la recepcionista abriendo los tornos (tornos.gd): pasa la tarjeta en vez de trastear
var ganzua_t := 0.0        # cuánto falta para las próximas chispitas de la cerradura (trastear)
var chispitas: Array = []  # las que vuelan: {p (junto a él), v, t}; se pintan en "encima", que luce sin luz
var herida := false        # la farmacéutica, mientras Johnny la lleva a las escaleras (escolta.gd)
var vida := VIDA
var caido := false
var inv_t := 0.0
var golpe_t := 0.0
var levantar := 0.0        # de 0 a 1: lo que lleva Johnny levantándole (lo pone supervivientes.gd)
var dicho := ""            # lo que acaba de decir (encima de su cabeza: decir) y desde cuándo
var dicho_t := 99.0
var dicho_etiqueta: Label = null   # la frase que tiene encima ahora mismo (decir; callar la quita)
var pidio := false         # ya ha dicho «¡NO ME DEJES AQUÍ!» (supervivientes.gd)
var vivo: bool:
	get: return not caido

var cuerpo: Node2D         # su dibujo: la Persona (formas) o, con hoja, el nodo que lleva la sombra y el sprite
var persona: Persona = null   # el dibujo con formas (quien no tenga hoja)
var sprite: AnimatedSprite2D = null   # la hoja de PixelLab (HOJAS)
var accion_t := -1.0       # con hoja: lo que lleva lo suyo (disparo, ráfaga, cura, martillazo o descarga); -1, nada
var accion_cura := 0       # con hoja: lo que curará la médica cuando llegue el pinchazo (0: nada pendiente)
var accion_zombi: Node2D = null   # con hoja: a quién le llegará el martillazo o la descarga (null: a nadie)
var programando := false   # el informático joven, encerrado delante de su mesa (hackeo.gd)
var mirada := Vector2.DOWN # hacia dónde mira (y apunta)
var presa: Node2D = null   # la caza (cazar): el zombi al que va, si ha dejado la fila por él
var cazando := false       # ha dejado la fila: sigue con los zombis que vea hasta que no quede ninguno a la vista
var volviendo := false     # ha dejado la caza por quedarse lejos de Johnny: hasta estar en su puesto, no vuelve a salir
var agente: NavigationAgent2D   # le busca el camino rodeando paredes y muebles (como a los zombis)
var encima: Node2D         # la vida, el bocadillo y su nombre, por encima de todo


func preparar(datos: Dictionary, en_modo: String) -> void:
	def = datos
	modo = en_modo
	add_to_group("aliados")
	collision_layer = 0
	collision_mask = 1   # solo choca con paredes y muebles
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var forma := CollisionShape2D.new()
	var circulo := CircleShape2D.new()
	circulo.radius = RADIO
	forma.shape = circulo
	add_child(forma)
	agente = NavigationAgent2D.new()
	agente.path_desired_distance = 12.0
	agente.target_desired_distance = 12.0
	agente.path_max_distance = 60.0
	add_child(agente)
	if HOJAS.has(def.id):
		# con hoja de PixelLab: la sombra y el sprite, colocados como los de Johnny (los pies 16 por debajo del centro)
		cuerpo = Node2D.new()
		var sombra := Sombra.new()
		sombra.position = Vector2(0, 16)
		sombra.ancho = 50.0
		sombra.alto = 16.0
		cuerpo.add_child(sombra)
		sprite = AnimatedSprite2D.new()
		sprite.sprite_frames = HOJAS[def.id].hoja
		sprite.position = Vector2(0, 16)
		sprite.scale = Vector2(2, 2)
		sprite.centered = false
		sprite.offset = Vector2(-48, -78)   # los pies de la casilla de la hoja (tools/superviviente.py)
		sprite.material = ShaderMaterial.new()
		sprite.material.shader = DESTELLO
		sprite.play("reposo_s")
		cuerpo.add_child(sprite)
	else:
		persona = Persona.new()
		persona.look = def.look
		persona.arma = def.get("arma", "")
		persona.paso = randf() * 6.0
		cuerpo = persona
	add_child(cuerpo)
	encima = Node2D.new()
	encima.z_index = 40
	# sin que le afecte la luz: con el apagón, si no, su bocadillo sale casi negro (F19)
	var sin_luz := CanvasItemMaterial.new()
	sin_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	encima.material = sin_luz
	encima.draw.connect(dibujar_encima)
	add_child(encima)
	hab_t = randf_range(0.4, def.habilidad.cada)


func _physics_process(delta: float) -> void:
	tiempo += delta
	inv_t = maxf(0.0, inv_t - delta)
	golpe_t = maxf(0.0, golpe_t - delta)
	for c in chispitas:
		c.t -= delta
		c.p += c.v * delta
		c.v.y += 260.0 * delta   # (caen)
	chispitas = chispitas.filter(func(c): return c.t > 0.0)
	rayo_t = maxf(0.0, rayo_t - delta)
	calma = maxf(0.0, calma - delta)
	dicho_t += delta
	cuerpo.rotation = 0.0
	cuerpo.position = Vector2.ZERO
	if persona:
		persona.retroceso = maxf(0.0, persona.retroceso - delta * 10.0)
		persona.fogonazo = persona.retroceso > 0.6
	match modo:
		"encerrado":
			# tiembla de miedo mientras quedan zombis; luego mira a Johnny
			if asustado and programando:   # (el informático joven, de espaldas, en su ordenador)
				animar("reposo", Vector2.UP)
			elif asustado:
				cuerpo.position.x = sin(tiempo * 40.0) * 1.2
				animar("reposo", Vector2.DOWN)
			else:
				animar("reposo", johnny.global_position - global_position)
		"vecino":
			animar("reposo", johnny.global_position - global_position)
		"equipo":
			if forzando:
				forzar()
			elif herida:
				cojear()
			elif calma > 0.0 and ataca():
				# recién presentado el jefe: en la fila, sin ir a por nadie ni atacar (su cuenta sigue corriendo: si la
				# tiene lista, ataca en cuanto se le acabe la calma)
				hab_t -= delta
				seguir()
			else:
				if not cazar():
					seguir()
				if johnny.vivo:
					habilidad(delta)
	# andar: el paso avanza con lo rápido que va
	var rapidez := velocity.length() if modo == "equipo" and not caido else 0.0
	if persona:
		persona.blanco = golpe_t > 0.0
		persona.paso += delta * (4.0 + rapidez / 22.0 if rapidez > 20.0 else 0.0)
		persona.andando = minf(1.0, rapidez / 150.0)
		persona.mueve = velocity.normalized() if rapidez > 1.0 else Vector2.ZERO
	else:
		dibujar_hoja(delta, rapidez)
	encima.queue_redraw()


# En fila india por donde ha pasado Johnny: el primero (idx 0) va a la huella que queda SEPARACION unidades por
# detrás de él siguiendo su camino, el segundo al doble, y así. Las huellas solo cambian cuando Johnny anda: si él se
# para, cada uno llega a su sitio y se queda quieto. Se queda donde está (sin moverse):
#   - si su huella ha quedado pegada a Johnny (ha vuelto sobre sus pasos: él pasa a través, que no chocan);
#   - si Johnny anda y su huella está más lejos de él que el propio aliado (acaba de dar media vuelta, o va y viene
#     en una pelea): espera a que el rastro le llegue, en vez de correr hacia atrás o bailotear.
# Si el rastro aún no llega hasta su puesto (recién montada la sala, recién unido), espera junto a Johnny en un sitio
# fijo por puesto (SIN_RASTRO), para no quedarse amontonado encima de él
func seguir() -> void:
	var j: Vector2 = johnny.global_position
	pisar_huellas(j)
	var meta := huella_a(j, SEPARACION * (idx + 1))
	if not meta.is_finite():
		meta = j + Vector2.from_angle(PI * 0.75 + idx * TAU / Supervivientes.MAX_EQUIPO) * SIN_RASTRO
	var anda: bool = johnny.velocity.length() > 20.0
	if meta.distance_to(j) < CERCA or (anda and meta.distance_to(j) > global_position.distance_to(j) + 4.0):
		velocity = Vector2.ZERO
		move_and_slide()   # quieto (y si al montar la sala ha caído medio dentro de una pared, esto lo saca)
	else:
		ir_a(meta, 420.0)
	if velocity.length() > 20.0:
		animar("andar", velocity)
	else:
		animar("reposo", mirada)


# Apunta una huella de Johnny si ha andado HUELLA_CADA desde la última (y tira la más vieja si hay de más). Si ha
# aparecido de golpe lejos de la última (SALTO: nadie le seguía mientras tanto, o un teletransporte de las pruebas),
# el rastro empieza de nuevo: el tramo recto hasta aquí cruzaría paredes
static func pisar_huellas(donde: Vector2) -> void:
	if not huellas.is_empty():
		var d := huellas[huellas.size() - 1].distance_to(donde)
		if d < HUELLA_CADA:
			return
		if d > SALTO:
			huellas.clear()
	huellas.append(donde)
	if huellas.size() > HUELLAS_TOPE:
		huellas.remove_at(0)


# El punto que queda a "atras" unidades por detrás de Johnny siguiendo sus huellas: se parte de donde está él y se va
# hacia la más vieja, tramo a tramo, hasta gastar esa distancia. Si el rastro no llega tan lejos, Vector2.INF
static func huella_a(desde: Vector2, atras: float) -> Vector2:
	var p := desde
	for i in range(huellas.size() - 1, -1, -1):
		var d := p.distance_to(huellas[i])
		if d >= atras:
			return p.lerp(huellas[i], atras / d)   # cae en este tramo
		atras -= d
		p = huellas[i]
	return Vector2.INF


# Al montar otra sala (supervivientes.al_montar): el rastro era del mapa viejo y el equipo aparece junto a Johnny
static func borrar_huellas() -> void:
	huellas.clear()


# Va hacia "meta" por el camino (rodeando paredes y muebles), frenando al llegar
func ir_a(meta: Vector2, rapidez: float) -> void:
	var falta := global_position.distance_to(meta)
	if falta <= 2.0:
		velocity = Vector2.ZERO
		return
	agente.target_position = meta
	var siguiente := agente.get_next_path_position()
	if agente.is_navigation_finished() or siguiente.distance_to(global_position) < 1.0:
		siguiente = meta   # ya está en el último tramo (o el camino aún no está listo): derecho
	velocity = global_position.direction_to(siguiente) * minf(rapidez, falta * 6.0)
	move_and_slide()
	# lo que se ha movido de verdad: si la meta cae dentro de una pared o un mueble, se queda pegado a él en reposo en vez
	# de "andar" sin avanzar
	velocity = get_real_velocity()


# En la horda: ¿está ya en su sitio delante de la puerta? (la cerradura no avanza mientras va de camino)
func en_su_sitio() -> bool:
	return global_position.distance_to(sitio_forzar) < 16.0


# En la horda: a su sitio delante de la puerta, y ahí trastea de espaldas (o tumbado, si ha caído)
func forzar() -> void:
	if caido:
		tumbar()
		return
	ir_a(sitio_forzar, 220.0)
	animar("andar" if velocity.length() > 20.0 else "reposo", mira_forzar)
	if en_su_sitio() and velocity.length() <= 20.0:
		if con_tarjeta:
			pasar_tarjeta()
		else:
			trastear()


# La recepcionista abriendo los tornos (tornos.gd): cada poco, su gesto de pasar la tarjeta, y el lector pita
func pasar_tarjeta() -> void:
	ganzua_t -= get_physics_process_delta_time()
	if ganzua_t > 0.0:
		return
	ganzua_t = Tornos.PASA
	if sprite and accion_t < 0.0:
		empezar_accion()
	get_tree().create_timer(HOJAS.get(def.id, {}).get("fogonazo", 0.3), false).timeout.connect(Sonido.tocar.bind("pitido"))


# ¿Tiene su hoja un dibujo de forzar la cerradura en la dirección en que mira? (solo de frente y de espaldas)
func forzar_con_dibujo() -> bool:
	return sprite != null and not con_tarjeta and sprite.sprite_frames.has_animation("forzar_" + direccion)


# Si su hoja tiene la cojera dibujada (la farmacéutica de PixelLab, 1 dic): entonces, herida, no se menea el cuerpo
func cojea_con_dibujo() -> bool:
	return sprite != null and sprite.sprite_frames.has_animation("cojear_" + direccion)


# Forzando la cerradura (M63): echado hacia la puerta, trastea a golpecitos (un empujón corto y vuelve, con un temblor
# de las manos) y de vez en cuando salta una chispita de la cerradura con un clic metálico
func trastear() -> void:
	# (con dibujo propio de forzar —la médica de GPT, de frente y de espaldas—, el dibujo ya se agacha y trastea solo
	# (dibujar_hoja): sin el meneo; las chispitas y el clic se quedan)
	if not forzar_con_dibujo():
		var golpe := pow(maxf(0.0, sin(tiempo * 7.0)), 3.0)   # (casi todo el rato 0 y, a ratos, un empujón corto)
		cuerpo.position = mira_forzar * (2.0 + golpe * 6.0) + Vector2(0, 2.0)   # (inclinado y un poco agachado)
		cuerpo.rotation = sin(tiempo * 31.0) * 0.05 + mira_forzar.x * 0.1
	ganzua_t -= get_physics_process_delta_time()
	if ganzua_t > 0.0:
		return
	ganzua_t = randf_range(0.6, 1.4)
	# (a la altura de las manos: con hoja mide el doble que con formas; en la sala oscura, sin luz, como el bocadillo)
	# (de espaldas, la cerradura queda tapada: saltan sobre todo a los lados, para que asomen)
	var cerradura := mira_forzar * Vector2(16.0, 4.0) + Vector2(0, -20 if persona else -40)
	for i in 4:
		chispitas.append({"p": cerradura + Vector2(randf_range(-3, 3), randf_range(-3, 3)),
			"v": Vector2(randf_range(60, 140) * (1 if i % 2 else -1), randf_range(-70, -10)), "t": randf_range(0.2, 0.35)})
	Sonido.tocar("ganzua")


# Herida (escolta.gd): va detrás de Johnny, despacio y cojeando (o tumbada, si ha caído)
func cojear() -> void:
	if caido:
		tumbar()
		return
	var hacia := global_position.direction_to(johnny.global_position)
	ir_a(johnny.global_position - hacia * 60.0, Escolta.VELOCIDAD)
	if velocity.length() > 20.0:
		# la cojera: a cada paso se hunde un poco y se ladea (si su hoja no la tiene dibujada: cojea_con_dibujo)
		if not cojea_con_dibujo():
			var paso := sin(tiempo * 7.0)
			cuerpo.position.y = absf(paso) * 2.5
			cuerpo.rotation = paso * 0.08
		animar("andar", velocity)
	else:
		animar("reposo", johnny.global_position - global_position)


func habilidad(delta: float) -> void:
	var h: Dictionary = def.habilidad
	hab_t -= delta
	if h.tipo == "curar":
		if hab_t <= 0.0:
			hab_t = h.cada
			if sprite and johnny.vivo and johnny.vida < johnny.vida_tope():
				# con hoja: el gesto de la jeringa mirando a Johnny, y cura cuando llega el pinchazo (dibujar_hoja)
				animar("reposo", johnny.global_position - global_position)
				empezar_accion()
				accion_cura = h.cura
			else:
				curar(h.cura)
		return
	if h.tipo == "charcos":
		return   # lo suyo no se usa: se nota en los charcos (johnny.gd)
	if h.tipo == "lejia":
		tirar_lejia(h)
		return
	if h.tipo == "avisar":
		avisar(h)
		return
	if h.tipo == "dron":
		soltar_dron(h)
		return
	var blanco := zombi_cercano()
	if h.tipo == "golpear" or h.tipo == "aturdir":
		if blanco:
			var hacia := blanco.global_position - global_position
			animar("reposo", hacia)
			if hab_t <= 0.0 and hacia.length() < rango() + blanco.radio:
				hab_t = h.cada
				if sprite:
					# con hoja: alza el martillo (o saca el aparato), y pega cuando llega el golpe (dibujar_hoja)
					empezar_accion()
					accion_zombi = blanco
				elif h.tipo == "golpear":
					martillazo(blanco, hacia)
				else:
					descarga(blanco)
		return
	if blanco:
		var hacia := blanco.global_position - global_position
		animar("reposo", hacia)
		if hab_t <= 0.0 and rafaga == 0 and hacia.length() < rango() + blanco.radio:
			rafaga = h.rafaga
			rafaga_t = 0.0
			hab_t = h.cada
			if sprite:
				# con hoja: saca el arma, y la primera bala sale cuando llega el fogonazo
				empezar_accion()
				rafaga_t = HOJAS[def.id].fogonazo
	if rafaga > 0:
		rafaga_t -= delta
		if rafaga_t <= 0.0:
			if blanco:
				disparar(blanco)
			rafaga -= 1
			rafaga_t = h.get("hueco", 0.0)


# Si lo suyo es atacar (el policía y el militar disparan, el ferretero da martillazos, el técnico suelta descargas); la
# médica y la farmacéutica, no
func ataca() -> bool:
	return def.habilidad.tipo in ["disparar", "golpear", "aturdir"]


# La caza: el acompañante va a por los zombis que ve aunque rompa la fila. Si ve uno (despierto, sin niebla ni muro
# en medio, a menos de VISTA) y no lo tiene a tiro, deja la fila y se le acerca hasta tenerlo; desde ahí sigue con los
# que vea (quieto, si ya los tiene a tiro) hasta que no quede ninguno a la vista: entonces vuelve a su puesto. Si
# Johnny se le aleja más de CORREA, lo deja y vuelve, y no sale otra vez hasta estar en la fila. Los que no atacan (la
# médica, la farmacéutica) nunca la dejan. Devuelve si está de caza (si no, seguir() lleva el paso)
func cazar() -> bool:
	if not johnny.vivo or not ataca():
		presa = null
		cazando = false
		return false
	var lejos_j := global_position.distance_to(johnny.global_position)
	if volviendo:
		if lejos_j > SEPARACION * (idx + 1) + CERCA:
			return false
		volviendo = false
	if presa and not is_instance_valid(presa):
		presa = null   # ha desaparecido del todo (otra sala): a la fila
		cazando = false
	elif presa and (presa.get("estado") == "muerto" or not presa.visible or global_position.distance_to(presa.global_position) > VISTA):
		presa = null   # ha caído (o lo ha perdido de vista): el siguiente que vea
	if presa == null:
		var z := zombi_cercano()
		if z == null:
			cazando = false
			return false
		if not cazando and global_position.distance_to(z.global_position) < rango() + z.radio:
			return false   # lo tiene a tiro desde la fila: lo ataca desde ahí, como siempre
		presa = z
		cazando = true
	if lejos_j > CORREA:
		presa = null
		cazando = false
		volviendo = true
		return false
	pisar_huellas(johnny.global_position)   # el rastro de Johnny sigue apuntándose mientras tanto
	var hacia := presa.global_position - global_position
	if hacia.length() > rango() + presa.radio - 10.0:   # (un poco más adentro, para no quedarse en el borde justo)
		ir_a(presa.global_position, CAZA_RAPIDEZ)
		if velocity.length() > 20.0:
			animar("andar", velocity)
	else:
		velocity = Vector2.ZERO
		move_and_slide()
		animar("reposo", hacia)
	return true


# A qué distancia alcanza lo suyo: el martillo y la descarga llevan el suyo; las balas, ALCANCE
func rango() -> float:
	return def.habilidad.get("alcance", ALCANCE)


# El zombi despierto más cercano que se ve (sin un muro en medio ni la niebla por encima)
func zombi_cercano() -> Node2D:
	var mejor: Node2D = null
	var cerca := VISTA
	for z in get_tree().get_nodes_in_group("zombis"):
		if z.get("dormido") or z.get("estado") == "muerto" or not z.visible or z.get("bajo_tierra"):   # (la rata topo)
			continue
		var d := global_position.distance_to(z.global_position)
		if d >= cerca:
			continue
		var rayo := PhysicsRayQueryParameters2D.create(global_position, z.global_position, 1)
		if get_world_2d().direct_space_state.intersect_ray(rayo).is_empty():
			cerca = d
			mejor = z
	return mejor


func disparar(blanco: Node2D) -> void:
	var hacia := global_position.direction_to(blanco.global_position).rotated(randf_range(-0.04, 0.04))
	var bala := BALA.instantiate()
	bala.velocidad = hacia * 620.0
	bala.dano = def.habilidad.dano
	bala.de_aliado = true
	bala.radio = 4.0
	bala.vida = 520.0 / 620.0
	get_parent().add_child(bala)
	Sonido.tocar("disparo_aliado")
	# el disparo se oye, como los de Johnny (johnny.oir_disparo): despierta a los zombis dormidos de alrededor (M43)
	for z in get_tree().get_nodes_in_group("zombis"):
		if z.has_method("oir_disparo"):
			z.oir_disparo(global_position)
	animar("reposo", hacia)
	var boca: Vector2
	if persona:
		persona.retroceso = 1.0
		# sale de la boca del arma (en su mano)
		boca = global_position + Vector2(cos(hacia.angle()) * 13, 3 + sin(hacia.angle()) * 9) 			+ hacia * (34.0 if def.get("arma", "") == "rifle" else 24.0) * persona.s
	else:
		# con hoja: la boca del arma del dibujo (en píxeles desde los pies, x2 para pasar a unidades; los pies van
		# 16 por debajo del centro), como en johnny.gd
		var b: Vector2 = HOJAS[def.id].boca[direccion] * 2.0
		boca = global_position + Vector2(b.x, 16.0 + b.y)
	# la bala de verdad va a ras de suelo y se dibuja a la altura de la boca, bajando enseguida (bala.gd)
	var alt := 13.0 if persona else 50.0
	bala.altura = alt
	bala.global_position = boca + Vector2(0, alt)
	Luz.destello(self, boca, 100.0, 0.07)
	# El fogonazo de pixelfx en la boca, como el de Johnny (johnny.disparar): se ordena como la bala (que va a ras de
	# suelo), pero hacia los lados y hacia abajo, siempre delante de él
	var suelo := boca.y + alt
	var orden := suelo if hacia.y < -0.3 else maxf(suelo, global_position.y + 2.0)
	Fogonazo.soltar(get_parent(), FOGONAZO_ARMA.get(def.get("arma", ""), ""), boca, hacia.angle(), orden)


func _ready() -> void:
	# su fogonazo, preparado para que el primer disparo no pare el juego (al empezar la partida todavía no hay cámara)
	if FOGONAZO_ARMA.has(def.get("arma", "")):
		get_tree().create_timer(0.5).timeout.connect(preparar_fogonazo)
	if def.get("habilidad", {}).get("tipo", "") == "curar":   # la médica: su curación (M56)
		get_tree().create_timer(0.5).timeout.connect(func():
			if is_inside_tree():
				EfectoSuelo.precalentar(get_parent(), "curacion"))


func preparar_fogonazo() -> void:
	if is_inside_tree():
		Fogonazo.precalentar(get_parent(), FOGONAZO_ARMA.get(def.get("arma", ""), ""))


# El ferretero: un martillazo al zombi que tiene encima (con hoja, en el fotograma en que el martillo da abajo; con
# formas, la mano baja de golpe: persona.gd, con el retroceso). A un jefe le dice que el golpe es de un superviviente
# (el Glotón no salpica a Johnny con su ácido)
func martillazo(z: Node2D, hacia: Vector2) -> void:
	if z is Minijefe:
		z.recibir_golpe(def.habilidad.dano, hacia.normalized() * 160.0, false, true)
	else:
		z.recibir_golpe(def.habilidad.dano, hacia.normalized() * 160.0)
	if persona:
		persona.retroceso = 1.0
	Sonido.tocar("barrido")
	Particulas.anillo(z, z.global_position, 22.0, Color("#ff9a3c"), 0.2)


# El técnico: una descarga que deja quieto un momento al zombi (sin hacerle daño); el rayo se dibuja encima
func descarga(z: Node2D) -> void:
	if "aturdido" in z:
		z.aturdido = maxf(z.aturdido, def.habilidad.segundos)
	rayo_t = 0.25
	rayo_a = z.global_position + Vector2(0, -24)
	Sonido.tocar("calambre")
	for i in 5:
		Particulas.soltar(z, rayo_a, Vector2.from_angle(randf() * TAU) * randf_range(60.0, 140.0), Color("#bff4ff"), 3.0, 0.25)


# La limpiadora de noche: tira lejía a los "cuantos" durmientes más cercanos que ve (lejia.gd), que reciben más daño hasta que mueren.
# No vuelve a tirar hasta "cada" segundos después de que caiga el último de ellos (así nunca hay más de tres). A los jefes, no
var empapados: Array = []

func tirar_lejia(h: Dictionary) -> void:
	if empapados.any(func(z): return is_instance_valid(z) and z.estado != "muerto" and z.is_inside_tree()):
		hab_t = h.cada
		return
	empapados = []
	if hab_t > 0.0:
		return
	var cerca := zombis_a_la_vista(h.alcance)
	if cerca.is_empty():
		hab_t = 0.3   # (vuelve a mirar en un momento)
		return
	empapados = cerca.slice(0, h.cuantos)
	hab_t = h.cada
	decir(Idioma.t("¡A desinfectar!"))
	if sprite:
		animar("reposo", empapados[0].global_position - global_position)
		empezar_accion()
		await get_tree().create_timer(HOJAS[def.id].fogonazo, false).timeout
		if not is_inside_tree() or caido:
			empapados = []
			return
	Sonido.tocar("barrido")
	for z in empapados:
		if is_instance_valid(z) and z.estado != "muerto":
			var bote := Lejia.new()
			bote.a = z
			bote.position = position + Vector2(0, -30)
			get_parent().add_child(bote)


# Los durmientes despiertos (sin jefes) que ve a menos de "lejos", del más cercano al más lejano
func zombis_a_la_vista(lejos: float) -> Array:
	var lista := get_tree().get_nodes_in_group("zombis").filter(func(z):
		if not z is Zombi or z.dormido or z.estado == "muerto" or z.lejia or not z.visible or z.get("bajo_tierra") \
				or global_position.distance_to(z.global_position) > lejos:
			return false
		var rayo := PhysicsRayQueryParameters2D.create(global_position, z.global_position, 1)
		return get_world_2d().direct_space_state.intersect_ray(rayo).is_empty())
	lista.sort_custom(func(a, b): return global_position.distance_squared_to(a.global_position) < global_position.distance_squared_to(b.global_position))
	return lista


# El informático joven: lanza su dron (dron.gd) hacia el zombi más cercano que ve. Uno a la vez: hasta "cada" segundos después de que
# se lo rompan no saca otro
var dron: Node2D = null

func soltar_dron(h: Dictionary) -> void:
	if is_instance_valid(dron) and dron.vivo:
		hab_t = h.cada
		return
	if hab_t > 0.0:
		return
	var z := zombi_cercano()
	if z == null:
		hab_t = 0.3   # (vuelve a mirar en un momento)
		return
	var hacia := z.global_position - global_position
	if sprite:
		animar("reposo", hacia)
		empezar_accion()
	hab_t = h.cada
	decir(Idioma.t("¡A por el dron!"))
	# sale cuando levanta el mando (si para entonces ha caído, no)
	if sprite:
		await get_tree().create_timer(HOJAS[def.id].fogonazo, false).timeout
		if not is_inside_tree() or caido:
			return
	dron = Dron.new()
	dron.vida = h.vida
	dron.dura = h.dura
	dron.atrae = h.atrae
	# entre los dos, sin meterse en una pared
	var rayo := PhysicsRayQueryParameters2D.create(global_position, global_position + hacia.normalized() * minf(hacia.length() * 0.6, 150.0), 1)
	var choca := get_world_2d().direct_space_state.intersect_ray(rayo)
	dron.position = rayo.to if choca.is_empty() else choca.position - hacia.normalized() * 24.0
	get_parent().add_child(dron)


# La recepcionista: si un zombi va a pegar a Johnny por la espalda (le falta "antes" segundos o menos para el zarpazo, o
# ya lo está echando) grita «¡Detrás!» y le sale una marca encima; luego descansa "cada" segundos
func avisar(h: Dictionary) -> void:
	if hab_t > 0.0:
		return
	var z := por_detras(h.antes)
	if z == null:
		return
	hab_t = h.cada
	decir(Idioma.t("¡Detrás!"))
	Sonido.tocar("pitido")
	partida.supervivientes.texto_flotante(z.global_position + Vector2(0, -70), "!", Tema.TINTA, 18, 0.8)   # (como el de los avisos de la línea de abajo («¡Ese zombi lleva la llave...!»): la letra del juego a 16, hueso (Tema.TINTA) con el contorno oscuro de 4; antes, rojo y grande)


# El zombi que va a pegar a Johnny por la espalda dentro de "antes" segundos (o null). La espalda: más de 110° entre
# hacia donde mira Johnny y donde está el zombi
func por_detras(antes: float) -> Node2D:
	var mira: Vector2 = Vector2.from_angle(RUMBOS.find(johnny.direccion) * TAU / 8.0) if johnny.direccion in RUMBOS 		else Vector2.DOWN
	for z in get_tree().get_nodes_in_group("zombis"):
		if z.get("estado") == "muerto" or z.get("dormido") or z.get("dano") == 0:
			continue
		var hacia: Vector2 = z.global_position - johnny.global_position
		if absf(mira.angle_to(hacia)) < deg_to_rad(110.0):
			continue
		var falta: float = hacia.length() - z.radio - johnny.RADIO - z.alcance
		if z.estado == "zarpazo" and not z.zarpazo_dado:
			return z
		if z.estado == "andar" and falta / maxf(z.velocidad, 1.0) <= antes:
			return z
	return null


# ¿Va con Johnny alguien que deja a medias los charcos (la farmacéutica)? Lo pregunta johnny.gd al pisar uno
static func charcos_a_medias(arbol: SceneTree) -> float:
	for a in arbol.get_nodes_in_group("aliados"):
		if a.modo == "equipo" and a.def.habilidad.tipo == "charcos":
			return a.def.habilidad.parte
	return 1.0


# La médica: cura a Johnny (si le hace falta): encima de él, la columna de luz verde, las cruces y el anillo (M66)
func curar(cuanto: int) -> void:
	if not johnny.vivo or johnny.vida >= johnny.vida_tope():
		return
	johnny.curar(cuanto)
	Sonido.tocar("curar")
	partida.numero(johnny.position, "+%d" % cuanto, Tema.VERDE)
	EfectoSuelo.soltar(johnny, "curacion", Vector2.ZERO)   # (M56 y M66: la columna de luz, las cruces y el anillo; le sigue)


# El piso se ha quedado limpio (la médica cura un poco más)
func al_limpiar() -> void:
	if def.habilidad.has("al_limpiar"):
		curar(def.habilidad.al_limpiar)


# Le alcanza un zarpazo (solo pasa en la horda y en la escolta: es cuando los zombis van a por él). "_quien", el zombi
# que pega: solo lo mira Johnny (la skin del glotón)
func recibir_dano(cantidad: int, _quien = null) -> void:
	if inv_t > 0.0 or caido:
		return
	vida -= cantidad
	Sonido.tocar("dano")
	inv_t = 0.5
	golpe_t = 0.15
	partida.numero(position, "-%d" % cantidad, Tema.ROJO)
	if vida <= 0:
		vida = 0
		caido = true
		remove_from_group("presa")
	herido.emit(caido)


func levantarse() -> void:
	caido = false
	Sonido.tocar("curar")
	vida = VIDA / 2
	inv_t = 1.5
	levantar = 0.0
	add_to_group("presa")


# ¿Va este zombi a por él en vez de a por Johnny? (presaDe del JS: si le pilla más cerca, o si Johnny se ha
# alejado demasiado de él)
func presa_de(z: Node2D, jugador: Node2D, lejos: float) -> bool:
	if not (forzando or herida) or caido:
		return false
	var dp := z.global_position.distance_to(jugador.global_position)
	var da := z.global_position.distance_to(global_position)
	return da < dp * 0.8 or jugador.global_position.distance_to(global_position) > lejos


# Lo dice encima de su cabeza, como los avisos de Johnny (el de la llave): amarillo, en mayúsculas, sube un poco y se
# apaga. Va de hijo suyo, así que le sigue mientras anda
func decir(texto: String, color := Tema.AMARILLO) -> void:   # (color: blanco, lo que pide un vecino de los trasteros)
	dicho = texto
	dicho_t = 0.0
	callar()
	texto = texto.to_upper()
	var etiqueta := Label.new()
	etiqueta.text = texto
	etiqueta.theme = Tema.crear()
	var grande := texto.length() <= 30
	etiqueta.add_theme_font_size_override("font_size", 32 if grande else 16)   # nítida solo a 16 o 32
	etiqueta.add_theme_color_override("font_color", color)
	etiqueta.add_theme_constant_override("outline_size", 8 if grande else 4)
	etiqueta.add_theme_color_override("font_outline_color", Color(0.11, 0.1, 0.17))
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.size = Vector2(900, 40)
	var alto := -64.0 if persona else -104.0
	etiqueta.position = Vector2(-450, alto - 40.0)
	etiqueta.z_index = 50
	etiqueta.z_as_relative = false
	var sin_luz := CanvasItemMaterial.new()   # (sin que le afecte la luz, como su nombre)
	sin_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	etiqueta.material = sin_luz
	add_child(etiqueta)
	dicho_etiqueta = etiqueta
	var vida := 2.4
	var tween := etiqueta.create_tween().set_parallel()
	tween.tween_property(etiqueta, "position:y", etiqueta.position.y - 24.0, vida).set_ease(Tween.EASE_OUT)
	tween.tween_property(etiqueta, "modulate:a", 0.0, 0.5).set_delay(vida - 0.5)
	tween.chain().tween_callback(etiqueta.queue_free)


# Quita la frase que tenga encima (al unirse al equipo, el «¡NO ME DEJES AQUÍ!»)
func callar() -> void:
	if is_instance_valid(dicho_etiqueta):
		dicho_etiqueta.queue_free()
	dicho_etiqueta = null


func rumbo(v: Vector2) -> String:
	return RUMBOS[wrapi(roundi(v.angle() / (TAU / 8.0)), 0, 8)]


# Hacia dónde mira (y apunta el arma). "que" ("andar" o "reposo") ya lo saca el dibujo de lo rápido que va
func animar(_que: String, hacia: Vector2) -> void:
	if hacia.length() > 0.1:
		mirada = hacia.normalized()
		direccion = rumbo(hacia)
	if persona:
		persona.mira = mirada
		persona.apunte = mirada.angle()


# Tumbado en el suelo (ha caído en la horda o en la escolta): la Persona se gira −90°; la hoja tiene su postura de
# caído, que solo está dibujada mirando abajo (dibujar_hoja)
func tumbar() -> void:
	velocity = Vector2.ZERO
	mirada = Vector2.DOWN
	direccion = "s"
	if persona:
		persona.rotation = -PI / 2.0
		persona.position = Vector2(0, 6)
		persona.mira = Vector2.DOWN


# Con hoja: empieza lo suyo (sacar y disparar el arma, o la jeringa) en la dirección en que mira
func empezar_accion() -> void:
	accion_t = 0.0
	sprite.speed_scale = 1.0
	poner_animacion("ataque_" + direccion, true)


# Con hoja: elige la animación (caído, lo suyo, andar o reposo) en la dirección en que mira, y el blanco del golpe
func dibujar_hoja(delta: float, rapidez: float) -> void:
	sprite.material.set_shader_parameter("destello", 0.85 if golpe_t > 0.0 else 0.0)
	if caido:
		poner_animacion("caer_s")   # se desploma y se queda tumbado (no se repite)
		accion_zombi = null
		return
	if accion_t >= 0.0:
		accion_t += delta
		if accion_cura > 0 and accion_t >= HOJAS[def.id].fogonazo:
			curar(accion_cura)   # el pinchazo de la médica
			accion_cura = 0
		if accion_zombi and accion_t >= HOJAS[def.id].fogonazo:
			# el martillo da abajo o salta el chispazo: si el zombi sigue ahí, le llega
			if is_instance_valid(accion_zombi) and accion_zombi.get("estado") != "muerto":
				if def.habilidad.tipo == "golpear":
					martillazo(accion_zombi, accion_zombi.global_position - global_position)
				else:
					descarga(accion_zombi)
			accion_zombi = null
		poner_animacion("ataque_" + direccion)
		if sprite.is_playing():
			return
		accion_t = -1.0   # ha acabado: vuelve a lo de siempre
	if modo == "encerrado" and asustado and programando:
		poner_animacion("teclear_n")   # el informático joven, en su ordenador (en bucle)
		sprite.speed_scale = 1.0
		return
	if forzando and rapidez <= 20.0 and en_su_sitio() and forzar_con_dibujo():
		poner_animacion("forzar_" + direccion)   # agachada trasteando con la ganzúa (en bucle)
		sprite.speed_scale = 1.0
		return
	if rapidez > 20.0 and herida and cojea_con_dibujo():
		poner_animacion("cojear_" + direccion)   # arrastrando la pierna mordida (en bucle)
		sprite.speed_scale = 1.0
	elif rapidez > 20.0:
		poner_animacion("andar_" + direccion)
		sprite.speed_scale = ritmo_andar(rapidez)
	else:
		poner_animacion("reposo_" + direccion)
		sprite.speed_scale = 1.0


# El paso va según lo que avanza de verdad, como Johnny (johnny.gd, PASO, pero con un solo número para todas
# las direcciones): más despacio al arrancar y al frenar
func ritmo_andar(rapidez: float) -> float:
	var fotogramas := sprite.sprite_frames.get_frame_count(sprite.animation)
	var fps := sprite.sprite_frames.get_animation_speed(sprite.animation)
	return (rapidez / 140.0 * fotogramas) / fps


# Pone "andar_se", "ataque_n"... Si solo cambia la dirección, sigue por el mismo fotograma (como zombi.gd).
# "otra_vez" la vuelve a empezar aunque ya estuviera puesta
func poner_animacion(nombre: String, otra_vez := false) -> void:
	if not sprite.sprite_frames.has_animation(nombre):
		nombre = "reposo_" + direccion
	if sprite.animation == nombre and not otra_vez:
		return
	var mismo_estado := sprite.animation.get_slice("_", 0) == nombre.get_slice("_", 0)
	var fotograma := sprite.frame
	var avance := sprite.frame_progress
	sprite.play(nombre)
	if otra_vez:
		sprite.frame = 0
	elif mismo_estado:
		sprite.set_frame_and_progress(fotograma % sprite.sprite_frames.get_frame_count(nombre), avance)


# Por encima de todo: su vida en la horda, el círculo para levantarlo, el bocadillo y
# su nombre
func dibujar_encima() -> void:
	var letra := Tema.FUENTE
	if rayo_t > 0.0:
		# la descarga: un zigzag de su aparato al zombi, que cambia cada poco (con hoja, desde la punta del aparato,
		# que apunta adonde mira a la altura del pecho)
		var desde := Vector2(0, -6) if persona else Vector2(0, -32) + mirada * 26.0
		var hasta := rayo_a - global_position
		var pts := PackedVector2Array([desde])
		var lado := (hasta - desde).orthogonal().normalized()
		for i in range(1, 6):
			pts.append(desde.lerp(hasta, i / 6.0) + lado * randf_range(-9.0, 9.0))
		pts.append(hasta)
		Formas.polilinea(encima, pts, LINEA, 6.0)
		Formas.polilinea(encima, pts, Color("#bff4ff"), 3.0)
	# las chispitas de la cerradura (trastear), blancas y amarillas
	for i in chispitas.size():
		encima.draw_rect(Rect2(chispitas[i].p - Vector2(1.5, 1.5), Vector2(3, 3)), Color.WHITE if i % 2 else Tema.AMARILLO)
	# con hoja mide lo que Johnny (el doble que el dibujo con formas): la vida y el bocadillo van más arriba
	var alto := -64.0 if persona else -104.0
	if forzando or herida:
		var barra := Rect2(-22, alto + 14, 44, 5)
		encima.draw_rect(barra.grow(2), LINEA)
		encima.draw_rect(barra, Color("#3a1d24"))
		var color := Color.WHITE if golpe_t > 0.0 else Tema.VERDE if vida > VIDA * 0.35 else Tema.ROJO
		encima.draw_rect(Rect2(barra.position, Vector2(barra.size.x * vida / VIDA, barra.size.y)), color)
		if caido:
			Formas.arco(encima, Vector2.ZERO, 60.0, 0.0, TAU, 48, Color(Tema.AMARILLO, 0.35 + sin(tiempo * 8.0) * 0.2), 3.0)
			if levantar > 0.0:
				Formas.arco(encima, Vector2.ZERO, 60.0, -PI / 2.0, -PI / 2.0 + levantar * TAU, 48, Tema.AMARILLO, 6.0)
			texto(letra, Idioma.t("Quédate a su lado para levantarlo"), Vector2(0, 86), 16, Tema.AMARILLO)
	# el nombre (lo que es: «Médica»), solo en su habitación de los trasteros (las viviendas): en el edificio, ya no
	if modo == "vecino":
		texto(letra, Supervivientes.nombre_de(def), Vector2(0, 42), 16, Color.WHITE)   # (el nombre, ya traducido)


func texto(letra: Font, cual: String, donde: Vector2, tamano: int, color: Color) -> void:
	encima.draw_string_outline(letra, donde + Vector2(-200, 0), cual, HORIZONTAL_ALIGNMENT_CENTER, 400, tamano, 4, LINEA)
	encima.draw_string(letra, donde + Vector2(-200, 0), cual, HORIZONTAL_ALIGNMENT_CENTER, 400, tamano, color)
