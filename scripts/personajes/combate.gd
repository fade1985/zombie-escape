# El combate nuevo de Johnny (rama combate-nuevo; sale de la prueba de poc/combate). Es un hijo suyo (johnny.combate) con
# todo lo que hace con el cuerpo: la cadena de golpes, el golpe cargado, la embestida y el parry. johnny.gd le pregunta en
# los sitios justos (atacar, golpear, animar, esquivar, recibir_dano) y lo demás se queda aquí, para tocarlo sin
# revolver ese archivo. Las armas de fuego no pasan por aquí (solo el parry, que vale con cualquier cosa en la mano).
#
#   ATACAR   toque: cadena de cuatro golpes, el último en redondo · mantener: golpe cargado (al soltarlo; justo al
#            llenarse pega más) · esquivando: embestida
#   PARRY    para el golpe (o lo que le lancen) si llega mientras está abierto; al zombi que lo daba lo echa atrás. Al
#            fallarlo hay un respiro sin poder repetirlo; al acertarlo, no. (Contraatacar y devolver proyectiles: talentos)
#   ESQUIVAR corta cualquier gesto (johnny.esquivar)
#
# Para que no se sienta tosco: los botones pulsados un pelín antes de tiempo se recuerdan (MARGEN) y el golpe se acerca
# solo a su objetivo (iman). Con el disparo asistido, el joystick del móvil y el bot, los golpes salen solos y seguidos
# (intentar_atacar sin "a_mano"): encadenan, pero ni cargan ni embisten.
#
# El daño: un arma da varias veces más golpes que antes, así que cada uno quita una parte (FUERZA) de lo que dice
# armas.gd. La cadena entera de la fregona tumba a un zombi normal, que antes caía en tres golpes en el mismo tiempo.
class_name Combate
extends Node2D

# Cada golpe, en segundos con la fregona (las demás, según su "ritmo"): cuándo llega, desde cuándo se puede encadenar el
# siguiente y cuánto dura; y por cuánto multiplica el daño y el empuje. "espejo": el dibujo al revés (viene del otro
# lado); "giro": en redondo; "fuerte": con más parón y temblor
const CADENA := [
	{"impacto": 0.07, "cancela": 0.16, "dura": 0.29, "fuerza": 1.0, "empuje": 0.6},
	{"impacto": 0.07, "cancela": 0.16, "dura": 0.29, "fuerza": 1.0, "empuje": 0.6, "espejo": true},
	{"impacto": 0.08, "cancela": 0.19, "dura": 0.33, "fuerza": 1.3, "empuje": 0.8},
	{"impacto": 0.11, "cancela": 0.32, "dura": 0.42, "fuerza": 1.8, "empuje": 1.5, "giro": true, "fuerte": true},
]
const EMBESTIDA := {"impacto": 0.12, "cancela": 0.2, "dura": 0.3, "fuerza": 1.6, "empuje": 1.0, "fuerte": true, "embiste": true}
const CARGADO := {"impacto": 0.06, "cancela": 0.24, "dura": 0.38, "fuerza": 1.6, "empuje": 2.0, "fuerte": true, "cargado": true}
const RITMO := 1.8           # el "ritmo" de la fregona (armas.gd): con él, los tiempos de arriba tal cual
const FUERZA := 0.6          # la parte del daño del arma que quita un golpe de la cadena
# La motosierra es otra cosa: pocos golpes, lentos y con todo su daño
const APARTE := {"motosierra": {"ritmo": 0.6, "fuerza": 1.0}}
const JEFE := 0.6            # y lo que les llega a los jefes, que tienen su vida pensada para el combate de antes
const SEGUIR := 0.45         # lo que aguanta la cadena sin dar el siguiente golpe

const CARGA := 0.42          # lo que tarda en llenarse el golpe cargado
const CARGA_FUERZA := 4.6    # lo que multiplica lleno (vacío, lo de CARGADO)...
const JUSTO := 0.2           # ...y, soltado en este rato desde que se llena, por JUSTO_FUERZA
const JUSTO_FUERZA := 1.4

const IMAN := 95.0           # lo que se le acerca de más, fuera de su alcance, al que tiene delante
const IMAN_ANCHO := 0.9      # radianes a cada lado de donde apunta
const MARGEN := 0.18         # lo que se recuerda un botón pulsado antes de tiempo

const PARRY := 0.24          # lo que está abierto
const PARRY_ESPERA := 0.32   # y, si no ha parado nada, lo que tarda en poder repetirse
const PARADO := 0.2          # recién parado un golpe: ni otro que llegue a la vez, ni lo que traiga detrás (empujones, charcos...)
const EMPUJON := 230.0       # lo que echa atrás al zombi que daba el golpe

const ESPEJO := {"e": "o", "o": "e", "se": "so", "so": "se", "ne": "no", "no": "ne", "s": "s", "n": "n"}
const AZUL := Color("#bff6ff")
const CHISPA := Color("#ffe27a")
const LLENO := Color("#ffe9b0")

var j: Node2D                # Johnny
var pedidos := {}            # los botones pulsados que esperan su momento: {acción: segundos que le quedan}
var golpe := {}              # el golpe en curso (uno de los de arriba, con sus tiempos ya puestos al ritmo del arma)
var siguiente := {}          # el que toca dar ahora en vez del de la cadena (embestida, cargado)
var combo := 0               # por cuál de la cadena va
var combo_t := 0.0
var cargando := false
var carga := 0.0             # de 0 a 1
var lleno_t := -1.0          # lo que lleva lleno (-1: aún no)
var carga_angulo := 0.0
var parry_t := 0.0
var parry_espera := 0.0
var parry_angulo := 0.0
var parado_t := 0.0
var posando := false         # si el dibujo lo lleva él (pintar) y no johnny.animar


func _ready() -> void:
	j = get_parent()
	z_index = 4
	var propio := CanvasItemMaterial.new()
	propio.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED   # el arco del parry y las chispas se ven a oscuras
	material = propio


# ── Los botones ──

# Lo primero de cada paso de Johnny, pase lo que pase: los relojes
func contar(delta: float) -> void:
	for accion in pedidos:
		if accion != "atacar" or parry_t <= 0.0:   # (el golpe pedido durante un parry espera a que se cierre: no se pierde)
			pedidos[accion] -= delta
	parry_t = maxf(parry_t - delta, 0.0)
	parry_espera = maxf(parry_espera - delta, 0.0)
	parado_t = maxf(parado_t - delta, 0.0)
	combo_t -= delta
	if combo_t <= 0.0:
		combo = 0
	if cargando:
		cargar(delta)
	queue_redraw()


# Con los mandos en su sitio (ni caído, ni en una escena): esquivar y parar, que cortan lo que sea
func mandos(pedido: Vector2) -> void:
	for accion in ["atacar", "esquivar", "parry"]:
		if Input.is_action_just_pressed(accion):
			pedidos[accion] = MARGEN
	if pide("esquivar") and j.esquiva_espera <= 0.0:
		pedidos.esquivar = 0.0
		j.esquivar(pedido)
	elif pide("parry") and parry_espera <= 0.0 and j.esquiva_t <= 0.0:
		pedidos.parry = 0.0
		parar()


func pide(accion: String) -> bool:
	return pedidos.get(accion, 0.0) > 0.0


# Si el arma de cuerpo a cuerpo necesita saber hacia dónde se apunta aunque ya no se pulse nada (apuntar_libre)
func atento() -> bool:
	return cargando or pide("atacar")


# El botón de atacar en el modo libre con un arma de cuerpo a cuerpo: cada paso, con el ángulo al que apunta. Un toque es
# un golpe; si sigue pulsado cuando acaba, empieza a cargar
func boton(angulo: float) -> void:
	carga_angulo = angulo
	var pulsado := Input.is_action_pressed("atacar")
	if cargando:
		if not pulsado:
			soltar_carga()
	elif pide("atacar"):
		if puede(true):
			pedidos.atacar = 0.0
			j.intentar_atacar(angulo, true)
	elif pulsado and puede(true) and j.ataque_t < 0.0 and j.esquiva_t <= 0.0 and not Garaje.prohibido(j.huecos[j.mano]):
		cargando = true
		carga = 0.0
		lleno_t = -1.0


# Si puede salir un golpe ya
func puede(a_mano: bool) -> bool:
	if j.esquiva_t > 0.0:
		return a_mano and j.esquiva_t < j.ESQUIVA * 0.6   # (embestida; los que salen solos no: se está apartando)
	return j.espera <= 0.0 and parry_t <= 0.0 and not cargando


# Se corta todo lo que estuviera haciendo (esquivar, caerse, cambiar de arma...). El dibujo lo recoge johnny.animar
func cortar() -> void:
	if not golpe.is_empty() and j.ataque_t >= 0.0:
		j.espera = 0.0
		j.ataque_t = -1.0
		j.golpe_pendiente = false
	golpe = {}
	siguiente = {}
	cargando = false
	parry_t = 0.0
	soltar_pose()


# ── Los golpes ──

# Empieza un golpe hacia "angulo" con el arma "w" (lo llama johnny.atacar). Devuelve hacia dónde va de verdad (el imán)
func empezar(angulo: float, w: Dictionary) -> float:
	var paso: Dictionary = siguiente
	siguiente = {}
	if paso.is_empty():
		if j.esquiva_t > 0.0:
			paso = EMBESTIDA
			combo = 2   # (detrás entran los dos golpes gordos de la cadena)
			j.acabar_esquiva()
		else:
			paso = CADENA[combo % CADENA.size()]
			combo += 1
	golpe = paso.duplicate()
	var ritmo := ritmo_de(w)
	for k in ["impacto", "cancela", "dura"]:
		golpe[k] = paso[k] / ritmo
	golpe.fuerza = paso.fuerza * float(aparte().get("fuerza", FUERZA))
	golpe.avance = Vector2.ZERO
	combo_t = golpe.dura + SEGUIR
	# el imán: se gira hacia el que tiene delante y se le acerca lo que falte. Si está andando hacia atrás, no (se aparta)
	var embiste: bool = paso.has("embiste")
	var lejos := 60.0 if embiste else 0.0
	var blanco := iman(angulo, w.alcance + IMAN + lejos)
	var largo := 110.0 if embiste else 0.0
	if blanco:
		var hacia: Vector2 = blanco.global_position - j.global_position
		angulo = hacia.angle()
		var huye: bool = j.velocity.length() > 60.0 and j.velocity.normalized().dot(hacia.normalized()) < -0.3
		largo = 0.0 if huye and not embiste else clampf(hacia.length() - blanco.radio - minf(42.0, w.alcance * 0.7), 0.0, IMAN + lejos)
	if largo > 6.0:
		golpe.avance = Vector2.from_angle(angulo) * largo / golpe.impacto
		j.estela_t = 0.0
	golpe.dir = j.direccion_de(Vector2.from_angle(angulo))
	return angulo


# Lo que falta para poder dar el siguiente: a mano se encadena en cuanto se puede; los que salen solos, al acabar
func hueco(a_mano: bool) -> float:
	return golpe.cancela if a_mano else golpe.dura


func aparte() -> Dictionary:
	return APARTE.get(j.huecos[j.mano], {})


func ritmo_de(w: Dictionary) -> float:
	return clampf(w.ritmo / RITMO * float(aparte().get("ritmo", 1.0)), 0.2, 2.5)


# El que tiene más a mano hacia donde apunta (o casi), que vea; null si no hay
func iman(angulo: float, lejos: float) -> Node2D:
	var mejor: Node2D = null
	var nota := INF
	var mapa := get_tree().get_first_node_in_group("mapa")
	for z in get_tree().get_nodes_in_group("zombis"):
		var hacia: Vector2 = z.global_position - j.global_position
		var d: float = hacia.length() - z.radio
		var desvio := absf(angle_difference(angulo, hacia.angle()))
		if d > lejos or desvio > IMAN_ANCHO or d + desvio * 90.0 >= nota:
			continue
		if z.get("sentado") or (z.has_method("escondida") and z.escondida()) or (mapa and mapa.oculto(z.global_position)) \
				or not j.se_ve(z):
			continue
		nota = d + desvio * 90.0
		mejor = z
	return mejor


# Si se está echando encima del que va a golpear: Johnny va a esa velocidad, sin hacer caso a los mandos (son centésimas)
func lanzado() -> bool:
	return j.golpe_pendiente and not golpe.is_empty() and golpe.avance != Vector2.ZERO


# Lo que se mueve mientras golpea, carga o para, sobre lo que andaría
func frena() -> float:
	if cargando or parry_t > 0.0:
		return 0.55
	return 0.6 if j.ataque_t >= 0.0 and not golpe.is_empty() else 1.0


# El daño que hace un golpe a "zombi" sobre el del arma ("paso": el golpe; vacío, el de siempre, el arma tal cual)
func fuerza(zombi: Node2D, paso: Dictionary) -> float:
	if paso.is_empty() or j.golpe_letal:
		return 1.0
	return paso.fuerza * (JEFE if zombi.has_method("morder") else 1.0)


# El parón y el temblor de un golpe que ha dado a "tocados" (los llama johnny.golpear)
func impacto(paso: Dictionary, parada: float, tocados: int, mata: bool) -> void:
	var fuerte: bool = paso.get("fuerte", false)
	Temblor.parar(parada * (1.4 if fuerte else 0.7) + (j.PARADA_FUERTE if mata else 0.0), true)
	Temblor.temblar((6.0 if fuerte else 2.0) + tocados)
	if fuerte:
		Sonido.tocar("golpazo")


# ── El golpe cargado ──

func cargar(delta: float) -> void:
	if j.mano != "cuerpo" or not j.vivo:
		cargando = false
		return
	carga = minf(carga + delta / CARGA * ritmo_de(j.arma()), 1.0)
	if carga >= 1.0:
		if lleno_t < 0.0:
			lleno_t = 0.0
			Sonido.tocar("cargado")
			Particulas.anillo(j.get_parent(), j.global_position + Vector2(0, 8), 44.0, LLENO, 0.25)
		lleno_t += delta


func soltar_carga() -> void:
	cargando = false
	var justo := lleno_t >= 0.0 and lleno_t < JUSTO
	siguiente = CARGADO.duplicate()
	siguiente.fuerza = lerpf(CARGADO.fuerza, CARGA_FUERZA, carga) * (JUSTO_FUERZA if justo else 1.0)
	combo = 0
	j.intentar_atacar(carga_angulo, true)
	siguiente = {}   # (si no ha podido salir, que no lo dé el siguiente)
	if justo:
		Zombi.texto_flotante(j.get_parent(), j.global_position + Vector2(0, -78), Idioma.t("¡JUSTO!"), LLENO, 18, true)


# ── El parry ──

func parar() -> void:
	cortar()
	parry_t = PARRY
	parry_espera = PARRY + PARRY_ESPERA
	parry_angulo = Vector2.from_angle(j.DIRS.find(j.direccion) * PI / 4).angle()
	Sonido.tocar("alzar")


# ¿Para este golpe? (lo primero que mira johnny.recibir_dano). Solo los que da alguien, él o lo que ha lanzado: el agua, el
# fuego o una explosión no tienen a quién parar
func para(quien, peligro: String) -> bool:
	if not is_instance_valid(quien) or peligro != "":
		return false
	if parado_t > 0.0:
		return true
	if parry_t <= 0.0:
		return false
	parado_t = PARADO
	parry_t = 0.12        # (sigue abierto un pelín, por si llegan dos golpes casi a la vez)
	parry_espera = 0.0    # el que acierta puede volver a parar al momento
	var dir: Vector2 = j.global_position.direction_to(quien.global_position)
	if dir == Vector2.ZERO:
		dir = Vector2.from_angle(parry_angulo)
	parry_angulo = dir.angle()
	j.direccion = j.direccion_de(dir)
	Temblor.parar(0.11, true)
	Temblor.temblar(6.0)
	Tactil.vibracion()
	Sonido.tocar("parry")
	var sala: Node = j.get_parent()
	var punto: Vector2 = j.global_position + dir * 26.0
	for i in 18:
		Particulas.soltar(sala, punto + Vector2(0, -18), dir.rotated(randf_range(-1.1, 1.1)) * randf_range(90.0, 330.0),
			CHISPA if i % 3 else Color.WHITE, 4.0 if i % 4 == 0 else 2.0, randf_range(0.15, 0.35))
	Particulas.anillo(sala, punto, 52.0, AZUL, 0.25)
	Zombi.texto_flotante(sala, j.global_position + Vector2(0, -92), Idioma.t("¡PARRY!"), AZUL, 32, true)
	# el zombi que daba el golpe de cerca sale hacia atrás, encogido (los que no se encogen, como el gigante, ni se mueven)
	if quien is Zombi and quien.estado == "zarpazo":
		quien.encogerse()
		if quien.estado == "golpe":
			quien.velocity = dir * EMPUJON * quien.empuje
	return true


# ── El dibujo ──

# Pone el dibujo de Johnny mientras golpea, carga o para con un arma de cuerpo a cuerpo (lo llama johnny.animar); dice si
# lo ha puesto él. El fotograma va con el reloj del golpe, no con el de la animación: así el arma está en su sitio justo
# cuando pega, dure lo que dure
func pintar(rapidez: float) -> bool:
	if j.mano != "cuerpo":
		return soltar_pose()
	var momento: float = Armas.datos(j.huecos.cuerpo).momento
	if j.ataque_t >= 0.0 and not golpe.is_empty():
		var t: float = j.ataque_t
		var k: float = momento * t / golpe.impacto if t < golpe.impacto \
			else lerpf(momento, 1.0, (t - golpe.impacto) / (golpe.dura - golpe.impacto))
		var dir: String = golpe.dir
		if golpe.has("giro"):
			# en redondo: el dibujo del golpe dando la vuelta por las ocho direcciones
			var desde: float = golpe.impacto * 0.6
			var v: float = (t - desde) / (golpe.cancela - desde)
			if v >= 0.0 and v < 1.0:
				dir = j.DIRS[posmod(j.DIRS.find(dir) - int(v * 8.0), 8)]
				k = momento
		return poner(dir, k, rapidez, golpe.has("espejo"))
	if cargando:
		return poner(j.direccion, momento * 0.4, rapidez)
	if parry_t > 0.0 or parado_t > 0.0:
		return poner(j.direccion, momento * (0.6 if parado_t <= 0.0 else 1.0), rapidez)
	return soltar_pose()


# El fotograma "k" (0 a 1) del golpe hacia "dir"; con "espejo", el del lado contrario dado la vuelta. Si anda, el que trae
# las piernas andando (tools/golpe_andando.py)
func poner(dir: String, k: float, rapidez: float, espejo := false) -> bool:
	var s: AnimatedSprite2D = j.sprite
	var hacia: String = ESPEJO[dir] if espejo else dir
	var nombre := "ataque_" + hacia
	if rapidez > 20.0 and s.sprite_frames.has_animation("ataqueandando_" + hacia):
		nombre = "ataqueandando_" + hacia
	if not posando:
		posando = true
		j.partir_cintura(false)
	if s.animation != nombre:
		s.animation = nombre
	s.pause()
	s.flip_h = espejo
	s.set_frame_and_progress(int(clampf(k, 0.0, 0.999) * s.sprite_frames.get_frame_count(nombre)), 0.0)
	return true


# Le devuelve el dibujo a johnny.animar (siempre false: ya no lo pinta él)
func soltar_pose() -> bool:
	if posando:
		posando = false
		j.sprite.flip_h = false
		j.cambiar_animacion("reposo_" + j.direccion)
	return false


# Lo que tiembla cargando (se suma al sitio del dibujo)
func temblor() -> Vector2:
	return Vector2(randf_range(-1.0, 1.0) * carga * 2.0, 0.0).round() if cargando else Vector2.ZERO


func _draw() -> void:
	if not j.vivo:
		return
	if parry_t > 0.0 or parado_t > 0.0:
		# el arco del parry, delante de Johnny: cuadraditos de un píxel del dibujo, como el tajo
		var luz := 1.0 if parado_t > 0.0 else clampf(parry_t / PARRY * 1.6, 0.35, 0.9)
		var angulo: float = parry_angulo if parado_t > 0.0 else j.DIRS.find(j.direccion) * PI / 4
		for capa in 3:
			for i in 41:
				var a := angulo + lerpf(-0.95, 0.95, i / 40.0)
				if capa > 0 and absf(i - 20.0) > 17.0 - capa * 4.0:
					continue
				cuadradito(Vector2(0, -12) + Vector2.from_angle(a) * (34.0 - capa * 2.0) * Vector2(1.0, 0.8),
					Color(Color.WHITE if capa == 1 else AZUL, luz))
	if cargando:
		# la carga: motas que entran hacia él y, llena, un cerco que late
		for i in 8:
			var a := i * TAU / 8.0 + carga * 2.0
			var lejos := lerpf(46.0, 18.0, fmod(carga * 2.0 + i * 0.37, 1.0))
			cuadradito(Vector2(0, -14) + Vector2.from_angle(a) * lejos, Color(LLENO, 0.35 + 0.6 * carga))
		if lleno_t >= 0.0:
			var late := 1.0 if lleno_t < JUSTO else 0.4 + 0.2 * sin(lleno_t * 18.0)
			for i in 48:
				cuadradito(Vector2(0, 16) + Vector2.from_angle(i * TAU / 48.0) * 26.0 * Vector2(1.0, 0.5), Color(LLENO, late))


func cuadradito(centro: Vector2, color: Color) -> void:
	var esquina := ((global_position + centro - Vector2.ONE) / 2.0).round() * 2.0 - global_position
	draw_rect(Rect2(esquina, Vector2(2, 2)), color)
