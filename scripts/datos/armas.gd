# Las armas: solo datos, con los números del juego de navegador (src/weapons.js).
# Para añadir una, se copia una entrada y se cambian los números (y se le hace su hoja de Johnny).
#   tipo      "cuerpo" (cuerpo a cuerpo) o "fuego" (a distancia)
#   dano      daño por golpe (o por bala; la escopeta suelta varios perdigones)
#   ritmo     ataques por segundo
#   alcance   cuerpo a cuerpo: hasta dónde llega el golpe · de fuego: hasta dónde llega la bala
#   arco      cuerpo a cuerpo: grados del abanico que barre
#   empuje    cuánto echa para atrás al zombi (1 = normal)
#   parada    cuerpo a cuerpo: segundos que el juego se queda casi parado al acertar (Temblor.parar), que el golpe pese
#   gesto     cuerpo a cuerpo: cómo se mueve el arma en el dibujo del golpe, para que el haz de color de las mejoradas
#             siga ese camino (tajo.gd): "barrido", "caida", "subida" o "estocada"
#   hoja      las animaciones de Johnny con esa arma en la mano
#   pies      dónde caen los pies de Johnny en su hoja (en píxeles del dibujo): la escopeta es más alta
#   momento   en qué punto de la animación de golpe llega el arma (lo dice la hoja del juego)
#   De fuego: velocidad de la bala, perdigones, abertura (radianes entre el primero y el último perdigón),
#   temblor (cuánto se desvía cada bala al azar), cargador, recarga (segundos) y cartucho (recarga de uno en uno,
#   como la escopeta, y se puede disparar a mitad). "municion": el tipo de munición que gasta (MUNICION). "boca":
#   dónde está la boca del arma en cada dirección, en píxeles desde los pies (sale de la hoja .json del juego)
#   Las tres últimas (el lanzallamas, el lanza ácido y el lanza rayos) eran armas creadas del banco de trabajo
#   hasta el 25 oct; ahora se compran en la tienda de armas como las demás. Llevan además:
#   relleno   no gastan munición de reserva: un objeto de la mochila (la gasolina, el bidón de ácido o la batería, que
#             van en los huecos de la munición) las llena enteras en "recarga" segundos
#   deposito  el lanzallamas, el lanza ácido y el lanza rayos no tienen cargador: un depósito de esos segundos de chorro
#   efecto    lo que hacen (llamarada.gd): "llama", "acido", "rayo" o "hielo" · cano  hacia dónde apunta el tubo · saltos  el rayo
#             salta a ese número de zombis más, además del primero (la calidad suma)
class_name Armas


# Lo que cuesta cada una en la tienda de armas del ordenador (price en src/weapons.js; 0 = gratis). La fregona
# no se vende: se lleva siempre. El 16 nov, unas 2,7 veces los de antes (lo pidió el dueño, con la cuenta del dinero de
# los Apartamentos: unos $300 una partida ganada y la mitad de lo recogido al caer): una perdida da para una barata o
# media y una ganada, para la más cara (la Gatling, dos tercios de una victoria). Una Normal dura solo una partida
const PRECIOS := {"cuchillo": 25, "bate": 40, "motosierra": 95, "katana": 80, "pistola": 25, "escopeta": 80, "mp5": 110, "gatling": 190, "lanzagranadas": 175, "pistola_electrica": 120,
	"lanzallamas": 160, "desintegrador": 160, "lanza_hielo": 160}

# La familia de un arma (como las piezas del banco; las secciones de la tienda): "cuerpo" (cuerpo a cuerpo),
# "distancia" (pistola, escopeta y MP5) o "especial" (lanzallamas, lanza ácido y lanza rayos: las de "efecto").
# Por dentro, las de A distancia y las especiales son de tipo "fuego" y van en el mismo hueco
static func familia(id: String) -> String:
	var w: Dictionary = datos(id)
	return "cuerpo" if w.tipo == "cuerpo" else ("especial" if w.has("efecto") else "distancia")


# La pieza que gasta en el banco un arma o un arrojable (su id de Lanzables.DATOS): la de su familia (Objetos.PIEZAS)
static func pieza(id: String) -> String:
	return "pieza_" + (familia(id) if DATOS.has(id) else "arrojable")


# Las piezas que cuesta subir un arma o un arrojable a esa calidad en el banco (CALIDADES: "piezas" o "piezas_arrojable")
static func coste(id: String, calidad: int) -> int:
	return CALIDADES[calidad]["piezas" if DATOS.has(id) else "piezas_arrojable"]

# Las calidades de las armas y de los paquetes de arrojables, de peor a mejor (parte 4 de la tienda y las piezas): cada
# arma que lleva Johnny o que hay en el baúl tiene la suya (0 = Normal, la de la tienda; la joyería da una Épica). Se
# ve en el borde de su casilla. Cada una da más daño ("dano") y una cosa de su familia (números provisionales, para
# ajustarlos jugando):
#   cuerpo a cuerpo   el golpe llega más lejos y barre más ancho ("golpe": alcance y abanico)
#   a distancia       cargador más grande ("cargador") y recarga más rápida ("recarga": lo que tarda)
#   especiales        depósito más grande (el lanzallamas, el lanza ácido y el lanza rayos, "deposito") y la descarga
#                     del lanza rayos salta a más zombis ("saltos")
#   arrojables        radio más grande ("radio"); en su montón caben los mismos sea cual sea su calidad (F26, 16 nov:
#                     antes, uno más por cada calidad)
# Y "piezas": lo que cuesta subir a esa calidad en el banco de trabajo (parte 5), en piezas de su familia (pieza); de
# una en una: las armas, de Normal a Poco común 3, luego 6 a Rara y 10 a Épica (19 en total); los arrojables,
# "piezas_arrojable", más baratos porque el paquete se gasta al lanzarlo: 1, 2 y 4 (7 en total). Provisional (parte 6)
#   (el nombre va solo en su línea, marcado para la herramienta de traducciones: junto al color, el "#c06bff" parecería un
#   texto; para enseñarlo, calidad_nombre(), que lo traduce)
const CALIDADES := [
	{"nombre": "Normal",   # [traducir]
		"color": Color("#8a8494"), "dano": 1.0, "golpe": 1.0, "cargador": 1.0, "recarga": 1.0,
		"deposito": 1.0, "saltos": 0, "radio": 1.0, "piezas": 0, "piezas_arrojable": 0},
	{"nombre": "Poco común",   # [traducir]
		"color": Color("#5fd35f"), "dano": 1.2, "golpe": 1.1, "cargador": 1.25, "recarga": 0.85,
		"deposito": 1.25, "saltos": 1, "radio": 1.1, "piezas": 3, "piezas_arrojable": 1},
	{"nombre": "Rara",   # [traducir]
		"color": Color("#4aa3ff"), "dano": 1.45, "golpe": 1.2, "cargador": 1.5, "recarga": 0.7,
		"deposito": 1.5, "saltos": 2, "radio": 1.2, "piezas": 6, "piezas_arrojable": 2},
	{"nombre": "Épica",   # [traducir]
		"color": Color("#c06bff"), "dano": 1.75, "golpe": 1.3, "cargador": 1.75, "recarga": 0.55,
		"deposito": 1.75, "saltos": 3, "radio": 1.3, "piezas": 10, "piezas_arrojable": 4},
]
const EPICA := 3   # la calidad más alta, la que trae el truco
# El truco de la Épica (parte 6), además de lo de su calidad; uno por familia:
#   cuerpo a cuerpo   golpe de gracia: cada "gracia" golpes que dan, uno es crítico seguro (johnny.gd, golpear)
#   a distancia       las balas (y los perdigones) atraviesan a "atraviesa" zombis y siguen (bala.gd)
#   especiales        estallido: el zombi que matan revienta y pasa su efecto (fuego, ácido o calambre) a los que
#                     tiene a menos de "estallido" (ArmasCreadas.estallido)
#   arrojables        racimo: al romperse o explotar sueltan "racimo" más pequeños alrededor, de "racimo_tamano" su
#                     tamaño y su daño (proyectil.gd y granada.gd)
const TRUCO := {"gracia": 4, "atraviesa": 1, "estallido": 80.0, "racimo": 2, "racimo_tamano": 0.5}
# Lo que lleva al empezar: solo la fregona (va al baúl, la Normal solo con otra de repuesto: M61). Desde el 10 nov la
# pistola ya no viene con Johnny: se compra en la tienda como las demás (la primera, gratis: el regalo de bienvenida,
# tienda_armas.gd), y sin arma a distancia el hueco de fuego se queda vacío (SIN_FUEGO)
const SIEMPRE := {"cuerpo": "fregona", "fuego": ""}
# Lo que hay en el hueco de fuego cuando Johnny no lleva arma a distancia (al empezar, o al guardarla en el baúl): el id es
# "" y esto, lo que dicen sus datos (nada dispara; solo para que las cuentas del cargador, el daño... no fallen)
const SIN_FUEGO := {"nombre": "Sin arma a distancia", "tipo": "fuego", "dano": 0, "ritmo": 1.0, "alcance": 0.0,   # [traducir]
	"velocidad": 0.0, "perdigones": 1, "abertura": 0.0, "temblor": 0.0, "empuje": 1.0, "cargador": 0, "recarga": 1.0,
	"cartucho": false, "municion": "", "pies": Vector2(48, 72)}
# Lo que se ve de la calidad del arma que Johnny lleva en la mano (aura_arma.gd, tajo.gd y la trazadora de bala.gd; la
# Normal, nada). Por calidad:
#   "luz"      lo grande que es la luz de su color pegada al arma (unidades) y "fuerza", lo fuerte que luce (alumbra el
#              sitio: a oscuras se nota mucho, con luz casi nada)
#   "halo"     lo grande que es el brillo suave que lleva el arma (unidades) y "brillo", lo fuerte que es: luce por sí
#              mismo, también en las salas iluminadas
#   "chispas"  las chispas que saltan de la punta del arma, por segundo
#   "tajo"     lo grueso que es el golpe de un arma cuerpo a cuerpo (en píxeles del dibujo)
# (números provisionales, para ajustarlos mirando). "punta" de las armas cuerpo a cuerpo: dónde tienen su extremo en el
# dibujo de reposo de cada dirección (píxeles del dibujo desde los pies, medidos en la hoja; como "boca" en las de fuego)
const AURA := [
	{},
	{"luz": 60.0, "fuerza": 0.5, "halo": 34.0, "brillo": 0.3, "chispas": 0.0, "tajo": 2},
	{"luz": 80.0, "fuerza": 0.65, "halo": 44.0, "brillo": 0.4, "chispas": 1.5, "tajo": 3},
	{"luz": 105.0, "fuerza": 0.85, "halo": 56.0, "brillo": 0.55, "chispas": 4.0, "tajo": 4},
]


# ── La durabilidad (9 nov, regla del dueño) ──
# Un arma o un montón de arrojables dura la partida en la que estás y tantas más como su calidad: la Normal, solo esa;
# la Poco común, una más; la Rara, dos; la Épica, tres. Se lleva la cuenta en "quedan": las partidas que le quedan
# DESPUÉS de esta (lo que lleva Johnny: johnny.quedan y lanzables.quedan) o, en el baúl, las que aún puede salir
# ("baul_equipo": "quedan"). Sacarla del baúl gasta una (y la marca "usada", para no gastar otra si se vuelve a sacar en
# la misma partida). Al acabar la partida (ganes, caigas o abandones: partida.gd, cerrar_baul), lo que lleva con
# partidas por delante vuelve al baúl y lo que se ha quedado sin ninguna se destruye, aunque esté dentro del baúl.
# La fregona mejorada no vuelve al baúl: Johnny empieza cada partida con ella y gasta una en cada una (15 nov:
# Objetos.apartar_fregona y partida.dar_fregona).
# Mejorarla en el banco le suma una. Las del baúl de antes de esto (sin "quedan") cuentan como sin estrenar: nuevas + 1
static func nuevas(calidad: int) -> int:
	return calidad


# Las partidas que le quedan a una casilla del baúl (o a un arma suelta: {"id", "calidad", "quedan"})
static func quedan_de(e: Dictionary) -> int:
	return int(e.get("quedan", nuevas(int(e.get("calidad", 0))) + 1))


# Lo que le pasa a una casilla del baúl al sacarla: si aún no ha salido en esta partida, gasta una y queda "usada".
# Devuelve las partidas que le quedan después de esta (las que lleva Johnny)
# Con la secretaria en el equipo no gasta ninguna ("sin_gasto"). Las que sí la han gastado en esta partida se apuntan en "gastadas"
# ({id, calidad, n: si son arrojables}), por si ella llega después: entonces se les devuelve (partida.devolver_partidas)
static var sin_gasto := false
static var gastadas: Array = []

static func estrenar(e: Dictionary) -> int:
	if not e.get("usada", false):
		if not sin_gasto:
			e.quedan = maxi(quedan_de(e) - 1, 0)
			gastadas.append({"id": e.id, "calidad": int(e.get("calidad", 0)), "n": e.has("n")})
		e.usada = true
	return quedan_de(e)


# La línea de la ficha con la durabilidad (inventario.gd): desde el 13 nov, solo un número (durabilidad)
static func texto_partidas(quedan: int) -> String:
	return Idioma.t("Durabilidad: %d") % durabilidad(quedan)


# La durabilidad que se enseña: las partidas que le quedan, el mismo número en el baúl y encima (16 nov, lo decidió el
# dueño; antes, con el M115, se contaba también la partida en curso y lo que llevabas decía uno más). En el baúl, sin
# estrenar, la de su calidad más una (nuevas: Normal 1, Poco común 2, Rara 3, Épica 4); al sacarla baja una al momento
# (estrenar), y con 0 es su última partida: sale en rojo y se rompe al acabarla. Solo baja la primera vez que sale en
# cada partida ("usada")
static func durabilidad(quedan: int) -> int:
	return maxi(0, quedan)


# ¿Va al baúl? Las armas, todas (la pistola Normal deja a Johnny sin arma a distancia: SIN_FUEGO; la fregona Normal de la
# mano, solo si lleva otra cuerpo a cuerpo de repuesto, para que siempre tenga con qué pegar: inventario.gd,
# fregona_sola); los paquetes de arrojables (su id de Lanzables.DATOS), los mejorados (los Normales se compran en la
# tienda y los sueltan los zombis)
static func al_baul(id: String, calidad: int) -> bool:
	return DATOS.has(id) or calidad > 0


# Los datos de un arma con su calidad ya aplicada (sin los atributos de Johnny: eso lo hace johnny.gd, arma_de)
static func con_calidad(id: String, calidad: int) -> Dictionary:
	var w: Dictionary = datos(id).duplicate()
	var c: Dictionary = CALIDADES[clampi(calidad, 0, CALIDADES.size() - 1)]
	w.calidad = calidad
	w.dano = w.dano * c.dano
	match familia(id):
		"cuerpo":
			w.alcance = w.alcance * c.golpe
			w.arco = w.arco * c.golpe
		"distancia":
			w.cargador = roundi(w.cargador * c.cargador)
			w.recarga = w.recarga * c.recarga
		"especial":
			if w.has("deposito"):
				w.deposito = w.deposito * c.deposito
			if w.has("saltos"):
				w.saltos = c.saltos   # el lanza rayos: a cuántos zombis más salta la descarga (además del primero)
	return w


# Lo que da una calidad a un arma o a un arrojable (su id de Lanzables.DATOS), para las fichas («Rara: daño +45 %,
# golpe un 20 % más largo y ancho.»). "" la Normal
static func que_da(id: String, calidad: int) -> String:
	if calidad <= 0:
		return ""
	var c: Dictionary = CALIDADES[calidad]
	var extra := ""
	match "arrojable" if not DATOS.has(id) else familia(id):
		"cuerpo":
			extra = Idioma.t("golpe un %d %% más largo y ancho") % roundi((c.golpe - 1.0) * 100)
		"distancia":
			extra = Idioma.t("cargador un %d %% más grande y recarga un %d %% más rápida") % [roundi((c.cargador - 1.0) * 100),
				roundi((1.0 - c.recarga) * 100)]
		"especial":
			var deposito := roundi((c.deposito - 1.0) * 100)
			if DATOS[id].has("saltos"):   # (el lanza rayos; cada frase, entera, con su singular y su plural)
				extra = Idioma.n("depósito un %d %% más grande y la descarga salta a %d durmiente más",
					"depósito un %d %% más grande y la descarga salta a %d durmientes más", c.saltos) % [deposito, c.saltos]
			else:
				extra = Idioma.t("depósito un %d %% más grande") % deposito
		"arrojable":
			extra = Idioma.t("radio un %d %% más grande") % roundi((c.radio - 1.0) * 100)
	var da := Idioma.t("%s: daño +%d %%, %s.") % [calidad_nombre(calidad), roundi((c.dano - 1.0) * 100), extra]
	return da if calidad < EPICA else "%s %s" % [da, truco(id)]


# Lo que dice la ficha del truco de la Épica (TRUCO) de un arma o un arrojable
static func truco(id: String) -> String:
	match "arrojable" if not DATOS.has(id) else familia(id):
		"cuerpo":
			return Idioma.t("Truco: cada %d golpes que dan, uno es crítico (doble daño).") % TRUCO.gracia
		"distancia":
			return Idioma.t("Truco: sus balas atraviesan a un durmiente y siguen.") if TRUCO.atraviesa == 1 else \
				Idioma.t("Truco: sus balas atraviesan a %d durmientes y siguen.") % TRUCO.atraviesa
		"especial":
			return Idioma.t("Truco: los durmientes que mata revientan y pasan su efecto a los de al lado.")
	if id == "molotov":
		return Idioma.t("Truco: al romperse suelta %d más pequeños alrededor.") % TRUCO.racimo
	return Idioma.t("Truco: al explotar suelta %d más pequeños alrededor.") % TRUCO.racimo

# Hacia dónde apunta el tubo en el dibujo quieto del lanzallamas en cada dirección (el del lanza ácido es el mismo: su
# hoja sale de la del lanzallamas), en grados en la pantalla (0 = a la derecha, 90 = abajo), medido en las hojas: las
# diagonales van más tumbadas que 45° (unos 24°), como se ven desde arriba. Con él se elige hacia dónde mira Johnny al
# echar el chorro: la dirección cuyo tubo apunte más hacia él (johnny.gd, mirar_con_chorro)
const CANO_LANZALLAMAS := {"e": 4.0, "se": 23.0, "s": 90.0, "so": 157.0, "o": 170.0, "no": 205.0, "n": 270.0, "ne": 334.0}
# Lo mismo del lanza rayos (el eje del arma en cada dibujo quieto de su hoja): de frente la lleva vertical, con la
# boca hacia el suelo, y de espaldas vertical sobre el hombro, con la boca arriba
const CANO_LANZA_RAYOS := {"e": 4.0, "se": 31.0, "s": 90.0, "so": 146.0, "o": 176.0, "no": 197.0, "n": 270.0, "ne": 341.0}

const DATOS := {
	# (la fregona hacía 8 hasta el 27 oct: con 10, un zombi normal cae en 3 golpes y no en 4, y la primera partida se
	# lleva mejor; valoración del equilibrio)
	"fregona": {
		"nombre": "Fregona", "tipo": "cuerpo", "gesto": "caida", "dano": 10, "ritmo": 1.8, "alcance": 62.0, "arco": 140.0,   # [traducir]
		"empuje": 2.0, "parada": 0.05, "momento": 0.333, "pies": Vector2(48, 72),
		"hoja": preload("res://assets/sprites/conserje-48-guardia.tres"),
		"punta": {"s": Vector2(21, -38), "se": Vector2(-18, -36), "e": Vector2(-18, -39), "ne": Vector2(-19, -38),
			"n": Vector2(-21, -38), "no": Vector2(18, -40), "o": Vector2(18, -39), "so": Vector2(20, -38)},
	},
	"bate": {
		"nombre": "Bate", "tipo": "cuerpo", "gesto": "barrido", "dano": 16, "ritmo": 1.6, "alcance": 66.0, "arco": 110.0,   # [traducir]
		"empuje": 1.5, "parada": 0.07, "momento": 0.333, "pies": Vector2(48, 72),
		"hoja": preload("res://assets/sprites/conserje-48-bate.tres"),
		"punta": {"s": Vector2(-19, -47), "se": Vector2(-17, -46), "e": Vector2(-18, -45), "ne": Vector2(-17, -45),
			"n": Vector2(17, -48), "no": Vector2(18, -45), "o": Vector2(18, -46), "so": Vector2(19, -46)},
	},
	# (el cuchillo daba 4 golpes por segundo hasta el 27 oct: 36 de daño por segundo, el mejor cuerpo a cuerpo y el más
	# barato a la vez; con 3, 27, algo más que el bate)
	"cuchillo": {
		"nombre": "Cuchillo", "tipo": "cuerpo", "gesto": "estocada", "dano": 9, "ritmo": 3.0, "alcance": 46.0, "arco": 60.0,   # [traducir]
		"empuje": 0.5, "parada": 0.03, "momento": 0.333, "pies": Vector2(48, 72),
		"hoja": preload("res://assets/sprites/conserje-48-cuchillo.tres"),
		"punta": {"s": Vector2(-10, -14), "se": Vector2(19, -27), "e": Vector2(16, -24), "ne": Vector2(18, -27),
			"n": Vector2(15, -30), "no": Vector2(-18, -27), "o": Vector2(-16, -28), "so": Vector2(-19, -27)},
	},
	# la motosierra (6 nov): la lleva con las dos manos a la cintura y el golpe es levantarla por encima de la cabeza y
	# dejarla caer de golpe (conserje-48-motosierra, de PixelLab; la sangre de la espada la pinta
	# tools/sangre_motosierra.py). Lenta y muy fuerte: un zombi normal cae de un golpe; la que más llega, pero en un
	# abanico estrecho, recto hacia delante. Su golpe dura más que el de las otras ("golpe_dura": 0,7 s en vez de 0,5),
	# para que se vea subir. Como sube tanto, su casilla es más grande: de 112x112, con los pies en 56,88. "sangra":
	# de la punta de la espada caen gotas de sangre de vez en cuando (goteo.gd)
	"motosierra": {
		"nombre": "Motosierra", "tipo": "cuerpo", "gesto": "caida", "dano": 34, "ritmo": 0.9, "alcance": 76.0, "arco": 70.0,   # [traducir]
		"empuje": 2.5, "parada": 0.12, "momento": 0.5, "golpe_dura": 0.7, "sangra": true, "pies": Vector2(56, 88),
		"hoja": preload("res://assets/sprites/conserje-48-motosierra.tres"),
		"punta": {"s": Vector2(22, 0), "se": Vector2(27, -1), "e": Vector2(30, -13), "ne": Vector2(27, -35),
			"n": Vector2(-18, -40), "no": Vector2(-28, -35), "o": Vector2(-31, -14), "so": Vector2(-28, -1)},
	},
	# la katana (6 nov): la lleva envainada a la cadera izquierda, con la mano derecha ya en el mango, y el golpe es
	# desenvainar de golpe con un corte de abajo arriba que deja una media luna de luz; luego la vuelve a envainar
	# (conserje-48-katana, de PixelLab). Rápida y de alcance medio, en un abanico medio. El corte llega enseguida
	# ("momento" 0,2: en el tercero de sus 10 fotogramas). Su casilla es la de siempre, de 96x96, pero con los pies más
	# abajo (48,84), porque el corte sube por encima de la cabeza. "punta": el final de la vaina (o del mango)
	"katana": {
		"nombre": "Katana", "tipo": "cuerpo", "gesto": "subida", "dano": 20, "ritmo": 1.4, "alcance": 70.0, "arco": 100.0,   # [traducir]
		"empuje": 1.2, "parada": 0.06, "momento": 0.2, "pies": Vector2(48, 84),
		"hoja": preload("res://assets/sprites/conserje-48-katana.tres"),
		"punta": {"s": Vector2(16, -9), "se": Vector2(-16, -13), "e": Vector2(-15, -13), "ne": Vector2(-19, -12),
			"n": Vector2(-14, -9), "no": Vector2(-15, -24), "o": Vector2(17, -11), "so": Vector2(21, -12)},
	},
	"pistola": {
		"nombre": "Pistola", "tipo": "fuego", "dano": 10, "ritmo": 2.5, "alcance": 420.0, "velocidad": 620.0,   # [traducir]
		"perdigones": 1, "abertura": 0.0, "temblor": 0.0, "empuje": 0.8, "cargador": 12, "recarga": 1.1,
		"cartucho": false, "municion": "balas", "pies": Vector2(48, 72),
		"hoja": preload("res://assets/sprites/conserje-48-pistola.tres"),
		"boca": {"s": Vector2(0, -30), "se": Vector2(31, -27), "e": Vector2(33, -35), "ne": Vector2(31, -46),
			"n": Vector2(8, -59), "no": Vector2(-33, -43), "o": Vector2(-35, -37), "so": Vector2(-26, -30)},
	},
	"escopeta": {
		"nombre": "Escopeta", "tipo": "fuego", "dano": 7, "ritmo": 1.0, "alcance": 260.0, "velocidad": 540.0,   # [traducir]
		"perdigones": 5, "abertura": 0.55, "temblor": 0.06, "empuje": 1.2, "cargador": 6, "recarga": 0.45,
		"cartucho": true, "municion": "cartuchos", "pies": Vector2(48, 96),
		"hoja": preload("res://assets/sprites/conserje-48-escopeta.tres"),
		"boca": {"s": Vector2(1, 9), "se": Vector2(26, -20), "e": Vector2(36, -32), "ne": Vector2(27, -48),
			"n": Vector2(12, -66), "no": Vector2(-28, -48), "o": Vector2(-39, -30), "so": Vector2(-35, -8)},
	},
	# (la MP5 hacía 4 por bala hasta el 27 oct: con las recargas, casi lo mismo que la pistola gratis; con 5, 40 de daño
	# por segundo disparando, para que valga sus $40)
	"mp5": {
		"nombre": "MP5", "tipo": "fuego", "dano": 5, "ritmo": 8.0, "alcance": 340.0, "velocidad": 640.0,   # [traducir]
		"perdigones": 1, "abertura": 0.0, "temblor": 0.14, "empuje": 0.3, "cargador": 30, "recarga": 1.8,
		"cartucho": false, "municion": "balas", "pies": Vector2(48, 72),   # (las mismas balas que la pistola)
		"hoja": preload("res://assets/sprites/conserje-48-mp5.tres"),
		"boca": {"s": Vector2(-1, 4), "se": Vector2(32, -23), "e": Vector2(33, -31), "ne": Vector2(27, -42),
			"n": Vector2(7, -61), "no": Vector2(-26, -40), "o": Vector2(-32, -30), "so": Vector2(-29, -21)},
	},
	# la gatling (6 nov): una ametralladora de seis cañones que gira, que Johnny lleva a la cintura con una mano en el asa
	# de arriba y otra en la empuñadura, con una cinta de balas colgando (conserje-48-gatling, de PixelLab). Gasta su
	# propia munición, la cinta de balas ("cinta"). "arranque": al empezar a disparar, los cañones giran ese rato antes
	# de que salga la primera bala (si deja de disparar, vuelven a pararse). "lenta": mientras dispara, Johnny anda a
	# esa parte de su velocidad. "sin_patada": disparando andando, el dibujo no se va hacia atrás (johnny.gd, patada).
	# "fogonazo": usa el de la MP5 (fogonazo.gd)
	"gatling": {
		"nombre": "Gatling", "tipo": "fuego", "dano": 6, "ritmo": 12.0, "alcance": 380.0, "velocidad": 660.0,   # [traducir]
		"perdigones": 1, "abertura": 0.0, "temblor": 0.18, "empuje": 0.3, "cargador": 100, "recarga": 3.0,
		"cartucho": false, "municion": "cinta", "arranque": 0.5, "lenta": 0.55, "sin_patada": true, "fogonazo": "mp5",
		"pies": Vector2(48, 72),
		"hoja": preload("res://assets/sprites/conserje-48-gatling.tres"),
		"boca": {"s": Vector2(-1, 10), "se": Vector2(32, -17), "e": Vector2(42, -14), "ne": Vector2(32, -25),
			"n": Vector2(-14, -55), "no": Vector2(-40, -29), "o": Vector2(-38, -16), "so": Vector2(-41, -16)},
	},
	# el lanzagranadas (6 nov): un lanzagranadas negro de tambor de seis que Johnny apunta al pecho, con la culata al
	# hombro y una mano en cada empuñadura (conserje-48-lanzagranadas, de PixelLab). Gasta su propia munición, las
	# granadas de 40 mm ("granadas_40"). "granada": no dispara balas, sino una granada que vuela despacio y revienta al
	# tocar a un zombi, una pared o al llegar a su alcance (granada_40.gd), con la onda de la granada de mano: "dano" es
	# el de la explosión, en área (Lanzables.GRANADA), y a Johnny le hace como mucho Lanzables.DANO_JOHNNY si le pilla.
	# Se recarga de una en una, como la escopeta ("cartucho"). "fogonazo": usa el de la escopeta (fogonazo.gd)
	"lanzagranadas": {
		"nombre": "Lanzagranadas", "tipo": "fuego", "dano": 80, "ritmo": 1.0, "alcance": 360.0, "velocidad": 420.0,   # [traducir]
		"perdigones": 1, "abertura": 0.0, "temblor": 0.03, "empuje": 1.0, "cargador": 6, "recarga": 0.6,
		"cartucho": true, "municion": "granadas_40", "granada": true, "fogonazo": "escopeta",
		"pies": Vector2(48, 72),
		"hoja": preload("res://assets/sprites/conserje-48-lanzagranadas.tres"),
		"boca": {"s": Vector2(13, 8), "se": Vector2(34, -18), "e": Vector2(35, -31), "ne": Vector2(29, -48),
			"n": Vector2(3, -57), "no": Vector2(-41, -44), "o": Vector2(-44, -34), "so": Vector2(-32, -19)},
	},
	# el lanzallamas: no dispara, echa una llamarada continua mientras se ataca (llamarada.gd) que llega a 10 casillas
	# ("alcance" y "velocidad" mandan en lo lejos que llega). No tiene cargador (el de 12 no lo usa): tiene un depósito
	# de "deposito" segundos de fuego que se llena entero con una gasolina de la mochila (en "recarga" segundos; las
	# balas no le valen). Su daño es por segundo (era 60 y se bajó a la mitad, 25 oct), y empuja cada medio segundo.
	# Johnny lleva dos bombonas rojas a la espalda y una manguera hasta el tubo (conserje-48-lanzallamas; la llama la
	# pinta el juego) y echa el fuego en la postura quieta de su hoja (la de apuntar, con el piloto encendido); la
	# casilla es la de siempre, de 96x96 con los pies en 48,72. La boca es el centro del agujero del tubo en esa postura
	# (justo debajo de la llamita del piloto que trae pintada), medida en la hoja
	"lanzallamas": {
		"nombre": "Lanzallamas", "tipo": "fuego", "dano": 30, "ritmo": 2.5, "alcance": 320.0, "velocidad": 620.0,   # [traducir]
		"perdigones": 1, "abertura": 0.0, "temblor": 0.0, "empuje": 0.5, "cargador": 12, "recarga": 1.5,
		"cartucho": false, "deposito": 8.0, "relleno": "gasolina", "efecto": "llama", "pies": Vector2(48, 72),
		"hoja": preload("res://assets/sprites/conserje-48-lanzallamas.tres"),
		# (9 nov: el centro del agujero del tubo, debajo de la llamita del piloto que trae pintada; antes se medía en la
		# punta de esa llamita y el fuego salía por encima del tubo, sobre todo en las diagonales de arriba)
		"boca": {"s": Vector2(1, -1), "se": Vector2(23, -11), "e": Vector2(25, -20), "ne": Vector2(23, -33),
			"n": Vector2(8.5, -45), "no": Vector2(-23.5, -33), "o": Vector2(-25, -19.5), "so": Vector2(-24, -11)},
		"cano": CANO_LANZALLAMAS,
	},
	# el desintegrador (en el juego, «Lanza ácido»; por dentro, el id, sus dibujos y el guardado siguen siéndolo): un
	# lanzallamas de ácido. Como el lanzallamas, no dispara: echa un chorro continuo de ácido mientras se ataca
	# (llamarada.gd, con su efecto "acido") que llega a 10 casillas, con un depósito de "deposito" segundos que se llena
	# entero en "recarga" segundos con un bidón de ácido de la mochila (los suelta el gordo); su daño es por segundo,
	# empuja cada medio segundo y, en vez de prenderlos, deja a los zombis la herida de ácido. Su hoja
	# (conserje-48-desintegrador) es la del lanzallamas con las dos bombonas de la espalda en verde ácido y sin la
	# llamita del piloto (tools/hoja_lanza_acido.py), que trae dónde está la punta del tubo en cada dibujo de reposo, de
	# donde cuelga la gota de ácido (goteo.gd); la casilla es la de siempre, de 96x96 con los pies en 48,72. La boca es
	# la punta del tubo de la postura quieta (el píxel del dibujo que más sale hacia donde apunta), medida en la hoja
	"desintegrador": {
		"nombre": "Lanza ácido", "tipo": "fuego", "dano": 30, "ritmo": 2.5, "alcance": 320.0, "velocidad": 620.0,   # [traducir]
		"perdigones": 1, "abertura": 0.0, "temblor": 0.0, "empuje": 0.5, "cargador": 12, "recarga": 1.5,
		"cartucho": false, "deposito": 8.0, "relleno": "bidon_acido", "efecto": "acido", "pies": Vector2(48, 72),
		"hoja": preload("res://assets/sprites/conserje-48-desintegrador.tres"),
		"boca": {"s": Vector2(1, 0), "se": Vector2(24, -11), "e": Vector2(26, -20), "ne": Vector2(24, -33),
			"n": Vector2(9, -45), "no": Vector2(-24, -33), "o": Vector2(-26, -20), "so": Vector2(-25, -11)},
		"cano": CANO_LANZALLAMAS,
	},
	# el lanza rayos: un arma de tamaño escopeta, blanca y gris con una franja de luz celeste en el costado, que Johnny
	# lleva a dos manos (conserje-48-lanza-rayos; antes era un táser pequeño que disparaba chispas sueltas, y desde el
	# 26 oct echa un rayo continuo, como el lanzallamas y el lanza ácido; el id sigue siendo "pistola_electrica"). No
	# dispara: mientras se ataca sale un rayo celeste en zigzag de la punta (llamarada.gd, con su efecto "rayo") que llega
	# a 8 casillas, con un depósito de "deposito" segundos que se llena entero en "recarga" segundos con una batería de
	# la mochila; su daño es por segundo, sin empuje: aturde a los zombis que toca y la descarga salta de cada uno a
	# 1 + "saltos" zombis más, con medio daño. Su hoja se monta con tools/hoja_lanza_rayos.py: la casilla es de 96x104,
	# con los pies en 48,80, y echa el rayo en la postura quieta (de frente la lleva vertical con la boca al suelo y de
	# espaldas vertical sobre el hombro, para que el rayo salga hacia donde Johnny mira). La boca NO sale de arma.py: es
	# la punta del arma de cada postura quieta, medida en la hoja
	# el lanza hielo (15 nov): no dispara: mientras se ataca echa una nube de congelación (llamarada.gd, con su efecto
	# "hielo") que llega a 9 casillas, con un depósito de "deposito" segundos que se llena entero en "recarga" segundos
	# con una bombona de nitrógeno de la mochila. No hace daño ni empuja (16 nov, el dueño: para que no sea otro
	# lanzallamas): lo suyo es congelar, y luego se remata con otra arma. El zombi al que le da se va poniendo azul y más
	# lento y, tras "congela" segundos de nube (se le pasa poco a poco si deja de darle), se queda congelado "congelado"
	# segundos (zombi.gd, enfriar y congelar). Su hoja (conserje-48-lanza-hielo) es la del lanzallamas con las bombonas de la espalda en
	# blanco y azul hielo y sin la llamita del piloto (tools/hoja_lanza_hielo.py, que hace lo mismo que la del lanza ácido
	# y apunta también dónde está la punta del tubo, de donde cae el vaho frío, goteo.gd). La boca, la del lanza ácido
	"lanza_hielo": {
		"nombre": "Lanza hielo", "tipo": "fuego", "dano": 0, "ritmo": 2.5, "alcance": 288.0, "velocidad": 620.0,   # [traducir]
		"perdigones": 1, "abertura": 0.0, "temblor": 0.0, "empuje": 0.0, "cargador": 12, "recarga": 1.5,
		"cartucho": false, "deposito": 8.0, "relleno": "nitrogeno", "efecto": "hielo", "congela": 1.5, "congelado": 4.0,
		"pies": Vector2(48, 72),
		"hoja": preload("res://assets/sprites/conserje-48-lanza-hielo.tres"),
		"boca": {"s": Vector2(1, 0), "se": Vector2(24, -11), "e": Vector2(26, -20), "ne": Vector2(24, -33),
			"n": Vector2(9, -45), "no": Vector2(-24, -33), "o": Vector2(-26, -20), "so": Vector2(-25, -11)},
		"cano": CANO_LANZALLAMAS,
	},
	"pistola_electrica": {
		"nombre": "Lanza rayos", "tipo": "fuego", "dano": 25, "ritmo": 2.5, "alcance": 256.0, "velocidad": 620.0,   # [traducir]
		"perdigones": 1, "abertura": 0.0, "temblor": 0.0, "empuje": 0.0, "cargador": 12, "recarga": 1.5,
		"cartucho": false, "deposito": 8.0, "relleno": "bateria", "efecto": "rayo", "saltos": 0, "pies": Vector2(48, 80),
		"hoja": preload("res://assets/sprites/conserje-48-lanza-rayos.tres"),
		"boca": {"s": Vector2(-3, 3), "se": Vector2(21, -18), "e": Vector2(26, -30), "ne": Vector2(21, -39),
			"n": Vector2(3, -70), "no": Vector2(-22, -39), "o": Vector2(-26, -30), "so": Vector2(-22, -18)},
		"cano": CANO_LANZA_RAYOS,
	},
}


# Cómo se dice cada tipo de arma en las fichas («Cuerpo a cuerpo · En la mano»); para enseñarlo, tipo_nombre(), que lo traduce
# [traducir]
const HUECOS := {"cuerpo": "Cuerpo a cuerpo", "fuego": "A distancia"}
# [/traducir]


static func tipo_nombre(tipo: String) -> String:
	return Idioma.t(HUECOS[tipo])


# El color de una calidad (el borde de las casillas)
static func color(calidad: int) -> Color:
	return CALIDADES[clampi(calidad, 0, CALIDADES.size() - 1)].color


static var _trazas := {}


# Los 5 tonos de la trazadora de una bala y del tajo de un golpe de esa calidad, de la punta a la cola: del casi blanco
# al color de la calidad y de ahí a uno oscuro (hechos del color de la calidad; la Épica, la morada de siempre)
static func traza(calidad: int) -> Array:
	var q := clampi(calidad, 0, CALIDADES.size() - 1)
	if not _trazas.has(q):
		var c := color(q)
		_trazas[q] = [Color.from_hsv(c.h, c.s * 0.1, 1.0), Color.from_hsv(c.h, c.s * 0.5, 1.0), c,
			Color.from_hsv(c.h, minf(1.0, c.s + 0.1), c.v * 0.85), Color.from_hsv(c.h, minf(1.0, c.s + 0.18), c.v * 0.57)]
	return _trazas[q]


# Cómo se dice una calidad («Rara»), en el idioma del jugador
static func calidad_nombre(calidad: int) -> String:
	return Idioma.t(CALIDADES[clampi(calidad, 0, CALIDADES.size() - 1)].nombre)


# Cómo se dice un arma (o un arrojable: su id de Lanzables.DATOS) con su calidad: «Bate» o «Bate (Rara)», en el idioma del
# jugador. Para el nombre solo, sin calidad, también vale Objetos.nombre(id)
static func nombre(id: String, calidad := 0) -> String:
	var base: String = Objetos.nombre(id) if DATOS.has(id) or id == "" else Lanzables.uno(id)
	return base if calidad <= 0 else "%s (%s)" % [base, calidad_nombre(calidad)]

# Lo que llena las armas que tienen "relleno" (un objeto de la mochila): cómo se dice uno («una gasolina», con su artículo;
# en la tienda de armas y en la sala de pruebas de armas; relleno_uno() lo traduce). Su nombre y su icono, los de cualquier
# objeto; su aviso cuando ya no queda, en MUNICION
# [traducir]
const RELLENOS := {
	"gasolina": {"uno": "una gasolina"},
	"bidon_acido": {"uno": "un bidón de ácido"},
	"bateria": {"uno": "una batería"},
	"nitrogeno": {"uno": "una bombona de nitrógeno"},
}
# [/traducir]


static func relleno_uno(relleno: String) -> String:
	return Idioma.t(RELLENOS[relleno].uno)


# La munición, por tipos (parte 2 del inventario nuevo): cada arma a distancia gasta la de su "municion" (las de
# "relleno", lo que las llena), y la comparten todas las que gastan la misma (la MP5 gasta las balas de la pistola).
# Johnny la lleva en HUECOS_MUNICION huecos y en cada uno caben "hueco" (dos cargadores; si lleva más, ese tipo ocupa
# otro hueco): con todos llenos ya no coge más. "sin": el aviso cuando se le acaba; "para": las armas que la gastan
# (en el inventario). La gasolina, el bidón de ácido y la batería son además objetos (objetos.gd): van en la mochila de
# la partida, pero no ocupan casilla de la mochila, sino de la munición. Las pilas del lanza rayos se quitaron
# del juego el 25 oct: ahora gasta baterías. Para enseñar sus textos ("nombre", "sin" y "para"): municion_nombre(),
# municion_sin() y municion_para(), que los traducen
# [traducir]
const MUNICION := {
	"balas": {"nombre": "Balas de pistola", "icono": "municion-pistola", "hueco": 24, "sin": "¡Sin balas!", "para": "la pistola y la MP5"},
	"cartuchos": {"nombre": "Cartuchos", "icono": "municion-escopeta", "hueco": 12, "sin": "¡Sin cartuchos!", "para": "la escopeta"},
	"cinta": {"nombre": "Cinta de balas", "icono": "municion-gatling", "hueco": 200, "sin": "¡Sin cinta de balas!", "para": "la gatling"},
	"granadas_40": {"nombre": "Granadas de 40 mm", "icono": "municion-lanzagranadas", "hueco": 12, "sin": "¡Sin granadas!",
		"para": "el lanzagranadas"},
	"gasolina": {"nombre": "Gasolina", "icono": "obj-gasolina", "hueco": 3, "sin": "¡Sin gasolina!", "para": "el lanzallamas"},
	"bidon_acido": {"nombre": "Bidón de ácido", "icono": "obj-bidon_acido", "hueco": 3, "sin": "¡Sin ácido!",
		"para": "el lanza ácido"},
	"bateria": {"nombre": "Batería", "icono": "obj-bateria", "hueco": 3, "sin": "¡Sin batería!", "para": "el lanza rayos"},
	"nitrogeno": {"nombre": "Bombona de nitrógeno", "icono": "obj-nitrogeno", "hueco": 3, "sin": "¡Sin nitrógeno!",
		"para": "el lanza hielo"},
}
# [/traducir]
const HUECOS_MUNICION := 8


# El nombre de un tipo de munición («Balas de pistola»), el aviso de que se acaba («¡Sin balas!») y las armas que la gastan
# («la pistola y la MP5», con su artículo: cada una es una frase entera), en el idioma del jugador
static func municion_nombre(tipo: String) -> String:
	return Idioma.t(MUNICION[tipo].nombre)


static func municion_sin(tipo: String) -> String:
	return Idioma.t(MUNICION[tipo].sin)


static func municion_para(tipo: String) -> String:
	return Idioma.t(MUNICION[tipo].para)


# El tipo de munición que gasta un arma (MUNICION): las de "relleno", lo que las llena ("" las de cuerpo a cuerpo)
static func municion(id: String) -> String:
	var w := datos(id)
	return w.get("relleno", w.get("municion", ""))


# Los datos de un arma por su id (DATOS)
static func datos(id: String) -> Dictionary:
	return DATOS[id] if id != "" else SIN_FUEGO
