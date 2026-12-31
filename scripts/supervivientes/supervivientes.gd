# El superviviente de la partida (src/superviviente.js del JS). En cada partida sale uno de los de su edificio que
# aún no viven en las viviendas, en una planta al azar (nunca la última): en los Apartamentos, uno de
# los tres de siempre, escondido en el baño de un apartamento; en el centro comercial, uno de sus tres, en la
# trastienda de su tienda (el ferretero en el almacén de la ferretería...). Siempre con la puerta
# cerrada y sin zombis dentro (lo guarda planta.gd, que pone su tienda en su planta: Planta.tienda_fija). Grita "¡Socorro!" y da golpes de
# vez en cuando para que se sepa dónde está (más flojo desde el pasillo); hay una flecha en el borde de la
# pantalla (a oscuras, con el apagón, se queda encima de su puerta) y un "!" en el minimapa. Al limpiar el piso se abre
# la puerta del baño y, al arrimarse, se une al equipo.
#
# La horda: al ir a salir del piso con él, la puerta de entrada se cierra de golpe. Él se pone a forzar la
# cerradura (1 minuto de trabajo, M40) mientras entran zombis por las habitaciones, cada vez más y peores. Si Johnny
# se aleja de él, van a por él; si lo tumban, la cerradura no avanza hasta que Johnny lo levanta (quedarse a su
# lado). Va diciendo cómo lo lleva y, a mitad, suelta dos cajas de munición (hasta el 15 nov, también un molotov y una
# granada). Arriba, la barra y la cuenta atrás.
#
# Al ganar con él en el equipo se viene a vivir a las viviendas (Guardado: rescatados) y ya no vuelve a salir. Las
# viviendas (mapa/viviendas.gd) son un pasillo detrás de la puerta de la derecha de la sala de mantenimiento, con una
# habitación para cada uno: los rescatados esperan cada uno en la suya ("casa", Viviendas.casa), con lo suyo (las
# cámaras del técnico...: "mejora", que llega con el rescate propio de cada uno), y las de los que faltan siguen
# cerradas. Desde el 16 nov (M124), para que uno te acompañe hay que ponerse delante y pulsar la E con su comida favorita
# ("comida", en Objetos.COMIDAS) en la mochila o en el baúl: se la come y empieza la partida siguiente en el equipo
# (Guardado: acompanante; al acabarla, ganes o caigas, vuelve a su trastero: partida.gd). Sin ella dice «ESTOY MUY
# DÉBIL» en blanco. Solo uno a la vez. Antes bastaba con arrimarse y se quedaba para siempre.
#
# Los del centro comercial se esconden igual, pero cada uno tiene su propio rescate en vez de la horda de siempre
# (docs/historial/CENTRO_COMERCIAL.md, «Supervivientes»): la farmacéutica ("rescate": "escolta"), sin horda, hay que llevarla
# herida hasta las escaleras (escolta.gd); el técnico ("rescate": "averia"), bajar la palanca del cuadro y aguantar
# a oscuras mientras arregla el cable (averia.gd); y el ferretero ("rescate": "barricada"), defender la puerta de
# su almacén mientras quita las tablas (barricada.gd).
#
# Lo monta partida.gd: recoger() antes de cambiar de sitio y al_montar() después.
class_name Supervivientes
extends Node

const PUERTA_BANO := preload("res://scripts/mapa/puerta_bano.gd")

# Los que se pueden rescatar (SURVIVORS de src/config.js y los tres del centro comercial). "edificio": dónde sale (y
# en qué fila de las viviendas vive: los de los Apartamentos arriba, los del centro comercial abajo); "look": los
# colores de su dibujo (persona.gd); "arma": la que lleva en la mano. Los del centro comercial llevan además "tienda"
# y "sala" (dónde se esconde), "gritos" (los suyos) y "mejora" (lo que hace ya rescatado; el ferretero no tiene: el
# dueño quitó su puesto, porque todo sale ya de los zombis). "rescate": si no es la horda de siempre, cuál
# ("escolta": escolta.gd; "averia": averia.gd; "barricada": barricada.gd); "al_abrir": lo que dice al abrirse su puerta.
# "comida": su comida favorita (Objetos.COMIDAS), la que hay que darle en los trasteros para que te acompañe (M124).
# Los textos (nombre, desc, gritos, al_abrir y mejora) están en español, en líneas con la marca de traducir al final
# (docs/IDIOMAS.md): el nombre se enseña con nombre_de() y la desc con desc_de(), que los devuelven ya traducidos; el
# nombre, sin artículo («Técnico»; las frases ponen «el %s», y en inglés "the %s")
const DATOS := {
	"policia": {"id": "policia", "comida": "donut", "edificio": "apartamentos", "color": Color("#6fa8ff"), "arma": "pistola",
		"look": {"skin": Color("#f1c27d"), "hair": Color("#2b2b2b"), "shirt": Color("#3d63c9"), "pants": Color("#22336b"),
			"shoes": Color("#1d1b2c"), "hat": {"kind": "cap", "color": Color("#22336b")}},
		"soy": "¡SOY POLICÍA!",   # [traducir]
		"nombre": "Policía", "desc": "Dispara con su pistola cada 0,8 s",   # [traducir]
		"habilidad": {"tipo": "disparar", "cada": 0.8, "dano": 5, "rafaga": 1}},   # (hasta el 27 oct, cada 1,2 s)
	"medico": {"id": "medico", "comida": "manzana", "edificio": "apartamentos", "color": Color("#80ed99"), "arma": "",
		"look": {"skin": Color("#ffd2a8"), "hair": Color("#c0392b"), "shirt": Color("#ffffff"), "pants": Color("#7fd1c7"),
			"shoes": Color("#3b3550"), "cross": true},
		"soy": "¡SOY MÉDICA!",   # [traducir]
		"nombre": "Médica", "desc": "Te cura 5 cada 6 s y 10 al limpiar cada piso",   # [traducir]
		# (hasta el 27 oct, 3 cada 8 s: 22 de vida por minuto, casi lo mismo que Ajolote con un punto; ahora, 50)
		"habilidad": {"tipo": "curar", "cada": 6.0, "cura": 5, "al_limpiar": 10}},
	"militar": {"id": "militar", "comida": "judias", "edificio": "apartamentos", "color": Color("#c9e265"), "arma": "rifle",
		"look": {"skin": Color("#c68642"), "hair": Color("#3b2a1a"), "shirt": Color("#6b8e23"), "pants": Color("#4b5320"),
			"shoes": Color("#2e2a1f"), "hat": {"kind": "helmet", "color": Color("#556b2f")}},
		"soy": "¡SOY MILITAR!",   # [traducir]
		"nombre": "Militar",   # no-tr: lo traduce nombre_de() con contexto (sin él, «Militar» es la rama de talentos)
		"desc": "Lanza ráfagas de 3 balas cada 2,5 s",   # [traducir]
		"habilidad": {"tipo": "disparar", "cada": 2.5, "dano": 6, "rafaga": 3, "hueco": 0.1}},
	# los del centro comercial (parte 5 del plan; tres por edificio: el dueño quitó a la camarera)
	"ferretero": {"id": "ferretero", "comida": "bocadillo", "edificio": "centro", "color": Color("#ff9a3c"), "arma": "martillo",
		"tienda": "ferreteria", "sala": "almacen",
		"look": {"skin": Color("#d39b6a"), "hair": Color("#6e6e6e"), "shirt": Color("#4a6fa5"), "pants": Color("#3e4a5c"),
			"shoes": Color("#4a3426"), "chaleco": Color("#ff8a1f"), "bigote": true,
			"hat": {"kind": "cap", "color": Color("#3c5a3c"), "chapa": false}},
		"soy": "¡SOY FERRETERO!",   # [traducir]
		"nombre": "Ferretero",   # [traducir]
		"gritos": ["¡Socorro!", "¡Estoy en el almacén!", "¡Aquí dentro!", "¡He atrancado la puerta!", "¡Que alguien me oiga!"],   # [traducir]
		"rescate": "barricada", "al_abrir": "¡Fuera tablas! Gracias, chaval. Vámonos de aquí",   # [traducir]
		"desc": "Va a por los durmientes que ve y les da martillazos (8 de daño)",   # [traducir]
		"habilidad": {"tipo": "golpear", "cada": 0.9, "dano": 8, "alcance": 80.0}},   # (alcance: lo cerca que tiene que estar para pegar)
	"farmaceutica": {"id": "farmaceutica", "comida": "yogur", "edificio": "centro", "color": Color("#3ddc84"), "arma": "",
		"tienda": "farmacia", "sala": "rebotica",
		"look": {"skin": Color("#f1c9a5"), "hair": Color("#2b1d14"), "shirt": Color("#f4f6f8"), "pants": Color("#55606e"),
			"shoes": Color("#3b3550"), "bata": Color("#8fd3e8"), "cross": true, "cross_color": Color("#2fbf5b"),
			"peinado": "moño"},   # no-tr (un id: el peinado, persona.gd)
		"soy": "¡SOY FARMACÉUTICA!",   # [traducir]
		"nombre": "Farmacéutica",   # [traducir]
		"gritos": ["¡Socorro!", "¡Estoy en la rebotica!", "¡Estoy herida!", "¡Ayuda, por favor!", "¡Aquí detrás!"],   # [traducir]
		"rescate": "escolta", "al_abrir": "¡Me han mordido la pierna! No puedo correr",   # [traducir]
		"desc": "Los charcos de veneno y ácido te hacen la mitad",   # [traducir]
		"habilidad": {"tipo": "charcos", "cada": 1.0, "parte": 0.5},
		"mejora": "Cada partida empiezas con un botiquín en la mochila"},   # [traducir]
	"tecnico": {"id": "tecnico", "comida": "energetica", "edificio": "centro", "color": Color("#4fe3ff"), "arma": "",
		"tienda": "electronica", "sala": "almacen",
		"look": {"skin": Color("#8d5524"), "hair": Color("#1a1a1a"), "shirt": Color("#2a3f6b"), "pants": Color("#3a3f4b"),
			"shoes": Color("#22222a"), "cascos": Color("#e04848"), "tarjeta": true, "aparato": true},
		"soy": "¡SOY TÉCNICO!",   # [traducir]
		"nombre": "Técnico",   # [traducir]
		"gritos": ["¡Socorro!", "¡Estoy en el almacén!", "¡No toquéis el agua!", "¡Aquí dentro!", "¡Que alguien me saque!"],   # [traducir]
		"rescate": "averia", "al_abrir": "¡Gracias! Antes de irnos tengo que arreglar ese cable pelado",   # [traducir]
		"desc": "Cada 3 s, una descarga deja quieto 1,5 s al durmiente más cercano",   # [traducir]
		"habilidad": {"tipo": "aturdir", "cada": 3.0, "segundos": 1.5, "alcance": 260.0},   # (hasta el 27 oct, 1 s cada 4)
		"mejora": "Arregla las cámaras de seguridad: el minimapa enseña los durmientes"},   # [traducir]
	# los de Torre Velaria (parte 7 del plan; viven al final del pasillo de las viviendas: Viviendas.TORRE). El
	# informático joven (id "programador": "informatico" es el minijefe del centro de datos), el que hacía las prácticas
	# con el becario: encerrado en la Sala de servidores, con la tropa de élite de Velaria delante; la hace mutar con el
	# mutágeno del laboratorio y hay que acabar con ella (hackeo.gd; 31 dic, el dueño). Con él cerca, el teclado de la sala del jefe se abre sin código (partida.gd);
	# ya rescatado, la tienda del ordenador es un 15 % más barata (precio).
	# (en la partida desde el 31 dic, el dueño: su sala sale en su planta; ya rescatado, a sorteo con las demás, Planta.sueltas)
	"programador": {"id": "programador", "comida": "pizza", "edificio": "torre", "color": Color("#b48cff"), "arma": "",
		"tienda": "servidores", "sala": "programacion",
		"look": {"skin": Color("#e0b48a"), "hair": Color("#3a2618"), "shirt": Color("#8a8f99"), "pants": Color("#33405c"),
			"shoes": Color("#e8e8e8"), "tarjeta": true},
		"soy": "¡SOY INFORMÁTICO!",   # [traducir]
		"nombre": "Informático joven",   # [traducir]
		"rescate": "hackeo", "al_abrir": "¡Qué bien limpias! Me voy contigo",   # [traducir]
		"desc": "Lanza un dron que atrae a los durmientes hasta que lo destruyen",   # [traducir]
		# (dron.gd; 31 dic, el dueño: antes dejaba quieto a uno 1 s cada 4. "cada": desde que se rompe uno hasta que saca otro)
		"habilidad": {"tipo": "dron", "cada": 20.0, "vida": 60, "dura": 8.0, "atrae": 360.0},
		"mejora": "Precio de empleado: la tienda del ordenador, un 15 % más barata"},   # [traducir]
	# la limpiadora de noche (otra como Johnny): encerrada en el cuarto de la limpieza de su sala. Su
	# rescate, desde el 31 dic (idea del dueño), en la Zona de residuos: acabar con la masa de mutágeno que aporrea su puerta (masa_residuos.gd). Ya rescatada, le arregla la fregona a Johnny
	# (barre más ancho: FREGONA_ANCHA); si te acompaña, tira lejía a los durmientes (lejia.gd). En la partida desde
	# el 31 dic (el dueño): su sala sale en su planta; ya rescatada, a sorteo con las demás (Planta.sueltas). Su cuarto era el aseo de Recursos Humanos, que se quitó con los demás departamentos
	"limpiadora": {"id": "limpiadora", "comida": "cafe", "edificio": "torre", "color": Color("#7fb8ff"), "arma": "",
		"tienda": "vertedero", "sala": "utiles", "rescate": "masa",   # (masa_residuos.gd)
		"look": {"skin": Color("#c99a72"), "hair": Color("#2b211c"), "shirt": Color("#8fb8e0"), "pants": Color("#5a5f6a"),
			"shoes": Color("#22222a"), "peinado": "moño"},   # no-tr (un id: el peinado, persona.gd)
		"soy": "¡SOY LIMPIADORA!",   # [traducir]
		"nombre": "Limpiadora de noche",   # [traducir]
		"gritos": ["¡Socorro!", "¡Aquí dentro!", "¡Va a tirar la puerta!", "¡Yo solo venía a tirar la basura!"],   # [traducir]
		"al_abrir": "¡Qué asco! ¿Y ahora quién friega todo esto?",   # [traducir]
		"desc": "Tira lejía a tres durmientes: les haces un 50 % más de daño hasta que mueren",   # [traducir]
		"habilidad": {"tipo": "lejia", "cada": 12.0, "alcance": 260.0, "cuantos": 3},
		"mejora": "Te arregla la fregona: el fregonazo barre más ancho"},   # [traducir]
	# la secretaria (id "recepcionista", que es lo que era hasta el 31 dic: detrás del mostrador del vestíbulo, tornos.gd, ya sin usar): muerta de
	# miedo, se esconde en una sala distinta de cada piso y hay que perseguirla por los cuatro (huida.gd; idea del dueño). Si te acompaña,
	# las armas no gastan durabilidad en esa partida (Armas.sin_gasto). Ya rescatada, al llegar a cada planta dice dónde está lo que
	# abre la sala del jefe (pista). En la partida desde el 31 dic (el dueño); ya rescatada, Recursos Humanos entra en el sorteo (Planta.sueltas)
	"recepcionista": {"id": "recepcionista", "comida": "ensalada", "edificio": "torre", "color": Color("#ff8ac8"), "arma": "",
		"tienda": "rrhh", "sala": "ventanilla", "rescate": "huida",
		"look": {"skin": Color("#f1c9a5"), "hair": Color("#1a1a1a"), "shirt": Color("#24305e"), "pants": Color("#24305e"),
			"shoes": Color("#1d1b2c"), "tarjeta": true},
		"soy": "¡SOY SECRETARIA!",   # [traducir]
		"nombre": "Secretaria",   # [traducir]
		"gritos": ["¡Socorro!", "¡Que alguien me ayude!", "¡Dejadme en paz!", "¡No me comáis!"],   # [traducir]
		"al_abrir": "Has limpiado cuatro pisos por mí… Me voy contigo",   # [traducir]
		"desc": "Lleva el inventario al día: tus armas no gastan durabilidad en esta partida",   # [traducir]
		"habilidad": {"tipo": "durabilidad", "cada": 1.0},
		"mejora": "Al llegar a cada planta, te dice dónde está lo que abre la sala del jefe"},   # [traducir]
}
const DESCUENTO := 0.85   # el precio de empleado del informático joven
const FREGONA_ANCHA := 200.0 / 140.0   # la fregona arreglada por la limpiadora de noche: barre 200° en vez de 140° (johnny.gd)
const MAX_EQUIPO := 4

# (lo que dice al entrar Johnny en su baño, ya abierto)
const NO_ME_DEJES := "¡NO ME DEJES AQUÍ!"   # [traducir]
# Lo que cuenta de su vida cada vecino de los trasteros al hablar con él (17 nov, los escribió Claude y los aprobó el
# dueño; antes, sin su comida, solo la pedía: «¿No tendrás por ahí un dónut?»). Siempre sale su comida favorita
# ("comida" en DATOS) entre dos asteriscos: esa palabra sale en amarillo (vida_de), para que se vea qué le gusta. Cada
# idioma pone los asteriscos alrededor de su palabra, como le toque decirla
# [traducir]
const VIDAS := {
	"policia": "Veinte años patrullando este barrio, y cada noche paraba en la misma pastelería de la esquina. El dueño me guardaba el último *dónut* glaseado aunque fueran las tantas. La pastelería ya no está… pero las ganas de dónut, sí.",
	"medico": "En el hospital comía de pie, entre guardia y guardia: una *manzana* en el bolsillo de la bata y a correr. Dicen que una manzana al día aleja al médico… y aquí me tienes.",
	"militar": "En las maniobras nos daban *latas de judías* frías, y yo era el único que repetía. Mis compañeros se reían de mí. Ahora daría lo que fuera por volver a oírlos.",
	"ferretero": "Treinta años abriendo la ferretería a las ocho, con mi *bocadillo de chorizo* envuelto en papel de plata para el almuerzo. Con eso aguanto hasta la hora de cerrar… y hasta clavar tablas contra zombis.",
	"farmaceutica": "La farmacia era de mi abuela, y al salir del colegio siempre me daba un *yogur de fresa*. Todavía me sabe a las tardes en la rebotica, contando pastillas con ella.",
	"tecnico": "En la tienda de electrónica hacía turnos de doce horas arreglando móviles. Sin una *bebida energética* no soy persona: se me cruzan los cables, y no precisamente los del trabajo.",
	"programador": "Hacía las prácticas en Velaria con el becario. Las noches de entrega pedíamos pizza y nos la repartíamos encima del teclado. Él siempre me dejaba la mejor *porción de pizza*, la del medio.",
	"limpiadora": "Llevo quince años limpiando esta torre de noche. Mi *termo de café* es lo único que no me ha fallado en ningún turno. Tú también eres de la limpieza, chico: ya sabes lo largas que se hacen las noches.",
	"recepcionista": "Ocho horas sonriendo detrás de la ventanilla y veinte minutos para comerme la *ensalada* a escondidas. Mi jefe decía que Recursos Humanos tenía que oler a perfume, no a vinagreta.",
}
# [/traducir]
const ZONA_USAR := preload("res://scripts/mapa/zona_usar.gd")
const ATASCO := preload("res://scripts/peligros/atasco.gd")   # la puerta del almacén de la electrónica, atascada por el cortocircuito
const EXCLAMACION := preload("res://scripts/mapa/exclamacion.gd")   # el «!» encima de su puerta, en el pasillo
# Lo que grita desde dentro del baño, y cada cuánto (segundos, al azar entre los dos)
const GRITOS := ["¡Socorro!", "¡Aquí dentro!", "¡Ayuda, por favor!", "¡Que alguien me saque!", "¡Estoy en el baño!"]   # [traducir]
const CADA := [2.2, 3.4]
const OSCURO := 0.9   # de esta oscuridad para arriba (Luz.nivel: el apagón y la tienda de electrónica sin corriente; un piso normal, no) su puerta no se ve
# Lo que dice si le dan con Johnny lejos (en la horda y en la escolta de la farmacéutica)
# (también en la escolta y el evento de la farmacia)
const LLAMADAS := ["¡Johnny, vuelve!", "¡No me dejes aquí!", "¡Que me comen!"]   # [traducir]

# La horda: un minuto corto pero muy lleno (M40, 3 nov: antes eran 2 minutos y unos 107 zombis; ahora unos 150)
const HORDA := {
	"dura": 60.0,      # segundos de trabajo para abrir la puerta (no cuentan mientras está caído)
	"tope": 75,        # zombis a la vez, como mucho (cuentan también los dormidos del piso: unos 27, desde M19)
	"levantar": 2.0,   # segundos al lado del superviviente caído para levantarlo
	"lejos": 300.0,    # si Johnny está más lejos que esto de él, los zombis van a por él
	"cada": [3.0, 1.5],  # segundos entre grupo y grupo, al principio y al final
	"grupo": [4, 8],   # zombis por grupo, al principio y al final
	"empieza": 190.0,  # a qué distancia de la puerta de entrada se cierra de golpe
	"tramo": 20.0,     # cada cuántos segundos de cerradura cambian los tipos (TIPOS)
}
# Qué zombis entran en cada tramo de 20 s: normales con algún lento, luego rápidos y al final también explosivos
const TIPOS := [
	["lento", "normal", "normal", "normal"],
	["normal", "normal", "rapido", "rapido"],
	["normal", "rapido", "rapido", "explosivo", "explosivo", "lento"],
]
# Lo que grita según los segundos de cerradura hechos (no cuentan mientras está caído): a los 15, a los 30 y a los 45 s. Sale
# como el «¡¡¡LA LLAVE!!!» de Johnny (gritar: letra de 32, amarilla, que sube y se apaga)
# [traducir]
const FRASES := [
	[15.0, "¡YA FALTA POCO!"],
	[30.0, "¡MALDITA PUERTA!"],
	[45.0, "¡CASI LO TENGO!"],
]
const FRASE_INICIO := "¡PROTÉGEME, ABRIRÉ LA PUERTA!"   # (al cerrarse la puerta: empieza la horda)
const FRASE_FINAL := "¡LO CONSEGUÍ, VÁMONOS!"
const LLAMADA := "¡JOHNNY, VUELVE!"   # (la horda, si le dan con Johnny lejos)
const FRASE_AYUDA := "¡AYÚDAME!"   # (al caer herido)
# Por dónde entra cada grupo (en las tiendas, también por sus habitaciones; en español: sale con Idioma.t, también
# en barricada.gd)
const POR := {"salon": "el salón", "cocina": "la cocina", "dormitorio": "el dormitorio", "bano": "el baño", "pasillo": "el pasillo",
	"tienda": "la tienda", "almacen": "el almacén", "camara": "la cámara", "taller": "el taller",
	"taquillas": "las taquillas", "probadores": "los probadores", "rebotica": "la rebotica"}
# [/traducir]


# El nombre de un superviviente (sus datos, los de DATOS), ya traducido: sin artículo y con mayúscula («Técnico» →
# "Technician"; las frases ponen «el %s» / "the %s"). El del militar lleva contexto: sin él, «Militar» es la rama de
# talentos (talentos.gd), que en inglés se dice de otra manera
static func nombre_de(def: Dictionary) -> String:
	if def.get("id", "") == "militar":
		return Idioma.t("Militar", "superviviente")
	return Idioma.t(def.get("nombre", ""))


# De quién es la comida favorita "comida" (Objetos.COMIDAS): su nombre, ya traducido
static func de_comida(comida: String) -> String:
	for def in DATOS.values():
		if def.get("comida", "") == comida:
			return nombre_de(def)
	return ""


# Lo que hace en el equipo, ya traducido
static func desc_de(def: Dictionary) -> String:
	return Idioma.t(def.get("desc", ""))


# Lo que cuenta de su vida en los trasteros (VIDAS), ya traducido y en BBCode: lo que va entre asteriscos, su comida
# favorita, en amarillo
static func vida_de(def: Dictionary) -> String:
	var trozos := Idioma.t(VIDAS.get(def.get("id", ""), "")).split("*")
	var t := ""
	for i in trozos.size():
		t += ("[color=#%s]%s[/color]" % [Tema.AMARILLO.to_html(false), trozos[i]]) if i % 2 == 1 else trozos[i]
	return t

var partida: Node
var johnny: Node2D
var rescate := {}          # {def, planta, rescatado, amigo, sitio, horda_hecha} o vacío si no queda a quién salvar
var equipo: Array = []     # los Aliado que siguen a Johnny
var npc: Aliado = null     # el superviviente en su baño (mientras se está en su apartamento)
var puerta: Node2D = null  # y la puerta del baño
var charla: Tutorial = null   # la ventana en la que cuenta su vida un vecino de los trasteros, mientras está abierta (pedir_vecino)
var vecinos: Array = []    # los rescatados de otras partidas, cada uno en su habitación de las viviendas
var barricada := Barricada.new()   # el rescate del ferretero
var socorro_t := 1.0
var sala_socorro := -1
var grito_t := -9.0
var horda := {}
var tiempo := 0.0
var capa: Control          # la flecha del borde y la barra de la horda (en la pantalla)
var escolta := Escolta.new()   # el rescate de la farmacéutica
var averia := Averia.new()     # el del técnico
var hackeo := Hackeo.new()       # el del informático joven
var masa := MasaResiduos.new()   # el de la limpiadora de noche
var tornos := Tornos.new()       # el que tenía la recepcionista (sin usar desde el 31 dic)
var huida := Huida.new()         # y el de ahora, ya secretaria


func preparar(p: Node) -> void:
	partida = p
	johnny = p.johnny
	barricada.sup = self
	add_child(barricada)
	capa = Control.new()
	capa.name = "Superviviente"
	capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.set_anchors_preset(Control.PRESET_FULL_RECT)
	capa.draw.connect(dibujar_capa)
	var pantalla: Node = p.get_node("Pantalla")
	pantalla.add_child(capa)
	pantalla.move_child(capa, p.negro.get_index())   # por debajo del fundido a negro
	escolta.sup = self
	add_child(escolta)
	averia.sup = self
	add_child(averia)
	hackeo.sup = self
	add_child(hackeo)
	masa.sup = self
	add_child(masa)
	tornos.sup = self
	add_child(tornos)
	huida.sup = self
	add_child(huida)


# Al empezar la partida: quién sale y en qué planta (elegirSuperviviente), de los de este edificio. Los que ya
# viven en las viviendas no vuelven a salir; con todos rescatados no hay a quién salvar. Si es uno del
# centro comercial, su tienda tiene que salir en su planta (Planta.tienda_fija). Y el acompañante elegido
# empieza ya en el equipo
func elegir() -> void:
	var s := Guardado.cargar()
	Planta.sueltas = salas_sueltas(s.rescatados)
	# (la recepcionista no sale desde el 6 dic, el dueño: su mostrador era el del vestíbulo, que ya no está; vuelve cuando se
	# decida dónde va con las plantas nuevas de la torre, que se recorren de arriba abajo. Si ya estaba rescatada, sigue igual)
	# (ni los "dormido", que no tienen dónde esconderse: ahora, ninguno)
	var quedan := de_edificio(partida.edificio).filter(func(id): return not id in s.rescatados and not DATOS[id].has("mostrador") and not DATOS[id].get("dormido", false))
	Planta.tienda_fija = {}
	Planta.mostrador_fijo = 0
	Planta.rescate_planta = 0
	if not quedan.is_empty():
		var def: Dictionary = DATOS[quedan[randi() % quedan.size()]]
		# (la recepcionista, siempre en el vestíbulo: la planta 1; los demás, nunca en la planta baja, que solo tiene dos
		# apartamentos: en ella van el científico muerto y la tele de las noticias)
		# (la secretaria empieza en la primera, en Recursos Humanos: huida.gd)
		poner_rescate(def, 1 if def.has("mostrador") or def.get("rescate", "") == "huida" else randi_range(2, Planta.PLANTAS - 1))
	if s.acompanante in s.rescatados and DATOS.has(s.acompanante):
		var a := crear(DATOS[s.acompanante], "equipo")
		a.es_vecino = true
		a.casa = Viviendas.casa(s.acompanante)
		equipo.append(a)
	mirar_durabilidad()


# Lo de la secretaria (31 dic, el dueño): con ella en el equipo, las armas que salen del baúl no gastan partida, y las que ya la habían
# gastado en esta la recuperan (las que se sacaron antes de que viniera)
func mirar_durabilidad() -> void:
	Armas.sin_gasto = equipo.any(func(a): return a.def.habilidad.tipo == "durabilidad")
	if Armas.sin_gasto:
		partida.devolver_partidas()


# Las salas de la torre que solo salían en su rescate y que, con ese superviviente ya en los trasteros, entran en el sorteo
static func salas_sueltas(rescatados: Array) -> Array:
	return DATOS.values().filter(func(d): return d.edificio == "torre" and d.has("tienda") and d.id in rescatados and not d.get("dormido", false)).map(func(d): return d.tienda)


# Los que salen en el edificio "ed" (en el orden de DATOS)
func de_edificio(ed: String) -> Array:
	return DATOS.keys().filter(func(id): return DATOS[id].edificio == ed)


# A quién hay que salvar en esta partida y en qué planta (y, si tiene tienda, que salga en esa planta)
# "escondites": los de la secretaria (huida.gd), al continuar una partida; si no, a sorteo
func poner_rescate(def: Dictionary, num: int, escondites := []) -> void:
	rescate = {"def": def, "planta": num, "rescatado": false, "amigo": null, "sitio": -1, "horda_hecha": false}
	Planta.tienda_fija = {"planta": num, "tienda": def.tienda, "sala": def.sala, "cuarto": def.get("cuarto", "")} \
		if def.has("tienda") else {}
	Planta.mostrador_fijo = num if def.has("mostrador") else 0
	Planta.rescate_planta = num
	if def.get("rescate", "") == "huida":
		if escondites.is_empty():
			escondites = Huida.ESCONDITES.duplicate()
			escondites.shuffle()
		rescate.escondites = escondites
		mover_rescate(num)


# La secretaria pasa a esconderse en la planta "num" (huida.gd)
func mover_rescate(num: int) -> void:
	rescate.planta = num
	Planta.rescate_planta = num
	Planta.tienda_fija = Huida.en(num, rescate.escondites)


# Al generar cada planta: si le toca a esta, se cierra la puerta de su baño (el baño ya lo ha guardado planta.gd)
func nueva_planta() -> void:
	var planta: Dictionary = partida.planta
	var sup: Dictionary = planta.superviviente
	huida.nueva_planta()
	if sup.is_empty():
		return
	sup.activo = not rescate.is_empty() and rescate.planta == planta.num
	if sup.activo:
		sup.puerta.cerrada = true
		socorro_t = 1.0


# ¿Está el superviviente esperando en esta planta? (para la flecha, el minimapa y los gritos)
func hay_sos() -> bool:
	return not rescate.is_empty() and not rescate.rescatado and partida.planta.get("superviviente", {}).get("activo", false)


func encerrado() -> bool:
	return hay_sos() and partida.planta.superviviente.puerta.get("cerrada", false)


func en_horda() -> bool:
	return not horda.is_empty()


# El superviviente rescatado en esta partida, si sigue en el equipo (al ganar, se viene a vivir a las viviendas)
func rescatado_nuevo() -> Dictionary:
	var a = rescate.get("amigo")
	return a.def if a != null and a in equipo else {}


func crear(datos: Dictionary, modo: String) -> Aliado:
	var a := Aliado.new()
	a.johnny = johnny
	a.partida = self.partida
	a.preparar(datos, modo)
	a.herido.connect(al_herir.bind(a))
	return a


# Antes de cambiar de sitio: los del equipo se sacan del mapa viejo (como Johnny) para no perderse con él, y olvidan a
# los zombis de aquí. El encerrado, su puerta si sigue cerrada y los vecinos se quitan: los vuelve a poner al_montar
func recoger() -> void:
	for a in equipo:
		a.presa = null
		a.cazando = false
		a.accion_zombi = null
		if a.get_parent():
			a.get_parent().remove_child(a)
	tornos.soltar()
	huida.recoger()
	if is_instance_valid(npc):
		npc.queue_free()
	if is_instance_valid(puerta) and puerta.abierta == 0.0 and not puerta.abriendo:
		puerta.queue_free()
	for v in vecinos:
		v.queue_free()
	npc = null
	puerta = null
	vecinos = []


# Recién montado el sitio "idx": el equipo, al lado de Johnny; el superviviente en su baño; y en las viviendas, los
# vecinos
func al_montar(idx: int, sitio: Dictionary) -> void:
	var mapa: Node2D = partida.mapa
	Aliado.borrar_huellas()   # el rastro de Johnny era del mapa viejo: la fila se forma de nuevo desde la puerta
	for i in equipo.size():
		var a: Aliado = equipo[i]
		a.idx = i
		mapa.cosas.add_child(a)
		a.position = johnny.position + Vector2(randf_range(-20, 20), randf_range(-20, 20))
	# al llegar al pasillo de la planta en la que hay uno encerrado, la ventana de los supervivientes (16 nov)
	if idx == 0 and hay_sos():
		partida.tutorial("supervivientes")
	if hay_sos() and idx == partida.planta.superviviente.sitio:
		var sup: Dictionary = partida.planta.superviviente
		if sup.has("mostrador"):
			if sup.puerta.cerrada:
				puerta = tornos.montar_persiana()   # la recepcionista, detrás de la persiana del mostrador (tornos.gd)
		elif sup.puerta.cerrada:
			puerta = PUERTA_BANO.new()
			puerta.montar(sup.puerta)
			if rescate.def.get("rescate", "") == "barricada":
				puerta.tablas = Barricada.TABLAS   # el ferretero se ha atrincherado (barricada.gd)
			mapa.cosas.add_child(puerta)
			mapa.rehornear()   # que los zombis no cuenten con pasar por ahí
			# (28 nov) el técnico, en el almacén de la electrónica inundada: su puerta, atascada por el cortocircuito; al cortar la
			# luz se abre (atasco.gd), aunque queden zombis
			ATASCO.poner(puerta, sitio, abrir_escondite.bind(idx))
		npc = crear(rescate.def, "encerrado")
		npc.asustado = not sitio.limpio
		npc.position = sup.pos
		mapa.cosas.add_child(npc)
		sala_socorro = -1
		# su ventana: qué hay que hacer para sacarlo (16 nov: antes lo decían los avisos de abajo, que ya no se ven)
		partida.tutorial("rescate_" + rescate.def.get("rescate", "horda"))
	if hackeo.es_aqui():
		hackeo.montar()
	elif masa.es_aqui():
		masa.montar()
	huida.montar()   # (la cristalera de Recursos Humanos, aunque no esté ella)
	if sitio.tipo == "viviendas":
		colocar_vecinos()
	# en el pasillo, un «!» encima de la puerta de su apartamento (sin gritos ni ruidos): invita a entrar. Uno solo: el
	# mapa del pasillo se guarda al salir y se saca igual al volver, con el «!» que ya tenía (15 nov: se ponía otro cada
	# vez, y cada uno botando a su ritmo se veían varios «!» uno encima de otro)
	var ya_puesta: bool = mapa.cosas.get_node_or_null("ExclamacionSuperviviente") != null   # no-tr
	if idx == 0 and hay_sos() and not partida.planta.superviviente.has("mostrador") and not ya_puesta:
		var p := puerta_del_pasillo()
		if p:
			var marca := EXCLAMACION.new()
			marca.name = "ExclamacionSuperviviente"   # no-tr
			marca.condicion = hay_sos
			marca.position = p.position + Vector2(0, -112.0 if p.salida.dir == "arriba" else -70.0)
			mapa.cosas.add_child(marca)


func _process(delta: float) -> void:
	tiempo += delta
	if capa:
		capa.queue_redraw()


func _physics_process(delta: float) -> void:
	if partida == null or partida.mapa == null or partida.cambiando:
		return
	actualizar_socorro(delta)
	if npc and npc.modo == "encerrado":
		npc.visible = not partida.mapa.oculto(npc.position)
		if partida.planta.superviviente.has("mostrador"):
			tornos.mirar(npc)   # (escondida mientras la persiana siga bajada; al llegar Johnny, la sube)
		if not encerrado() and johnny.vivo and not npc.pidio and rescate.def.get("al_abrir", "") == "" \
				and partida.mapa.zona_en(johnny.position) == partida.planta.superviviente.sala:
			npc.pidio = true   # Johnny entra en su baño, ya abierto: se lo pide (encima de su cabeza)
			npc.decir(Idioma.t(NO_ME_DEJES))
		if not encerrado() and johnny.vivo and johnny.position.distance_to(npc.position) < 60.0 and (not huida.es_el_suyo() or huida.ultimo()):
			unir(npc)
	actualizar_horda(delta)


# ═════════════ Encerrado en el baño ═════════════

# Mientras la puerta sigue cerrada, grita y da golpes. Se le oye solo desde su apartamento (sale de la puerta del baño);
# en el pasillo no se le oye: allí hay un «!» encima de la puerta del piso (al_montar)
func actualizar_socorro(delta: float) -> void:
	if not encerrado() or barricada.activa():
		return   # (el ferretero, quitando la barricada, dice otras cosas: barricada.gd)
	if huida.en_escena:
		return   # (la cristalera: ahí ya grita lo suyo)
	if rescate.def.get("rescate", "") == "hackeo":
		return   # (el informático no grita: habla por el comunicador, hackeo.gd)
	var sup: Dictionary = partida.planta.superviviente
	# al entrar en un sitio desde donde se le oye, el primer grito llega enseguida
	if partida.aqui != sala_socorro:
		sala_socorro = partida.aqui
		socorro_t = minf(socorro_t, 0.8)
	socorro_t -= delta
	if socorro_t > 0.0:
		return
	socorro_t = randf_range(CADA[0], CADA[1])
	if partida.aqui != sup.sitio or puerta == null:
		return
	puerta.golpes = 0.45
	Sonido.tocar("socorro")
	grito_t = tiempo
	var gritos: Array = rescate.def.get("gritos", GRITOS)
	# encima de la mitad de la puerta, como los avisos de Johnny (amarillo y en mayúsculas)
	frase(puerta.position + Vector2(0, -110), Idioma.t(gritos[randi() % gritos.size()]))


# En el pasillo, la puerta del apartamento del superviviente
func puerta_del_pasillo() -> Node2D:
	for p in partida.mapa.puertas:
		if p.salida.a == partida.planta.superviviente.sitio:
			return p
	return null


# Como el número que sube de partida.gd, pero dura más y sube más despacio (que dé tiempo a leerlo)
func texto_flotante(donde: Vector2, texto: String, color: Color, tamano := 18, vida := 1.8) -> void:
	var etiqueta := Label.new()
	etiqueta.text = texto
	etiqueta.theme = Tema.crear()
	etiqueta.add_theme_font_size_override("font_size", 16 if tamano < 24 else 32)   # nítida solo a 16 o 32
	etiqueta.add_theme_color_override("font_color", color)
	etiqueta.add_theme_constant_override("outline_size", 4 if tamano < 24 else 8)
	etiqueta.add_theme_color_override("font_outline_color", Tema.LINEA)
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.size = Vector2(400, 30)
	etiqueta.position = donde - Vector2(200, 15)
	etiqueta.z_index = 50
	# sin que le afecte la luz: con el apagón, si no, el grito sale casi negro (F19)
	var sin_luz := CanvasItemMaterial.new()
	sin_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	etiqueta.material = sin_luz
	partida.mapa.cosas.add_child(etiqueta)
	var tween := etiqueta.create_tween().set_parallel()
	tween.tween_property(etiqueta, "position:y", etiqueta.position.y - 28.0 * vida, vida)
	tween.tween_property(etiqueta, "modulate:a", 0.0, 0.5).set_delay(vida - 0.5)
	tween.chain().tween_callback(etiqueta.queue_free)


# Lo que dice desde dentro de su escondite, encima de la mitad de la puerta: como los avisos de Johnny (el de la llave),
# amarillo y en mayúsculas, que sube y se apaga
func frase(donde: Vector2, texto: String, vida := 1.8, color := Tema.AMARILLO) -> void:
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
	etiqueta.position = donde - Vector2(450, 20)
	etiqueta.z_index = 50
	var sin_luz := CanvasItemMaterial.new()   # (sin que le afecte la luz, como los gritos)
	sin_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	etiqueta.material = sin_luz
	partida.mapa.cosas.add_child(etiqueta)
	var tween := etiqueta.create_tween().set_parallel()
	tween.tween_property(etiqueta, "position:y", etiqueta.position.y - 30.0, vida).set_ease(Tween.EASE_OUT)
	tween.tween_property(etiqueta, "modulate:a", 0.0, 0.5).set_delay(vida - 0.5)
	tween.chain().tween_callback(etiqueta.queue_free)


# Se ha limpiado el piso "idx": si es el suyo, se abre la puerta del baño; y la médica cura un poco. La del
# ferretero no: se queda cerrada hasta que quita la barricada (empieza sola: barricada.gd)
func piso_limpio(idx: int) -> void:
	for a in equipo:
		a.al_limpiar()
	if not encerrado() or idx != partida.planta.superviviente.sitio:
		return
	if not rescate.def.get("rescate", "") in ["barricada", "tornos"] and not sup_puerta_atascada():
		abrir_escondite(idx)   # (la del técnico, si sigue atascada por el cortocircuito, no: se abre al cortar la luz, atasco.gd)


func sup_puerta_atascada() -> bool:
	return partida.planta.superviviente.puerta.get("atascada", false)


# Se abre la puerta de su escondite y, al poco, dice lo suyo
func abrir_escondite(idx: int) -> void:
	var sup: Dictionary = partida.planta.superviviente
	sup.puerta.merge({"cerrada": false, "abierta": true}, true)   # al volver, mapa.gd la pone abierta
	partida.mapa.vistas[sup.sala] = true
	if npc:
		npc.asustado = false
	if puerta:
		puerta.abrir()
		get_tree().create_timer(0.5, false).timeout.connect(Sonido.tocar.bind("puerta"))
		await get_tree().create_timer(0.1, false).timeout
		if partida.mapa and partida.aqui == idx:
			partida.mapa.rehornear()
	if huida.es_el_suyo():
		huida.abierta()
	await get_tree().create_timer(0.4, false).timeout
	if npc and partida.aqui == idx:
		var dice: String = huida.al_abrir() if huida.es_el_suyo() else Idioma.t(rescate.def.get("al_abrir", ""))
		if dice != "":
			npc.decir(dice)


# La recepcionista ya rescatada: al llegar a una planta, al rato ("espera" segundos), dice dónde está lo que abre la sala
# del jefe (pista)
func avisar_pista(espera: float) -> void:
	if not "recepcionista" in Guardado.cargar().rescatados:
		return
	var num: int = partida.planta.num
	await get_tree().create_timer(espera, false).timeout
	if partida.planta.num != num or partida.terminada:
		return
	var texto := pista()
	if texto != "":
		partida.decir(texto, 4.0)


# Lo que abre la sala del jefe de esta planta y dónde está, ya traducido ("" si no hay nada que buscar): la llave (el
# zombi que la lleva), el guardia de la llave maestra o los ordenadores con las cifras del código
func pista() -> String:
	var planta: Dictionary = partida.planta
	if planta.get("azotea", false) or planta.tiene_llave or planta.get("llave_usada", false):
		return ""
	match partida.ed.cerrojo:
		"llave":
			if planta.llave.sitio >= 0:
				return Idioma.t("La secretaria: la llave está en el suelo de %s") % Planta.nombre_de_sitio(planta.sitios[planta.llave.sitio])
			for sitio in planta.sitios:
				if sitio.get("zombis", []).any(func(z): return z.get("llave", false)):
					return Idioma.t("La secretaria: la llave la lleva un durmiente de %s") % Planta.nombre_de_sitio(sitio)
		"maestra":
			if planta.get("guardia", {}).get("vivo", false):
				return Idioma.t("La secretaria: la llave maestra la lleva el guardia de seguridad, que ronda el pasillo")
		"codigo":
			var donde := []
			for t in planta.get("codigo", {}).get("terminales", []):
				var nombre := Planta.nombre_de_sitio(planta.sitios[t.sitio])
				if not t.leido and not nombre in donde:
					donde.append(nombre)
			if not donde.is_empty():
				return Idioma.t("La secretaria: las cifras del código están en %s") % ", ".join(donde)
	return ""


# Johnny se le arrima con la puerta abierta: se une al equipo
func unir(a: Aliado) -> void:
	if equipo.size() >= MAX_EQUIPO:
		return
	a.modo = "equipo"
	if a.sprite:
		a.sprite.modulate = Color.WHITE   # (la secretaria iba aclarada mientras huía: huida.gd)
	a.idx = equipo.size()
	equipo.append(a)
	rescate.rescatado = true
	rescate.amigo = a
	rescate.sitio = partida.aqui
	npc = null
	mirar_durabilidad()
	partida.decir(Idioma.t("¡%s se une al equipo! %s") % [nombre_de(a.def), desc_de(a.def)], 3.5)
	# (las ventanas, al llegar a su planta y al entrar donde está: al_montar)
	a.callar()   # (se quita el «¡NO ME DEJES AQUÍ!») y, al segundo, dice lo que es
	get_tree().create_timer(1.0, false).timeout.connect(func():
		if is_instance_valid(a) and a.is_inside_tree() and a.def.has("soy"):
			a.decir(Idioma.t(a.def.soy)))
	Sonido.tocar("limpio")
	Particulas.anillo(a, a.global_position, 50.0, a.def.color, 0.5)
	if a.def.get("rescate", "") == "escolta":
		escolta.empezar(a)
	elif a.def.get("rescate", "") == "averia":
		averia.empezar(a)   # si su tienda no tuviera el agua con corriente, la horda de siempre
	elif a.def.get("rescate", "") in ["hackeo", "masa", "huida"]:
		rescate.horda_hecha = true   # (lo suyo ha sido antes de abrirle: hackeo.gd y masa_residuos.gd)
		partida.logros.cumplir("buen_vecino")
	elif a.def.get("rescate", "") == "tornos":
		tornos.empezar(a)


# ═════════════ La horda ═════════════

func actualizar_horda(delta: float) -> void:
	var r := rescate
	if r.is_empty() or not r.rescatado or not r.amigo in equipo or partida.aqui != r.sitio:
		return
	if r.def.get("rescate", "") in ["escolta", "hackeo", "masa", "tornos", "huida"] or averia.activa():
		return   # la farmacéutica no tiene horda (su escolta va en escolta.gd), ni el técnico (averia.gd), ni el informático (hackeo.gd), ni la limpiadora (masa_residuos.gd)
	var a: Aliado = r.amigo
	if horda.is_empty():
		if r.horda_hecha or not johnny.vivo:
			return
		if johnny.position.distance_to(partida.mapa.puertas[0].position) < HORDA.empieza:
			empezar_horda()
		return
	var h := horda
	h.t += delta
	if a.caido:
		# caído: Johnny lo levanta quedándose a su lado
		if johnny.vivo and johnny.position.distance_to(a.position) < 60.0:
			h.levantando += delta
		else:
			h.levantando = maxf(0.0, h.levantando - delta * 2.0)
		a.levantar = h.levantando / HORDA.levantar
		if h.levantando >= HORDA.levantar:
			h.levantando = 0.0
			a.levantarse()
			Particulas.anillo(a, a.global_position, 50.0, Tema.VERDE, 0.4)
	elif a.en_su_sitio():
		# la cerradura avanza mientras él esté de pie delante de la puerta
		h.hecho = minf(HORDA.dura, h.hecho + delta)
	var k: float = h.hecho / HORDA.dura
	while h.frase_i < FRASES.size() and h.hecho >= FRASES[h.frase_i][0]:
		var frase: Array = FRASES[h.frase_i]
		h.frase_i += 1
		gritar(a, frase[1])
		if frase[0] == 30.0:
			soltar_provisiones(a)
	# los últimos 10 segundos: aviso
	if not a.caido and HORDA.dura - h.hecho <= 10.0 and not h.get("cuenta", false):
		h.cuenta = true
		Sonido.tocar("jefe")

	# los grupos de zombis
	h.grupo_t -= delta
	if h.grupo_t <= 0.0 and HORDA.dura - h.hecho > 3.0:
		h.grupo_t = lerpf(HORDA.cada[0], HORDA.cada[1], k)
		grupo(roundi(lerpf(HORDA.grupo[0], HORDA.grupo[1], k)), TIPOS[mini(TIPOS.size() - 1, int(h.hecho / HORDA.tramo))])
	if h.hecho >= HORDA.dura:
		acabar_horda()


# La puerta de entrada se cierra en la cara: empieza la horda
func empezar_horda() -> void:
	Sonido.musica("horda")   # la música de pelea (sus capas suben cuando hay muchos zombis)
	var a: Aliado = rescate.amigo
	var p: Node2D = partida.mapa.puertas[0]
	# donde se pone a trabajar: delante de la puerta, por dentro, mirándola
	var dentro: Vector2 = {"arriba": Vector2(0, 1), "abajo": Vector2(0, -1), "izquierda": Vector2(1, 0),
		"derecha": Vector2(-1, 0)}[p.salida.dir]
	a.sitio_forzar = p.position + dentro * 50.0
	a.mira_forzar = -dentro
	a.forzando = true
	a.vida = Aliado.VIDA
	a.caido = false
	a.add_to_group("presa")
	horda = {"t": 0.0, "hecho": 0.0, "grupo_t": 3.0, "frase_i": 0, "levantando": 0.0, "queja_t": -9.0}
	partida.cerrada = true
	partida.actualizar_puertas()
	partida.decir(Idioma.t("¡La puerta se ha cerrado! Aguanta mientras %s fuerza la cerradura") % nombre_de(a.def), 4.0)
	gritar(a, FRASE_INICIO)


# Un minuto de cerradura después: la puerta se abre. Los zombis que queden siguen ahí, pero ya se puede salir
func acabar_horda() -> void:
	Sonido.musica("menu")
	var a: Aliado = rescate.amigo
	horda = {}
	rescate.horda_hecha = true
	partida.logros.cumplir("buen_vecino")
	a.forzando = false
	a.levantar = 0.0
	a.remove_from_group("presa")
	partida.cerrada = false
	partida.actualizar_puertas()
	gritar(a, FRASE_FINAL)
	partida.decir(Idioma.t("¡Puerta abierta! Salid de aquí"), 3.0)
	Sonido.tocar("limpio")
	get_tree().create_timer(0.25, false).timeout.connect(Sonido.tocar.bind("puerta"))


# Le han dado: si se ha caído, lo dice; si Johnny anda lejos, se queja (como mucho cada 6 s)
func al_herir(cae: bool, a: Aliado) -> void:
	if escolta.ella == a:
		escolta.al_herir(cae)
		return
	if averia.el == a:
		averia.al_herir(cae)
		return
	if tornos.ella == a:
		tornos.al_herir(cae)
		return
	if horda.is_empty():
		return
	if cae:
		horda.levantando = 0.0
		gritar(a, FRASE_AYUDA)
	elif johnny.position.distance_to(a.position) > HORDA.lejos and horda.t - horda.queja_t > 5.0:
		horda.queja_t = horda.t
		gritar(a, LLAMADA)


# Un grito del superviviente, como el «¡¡¡LA LLAVE!!!» de Johnny (partida.gran_aviso): letra de 32, amarilla, que sube y
# se apaga en 1,4 s, encima de su cabeza
func gritar(a: Aliado, texto: String) -> void:
	if a.get_parent() == null:
		return
	Zombi.texto_flotante(a.get_parent(), a.global_position + Vector2(0, -110), Idioma.t(texto), Tema.AMARILLO, 32, true, 1.4)


# A mitad: tira dos cajas de munición a sus pies (hasta el 15 nov, también un molotov y una granada: los lanzables ya
# solo se compran)
func soltar_provisiones(a: Aliado) -> void:
	partida.soltar_municion(a.position + Vector2(-10, 40))
	partida.soltar_municion(a.position + Vector2(10, 40))


# Un grupo de zombis entra por una habitación (casi siempre una donde no está Johnny) y él avisa de por dónde
func grupo(n: int, tipos: Array, tope: int = HORDA.tope) -> void:
	n = mini(n, tope - get_tree().get_nodes_in_group("zombis").size())
	if n <= 0:
		return
	var sitio: Dictionary = partida.planta.sitios[partida.aqui]
	var apt: Dictionary = sitio.apt
	var aqui: int = partida.mapa.zona_en(johnny.position)
	var otras: Array = apt.salas.filter(func(s): return s.id != aqui)
	var sala: Dictionary = otras.pick_random() if not otras.is_empty() and randf() < 0.8 else apt.salas.pick_random()
	var puestos := 0
	for i in 120:
		if puestos >= n:
			break
		var pos := Vector2((sala.c0 + randf() * sala.ancho) * Planta.CASILLA, (sala.f0 + randf() * sala.fondo) * Planta.CASILLA)
		if not Planta.despejado(apt, pos, 24.0, sala.id) or pos.distance_to(johnny.position) < 180.0:
			continue
		if not Planta.lejos_de_muebles(sitio, pos, 30.0):
			continue
		partida.meter_zombi(tipos.pick_random(), pos)
		puestos += 1


# ═════════════ Los vecinos, en las viviendas ═════════════

# Los rescatados en otras partidas esperan cada uno en su habitación de las viviendas (mapa/viviendas.gd; su puerta
# ya la ha abierto mapa.gd). El que te acompaña ya va en el equipo (su habitación se queda vacía)
func colocar_vecinos() -> void:
	var s := Guardado.cargar()
	for id: String in s.rescatados:
		if not DATOS.has(id) or equipo.any(func(a): return a.def.id == id):
			continue
		var v := crear(DATOS[id], "vecino")
		v.es_vecino = true
		v.casa = Viviendas.casa(id)
		v.position = v.casa
		partida.mapa.cosas.add_child(v)
		vecinos.append(v)
		# delante de él se usa con la E, como un mueble (M124): te cuenta su vida y, si le das su comida, te acompaña
		# (pedir_vecino). Con Johnny delante, su silueta con el contorno amarillo de los muebles (17 nov)
		var zona := ZONA_USAR.new()
		zona.montar_rect(Rect2(-70, -90, 140, 170))
		zona.al_pie = true
		zona.boton = Idioma.t("Hablar")
		zona.puede = func() -> bool: return v.modo == "vecino"
		v.add_child(zona)
		if v.sprite:
			zona.montar_animado(v.sprite)
		zona.usar.connect(pedir_vecino.bind(v))


# La E delante de un vecino (17 nov; antes, M124, le dabas la comida directamente): con el juego parado, una ventana
# como las de tutorial en la que cuenta su vida (vida_de, con su comida favorita en amarillo) y dos botones: «Seguir» la
# cierra y «Dar de comer» le da su comida (dar_de_comer). Si no la llevas (ni en la mochila ni en el baúl), «Dar de
# comer» sale apagado y debajo pone dónde se encuentra
func pedir_vecino(v: Aliado) -> void:
	if v.modo != "vecino" or charla != null:
		return
	var tiene := tiene_comida(v.def.get("comida", ""))
	var nota := "" if tiene else Idioma.t("No llevas su comida favorita: sale de las neveras y las encimeras de las cocinas")
	var parado := get_tree().paused
	get_tree().paused = true
	charla = Tutorial.charla(partida, nombre_de(v.def), vida_de(v.def), [Idioma.t("Seguir"), Idioma.t("Dar de comer")],
		[false, not tiene], nota)
	await charla.cerrado
	var eleccion := charla.eleccion
	charla = null
	get_tree().paused = parado
	if eleccion == 1:
		dar_de_comer(v)


# Si llevas la comida "comida", en la mochila o en el baúl
func tiene_comida(comida: String) -> bool:
	return comida in partida.mochila or int(Guardado.cargar().baul.get(comida, 0)) > 0


# «Dar de comer» (M124): su comida favorita, de la mochila o, si no, del baúl; se la come y se viene contigo (y el que te
# acompañaba vuelve a su habitación)
func dar_de_comer(v: Aliado) -> void:
	var comida: String = v.def.get("comida", "")
	if comida in partida.mochila:
		partida.mochila.remove_at(partida.mochila.rfind(comida))
	elif int(Guardado.cargar().baul.get(comida, 0)) > 0:
		Guardado.cambiar(func(g):
			g.baul[comida] -= 1
			if g.baul[comida] <= 0:
				g.baul.erase(comida))
	else:
		return
	partida.decir(Idioma.t("Le das: %s · %s te acompaña esta partida") % [Objetos.nombre(comida), nombre_de(v.def)], 3.0)
	llevar_vecino(v, false)


func llevar_vecino(v: Aliado, avisar := true) -> void:
	for otro in equipo.duplicate():
		if otro.es_vecino:
			equipo.erase(otro)
			otro.modo = "vecino"
			otro.position = otro.casa
			vecinos.append(otro)
	vecinos.erase(v)
	v.modo = "equipo"
	equipo.append(v)
	for i in equipo.size():
		equipo[i].idx = i
	Guardado.cambiar(func(g): g.acompanante = v.def.id)
	mirar_durabilidad()
	if avisar:
		partida.decir(Idioma.t("%s te acompaña · %s") % [nombre_de(v.def), desc_de(v.def)], 3.0)
	Sonido.tocar("limpio")
	Particulas.anillo(v, v.global_position, 50.0, v.def.color, 0.5)


# ═════════════ Lo del informático joven ═════════════

# El precio de "base" en la tienda del ordenador: con el informático joven rescatado, el precio de empleado
static func precio(base: int) -> int:
	return roundi(base * DESCUENTO) if "programador" in Guardado.cargar().rescatados else base


# ¿Va el informático joven en el equipo? (y no tumbado): abre el teclado de la sala del jefe sin el código
func abre_codigo() -> bool:
	return equipo.any(func(a): return is_instance_valid(a) and a.def.id == "programador" and not a.caido)


# ═════════════ El botiquín de la farmacéutica ═════════════

# Al empezar la partida, con la farmacéutica rescatada (en los dos edificios): un botiquín en la mochila. Se usa
# con la tecla 2 o desde el inventario (Objetos.USABLES); si no se usa, pasa al baúl como los demás objetos. Devuelve si lo ha
# puesto (para decirlo al empezar)
func botiquin_al_empezar() -> bool:
	if "farmaceutica" not in Guardado.cargar().rescatados:
		return false
	partida.mochila.append("botiquin")
	return true


# ═════════════ En la pantalla ═════════════

# La flecha en el borde hacia donde está encerrado; en la horda, la barra de la cerradura y la cuenta atrás; y en
# la escolta de la farmacéutica, lo suyo (escolta.gd); y en la barricada del ferretero, su barra (barricada.gd)
func dibujar_capa() -> void:
	if partida == null or partida.mapa == null or partida.terminada:
		return
	barricada.dibujar(capa)
	if encerrado():
		var hacia := Vector2.INF
		var sube := 0.0
		if partida.aqui == partida.planta.superviviente.sitio and puerta:
			hacia = puerta.position + Vector2(0, -40)   # (en el pasillo, ni flecha: el «!» de su puerta y el del minimapa)
		if hacia != Vector2.INF:
			flecha(hacia, rescate.def.color, tiempo - grito_t < 0.7, sube)
	escolta.dibujar(capa)
	averia.dibujar(capa)
	tornos.dibujar(capa)
	if horda.is_empty():
		return
	var a: Aliado = rescate.amigo
	var falta := ceili(HORDA.dura - horda.hecho)
	var relleno := (Color("#ff2d4b") if int(tiempo * 6.0) % 2 else Color("#7a2030")) if a.caido else Color("#e0b030")
	# (con contexto: el «¡%s ha caído!» de partida.gd es el de los jefes, que en inglés no lleva "the")
	var texto: String = (Idioma.t("¡%s ha caído!", "superviviente") % nombre_de(a.def)) if a.caido \
		else Idioma.t("%s fuerza la cerradura · %d:%02d") % [nombre_de(a.def), falta / 60, falta % 60]
	CuentaAtras.dibujar(capa, texto, Color("#ff8a8a") if a.caido else Tema.TINTA, horda.hecho / HORDA.dura, relleno,
		falta, fmod(horda.hecho, 1.0), not a.caido)


# La flecha en el borde de la pantalla hacia "hacia" (si no se ve), con un "!" (más grande si "grande"). A oscuras (el
# apagón, F19) la puerta no se distingue aunque esté en pantalla: la flecha no se va, se queda encima de ella, con la
# punta hacia abajo. "sube": cuánto por encima de "hacia" queda la puerta (sube según entra, para no dar un salto)
func flecha(hacia: Vector2, color: Color, grande: bool, sube := 0.0) -> void:
	var tam := capa.size - Vector2(0, Pantalla.franja_hud)   # (lo que se ve del juego, sin la franja del HUD)
	var en := partida.get_viewport().get_canvas_transform() * hacia
	var borde := Rect2(Vector2.ZERO, tam).grow(-34)
	var a_la_vista := borde.has_point(en)
	if a_la_vista and Luz.nivel < OSCURO:
		return
	var punto := en.clamp(borde.position, borde.end)
	if a_la_vista:
		punto.y -= sube * clampf(minf(en.x - borde.position.x, borde.end.x - en.x) / 80.0, 0.0, 1.0)
	# solo un «!», como el de los avisos de la línea de abajo («¡Ese zombi lleva la llave...!»): la letra del juego a 16, hueso (Tema.TINTA) con el contorno oscuro de 4
	# (antes, un círculo del color del superviviente con su pico; "grande", al gritar: ahora sube un poco)
	var donde := punto + Vector2(-20, 6 - (3 if grande else 0))
	capa.draw_string_outline(Tema.FUENTE, donde, "!", HORIZONTAL_ALIGNMENT_CENTER, 40, 16, 4, Tema.LINEA)
	capa.draw_string(Tema.FUENTE, donde, "!", HORIZONTAL_ALIGNMENT_CENTER, 40, 16, Tema.TINTA)


# ═════════════ Para probar ═════════════

# El panel de pruebas («Superviviente»): el superviviente pasa a esta planta y Johnny va a su apartamento, ya sin zombis (se abre el baño al
# entrar). Sirve para probar el rescate y la horda sin jugar hasta su planta. En el centro comercial, cada vez
# trae al siguiente de los tres (ferretero, farmacéutica, técnico) y rehace la planta con su tienda. Con "quien"
# (para las pruebas), ese
func probar_aqui(fundir := true, quien := "") -> void:
	var sup: Dictionary = partida.planta.get("superviviente", {})
	if partida.cerrada or sup.is_empty():
		partida.decir("Ahora no se puede")   # no-tr (panel de pruebas: no se traduce)
		return
	if rescate.get("rescatado", false):
		partida.decir("Ya lo has rescatado en esta partida")   # no-tr
		return
	var propios := de_edificio(partida.edificio).filter(func(id): return not DATOS[id].get("dormido", false))
	var num: int = partida.planta.num
	if DATOS[propios[0]].has("tienda"):
		var i: int = (propios.find(rescate.def.id) + 1) % propios.size() if not rescate.is_empty() else 0
		if quien != "":
			i = propios.find(quien)
		elif DATOS[propios[i]].has("mostrador") and num != 1:
			i = (i + 1) % propios.size()   # (la recepcionista solo sale en el vestíbulo, la planta 1)
		poner_rescate(DATOS[propios[i]], num)
		partida.nueva_planta(num)   # la misma planta otra vez, ya con su tienda
		sup = partida.planta.superviviente
		if sup.is_empty():
			partida.decir("Ahora no se puede")   # no-tr
			return
		partida.decir("Superviviente de prueba: %s (pulsa H otra vez para el siguiente)" % rescate.def.nombre, 3.0)   # no-tr
	elif rescate.is_empty():
		poner_rescate(DATOS[propios.pick_random()], num)
	rescate.planta = num
	sup.activo = true
	sup.puerta.cerrada = true
	var sitio: Dictionary = partida.planta.sitios[sup.sitio]
	sitio.zombis = []
	if sup.sitio != 0:
		sitio.limpio = false   # (la recepcionista está en el pasillo, que no se limpia)
	partida.olvidar_mapa(sup.sitio)
	await partida.montar(sup.sitio, 0, fundir)


# Con --captura: el rescate, la horda (con la cerradura adelantada), levantarlo, y un vecino en su habitación
func probar() -> void:
	partida.menus.visible = false   # por si ha salido el recuadro de una mutación (tapa las fotos)
	await probar_aqui(false)
	for i in 2:
		if rescate.def.get("rescate", "") in ["escolta", "averia", "barricada", "hackeo", "masa"]:
			await probar_aqui(false)   # la horda, con otro (la escolta y la avería se prueban en escolta.gd y averia.gd)
	# la horda de siempre (en el centro comercial ya no la tiene ninguno: cada uno tiene su rescate)
	if rescate.def.get("rescate", "") == "":
		await probar_horda()
	for z in get_tree().get_nodes_in_group("zombis"):
		z.queue_free()   # que no estorben al resto de la prueba
	# un vecino rescatado en otra partida: en su habitación de las viviendas, arrimarse a él
	var otro: String = DATOS.keys().filter(func(id): return id != rescate.def.id)[0]
	Guardado.cambiar(func(g): g.rescatados = [otro])
	partida.nueva_planta(1)   # las viviendas están en la planta baja
	await partida.montar(partida.planta.viviendas, 0, false)
	await get_tree().create_timer(0.2, false).timeout
	print("Vecinos en las viviendas: %d" % vecinos.size())
	if not vecinos.is_empty():
		await arrimarse(vecinos[0])
	print("Acompañante: '%s' | equipo %s" % [Guardado.cargar().acompanante, equipo.map(func(x): return x.def.nombre)])
	Captura.foto("captura-vecinos.png")
	await probar_viviendas()
	await probar_los_seis()
	await probar_acompanantes()
	await probar_botiquin()
	await barricada.probar()
	await escolta.probar()
	await averia.probar()
	partida.menus.visible = true


# La horda de siempre (con --captura): el rescate, la horda con la cerradura adelantada y levantarlo
func probar_horda() -> void:
	await get_tree().create_timer(0.3, false).timeout
	var sup: Dictionary = partida.planta.superviviente
	print("Superviviente: %s en %s · %s | baño cerrado %s | puerta %s" % [rescate.def.nombre, partida.planta.nombre,
		partida.planta.sitios[sup.sitio].nombre, sup.puerta.get("cerrada"), puerta != null])
	johnny.position = npc.position + Vector2(0, 30) if npc else johnny.position
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3, false).timeout
	print("Rescatado: %s | equipo %d" % [rescate.rescatado, equipo.size()])
	Captura.foto("captura-superviviente.png")
	johnny.position = partida.mapa.puertas[0].llegada()
	johnny.get_node("Camara").reset_smoothing()
	rescate.amigo.position = johnny.position + Vector2(40, 0)   # le ha seguido hasta la puerta
	await get_tree().create_timer(0.3, false).timeout
	print("Horda: %s | puerta %s | grito: %s (esperado: ¡PROTÉGEME, ABRIRÉ LA PUERTA!)" % [en_horda(), "cerrada" if partida.cerrada else "abierta",
		partida.mapa.cosas.get_children().filter(func(n): return n is Label and n.text.begins_with("¡")).map(func(n): return n.text)])
	if not en_horda():
		return
	# el grito de los 15 s (como el de la llave de Johnny: letra de 32, amarilla, encima de su cabeza)
	horda.hecho = 14.6
	await get_tree().create_timer(0.8, false).timeout
	print("Grito a los 15 s: %s (esperado: ¡YA FALTA POCO!)" % [partida.mapa.cosas.get_children().filter(
		func(n): return n is Label and n.text.begins_with("¡")).map(func(n): return n.text)])
	Captura.foto("captura-horda-grito.png")
	horda.hecho = HORDA.dura * 0.49
	horda.grupo_t = 0.0
	await get_tree().create_timer(2.0, false).timeout
	var a: Aliado = rescate.amigo
	print("Horda a %d s: zombis %d | dice '%s' | molotovs/granadas en el suelo %d (esperado: 0: ya no los da)" % [int(horda.hecho),
		get_tree().get_nodes_in_group("zombis").size(), a.dicho, partida.mapa.cosas.get_children().filter(
		func(n): return n.get("icono") in iconos_lanzables()).size()])
	Captura.foto("captura-horda.png")
	# trasteando en la cerradura (M63): echado hacia la puerta, a empujones y con chispitas de vez en cuando
	var desvio := []
	johnny.position = a.position + Vector2(-120, -40)   # (apartado, para que no lo tape en la foto)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(1.5, false).timeout   # (que se vaya el aviso de la puerta, que tapa sus manos)
	for i in 3:
		await get_tree().create_timer(0.15, false).timeout
		desvio.append(a.cuerpo.position.round())
		Captura.foto("captura-horda-trastea-%d.png" % i)
	a.ganzua_t = 0.0   # (y una chispita de la cerradura, ya)
	var chispas := 0
	for i in 20:   # (en cuanto salten, y un poco después, para que estén ya dibujadas)
		await get_tree().physics_frame
		chispas = maxi(chispas, a.chispitas.size())
		if chispas > 0 and a.chispitas.size() > 0 and a.chispitas[0].t < 0.15:
			break
	Captura.foto("captura-horda-chispas.png")
	print("Trasteando: en su sitio %s · mira a la puerta %s · el dibujo movido %s · chispitas %d (esperado: true · que cambie · más de 0)" % [
		a.en_su_sitio(), a.mira_forzar, desvio, chispas])
	a.inv_t = 0.0
	a.recibir_dano(500)
	print("A %.0f de su sitio en la puerta" % a.global_position.distance_to(a.sitio_forzar))
	print("Caído: %s | cerradura parada en %.1f" % [a.caido, horda.hecho])
	johnny.position = a.position + Vector2(30, 0)
	await get_tree().create_timer(2.3, false).timeout
	print("Levantado: %s | vida %d" % [not a.caido, a.vida])
	horda.hecho = HORDA.dura - 0.3
	await get_tree().create_timer(0.6, false).timeout
	print("Grito final: %s (esperado: ¡LO CONSEGUÍ, VÁMONOS!)" % [partida.mapa.cosas.get_children().filter(
		func(n): return n is Label and n.text.begins_with("¡")).map(func(n): return n.text)])
	Captura.foto("captura-horda-fin.png")
	print("Fin de la horda: %s | puerta %s" % [not en_horda(), "cerrada" if partida.cerrada else "abierta"])


# Las viviendas (mapa/viviendas.gd), con cuatro rescatados (el policía, el militar, el ferretero y el técnico) y sin
# acompañante. En la sala de mantenimiento ya no espera nadie y hay una puerta a la derecha (captura-viviendas-puerta.png);
# por ella, al pasillo de las viviendas: seis puertas, cerradas las de la médica y la farmacéutica (que
# no dejan pasar, y sus habitaciones siguen a oscuras) y abiertas las demás, cada uno en la suya (el ferretero, en
# medio de la suya: captura-viviendas-ferretero.png) y el técnico. Fotos del pasillo (captura-viviendas.png,
# la mitad de la izquierda, y captura-viviendas-derecha.png) y de una habitación por dentro
# (captura-viviendas-habitacion.png). Luego, arrimarse
# al policía (te acompaña), al militar (el policía vuelve a la suya) y volver a la sala con él por la puerta de la
# izquierda. Y en la 1ª planta, con el ascensor arreglado, también se llega desde la sala. Se deja el guardado y el
# equipo como estaban
func probar_viviendas() -> void:
	var g := Guardado.cargar()
	var antes := [g.rescatados.duplicate(), g.acompanante]
	var equipo_antes := equipo
	for a in equipo:
		if a.get_parent():
			a.get_parent().remove_child(a)
	equipo = []
	Guardado.cambiar(func(x):
		x.rescatados = ["policia", "militar", "ferretero", "tecnico"]
		x.acompanante = "")
	partida.nueva_planta(1)
	await partida.montar(partida.planta.mantenimiento, 0, false)
	var sala: Dictionary = partida.planta.sitios[partida.aqui]
	print("Mantenimiento: salidas %s · vecinos en la sala %d (esperado: [abajo, derecha], 0)" % [
		sala.salidas.map(func(s): return s.dir), vecinos.size()])
	johnny.position = partida.mapa.puertas[1].llegada() + Vector2(-60, 40)
	johnny.direccion = "e"
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3, false).timeout
	Captura.foto("captura-viviendas-puerta.png")
	# se empuja la puerta de la derecha (como al andar hacia ella)
	johnny.position = partida.mapa.puertas[1].position + Vector2(-16, 0)
	await get_tree().create_timer(1.0, false).timeout   # (el fundido a negro, de ida y de vuelta)
	var mapa: Node2D = partida.mapa
	var casas: Dictionary = partida.planta.sitios[partida.aqui]
	print("Por la puerta de la derecha: en «%s» · arriba pone «%s» · Johnny a %d de la puerta (esperado: viviendas, Trasteros, 0)" % [
		casas.tipo, partida.lugar.text, roundi(johnny.position.distance_to(mapa.puertas[0].llegada()))])
	var cerradas := []
	var abiertas := []
	for d in casas.apt.puertas:
		(cerradas if d.cerrada else abiertas).append(DATOS.get(d.vecino, {"nombre": d.vecino}).nombre)
	var hojas: Array = mapa.cosas.get_children().filter(func(n): return n.get_script() == PUERTA_BANO)
	print("Viviendas: cerradas %s · abiertas %s · hojas %d, de ellas abiertas %d (esperado: [Médica, Farmacéutica] y los tres de la torre, los otros cuatro, 9, 4)" % [
		cerradas, abiertas, hojas.size(), hojas.filter(func(h): return h.abierta == 1.0).size()])
	var oscuras: Array = casas.apt.salas.filter(func(s): return mapa.oculto(s.centro)).map(func(s): return s.nombre)
	print("Viviendas: a oscuras %s (esperado: [Médica, Farmacéutica] y los tres trasteros de la torre)" % [oscuras])
	print("Viviendas: vecinos %s (esperado: cada uno en la suya)" % [vecinos.map(func(v):
		return "%s en «%s»" % [v.def.nombre, mapa.nombre_zona(mapa.zona_en(v.position))])])
	print("Viviendas: cuánto se aparta cada uno del medio de su habitación %s (esperado: 0 todos menos el técnico, -96)" % [
		vecinos.map(func(v):
			var r := Viviendas.habitacion(v.def.id)
			return "%s %d" % [v.def.nombre, roundi(v.position.x - (r.position.x + r.size.x / 2.0) * Planta.CASILLA)])])
	# la habitación del ferretero, con él en medio
	johnny.position = Viviendas.casa("ferretero") + Vector2(-70, 50)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3, false).timeout
	Captura.foto("captura-viviendas-ferretero.png")
	# las fotos del pasillo: la mitad de la izquierda y la de la derecha
	johnny.position = Vector2(Viviendas.casa("policia").x + 120, (Viviendas.PASILLO_F + 3) * Planta.CASILLA)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3, false).timeout
	Captura.foto("captura-viviendas.png")
	johnny.position = Vector2(Viviendas.casa("militar").x - 120, (Viviendas.PASILLO_F + 3) * Planta.CASILLA)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3, false).timeout
	Captura.foto("captura-viviendas-derecha.png")
	# el final del pasillo, con las tres de la torre (la cuarta de arriba, la cuarta de abajo y la del fondo)
	johnny.position = Vector2(Viviendas.casa("programador").x + 120, (Viviendas.PASILLO_F + 3) * Planta.CASILLA)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3, false).timeout
	Captura.foto("captura-viviendas-torre.png")
	# la del fondo, la única en un tabique de lado: se abre y se queda azul, con su pomo de metal (captura-viviendas-fondo-abierta.png)
	for hoja in mapa.get_tree().get_nodes_in_group("obstaculos").filter(func(n): return n.get_script() == PUERTA_BANO and not n.de_frente):
		hoja.abrir()
	await get_tree().create_timer(1.5, false).timeout
	Captura.foto("captura-viviendas-fondo-abierta.png")
	# una puerta cerrada no deja pasar: Johnny anda hacia la de la médica un segundo y se queda en el pasillo
	var de_ella: Dictionary = casas.apt.puertas.filter(func(d): return d.vecino == "medico")[0]
	johnny.position = Vector2((de_ella.c + 1) * Planta.CASILLA, (Viviendas.PASILLO_F + 1) * Planta.CASILLA)
	Input.action_press("arriba")
	await get_tree().create_timer(1.0, false).timeout
	Input.action_release("arriba")
	print("Hacia la puerta cerrada de la médica: Johnny en «%s» (esperado: Trasteros)" % mapa.nombre_zona(mapa.zona_en(johnny.position)))
	# y una abierta sí: hacia la del militar, hasta dentro
	var del_militar: Dictionary = casas.apt.puertas.filter(func(d): return d.vecino == "militar")[0]
	johnny.position = Vector2((del_militar.c + 1) * Planta.CASILLA, (Viviendas.PASILLO_F + 1) * Planta.CASILLA)
	Input.action_press("arriba")
	await get_tree().create_timer(0.6, false).timeout
	Input.action_release("arriba")
	print("Hacia la puerta abierta del militar: Johnny en «%s» (esperado: Militar)" % mapa.nombre_zona(mapa.zona_en(johnny.position)))
	Captura.foto("captura-viviendas-habitacion.png")
	# acompañar: el policía; luego el militar (el policía vuelve a su habitación). Con su comida favorita en la mochila y
	# la E delante (M124; sin comida, en --comida)
	partida.mochila.append_array(["donut", "judias"])
	var policia: Aliado = vecinos.filter(func(v): return v.def.id == "policia")[0]
	await arrimarse(policia)
	await usar_delante()
	await responder(1)
	print("Acompaña: '%s' | equipo %s (esperado: policia, [Policía])" % [Guardado.cargar().acompanante,
		equipo.map(func(x): return x.def.nombre)])
	var militar: Aliado = vecinos.filter(func(v): return v.def.id == "militar")[0]
	await arrimarse(militar)
	await usar_delante()
	await responder(1)
	print("Acompaña: '%s' | equipo %s | el policía, de vuelta en «%s» (esperado: militar, [Militar], Policía)" % [
		Guardado.cargar().acompanante, equipo.map(func(x): return x.def.nombre),
		mapa.nombre_zona(mapa.zona_en(policia.position))])
	# de vuelta a la sala por la puerta de la izquierda, con el militar
	johnny.position = mapa.puertas[0].position + Vector2(16, 0)
	await get_tree().create_timer(1.0, false).timeout
	print("De vuelta: en «%s», junto a la puerta de la derecha (a %d) · equipo %s · vecinos en la sala %d (esperado: mantenimiento, 0, [Militar], 0)" % [
		partida.planta.sitios[partida.aqui].tipo, roundi(johnny.position.distance_to(partida.mapa.puertas[1].llegada())),
		equipo.map(func(x): return x.def.nombre), vecinos.size()])
	# en la 1ª planta, con el ascensor arreglado: la sala que se añade lleva también a las viviendas, y de vuelta
	partida.nueva_planta(2)
	partida.arreglar_ascensor()
	var abajo: Dictionary = partida.planta.sitios[partida.planta.mantenimiento]
	var suyas: Dictionary = partida.planta.sitios[partida.planta.viviendas]
	print("1ª planta, ascensor arreglado: la sala lleva a %d, las viviendas %d vuelven a %d (esperado: %d, %d)" % [
		abajo.salidas[1].a, partida.planta.viviendas, suyas.salidas[0].a, partida.planta.viviendas, partida.planta.mantenimiento])
	await partida.montar(partida.planta.viviendas, 0, false)
	var minimapa: Node = partida.get_node("Pantalla/Minimapa")
	print("1ª planta, en las viviendas: arriba pone «%s» · el minimapa, abajo %s (esperado: Trasteros, true)" % [
		partida.lugar.text, minimapa.abajo()])
	for a in equipo:
		a.queue_free()
	equipo = []
	Guardado.cambiar(func(x):
		x.rescatados = antes[0]
		x.acompanante = antes[1])
	partida.nueva_planta(1)
	await partida.montar(partida.planta.mantenimiento, 0, false)
	equipo = equipo_antes
	for a in equipo:
		partida.mapa.cosas.add_child(a)
		a.position = johnny.position + Vector2(randf_range(-20, 20), randf_range(-20, 20))


# Johnny se arrima a un vecino desde el lado del pasillo (como al entrar por su puerta): primero se queda cerca y
# luego llega hasta él
func arrimarse(v: Aliado) -> void:
	var hacia := Vector2(0, 1 if v.position.y < Viviendas.PASILLO_F * Planta.CASILLA else -1)
	johnny.position = v.position + hacia * 120.0
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.2, false).timeout
	johnny.position = v.position + hacia * 20.0
	await get_tree().create_timer(0.3, false).timeout


# Pulsa la E (la acción "usar") delante de quien esté, como el jugador (M124: darle la comida a un vecino)
func usar_delante() -> void:
	Input.action_press("usar")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("usar")
	await get_tree().create_timer(0.3, true).timeout   # (corre también con la charla abierta, que para el juego)


# En la charla abierta (pedir_vecino), pulsa el botón "i" (0: «Seguir», 1: «Dar de comer») y espera a que se cierre
func responder(i: int) -> void:
	if charla:
		charla.elegir(i)
	await get_tree().create_timer(0.2, true).timeout


# Los seis rescatados a la vez en las viviendas, cada uno en su habitación (sin acompañante, para que se vean
# todos): la foto, desde el medio del pasillo. Luego se deja el guardado y el equipo como estaban
func probar_los_seis() -> void:
	var g := Guardado.cargar()
	var antes := [g.rescatados.duplicate(), g.acompanante]
	var equipo_antes := equipo
	for a in equipo:
		a.get_parent().remove_child(a)
	equipo = []
	Guardado.cambiar(func(x):
		x.rescatados = DATOS.keys()
		x.acompanante = "")
	await partida.montar(partida.planta.viviendas, 0, false)
	johnny.position = Vector2(Viviendas.COLS * Planta.CASILLA / 2.0, (Viviendas.PASILLO_F + 3) * Planta.CASILLA)
	johnny.get_node("Camara").reset_smoothing()
	await get_tree().create_timer(0.3, false).timeout
	# (cerradas, solo las de los de la torre que aún no están en DATOS: ya están todos, así que ninguna)
	print("Los seis en las viviendas: %s | puertas cerradas %d (esperado: %d, las de la torre que aún no están)" % [vecinos.map(func(v): return "%s en «%s»" % [
		v.def.nombre, partida.mapa.nombre_zona(partida.mapa.zona_en(v.position))]),
		partida.mapa.sitio.apt.puertas.filter(func(d): return d.cerrada).size(), Viviendas.ids().size() - DATOS.size()])
	Captura.foto("captura-viviendas-seis.png")
	Guardado.cambiar(func(x):
		x.rescatados = antes[0]
		x.acompanante = antes[1])
	equipo = equipo_antes
	for a in equipo:
		partida.mapa.cosas.add_child(a)
		a.position = johnny.position + Vector2(randf_range(-20, 20), randf_range(-20, 20))


# Lo suyo al acompañarte, de los tres del centro comercial a la vez: tres zombis lentos cerca de Johnny
func probar_acompanantes() -> void:
	var antes := equipo
	equipo = de_edificio("centro").map(func(id): return crear(DATOS[id], "equipo"))
	for i in equipo.size():
		equipo[i].idx = i
		partida.mapa.cosas.add_child(equipo[i])
		equipo[i].position = johnny.position + Vector2(randf_range(-30, 30), randf_range(-30, 30))
	var zombis := []
	for k in 3:
		zombis.append(partida.meter_zombi("lento", johnny.position + Vector2(-110 + k * 110, -110)))
	await get_tree().create_timer(1.8, false).timeout
	Captura.foto("captura-acompanantes.png")
	await get_tree().create_timer(1.6, false).timeout
	var como := []
	for z in zombis:
		como.append("vida %d aturdido %.1f" % [z.vida, z.aturdido] if is_instance_valid(z) else "muerto")   # no-tr (prueba)
	print("Acompañantes: zombis %s | charcos x%.1f" % [como, Aliado.charcos_a_medias(get_tree())])
	for z in zombis:
		if is_instance_valid(z):
			z.queue_free()
	for a in equipo:
		a.queue_free()
	equipo = antes


# El botiquín de la farmacéutica: sin ella no hay; con ella, en la mochila. En el inventario, con la vida a medias
# y el botiquín elegido (captura-farmaceutica-botiquin.png); con la vida llena «Usar» no lo gasta; con la vida a
# medias cura y lo gasta. Que no sale en el banco y que se puede tirar. Luego se deja todo como estaba
func probar_botiquin() -> void:
	var inv = partida.inventario
	var antes := [Guardado.cargar().rescatados.duplicate(), partida.mochila.duplicate(), johnny.vida]
	partida.mochila = []
	Guardado.cambiar(func(x): x.rescatados = ["ferretero"])
	var sin_ella := botiquin_al_empezar()
	Guardado.cambiar(func(x): x.rescatados = ["farmaceutica"])
	var con_ella := botiquin_al_empezar()
	partida.mochila.append_array(["pieza_cuerpo", "pieza_cuerpo", "pieza_distancia"])
	johnny.vida = roundi(johnny.vida_tope() * 0.5)
	partida.abrir_cosas("inventario")
	print("Botiquín al empezar: sin ella %s | con ella %s | mochila %s" % [sin_ella, con_ella, partida.mochila])
	inv.tocar(inv.donde_esta("botiquin"))
	await get_tree().create_timer(0.4).timeout   # (sigue contando con el juego en pausa)
	var marcado := get_viewport().gui_get_focus_owner()
	print("Botiquín elegido: marcado '%s' | dice '%s'" % [marcado.name if marcado else "-",
		inv.fondo.find_child("nota", true, false).text])
	Captura.foto("captura-farmaceutica-botiquin.png")
	var vida_media: int = johnny.vida
	johnny.vida = johnny.vida_tope()
	inv.usar()
	print("Botiquín con la vida llena: abierto %s | sigue en la mochila %s" % [inv.abierto != "", "botiquin" in partida.mochila])
	johnny.vida = vida_media
	inv.usar()
	print("Botiquín usado: vida %d -> %d (cura %d) | abierto %s | juego en pausa %s | mochila %s" % [vida_media,
		johnny.vida, partida.cura_de("botiquin"), inv.abierto != "", get_tree().paused, partida.mochila])
	partida.mochila.append("botiquin")
	partida.abrir_cosas("inventario")
	inv.tocar("m%d" % (Objetos.casillas(partida.mochila).size() - 1))
	inv.tirar()
	inv.cerrar()
	await get_tree().process_frame
	var es_botiquin := func(c): return c.get_script() == partida.BILLETE and c.icono.resource_path.ends_with("/botiquin.png")
	var tirados: Array = partida.mapa.cosas.get_children().filter(es_botiquin)
	print("Botiquín tirado: en el suelo %d (tamaño %.1f) | mochila %s" % [tirados.size(),
		tirados[0].tamano if not tirados.is_empty() else 0.0, partida.mochila])
	for c in tirados:
		c.queue_free()
	Guardado.cambiar(func(x): x.rescatados = antes[0])
	partida.mochila = antes[1]
	johnny.vida = antes[2]


func iconos_lanzables() -> Array:
	return partida.ICONOS_LANZABLES.values()
