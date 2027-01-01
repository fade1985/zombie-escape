# Las plantas del edificio (como src/building.js del juego JS; diseño en docs/MAPA.md)
#
# Cada planta es un pasillo largo con cuatro puertas, dos a cada lado (A y B arriba, C y D abajo). Detrás de
# cada una hay un "sitio" aparte: un apartamento o el apartamento de la jefa (cerrado con llave); en el centro
# comercial, una tienda (tienda.gd) o la del jefe. Allí, todas las puertas del pasillo están cerradas hasta coger la llave maestra que
# lleva el guardia (cerrojo "maestra"). En la planta
# baja, la puerta A es la sala de mantenimiento, donde empieza la partida, y por la puerta de su derecha se va a
# las viviendas de los supervivientes rescatados (viviendas.gd). En el pasillo hay además un
# ascensor averiado y, a la derecha, las escaleras, que no se abren hasta acabar con la jefa y por las que se llega a
# la planta de arriba; solo la planta baja tiene, a la izquierda, el portal del edificio.
#
# Aquí solo se decide qué hay y dónde (son datos); lo dibuja y lo monta mapa.gd.
class_name Planta

const CASILLA := 32
const MURO := 64                  # grosor de los muros de fuera
const PASILLO_COLS := 56
const PASILLO_FILAS := 12
const PUERTA_A := 14 * CASILLA    # a qué distancia de cada punta del pasillo están las puertas
const ESCAPARATE_A := 100         # en el centro comercial, a qué distancia de su puerta va cada escaparate
const ESCAPARATE_MEDIO := 58      # la mitad del ancho del escaparate más ancho (escaparate-electronica, 57 píxeles)
# Las tiendas con la puerta automática de cristal (la del súper, de GPT; en la farmacia, desde el 17 nov: se van pasando
# una a una a la puerta que se corre sola; ver puerta.gd, es_super)
const PUERTA_AUTOMATICA := ["supermercado", "farmacia"]
# (con la puerta automática, más ancha, 128 unidades: sus escaparates, más separados; 17 nov)
static func escaparate_a(tipo_tienda: String) -> float:
	return 124.0 if tipo_tienda in PUERTA_AUTOMATICA else float(ESCAPARATE_A)
const PLANTAS := 5                # planta baja y cuatro más (en el centro comercial, la última es la azotea)
const AZOTEA_TORRE := 15          # Torre Velaria tiene 15 pisos y la azotea es el último (numero_torre)
# La sala de mantenimiento: tres estancias de 10 × 10 casillas, una al lado de otra (el vestuario, el despacho y el
# taller), con un tabique de una casilla entre ellas y el muro de fuera alrededor (1152 × 448, algo más ancha que la
# pantalla: la cámara se mueve un poco al andar)
# M95: los cuadros del pasillo de los Apartamentos (de GPT: tools/pasillo_gpt.py)
const CUADROS := ["cuadro-bosque", "cuadro-flores", "cuadro-pueblo", "cuadro-lago", "cuadro-velero", "cuadro-retrato",
	"cuadro-bodegon", "cuadro-molino"]
const SALA_ESTANCIA := 10
const SALA_COLS := 2 + SALA_ESTANCIA * 3 + 2 + 2
const SALA_FILAS := 2 + SALA_ESTANCIA + 2
const SALA_PUERTA := 6            # la fila de arriba de las dos puertas de dentro (a media altura, como la de las viviendas)
# Cada estancia, de izquierda a derecha: su uso (el estilo de su suelo y su pared, en mapa.gd) y su nombre (en español,
# como todos los nombres de la planta: se traduce al enseñarlo, nombre_de_sitio). La del medio va primero (la
# habitación 0): ahí está la entrada y ahí empieza la partida
# [traducir]
const SALA_ESTANCIAS := [{"uso": "vestuario", "nombre": "Vestuario"}, {"uso": "despacho", "nombre": "Despacho"},
	{"uso": "taller", "nombre": "Taller"}]
# [/traducir]
const EXPO_COLS := 46            # la sala de exposición del modo pruebas
const EXPO_FILAS := 692           # (larga para que quepan todos los muebles y, debajo, junto a la puerta, todos los enemigos; si se queda corta, mapa.gd avisa)
const ARMAS_CASILLAS := 34       # la sala de pruebas (cuadrada): del centro a la pared caben 15 casillas
const AZOTEA_COLS := 44           # la azotea del centro comercial, como la del juego JS (rooms.js, ROOF_COLS)
const AZOTEA_FILAS := 30
# La azotea entera es la imagen de GPT (azotea-gpt.png, de tools/azotea_gpt.py; 11 nov, bloque M): el helipuerto de
# hormigón verde, a ras de suelo, con su aro amarillo y su H, las líneas blancas, la barandilla de los cuatro lados, la
# caseta de arriba a la izquierda y la pasarela de la derecha, por donde se llega. Los muros siguen la barandilla:
# arriba, 4 filas (la barandilla y la caseta); abajo, 3; a los lados, 2. La entrada, en el hueco de la barandilla de la
# derecha, al final de la pasarela (AZOTEA_ENTRADA)
const AZOTEA_MURO_ARRIBA := 4
const AZOTEA_MURO_ABAJO := 3
const AZOTEA_ENTRADA := 704.0           # la "y" de la puerta de llegada, en la pared de la derecha
const AZOTEA_ARO := Vector2(692, 479)   # el centro del aro amarillo: ahí espera el jefe y ahí baja el helicóptero
const AZOTEA_ARO_LIBRE := 230.0         # lo que queda limpio alrededor del aro (el aro y la H): sin manchas ni restos
# Lo de dentro de las líneas blancas: el ring del jefe final. Espera en el aro y, en cuanto entra Johnny, empieza la
# pelea (partida.gd, mirar_ring). No choca: está a ras de suelo
const PLATAFORMA := Rect2(180, 192, 1048, 614)
# Los aparatos de la azotea (de GPT: tools/muebles_gpt.py), los mismos en los dos edificios: [tipo, x del centro, y de
# arriba de lo que ocupa]. Un aire acondicionado en cada esquina, lo más esquinado posible pero con AZOTEA_RODEO libre
# hasta la barandilla por todos sus lados, para que se pueda rodear (Johnny y también el jefe más grande, la criatura
# del doctor Salas, de radio 48); y la torre de antena contra la barandilla de arriba, a la derecha de la caseta
const AZOTEA_RODEO := 130.0
const AZOTEA_APARATOS := [["acunit", 258, 258], ["acunit", 1150, 258], ["acunit", 258, 662], ["acunit", 1150, 662],
	["antennas", 620, 140]]

# El superviviente del centro comercial de esta partida: {planta, tienda, sala} (lo pone supervivientes.gd al
# empezar). En esa planta sale su tienda y se esconde en esa habitación de ella. Vacío: como siempre
static var tienda_fija := {}
# La recepcionista de Torre Velaria: en qué planta se esconde detrás del mostrador del vestíbulo (la 1; 0 = no le
# toca a ella). La pone supervivientes.gd al empezar, como tienda_fija
static var mostrador_fijo := 0
# En qué planta está el superviviente de esta partida (0 = en ninguna). La pone supervivientes.gd (poner_rescate): en esa
# planta, el científico muerto y la tele de las noticias van a otros apartamentos (un evento por apartamento como mucho)
static var rescate_planta := 0
# La joyería del centro comercial (parte 9): una por partida, en esta planta (la pone partida.gd al empezar; 0 =
# ninguna). Va en la segunda puerta normal de su planta, nunca en la del jefe ni en la del superviviente
static var joyeria_planta := 0
# Las salas de Torre Velaria que salen en la partida, por orden de puerta (generar; el animalario, desde el 20 dic, y el invernadero,
# desde el 22, la morgue, desde el 23, los dormitorios de ensayo, desde el 25, y el quirófano, desde el 26, el dueño). En la planta 14 caben dos y en las demás, tres: se sortean (salas_de_torre)
const SALAS_TORRE := ["especimenes", "laboratorio", "animalario", "invernadero", "morgue", "dormitorios", "quirofano"]
# La Sala de servidores (31 dic, el dueño), aparte: con el informático joven por rescatar, sale solo en la planta donde está él (tienda_fija),
# con la tropa de élite y su escena (hackeo.gd); desde que vive en los trasteros, entra en el sorteo con las demás (sueltas, que
# pone supervivientes.gd) y la guardan los que ya han mutado (ELITES). Lo mismo la Zona de residuos con la limpiadora de noche (31 dic,
# el dueño): ya rescatada, queda la masa de mutágeno, en medio de la nave. Y Recursos Humanos con la secretaria (31 dic, el dueño), que
# mientras se la persigue sale en la planta 14 (huida.gd)
static var sueltas: Array = []
const ELITES := {"tienda": 12, "otra": 1}   # la élite electrocutada: en la nave, los de la escena, y en cada una de las demás
# Las que solo van detrás de una puerta de la pared de arriba del pasillo, así que siempre con su entrada abajo y nunca del revés:
# el invernadero (21 dic, el dueño: la planta madre va en la pared de arriba de su nave, y del revés no quedaba bien)
# y Recursos Humanos (31 dic: la cristalera de la secretaria va en la pared de arriba de la oficina)
const SOLO_PUERTA_ARRIBA := ["invernadero", "rrhh"]
# El piso del cazador (Apartamento.PLANO_CAZADOR): en qué planta de la partida sale, en una de sus puertas normales (0 = en ninguna). Lo sortea
# la partida al empezar (sortear_cazador) y se guarda con ella (partida_guardada.gd); F10, partida.ir_al_cazador
static var piso_cazador := 0
# (1 ene 2027, el dueño) uno por partida como mucho, en la 1ª o la 2ª planta: con algo de equipo y con jefes por delante para usar su escopeta.
# Hasta que se entra en su piso por primera vez, en todas las partidas; después, en una de cada dos
const PLANTAS_CAZADOR := [2, 3]
const SALE_CAZADOR := 0.5
# Para las pruebas: la sala de la torre que sale en la primera puerta normal de cada planta (si no, la Sala de especímenes)
static var departamento_forzado := ""

# Dónde va la tele de las noticias de cada planta (M91; en el centro y la torre, M92), según el edificio: en qué tienda
# ("" en los apartamentos), qué mueble y en qué habitación. En los apartamentos, una tele de un salón; en el centro
# comercial, la tele grande de la pared de teles del medio (telespared3) de la sala de venta de Electrónica (10 dic: hasta
# entonces buscaba la estantería de teles de antes, tvshelf, que ya no sale desde que se rehízo Electrónica el 26 nov, y
# las plantas se quedaban sin noticias). Esa tienda sale siempre en todas las plantas
# (generar) para que ninguna se quede sin tele. En la torre no hay teles (31 dic, el dueño): las noticias
# salen en uno de los ordenadores ya dibujados de sus salas ("salas": en qué muebles y en qué habitación de cada una). El
# invernadero y la Zona de residuos no tienen ninguno: por eso, donde solo caben dos salas, no salen juntas (salas_de_torre)
const TELE_EN := {
	"apartamentos": {"tienda": "", "muebles": ["tv", "cazatele"], "sala": "salon"},   # (la segunda, la del piso del cazador)
	"centro": {"tienda": "electronica", "mueble": "telespared3", "sala": "tienda"},
	"torre": {"salas": {
		"especimenes": {"muebles": ["panelmandos", "panelmandos_detras"], "sala": "tienda"},
		"laboratorio": {"muebles": ["labmicroscopio"], "sala": "calidad"},
		"animalario": {"muebles": ["animpuesto"], "sala": "tienda"},
		"morgue": {"muebles": ["mormostrador"], "sala": "recepcion"},
		"dormitorios": {"muebles": ["dorpuesto"], "sala": "observacion"},
		"quirofano": {"muebles": ["mormostrador"], "sala": "preoperatorio"},
		"servidores": {"muebles": ["sermesa"], "sala": "programacion"},   # (la mesa del informático)
		"rrhh": {"muebles": ["rhpuesto"], "sala": "tienda"},   # (los puestos de la oficina general)
	}},
}

# Coste de cada zombi para "comprar" los de un apartamento con un presupuesto. Los lentos son baratos: van en grupo.
const COSTE := {"lento": 0.5, "normal": 1.0, "vecina": 1.0, "rapido": 1.0, "venenoso": 2.0, "explosivo": 2.0, "tentaculos": 3.0,
	"vigilante": 1.5, "dependienta": 1.5, "unas": 1.5,
	"durmiente_policia": 1.0, "durmiente_militar": 1.0,
	"durmiente_cientifico": 1.0, "durmiente_sujeto": 1.0, "durmiente_secretaria": 1.0, "durmiente_directivo": 1.0, "durmiente_forense": 1.0, "durmiente_elite": 2.5}
# Las salas donde solo salen unos durmientes concretos (22 y 23 dic, el dueño: en el invernadero, los científicos; en la morgue, las
# secretarias y los forenses, y luego, en su evento, los nomuertos: peligros/morgue.gd;
# en los dormitorios de ensayo, los sujetos de pruebas, y en el quirófano, los forenses, de cirujanos, y los sujetos, 25 dic)
const SOLO_DE := {"invernadero": ["durmiente_cientifico"], "morgue": ["durmiente_secretaria", "durmiente_forense"],
	"dormitorios": ["durmiente_sujeto"], "quirofano": ["durmiente_forense", "durmiente_sujeto"],
	"vertedero": [],   # (31 dic: sin durmientes, está la masa de mutágeno: horda y, en el rescate, masa_residuos.gd)
	"rrhh": ["durmiente_secretaria", "durmiente_directivo"],   # (31 dic, el dueño; en el rescate, los de la oficina, con el cristal: huida.gd)
	"servidores": ["durmiente_elite"]}   # (31 dic: la élite electrocutada; en el rescate, ninguno, la guarda la tropa: hackeo.gd)
# Presupuesto de un apartamento: "base" más "por_nivel" por cada nivel (el nivel sube con la planta y con el
# orden del apartamento dentro de ella). Son los números del juego JS, equilibrados con partidas simuladas.
const BASE := 5.0
const POR_NIVEL := 1.1
# Zombis de más en cada habitación de un apartamento, aparte del presupuesto: los más baratos, para que se sienta
# una horda. Solo los que caben
const EXTRA_POR_SALA := 2
# Los empleados de Torre Velaria ya convertidos: el público del presentador y los que llegan cuando te ve una cámara
const EMPLEADOS := ["durmiente_secretaria", "durmiente_directivo"]
# Los de uniforme de los Apartamentos (31 dic, el dueño): entran en el sorteo como el vecino y la vecina, sin límite y desde la
# planta baja; también en su garaje (garaje.gd). Y el científico (1 ene, el dueño), que sale además en la torre (GENTE_TORRE)
const UNIFORMADOS := ["durmiente_policia", "durmiente_militar", "durmiente_cientifico"]
# Y los de zarpazos de siempre de la torre: la base de la horda del pasillo (eventos.gd) y del garaje (garaje.gd)
const GENTE_TORRE := ["durmiente_cientifico", "durmiente_sujeto", "durmiente_secretaria", "durmiente_directivo"]
# Y en las tiendas del centro comercial (M84: con el presupuesto solo salían unos 9 por tienda; así, unos 27, como un
# piso): en la sala de venta, en los baños y en las demás salas (almacén, cocina, rebotica...)
const EXTRA_TIENDA := {"tienda": 14, "bano": 1, "otra": 3}
const LEJOS_PUERTA := 340.0       # ningún zombi espera a menos de esto de la puerta de entrada

static var rng := RandomNumberGenerator.new()
# Si no es 0, las plantas salen siempre iguales: cada una con esta semilla más su número (el reto del día y las pruebas)
static var semilla := 0


# ── Los nombres ──
# Los nombres de la planta, de sus sitios y de sus habitaciones (y los avisos de sus salidas) se guardan en español al
# generarla (son datos: «4ºB» se compara) y se traducen al enseñarlos, con nombre_planta, nombre_de, nombre_de_sitio y
# aviso_de. Quien los enseñe usa estas funciones, sin volver a envolverlas en Idioma.t (docs/IDIOMAS.md)

# Las plantas con número que cada idioma dice a su manera («1ª planta», "2nd floor"); de ahí para arriba, «%dª planta»
# ("Floor %d")
# [traducir]
const PISOS := ["1ª planta", "2ª planta", "3ª planta", "4ª planta"]
# [/traducir]
# Los idiomas en los que la planta de la calle ya es la 1ª: en Estados Unidos, Rusia y China no hay «planta baja». En
# ellos las plantas y las puertas suben un número: la «1ª planta» es el "2nd floor" y el «1ºD», el "2D" (29 oct 2026)
const CALLE_ES_LA_PRIMERA := ["en", "ru", "zh_CN"]


# El número con el que se enseña la planta "num" (1 = la de la calle) en el idioma que se juega: en español, la 1ª es
# la de encima de la baja
static func numero_visible(num: int) -> int:
	return num if Idioma.actual in CALLE_ES_LA_PRIMERA else num - 1
# Las puertas de los pisos tal como las nombra nombre_puerta («Bajo C», «1ºD»), para traducirlas al enseñarlas
static var _puerta := RegEx.create_from_string("^(?:Bajo ([A-Z])|(\\d+)º([A-Z]))$")   # no-tr
# Las plantas de la torre tal como las guarda nombre_torre_es («Planta 10»)
static var _planta_torre := RegEx.create_from_string("^Planta (\\d+)$")   # no-tr


# Cómo se llama la planta "num" (1 = la baja), ya traducido: para enseñarlo. Las frases lo ponen en minúscula detrás de
# su artículo («Caíste en la %s de %s»: "You fell on the %s of %s"), así que en inglés son "1st floor", "2nd floor"...
# (en inglés, ruso y chino la baja ya es la 1ª: CALLE_ES_LA_PRIMERA)
static func nombre_planta(num: int) -> String:
	if num == 1:
		return Idioma.t("Planta baja")
	if num >= 2 and num - 2 < PISOS.size():
		return Idioma.t(PISOS[num - 2])
	return Idioma.t("%dª planta") % numero_visible(num)


# Lo mismo en español, tal como se guarda en la planta al generarla ("nombre"; para enseñarlo, nombre_de)
static func nombre_planta_es(num: int) -> String:
	return "Planta baja" if num == 1 else "%dª planta" % (num - 1)   # no-tr (el dato: se traduce al enseñarlo)


# Torre Velaria (el tercer edificio) cuenta sus plantas de otra manera: tiene 15 pisos (19 dic, el dueño), la azotea es el
# 15 (AZOTEA_TORRE) y se recorre de ARRIBA ABAJO, de uno en uno: 14, 13, 12, 11 y el 10, el del laboratorio del Sujeto 1.
# Por dentro cuentan como las de los otros edificios ("num" 1 = la primera que se juega, con la sala de mantenimiento;
# PLANTAS = la del jefe final): solo cambia cómo se llaman. Ya traducido
static func nombre_torre(num: int) -> String:
	return Idioma.t("Planta %d") % numero_torre(num)


# Lo mismo en español, tal como se guarda («Planta 14»; nombre_de_sitio lo traduce)
static func nombre_torre_es(num: int) -> String:
	return "Planta %d" % numero_torre(num)   # no-tr (el dato: se traduce al enseñarlo)


# El número de la planta "num" de la torre: 14 la primera (justo debajo de la azotea), luego 13, 12, 11 y 10
static func numero_torre(num: int) -> int:
	return AZOTEA_TORRE - num


# El nombre de la planta de la partida (la que devuelve generar o azotea), ya traducido: la azotea o su número (en la
# torre, a su manera: nombre_torre)
static func nombre_de(planta: Dictionary) -> String:
	if planta.get("garaje", false):   # (el garaje del reto del día: garaje.gd)
		return Idioma.t("Garaje")
	if planta.get("edificio", "") == "torre":
		return nombre_torre(planta.num)
	return Idioma.t("Azotea") if planta.get("azotea", false) else nombre_planta(planta.num)


# Cómo se llama la puerta "letra" de la planta "num" («Bajo C», «1ºD»), en español: el nombre que se guarda en su sitio (y
# lo que se compara: la jefa vive en el 4ºB). Para enseñarlo, nombre_de_sitio, que lo traduce ("1C", "2D")
static func nombre_puerta(num: int, letra: String) -> String:
	return "Bajo " + letra if num == 1 else "%dº%s" % [num - 1, letra]


# El nombre de un sitio o de una habitación (su "nombre", en español), ya traducido: para enseñarlo (el letrero de
# arriba, los avisos). Las puertas de los pisos se traducen con su número y su letra («1ºD» → "2D", «Bajo C» → "1C"); la
# habitación de cada superviviente en las viviendas se llama como él (Supervivientes.nombre_de, sin artículo); y la
# exposición y la sala de pruebas, que son herramientas, se quedan en español
static func nombre_de_sitio(cosa: Dictionary) -> String:
	var nombre: String = cosa.get("nombre", "")
	if Supervivientes.DATOS.has(cosa.get("vecino", "")):
		return Supervivientes.nombre_de(Supervivientes.DATOS[cosa.vecino])
	if cosa.get("tipo", "") in ["expo", "armas"]:
		return nombre
	var torre := _planta_torre.search(nombre)
	if torre != null:
		return Idioma.t("Planta %d") % torre.get_string(1).to_int()
	var m := _puerta.search(nombre)
	if m == null:
		return Idioma.t(nombre)
	if m.get_string(1) != "":
		return Idioma.t("Bajo %s") % m.get_string(1)
	return Idioma.t("%dº%s") % [numero_visible(m.get_string(2).to_int() + 1), m.get_string(3)]


# Lo que se dice al empujar una salida que no se abre (su "aviso", en español en el dato), ya traducido. El de las
# escaleras dice a quién hay que vencer antes ("aviso_jefe": el jefe de la planta con su artículo, en español; se
# traduce aquí, una sola vez)
static func aviso_de(salida: Dictionary) -> String:
	var texto := Idioma.t(salida.get("aviso", ""))
	if salida.has("aviso_jefe"):
		return texto % Idioma.t(salida.aviso_jefe)
	return texto


# Las salas de la torre de una planta con "caben" puertas normales: todas o, si no caben, las que digan los dados de esta planta (de las
# siete, dos en la 14 y tres en las demás). Con su propia tirada, para no mover las demás
# "fija": la que tiene que salir (la del rescate), que ocupa una de las puertas
static func salas_de_torre(caben: int, fija := "") -> Array:
	var salas: Array = SALAS_TORRE.duplicate()
	if fija != "":
		salas.erase(fija)
		caben -= 1
	salas += sueltas.filter(func(t): return t != fija)
	var tirada := absi(hash([rng.seed, "salas"]))   # no-tr
	while salas.size() > maxi(caben, 1):
		salas.remove_at(tirada % salas.size())
		tirada /= 7
	# (Recursos Humanos y el invernadero solo tienen su plano con la puerta de arriba del pasillo, y puede no haber dos: nunca juntas)
	if "invernadero" in salas and ("rrhh" in salas or fija == "rrhh"):
		var otra: Array = SALAS_TORRE.filter(func(t): return not t in salas)
		salas[salas.find("invernadero")] = otra[tirada % otra.size()]
	# (sin ningún ordenador no habría noticias: en vez de la Zona de residuos, Recursos Humanos o el invernadero, otra)
	if not fija in TELE_EN.torre.salas and not salas.any(func(t): return t in TELE_EN.torre.salas):
		for t in ["vertedero", "rrhh", "invernadero"]:
			if t in salas:
				salas.erase(t)
				break
		var con_ordenador: Array = SALAS_TORRE.filter(func(t): return t in TELE_EN.torre.salas and t != fija)
		salas.append(con_ordenador[tirada % con_ordenador.size()])
	# (con solo el laboratorio y la Sala de especímenes, la página del dosier no tendría dónde ir: una se cambia por otra)
	if fija == "" and salas.all(func(t): return t in ["especimenes", "laboratorio"]):
		var otras: Array = SALAS_TORRE.filter(func(t): return not t in ["especimenes", "laboratorio"])
		salas[tirada % salas.size()] = otras[tirada / 7 % otras.size()]
	# (la Sala de especímenes va delante del laboratorio, como siempre, y el animalario, los dormitorios y el quirófano entre ellas donde caigan: si no, siempre
	# les tocaría una de las puertas de abajo, las que no llevan cartel)
	if fija != "":
		salas.append(fija)
	for sala in ["animalario", "dormitorios", "quirofano", "servidores", "vertedero"]:
		if sala in salas:
			salas.erase(sala)
			salas.insert(tirada % (salas.size() + 1), sala)
			tirada /= 7
	return salas


# Genera la planta número "num". Devuelve:
#   num, nombre      número (1 = baja) y nombre de la planta (en español, como todos los nombres y avisos de aquí:
#                    se enseñan con nombre_de, nombre_de_sitio y aviso_de, ver «Los nombres»)
#   sitios           [pasillo, lo de detrás de A, B, C y D]. Cada sitio: {tipo ("pasillo", "apartamento",
#                    "jefe", "mantenimiento", "viviendas", "expo" o "armas"), nombre, ancho, alto, apt (el apartamento, si lo es),
#                    dueno (el plano de las salas rectangulares), muebles (muebles.gd), surtido (qué variante
#                    de cada mueble lleva), salidas, zombis, limpio, visitado}. El pasillo lleva además su estilo
#                    (el del edificio: "pasillo" o "galeria", ver mapa.gd), sus apliques y, en el centro comercial,
#                    los escaparates de las tiendas de arriba ({x, tienda})
#   mantenimiento    el sitio de la sala de mantenimiento (-1 si no hay), viviendas, el de las viviendas de los
#                    rescatados (viviendas.gd), expo, el de la exposición, y armas, el de la sala de pruebas
#   llave            {sitio, pos} dónde está la llave del apartamento de la jefa (sitio -1 mientras la lleva alguien: con
#                    llave maestra, el guardia; con llave, un zombi al azar de los apartamentos, {"llave": true} en zombis; en
#                    los dos casos la suelta al caer)
#   guardia          solo con llave maestra: {vivo, vida (-1: entera), alerta (si ya ha rugido)} el guardia de seguridad del
#                    pasillo, que la lleva (zombi_guardia.gd)
#   edificio         el id del edificio (edificios.gd)
#   tiene_llave, jefa_muerta
#   cientifico       {sitio, pos, cogida} dónde está el científico muerto con la página del dosier (historia.gd)
#   superviviente    {sitio, sala, puerta, pos} el baño (y su puerta, de apt.puertas) donde se esconde el
#                    superviviente si en esta partida le toca esta planta (lo decide supervivientes.gd). Ese baño
#                    no lleva zombis: si no, nadie podría limpiar el piso. La recepcionista de la torre, en cambio, se
#                    esconde en el pasillo, detrás del mostrador del vestíbulo: {sitio: 0, sala: -1, puerta (solo
#                    {cerrada}: es su persiana), pos (delante del mostrador), mostrador (el pie del mostrador), tornos
#                    (el pie de cada torno)} (mostrador)
# Cada salida: {dir ("arriba", "abajo", "izquierda", "derecha"), en (posición a lo largo de su muro), tipo
# ("puerta", "ascensor", "llegada", "escaleras"), a (sitio al que lleva), vuelta (salida por la que se
# aparece allí), cerrojo ("", "llave", "jefa", "nunca" o, en el centro comercial, "maestra": las
# tiendas y la sala de mantenimiento, cerradas hasta coger la llave maestra del guardia), aviso (y, en las escaleras, aviso_jefe)}; las puertas de tienda de la pared de arriba
# llevan "neon" (el tipo de tienda): su letrero de neón encima (neon.gd). Las puertas de los pisos llevan "placa" (su
# letra, o "llave" la de la sala de mantenimiento): una placa junto a la puerta; y el ascensor, "planta" (0 = la
# baja): el número grande que se ve a su lado (puerta.gd)
# "su_jefe": el zombi jefe de esta planta (el minijefe que le toca; "" = el del edificio)
static func generar(num: int, edificio := "apartamentos", su_jefe := "") -> Dictionary:
	if semilla != 0:
		rng.seed = semilla + num
		seed(semilla + num)   # también el dado de siempre: lo usan los shuffle() de las plantas y las tiendas
	else:
		rng.randomize()
	var ed: Dictionary = Edificios.datos(edificio)
	if ed.get("azotea", false) and num == PLANTAS:
		return azotea(num, edificio, su_jefe)
	# (los departamentos de la torre son tiendas para el código: tienda.gd)
	var tiendas: bool = ed.generador in ["tienda", "departamento"]
	var mini: Dictionary = Edificios.MINIJEFES.get(su_jefe, {})
	var planta := {"num": num, "nombre": nombre_torre_es(num) if edificio == "torre" else nombre_planta_es(num), "sitios": [], "llave": {}, "tiene_llave": false,
		"jefa_muerta": false, "mantenimiento": -1, "viviendas": -1, "expo": -1, "armas": -1, "edificio": edificio,
		"jefe": su_jefe if su_jefe != "" else ed.jefe, "el_jefe": mini.get("el", ed.el_jefe)}
	var ancho := PASILLO_COLS * CASILLA
	var alto := PASILLO_FILAS * CASILLA
	# (en la torre, desde el 6 dic, el dueño, todas las plantas con el mismo pasillo de cristaleras, también la baja: se van a
	# recorrer de arriba abajo. El vestíbulo de mármol, con la recepción y los tornos, se queda en Catalogo.SALAS "vestibulo"
	# sin usar, como el mostrador de la recepcionista: la recepcionista no sale mientras tanto, supervivientes.gd elegir)
	var estilo_pasillo: String = ed.pasillo
	var pasillo := {"tipo": "pasillo", "nombre": planta.nombre, "ancho": ancho, "alto": alto, "salidas": [],
		"zombis": [], "limpio": true, "visitado": true, "dueno": Muebles.plano_rectangular(PASILLO_COLS, PASILLO_FILAS),
		"surtido": rng.randi(), "estilo": estilo_pasillo, "escaparates": []}
	if estilo_pasillo in ["pasillo", "galeria", "torre", "vestibulo"]:
		# el de los apartamentos y la galería del centro, como las viviendas ("cajas": cerrado por sus tabiques, con
		# oscuro alrededor)
		pasillo.cajas = true
		pasillo.arriba_extra = 68
	planta.sitios.append(pasillo)

	var huecos := [{"letra": "A", "dir": "arriba", "en": PUERTA_A}, {"letra": "B", "dir": "arriba", "en": ancho - PUERTA_A},
		{"letra": "C", "dir": "abajo", "en": PUERTA_A}, {"letra": "D", "dir": "abajo", "en": ancho - PUERTA_A}]
	var baja := num == 1
	var libres := huecos.filter(func(h): return not (baja and h.letra == "A"))
	# la jefa vive en el 4ºB; en las demás plantas, detrás de una puerta al azar (la del Gymbro, de las de arriba, A o B:
	# su gimnasio tiene la puerta abajo y todas sus máquinas en las otras tres paredes, muebles.gd, fijos)
	var posibles: Array = libres.filter(func(h): return h.dir == "arriba") if planta.jefe == "gymbro" else libres
	var de_jefa: Dictionary = posibles[rng.randi() % posibles.size()]
	for h in libres:
		if nombre_puerta(num, h.letra) == "4ºB" and not tiendas:
			de_jefa = h
	var tipo_de := {}
	var fija: Dictionary = tienda_fija if tiendas and tienda_fija.get("planta", -1) == num else {}
	var cerradas := []   # (en la torre) los huecos que se quedan con la puerta cerrada
	if ed.generador == "departamento":
		# (9 dic, el dueño) en Torre Velaria, mientras se rehacen sus departamentos uno a uno: la sala del jefe (Tienda.TIPOS
		# "oficina": el local destrozado de Tienda.generar), una Sala de especímenes (o, en las pruebas, departamento_forzado)
		# y, en otra puerta normal, el laboratorio (9 dic, el dueño) y el animalario (20 dic, el dueño; salas_de_torre),
		# y las demás, si quedan, cerradas con su cartel de «CERRADO» (puerta.gd)
		var salas_torre: Array = [departamento_forzado] if departamento_forzado != "" else salas_de_torre(libres.size() - 1, fija.get("tienda", ""))
		# (las de SOLO_PUERTA_ARRIBA, las primeras: se reparten por el orden de los huecos, y los de arriba van delante; y la oficina,
		# si no, abajo, para que no les quite el único hueco de arriba que haya)
		var solo_arriba: Array = salas_torre.filter(func(t): return t in SOLO_PUERTA_ARRIBA)
		if not solo_arriba.is_empty():
			salas_torre = solo_arriba + salas_torre.filter(func(t): return t not in SOLO_PUERTA_ARRIBA)
			var de_arriba := libres.filter(func(h): return h.dir == "arriba")
			if de_jefa.dir == "arriba" and de_arriba.size() <= solo_arriba.size():
				var de_abajo := libres.filter(func(h): return h.dir != "arriba")
				de_jefa = de_abajo[rng.randi() % de_abajo.size()]
		for h in libres:
			if h == de_jefa:
				tipo_de[h.letra] = "oficina"
			elif tipo_de.size() - (1 if tipo_de.values().has("oficina") else 0) < salas_torre.size():
				tipo_de[h.letra] = salas_torre[tipo_de.size() - (1 if tipo_de.values().has("oficina") else 0)]
			else:
				cerradas.append(h)
	else:
		# en el centro comercial, cada puerta una tienda distinta; la primera tienda normal, la del superviviente si le
		# toca esta planta (tienda_fija) o, si no, cualquiera (desde la M81 todas tienen su aseo de empleados)
		# (la joyería no se sortea)
		var tipos: Array = Tienda.de_edificio("centro").filter(func(t): return not Tienda.TIPOS[t].get("fuera", false))
		tipos.shuffle()
		var primera: String = fija.tienda if not fija.is_empty() else tipos[0]
		# la tienda de la tele de las noticias (TELE_EN, M92), en todas las plantas: si no es la primera, la segunda puerta normal
		var de_la_tele: String = TELE_EN.get(edificio, {}).get("tienda", "") if tiendas else ""
		# (la joyería y la tienda de la tele no caben las dos en una planta con solo dos tiendas normales, la baja: ahí, la
		# joyería. En la partida nunca le toca la baja; solo en la prueba --joyeria, que la pone ahí: prueba_comun.gd)
		if tiendas and joyeria_planta == num and libres.size() < 4:
			de_la_tele = ""
		for h in libres.filter(func(h): return h != de_jefa) + [de_jefa]:
			if tipo_de.is_empty():
				tipo_de[h.letra] = primera
			elif de_la_tele in tipos and h != de_jefa and not de_la_tele in tipo_de.values():
				tipo_de[h.letra] = de_la_tele
			elif tiendas and joyeria_planta == num and h != de_jefa and not "joyeria" in tipo_de.values():
				tipo_de[h.letra] = "joyeria"   # la joyería de la partida: la segunda puerta normal de su planta
			else:
				tipo_de[h.letra] = tipos.filter(func(t): return t not in tipo_de.values())[0]

	var del_cazador := {}
	if not tiendas and piso_cazador == num:
		var donde_puede: Array = libres.filter(func(h): return h != de_jefa)
		del_cazador = donde_puede[rng.randi() % donde_puede.size()]
	for h in huecos:
		if h in cerradas:
			# sin nada detrás: no se abre nunca, con la luz roja de su lector de tarjetas y el cartel de «CERRADO» (puerta.gd)
			pasillo.salidas.append({"dir": h.dir, "en": h.en, "tipo": "puerta", "a": -1, "vuelta": -1, "cerrojo": "nunca",
				"aviso": "Cerrado", "cerrada_sala": true})   # [traducir]
			continue
		var nombre := nombre_puerta(num, h.letra)
		var tipo_tienda: String = tipo_de[h.letra] if tiendas and h in libres else ""
		if tipo_tienda != "":
			nombre = Tienda.TIPOS[tipo_tienda].nombre
		if h not in libres:
			planta.mantenimiento = planta.sitios.size()
			planta.sitios.append(mantenimiento(pasillo.salidas.size()))
			pasillo.salidas.append({"dir": h.dir, "en": h.en, "tipo": "puerta", "a": planta.mantenimiento, "vuelta": 0,
				"cerrojo": "maestra" if ed.cerrojo in ["maestra", "tarjeta"] else "", "aviso": "", "placa": "llave"})
			continue
		var jefe: bool = h == de_jefa
		# la puerta del apartamento está en el lado que da al pasillo
		var lado := "abajo" if h.dir == "arriba" else "arriba"
		var apt := Tienda.generar(rng.randi(), tipo_tienda, jefe, lado) if tiendas else Apartamento.generar(jefe, lado, "cazador" if h == del_cazador else "")
		if jefe and not mini.has("tienda") and ed.generador == "departamento":
			# (en la torre, mientras no esté su minijefe)
			apt.salas[0].nombre = "Oficina destrozada"   # [traducir]
		if jefe and mini.has("tienda"):
			# la tienda de un minijefe se llama según quién esté (la Oficina de seguridad del antidisturbios...)
			nombre = mini.tienda
			apt.salas[0].nombre = mini.tienda
		# (planta.jefe, no su_jefe: cuando la portera sale por defecto, su_jefe llega vacío)
		if jefe and Catalogo.SALAS.has("jefe-" + planta.jefe):
			apt.tipo = planta.jefe   # sus muebles, los suyos (el Taller de costura lleno de maniquíes; el Glotón,
			# ninguno; el cocinero, sus fogones y freidoras, que rebosan aceite (M82); el Gymbro, sus máquinas de gimnasio; la portera, sus cubos de basura y su carro de limpieza; el jefe
			# de bomberos, ninguno)
		# (las tiendas son "apartamento" para la partida: un sitio normal que hay que limpiar; "tienda" dice de qué)
		# Los pisos solo llevan los muebles que el dueño ha puesto a mano, cada uno en su sitio (Muebles.de_piso); y las
		# tiendas fijas (M77), igual (Muebles.de_tienda)
		var piso := not jefe and not tiendas
		var sitio := {"tipo": "jefe" if jefe else "apartamento", "nombre": nombre, "apt": apt, "tienda": tipo_tienda,
			"ancho": apt.cols * CASILLA, "alto": apt.filas * CASILLA, "salidas": [], "zombis": [], "limpio": false,
			"visitado": false, "muebles": Muebles.de_piso(apt) if piso else Muebles.de_tienda(apt) if apt.get("fijo", false) 				else Muebles.de_apartamento(apt, rng), "surtido": rng.randi()}
		# los pisos, las tiendas y la habitación o la tienda del jefe, como las viviendas ("cajas": cada habitación,
		# cerrada por sus tabiques, con oscuro alrededor)
		sitio.cajas = true
		sitio.arriba_extra = 68
		# la pared alta de algunas tiendas (Tienda.TIPOS "sube": una casilla más de pared y puertas más altas), y la
		# cámara deja ver lo que sube de más el tabique de arriba
		if tipo_tienda != "" and not jefe:
			sitio.sube = int(Tienda.TIPOS[tipo_tienda].get("sube", 3))
			sitio.arriba_extra += (sitio.sube - 3) * CASILLA
		# 18 nov: ningún mueble (tampoco los puestos a mano) tapa una puerta ni deja suelo sin salida (Muebles.repasar).
		# Antes que los peligros, que se ponen mirando los muebles
		Muebles.repasar(sitio)
		# los peligros de la tienda (el frío de la cámara, el fuego de la cocina, el agua con corriente)
		sitio.peligros = Peligros.de_tienda(sitio) if tipo_tienda != "" and not jefe else []
		if jefe and su_jefe == "gloton":
			# la habitación del Glotón (sin muebles, ver arriba): el suelo y las paredes llenos de su porquería, que quema
			sitio.peligros = Peligros.del_gloton(sitio)
			sitio.peligros.append(Peligros.bidones(sitio, "fuego"))   # (y sus bidones de fuego, M16: peligros/bidones.gd)
		if jefe and su_jefe == "gymbro":
			# el gimnasio del Gymbro (lleno de máquinas, ver arriba): mancuernas por el suelo, que hacen caer a Johnny
			apt.salas[0].nombre = "Gimnasio"   # [traducir]
			sitio.peligros = Peligros.del_gymbro(sitio)
		if jefe and planta.jefe == "portera":
			# el cuarto de la limpieza de la portera (ver arriba): cubos por el suelo, que hacen caer a Johnny
			apt.salas[0].nombre = "Cuarto de la limpieza"   # [traducir]
			sitio.peligros = Peligros.de_la_portera(sitio)
		if jefe and planta.jefe == "bombero":
			# la habitación del jefe de bomberos (sin muebles, ver arriba): en llamas por todo el borde menos la puerta
			apt.salas[0].nombre = "Apartamento en llamas"   # [traducir]
			sitio.peligros = Peligros.del_bombero(sitio)
			sitio.peligros.append(Peligros.bidones(sitio, "acido"))   # (y sus bidones de ácido, M16: peligros/bidones.gd)
		if jefe and planta.jefe in Peligros.LUZ_JEFE.jefes:
			# y a las cuatro habitaciones de los jefes de los Apartamentos, la misma luz blanca fija (la del gimnasio)
			sitio.peligros.append(Peligros.luz_de_jefe(sitio))
		var idx: int = planta.sitios.size()
		planta.sitios.append(sitio)
		if tipo_tienda == "joyeria":
			# la cámara acorazada (joyeria.gd): su sala y la puerta que la separa de la sala de venta (cerrada hasta
			# que se abra con la rueda de combinación o con la alarma; la combinación la pone joyeria.gd al mirarla)
			var acorazada: Dictionary = apt.salas.filter(func(s): return s.uso == "acorazada")[0]
			planta.joyeria = {"sitio": idx, "sala": acorazada.id, "abierta": false, "alarma": -1.0,
				"puerta": apt.puertas.filter(func(p): return p.a == acorazada.id or p.b == acorazada.id)[0]}
			# su hueco, de acero y cerrado con llave (mapa/puerta_bano.gd: ahí mapa.gd no pone la puerta de siempre)
			planta.joyeria.puerta.merge({"cerrada": true, "acero": true})
		sitio.salidas.append({"dir": apt.entrada.lado, "en": (apt.entrada.c + 1) * CASILLA, "tipo": "puerta",
			"a": 0, "vuelta": pasillo.salidas.size(), "cerrojo": "", "aviso": ""})
		# (en el centro comercial, cerradas hasta coger la llave maestra del guardia: partida.gd)
		var puerta := {"dir": h.dir, "en": h.en, "tipo": "puerta", "a": idx, "vuelta": 0,
			"cerrojo": "maestra" if ed.cerrojo in ["maestra", "tarjeta"] else "", "aviso": ""}
		if tipo_tienda == "":
			puerta.placa = h.letra   # los pisos, como en un edificio de verdad: su letra en una placa junto a la puerta
		if tipo_tienda != "" and h.dir == "arriba" and not (jefe and not mini.is_empty()):
			# en la pared de arriba se ve la fachada de la tienda: su letrero de neón y un escaparate a cada lado de la
			# puerta (mapa.gd)
			puerta.neon = tipo_tienda
			# (los departamentos de la torre, sin escaparates: solo su rótulo)
			for lado_x in ([-1, 1] if Tienda.TIPOS[tipo_tienda].get("edificio", "centro") == "centro" else []):
				pasillo.escaparates.append({"x": h.en + lado_x * escaparate_a(tipo_tienda), "tienda": tipo_tienda})
		if jefe:
			puerta.cerrojo = "llave"   # la llave, la llave maestra o el código: se abren igual (ver partida.gd)
			puerta.aviso = {"codigo": "Cerrada: hace falta el código de tres cifras", "tarjeta": "Cerrada: hace falta la tarjeta"}.get(   # [traducir]
				ed.cerrojo, "Cerrada con llave")   # [traducir]
		pasillo.salidas.append(puerta)

	pasillo.salidas.append({"dir": "arriba", "en": ancho / 2, "tipo": "ascensor", "a": -1, "vuelta": -1,
		"cerrojo": "nunca", "aviso": "El ascensor está averiado", "planta": -1 if edificio == "torre" else num - 1})   # [traducir]
	if estilo_pasillo == "galeria":
		pasillo.salidas.back().sin_cartel = true   # (17 nov: sin el número de la planta en la pared, mientras el dueño la rehace)
	if edificio == "torre":
		# (sin cartel desde el 6 dic, el dueño: la planta ya se lee en el HUD de abajo. "planta_torre" queda para que puerta.gd
		# pinte el ascensor de acero del centro y no el del portal)
		pasillo.salidas.back().planta_torre = numero_torre(num)
		pasillo.salidas.back().sin_cartel = true
	# por donde se ha llegado: solo en la planta baja, el portal del edificio, a la izquierda. En las demás plantas no hay otra
	# puerta: se llega por las escaleras de la derecha, las mismas por las que se salió de la planta de abajo (como en un
	# edificio de verdad, que no hay que rodear); y por ellas se sigue subiendo
	if baja:
		pasillo.salidas.append({"dir": "izquierda", "en": alto / 2, "tipo": "llegada", "a": -1, "vuelta": -1,
			"cerrojo": "nunca", "aviso": "El edificio sigue infestado: aún no puedes irte"})   # [traducir]
	# (el jefe va aparte, en español: aviso_de arma la frase al enseñarla)
	pasillo.salidas.append({"dir": "derecha", "en": alto / 2, "tipo": "escaleras", "a": -1, "vuelta": -1,
		"cerrojo": "jefa", "aviso": "Bloqueadas: acaba antes con %s", "aviso_jefe": planta.el_jefe})   # [traducir]
	# los apliques de la pared de arriba, cada 230 unidades y sin tapar puertas: son las luces del pasillo
	# (algunos fallan de vez en cuando), como en src/rooms.js
	pasillo.apliques = []
	if estilo_pasillo == "pasillo":
		# en los Apartamentos, cuatro: a la mitad de cada tramo de pared de arriba (de la pared de la izquierda a la puerta A,
		# de la A al ascensor, del ascensor a la B y de la B a la pared de la derecha), como pidió el dueño el 8 nov
		var bordes: Array = [MURO]
		var de_arriba: Array = pasillo.salidas.filter(func(s): return s.dir == "arriba")
		de_arriba.sort_custom(func(p, q): return p.en < q.en)
		for s in de_arriba:
			var medio: float = 49.0 if s.tipo == "ascensor" else 36.0   # (el ascensor, con su sombra; las puertas, con su marco)
			bordes.append(s.en - medio)
			bordes.append(s.en + medio)
		bordes.append(ancho - MURO)
		for i in range(0, bordes.size(), 2):
			pasillo.apliques.append({"x": roundf((bordes[i] + bordes[i + 1]) / 2.0), "semilla": rng.randf(),
				"parpadea": rng.randf() < 0.3})
	var x := MURO + 130
	while x < ancho - MURO - 60 and estilo_pasillo != "pasillo":
		# (y, a la derecha de la puerta de la sala de mantenimiento y del ascensor de los Apartamentos, sin tapar sus
		# carteles: puerta.gd)
		if pasillo.salidas.all(func(s): return s.dir != "arriba" or (absf(s.en - x) > 90
				and not ((s.get("placa", "") == "llave" or (s.tipo == "ascensor" and estilo_pasillo == "pasillo"))
					and x > s.en and x < s.en + 260))) \
				and pasillo.escaparates.all(func(e): return absf(e.x - x) > ESCAPARATE_MEDIO + 20):
			pasillo.apliques.append({"x": x, "semilla": rng.randf(), "parpadea": rng.randf() < 0.3})
		x += 230
	if estilo_pasillo == "galeria":
		# (17 nov: la galería, sin apliques mientras el dueño la rehace. Se sortean igual y se quitan después, para no
		# cambiar lo que sale al azar en el resto de la planta)
		pasillo.apliques = []
	if estilo_pasillo == "torre":
		# (2 dic: las cristaleras de la torre, con los apliques entre ellas. Se sortean igual y se cambian después, para no
		# cambiar lo que sale al azar en el resto de la planta)
		cristaleras_torre(pasillo, ancho)
	# los muebles del pasillo, sin tapar ninguna puerta ni escaparate y dejando ir de una punta a la otra
	var delante_escaparates: Array = pasillo.escaparates.map(func(e): return Rect2(e.x - ESCAPARATE_MEDIO, MURO,
		ESCAPARATE_MEDIO * 2, 60))
	# (y el cartel de la planta: en los Apartamentos, a la derecha del ascensor; en los otros, a la izquierda)
	delante_escaparates.append(Rect2(ancho / 2.0, MURO, 200, 130) if estilo_pasillo == "pasillo"
		else Rect2(ancho / 2.0 - 130, MURO, 130, 130))
	pasillo.muebles = Muebles.de_sala(estilo_pasillo, {"cols": PASILLO_COLS, "filas": PASILLO_FILAS, "dueno": pasillo.dueno},
		pasillo.salidas, [Vector2(MURO + 40, alto / 2.0), Vector2(ancho - MURO - 40, alto / 2.0)], rng,
		delante_escaparates) if not Catalogo.SALAS[estilo_pasillo].has("colocados") else []
	if Catalogo.SALAS[estilo_pasillo].has("colocados"):
		# M77: la galería del centro comercial, con sus muebles puestos a mano, iguales en todas las plantas (sin tapar
		# puertas ni el sitio de los escaparates, salgan o no)
		var borde := MURO / CASILLA
		pasillo.muebles = Muebles.colocados(Catalogo.SALAS[estilo_pasillo].colocados.abajo, {"id": 0, "c0": borde, "f0": borde,
			"ancho": PASILLO_COLS - 2 * borde, "fondo": PASILLO_FILAS - 2 * borde})
	if estilo_pasillo == "pasillo":
		# las plantas del pasillo de los Apartamentos (un ficus mustio de GPT), puestas a mano contra la pared de arriba: a la
		# izquierda del ascensor, a la izquierda de las puertas de los pisos A y B y, en la planta baja, a la izquierda de la de la sala de
		# mantenimiento
		var medio_planta: float = Catalogo.MUEBLES.plantapasillo.len / 2.0
		for s in pasillo.salidas:
			if s.dir != "arriba":
				continue
			var junto := 0.0
			if s.tipo == "ascensor":
				junto = s.en - 49.0 - 8.0 - medio_planta   # (el ascensor mide 41 a cada lado, más su sombra)
			elif s.get("placa", "") in ["llave", "A", "B"]:
				junto = s.en - 36.0 - 8.0 - medio_planta
			if junto - medio_planta >= MURO:   # (y sin meterse en el muro de la izquierda)
				pasillo.muebles.append(Muebles.nuevo("plantapasillo", {"lado": "arriba", "base": MURO}, junto, 0))
		# M95: los cuadros de la pared de arriba, en los huecos que dejan las puertas, los apliques, las macetas y los
		# carteles (contando desde la puerta de la izquierda, la del ascensor y la de la derecha; a la derecha del todo no
		# caben, por el cartel EXIT), distintos en cada planta de los ocho que hay, empezando en cada planta por uno
		# distinto: cinco y, en la planta baja, cuatro, porque en la punta de la izquierda van la manguera de incendios y el
		# extintor, junto al portal. Y en todas, la alfombra larga del suelo (M99; mapa.gd, tools/pasillo_gpt.py)
		var arriba_x: Array = pasillo.salidas.filter(func(s): return s.dir == "arriba").map(func(s): return s.en)
		arriba_x.sort()
		var en_x: Array = [arriba_x[0] - 146, arriba_x[1] - 168, arriba_x[1] + 296,
			arriba_x[2] + 120] if arriba_x.size() == 3 else []   # (la puerta de la izquierda, el ascensor y la de la derecha)
		if not baja and not en_x.is_empty():
			en_x.push_front(MURO + 86)
		pasillo.colgados = []
		for i in en_x.size():   # (su medio, a 60 del suelo: M106, 15 nov, antes a 72, se veían altos)
			pasillo.colgados.append({"x": en_x[i], "alto": 60, "dibujo": CUADROS[((num - 1) * 5 + i) % CUADROS.size()]})
		if baja:
			pasillo.colgados.append({"x": MURO + 56, "alto": 60, "dibujo": "manguera"})
			pasillo.colgados.append({"x": MURO + 114, "alto": 44, "dibujo": "extintor"})
		# M94: y en todas las plantas, otro extintor junto a la salida de incendios, justo debajo de su cartel EXIT (su centro, a
		# 76 del fondo del pasillo: mapa.gd, CARTEL_SALIDA_A; más bajo que el de la manguera, para no tocar el cartel)
		pasillo.colgados.append({"x": ancho - MURO - 76, "alto": 34, "dibujo": "extintor"})
		pasillo.alfombra = true
	Muebles.repasar(pasillo)   # (como los de los pisos: ninguno tapa una puerta ni deja suelo sin salida)
	if baja:
		planta.armas = planta.sitios.size()
		planta.sitios.append(sala_armas(planta.mantenimiento))
		planta.expo = planta.sitios.size()
		planta.sitios.append(exposicion(planta.armas))

	# Dificultad: los apartamentos normales, en un orden al azar, llevan cada vez más zombis
	var normales := []
	for i in planta.sitios.size():
		if planta.sitios[i].tipo == "apartamento":
			normales.append(i)
	normales.shuffle()
	# El baño del superviviente, en un apartamento normal al azar (como floor.survivor de src/building.js); en el
	# centro comercial, en una tienda que tenga aseo (no todas tienen) o, si le toca esta planta a uno de los suyos,
	# en la habitación de su tienda (la cámara del restaurante...), cerrada por la puerta que da a la sala de venta
	# (en el del cazador no se esconde nadie)
	var sin_cazador: Array = normales.filter(func(i): return planta.sitios[i].apt.get("especial", "") == "")
	var con_bano: Array = sin_cazador.filter(func(i): return planta.sitios[i].apt.salas.any(func(s): return s.uso == "bano"))
	var de_superv: int = con_bano[rng.randi() % con_bano.size()] if not con_bano.is_empty() else sin_cazador[rng.randi() % sin_cazador.size()]
	var de_su_tienda: Array = normales.filter(func(i): return planta.sitios[i].tienda == fija.tienda) if not fija.is_empty() else []
	if not de_su_tienda.is_empty():
		de_superv = de_su_tienda[0]
	var escondite: String = fija.sala if not de_su_tienda.is_empty() else "bano"
	var banos: Array = planta.sitios[de_superv].apt.salas.filter(func(s):
		return s.uso == escondite and (s.puertas.size() == 1 or escondite != "bano"))
	planta.superviviente = {}
	if not banos.is_empty():
		var bano: Dictionary = banos[rng.randi() % banos.size()]
		if fija.get("cuarto", "") == "limpieza" and not de_su_tienda.is_empty():
			cuarto_limpieza(planta.sitios[de_superv], bano)
		var en := sitio_libre(planta.sitios[de_superv], bano, Vector2.INF, [], 18.0)
		var puertas: Array = bano.puertas.filter(func(p): return p.a == 0 or p.b == 0) if not de_su_tienda.is_empty() else bano.puertas
		if puertas.is_empty():
			puertas = bano.puertas   # (el aseo de Recursos Humanos, el cuarto de la limpiadora, da a otra habitación)
		planta.superviviente = {"sitio": de_superv, "sala": bano.id, "puerta": puertas[0],
			"pos": bano.centro if en == Vector2.INF else en}
	if mostrador_fijo == num and estilo_pasillo == "vestibulo":
		planta.superviviente = mostrador(pasillo)   # la recepcionista, detrás del mostrador del vestíbulo
	for orden in normales.size():
		var sitio: Dictionary = planta.sitios[normales[orden]]
		sitio.zombis = horda(sitio, orden + 1, num, planta.superviviente.sala if normales[orden] == de_superv and not planta.superviviente.is_empty() else -1)
		# (1 ene 2027, el dueño) en el piso del cazador, solo él, en el salón, mirando sus trofeos (zombis/zombi_cazador.gd)
		if sitio.apt.get("especial", "") == "cazador":
			sitio.zombis = [{"tipo": "cazador", "pos": ante_trofeos(sitio)}]
		# (la Sala de especímenes de la torre: no hay nadie esperando; de los tanques salen engendros, especimenes.gd)
		for p in sitio.get("peligros", []):
			if p.tipo == "especimenes":
				p.tipos = sitio.zombis.map(func(z): return z.tipo)
				sitio.zombis = []
			# (19 dic, el dueño) ni en el laboratorio: está su personal, personas normales, hasta que muten con la fuga
			elif p.tipo == "personal":
				sitio.zombis = []
				sitio.fuga = true   # (la cinemática está por hacer: hasta entonces, ni limpio ni cerrado; partida.gd)
			# (20 dic, el dueño) ni en el animalario: las ratas topo y su reina salen en su cinemática (peligros/terrario_reina.gd)
			elif p.tipo == "terrario":
				sitio.zombis = []
				sitio.fuga = true
		# (31 dic, el dueño) ni en la Sala de servidores: la guarda la tropa de élite, que muta en su escena (supervivientes/hackeo.gd)
		# (ni en la Zona de residuos: está la masa de mutágeno, supervivientes/masa_residuos.gd)
		if sitio.get("tienda", "") in ["servidores", "vertedero"] and rescate_planta == num and normales[orden] == de_superv:
			sitio.zombis = []
			sitio.fuga = true
		# (31 dic, el dueño) la secretaria se esconde aquí: el evento de la sala no pone a nadie en su habitación (terrario_reina.gd). Y
		# en Recursos Humanos, los de la oficina los pone huida.gd, aporreando la cristalera
		if tienda_fija.get("planta", -1) == num and rescate_planta == num and normales[orden] == de_superv and not planta.superviviente.is_empty():
			sitio.escondite = planta.superviviente.sala
			if sitio.tienda == "rrhh":
				var oficina: Dictionary = sitio.apt.salas.filter(func(s): return s.uso == "tienda")[0]
				var suelo := Rect2(oficina.c0, oficina.f0, oficina.ancho, oficina.fondo)
				sitio.zombis = sitio.zombis.filter(func(z): return not suelo.has_point(z.pos / CASILLA))
				sitio.fuga = true
		sitio.armaritos = armaritos(sitio)
		sitio.colgados_bano = colgados_bano(sitio)
	# Un evento por apartamento como mucho (superviviente, tele o científico): la tele, en uno sin el superviviente. En
	# las tiendas, la tele puede estar en la del superviviente (él, escondido al fondo; la tele, en la sala de venta o
	# en su sala, TELE_EN): la tele solo va en su tienda, y así esa planta no se queda sin ella
	var de_sos: int = planta.superviviente.sitio if rescate_planta == num and not planta.superviviente.is_empty() else -1
	# (en la torre, siempre en la suya, la mesa del informático: así quedan las otras dos salas para la página del dosier, que
	# no puede ir en todas y sin la que no hay noticia)
	var con_tele: Array = [de_sos] if de_sos >= 0 and planta.sitios[de_sos].get("tienda", "") == "servidores" \
		else normales.filter(func(i): return i != de_sos or tiendas)
	var de_tele := tele_de_la_planta(planta, con_tele, rng)
	# (y si en las demás no hay ordenador, en los de Recursos Humanos, aunque esté la secretaria por rescatar)
	if de_tele < 0 and de_sos >= 0 and planta.sitios[de_sos].get("tienda", "") == "rrhh":
		de_tele = tele_de_la_planta(planta, [de_sos], rng)

	# Con llave maestra, no hay llave en el suelo: la lleva el guardia de seguridad, que ronda el pasillo
	if ed.cerrojo == "tarjeta":
		planta.llave = {"sitio": -1, "pos": Vector2.ZERO}   # (la torre: la tarjeta la lleva Johnny, no hay llave en el suelo)
	if ed.cerrojo == "maestra":
		planta.llave = {"sitio": -1, "pos": Vector2.ZERO}
		planta.guardia = {"vivo": true, "vida": -1, "alerta": false}
	# La llave de la jefa, en una habitación (que no sea el salón ni un baño) de un apartamento normal
	# (de los que tienen alguna: la Sala de especímenes de la torre es solo la sala grande)
	var con_sala: Array = normales.filter(func(i): return planta.sitios[i].apt.salas.any(func(s): return not s.uso in ["salon", "tienda", "bano"]))
	var donde: int = con_sala[rng.randi() % con_sala.size()] if not con_sala.is_empty() else normales[rng.randi() % normales.size()]
	var salas: Array = planta.sitios[donde].apt.salas.filter(func(s): return s.uso != "salon" and s.uso != "tienda" and s.uso != "bano")
	if salas.is_empty():
		salas = planta.sitios[donde].apt.salas
	var sala: Dictionary = salas[rng.randi() % salas.size()]
	# en el centro de la habitación o, si ahí hay un mueble, en otro sitio libre de ella
	var pos: Vector2 = sala.centro
	if not lejos_de_muebles(planta.sitios[donde], pos, 26.0):
		pos = sitio_libre(planta.sitios[donde], sala, Vector2.INF, [])
		if pos == Vector2.INF:
			pos = sala.centro
	if ed.cerrojo == "llave":
		planta.llave = {"sitio": donde, "pos": pos}
		# no está en el suelo: la lleva un zombi al azar de los apartamentos normales ({"llave": true} en su dato; no se
		# le ve nada: la partida solo le pone la marca "llave") y la suelta al caer. Solo si no hubiera ningún zombi, se
		# queda en el suelo de la habitación elegida
		var candidatos: Array = []
		for i in normales:   # (el cazador no: ya suelta la suya, la de su armero)
			candidatos.append_array(planta.sitios[i].zombis.filter(func(z): return z.tipo != "cazador"))
		if not candidatos.is_empty():
			candidatos[rng.randi() % candidatos.size()].llave = true
			planta.llave = {"sitio": -1, "pos": Vector2.ZERO}
	# El científico muerto de Velaria (historia.gd), en un apartamento sin otro evento (ni el superviviente ni la tele) y,
	# si se puede, que no sea el de la llave. Si sale o no, lo decide la partida: solo si su página falta por encontrar.
	# La tele solo enseña la noticia después de coger su página (partida.gd: tele_con_pagina)
	var sin_evento: Array = normales.filter(func(i): return i != de_sos and i != de_tele)
	if sin_evento.is_empty() and de_sos >= 0 and planta.sitios[de_sos].get("tienda", "") == "rrhh":
		sin_evento = [de_sos]   # (el piso 14 solo tiene dos salas: la página, en Recursos Humanos, y las noticias, en la otra)
	if sin_evento.is_empty():
		# (no cabe: el dosier va antes que la noticia, así que esta planta se queda sin tele)
		quitar_tele(planta, de_tele)
		de_tele = -1
		sin_evento = normales.filter(func(i): return i != de_sos)
	if sin_evento.is_empty():
		sin_evento = normales
	var otros: Array = sin_evento.filter(func(i): return i != donde or ed.cerrojo == "tarjeta")   # (en la torre no hay llave en el suelo)
	if otros.is_empty():
		otros = sin_evento
	# (ni en la Sala de especímenes de la torre, que ya tiene su científico, vivo: peligros/especimenes.gd; ni en el
	# laboratorio, con su personal: 19 dic, el dueño. En la torre, solo en el animalario, el invernadero y la morgue, y fuera de su sala grande: ahí están la reina,
	# terrario_reina.gd, la planta madre y los nomuertos)
	# (ni en el piso del cazador: su página para el juego y, a oscuras, se pisaba sin querer en mitad del combate)
	otros = otros.filter(func(i): return not planta.sitios[i].get("tienda", "") in ["especimenes", "laboratorio"] and i in sin_cazador)
	# (si no queda ninguna, en la del rescate, fuera de donde está escondido, como la Zona de residuos con la limpiadora: 31 dic; sin la página no hay noticia)
	if otros.is_empty() and de_sos >= 0 and not planta.sitios[de_sos].get("tienda", "") in ["especimenes", "laboratorio"]:
		otros = [de_sos]
	# (o en la misma de las noticias, si las demás son esas dos: 31 dic; antes, la planta se quedaba sin página)
	if otros.is_empty():
		otros = sin_cazador.filter(func(i): return not planta.sitios[i].get("tienda", "") in ["especimenes", "laboratorio"])
	if not otros.is_empty():
		var de_cientifico: int = otros[rng.randi() % otros.size()]
		var cuartos: Array = planta.sitios[de_cientifico].apt.salas.filter(func(s):
			# (ni en la cámara acorazada de la joyería, que está cerrada)
			return ((planta.superviviente.is_empty() or de_cientifico != planta.superviviente.sitio
				or s.id != planta.superviviente.sala) and s.uso != "acorazada"
				and not (s.uso == "tienda" and planta.sitios[de_cientifico].get("tienda", "") in ["animalario", "invernadero", "morgue", "vertedero", "rrhh"])))
		var cuarto: Dictionary = cuartos[rng.randi() % cuartos.size()]
		# en medio de la habitación (17 nov, lo pidió el dueño) o, si allí hay un mueble, en lo más cerca libre
		var en := sitio_centrado(planta.sitios[de_cientifico], cuarto, 40.0)
		planta.cientifico = {"sitio": de_cientifico, "pos": cuarto.centro if en == Vector2.INF else en, "cogida": false}
	# Con el código (la torre), sus tres cifras en tres ordenadores encendidos de los departamentos normales
	if ed.cerrojo == "codigo":
		planta.llave = {"sitio": -1, "pos": Vector2.ZERO}   # (no hay llave en el suelo)
		planta.codigo = codigo(planta, normales)
	# Las viviendas de los rescatados, detrás de la puerta de la derecha de la sala de mantenimiento (la segunda de sus
	# salidas)
	if baja:
		planta.viviendas = planta.sitios.size()
		planta.sitios.append(Viviendas.generar(rng.randi(), planta.mantenimiento, 1))
		planta.sitios[planta.mantenimiento].salidas[1].a = planta.viviendas
	return planta


# Las cristaleras del pasillo de Torre Velaria (2 y 6 dic, el dueño, de su foto de un pasillo de laboratorio farmacéutico):
# ventanas de arriba abajo de la pared con la sala de detrás a oscuras (de GPT, tools/muebles_gpt.py cristalera_a/b/c), en la pared
# de arriba, en cada tramo libre entre la pared de la izquierda, las puertas, el ascensor y la pared de la derecha:
# tantas como quepan, separadas por un trozo de pared blanca; si en un tramo solo cabe una, pegada a su derecha. Van en "escaparates" (mapa.gd, poner_escaparates, que les
# pone a veces sangre en el cristal), apoyadas en el suelo ("pie"). Casi todas enteras; alguna agrietada o con el pilotito verde
const CRISTALERA := 128.0       # su ancho, en unidades (64 píxeles; de alto, 48: toda la pared)
const CRISTALERA_HUECO := 40.0  # la pared blanca entre dos cristaleras
static func cristaleras_torre(pasillo: Dictionary, ancho: float) -> void:
	var estorbos: Array = [[0.0, MURO]]   # la pared de la izquierda
	for s in pasillo.salidas:
		if s.dir == "arriba":
			# (las puertas, con el lector de tarjetas a su derecha: puerta.gd)
			estorbos.append([s.en - 50, s.en + 50] if s.tipo == "ascensor" else [s.en - 40, s.en + 60])
	estorbos.append([ancho - MURO, ancho])
	estorbos.sort_custom(func(p, q): return p[0] < q[0])
	var cual := 0
	for i in range(estorbos.size() - 1):
		var a: float = estorbos[i][1] + 12.0
		var b: float = estorbos[i + 1][0] - 12.0
		var largo := b - a
		if largo < 40.0:
			continue
		var n := int((largo + CRISTALERA_HUECO) / (CRISTALERA + CRISTALERA_HUECO))
		if n == 0:
			continue
		var ocupa := n * CRISTALERA + (n - 1) * CRISTALERA_HUECO
		var x0 := a + (largo - ocupa) / 2.0
		if n == 1 and (largo - ocupa) / 2.0 >= 50.0:
			x0 = b - ocupa   # (pegada a la derecha del tramo)
		for k in n:
			var medio := x0 + CRISTALERA / 2.0 + k * (CRISTALERA + CRISTALERA_HUECO)
			var dado := posmod(int(pasillo.get("surtido", 0)) + cual * 7, 5)
			pasillo.escaparates.append({"x": roundf(medio), "tienda": ["cristalera-a", "cristalera-a", "cristalera-a",
				"cristalera-b", "cristalera-c"][dado], "pie": 1.0})   # no-tr (nombres de archivo)
			cual += 1
	# (sin apliques desde el 6 dic, el dueño: la luz la dan las dos líneas de neón de la pared, mapa.gd poner_neon_torre; los
	# huecos de pared blanca entre las cristaleras se quedan)
	pasillo.apliques = []


# El código de la sala del jefe en Torre Velaria (cerrojo "codigo"): tres cifras al azar, cada una en un ordenador
# encendido (terminal.gd) de un departamento normal, en una habitación que no sea un aseo ni la del superviviente. Si
# la planta tiene menos de tres departamentos normales (la baja, con la sala de mantenimiento, tiene dos), alguno lleva
# dos, en habitaciones distintas. Devuelve {cifras, terminales: [{sitio, sala, pos, leido}]}
static func codigo(planta: Dictionary, normales: Array) -> Dictionary:
	var cifras := ""
	for i in 3:
		cifras += str(rng.randi() % 10)
	var terminales := []
	var usadas := {}   # sitio -> salas ya con ordenador
	for i in 3:
		var idx: int = normales[i % normales.size()]
		var sitio: Dictionary = planta.sitios[idx]
		var ya: Array = usadas.get(idx, [])
		var sup: Dictionary = planta.superviviente
		var salas: Array = sitio.apt.salas.filter(func(s):
			return s.uso != "bano" and not s.id in ya and (sup.is_empty() or sup.sitio != idx or sup.sala != s.id))
		if salas.is_empty():
			continue
		var sala: Dictionary = salas[rng.randi() % salas.size()]
		usadas[idx] = usadas.get(idx, []) + [sala.id]
		# lejos de la pared de arriba (su dibujo sube 76 unidades y ahí están los muebles altos, que lo taparían)
		var en := Vector2.INF
		for _intento in 20:
			en = sitio_libre(sitio, sala, Vector2.INF, sitio.zombis, 60.0)
			if en != Vector2.INF and en.y > (sala.f0 + 5) * CASILLA:
				break
		terminales.append({"sitio": idx, "sala": sala.id, "pos": sala.centro if en == Vector2.INF else en, "leido": false,
			"cifra": cifras[i]})
	return {"cifras": cifras, "terminales": terminales}


# La azotea (la última planta del centro comercial y de los Apartamentos, como en el juego JS): un solo sitio grande
# y abierto, sin pasillo ni tiendas, con el jefe final. Toda ella, la imagen de GPT (mapa.gd, "azotea"): el helipuerto
# a ras de suelo, con la barandilla alrededor y sus aparatos (AZOTEA_APARATOS). Se llega por la derecha,
# por la escalera, al final de la pasarela, que se cierra detrás para siempre;
# no tiene más puerta: al caer el jefe llega el helicóptero de Velaria y suelta una escalera de cuerda sobre el
# helipuerto (helicoptero.gd); al llegar Johnny a ella se acaba el edificio (partida.gd, subir_al_helicoptero). Es un
# sitio "jefe": el jefe aparece al llegar, en el aro amarillo, y espera ahí a Johnny.
static func azotea(num: int, edificio: String, su_jefe: String) -> Dictionary:
	if edificio == "torre":
		return laboratorio(num, edificio, su_jefe)
	var ed: Dictionary = Edificios.datos(edificio)
	var jefe: String = su_jefe if su_jefe != "" else ed.jefe
	var planta := {"num": num, "nombre": "Azotea", "azotea": true, "sitios": [], "llave": {"sitio": -1, "pos": Vector2.ZERO},   # [traducir]
		"tiene_llave": false, "jefa_muerta": false, "mantenimiento": -1, "viviendas": -1, "expo": -1, "armas": -1, "edificio": edificio, "jefe": jefe,
		"el_jefe": ed.el_final if jefe == ed.get("final", "") else ed.el_jefe, "superviviente": {}, "cientifico": {}}
	var ancho := AZOTEA_COLS * CASILLA
	var alto := AZOTEA_FILAS * CASILLA
	# los muros, por donde va la barandilla de la imagen (arriba y abajo, más gruesos que los 2 de siempre)
	var dueno := Muebles.plano_rectangular(AZOTEA_COLS, AZOTEA_FILAS)
	for f in range(AZOTEA_MURO_ARRIBA) + range(AZOTEA_FILAS - AZOTEA_MURO_ABAJO, AZOTEA_FILAS):
		for c in AZOTEA_COLS:
			dueno[f * AZOTEA_COLS + c] = -1
	var sitio := {"tipo": "jefe", "azotea": true, "nombre": "Azotea", "ancho": ancho, "alto": alto, "estilo": "azotea",   # [traducir]
		"dueno": dueno, "zombis": [], "limpio": false, "visitado": true,
		"surtido": rng.randi(), "manchas": [], "helipuerto": AZOTEA_ARO, "muebles": []}
	for a in AZOTEA_APARATOS:
		sitio.muebles.append(Muebles.nuevo(a[0], {"lado": "arriba", "base": float(a[2])}, float(a[1]), 0))
	sitio.salidas = [   # (la única: de aquí se sale en el helicóptero, que suelta su escalera al caer el jefe)
		{"dir": "derecha", "en": AZOTEA_ENTRADA, "tipo": "llegada", "a": -1, "vuelta": -1, "cerrojo": "nunca",
			"incendios": true,   # (la roja de la salida de incendios, como la del pasillo: se sube por esas escaleras)
			"aviso": "Ya no hay vuelta atrás"},   # [traducir]
	]
	# manchas de sangre sueltas (las de manchas-suelo.png), sin tapar el aro ni la H
	for i in rng.randi_range(5, 8):
		var pos := Vector2(rng.randf_range(MURO + 40, ancho - MURO - 60),
			rng.randf_range(AZOTEA_MURO_ARRIBA * CASILLA + 30, alto - AZOTEA_MURO_ABAJO * CASILLA - 30))
		if pos.distance_to(AZOTEA_ARO) > AZOTEA_ARO_LIBRE and lejos_de_muebles(sitio, pos, 20.0):
			sitio.manchas.append({"pos": pos, "dibujo": rng.randi() % 10, "giro": rng.randi() % 4, "espejo": rng.randf() < 0.5})
	planta.sitios.append(sitio)
	return planta


# El garaje subterráneo del reto del día (M125, garaje.gd): un solo sitio grande, como la azotea, con el baúl en el
# centro (mapa.gd) y las columnas y los coches por medio. Todo él, la imagen de GPT (garaje-gpt.png, de
# tools/garaje_gpt.py; mapa.gd, al_aire): el suelo de resina con sus plazas, el carril con las flechas, la pared de
# arriba con sus tuberías y la rampa cerrada de la derecha. La imagen mide justo lo que el garaje (1536 × 1024 unidades):
# un punto de la imagen es el mismo punto del juego. No se sale por ningún sitio: la rampa está cerrada con su barrera.
# Va "limpio" para la partida desde el principio (las oleadas las lleva garaje.gd, no el cerrojo de la puerta)
const GARAJE_COLS := 48
const GARAJE_FILAS := 32
const GARAJE_MURO_ARRIBA := 6          # la pared de arriba, hasta la banda amarilla y negra (los muros de los lados y de
                                       # abajo, los de siempre: 2 casillas)
const GARAJE_RAMPA := Rect2i(43, 10, 5, 12)   # las casillas de la rampa cerrada de la derecha (columna, fila, ancho, alto)
const GARAJE_ENTRADA := 500.0          # la "y" de la puerta de llegada (la rampa), en la pared de la derecha
# Las columnas, al final de las líneas de las plazas, a los dos lados del carril: [x del centro, y de arriba de lo que ocupa]
const GARAJE_COLUMNAS := [[383, 362], [845, 362], [1313, 362], [375, 690], [850, 690], [1323, 690]]
# Los coches, en algunas plazas y todos de frente (los de arriba, aparcados marcha atrás; los de abajo, de morro):
# [tipo, x del centro, y de arriba de lo que ocupa]. El centro (el baúl) se queda libre. Los de abajo, pegados al muro
# de abajo (acaban en la y 960): con 8 px de rendija detrás, un durmiente se metía en ella, no había forma de llegar a
# él y la oleada no se acababa nunca (16 nov, el bot del garaje)
const GARAJE_COCHES := [["carsilver", 148, 248], ["carred", 459, 256], ["carblue", 922, 248], ["carsilver", 1233, 248],
	["carblue", 296, 844], ["carsilver", 612, 844], ["carred", 1087, 852], ["carblue", 1401, 844]]


static func garaje(edificio: String) -> Dictionary:
	var ed: Dictionary = Edificios.datos(edificio)
	var planta := {"num": 1, "nombre": "Garaje", "garaje": true, "sitios": [], "llave": {"sitio": -1, "pos": Vector2.ZERO},   # [traducir]
		"tiene_llave": false, "jefa_muerta": false, "mantenimiento": -1, "viviendas": -1, "expo": -1, "armas": -1, "edificio": edificio,
		"jefe": ed.jefe, "el_jefe": ed.el_jefe, "superviviente": {}, "cientifico": {}}
	var ancho := GARAJE_COLS * CASILLA
	var alto := GARAJE_FILAS * CASILLA
	var dueno := Muebles.plano_rectangular(GARAJE_COLS, GARAJE_FILAS)
	for f in GARAJE_MURO_ARRIBA:
		for c in GARAJE_COLS:
			dueno[f * GARAJE_COLS + c] = -1
	for f in range(GARAJE_RAMPA.position.y, GARAJE_RAMPA.end.y):
		for c in range(GARAJE_RAMPA.position.x, GARAJE_RAMPA.end.x):
			dueno[f * GARAJE_COLS + c] = -1
	var sitio := {"tipo": "garaje", "nombre": "Garaje", "ancho": ancho, "alto": alto, "estilo": "garaje",   # [traducir]
		"dueno": dueno, "zombis": [], "limpio": true, "visitado": true,
		"surtido": rng.randi(), "manchas": [], "muebles": []}
	for c in GARAJE_COLUMNAS:
		sitio.muebles.append(Muebles.nuevo("garagecolumn", {"lado": "arriba", "base": float(c[1])}, float(c[0]), 0))
	for c in GARAJE_COCHES:
		sitio.muebles.append(Muebles.nuevo(c[0], {"lado": "arriba", "base": float(c[2])}, float(c[1]), 0))
	sitio.salidas = [   # (la rampa por la que se ha bajado, cerrada: de aquí no se sale andando)
		{"dir": "derecha", "en": GARAJE_ENTRADA, "tipo": "llegada", "a": -1, "vuelta": -1, "cerrojo": "nunca", "sin_dibujo": true,
			"aviso": "Ya no hay vuelta atrás"},   # [traducir]
	]
	planta.sitios.append(sitio)
	return planta


# El laboratorio de la planta 10 de Torre Velaria (parte 6 del plan: el Sujeto 1), en lugar de la azotea. Como ella, un
# solo sitio grande, con el jefe final, al que se llega por la derecha por la escalera, que se cierra detrás; pero
# cerrado, con sus paredes blancas (mapa.gd, "laboratorio"), y sin helipuerto: el helipuerto está arriba y se sube por
# la puerta de la pared de arriba, que se abre al caer el jefe (laboratorio.gd). En la pared de arriba, en medio, la
# cabina blindada de la presidenta (la dibuja laboratorio.gd) y, a cada lado, tres cápsulas de cristal con un sujeto
# dentro; por la sala, mesas de laboratorio sueltas para cubrirse; en el suelo, las rejillas del gas. Sigue siendo
# "azotea" para la partida (el último combate del edificio y su final)
const LAB_CAPSULAS := [150, 230, 310, 1098, 1178, 1258]   # x del centro de cada cápsula, contra la pared de arriba
const LAB_PUERTA := 430.0       # x del centro de la puerta del helipuerto, en la pared de arriba
const LAB_CABINA := Rect2(524, -150, 360, 144)  # la cabina: x de su izquierda, y de arriba desde el pie de la pared, ancho y alto
const LAB_MESAS := [[300, 380], [1108, 380], [470, 620], [938, 620], [250, 770], [1158, 770]]   # [x, y de arriba]
const LAB_REJILLAS := [Vector2(420, 500), Vector2(988, 500), Vector2(704, 330), Vector2(704, 820)]


static func laboratorio(num: int, edificio: String, su_jefe: String) -> Dictionary:
	var ed: Dictionary = Edificios.datos(edificio)
	var jefe: String = su_jefe if su_jefe != "" else ed.jefe
	var planta := {"num": num, "nombre": nombre_torre_es(num), "azotea": true, "sitios": [], "llave": {"sitio": -1, "pos": Vector2.ZERO},
		"tiene_llave": false, "jefa_muerta": false, "mantenimiento": -1, "viviendas": -1, "expo": -1, "armas": -1, "edificio": edificio, "jefe": jefe,
		"el_jefe": ed.el_final if jefe == ed.get("final", "") else ed.el_jefe, "superviviente": {}, "cientifico": {}}
	var ancho := AZOTEA_COLS * CASILLA
	var alto := AZOTEA_FILAS * CASILLA
	var sitio := {"tipo": "jefe", "azotea": true, "nombre": "Laboratorio", "ancho": ancho, "alto": alto, "estilo": "laboratorio",   # [traducir]
		"dueno": Muebles.plano_rectangular(AZOTEA_COLS, AZOTEA_FILAS), "zombis": [], "limpio": false, "visitado": true,
		"surtido": rng.randi(), "manchas": []}
	sitio.salidas = [
		{"dir": "derecha", "en": alto / 2, "tipo": "llegada", "a": -1, "vuelta": -1, "cerrojo": "nunca",
			"aviso": "Ya no hay vuelta atrás"},   # [traducir]
	]
	var muebles := []
	var capsulas := []
	for x in LAB_CAPSULAS:
		capsulas.append(muebles.size())
		muebles.append(Muebles.nuevo("capsule", {"lado": "arriba", "base": float(MURO)}, float(x), 0))
	for m in LAB_MESAS:
		muebles.append(Muebles.nuevo("labbench", {"lado": "arriba", "base": float(m[1])}, float(m[0]), 0))
	sitio.muebles = muebles
	sitio.laboratorio = {"capsulas": capsulas, "puerta": LAB_PUERTA, "cabina": LAB_CABINA, "rejillas": LAB_REJILLAS}
	for i in rng.randi_range(4, 6):
		var pos := Vector2(rng.randf_range(MURO + 60, ancho - MURO - 60), rng.randf_range(MURO + 160, alto - MURO - 60))
		if lejos_de_muebles(sitio, pos, 20.0):
			sitio.manchas.append({"pos": pos, "dibujo": rng.randi() % 10, "giro": rng.randi() % 4, "espejo": rng.randf() < 0.5})
	planta.sitios.append(sitio)
	return planta


# El ring del helipuerto (lo de dentro de las líneas blancas), en unidades; vacío donde no hay helipuerto
static func plataforma(sitio: Dictionary) -> Rect2:
	return PLATAFORMA if sitio.has("helipuerto") else Rect2()


# La sala de mantenimiento, donde empieza la partida: tres estancias una al lado de otra (SALA_ESTANCIAS), hecha como
# un apartamento ("apt": su plano por casillas, sus habitaciones y sus puertas, como las viviendas), así cada estancia
# lleva su suelo y su pared (mapa.gd) y arriba sale en cuál se está. Ninguna tiene niebla: ya están todas vistas.
#   - el vestuario, a la izquierda: el plato de ducha en la esquina, la taquilla de las skins en medio de lo que queda
#     de la pared de arriba (parte 11; la pone mapa.gd), el lavabo con su espejo y el váter de lado en la pared de la
#     izquierda y el banco largo suelto, abajo a la derecha, sin tapar la puerta
#   - el despacho, en medio: la puerta del pasillo abajo y la mesa del ordenador en medio de la pared de arriba (fases 6
#     y 7), con el corcho colgado a su izquierda (mapa.gd) y la papelera a su derecha
#   - el taller, a la derecha: el banco de trabajo, la estantería con botes y el baúl (el banco y el baúl, mapa.gd) en la
#     pared de arriba, el carrito del conserje en la de la derecha y, en esa misma pared, la puerta de las viviendas de
#     los supervivientes rescatados (viviendas.gd; adónde lleva lo pone generar)
# Entre estancia y estancia, una puerta de madera, como las de dentro de los pisos (la pone mapa.gd). Sin sangre: es el sitio seguro.
# "vuelta" es su puerta en el pasillo.
static func mantenimiento(vuelta: int) -> Dictionary:
	var ancho := SALA_COLS * CASILLA
	var alto := SALA_FILAS * CASILLA
	var dueno := PackedInt32Array()
	dueno.resize(SALA_COLS * SALA_FILAS)
	dueno.fill(-1)
	var salas := []
	var puertas := []
	for k in SALA_ESTANCIAS.size():
		var e: Dictionary = SALA_ESTANCIAS[k]
		var sala := {"id": [1, 0, 2][k], "uso": e.uso, "nombre": e.nombre, "c0": 2 + k * (SALA_ESTANCIA + 1), "f0": 2,
			"ancho": SALA_ESTANCIA, "fondo": SALA_ESTANCIA, "puertas": [], "casillas": SALA_ESTANCIA * SALA_ESTANCIA}
		sala.centro = Vector2(sala.c0 + SALA_ESTANCIA / 2.0, sala.f0 + SALA_ESTANCIA / 2.0) * CASILLA
		for f in range(sala.f0, sala.f0 + SALA_ESTANCIA):
			for c in range(sala.c0, sala.c0 + SALA_ESTANCIA):
				dueno[f * SALA_COLS + c] = sala.id
		salas.append(sala)
	salas.sort_custom(func(a, b): return a.id < b.id)
	# las dos puertas de dentro, en los tabiques del despacho: al vestuario y al taller
	for otra in [1, 2]:
		var c: int = salas[0].c0 - 1 if otra == 1 else salas[0].c0 + SALA_ESTANCIA
		var p := {"a": otra, "b": 0, "c": c, "f": SALA_PUERTA, "ancho": 1, "fondo": 2}
		for f in [SALA_PUERTA, SALA_PUERTA + 1]:
			dueno[f * SALA_COLS + c] = -2
		puertas.append(p)
		salas[0].puertas.append(p)
		salas[otra].puertas.append(p)
	var apt := {"cols": SALA_COLS, "filas": SALA_FILAS, "dueno": dueno, "salas": salas, "puertas": puertas, "jefe": false,
		"tipo": "mantenimiento"}
	# ("cajas": cada estancia, cerrada por sus tabiques, con oscuro alrededor, como las viviendas: mapa.poner_tabiques)
	var sitio := {"tipo": "mantenimiento", "nombre": "Mantenimiento", "apt": apt, "ancho": ancho, "alto": alto,   # [traducir]
		"zombis": [], "limpio": true, "visitado": false, "surtido": rng.randi(),
		"vistas": {0: true, 1: true, 2: true}, "cajas": true, "arriba_extra": 68}
	sitio.salidas = [{"dir": "abajo", "en": ancho / 2, "tipo": "puerta", "a": 0, "vuelta": vuelta, "cerrojo": "",
		"aviso": ""}, {"dir": "derecha", "en": alto / 2, "tipo": "puerta", "a": -1, "vuelta": 0, "cerrojo": "", "aviso": ""}]
	# Los muebles (los que se usan, el banco, el baúl, el ordenador y la taquilla, los pone mapa.gd)
	var arriba := {"lado": "arriba", "base": MURO}
	var izquierda := {"lado": "izquierda", "base": MURO}
	sitio.muebles = [
		Muebles.nuevo("showertray", arriba, MURO + Catalogo.MUEBLES.showertray.len / 2.0, 1),
		Muebles.nuevo("staffsink", izquierda, 240, 1),   # (el espejo sube mucho: más arriba se montaría en la ducha)
		Muebles.nuevo("stafftoilet", izquierda, 332, 1),
		Muebles.nuevo("lockerbench", {"lado": "arriba", "base": 302}, 270, 1),
		Muebles.nuevo("wastebasket", {"lado": "arriba", "base": MURO + 16}, 650, 0),   # (un poco separada de la pared, como la mesa)
		Muebles.nuevo("canshelf", arriba, 931, 2),   # (en medio del banco y el baúl: mapa.BANCO_X y BAUL_X)
		# las tuberías, debajo de las puertas de los lados del taller (del suelo hasta la puerta: cada dibujo sube 128)
		Muebles.nuevo("boilerpipes", {"lado": "izquierda", "base": (2 + SALA_ESTANCIA * 2 + 2) * CASILLA}, alto - MURO - 50, 2),
		Muebles.nuevo("firepipes", {"lado": "derecha", "base": ancho - MURO}, alto - MURO - 50, 2),
	]
	return sitio


# La sala de exposición (el botón del panel de la sala de pruebas): todos los muebles y todos los zombis, para ver
# cómo quedan. Lo que se expone lo pone mapa.gd. Su puerta lleva a la sala de pruebas ("pruebas").
static func exposicion(pruebas: int) -> Dictionary:
	var ancho := EXPO_COLS * CASILLA
	var alto := EXPO_FILAS * CASILLA
	return {"tipo": "expo", "nombre": "Exposición", "ancho": ancho, "alto": alto, "muebles": [],   # no-tr (herramienta interna)
		"dueno": Muebles.plano_rectangular(EXPO_COLS, EXPO_FILAS), "zombis": [], "limpio": true, "visitado": true,
		"surtido": 0, "salidas": [{"dir": "abajo", "en": ancho / 2, "tipo": "puerta", "a": pruebas, "vuelta": 0,
		"cerrojo": "", "aviso": ""}]}


# La sala de pruebas (panel del F10): una habitación vacía y con luz, con el baúl
# de pruebas. Lo que tiene dentro lo pone sala_armas.gd. Su puerta no lleva a ningún sitio (partida.gd, cruzar: se sale con el panel del F10;
# "mant" solo sirve de relleno: en las plantas de arriba es -1).
static func sala_armas(mant: int) -> Dictionary:
	var lado := ARMAS_CASILLAS * CASILLA
	return {"tipo": "armas", "nombre": "Sala de pruebas", "ancho": lado, "alto": lado, "muebles": [],   # no-tr (herramienta interna)
		"dueno": Muebles.plano_rectangular(ARMAS_CASILLAS, ARMAS_CASILLAS), "zombis": [], "limpio": true,
		"visitado": true, "surtido": 0, "salidas": [{"dir": "abajo", "en": lado / 2, "tipo": "puerta", "a": mant,
		"vuelta": 0, "cerrojo": "", "aviso": ""}]}


# Los zombis de un apartamento: ya están dentro, dormidos y repartidos por las habitaciones según su
# tamaño. Devuelve [{tipo, pos}]. "orden" es el puesto del apartamento dentro de la planta (1, 2, 3).
# "sin" es la habitación que se queda sin zombis (el baño del superviviente), o -1
# En qué planta sale esta vez el piso del cazador, o 0 si en ninguna ("conocido": si ya se ha entrado alguna vez)
static func sortear_cazador(conocido: bool) -> int:
	return 0 if conocido and randf() >= SALE_CAZADOR else PLANTAS_CAZADOR.pick_random()


# Dónde espera el cazador: delante del oso de su salón
static func ante_trofeos(sitio: Dictionary) -> Vector2:
	for m in sitio.muebles:
		if m.tipo == "cazaoso":
			return Vector2(m.x, m.y + m.h / 2.0 + 44.0)
	return sitio.apt.salas.filter(func(s): return s.uso == "salon")[0].centro


static func horda(sitio: Dictionary, orden: int, num: int, sin := -1) -> Array:
	var apt: Dictionary = sitio.apt
	var nivel := orden + (num - 1)
	# Los tipos más peligrosos van apareciendo según se avanza
	var tipos := ["lento", "normal"]
	if sitio.get("tienda", "") == "":   # en los apartamentos, además, la vecina (como el vecino; de GPT, 8 nov)
		tipos.append("vecina")
		tipos += UNIFORMADOS
	if nivel >= 2:
		tipos += ["rapido", "venenoso"]
	if nivel >= 3:
		tipos.append("explosivo")
		tipos.append("unas")   # el de las uñas (23 nov): en todos los edificios
	if nivel >= 4:
		tipos.append("tentaculos")
	# en las tiendas del centro comercial, además, los suyos: la dependienta desde la planta baja (una por tienda
	# como mucho) y el vigilante desde la 1ª planta
	if sitio.get("tienda", "") != "" and Tienda.TIPOS[sitio.tienda].get("edificio", "centro") == "centro":
		tipos.append("dependienta")
		if num >= 2:
			tipos.append("vigilante")
		if sitio.tienda == "joyeria":   # la joyería tiene más seguridad: más vigilantes
			tipos += ["vigilante", "vigilante"]
	if sitio.get("tienda", "") == "vertedero":   # la masa de mutágeno, una, en medio de la nave
		var nave: Dictionary = apt.salas.filter(func(s): return s.uso == "tienda")[0]
		var medio := sitio_centrado(sitio, nave, 60.0)
		return [{"tipo": "masa", "pos": nave.centro if medio == Vector2.INF else medio}]
	if SOLO_DE.has(sitio.get("tienda", "")):
		tipos = SOLO_DE[sitio.tienda].duplicate()
		if tipos.is_empty():
			return []
	var area := 0
	for s in apt.salas:
		area += s.casillas
	# en los pisos grandes hay más, pero no en proporción: si no, los de 3 dormitorios serían eternos
	var presupuesto := (BASE + nivel * POR_NIVEL) * clampf(area / 700.0, 0.8, 1.4)
	var peso := func(s: Dictionary) -> float:
		return s.casillas * (0.5 if s.uso == "bano" else 1.0)   # en los baños, pocos
	var total := 0.0
	# (ni su aseo; ni la cámara acorazada de la joyería: con la puerta blindada cerrada no podrían salir)
	# (sin == -1 es "ninguna": por eso lo que no tiene "dueno_bano" se compara con -2, y no con -1, que lo dejaría fuera)
	var salas: Array = apt.salas.filter(func(s): return s.id != sin and s.get("dueno_bano", -2) != sin and s.uso != "acorazada")
	for s in salas:
		total += peso.call(s)
	var salida: Dictionary = sitio.salidas[0]
	var puerta := Vector2(salida.en, MURO + 52 if salida.dir == "arriba" else sitio.alto - MURO - 52)

	var zombis := []
	for s in salas:
		# lo que le toca a esta habitación; el pico que sobra se echa a suertes
		var parte: float = presupuesto * peso.call(s) / total
		var queda := floorf(parte * 2.0) / 2.0 + (0.5 if rng.randf() < fmod(parte * 2.0, 1.0) else 0.0)
		var sale := salida_de(sitio, s)   # (por dónde se sale de la habitación: una vez para todos sus zombis)
		while queda > 0.0 and sitio.get("tienda", "") != "servidores":
			var caben := tipos.filter(func(t): return COSTE[t] <= queda)
			if caben.is_empty():
				break
			var pos := sitio_libre(sitio, s, puerta, zombis, 26.0, sale)
			if pos == Vector2.INF:
				break
			var tipo: String = caben[rng.randi() % caben.size()]
			zombis.append({"tipo": tipo, "pos": pos})
			queda -= COSTE[tipo]
			if tipo == "dependienta":
				tipos.erase("dependienta")
		# y los de más de cada habitación (de los que cuestan hasta 1: lentos, normales y rápidos), lejos de la puerta,
		# de los muebles y de los otros: los que no caben, se quedan sin salir. En las tiendas, más (EXTRA_TIENDA)
		var extra := EXTRA_POR_SALA
		if sitio.get("tienda", "") != "":
			extra = EXTRA_TIENDA.get(s.uso, EXTRA_TIENDA.otra)
		if sitio.get("tienda", "") == "servidores":
			extra = ELITES.get(s.uso, ELITES.otra)   # (solo estos, sin presupuesto: disparan)
		var baratos := tipos.filter(func(t): return COSTE[t] <= 1.0 or t == "durmiente_elite")
		for _i in extra:
			var pos := sitio_libre(sitio, s, puerta, zombis, 26.0, sale)
			if pos == Vector2.INF:
				break
			zombis.append({"tipo": baratos[rng.randi() % baratos.size()], "pos": pos})
	# con la mejora del VD-7 (alerta.gd), un 20 % más por nivel: de los tipos de aquí, en habitaciones al azar (más en las
	# grandes, como el reparto de arriba), donde quepan
	var objetivo := roundi(zombis.size() * Alerta.durmientes())
	var intentos := 0
	while zombis.size() < objetivo and intentos < 50 and not salas.is_empty() and not tipos.is_empty():
		intentos += 1
		var tirada := rng.randf() * total
		var en_sala: Dictionary = salas[-1]
		for cada in salas:
			tirada -= peso.call(cada)
			if tirada <= 0.0:
				en_sala = cada
				break
		var pos := sitio_libre(sitio, en_sala, puerta, zombis, 26.0)
		if pos == Vector2.INF:
			continue
		var tipo: String = tipos[rng.randi() % tipos.size()]
		zombis.append({"tipo": tipo, "pos": pos})
		if tipo == "dependienta":
			tipos.erase("dependienta")
	# y en la tienda de ropa, siempre una dependienta (19 nov, el dueño): si a suertes no ha salido, uno de los de siempre se cambia por ella
	if sitio.get("tienda", "") == "ropa" and not zombis.any(func(z): return z.tipo == "dependienta"):
		for z in zombis:
			if z.tipo in ["normal", "lento", "rapido"]:
				z.tipo = "dependienta"
				break
	return zombis


# Un armarito colgado en la pared de arriba de un baño (Armarito en src/props.js del JS): al abrirlo suelta lo que tiene
# dentro ("dentro"). M12: uno solo por apartamento, en uno de sus baños elegido al azar (los demás, sin armarito), con un
# botiquín o unas vendas a medias; fuera de los apartamentos (el aseo de empleados de las tiendas, M81), igual (hasta el 18 nov, siempre el botiquín). Va lo más centrado posible, sin tapar una puerta y mejor donde no haya un mueble debajo; si
# lo hay, se coge desde delante del mueble ("alcance"). Cada uno: {x, y (el pie de la pared), alcance, cogido, dentro}
# Torre Velaria: la recepcionista se esconde detrás del mostrador del vestíbulo (el pasillo de la planta baja), con la
# persiana bajada (tornos.gd). Su sitio: el pie del mostrador y, delante, donde espera al subirla; y el de los tornos,
# donde los abre con su tarjeta
static func mostrador(pasillo: Dictionary) -> Dictionary:
	var pie := Vector2.ZERO
	var tornos := []
	for m in pasillo.muebles:
		if m.tipo == "reception":
			pie = Vector2(m.x, m.y + m.h / 2.0)
		elif m.tipo == "turnstile":
			tornos.append(Vector2(m.x, m.y + m.h / 2.0))
	return {"sitio": 0, "sala": -1, "puerta": {"cerrada": true}, "pos": pie + Vector2(0, 30), "mostrador": pie,
		"tornos": tornos}


# Torre Velaria: la limpiadora de noche se ha encerrado en el aseo de su sala, que en su planta es el cuarto de la limpieza
# (supervivientes.gd: "cuarto"): sin váter ni lavabo, con el carro de limpieza y un cubo de basura (Catalogo.SALAS,
# "limpieza-limpiadora") y fregonas y cubos colgados de la pared (mapa.gd, colgados). (9 dic, el dueño: dormido, como ella,
# desde que se quitó Recursos Humanos, donde estaba, con los demás departamentos de la torre)
static func cuarto_limpieza(sitio: Dictionary, sala: Dictionary) -> void:
	sala.nombre = "Cuarto de la limpieza"   # [traducir]
	sitio.cuarto_limpieza = sala.id
	var lado: String = sitio.apt.entrada.lado
	sitio.muebles = sitio.muebles.filter(func(m): return m.zona != sala.id) + Muebles.colocados(
		Catalogo.SALAS["limpieza-limpiadora"].colocados[lado], sala)
	Muebles.repasar(sitio)


# M91: la tele de la planta que enseña las noticias (mapa/tele_salon.gd): un mueble "tv" de un salón de un apartamento normal
# (en el centro, el de su tienda, M92; en la torre, un ordenador de una de sus salas: TELE_EN), elegido al azar: el mueble lleva "tele": true y su sitio,
# sitio.tele = {"estado": "apagada"} (hasta limpiar ese apartamento). Devuelve el sitio de la tele, o -1 si no hay ninguna
static func tele_de_la_planta(planta: Dictionary, normales: Array, rng: RandomNumberGenerator) -> int:
	var donde: Dictionary = TELE_EN.get(planta.edificio, TELE_EN.apartamentos)
	var teles := []   # [sitio, mueble]
	for i in normales:
		var sitio: Dictionary = planta.sitios[i]
		var tienda: String = sitio.get("tienda", "")
		var aqui: Dictionary = donde
		if donde.has("salas"):   # (la torre: cada sala, su ordenador)
			aqui = donde.salas.get(tienda, {})
		elif tienda != donde.tienda:
			continue
		if aqui.is_empty():
			continue
		var valen: Array = aqui.get("muebles", [aqui.get("mueble", "")])
		for m in sitio.muebles:
			if m.tipo in valen and sitio.apt.salas.any(func(s): return s.id == m.zona and s.uso == aqui.sala):
				teles.append([i, m])
	if teles.is_empty():
		return -1
	var una: Array = teles[rng.randi() % teles.size()]
	una[1].tele = true
	planta.sitios[una[0]].tele = {"estado": "apagada"}
	return una[0]


# Deja la planta sin la tele de las noticias (vuelve a ser un mueble "tv" más)
static func quitar_tele(planta: Dictionary, idx: int) -> void:
	if idx < 0:
		return
	var sitio: Dictionary = planta.sitios[idx]
	sitio.erase("tele")
	for m in sitio.muebles:
		m.erase("tele")


static func armaritos(sitio: Dictionary) -> Array:
	var apt: Dictionary = sitio.apt
	var lista := []
	for s in apt.salas.filter(func(s): return s.uso == "bano"):
		var mejor := {}
		for c in range(s.c0 + 1, s.c0 + s.ancho - 1):
			# la pared de encima (y sus vecinas) tiene que ser muro, no puerta ni suelo
			var muro := true
			for dc in [-1, 0, 1]:
				if apt.dueno[(s.f0 - 1) * apt.cols + c + dc] >= 0 or apt.dueno[(s.f0 - 1) * apt.cols + c + dc] == -2:
					muro = false
			if not muro:
				continue
			var x := (c + 0.5) * CASILLA
			var alcance := 70.0
			for m in sitio.muebles:
				var h := Muebles.hueco(m)
				if m.zona == s.id and h.position.y < s.f0 * CASILLA + 8 and absf(m.x - x) < h.size.x / 2.0 + 14.0:
					alcance = maxf(alcance, h.end.y - s.f0 * CASILLA + 60.0)
			var nota := absf(x - (s.c0 + s.ancho / 2.0) * CASILLA) + (200.0 if alcance > 70.0 else 0.0)
			if mejor.is_empty() or nota < mejor.nota:
				mejor = {"x": x, "y": float(s.f0 * CASILLA), "alcance": alcance, "cogido": false, "nota": nota}
		if not mejor.is_empty():
			lista.append(mejor)
	if lista.is_empty():
		return lista
	# M12: uno solo, en un baño al azar, y dentro un botiquín o unas vendas (con la semilla de la planta, así que la
	# misma planta lo pone igual). También en los aseos de empleados de las tiendas (18 nov, lo pidió el dueño: antes,
	# siempre el botiquín)
	var uno: Dictionary = lista[rng.randi() % lista.size()]
	if sitio.has("tienda"):   # (28 nov, el dueño: en una tienda con dos aseos, los del restaurante, en el de más arriba)
		for a in lista:
			if a.y < uno.y:
				uno = a
	uno.dentro = "botiquin" if rng.randf() < 0.5 else "vendas"
	return [uno]


# M96: lo que va colgado en la pared de arriba de los baños de los pisos (de GPT: tools/muebles_gpt.py), pintado en su
# cara del muro (mapa.gd, poner_caras): una toalla, la del toallero o la del gancho (al azar), al lado de la ducha, y la
# balda con toallas en medio del hueco más grande que quede, sin tapar el armarito, las puertas ni los muebles de esa
# pared. Cada uno: {x (su centro), y (el pie de la pared), alto (su centro, en unidades sobre el pie), dibujo}. Con su
# propio dado (de la semilla del sitio), para no cambiar lo demás que sale al azar en la planta
const BANO_COLGADOS := {"toallero": [44.0, 48.0, 42.0], "toalla-gancho": [32.0, 56.0, 42.0],
	"balda-bano": [56.0, 48.0, 56.0]}   # ancho, alto y altura de su centro, en unidades (las toallas, más bajas que el armarito)
const BANO_MARGEN := 8.0   # lo que se separan de lo demás y de las esquinas

static func colgados_bano(sitio: Dictionary) -> Array:
	if sitio.apt.get("especial", "") != "":
		return []   # (el del cazador tiene los suyos: mapa.PANELES_TIENDA)
	if sitio.get("tienda", "") in ["ropa", "ferreteria", "farmacia", "supermercado", "electronica", "restaurante", "joyeria"]:
		return []   # el aseo de la tienda de ropa (y, desde el 20 nov, el de la ferretería, igual, el 24, el de la farmacia, el 25, el del súper y el 26, el de la electrónica; el 28, el del restaurante, y el 29, el de la joyería), sin toalla ni balda (18 nov, el dueño: lleva taquilla, lavabo y váter)
	var apt: Dictionary = sitio.apt
	var dado := RandomNumberGenerator.new()
	dado.seed = int(sitio.get("surtido", 0)) + 96
	var lista := []
	for s in apt.salas.filter(func(s): return s.uso == "bano" and s.has("dueno_bano")):
		var y := float(s.f0 * CASILLA)
		var izq := float(s.c0 * CASILLA)
		var der := float((s.c0 + s.ancho) * CASILLA)
		# lo que ya ocupa la pared: donde encima no hay muro (una puerta), los muebles pegados a ella y el armarito
		var ocupado := []
		for c in range(s.c0, s.c0 + s.ancho):
			var d: int = apt.dueno[(s.f0 - 1) * apt.cols + c]
			if d >= 0 or d == -2:
				ocupado.append([c * CASILLA, (c + 1) * CASILLA])
		var ducha := (izq + der) / 2.0
		for m in sitio.muebles:
			var h := Muebles.hueco(m)
			if m.zona == s.id and h.position.y < y + 8.0:
				ocupado.append([h.position.x, h.end.x])
				if m.tipo == "showertray":
					ducha = m.x
		for a in sitio.get("armaritos", []):
			if is_equal_approx(a.y, y) and a.x > izq and a.x < der:
				ocupado.append([a.x - 26.0, a.x + 26.0])
		# la toalla, pegada a la ducha por el lado donde haya sitio; si no cabe, en el primer hueco donde quepa
		var toalla := "toallero" if dado.randf() < 0.5 else "toalla-gancho"
		var w: float = BANO_COLGADOS[toalla][0]
		var en := -1.0
		for hueco in huecos_pared(ocupado, izq, der):
			if hueco[1] - hueco[0] < w + BANO_MARGEN * 2.0:
				continue
			if ducha < (izq + der) / 2.0 and hueco[0] >= ducha:
				en = hueco[0] + BANO_MARGEN + w / 2.0
				break
			if ducha >= (izq + der) / 2.0 and hueco[1] <= ducha:
				en = hueco[1] - BANO_MARGEN - w / 2.0   # (el último que quede a la izquierda de la ducha)
			elif en < 0.0 and ducha >= (izq + der) / 2.0:
				en = hueco[0] + BANO_MARGEN + w / 2.0
		if en >= 0.0:
			lista.append({"x": en, "y": y, "alto": BANO_COLGADOS[toalla][2], "dibujo": toalla})
			ocupado.append([en - w / 2.0, en + w / 2.0])
		# la balda, en medio del hueco más ancho que quede
		w = BANO_COLGADOS["balda-bano"][0]
		var mejor := []
		for hueco in huecos_pared(ocupado, izq, der):
			if mejor.is_empty() or hueco[1] - hueco[0] > mejor[1] - mejor[0]:
				mejor = hueco
		if not mejor.is_empty() and mejor[1] - mejor[0] >= w + BANO_MARGEN * 2.0:
			lista.append({"x": roundf((mejor[0] + mejor[1]) / 2.0), "y": y, "alto": BANO_COLGADOS["balda-bano"][2],
				"dibujo": "balda-bano"})
	return lista


# Los tramos libres de una pared, de izquierda a derecha, entre "izq" y "der" y fuera de lo "ocupado" ([desde, hasta])
static func huecos_pared(ocupado: Array, izq: float, der: float) -> Array:
	var tramos := ocupado.duplicate()
	tramos.sort_custom(func(a, b): return a[0] < b[0])
	var huecos := []
	var x := izq
	for t in tramos:
		if t[0] > x:
			huecos.append([x, minf(t[0], der)])
		x = maxf(x, t[1])
	if x < der:
		huecos.append([x, der])
	return huecos.filter(func(h): return h[1] > h[0])


# Un punto de la habitación con sitio alrededor, lejos de la entrada, de los muebles y de los otros zombis
# ("salida": lo de salida_de para esta habitación, si ya se tiene; si no, se calcula aquí)
static func sitio_libre(sitio: Dictionary, sala: Dictionary, puerta: Vector2, otros: Array, hueco := 26.0,
		salida := {}) -> Vector2:
	var apt: Dictionary = sitio.apt
	for i in 200:
		var pos := Vector2(sala.c0 * CASILLA + rng.randf() * sala.ancho * CASILLA,
			sala.f0 * CASILLA + rng.randf() * sala.fondo * CASILLA)
		if not despejado(apt, pos, hueco, sala.id):
			continue
		if not lejos_de_muebles(sitio, pos, hueco + 4.0):
			continue
		if puerta != Vector2.INF and pos.distance_to(puerta) < LEJOS_PUERTA:
			continue
		if otros.any(func(z): return z.pos.distance_to(pos) < 60.0):
			continue
		# ni encima del fuego ni del agua con corriente de una tienda (peligros.gd)
		if [Vector2.ZERO, Vector2(-hueco, 0), Vector2(hueco, 0), Vector2(0, -hueco), Vector2(0, hueco)].any(
				func(d): return Peligros.encima(sitio, pos + d)):
			continue
		# ni en un rincón encerrado entre muebles (F24: detrás del sofá, sin salida, se ponía a dar vueltas)
		if salida.is_empty():
			salida = salida_de(sitio, sala)
		if not se_sale(salida, pos):
			continue
		return pos
	return Vector2.INF


# El punto libre más cerca del medio de la habitación ("centro": su casilla más metida, lejos de las paredes), con
# sitio alrededor, lejos de los muebles, sin peligros y desde el que se puede salir andando: se mira a cuadritos de
# CENTRADO_PASO, de más cerca a más lejos. INF si no hay ninguno (el científico muerto: ahí se queda en el centro)
const CENTRADO_PASO := 8.0

static func sitio_centrado(sitio: Dictionary, sala: Dictionary, hueco := 26.0) -> Vector2:
	var apt: Dictionary = sitio.apt
	var centro: Vector2 = sala.centro
	var salida := salida_de(sitio, sala)
	var puntos: Array[Vector2] = []
	var caja := Rect2(sala.c0 * CASILLA, sala.f0 * CASILLA, sala.ancho * CASILLA, sala.fondo * CASILLA)
	var y := caja.position.y + CENTRADO_PASO / 2.0
	while y < caja.end.y:
		var x := caja.position.x + CENTRADO_PASO / 2.0
		while x < caja.end.x:
			puntos.append(Vector2(x, y))
			x += CENTRADO_PASO
		y += CENTRADO_PASO
	puntos.append(centro)
	puntos.sort_custom(func(a: Vector2, b: Vector2): return a.distance_squared_to(centro) < b.distance_squared_to(centro))
	for pos in puntos:
		if not despejado(apt, pos, hueco, sala.id) or not lejos_de_muebles(sitio, pos, hueco + 4.0):
			continue
		if [Vector2.ZERO, Vector2(-hueco, 0), Vector2(hueco, 0), Vector2(0, -hueco), Vector2(0, hueco)].any(
				func(d): return Peligros.encima(sitio, pos + d)):
			continue
		if se_sale(salida, pos):
			return pos
	return Vector2.INF


# Por dónde se puede salir andando de la habitación hasta una de sus puertas (F24, 16 nov). Un zombi que espera en un
# hueco cerrado entre muebles (por ejemplo, entre el sofá y el mueble de la tele) no tiene camino: al despertarse se
# quedaba dando vueltas en su sitio. Se mira el suelo de la habitación a cuadritos de SALE_PASO: se puede pisar lo que
# queda a más de SALE_RADIO (lo que deja libre el mapa de caminos, mapa.hornear) de las paredes y de los muebles, y
# valen los cuadritos a los que se llega pisando desde una puerta. Si la habitación no tiene puertas (una tienda de una
# sola sala), el trozo de suelo más grande. Se calcula una vez por habitación (se_sale lo mira): {caja, cols, sale}
const SALE_PASO := 10.0
const SALE_RADIO := 18.0
const SALE_LADOS := [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1),
	Vector2(-0.7, -0.7), Vector2(0.7, -0.7), Vector2(-0.7, 0.7), Vector2(0.7, 0.7)]

static func salida_de(sitio: Dictionary, sala: Dictionary) -> Dictionary:
	var apt: Dictionary = sitio.apt
	var caja := Rect2(sala.c0 * CASILLA, sala.f0 * CASILLA, sala.ancho * CASILLA, sala.fondo * CASILLA)
	var de_puerta := {}   # las casillas de sus puertas (también se pisan)
	for p in sala.get("puertas", []):
		caja = caja.merge(Rect2(p.c * CASILLA, p.f * CASILLA, p.ancho * CASILLA, p.fondo * CASILLA))
		for f in range(p.f, p.f + p.fondo):
			for c in range(p.c, p.c + p.ancho):
				de_puerta[Vector2i(c, f)] = true
	# los muebles que tocan la habitación, engordados lo que no se puede pisar a su alrededor
	var muebles := []
	for m in sitio.get("muebles", []):
		var r := Muebles.hueco(m).grow(SALE_RADIO)
		if r.intersects(caja):
			muebles.append(r)
	var cols := ceili(caja.size.x / SALE_PASO)
	var filas := ceili(caja.size.y / SALE_PASO)
	# 1. qué cuadritos se pueden pisar (y cuáles están en una puerta)
	var pisable := PackedByteArray()
	pisable.resize(cols * filas)
	var semillas := []
	var alrededor := [Vector2.ZERO]   # (el punto y los ocho de alrededor, a SALE_RADIO)
	for d in SALE_LADOS:
		alrededor.append(d * SALE_RADIO)
	var id: int = sala.id
	var dueno: PackedInt32Array = apt.dueno
	var ancho_apt: int = apt.cols
	var alto_apt: int = apt.filas
	for y in filas:
		for x in cols:
			var q := caja.position + Vector2(x + 0.5, y + 0.5) * SALE_PASO
			var bien := true
			for r in muebles:
				if r.has_point(q):
					bien = false
					break
			if bien:
				for d in alrededor:
					var punto: Vector2 = q + d
					var casilla := Vector2i(floori(punto.x / CASILLA), floori(punto.y / CASILLA))
					var fuera := casilla.x < 0 or casilla.y < 0 or casilla.x >= ancho_apt or casilla.y >= alto_apt
					if fuera or dueno[casilla.y * ancho_apt + casilla.x] != id:
						if de_puerta.has(casilla):
							continue
						bien = false
						break
			if bien:
				pisable[y * cols + x] = 1
				if de_puerta.has(Vector2i(floori(q.x / CASILLA), floori(q.y / CASILLA))):
					semillas.append(y * cols + x)
	# 2. a cuáles se llega desde las puertas (sin puertas: el trozo más grande)
	var sale := PackedByteArray()
	sale.resize(cols * filas)
	if not semillas.is_empty():
		_llenar(pisable, sale, cols, filas, semillas, 1)
	else:
		var marca := 0
		var mejor := [0, 0]   # [marca, cuántos]
		for k in cols * filas:
			if pisable[k] == 1 and sale[k] == 0:
				marca += 1
				var n := _llenar(pisable, sale, cols, filas, [k], marca)
				if n > mejor[1]:
					mejor = [marca, n]
		for k in cols * filas:
			sale[k] = 1 if sale[k] == mejor[0] and mejor[1] > 0 else 0
	return {"caja": caja, "cols": cols, "filas": filas, "sale": sale}


# Marca con "marca" en "sale" los cuadritos pisables a los que se llega desde "desde" (de lado a lado, no en diagonal).
# Devuelve cuántos
static func _llenar(pisable: PackedByteArray, sale: PackedByteArray, cols: int, filas: int, desde: Array, marca: int) -> int:
	var cola := []
	for k in desde:
		if sale[k] == 0:
			sale[k] = marca
			cola.append(k)
	var i := 0
	while i < cola.size():
		var k: int = cola[i]
		i += 1
		var x := k % cols
		var y := k / cols
		for n in [k - 1 if x > 0 else -1, k + 1 if x < cols - 1 else -1, k - cols if y > 0 else -1, k + cols if y < filas - 1 else -1]:
			if n >= 0 and pisable[n] == 1 and sale[n] == 0:
				sale[n] = marca
				cola.append(n)
	return cola.size()


# ¿Se sale andando de la habitación desde "pos"? (salida: lo de salida_de)
static func se_sale(salida: Dictionary, pos: Vector2) -> bool:
	var caja: Rect2 = salida.caja
	var x := floori((pos.x - caja.position.x) / SALE_PASO)
	var y := floori((pos.y - caja.position.y) / SALE_PASO)
	if x < 0 or y < 0 or x >= salida.cols or y >= salida.filas:
		return false
	return salida.sale[y * salida.cols + x] == 1


# ¿Queda el punto a más de "radio" de todos los muebles del sitio?
static func lejos_de_muebles(sitio: Dictionary, pos: Vector2, radio: float) -> bool:
	for m in sitio.get("muebles", []):
		if Muebles.hueco(m).grow(radio).has_point(pos):
			return false
	return true


# ¿Están el punto y lo que tiene alrededor (a "radio") dentro de esa habitación?
static func despejado(apt: Dictionary, pos: Vector2, radio: float, id: int) -> bool:
	for d in [Vector2.ZERO, Vector2(-radio, -radio), Vector2(radio, -radio), Vector2(-radio, radio), Vector2(radio, radio)]:
		var c := int((pos.x + d.x) / CASILLA)
		var f := int((pos.y + d.y) / CASILLA)
		if c < 0 or f < 0 or c >= apt.cols or f >= apt.filas or apt.dueno[f * apt.cols + c] != id:
			return false
	return true
