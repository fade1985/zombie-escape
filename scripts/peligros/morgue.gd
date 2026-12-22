# El evento de la morgue de Torre Velaria (23 dic, el dueño), en tres fases:
#   1. "limpiar": sus secretarias y sus forenses, dormidos, como en cualquier sala. Al matarlos a todos la puerta sigue cerrada
#      (sitio.pendiente, partida.gd).
#   2. "investigar": si Johnny prueba la puerta, «¡¡¡SIGUE BLOQUEADA!!!» y, tras una pausa, «Algo anda mal aquí...». Al volver a entrar en
#      el depósito de cadáveres, la pelea (también sin probar la puerta; si mató al último dentro, tiene que salir antes).
#   3. "pelea": los nomuertos (zombi_nomuerto.gd) se levantan de las cinco camillas, que se quedan vacías, y salen de los cajones, que se
#      quedan abiertos. Se levantan una y otra vez hasta que los pilla el suelo del incinerador (fogones_suelo.gd). Si a Johnny se
#      le levantan POR_PISTA sin haber quemado a ninguno, dice la primera pista, y con otros tantos después de ella, la segunda.
# Quemados todos, la sala está limpia y se abre. {tipo, sala (la del depósito), hecho} en los datos (peligros.gd, de_tienda)
extends Node2D

const DE_CAJONES := 7          # los que salen de los cajones (y uno por camilla)
const POR_PISTA := 2
const ENTRE_PISTAS := 5.0      # como poco, de una pista a la otra
const PAUSA := 1.7             # entre las dos frases de la puerta
const DENTRO := 80.0           # lo que hay que meterse en el depósito
const CAMILLA := "morcamilla"
const VACIA := preload("res://assets/sprites/mueble-morcamilla_vacia.png")
const CAJONES := ["morcajones", "morcajones_abierto"]
const ABIERTO := preload("res://assets/sprites/mueble-morcajones_abierto.png")
const COLUMNAS := [0.0, -58.0, 58.0]   # las tres columnas de cajones de cada mueble, desde su medio
const BLOQUEADA := "¡¡¡SIGUE BLOQUEADA!!!"   # [traducir]
const ALGO_VA_MAL := "Algo anda mal aquí..."   # [traducir]
const PISTAS := ["Debo intentar otra cosa...", "Seguro que el fuego del incinerador es la clave..."]   # [traducir]

var datos: Dictionary
var mapa: Node
var fase := "limpiar"
var hubo := false              # ya ha habido durmientes en la sala (los pone partida.gd después que a este)
var salio := false             # Johnny ha estado fuera del depósito, o ha probado la puerta, desde que cayó el último
var extranado := false         # ya ha dicho lo de que algo anda mal
var por_salir := 0
var quedan := 0
var levantados := 0
var quemados := 0
var pistas := 0
var en_pista := 0              # los que se habían levantado al decir la última
var desde_pista := INF


func montar(d: Dictionary, m: Node) -> void:
	datos = d
	mapa = m
	name = "Morgue"   # no-tr (nombre de nodo)
	if not d.hecho and not m.sitio.limpio:
		m.sitio.pendiente = true


func _physics_process(delta: float) -> void:
	if datos.hecho or mapa.sitio.limpio:
		return
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	if johnny == null or not johnny.vivo or johnny.get_parent() != mapa.cosas:
		return
	match fase:
		"limpiar":
			var hay := not get_tree().get_nodes_in_group("zombis").is_empty()
			hubo = hubo or hay or mapa.sitio.zombis.is_empty()
			if hubo and not hay:
				fase = "investigar"
		"investigar":
			if mapa.zona_en(johnny.position) != datos.sala:
				salio = true
			elif salio and deposito().grow(-DENTRO).has_point(johnny.position):
				despertar()
		"pelea":
			desde_pista += delta
			if quemados == 0 and pistas < 2 and levantados - en_pista >= POR_PISTA and desde_pista >= ENTRE_PISTAS:
				desde_pista = 0.0
				pistas += 1
				en_pista = levantados
				decir(Idioma.t(PISTAS[pistas - 1]), 3.2)
			if por_salir == 0 and quedan == 0:
				datos.hecho = true
				mapa.sitio.pendiente = false   # (y partida.gd la da por limpia y abre)


func deposito() -> Rect2:
	var s: Dictionary = mapa.sitio.apt.salas.filter(func(x): return x.id == datos.sala)[0]
	return Rect2(s.c0 * 32.0, s.f0 * 32.0, s.ancho * 32.0, s.fondo * 32.0)


func decir(texto: String, dura: float) -> void:
	var partida := get_tree().current_scene
	if partida.has_method("gran_aviso"):
		partida.gran_aviso(texto, Tema.AMARILLO, 110.0, dura)


# Johnny intenta salir (partida.gd, cruzar). Devuelve si ya ha dicho algo él
func al_probar_puerta() -> bool:
	if fase != "investigar" or datos.hecho:
		return false
	salio = true
	decir(Idioma.t(BLOQUEADA), 1.6)
	if not extranado:
		extranado = true
		extranarse()
	return true


func extranarse() -> void:
	await get_tree().create_timer(PAUSA, false).timeout
	if is_inside_tree() and fase == "investigar":
		decir(Idioma.t(ALGO_VA_MAL), 2.4)


# ── La pelea ──

func despertar() -> void:
	fase = "pelea"
	Sonido.tocar("pisoton")
	Sonido.tocar("chillido")
	Temblor.temblar(9.0)
	var camillas: Array = muebles([CAMILLA])
	var cajones: Array = muebles(CAJONES)
	por_salir = camillas.size() + (DE_CAJONES if not cajones.is_empty() else 0)
	for i in camillas.size():
		sacar(0.1 + 0.18 * i, camillas[i], VACIA, Vector2(0, 30), Vector2(0, -52))
	for i in DE_CAJONES if not cajones.is_empty() else 0:
		sacar(0.5 + 0.3 * i, cajones[i % cajones.size()], ABIERTO, Vector2(COLUMNAS[(i / cajones.size()) % 3], 34), Vector2(0, -40))


func muebles(tipos: Array) -> Array:
	return mapa.muebles.filter(func(m): return m.zona == datos.sala and m.datos.tipo in tipos)


# Uno de los nomuertos, a los "cuando" segundos, delante de su mueble, que cambia de dibujo
func sacar(cuando: float, mueble: Node2D, dibujo: Texture2D, delante: Vector2, desde: Vector2) -> void:
	await get_tree().create_timer(cuando, false).timeout
	if not is_inside_tree():
		return
	mueble.get_node("Sprite").texture = dibujo   # no-tr
	Sonido.tocar("portazo" if dibujo == ABIERTO else "crujido")
	Temblor.temblar(3.0)
	var donde := mueble.position + delante
	var z: Node2D = get_tree().current_scene.meter_zombi("nomuerto", donde)
	z.salir(donde + desde - z.position)
	z.levantado.connect(func(): levantados += 1)
	z.murio.connect(func():
		quemados += 1
		quedan -= 1)
	quedan += 1
	por_salir -= 1
