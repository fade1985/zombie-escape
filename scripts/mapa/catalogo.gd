# Catálogo de muebles, sala por sala (el mismo que src/catalogo.js del juego JS)
#
# Todo lo que decide qué muebles salen y dónde está aquí, en un solo sitio:
#   MUEBLES -> cada mueble: sus medidas, en qué paredes puede ir y cómo se llama su archivo original
#   SALAS   -> cada sala: qué muebles lleva, cuántos, cuántos iguales y (baño, cocina, salón y dormitorio) las
#              plantillas de la pared del fondo
# Cómo se colocan, en muebles.gd; cómo se montan en el mapa, en mueble.gd.
#
# Los originales (los dibujos grandes) están en assets/sources/salas/<carpeta>/<archivo>.png (y
# <archivo>-lado.png, el dibujo para las paredes laterales). El juego usa el sprite assets/sprites/mueble-<tipo>.png.
# Variantes: nevera-b.png, nevera-c.png... (sprites mueble-fridge-b, -c...; de lado, nevera-b-lado.png). Cada
# apartamento elige una por tipo. Todas miden lo mismo de ancho: el "len" de aquí.
# "py tools/importar.py" convierte las imágenes nuevas o cambiadas en sprites (y las deja a ese ancho): lee este
# archivo, así que hay que escribirlo como hasta ahora (nombres entre comillas y nada de "#" dentro de los textos).
class_name Catalogo

# Cada mueble, por su tipo (el nombre que usa el juego):
#   len      largo a lo largo de la pared (el ancho del dibujo: así se choca justo con lo que se ve), en unidades
#   dep      fondo hacia la sala
#   paredes  en qué paredes puede ir. En la de arriba (el fondo), todos: se les ve de frente.
#            "lados" -> también en las laterales: tiene dibujo de lado (en la derecha se pone en espejo)
#            "todas" -> en cualquiera, también en la de abajo: se ve igual desde cualquier sitio
#            (sin nada, solo en la del fondo: en las demás se vería de lado o de espaldas)
#   archivo  nombre del original en assets/sources/salas/<carpeta>/
#   choque_lado  (opcional) en las paredes de los lados, lo alto de su choque si es menos que "len" (lo que mide su dibujo
#            de lado), pegado a su pie: así no queda un muro invisible por encima del dibujo (mueble.gd)
const MUEBLES := {
	# el sofá visto por detrás (girado 180° por PixelLab a partir del de frente), para ponerlo de cara a la tele, en medio del salón
	"sofaback":   {"len": 132, "dep": 60,  "paredes": "",      "archivo": "salon/sofa-espalda"},
	"tv":         {"len": 64,  "dep": 40,  "paredes": "",      "archivo": "salon/tele"},
	"bookshelf":  {"len": 42,  "dep": 34,  "paredes": "",      "archivo": "salon/estanteria"},
	"lamp":       {"len": 30,  "dep": 30,  "paredes": "todas", "archivo": "comun/lampara"},
	# los del salón de trofeos del piso del cazador (1 ene 2027, el dueño; de sus fotos, GPT: tools/muebles_gpt.py). La chimenea lleva su
	# fuego aparte (chimenea.gd); la cabeza de ciervo y la de jabalí van colgadas (mapa.PANELES_TIENDA) y la piel de oso, en el suelo
	"cazachimenea": {"len": 148, "dep": 40, "paredes": "", "archivo": "cazador/chimenea-gpt"},
	"cazaoso":      {"len": 56,  "dep": 32, "paredes": "", "archivo": "cazador/oso-gpt"},
	"cazasofa":     {"len": 136, "dep": 50, "paredes": "", "archivo": "cazador/sofa-gpt"},
	"cazasofa_detras": {"len": 136, "dep": 50, "paredes": "", "archivo": "cazador/sofa-espalda-gpt"},
	"cazamesa":     {"len": 108, "dep": 30, "paredes": "", "archivo": "cazador/mesa-gpt"},
	"cazatele":     {"len": 132, "dep": 40, "paredes": "", "archivo": "cazador/tele-gpt"},
	"cazacama":     {"len": 120, "dep": 140, "paredes": "", "archivo": "cazador/cama-gpt"},   # (la del dormitorio)
	"cazaarmero":   {"len": 52,  "dep": 36, "paredes": "", "archivo": "cazador/armero-gpt", "luz": Color("#ffc98a")},
	"cazaarmario":  {"len": 86,  "dep": 36, "paredes": "", "archivo": "cazador/armario-gpt"},
	"cazamesilla":  {"len": 50,  "dep": 36, "paredes": "", "archivo": "cazador/mesilla-gpt"},   # (con su lamparita, encendida)
	"cazaescritorio": {"len": 126, "dep": 40, "paredes": "", "archivo": "cazador/escritorio-gpt"},
	"cazabaul":     {"len": 86,  "dep": 36, "paredes": "", "archivo": "cazador/baul-gpt"},
	"cazadespiece": {"len": 120, "dep": 36, "paredes": "", "archivo": "cazador/despiece-gpt"},   # (y los de su cocina)
	"cazahierro":   {"len": 76,  "dep": 40, "paredes": "", "archivo": "cazador/hierro-gpt"},   # (encendida: mapa.poner_chimenea)
	"cazafregadero": {"len": 130, "dep": 40, "paredes": "", "archivo": "cazador/fregadero-gpt"},
	"cazanevera":   {"len": 60,  "dep": 36, "paredes": "", "archivo": "cazador/nevera-gpt"},
	"cazaarcon":    {"len": 98,  "dep": 36, "paredes": "", "archivo": "cazador/arcon-gpt"},
	"cazacomedor":  {"len": 124, "dep": 40, "paredes": "", "archivo": "cazador/comedor-gpt"},
	"cazabanera":   {"len": 128, "dep": 40, "paredes": "", "archivo": "cazador/banera-gpt"},   # (y los de su baño)
	"cazalavabo":   {"len": 84,  "dep": 36, "paredes": "", "archivo": "cazador/lavabo-gpt"},
	"cazavater":    {"len": 40,  "dep": 30, "paredes": "", "archivo": "cazador/vater-gpt"},
	"cazabanco":    {"len": 108, "dep": 32, "paredes": "", "archivo": "cazador/banco-gpt"},   # (y los de su pasillo)
	"cazalenero":   {"len": 40,  "dep": 30, "paredes": "", "archivo": "cazador/lenero-gpt"},
	"cazacanas":    {"len": 58,  "dep": 30, "paredes": "", "archivo": "cazador/canas-gpt"},
	"cazalampara":  {"len": 30,  "dep": 30, "paredes": "", "archivo": "cazador/lampara-gpt"},
	"counter":    {"len": 158, "dep": 50,  "paredes": "",      "archivo": "cocina/encimera"},
	"fridge":     {"len": 44,  "dep": 58,  "paredes": "",      "archivo": "cocina/nevera"},
	"stove":      {"len": 56,  "dep": 50,  "paredes": "",      "archivo": "cocina/fogon"},
	# la mesa de la cocina con sus dos sillas, una a cada lado (un solo dibujo: van siempre juntas)
	"kitchentable": {"len": 112, "dep": 54, "paredes": "",     "archivo": "cocina/mesa"},
	# el dormitorio rehecho de frente (PixelLab, con las guías de tools/guias_dormitorio.py): la cama de matrimonio y la
	# individual, con el cabecero contra la pared y los pies abajo. La cama de matrimonio y la mesilla (con su lamparita)
	# tienen también dibujo de lado (cama-matrimonio-lado y mesilla-lado: PixelLab los giró a partir de los de frente)
	# (de lado, su dibujo mide 96 de alto y no 114: con todo "len", chocaba 18 por encima de la cama, junto a la mesilla de
	# arriba, y no dejaba arrimarse ni rodearla; F23, 16 nov, en el Bajo D)
	"doublebed":  {"len": 114, "dep": 140, "paredes": "lados", "archivo": "dormitorio/cama-matrimonio", "choque_lado": 96},
	"bed":        {"len": 62,  "dep": 140, "paredes": "lados", "archivo": "dormitorio/cama"},
	# lo de las habitaciones de los supervivientes (viviendas.gd), que son trasteros: un colchón en el suelo, con la almohada
	# descolocada y la colcha del color de cada uno (de GPT, tools/muebles_gpt.py; los colores, de
	# tools/camas_viviendas.py), y una estantería metálica vacía (de GPT, tools/muebles_gpt.py)
	"mattress_policia":      {"len": 84, "dep": 124, "paredes": "", "archivo": "viviendas/colchon-policia"},
	"mattress_medico":       {"len": 84, "dep": 124, "paredes": "", "archivo": "viviendas/colchon-medico"},
	"mattress_militar":      {"len": 84, "dep": 124, "paredes": "", "archivo": "viviendas/colchon-militar"},
	"mattress_ferretero":    {"len": 84, "dep": 124, "paredes": "", "archivo": "viviendas/colchon-ferretero"},
	"mattress_farmaceutica": {"len": 84, "dep": 124, "paredes": "", "archivo": "viviendas/colchon-farmaceutica"},
	"mattress_tecnico":      {"len": 84, "dep": 124, "paredes": "", "archivo": "viviendas/colchon-tecnico"},
	"mattress_programador":      {"len": 84, "dep": 124, "paredes": "", "archivo": "viviendas/colchon-programador"},
	"mattress_recepcionista":    {"len": 84, "dep": 124, "paredes": "", "archivo": "viviendas/colchon-recepcionista"},
	"mattress_limpiadora":       {"len": 84, "dep": 124, "paredes": "", "archivo": "viviendas/colchon-limpiadora"},
	"storageshelf":          {"len": 88, "dep": 36,  "paredes": "", "archivo": "viviendas/estanteria-trastero"},
	# lo del pasillo de los trasteros (el de las viviendas): cajas de cartón apiladas, unas altas y otras bajas, y una carretilla
	# de mano cargada con dos cajas (de GPT, tools/muebles_gpt.py)
	"boxstack":  {"len": 64, "dep": 36, "paredes": "", "archivo": "viviendas/cajas-pila"},
	# (19 nov) los mismos montones de cajas, en el almacén de la tienda de ropa: estos se abren (Objetos.MUEBLES_CON_PIEZA) y los de los trasteros, no
	"cajasropa": {"len": 64, "dep": 36, "paredes": "", "archivo": "ropa/cajas-destrozadas-gpt"},
	# (19 nov, el dueño: «todas igual queda raro») y cuatro montones más, cada uno destrozado de otra forma: uno distinto en cada sitio
	"cajasropa2": {"len": 64, "dep": 36, "paredes": "", "archivo": "ropa/cajas-destrozadas2-gpt"},
	"cajasropa3": {"len": 64, "dep": 36, "paredes": "", "archivo": "ropa/cajas-destrozadas3-gpt"},
	"cajasropa4": {"len": 64, "dep": 36, "paredes": "", "archivo": "ropa/cajas-destrozadas4-gpt"},
	"cajasropa5": {"len": 64, "dep": 36, "paredes": "", "archivo": "ropa/cajas-destrozadas5-gpt"},
	"boxpile":   {"len": 56, "dep": 32, "paredes": "", "archivo": "viviendas/cajas-bajas"},
	"handtruck": {"len": 40, "dep": 28, "paredes": "", "archivo": "viviendas/carretilla"},
	# (19 nov, el dueño) la misma carretilla, destrozada, en el almacén de la tienda de ropa
	"carretillaropa": {"len": 40, "dep": 28, "paredes": "", "archivo": "ropa/carretilla-destrozada-gpt"},
	"wardrobe":   {"len": 78,  "dep": 44,  "paredes": "",      "archivo": "dormitorio/armario"},
	"nightstand": {"len": 34,  "dep": 36,  "paredes": "lados", "archivo": "dormitorio/mesilla"},
	"desk":       {"len": 92,  "dep": 50,  "paredes": "",      "archivo": "dormitorio/escritorio"},
	"plant":      {"len": 40,  "dep": 36,  "paredes": "todas", "archivo": "comun/planta"},
	# la del pasillo de los Apartamentos, de GPT (tools/muebles_gpt.py): un ficus mustio en su maceta de barro
	"plantapasillo": {"len": 48, "dep": 36, "paredes": "todas", "archivo": "planta-pasillo-gpt"},
	# la de la galería del centro comercial, de GPT (tools/muebles_gpt.py): una palmera en su maceta alta de piedra blanca
	"palmera":    {"len": 84,  "dep": 36,  "paredes": "todas", "archivo": "palmera-gpt"},
	# la del pasillo de Torre Velaria, de GPT (tools/muebles_gpt.py; 6 dic, el dueño): una kentia en su maceta de metal labrado
	"kentia":     {"len": 80,  "dep": 36,  "paredes": "todas", "archivo": "planta-kentia-gpt"},
	# los tanques de mutágeno de la Sala de especímenes de Torre Velaria, cerrado y roto (6 dic, el dueño; GPT, tools/muebles_gpt.py
	# y tools/tanques_especimenes.py): redondos, se ven igual desde cualquier lado
	# (con su luz morada en el suelo; y lo que luce, aparte y sin oscuridad: mueble-<tipo>-luz.png)
	"tanque":     {"len": 80,  "dep": 44,  "paredes": "todas", "archivo": "tanque-cerrado-gpt", "luz": Color("#a35cff")},
	"tanque_roto": {"len": 80, "dep": 44,  "paredes": "todas", "archivo": "tanque-roto-gpt", "luz": Color("#7a3dc8")},
	# el tanque ancho, para el durmiente grande, detrás del panel (revienta con los demás y suelta al durmiente grande: especimenes.gd)
	"tanque_ancho": {"len": 136, "dep": 44, "paredes": "todas", "archivo": "tanque-ancho-gpt", "luz": Color("#a35cff")},
	"tanque_ancho_roto": {"len": 136, "dep": 44, "paredes": "todas", "archivo": "tanque-ancho-roto-gpt", "luz": Color("#7a3dc8")},
	# y el anclaje de pared de las mangueras de mutágeno (6 dic, el dueño; GPT, tools/tubos_especimenes.py): uno por tanque, en la pared de arriba
	"anclaje": {"len": 56, "dep": 10, "alzado": 16.0, "paredes": "", "archivo": "anclaje-gpt"},
	# y las tuberías de acero de las paredes de izquierda y derecha de la sala (GPT): un trozo de 6 casillas que se repite (5 por pared)
	"tubosala": {"len": 192, "dep": 48, "paredes": "lados", "archivo": "tuberias-pared-gpt"},
	# y el armario de bases de datos (GPT), en los huecos de la pared de arriba entre los conectores
	"armariodatos": {"len": 40, "dep": 16, "paredes": "", "archivo": "armario-gpt"},
	# y el panel de mandos del científico, en medio de la sala (6 dic, el dueño; GPT, tools/muebles_gpt.py): de frente, hacia abajo
	"panelmandos": {"len": 112, "dep": 44, "paredes": "", "archivo": "panel-mandos-gpt"},
	# el mismo panel visto por detrás: en la sala con la puerta arriba mira hacia ella (el científico, entre la puerta y el panel)
	"panelmandos_detras": {"len": 112, "dep": 44, "paredes": "", "archivo": "panel-detras-gpt"},
	# Los muebles del laboratorio de Torre Velaria (9 dic, el dueño; GPT, tools/muebles_gpt.py "lab*"): limpios y funcionando, sin
	# destrozar. En la pared de arriba, la campana extractora, la estantería de reactivos y la cabina robótica; sueltos por la sala,
	# las líneas de envasado con su panel de control de pie y su contenedor de cápsulas, las mesas y los reactores
	"labcabina": {"len": 164, "dep": 48, "paredes": "", "archivo": "cabina-robot-gpt"},
	"labestanteria": {"len": 94, "dep": 24, "paredes": "", "archivo": "estanteria-reactivos-gpt"},
	"labcampana": {"len": 82, "dep": 32, "paredes": "", "archivo": "campana-gpt"},
	"lablinea": {"len": 240, "dep": 40, "paredes": "", "archivo": "linea-envasado-gpt"},
	"labpanel": {"len": 28, "dep": 16, "paredes": "", "archivo": "panel-pie-gpt"},
	"labcapsulas": {"len": 60, "dep": 32, "paredes": "", "archivo": "contenedor-capsulas-gpt"},
	"labbrazo": {"len": 112, "dep": 44, "paredes": "", "archivo": "mesa-brazo-gpt"},
	"labmicroscopio": {"len": 144, "dep": 44, "paredes": "", "archivo": "mesa-microscopio-gpt"},
	"labtubos": {"len": 96, "dep": 36, "paredes": "", "archivo": "mesa-tubos-gpt"},
	"labreactor": {"len": 96, "dep": 44, "paredes": "", "archivo": "reactor-gpt"},
	# Los del animalario de la torre (20 dic, el dueño; GPT, tools/muebles_gpt.py "anim*"): la estantería de jaulas con ruedas, entera
	# y reventada por las ratas
	"animjaulas": {"len": 132, "dep": 36, "paredes": "", "archivo": "estanteria-jaulas-gpt"},
	"animjaulas_rota": {"len": 132, "dep": 36, "paredes": "", "archivo": "estanteria-jaulas-rota-gpt"},
	# y el muro de colonias, las cajas de las ratas topo unidas por tubos, para la pared de arriba: entero y reventado
	# (20 dic, el dueño: en la pared, ningún mueble asoma por encima del tabique: de alto, como mucho, 96 más su fondo; por eso 44 y 36)
	"animcolonia": {"len": 208, "dep": 44, "paredes": "", "archivo": "muro-colonias-gpt"},
	"animcolonia_rota": {"len": 208, "dep": 44, "paredes": "", "archivo": "muro-colonias-roto-gpt"},
	# y el terrario de la reina, en el centro: entero, con ella dormida y su luz dentro, y reventado (cuando sale: peligros/terrario_reina.gd)
	"animterrario": {"len": 240, "dep": 48, "paredes": "", "archivo": "terrario-reina-gpt", "luz": Color("#ff8a4a")},
	# y el puesto de vigilancia: la cámara de los túneles, la gráfica (que corre) y el micrófono con el que las escuchaban
	"animpuesto": {"len": 112, "dep": 36, "paredes": "", "archivo": "puesto-vigilancia-gpt", "luz": Color("#4fd07a")},
	# y el carro de comida, con los boniatos y las zanahorias
	"animcarro": {"len": 92, "dep": 28, "paredes": "", "archivo": "carro-comida-gpt"},
	"animterrario_rota": {"len": 240, "dep": 48, "paredes": "", "archivo": "terrario-reina-roto-gpt", "luz": Color("#a33a5a")},
	# (20 dic, el dueño) y los de las otras estancias del animalario, de sus fotos: la mesa de necropsias con su pila, las jaulas de aislamiento
	# con su filtro de aire, la mesa de operaciones con la lámpara encendida y la báscula
	"animnecropsia": {"len": 160, "dep": 44, "paredes": "", "archivo": "mesa-necropsias-gpt"},
	"animfiltro": {"len": 208, "dep": 28, "paredes": "", "archivo": "jaulas-filtro-gpt"},
	"animoperaciones": {"len": 144, "dep": 36, "paredes": "", "archivo": "mesa-operaciones-gpt", "luz": Color("#ffe6c0")},
	"animbascula": {"len": 112, "dep": 32, "paredes": "", "archivo": "bascula-gpt"},
	"animfregadero": {"len": 116, "dep": 30, "paredes": "", "archivo": "fregadero-gpt"},   # (el "lablfregadero", a tamaño de persona)
	# Los de la nave de cultivo del invernadero de la torre (20 dic, el dueño; GPT, tools/muebles_gpt.py "inv*"): el depósito
	# de riego, con su bomba
	"invdeposito": {"len": 184, "dep": 44, "paredes": "", "archivo": "deposito-riego-gpt"},
	# (20 dic, el dueño: «parece el jardín de una persona normal, no de un poderoso laboratorio») y las cámaras de cultivo de cristal, con
	# las flores y con brotes, que sustituyen en la nave a las mesas abiertas y las macetas (quitadas del juego el 31 dic: en git)
	"invcamara": {"len": 208, "dep": 44, "paredes": "", "archivo": "camara-flores-gpt"},
	"invcamarabrotes": {"len": 208, "dep": 44, "paredes": "", "archivo": "camara-brotes-gpt"},
	# y los de la sala de germinación (20 dic, el dueño; de sus fotos): la incubadora de semillas, la estantería de cultivo con luces y la
	# cámara de crecimiento de dos puertas. En la pared, de alto como mucho 96 más su fondo
	"invincubadora": {"len": 112, "dep": 32, "paredes": "", "archivo": "incubadora-gpt"},
	"investanteria": {"len": 128, "dep": 44, "paredes": "", "archivo": "estanteria-luces-gpt"},
	"invcrecimiento": {"len": 136, "dep": 44, "paredes": "", "archivo": "camara-crecimiento-gpt"},
	# y los del secadero y extracción (20 dic, el dueño; de sus fotos): el evaporador rotativo, con el veneno de la flor, y el frigorífico de
	# muestras, con los viales
	"invevaporador": {"len": 88, "dep": 32, "paredes": "", "archivo": "evaporador-gpt"},
	"invfrigorifico": {"len": 116, "dep": 44, "paredes": "", "archivo": "frigorifico-gpt"},
	"invsecador": {"len": 78, "dep": 44, "paredes": "", "archivo": "secador-gpt"},   # (el secador de bandejas, con las flores secándose)
	# y los del vestíbulo de trasplantes (20 dic, el dueño; de sus fotos): la mesa de trasplantes, el fregadero doble y la balda de pared,
	# colgada (su dibujo lleva 20 píxeles transparentes debajo)
	"invmesa": {"len": 144, "dep": 40, "paredes": "", "archivo": "mesa-trasplantes-gpt"},
	"invfregadero": {"len": 160, "dep": 36, "paredes": "", "archivo": "fregadero-doble-gpt"},
	"invbalda": {"len": 128, "dep": 24, "paredes": "", "archivo": "balda-gpt"},
	# y la cabina de guantes (aislador), sobre su bastidor de patas
	# Los de la morgue de la torre (22 dic, el dueño; de sus fotos, GPT, tools/muebles_gpt.py "mor*"): los cajones de los muertos, cerrados
	# y con uno abierto y la bandeja fuera; la camilla con el cuerpo tapado; la mesa de autopsias y su lámpara de pie; el mostrador de la
	# recepción; el incinerador, encendido, y las bolsas de residuos. Lo que luce, en tools/luces_laboratorio.py
	"morcajones": {"len": 174, "dep": 44, "paredes": "", "archivo": "cajones-gpt"},
	"morcajones_abierto": {"len": 174, "dep": 44, "paredes": "", "archivo": "cajones-abierto-gpt"},
	"morcamilla": {"len": 140, "dep": 32, "paredes": "", "archivo": "camilla-gpt"},
	"mormesa": {"len": 184, "dep": 44, "paredes": "", "archivo": "mesa-autopsias-gpt"},
	"morlampara": {"len": 100, "dep": 24, "paredes": "", "archivo": "lampara-gpt", "luz": Color("#eef4ff")},
	"mormostrador": {"len": 200, "dep": 40, "paredes": "", "archivo": "mostrador-gpt"},
	"morincinerador": {"len": 160, "dep": 60, "paredes": "", "archivo": "incinerador-gpt", "luz": Color("#ff9a4a")},
	"morbolsas": {"len": 68, "dep": 30, "paredes": "", "archivo": "bolsas-gpt"},
	# Los de los dormitorios de ensayo de la torre (25 dic, el dueño; de sus fotos, GPT, tools/muebles_gpt.py "dor*"): la cama de hospital,
	# hecha y deshecha, vista desde los pies; el monitor con su gotero; las taquillas; el inodoro de acero y el puesto de vigilancia
	"dorcama": {"len": 66, "dep": 116, "paredes": "", "archivo": "cama-gpt"},
	"dorcama_deshecha": {"len": 66, "dep": 116, "paredes": "", "archivo": "cama-deshecha-gpt"},
	"dormonitor": {"len": 36, "dep": 20, "paredes": "", "archivo": "monitor-gpt"},
	"dortaquillas": {"len": 122, "dep": 32, "paredes": "", "archivo": "taquillas-gpt"},
	"dorinodoro": {"len": 38, "dep": 44, "paredes": "", "archivo": "inodoro-gpt"},
	"dorpuesto": {"len": 200, "dep": 44, "paredes": "", "archivo": "puesto-gpt", "luz": Color("#6fb4e8")},
	# Los del quirófano de la torre (26 dic, el dueño; de sus fotos, GPT, tools/muebles_gpt.py "qui*"): la mesa de operaciones, la máquina de
	# anestesia, el robot cirujano, la mesa del instrumental, el fregadero de los cirujanos y la jaula de las bombonas (de adorno); y la camilla
	# de la morgue sin nadie (tools/camilla_vacia.py)
	"quimesa": {"len": 184, "dep": 44, "paredes": "", "archivo": "mesa-gpt"},
	"quianestesia": {"len": 88, "dep": 36, "paredes": "", "archivo": "anestesia-gpt"},
	"quirobot": {"len": 88, "dep": 44, "paredes": "", "archivo": "robot-gpt"},
	"quiinstrumental": {"len": 108, "dep": 36, "paredes": "", "archivo": "instrumental-gpt"},
	"quifregadero": {"len": 182, "dep": 40, "paredes": "", "archivo": "fregadero-gpt"},
	"quibombonas": {"len": 124, "dep": 36, "paredes": "", "archivo": "bombonas-gpt"},
	# Los de la sala de servidores de la torre (31 dic, el dueño; de sus fotos, GPT, tools/muebles_gpt.py "ser*" y tools/servidores.py): los
	# armarios de servidores, cerrados y abiertos, la máquina de aire, el cuadro eléctrico, las baterías, la mesa del informático joven y el
	# arco de seguridad, en dos mitades (cada una solo choca en su columna: se pasa por debajo)
	"serarmario": {"len": 152, "dep": 32, "paredes": "", "archivo": "armario-gpt"},
	"serarmario_abierto": {"len": 152, "dep": 32, "paredes": "", "archivo": "armario-abierto-gpt"},
	"seraire": {"len": 76, "dep": 32, "paredes": "", "archivo": "aire-gpt"},
	"sercuadro": {"len": 70, "dep": 32, "paredes": "", "archivo": "cuadro-gpt"},
	"serbaterias": {"len": 36, "dep": 32, "paredes": "", "archivo": "baterias-gpt"},
	"serarco_izq": {"len": 16, "dep": 14, "paredes": "", "archivo": "arco-gpt"},
	"serarco_der": {"len": 16, "dep": 14, "paredes": "", "archivo": "arco-gpt"},
	"sermesa": {"len": 176, "dep": 44, "paredes": "", "archivo": "mesa-gpt", "luz": Color("#5fd8e8")},
	# Los de Recursos Humanos de la torre (31 dic, el dueño; de sus fotos, GPT, tools/muebles_gpt.py "rh*" y tools/rrhh.py). La pantalla, colgada
	"rhpuesto": {"len": 184, "dep": 40, "paredes": "", "archivo": "puesto-gpt", "luz": Color("#6fb4e8")},
	"rhdirectivo": {"len": 172, "dep": 44, "paredes": "", "archivo": "mesa-directivo-gpt"},
	"rhlibreria": {"len": 164, "dep": 32, "paredes": "", "archivo": "mueble-despacho-gpt"},
	"rharchivadores": {"len": 130, "dep": 36, "paredes": "", "archivo": "archivadores-gpt"},
	"rhreuniones": {"len": 224, "dep": 48, "paredes": "", "archivo": "mesa-reuniones-gpt"},
	"rhpantalla": {"len": 144, "dep": 10, "paredes": "", "archivo": "pantalla-gpt", "luz": Color("#3fd08a")},
	"rhcocina": {"len": 188, "dep": 40, "paredes": "", "archivo": "cocina-gpt"},
	# Los de la zona de residuos de la torre (31 dic, el dueño; de sus fotos, GPT, tools/muebles_gpt.py "res*" y tools/residuos.py)
	"rescontenedor": {"len": 124, "dep": 36, "paredes": "", "archivo": "contenedor-gpt"},
	"rescontenedor_roto": {"len": 124, "dep": 36, "paredes": "", "archivo": "contenedor-roto-gpt"},
	"resbidones": {"len": 72, "dep": 36, "paredes": "", "archivo": "bidones-gpt"},
	"restanque": {"len": 180, "dep": 40, "paredes": "", "archivo": "tanque-gpt", "luz": Color("#9a4dff")},
	"rescompactadora": {"len": 180, "dep": 44, "paredes": "", "archivo": "compactadora-gpt"},
	"rescubo": {"len": 40, "dep": 26, "paredes": "", "archivo": "cubo-gpt"},
	"morcamilla_vacia": {"len": 140, "dep": 32, "paredes": "", "archivo": "camilla-gpt"},
	"labguantes": {"len": 112, "dep": 40, "paredes": "", "archivo": "cabina-guantes-gpt"},
	# y la silla de laboratorio, de lado (mirando a la izquierda; con "espejo", a la derecha) y por detrás
	"labsilla_lado": {"len": 28, "dep": 20, "paredes": "", "archivo": "silla-lado-gpt"},
	"labsilla_detras": {"len": 28, "dep": 20, "paredes": "", "archivo": "silla-detras-gpt"},
	# (9 dic, el dueño) y los del vestuario y esclusa, de su foto: el lavamanos de acero con sus dispensadores de jabón y el armario de
	# ropa limpia, en la pared de arriba, y el banco de cambio con barandilla, suelto (tools/muebles_gpt.py "labv*")
	"labvlavamanos": {"len": 80, "dep": 24, "paredes": "", "archivo": "lavamanos-gpt"},
	"labvarmario": {"len": 74, "dep": 24, "paredes": "", "archivo": "armario-batas-gpt"},
	"labvbanco": {"len": 128, "dep": 30, "paredes": "", "archivo": "banco-cambio-gpt"},
	# (16 dic, el dueño) y los del lavado y esterilización, de sus fotos: el autoclave, la lavadora de material y el fregadero doble, en la
	# pared de arriba, y el carro y la estantería de material limpio, sueltos (tools/muebles_gpt.py "labl*")
	"lablautoclave": {"len": 88, "dep": 40, "paredes": "", "archivo": "autoclave-gpt"},
	"labllavadora": {"len": 44, "dep": 24, "paredes": "", "archivo": "lavadora-gpt"},
	"lablfregadero": {"len": 76, "dep": 28, "paredes": "lados", "archivo": "fregadero-gpt"},   # (de lado: fregadero-vertical-gpt)
	"lablcarro": {"len": 48, "dep": 20, "paredes": "", "archivo": "carro-gpt"},
	"lablestanteria": {"len": 96, "dep": 22, "paredes": "", "archivo": "estanteria-vidrio-gpt"},
	# (16 dic, el dueño) y los de la sala de residuos, de sus fotos: la compactadora, la estantería con cajas de residuos, el contenedor de
	# cortantes, el cubo rojo de pedal, el bidón azul (redondo: igual desde cualquier pared) y el carro jaula (tools/muebles_gpt.py "labr*")
	"labrcompactadora": {"len": 40, "dep": 30, "paredes": "", "archivo": "compactadora-gpt"},
	"labrestanteria": {"len": 64, "dep": 22, "paredes": "", "archivo": "estanteria-residuos-gpt"},
	"labrmesa": {"len": 70, "dep": 28, "paredes": "", "archivo": "mesa-cortantes-gpt"},   # (16 dic, el dueño: la mesa de acero con los cortantes encima)
	"labrcubo": {"len": 30, "dep": 26, "paredes": "todas", "archivo": "cubo-rojo-gpt"},
	"labrbidon": {"len": 34, "dep": 30, "paredes": "todas", "archivo": "bidon-gpt"},
	"labrbidones": {"len": 98, "dep": 54, "paredes": "", "archivo": "bidon-gpt"},   # (16 dic, el dueño: ocho amontonados en filas; tools/bidones_amontonados.py)
	"labrcarro": {"len": 72, "dep": 32, "paredes": "", "archivo": "carro-jaula-gpt"},
	# y los de la cámara fría y almacén (19 dic, el dueño)
	"labfnevera": {"len": 74, "dep": 24, "paredes": "", "archivo": "nevera-gpt"},
	"labfcongelador": {"len": 52, "dep": 24, "paredes": "", "archivo": "congelador-gpt"},
	"labfcajas": {"len": 70, "dep": 24, "paredes": "", "archivo": "estanteria-cajas-gpt"},
	"labfpale": {"len": 74, "dep": 40, "paredes": "", "archivo": "pale-cajas-gpt"},
	# y su banco, de GPT (tools/muebles_gpt.py): de acero inoxidable con listones de madera, en medio del pasillo (17 nov)
	"bancogaleria": {"len": 96, "dep": 36,  "paredes": "",      "archivo": "banco-galeria-gpt"},
	# el espejo de arco de los probadores de la tienda de ropa, de GPT (tools/muebles_gpt.py; 18 nov, el dueño): en la pared de arriba
	"espejoprobador": {"len": 72, "dep": 6,  "paredes": "todas", "archivo": "ropa/espejo-probador-gpt"},
	# y su puf redondo blanco, de GPT (tools/muebles_gpt.py): en la esquina de arriba a la izquierda de cada probador
	"pufprobador": {"len": 36, "dep": 30, "paredes": "todas", "archivo": "ropa/puf-probador-gpt"},
	# y su gancho doble cromado, de GPT (tools/muebles_gpt.py): de perfil (solo tiene dibujo de lado), en la pared derecha de cada probador
	"ganchoprobador": {"len": 16, "dep": 6, "paredes": "lados", "archivo": "ropa/perchero-probador-gpt"},
	# el aseo de la tienda de ropa: la taquilla, el lavabo, el váter y el banco del vestuario de Johnny, destrozados como el almacén
	# (19 nov, GPT, tools/muebles_gpt.py); tipos propios, para que el vestuario de la sala de mantenimiento y los baños de los pisos sigan igual
	"taquillaropa": {"len": 56, "dep": 36, "paredes": "", "archivo": "ropa/taquilla-destrozada-gpt"},
	"staffsinkropa": {"len": 52, "dep": 40, "paredes": "lados", "archivo": "ropa/lavabo-destrozado-gpt"},
	"stafftoiletropa": {"len": 40, "dep": 52, "paredes": "lados", "archivo": "ropa/vater-destrozado-gpt"},
	"lockerbenchropa": {"len": 128, "dep": 28, "paredes": "todas", "archivo": "ropa/banco-vestuario-destrozado-gpt", "choque_lado": 88},
	# las estanterías del almacén de la tienda de ropa, llenas de ropa doblada (la de los trasteros con montones de GPT, cuatro distintas:
	# tools/ropa_estanterias.py); desde el 19 nov, destrozadas (GPT, tools/muebles_gpt.py), como las cajas
	"ropashelf":  {"len": 88, "dep": 36, "paredes": "", "archivo": "ropa/estanteria1-destrozada-gpt"},
	"ropashelf2": {"len": 88, "dep": 36, "paredes": "", "archivo": "ropa/estanteria2-destrozada-gpt"},
	"ropashelf3": {"len": 88, "dep": 36, "paredes": "", "archivo": "ropa/estanteria3-destrozada-gpt"},
	"ropashelf4": {"len": 88, "dep": 36, "paredes": "", "archivo": "ropa/estanteria4-destrozada-gpt"},
	# los muebles de la sala de venta de la tienda de ropa (18 nov, el dueño; GPT, ropa de los años 90; tools/venta_ropa_gpt.py): a escala 1
	# (el doble de detalle, como la dependienta), así que "len" y "dep" son los píxeles del dibujo
	"ropamodulo": {"len": 155, "dep": 32, "paredes": "", "archivo": "ropa/venta-p1-destrozado-gpt", "escala": 1.0},
	"ropabarra": {"len": 190, "dep": 28, "paredes": "", "archivo": "ropa/venta-p2-destrozado-gpt", "escala": 1.0},
	"ropazapatos": {"len": 103, "dep": 32, "paredes": "", "archivo": "ropa/venta-p3-destrozado-gpt", "escala": 1.0},
	"ropaoval": {"len": 42, "dep": 32, "paredes": "", "archivo": "ropa/venta-p5-destrozado-gpt", "escala": 1.0},
	"ropaperchero1": {"len": 126, "dep": 40, "paredes": "", "archivo": "ropa/venta-s1-destrozado-gpt", "escala": 1.0},
	"ropaperchero2": {"len": 137, "dep": 40, "paredes": "", "archivo": "ropa/venta-s2-destrozado-gpt", "escala": 1.0},
	"roparuedas": {"len": 85, "dep": 36, "paredes": "", "archivo": "ropa/venta-s3-destrozado-gpt", "escala": 1.0},
	"ropamesa": {"len": 149, "dep": 44, "paredes": "", "archivo": "ropa/venta-s4-destrozado-gpt", "escala": 1.0},
	"ropatarimas": {"len": 100, "dep": 56, "paredes": "", "archivo": "ropa/venta-s5-destrozado-gpt", "escala": 1.0},
	"ropamaniqui1": {"len": 29, "dep": 24, "paredes": "", "archivo": "ropa/venta-m1-destrozado-gpt", "escala": 1.0},
	"ropamaniqui2": {"len": 35, "dep": 24, "paredes": "", "archivo": "ropa/venta-m2-destrozado-gpt", "escala": 1.0},
	"ropamaniqui3": {"len": 30, "dep": 24, "paredes": "", "archivo": "ropa/venta-m3-destrozado-gpt", "escala": 1.0},
	"ropamaniqui4": {"len": 32, "dep": 24, "paredes": "", "archivo": "ropa/venta-m4-destrozado-gpt", "escala": 1.0},
	"ropamostrador": {"len": 229, "dep": 48, "paredes": "", "archivo": "ropa/venta-caja-destrozado-gpt", "escala": 1.0},
	# el mostrador de cobro de la ferretería (24 nov, el dueño; GPT, tools/muebles_ferreteria_gpt.py): el mismo por los dos lados,
	# desde el del cliente (la tienda normal) y desde el del dependiente (la inversa, que se entra por arriba)
	"ferremostrador":  {"len": 164, "dep": 48, "paredes": "", "archivo": "centro/mostrador-ferreteria-gpt", "escala": 1.0},
	"ferremostrador2": {"len": 164, "dep": 48, "paredes": "", "archivo": "centro/mostrador-ferreteria-dentro-gpt", "escala": 1.0},
	# tres palés de sacos de cemento (24 nov, el dueño; GPT): lleno, a medio gastar y con el plástico roto
	"ferrepale1": {"len": 80, "dep": 48, "paredes": "", "archivo": "centro/pale-cemento-gpt", "escala": 1.0},
	"ferrepale2": {"len": 80, "dep": 48, "paredes": "", "archivo": "centro/pale-cemento2-gpt", "escala": 1.0},
	"ferrepale3": {"len": 80, "dep": 48, "paredes": "", "archivo": "centro/pale-cemento3-gpt", "escala": 1.0},
	# dos montones de latas de pintura (24 nov, el dueño; GPT): uno alto y otro bajo y ancho, con las latas del mismo tamaño
	"ferrelatas1": {"len": 94, "dep": 48, "paredes": "", "archivo": "centro/latas-pintura-gpt", "escala": 1.0},
	"ferrelatas2": {"len": 116, "dep": 48, "paredes": "", "archivo": "centro/latas-pintura2-gpt", "escala": 1.0},
	# una transpaleta naranja, de lado (24 nov, el dueño; GPT; el asa y la rendija entre las horquillas, huecas)
	"ferretranspaleta": {"len": 110, "dep": 40, "paredes": "", "archivo": "centro/transpaleta-gpt", "escala": 1.0},
	# una escalera de tijera de aluminio, abierta y en diagonal (24 nov, el dueño; GPT; los huecos entre los peldaños, huecos)
	"ferreescalera": {"len": 72, "dep": 40, "paredes": "", "archivo": "centro/escalera-gpt", "escala": 1.0},
	# una carretilla de obra roja, en diagonal (24 nov, el dueño; GPT; los huecos entre los tubos, huecos)
	"ferrecarretilla": {"len": 100, "dep": 40, "paredes": "", "archivo": "centro/carretilla-gpt", "escala": 1.0},
	# dos góndolas de panel perforado, de tornillería y de cerrajería (24 nov, el dueño; GPT): el mismo mueble, con distinto género
	"ferregondola1": {"len": 140, "dep": 40, "paredes": "", "archivo": "centro/gondola-tornillos-gpt", "escala": 1.0},
	"ferregondola2": {"len": 140, "dep": 40, "paredes": "", "archivo": "centro/gondola-tornillos2-gpt", "escala": 1.0},
	# para el taller de la ferretería (24 nov, el dueño; GPT): un palé de bloques y un montón de tablones y barras, tapados con una lona
	"ferrelona1": {"len": 86, "dep": 48, "paredes": "", "archivo": "centro/lona-bloques-gpt", "escala": 1.0},
	"ferrelona2": {"len": 150, "dep": 40, "paredes": "", "archivo": "centro/lona-tablones-gpt", "escala": 1.0},
	# más para el taller (24 nov, el dueño; GPT): el banco de trabajo, el carro de herramientas, la hormigonera, los bidones y la estantería
	"ferrebanco": {"len": 150, "dep": 40, "paredes": "", "archivo": "centro/banco-taller-gpt", "escala": 1.0},
	"ferrecarro": {"len": 60, "dep": 36, "paredes": "", "archivo": "centro/carro-herramientas-gpt", "escala": 1.0},
	"ferrehormigonera": {"len": 88, "dep": 44, "paredes": "", "archivo": "centro/hormigonera-gpt", "escala": 1.0},
	"ferrebidones": {"len": 120, "dep": 48, "paredes": "", "archivo": "centro/bidones-gpt", "escala": 1.0},
	"ferreestanteria": {"len": 76, "dep": 32, "paredes": "", "archivo": "centro/estanteria-taller-gpt", "escala": 1.0},
	# los montones de cajas del almacén de la ferretería (24 nov, el dueño): taladros, tornillería, pintura, azulejos y fontanería
	"ferrecajas1": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/cajas-ferreteria-gpt", "escala": 1.0},
	"ferrecajas2": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/cajas-ferreteria2-gpt", "escala": 1.0},
	"ferrecajas3": {"len": 66, "dep": 36, "paredes": "", "archivo": "centro/cajas-ferreteria3-gpt", "escala": 1.0},
	"ferrecajas4": {"len": 56, "dep": 36, "paredes": "", "archivo": "centro/cajas-ferreteria4-gpt", "escala": 1.0},
	"ferrecajas5": {"len": 66, "dep": 36, "paredes": "", "archivo": "centro/cajas-ferreteria5-gpt", "escala": 1.0},
	# las estanterías del almacén de la ferretería (24 nov, el dueño), de la medida de las de ropa
	"ferrebalda1": {"len": 88, "dep": 36, "paredes": "", "archivo": "centro/estanteria-almacen-ferreteria-gpt", "escala": 1.0},
	"ferrebalda2": {"len": 88, "dep": 36, "paredes": "", "archivo": "centro/estanteria-almacen-ferreteria2-gpt", "escala": 1.0},
	"ferrebalda3": {"len": 88, "dep": 36, "paredes": "", "archivo": "centro/estanteria-almacen-ferreteria3-gpt", "escala": 1.0},
	"ferrebalda4": {"len": 88, "dep": 36, "paredes": "", "archivo": "centro/estanteria-almacen-ferreteria4-gpt", "escala": 1.0},
	# la carretilla de mano del almacén de la ferretería (24 nov, el dueño), de la medida de la de ropa
	"ferrecarretillamano": {"len": 40, "dep": 28, "paredes": "", "archivo": "centro/carretilla-almacen-ferreteria-gpt", "escala": 1.0},
	# (24 nov, el dueño) tres más para la sala de venta: el expositor de herramientas de jardín, la cesta de ofertas y el palé de malla
	"ferrejardin": {"len": 120, "dep": 40, "paredes": "", "archivo": "centro/expositor-jardin-gpt", "escala": 1.0},
	"ferrecesta": {"len": 90, "dep": 40, "paredes": "", "archivo": "centro/cesta-ofertas-gpt", "escala": 1.0},
	"ferremalla": {"len": 82, "dep": 48, "paredes": "", "archivo": "centro/pale-malla-gpt", "escala": 1.0},
	# los muebles de la farmacia (24 nov, el dueño; GPT desde fotos suyas, tools/muebles_farmacia_gpt.py): el mostrador por los dos
	# lados (el del cliente, la tienda normal, y el de la farmacéutica, la inversa), dos góndolas (medicinas y bebé), una vitrina de
	# cristal, un expositor en torre, uno de cepillos con ruedas, una mesa de cosmética, unas sillas de espera, una fuente de agua,
	# la estantería del almacén y el robot dispensador de la rebotica
	"farmamostrador":  {"len": 164, "dep": 48, "paredes": "", "archivo": "centro/mostrador-farmacia-gpt", "escala": 1.0},
	"farmamostrador2": {"len": 164, "dep": 48, "paredes": "", "archivo": "centro/mostrador-farmacia-dentro-gpt", "escala": 1.0},
	# (24 nov, el dueño) el segundo mostrador, con otras cosas encima y otros destrozos, por los dos lados
	"farmamostrador3": {"len": 164, "dep": 48, "paredes": "", "archivo": "centro/mostrador-farmacia2-gpt", "escala": 1.0},
	"farmamostrador4": {"len": 164, "dep": 48, "paredes": "", "archivo": "centro/mostrador-farmacia2-dentro-gpt", "escala": 1.0},
	"farmagondola1": {"len": 140, "dep": 40, "paredes": "", "archivo": "centro/gondola-medicinas-gpt", "escala": 1.0},
	"farmagondola2": {"len": 140, "dep": 40, "paredes": "", "archivo": "centro/gondola-bebe-gpt", "escala": 1.0},
	"farmagondola3": {"len": 140, "dep": 40, "paredes": "", "archivo": "centro/gondola-vitaminas-gpt", "escala": 1.0},
	"farmavitrina2": {"len": 150, "dep": 40, "paredes": "", "archivo": "centro/vitrina-farmacia2-gpt", "escala": 1.0},
	"farmavitrina": {"len": 150, "dep": 40, "paredes": "", "archivo": "centro/vitrina-farmacia-gpt", "escala": 1.0},
	"farmatorre": {"len": 64, "dep": 44, "paredes": "", "archivo": "centro/expositor-torre-gpt", "escala": 1.0},
	"farmacepillos": {"len": 52, "dep": 32, "paredes": "", "archivo": "centro/expositor-cepillos-gpt", "escala": 1.0},
	"farmacosmetica": {"len": 130, "dep": 48, "paredes": "", "archivo": "centro/mesa-cosmetica-gpt", "escala": 1.0},
	"farmasillas": {"len": 110, "dep": 36, "paredes": "", "archivo": "centro/sillas-espera-gpt", "escala": 1.0},
	"farmagarrafa": {"len": 32, "dep": 28, "paredes": "", "archivo": "centro/garrafa-agua-gpt", "escala": 1.0},
	"farmabalda1": {"len": 88, "dep": 36, "paredes": "", "archivo": "centro/estanteria-almacen-farmacia-gpt", "escala": 1.0},
	"farmabalda2": {"len": 88, "dep": 36, "paredes": "", "archivo": "centro/estanteria-almacen-farmacia2-gpt", "escala": 1.0},
	"farmabalda3": {"len": 88, "dep": 36, "paredes": "", "archivo": "centro/estanteria-almacen-farmacia3-gpt", "escala": 1.0},
	"farmabalda4": {"len": 88, "dep": 36, "paredes": "", "archivo": "centro/estanteria-almacen-farmacia4-gpt", "escala": 1.0},
	# (24 nov, el dueño) los palets del almacén, en vez de las cajas de cartón de la ropa: de cajas de botellas de suero, medio vacío,
	# de cajas de bolsas de suero, derrumbado y de garrafas
	"farmapalet1": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/palet-suero-gpt", "escala": 1.0},
	"farmapalet2": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/palet-suero2-gpt", "escala": 1.0},
	"farmapalet3": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/palet-suero3-gpt", "escala": 1.0},
	"farmapalet4": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/palet-suero4-gpt", "escala": 1.0},
	"farmapalet5": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/palet-suero5-gpt", "escala": 1.0},
	# (24 nov, el dueño) la carretilla del almacén, como la de la ropa pero con cajas de suero
	"farmacarretilla": {"len": 40, "dep": 28, "paredes": "", "archivo": "centro/carretilla-farmacia-gpt", "escala": 1.0},
	"farmarobot": {"len": 150, "dep": 48, "paredes": "", "archivo": "centro/robot-farmacia-gpt", "escala": 1.0},
	# (24 nov, el dueño) otros tres robots: con el brazo arriba, con la puerta abierta y apagado y quemado
	"farmarobot2": {"len": 150, "dep": 48, "paredes": "", "archivo": "centro/robot-farmacia2-gpt", "escala": 1.0},
	"farmarobot3": {"len": 150, "dep": 48, "paredes": "", "archivo": "centro/robot-farmacia3-gpt", "escala": 1.0},
	"farmarobot4": {"len": 150, "dep": 48, "paredes": "", "archivo": "centro/robot-farmacia4-gpt", "escala": 1.0},
	# (24 nov, el dueño) lo demás del laboratorio: las dos mesas en isla con su estante alto (la de los microscopios y la del baño
	# maría), la mesa de acero con cajones, el carro de acero y el cubo de residuos
	"farmaisla1": {"len": 160, "dep": 44, "paredes": "", "archivo": "centro/mesa-laboratorio-gpt", "escala": 1.0},
	"farmaisla2": {"len": 160, "dep": 44, "paredes": "", "archivo": "centro/mesa-laboratorio2-gpt", "escala": 1.0},
	"farmaacero": {"len": 136, "dep": 40, "paredes": "", "archivo": "centro/mesa-acero-gpt", "escala": 1.0},
	"farmacarro": {"len": 56, "dep": 28, "paredes": "", "archivo": "centro/carro-acero-gpt", "escala": 1.0},
	"farmaresiduos": {"len": 48, "dep": 28, "paredes": "", "archivo": "centro/contenedor-residuos-gpt", "escala": 1.0},
	# (25 nov, el dueño) la cámara frigorífica del supermercado, de GPT (tools/muebles_supermercado_gpt.py): la misma estantería de acero
	# helada con verdura, carne, lácteos y saqueada (85 × 136: más anchas se salían por encima de la pared), la burra de embutidos, el
	# palé de cajas de verdura y el colgador de carne
	"camarabalda1": {"len": 85, "dep": 36, "paredes": "", "archivo": "centro/estanteria-camara-verdura-gpt", "escala": 1.0},
	"camarabalda2": {"len": 85, "dep": 36, "paredes": "", "archivo": "centro/estanteria-camara-carne-gpt", "escala": 1.0},
	"camarabalda3": {"len": 85, "dep": 36, "paredes": "", "archivo": "centro/estanteria-camara-lacteos-gpt", "escala": 1.0},
	"camarabalda4": {"len": 86, "dep": 36, "paredes": "", "archivo": "centro/estanteria-camara-saqueada-gpt", "escala": 1.0},
	"camaraburra": {"len": 88, "dep": 36, "paredes": "", "archivo": "centro/burra-embutidos-gpt", "escala": 1.0},
	"camarapale": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/pale-verduras-gpt", "escala": 1.0},
	"camaracolgador": {"len": 160, "dep": 40, "paredes": "", "archivo": "centro/colgador-carne-gpt", "escala": 1.0},
	# (25 nov, el dueño) la línea de cajas de la sala de venta del supermercado, de GPT: la misma caja con tres destrozos (abandonada a
	# mitad de compra, con el monitor arrancado y saqueada), vista desde el cliente (en la normal) y desde la cajera (en la inversa,
	# las «dentro»), y el arco antirrobo que va a los lados de la entrada
	"supercaja1": {"len": 160, "dep": 48, "paredes": "", "archivo": "centro/caja-super-gpt", "escala": 1.0},
	"supercaja2": {"len": 160, "dep": 48, "paredes": "", "archivo": "centro/caja-super2-gpt", "escala": 1.0},
	"supercaja3": {"len": 160, "dep": 48, "paredes": "", "archivo": "centro/caja-super3-gpt", "escala": 1.0},
	"supercaja1dentro": {"len": 160, "dep": 48, "paredes": "", "archivo": "centro/caja-super-dentro-gpt", "escala": 1.0},
	"supercaja2dentro": {"len": 160, "dep": 48, "paredes": "", "archivo": "centro/caja-super2-dentro-gpt", "escala": 1.0},
	"supercaja3dentro": {"len": 160, "dep": 48, "paredes": "", "archivo": "centro/caja-super3-dentro-gpt", "escala": 1.0},
	"superarco": {"len": 24, "dep": 16, "paredes": "", "archivo": "centro/arco-antirrobo-gpt", "escala": 1.0},
	# (26 nov, el dueño) el resto de la sala de venta del supermercado, de GPT desde fotos suyas: los mostradores de carnicería, charcutería
	# y pescadería, desde el cliente y desde dentro; la panadería, la nevera alta de congelados, el arcón, la nevera de carne envasada y las
	# góndolas de aceite, de cajas y de higiene
	"supercarne": {"len": 208, "dep": 48, "paredes": "", "archivo": "centro/mostrador-carniceria-gpt", "escala": 1.0},
	"supercarnedentro": {"len": 208, "dep": 48, "paredes": "", "archivo": "centro/mostrador-carniceria-dentro-gpt", "escala": 1.0},
	"supercharcu": {"len": 208, "dep": 48, "paredes": "", "archivo": "centro/mostrador-charcuteria-gpt", "escala": 1.0},
	"supercharcudentro": {"len": 208, "dep": 48, "paredes": "", "archivo": "centro/mostrador-charcuteria-dentro-gpt", "escala": 1.0},
	"superpescado": {"len": 208, "dep": 48, "paredes": "", "archivo": "centro/mostrador-pescaderia-gpt", "escala": 1.0},
	"superpescadodentro": {"len": 208, "dep": 48, "paredes": "", "archivo": "centro/mostrador-pescaderia-dentro-gpt", "escala": 1.0},
	"superpan": {"len": 192, "dep": 48, "paredes": "", "archivo": "centro/mueble-panaderia-gpt", "escala": 1.0},
	"supernevera": {"len": 128, "dep": 40, "paredes": "", "archivo": "centro/nevera-congelados-gpt", "escala": 1.0},
	"superarcon": {"len": 160, "dep": 40, "paredes": "", "archivo": "centro/arcon-congelador-gpt", "escala": 1.0},
	"supercarnenevera": {"len": 160, "dep": 40, "paredes": "", "archivo": "centro/nevera-carne-gpt", "escala": 1.0},
	"supergondola1": {"len": 160, "dep": 40, "paredes": "", "archivo": "centro/gondola-aceite-gpt", "escala": 1.0},
	"supergondola2": {"len": 160, "dep": 40, "paredes": "", "archivo": "centro/gondola-cajas-gpt", "escala": 1.0},
	"supergondola3": {"len": 160, "dep": 40, "paredes": "", "archivo": "centro/gondola-higiene-gpt", "escala": 1.0},
	# (26 nov, el dueño) el almacén del supermercado: los muebles del de la tienda de ropa, redibujados por GPT con comida y recortados de
	# una sola imagen
	"superestante1": {"len": 84, "dep": 36, "paredes": "", "archivo": "centro/estante-super1-gpt", "escala": 1.0},
	"superestante2": {"len": 84, "dep": 36, "paredes": "", "archivo": "centro/estante-super2-gpt", "escala": 1.0},
	"superestante3": {"len": 84, "dep": 36, "paredes": "", "archivo": "centro/estante-super3-gpt", "escala": 1.0},
	"superestante4": {"len": 84, "dep": 36, "paredes": "", "archivo": "centro/estante-super4-gpt", "escala": 1.0},
	"superbultos1": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/bultos-super1-gpt", "escala": 1.0},
	"superbultos2": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/bultos-super2-gpt", "escala": 1.0},
	"superbultos3": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/bultos-super3-gpt", "escala": 1.0},
	"superbultos4": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/bultos-super4-gpt", "escala": 1.0},
	"superbultos5": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/bultos-super5-gpt", "escala": 1.0},
	"supercarretilla": {"len": 46, "dep": 28, "paredes": "", "archivo": "centro/carretilla-super-gpt", "escala": 1.0},
	# (29 nov, el dueño) la cocina del restaurante, de GPT desde cuatro fotos suyas (todo de acero inoxidable cepillado, con grasa,
	# hollín y sangre; tools/muebles_restaurante_gpt.py): la cocina de seis fuegos con su horno y la freidora doble (los focos del fuego,
	# Peligros.FOGONES), la mesa de trabajo, la isla central, el fregadero, la estantería de ollas, la nevera de dos puertas, el horno de
	# convección y el cubo de basura. Los de pared, con 64 o menos de fondo para que la campana y la barra de cacharros
	# (mapa.PANELES_TIENDA) se vean encima
	"cocinafogones": {"len": 112, "dep": 64, "paredes": "", "archivo": "centro/restaurante-cocina-fogones-gpt", "escala": 1.0},
	"cocinafreidora": {"len": 64, "dep": 64, "paredes": "", "archivo": "centro/restaurante-cocina-freidora-gpt", "escala": 1.0},
	"cocinamesa": {"len": 104, "dep": 48, "paredes": "", "archivo": "centro/restaurante-cocina-mesa-gpt", "escala": 1.0},
	"cocinaisla": {"len": 176, "dep": 72, "paredes": "", "archivo": "centro/restaurante-cocina-isla-gpt", "escala": 1.0},
	"cocinafregadero": {"len": 128, "dep": 56, "paredes": "", "archivo": "centro/restaurante-cocina-fregadero-gpt", "escala": 1.0},
	"cocinaestanteria": {"len": 80, "dep": 36, "paredes": "", "archivo": "centro/restaurante-cocina-estanteria-gpt", "escala": 1.0},
	"cocinanevera": {"len": 80, "dep": 48, "paredes": "", "archivo": "centro/restaurante-cocina-nevera-gpt", "escala": 1.0},
	"cocinahorno": {"len": 72, "dep": 48, "paredes": "", "archivo": "centro/restaurante-cocina-horno-gpt", "escala": 1.0},
	"cocinacubo": {"len": 48, "dep": 32, "paredes": "", "archivo": "centro/restaurante-cocina-cubo-gpt", "escala": 1.0},
	# (28 nov, el dueño) el comedor del restaurante, de GPT desde una foto suya (madera clara, cuero coñac y verde salvia;
	# tools/muebles_restaurante_gpt.py): la mesa para dos con sus sillas (y la misma, volcada), la de cuatro con mantel y sillas de mimbre, el
	# banco corrido, la barra (desde el cliente y desde el camarero), el botellero, el taburete, la jardinera, el atril y el aparador. Las mesas
	# chocan solo por la mesa y la silla de delante (la de detrás se dibuja encima del suelo que queda libre por detrás); la rota, por su mesa
	# (los trozos del suelo se pisan)
	"comedormesa2": {"len": 72, "dep": 64, "paredes": "", "archivo": "centro/restaurante-mesa-dos-gpt", "escala": 1.0},
	"comedormesa2rota": {"len": 80, "dep": 64, "paredes": "", "archivo": "centro/restaurante-mesa-dos-rota-gpt", "escala": 1.0},
	"comedormesa4": {"len": 136, "dep": 72, "paredes": "", "archivo": "centro/restaurante-mesa-cuatro-gpt", "escala": 1.0},
	"comedorbarra": {"len": 256, "dep": 32, "paredes": "", "archivo": "centro/restaurante-barra-gpt", "escala": 1.0},
	"comedorbarradentro": {"len": 256, "dep": 32, "paredes": "", "archivo": "centro/restaurante-barra-dentro-gpt", "escala": 1.0},
	"comedorbotellero": {"len": 84, "dep": 36, "paredes": "", "archivo": "centro/restaurante-botellero-gpt", "escala": 1.0},
	"comedortaburete": {"len": 24, "dep": 20, "paredes": "", "archivo": "centro/restaurante-taburete-gpt", "escala": 1.0},
	"comedorjardinera": {"len": 144, "dep": 28, "paredes": "", "archivo": "centro/restaurante-jardinera-gpt", "escala": 1.0},
	"comedoratril": {"len": 36, "dep": 24, "paredes": "", "archivo": "centro/restaurante-atril-gpt", "escala": 1.0},
	"comedoraparador": {"len": 112, "dep": 36, "paredes": "", "archivo": "centro/restaurante-aparador-gpt", "escala": 1.0},
	# (29 nov, el dueño) la sala de venta de la joyería, de GPT desde fotos suyas (vitrinas de cristal con perfiles de aluminio y fondo de
	# madera clara, mostrador de madera; saqueado: cristales rotos, sangre y polvo; tools/muebles_joyeria_gpt.py): las vitrinas altas de
	# pared (la de joyas, la de collares y la torre de relojes), la baja de cristal en isla y el mostrador con la caja (desde el cliente y
	# desde el dependiente)
	"joyavitrinaalta": {"len": 68, "dep": 32, "paredes": "", "archivo": "centro/joyeria-vitrina-alta-gpt", "escala": 1.0},
	"joyavitrinacollares": {"len": 68, "dep": 32, "paredes": "", "archivo": "centro/joyeria-vitrina-collares-gpt", "escala": 1.0},
	"joyatorre": {"len": 44, "dep": 32, "paredes": "", "archivo": "centro/joyeria-torre-relojes-gpt", "escala": 1.0},
	# (1 dic, el dueño) las altas, iguales pero distintas, para que no se repitan en la misma pared (de GPT: joyeria-<nombre>-<n>-gpt)
	"joyavitrinaalta2": {"len": 68, "dep": 32, "paredes": "", "archivo": "centro/joyeria-vitrina-alta-2-gpt", "escala": 1.0},
	"joyavitrinaalta3": {"len": 68, "dep": 32, "paredes": "", "archivo": "centro/joyeria-vitrina-alta-3-gpt", "escala": 1.0},
	"joyavitrinaalta4": {"len": 68, "dep": 32, "paredes": "", "archivo": "centro/joyeria-vitrina-alta-4-gpt", "escala": 1.0},
	"joyavitrinaalta5": {"len": 68, "dep": 32, "paredes": "", "archivo": "centro/joyeria-vitrina-alta-5-gpt", "escala": 1.0},
	"joyavitrinaalta6": {"len": 68, "dep": 32, "paredes": "", "archivo": "centro/joyeria-vitrina-alta-6-gpt", "escala": 1.0},
	"joyavitrinacollares2": {"len": 68, "dep": 32, "paredes": "", "archivo": "centro/joyeria-vitrina-collares-2-gpt", "escala": 1.0},
	"joyavitrinacollares3": {"len": 68, "dep": 32, "paredes": "", "archivo": "centro/joyeria-vitrina-collares-3-gpt", "escala": 1.0},
	"joyatorre2": {"len": 44, "dep": 32, "paredes": "", "archivo": "centro/joyeria-torre-relojes-2-gpt", "escala": 1.0},
	"joyatorre3": {"len": 44, "dep": 32, "paredes": "", "archivo": "centro/joyeria-torre-relojes-3-gpt", "escala": 1.0},
	"joyatorre4": {"len": 44, "dep": 32, "paredes": "", "archivo": "centro/joyeria-torre-relojes-4-gpt", "escala": 1.0},
	# (1 dic, el dueño) doce iguales pero distintas, una para cada sitio de la sala de venta (de GPT: joyeria-vitrina-baja-<n>-gpt)
	"joyavitrinabaja1": {"len": 96, "dep": 44, "paredes": "", "archivo": "centro/joyeria-vitrina-baja-1-gpt", "escala": 1.0},
	"joyavitrinabaja2": {"len": 96, "dep": 44, "paredes": "", "archivo": "centro/joyeria-vitrina-baja-2-gpt", "escala": 1.0},
	"joyavitrinabaja3": {"len": 96, "dep": 44, "paredes": "", "archivo": "centro/joyeria-vitrina-baja-3-gpt", "escala": 1.0},
	"joyavitrinabaja4": {"len": 96, "dep": 44, "paredes": "", "archivo": "centro/joyeria-vitrina-baja-4-gpt", "escala": 1.0},
	"joyavitrinabaja5": {"len": 96, "dep": 44, "paredes": "", "archivo": "centro/joyeria-vitrina-baja-5-gpt", "escala": 1.0},
	"joyavitrinabaja6": {"len": 96, "dep": 44, "paredes": "", "archivo": "centro/joyeria-vitrina-baja-6-gpt", "escala": 1.0},
	"joyavitrinabaja7": {"len": 96, "dep": 44, "paredes": "", "archivo": "centro/joyeria-vitrina-baja-7-gpt", "escala": 1.0},
	"joyavitrinabaja8": {"len": 96, "dep": 44, "paredes": "", "archivo": "centro/joyeria-vitrina-baja-8-gpt", "escala": 1.0},
	"joyavitrinabaja9": {"len": 96, "dep": 44, "paredes": "", "archivo": "centro/joyeria-vitrina-baja-9-gpt", "escala": 1.0},
	"joyavitrinabaja10": {"len": 96, "dep": 44, "paredes": "", "archivo": "centro/joyeria-vitrina-baja-10-gpt", "escala": 1.0},
	"joyavitrinabaja11": {"len": 96, "dep": 44, "paredes": "", "archivo": "centro/joyeria-vitrina-baja-11-gpt", "escala": 1.0},
	"joyavitrinabaja12": {"len": 96, "dep": 44, "paredes": "", "archivo": "centro/joyeria-vitrina-baja-12-gpt", "escala": 1.0},
	"joyamostrador": {"len": 192, "dep": 40, "paredes": "", "archivo": "centro/joyeria-mostrador-gpt", "escala": 1.0},
	"joyamostradordentro": {"len": 192, "dep": 40, "paredes": "", "archivo": "centro/joyeria-mostrador-dentro-gpt", "escala": 1.0},
	# (30 nov, el dueño) y los de su cámara acorazada (de fotos suyas de cámaras de bancos): la estantería de lingotes (medio saqueada y
	# casi vacía), el palé de lingotes, el bloque de cajas de seguridad en isla y una caja arrancada en el suelo
	"joyalingotes": {"len": 96, "dep": 32, "paredes": "", "archivo": "centro/joyeria-estanteria-lingotes-gpt", "escala": 1.0},
	"joyalingotesvacia": {"len": 96, "dep": 32, "paredes": "", "archivo": "centro/joyeria-estanteria-lingotes-vacia-gpt", "escala": 1.0},
	# (1 dic, el dueño) la estantería de lingotes, igual pero distinta, para que no se repita en la cámara
	"joyalingotes2": {"len": 96, "dep": 32, "paredes": "", "archivo": "centro/joyeria-estanteria-lingotes-2-gpt", "escala": 1.0},
	"joyalingotes3": {"len": 96, "dep": 32, "paredes": "", "archivo": "centro/joyeria-estanteria-lingotes-3-gpt", "escala": 1.0},
	"joyalingotes4": {"len": 96, "dep": 32, "paredes": "", "archivo": "centro/joyeria-estanteria-lingotes-4-gpt", "escala": 1.0},
	"joyalingotes5": {"len": 96, "dep": 32, "paredes": "", "archivo": "centro/joyeria-estanteria-lingotes-5-gpt", "escala": 1.0},
	"joyalingotes6": {"len": 96, "dep": 32, "paredes": "", "archivo": "centro/joyeria-estanteria-lingotes-6-gpt", "escala": 1.0},
	# (1 dic, el dueño) el palé, igual pero distinto: uno en cada esquina de la cámara
	"joyapale1": {"len": 60, "dep": 36, "paredes": "", "archivo": "centro/joyeria-pale-lingotes-1-gpt", "escala": 1.0},
	"joyapale2": {"len": 60, "dep": 36, "paredes": "", "archivo": "centro/joyeria-pale-lingotes-2-gpt", "escala": 1.0},
	"joyapale3": {"len": 60, "dep": 36, "paredes": "", "archivo": "centro/joyeria-pale-lingotes-3-gpt", "escala": 1.0},
	"joyapale4": {"len": 60, "dep": 36, "paredes": "", "archivo": "centro/joyeria-pale-lingotes-4-gpt", "escala": 1.0},
	"joyabloque": {"len": 128, "dep": 40, "paredes": "", "archivo": "centro/joyeria-bloque-cajas-gpt", "escala": 1.0},
	# (1 dic, el dueño) el bloque de cajas, igual pero distinto, para que los ocho de la cámara no se repitan
	"joyabloque1": {"len": 128, "dep": 40, "paredes": "", "archivo": "centro/joyeria-bloque-cajas-1-gpt", "escala": 1.0},
	"joyabloque2": {"len": 128, "dep": 40, "paredes": "", "archivo": "centro/joyeria-bloque-cajas-2-gpt", "escala": 1.0},
	"joyabloque3": {"len": 128, "dep": 40, "paredes": "", "archivo": "centro/joyeria-bloque-cajas-3-gpt", "escala": 1.0},
	"joyabloque4": {"len": 128, "dep": 40, "paredes": "", "archivo": "centro/joyeria-bloque-cajas-4-gpt", "escala": 1.0},
	"joyabloque5": {"len": 128, "dep": 40, "paredes": "", "archivo": "centro/joyeria-bloque-cajas-5-gpt", "escala": 1.0},
	"joyabloque6": {"len": 128, "dep": 40, "paredes": "", "archivo": "centro/joyeria-bloque-cajas-6-gpt", "escala": 1.0},
	"joyabloque7": {"len": 128, "dep": 40, "paredes": "", "archivo": "centro/joyeria-bloque-cajas-7-gpt", "escala": 1.0},
	# (1 dic, el dueño) los de la trastienda (el almacén de la joyería), como los del de la electrónica: las estanterías con joyas,
	# los palés y los montones de cajas, iguales pero distintos, y la carretilla con la caja fuerte
	"joyabalda1": {"len": 88, "dep": 36, "paredes": "", "archivo": "centro/joyeria-estanteria-almacen-1-gpt", "escala": 1.0},
	"joyabalda2": {"len": 88, "dep": 36, "paredes": "", "archivo": "centro/joyeria-estanteria-almacen-2-gpt", "escala": 1.0},
	"joyabalda3": {"len": 88, "dep": 36, "paredes": "", "archivo": "centro/joyeria-estanteria-almacen-3-gpt", "escala": 1.0},
	"joyabalda4": {"len": 88, "dep": 36, "paredes": "", "archivo": "centro/joyeria-estanteria-almacen-4-gpt", "escala": 1.0},
	"joyapalet1": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/joyeria-pale-almacen-1-gpt", "escala": 1.0},
	"joyapalet2": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/joyeria-pale-almacen-2-gpt", "escala": 1.0},
	"joyapalet3": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/joyeria-pale-almacen-3-gpt", "escala": 1.0},
	"joyacajas1": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/joyeria-cajas-almacen-1-gpt", "escala": 1.0},
	"joyacajas2": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/joyeria-cajas-almacen-2-gpt", "escala": 1.0},
	"joyacajas3": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/joyeria-cajas-almacen-3-gpt", "escala": 1.0},
	"joyacarretilla": {"len": 40, "dep": 28, "paredes": "", "archivo": "centro/joyeria-carretilla-almacen-gpt", "escala": 1.0},
	# (27 nov, el dueño) la sala de juegos en red de la electrónica, de GPT (tools/muebles_electronica_gpt.py): el puesto de dos jugadores
	# (la mesa con sus monitores y sus torres de luces, y sus dos sillas gamer delante: lo hondo, la mesa y las sillas) con tres destrozos
	# (abandonado, destrozado y saqueado). (27 nov) Con "luz", echan una luz de ese
	# color en el suelo de delante, como los neones (mapa.gd, poner_luz_de_color; lo que luce del dibujo, mueble.gd)
	"juegospuesto1": {"len": 128, "dep": 64, "paredes": "", "archivo": "centro/puesto-juegos1-gpt", "escala": 1.0, "luz": Color("#8a86ff")},
	"juegospuesto2": {"len": 128, "dep": 64, "paredes": "", "archivo": "centro/puesto-juegos2-gpt", "escala": 1.0, "luz": Color("#8a86ff")},
	"juegospuesto3": {"len": 128, "dep": 64, "paredes": "", "archivo": "centro/puesto-juegos3-gpt", "escala": 1.0, "luz": Color("#8a86ff")},
	# (los muebles retro y de música de su primera sala de venta, del 27 nov, se quitaron del juego el 31 dic: ya no salían; en git)
	# (28 nov, el dueño) la caja nueva, en lugar de la vieja (llevaba la portada de un disco de verdad): el mostrador blanco con su vitrina
	# rota de walkmans, discmans y móviles, desde el cliente (en la normal) y desde dentro (en la inversa)
	"electrocaja": {"len": 192, "dep": 40, "paredes": "", "archivo": "centro/caja-electronica-gpt", "escala": 1.0},
	"electrocajadentro": {"len": 192, "dep": 40, "paredes": "", "archivo": "centro/caja-electronica-dentro-gpt", "escala": 1.0},
	# (28 nov, el dueño, desde una foto suya) la pared de teles planas: cinco módulos que encajan pegados (`tools/muebles_electronica_gpt.py`)
	"telespared1": {"len": 104, "dep": 36, "paredes": "", "archivo": "centro/teles-pared1-gpt", "escala": 1.0},
	"telespared2": {"len": 103, "dep": 36, "paredes": "", "archivo": "centro/teles-pared2-gpt", "escala": 1.0},
	"telespared3": {"len": 104, "dep": 36, "paredes": "", "archivo": "centro/teles-pared3-gpt", "escala": 1.0},
	"telespared4": {"len": 119, "dep": 36, "paredes": "", "archivo": "centro/teles-pared4-gpt", "escala": 1.0},
	"telespared5": {"len": 119, "dep": 36, "paredes": "", "archivo": "centro/teles-pared5-gpt", "escala": 1.0},
	# (28 nov, el dueño, desde dos fotos suyas) dos módulos más de la misma pared, con equipos de música antiguos
	"hifipared1": {"len": 130, "dep": 36, "paredes": "", "archivo": "centro/hifi-pared1-gpt", "escala": 1.0},
	"hifipared2": {"len": 127, "dep": 36, "paredes": "", "archivo": "centro/hifi-pared2-gpt", "escala": 1.0},
	"hifipared3": {"len": 127, "dep": 36, "paredes": "", "archivo": "centro/hifi-pared3-gpt", "escala": 1.0},
	"hifipared4": {"len": 127, "dep": 36, "paredes": "", "archivo": "centro/hifi-pared4-gpt", "escala": 1.0},
	# (28 nov, el dueño, desde tres fotos suyas) las góndolas bajas del centro, del tamaño de las del súper
	"gondolawalkman": {"len": 160, "dep": 40, "paredes": "", "archivo": "centro/gondola-walkman-gpt", "escala": 1.0},
	"gondoladiscman": {"len": 160, "dep": 40, "paredes": "", "archivo": "centro/gondola-discman-gpt", "escala": 1.0},
	"gondolapcs": {"len": 160, "dep": 40, "paredes": "", "archivo": "centro/gondola-pcs-gpt", "escala": 1.0},
	"gondolamoviles": {"len": 160, "dep": 40, "paredes": "", "archivo": "centro/gondola-moviles-gpt", "escala": 1.0},
	# (28 nov, el dueño) el almacén: las estanterías, los montones de cajas y la carretilla de mano, con aparatos de la tienda
	"electrobalda1": {"len": 88, "dep": 36, "paredes": "", "archivo": "centro/estanteria-almacen-electronica-gpt", "escala": 1.0},
	"electrobalda2": {"len": 88, "dep": 36, "paredes": "", "archivo": "centro/estanteria-almacen-electronica2-gpt", "escala": 1.0},
	"electrobalda3": {"len": 88, "dep": 36, "paredes": "", "archivo": "centro/estanteria-almacen-electronica3-gpt", "escala": 1.0},
	"electrobalda4": {"len": 88, "dep": 36, "paredes": "", "archivo": "centro/estanteria-almacen-electronica4-gpt", "escala": 1.0},
	"electrocajas1": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/cajas-electronica-gpt", "escala": 1.0},
	"electrocajas2": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/cajas-electronica2-gpt", "escala": 1.0},
	"electrocajas3": {"len": 64, "dep": 36, "paredes": "", "archivo": "centro/cajas-electronica3-gpt", "escala": 1.0},
	"electrocajas4": {"len": 66, "dep": 36, "paredes": "", "archivo": "centro/cajas-electronica4-gpt", "escala": 1.0},
	"electrocajas5": {"len": 60, "dep": 36, "paredes": "", "archivo": "centro/cajas-electronica5-gpt", "escala": 1.0},
	"electrocarretilla": {"len": 40, "dep": 28, "paredes": "", "archivo": "centro/carretilla-almacen-electronica-gpt", "escala": 1.0},
	# Los del centro comercial (PixelLab, con las guías de tools/guias_centro.py). Los altos (estanterías,
	# taquillas, neveras) solo en la pared del fondo: de lado, vistos desde arriba, no se entienden
	"gondola":         {"len": 124, "dep": 44, "paredes": "",      "archivo": "centro/gondola"},
	"checkout":        {"len": 96,  "dep": 48, "paredes": "lados", "archivo": "centro/caja"},
	"clothesrack":     {"len": 88,  "dep": 36, "paredes": "lados", "archivo": "centro/perchero-ropa"},
	"mannequin":       {"len": 32,  "dep": 28, "paredes": "todas", "archivo": "centro/maniqui"},
	"tallmannequin":   {"len": 60,  "dep": 28, "paredes": "todas", "archivo": "centro/maniqui-alto"},
	"metalshelf":      {"len": 80,  "dep": 40, "paredes": "",      "archivo": "centro/estanteria-metal"},
	"pallet":          {"len": 68,  "dep": 56, "paredes": "todas", "archivo": "centro/pale"},
	"lockers":         {"len": 100, "dep": 40, "paredes": "",      "archivo": "centro/taquillas"},
	# la olla gigante del cocinero, en medio de su cocina (cocinero.gd: la remueve y se come el guiso)
	"bigpot":          {"len": 156, "dep": 84, "paredes": "todas", "archivo": "centro/olla-gigante"},
	"industrialstove": {"len": 84,  "dep": 54, "paredes": "lados", "archivo": "centro/fogon-industrial"},
	"steeltable":      {"len": 88,  "dep": 48, "paredes": "",      "archivo": "centro/mesa-acero"},
	"fryer":           {"len": 48,  "dep": 48, "paredes": "",      "archivo": "centro/freidora"},
	# Los aparatos de la azotea (planta.gd, AZOTEA_APARATOS): el aire acondicionado ("acunit") y la torre de antena
	# ("antennas"), de GPT desde el 11 nov (tools/muebles_gpt.py)
	"acunit":          {"len": 128, "dep": 72, "paredes": "todas", "archivo": "centro/aire-acondicionado"},
	"antennas":        {"len": 72,  "dep": 40, "paredes": "todas", "archivo": "azotea/antenas"},
	# el garaje del reto del día (planta.gd, GARAJE_COLUMNAS y GARAJE_COCHES; de GPT, tools/garaje_gpt.py, 16 nov): la
	# columna de hormigón con su chevron amarillo y negro, y tres coches aparcados, todos de frente
	"garagecolumn":    {"len": 64,  "dep": 40, "paredes": "todas", "archivo": "garaje/columna"},
	"carsilver":       {"len": 112, "dep": 116, "paredes": "todas", "archivo": "garaje/coche-plata"},
	"carblue":         {"len": 112, "dep": 116, "paredes": "todas", "archivo": "garaje/coche-azul"},
	"carred":          {"len": 104, "dep": 108, "paredes": "todas", "archivo": "garaje/coche-rojo"},
	# las máquinas del gimnasio del Gymbro (su habitación; PixelLab, con las guías de tools/guias_gimnasio.py): la
	# cinta de correr y el banco de press salen de la pared hacia la habitación; la máquina de poleas, alta, solo en
	# la del fondo; la pila de discos se ve igual desde cualquier lado
	"treadmill":       {"len": 56,  "dep": 100, "paredes": "lados", "archivo": "gimnasio/cinta-correr"},
	"benchpress":      {"len": 104, "dep": 72, "paredes": "lados", "archivo": "gimnasio/banco-press"},
	"cablemachine":    {"len": 100, "dep": 52, "paredes": "",      "archivo": "gimnasio/maquina-poleas"},
	"dumbbellrack":    {"len": 112, "dep": 40, "paredes": "lados", "archivo": "gimnasio/estante-mancuernas"},
	"weightplates":    {"len": 44,  "dep": 44, "paredes": "todas", "archivo": "gimnasio/discos"},
	# los del cuarto de la limpieza de la portera (su habitación; PixelLab, con las guías de tools/guias_limpieza.py):
	# el contenedor de basura de la comunidad, el cubo de basura de metal (los dos se ven igual desde cualquier lado) y
	# el carro de limpieza, con su cubo y su fregona
	"wheeliebin":      {"len": 56,  "dep": 48, "paredes": "todas", "archivo": "limpieza/contenedor"},
	"trashcan":        {"len": 36,  "dep": 36, "paredes": "todas", "archivo": "limpieza/cubo-basura"},
	"janitorcart":     {"len": 84,  "dep": 44, "paredes": "lados", "archivo": "limpieza/carro-limpieza"},
	# los de la sala de mantenimiento (sus tres estancias, planta.gd; PixelLab, con las guías de
	# tools/guias_mantenimiento.py), que no salen en los pisos: en el vestuario, el plato de ducha, el banco largo sin
	# respaldo (suelto, se ve igual desde cualquier lado), el váter y el lavabo con su espejo (estos dos, solo de lado: no
	# tienen dibujo de frente); en el taller, la estantería metálica con cajas (tools/muebles_gpt.py); y en el despacho, la papelera
	"showertray":      {"len": 72,  "dep": 44, "paredes": "",      "archivo": "vestuario/plato-ducha"},
	"lockerbench":     {"len": 128, "dep": 28, "paredes": "todas", "archivo": "vestuario/banco-vestuario", "choque_lado": 88},
	"stafftoilet":     {"len": 40,  "dep": 52, "paredes": "lados", "archivo": "vestuario/vater-vestuario"},
	"staffsink":       {"len": 52,  "dep": 40, "paredes": "lados", "archivo": "vestuario/lavabo-espejo"},
	"canshelf":        {"len": 80,  "dep": 36, "paredes": "",      "archivo": "mantenimiento/estanteria-botes"},
	"wastebasket":     {"len": 28,  "dep": 22, "paredes": "todas", "archivo": "despacho/papelera"},
	# las tuberías de las paredes de los lados del taller, debajo de sus puertas (GPT, tools/taller_tuberias.py): las
	# blancas de la caldera, a la izquierda, y las rojas de incendios, a la derecha (solo de lado: no tienen dibujo de frente)
	"boilerpipes":     {"len": 100, "dep": 46, "paredes": "lados", "archivo": "mantenimiento/tuberias-caldera"},
	"firepipes":       {"len": 100, "dep": 46, "paredes": "lados", "archivo": "mantenimiento/tuberias-incendios"},
	# Los de Torre Velaria (parte 2 del tercer edificio; PixelLab, con las guías de tools/guias_torre.py): oficina,
	# vestíbulo, centro de datos y despachos. Los altos (rack, archivador, librería), solo en la pared del fondo. (9 dic: el
	# cubículo, el office, las mesas de entrevistas, de mezclas y de juntas, la pared de monitores y el armero, que solo
	# salían en los departamentos, se quitaron con ellos; están en git)
	"officedesk":      {"len": 100, "dep": 48, "paredes": "lados", "archivo": "torre/escritorio"},
	"printer":         {"len": 64,  "dep": 48, "paredes": "",      "archivo": "torre/impresora"},
	"copier":          {"len": 80,  "dep": 52, "paredes": "",      "archivo": "torre/fotocopiadora"},
	"serverrack":      {"len": 56,  "dep": 44, "paredes": "",      "archivo": "torre/rack-servidores"},
	"watercooler":     {"len": 32,  "dep": 28, "paredes": "todas", "archivo": "torre/fuente-agua"},
	"lobbysofa":       {"len": 96,  "dep": 40, "paredes": "lados", "archivo": "torre/sofa-vestibulo"},
	"filecabinet":     {"len": 64,  "dep": 36, "paredes": "",      "archivo": "torre/archivador"},
	"execdesk":        {"len": 100, "dep": 56, "paredes": "lados", "archivo": "torre/mesa-direccion"},
	"bookcase":        {"len": 80,  "dep": 36, "paredes": "",      "archivo": "torre/libreria"},
	# el Plató de presentaciones del presentador (minijefe): las filas de butacas (vistas de espaldas: miran al escenario),
	# el atril, los focos de pie y la pantalla gigante de la pared del fondo
	"theaterseats":    {"len": 128, "dep": 36, "paredes": "",      "archivo": "torre/butacas"},
	"lectern":         {"len": 40,  "dep": 28, "paredes": "",      "archivo": "torre/atril"},
	"spotlight":       {"len": 40,  "dep": 36, "paredes": "",      "archivo": "torre/foco"},
	"stagescreen":     {"len": 160, "dep": 24, "paredes": "",      "archivo": "torre/pantalla-plato"},
	# el laboratorio de la planta 10 (el Sujeto 1, parte 6): las cápsulas de cristal con un sujeto dentro (la presidenta
	# las abre: laboratorio.gd cambia el dibujo por el de la abierta) y las mesas de laboratorio sueltas
	"capsule":         {"len": 48,  "dep": 40, "paredes": "",      "archivo": "torre/capsula"},
	"capsuleopen":     {"len": 48,  "dep": 40, "paredes": "",      "archivo": "torre/capsula-abierta"},
	"labbench":        {"len": 96,  "dep": 48, "paredes": "",      "archivo": "torre/mesa-laboratorio"},
}

# Cada sala, por su uso (el de apartamento.gd, más el pasillo; la sala de mantenimiento no tiene muebles sueltos):
#   muebles     los que puede tener (uno repetido en la lista sale más a menudo)
#   cuantos     [mínimo, máximo] de muebles sueltos (en las habitaciones grandes, alguno más)
#   iguales     cuántos de un mismo mueble caben (los que no salen aquí, uno)
#   plantillas  la pared del fondo es la que más se ve (es alta y de frente), así que en baño, cocina, salón y
#               dormitorio no se llena al azar: cada plantilla dice qué va en ella de izquierda a derecha y el
#               juego elige una que quepa. Los marcados con "?" son opcionales: si no cabe todo, se quitan en
#               el orden de "quitar". Cada mueble sale una vez por plantilla (nunca dos lavadoras en el mismo
#               baño). Con plantillas, solo se amuebla la pared del fondo; si en ella no cabe nada (una puerta
#               en medio), muebles sueltos en las demás paredes, como en las otras salas.
#   colocados   en vez de plantillas, los muebles puestos a mano, siempre en el mismo sitio, según el lado de la entrada
#               del piso: {"abajo": [[tipo, centro en casillas desde la esquina de arriba a la izquierda, pared], ...]};
#               la pared ("izquierda", "derecha" o "abajo"; sin ponerla, la de arriba) es la de la habitación, y el centro
#               va a lo largo de ella; un cuarto dato, "apagada", deja sin luz una lámpara o una mesilla y "espejo"
#               pone el dibujo del revés (ver Muebles.colocados y Muebles.de_piso: es lo único que lleva un piso; los
#               baños de los pisos van por "bano-<tipo de su dormitorio>")
#   fondo_max   el fondo máximo de sus muebles (para sitios estrechos)
#   primero     muebles que se ponen antes que los demás, uno de cada en la lista (las lámparas de la portera)
#   fijos       en vez de unos cuantos sueltos, cada pared con sus muebles en un orden fijo (siempre igual), de punta
#               a punta: {pared: [tipos de izquierda a derecha o de arriba abajo]} (el gimnasio)
const SALAS := {
	"salon": {
		# puestos a mano en los pisos (idea del dueño), igual en el normal y en el volteado, en la pared de arriba: la tele sobre
		# las casillas 3 a 5, una lámpara de pie en la 1 y otra en la 18, la planta en la 9 y la estantería sobre la 16 y la 17;
		# el sofá, visto por detrás, de cara a la tele, en las filas 3 y 4; y la mesa de la cocina cerca de la esquina de abajo a
		# la derecha, sin pegarse. En el piso volteado, la pared del pasillo tapa las dos últimas filas: allí la mesa, más arriba
		"colocados": {
			"abajo": [["tv", 3.5], ["lamp", 0.5], ["lamp", 17.5], ["plant", 8.5], ["bookshelf", 16.0],
				["sofaback", 3.5, "libre", 3.0], ["kitchentable", 15.25, "libre", 6.15]],
			"arriba": [["tv", 3.5], ["lamp", 0.5], ["lamp", 17.5], ["plant", 8.5], ["bookshelf", 16.0],
				["sofaback", 3.5, "libre", 3.0], ["kitchentable", 15.25, "libre", 4.15]],
		},
	},
	# el apartamento destrozado de la jefa: los muebles del salón, menos y sin plantillas
	"jefe": {
		"muebles": ["tv", "bookshelf", "lamp", "plant"],
		"cuantos": [2, 3],
	},
	# la habitación del Glotón (planta.gd pone apt.tipo = "gloton"): sin muebles (el dueño, 23 oct: tampoco lámparas);
	# el suelo lo llena su porquería (peligros/porqueria.gd) y la luz la da el resplandor del ácido
	"jefe-gloton": {
		"muebles": [],
		"cuantos": [0, 0],
	},
	# el gimnasio del Gymbro (planta.gd pone apt.tipo = "gymbro"): tres paredes llenas de máquinas, siempre en el mismo
	# sitio (muebles.gd, fijos), que le quitan sitio a la pelea: las 8 cintas de correr a la derecha; a la izquierda, los
	# 6 bancos de press y 2 pilas de discos; y en el fondo, simétrico (las poleas, la del medio justo enfrente de la
	# puerta), con las pilas de discos en las esquinas y las taquillas a continuación. La pared de abajo, vacía (ahí está
	# la puerta). Sin lámparas: la luz es fija (peligros/luz_jefe.gd). Por el suelo, mancuernas con las que Johnny
	# tropieza (peligros/tropiezos.gd)
	"jefe-gymbro": {
		"muebles": [],
		"cuantos": [0, 0],
		"fijos": {
			"arriba": ["weightplates", "weightplates", "lockers", "cablemachine", "dumbbellrack", "dumbbellrack",
				"cablemachine", "dumbbellrack", "dumbbellrack", "cablemachine", "lockers", "weightplates", "weightplates"],
			"izquierda": ["benchpress", "benchpress", "benchpress", "benchpress", "benchpress", "benchpress",
				"weightplates", "weightplates"],
			"derecha": ["treadmill", "treadmill", "treadmill", "treadmill", "treadmill", "treadmill", "treadmill",
				"treadmill"],
		},
	},
	# el cuarto de la limpieza de la portera (planta.gd pone apt.tipo = "portera"): contenedores y cubos de basura y el
	# carro de limpieza contra las paredes, sueltos (con hueco para esquivar su embestida); antes que nada (primero),
	# tres lámparas de pie, para que siempre haya luz, y un carro, que siempre esté. En la pared de arriba cuelgan
	# fregonas y cubos (mapa.gd, colgados) y por el suelo hay cubos con los que Johnny tropieza (peligros/tropiezos.gd)
	"jefe-portera": {
		"primero": ["lamp", "lamp", "lamp", "janitorcart"],
		"muebles": ["wheeliebin", "wheeliebin", "trashcan", "trashcan", "janitorcart"],
		"cuantos": [10, 12],
		"iguales": {"lamp": 3, "wheeliebin": 5, "trashcan": 5, "janitorcart": 2},
	},
	# la habitación del jefe de bomberos (planta.gd pone apt.tipo = "bombero"): sin muebles, que quedarían dentro del
	# fuego del borde (peligros/cerco.gd); la luz la da el propio fuego. Su cono de fuego llega así hasta la pared
	"jefe-bombero": {
		"muebles": [],
		"cuantos": [0, 0],
	},
	"cocina": {
		"muebles": ["counter", "fridge", "stove", "counter", "plant"],
		"cuantos": [2, 4],
		"iguales": {"counter": 2},
		# el fogón es obligatorio; la encimera es larga (158), así que en las cocinas pequeñas se queda fuera. La mesa
		# con sus sillas sale en tres plantillas; si no cabe todo, se va antes la encimera que la mesa
		"plantillas": [
			["fridge", "counter?", "stove", "plant?"],
			["counter?", "stove", "fridge?", "plant?"],
			["fridge?", "stove", "counter?", "kitchentable?"],
			["plant?", "fridge?", "counter?", "stove", "kitchentable?"],
			["counter?", "stove", "counter?", "fridge?"],
			["fridge?", "counter?", "stove", "counter?"],
			["kitchentable?", "fridge?", "stove", "plant?"],
		],
		"quitar": ["plant", "counter", "kitchentable", "fridge"],
		# puestos a mano en los pisos (idea del dueño), igual en el normal y en el volteado, en la pared de arriba: la planta en la
		# casilla 2, la nevera sobre la 9 y la 10, el fogón sobre la 11 y la 12 y la encimera de la 13 a la 17; y la mesa con sus
		# sillas a la derecha, en las filas 4 y 5, sin pegarse a la pared
		"colocados": {
			"abajo": [["plant", 1.5], ["fridge", 9.0], ["stove", 11.0], ["counter", 14.5], ["kitchentable", 15.25, "libre", 4.0]],
			"arriba": [["plant", 1.5], ["fridge", 9.0], ["stove", 11.0], ["counter", 14.5], ["kitchentable", 15.25, "libre", 4.0]],
		},
	},
	# cada dormitorio del apartamento es "de matrimonio" o "individual" (apartamento.gd): el primero lleva la cama grande, con
	# una mesilla a cada lado (si falta sitio, se caen las dos juntas), y el segundo la pequeña, con una sola mesilla. La
	# cama es obligatoria
	"dormitorio-matrimonio": {
		"muebles": ["doublebed", "wardrobe", "nightstand", "desk", "lamp"],
		"cuantos": [2, 4],
		"iguales": {"nightstand": 2},
		"plantillas": [
			["wardrobe?", "nightstand?", "doublebed", "nightstand?", "lamp?"],
			["desk?", "nightstand?", "doublebed", "nightstand?", "wardrobe?"],
			["lamp?", "nightstand?", "doublebed", "nightstand?", "desk?"],
			["desk?", "wardrobe?", "nightstand?", "doublebed", "nightstand?", "lamp?"],
		],
		"quitar": ["lamp", "desk", "wardrobe", "nightstand"],
		# puestos a mano (idea del dueño). En el piso normal (el que se entra por abajo), en la pared de arriba: el armario sobre
		# las casillas 2 y 3, la mesilla en la 6, la cama de la 7 a la 10 y la otra mesilla en la 11. En el volteado (entrada
		# "arriba"), la pared de arriba es la del pasillo y la puerta (casillas 5 y 6) cae en ella: allí, el armario en medio de
		# esa pared (sobre las casillas 8 a 10, donde estaba la cama) y la cama con sus dos mesillas pegada a la pared de la
		# izquierda, con el cabecero contra ella y algo más abajo del centro (el centro de la cama, en la fila 5,25 de 9; las
		# mesillas, una a cada lado). La de arriba, pegada a la cama, con la lamparita apagada: su luz salía recortada por la
		# sombra de la cama; la de abajo, encendida, y parpadeando
		"colocados": {
			"abajo": [["wardrobe", 2.0], ["nightstand", 5.5], ["doublebed", 8.0], ["nightstand", 10.5]],
			"arriba": [["wardrobe", 9.0], ["nightstand", 4.55, "izquierda", "apagada"], ["doublebed", 5.25, "izquierda"],
				["nightstand", 7.25, "izquierda"]],
		},
	},
	"dormitorio-individual": {
		"muebles": ["bed", "wardrobe", "nightstand", "desk", "lamp"],
		"cuantos": [2, 4],
		"plantillas": [
			["bed", "nightstand?", "wardrobe?", "desk?"],
			["lamp?", "wardrobe?", "bed", "nightstand?", "desk?"],
			["wardrobe?", "bed", "nightstand?", "lamp?"],
			["desk?", "bed", "nightstand?", "wardrobe?"],
		],
		"quitar": ["lamp", "desk", "wardrobe", "nightstand"],
		# puestos a mano (idea del dueño). En el piso normal, en la pared de arriba: el escritorio sobre las casillas 2 a 4, el
		# armario sobre la 6 y la 7, y de la 9 a la 12 la mesilla pegada a la cama (la mesilla a la izquierda). En el volteado
		# (entrada "arriba"), la pared de arriba es la del pasillo, con la puerta en las casillas 7 y 8: el escritorio en medio del
		# trozo largo, a su izquierda (casilla 3), el armario en medio del corto, a su derecha (casilla 10), y en la pared de la
		# derecha la cama, de lado, con el cabecero contra ella, en la mitad algo más abajo, y la mesilla debajo (el dibujo de la
		# mesilla de lado, en espejo)
		"colocados": {
			"abajo": [["desk", 2.5], ["wardrobe", 6.0], ["nightstand", 8.65], ["bed", 10.6]],
			"arriba": [["desk", 3.0], ["wardrobe", 10.0], ["bed", 5.0, "derecha"], ["nightstand", 6.45, "derecha"]],
		},
	},
	# el de respaldo, para un dormitorio sin tipo: la mitad de las plantillas con la cama de matrimonio y la otra mitad con
	# la individual
	"dormitorio": {
		"muebles": ["bed", "doublebed", "wardrobe", "nightstand", "desk", "lamp"],
		"cuantos": [2, 4],
		"iguales": {"nightstand": 2},
		"plantillas": [
			["wardrobe?", "nightstand?", "doublebed", "nightstand?", "lamp?"],
			["desk?", "nightstand?", "doublebed", "nightstand?", "wardrobe?"],
			["lamp?", "nightstand?", "doublebed", "nightstand?", "desk?"],
			["bed", "nightstand?", "wardrobe?", "desk?"],
			["lamp?", "wardrobe?", "bed", "nightstand?", "desk?"],
			["wardrobe?", "bed", "nightstand?", "lamp?"],
		],
		"quitar": ["lamp", "desk", "wardrobe", "nightstand"],
	},
	# el de respaldo, para un baño sin tipo: vacío (los de los pisos, abajo)
	"bano": {"muebles": [], "cuantos": [0, 0]},
	# los dos baños de los pisos, con los muebles del vestuario de la sala de mantenimiento, puestos a mano (idea del dueño;
	# cada baño, 7 casillas de ancho): el de la derecha, el de matrimonio, con la ducha en la esquina de arriba a la izquierda
	# (la de la pared de la puerta, que queda más abajo), como en el vestuario de mantenimiento, pero metida unas unidades en
	# los muros ("libre": 4 a un lado y 6 arriba) para que el borde del plato toque las dos paredes y no se vea suelo entre
	# medias; el lavabo, pegado a la pared de la derecha, centrado en la casilla 3 (más arriba, el espejo sobresaldría
	# del muro) y el váter en esa misma pared sobre las casillas 6 y 7; el de la izquierda, el del individual, es su espejo (todo cambia de
	# pared y la ducha lleva su dibujo del revés). Igual en los pisos volteados
	"bano-matrimonio": {
		"colocados": {
			"abajo": [["showertray", 1.0, "libre", 0.5], ["staffsink", 2.5, "derecha"], ["stafftoilet", 6.0, "derecha"]],
			"arriba": [["showertray", 1.0, "libre", 0.5], ["staffsink", 2.5, "derecha"], ["stafftoilet", 6.0, "derecha"]],
		},
	},
	"bano-individual": {
		"colocados": {
			"abajo": [["showertray", 6.0, "libre", 0.5, "espejo"], ["staffsink", 2.5, "izquierda"], ["stafftoilet", 6.0, "izquierda"]],
			"arriba": [["showertray", 6.0, "libre", 0.5, "espejo"], ["staffsink", 2.5, "izquierda"], ["stafftoilet", 6.0, "izquierda"]],
		},
	},
	# el pasillo de cada planta de los Apartamentos: de momento, sin muebles (si vuelven, solo poco hondos: el pasillo es
	# estrecho, "fondo_max": 46; los de antes, quitados del juego)
	# el pasillo de los Apartamentos: sin muebles al azar (sus plantas van puestas a mano: planta.gd)
	"pasillo": {"muebles": [], "cuantos": [0, 0]},
	# el pasillo de dentro de un piso (apartamento.gd: PLANO_PASILLO), con su recibidor: sin muebles
	"pasillo-piso": {"muebles": [], "cuantos": [0, 0]},
	# El piso del cazador (Apartamento.PLANO_CAZADOR): el salón de trofeos, con sus muebles (el dueño, 1 ene 2027; lo colgado, en
	# mapa.PANELES_TIENDA, y la alfombra, en mapa.dibujar_fondo); los demás, vacíos a la espera de los suyos, de GPT.
	# Al voltearlo, las puertas de arriba cambian de estancia: por eso irán aparte los de "abajo" y los de "arriba"
	# (el sofá del ciervo, 5 píxeles separado de la pared: que la cabeza no lo toque)
	"salon-cazador": {"colocados": {
		"abajo": [["cazalampara", 1.2], ["cazatele", 5.0], ["cazasofa_detras", 5.0, "libre", 4.2], ["cazaoso", 13.0], ["cazachimenea", 17.0], ["cazasofa", 25.0, "libre", 1.09375],
			["cazamesa", 25.0, "libre", 4.3], ["cazalampara", 30.5]],
		"arriba": [["cazalampara", 1.0], ["cazaoso", 4.2], ["cazatele", 11.0], ["cazasofa_detras", 11.0, "libre", 4.2], ["cazachimenea", 17.0], ["cazasofa", 24.0, "libre", 1.09375],
			["cazamesa", 24.0, "libre", 4.3], ["cazalampara", 32.6]]}},
	"cocina-cazador": {"colocados": {
		"abajo": [["cazanevera", 1.15], ["cazaarcon", 3.9], ["cazahierro", 9.6], ["cazafregadero", 13.1], ["cazalampara", 23.2],
			["cazadespiece", 19.9, "libre", 3.9], ["cazacomedor", 11.0, "libre", 5.3]],
		"arriba": [["cazanevera", 1.15], ["cazaarcon", 3.9], ["cazahierro", 7.1], ["cazafregadero", 10.6], ["cazalampara", 23.0],
			["cazadespiece", 19.7, "libre", 3.7], ["cazacomedor", 11.3, "libre", 4.5]]}},
	# (el lobo, colgado: mapa.PANELES_TIENDA; lo que va debajo, separado de la pared para que no lo toque)
	"dormitorio-cazador": {"colocados": {
		"abajo": [["cazaescritorio", 2.3], ["cazaarmario", 6.1], ["cazamesilla", 8.7], ["cazacama", 11.5], ["cazamesilla", 14.3],
			["cazaarmero", 16.4], ["cazabaul", 19.2, "libre", 1.0625]],
		"arriba": [["cazaarmario", 1.9], ["cazamesilla", 6.95], ["cazacama", 9.7], ["cazalampara", 12.25], ["cazaescritorio", 14.9, "libre", 1.125],
			["cazabaul", 9.7, "libre", 5.75], ["cazaarmero", 20.0]]}},
	# (el botiquín se pone solo, Planta.armaritos: con la entrada abajo, entre el lavabo y el váter; arriba, entre el farol y el toallero)
	"bano-cazador": {"colocados": {
		"abajo": [["cazalavabo", 1.45, "libre", 0.69], ["cazavater", 5.0], ["cazabanera", 5.0, "libre", 5.3]],
		"arriba": [["cazalavabo", 1.6, "libre", 0.69], ["cazavater", 8.5], ["cazabanera", 5.0, "libre", 3.5]]}},
	"pasillo-cazador": {"colocados": {   # (en medio, nada: por aquí se entra y se pasa a todo)
		"abajo": [["cazalenero", 0.85], ["cazabanco", 10.0, "libre", 0.69], ["cazacanas", 18.95]],
		"arriba": [["cazalenero", 0.85], ["cazabanco", 10.0, "libre", 0.69], ["cazacanas", 18.7]]}},
	# Las salas de las tiendas del centro comercial (tienda.gd), fijas desde la M77: "<uso>-<tipo de tienda>" ("tienda-
	# supermercado", "cocina-restaurante", "bano-farmacia"...), cada una solo con sus "colocados" (Muebles.de_tienda)
	# el supermercado (25 nov, el dueño: rehecho como la farmacia, Tienda.PLANOS). La sala de venta, sin muebles de momento: se irán
	# poniendo los de GPT (antes, neveras, góndolas, cajas, palés y estanterías de metal: está en git)
	# la sala de venta (46 × 13; la entrada, de la casilla 21 a la 25): la línea de cajas (25 nov, el dueño), tres a cada lado de la
	# entrada, con 48 de pasillo entre ellas y con las paredes (3 × 160 + 4 × 48 = las 21 casillas de cada lado), y los dos arcos
	# antirrobo a los lados del paso, a 48 de las cajas. Todas con el pie del mueble (no el de los trozos tirados por el suelo de su
	# dibujo) en la misma línea: en la normal, junto a la entrada (fila 9), vistas desde el cliente; en la inversa, bajo la pared de
	# la entrada (fila 3,75), vistas desde la cajera, con paso por detrás
	# (26 nov) el resto de la sala de venta, en dos filas más con 48 o más de pasillo y las dos puertas (casillas 15-17 y 35-37) libres.
	# En la normal, contra la pared de arriba (pie en la fila 1,5) la carnicería, la charcutería, la pescadería, la panadería y dos neveras
	# de congelados, y en medio (pie en la 5,5), alineadas con las cajas, las tres góndolas, dos arcones y la nevera de carne. En la inversa,
	# en medio (pie en la 7) y, al fondo (pie en la 10,1, que más abajo lo tapa la pared), los mostradores vistos desde dentro, la panadería y
	# un arcón (las neveras altas se verían por la espalda); ahí la carnicería va pegada a la pared de la izquierda, con 48 hasta la charcutería, para poder rodearlas
	"tienda-supermercado": {"colocados": {
		"abajo": [
			["supercarne", 3.92, "libre", 0.75], ["supercharcu", 11.08, "libre", 0.75], ["superpescado", 22.08, "libre", 1.0625],
			["superpan", 30.17, "libre", 1.0], ["supernevera", 39.33, "libre", 1.09375], ["supernevera", 43.67, "libre", 1.09375],
			["supergondola1", 4.0, "libre", 4.9375], ["supergondola2", 10.5, "libre", 5.03125], ["supergondola3", 17.0, "libre", 5.0],
			["superarcon", 29.0, "libre", 4.875], ["supercarnenevera", 35.5, "libre", 5.03125], ["superarcon", 42.0, "libre", 4.875],
			["supercaja1", 4.0, "libre", 9.0], ["supercaja2", 10.5, "libre", 8.875], ["supercaja3", 17.0, "libre", 8.96875],
			["superarco", 21.375, "libre", 8.75], ["superarco", 24.625, "libre", 8.75],
			["supercaja2", 29.0, "libre", 8.875], ["supercaja3", 35.5, "libre", 8.96875], ["supercaja1", 42.0, "libre", 9.0]],
		"arriba": [
			["supercarnedentro", 3.25, "libre", 9.40625], ["supercharcudentro", 11.25, "libre", 9.40625], ["superpescadodentro", 22.08, "libre", 9.375],
			["superpan", 30.17, "libre", 9.625], ["superarcon", 41.5, "libre", 9.5],
			["supergondola1", 4.0, "libre", 6.4375], ["supergondola2", 10.5, "libre", 6.53125], ["supergondola3", 17.0, "libre", 6.5],
			["superarcon", 29.0, "libre", 6.375], ["supercarnenevera", 35.5, "libre", 6.53125], ["superarcon", 42.0, "libre", 6.375],
			["supercaja1dentro", 4.0, "libre", 3.46875], ["supercaja2dentro", 10.5, "libre", 3.6875], ["supercaja3dentro", 17.0, "libre", 3.625],
			["superarco", 21.375, "libre", 3.5], ["superarco", 24.625, "libre", 3.5],
			["supercaja2dentro", 29.0, "libre", 3.6875], ["supercaja3dentro", 35.5, "libre", 3.625], ["supercaja1dentro", 42.0, "libre", 3.46875]]}},
	# su cámara (20 × 12, la puerta en medio, casillas 9 a 11), medida para que no sobre nada: en la normal, las cuatro estanterías
	# contra la pared de arriba, con el mismo hueco entre ellas y con las paredes (1,9 casillas); abajo, con el pie en la fila 8,25 (la
	# pared de abajo tapa lo de detrás), la burra y el palé a la izquierda del paso de la puerta (8,5 a 11,5) y el colgador a la
	# derecha, a 40 unidades o más de todo (Johnny pasa por 36). En la inversa (la puerta arriba), las estanterías de dos en dos a
	# los lados de la puerta, con el mismo hueco, y lo demás igual
	"camara-supermercado": {"colocados": {
		"abajo": [["camarabalda1", 3.2], ["camarabalda2", 7.73], ["camarabalda3", 12.27], ["camarabalda4", 16.8],
			["camaraburra", 2.625, "libre", 7.6875], ["camarapale", 6.25, "libre", 7.6875], ["camaracolgador", 15.75, "libre", 7.625]],
		# (con el aparato del frío colgado a la derecha de la puerta, mapa.PANELES_TIENDA: a ese lado, los huecos, de 16 unidades)
		"arriba": [["camarabalda1", 2.56], ["camarabalda2", 6.44], ["camarabalda3", 14.98], ["camarabalda4", 18.16],
			["camaraburra", 2.625, "libre", 7.6875], ["camarapale", 6.25, "libre", 7.6875], ["camaracolgador", 15.75, "libre", 7.625]]}},
	# su almacén, colocado como el de la tienda de ropa (almacen-ropa) pero con los suyos (superestante, superbultos, supercarretilla), y
	# su aseo, el mismo que el de la farmacia (bano-farmacia)
	"almacen-supermercado": {"colocados": {
		"abajo": [["superestante1", 1.9], ["superestante2", 5.2], ["superestante3", 8.5], ["superestante4", 11.8], ["superestante1", 15.1],
			["superbultos1", 2.25, "libre", 7.4], ["superbultos4", 5.25, "libre", 7.4], ["superbultos2", 11.1, "libre", 7.4], ["superbultos5", 14.6, "libre", 7.4],
			["supercarretilla", 15.8, "libre", 4.0]],
		"arriba": [["superestante3", 1.88], ["superestante1", 5.12], ["superestante4", 11.21], ["superestante2", 14.79],
			["superbultos3", 2.17, "abajo"], ["superbultos1", 5.33, "abajo"], ["superbultos5", 8.5, "abajo"], ["superbultos2", 11.67, "abajo"], ["superbultos4", 14.83, "abajo"],
			["supercarretilla", 15.8, "libre", 6.0]]}},
	"bano-supermercado": {"colocados": {
		"abajo": [["taquillaropa", 6.0], ["staffsinkropa", 3.3, "izquierda"], ["stafftoiletropa", 6.7, "izquierda"], ["lockerbenchropa", 7.75, "derecha"]],
		"arriba": [["taquillaropa", 6.0], ["staffsinkropa", 3.3, "izquierda"], ["stafftoiletropa", 6.7, "izquierda"], ["lockerbenchropa", 9.2, "derecha"]],
	}},
	# M77: la ferretería fija (Tienda.PLANOS). (20 nov, el dueño) la sala de venta, sin muebles de momento: se rehará, como la de la
	# tienda de ropa (antes llevaba bancos de trabajo, palés, cajas y dos filas de estanterías: está en git)
	"tienda-ferreteria": {"colocados": {"abajo": [["ferremostrador", 16.0, "libre", 2.75], ["ferrepale1", 31.25, "libre", 7.0], ["ferrepale2", 34.0, "libre", 7.0], ["ferrepale3", 36.75, "libre", 7.0], ["ferretranspaleta", 40.25, "libre", 7.0], ["ferrelatas1", 5.5, "libre", 5.5], ["ferrelatas2", 9.0, "libre", 5.5], ["ferreescalera", 2.625, "libre", 5.5], ["ferrecarretilla", 34.0, "libre", 10.0], ["ferregondola1", 4.5, "libre", 10.5], ["ferregondola2", 9.25, "libre", 10.5], ["ferrejardin", 16.0, "libre", 6.5], ["ferrecesta", 16.0, "libre", 10.5], ["ferremalla", 27.5, "libre", 7.0]], "arriba": [["ferremostrador2", 16.0, "libre", 8.25], ["ferrepale1", 31.25, "libre", 4.5], ["ferrepale2", 34.0, "libre", 4.5], ["ferrepale3", 36.75, "libre", 4.5], ["ferretranspaleta", 40.25, "libre", 4.5], ["ferrelatas1", 5.5, "libre", 4.5], ["ferrelatas2", 9.0, "libre", 4.5], ["ferreescalera", 2.625, "libre", 4.5], ["ferrecarretilla", 34.0, "libre", 8.25], ["ferregondola1", 4.5, "libre", 8.25], ["ferregondola2", 9.25, "libre", 8.25], ["ferrejardin", 16.0, "libre", 4.5], ["ferrecesta", 28.0, "libre", 8.25], ["ferremalla", 27.5, "libre", 4.5]]}},
	# el almacén (20 nov, el dueño: el mismo que el de la tienda de ropa, almacen-ropa; 24 nov: con montones de cajas, estanterías y carretilla de
	# ferretería en los sitios de los de ropa) y el taller de la ferretería fija (M77)
	"almacen-ferreteria": {"colocados": {
		"abajo": [["ferrebalda1", 1.9], ["ferrebalda2", 5.2], ["ferrebalda4", 8.5], ["ferrebalda3", 11.8], ["ferrebalda1", 15.1],
			["ferrecajas1", 2.0, "libre", 7.4], ["ferrecajas4", 5.0, "libre", 7.4], ["ferrecajas2", 11.33, "libre", 7.4], ["ferrecajas5", 14.67, "libre", 7.4],
			["ferrecarretillamano", 15.8, "libre", 4.0]],
		"arriba": [["ferrebalda3", 1.88], ["ferrebalda1", 5.12], ["ferrebalda4", 11.21], ["ferrebalda2", 14.79],
			["ferrecajas3", 2.17, "abajo"], ["ferrecajas1", 5.33, "abajo"], ["ferrecajas5", 8.5, "abajo"], ["ferrecajas2", 11.67, "abajo"], ["ferrecajas4", 14.83, "abajo"],
			["ferrecarretillamano", 15.8, "libre", 6.0]]}},
	# (20 nov, el dueño) el aseo, el mismo que el de la tienda de ropa (bano-ropa: sus muebles destrozados, en los mismos sitios; el
	# banco, debajo de la puerta, como se ve en la ropa: a 5.85 tapaba la puerta y Muebles.repasar lo quitaba)
	"bano-ferreteria": {"colocados": {
		"abajo": [["taquillaropa", 6.0], ["staffsinkropa", 3.3, "izquierda"], ["stafftoiletropa", 6.7, "izquierda"], ["lockerbenchropa", 7.75, "derecha"]],
		"arriba": [["taquillaropa", 6.0], ["staffsinkropa", 3.3, "izquierda"], ["stafftoiletropa", 6.7, "izquierda"], ["lockerbenchropa", 9.2, "derecha"]],
	}},
	# (20 nov, el dueño) el taller (antes, dos bancos de trabajo, una estantería y palés: está en git). Desde el 24 nov, las dos lonas
	# contra la pared del fondo, la de enfrente de la puerta (que está en medio, casillas 9 a 11): el palé a la izquierda, los tablones a la derecha.
	# Con el banco, la estantería y el carro: en la normal, el banco y la estantería también en la del fondo y, por delante, los bidones,
	# la hormigonera y el carro; en la inversa (la puerta, arriba) los altos van en la de la puerta, a sus lados, para que se les vea de
	# frente, y las lonas en la de abajo. Libre siempre el paso de en medio, de la puerta al fondo
	"taller-ferreteria": {"colocados": {
		"abajo": [["ferrelona1", 3.5, "libre", 0.875], ["ferrebanco", 9.25, "libre", 0.75], ["ferrelona2", 15.0, "libre", 0.75],
			["ferreestanteria", 18.75, "libre", 0.5], ["ferrebidones", 3.0, "libre", 6.5], ["ferrehormigonera", 14.75, "libre", 6.5],
			["ferrecarro", 18.5, "libre", 6.0]],
		"arriba": [["ferrelona1", 3.5, "libre", 10.125], ["ferrelona2", 15.5, "libre", 10.25], ["ferrebanco", 4.75, "libre", 0.75],
			["ferreestanteria", 13.0, "libre", 0.5], ["ferrecarro", 16.5, "libre", 0.75], ["ferrebidones", 3.0, "libre", 6.0],
			["ferrehormigonera", 16.0, "libre", 6.0]]}},
	# la electrónica (26 nov, el dueño: rehecha como el supermercado, Tienda.PLANOS). La sala de venta y las taquillas, sin muebles de momento:
	# se irán poniendo los de GPT (antes, estanterías de teles, palés, cajas y taquillas de metal: está en git). Su almacén, de momento el
	# mismo que el de la tienda de ropa (almacen-ropa: se cambiarán por los suyos, como en el súper), y su aseo, el mismo que el del súper
	# (27 nov, el dueño) la sala de venta (46 × 13; las puertas del almacén y de la sala de juegos, en las casillas 15-16 y 35-36 de la pared de
	# arriba en la normal, y de la de abajo en la inversa; la entrada, en la 22-23), inundada: el laberinto de Tienda.LABERINTOS, con el cable
	# bajando de la pared de arriba por la casilla 3 (ese trozo de pared, libre). (28 nov, el dueño) sus muebles se rehacen: de momento
	# solo los módulos de pared: la pared de teles planas, sus cinco módulos contra la pared de arriba, con el mismo hueco entre ellos y con las puertas o la
	# pared (en la normal, entre las puertas, casillas 17 a 35: 4,5 unidades; en la inversa, de la entrada a la pared, 24 a 46: 25,8);
	# y los cuatro de equipos de música: en la normal, dos a la izquierda, de la casilla 5 (el cable, en la 3, con su pared libre) a la
	# puerta del almacén (21 unidades de hueco), y dos a la derecha de la puerta de la sala de juegos, de la 37 a la pared (11,3); en la
	# inversa, los cuatro de la casilla 5 a la entrada (6,6). En el centro (28 nov, el dueño), en una fila, las
	# cuatro góndolas bajas en dos parejas pegadas (walkmans y discmans a la izquierda, ordenadores y móviles a la derecha) y la caja en
	# medio (la nueva, 28 nov), con el mismo hueco, 5 casillas, entre la pared, las parejas, la caja y
	# la otra pared; centradas también de arriba abajo en lo que se ve del suelo (el pie en la fila 7,7 en la normal y 6,7 en la inversa, que
	# abajo la tapa la pared; los números, el centro de su hueco). El agua, quitada el 28 nov mientras se rehacían y vuelta a poner con el laberinto nuevo (Tienda.LABERINTOS). Antes, en dos zonas (música y electrónica) con filas de
	# muebles bajos de paredes del laberinto: está en git
	"tienda-electronica": {"colocados": {
		"abajo": [["telespared1", 18.766], ["telespared2", 22.141], ["telespared3", 25.516], ["telespared4", 29.141], ["telespared5", 33.0],
			["hifipared1", 7.688], ["hifipared2", 12.359], ["hifipared3", 39.339], ["hifipared4", 43.661],
			["gondolawalkman", 7.5, "libre", 7.075], ["gondoladiscman", 12.5, "libre", 7.075], ["electrocaja", 23.0, "libre", 7.075],
			["gondolapcs", 33.5, "libre", 7.075], ["gondolamoviles", 38.5, "libre", 7.075]],
		"arriba": [["telespared1", 26.432], ["telespared2", 30.474], ["telespared3", 34.516], ["telespared4", 38.807], ["telespared5", 43.333],
			["hifipared1", 7.237], ["hifipared2", 11.459], ["hifipared3", 15.634], ["hifipared4", 19.809],
			["gondolawalkman", 7.5, "libre", 6.075], ["gondoladiscman", 12.5, "libre", 6.075], ["electrocajadentro", 23.0, "libre", 6.075],
			["gondolapcs", 33.5, "libre", 6.075], ["gondolamoviles", 38.5, "libre", 6.075]]}},
	# (27 nov, el dueño) la sala de juegos en red (de momento con el uso "taquillas"): siete puestos de dos jugadores en dos filas mirando
	# hacia abajo. La primera, contra la pared de arriba: de dos en dos a cada lado de un paso de 4 casillas en medio (el de la puerta y,
	# en la normal, el sitio del cuadro eléctrico): 2 × 128 + 128 + 2 × 128 = las 20 casillas. La segunda, tres sueltos, con 3 casillas de
	# pasillo y el pie en la fila 7 (que su dibujo no tape las sillas de la primera), con el mismo espacio entre ellos (2,5 casillas) y
	# casilla y media con las paredes, para poder rodearlos; debajo, libre hasta la pared de abajo. (27 nov, el dueño: el cuadro eléctrico,
	# siempre aquí) en la inversa, sin el primero de la pared de arriba: ahí va el cuadro (en la normal, en el paso de en medio)
	"taquillas-electronica": {"colocados": {
		"abajo": [["juegospuesto1", 2.0], ["juegospuesto2", 6.0], ["juegospuesto3", 14.0], ["juegospuesto1", 18.0],
			["juegospuesto3", 3.5, "libre", 6.0], ["juegospuesto1", 10.0, "libre", 6.0], ["juegospuesto2", 16.5, "libre", 6.0]],
		"arriba": [["juegospuesto1", 6.0], ["juegospuesto1", 14.0], ["juegospuesto3", 18.0],
			["juegospuesto1", 3.5, "libre", 6.0], ["juegospuesto3", 10.0, "libre", 6.0], ["juegospuesto2", 16.5, "libre", 6.0]]}},
	"almacen-electronica": {"colocados": {
		"abajo": [["electrobalda1", 1.9], ["electrobalda2", 5.2], ["electrobalda3", 8.5], ["electrobalda4", 11.8], ["electrobalda1", 15.1],
			["electrocajas1", 2.0, "libre", 7.4], ["electrocajas4", 5.0, "libre", 7.4], ["electrocajas2", 11.33, "libre", 7.4], ["electrocajas5", 14.67, "libre", 7.4],
			["electrocarretilla", 15.8, "libre", 4.0]],
		"arriba": [["electrobalda3", 1.88], ["electrobalda1", 5.12], ["electrobalda4", 11.21], ["electrobalda2", 14.79],
			["electrocajas3", 2.17, "abajo"], ["electrocajas1", 5.33, "abajo"], ["electrocajas5", 8.5, "abajo"], ["electrocajas2", 11.67, "abajo"], ["electrocajas4", 14.83, "abajo"],
			["electrocarretilla", 15.8, "libre", 6.0]]}},
	"bano-electronica": {"colocados": {
		"abajo": [["taquillaropa", 6.0], ["staffsinkropa", 3.3, "izquierda"], ["stafftoiletropa", 6.7, "izquierda"], ["lockerbenchropa", 7.75, "derecha"]],
		"arriba": [["taquillaropa", 6.0], ["staffsinkropa", 3.3, "izquierda"], ["stafftoiletropa", 6.7, "izquierda"], ["lockerbenchropa", 9.2, "derecha"]],
	}},
	# el restaurante (28 nov, el dueño: rehecho como el supermercado, Tienda.PLANOS). El comedor (46 × 13), con sus muebles de GPT (28 nov;
	# antes, mesas, bancos, neveras de bebidas y cajas: está en git). Todo con 48 o más de pasillo (Johnny pasa por 36) y las puertas libres.
	# En la normal (la entrada abajo, de la casilla 21 a la 25; arriba, el paso al pasillo de los aseos, 8-10, y la puerta de la cocina,
	# 18-20): contra la pared del fondo, a la derecha de la puerta de la cocina, una jardinera con el cuadro encima (centrados entre la
	# puerta y el botellero), los dos botelleros (uno del revés) y el aparador y, delante de los botelleros, con 56 de paso por detrás para
	# el camarero, la barra con cinco taburetes pegados (pie en la fila 3,875 y 4,75). En los demás trozos de esa pared, encima de las
	# mesas, una jardinera en medio de cada uno (los bancos corridos, quitados: el dueño no les veía sentido). Las mesas, en dos filas a
	# cada lado de la barra y de la entrada (pie en la fila 6 y 11: el dibujo de una no tapa la de detrás), arrimadas a las paredes de los
	# lados con 40 de paso (Johnny aún pasa) y las de arriba encima de las de abajo, alineadas, y el atril a la derecha de la entrada.
	# En la inversa (la entrada arriba), la barra vista desde el camarero (pie en la 10, que más abajo lo tapa la pared; los taburetes,
	# por detrás, del lado del cliente) en medio de la pared de abajo; los botelleros, la jardinera y el aparador, en la pared de arriba,
	# a los lados de la entrada, y el atril, a su derecha. Las mesas, en dos filas (pie en la 5,75 y 10,375), sin nada delante de las
	# puertas. Lo colgado en la pared de arriba (apliques, cuadros y espejos), en mapa.PANELES_TIENDA
	"tienda-restaurante": {"colocados": {
		"abajo": [
			["comedorjardinera", 22.695], ["comedorbotellero", 26.7], ["comedorbotellero", 31.3, "arriba", "espejo"], ["comedoraparador", 35.25],
			["comedorjardinera", 4.0], ["comedorjardinera", 14.0], ["comedorjardinera", 41.5],
			["comedorbarra", 29.0, "libre", 3.375],
			["comedortaburete", 26.0, "libre", 4.4375], ["comedortaburete", 27.5, "libre", 4.4375], ["comedortaburete", 29.0, "libre", 4.4375],
			["comedortaburete", 30.5, "libre", 4.4375], ["comedortaburete", 32.0, "libre", 4.4375],
			["comedormesa2", 2.375, "libre", 5.0], ["comedormesa4", 7.125, "libre", 4.875], ["comedormesa2", 12.0, "libre", 5.0],
			["comedormesa2", 37.875, "libre", 5.0], ["comedormesa4", 42.625, "libre", 4.875],
			["comedormesa2", 2.375, "libre", 10.0], ["comedormesa4", 7.125, "libre", 9.875], ["comedormesa2rota", 12.0, "libre", 10.0],
			["comedormesa4", 16.875, "libre", 9.875], ["comedoratril", 26.0, "libre", 10.625], ["comedormesa4", 33.125, "libre", 9.875],
			["comedormesa2", 37.875, "libre", 10.0], ["comedormesa4", 42.625, "libre", 9.875]],
		# (29 nov, el dueño) en la inversa, contra la pared de arriba (la de la entrada, casillas 22 a 24): un botellero a cada lado de la
		# puerta (entre ella y el de la derecha, el atril), el aparador a la izquierda del de la izquierda y, en lo que queda de pared a cada
		# lado, tres jardineras con el mismo hueco entre ellas y con la pared y los muebles. Las mesas, como en la normal: arrimadas a las
		# paredes de los lados con 40 de paso, con 48 entre ellas y las de las dos filas alineadas (sin la de dos de la izquierda, la rota
		# de la izquierda ni la de dos de la derecha)
		"arriba": [
			["comedorbotellero", 20.3125], ["comedoraparador", 16.875], ["comedorbotellero", 27.0625, "arriba", "espejo"],
			["comedorjardinera", 2.65625], ["comedorjardinera", 7.5625], ["comedorjardinera", 12.46875],
			["comedorjardinera", 31.65625], ["comedorjardinera", 37.1875], ["comedorjardinera", 42.71875],
			["comedoratril", 24.875, "libre", 1.625],
			["comedorbarradentro", 26.0, "libre", 9.5],
			["comedortaburete", 23.0, "libre", 8.4375], ["comedortaburete", 24.5, "libre", 8.4375], ["comedortaburete", 26.0, "libre", 8.4375],
			["comedortaburete", 27.5, "libre", 8.4375], ["comedortaburete", 29.0, "libre", 8.4375],
			["comedormesa4", 3.375, "libre", 4.625], ["comedormesa2", 8.125, "libre", 4.75], ["comedormesa4", 12.875, "libre", 4.625],
			["comedormesa4", 33.125, "libre", 4.625], ["comedormesa2rota", 37.875, "libre", 4.75], ["comedormesa4", 42.625, "libre", 4.625],
			["comedormesa4", 3.375, "libre", 9.25], ["comedormesa2", 8.125, "libre", 9.375],
			["comedormesa2", 37.875, "libre", 9.375], ["comedormesa4", 42.625, "libre", 9.25]]}},
	# su cocina (17 × 12, en el sitio del almacén; sus fogones y su freidora son los focos del fuego: Peligros.fuego), con los muebles de
	# GPT (29 nov, el dueño), sin tapar la puerta del comedor (casillas 6 a 8) ni la de la cámara (en la pared de la derecha). En la normal
	# (el comedor abajo), contra la pared del fondo y con el mismo hueco entre todo y con las paredes: la nevera, el horno, los fogones y la
	# freidora juntos (con la campana encima) y el fregadero (con la barra de cacharros encima: las dos, en mapa.PANELES_TIENDA). En medio,
	# la isla y, a su izquierda, la estantería de ollas, alineadas (pie en la fila 6,5; por detrás, 72 de paso, por donde se extiende el
	# fuego); abajo, la mesa de trabajo a la derecha de la puerta y el cubo en la esquina de la izquierda. En la inversa (el comedor arriba),
	# la puerta parte la pared del fondo: en el trozo de la izquierda, el fregadero; en el de la derecha, los fogones y la freidora y la
	# nevera; el horno, suelto, en la fila de abajo (un poco más abajo que la mesa y el cubo, para no pisar el dibujo de la isla), y la
	# isla y la estantería en medio
	"cocina-restaurante": {
		"colocados": {
			"abajo": [["cocinanevera", 1.8], ["cocinahorno", 4.725], ["cocinafogones", 8.15], ["cocinafreidora", 10.9],
				["cocinafregadero", 14.45],
				["cocinaestanteria", 3.0, "libre", 5.9375], ["cocinaisla", 9.0, "libre", 5.375],
				["cocinamesa", 14.0, "libre", 8.0], ["cocinacubo", 1.25, "libre", 8.5]],
			"arriba": [["cocinafregadero", 3.0], ["cocinafogones", 10.083], ["cocinafreidora", 12.833], ["cocinanevera", 15.417],
				["cocinaestanteria", 3.0, "libre", 6.4375], ["cocinaisla", 9.0, "libre", 5.875],
				["cocinacubo", 1.25, "libre", 9.75], ["cocinahorno", 6.0, "libre", 10.0], ["cocinamesa", 14.0, "libre", 9.5]],
		},
	},
	# su cámara (17 × 12, en el sitio del taller), con los muebles de la del supermercado (camara-supermercado; el aparato del frío, en
	# mapa.PANELES_TIENDA). (28 nov, el dueño) se entra desde la cocina, por la pared de la izquierda (Tienda.PLANOS), y es 3 casillas más
	# estrecha: las cuatro estanterías, de dos en dos, con el aparato del frío en medio y el mismo hueco entre todo y con las paredes; el
	# colgador, más a la izquierda. En la inversa, igual, con la burra y el palé más abajo: ahí la puerta cae en las filas 7 y 8
	"camara-restaurante": {"colocados": {
		"abajo": [["camarabalda1", 2.12], ["camarabalda2", 5.57], ["camarabalda3", 11.43], ["camarabalda4", 14.88],
			["camaraburra", 2.625, "libre", 7.6875], ["camarapale", 6.25, "libre", 7.6875], ["camaracolgador", 13.0, "libre", 7.625]],
		"arriba": [["camarabalda1", 2.12], ["camarabalda2", 5.57], ["camarabalda3", 11.43], ["camarabalda4", 14.88],
			["camaraburra", 2.625, "libre", 9.5], ["camarapale", 6.25, "libre", 9.5], ["camaracolgador", 13.0, "libre", 7.625]]}},
	# (28 nov, el dueño) los dos aseos de los clientes (Tienda.PLANOS: el de antes de empleados, partido en dos), cada uno solo con su
	# lavabo y su retrete, contra la pared de la izquierda (sin la taquilla ni el banco)
	"bano-restaurante": {"colocados": {
		"abajo": [["staffsinkropa", 1.25, "izquierda"], ["stafftoiletropa", 3.0, "izquierda"]],
		"arriba": [["staffsinkropa", 1.25, "izquierda"], ["stafftoiletropa", 3.0, "izquierda"]],
	}},
	# La tienda de ropa (Tienda.PLANOS), la sala de venta (18 nov, el dueño; 46 × 17): los muebles de GPT de los años 90 (a escala 1),
	# todos "libre". Los de pared, pegados a la pared de arriba (normal: solo a la izquierda, con la base en la fila 4, sin tapar la
	# puerta del almacén; la pared de las cortinas de los probadores, sin nada; inversa: en la 0, a los lados de la entrada); por el suelo,
	# percheros, mesas, tarimas y maniquíes en filas con pasillo entre ellas, la caja (mostrador) junto a la entrada y libres el paso
	# de la entrada (casillas 21,5 a 24,5) y el de delante de los probadores
	"tienda-ropa": {"colocados": {
		"abajo": [
			["ropabarra", 6.79, "libre", 4.4375], ["ropaoval", 10.58, "libre", 4.5], ["ropamodulo", 21.5, "libre", 4.5], ["ropazapatos", 5.43, "libre", 9.25],
			["ropaperchero1", 38.0, "libre", 4.375], ["ropaperchero2", 38.0, "libre", 9.125], ["roparuedas", 38.0, "libre", 13.4375], ["ropatarimas", 5.38, "libre", 13.125],
			["ropamesa", 15.12, "libre", 13.3125], ["ropamaniqui1", 28.4, "libre", 9.375], ["ropamaniqui2", 30.0, "libre", 9.375], ["ropamaniqui3", 28.4, "libre", 13.625],
			["ropamaniqui4", 30.0, "libre", 13.625], ["ropamostrador", 15.12, "libre", 9.0]],
		# (19 nov, el dueño: «ordena la tienda inversa como la normal») los mismos 14, uno de cada y sin la vitrina, y luego colocados uno a
		# uno: en la pared de arriba, a la derecha de la entrada (de 24,5 a 46), la barra, el expositor redondeado y el módulo, con la misma
		# separación entre ellos y a los bordes; a la izquierda, el zapatero (encima de las tarimas) y dos maniquíes, con el mismo hueco entre el
		# zapatero, ellos y el marco de la puerta (21,875). Por el suelo, la mesa y la caja a la izquierda; en el medio, un maniquí y debajo el perchero pequeño
		# (el de ruedas); a la derecha, otro maniquí y debajo los dos percheros. El perchero de delante de los probadores, algo más arriba
		# (a 12,6 se pegaba a lo alto de su pared, que tapa las filas 13 a 17)
		"arriba": [
			["ropabarra", 29.82, "libre", 0.4375], ["ropaoval", 35.8, "libre", 0.5], ["ropamodulo", 41.23, "libre", 0.5], ["ropazapatos", 5.38, "libre", 0.5],
			["ropaperchero1", 38.0, "libre", 11.5], ["ropaperchero2", 38.0, "libre", 7.875], ["roparuedas", 29.2, "libre", 7.625], ["ropatarimas", 5.38, "libre", 3.875],
			["ropamesa", 15.12, "libre", 3.6875], ["ropamaniqui1", 29.2, "libre", 3.5625], ["ropamaniqui2", 38.0, "libre", 3.5625], ["ropamaniqui3", 11.8, "libre", 0.375],
			["ropamaniqui4", 17.06, "libre", 0.375], ["ropamostrador", 15.12, "libre", 8.0]]}},
	"probadores-ropa": {"colocados": {"abajo": [["espejoprobador", 3.0], ["pufprobador", 0.7], ["ganchoprobador", 2.5, "derecha"], ["ganchoprobador", 4.5, "derecha"]], "arriba": [["pufprobador", 0.7], ["ganchoprobador", 3.5, "derecha"], ["ganchoprobador", 5.5, "derecha"]]}},
	# el almacén de la tienda de ropa (18 nov, el dueño; 17 × 12; la puerta, en las casillas 7 y 8): estanterías de las habitaciones de los
	# supervivientes en la pared de arriba (normal: cinco, con la misma separación; inversa: dos a cada lado de la puerta), montones de cajas de
	# los trasteros en la pared de abajo (normal: dos a cada lado de la puerta; inversa: cinco con la misma separación) y la carretilla de los
	# trasteros, de frente y algo separada de la pared de la derecha ("libre"). En la normal, la pared de abajo y las 4 últimas filas quedan
	# detrás de la pared alta de la sala de venta: lo de abajo se pone a 8 filas ("libre", y 7,4) y la carretilla en el medio de esas 8 (la fila 4)
	"almacen-ropa": {"colocados": {
		"abajo": [["ropashelf", 1.9], ["ropashelf2", 5.2], ["ropashelf3", 8.5], ["ropashelf4", 11.8], ["ropashelf", 15.1],
			["cajasropa", 2.0, "libre", 7.4], ["cajasropa4", 5.0, "libre", 7.4], ["cajasropa2", 11.33, "libre", 7.4], ["cajasropa5", 14.67, "libre", 7.4],
			["carretillaropa", 15.8, "libre", 4.0]],
		"arriba": [["ropashelf3", 1.88], ["ropashelf", 5.12], ["ropashelf4", 11.21], ["ropashelf2", 14.79],
			["cajasropa3", 2.17, "abajo"], ["cajasropa", 5.33, "abajo"], ["cajasropa5", 8.5, "abajo"], ["cajasropa2", 11.67, "abajo"], ["cajasropa4", 14.83, "abajo"],
			["carretillaropa", 15.8, "libre", 6.0]]}},
	"bano-ropa": {"colocados": {"abajo": [["taquillaropa", 6.0], ["staffsinkropa", 3.3, "izquierda"], ["stafftoiletropa", 6.7, "izquierda"], ["lockerbenchropa", 5.85, "derecha"]],
		"arriba": [["taquillaropa", 6.0], ["staffsinkropa", 3.3, "izquierda"], ["stafftoiletropa", 6.7, "izquierda"], ["lockerbenchropa", 9.2, "derecha"]]}},
	# la farmacia, rehecha (24 nov, el dueño) con la distribución de la ferretería: la sala de venta y la rebotica, sin muebles de
	# momento (se van poniendo los de GPT); el almacén y el aseo, los mismos que los de la ropa y la ferretería (el almacén, con sus
	# estanterías de farmacia y, hasta que se hagan las suyas, las cajas y la carretilla de la ropa). La de antes, en git
	# La sala de venta (46 × 13; la entrada, en medio, casillas 22 y 23; la puerta del almacén, 15 y 16, y la de la rebotica, 35 y 36):
	# un mostrador delante de cada puerta, centrado con ella (24 nov, el dueño): el primero, en la de la rebotica (donde se esconde la
	# farmacéutica), y el segundo, en la del almacén, como el de la ferretería;
	# a la izquierda, las góndolas, la mesa de cosmética y los expositores; a la derecha, la vitrina y la fuente; las sillas de espera,
	# en la normal, pegadas a la pared de arriba, entre las puertas del almacén y de la rebotica, y la fuente a su derecha; y las dos
	# vitrinas, también pegadas a ella, entre la pared de la izquierda y la puerta del almacén, con el mismo espacio entre la pared, las
	# dos y la puerta; la mesa de cosmética, en el centro, delante de la entrada;
	# una góndola debajo de cada mostrador, con paso entre los dos, y a la izquierda de cada una, con media casilla de separación, los cepillos (la del almacén) y la
	# torre (la de la rebotica); y a la izquierda de los cepillos, también a media casilla, la tercera góndola (24 nov, el dueño).
	# Libre el paso de la entrada. En la inversa (la entrada arriba; 24 nov, el dueño): abajo, en una fila con el pie alineado con el del
	# mostrador de la derecha (el pie del mueble, no el de los trozos tirados por el suelo de su dibujo), la torre con la góndola de bebé, el otro mostrador y la mesa de cosmética (los mostradores, delante de las
	# puertas); y contra la pared de arriba, a la izquierda de la entrada, centradas entre la pared y la puerta (la automática, de 4 casillas,
	# de la 21 a la 25), las dos góndolas con los
	# cepillos en medio, y a la derecha, de la entrada a la pared y con el mismo espacio entre todo, una vitrina, las sillas con la
	# garrafa al lado y la otra vitrina
	"tienda-farmacia": {"colocados": {
		"abajo": [["farmamostrador", 36.0, "libre", 2.75], ["farmamostrador3", 16.0, "libre", 2.75], ["farmagondola1", 16.0, "libre", 7.5], ["farmagondola2", 36.0, "libre", 7.5],
			["farmacosmetica", 23.0, "libre", 7.0], ["farmacepillos", 12.5, "libre", 7.5], ["farmatorre", 32.31, "libre", 7.5],
			["farmavitrina", 4.22], ["farmavitrina2", 10.78], ["farmagondola3", 9.0, "libre", 7.5], ["farmasillas", 26.0], ["farmagarrafa", 28.25]],
		"arriba": [["farmamostrador2", 36.0, "libre", 8.25], ["farmamostrador4", 16.0, "libre", 8.0], ["farmacosmetica", 23.0, "libre", 8.24],
			["farmatorre", 5.06, "libre", 8.2], ["farmagondola2", 8.75, "libre", 8.52],
			["farmagondola3", 7.0], ["farmacepillos", 10.5], ["farmagondola1", 14.0],
			["farmavitrina", 29.13], ["farmasillas", 34.98], ["farmagarrafa", 37.23], ["farmavitrina2", 41.87]]}},
	# la rebotica (20 × 12, la puerta en medio): en la normal, los cuatro robots dispensadores seguidos contra la pared de arriba, con el
	# mismo espacio entre ellos y las paredes (24 nov, el dueño); debajo, las dos mesas en isla, una a cada lado del paso de la puerta,
	# y a la derecha de la de la derecha, el cubo de residuos; y abajo, la mesa de acero, con el carro de acero a su izquierda; libre
	# el paso de la puerta al centro (todo por encima de la fila 9: lo de más abajo lo tapa la pared de abajo). En la inversa (la
	# puerta arriba), dos robots, uno a cada lado de la puerta, centrados en su trozo de pared (no caben los cuatro), y lo demás como
	# en la normal pero una casilla más abajo (24 nov, el dueño)
	"rebotica-farmacia": {"colocados": {"abajo": [["farmarobot", 2.59], ["farmarobot3", 7.53], ["farmarobot2", 12.47], ["farmarobot4", 17.41],
			["farmaisla1", 5.5, "libre", 4.3], ["farmaisla2", 14.5, "libre", 4.3], ["farmaresiduos", 18.25, "libre", 4.55],
			["farmaacero", 5.5, "libre", 8.4], ["farmacarro", 2.0, "libre", 8.59]],
		"arriba": [["farmarobot", 4.5], ["farmarobot2", 15.5],
			["farmaisla1", 5.5, "libre", 5.3], ["farmaisla2", 14.5, "libre", 5.3], ["farmaresiduos", 18.25, "libre", 5.55],
			["farmaacero", 5.5, "libre", 9.4], ["farmacarro", 2.0, "libre", 9.59]]}},
	"almacen-farmacia": {"colocados": {
		"abajo": [["farmabalda1", 1.9], ["farmabalda2", 5.2], ["farmabalda4", 8.5], ["farmabalda3", 11.8], ["farmabalda1", 15.1],
			["farmapalet1", 2.0, "libre", 7.4], ["farmapalet4", 5.0, "libre", 7.4], ["farmapalet3", 11.33, "libre", 7.4], ["farmapalet5", 14.67, "libre", 7.4],
			["farmacarretilla", 15.8, "libre", 4.0]],
		"arriba": [["farmabalda3", 1.88], ["farmabalda1", 5.12], ["farmabalda4", 11.21], ["farmabalda2", 14.79],
			["farmapalet3", 2.17, "abajo"], ["farmapalet1", 5.33, "abajo"], ["farmapalet5", 8.5, "abajo"], ["farmapalet2", 11.67, "abajo"], ["farmapalet4", 14.83, "abajo"],
			["farmacarretilla", 15.8, "libre", 6.0]]}},
	"bano-farmacia": {"colocados": {
		"abajo": [["taquillaropa", 6.0], ["staffsinkropa", 3.3, "izquierda"], ["stafftoiletropa", 6.7, "izquierda"], ["lockerbenchropa", 7.75, "derecha"]],
		"arriba": [["taquillaropa", 6.0], ["staffsinkropa", 3.3, "izquierda"], ["stafftoiletropa", 6.7, "izquierda"], ["lockerbenchropa", 9.2, "derecha"]],
	}},
	# la joyería (parte 9): vitrinas bajas en filas, vitrinas altas contra la pared; detrás, la trastienda (como un
	# almacén pequeño) y la cámara acorazada con sus cajas fuertes
	"tienda-joyeria": {
		# M77: la joyería fija (Tienda.PLANOS). (29 nov, el dueño: el plano, a 50 × 30 como las demás, y sus muebles de GPT) Con la puerta
		# abajo: contra la pared de arriba, las vitrinas altas (la de joyas, la de collares y la torre de relojes) con el mismo hueco entre
		# todo en cada trozo de pared (entre las puertas de la trastienda y de la cámara, con las hornacinas colgadas entre ellas:
		# mapa.PANELES_TIENDA); en medio, el mostrador desde el cliente, y dos filas de tres vitrinas bajas a cada lado del paso de la
		# entrada (30 nov, el dueño: sin las dos de en medio, las más cerca del mostrador y de la salida, y 1 dic: más separadas entre ellas, a
		# 1,75 casillas de lado y 2 entre filas, y cada una distinta, joyavitrinabaja1 a 12; en la
		# inversa, un poco más abajo, despegadas de las altas). Volteada, las altas en la
		# pared de la entrada (con las hornacinas y los cuadros), las filas más arriba y el mostrador,
		# desde el dependiente, abajo, entre las puertas
		"colocados": {
			"abajo": [
				["joyavitrinaalta", 2.042], ["joyatorre", 4.771], ["joyavitrinacollares", 7.5], ["joyatorre2", 10.229], ["joyavitrinaalta2", 12.959],
				["joyavitrinacollares2", 18.735], ["joyavitrinaalta3", 23.578], ["joyavitrinaalta4", 28.422], ["joyavitrinacollares3", 33.266],
				["joyavitrinaalta5", 38.938], ["joyavitrinaalta6", 44.062],
				["joyamostrador", 23.0, "libre", 4.5],   # (1 dic, el dueño: más abajo, despegado de la pared)
				["joyavitrinabaja1", 4.0, "libre", 5.5], ["joyavitrinabaja5", 8.75, "libre", 5.5], ["joyavitrinabaja9", 13.5, "libre", 5.5],
				["joyavitrinabaja3", 32.5, "libre", 5.5], ["joyavitrinabaja11", 37.25, "libre", 5.5], ["joyavitrinabaja7", 42.0, "libre", 5.5],
				["joyavitrinabaja6", 4.0, "libre", 9.0], ["joyavitrinabaja10", 8.75, "libre", 9.0], ["joyavitrinabaja2", 13.5, "libre", 9.0],
				["joyavitrinabaja8", 32.5, "libre", 9.0], ["joyavitrinabaja4", 37.25, "libre", 9.0], ["joyavitrinabaja12", 42.0, "libre", 9.0],
			],
			"arriba": [
				# (1 dic, el dueño) a cada lado de la puerta de la entrada, de izquierda a derecha: la torre de relojes, una vitrina
				# alta, el cuadro (colgado: mapa.PANELES_TIENDA), la otra vitrina alta y otra torre, con el mismo hueco entre todo, la
				# pared y la puerta (2,29 casillas)
				["joyatorre3", 2.979], ["joyavitrinaalta5", 7.021], ["joyavitrinacollares2", 14.979], ["joyatorre", 19.021],
				["joyatorre2", 26.979], ["joyavitrinaalta6", 31.021], ["joyavitrinacollares3", 38.979], ["joyatorre4", 43.021],
				["joyavitrinabaja1", 4.0, "libre", 4.0], ["joyavitrinabaja5", 8.75, "libre", 4.0], ["joyavitrinabaja9", 13.5, "libre", 4.0],
				["joyavitrinabaja3", 32.5, "libre", 4.0], ["joyavitrinabaja11", 37.25, "libre", 4.0], ["joyavitrinabaja7", 42.0, "libre", 4.0],
				["joyavitrinabaja6", 4.0, "libre", 7.5], ["joyavitrinabaja10", 8.75, "libre", 7.5], ["joyavitrinabaja2", 13.5, "libre", 7.5],
				["joyavitrinabaja8", 32.5, "libre", 7.5], ["joyavitrinabaja4", 37.25, "libre", 7.5], ["joyavitrinabaja12", 42.0, "libre", 7.5],
				["joyamostradordentro", 23.0, "libre", 8.5],
			],
		},
	},
	# la trastienda y la cámara acorazada (el centro libre, para la vitrina del premio: joyeria.gd), vacías mientras se
	# rehacen (29 nov, el dueño), y el aseo de empleados (M81) de la joyería fija (M77)
	# (1 dic, el dueño) la trastienda, colocada como el almacén de la electrónica (almacen-electronica) pero con los suyos, de GPT: las
	# estanterías con joyas (joyabalda), los palés (joyapalet) y los montones de cajas (joyacajas), mezclados en los sitios de las cajas, y
	# la carretilla con la caja fuerte (joyacarretilla)
	"trastienda-joyeria": {"colocados": {
		"abajo": [["joyabalda1", 1.9], ["joyabalda2", 5.2], ["joyabalda4", 8.5], ["joyabalda3", 11.8], ["joyabalda1", 15.1],
			["joyapalet1", 2.0, "libre", 7.4], ["joyacajas1", 5.0, "libre", 7.4], ["joyapalet2", 11.33, "libre", 7.4], ["joyacajas3", 14.67, "libre", 7.4],
			["joyacarretilla", 15.8, "libre", 4.0]],
		"arriba": [["joyabalda3", 1.88], ["joyabalda1", 5.12], ["joyabalda4", 11.21], ["joyabalda2", 14.79],
			["joyacajas2", 2.17, "abajo"], ["joyapalet3", 5.33, "abajo"], ["joyacajas1", 8.5, "abajo"], ["joyapalet1", 11.67, "abajo"], ["joyacajas3", 14.83, "abajo"],
			["joyacarretilla", 15.8, "libre", 6.0]]}},
	# (30 nov, el dueño) la cámara, con sus muebles de GPT: las estanterías de lingotes contra la pared de arriba (sin tapar el centro ni la
	# puerta, en la inversa), los bloques de cajas de seguridad a los lados, los palés abajo en las esquinas y dos cajas arrancadas por
	# el suelo; el centro, libre para la vitrina del premio (joyeria.gd). Igual en las dos versiones
	"acorazada-joyeria": {"colocados": {
		# (1 dic, el dueño) más estanterías, todas distintas: en la normal, seis seguidas en la pared de arriba
		"abajo": [["joyalingotes", 2.0], ["joyalingotes3", 5.2], ["joyalingotesvacia", 8.4], ["joyalingotes5", 11.6], ["joyalingotes4", 14.8],
			["joyalingotes2", 18.0],
			# (1 dic, el dueño) los bloques de cajas, de dos en dos a cada lado, juntos y pegados a las paredes de los lados, en dos
			# filas (no pegadas a las estanterías, y con sitio para pasar entre ellas); y los palés abajo del todo, juntos en una fila,
			# dos en cada esquina. En medio (8-12), libre para la vitrina del premio y el paso de la puerta
			# (1 dic) los ocho, distintos
			["joyabloque1", 2.0, "libre", 4.0], ["joyabloque3", 6.0, "libre", 4.0], ["joyabloque5", 14.0, "libre", 4.0], ["joyabloque7", 18.0, "libre", 4.0],
			["joyabloque2", 2.0, "libre", 7.0], ["joyabloque", 6.0, "libre", 7.0], ["joyabloque4", 14.0, "libre", 7.0], ["joyabloque6", 18.0, "libre", 7.0],
			# (en la normal, a 9: más abajo los tapan los muebles altos de la sala de venta, que se dibujan por encima)
			["joyapale1", 1.0, "libre", 9.0], ["joyapale2", 2.9, "libre", 9.0], ["joyapale3", 17.1, "libre", 9.0], ["joyapale4", 19.0, "libre", 9.0]],   # (sin cajas arrancadas: en medio cortaban el paso)
		# en la inversa la puerta da a la pared de arriba: sin las estanterías vacías de sus lados (30 nov, el dueño)
		# (1 dic) y las de las esquinas, distintas, y otras dos a los lados de la puerta (a la misma distancia de la de la esquina y de
		# la puerta, que está en 9-11)
		"arriba": [["joyalingotes2", 2.0], ["joyalingotes3", 6.25], ["joyalingotes5", 13.75], ["joyalingotes6", 18.0],
			# (1 dic, el dueño) los bloques de cajas, de dos en dos a cada lado, juntos y pegados a las paredes de los lados, en dos
			# filas (no pegadas a las estanterías, y con sitio para pasar entre ellas); y los palés abajo del todo, juntos en una fila,
			# dos en cada esquina. En medio (8-12), libre para la vitrina del premio y el paso de la puerta
			# (1 dic) los ocho, distintos
			["joyabloque4", 2.0, "libre", 4.0], ["joyabloque6", 6.0, "libre", 4.0], ["joyabloque2", 14.0, "libre", 4.0], ["joyabloque", 18.0, "libre", 4.0],
			["joyabloque7", 2.0, "libre", 7.0], ["joyabloque1", 6.0, "libre", 7.0], ["joyabloque3", 14.0, "libre", 7.0], ["joyabloque5", 18.0, "libre", 7.0],
			["joyapale3", 1.0, "libre", 11.2], ["joyapale1", 2.9, "libre", 11.2], ["joyapale4", 17.1, "libre", 11.2], ["joyapale2", 19.0, "libre", 11.2]],   # (sin cajas arrancadas: en medio cortaban el paso)
	}},
	# (29 nov, el dueño) el aseo, igual que el de la ropa y la farmacia
	"bano-joyeria": {"colocados": {
		"abajo": [["taquillaropa", 6.0], ["staffsinkropa", 3.3, "izquierda"], ["stafftoiletropa", 6.7, "izquierda"], ["lockerbenchropa", 7.75, "derecha"]],
		"arriba": [["taquillaropa", 6.0], ["staffsinkropa", 3.3, "izquierda"], ["stafftoiletropa", 6.7, "izquierda"], ["lockerbenchropa", 9.2, "derecha"]],
	}},
	# Torre Velaria: (9 dic, el dueño) sus departamentos de oficina (Atención al cliente, Informática, Recursos Humanos,
	# Marketing, Seguridad corporativa y Dirección) se quitaron para rehacerlos uno a uno como la Sala de especímenes (están en git)
	# (6 dic, el dueño) la Sala de especímenes de la torre, diáfana: doce tanques de mutágeno: cuatro en una fila cerca de la pared de arriba y, de cada
	# uno, una columna de tres (con él) hacia abajo, alineados; el tanque ancho detrás del panel; dos columnas a cada lado del panel de mandos, que va en medio de la sala
	# (peligros/especimenes.gd), y el panel de mandos del científico en medio de la sala (de frente, el
	# científico delante, de espaldas)
	# (19 dic, el dueño: cuatro armarios de datos menos en cada versión; en su sitio, las luces de alarma: peligros/especimenes.gd, ALARMAS)
	"tienda-especimenes": {"colocados": {
		"abajo": [["tubosala", -1.0, "izquierda"], ["tubosala", -1.0, "derecha"], ["tubosala", 5.0, "izquierda"], ["tubosala", 5.0, "derecha"], ["tubosala", 11.0, "izquierda"], ["tubosala", 11.0, "derecha"], ["tubosala", 17.0, "izquierda"], ["tubosala", 17.0, "derecha"], ["tubosala", 23.0, "izquierda"], ["tubosala", 23.0, "derecha"],
			["armariodatos", 2.3], ["armariodatos", 18.2], ["armariodatos", 20.8], ["armariodatos", 25.2],
			["armariodatos", 27.8], ["armariodatos", 43.7], ["tanque", 6.0, "libre", 5.5], ["tanque", 14.0, "libre", 5.5],
			["tanque", 32.0, "libre", 5.5], ["tanque", 40.0, "libre", 5.5], ["panelmandos", 23.0, "libre", 14.5], ["tanque_ancho", 23.0, "libre", 8.0], ["tanque", 6.0, "libre", 12.0],
			["tanque", 6.0, "libre", 18.5], ["tanque", 14.0, "libre", 12.0], ["tanque", 14.0, "libre", 18.5], ["tanque", 32.0, "libre", 12.0], ["tanque", 32.0, "libre", 18.5],
			["tanque", 40.0, "libre", 12.0], ["tanque", 40.0, "libre", 18.5], ["anclaje", 4.0], ["anclaje", 6.0], ["anclaje", 8.0],
			["anclaje", 12.0], ["anclaje", 14.0], ["anclaje", 16.0], ["anclaje", 30.0], ["anclaje", 32.0],
			["anclaje", 34.0], ["anclaje", 38.0], ["anclaje", 40.0], ["anclaje", 42.0], ["anclaje", 23.0]],
		"arriba": [["tubosala", -1.0, "izquierda"], ["tubosala", -1.0, "derecha"], ["tubosala", 5.0, "izquierda"], ["tubosala", 5.0, "derecha"], ["tubosala", 11.0, "izquierda"], ["tubosala", 11.0, "derecha"], ["tubosala", 17.0, "izquierda"], ["tubosala", 17.0, "derecha"], ["tubosala", 23.0, "izquierda"], ["tubosala", 23.0, "derecha"], ["armariodatos", 2.344], ["armariodatos", 3.719], ["armariodatos", 9.844], ["armariodatos", 12.594], ["armariodatos", 18.406], ["armariodatos", 21.156], ["armariodatos", 24.844], ["armariodatos", 27.594], ["armariodatos", 33.406], ["armariodatos", 36.156], ["armariodatos", 42.281], ["armariodatos", 43.656],
			
			["tanque", 6.0, "libre", 9.5], ["tanque", 14.0, "libre", 9.5], ["tanque", 32.0, "libre", 9.5], ["tanque", 40.0, "libre", 9.5],
			["panelmandos_detras", 23.0, "libre", 12.5], ["tanque_ancho", 23.0, "libre", 19.5], ["tanque", 6.0, "libre", 16.0], ["tanque", 6.0, "libre", 22.5], ["tanque", 14.0, "libre", 16.0],
			["tanque", 14.0, "libre", 22.5], ["tanque", 32.0, "libre", 16.0], ["tanque", 32.0, "libre", 22.5], ["tanque", 40.0, "libre", 16.0], ["tanque", 40.0, "libre", 22.5]]}},
	# (9 dic, el dueño) el laboratorio, en siete estancias (Tienda.PLANOS "laboratorio"), cada una con sus muebles de GPT. Con la
	# puerta abajo, las de arriba (producción, I+D y control de calidad) tienen tapadas por el tabique sus tres últimas filas: sus
	# muebles van más arriba que con la puerta arriba, que se ven enteras. El vestuario y esclusa, el lavado y esterilización y la
	# sala de residuos, vacíos de momento (se les harán muebles de GPT)
	# la sala limpia de producción (20 × 15): en la pared de arriba, las dos cabinas robóticas, a los lados (con la puerta arriba,
	# esa pared tiene las puertas del vestuario, en medio, y de la cámara fría, a la izquierda); por la sala, en espejo y con el
	# pasillo del medio libre (de la puerta del vestuario a las de los lados), las dos líneas de envasado con su panel de pie por
	# fuera y, debajo, las mesas del brazo robótico y las cabinas de guantes (la de la derecha, en espejo: la escotilla, al pasillo)
	"tienda-laboratorio": {"colocados": {
		"abajo": [["labcabina", 4.75], ["labcabina", 15.25],
			["labpanel", 0.75, "libre", 4.5], ["lablinea", 5.2, "libre", 4.5], ["lablinea", 14.8, "libre", 4.5], ["labpanel", 19.25, "libre", 4.5],
			["labbrazo", 2.6, "libre", 10.2], ["labguantes", 6.6, "libre", 10.2], ["labguantes", 13.4, "libre", 10.2, "espejo"], ["labbrazo", 17.4, "libre", 10.2]],
		"arriba": [["labcabina", 5.85], ["labcabina", 14.15],   # (19 dic: algo apartadas, para la ducha de aire)
			["labpanel", 0.75, "libre", 5.0], ["lablinea", 5.2, "libre", 5.0], ["lablinea", 14.8, "libre", 5.0], ["labpanel", 19.25, "libre", 5.0],
			["labbrazo", 2.6, "libre", 11.5], ["labguantes", 6.6, "libre", 11.5], ["labguantes", 13.4, "libre", 11.5, "espejo"], ["labbrazo", 17.4, "libre", 11.5]]}},
	# el laboratorio de control de calidad (12 × 15), junto a producción: dos filas, cada una con la mesa del microscopio (con su
	# silla de espaldas delante) y la de tubos de ensayo (con su silla de lado a la derecha, mirándola)
	"calidad-laboratorio": {"colocados": {
		"abajo": [["labmicroscopio", 4.0, "libre", 4.3], ["labtubos", 9.0, "libre", 4.3], ["labsilla_detras", 4.0, "libre", 5.7], ["labsilla_lado", 11.0, "libre", 4.3],
			["labmicroscopio", 4.0, "libre", 9.8], ["labtubos", 9.0, "libre", 9.8], ["labsilla_detras", 4.0, "libre", 11.2], ["labsilla_lado", 11.0, "libre", 9.8]],
		"arriba": [["labmicroscopio", 4.0, "libre", 4.5], ["labtubos", 9.0, "libre", 4.5], ["labsilla_detras", 4.0, "libre", 5.9], ["labsilla_lado", 11.0, "libre", 4.5],
			["labmicroscopio", 4.0, "libre", 11.0], ["labtubos", 9.0, "libre", 11.0], ["labsilla_detras", 4.0, "libre", 12.4], ["labsilla_lado", 11.0, "libre", 11.0]]}},
	# el laboratorio de I+D (12 × 15): en la pared de arriba, las dos campanas extractoras a los lados y una estantería de
	# reactivos en medio; y los dos reactores
	# (19 dic, el dueño: en la de I+D y en la cámara fría, una sola estantería de reactivos; en el sitio de la otra, la luz de alarma:
	# personal_laboratorio.gd, ALARMAS)
	"investigacion-laboratorio": {"colocados": {
		"abajo": [["labcampana", 1.5], ["labestanteria", 7.5], ["labcampana", 10.5],
			["labreactor", 3.0, "libre", 9.5], ["labreactor", 9.0, "libre", 9.5]],
		"arriba": [["labcampana", 1.5], ["labestanteria", 7.5], ["labcampana", 10.5],
			["labreactor", 3.0, "libre", 10.5], ["labreactor", 9.0, "libre", 10.5]]}},
	# la cámara fría y almacén (17 × 10): las otras dos estanterías de reactivos, en la pared de arriba, y los dos contenedores de
	# cápsulas (lo que sale de las líneas de envasado); su puerta, a producción, a la derecha
	# el vestuario y esclusa (10 × 10; se entra por él): en la pared de arriba, a cada lado de la puerta (a producción con la puerta abajo;
	# la del pasillo con la puerta arriba), el armario de ropa limpia y el lavamanos; y el banco de cambio con barandilla, a la izquierda,
	# dejando libre el paso recto de la entrada a producción y el de la puerta del lavado, a la derecha
	"esclusa-laboratorio": {"colocados": {
		"abajo": [["labvarmario", 1.6], ["labvlavamanos", 8.4], ["labvbanco", 2.4, "libre", 5.5]],
		"arriba": [["labvarmario", 1.6], ["labvlavamanos", 8.4], ["labvbanco", 2.4, "libre", 4.0]]}},
	# el lavado y esterilización (9 × 10; se entra desde el vestuario, a la izquierda, y se sigue a los residuos, a la derecha): en la pared
	# de arriba, la lavadora de material, pegada a la izquierda, el autoclave, pegado a la derecha, y entre los dos, la estantería de material
	# limpio (16 dic, el dueño); el fregadero doble, en vertical, abajo
	# a la izquierda, por debajo de la puerta del vestuario (que para eso está más arriba: tienda.gd, del_plano) (16 dic, el dueño; y sin
	# la ventanilla de paso, que iba colgada a la izquierda);
	# suelto, abajo, el carro, dejando libre el paso de una puerta a la otra
	"lavado-laboratorio": {"colocados": {
		"abajo": [["labllavadora", 1.5], ["lablautoclave", 7.625], ["lablfregadero", 8.7, "izquierda"], ["lablestanteria", 4.21875], ["lablcarro", 7.3, "libre", 9.0]],
		"arriba": [["labllavadora", 1.5], ["lablautoclave", 7.625], ["lablfregadero", 5.7, "izquierda"], ["lablestanteria", 4.21875], ["lablcarro", 4.5, "libre", 6.4]]}},
	# la sala de residuos (7 × 10, en la esquina; se entra desde el lavado, por la izquierda): en la pared de arriba, la compactadora, la
	# estantería con cajas de residuos, la mesa de acero con los contenedores de cortantes encima y el cubo rojo (16 dic, el dueño: sin los dos
	# bidones azules sueltos de la pared de la derecha); sueltos, abajo, el carro jaula con los contenedores rojos, en la esquina de la izquierda, y ocho bidones amontonados en filas, en la de la
	# derecha (en la inversa, a la altura de lo que se ve; los dos, pegados a las paredes para no dejar rincones sin salida) (16 dic, el dueño)
	# (16 dic, el dueño: que las puertas abiertas no choquen con los muebles) las puertas del vestuario al lavado y del lavado a los
	# residuos, abiertas, suben por la pared hasta la esquina de arriba: ahí la lavadora del lavado y la
	# compactadora de los residuos, algo apartadas de la esquina, y el cubo rojo, en la pared de la derecha (prueba: --abiertas).
	# En el lavado, la estantería, en medio del hueco entre la lavadora y el autoclave (el dueño).
	# En los residuos, la compactadora, la estantería y la mesa, repartidas por igual (el dueño): entre la hoja abierta (que entra
	# 22 en la sala), ellas y la pared de la derecha, 7 de hueco en cada sitio
	"residuos-laboratorio": {"colocados": {
		"abajo": [["labrcompactadora", 1.53125], ["labrestanteria", 3.375], ["labrmesa", 5.6875], ["labrcubo", 2.4, "derecha"], ["labrcarro", 1.15, "libre", 9.45], ["labrbidones", 5.44, "libre", 9.1]],
		"arriba": [["labrcompactadora", 1.53125], ["labrestanteria", 3.375], ["labrmesa", 5.6875], ["labrcubo", 2.4, "derecha"], ["labrcarro", 1.15, "libre", 6.48], ["labrbidones", 5.44, "libre", 6.15]]}},
	# la cámara fría y almacén (19 dic, el dueño): en la pared de arriba, la nevera doble, el congelador, una estantería de reactivos y la
	# de cajas, repartidas como cuando había otra de reactivos (en su sitio, la alarma) (con la puerta abajo, hasta la puerta a producción; con la puerta arriba, la pared entera);
	# abajo, en fila contra el tabique, tres palés con cajas desde la esquina de la izquierda y los dos contenedores de cápsulas
	"camara_fria-laboratorio": {"colocados": {
		"abajo": [["labfnevera", 1.49], ["labfcongelador", 3.792], ["labestanteria", 9.677], ["labfcajas", 12.573],
			["labfpale", 1.25, "libre", 9.31], ["labfpale", 3.8, "libre", 9.31], ["labfpale", 6.35, "libre", 9.31], ["labcapsulas", 9.0, "libre", 9.44], ["labcapsulas", 11.2, "libre", 9.44]],
		"arriba": [["labfnevera", 1.99], ["labfcongelador", 4.792], ["labestanteria", 11.677], ["labfcajas", 15.073],
			["labfpale", 1.25, "libre", 6.36], ["labfpale", 3.8, "libre", 6.36], ["labfpale", 6.35, "libre", 6.36], ["labcapsulas", 9.0, "libre", 6.48], ["labcapsulas", 11.2, "libre", 6.48]]}},
	# (20 dic, el dueño) el animalario, en cinco estancias (Tienda.PLANOS "animalario"). La sala de colonias (30 × 15): a cada lado, dos
	# estanterías de jaulas, una entera y otra reventada, en diagonal; y en la pared de arriba, el muro de colonias, a tramos, tres,
	# alternando reventados y enteros, y a la derecha, junto a la puerta a ensayos, el puesto de vigilancia (con la puerta arriba, que
	# está en esa pared, entre medias). En el centro, el terrario de la reina. Y dos carros de comida, uno
	# pegado al terrario y otro a una estantería, para no dejar rincones estrechos
	"tienda-animalario": {"colocados": {
		"abajo": [["animcolonia", 4.45], ["animcolonia_rota", 12.15], ["animcolonia", 19.85], ["animpuesto", 26.5],
			["animterrario", 15.0, "libre", 8.8], ["animcarro", 9.7, "libre", 9.2], ["animcarro", 22.3, "libre", 6.0],
			["animjaulas", 4.0, "libre", 6.0], ["animjaulas_rota", 4.0, "libre", 10.8],
			["animjaulas_rota", 26.0, "libre", 6.0], ["animjaulas", 26.0, "libre", 10.8]],
		"arriba": [["animcolonia_rota", 3.85], ["animcolonia", 10.95], ["animcolonia_rota", 18.05], ["animpuesto", 27.2],
			["animterrario", 15.0, "libre", 9.8], ["animcarro", 9.7, "libre", 10.2], ["animcarro", 22.3, "libre", 12.2],
			["animjaulas", 4.0, "libre", 6.5], ["animjaulas_rota", 4.0, "libre", 12.2],
			["animjaulas_rota", 26.0, "libre", 6.5], ["animjaulas", 26.0, "libre", 12.2]]}},
	# el vestuario del animalario (16 × 10; se entra por él): en la pared de arriba, dos armarios de batas a la izquierda de la puerta y dos
	# lavamanos a la derecha; y dos bancos de cambio, en las dos esquinas de abajo. (20 dic, el dueño) En todas las estancias, una luz de
	# alarma en un hueco de la pared de arriba (peligros/terrario_reina.gd, ALARMAS)
	"vestuario-animalario": {"colocados": {
		"abajo": [["labvarmario", 1.8], ["labvarmario", 4.4], ["labvlavamanos", 11.5], ["labvlavamanos", 14.3],
			["labvbanco", 2.02, "libre", 9.5], ["labvbanco", 13.98, "libre", 9.5]],
		"arriba": [["labvarmario", 1.8], ["labvarmario", 4.4], ["labvlavamanos", 11.8], ["labvlavamanos", 14.5],
			["labvbanco", 2.02, "libre", 6.45], ["labvbanco", 13.98, "libre", 6.45]]}},
	# la sala de necropsias (14 × 10): en la pared de arriba, el fregadero, con la alarma encima, la mesa de los cortantes, el congelador de las
	# muestras y, en la de la derecha, el cubo rojo; suelta, la mesa de necropsias, a la derecha, dejando libre el paso entre sus dos puertas. El
	# fregadero, apartado de la esquina: ahí va la hoja abierta de la puerta al vestuario
	"necropsia-animalario": {"colocados": {
		"abajo": [["animfregadero", 3.4], ["labrmesa", 9.9], ["labfcongelador", 12.2], ["labrcubo", 13.53, "libre", 2.4], ["animnecropsia", 9.8, "libre", 6.2]],
		"arriba": [["animfregadero", 3.4], ["labrmesa", 9.9], ["labfcongelador", 12.2], ["labrcubo", 13.53, "libre", 2.0], ["animnecropsia", 9.8, "libre", 4.3]]}},
	# la cuarentena (14 × 10): en la pared de arriba, las jaulas de aislamiento con su filtro, la cabina de guantes y, junto a la
	# puerta, la alarma; y dos bidones azules en la esquina de abajo a la izquierda
	"cuarentena-animalario": {"colocados": {
		"abajo": [["animfiltro", 3.6], ["labguantes", 9.0], ["labrbidon", 0.55, "libre", 9.5], ["labrbidon", 1.65, "libre", 9.5]],
		"arriba": [["animfiltro", 3.6], ["labguantes", 9.0], ["labrbidon", 0.55, "libre", 6.5], ["labrbidon", 1.65, "libre", 6.5]]}},
	# la sala de ensayos (15 × 15): en la pared de arriba, algo separadas para que no asomen por encima, dos estanterías de jaulas, una entera y otra reventada; la mesa de operaciones, entre
	# las dos (con la puerta arriba, que está en esa pared, a la derecha); y por la sala, la báscula, pegada a la izquierda, y la mesa del
	# microscopio, a la derecha
	"ensayos-animalario": {"colocados": {
		"abajo": [["animjaulas", 2.9, "libre", 0.8125], ["animjaulas_rota", 12.2, "libre", 0.8125], ["animoperaciones", 7.5, "libre", 4.4],
			["animbascula", 1.77, "libre", 10.5], ["labmicroscopio", 12.7, "libre", 10.0]],
		"arriba": [["animjaulas", 2.9, "libre", 0.8125], ["animjaulas_rota", 12.2, "libre", 0.8125], ["animoperaciones", 11.5, "libre", 6.4],
			["animbascula", 1.77, "libre", 12.8], ["labmicroscopio", 12.7, "libre", 12.4]]}},
	# (22 dic, el dueño) la morgue, en cuatro estancias (Tienda.PLANOS "morgue"). El depósito de cadáveres (29 × 15): la pared de arriba,
	# llena de cajones (con la puerta arriba, esa pared tiene dos puertas: solo los que caben entre ellas y a su derecha), y las cinco camillas (el dueño: todas aquí)
	"tienda-morgue": {"colocados": {
		"abajo": [["morcajones", 3.62], ["morcajones_abierto", 9.06], ["morcajones", 14.5], ["morcajones", 19.94], ["morcajones_abierto", 25.38],
			["morcamilla", 10.5, "libre", 6.5], ["morcamilla", 10.5, "libre", 10.0], ["morcamilla", 17.5, "libre", 8.25], ["morcamilla", 24.5, "libre", 6.5], ["morcamilla", 24.5, "libre", 10.0]],
		"arriba": [["morcajones", 10.3], ["morcajones_abierto", 15.74], ["morcajones", 25.0],
			["morcamilla", 10.5, "libre", 7.5], ["morcamilla", 10.5, "libre", 11.0], ["morcamilla", 17.5, "libre", 9.25], ["morcamilla", 24.5, "libre", 7.5], ["morcamilla", 24.5, "libre", 11.0]]}},
	# la recepción de cuerpos (27 × 11; se entra por ella): el mostrador entre las dos puertas de arriba, y a la izquierda, dos armarios de batas
	"recepcion-morgue": {"colocados": {
		"abajo": [["mormostrador", 15.0, "libre", 4.0], ["labvarmario", 1.8], ["labvarmario", 4.4]],
		"arriba": [["mormostrador", 15.0, "libre", 4.0], ["labvarmario", 1.8], ["labvarmario", 4.4]]}},
	# la sala de autopsias (16 × 15): dos mesas, cada una con su lámpara de pie al lado, y en la pared de arriba el fregadero, la mesa de los
	# cortantes, el congelador de muestras y el cubo rojo
	"autopsias-morgue": {"colocados": {
		"abajo": [["animfregadero", 3.0], ["labrmesa", 7.0], ["labfcongelador", 10.0], ["labrcubo", 14.5],
			["mormesa", 5.6, "libre", 5.8], ["morlampara", 1.75, "libre", 6.3, "espejo"],
			["mormesa", 11.4, "libre", 10.6], ["morlampara", 7.55, "libre", 11.1, "espejo"]],
		"arriba": [["animfregadero", 3.0], ["labfcongelador", 11.0], ["labrmesa", 13.0], ["labrcubo", 15.2],
			["mormesa", 5.6, "libre", 7.0], ["morlampara", 1.75, "libre", 7.5, "espejo"],
			["mormesa", 11.4, "libre", 11.6], ["morlampara", 7.55, "libre", 12.1, "espejo"]]}},
	# la sala del incinerador (18 × 11): el incinerador en la pared de arriba, las bolsas a su lado, esperando, y dos cubos rojos
	"incinerador-morgue": {"colocados": {
		"abajo": [["morincinerador", 13.2], ["morbolsas", 16.8], ["morbolsas", 4.0], ["labrcubo", 1.0]],
		"arriba": [["morincinerador", 9.0], ["morbolsas", 12.8], ["morbolsas", 15.2], ["labrcubo", 1.0]]}},
	# (25 dic, el dueño) los dormitorios de ensayo, en cinco estancias (Tienda.PLANOS "dormitorios"). El dormitorio común (29 × 15): dos filas
	# de camas, unas hechas y otras deshechas, con monitores entre ellas y un pasillo en medio; sin cama delante de ninguna puerta (las dos de
	# la pared larga, en 6 y 20, y la de observación, a la izquierda: por eso la segunda fila tiene una menos)
	"tienda-dormitorios": {"colocados": {
		"abajo": [["dorcama_deshecha", 2.2], ["dorcama", 9.2], ["dorcama_deshecha", 13.0], ["dorcama", 16.8], ["dorcama", 23.4], ["dorcama_deshecha", 27.2],
			["dormonitor", 4.2, "libre", 0.7], ["dormonitor", 11.1, "libre", 0.7], ["dormonitor", 25.3, "libre", 0.7],
			["dorcama", 9.2, "libre", 8.8], ["dorcama_deshecha", 13.0, "libre", 8.8], ["dorcama_deshecha", 16.8, "libre", 8.8],
			["dorcama_deshecha", 23.4, "libre", 8.8], ["dorcama", 27.2, "libre", 8.8],
			["dormonitor", 14.9, "libre", 7.7], ["dormonitor", 25.3, "libre", 7.7], ["lablcarro", 20.1, "libre", 0.6]],
		"arriba": [["dorcama_deshecha", 2.2], ["dorcama", 9.2], ["dorcama_deshecha", 13.0], ["dorcama", 16.8], ["dorcama", 23.4], ["dorcama_deshecha", 27.2],
			["dormonitor", 11.1, "libre", 0.7], ["dormonitor", 25.3, "libre", 0.7],
			["dorcama", 9.2, "libre", 10.6], ["dorcama_deshecha", 13.0, "libre", 10.6], ["dorcama_deshecha", 16.8, "libre", 10.6],
			["dorcama_deshecha", 23.4, "libre", 10.6], ["dorcama", 27.2, "libre", 10.6],
			["dormonitor", 14.9, "libre", 9.5], ["dormonitor", 25.3, "libre", 9.5], ["lablcarro", 20.1, "libre", 10.6]]}},
	# el ingreso (18 × 11; se entra por él): las taquillas y el armario de la ropa limpia en la pared de arriba, el mostrador y un banco
	"ingreso-dormitorios": {"colocados": {
		"abajo": [["dortaquillas", 6.1], ["dortaquillas", 9.9], ["labvarmario", 16.2], ["mormostrador", 7.2, "libre", 5.2], ["labvbanco", 4.0, "libre", 9.2]],
		"arriba": [["dortaquillas", 2.4], ["dortaquillas", 6.2], ["labvarmario", 16.2], ["mormostrador", 7.2, "libre", 4.0], ["labvbanco", 8.2, "libre", 6.8]]}},
	# los aseos y duchas (17 × 11): en la pared de arriba, tres duchas a la izquierda de la puerta y tres inodoros y un lavamanos a la derecha; y un banco
	"duchas-dormitorios": {"colocados": {
		"abajo": [["showertray", 1.2], ["showertray", 3.45], ["showertray", 5.7], ["dorinodoro", 10.4], ["dorinodoro", 12.0], ["dorinodoro", 13.6],
			["labvlavamanos", 15.6], ["labvbanco", 12.0, "libre", 6.5]],
		"arriba": [["showertray", 1.2], ["showertray", 3.45], ["showertray", 5.7], ["dorinodoro", 10.4], ["dorinodoro", 12.0], ["dorinodoro", 13.6],
			["labvlavamanos", 15.6], ["labvbanco", 12.0, "libre", 5.0]]}},
	# la sala de observación (16 × 15): los puestos de vigilancia en la pared de arriba, con sus sillas (dos con la puerta abajo; con la puerta
	# arriba, esa pared tiene dos puertas y solo cabe uno), la nevera de los medicamentos y, suelta en medio, la mesa de las muestras
	"observacion-dormitorios": {"colocados": {
		"abajo": [["dorpuesto", 3.4], ["dorpuesto", 9.8], ["labfnevera", 14.6], ["labsilla_detras", 3.4, "libre", 2.4], ["labsilla_detras", 9.8, "libre", 2.4],
			["labtubos", 8.0, "libre", 7.6]],
		"arriba": [["dorpuesto", 8.5], ["labfnevera", 1.3], ["labsilla_detras", 8.5, "libre", 2.4], ["labtubos", 8.5, "libre", 8.6]]}},
	# la habitación de aislamiento (9 × 11): una sola cama, suelta en medio, que se pueda rodear, y su monitor
	"aislamiento-dormitorios": {"colocados": {
		"abajo": [["dorcama_deshecha", 4.5, "libre", 6.4], ["dormonitor", 6.6, "libre", 5.3]],
		"arriba": [["dorcama_deshecha", 4.5, "libre", 3.7], ["dormonitor", 6.6, "libre", 2.6]]}},
	# (25 dic, el dueño) el quirófano, en cinco estancias (Tienda.PLANOS "quirofano"). La sala de operaciones (24 × 15): suelta en medio, que se
	# pueda rodear, la mesa con el robot cirujano detrás, la lámpara a un lado y la máquina de anestesia y el monitor al otro; delante, la mesa
	# del instrumental. En la pared de arriba, la estantería, la nevera, el esterilizador y los cubos
	"tienda-quirofano": {"colocados": {
		"abajo": [["quirobot", 12.0, "libre", 5.4], ["quimesa", 12.0, "libre", 7.1], ["morlampara", 7.3, "libre", 7.4, "espejo"],
			["quianestesia", 16.8, "libre", 6.8], ["dormonitor", 19.2, "libre", 6.8], ["quiinstrumental", 8.0, "libre", 10.4],
			["labestanteria", 2.0], ["lablautoclave", 5.6], ["labfnevera", 18.6], ["labrmesa", 21.2], ["labrcubo", 23.2]],
		"arriba": [["quirobot", 12.0, "libre", 7.4], ["quimesa", 12.0, "libre", 9.1], ["morlampara", 7.3, "libre", 9.4, "espejo"],
			["quianestesia", 16.8, "libre", 8.8], ["dormonitor", 19.2, "libre", 8.8], ["quiinstrumental", 8.0, "libre", 12.2],
			["labestanteria", 2.0], ["lablautoclave", 5.6], ["labfnevera", 18.6], ["labrmesa", 21.2], ["labrcubo", 23.2]]}},
	# el preoperatorio (29 × 11; se entra por él): el mostrador, las taquillas y el armario de batas en la pared de arriba, un banco y dos camillas
	"preoperatorio-quirofano": {"colocados": {
		"abajo": [["mormostrador", 12.0, "libre", 4.0], ["dortaquillas", 17.1], ["dortaquillas", 21.0], ["labvarmario", 27.2], ["labvbanco", 12.0, "libre", 8.0],
			["morcamilla_vacia", 18.2, "libre", 6.2], ["morcamilla_vacia", 26.4, "libre", 7.4], ["labvbanco", 2.4]],
		"arriba": [["mormostrador", 12.0, "libre", 4.0], ["dortaquillas", 17.3], ["dortaquillas", 21.2], ["labvarmario", 25.0], ["labvbanco", 12.0, "libre", 6.8],
			["morcamilla_vacia", 18.6, "libre", 5.6], ["morcamilla_vacia", 25.6, "libre", 5.6], ["labvbanco", 2.4]]}},
	# el lavado de cirujanos (9 × 15): el fregadero de los tres grifos y el armario de batas en la pared de arriba (con la puerta arriba, el
	# armario no cabe), y un banco
	"lavado_cirujanos-quirofano": {"colocados": {
		"abajo": [["quifregadero", 3.1], ["labvarmario", 7.5], ["labvbanco", 4.0, "libre", 7.0]],
		"arriba": [["quifregadero", 3.0], ["labvbanco", 4.0, "libre", 7.6]]}},
	# el almacén de gases (16 × 11): las jaulas de las bombonas en la pared de arriba (de adorno: no explotan) y, sueltos, un palé y un carro
	"gases-quirofano": {"colocados": {
		"abajo": [["quibombonas", 2.2], ["quibombonas", 10.4], ["quibombonas", 14.0], ["labfpale", 3.4, "libre", 6.6], ["lablcarro", 5.3]],
		"arriba": [["quibombonas", 2.2], ["quibombonas", 6.2], ["quibombonas", 10.2], ["labfcajas", 14.0], ["labfpale", 3.4, "libre", 5.6], ["lablcarro", 9.0, "libre", 5.6]]}},
	# la reanimación (11 × 15): las camas de los recién operados, con sus monitores
	"reanimacion-quirofano": {"colocados": {
		"abajo": [["dorcama", 1.6], ["dorcama_deshecha", 5.5], ["dorcama", 9.4], ["dormonitor", 3.55, "libre", 0.7], ["dormonitor", 7.45, "libre", 0.7],
			["dorcama_deshecha", 9.4, "libre", 8.8], ["dormonitor", 7.45, "libre", 7.7]],
		"arriba": [["dorcama", 1.6], ["dorcama_deshecha", 9.9], ["dormonitor", 3.55, "libre", 0.7], ["dormonitor", 7.85, "libre", 0.7],
			["dorcama_deshecha", 5.5, "libre", 10.6], ["dorcama", 9.4, "libre", 10.6], ["dormonitor", 7.45, "libre", 9.5]]}},
	# (31 dic, el dueño) la sala de servidores, en cinco estancias (Tienda.PLANOS "servidores"). La nave (23 × 15): armarios en la pared de
	# arriba, con las rejillas del gas entre ellos (mapa.gd, PANELES_TIENDA), y una fila suelta en medio, que hace dos pasillos: en ellos
	# espera la tropa de élite (hackeo.gd, PUESTOS: que ninguno caiga en un armario ni detrás)
	"tienda-servidores": {"colocados": {
		"abajo": [["serarmario", 2.6], ["serarmario_abierto", 7.4], ["serarmario", 15.6], ["serarmario", 20.4],
			["serarmario", 4.5, "libre", 8.2], ["serarmario_abierto", 11.5, "libre", 8.2], ["serarmario", 18.5, "libre", 8.2]],
		"arriba": [["serarmario", 2.6], ["serarmario_abierto", 7.4], ["serbaterias", 21.0], ["serbaterias", 22.2],
			["serarmario", 4.5, "libre", 8.2], ["serarmario_abierto", 11.5, "libre", 8.2], ["serarmario", 18.5, "libre", 8.2]]}},
	# el control de accesos (31 × 11; se entra por él): el arco de seguridad delante de la entrada, el mostrador, las taquillas y un banco
	"accesos-servidores": {"colocados": {
		"abajo": [["serarco_izq", 6.6875, "libre", 6.6], ["serarco_der", 9.3125, "libre", 6.6], ["mormostrador", 21.5, "libre", 4.6],
			["dortaquillas", 19.6], ["dortaquillas", 23.5], ["labvbanco", 28.0], ["labvbanco", 28.0, "libre", 7.6]],
		"arriba": [["serarco_izq", 6.6875, "libre", 4.6], ["serarco_der", 9.3125, "libre", 4.6], ["mormostrador", 21.5, "libre", 4.6],
			["dortaquillas", 19.6], ["dortaquillas", 23.5], ["labvbanco", 28.0], ["labvbanco", 28.0, "libre", 7.0]]}},
	# la climatización (11 × 15): las máquinas de aire, en la pared de arriba y dos sueltas
	"climatizacion-servidores": {"colocados": {
		"abajo": [["seraire", 1.4], ["seraire", 3.9], ["seraire", 6.4], ["seraire", 2.6, "libre", 7.6], ["seraire", 5.1, "libre", 7.6]],
		"arriba": [["seraire", 1.4], ["seraire", 9.4], ["seraire", 2.6, "libre", 9.4], ["seraire", 5.1, "libre", 9.4]]}},
	# el cuarto eléctrico (14 × 11): los cuadros y las baterías de emergencia en la pared de arriba y, sueltas, unas cajas
	"electrico-servidores": {"colocados": {
		"abajo": [["sercuadro", 1.3], ["serbaterias", 3.2], ["serbaterias", 9.0], ["serbaterias", 10.2], ["sercuadro", 12.4], ["labfpale", 2.2, "libre", 8.0]],
		"arriba": [["sercuadro", 1.3], ["sercuadro", 3.7], ["sercuadro", 6.1], ["serbaterias", 8.6], ["serbaterias", 9.8], ["serbaterias", 11.0],
			["labfpale", 2.2, "libre", 7.0]]}},
	# la sala de programación (10 × 15): la mesa del informático joven, que está de pie delante (hackeo.gd, SU_SITIO), y sus armarios
	"programacion-servidores": {"colocados": {
		"abajo": [["sermesa", 4.5], ["serbaterias", 8.6], ["serarmario_abierto", 6.4, "libre", 11.4]],
		"arriba": [["sermesa", 4.5], ["serbaterias", 8.6], ["serarmario_abierto", 6.4, "libre", 12.4]]}},
	# (31 dic, el dueño) Recursos Humanos, en seis estancias (Tienda.PLANOS "rrhh"; siempre con la entrada abajo). La oficina general (30 × 18):
	# en la pared de arriba, entre sus dos puertas (de 6 a 8 y de 26 a 28), la cristalera (huida.gd, en 21); los puestos, a la izquierda: delante
	# del cristal y de la entrada, libre, que ahí se pelea
	"tienda-rrhh": {"colocados": {"abajo": [["rharchivadores", 2.4], ["plant", 5.3], ["copier", 10.2], ["watercooler", 12.4], ["plant", 14.0],
		["rhpuesto", 4.6, "libre", 8.2], ["rhpuesto", 12.4, "libre", 8.2], ["rhpuesto", 4.6, "libre", 14.0], ["rhpuesto", 12.4, "libre", 14.0]]}},
	# la ventanilla (14 × 8), donde se esconde la secretaria
	"ventanilla-rrhh": {"colocados": {"abajo": [["rharchivadores", 2.4], ["plant", 5.4], ["copier", 11.6], ["wastebasket", 13.4]]}},
	# el despacho de dirección (15 × 8), el archivo de personal (15 × 8), la sala de reuniones (15 × 9) y la de descanso (15 × 8)
	"jefatura-rrhh": {"colocados": {"abajo": [["plant", 1.0], ["rhlibreria", 7.5], ["plant", 14.0], ["rhdirectivo", 7.5, "libre", 4.4],
		["lobbysofa", 5.0, "derecha"]]}},
	"expedientes-rrhh": {"colocados": {"abajo": [["rharchivadores", 2.4], ["rharchivadores", 6.6], ["rharchivadores", 10.8], ["plant", 14.0],
		["rharchivadores", 3.0, "libre", 5.4], ["rharchivadores", 12.0, "libre", 5.4]]}},
	"reuniones-rrhh": {"colocados": {"abajo": [["rhpantalla", 3.4], ["copier", 11.0], ["plant", 13.6], ["rhreuniones", 8.0, "libre", 5.4]]}},
	"descanso-rrhh": {"colocados": {"abajo": [["rhcocina", 3.4], ["watercooler", 9.8], ["lobbysofa", 12.0], ["plant", 14.2], ["wastebasket", 0.8, "derecha"]]}},
	# (31 dic, el dueño) la zona de residuos, en cinco estancias (Tienda.PLANOS "vertedero"). La nave (33 × 15): todo contra la pared de
	# arriba, con el contenedor del que salió la masa en medio, y el resto libre: ahí se pelea con sus ocho trozos. Con la puerta arriba,
	# esa pared tiene tres puertas (de 4 a 6, de 15 a 17 y de 30 a 32)
	"tienda-vertedero": {"colocados": {
		"abajo": [["rescontenedor", 2.6], ["rescontenedor", 7.0], ["resbidones", 10.6], ["rescontenedor_roto", 14.4], ["resbidones", 18.2],
			["rescontenedor", 21.8], ["rescontenedor", 26.2]],
		"arriba": [["resbidones", 1.5], ["rescontenedor", 8.6], ["rescontenedor_roto", 12.8], ["rescontenedor", 19.4], ["resbidones", 23.0],
			["rescontenedor", 26.6]]}},
	# la recogida (16 × 11; se entra por ella): la trampilla de la basura en la pared (mapa.gd, PANELES_TIENDA), con cubos al lado, y un
	# contenedor suelto a medio llevar
	"recogida-vertedero": {"colocados": {
		"abajo": [["rescubo", 6.0], ["rescubo", 11.6], ["rescubo", 13.1], ["rescubo", 14.6], ["rescontenedor", 3.6, "libre", 8.4]],
		"arriba": [["rescubo", 1.0], ["rescubo", 7.2], ["rescubo", 8.7], ["rescubo", 14.6], ["rescontenedor", 9.4, "libre", 7.4]]}},
	# el depósito de mutágeno (11 × 11): el tanque y los bidones
	"mutageno-vertedero": {"colocados": {
		"abajo": [["resbidones", 1.4], ["resbidones", 7.6], ["resbidones", 9.9], ["restanque", 3.6, "libre", 8.2]],
		"arriba": [["restanque", 3.6], ["resbidones", 8.0], ["resbidones", 8.8, "libre", 7.4]]}},
	# la sala de la compactadora (17 × 11)
	"compactado-vertedero": {"colocados": {
		"abajo": [["rescompactadora", 7.6], ["rescontenedor", 13.4], ["labfpale", 11.0, "libre", 7.4]],
		"arriba": [["rescompactadora", 7.6], ["rescontenedor", 13.4], ["resbidones", 2.0], ["labfpale", 11.0, "libre", 6.8]]}},
	# el cuarto de la limpieza (12 × 15), donde se encierra la limpiadora: lo de siempre, y las fregonas colgadas (mapa.gd, colgados)
	"utiles-vertedero": {"colocados": {
		"abajo": [["storageshelf", 1.8], ["storageshelf", 10.2], ["janitorcart", 4.0, "derecha"], ["trashcan", 11.0, "derecha"]],
		"arriba": [["storageshelf", 1.8], ["storageshelf", 10.2], ["janitorcart", 4.0, "derecha"], ["trashcan", 11.0, "derecha"]]}},
	# (20 dic, el dueño) el invernadero, en cuatro estancias (Tienda.PLANOS "invernadero"). La nave de cultivo (46 × 15), como un laboratorio
	# (el dueño): a cada lado, desde la pared, tres columnas iguales, una junto a otra: arriba, un depósito de riego, y debajo, las cámaras de
	# cultivo con flores y la última con brotes (dos cámaras con la puerta abajo; tres con la puerta arriba, que tiene la nave más a la vista).
	# Con la puerta arriba, las columnas que caen delante de una puerta van sin depósito, y el de la esquina de la derecha, del todo en ella
	# (centrado pisaba la puerta de al lado). El centro, libre: ahí irá la planta madre
	"tienda-invernadero": {"colocados": {
		"abajo": [
			["invdeposito", 3.25, "libre", 0.6875], ["invcamara", 3.25, "libre", 5.1], ["invcamarabrotes", 3.25, "libre", 9.5],
			["invdeposito", 9.75, "libre", 0.6875], ["invcamara", 9.75, "libre", 5.1], ["invcamarabrotes", 9.75, "libre", 9.5],
			["invdeposito", 16.25, "libre", 0.6875], ["invcamara", 16.25, "libre", 5.1], ["invcamarabrotes", 16.25, "libre", 9.5],
			["invdeposito", 29.75, "libre", 0.6875], ["invcamara", 29.75, "libre", 5.1], ["invcamarabrotes", 29.75, "libre", 9.5],
			["invdeposito", 36.25, "libre", 0.6875], ["invcamara", 36.25, "libre", 5.1], ["invcamarabrotes", 36.25, "libre", 9.5],
			["invdeposito", 42.75, "libre", 0.6875], ["invcamara", 42.75, "libre", 5.1], ["invcamarabrotes", 42.75, "libre", 9.5]],
		"arriba": [
			["invdeposito", 3.25, "libre", 0.6875], ["invcamara", 3.25, "libre", 5.41], ["invcamara", 3.25, "libre", 9.86], ["invcamarabrotes", 3.25, "libre", 14.31],
			["invcamara", 9.75, "libre", 5.41], ["invcamara", 9.75, "libre", 9.86], ["invcamarabrotes", 9.75, "libre", 14.31],
			["invdeposito", 16.25, "libre", 0.6875], ["invcamara", 16.25, "libre", 5.41], ["invcamara", 16.25, "libre", 9.86], ["invcamarabrotes", 16.25, "libre", 14.31],
			["invdeposito", 29.75, "libre", 0.6875], ["invcamara", 29.75, "libre", 5.41], ["invcamara", 29.75, "libre", 9.86], ["invcamarabrotes", 29.75, "libre", 14.31],
			["invcamara", 36.25, "libre", 5.41], ["invcamara", 36.25, "libre", 9.86], ["invcamarabrotes", 36.25, "libre", 14.31],
			["invdeposito", 43.125, "libre", 0.6875], ["invcamara", 42.75, "libre", 5.41], ["invcamara", 42.75, "libre", 9.86], ["invcamarabrotes", 42.75, "libre", 14.31]]}},
	# la sala de germinación del invernadero (14 × 10): en la pared de arriba, la estantería de cultivo con luces a la izquierda y la cámara de
	# crecimiento a la derecha; con la puerta abajo, esa pared tiene en medio la puerta a la nave, y la incubadora va suelta en medio de la sala,
	# que se pueda rodear (el dueño); con la puerta arriba, la puerta a la nave está en la de abajo, y la incubadora, en medio de las otras dos
	"germinacion-invernadero": {"colocados": {
		"abajo": [["investanteria", 4.5], ["invcrecimiento", 11.625], ["invincubadora", 7.0, "libre", 6.0]],
		"arriba": [["investanteria", 2.2], ["invincubadora", 7.0], ["invcrecimiento", 11.75]]}},
	# el secadero y extracción del invernadero (14 × 10): en la pared de arriba, a la izquierda, el frigorífico de muestras (con la puerta
	# abajo, esa pared tiene en medio la puerta a la nave), y a la derecha, el secador de bandejas; y suelto en medio de la sala, que se
	# pueda rodear, el evaporador rotativo
	"secadero-invernadero": {"colocados": {
		"abajo": [["invfrigorifico", 4.44], ["invsecador", 10.97], ["invevaporador", 7.0, "libre", 6.0]],
		"arriba": [["invfrigorifico", 2.0], ["invsecador", 12.0], ["invevaporador", 7.0, "libre", 6.0]]}},
	# (21 dic, el dueño) con la puerta abajo (la que sale), en la pared de arriba de las tres estancias pequeñas, a la izquierda, la
	# válvula de riego (peligros.gd), y a su derecha, los dos muebles con la puerta a la nave centrada entre ellos y los tres, centrados
	# en lo que queda de pared
	# el vestíbulo de trasplantes del invernadero (16 × 10; se entra por él, y tiene puertas en las cuatro paredes): en la pared de arriba, el
	# fregadero a la izquierda y la balda colgada a la derecha; y la mesa de trasplantes, suelta en medio, que se pueda rodear (el dueño),
	# con paso de sobra entre ella y las cuatro puertas (con la puerta arriba, algo más arriba: la pared de abajo es un tabique que tapa
	# las últimas filas)
	"trasplantes-invernadero": {"colocados": {
		"abajo": [["invfregadero", 4.9], ["invbalda", 12.6], ["invmesa", 8.0, "libre", 5.5]],
		"arriba": [["invfregadero", 2.8], ["invbalda", 13.2], ["invmesa", 8.0, "libre", 5.4]]}},
	# el cuarto de la limpieza donde se encierra la limpiadora de noche (planta.gd, cuarto_limpieza): el carro y un cubo de
	# basura donde iban el lavabo y el váter del aseo. (9 dic, el dueño: dormido, como su rescate, desde que se quitaron los
	# departamentos de la torre, que se rehacen uno a uno; era el aseo de Recursos Humanos)
	"limpieza-limpiadora": {"colocados": {
		"abajo": [["janitorcart", 2.5, "izquierda"], ["trashcan", 6.0, "izquierda"]],
		"arriba": [["janitorcart", 2.5, "izquierda"], ["trashcan", 6.0, "izquierda"]],
	}},
	# la tienda destrozada del jefe de la planta
	"jefe-tienda": {
		"muebles": ["gondola", "metalshelf", "pallet", "checkout", "mannequin"],
		"cuantos": [2, 3],
	},
	# la Cocina central del cocinero (minijefe; planta.gd pone apt.tipo = "cocinero"): tres fogones o freidoras en cada
	# pared (hasta el 23 nov rebosaban aceite hirviendo, M82), siempre en el mismo sitio (muebles.gd, fijos): en el fondo, dos
	# freidoras y un fogón industrial, con dos mesas de acero entre medias (no sueltan nada); a cada lado, tres fogones
	# (las freidoras no tienen dibujo de lado). La pared de abajo, vacía (ahí está la puerta)
	"jefe-cocinero": {
		"muebles": [],
		"cuantos": [0, 0],
		# y en medio, su olla gigante (cocinero.gd: va a removerla y, si termina, se cura)
		"en_medio": "bigpot",
		"fijos": {
			"arriba": ["fryer", "steeltable", "industrialstove", "steeltable", "fryer"],
			"izquierda": ["industrialstove", "industrialstove", "industrialstove"],
			"derecha": ["industrialstove", "industrialstove", "industrialstove"],
		},
	},
	# el Despacho de Recursos Humanos de la directora (minijefa de Torre Velaria; planta.gd pone apt.tipo = "directora"):
	# siempre los mismos muebles en el mismo sitio (muebles.gd, fijos), todos de la torre: en el fondo, los archivadores,
	# las librerías y en medio su mesa de dirección (con una lámpara a cada lado, para que siempre haya luz); a cada lado,
	# la sala de espera (dos sofás, la fuente de agua y plantas). El medio, libre para la pelea; la pared de abajo, vacía
	# (ahí está la puerta)
	"jefe-directora": {
		"muebles": [],
		"cuantos": [0, 0],
		"fijos": {
			"arriba": ["filecabinet", "bookcase", "lamp", "execdesk", "lamp", "bookcase", "filecabinet"],
			"izquierda": ["plant", "lobbysofa", "watercooler", "lobbysofa", "plant"],
			"derecha": ["plant", "lobbysofa", "watercooler", "lobbysofa", "plant"],
		},
	},
	# el Centro de datos del informático (minijefe de Torre Velaria; planta.gd pone apt.tipo = "informatico"): en el fondo, una
	# pared de armarios de servidores (con dos lámparas, para que haya algo de luz) y, en medio, filas de armarios sueltos con
	# pasillos entre ellas (muebles.gd, islas), detrás de los que esconderse de los teclados. Sus lucecitas parpadean y lucen
	# también a oscuras (informatico.gd, pintar_lucecitas): con el apagón, lo único que se ve además de la linterna
	"jefe-informatico": {
		"muebles": [],
		"cuantos": [0, 0],
		"fijos": {
			"arriba": ["serverrack", "serverrack", "lamp", "serverrack", "serverrack", "watercooler", "serverrack", "serverrack",
				"lamp", "serverrack", "serverrack"],
		},
		"islas": {"muebles": ["serverrack"], "fila": 3, "entre": 0, "cada": 230},
	},
	# el Plató de presentaciones del presentador (minijefe de Torre Velaria): en el fondo, el escenario, con la pantalla
	# gigante, el atril y dos focos de pie (los de su ataque: presentador.gd) y, en el resto, filas de butacas vistas de
	# espaldas, con pasillos entre ellas, con el público de zombis sentado (lo sienta él al llegar)
	"jefe-presentador": {
		"muebles": [],
		"cuantos": [0, 0],
		"fijos": {
			"arriba": ["spotlight", "lamp", "lectern", "stagescreen", "lamp", "spotlight"],
		},
		"islas": {"muebles": ["theaterseats"], "fila": 2, "entre": 0, "cada": 150, "arriba": 170.0},
	},
	# la Sala de fotocopias del becario (minijefe de Torre Velaria): en el fondo, tres fotocopiadoras (las de su ataque:
	# corre a la más cercana y saca sus copias, becario.gd) con impresoras, archivadores y dos lámparas; a los lados, fuentes
	# de agua y plantas, y en medio dos filas de escritorios con pasillos, detrás de los que esconderse del carrito
	"jefe-becario": {
		"muebles": [],
		"cuantos": [0, 0],
		"fijos": {
			"arriba": ["copier", "printer", "lamp", "filecabinet", "copier", "filecabinet", "lamp", "printer", "copier"],
			"izquierda": ["plant", "watercooler", "plant"],
			"derecha": ["plant", "watercooler", "plant"],
		},
		"islas": {"muebles": ["officedesk"], "fila": 2, "entre": 120, "cada": 230, "arriba": 150.0},
	},
	# la Oficina de seguridad del antidisturbios (minijefe; planta.gd pone apt.tipo = "antidisturbios"): taquillas
	# metálicas sueltas (muebles.gd, islas con su "pasillo"). Contra ellas se le agrieta el escudo al estrellarse
	# cargando (antidisturbios.gd: a la 3ª, revienta); el resto, libre para la pelea. (16 dic, el dueño: era muy pesado
	# llevarlo contra ellas) Más: una fila en la pared de arriba (las taquillas solo tienen dibujo de frente: en los
	# lados no van) y las de en medio, más juntas
	"jefe-antidisturbios": {
		"muebles": [],
		"cuantos": [0, 0],
		"fijos": {"arriba": ["lockers", "lockers", "lockers", "lockers", "lockers", "lockers"]},
		"islas": {"muebles": ["lockers"], "fila": 1, "entre": 0, "cada": 200, "pasillo": 190, "puerta": 120.0,
			"centro": Vector2(170, 110)},
	},
	# el Taller de costura de la modista (minijefa): lleno de maniquíes de cuerpo entero, entre los que se esconde
	"jefe-modista": {
		"muebles": ["tallmannequin", "clothesrack", "tallmannequin", "checkout"],
		"cuantos": [4, 6],
		"iguales": {"tallmannequin": 6, "clothesrack": 2},
		"islas": {"muebles": ["tallmannequin"], "fila": 2, "entre": 80, "cada": 230},
	},
	# el pasillo del centro comercial
	"galeria": {
		# M77: puestos a mano, iguales en todas las plantas (Planta.generar); casillas desde la esquina del suelo (la 2,2 de
		# la galería). Las puertas de las tiendas están siempre en las casillas 14 y 42 (12 y 40 desde aquí), arriba y
		# abajo, y el ascensor en la 28 (26), con su cartel a la izquierda; los escaparates, a cada lado de las puertas de
		# arriba, solo salen en algunas plantas (no junto a la sala de mantenimiento ni en la tienda de un minijefe), pero
		# su sitio se deja libre siempre. En el centro, nada: por ahí se va de una punta a la otra
		# (17 nov: el dueño la está rehaciendo y la ha dejado vacía, solo con las entradas de las tiendas; antes llevaba
		# plantas, bancos y maniquíes)
		# (17 nov: cuatro palmeras, todas en la pared de arriba: una en la 46,6, entre el escaparate y el cartel de salida, que
		# está siempre arriba a la derecha, y otra en su espejo, la 5,4; y una a cada lado del ascensor, la 23 y la 29. La
		# pared de abajo, sin nada. Los neones se apartan de ellas solos: mapa.poner_neones_galeria)
		# (y tres bancos en medio del pasillo: uno delante de cada tienda de la pared de abajo, mirando hacia ella, y otro
		# entre los dos, delante del ascensor. Obstáculos para despistar a los guardas dándoles la vuelta. El suelo tiene 8
		# casillas de hondo: el 4, su mitad)
		"colocados": {"abajo": [
			["palmera", 5.4], ["palmera", 23.0], ["palmera", 29.0], ["palmera", 46.6],
			["bancogaleria", 12.0, "libre", 4.0], ["bancogaleria", 26.0, "libre", 4.0], ["bancogaleria", 40.0, "libre", 4.0],
		]},
	},
	# Los pasillos de Torre Velaria (tercer edificio), puestos a mano como la galería (mismas casillas: las puertas de los
	# departamentos, en la 12 y la 40; el ascensor, en la 26, con su cartel a la izquierda, en la 22-24): el pasillo de
	# laboratorio de las plantas 14 a 11, casi vacío (6 dic, el dueño: que se vean las cristaleras de arriba abajo, planta.gd
	# cristaleras_torre): solo cuatro kentias, delante del trozo de pared blanca que hay entre cada par de cristaleras (en x
	# 236, 677, 1125 y 1566) (las fuentes de agua de la izquierda de cada puerta, quitadas el 9 dic, el dueño: ahí va el cartel
	# con el símbolo de la sala, puerta.gd); y el vestíbulo de la planta baja (que no tiene la puerta de la 12), con la recepción, la maqueta de la torre y los
	# tornos de acceso
	"torre": {
		"colocados": {"abajo": [["kentia", 5.375], ["kentia", 19.15625], ["kentia", 33.15625], ["kentia", 46.9375]]},
	},
	"vestibulo": {
		"colocados": {"abajo": [
			["plant", 1.0], ["lobbysofa", 5.0],
			["lobbysofa", 47.5], ["plant", 51.0],
			["plant", 1.0, "abajo"], ["watercooler", 19.0, "abajo"], ["plant", 26.0, "abajo"], ["watercooler", 33.0, "abajo"],
			["plant", 51.0, "abajo"],
		]},
	},
	# Las viviendas de los supervivientes rescatados (viviendas.gd): el pasillo y la habitación de cada uno
	# ("habitacion-<id>"; "habitacion", la de quien no tenga la suya). Sin muebles sueltos: solo los "colocados" (la
	# entrada de las viviendas es "izquierda"). Cada habitación es un trastero: un colchón en el suelo en la esquina de arriba a
	# la derecha (donde estaba la cama), con la colcha del color de cada uno, para distinguir las habitaciones, y en la de
	# arriba a la izquierda una estantería metálica vacía, algo separada de ella (el centro, en la casilla 2,5)
	# El pasillo, el de una zona de trasteros: cajas de cartón y alguna carretilla contra la pared de arriba (la de abajo
	# queda detrás de la cara del tabique), lejos de las puertas de las habitaciones (en las casillas 5 y 6, 18 y 19, 31 y 32
	# del pasillo) y de la entrada, a la izquierda; a la izquierda de la primera puerta de arriba no hay nada: allí va el
	# cartel de «TRASTEROS» (mapa.gd). La carretilla de la derecha, contra el final del pasillo (que acaba en la casilla 38)
	"pasillo-viviendas": {"muebles": [], "cuantos": [0, 0], "colocados": {"izquierda": [["handtruck", 10.0], ["boxpile", 14.5],
		["boxstack", 24.5], ["boxpile", 26.6], ["handtruck", 36.5]]}},
	"habitacion": {"muebles": [], "cuantos": [0, 0]},
	"habitacion-policia": {"muebles": [], "cuantos": [0, 0], "colocados": {"izquierda": [["storageshelf", 2.5], ["mattress_policia", 10.6]]}},
	"habitacion-medico": {"muebles": [], "cuantos": [0, 0], "colocados": {"izquierda": [["storageshelf", 2.5], ["mattress_medico", 10.6]]}},
	"habitacion-militar": {"muebles": [], "cuantos": [0, 0], "colocados": {"izquierda": [["storageshelf", 2.5], ["mattress_militar", 10.6]]}},
	"habitacion-ferretero": {"muebles": [], "cuantos": [0, 0], "colocados": {"izquierda": [["storageshelf", 2.5], ["mattress_ferretero", 10.6]]}},
	"habitacion-farmaceutica": {"muebles": [], "cuantos": [0, 0], "colocados": {"izquierda": [["storageshelf", 2.5], ["mattress_farmaceutica", 10.6]]}},
	"habitacion-tecnico": {"muebles": [], "cuantos": [0, 0], "colocados": {"izquierda": [["storageshelf", 2.5], ["mattress_tecnico", 10.6]]}},
	"habitacion-programador": {"muebles": [], "cuantos": [0, 0], "colocados": {"izquierda": [["storageshelf", 2.5], ["mattress_programador", 10.6]]}},
	"habitacion-recepcionista": {"muebles": [], "cuantos": [0, 0], "colocados": {"izquierda": [["storageshelf", 2.5], ["mattress_recepcionista", 10.6]]}},
	"habitacion-limpiadora": {"muebles": [], "cuantos": [0, 0], "colocados": {"izquierda": [["storageshelf", 2.5], ["mattress_limpiadora", 10.6]]}},
}
