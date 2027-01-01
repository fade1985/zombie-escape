# El «Combate nuevo» (23 dic): un EXPERIMENTO del cuerpo a cuerpo, solo para la sala de pruebas (panel del F10, pestaña
# Pruebas) y solo con la fregona. En el juego de verdad no existe: johnny.combate es null y Johnny pega como siempre. Lo pone
# y lo quita sala_armas.gd (con_combate). Para tirarlo entero: este archivo y las líneas con "combate" de johnny.gd,
# sala_armas.gd, panel_dev.gd y prueba_armas.gd (--combate).
#   - combo de 3: los dos primeros golpes empujan poco (el zombi se queda a tiro) y el tercero lo manda volando
#   (tuvo un pasito hacia delante al pegar; al dueño no le gustó: solo avanza la embestida)
#   - clic guardado: el que llega un poco antes de tiempo no se pierde
#   - esquivar corta el golpe; y pulsando atacar en la esquiva o justo después, embestida: un golpe que llega de lejos y
#     también manda volando
#   - bolos: el que sale volando tira a los que pilla por el camino y se estampa contra paredes y muebles. Si el golpe lo
#     mata, muere al acabar el vuelo, no antes
class_name CombateNuevo
extends RefCounted

const ARMA := "fregona"
# Lo que se ajusta en el panel (F10, «Pruebas», con el combate encendido): [clave, nombre, de serie, paso, mínimo, máximo].
# Lo que se cambie se queda en ARCHIVO, en este equipo; para dejarlo fijo para todos, se cambia aquí el de serie
const AJUSTES := [
	["ritmo", "Rapidez, golpes 1 y 2", 2.4, 0.2, 1.0, 4.0],   # golpes por segundo (la de siempre, 1,8)
	["ritmo_3", "Rapidez, golpe 3 y embestida", 1.6, 0.2, 1.0, 4.0],
	["empuje", "Empuje, golpes 1 y 2", 0.7, 0.1, 0.0, 3.0],   # (la de siempre, 2)
	["empuje_3", "Vuelo, golpe 3 y embestida", 3.2, 0.2, 1.0, 6.0],
	["embestida", "Largo de la embestida", 110.0, 10.0, 40.0, 240.0],   # (32 es una casilla)
	["bolo", "Daño al tirar a otros", 6.0, 1.0, 1.0, 30.0],
	["pared", "Daño contra la pared", 8.0, 1.0, 1.0, 30.0],
	["guarda", "Margen del clic (s)", 0.25, 0.05, 0.0, 0.6],   # lo que se guarda un clic que llega antes de tiempo
]
const ARCHIVO := "user://combate-nuevo.json"
const SIGUE := 0.4        # segundos desde que se puede volver a pegar en los que sigue el combo; luego, desde el primero
const TRAS_ESQUIVA := 0.25   # hasta cuándo, acabada la esquiva, vale la embestida
const AVANCE_T := 0.1     # lo que tarda en avanzar (menos de lo que tarda en llegar el golpe)
const PEGADO := 46.0      # a qué distancia del centro de un zombi normal se queda
const CONO := 0.9         # radianes a cada lado en los que busca al zombi hacia el que ir
const PARED_FUERZA := 150.0   # a qué velocidad contra la pared cuenta como estamparse
const PARED_ATURDE := 0.6
const CADENA := 2         # el tirado tira a otros, y esos ya no
const LIGERO := 0.7       # los que tienen menos "empuje" que esto (tentáculos, gigante) no vuelan

static var valores := {}   # los de ahora: {clave: número} (cargar)

var johnny: Node2D
var golpe := 0            # por cuál va el combo: 0, 1 o 2
var embiste := false      # el golpe en curso es una embestida
var sigue_t := 0.0
var guardado := 0.0
var quiere_embestir := false
var tras_esquiva := 0.0
var avance_t := 0.0
var avance := Vector2.ZERO
var volando: Array = []   # {zombi, vel, dados, cadena, sentencia}
# El recuento, para la prueba --captura --combate
var bolos := 0
var paredes := 0


func _init(de: Node2D) -> void:
	johnny = de
	cargar()


# Los de serie y, encima, los que se hayan guardado (en las pruebas --captura, solo los de serie)
static func cargar() -> void:
	if not valores.is_empty():
		return
	for a in AJUSTES:
		valores[a[0]] = a[2]
	if "--captura" in OS.get_cmdline_user_args() or not FileAccess.file_exists(ARCHIVO):
		return
	var guardados = JSON.parse_string(FileAccess.get_file_as_string(ARCHIVO))
	if guardados is Dictionary:
		for a in AJUSTES:
			if guardados.get(a[0]) is float:
				valores[a[0]] = clampf(guardados[a[0]], a[4], a[5])


# Un paso de más o de menos (sentido, 1 o -1)
static func ajustar_uno(a: Array, sentido: int) -> void:
	valores[a[0]] = clampf(snappedf(valores[a[0]] + a[3] * sentido, a[3] / 10.0), a[4], a[5])
	guardar()


static func de_serie() -> void:
	for a in AJUSTES:
		valores[a[0]] = a[2]
	guardar()


static func guardar() -> void:
	if "--captura" in OS.get_cmdline_user_args():
		return
	var f := FileAccess.open(ARCHIVO, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(valores))


# Todos en un texto, para copiarlos y mandarlos
static func en_texto() -> String:
	return "Combate nuevo:\n" + "\n".join(AJUSTES.map(func(a): return "%s = %s" % [a[1], String.num(valores[a[0]], 2)]))


func activo() -> bool:
	return johnny.mano == "cuerpo" and johnny.huecos.cuerpo == ARMA


# En cada paso de física, con los mandos ya leídos
func paso(delta: float) -> void:
	seguir_volando()
	sigue_t -= delta
	if johnny.esquiva_t <= 0.0:
		tras_esquiva -= delta
		guardado -= delta
	if not activo():
		guardado = 0.0
		return
	if Input.is_action_just_pressed("atacar"):
		guardado = valores.guarda
		quiere_embestir = tras_esquiva > 0.0
	elif guardado <= 0.0:
		quiere_embestir = false


func al_esquivar() -> void:
	tras_esquiva = TRAS_ESQUIVA
	guardado = 0.0
	quiere_embestir = false
	avance_t = 0.0
	if activo():
		johnny.ataque_t = -1.0
		johnny.golpe_pendiente = false
		johnny.espera = 0.0
		sigue_t = 0.0


# Rodando no se pega: el golpe sale al acabar
func puede() -> bool:
	return not activo() or johnny.esquiva_t <= 0.0


# Empieza un golpe: cuál del combo es y, si es la embestida, cuánto avanza Johnny
func empezar(angulo: float) -> void:
	if not activo():
		return
	embiste = quiere_embestir
	golpe = golpe + 1 if sigue_t > 0.0 and golpe < 2 and not embiste else 0
	guardado = 0.0
	quiere_embestir = false
	tras_esquiva = 0.0
	sigue_t = 1.0 / johnny.arma().ritmo + SIGUE
	if not embiste:
		return   # (un golpe normal no mueve a Johnny: anda como le digan los mandos)
	sigue_t = 0.0   # (tras la embestida, el combo empieza de nuevo)
	johnny.invulnerable = maxf(johnny.invulnerable, 0.2)
	Sonido.tocar("esquiva")
	var hacia := Vector2.from_angle(angulo)
	var tope: float = valores.embestida
	var largo := tope
	var cerca := INF
	for z in johnny.get_tree().get_nodes_in_group("zombis"):
		var al: Vector2 = z.global_position - johnny.global_position
		var hueco: float = al.length() - PEGADO - (z.radio - 16.0)
		if hueco < cerca and hueco < tope + 20.0 and absf(angle_difference(angulo, al.angle())) < CONO and johnny.se_ve(z):
			cerca = hueco
			largo = clampf(hueco, 0.0, tope)
			hacia = al.normalized()
	avance_t = minf(AVANCE_T, 0.25 / johnny.arma().ritmo)   # (pegando muy deprisa, el golpe llega antes)
	avance = hacia * largo / avance_t


# La velocidad de Johnny en este paso: la de la embestida mientras dura y, al acabar, la que piden los mandos
func mover(v: Vector2, pedida: Vector2, delta: float) -> Vector2:
	if avance_t <= 0.0:
		return v
	avance_t -= delta
	johnny.soltar_estela()
	return avance if avance_t > 0.0 else pedida


func lanza() -> bool:
	return activo() and (embiste or golpe == 2)


# Los datos de la fregona para el golpe en curso
func ajustar(w: Dictionary) -> Dictionary:
	if not activo():
		return w
	w.ritmo *= (valores.ritmo_3 if lanza() else valores.ritmo) / 1.8
	w.empuje = valores.empuje_3 if lanza() else valores.empuje
	return w


# Antes de darle: si es de los que vuelan y este golpe lo mata, se le deja con 1 de vida hasta que acabe el vuelo.
# Devuelve si está sentenciado
func antes_de_dar(z: Node2D, dano: int) -> bool:
	if not lanza() or not vuela(z) or z.congelado > 0.0:
		return false
	var quita: int = ArmasCreadas.con_acido(z, dano)
	if z.diana or z.vida > quita:
		return false
	z.vida = quita + 1
	return true


func vuela(z: Node2D) -> bool:
	return z is Zombi and z.empuje >= LIGERO and not z.inmune()


func despues_de_dar(z: Node2D, sentencia: bool) -> void:
	if lanza() and vuela(z):
		lanzar(z, 0, sentencia)


func lanzar(z: Node2D, cadena: int, sentencia: bool) -> void:
	for v in volando:
		if v.zombi == z:
			v.vel = z.velocity
			v.dados = [z]
			v.sentencia = v.sentencia or sentencia
			return
	var nuevo := {"zombi": z, "vel": z.velocity, "dados": [z], "cadena": cadena, "sentencia": sentencia}
	if z.estado != "golpe":   # (el explosivo con la mecha encendida, por ejemplo: a ese no se le empuja)
		rematar(nuevo)
		return
	z.set_collision_mask_value(Zombi.CAPA_ZOMBIS, false)   # (para no frenarse con los que tira)
	volando.append(nuevo)


func seguir_volando() -> void:
	for v in volando.duplicate():
		if not is_instance_valid(v.zombi):
			volando.erase(v)
			continue
		var z: Node2D = v.zombi
		if z.estado != "golpe":
			aterrizar(v)
			continue
		if choca_con_pared(v):
			continue
		v.vel = z.velocity
		if v.vel.length() > 100.0 and v.cadena < CADENA:
			tirar_bolos(v)


func choca_con_pared(v: Dictionary) -> bool:
	var z: Node2D = v.zombi
	for i in z.get_slide_collision_count():
		var choque: KinematicCollision2D = z.get_slide_collision(i)
		if choque.get_collider() is Zombi or -v.vel.dot(choque.get_normal()) < PARED_FUERZA:
			continue
		paredes += 1
		Sonido.tocar("portazo")
		Temblor.temblar(6.0)
		EfectoSuelo.soltar(z.get_parent(), "golpe-pared", choque.get_position() + Vector2(0, 16), 0.6)
		if not v.sentencia:
			v.sentencia = antes_de_estampar(z)
			z.recibir_golpe(roundi(valores.pared), choque.get_normal() * 40.0)
			if z.estado == "golpe" and not v.sentencia:
				z.aturdido = maxf(z.aturdido, PARED_ATURDE)
		aterrizar(v)
		return true
	return false


# (el porrazo contra la pared también puede ser el que lo mata)
func antes_de_estampar(z: Node2D) -> bool:
	if z.diana or z.congelado > 0.0 or z.vida > ArmasCreadas.con_acido(z, roundi(valores.pared)):
		return false
	z.vida = ArmasCreadas.con_acido(z, roundi(valores.pared)) + 1
	return true


func tirar_bolos(v: Dictionary) -> void:
	var z: Node2D = v.zombi
	for otro in johnny.get_tree().get_nodes_in_group("zombis"):
		if otro in v.dados:
			continue
		var al: Vector2 = otro.global_position - z.global_position
		if al.length() > z.radio + otro.radio + 8.0 or al.dot(v.vel) < 0.0 \
				or ArmasCreadas.tapado(johnny, z.global_position, otro.global_position):
			continue
		v.dados.append(otro)
		bolos += 1
		# sale entre hacia donde iba el que vuela y hacia el lado por el que le ha dado
		var sale: Vector2 = (v.vel.normalized() + al.normalized()).normalized()
		var muere: bool = vuela(otro) and not otro.diana and otro.congelado <= 0.0 \
			and otro.vida <= ArmasCreadas.con_acido(otro, roundi(valores.bolo))
		if muere:
			otro.vida = ArmasCreadas.con_acido(otro, roundi(valores.bolo)) + 1
		otro.recibir_golpe(roundi(valores.bolo), sale * v.vel.length() * 0.8)
		if vuela(otro) and otro.estado != "muerto":
			lanzar(otro, v.cadena + 1, muere)
		Sonido.tocar("porrazo")
		Temblor.temblar(4.0)


func aterrizar(v: Dictionary) -> void:
	volando.erase(v)
	v.zombi.set_collision_mask_value(Zombi.CAPA_ZOMBIS, not v.zombi.apretado)
	rematar(v)


# El sentenciado muere
func rematar(v: Dictionary) -> void:
	var z: Node2D = v.zombi
	if not v.sentencia or z.estado == "muerto":
		return
	z.vida = 0
	z.a_golpes = true
	z.muerte_fuerte = true
	Particulas.salpicar(z, z.suelo(), z.global_position + Vector2(0, 6), z.altura * 0.5, v.vel, z.color_sangre, 48)
	z.morir()


# Se apaga (o Johnny se va de la sala): los que iban volando acaban ya
func acabar() -> void:
	for v in volando.duplicate():
		if is_instance_valid(v.zombi) and v.zombi.is_inside_tree():
			aterrizar(v)
	volando.clear()
