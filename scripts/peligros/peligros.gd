# Los peligros de las tiendas del centro comercial (docs/historial/CENTRO_COMERCIAL.md, parte 3): el frío de la cámara
# frigorífica, el fuego de la cocina del restaurante y el agua con corriente de la tienda de electrónica.
# Son como los charcos (charco.gd), pero no se secan nunca. Les hacen daño a Johnny y a los zombis despiertos (a
# los dormidos no: si no, los de la cámara se morirían solos antes de que llegaras), para que se puedan usar a
# propósito: atraer a la horda al agua, encerrarla en la cámara... La esquiva los cruza sin daño, como los charcos.
#
# Aquí están sus números y dónde va cada uno. Se decide al generar la planta (planta.gd llama a de_tienda) y se
# apunta en el sitio ("peligros"): cada tienda tiene siempre el mismo y, al volver, sigue como se dejó (el fuego
# por donde iba, el cuadro eléctrico encendido o apagado). Los monta mapa.gd, cada uno con su nodo:
#   frio.gd   la cámara entera               {tipo, sala, avisado}
#   fuego.gd  casillas de la cocina           {tipo, sala, casillas, focos, arde, apagadas, quemadas, tope, nuevo, avisado}
#   agua.gd   un charco en la sala de venta   {tipo, sala, casillas, cable, cable_desde, cuadro, corriente, arreglado, avisado}
#             con cuadro.gd, el cuadro eléctrico que le quita (y le devuelve) la corriente a la tienda; "arreglado":
#             el técnico ha arreglado el cable (su rescate, averia.gd) y el agua ya no da calambres
# Y los de los minijefes de los Apartamentos (planta.gd llama a del_gloton, a del_gymbro, a de_la_portera y a
# del_bombero):
#   porqueria.gd  la habitación del Glotón   {tipo, sala, casillas (casilla -> 1 charco, 2 con montón),
#                                             paredes (casilla de muro -> forma del pegote), ovalo, avisado}
#   tropiezos.gd  el gimnasio del Gymbro     {tipo, sala, cosas ([{pos, forma, giro}]: "mancuerna"), avisado}
#                 y el cuarto de la limpieza de la portera (las cosas: [{pos, forma "cubo", giro, volcado}])
#                 (cosas tiradas por el suelo que hacen caer a Johnny: johnny.gd, caer)
#   luz_jefe.gd   la luz fija de las habitaciones de los jefes de los Apartamentos (no es un peligro: la última de
#                 sus entradas; el gimnasio del Gymbro no tiene otra)   {tipo, sala, luces ([Vector2])}
#   cerco.gd      la habitación del jefe de bomberos, en llamas por el borde   {tipo, sala, casillas (casilla -> 1),
#                                                                               ovalo, avisado}
#   bidones.gd    los bidones contra el jefe (M16): de fuego en la del Glotón y de ácido en la del bombero
#                 (Peligros.bidones)   {tipo, sala, contenido ("fuego"/"acido"), cosas ([{pos, usado}])}
# Y los de los departamentos de Torre Velaria (docs/historial/PLAN_TERCER_EDIFICIO.md, parte 3), también desde de_tienda:
#   viento.gd   el ventanal roto de la sala grande (Marketing y Dirección)   {tipo, sala, lado ("izquierda"/"derecha"),
#                                                                             x (la cara de dentro del muro), y0, y1, avisado}
#   camaras.gd  las cámaras de seguridad de la sala grande (Informática y Seguridad corporativa)
#               {tipo, sala, camaras ([{x, y (el pie de la pared), mira (ángulo del centro de su barrido), rota, llamo}]), avisado}
#   gas.gd      las rejillas del gas de la sala grande (Recursos Humanos)   {tipo, sala, rejillas ([{x, y, fase}]),
#               valvula ({x, y, alcance, sala}: valvula.gd, en la pared del archivo o de otra habitación de dentro), abierto, avisado}
#   personal_laboratorio.gd  los trabajadores del laboratorio de la torre (aún no es un peligro: les falta la fuga)
#   morgue.gd         el evento de la morgue: los nomuertos que se levantan   {tipo, sala (la del depósito), hecho}
#   fogones_suelo.gd  el suelo del incinerador de la morgue, que quema en damero   {tipo, sala, casillas (Rect2i)}
#   terrario_reina.gd  la reina de las ratas topo del animalario: su terrario se llena de mutágeno y revienta
#   especimenes.gd  la escena de la Sala de especímenes: el científico de Velaria rompe los tanques de mutágeno
#               {tipo, sala, tipos (los durmientes de los tanques), hecho}
class_name Peligros

const CASILLA := 32
const LADOS := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]

# El frío de la cámara frigorífica (el supermercado y el restaurante)
const FRIO := {
	"dps": 3.0,          # vida por segundo dentro (a todos)
	"frena": 0.4,        # lo que frena: un 40 % más lento
	"despues": 1.5,      # segundos que dura al salir, hasta entrar en calor
	"congela": 4.0,      # un zombi que pasa estos segundos seguidos dentro se congela...
	"congelado": 2.0,    # ...y se queda quieto y azul este rato
}
# El fuego de la cocina del restaurante. El fogón (o la freidora) arde siempre y de ahí se va extendiendo
# los muebles de los que sale el fuego (y donde arden sus llamas, fuego.gd): los fogones y las freidoras; (29 nov) también los de
# GPT de la cocina del restaurante
const FOGONES := ["industrialstove", "fryer", "cocinafogones", "cocinafreidora"]
const FUEGO := {
	"dps": 12.0,         # a Johnny, como el del molotov (y sigue ardiendo 2 s al salir); a los zombis los prende
	"ronda": 3.0,        # cada cuánto puede prender cada casilla que arde una de al lado...
	"prende": 0.35,      # ...con esta suerte
	"arde": [15.0, 25.0],# lo que arde una casilla antes de apagarse (los focos, siempre)
	"enfria": 10.0,      # lo que tarda una casilla apagada en poder prender otra vez
	"tope": 0.35,        # como mucho, esta parte del suelo de la cocina ardiendo a la vez
	"empieza": 3,        # casillas que ya arden alrededor del foco al generarse...
	"antes": 10,         # ...y las rondas que lleva ardiendo cuando entras por primera vez
}
# El agua con corriente de la tienda de electrónica
const AGUA := {
	"casillas": [25, 35],# lo grande que es el charco
	"pulso": 1.2,        # un calambrazo a todo el charco cada tanto
	"dano": 10,          # a Johnny...
	"tieso": 0.4,        # ...que se queda tieso este rato
	"dano_zombi": 15,    # y a los zombis...
	"aturde": 1.0,       # ...que se quedan aturdidos (y siguen dentro: les vuelve a dar)
	"lejos_entrada": 5,  # casillas libres alrededor de la puerta de la tienda
	"oscuro_con": -0.12, # con corriente, la tienda está más clara que un piso (las teles encendidas)...
	"oscuro_sin": 0.1,   # ...y sin ella, más oscura (solo se ve con la linterna)
	"teles": 4,          # cuántas estanterías de teles dan luz, como mucho
}
# La porquería del Glotón (su habitación, sin muebles): montones de mierda y charcos de diarrea con
# ácido por el suelo (y salpicada por las paredes), que queman a Johnny al pisarla; a los zombis no, que es suya
const PORQUERIA := {
	"dps": 7.0,          # vida por segundo pisándola...
	"despues": 1.0,      # ...y lo que sigue escociendo al salir
	"parte": 0.45,       # qué parte del suelo cubre: todo lo de fuera de una elipse limpia en medio, para pelear
	"montones": 0.22,    # parte de las casillas sucias que llevan un montón encima
	"paredes": 0.4,      # parte de las casillas de muro pegadas al suelo (lados y abajo) con un pegote encima
}
# Las cosas tiradas por el suelo con las que se tropieza (las mancuernas del gimnasio del Gymbro y los cubos del
# cuarto de la limpieza de la portera): al pisar una, Johnny se cae y tarda en levantarse (sin daño; rodando se pasa
# por encima sin caer). A los zombis y al jefe no les pasa nada. La cosa sale rodando un poco, para que al
# levantarse no se vuelva a caer con la misma
const TROPIEZOS := {
	"mancuernas": 12,    # cuántas en el gimnasio
	"cubos": 10,         # cuántos en el cuarto de la limpieza (son más grandes que una mancuerna)
	"separadas": 110.0,  # como poco, a esta distancia unas de otras
	"lejos_muebles": 26.0,   # ni pegadas a una máquina o a la pared (que se vean y se pueda pasar al lado)
	"lejos_entrada": 90.0,   # ni junto a la puerta (ahí aparece Johnny)
	"pie": 8.0,          # lo cerca que tienen que pasar los pies de Johnny para tropezar
	"caido": 2.0,        # segundos que tarda en levantarse
	"rueda": 120.0,      # lo que sale rodando la cosa al tropezar con ella
}
# La luz fija de las habitaciones de los jefes de los Apartamentos (luz_jefe.gd): unas luces blancas (sin latido, sin
# sombras) repartidas por la sala; la del gimnasio del Gymbro (que no tiene lámparas) es la única que tiene, y en las
# de la portera, el Glotón y el jefe de bomberos se suman a lo suyo. Todas son de la misma medida (44 × 30 casillas)
const LUZ_JEFE := {
	"jefes": ["gloton", "gymbro", "portera", "bombero"],   # a quiénes se les pone
	"luces": [Vector2(-344, -220), Vector2(344, -220), Vector2(-344, 160), Vector2(344, 160), Vector2(0, -20)],   # desde el centro de la sala
	"radio": 440.0,      # hasta dónde llega cada una
	"fuerza": 0.95,      # lo fuerte que luce
	"color": Color(1.0, 0.93, 0.8),   # blanca, un poco cálida
}
# El cerco de fuego de la habitación del jefe de bomberos: arde siempre (no se apaga) todo lo pegado a las paredes,
# para que no se pueda huir de su giro con el lanzallamas arrimándose a ellas. Se reparte igual que la porquería del
# Glotón (franja_y_ovalo): en medio, una elipse limpia perfecta, siempre igual, como un ring
const CERCO := {
	"dps": 12.0,         # a Johnny, como el fuego de la cocina (y sigue ardiendo 2 s al salir); a los zombis los prende
	"parte": 0.45,       # qué parte del suelo arde: todo lo de fuera de la elipse, hasta la pared (como la porquería)
	"luces": 10,         # luces de fuego repartidas por el borde de la elipse (no hay más luz en la habitación)
}
# Los bidones contra el jefe del Glotón y del bombero (M16, bidones.gd; lo que hacen, en sus const)
const BIDONES := {
	"cuantos": 3,        # en cada habitación (de un solo uso)
	"dentro": 0.78,      # a qué parte del radio de la elipse limpia (1: en su borde, donde empieza la franja)
}


# El ventanal roto (viento.gd; lo tenían Marketing y Dirección): a treinta plantas de altura, la corriente empuja hacia él. A
# Johnny lo arrastra poco a poco y, si llega al borde, se agarra (le quita vida y sale despedido hacia dentro); a los
# zombis despiertos los tira por la ventana. Detrás de un mueble no sopla: se cruza pegado a las mesas.
# (9 dic, el dueño: dormido desde que se quitaron los departamentos de la torre, que se rehacen uno a uno; sin sala que lo ponga)
const VIENTO := {
	"cerca": 90.0,       # lo que empuja pegado al ventanal (unidades por segundo; Johnny anda a 210)...
	"lejos": 30.0,       # ...y en la otra punta de la sala
	"zombis": 1.6,       # a los zombis, más (son torpes): cerca del ventanal, aunque anden hacia otro lado, se los lleva
	"flojo": 0.5,        # entre racha y racha sopla a la mitad...
	"calma": 4.0,        # ...este rato...
	"racha": 2.0,        # ...y luego, este, con toda su fuerza
	"abrigo": 96.0,      # un mueble a menos de esto, entre él y el ventanal, lo resguarda (3 casillas)
	"borde": 30.0,       # a esta distancia de la cara del muro, en el hueco, se está en el borde
	"dano": 20,          # lo que le quita a Johnny agarrarse al borde...
	"rebote": 1100.0,    # ...y el empujón hacia dentro (más que el fregonazo de la portera: que no vuelva a caer enseguida)
	"casillas": 4,       # lo alto que es el hueco del ventanal
}
# Las cámaras de seguridad (camaras.gd; las tenían Informática y Seguridad corporativa): en las esquinas de arriba de la sala
# grande, barren el suelo con su cono de luz. Si ven a Johnny un rato, salta la alarma: se despiertan los zombis de la
# sala y llegan refuerzos por la puerta. Se rompen de un disparo. (9 dic, el dueño: dormido desde que se quitaron los departamentos de la torre, que se rehacen uno a uno; sin sala que lo ponga)
const CAMARAS := {
	"alcance": 288.0,    # lo largo que es el cono (9 casillas)
	"abre": 0.32,        # la mitad de lo ancho que es (en radianes: unos 18 grados a cada lado)
	"barre": 0.6,        # lo que gira a cada lado del centro de su barrido (unos 35 grados)...
	"vuelta": 8.0,       # ...y lo que tarda en ir y volver
	"ve": 0.5,           # segundos viendo a Johnny hasta que salta la alarma (sin verle, se vacía a la mitad de ese paso)
	"alarma": 6.0,       # lo que suena la alarma
	"descanso": 4.0,     # después, lo que tarda en volver a vigilar
	"refuerzos": 2,      # los empleados de Velaria que llegan por la puerta (una vez por cámara)
	"lejos_puerta": 3,   # la cámara del medio (camaras con "en_medio"), a estas casillas como poco de una puerta
}
# El gas de las rejillas (gas.gd; lo tenía Recursos Humanos): el VD-7 del aire acondicionado. A ratos, cada rejilla echa una
# nube morada. A Johnny no le hace nada (es el Sujeto 0); a los zombis despiertos los duerme un rato y luego despiertan
# frenéticos. Se corta (y se vuelve a abrir) con la válvula del archivo (valvula.gd). (9 dic, el dueño: dormido desde que se quitaron los departamentos de la torre, que se rehacen uno a uno; sin sala que lo ponga)
const GAS := {
	"rejillas": 3,       # cuántas en la sala grande
	"separadas": 5,      # casillas como poco entre una y otra
	"lejos_entrada": 4,  # y de la puerta del departamento
	"parada": 9.0,       # lo que está cada una sin echar gas...
	"echa": 5.0,         # ...y lo que está echándolo
	"radio": 52.0,       # lo grande que es la nube (unas 3 casillas de ancho)
	"duerme": 3.0,       # lo que duerme un zombi que la pisa...
	"frenetico": 6.0,    # ...y lo que va frenético al despertar...
	"rapido": 1.5,       # ...así de rápido
}


# Los peligros de una tienda (el sitio, ya con sus muebles). Vacío si su tipo no tiene. Con su propio dado (de la
# semilla del sitio): así no cambia nada de lo demás que sale en la planta
const FRANJA_FOGONES := 2   # las filas de arriba del incinerador de la morgue, las de los muebles, sin rejillas que quemen


static func de_tienda(sitio: Dictionary) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(sitio.surtido) + 4111
	var lista := []
	for s in sitio.apt.salas:
		if s.uso == "camara":
			lista.append({"tipo": "frio", "sala": s.id, "avisado": false})
		elif s.uso == "cocina" and sitio.tienda == "restaurante":
			var f := fuego(sitio, s, rng)
			if not f.is_empty():
				lista.append(f)
	if sitio.tienda == "electronica" and not Tienda.SIN_AGUA.has("electronica"):   # (Tienda.SIN_AGUA: el agua, quitada de momento)
		var a := agua(sitio, rng)
		if not a.is_empty():
			lista.append(a)
	# los de las salas de Torre Velaria, en la sala grande. (Hasta el 9 dic, también los de sus departamentos: el viento del
	# ventanal, las cámaras y el gas de las rejillas, que se quedan aquí, dormidos, para las salas que se rehagan)
	var torre := {}
	match sitio.tienda:
		"especimenes":
			# (6 dic, el dueño) la escena del científico de Velaria y los tanques de mutágeno (especimenes.gd). "tipos": los
			# durmientes que saldrán de los tanques (los pone planta.gd con los de la horda); "hecho": ya han salido
			torre = {"tipo": "especimenes", "sala": sitio.apt.salas[0].id, "tipos": [], "hecho": false}
		"laboratorio":
			# (19 dic, el dueño) los trabajadores del laboratorio (personal_laboratorio.gd), que mutarán con la fuga del mutágeno
			torre = {"tipo": "personal", "sala": sitio.apt.salas[0].id, "hecho": false}
		"animalario":
			# (20 dic, el dueño) el terrario de la reina de las ratas topo, que revienta al entrar Johnny en las colonias (terrario_reina.gd)
			for s in sitio.apt.salas:
				if s.uso == "tienda":
					torre = {"tipo": "terrario", "sala": s.id, "hecho": false}
		"morgue":
			# (22 dic, el dueño) el suelo del incinerador, que quema en damero como el de la cocina del cocinero (fogones_suelo.gd)
			# y su evento (23 dic): los nomuertos de las camillas y los cajones del depósito (morgue.gd)
			for s in sitio.apt.salas:
				if s.uso == "tienda":
					lista.append({"tipo": "morgue", "sala": s.id, "hecho": false})
				if s.uso == "incinerador":
					# (con la puerta arriba, el tabique de debajo tapa sus tres últimas filas: ahí, sin rejillas, que no queme sin verse)
					var tapadas := 3 if sitio.apt.entrada.lado == "arriba" else 0
					torre = {"tipo": "fogones_suelo", "sala": s.id,
						"casillas": Rect2i(s.c0, s.f0 + FRANJA_FOGONES, s.ancho, s.fondo - FRANJA_FOGONES - tapadas)}
		"invernadero":
			# (20 dic, el dueño) la planta madre, pegada a la pared en el medio de la nave de cultivo (planta_madre.gd), y sus tres
			# válvulas de riego (21 dic), una en la pared de arriba de cada estancia pequeña (valvula_riego.gd), envueltas en raíces:
			# siempre pegadas a la pared de la izquierda (el dueño; a su derecha, sus dos muebles con la puerta a la nave en medio,
			# Catalogo.SALAS "<uso>-invernadero")
			var valvulas := []
			for s in sitio.apt.salas:
				if s.uso != "tienda":
					valvulas.append({"x": (s.c0 + 0.9) * float(CASILLA), "y": float(s.f0 * CASILLA), "alcance": 70.0, "sala": s.id,
						"estado": "envuelta"})
			for s in sitio.apt.salas:
				if s.uso == "tienda":
					torre = {"tipo": "planta_madre", "sala": s.id, "hecho": false, "valvulas": valvulas}
	if not torre.is_empty():
		lista.append(torre)
	return lista


# La porquería del Glotón: todo lo pegado a las paredes de su habitación, con la elipse limpia en medio (franja_y_ovalo:
# siempre igual). Con su propio dado, como de_tienda, solo para lo de encima: qué casillas sucias llevan un montón (1,
# charco; 2, charco con un montón encima) y los pegotes de las paredes
static func del_gloton(sitio: Dictionary) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(sitio.surtido) + 7331
	var apt: Dictionary = sitio.apt
	var sala: Dictionary = apt.salas[0]
	var p: Dictionary = PORQUERIA
	var reparto := franja_y_ovalo(sitio, p.parte)
	var casillas: Dictionary = reparto.casillas
	for key in casillas:
		if rng.randf() < p.montones:
			casillas[key] = 2
	# y los lomos de los muros de los lados y de abajo, salpicados (el de arriba lleva lo suyo en su cara): de las
	# casillas de muro pegadas al suelo, una parte, cada una con una forma (0 a 2)
	var paredes := {}
	for f in range(sala.f0, sala.f0 + sala.fondo):
		for c in range(sala.c0, sala.c0 + sala.ancho):
			if dueno(apt, c, f) != sala.id:
				continue
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
				var k: Vector2i = Vector2i(c, f) + d
				if dueno(apt, k.x, k.y) == -1 and not paredes.has(k) and rng.randf() < p.paredes:
					paredes[k] = rng.randi_range(0, 2)
	return [{"tipo": "porqueria", "sala": sala.id, "casillas": casillas, "paredes": paredes, "avisado": false,
		"ovalo": reparto.ovalo}]   # (la elipse, para repartir las luces del resplandor)


# El reparto de la porquería del Glotón y del cerco de fuego del jefe de bomberos: todo lo pegado a las paredes de la
# habitación del jefe (la única sala de su piso) cubierto, y en medio una elipse limpia perfecta, siempre igual (no
# hay nada al azar), la zona de pelea, como un ring: así no se le puede rodear bordeando la habitación y hay que
# luchar cerca de él. La elipse tiene la forma de la habitación y el tamaño justo para que lo de fuera cubra "parte"
# del suelo; el acceso, de la puerta de entrada a la elipse, queda limpio (ahí aparece Johnny). Devuelve {casillas
# (casilla -> 1), ovalo {centro, rx, ry} (la elipse, en casillas)}
static func franja_y_ovalo(sitio: Dictionary, parte: float) -> Dictionary:
	var apt: Dictionary = sitio.apt
	var sala: Dictionary = apt.salas[0]
	var limpio := acceso(apt)
	# la elipse: con la forma de la habitación y el área que deja limpia (1 - parte)
	var centro := Vector2(sala.c0 + sala.ancho / 2.0, sala.f0 + sala.fondo / 2.0)
	var escala := sqrt((1.0 - parte) * 4.0 / PI)
	var rx: float = sala.ancho / 2.0 * escala
	var ry: float = sala.fondo / 2.0 * escala
	var casillas := {}
	for f in range(sala.f0, sala.f0 + sala.fondo):
		for c in range(sala.c0, sala.c0 + sala.ancho):
			var fuera := Vector2((c + 0.5 - centro.x) / rx, (f + 0.5 - centro.y) / ry).length() > 1.0
			if fuera and dueno(apt, c, f) == sala.id and not limpio.has(Vector2i(c, f)):
				casillas[Vector2i(c, f)] = 1
	return {"casillas": casillas, "ovalo": {"centro": centro, "rx": rx, "ry": ry}}


# El acceso limpio de la habitación del jefe, de la puerta de entrada (arriba o abajo) a la elipse de franja_y_ovalo:
# el hueco de delante de la puerta (Muebles.delante_de; ahí aparece Johnny) y un pasillo de su mismo ancho, unas 5
# casillas, de la puerta hacia el centro de la sala. La puerta está siempre en el centro de la pared (Apartamento.habitacion_jefe),
# así que el pasillo va recto hasta la elipse. Devuelve sus casillas (casilla -> true)
static func acceso(apt: Dictionary) -> Dictionary:
	var sala: Dictionary = apt.salas[0]
	var en: float = (apt.entrada.c + 1) * CASILLA
	var hueco: Rect2 = Muebles.delante_de({"cols": apt.cols, "filas": apt.filas}, apt.entrada.lado, en)
	# el pasillo: las casillas que pisan la raya de la puerta al centro de la sala, ensanchada como el hueco
	var puerta := Vector2(en, (sala.f0 if apt.entrada.lado == "arriba" else sala.f0 + sala.fondo) * CASILLA)
	var medio := Vector2(sala.c0 + sala.ancho / 2.0, sala.f0 + sala.fondo / 2.0) * CASILLA
	var lejos := hueco.size.x / 2.0 + CASILLA / 2.0
	var casillas := {}
	for f in range(sala.f0, sala.f0 + sala.fondo):
		for c in range(sala.c0, sala.c0 + sala.ancho):
			var caja := Rect2(c * CASILLA, f * CASILLA, CASILLA, CASILLA)
			var p := caja.get_center()
			if hueco.intersects(caja) or p.distance_to(Geometry2D.get_closest_point_to_segment(p, puerta, medio)) < lejos:
				casillas[Vector2i(c, f)] = true
	return casillas


# Dónde van las luces de una franja con su elipse (las del resplandor de la porquería y las del cerco de fuego):
# "cuantas" puntos repartidos por el borde de la elipse limpia (la franja empieza ahí), cada uno en la casilla de la
# franja más cercana (como mucho a 4 casillas del punto); así alumbran la franja y, hacia dentro, la zona de pelea
static func luces_del_ovalo(datos: Dictionary, cuantas: int) -> Array:
	var ov: Dictionary = datos.ovalo
	var focos := []
	for i in cuantas:
		var a := i * TAU / cuantas
		var meta: Vector2 = ov.centro + Vector2(cos(a) * ov.rx, sin(a) * ov.ry)
		var mejor := Vector2i(-1, -1)
		var cerca := 4.0
		for c in datos.casillas:
			var d: float = (Vector2(c) + Vector2(0.5, 0.5)).distance_to(meta)
			if d < cerca:
				cerca = d
				mejor = c
		if mejor != Vector2i(-1, -1) and not mejor in focos:
			focos.append(mejor)
	return focos


# Las mancuernas del gimnasio del Gymbro: unas tumbadas a lo ancho y otras a lo largo (tirar_cosas)
static func del_gymbro(sitio: Dictionary) -> Array:
	return tirar_cosas(sitio, "mancuerna", TROPIEZOS.mancuernas, 5113)


# La luz fija de la habitación de un jefe de los Apartamentos (luz_jefe.gd): LUZ_JEFE.luces, desde el centro de la sala.
# planta.gd la añade al final de sus peligros (los de cada jefe, siempre los primeros)
static func luz_de_jefe(sitio: Dictionary) -> Dictionary:
	var sala: Dictionary = sitio.apt.salas[0]
	var luces := []
	for o in LUZ_JEFE.luces:
		luces.append(sala.centro + o)
	return {"tipo": "luz_jefe", "sala": sala.id, "luces": luces}


# Los cubos del cuarto de la limpieza de la portera: de pie, con agua sucia, todos iguales (tirar_cosas)
static func de_la_portera(sitio: Dictionary) -> Array:
	return tirar_cosas(sitio, "cubo", TROPIEZOS.cubos, 6217)


# Cosas con las que se tropieza ("mancuerna" o "cubo"), repartidas al azar por el suelo libre de la habitación del
# jefe (la única sala de su piso), separadas unas de otras, sin pegarse a los muebles ni a las paredes y lejos de la
# puerta de entrada. Con su propio dado, como de_tienda. La mancuerna, tumbada a lo ancho o a lo largo ("giro"); el
# cubo, de pie ("volcado": 0; al tropezar con él, vuelca: tropiezos.gd)
static func tirar_cosas(sitio: Dictionary, forma: String, cuantas: int, semilla: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(sitio.surtido) + semilla
	var apt: Dictionary = sitio.apt
	var sala: Dictionary = apt.salas[0]
	var t: Dictionary = TROPIEZOS
	var entrada: Rect2 = Muebles.delante_de({"cols": apt.cols, "filas": apt.filas}, apt.entrada.lado,
		(apt.entrada.c + 1) * CASILLA).grow(t.lejos_entrada)
	var cosas := []
	for intento in 600:
		if cosas.size() >= cuantas:
			break
		var p := Vector2(rng.randf_range(sala.c0, sala.c0 + sala.ancho), rng.randf_range(sala.f0, sala.f0 + sala.fondo)) * CASILLA
		p = (p / 2.0).round() * 2.0   # en píxeles enteros del dibujo
		if not libre_para_cosas(sitio, sala.id, p, t.lejos_muebles) or entrada.has_point(p):
			continue
		if cosas.any(func(k): return k.pos.distance_to(p) < t.separadas):
			continue
		var cosa := {"pos": p, "forma": forma, "giro": 0.0 if rng.randf() < 0.5 else PI / 2.0}
		if forma == "cubo":
			cosa.giro = 0.0
			cosa.volcado = 0
		cosas.append(cosa)
	return [{"tipo": "tropiezos", "sala": sala.id, "cosas": cosas, "avisado": false}]


# El cerco de fuego del jefe de bomberos: su habitación (la única sala de su piso, sin muebles) arde por el borde,
# repartido igual que la porquería del Glotón (franja_y_ovalo): en medio, una elipse limpia perfecta, siempre igual,
# donde se pelea, como un ring, y todo lo de fuera ardiendo hasta la pared; el acceso, de la puerta de entrada a la
# elipse, no arde (acceso: por ahí se entra y ahí aparece Johnny). Cada casilla que arde, en "casillas" (casilla -> 1), y la elipse
# ("ovalo"), para repartir las luces
static func del_bombero(sitio: Dictionary) -> Array:
	var reparto := franja_y_ovalo(sitio, CERCO.parte)
	return [{"tipo": "cerco", "sala": sitio.apt.salas[0].id, "casillas": reparto.casillas, "ovalo": reparto.ovalo,
		"avisado": false}]


# Los bidones contra el jefe (M16, bidones.gd): BIDONES.cuantos de pie en la elipse limpia del medio (franja_y_ovalo),
# cerca de su borde, repartidos por los lados y el fondo (lejos de la puerta, por donde se entra). "contenido": "fuego"
# (el Glotón) o "acido" (el bombero). Siempre en el mismo sitio. Cada uno: {pos, usado}
static func bidones(sitio: Dictionary, contenido: String) -> Dictionary:
	var ov: Dictionary = franja_y_ovalo(sitio, CERCO.parte if contenido == "acido" else PORQUERIA.parte).ovalo
	var puerta := -PI / 2.0 if sitio.apt.entrada.lado == "arriba" else PI / 2.0
	var cosas := []
	for k in BIDONES.cuantos:
		# de un lado de la puerta al otro, por el fondo: a 0,6 π, π y 1,4 π de ella
		var a: float = puerta + PI * lerpf(0.6, 1.4, float(k) / maxf(1.0, BIDONES.cuantos - 1))
		var p: Vector2 = (ov.centro + Vector2(cos(a) * ov.rx, sin(a) * ov.ry) * BIDONES.dentro) * CASILLA
		cosas.append({"pos": (p / 2.0).round() * 2.0, "usado": false})
	return {"tipo": "bidones", "sala": sitio.apt.salas[0].id, "contenido": contenido, "cosas": cosas}


# ¿Puede estar ahí una cosa tirada? En el suelo de la sala, a "margen" de las paredes y de los muebles (por arriba
# de los muebles, más: su dibujo sube y la taparía)
static func libre_para_cosas(sitio: Dictionary, sala: int, p: Vector2, margen: float) -> bool:
	for d in [Vector2(-margen, -margen), Vector2(margen, -margen), Vector2(-margen, margen), Vector2(margen, margen)]:
		var c := casilla(p + d)
		if dueno(sitio.apt, c.x, c.y) != sala:
			return false
	for m in sitio.muebles:
		if Muebles.hueco(m).grow_individual(margen, margen + 50.0, margen, margen).has_point(p):
			return false
	return true


# ¿Hay ahí fuego o agua? (para no poner a los zombis dormidos encima: planta.gd)
static func encima(sitio: Dictionary, pos: Vector2) -> bool:
	var c := casilla(pos)
	for p in sitio.get("peligros", []):
		if p.tipo == "fuego" and p.arde.has(c):
			return true
		if p.tipo == "cerco" and p.casillas.has(c):
			return true
		if p.tipo == "agua" and c in p.casillas:
			return true
	return false


# La primera vez que Johnny se mete en un peligro (o se acerca al agua con corriente), lo dice en voz alta
static func avisar(nodo: Node, datos: Dictionary, texto: String) -> void:
	if datos.avisado:
		return
	datos.avisado = true
	var partida := nodo.get_tree().current_scene
	if partida and partida.has_method("decir"):
		partida.decir(texto)


# ── Casillas ──

static func casilla(pos: Vector2) -> Vector2i:
	return Vector2i(floori(pos.x / CASILLA), floori(pos.y / CASILLA))


static func centro(c: Vector2i) -> Vector2:
	return (Vector2(c) + Vector2(0.5, 0.5)) * CASILLA


static func dueno(apt: Dictionary, c: int, f: int) -> int:
	if c < 0 or f < 0 or c >= apt.cols or f >= apt.filas:
		return -1
	return apt.dueno[f * apt.cols + c]


# ¿Tapa un mueble esa casilla? (su centro, dentro de su hueco)
static func bajo_mueble(sitio: Dictionary, c: Vector2i) -> bool:
	for m in sitio.muebles:
		if Muebles.hueco(m).has_point(centro(c)):
			return true
	return false


# Las casillas de alrededor de las puertas de una sala (el hueco y "margen" casillas más a cada lado)
static func junto_a_puertas(apt: Dictionary, sala: int, margen: int) -> Dictionary:
	var cerca := {}
	for p in apt.puertas:
		if p.a != sala and p.b != sala:
			continue
		for f in range(p.f - margen, p.f + p.fondo + margen):
			for c in range(p.c - margen, p.c + p.ancho + margen):
				cerca[Vector2i(c, f)] = true
	return cerca


# La casilla de suelo de la sala que está pegada a una puerta (por donde se entra en ella)
static func al_lado_de(apt: Dictionary, p: Dictionary, sala: int) -> Vector2i:
	for c in [Vector2i(p.c, p.f - 1), Vector2i(p.c, p.f + p.fondo), Vector2i(p.c - 1, p.f), Vector2i(p.c + p.ancho, p.f)]:
		if dueno(apt, c.x, c.y) == sala:
			return c
	return Vector2i(p.c, p.f)


# El camino más corto (en casillas) de "desde" a "hasta" pisando solo las de "pasa"; vacío si no hay
static func camino(pasa: Dictionary, desde: Vector2i, hasta: Vector2i) -> Array:
	var de := {desde: desde}
	var cola := [desde]
	while not cola.is_empty():
		var c: Vector2i = cola.pop_front()
		if c == hasta:
			var ruta := [c]
			while ruta[0] != desde:
				ruta.push_front(de[ruta[0]])
			return ruta
		for d in LADOS:
			var n: Vector2i = c + d
			if pasa.has(n) and not de.has(n):
				de[n] = c
				cola.append(n)
	return []


# ── El fuego de la cocina ──
# Puede arder todo el suelo de la cocina menos junto a sus puertas y el camino de la puerta de la cocina a la del
# aseo (y una casilla a cada lado): siempre se puede llegar al superviviente. El foco, delante del fogón o de la
# freidora; si no hay, en una casilla al azar
static func fuego(sitio: Dictionary, sala: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var apt: Dictionary = sitio.apt
	var suelo := {}
	for f in range(sala.f0, sala.f0 + sala.fondo):
		for c in range(sala.c0, sala.c0 + sala.ancho):
			if dueno(apt, c, f) == sala.id:
				suelo[Vector2i(c, f)] = true
	var libre := junto_a_puertas(apt, sala.id, 1)
	var entradas := []
	for p in apt.puertas:
		if p.a == sala.id or p.b == sala.id:
			entradas.append(al_lado_de(apt, p, sala.id))
	for i in range(1, entradas.size()):
		for c in camino(suelo, entradas[0], entradas[i]):
			libre[c] = true
			for d in LADOS:
				libre[c + d] = true
	var casillas := []
	for c in suelo:
		if not libre.has(c):
			casillas.append(c)
	if casillas.is_empty():
		return {}
	var focos := []
	for m in sitio.muebles:
		if m.zona == sala.id and m.tipo in FOGONES:
			var h := Muebles.hueco(m)
			var c := casilla(Vector2(h.get_center().x, h.end.y + CASILLA * 0.5))
			if c in casillas and not c in focos:
				focos.append(c)
	if focos.is_empty():
		focos.append(casillas[rng.randi() % casillas.size()])
	var arde := {}
	for c in focos:
		arde[c] = INF   # los focos no se apagan nunca
	# unas pocas más alrededor del foco
	for i in FUEGO.empieza:
		var vecinas := []
		for c in arde:
			for d in LADOS:
				if c + d in casillas and not arde.has(c + d):
					vecinas.append(c + d)
		if vecinas.is_empty():
			break
		arde[vecinas[rng.randi() % vecinas.size()]] = rng.randf_range(FUEGO.arde[0], FUEGO.arde[1])
	return {"tipo": "fuego", "sala": sala.id, "casillas": casillas, "focos": focos, "arde": arde, "apagadas": {},
		"quemadas": {}, "tope": maxi(focos.size() + 2, roundi(suelo.size() * FUEGO.tope)), "nuevo": true, "avisado": false}


# ── El agua de la tienda de electrónica ──
# Un charco con forma de mancha en la sala de venta, lejos de la puerta de la tienda y de las de dentro, y que
# siempre deja camino desde la entrada a todas las habitaciones del fondo sin pisarlo. El cable pelado llega desde
# la pared más cercana. Y el cuadro eléctrico, en la pared de arriba del almacén o de las taquillas
static func agua(sitio: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var apt: Dictionary = sitio.apt
	var entrada := Vector2i(apt.entrada.c, apt.filas - Tienda.BORDE - 1 if apt.entrada.lado == "abajo" else Tienda.BORDE)
	var cerca := junto_a_puertas(apt, 0, 2)
	var suelo := {entrada: true}   # por donde se anda: suelo sin muebles y huecos de puerta
	var sitios := []               # donde puede haber agua
	for f in apt.filas:
		for c in apt.cols:
			var k := Vector2i(c, f)
			var d := dueno(apt, c, f)
			if d == -2 or (d == 0 and not bajo_mueble(sitio, k)):
				suelo[k] = true
			if d == 0 and not cerca.has(k) and Vector2(k - entrada).length() > AGUA.lejos_entrada:
				sitios.append(k)
	if sitios.is_empty():
		return {}
	var dentro: Array = apt.puertas.filter(func(p): return p.a == 0 or p.b == 0)
	var se_puede := {}
	for k in sitios:
		se_puede[k] = true
	# M77: en la tienda fija, el charco es el dibujado en su plano (Tienda.PLANOS, ~): se prueba una sola vez
	var fijo: Array = apt.get("agua", [])
	for intento in (1 if not fijo.is_empty() else 40):
		var charco := {}
		for k in fijo:
			charco[k] = true
		if fijo.is_empty():
			var cuantas := rng.randi_range(AGUA.casillas[0], AGUA.casillas[1])
			charco = {sitios[rng.randi() % sitios.size()]: true}
			while charco.size() < cuantas:
				# las vecinas que pueden mojarse, repetidas por cada vecina mojada que tengan: sale redondeado
				var opciones := []
				for k in charco:
					for d in LADOS:
						if se_puede.has(k + d) and not charco.has(k + d):
							opciones.append(k + d)
				if opciones.is_empty():
					break
				charco[opciones[rng.randi() % opciones.size()]] = true
			if charco.size() < AGUA.casillas[0]:
				continue
		# (27 nov, el dueño: la electrónica inundada, Tienda.LABERINTOS) el camino seco solo llega a la sala de juegos y el cable
		# cae donde dice su dibujo: la prueba --laberinto mira que se llega
		var inundada: bool = apt.has("cable")
		var pasa := suelo.duplicate()
		for k in charco:
			pasa.erase(k)
		if not inundada and dentro.any(func(p): return camino(pasa, entrada, Vector2i(p.c, p.f)).is_empty()):
			continue
		# el cable: desde el pie de la pared (de arriba) más cercano a una casilla del charco
		var mejor := {}
		if inundada:
			mejor = {"largo": 0.0, "agua": apt.cable + Vector2i(0, 1), "pared": apt.cable}
		for k in ([] if inundada else charco):
			for f in range(maxi(0, k.y - 8), k.y + 1):
				for c in range(k.x - 8, k.x + 9):
					if dueno(apt, c, f) == 0 and dueno(apt, c, f - 1) == -1 and not bajo_mueble(sitio, Vector2i(c, f)):
						var largo: float = absi(c - k.x) + absi(f - k.y) + (0.5 if dueno(apt, c - 1, f - 1) != -1 or dueno(apt, c + 1, f - 1) != -1 else 0.0)
						if mejor.is_empty() or largo < mejor.largo:
							mejor = {"largo": largo, "agua": k, "pared": Vector2i(c, f)}
		if mejor.is_empty():
			continue
		# (en la inundada, siempre en la pared de arriba de la sala de juegos, la de uso "taquillas": se llega por el laberinto)
		var cuadro := cuadro_electrico(sitio, rng, ["taquillas"], false) if inundada else cuadro_electrico(sitio, rng)
		if cuadro.is_empty():
			continue
		# (28 nov, el dueño) en la inundada, la puerta del almacén, atascada por el cortocircuito hasta cortar la luz (atasco.gd)
		for p in (dentro if inundada else []):
			if apt.salas[p.b if p.a == 0 else p.a].uso == "almacen":
				p.atascada = true
		return {"tipo": "agua", "sala": 0, "casillas": charco.keys(), "cable": mejor.agua,
			"cable_desde": Vector2((mejor.pared.x + 0.5) * CASILLA, mejor.pared.y * CASILLA), "cuadro": cuadro,
			"corriente": true, "arreglado": false, "avisado": false}
	return {}


# El cuadro eléctrico (y la válvula del gas de Recursos Humanos, en el archivo: "usos"; más estrecha: "holgura"), colgado en la pared de arriba de una habitación del fondo (como el armarito del baño:
# planta.armaritos): lo más centrado posible, sin tapar una puerta y sin un mueble debajo (las taquillas y las
# estanterías lo taparían). Si no cabe en ninguna, en la pared de arriba de la sala de venta. {x, y (el pie de la
# pared), alcance (hasta dónde se puede usar desde delante), sala}
static func cuadro_electrico(sitio: Dictionary, rng: RandomNumberGenerator, usos := ["almacen", "taquillas"], en_venta := true, holgura := 18.0,
		evitar: Array = []) -> Dictionary:
	var apt: Dictionary = sitio.apt
	var salas: Array = apt.salas.filter(func(s): return s.uso in usos)
	if rng.randf() < 0.5 and not apt.get("fijo", false):
		salas.reverse()   # unas veces en una y otras en la otra (en la tienda fija, M77, siempre en el almacén)
	if en_venta:
		salas.append(apt.salas[0])   # si no cabe en ninguna, en la sala de venta
	for s in salas:
		var mejor := {}
		for c in range(s.c0 + 1, s.c0 + s.ancho - 1):
			var muro := true
			for dc in ([-1, 0, 1] if holgura > 10.0 else [0]):
				if dueno(apt, c + dc, s.f0 - 1) != -1 or dueno(apt, c + dc, s.f0) != s.id:
					muro = false
			if not muro:
				continue
			var x := (c + 0.5) * CASILLA
			if evitar.any(func(e): return absf(x - e) < 5 * CASILLA):
				continue   # (lejos de esas: la puerta de entrada, que si no se giraría solo con entrar, u otra válvula)
			var tapado := false
			for m in sitio.muebles:
				var h := Muebles.hueco(m)
				if m.zona == s.id and h.position.y < s.f0 * CASILLA + 8 and absf(m.x - x) < h.size.x / 2.0 + holgura:
					tapado = true
			if tapado:
				continue
			var nota := absf(x - (s.c0 + s.ancho / 2.0) * CASILLA)
			if mejor.is_empty() or nota < mejor.nota:
				mejor = {"x": x, "y": float(s.f0 * CASILLA), "alcance": 70.0, "sala": s.id, "nota": nota}
		if not mejor.is_empty():
			return mejor
	return {}


# ── Torre Velaria ──

# El ventanal roto: en la pared de un lado de la sala grande (la que da al pasillo, que va de lado a lado), en medio
# de su alto. El lado, según el dado del sitio (si los dos dan a la calle)
static func viento(sitio: Dictionary) -> Dictionary:
	var apt: Dictionary = sitio.apt
	var sala: Dictionary = apt.salas[0]
	var alto: int = mini(VIENTO.casillas, sala.fondo - 2)
	# (en medio de lo que se ve del suelo: la cara del muro de abajo tapa sus tres últimas filas)
	var f0: int = sala.f0 + maxi(1, (sala.fondo - 3 - alto) / 2)
	var lados := []
	for lado in ["izquierda", "derecha"]:
		var hacia := -1 if lado == "izquierda" else 1
		var c: int = sala.c0 - 1 if lado == "izquierda" else sala.c0 + sala.ancho
		var vale := true
		for f in range(f0, f0 + alto):
			# el hueco: muro de fuera (sin nada detrás) y, delante, suelo de la sala
			if dueno(apt, c, f) != -1 or dueno(apt, c + hacia, f) != -1 or dueno(apt, c - hacia, f) != sala.id:
				vale = false
		if vale:
			lados.append(lado)
	if lados.is_empty():
		return {}
	var lado: String = lados[int(sitio.surtido) % lados.size()]
	var x: float = sala.c0 * CASILLA if lado == "izquierda" else (sala.c0 + sala.ancho) * CASILLA
	return {"tipo": "viento", "sala": sala.id, "lado": lado, "x": x, "y0": float(f0 * CASILLA),
		"y1": float((f0 + alto) * CASILLA), "avisado": false}


# Las cámaras: cerca de las dos esquinas de arriba de la sala grande, colgadas en la pared y mirando hacia el centro; con
# "en_medio" (la tenía Seguridad corporativa), una más en medio de la pared de arriba, mirando hacia abajo. Nunca encima de una puerta (ni de la de entrada)
# ni tapadas por un mueble alto pegado a la pared (los racks, los armarios): se corren hacia dentro hasta un hueco libre
static func camaras(sitio: Dictionary, en_medio := false) -> Dictionary:
	var apt: Dictionary = sitio.apt
	var sala: Dictionary = apt.salas[0]
	var y := float(sala.f0 * CASILLA)
	var medio := Vector2((sala.c0 + sala.ancho / 2.0) * CASILLA, (sala.f0 + sala.fondo / 2.0) * CASILLA)
	var cerca := junto_a_puertas(apt, sala.id, 1)
	var libre := func(c: int) -> bool:
		if cerca.has(Vector2i(c, sala.f0)) or dueno(apt, c, sala.f0 - 1) != -1:
			return false
		if apt.entrada.lado == "arriba" and c >= apt.entrada.c - CAMARAS.lejos_puerta and c <= apt.entrada.c + 1 + CAMARAS.lejos_puerta:
			return false
		var x := (c + 0.5) * CASILLA
		for m in sitio.muebles:
			var h := Muebles.hueco(m)
			if m.zona == sala.id and h.position.y < y + 8 and absf(m.x - x) < h.size.x / 2.0 + 14.0:
				return false
		return true
	var lista := []
	for desde in [[sala.c0, 1], [sala.c0 + sala.ancho - 1, -1]]:
		for k in 8:
			var c: int = desde[0] + desde[1] * k
			if libre.call(c):
				var p := Vector2((c + 0.5) * CASILLA, y)
				lista.append({"x": p.x, "y": y, "mira": (medio - p).angle(), "rota": false, "llamo": false})
				break
	if en_medio:
		var mitad: float = sala.c0 + sala.ancho / 2.0
		var mejor := -1
		for c in range(sala.c0 + 3, sala.c0 + sala.ancho - 3):
			if libre.call(c) and (mejor == -1 or absf(c - mitad) < absf(mejor - mitad)):
				mejor = c
		if mejor != -1:
			lista.append({"x": (mejor + 0.5) * CASILLA, "y": y, "mira": PI / 2, "rota": false, "llamo": false})
	if lista.is_empty():
		return {}
	return {"tipo": "camaras", "sala": sala.id, "camaras": lista, "avisado": false}


# Las rejillas del gas: en el suelo de la sala grande, sin un mueble encima, lejos de la puerta y separadas entre sí; y
# la válvula, en la pared de arriba del archivo (como el cuadro eléctrico de la electrónica)
# Con "tres" (la planta de la limpiadora de noche, planta.gd: cuarto_limpieza), tres válvulas: en el archivo, en las
# entrevistas y en la pared de arriba de la sala grande, lejos de la puerta; cada una corta una rejilla y no se vuelve a
# abrir (valvula.gd). Van en "valvulas", cada una con su "rejilla"
static func gas(sitio: Dictionary, rng: RandomNumberGenerator, tres := false) -> Dictionary:
	var apt: Dictionary = sitio.apt
	var sala: Dictionary = apt.salas[0]
	var entrada := Vector2i(apt.entrada.c, apt.filas - Tienda.BORDE - 1 if apt.entrada.lado == "abajo" else Tienda.BORDE)
	var cerca := junto_a_puertas(apt, sala.id, 1)
	var sitios := []
	for f in range(sala.f0 + 1, sala.f0 + sala.fondo - 1):
		for c in range(sala.c0 + 1, sala.c0 + sala.ancho - 1):
			var k := Vector2i(c, f)
			if dueno(apt, c, f) == sala.id and not cerca.has(k) and not bajo_mueble(sitio, k) \
					and Vector2(k - entrada).length() > GAS.lejos_entrada:
				sitios.append(k)
	var rejillas := []
	for intento in 200:
		if rejillas.size() >= GAS.rejillas or sitios.is_empty():
			break
		var k: Vector2i = sitios[rng.randi() % sitios.size()]
		if rejillas.any(func(r): return Vector2(casilla(Vector2(r.x, r.y)) - k).length() < GAS.separadas):
			continue
		var p := centro(k)
		# cada una, en su momento del ciclo: no echan gas todas a la vez
		rejillas.append({"x": p.x, "y": p.y, "fase": rejillas.size() * (GAS.parada + GAS.echa) / GAS.rejillas})
	# (en el archivo o, si sus estanterías la taparían, en otra habitación de dentro; nunca en la sala grande, que la
	# pared de arriba es la de la puerta de entrada y se giraría solo con entrar)
	var valvula := {}
	for uso in ["archivo", "entrevistas", "bano"]:
		if valvula.is_empty():
			valvula = cuadro_electrico(sitio, rng, [uso], false, 6.0)   # (es más estrecha que el cuadro)
	if rejillas.is_empty() or valvula.is_empty():
		return {}
	if tres:
		# (si alguna habitación no tiene sitio, otra más en la sala grande; y si aun así faltan, menos rejillas)
		var valvulas := []
		var lejos := [(apt.entrada.c + 1) * CASILLA] if apt.entrada.lado == "arriba" else []
		for usos in [["archivo"], ["entrevistas"], [], [], []]:
			if valvulas.size() >= rejillas.size():
				break
			var v := cuadro_electrico(sitio, rng, usos, usos.is_empty(), 6.0, lejos if usos.is_empty() else [])
			if not v.is_empty():
				v.rejilla = valvulas.size()
				valvulas.append(v)
				if v.sala == sala.id:
					lejos.append(v.x)
		rejillas = rejillas.slice(0, valvulas.size())
		if valvulas.size() >= 2:
			return {"tipo": "gas", "sala": sala.id, "rejillas": rejillas, "valvulas": valvulas, "abierto": true,
				"avisado": false}
	return {"tipo": "gas", "sala": sala.id, "rejillas": rejillas, "valvula": valvula, "abierto": true, "avisado": false}
