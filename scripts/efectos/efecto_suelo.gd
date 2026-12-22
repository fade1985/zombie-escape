# Los efectos de pixelfx que salen una vez en el suelo y se van, en tres hojas cada uno (exportadas con
# tools/pixelfx/exportar.mjs, 8 columnas a 20 fotogramas por segundo): lo de detrás (en el suelo, por debajo de los
# personajes), lo de delante (a la altura de las balas) y el brillo (que se suma).
#  - "reventon": el gordo al morir (M38), el "acid-splash" pasado a vista desde arriba (tools/pixelfx/reventon-veneno.js).
#    El charco grande que queda es aparte (charco.gd, "reventon").
#  - "gases": la nube del Flatulento (M37), el "poison-cloud" desde arriba (tools/pixelfx/nube-gases.js), del tamaño
#    del radio del gas (140).
#  - "molotov": la botella al romperse (M48; proyectil.gd, llamarada), un efecto nuevo hecho para el juego, visto desde
#    arriba (tools/pixelfx/molotov.js): el chasquido, la gasolina que prende en corro, las llamas, chispas y los cristales
#    que saltan y resbalan. El charco de fuego que queda es aparte (charco.gd, "fuego").
#  - "sangre", "sangre-verde" y "sangre-morada": el zombi que muere de un golpe fuerte revienta (M49; partida.sangre): un
#    efecto hecho para el juego (tools/pixelfx/reventon-sangre.js), con la sangre de cada uno (roja, la del venenoso y la
#    del de tentáculos). La mancha que queda es aparte (mancha.gd).
#  - "chispazo": la electricidad al dar a un zombi (M50; ArmasCreadas.rayo y el lanza rayos, llamarada.gd), el "zap-hit"
#    pasado a vista desde arriba (tools/pixelfx/chispazo.js): un nudo de rayitos a la altura del cuerpo, chispas que hacen
#    eses y caen, y una quemadura en forma de helecho en el suelo. Se suelta en el suelo, debajo del golpe.
#  - "escarcha": la congeladora al explotar (M51; explosion.gd, "helada": en vez de la bola de fuego), un efecto hecho para
#    el juego (tools/pixelfx/escarcha.js): el destello y el copo, un anillo de frío que se abre por el suelo dejando escarcha,
#    cristales de hielo que brotan, brillan y se funden, trozos de hielo y vaho. Hecho para el radio de la congeladora
#    (120): con otro, se agranda o se achica ("escala").
#  - "escarcha-zombi": la misma, pequeña (tools/pixelfx/escarcha-zombi.js), en cada zombi que se congela (la congeladora,
#    granada.gd, y la cámara frigorífica, zombi.congelar).
#  - "deshielo": el hielo que revienta cuando a un zombi se le acaba el congelado o muere congelado (zombi.deshelar), con la
#    idea del "ice-shatter" de pixelfx (tools/pixelfx/deshielo.js): grietas y un destello, y trozos de hielo que saltan,
#    caen, rebotan, resbalan y se funden entre vaho.
#  - "anicos": un zombi congelado que muere revienta en añicos (15 nov; zombi.reventar_hielo), con la idea del final del
#    "ice/freeze" y del "shatter-death" de pixelfx (tools/pixelfx/anicos.js): el bloque se pone blanco y se agrieta, y sus
#    caras y trozos del zombi helado salen volando, caen, rebotan, resbalan y se funden. El agua que queda es aparte
#    (charco.gd, "deshielo").
#  - "bloque-hielo": el bloque de hielo facetado que envuelve al zombi congelado (15 nov; zombi.congelar), el del
#    "ice/freeze" de pixelfx (tools/pixelfx/bloque-hielo.js): cristaliza cara a cara y luego se queda, con luz que barre y
#    destellos. No se acaba solo: con "bucle", al llegar al final vuelve a ese fotograma, y lo quita el zombi. Va de hijo
#    del zombi (para que le siga) y con su z relativa (delante de él, no de todos).
#  - "pisoton": el golpe de un jefe contra el suelo (M58; gymbro.gd y mascota.gd al aterrizar de un salto,
#    cientifico_jefe.gd en el puñetazo), con la idea del "dirt-explosion" de pixelfx (tools/pixelfx/golpe-suelo.js): polvo,
#    grietas, una onda que se abre por el suelo y cascotes. Hecho para una onda de 200 (la zona del salto del Gymbro): con
#    otra, "escala".
#  - "fogon-llamas": un cuadro de los fogones en damero del cocinero cuando quema (24 nov; fogones_damero.gd), un efecto
#    hecho para el juego (tools/pixelfx/fogon-llamas.js): la plancha al rojo, lenguas de fuego desiguales por todo el
#    cuadro (64×64 del dibujo, 4×4 casillas), chispas y brasas, y se apaga. Todo en la hoja de detrás (en el suelo).
#  - "golpe-pared": una carga que se estrella (M58; minijefe.estrellarse): la nube de yeso y los cascotes que caen
#    (tools/pixelfx/golpe-pared.js).
#  - "llamada": la atraedora llamando a los zombis (M52; granada.gd): en cada pitido, dos ondas amarillas que se abren por
#    el suelo y el ring-ring del despertador (tools/pixelfx/llamada.js). Va de hija de la granada, para que la siga.
#  - "chorro-fuego" y "chorro-acido": el lanzallamas y el lanza ácido al dar a un zombi (M59; llamarada.quemar, en cada
#    pellizco): una bocanada de llamas que lo lame y sube, o un chisporroteo de gotas, burbujas y vapor verde
#    (tools/pixelfx/chorro-golpe.js y -acido.js). Y "pared-fuego" y "pared-acido": los mismos contra la pared, donde se
#    corta el chorro (M60), más anchos y, el ácido, chorreando hasta el suelo (chorro-pared.js y -acido.js).
#    "chorro-hielo" y "pared-hielo", los del lanza hielo (15 nov): niebla helada que se abre y cae, esquirlas que saltan
#    y escarchan el suelo y cristalitos (tools/pixelfx/chorro-golpe-hielo.js y chorro-pared-hielo.js).
#  - "latigazo": la punta de una lengua al pegar en el suelo (19 nov; Lengua.chasquido): una estrella blanca de cuatro
#    puntas (el restallido), una onda pequeña de polvo, grietas cortas y babas que saltan y dejan manchitas
#    (tools/pixelfx/latigazo.js).
#  - "recoger": el destello al coger algo del suelo (M53; billete.gd: billetes, lanzables, objetos, armas y munición): una
#    estrellita dorada, un anillito y chispitas (tools/pixelfx/recoger.js).
#  - "curacion": la médica cura a Johnny (M56, rehecha en la M66; aliado.curar): un círculo de luz verde a sus pies con
#    un anillo que se abre, una columna de luz que le sube alrededor, cruces con borde y chispitas
#    (tools/pixelfx/curacion.js). Va de hijo de Johnny, para que le siga.
#  - "desfibrilador": Johnny vuelve con la mitad de la vida por el talento Desfibrilador (M55; johnny.gd, recibir_dano): dos
#    descargas en el pecho con rayitos, chispas y anillo eléctrico, y luego un latido verde sobre la cabeza
#    (tools/pixelfx/desfibrilador.js). También va de hijo de Johnny.
#  - "mutar": Johnny elige una mutación (M54; partida.elegir_mutacion): se enciende de morado, dos hebras de ADN le suben
#    enroscadas, ondas blandas por el suelo y burbujitas (tools/pixelfx/mutar.js). De hijo de Johnny.
#  - "rugido": el grito de un jefe en su presentación (M57; ui/presentacion.gd): ondas de sonido que salen de la cabeza,
#    un destello rojizo y una onda de polvo a sus pies que levanta piedrecitas (tools/pixelfx/rugido.js).
#  - "estrellitas": las de quien se queda atontado (21 nov; un jefe, minijefe.gd, y Johnny en el suelo, johnny.gd): el
#    "stunned" de pixelfx sin el muñeco, tres estrellas y dos pajaritos dando vueltas a la cabeza (tools/pixelfx/
#    estrellitas.js). En bucle, de hijo de quien las lleva, que lo enseña o lo esconde.
#  - "gas": la nube de gas lacrimógeno del antidisturbios (21 nov; nube_gas.gd), el humo del "smoke-bomb" visto desde
#    arriba (tools/pixelfx/gas-lacrimogeno.js): bolas de humo que llenan la elipse que pica, 7 s.
#  - "retales": la modista se esconde o aparece entre sus maniquíes, o revienta un maniquí equivocado (24 nov; modista.gd):
#    el "feather-burst" con trocitos de tela granate y crema que se mecen y caen (tools/pixelfx/retales.js).
#  - "tentaculos": la mutación Tentacular empuja (M29; mutaciones.actuar): seis tentáculos morados le salen a Johnny de la
#    cintura, restallan hasta donde llega el empujón, dan en el suelo y se recogen (tools/pixelfx/tentaculos.js). La escala
#    va con el radio de la mutación (RADIO_TENTACULOS a escala 1). De hijo de Johnny.
class_name EfectoSuelo
extends Node2D

const TIPOS := {
	"reventon": {"hojas": [preload("res://assets/sprites/reventon-veneno-detras.png"),
		preload("res://assets/sprites/reventon-veneno-delante.png"), preload("res://assets/sprites/reventon-veneno-brillo.png")],
		"origen": Vector2(104, 96), "fotogramas": 28},
	"gases": {"hojas": [preload("res://assets/sprites/nube-gases-detras.png"),
		preload("res://assets/sprites/nube-gases-delante.png"), preload("res://assets/sprites/nube-gases-brillo.png")],
		"origen": Vector2(92, 66), "fotogramas": 32},
	"molotov": {"hojas": [preload("res://assets/sprites/molotov-detras.png"),
		preload("res://assets/sprites/molotov-delante.png"), preload("res://assets/sprites/molotov-brillo.png")],
		"origen": Vector2(126, 136), "fotogramas": 26},
	"sangre": {"hojas": [preload("res://assets/sprites/reventon-sangre-detras.png"),
		preload("res://assets/sprites/reventon-sangre-delante.png"), preload("res://assets/sprites/reventon-sangre-brillo.png")],
		"origen": Vector2(100, 100), "fotogramas": 24},
	"sangre-verde": {"hojas": [preload("res://assets/sprites/reventon-sangre-verde-detras.png"),
		preload("res://assets/sprites/reventon-sangre-verde-delante.png"), preload("res://assets/sprites/reventon-sangre-verde-brillo.png")],
		"origen": Vector2(100, 100), "fotogramas": 24},
	"sangre-morada": {"hojas": [preload("res://assets/sprites/reventon-sangre-morada-detras.png"),
		preload("res://assets/sprites/reventon-sangre-morada-delante.png"), preload("res://assets/sprites/reventon-sangre-morada-brillo.png")],
		"origen": Vector2(100, 100), "fotogramas": 24},
	"chispazo": {"hojas": [preload("res://assets/sprites/chispazo-detras.png"),
		preload("res://assets/sprites/chispazo-delante.png"), preload("res://assets/sprites/chispazo-brillo.png")],
		"origen": Vector2(64, 72), "fotogramas": 10},
	"escarcha": {"hojas": [preload("res://assets/sprites/escarcha-detras.png"),
		preload("res://assets/sprites/escarcha-delante.png"), preload("res://assets/sprites/escarcha-brillo.png")],
		"origen": Vector2(104, 96), "fotogramas": 32},
	"escarcha-zombi": {"hojas": [preload("res://assets/sprites/escarcha-zombi-detras.png"),
		preload("res://assets/sprites/escarcha-zombi-delante.png"), preload("res://assets/sprites/escarcha-zombi-brillo.png")],
		"origen": Vector2(36, 48), "fotogramas": 24},
	"deshielo": {"hojas": [preload("res://assets/sprites/deshielo-detras.png"),
		preload("res://assets/sprites/deshielo-delante.png"), preload("res://assets/sprites/deshielo-brillo.png")],
		"origen": Vector2(56, 62), "fotogramas": 18},
	"anicos": {"hojas": [preload("res://assets/sprites/anicos-detras.png"),
		preload("res://assets/sprites/anicos-delante.png"), preload("res://assets/sprites/anicos-brillo.png")],
		"origen": Vector2(75, 80), "fotogramas": 24},
	"bloque-hielo": {"hojas": [preload("res://assets/sprites/bloque-hielo-detras.png"),
		preload("res://assets/sprites/bloque-hielo-delante.png"), preload("res://assets/sprites/bloque-hielo-brillo.png")],
		"origen": Vector2(32, 66), "fotogramas": 34, "bucle": 10},
	"pisoton": {"hojas": [preload("res://assets/sprites/golpe-suelo-detras.png"),
		preload("res://assets/sprites/golpe-suelo-delante.png"), preload("res://assets/sprites/golpe-suelo-brillo.png")],
		"origen": Vector2(120, 80), "fotogramas": 22},
	"golpe-pared": {"hojas": [preload("res://assets/sprites/golpe-pared-detras.png"),
		preload("res://assets/sprites/golpe-pared-delante.png"), preload("res://assets/sprites/golpe-pared-brillo.png")],
		"origen": Vector2(60, 74), "fotogramas": 20},
	"fogon-llamas": {"hojas": [preload("res://assets/sprites/fogon-llamas-detras.png"),
		preload("res://assets/sprites/fogon-llamas-delante.png"), preload("res://assets/sprites/fogon-llamas-brillo.png")],
		"origen": Vector2(48, 80), "fotogramas": 19},
	"fogon-llamas-chico": {"hojas": [preload("res://assets/sprites/fogon-llamas-chico-detras.png"),   # (el suelo del incinerador de la morgue)
		preload("res://assets/sprites/fogon-llamas-chico-delante.png"), preload("res://assets/sprites/fogon-llamas-chico-brillo.png")],
		"origen": Vector2(40, 72), "fotogramas": 19},
	"llamada": {"hojas": [preload("res://assets/sprites/llamada-detras.png"),
		preload("res://assets/sprites/llamada-delante.png"), preload("res://assets/sprites/llamada-brillo.png")],
		"origen": Vector2(84, 60), "fotogramas": 12},
	"chorro-fuego": {"hojas": [preload("res://assets/sprites/chorro-golpe-detras.png"),
		preload("res://assets/sprites/chorro-golpe-delante.png"), preload("res://assets/sprites/chorro-golpe-brillo.png")],
		"origen": Vector2(48, 68), "fotogramas": 10},
	"chorro-acido": {"hojas": [preload("res://assets/sprites/chorro-golpe-acido-detras.png"),
		preload("res://assets/sprites/chorro-golpe-acido-delante.png"), preload("res://assets/sprites/chorro-golpe-acido-brillo.png")],
		"origen": Vector2(48, 68), "fotogramas": 10},
	"pared-fuego": {"hojas": [preload("res://assets/sprites/chorro-pared-detras.png"),
		preload("res://assets/sprites/chorro-pared-delante.png"), preload("res://assets/sprites/chorro-pared-brillo.png")],
		"origen": Vector2(80, 92), "fotogramas": 10},
	"pared-acido": {"hojas": [preload("res://assets/sprites/chorro-pared-acido-detras.png"),
		preload("res://assets/sprites/chorro-pared-acido-delante.png"), preload("res://assets/sprites/chorro-pared-acido-brillo.png")],
		"origen": Vector2(72, 82), "fotogramas": 10},
	"chorro-hielo": {"hojas": [preload("res://assets/sprites/chorro-golpe-hielo-detras.png"),
		preload("res://assets/sprites/chorro-golpe-hielo-delante.png"), preload("res://assets/sprites/chorro-golpe-hielo-brillo.png")],
		"origen": Vector2(48, 68), "fotogramas": 10},
	"pared-hielo": {"hojas": [preload("res://assets/sprites/chorro-pared-hielo-detras.png"),
		preload("res://assets/sprites/chorro-pared-hielo-delante.png"), preload("res://assets/sprites/chorro-pared-hielo-brillo.png")],
		"origen": Vector2(72, 82), "fotogramas": 10},
	"latigazo": {"hojas": [preload("res://assets/sprites/latigazo-detras.png"),
		preload("res://assets/sprites/latigazo-delante.png"), preload("res://assets/sprites/latigazo-brillo.png")],
		"origen": Vector2(55, 38), "fotogramas": 13},
	"recoger": {"hojas": [preload("res://assets/sprites/recoger-detras.png"),
		preload("res://assets/sprites/recoger-delante.png"), preload("res://assets/sprites/recoger-brillo.png")],
		"origen": Vector2(24, 32), "fotogramas": 8},
	"curacion": {"hojas": [preload("res://assets/sprites/curacion-detras.png"),
		preload("res://assets/sprites/curacion-delante.png"), preload("res://assets/sprites/curacion-brillo.png")],
		"origen": Vector2(56, 92), "fotogramas": 20},
	"desfibrilador": {"hojas": [preload("res://assets/sprites/desfibrilador-detras.png"),
		preload("res://assets/sprites/desfibrilador-delante.png"), preload("res://assets/sprites/desfibrilador-brillo.png")],
		"origen": Vector2(48, 84), "fotogramas": 24},
	"mutar": {"hojas": [preload("res://assets/sprites/mutar-detras.png"),
		preload("res://assets/sprites/mutar-delante.png"), preload("res://assets/sprites/mutar-brillo.png")],
		"origen": Vector2(56, 84), "fotogramas": 22},
	"rugido": {"hojas": [preload("res://assets/sprites/rugido-detras.png"),
		preload("res://assets/sprites/rugido-delante.png"), preload("res://assets/sprites/rugido-brillo.png")],
		"origen": Vector2(104, 112), "fotogramas": 24},
	"tentaculos": {"hojas": [preload("res://assets/sprites/tentaculos-detras.png"),
		preload("res://assets/sprites/tentaculos-delante.png"), preload("res://assets/sprites/tentaculos-brillo.png")],
		"origen": Vector2(64, 70), "fotogramas": 14},
	"estrellitas": {"hojas": [preload("res://assets/sprites/estrellitas-detras.png"),
		preload("res://assets/sprites/estrellitas-delante.png"), preload("res://assets/sprites/estrellitas-brillo.png")],
		"origen": Vector2(32, 26), "fotogramas": 40, "bucle": 0},
	"gas": {"hojas": [preload("res://assets/sprites/gas-lacrimogeno-detras.png"),
		preload("res://assets/sprites/gas-lacrimogeno-delante.png"), preload("res://assets/sprites/gas-lacrimogeno-brillo.png")],
		"origen": Vector2(58, 62), "fotogramas": 140},
	"retales": {"hojas": [preload("res://assets/sprites/retales-detras.png"),
		preload("res://assets/sprites/retales-delante.png"), preload("res://assets/sprites/retales-brillo.png")],
		"origen": Vector2(80, 60), "fotogramas": 48},
}
const RADIO_TENTACULOS := 90.0   # hasta dónde llegan los "tentaculos" a escala 1 (45 píxeles del dibujo)
const ONDA_PISOTON := 200.0   # hasta dónde llega la onda del "pisoton" a escala 1
# El reventón de sangre de cada tipo de zombi (el que no está, el rojo)
const SANGRE := {"venenoso": "sangre-verde", "tentaculos": "sangre-morada"}
const FPS := 20.0

var tipo := "reventon"
var escala := 1.0          # más grande o más pequeño que el dibujo (a 2 unidades por píxel)
var capas: Array[Sprite2D] = []
var t := 0.0
var de_calentar := false   # el de precalentar(): casi transparente, unos fotogramas y fuera

static var calentados := {}


# La primera vez que se dibuja algo con la mezcla "añadir" del brillo, el motor tiene que preparar cómo pintarlo y el
# juego se para un momento (sobre todo en la web). Para que no pase la primera vez que sale de verdad, antes se pinta
# uno casi transparente en el centro de la pantalla (fuera de ella no se dibujaría y no serviría)
static func precalentar(sala: Node, cual: String) -> void:
	if calentados.has(cual):
		return
	var camara := sala.get_viewport().get_camera_2d()
	if camara == null:
		return
	calentados[cual] = true
	var e := EfectoSuelo.new()
	e.tipo = cual
	e.de_calentar = true
	e.position = camara.get_screen_center_position()
	sala.add_child.call_deferred(e)


static func soltar(sala: Node, cual: String, donde: Vector2, escala := 1.0) -> EfectoSuelo:
	var e := EfectoSuelo.new()
	e.tipo = cual
	e.escala = escala
	e.position = (donde / 2.0).round() * 2.0   # (en píxel entero del dibujo, como los charcos)
	sala.add_child.call_deferred(e)   # (puede salir en mitad de una consulta de física)
	return e


func _ready() -> void:
	var datos: Dictionary = TIPOS[tipo]
	var filas := ceili(datos.fotogramas / 8.0)
	# lo de detrás, en el suelo como los charcos (a -1, y por encima: sale después); lo de delante, a la altura de las balas
	for i in 3:
		var capa := Sprite2D.new()
		capa.texture = datos.hojas[i]
		capa.hframes = 8
		capa.vframes = filas
		capa.centered = false
		capa.offset = -datos.origen
		capa.scale = Vector2(2, 2) * escala
		capa.z_as_relative = datos.has("bucle")   # (el del bucle va pegado a quien lo lleva: justo detrás y delante de él)
		capa.z_index = (-1 if i == 0 else 1) if datos.has("bucle") else (-1 if i == 0 else 4)
		if tipo.begins_with("pared-") or tipo == "golpe-pared":   # (los golpes contra la pared se ven en ella)
			if i == 2:
				var suma := CanvasItemMaterial.new()
				suma.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
				capa.material = suma
		else:
			capa.material = Recorte.material("aire", i == 2)   # sin pintarse encima de las paredes (la 3.ª, sumada)
		add_child(capa)
		capas.append(capa)
	if de_calentar:
		modulate = Color(1, 1, 1, 0.02)   # (del todo transparente, el motor se lo salta y no prepara nada)
		for capa in capas:
			capa.frame = 3


func _process(delta: float) -> void:
	t += delta
	if de_calentar:
		if t > 0.1:
			queue_free()
		return
	var cuadro := int(t * FPS)
	var datos: Dictionary = TIPOS[tipo]
	if datos.has("bucle") and cuadro >= datos.fotogramas:
		cuadro = datos.bucle + (cuadro - datos.bucle) % (datos.fotogramas - datos.bucle)
	elif cuadro >= datos.fotogramas:
		queue_free()
		return
	for capa in capas:
		capa.frame = cuadro
