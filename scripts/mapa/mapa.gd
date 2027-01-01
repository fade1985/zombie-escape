# Monta un sitio de la planta (el pasillo, un apartamento, la sala de mantenimiento, las viviendas de los
# rescatados, la exposición o la sala de pruebas) a partir de sus datos (planta.gd):
#   - el suelo de cada habitación y la tapa de los muros (vistos desde arriba), en un dibujo de fondo
#   - las caras de los muros (de frente, 3 casillas de alto), ordenadas con los personajes
#   - los choques de los muros, las puertas, los muebles (mueble.gd) y la llave
#   - el mapa de por dónde se puede andar (navegación), para que los zombis rodeen tabiques y muebles
#   - la niebla: en un apartamento, las habitaciones que aún no se han pisado se ven a oscuras, y lo que hay
#     dentro ni se ve ni se le puede apuntar (como src/game-mapa.js del juego JS); en las viviendas, las cerradas
#
# Las texturas son las mismas del juego JS (assets/sprites/): cada habitación elige su suelo y su pared con
# una cuenta sobre su posición, así que dos habitaciones iguales de sitio salen iguales.
extends Node2D

signal llave_cogida

const CASILLA := 32
const MURO := 64
const VELO := Color(0.68, 0.68, 0.68)   # la tapa de los muros, oscurecida para que quede por detrás del suelo
const CONTORNO := Color("#1d1b2c")      # la raya oscura "de dibujo animado" donde el suelo toca un muro (como en el JS)
const FILO := Color(1, 1, 1, 0.14)      # el filo de luz de la tapa de los muros, junto al contorno
# la pletina de latón gastado del paso entre dos habitaciones, en rayas de 1 píxel: sombra, brillo, latón y sombra
const PLETINA := [Color("#2a221c"), Color("#b8a37a"), Color("#8a7552"), Color("#4a3c2c")]
const CARA := preload("res://scripts/mapa/cara_pared.gd")
const TABIQUE := preload("res://scripts/mapa/tabique.gd")   # lo alto de las paredes, con "cajas" (poner_cajas)
const FUERA := Color(0.05, 0.04, 0.06)   # con "cajas", el muro que sobra alrededor: oscuro, como el fondo de fuera del mapa
const PUERTA := preload("res://scripts/mapa/puerta.gd")
const MUEBLE := preload("res://scripts/mapa/mueble.gd")
const ORDENADOR := preload("res://scripts/mapa/ordenador.gd")
const TELE_SALON := preload("res://scripts/mapa/tele_salon.gd")   # la tele del salón que enseña las noticias (M91)
const EXCLAMACION := preload("res://scripts/mapa/exclamacion.gd")   # el «!» de encima de la taquilla con una skin sin ver
# Lo que se usa de la sala de mantenimiento, en la pared de arriba de sus estancias (planta.gd; lo demás son muebles
# del catálogo): la mesa del ordenador, en medio de la del despacho, con el corcho colgado a su izquierda; el banco de
# trabajo y el baúl, en el taller, con la estantería en medio para no usar uno queriendo usar el otro; y la taquilla de
# las skins de Johnny (skins.gd), en el vestuario, en medio de lo que deja libre el plato de ducha
const ORDENADOR_X := 576.0
const CORCHO_X := 480.0
const CORCHO := preload("res://assets/sprites/corcho.png")   # (tools/guias_mantenimiento.py)
const ARMARITO := preload("res://scripts/mapa/armarito.gd")
const ARRIMABLE := preload("res://scripts/mapa/arrimable.gd")
const BANCO_X := 820.0
const BAUL_X := 1040.0   # (pegado a la derecha del taller)
const TAQUILLA_X := 260.0
# Los suelos y paredes de las estancias de la sala de mantenimiento: el taller, de vinilo gris con motitas y pared blanca
# con su zócalo del mismo vinilo (tools/taller_vinilo.py); el vestuario, de azulejo blanco y baldosa beis
# (tools/vestuario_azulejo.py); y el despacho, de ladrillo visto y tarima envejecida (tools/despacho_ladrillo.py). Sin sangre:
# es el sitio seguro del juego. [suelo, pared, techo]: sprites suelo-<x>, pared-<x> y techo-<x>
const ESTILO_MANTENIMIENTO := {"taller": ["taller", "taller", "mantenimiento"],
	"vestuario": ["vestuario", "vestuario", "bano-b"], "despacho": ["despacho", "despacho", "salon-c"]}
const DUCHA_AIRE := preload("res://scripts/mapa/ducha_aire.gd")   # la del vestuario a producción, en el laboratorio de la torre
const PUERTA_BANO := preload("res://scripts/mapa/puerta_bano.gd")   # las puertas de dentro de las casas (y las cerradas de las viviendas)
const ATASCO := preload("res://scripts/peligros/atasco.gd")   # la del almacén de la electrónica, atascada por el cortocircuito
const ZONAS_SEGURAS := ["mantenimiento", "viviendas", "armas", "expo"]   # donde las puertas de madera no llevan sangre ni arañazos
const CARTEL_SALIDA := preload("res://scripts/mapa/cartel_salida.gd")   # el EXIT de la salida de incendios (encima de la pared de arriba del pasillo)
const CARTEL_SALIDA_A := 76.0   # a cuánto del fondo del pasillo va su centro
const CARTEL_TRASTEROS := preload("res://scripts/mapa/cartel_trasteros.gd")   # el de la entrada del pasillo de las viviendas
const LINEA_TRASTERO := preload("res://assets/sprites/linea-trastero.png")   # la línea amarilla del suelo de ese pasillo (tools/trastero.py)
const LAMPARA := preload("res://escenas/luces/lampara.tscn")
const APLIQUE := preload("res://assets/sprites/aplique-pared.png")
const LLAVE := preload("res://assets/sprites/objeto-llave-puerta.png")
# la tarjeta de acceso de Velaria (la de nivel 1 de Torre Velaria, 6 dic: tools/muebles_gpt.py, de GPT): en la torre, en vez de la llave
const TARJETA := preload("res://assets/ui/iconos/tarjeta.png")
const MANCHAS := preload("res://assets/sprites/manchas-suelo.png")
const AZOTEA := preload("res://assets/sprites/azotea-gpt.png")   # la azotea entera, de GPT (tools/azotea_gpt.py)
const GARAJE := preload("res://assets/sprites/garaje-gpt.png")   # el garaje del reto del día entero, de GPT (tools/garaje_gpt.py)
# El suelo y la pared de las habitaciones de un piso que no dependen de dónde caen (que cambia al voltear el piso):
# "<uso>-<tipo>" -> [sufijo del suelo, sufijo de la pared] (suelo-<estilo><sufijo>, pared-<estilo><sufijo>; con "" en uno, ese
# se sigue eligiendo según dónde cae). El dormitorio de matrimonio, siempre con el suelo gris azulado y el papel beige, con la
# puerta arriba y abajo; el individual, con el suelo rojo; el salón, con el suelo de madera de nogal, oscuro y con las tablas en
# horizontal (tools/suelo_salon.py), para que no se confunda con el del pasillo (que sigue con el de siempre)
const ESTILO_FIJO := {"dormitorio-matrimonio": ["-matrimonio", "-matrimonio"], "dormitorio-individual": ["-individual", "-individual"], "cocina": ["-pisos", "-pisos"], "salon": ["-pisos", "-pisos"],
	# el piso del cazador: el salón de trofeos, con piedra caliza y tarima de roble viejo, de GPT (tools/piso_cazador_gpt.py), y el
	# dormitorio, con piedra oscura y tarima color miel; la cocina, con tablas de pino y losas de pizarra (el baño y el pasillo, en su rama)
	"salon-cazador": ["-cazador", "-cazador"], "cocina-cazador": ["-cazador", "-cazador"], "dormitorio-cazador": ["-cazador", "-cazador"]}
const ESTILO_DE := {"salon": "salon", "jefe": "salon", "cocina": "cocina", "dormitorio": "dormitorio", "bano": "bano"}
# Las salas de las tiendas del centro comercial: [suelos (uno al azar), pared]. Sprites suelo-<x>, pared-<x> y
# techo-<x>. El aseo de las tiendas usa los del baño de los pisos (ESTILO_DE).
const ESTILO_TIENDA := {
	"tienda": [["venta-a", "venta-b"], "venta"], "jefe": [["venta-a", "venta-b"], "venta"],
	"almacen": [["almacen"], "almacen"], "camara": [["camara"], "camara"], "cocina": [["cocinaind"], "cocinaind"],
	"taller": [["linoleo"], "almacen"], "taquillas": [["linoleo"], "almacen"], "rebotica": [["linoleo"], "venta"],
	"probadores": [["moqueta"], "venta"],
	# la joyería (parte 9): su sala de venta con mármol ("<uso>-<tipo de tienda>" manda sobre "<uso>"), la trastienda
	# como un almacén y la cámara acorazada con suelo de chapa de acero
	# (29 nov, el dueño) rehecha: porcelánico blanco y pared blanca con rodapié de aluminio, de GPT (tools/suelos_joyeria_gpt.py)
	"tienda-joyeria": [["venta-joyeria-d1"], "venta-joyeria-d1", "venta"],
	# (30 nov, el dueño) y la cámara acorazada: losas de hormigón pulido gris claro y bloques grandes de hormigón gris oscuro (1 dic), de GPT
	"acorazada-joyeria": [["acorazada-joyeria-d1"], "acorazada-joyeria-d1", "almacen"],
	# la Cocina central del cocinero ("jefe-<apt.tipo>", 24 nov, el dueño): suelo de rejillas de acero, para que el fuego de
	# los fogones en damero salga de debajo; cada panel es un cuadro del damero (tools/suelo_rejilla.py)
	"jefe-cocinero": [["rejilla"], "venta"],
	# la ferretería (20 nov, el dueño): hormigón pulido gris y pared blanca con rodapié de chapa, destrozados (de GPT:
	# tools/taller_ferreteria_gpt.py; se mezclan a trozos, MEZCLA_TIENDA)
	# (del 20 al 23 nov, la pared fue toda de paneles perforados de chapa gris oscura; el 23 nov el dueño la devolvió a la blanca,
	# con un panel de herramientas distinto colgado en cada hueco: PANELES_TIENDA)
	"tienda-ferreteria": [["venta-ferreteria-d1"], "venta-ferreteria-d1", "venta"],
	# la tienda de ropa, rehecha por dentro (18 nov, el dueño): tarima de roble claro y pared rosa empolvado con rodapié
	# dorado acanalado, de 4 casillas (su pared alta), de GPT (tools/ropa_gpt.py)
	"tienda-ropa": [["ropa"], "ropa"], "probadores-ropa": [["ropa"], "ropa"],
	# y su aseo de empleados, como el vestuario de Johnny en la sala de mantenimiento (azulejo blanco y baldosa beis; el tercero, su techo)
	"bano-ropa": [["vestuario"], "vestuario", "bano-b"],
	# (20 nov, el dueño) y el aseo y el almacén de la ferretería, igual que esos
	"bano-ferreteria": [["vestuario"], "vestuario", "bano-b"], "almacen-ferreteria": [["trastero"], "trastero-pasillo", "trastero"],
	# (24 nov, el dueño) y los de la farmacia, iguales
	"bano-farmacia": [["vestuario"], "vestuario", "bano-b"], "almacen-farmacia": [["trastero"], "trastero-pasillo", "trastero"],
	# (25 nov, el dueño) y los del supermercado, iguales
	"bano-supermercado": [["vestuario"], "vestuario", "bano-b"], "almacen-supermercado": [["trastero"], "trastero-pasillo", "trastero"],
	# (29 nov, el dueño) y el aseo de la joyería, igual
	"bano-joyeria": [["vestuario"], "vestuario", "bano-b"],
	# (26 nov, el dueño) y los de la electrónica, iguales
	"bano-electronica": [["vestuario"], "vestuario", "bano-b"], "almacen-electronica": [["trastero"], "trastero-pasillo", "trastero"],
	# y su sala de juegos en red, en el sitio del taller (de momento con el uso "taquillas"): porcelánico blanco roto y pared de yeso blanco
	# con una franja negra arriba con su tira de luz LED roja y rodapié negro, destrozados (26 nov, el dueño; de GPT, tools/suelos_electronica_gpt.py;
	# se mezclan a trozos, MEZCLA_TIENDA)
	"taquillas-electronica": [["juegos-electronica-d1"], "juegos-electronica-d1", "almacen"],
	# (27 nov, el dueño) y su sala de venta, igual que la de juegos (con su tira de neón)
	"tienda-electronica": [["juegos-electronica-d1"], "juegos-electronica-d1", "almacen"],
	# y su sala de venta (porcelánico gris claro y pared de listones de madera clara sobre un panel gris), destrozada (25 nov, el dueño;
	# de GPT, tools/suelos_supermercado_gpt.py; se mezclan a trozos, MEZCLA_TIENDA)
	"tienda-supermercado": [["venta-supermercado-d1"], "venta-supermercado-d1", "venta"],
	# y su cámara frigorífica (resina gris oscuro y paneles aislantes blancos con rodapié de acero, con escarcha y hielo), igual
	"camara-supermercado": [["camara-supermercado-d1"], "camara-supermercado-d1", "camara"],
	# (28 nov, el dueño) el aseo del restaurante, igual que los demás, y su cámara, igual que la del súper
	"bano-restaurante": [["vestuario"], "vestuario", "bano-b"],
	"camara-restaurante": [["camara-supermercado-d1"], "camara-supermercado-d1", "camara"],
	# y su comedor (tarima de madera marrón oscura y pared de yeso melocotón con rodapié blanco), destrozado (28 nov, el dueño; de GPT,
	# tools/suelos_restaurante_gpt.py; se mezclan a trozos, MEZCLA_TIENDA)
	"tienda-restaurante": [["comedor-restaurante-d1"], "comedor-restaurante-d1", "venta"],
	# (28 nov) y el pasillo de los aseos de los clientes, igual que el comedor
	"pasaje-restaurante": [["comedor-restaurante-d1"], "comedor-restaurante-d1", "venta"],
	# y su cocina (baldosa crema antideslizante y azulejo blanco), destrozada, igual (28 nov, el dueño)
	"cocina-restaurante": [["cocina-restaurante-d1"], "cocina-restaurante-d1", "almacen"],
	# y su sala de venta (porcelánico gris y pared blanca con franja verde) y su rebotica (vinilo gris y paneles de chapa blanca),
	# destrozadas (24 nov, el dueño; de GPT, tools/suelos_farmacia_gpt.py; se mezclan a trozos, MEZCLA_TIENDA)
	"tienda-farmacia": [["venta-farmacia-d1"], "venta-farmacia-d1", "venta"],
	"rebotica-farmacia": [["rebotica-farmacia-d1"], "rebotica-farmacia-d1", "almacen"],
	# y su taller, destrozado (baldosa de barro roja y pared de hormigón blanca, de GPT: tools/taller_ferreteria_gpt.py)
	"taller-ferreteria": [["taller-ferreteria-d1"], "taller-ferreteria-d1", "almacen"],
	# y su almacén, como el pasillo de los trasteros pero sin la línea amarilla (hormigón y chapa; el techo, el de los trasteros)
	"almacen-ropa": [["trastero"], "trastero-pasillo", "trastero"], "trastienda": [["linoleo"], "almacen"], "acorazada": [["acorazada"], "almacen"],
	# las salas de Torre Velaria (tercer edificio). (9 dic, el dueño: sus departamentos de oficina, con la moqueta, el tabique, el
	# centro de datos y el parquet de la parte 2 del plan, se quitaron para rehacerlos uno a uno; están en git)
	# (6 dic, el dueño) la Sala de especímenes: resina gris moteada sin juntas y pared blanca con zócalo de resina (tools/especimenes_gpt.py)
	"tienda-especimenes": [["especimenes"], "especimenes"],
	# (9 dic, el dueño) y el laboratorio, con el mismo suelo y pared que ella en sus siete estancias (Tienda.PLANOS "laboratorio")
	"tienda-laboratorio": [["especimenes"], "especimenes"], "esclusa-laboratorio": [["especimenes"], "especimenes"],
	"calidad-laboratorio": [["especimenes"], "especimenes"], "investigacion-laboratorio": [["especimenes"], "especimenes"],
	"camara_fria-laboratorio": [["especimenes"], "especimenes"], "lavado-laboratorio": [["especimenes"], "especimenes"],
	"residuos-laboratorio": [["especimenes"], "especimenes"],
	# (20 dic, el dueño) y el animalario, igual, en sus cinco
	"tienda-animalario": [["especimenes"], "especimenes"], "vestuario-animalario": [["especimenes"], "especimenes"],
	"ensayos-animalario": [["especimenes"], "especimenes"], "necropsia-animalario": [["especimenes"], "especimenes"],
	"cuarentena-animalario": [["especimenes"], "especimenes"],
	# (20 dic, el dueño) y el invernadero, de momento, también
	"tienda-invernadero": [["especimenes"], "especimenes"], "trasplantes-invernadero": [["especimenes"], "especimenes"],
	"germinacion-invernadero": [["especimenes"], "especimenes"], "secadero-invernadero": [["especimenes"], "especimenes"],
	# (22 dic, el dueño) y la morgue
	"tienda-morgue": [["especimenes"], "especimenes"], "recepcion-morgue": [["especimenes"], "especimenes"],
	"autopsias-morgue": [["especimenes"], "especimenes"], "incinerador-morgue": [["especimenes"], "especimenes"],
	# (25 dic, el dueño) y los dormitorios de ensayo
	"tienda-dormitorios": [["especimenes"], "especimenes"], "ingreso-dormitorios": [["especimenes"], "especimenes"],
	"duchas-dormitorios": [["especimenes"], "especimenes"], "observacion-dormitorios": [["especimenes"], "especimenes"],
	"aislamiento-dormitorios": [["especimenes"], "especimenes"],
	# (25 dic, el dueño) y el quirófano
	"tienda-quirofano": [["especimenes"], "especimenes"], "preoperatorio-quirofano": [["especimenes"], "especimenes"],
	"lavado_cirujanos-quirofano": [["especimenes"], "especimenes"], "gases-quirofano": [["especimenes"], "especimenes"],
	"reanimacion-quirofano": [["especimenes"], "especimenes"],
	# (31 dic, el dueño) y la sala de servidores
	"tienda-servidores": [["especimenes"], "especimenes"], "accesos-servidores": [["especimenes"], "especimenes"],
	"electrico-servidores": [["especimenes"], "especimenes"], "climatizacion-servidores": [["especimenes"], "especimenes"],
	"programacion-servidores": [["especimenes"], "especimenes"],
	# (31 dic, el dueño) y la zona de residuos
	"tienda-vertedero": [["especimenes"], "especimenes"], "recogida-vertedero": [["especimenes"], "especimenes"],
	"mutageno-vertedero": [["especimenes"], "especimenes"], "compactado-vertedero": [["especimenes"], "especimenes"],
	"utiles-vertedero": [["especimenes"], "especimenes"],
	# (31 dic, el dueño) y Recursos Humanos
	"tienda-rrhh": [["especimenes"], "especimenes"], "ventanilla-rrhh": [["especimenes"], "especimenes"],
	"jefatura-rrhh": [["especimenes"], "especimenes"], "expedientes-rrhh": [["especimenes"], "especimenes"],
	"reuniones-rrhh": [["especimenes"], "especimenes"], "descanso-rrhh": [["especimenes"], "especimenes"]}
# Los suelos y paredes destrozados que se mezclan a trozos en las salas destrozadas de una tienda (19 nov, el dueño: «se ven
# demasiado bien», y «se quedarán fijos»): cada trozo de suelo de 128 píxeles y cada tramo de pared del ancho de su dibujo sale
# de uno de ellos, siempre el mismo en el mismo sitio (CARA.elegir), con su peso (cuántas veces sale más que los otros).
# Los de la tienda de ropa, de GPT (tools/ropa_gpt.py): el suelo quemado (d3), el que menos; la pared del boquete (d2), igual
const MEZCLA_TIENDA := {
	"tienda-ropa": {"suelos": [["ropa-d1", 3], ["ropa-d2", 2], ["ropa-d3", 1]], "paredes": [["ropa-d1", 2], ["ropa-d2", 1], ["ropa-d3", 2]]},
	"probadores-ropa": {"suelos": [["ropa-d1", 3], ["ropa-d2", 2], ["ropa-d3", 1]], "paredes": [["ropa-d1", 2], ["ropa-d2", 1], ["ropa-d3", 2]]},
	# y su almacén (el hormigón y las tablas de los trasteros, destrozados): el suelo quemado, el que menos
	"almacen-ropa": {"suelos": [["almacen-ropa-d1", 2], ["almacen-ropa-d2", 2], ["almacen-ropa-d3", 1]],
		"paredes": [["almacen-ropa-d1", 1], ["almacen-ropa-d2", 1], ["almacen-ropa-d3", 1]]},
	"bano-ropa": {"suelos": [["aseo-ropa-d1", 1], ["aseo-ropa-d2", 1], ["aseo-ropa-d3", 1]],
		"paredes": [["aseo-ropa-d1", 1], ["aseo-ropa-d2", 1], ["aseo-ropa-d3", 1]]},
	"almacen-ferreteria": {"suelos": [["almacen-ropa-d1", 2], ["almacen-ropa-d2", 2], ["almacen-ropa-d3", 1]],
		"paredes": [["almacen-ropa-d1", 1], ["almacen-ropa-d2", 1], ["almacen-ropa-d3", 1]]},
	# (la de la ferretería: los de la pintura amarilla, d3, los que menos, que se ven mucho)
	"tienda-ferreteria": {"suelos": [["venta-ferreteria-d1", 2], ["venta-ferreteria-d2", 2], ["venta-ferreteria-d3", 1]],
		"paredes": [["venta-ferreteria-d1", 2], ["venta-ferreteria-d2", 2], ["venta-ferreteria-d3", 1]]},
	"taller-ferreteria": {"suelos": [["taller-ferreteria-d1", 1], ["taller-ferreteria-d2", 1], ["taller-ferreteria-d3", 1]],
		"paredes": [["taller-ferreteria-d1", 1], ["taller-ferreteria-d2", 1], ["taller-ferreteria-d3", 1]]},
	"bano-ferreteria": {"suelos": [["aseo-ropa-d1", 1], ["aseo-ropa-d2", 1], ["aseo-ropa-d3", 1]],
		"paredes": [["aseo-ropa-d1", 1], ["aseo-ropa-d2", 1], ["aseo-ropa-d3", 1]]},
	# (24 nov, el dueño) el aseo y el almacén de la farmacia, iguales que los de la ropa y la ferretería
	"bano-farmacia": {"suelos": [["aseo-ropa-d1", 1], ["aseo-ropa-d2", 1], ["aseo-ropa-d3", 1]],
		"paredes": [["aseo-ropa-d1", 1], ["aseo-ropa-d2", 1], ["aseo-ropa-d3", 1]]},
	"almacen-farmacia": {"suelos": [["almacen-ropa-d1", 2], ["almacen-ropa-d2", 2], ["almacen-ropa-d3", 1]],
		"paredes": [["almacen-ropa-d1", 1], ["almacen-ropa-d2", 1], ["almacen-ropa-d3", 1]]},
	# (29 nov, el dueño) y el aseo de la joyería, igual
	"bano-joyeria": {"suelos": [["aseo-ropa-d1", 1], ["aseo-ropa-d2", 1], ["aseo-ropa-d3", 1]],
		"paredes": [["aseo-ropa-d1", 1], ["aseo-ropa-d2", 1], ["aseo-ropa-d3", 1]]},
	# y su sala de venta y su rebotica (los del boquete, el panel arrancado y los restos de farmacia, d3, los que menos, que se ven mucho)
	"tienda-farmacia": {"suelos": [["venta-farmacia-d1", 2], ["venta-farmacia-d2", 2], ["venta-farmacia-d3", 1]],
		"paredes": [["venta-farmacia-d1", 2], ["venta-farmacia-d2", 2], ["venta-farmacia-d3", 1]]},
	"rebotica-farmacia": {"suelos": [["rebotica-farmacia-d1", 2], ["rebotica-farmacia-d2", 2], ["rebotica-farmacia-d3", 1]],
		"paredes": [["rebotica-farmacia-d1", 2], ["rebotica-farmacia-d2", 2], ["rebotica-farmacia-d3", 1]]},
	# (25 nov, el dueño) el aseo y el almacén del supermercado, iguales que los de la ropa, la ferretería y la farmacia
	"bano-supermercado": {"suelos": [["aseo-ropa-d1", 1], ["aseo-ropa-d2", 1], ["aseo-ropa-d3", 1]],
		"paredes": [["aseo-ropa-d1", 1], ["aseo-ropa-d2", 1], ["aseo-ropa-d3", 1]]},
	"almacen-supermercado": {"suelos": [["almacen-ropa-d1", 2], ["almacen-ropa-d2", 2], ["almacen-ropa-d3", 1]],
		"paredes": [["almacen-ropa-d1", 1], ["almacen-ropa-d2", 1], ["almacen-ropa-d3", 1]]},
	# (26 nov, el dueño) y los de la electrónica, iguales
	"bano-electronica": {"suelos": [["aseo-ropa-d1", 1], ["aseo-ropa-d2", 1], ["aseo-ropa-d3", 1]],
		"paredes": [["aseo-ropa-d1", 1], ["aseo-ropa-d2", 1], ["aseo-ropa-d3", 1]]},
	"almacen-electronica": {"suelos": [["almacen-ropa-d1", 2], ["almacen-ropa-d2", 2], ["almacen-ropa-d3", 1]],
		"paredes": [["almacen-ropa-d1", 1], ["almacen-ropa-d2", 1], ["almacen-ropa-d3", 1]]},
	# y su sala de juegos (las baldosas rotas con la bebida y el cable, y la quemada con los cristales, los que menos, que se ven mucho)
	"taquillas-electronica": {"suelos": [["juegos-electronica-d1", 3], ["juegos-electronica-d2", 1], ["juegos-electronica-d3", 1]],
		"paredes": [["juegos-electronica-d1", 2], ["juegos-electronica-d2", 1], ["juegos-electronica-d3", 1]]},
	"tienda-electronica": {"suelos": [["juegos-electronica-d1", 3], ["juegos-electronica-d2", 1], ["juegos-electronica-d3", 1]],
		"paredes": [["juegos-electronica-d1", 2], ["juegos-electronica-d2", 1], ["juegos-electronica-d3", 1]]},
	# y su sala de venta (las baldosas rotas con el rastro de sangre y la leche y la fruta, d2 y d3, y la madera arrancada y la quemada, los que
	# menos, que se ven mucho)
	"tienda-supermercado": {"suelos": [["venta-supermercado-d1", 3], ["venta-supermercado-d2", 1], ["venta-supermercado-d3", 1]],
		"paredes": [["venta-supermercado-d1", 2], ["venta-supermercado-d2", 1], ["venta-supermercado-d3", 1]]},
	# y su cámara (el charco de hielo, los restos, el panel reventado y la costra de hielo, los que menos)
	"camara-supermercado": {"suelos": [["camara-supermercado-d1", 3], ["camara-supermercado-d2", 1], ["camara-supermercado-d3", 1]],
		"paredes": [["camara-supermercado-d1", 2], ["camara-supermercado-d2", 1], ["camara-supermercado-d3", 1]]},
	# (28 nov, el dueño) el aseo del restaurante, igual que los demás, y su cámara, igual que la del súper
	"bano-restaurante": {"suelos": [["aseo-ropa-d1", 1], ["aseo-ropa-d2", 1], ["aseo-ropa-d3", 1]],
		"paredes": [["aseo-ropa-d1", 1], ["aseo-ropa-d2", 1], ["aseo-ropa-d3", 1]]},
	"camara-restaurante": {"suelos": [["camara-supermercado-d1", 3], ["camara-supermercado-d2", 1], ["camara-supermercado-d3", 1]],
		"paredes": [["camara-supermercado-d1", 2], ["camara-supermercado-d2", 1], ["camara-supermercado-d3", 1]]},
	# y su comedor (la comida y el ketchup, y las tablas rotas y la quemadura, d2 y d3, los que menos, que se ven mucho: la quemadura y
	# el boquete, tan grandes y oscuros, con 3 a 1 salían en casi la mitad de los trozos)
	# (29 nov, el dueño) la sala de venta de la joyería (los cristales y la sangre, d2, y el boquete y la quemadura, d3, los que menos)
	"tienda-joyeria": {"suelos": [["venta-joyeria-d1", 4], ["venta-joyeria-d2", 1], ["venta-joyeria-d3", 1]],
		"paredes": [["venta-joyeria-d1", 3], ["venta-joyeria-d2", 1], ["venta-joyeria-d3", 1]]},
	# (30 nov, el dueño) y su cámara acorazada (la sangre y los sobres, d2, y la explosión, d3, los que menos)
	"acorazada-joyeria": {"suelos": [["acorazada-joyeria-d1", 4], ["acorazada-joyeria-d2", 1], ["acorazada-joyeria-d3", 1]],
		"paredes": [["acorazada-joyeria-d1", 3], ["acorazada-joyeria-d2", 1], ["acorazada-joyeria-d3", 1]]},
	"tienda-restaurante": {"suelos": [["comedor-restaurante-d1", 4], ["comedor-restaurante-d2", 1], ["comedor-restaurante-d3", 1]],
		"paredes": [["comedor-restaurante-d1", 3], ["comedor-restaurante-d2", 1], ["comedor-restaurante-d3", 1]]},
	"pasaje-restaurante": {"suelos": [["comedor-restaurante-d1", 4], ["comedor-restaurante-d2", 1], ["comedor-restaurante-d3", 1]],
		"paredes": [["comedor-restaurante-d1", 3], ["comedor-restaurante-d2", 1], ["comedor-restaurante-d3", 1]]},
	# y su cocina (el aceite y la quemadura del suelo, y los azulejos caídos y el hollín de la pared, los que menos)
	"cocina-restaurante": {"suelos": [["cocina-restaurante-d1", 4], ["cocina-restaurante-d2", 1], ["cocina-restaurante-d3", 1]],
		"paredes": [["cocina-restaurante-d1", 3], ["cocina-restaurante-d2", 1], ["cocina-restaurante-d3", 1]]}}
const TROZO_LUZ := 12      # el lado de los trozos en que se parte el suelo de la Sala de especímenes, en casillas (partir)
const TROZO_SUELO := 128   # el lado de los trozos de suelo mezclados (el de sus dibujos), en píxeles
# El pasillo de cada edificio (planta.gd lo apunta en "estilo"): su suelo y pared, su tapa y si lleva alfombra (el de
# los Apartamentos ya no: desde el 8 nov es un portal de baldosa, tools/portal_gpt.py)
const PASILLOS := {"pasillo": {"tapa": "pasillo"}, "galeria": {"tapa": "centro"},
	# los de Torre Velaria: el distribuidor de oficina (moqueta gris y cristal esmerilado) y el vestíbulo (mármol y piedra)
	"torre": {"tapa": "torre"}, "vestibulo": {"tapa": "torre"}}
const NEON := preload("res://scripts/mapa/neon.gd")
const FELPUDO := preload("res://assets/sprites/felpudo.png")   # el de las puertas del pasillo de los Apartamentos (dibujar_fondo)
const FELPUDO_PORTAL := preload("res://assets/sprites/felpudo-portal.png")   # el de la puerta de la calle, en la planta baja
const SUCIEDAD_SUELO := preload("res://assets/sprites/suciedad-suelo.png")   # la capa de suciedad de las salas destrozadas de la tienda de ropa (dibujar_fondo)
const ALFOMBRA_PROBADOR := preload("res://assets/sprites/alfombra-probador.png")   # la de los probadores de la tienda de ropa (dibujar_fondo)
const ALFOMBRA_CAZADOR := preload("res://assets/sprites/mueble-cazaalfombra.png")   # la piel de oso del salón del cazador (dibujar_fondo)
const ALFOMBRA_CAZADOR_DORMITORIO := preload("res://assets/sprites/mueble-cazaalfombra_dormitorio.png")   # y la de lana de su dormitorio
const ALFOMBRILLA_CAZADOR := preload("res://assets/sprites/mueble-cazaalfombrilla.png")   # y la de su baño, delante de la bañera
const ALFOMBRA_CAZADOR_PASILLO := preload("res://assets/sprites/mueble-cazaalfombra_pasillo.png")   # y la larga de su pasillo
const CHIMENEA := preload("res://scripts/mapa/chimenea.gd")
const ALFOMBRA_JOYERIA := preload("res://assets/sprites/mueble-joyaalfombra.png")   # la persa de la sala de venta de la joyería (dibujar_fondo): 176 × 104 unidades
const REJILLA_CHICA := preload("res://assets/sprites/suelo-rejilla-chica.png")   # la del incinerador de la morgue (dibujar_fondo; tools/suelo_rejilla.py)
const FELPUDO_CENTRO := preload("res://assets/sprites/felpudo-centro.png")   # el de la entrada del centro comercial (galería)
const LABORATORIO := preload("res://scripts/peligros/laboratorio.gd")   # la planta 10 de la torre (el Sujeto 1)
# Los peligros de las tiendas del centro comercial, y la porquería del Glotón (peligros.gd): cada uno con su nodo
const PELIGROS := {"frio": preload("res://scripts/peligros/frio.gd"), "fuego": preload("res://scripts/peligros/fuego.gd"),
	"agua": preload("res://scripts/peligros/agua.gd"),
	"porqueria": preload("res://scripts/peligros/porqueria.gd"),   # (y la de la habitación del Glotón, en los Apartamentos)
	"tropiezos": preload("res://scripts/peligros/tropiezos.gd"),   # (las mancuernas del gimnasio y los cubos de la portera)
	"cerco": preload("res://scripts/peligros/cerco.gd"),   # (el borde en llamas de la habitación del jefe de bomberos)
	"bidones": preload("res://scripts/peligros/bidones.gd"),   # (los bidones de fuego del Glotón y de ácido del bombero, M16)
	"luz_jefe": preload("res://scripts/peligros/luz_jefe.gd"),   # (no es un peligro: la luz fija de las habitaciones de los jefes de los Apartamentos)
	"especimenes": preload("res://scripts/peligros/especimenes.gd"),   # (la escena del científico y los tanques de mutágeno)
	"terrario": preload("res://scripts/peligros/terrario_reina.gd"),   # (la reina de las ratas topo del animalario)
	"personal": preload("res://scripts/peligros/personal_laboratorio.gd"),   # (los trabajadores del laboratorio de la torre)
	"planta_madre": preload("res://scripts/peligros/planta_madre.gd"),
	"morgue": preload("res://scripts/peligros/morgue.gd"),   # (los nomuertos de la morgue de la torre)
	"fogones_suelo": preload("res://scripts/peligros/fogones_suelo.gd")}   # (la planta madre del invernadero de la torre)
# Lo que cuelga de la pared de arriba del cuarto de la limpieza de la portera (tools/guias_limpieza.py): fregonas
# (las que más) y cubos, uno detrás de otro con este hueco entre ellos (en píxeles del dibujo, [mínimo, máximo])
const COLGADOS := [preload("res://assets/sprites/colgado-fregona.png"), preload("res://assets/sprites/colgado-fregona.png"),
	preload("res://assets/sprites/colgado-cubo.png")]
const COLGADOS_HUECO := [6.0, 30.0]
# Los restos sueltos del centro comercial (sprites resto-<nombre>, tools/centro_sprites.py): el juego los reparte al
# azar por el suelo y las paredes de cada tienda (en la galería ya no, desde el 17 nov), para que haya sangre y destrozo por todas partes
# sin que se note que la textura se repite. Los repetidos en la lista salen más a menudo.
const RESTOS_SUELO := ["sangre", "sangre", "cristales", "cristales", "latas", "ropa", "cascotes", "papeles", "papeles"]
const RESTOS_AZOTEA := ["sangre", "latas", "cascotes", "cascotes", "papeles"]   # en la azotea, menos y sin ropa
const RESTOS_AZOTEA_MAX := 12
const RESTOS_PARED := ["salpicon", "salpicon", "huellas", "pintada", "agujero"]
const RESTOS_POR_CASILLA := 1.0 / 30.0    # en el suelo, uno de cada tantas casillas libres (entre 4 y 24)
const RESTOS_PARED_CADA := 192.0          # en las paredes, como mucho uno por cada tramo de este largo...
const RESTOS_PARED_SUERTE := 0.45         # ...y no siempre
const OSCURO := Color(0.07, 0.063, 0.11)   # el color de la niebla
const NIEBLA := preload("res://escenas/luces/niebla.gdshader")
const NIEBLA_FONDO := 0.74                 # lo que tapa la niebla a tope (1 = no se ve nada debajo)
const ACLARA := 3.5                       # lo rápido que se aclara una habitación al descubrirla (por segundo)
# los zombis de la exposición, en el orden de las teclas de prueba
# Las otras ropas de los que tienen más de una (la primera es la del bestiario), para la exposición
const EXPO_ROPAS := {"vigilante": ["res://assets/sprites/zombi-vigilante-mujer.tres"]}
const RUMBOS := ["s", "so", "o", "no", "n", "ne", "e", "se"]

var sitio: Dictionary
var cols := 0
var filas := 0
var dueno := PackedInt32Array()   # de quién es cada casilla: su habitación (0, 1...), -1 muro, -2 hueco de puerta
var estilos := {}                 # habitación -> {suelo, pared, techo} (texturas)
var tapa: Texture2D
var alfombra: Texture2D
var marco: Texture2D              # el borde de baldosa clara de la galería del centro comercial (dibujar_fondo)
const MOSAICO_GALERIA := 80       # cada cuántos píxeles se repite el mosaico de la galería (10 baldosas de 8)
var cosas: Node2D                # personajes, muebles y caras de muro, ordenados por su "y"
var puertas: Array = []           # una por salida, en el mismo orden
var hojas: Array = []             # las puertas de dentro (puerta_bano.gd), una por hueco entre habitaciones
var muebles: Array = []
var ordenador: Node2D = null     # la mesa del ordenador (solo en la sala de mantenimiento)
var baul: Node2D = null          # y el baúl y el banco de trabajo
var banco: Node2D = null
var taquilla: Node2D = null      # y la taquilla de las skins de Johnny (skins.gd)
var marcas_sala: Array = []      # los «!» de la sala de mantenimiento: taquilla, ordenador, banco, baúl y trasteros (partida.falta_sala)
var tele_salon: Node2D = null     # la tele de este sitio que enseña las noticias, si es la de su planta (tele_salon.gd)
var armaritos: Array = []        # los armaritos con botiquín de los baños (armarito.gd)
# La niebla (solo en los apartamentos): por habitación, cuánta oscuridad le queda (1 negro, 0 nada). Las
# habitaciones ya descubiertas se apuntan en el sitio ("vistas"), así siguen claras al volver.
var niebla := {}
var vistas := {}
var caras := {}                   # habitación -> sus caras de muro (llevan su propia niebla)
var velo: Node2D                  # donde se pinta la niebla, por encima de todo
var sala_casilla := PackedInt32Array()   # la habitación de cada casilla (-1 muro), para la niebla
var con_niebla := PackedByteArray()      # 1 en las casillas a las que se les pinta niebla encima
var mascara: Image                # la textura de la niebla, una casilla por píxel (ver pintar_mascara)
var textura_niebla: ImageTexture
var expo_sprites: Array = []      # los zombis de la exposición, que van girando
var expo_t := 0.0
var centro := false               # si es del centro comercial (una tienda, la galería o la azotea): lleva restos sueltos
var galeria := false              # si es la galería del centro comercial: limpia, sin restos en el suelo ni en las paredes (17 nov)
var limpio := false               # sin restos en el suelo ni en las paredes: la galería y las tiendas que se rehacen (Tienda.TIPOS "limpia")
var cajas := false                # cada habitación, una caja cerrada por sus tabiques, con oscuro alrededor (viviendas.gd)
var sube := 3                     # lo que suben las paredes, en casillas: 3 o, en las tiendas de pared alta, 4 (Tienda.TIPOS "sube")
var al_aire := false              # la azotea: toda ella, la imagen de GPT (AZOTEA), con la barandilla; ni caras ni tapas
var alzados := {}                 # con cajas, las casillas de la pantalla con tabique que sube (poner_tabiques): Vector2i -> true
var restos: Array = []            # los del suelo: {dibujo (textura), pos, giro, espejo}
var salpicones: Array = []        # L36: las gotas de alrededor de las manchas del pasillo de los pisos: [Rect2, Color], en unidades
var dado_restos := RandomNumberGenerator.new()   # con la semilla del sitio: al volver, todo sigue en su sitio
var peligros: Array = []          # los nodos de los peligros del sitio (frío, fuego, agua con corriente)
var laboratorio: Node2D = null   # el de la planta 10 de la torre (laboratorio.gd)
# Lo que la partida apunta al salir de un mapa guardado (partida.gd, dejar_mapa)
var quedan := 0                   # los zombis vivos que se quedan dentro (para el minimapa)
var jefe: Node2D = null           # el jefe, si se ha salido con él dentro
var jefe_salio := false           # y si ya había aparecido


func montar(datos: Dictionary, llave := Vector2.INF) -> void:
	sitio = datos
	add_to_group("mapa")
	cajas = sitio.get("cajas", false)
	sube = int(sitio.get("sube", TABIQUE.SUBE))
	al_aire = sitio.get("estilo", "") in ["azotea", "garaje"]   # (el garaje, igual: toda su imagen de GPT)
	cols = int(sitio.ancho / CASILLA)
	filas = int(sitio.alto / CASILLA)
	if sitio.has("dueno"):
		# un rectángulo con muros de 2 casillas alrededor; todo el suelo es la "habitación" 0
		dueno = sitio.dueno
		if sitio.tipo == "pasillo":
			var estilo: String = sitio.get("estilo", "pasillo")
			# (el de la torre, terrazo y paneles blancos de GPT, tools/pasillo_torre_gpt.py)
			estilos[0] = textura("pasillo-torre" if estilo == "torre" else estilo, "")
			tapa = load("res://assets/sprites/tapa-%s.png" % PASILLOS[estilo].tapa)
			if sitio.get("alfombra", false):   # M95: la del pasillo de la planta baja de los Apartamentos (planta.gd)
				alfombra = load("res://assets/sprites/alfombra-baja.png")
			if estilo == "galeria":   # el mosaico de la galería, con su marco de baldosa clara (tools/galeria_gpt.py)
				marco = load("res://assets/sprites/suelo-galeria-marco.png")
		elif al_aire:
			pass   # la azotea: su suelo, sus muros y su barandilla son la imagen de GPT (dibujar_fondo)
		elif sitio.get("estilo", "") == "laboratorio":
			# el laboratorio de la planta 10 de Torre Velaria: baldosas blancas y paneles de laboratorio
			estilos[0] = {"suelo": load("res://assets/sprites/suelo-laboratorio.png"),
				"pared": load("res://assets/sprites/pared-laboratorio.png"), "techo": load("res://assets/sprites/techo-laboratorio.png")}
			tapa = load("res://assets/sprites/tapa-torre.png")
		else:   # la exposición del modo pruebas: como el taller de la sala de mantenimiento
			estilos[0] = textura("mantenimiento", "")
			tapa = load("res://assets/sprites/tapa-generica.png")
	else:
		dueno = sitio.apt.dueno
		var tienda: bool = sitio.get("tienda", "") != ""
		# la de todo el piso, como en el JS; en el centro comercial, la suya; en las viviendas, la del pasillo; en la
		# sala de mantenimiento, la de siempre
		var de_torre: bool = tienda and Tienda.TIPOS.get(sitio.tienda, {}).get("edificio", "centro") == "torre"
		tapa = load("res://assets/sprites/tapa-torre.png" if de_torre else "res://assets/sprites/tapa-centro.png" if tienda else "res://assets/sprites/tapa-pasillo.png"
			if sitio.tipo == "viviendas" else "res://assets/sprites/tapa-generica.png" if sitio.tipo == "mantenimiento"
			else "res://assets/sprites/tapa-salon.png")
		var comun: Dictionary = {}   # el estilo de siempre del salón: el pasillo del piso toma este, aunque el salón lleve otro suelo
		for s in sitio.apt.salas:
			if sitio.tipo == "mantenimiento":
				var de: Array = ESTILO_MANTENIMIENTO[s.uso]
				estilos[s.id] = {"suelo": load("res://assets/sprites/suelo-%s.png" % de[0]),
					"pared": load("res://assets/sprites/pared-%s.png" % de[1]), "techo": load("res://assets/sprites/techo-%s.png" % de[2])}
				continue
			var h: int = s.c0 * 7 + s.f0 * 13 + s.casillas
			if s.uso == "pasillo" and s.get("tipo", "") in ["piso", "cazador"]:
				# el de dentro de un piso con pasillo (apartamento.gd), como su salón, que va primero: como en una casa
				# (de GPT: tools/dormitorios.py; el del cazador, encalado y de roble claro: tools/piso_cazador_gpt.py)
				var de_pasillo := "-cazador" if s.tipo == "cazador" else "-gpt"
				estilos[s.id] = textura("pasillopiso", de_pasillo, de_pasillo)
				continue
			if s.uso == "pasillo":
				# el pasillo de las viviendas, el de una zona de trasteros: el suelo de hormigón de los trasteros (con su
				# línea amarilla: dibujar_fondo) y su chapa, con la franja de chapa lagrimada abajo (tools/trastero.py)
				estilos[s.id] = {"suelo": load("res://assets/sprites/suelo-trastero.png"),
					"pared": load("res://assets/sprites/pared-trastero-pasillo.png"),
					"techo": load("res://assets/sprites/techo-trastero.png")}
				continue
			if s.uso == "habitacion":
				# las habitaciones de las viviendas son los trasteros del edificio: todas iguales, de chapa crema con el suelo
				# de hormigón gris azulado (suelo-, pared- y techo-trastero: tools/trastero.py)
				estilos[s.id] = textura("trastero", "")
				continue
			var propio: String = s.uso + "-" + sitio.get("tienda", "")   # el estilo de ese tipo de tienda, si lo tiene
			if s.uso == "jefe" and ESTILO_TIENDA.has("jefe-" + str(sitio.apt.get("tipo", ""))):
				propio = "jefe-" + str(sitio.apt.tipo)   # (o el de la sala de ese minijefe: la cocina del cocinero)
			if tienda and (ESTILO_TIENDA.has(propio) or ESTILO_TIENDA.has(s.uso)):
				var clave: String = propio if ESTILO_TIENDA.has(propio) else s.uso
				var suelos: Array = ESTILO_TIENDA[clave][0]
				var pared: String = ESTILO_TIENDA[clave][1]
				estilos[s.id] = {"suelo": load("res://assets/sprites/suelo-%s.png" % suelos[h % suelos.size()]),
					"pared": load("res://assets/sprites/pared-%s.png" % pared),
					"techo": load("res://assets/sprites/techo-%s.png" % (ESTILO_TIENDA[clave][2] if ESTILO_TIENDA[clave].size() > 2 else pared))}
				if MEZCLA_TIENDA.has(clave) and s.uso in Tienda.TIPOS.get(sitio.tienda, {}).get("destrozada", []):
					var mezcla: Dictionary = MEZCLA_TIENDA[clave]
					estilos[s.id].suelos = mezcla.suelos.map(func(m): return [load("res://assets/sprites/suelo-%s.png" % m[0]), m[1]])
					estilos[s.id].paredes = mezcla.paredes.map(func(m): return [load("res://assets/sprites/pared-%s.png" % m[0]), m[1]])
				continue
			var estilo: String = ESTILO_DE[s.uso]
			if estilo == "bano":
				# los baños de los pisos, siempre de azulejo verde con baldosa hidráulica ("-pisos", de GPT: tools/dormitorios.py), menos
				# el del cazador, de piedra; los aseos de las tiendas, unos según dónde caen
				var de_piso := "-cazador" if s.get("tipo", "") == "cazador" else "-pisos"
				estilos[s.id] = textura("bano", de_piso, de_piso) if not tienda else \
					textura("bano", "-a" if h % 2 else "-b", "-a" if (h >> 1) % 2 else "-b")
			else:
				# el suelo y la pared, los de su tipo si los tiene fijos (ESTILO_FIJO) y si no, unos según dónde cae la habitación
				var fijo: Array = ESTILO_FIJO.get(s.uso + ("-" + s.tipo if s.has("tipo") else ""), [])
				var suelo_h: String = ["-a", "-b", "-c"][h % 3]
				var pared_h: String = ["-a", "-b", "-c"][(h / 3) % 3]
				if s.uso == "salon":
					comun = textura(estilo, suelo_h, pared_h)
				estilos[s.id] = textura(estilo, fijo[0] if not fijo.is_empty() and fijo[0] != "" else suelo_h,
					fijo[1] if not fijo.is_empty() and fijo[1] != "" else pared_h)

	centro = sitio.get("tienda", "") != "" or sitio.get("estilo", "") in ["galeria", "azotea", "torre", "vestibulo", "laboratorio"]
	galeria = sitio.get("estilo", "") == "galeria"
	# (y el pasillo de la torre, mientras se rehace: 6 dic, el dueño)
	limpio = galeria or sitio.get("estilo", "") == "torre" or Tienda.TIPOS.get(sitio.get("tienda", ""), {}).get("limpia", false)
	if centro:
		dado_restos.seed = int(sitio.get("surtido", 0)) + 7
		if not limpio:
			# los restos de siempre en las salas que no están rehechas y, en las rehechas (destrozadas), solo la sangre de los
			# apartamentos (la tienda de ropa, entera; la ferretería, su aseo)
			preparar_restos()
			manchas_de_las_salas()
	elif sitio.has("apt"):
		manchas_del_pasillo()

	var fondo := Node2D.new()
	fondo.name = "Fondo"
	fondo.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	fondo.light_mask = Luz.CAPA_SUELO   # el suelo es lo único que recibe sombras (ver luz.gd)
	fondo.z_index = -10   # por debajo de todo: los charcos, las manchas y los cuerpos (z -1 y -2) quedan encima
	fondo.draw.connect(dibujar_fondo.bind(fondo))
	add_child(fondo)
	partir(fondo, dibujar_fondo)
	var tapas := Node2D.new()
	tapas.name = "Tapas"
	tapas.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	tapas.light_mask = Luz.CAPA_COSAS
	tapas.z_index = -10
	tapas.draw.connect(dibujar_tapas.bind(tapas))
	add_child(tapas)
	partir(tapas, dibujar_tapas)
	var navegacion := NavigationRegion2D.new()
	navegacion.name = "Navegacion"
	add_child(navegacion)
	cosas = Node2D.new()
	cosas.name = "Cosas"
	cosas.y_sort_enabled = true
	add_child(cosas)

	poner_muros()
	poner_caras()
	poner_puertas()
	poner_muebles()
	poner_apliques()
	poner_escaparates()
	if galeria:
		poner_neones_galeria()
	if sitio.get("estilo", "") == "torre" or sitio.get("tienda", "") in ["especimenes", "laboratorio", "animalario", "invernadero", "morgue", "dormitorios", "quirofano", "servidores", "vertedero", "rrhh"]:
		poner_neon_torre()   # (y en la pared de arriba de la Sala de especímenes, 6 dic, el dueño: sin alarmas; y del laboratorio)
		poner_neon_tabiques()   # (y en la de las estancias del laboratorio que tienen un tabique arriba)
	poner_colgados()
	poner_peligros()
	if sitio.has("laboratorio"):
		# el laboratorio de la planta 10 (la cabina de la presidenta, las cápsulas, los láseres y el gas)
		laboratorio = LABORATORIO.new()
		laboratorio.montar(sitio.laboratorio, self)
		add_child(laboratorio)
	for a in sitio.get("armaritos", []):
		var armarito := ARMARITO.new()
		armarito.montar(a)
		armarito.mapa = self
		armarito.habitacion = zona_en(Vector2(a.x, a.y + 24.0))   # la habitación que tiene delante
		cosas.add_child(armarito)
		armaritos.append(armarito)
	if llave != Vector2.INF:
		poner_llave(llave)
	if sitio.tipo == "expo":
		poner_exposicion()
	hornear(navegacion)
	if sitio.tipo == "armas":
		add_child(SalaArmas.new())   # la sala de pruebas: la diana, las líneas de ayuda, su panel de daño y el baúl de pruebas (sala_armas.gd)
	if sitio.has("apt"):
		preparar_niebla()
	Recorte.preparar(self)   # (los efectos no se pintan encima de los muros: recorte.gd)
	if not has_meta("recorte"):
		set_meta("recorte", true)
		tree_exiting.connect(Recorte.quitar.bind(self))
		tree_entered.connect(Recorte.preparar.bind(self))   # (si se saca del árbol y vuelve)
	Luz.repartir_sombras(self)
	al_entrar()
	set_process(sitio.has("apt") or sitio.tipo == "expo")


# Johnny y los suyos vienen de otro sitio: vuelven a la capa 1 (en un apartamento, separar_salas les pone
# la de su habitación)
func al_entrar() -> void:
	# los «!» de encima de los muebles, mirados ya: mientras este mapa estaba guardado fuera de la escena no se enteraron de que
	# se había visto un tutorial (el de los trasteros) y, al volver, se verían hasta su próximo repaso (hasta 1 s)
	get_tree().call_group("exclamaciones", "refrescar")
	Luz.capa_johnny = Luz.CAPA_COSAS
	for quien in get_tree().get_nodes_in_group("jugador") + get_tree().get_nodes_in_group("presa"):
		quien.remove_meta("sala")
		Luz.poner_capa(quien, Luz.CAPA_COSAS)


func textura(estilo: String, suelo: String, pared := "") -> Dictionary:
	return {"suelo": load("res://assets/sprites/suelo-%s%s.png" % [estilo, suelo]),
		"pared": load("res://assets/sprites/pared-%s%s.png" % [estilo, pared]),
		"techo": load("res://assets/sprites/techo-%s%s.png" % [estilo, pared])}


func es_muro(c: int, f: int) -> bool:
	return c < 0 or f < 0 or c >= cols or f >= filas or dueno[f * cols + c] == -1


# La habitación de una casilla de suelo; los huecos de puerta toman la de al lado
func sala_de(c: int, f: int) -> int:
	var v := dueno[f * cols + c]
	if v != -2:
		return v
	for d in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(1, 0)]:
		if not es_muro(c + d.x, f + d.y) and dueno[(f + d.y) * cols + c + d.x] >= 0:
			return dueno[(f + d.y) * cols + c + d.x]
	return 0


# ¿Pisa esta caja alguna casilla de muro? (lo justo de más en los bordes: una caja arrimada a un muro no lo pisa)
func pisa_muro(caja: Rect2) -> bool:
	for f in range(floori(caja.position.y / CASILLA + 0.001), ceili(caja.end.y / CASILLA - 0.001)):
		for c in range(floori(caja.position.x / CASILLA + 0.001), ceili(caja.end.x / CASILLA - 0.001)):
			if es_muro(c, f):
				return true
	return false


# Lo menos que hay que mover una caja para que no pise ningún muro, sin pasar a través de ninguno (lo mira desde "desde",
# un punto en el suelo). Devuelve Vector2.ZERO si ya está bien o si no cabe cerca. Solo hace falta probar a dejarla con un
# borde justo en el filo de una casilla: moverla menos no la sacaría del muro
func fuera_de_muros(caja: Rect2, desde: Vector2) -> Vector2:
	if not pisa_muro(caja):
		return Vector2.ZERO
	var alcance := maxf(caja.size.x, caja.size.y)
	var mejor := Vector2.ZERO
	for dy in arrimes(caja.position.y, caja.end.y, alcance):
		for dx in arrimes(caja.position.x, caja.end.x, alcance):
			var d := Vector2(dx, dy)
			if d == Vector2.ZERO or (mejor != Vector2.ZERO and d.length_squared() >= mejor.length_squared()):
				continue
			if not pisa_muro(Rect2(caja.position + d, caja.size)) and muro_entre(desde, desde + d).is_empty():
				mejor = d
	return mejor


# Lo que hay que mover un tramo (de "desde" a "hasta") para que un extremo quede en el filo de una casilla, de menos a más
func arrimes(desde: float, hasta: float, alcance: float) -> Array:
	var lista := [0.0]
	for k in range(floori((desde - alcance) / CASILLA), ceili((hasta + alcance) / CASILLA) + 1):
		for d in [k * CASILLA - desde, k * CASILLA - hasta]:
			if absf(d) <= alcance:
				lista.append(d)
	lista.sort_custom(func(a, b): return absf(a) < absf(b))
	return lista


# En qué habitación está un punto (-1 si es muro o está fuera)
func zona_en(pos: Vector2) -> int:
	var c := int(pos.x / CASILLA)
	var f := int(pos.y / CASILLA)
	if es_muro(c, f):
		return -1
	return sala_de(c, f)


# Cómo suena un disparo en un punto (la pistola tiene una versión de cada, en sonido.gd): "seca" al aire libre o
# donde hay sofás, camas o ropa que se comen el eco; "eco" en pasillos y salas grandes; "duro" en los cuartos
# pequeños de azulejo o metal (baño, cocina, cámara, almacén, la sala de mantenimiento...)
func acustica_en(pos: Vector2) -> String:
	if sitio.get("estilo", "") == "azotea":
		return "seca"
	var zona := zona_en(pos)
	if not sitio.has("apt") or zona < 0:
		return "eco"   # el pasillo de la planta, la exposición, la sala de pruebas
	match String(sitio.apt.salas[zona].uso):
		"salon", "dormitorio", "probadores", "habitacion":
			return "seca"
		"tienda":
			return "seca" if sitio.get("tienda", "") == "ropa" else "eco"
		"jefe", "pasillo":
			return "eco"
	return "duro"


# El nombre de la habitación "zona", ya traducido (para enseñarlo: Planta.nombre_de_sitio)
func nombre_zona(zona: int) -> String:
	if not sitio.has("apt") or zona < 0:
		return ""
	return Planta.nombre_de_sitio(sitio.apt.salas[zona])


# Las tapas de los muros, aparte del suelo: se quedan en la capa 1, que en un apartamento alumbran las lámparas
# pero no la linterna de Johnny (ver separar_salas). Si no, el haz se subiría encima de los muros y parecería
# que los atraviesa
func dibujar_tapas(lienzo: Node2D) -> void:
	lienzo.draw_set_transform(Vector2.ZERO, 0.0, Vector2(2, 2))
	if al_aire:
		# la azotea: los muros ya se ven en la imagen (la barandilla y la caseta); solo la franja de encima, oscura
		lienzo.draw_rect(Rect2(-16, -48, cols * 16 + 32, 48), FUERA)
		return
	if cajas:
		# la franja de encima del mapa y el muro que sobra, oscuros, como fuera del mapa; los tabiques, planos, vistos desde arriba, con
		# su filo de luz y su contorno donde se acaban (donde no sigue tabique, ni plano ni de los que suben)
		lienzo.draw_rect(Rect2(-16, -48, cols * 16 + 32, 48), FUERA)
		for f in filas:
			for c in cols:
				if not es_muro(c, f):
					continue
				var x := c * 16
				var y := f * 16
				if not es_tabique(c, f):
					lienzo.draw_rect(Rect2(x, y, 16, 16), FUERA)
					continue
				lienzo.draw_rect(Rect2(x, y, 16, 16), TABIQUE.COLOR)   # (en la azotea, el murete: del mismo gris)
				if not borde_en(c, f - 1):
					lienzo.draw_rect(Rect2(x, y + 1, 16, 1), TABIQUE.FILO)
					lienzo.draw_rect(Rect2(x, y - 1, 16, 2), CONTORNO)
				if not borde_en(c, f + 1):
					lienzo.draw_rect(Rect2(x, y + 14, 16, 1), TABIQUE.FILO)
					lienzo.draw_rect(Rect2(x, y + 15, 16, 2), CONTORNO)
				if not borde_en(c - 1, f):
					lienzo.draw_rect(Rect2(x + 1, y, 1, 16), TABIQUE.FILO)
					lienzo.draw_rect(Rect2(x - 1, y, 2, 16), CONTORNO)
				if not borde_en(c + 1, f):
					lienzo.draw_rect(Rect2(x + 14, y, 1, 16), TABIQUE.FILO)
					lienzo.draw_rect(Rect2(x + 15, y, 2, 16), CONTORNO)
		return
	# la franja de tapa de encima del mapa (la cámara deja ver un poco más arriba, por la cara del muro de arriba)
	lienzo.draw_texture_rect_region(tapa, Rect2(-16, -48, cols * 16 + 32, 48), Rect2(-16, -48, cols * 16 + 32, 48), VELO)
	for f in filas:
		var c := 0
		while c < cols:
			if not es_muro(c, f):
				c += 1
				continue
			var fin := c + 1
			while fin < cols and es_muro(fin, f):
				fin += 1
			var trozo := Rect2(c * 16, f * 16, (fin - c) * 16, 16)
			lienzo.draw_texture_rect_region(tapa, trozo, trozo, VELO)
			c = fin
	# el filo de luz por fuera del mapa, arriba y a la izquierda (como en el JS)
	lienzo.draw_rect(Rect2(2, 2, cols * 16 - 4, 2), FILO)
	lienzo.draw_rect(Rect2(2, 2, 2, filas * 16 - 4), FILO)
	# y donde el muro toca el suelo: el filo de luz en la tapa y el contorno oscuro justo en la raya (mitad en el
	# muro, mitad en el suelo), así cada muro se ve como un bloque con borde y no se funde con el suelo
	for f in filas:
		for c in cols:
			if not es_muro(c, f):
				continue
			var x := c * 16
			var y := f * 16
			if not es_muro(c, f - 1):   # suelo arriba
				lienzo.draw_rect(Rect2(x, y + 1, 16, 1), FILO)
				lienzo.draw_rect(Rect2(x, y - 1, 16, 2), CONTORNO)
			if not es_muro(c, f + 1):   # suelo abajo
				lienzo.draw_rect(Rect2(x, y + 14, 16, 1), FILO)
				lienzo.draw_rect(Rect2(x, y + 15, 16, 2), CONTORNO)
			if not es_muro(c - 1, f):   # suelo a la izquierda
				lienzo.draw_rect(Rect2(x + 1, y, 1, 16), FILO)
				lienzo.draw_rect(Rect2(x - 1, y, 2, 16), CONTORNO)
			if not es_muro(c + 1, f):   # suelo a la derecha
				lienzo.draw_rect(Rect2(x + 14, y, 1, 16), FILO)
				lienzo.draw_rect(Rect2(x + 15, y, 2, 16), CONTORNO)


# Godot alumbra cada dibujo con 16 luces como mucho, y el suelo entero es uno solo. En el laboratorio de la torre no caben los neones de las
# siete estancias y sus alarmas (19 dic: unas salas se quedaban sin su luz), así que el suelo y los muros van en un trozo por estancia, cada
# uno con las suyas: todos pintan lo mismo, pero recortado a su estancia y sus muros (los cortes, pegados a un muro para que no se noten)
func partir(nodo: Node2D, dibujar: Callable) -> void:
	var trozos: Array[Rect2] = []   # (en casillas)
	match sitio.get("tienda", ""):
		"laboratorio", "animalario", "invernadero", "morgue", "dormitorios", "quirofano", "servidores", "vertedero", "rrhh":
			for s in sitio.apt.salas:
				# de donde acaba la estancia de su izquierda (o la de arriba) a donde acaba ella; las de los bordes, hasta el borde
				var desde := Vector2.ZERO
				var hasta := Vector2(cols, filas)
				for otra in sitio.apt.salas:
					if otra.f0 == s.f0:
						if otra.c0 < s.c0:
							desde.x = maxf(desde.x, otra.c0 + otra.ancho)
						elif otra.c0 > s.c0:
							hasta.x = s.c0 + s.ancho
					elif otra.f0 < s.f0:
						desde.y = otra.f0 + otra.fondo
					else:
						hasta.y = s.f0 + s.fondo
				if sitio.tienda in ["animalario", "invernadero", "morgue", "dormitorios", "quirofano", "servidores", "vertedero", "rrhh"] and s.uso == "tienda":   # (20 dic: las colonias, con su alarma y el mutágeno del terrario, y la nave de cultivo, por lo ancha que es, en cuadros)
					for f in range(int(desde.y), int(hasta.y), TROZO_LUZ):
						for c in range(int(desde.x), int(hasta.x), TROZO_LUZ):
							trozos.append(Rect2(c, f, mini(TROZO_LUZ, int(hasta.x) - c), mini(TROZO_LUZ, int(hasta.y) - f)))
					continue
				trozos.append(Rect2(desde, hasta - desde))
		"especimenes":
			# (19 dic: con las luces de alarma, los neones y los doce tanques, tampoco cabían) una sola sala: en cuadros de TROZO_LUZ casillas
			for f in range(0, filas, TROZO_LUZ):
				for c in range(0, cols, TROZO_LUZ):
					trozos.append(Rect2(c, f, mini(TROZO_LUZ, cols - c), mini(TROZO_LUZ, filas - f)))
	for i in trozos.size():
		var trozo := nodo
		if i > 0:
			trozo = Node2D.new()
			trozo.name = "%s%d" % [nodo.name, i]   # no-tr (nombre de nodo)
			trozo.texture_repeat = nodo.texture_repeat
			trozo.light_mask = nodo.light_mask
			trozo.z_index = nodo.z_index
			trozo.draw.connect(dibujar.bind(trozo))
			add_child(trozo)
		RenderingServer.canvas_item_set_custom_rect(trozo.get_canvas_item(), true, Rect2(trozos[i].position * CASILLA, trozos[i].size * CASILLA))
		RenderingServer.canvas_item_set_clip(trozo.get_canvas_item(), true)


# La habitación de una casilla (-1 si es muro o está fuera del mapa, -2 si es un hueco de puerta)
func dueno_en(c: int, f: int) -> int:
	return -1 if c < 0 or f < 0 or c >= cols or f >= filas else dueno[f * cols + c]


# Los suelos, en píxeles del dibujo (por eso el transform x2). La textura se repite contando desde la
# esquina del mapa, así que las baldosas casan aunque una habitación tenga forma de L.
func dibujar_fondo(lienzo: Node2D) -> void:
	lienzo.draw_set_transform(Vector2.ZERO, 0.0, Vector2(2, 2))
	if al_aire:
		# la azotea entera, la imagen de GPT: el helipuerto, la barandilla, la caseta y la pasarela (planta.gd, azotea)
		lienzo.draw_texture(GARAJE if sitio.get("estilo", "") == "garaje" else AZOTEA, Vector2.ZERO)
	# La galería del centro comercial: el mosaico en diagonal va enmarcado por baldosa clara lisa, 4 filas de baldosas
	# (32 píxeles) arriba, pegadas a la pared, y 1 (8) abajo. Las filas de suelo son las que están casi enteras sin muro
	# (así no cuentan los huecos de las puertas). El mosaico se corre (desfase) para que empiece arriba justo en una fila
	# de cruces de las franjas y quede centrado a lo ancho: con sus 11 filas, acaba abajo igual que empieza, con los
	# rombos enteros (se repite cada MOSAICO_GALERIA píxeles, tools/galeria_gpt.py)
	var primera := -1
	var ultima := -1
	var desfase := Vector2.ZERO
	if marco:
		for f in filas:
			var libres := 0
			for c in cols:
				if not es_muro(c, f):
					libres += 1
			if libres > cols / 2.0:
				if primera < 0:
					primera = f
				ultima = f
		desfase = Vector2(posmod(8 - cols * 8, MOSAICO_GALERIA), posmod(-(primera * 16 + 32), MOSAICO_GALERIA))
	for f in (0 if al_aire else filas):   # (la azotea ya tiene su suelo: la imagen)
		var c := 0
		while c < cols:
			var muro := es_muro(c, f)
			var sala := -1 if muro else sala_de(c, f)
			var fin := c + 1
			while fin < cols and es_muro(fin, f) == muro and (muro or sala_de(fin, f) == sala):
				fin += 1
			var trozo := Rect2(c * 16, f * 16, (fin - c) * 16, 16)
			if not muro:
				pintar_suelo(lienzo, sala, trozo, desfase)
				if sala_destrozada(sala) and not despejada(sala, "suelo"):
					# la suciedad del suelo del pasillo del ascensor (grietas, huecos, arañazos y manchas), encima (tools/suciedad_suelo.py)
					lienzo.draw_texture_rect_region(SUCIEDAD_SUELO, trozo, Rect2(trozo.position, trozo.size))
			c = fin
	# Los huecos de puerta entre dos habitaciones: cada suelo llega hasta la mitad del paso (arriba se ha
	# pintado entero con el de una de ellas) y, donde se juntan, la pletina de latón
	for f in filas:
		for c in cols:
			if dueno_en(c, f) != -2:
				continue
			var abajo := dueno_en(c, f + 1)
			var derecha := dueno_en(c + 1, f)
			if dueno_en(c, f - 1) >= 0 and abajo >= 0:   # habitaciones arriba y abajo: pletina tumbada
				var mitad := Rect2(c * 16, f * 16 + 8, 16, 8)
				pintar_suelo(lienzo, abajo, mitad, Vector2.ZERO)
				for i in PLETINA.size():
					lienzo.draw_rect(Rect2(c * 16, f * 16 + 6 + i, 16, 1), PLETINA[i])
			elif dueno_en(c - 1, f) >= 0 and derecha >= 0:   # a izquierda y derecha: pletina de pie
				var mitad := Rect2(c * 16 + 8, f * 16, 8, 16)
				pintar_suelo(lienzo, derecha, mitad, Vector2.ZERO)
				for i in PLETINA.size():
					lienzo.draw_rect(Rect2(c * 16 + 6 + i, f * 16, 1, 16), PLETINA[i])
	if marco:
		# el marco claro de la galería (ver arriba)
		if primera >= 0:
			for franja in [Rect2(0, primera * 16, cols * 16, 32), Rect2(0, ultima * 16 + 8, cols * 16, 8)]:
				var f_franja := int(franja.position.y / 16)
				for c in cols:
					if not es_muro(c, f_franja):
						var trozo := Rect2(c * 16, franja.position.y, 16, franja.size.y)
						lienzo.draw_texture_rect_region(marco, trozo, trozo)
	if alfombra:
		# la alfombra larga del pasillo, por el centro y de punta a punta (de GPT, ya del largo del pasillo:
		# tools/pasillo_gpt.py), entre los felpudos de arriba y los de abajo
		var tam_alfombra := alfombra.get_size()
		lienzo.draw_texture(alfombra, Vector2(roundf((cols * 16 - tam_alfombra.x) / 2.0), roundf(filas * 8 - tam_alfombra.y / 2.0)))
	# los felpudos del pasillo de los Apartamentos, en el suelo delante de cada piso y de la sala de mantenimiento (todos
	# iguales, sin letras: tools/felpudo_gpt.py)
	if sitio.tipo == "pasillo" and sitio.get("estilo", "pasillo") == "pasillo":
		var tam := FELPUDO.get_size()
		for salida in sitio.salidas:
			if not salida.has("placa") or not salida.dir in ["arriba", "abajo"]:
				continue
			var y: float = MURO / 2.0 + 2 if salida.dir == "arriba" else (sitio.alto - MURO) / 2.0 - 2 - tam.y
			lienzo.draw_texture(FELPUDO, Vector2(roundf(salida.en / 2.0 - tam.x / 2.0), y))
		# y el del portal, el de rejilla metálica, de pie delante de la puerta de la calle (la de la izquierda de la planta
		# baja: tools/felpudo_portal_gpt.py)
		for salida in sitio.salidas:
			if salida.get("tipo", "") == "llegada" and salida.dir == "izquierda":
				var alto_felpudo := FELPUDO_PORTAL.get_height()
				lienzo.draw_texture(FELPUDO_PORTAL, Vector2(MURO / 2.0 + 2, roundf(salida.en / 2.0 - alto_felpudo / 2.0)))
	# y el de la entrada del centro comercial, delante de su puerta de la calle de acero (la de la izquierda de la planta baja
	# de la galería): de rejilla de moqueta con perfiles de aluminio, tan largo como el hueco (tools/felpudo_centro_gpt.py)
	if sitio.tipo == "pasillo" and sitio.get("estilo", "pasillo") == "galeria":
		for salida in sitio.salidas:
			if salida.get("tipo", "") == "llegada" and salida.dir == "izquierda":
				lienzo.draw_texture(FELPUDO_CENTRO, Vector2(MURO / 2.0, roundf(salida.en / 2.0 - FELPUDO_CENTRO.get_height() / 2.0)))
	# la alfombrilla blanca de cada probador de la tienda de ropa (18 nov, el dueño; de GPT, tools/muebles_gpt.py), en el suelo delante del
	# espejo: a casilla y tres cuartos de la pared del fondo, que es la de arriba, o la de abajo si la tienda va a la inversa (la puerta, arriba)
	if sitio.get("tienda", "") == "ropa" and sube > TABIQUE.SUBE:
		for s in sitio.get("apt", {}).get("salas", []):
			if s.uso != "probadores":
				continue
			var puerta_abajo := true
			for p in sitio.apt.puertas:
				if p.a == s.id or p.b == s.id:
					puerta_abajo = p.f >= s.f0 + s.fondo / 2.0
			var y_alfombra: float = s.f0 + 1.75 if puerta_abajo else s.f0 + s.fondo - 1.75
			lienzo.draw_texture(ALFOMBRA_PROBADOR, Vector2(roundf((s.c0 + s.ancho / 2.0) * 16 - ALFOMBRA_PROBADOR.get_width() / 2.0),
				roundf(y_alfombra * 16 - ALFOMBRA_PROBADOR.get_height() / 2.0)))
	# la alfombra persa de la sala de venta de la joyería (30 nov, el dueño; de GPT, tools/muebles_joyeria_gpt.py), en el suelo en medio,
	# delante del mostrador por el lado de los clientes: debajo en la normal y encima en la inversa (el mostrador, abajo). Su dibujo es de
	# escala 1 (un píxel por unidad, a cuadrados de 2): aquí, a la mitad
	if sitio.get("tienda", "") == "joyeria":
		for s in sitio.get("apt", {}).get("salas", []):
			if s.uso != "tienda":
				continue
			var tam := ALFOMBRA_JOYERIA.get_size() / 2.0
			var y_alfombra: float = s.f0 + (7.5 if sitio.apt.get("lado", "abajo") == "abajo" else 4.25)
			lienzo.draw_texture_rect(ALFOMBRA_JOYERIA, Rect2(Vector2(roundf((s.c0 + s.ancho / 2.0) * 16 - tam.x / 2.0),
				roundf(y_alfombra * 16 - tam.y / 2.0)), tam), false)
	# la piel de oso del salón de trofeos del cazador (1 ene 2027, el dueño; de GPT, tools/muebles_gpt.py), delante de la chimenea: se pisa.
	# Con la puerta abajo, más arriba: la pared de las habitaciones de debajo tapa las tres últimas filas del salón
	if sitio.get("apt", {}).get("especial", "") == "cazador":
		for s in sitio.apt.salas:
			if s.uso == "salon":
				var y_oso: float = s.f0 + (4.95 if sitio.apt.entrada.lado == "abajo" else 5.8)
				lienzo.draw_texture(ALFOMBRA_CAZADOR, Vector2(roundf((s.c0 + 17.0) * 16 - ALFOMBRA_CAZADOR.get_width() / 2.0),
					roundf(y_oso * 16 - ALFOMBRA_CAZADOR.get_height() / 2.0)))
			elif s.uso == "dormitorio":   # la de lana, a la izquierda de la cama
				lienzo.draw_texture(ALFOMBRA_CAZADOR_DORMITORIO, Vector2(roundf((s.c0 + 4.6) * 16 - ALFOMBRA_CAZADOR_DORMITORIO.get_width() / 2.0),
					roundf((s.f0 + 4.7) * 16 - ALFOMBRA_CAZADOR_DORMITORIO.get_height() / 2.0)))
			elif s.uso == "pasillo":
				lienzo.draw_texture(ALFOMBRA_CAZADOR_PASILLO, Vector2(roundf((s.c0 + 10.0) * 16 - ALFOMBRA_CAZADOR_PASILLO.get_width() / 2.0),
					roundf((s.f0 + (4.8 if sitio.apt.entrada.lado == "abajo" else 3.7)) * 16 - ALFOMBRA_CAZADOR_PASILLO.get_height() / 2.0)))
			elif s.uso == "bano":
				lienzo.draw_texture(ALFOMBRILLA_CAZADOR, Vector2(roundf((s.c0 + 5.0) * 16 - ALFOMBRILLA_CAZADOR.get_width() / 2.0),
					roundf((s.f0 + (7.1 if sitio.apt.entrada.lado == "abajo" else 5.1)) * 16 - ALFOMBRILLA_CAZADOR.get_height() / 2.0)))
	# las rejillas del suelo del incinerador de la morgue de la torre, que queman (22 dic, el dueño; peligros/fogones_suelo.gd)
	for d in sitio.get("peligros", []):
		if d.tipo == "fogones_suelo":
			lienzo.draw_set_transform(Vector2(d.casillas.position) * 32.0, 0.0, Vector2(2, 2))   # (que el dibujo empiece en su esquina)
			lienzo.draw_texture_rect(REJILLA_CHICA, Rect2(Vector2.ZERO, Vector2(d.casillas.size) * 16.0), true)
			lienzo.draw_set_transform(Vector2.ZERO, 0.0, Vector2(2, 2))
	# la línea amarilla pintada a lo largo del pasillo de las viviendas (viviendas.gd: "linea"), de punta a punta
	for s in sitio.get("apt", {}).get("salas", []):
		if s.has("linea"):
			var linea := Rect2(s.c0 * 16, s.linea / 2.0 - 1, s.ancho * 16, LINEA_TRASTERO.get_height())
			lienzo.draw_texture_rect_region(LINEA_TRASTERO, linea, Rect2(linea.position.x, 0, linea.size.x, linea.size.y))
	# las manchas de sangre de la azotea: cada una gira de 90 en 90 grados y se voltea al azar
	for m in sitio.get("manchas", []):
		lienzo.draw_set_transform(m.pos, m.giro * PI / 2.0, Vector2(-2 if m.espejo else 2, 2))
		lienzo.draw_texture_rect_region(MANCHAS, Rect2(-30, -18, 60, 36), Rect2(m.dibujo * 60, 0, 60, 36))
	# y los restos sueltos del centro comercial, igual (de 90 en 90 grados y volteados)
	for r in restos:
		var t: Texture2D = r.dibujo
		lienzo.draw_set_transform(r.pos, r.giro * PI / 2.0, Vector2(-2 if r.espejo else 2, 2))
		lienzo.draw_texture(t, -(t.get_size() / 2.0).floor())
	# y los salpicones de alrededor de las manchas del pasillo de los pisos (salpicar_mancha), ya en unidades
	lienzo.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for g in salpicones:
		lienzo.draw_rect(g[0], g[1])


# Si un punto está dentro del ring del helipuerto (las líneas blancas de la azotea). "margen": lo que tiene que quedar
# hasta las líneas (el radio de quien esté ahí)
func en_plataforma(pos: Vector2, margen := 0.0) -> bool:
	return sitio.has("helipuerto") and Planta.plataforma(sitio).grow(-margen).has_point(pos)


# El punto del ring del helipuerto más cercano a "pos", con "margen" hasta las líneas (los zombis que llama el jefe
# durante la pelea: que salgan dentro del ring)
func a_la_plataforma(pos: Vector2, margen: float) -> Vector2:
	var dentro := Planta.plataforma(sitio).grow(-margen)
	return pos.clamp(dentro.position, dentro.end)


# Los choques de los muros: rectángulos grandes (se juntan las casillas seguidas de cada fila, y las filas
# iguales seguidas)
func poner_muros() -> void:
	var cuerpo := StaticBody2D.new()
	cuerpo.name = "Muros"
	cuerpo.add_to_group("obstaculos")
	cuerpo.add_to_group("muros")   # (las cargas de los jefes: tocar un muro, aunque sea de lado, los atonta; Minijefe.toca_muro)
	add_child(cuerpo)
	var abiertos := {}   # "c0,c1" -> [fila de inicio, fila de fin]
	var cajas := []
	for f in filas + 1:
		var tramos := {}
		var c := 0
		while f < filas and c < cols:
			if es_muro(c, f):
				var fin := c
				while fin + 1 < cols and es_muro(fin + 1, f):
					fin += 1
				tramos["%d,%d" % [c, fin]] = true
				c = fin + 1
			else:
				c += 1
		for clave in abiertos.keys():
			if not tramos.has(clave):
				cajas.append([clave, abiertos[clave][0], f - 1])
				abiertos.erase(clave)
		for clave in tramos:
			if not abiertos.has(clave):
				abiertos[clave] = [f]
	for caja in cajas:
		var c0 := int(caja[0].get_slice(",", 0))
		var c1 := int(caja[0].get_slice(",", 1))
		var forma := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2((c1 - c0 + 1) * CASILLA, (caja[2] - caja[1] + 1) * CASILLA)
		forma.shape = rect
		forma.position = Vector2(c0 * CASILLA, caja[1] * CASILLA) + rect.size / 2.0
		cuerpo.add_child(forma)
		# y su sombra: la luz de una habitación no pasa a la de al lado a través del tabique
		var sombra := LightOccluder2D.new()
		var huella := OccluderPolygon2D.new()
		var r := Rect2(forma.position - rect.size / 2.0, rect.size)
		huella.polygon = PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end,
			Vector2(r.position.x, r.end.y)])
		sombra.occluder = huella
		cuerpo.add_child(sombra)


# (23 nov, el dueño) Los paneles colgados en la pared de arriba de la sala de venta de una tienda, cada uno distinto: su dibujo
# (assets/sprites/<dibujo>.png, a escala 1: 136x86, tools/paneles_ferreteria.py) y su centro, en casillas desde la esquina de
# arriba a la izquierda de la sala, según el lado de la puerta. Con la puerta abajo, la pared tiene tres trozos (las puertas
# del almacén y del taller: de 0 a 15, de 17 a 35 y de 37 a 46): 3 + 3 + 2; con la puerta arriba, dos (la entrada en medio:
# de 0 a 22 y de 24 a 46): 4 + 4. (24 nov) En cada trozo, el mismo espacio entre los paneles que entre ellos y las puertas o
# las esquinas (9 píxeles, 21, 2 o 3 en el último, tan estrecho, y 16 con la puerta arriba); un azul y un gris, alternos. Del
# rodapié a la moldura.
# (25 nov, el dueño) Y en otras salas de la tienda, con la clave "<uso>-<tienda>": el aparato del frío de la cámara del súper
# (mueble-camaraevaporador.png, de tools/muebles_supermercado_gpt.py), en el hueco entre las dos estanterías de en medio en la
# normal, y en la inversa, a la derecha de la puerta, antes de las estanterías. Con "alto" detrás, colgado arriba, bajo la moldura (y
# con un número después, esos píxeles de la cara más abajo)
const PANELES_TIENDA := {"salon-cazador": {   # (1 ene 2027, el dueño) los trofeos del salón del cazador: "<uso>-<apt.especial>"
	"abajo": [["mueble-cazajabali", 10.0, "alto", 1], ["mueble-cazaciervo", 25.0, "alto", -1]],
	"arriba": [["mueble-cazajabali", 27.6, "alto", 1], ["mueble-cazaciervo", 24.0, "alto", -1]],
}, "cocina-cazador": {   # (las hachuelas y los embutidos, en la pared de la mesa de despiece; el pez, sobre el arcón)
	"abajo": [["mueble-cazapez", 3.9, "alto", 1], ["mueble-cazaembutidos", 17.4, "alto", 3], ["mueble-cazahachuelas", 20.9, "alto", 6]],
	"arriba": [["mueble-cazapez", 3.9, "alto", 1], ["mueble-cazaembutidos", 15.6, "alto", 3], ["mueble-cazahachuelas", 19.6, "alto", 6]],
}, "bano-cazador": {   # (el espejo, encima del lavabo, y el farol, a su lado, que alumbra el baño: poner_faroles)
	"abajo": [["mueble-cazaespejo", 1.45, "alto", -1], ["mueble-cazafarol", 2.45, "alto", -1], ["mueble-cazatoallero", 9.05, "alto", 4]],
	"arriba": [["mueble-cazaespejo", 1.6, "alto", -1], ["mueble-cazafarol", 2.6, "alto", -1], ["mueble-cazatoallero", 6.3, "alto", 4]],
}, "pasillo-cazador": {   # (el perchero, encima del banco, entre dos faroles)
	"abajo": [["mueble-cazacuadro", 2.75, "alto", 7], ["mueble-cazafarol", 7.3, "alto", 3], ["mueble-cazaperchero", 10.0, "alto", -1],
		["mueble-cazafarol", 12.7, "alto", 3], ["mueble-cazaraquetas", 17.0, "alto", 6]],
	"arriba": [["mueble-cazacuadro", 5.6, "alto", 7], ["mueble-cazafarol", 7.5, "alto", 3], ["mueble-cazaperchero", 10.0, "alto", -1],
		["mueble-cazafarol", 12.5, "alto", 3], ["mueble-cazaraquetas", 15.0, "alto", 6]],
}, "dormitorio-cazador": {"abajo": [["mueble-cazalobo", 19.2, "alto", -1]], "arriba": [["mueble-cazalobo", 14.9, "alto", -1]],   # (y el lobo de su dormitorio)
}, "servidores": {   # (31 dic, el dueño) las rejillas de la nave de servidores, por las que entra el gas (hackeo.gd, REJILLA)
	"abajo": [["mueble-serrejilla", 11.5, "alto", 8]],
	"arriba": [["mueble-serrejilla", 11.5, "alto", 8]],
}, "climatizacion-servidores": {
	"abajo": [["mueble-serrejilla", 9.35, "alto", 8]],
}, "recogida-vertedero": {   # (31 dic, el dueño) la trampilla de la basura
	"abajo": [["mueble-restrampilla", 8.8, "alto", 10]],
	"arriba": [["mueble-restrampilla", 4.1, "alto", 10]],
}, "camara-supermercado": {
	"abajo": [["mueble-camaraevaporador", 10.0, "alto"]],
	"arriba": [["mueble-camaraevaporador", 12.33, "alto"]],
}, "camara-restaurante": {   # (28 nov, el dueño) la del restaurante, igual que la del súper; como su puerta ya no da al comedor
	"abajo": [["mueble-camaraevaporador", 8.5, "alto"]],   # (sino a la cocina), en la inversa, igual que en la normal; en medio de la
	"arriba": [["mueble-camaraevaporador", 8.5, "alto"]],   # pared desde que es más estrecha (17)
}, "cocina-restaurante": {   # (29 nov, el dueño) la campana, encima de los fogones y la freidora, y la barra de cacharros, del fregadero
	"abajo": [["mueble-cocinacampana", 9.15, "alto"], ["mueble-cocinautensilios", 14.45, "alto"]],
	"arriba": [["mueble-cocinautensilios", 3.0, "alto"], ["mueble-cocinacampana", 11.083, "alto"]],
}, "restaurante": {   # (28 nov, el dueño) el comedor: los apliques, el cuadro (torcido a propósito) y el espejo de GPT
	# (tools/muebles_restaurante_gpt.py), arriba, en las esquinas, encima de la jardinera y el aparador y entre los dos botelleros
	# (28 nov, el dueño) en la normal, en los dos trozos de pared de encima de las mesas (de la pared de la izquierda a la puerta de la
	# cocina, 0 a 15, y del aparador a la pared de la derecha, 34 a 46), tres apliques y dos espejos intercalados, con el mismo hueco
	# entre ellos y con las puntas (1,77 y 1,27 casillas); un cuadro encima de la jardinera, centrado entre la puerta y el botellero (el
	# que había encima del aparador, quitado), y un espejo entre los dos botelleros
	# (28 nov, el dueño: con el pasillo de los aseos, la pared de encima de las mesas queda en tres trozos, de 8, 8 y 9 casillas: en cada
	# uno, un aplique, un espejo y otro aplique, con el mismo hueco entre ellos y con las puntas). (28 nov, el dueño) y el cartel de los
	# baños (WC, de GPT), a la izquierda de la entrada al pasillo, a 8 de ella: en el primer trozo, el aplique, el espejo y el otro
	# aplique se corren para que quede el mismo hueco entre todo, cartel incluido. En la inversa no va: el pasillo es tan ancho como la
	# puerta y no queda pared al lado
	"abajo": [["mueble-comedoraplique", 1.359, "alto"], ["mueble-comedorespejo", 3.25, "alto"], ["mueble-comedoraplique", 5.141, "alto"],
		["mueble-comedorcartelwc", 7.125, "alto"],
		["mueble-comedoraplique", 11.734, "alto"], ["mueble-comedorespejo", 14.0, "alto"], ["mueble-comedoraplique", 16.266, "alto"],
		["mueble-comedorcuadro", 22.695, "alto"], ["mueble-comedorespejo", 29.0, "alto"],
		["mueble-comedoraplique", 38.984, "alto"], ["mueble-comedorespejo", 41.5, "alto"], ["mueble-comedoraplique", 44.016, "alto"]],
	# (29 nov, el dueño) en la inversa, un solo cuadro, encima del aparador; a la izquierda del aparador, dos apliques y un espejo, y a la
	# derecha del botellero de la derecha, tres apliques y dos espejos, intercalados y con el mismo hueco entre ellos y con las puntas
	"arriba": [["mueble-comedoraplique", 3.516, "alto"], ["mueble-comedorespejo", 7.5625, "alto"], ["mueble-comedoraplique", 11.609, "alto"],
		["mueble-comedorcuadro", 16.875, "alto"],
		["mueble-comedoraplique", 30.958, "alto"], ["mueble-comedorespejo", 34.073, "alto"], ["mueble-comedoraplique", 37.1875, "alto"],
		["mueble-comedorespejo", 40.302, "alto"], ["mueble-comedoraplique", 43.417, "alto"]],
}, "joyeria": {   # (29 nov, el dueño) la sala de venta: las hornacinas iluminadas y los cuadros de GPT (tools/muebles_joyeria_gpt.py),
	# colgados en los huecos entre las vitrinas altas (Catalogo.SALAS "tienda-joyeria"), con el mismo hueco entre todo
	"abajo": [["mueble-joyahornacina", 21.156, "alto"], ["mueble-joyahornacina", 26.0, "alto"], ["mueble-joyahornacina", 30.844, "alto"],
		["mueble-joyacuadro", 41.5, "alto"]],
	# (1 dic, el dueño) en la inversa, solo un cuadro a cada lado de la puerta, en medio de las vitrinas altas, 8 píxeles más abajo
	# (no tan pegados al techo), y distintos: a la izquierda la mujer con el collar y a la derecha la mano con el anillo
	"arriba": [["mueble-joyacuadro", 11.0, "alto", 8], ["mueble-joyacuadro2", 35.0, "alto", 8]],
}, "ferreteria": {
	"abajo": [["panel-destornilladores", 2.6875], ["panel-taladros", 7.5], ["panel-serruchos", 12.3125],
		["panel-martillos", 20.4375], ["panel-alicates", 26.0], ["panel-cinta", 31.5625],
		["panel-llaves", 39.3125], ["panel-radiales", 43.6875]],
	"arriba": [["panel-destornilladores", 3.125], ["panel-taladros", 8.375], ["panel-serruchos", 13.625], ["panel-martillos", 18.875],
		["panel-alicates", 27.125], ["panel-cinta", 32.375], ["panel-llaves", 37.625], ["panel-radiales", 42.875]],
}}


# (27 nov, el dueño) Las salas de tienda ("<uso>-<tienda>") cuya pared lleva una tira de neón que luce sola, aunque la sala esté a
# oscuras: la de la sala de juegos de la electrónica (de momento con el uso "taquillas"). Cada dibujo de su pared, con su capa de luz al
# lado (pared-<x>-neon.png, de tools/suelos_electronica_gpt.py; cara_pared.gd y neon_pared.gd)
const NEON_PARED := ["taquillas-electronica", "tienda-electronica"]   # (y, desde el 27 nov, su sala de venta)


# La sangre de las paredes del piso del cazador, a mano, en los huecos que dejan los muebles y lo colgado (1 ene 2027, el dueño):
# [qué sangre-pared-N, el centro en casillas de la sala, cuánto por debajo de lo alto de la pared, en píxeles]
const SANGRE_PARED := {
	"salon-cazador": {"abajo": [[3, 21.4, 6], [8, 28.1, 14]], "arriba": [[3, 20.6, 6]]},
	"dormitorio-cazador": {"abajo": [[7, 2.3, 3]]},
	"cocina-cazador": {"abajo": [[9, 15.5, 12]], "arriba": [[9, 12.9, 8]]},
}


# Los paneles de PANELES_TIENDA que caen en esta cara (la de arriba de la sala de venta, o de otra sala con "<uso>-<tienda>"), con su sombra
func paneles_de_pared(cara: Node2D, sala: int) -> Array:
	var lista := []
	if sala < 0 or sala >= sitio.apt.salas.size():
		return lista
	var s: Dictionary = sitio.apt.salas[sala]
	var de: String = sitio.get("tienda", "")
	var clave: String = de if s.uso == "tienda" else "%s-%s" % [s.uso, sitio.apt.get("especial", "") if de == "" else de]
	for p in SANGRE_PARED.get(clave, {}).get(sitio.apt.entrada.lado, []):   # (primero: lo colgado, por encima)
		var mancha: Texture2D = load("res://assets/sprites/sangre-pared-%d.png" % p[0])
		var x: float = (s.c0 + p[1]) * CASILLA - cara.position.x
		if x >= 0.0 and x <= cara.ancho:
			lista.append({"dibujo": mancha, "x": floorf(x / 2.0 - mancha.get_width() / 2.0), "y": p[2] - cara.alto / 2.0})
	for p in PANELES_TIENDA.get(clave, {}).get(sitio.apt.entrada.lado, []):
		if p[0] == "":
			continue
		var t: Texture2D = load("res://assets/sprites/%s.png" % p[0])
		var centro: float = (s.c0 + p[1]) * CASILLA - cara.position.x   # en unidades, desde el borde izquierdo de la cara
		if centro < 0.0 or centro > cara.ancho:
			continue
		# en píxeles del dibujo (la cara va a escala 2; el panel, a la mitad): abajo, justo encima del rodapié
		var en := Vector2(floorf(centro / 2.0 - t.get_width() / 4.0), -3.0 - t.get_height() / 2.0)
		if p.size() > 2 and p[2] == "alto":   # (colgado arriba: 2 píxeles por debajo de lo alto de la cara, o más si lleva cuánto detrás)
			en.y = 2.0 - cara.alto / 2.0 + (float(p[3]) if p.size() > 3 else 0.0)
		lista.append({"dibujo": t, "x": en.x + 1, "y": en.y + 1, "color": Color(0, 0, 0, 0.3), "mitad": true})
		lista.append({"dibujo": t, "x": en.x, "y": en.y, "mitad": true})
	return lista


# (19 dic, el dueño) Las dos rejillas de ventilación de la pared de control de calidad del laboratorio de la torre: una a cada lado
# de su alarma, centrada entre ella y la pared de su lado, con su sombra suave
func rejillas_laboratorio(cara: Node2D, sala: int) -> Array:
	var lista := []
	if tienda_de_sala(sala) != "calidad-laboratorio":
		return lista
	var s: Dictionary = sitio.apt.salas[sala]
	var t: Texture2D = preload("res://assets/sprites/rejilla-laboratorio.png")
	for alarma in alarmas_laboratorio(s):
		for pared in [s.c0 * CASILLA, (s.c0 + s.ancho) * CASILLA]:
			# en píxeles del dibujo, desde el borde izquierdo y el pie de la cara: lo alto de la rejilla, separado del tubo de neón de arriba
			var en := Vector2(roundf(((alarma + pared) / 2.0 - cara.position.x) / 2.0 - t.get_width() / 2.0), -42.0)
			lista.append({"dibujo": t, "x": en.x + 1, "y": en.y + 1, "color": Color(0, 0, 0, 0.3)})
			lista.append({"dibujo": t, "x": en.x, "y": en.y})
	return lista


# "<uso>-<tienda>" de una sala de la tienda (o "" fuera de las tiendas)
func tienda_de_sala(sala: int) -> String:
	if not sitio.has("tienda") or not sitio.has("apt") or sala < 0 or sala >= sitio.apt.salas.size():
		return ""
	return "%s-%s" % [sitio.apt.salas[sala].uso, sitio.tienda]


# Una cara en cada tramo de muro que tiene suelo justo debajo, con el papel de la habitación de debajo
func poner_caras() -> void:
	if al_aire:
		return   # la azotea: no tiene paredes, solo la barandilla (ya en la imagen)
	for f in filas - 1:
		var c := 0
		while c < cols:
			if not (es_muro(c, f) and not es_muro(c, f + 1)) or (cajas and not cara_de_caja(c, f)):
				c += 1
				continue
			var sala := sala_de(c, f + 1)
			var fin := c + 1
			while fin < cols and es_muro(fin, f) and not es_muro(fin, f + 1) and sala_de(fin, f + 1) == sala 					and (not cajas or cara_de_caja(fin, f)):
				fin += 1
			if sitio.get("tienda", "") == "especimenes":   # (a trozos, como su suelo, para que le quepan todas las luces: partir)
				fin = mini(fin, c + TROZO_LUZ)
			var cara := CARA.new()
			cara.position = Vector2(c * CASILLA, (f + 1) * CASILLA)
			cara.ancho = (fin - c) * CASILLA
			cara.alto = sube * CASILLA
			cara.pared = estilos[sala].pared
			cara.paredes = estilos[sala].get("paredes", [])
			cara.techo = estilos[sala].techo
			cara.moldura = not cajas   # con cajas, encima va su tabique
			if tienda_de_sala(sala) in NEON_PARED:
				cara.neon = true
			cara.puede_tapar = f > 1   # el muro de fuera de arriba no tiene a nadie detrás
			if centro and not limpio:
				if despejada(sala, "pared"):
					pass   # (nada colgado ni pintado: Tienda.TIPOS "despejadas")
				elif sala_destrozada(sala):
					cara.adornos = sangre_de_pared(cara.ancho)
				else:
					cara.adornos = restos_de_pared(cara.ancho)
			if sitio.has("tienda") and sitio.has("apt"):
				cara.adornos += paneles_de_pared(cara, sala)
				cara.adornos += rejillas_laboratorio(cara, sala)
			elif sitio.get("apt", {}).get("especial", "") != "":   # (el piso del cazador: sus trofeos)
				cara.adornos += paneles_de_pared(cara, sala)
			# (y en el cuarto de la limpieza de Recursos Humanos, donde se encierra la limpiadora de noche: planta.gd)
			if sitio.get("apt", {}).get("tipo", "") == "portera" or sala == sitio.get("cuarto_limpieza", -1) \
					or (sitio.get("tienda", "") == "vertedero" and sitio.apt.salas.any(func(s): return s.id == sala and s.uso == "utiles")):   # no-tr
				cara.adornos += colgados(cara)
			# M96: las toallas y la balda de los baños de los pisos (planta.gd, colgados_bano), con su sombra suave
			for cb in sitio.get("colgados_bano", []):
				if is_equal_approx(cb.y, cara.position.y) and cb.x >= cara.position.x and cb.x < cara.position.x + cara.ancho:
					var t: Texture2D = load("res://assets/sprites/%s.png" % cb.dibujo)
					var en := Vector2(floorf((cb.x - cara.position.x) / 2.0 - t.get_width() / 2.0),
						floorf(-cb.alto / 2.0 - t.get_height() / 2.0))
					cara.adornos.append({"dibujo": t, "x": en.x + 1, "y": en.y + 1, "color": Color(0, 0, 0, 0.25)})
					cara.adornos.append({"dibujo": t, "x": en.x, "y": en.y})
			cosas.add_child(cara)
			if not caras.has(sala):
				caras[sala] = []
			caras[sala].append(cara)
			c = fin
	# Encima de cada puerta de un tabique de lado a lado, el dintel: el trozo de muro que queda sobre su marco
	# (puerta_bano.gd), con el papel de la habitación de debajo, como lo de los lados
	for d in sitio.get("apt", {}).get("puertas", []):
		if d.fondo != 1:
			continue
		var sala := sala_de(d.c, d.f + 1)
		var dintel := CARA.new()
		dintel.position = Vector2(d.c * CASILLA, (d.f + 1) * CASILLA)
		dintel.ancho = d.ancho * CASILLA
		dintel.alto = sube * CASILLA
		dintel.desde = PUERTA_BANO.DINTEL + (sube - TABIQUE.SUBE) * CASILLA   # (con la pared alta, la puerta también: poner_hojas)
		dintel.pared = estilos[sala].pared
		dintel.paredes = estilos[sala].get("paredes", [])
		dintel.techo = estilos[sala].techo
		dintel.moldura = not cajas
		dintel.puede_tapar = true
		cosas.add_child(dintel)
		caras.get_or_add(sala, []).append(dintel)
	if cajas:
		poner_tabiques()
		return
	# Donde un tabique cuelga de una pared con suelo encima (el pasillo de las viviendas, la cocina junto al pasillo de
	# un piso...), las paredes de los lados tienen su cara de 3 casillas pero el tabique solo empezaba al pie de ella:
	# dejaba un hueco con el suelo de arriba a la vista y la pared parecía más baja. Ahí el tabique sube hasta lo alto
	# de la pared de al lado (con la tapa del muro), así cada habitación queda cerrada por los lados a toda su altura.
	# Va al final, aparte, para no cambiar los restos al azar de las demás caras
	for f in filas - 1:
		var c := 0
		while c < cols:
			if not tabique_colgado(c, f):
				c += 1
				continue
			var fin := c + 1
			while fin < cols and tabique_colgado(fin, f):
				fin += 1
			var izq := es_muro(c - 1, f) and not es_muro(c - 1, f + 1)   # a cada lado, ¿la pared tiene cara?
			var der := es_muro(fin, f) and not es_muro(fin, f + 1)
			if izq or der:
				var tabique := CARA.new()
				tabique.position = Vector2(c * CASILLA, (f + 1) * CASILLA)
				tabique.ancho = (fin - c) * CASILLA
				tabique.tapa = tapa
				tabique.velo = VELO
				tabique.filo = FILO
				tabique.contorno = CONTORNO
				tabique.borde_izq = not es_muro(c - 1, f)   # el contorno oscuro, donde da al suelo
				tabique.borde_der = not es_muro(fin, f)
				tabique.puede_tapar = f > 1
				cosas.add_child(tabique)
			c = fin


# Un trozo de muro con muro debajo y suelo encima: de él cuelga un tabique (poner_caras)
func tabique_colgado(c: int, f: int) -> bool:
	return es_muro(c, f) and es_muro(c, f + 1) and not es_muro(c, f - 1)


# Con "cajas" (las viviendas), como se ve una casa por dentro desde arriba: cada habitación, cerrada por sus tabiques
# (es_tabique), de una casilla de grueso. Solo la pared de arriba de cada una tiene altura: su cara (poner_caras), y
# encima, a lo alto de la pared, su tabique (tabique.gd), con los de los lados subiendo hasta él. Lo demás de los
# tabiques (los lados y la pared de abajo) se ve plano, desde arriba, sin tapar nada (mapa.dibujar_tapas). Aquí se
# deciden los trozos de tabique que suben ("alzados", en casillas de la pantalla) y se ponen
func poner_tabiques() -> void:
	alzados.clear()
	var tramos := []   # [fila, primera columna, la de después de la última]
	for f in filas:
		var c := 0
		while c < cols:
			if not es_tabique(c, f):
				c += 1
				continue
			var fin := c + 1
			while fin < cols and es_tabique(fin, f):
				fin += 1
			# un trozo de muro de lado a lado con alguna cara: sube entero, y donde no cae cara (las esquinas y donde
			# se junta un tabique de los lados), baja hasta su casilla, para que el tabique de los lados siga hasta arriba
			if range(c, fin).any(func(k): return cara_de_caja(k, f)):
				tramos.append([f, c, fin])
				for k in range(c, fin):
					alzados[Vector2i(k, f - sube)] = true
					if not cara_de_caja(k, f) and dueno_en(k, f) != -2:   # (encima de una puerta, su dintel)
						for y in range(f - sube + 1, f):
							alzados[Vector2i(k, y)] = true
			c = fin
	for t in tramos:
		var f: int = t[0]
		var tramo := TABIQUE.new()
		tramo.position = Vector2(t[1] * CASILLA, (f + 1) * CASILLA)   # ordenado con la cara que cae de él
		tramo.ancho = (t[2] - t[1]) * CASILLA
		tramo.sube = sube
		var y := f - sube
		for k in range(t[1], t[2]):
			var baja := alzados.has(Vector2i(k, y + 1))
			tramo.casillas.append({"baja": baja, "arriba": not borde_en(k, y - 1), "abajo": not baja,
				"izq": range(sube).map(func(j): return not borde_en(k - 1, y + j)),
				"der": range(sube).map(func(j): return not borde_en(k + 1, y + j))})
		cosas.add_child(tramo)


# Con "cajas": ¿es tabique esta casilla? Los muros que tocan un suelo (también en diagonal: las esquinas) y los huecos
# de las puertas; el resto del muro se ve oscuro (FUERA)
func es_tabique(c: int, f: int) -> bool:
	var v := dueno_en(c, f)
	if v != -1:
		return v == -2
	if c < 0 or f < 0 or c >= cols or f >= filas:
		return false
	for df in [-1, 0, 1]:
		for dc in [-1, 0, 1]:
			var w := dueno_en(c + dc, f + df)
			if w >= 0 or w == -2:
				return true
	return false


# Con "cajas": ¿se ve tabique en esta casilla de la pantalla? El plano (un muro que es tabique) o uno que sube
func borde_en(c: int, y: int) -> bool:
	return (es_muro(c, y) and es_tabique(c, y) and c >= 0 and y >= 0 and c < cols and y < filas) 		or alzados.has(Vector2i(c, y))


# Con "cajas": un muro del que cae una cara: con suelo debajo y de un tabique de lado a lado (el final de uno de los
# lados, encima de una puerta entre dos habitaciones de lado, no: ese se ve plano, con el hueco de la puerta)
func cara_de_caja(c: int, f: int) -> bool:
	return es_muro(c, f) and f + 1 < filas and not es_muro(c, f + 1) and not puerta_de_lado(c, f + 1) \
		and (es_tabique(c - 1, f) or es_tabique(c + 1, f))


# (28 nov, el dueño: las de los baños del restaurante) el hueco de una puerta de un tabique de los lados (con suelo a la izquierda
# y a la derecha). Pegada a la pared de arriba, de esa pared no cae cara encima de ella: el tabique de los lados sube hasta
# lo alto, como si la puerta empezara una casilla más abajo (si no, encima de la puerta faltaba ese trozo de tabique)
func puerta_de_lado(c: int, f: int) -> bool:
	return dueno_en(c, f) == -2 and dueno_en(c - 1, f) >= 0 and dueno_en(c + 1, f) >= 0


func poner_puertas() -> void:
	for i in sitio.salidas.size():
		var salida: Dictionary = sitio.salidas[i]
		var puerta := PUERTA.new()
		puerta.salida = salida
		puerta.indice = i
		puerta.centro = centro
		puerta.tienda = sitio.get("tienda", "")
		puerta.galeria = sitio.get("estilo", "") == "galeria"
		# (el lector de tarjetas, en las puertas de las salas de la torre, también en las cerradas; la de la sala de
		# mantenimiento, con su placa, se queda con su puerta de servicio)
		puerta.lector = sitio.get("estilo", "") == "torre" and salida.dir == "arriba" and salida.tipo == "puerta" 			and salida.get("placa", "") != "llave"
		puerta.limpia = sitio.tipo in ZONAS_SEGURAS
		# las de chapa gris: las de la sala de mantenimiento y la de las viviendas que vuelve a ella (la de la izquierda)
		# y la de la calle del portal de los Apartamentos (la de llegada de la planta baja), igual pero gris marengo
		var portal: bool = sitio.tipo == "pasillo" and sitio.get("estilo", "pasillo") == "pasillo" and salida.get("tipo", "") == "llegada"
		puerta.metal = sitio.tipo == "mantenimiento" or (sitio.tipo == "viviendas" and salida.dir == "izquierda") or portal
		puerta.marengo = portal
		puerta.name = "Puerta%d" % i
		match salida.dir:
			"arriba": puerta.position = Vector2(salida.en, MURO)
			"abajo": puerta.position = Vector2(salida.en, sitio.alto - MURO)
			"izquierda": puerta.position = Vector2(MURO, salida.en)
			"derecha": puerta.position = Vector2(sitio.ancho - MURO, salida.en)
		if salida.dir == "arriba":
			# delante de la cara del muro (que tiene su pie en la misma "y")
			puerta.position.y += 1
			cosas.add_child(puerta)
			# (en el pasillo de Torre Velaria, sin rótulo encima de las puertas desde el 6 dic, el dueño: qué hay detrás se dirá al
			# acercarse)
			if salida.has("neon") and sitio.get("estilo", "") != "torre":
				# la fachada de una tienda del centro comercial: su letrero de neón encima de la puerta
				var neon := NEON.new()
				neon.texto = Tienda.neon(salida.neon)   # (ya traducido)
				neon.tipo = salida.neon   # (el súper: su letrero dibujado, neon.LETREROS)
				neon.color = Tienda.TIPOS[salida.neon].color
				neon.iluminado = Tienda.TIPOS[salida.neon].get("edificio", "centro") == "torre"   # (en la torre, un rótulo iluminado)
				neon.semilla = fposmod(sin(salida.en * 12.9898) * 43758.5453, 1.0)
				neon.position = puerta.position
				cosas.add_child(neon)
		else:
			add_child(puerta)
			move_child(puerta, 1)   # justo encima del suelo, por debajo de los personajes
		if salida.tipo == "escaleras":
			# la salida de incendios: su cartel EXIT en la pared de arriba, al final del pasillo, que se enciende cuando
			# se puede pasar (la puerta se lo dice: puerta.gd)
			var cartel := CARTEL_SALIDA.new()
			cartel.position = Vector2(sitio.ancho - MURO - CARTEL_SALIDA_A, MURO + 1)
			cosas.add_child(cartel)
			puerta.cartel = cartel
		puertas.append(puerta)


# Los muebles que planta.gd ha decidido para este sitio (muebles.gd), con su variante
func poner_muebles() -> void:
	poner_faroles()
	for m in sitio.get("muebles", []):
		var mueble := MUEBLE.new()
		mueble.montar(m, sitio.surtido)
		cosas.add_child(mueble)
		muebles.append(mueble)
		if m.get("tele", false) and sitio.has("tele"):
			tele_salon = TELE_SALON.new()
			tele_salon.montar(sitio.tele, mueble, m.w)
			mueble.add_child(tele_salon)
		if m.tipo in ["cazachimenea", "cazahierro"]:
			poner_chimenea(mueble, m)
		if m.tipo in ["lamp", "nightstand", "cazalampara", "cazamesilla"] and not m.get("apagada", false):
			poner_lampara(mueble, m)   # (las apagadas, sin luz ni brillo: solo el dibujo)
		if Catalogo.MUEBLES.get(m.tipo, {}).has("luz"):
			poner_luz_de_color(mueble, m, Catalogo.MUEBLES[m.tipo].luz)
	if sitio.tipo == "armas":
		# el baúl de pruebas de la sala de pruebas (sala_armas.gd), arriba a la izquierda
		baul = ARRIMABLE.new()
		baul.montar("Baul", "res://assets/sprites/baul.png", MURO + 4 * Planta.CASILLA, MURO, 78.0, 36.0)
		cosas.add_child(baul)
	if sitio.tipo == "garaje":
		# el baúl del garaje del reto del día (garaje.gd), en el centro: lo que tengas guardado, por si te quedas sin nada
		baul = ARRIMABLE.new()
		baul.montar("Baul", "res://assets/sprites/baul.png", sitio.ancho / 2.0, sitio.alto / 2.0 - 36.0, 78.0, 36.0)
		cosas.add_child(baul)
	if sitio.tipo == "mantenimiento":
		ordenador = ORDENADOR.new()
		ordenador.montar(ORDENADOR_X, MURO)
		cosas.add_child(ordenador)
		baul = ARRIMABLE.new()
		baul.montar("Baul", "res://assets/sprites/baul.png", BAUL_X, MURO, 78.0, 36.0)
		cosas.add_child(baul)
		banco = ARRIMABLE.new()
		banco.montar("Banco", "res://assets/sprites/banco-trabajo.png", BANCO_X, MURO, 76.0, 36.0)
		cosas.add_child(banco)
		taquilla = ARRIMABLE.new()   # la de las skins de Johnny (tools/taquilla.py): al arrimarse, partida.abrir_taquilla
		taquilla.montar("Taquilla", "res://assets/sprites/taquilla.png", TAQUILLA_X, MURO, 56.0, 36.0)
		cosas.add_child(taquilla)
		# Los «!» de la sala: encima de lo que tiene un tutorial sin ver (Tutoriales.marca), para que el que empieza vaya a
		# abrirlo todo (en su primera partida no sale al pasillo hasta quitarlos: partida.falta_sala). La taquilla lo
		# lleva también con una skin sin ver (hasta que se abra: Skins.desbloquear); el del ordenador es el suyo
		# (mapa/ordenador.gd), que sale también con novedades dentro
		var marca_skin := marca_encima(taquilla, "res://assets/sprites/taquilla.png",
			func() -> bool: return Tutoriales.marca("taquilla") or Guardado.cargar().skins_nuevo)
		marcas_sala = [marca_skin, ordenador.marca,
			marca_encima(banco, "res://assets/sprites/banco-trabajo.png", Tutoriales.marca.bind("banco")),
			marca_encima(baul, "res://assets/sprites/baul.png",
				func() -> bool: return Tutoriales.marca("baul") or Guardado.cargar().baul_nuevo)]   # (y con algo recién comprado: 15 nov)
		# y encima de la puerta de los trasteros (la de la derecha: las viviendas), hasta entrar (partida.montar)
		if sitio.salidas.size() > 1 and puertas.size() > 1:
			var marca_trasteros := EXCLAMACION.new()
			marca_trasteros.name = "ExclamacionTrasteros"
			marca_trasteros.condicion = Tutoriales.marca.bind("trasteros")
			marca_trasteros.position = puertas[1].position + Vector2(2, -54)
			cosas.add_child(marca_trasteros)
			marcas_sala.append(marca_trasteros)
		# el corcho del despacho, colgado en la cara del muro de arriba (en su pie, como los escaparates de la galería,
		# para ordenarse con ella), con su borde de abajo a media pared
		var corcho := Node2D.new()
		corcho.name = "Corcho"
		corcho.position = Vector2(CORCHO_X, MURO + 1)
		var dibujo := Sprite2D.new()
		dibujo.texture = CORCHO
		dibujo.centered = false
		dibujo.scale = Vector2(2, 2)
		dibujo.position = Vector2(-CORCHO.get_width(), -28 - CORCHO.get_height() * 2)
		corcho.add_child(dibujo)
		cosas.add_child(corcho)
	if sitio.tipo == "viviendas":
		poner_viviendas()
	elif sitio.has("apt"):
		poner_hojas()


# Las puertas de dentro de los pisos, las tiendas y la sala de mantenimiento (puerta_bano.gd con "libre"): una en cada
# hueco entre habitaciones, cerrada hasta que alguien la abre. Menos en los cerrados con llave (el baño del superviviente
# y la cámara acorazada): esas las ponen supervivientes.gd y joyeria.gd
# Un «!» (exclamacion.gd) encima de un mueble de la sala, que se ve mientras "condicion" diga que sí
func marca_encima(mueble: Node2D, dibujo: String, condicion: Callable) -> Node2D:
	var marca := EXCLAMACION.new()
	marca.name = "Exclamacion"
	marca.condicion = condicion
	marca.position = Vector2(0, -load(dibujo).get_height() * 2.0 - 30.0)
	mueble.add_child(marca)
	return marca


# (19 dic, el dueño) si esa puerta de dentro es la ducha de aire: la del vestuario del laboratorio de la torre a la sala de producción
func es_ducha(d: Dictionary) -> bool:
	if sitio.get("tienda", "") != "laboratorio":
		return false
	var usos: Array = [sitio.apt.salas[d.a].uso, sitio.apt.salas[d.b].uso]
	return "esclusa" in usos and "tienda" in usos


func poner_hojas() -> void:
	var probadores := 0   # (cada probador, una de las tres cortinas, por orden: siempre la misma en el mismo sitio)
	for d in sitio.apt.puertas:
		if d.get("cerrada", false):
			continue
		var hoja: PUERTA_BANO = DUCHA_AIRE.new() if es_ducha(d) else PUERTA_BANO.new()
		hoja.libre = true
		if sitio.tipo in ZONAS_SEGURAS:
			hoja.madera = PUERTA_BANO.MADERA_LIMPIA
		if sitio.tipo == "mantenimiento" and d.get("a", -1) == 2:
			hoja.madera = PUERTA_BANO.METAL   # (la del despacho al taller: la metálica)
			hoja.al_reves = true   # (y se abre hacia el despacho: abierta hacia el taller, se quedaba de pie junto al banco)
		# los probadores de la tienda de ropa (pared alta): una cortina en vez de puerta (puerta_bano.gd)
		if sube > TABIQUE.SUBE and d.fondo == 1 and "probadores" in [sitio.apt.salas[d.a].uso, sitio.apt.salas[d.b].uso]:
			hoja.cortina = true
			hoja.cortina_n = probadores % PUERTA_BANO.CORTINAS.size()
			probadores += 1
		# la tienda de ropa (18 nov, el dueño): la puerta del aseo, de las metálicas del juego, y la del almacén (a la sala de venta), la de los
		# trasteros pero metalizada
		if sube > TABIQUE.SUBE and sitio.get("tienda", "") == "ropa" and not hoja.cortina:
			var usos: Array = [sitio.apt.salas[d.a].uso, sitio.apt.salas[d.b].uso]
			if "bano" in usos:
				hoja.madera = PUERTA_BANO.METAL_ROPA   # (destrozada; la de mantenimiento, METAL, sigue igual)
				hoja.metalizada = true
			elif "almacen" in usos:
				hoja.madera = PUERTA_BANO.TRASTERO_METALIZADA
				hoja.metalizada = true
		# (20 nov, el dueño) el aseo y el almacén de la ferretería, iguales que los de la ropa: sus puertas, las mismas (y, desde el
		# 24 nov, los de la farmacia, con la rebotica en el sitio del taller; y el 25, los del supermercado, con la cámara; y el 26, los de la electrónica, con las taquillas; y el 28, los del restaurante, con la cocina y la cámara; y el 29, el aseo de la joyería)
		if sitio.get("tienda", "") in ["ferreteria", "farmacia", "supermercado", "electronica", "restaurante", "joyeria"]:
			var usos_f: Array = [sitio.apt.salas[d.a].uso, sitio.apt.salas[d.b].uso]
			if "bano" in usos_f:
				hoja.madera = PUERTA_BANO.METAL_ROPA
				hoja.metalizada = true
			# (24 nov, el dueño) y la del taller a la sala de venta, la misma que la del almacén
			# (28 nov, el dueño: la de la cocina del restaurante al comedor, no: de madera, la de siempre, MADERA_SUCIA)
			# (1 dic, el dueño) y la de la trastienda de la joyería
			elif ("almacen" in usos_f or "taller" in usos_f or "rebotica" in usos_f or "camara" in usos_f or "taquillas" in usos_f
					or "trastienda" in usos_f) and "tienda" in usos_f:
				hoja.madera = PUERTA_BANO.TRASTERO_METALIZADA
				hoja.metalizada = true
			# (28 nov, el dueño) y la de la cocina a la cámara del restaurante, que ya no da al comedor: la misma
			elif "camara" in usos_f and "cocina" in usos_f:
				hoja.madera = PUERTA_BANO.TRASTERO_METALIZADA
				hoja.metalizada = true
		# (16 dic, el dueño) las del laboratorio de la torre, todas de acero: la metálica de la sala de mantenimiento
		# (y las del animalario y el invernadero)
		if sitio.get("tienda", "") in ["laboratorio", "animalario", "invernadero", "morgue", "dormitorios", "quirofano", "servidores", "vertedero", "rrhh"]:
			hoja.madera = PUERTA_BANO.METAL_LAB   # (con su hoja abierta de frente también de acero)
			hoja.metalizada = true
		hoja.alargar((sube - TABIQUE.SUBE) * 16)   # con la pared alta, la puerta también: 16 píxeles del dibujo por casilla más
		# (28 nov, el dueño) la del almacén de la electrónica inundada, atascada por el cortocircuito hasta cortar la luz (atasco.gd):
		# mientras, no es libre (no la abre nadie y la navegación no cuenta con ella) y no deja ver lo de dentro
		if d.get("atascada", false):
			hoja.libre = false
			d.abierta = false
		hoja.montar(d)
		cosas.add_child(hoja)
		hojas.append(hoja)
		ATASCO.poner(hoja, sitio)


# Las viviendas de los supervivientes (viviendas.gd). Las de quien aún no
# está rescatado, cerradas (con su hoja, que no deja pasar ni ver lo de dentro: la niebla sigue); las de los rescatados,
# abiertas y ya descubiertas. Se mira el guardado cada vez que se monta
func poner_viviendas() -> void:
	var rescatados: Array = Guardado.cargar().rescatados
	var descubiertas: Dictionary = sitio.get_or_add("vistas", {})
	descubiertas[0] = true   # el pasillo
	for d in sitio.apt.puertas:
		d.cerrada = d.vecino not in rescatados
		var hoja := PUERTA_BANO.new()
		hoja.trastero = true   # la puerta de un trastero: azul lisa, con el pomo de metal
		if d.cerrada:
			hoja.montar(d)
			descubiertas.erase(d.a)
		else:
			# la de un rescatado, abierta de par en par (libre y ya abierta: no choca ni tapa la luz)
			hoja.libre = true
			d.abierta = true
			hoja.montar(d)
			descubiertas[d.a] = true
		cosas.add_child(hoja)
	# el cartel de «TRASTEROS», en la pared de arriba, nada más entrar (en el pie de la cara del muro, para ordenarse con ella)
	var cartel := CARTEL_TRASTEROS.new()
	cartel.position = Vector2((Viviendas.BORDE + Viviendas.CARTEL) * CASILLA, Viviendas.PASILLO_F * CASILLA + 1)
	cosas.add_child(cartel)


# Las lámparas de pie y las mesillas (con su lamparita) dan luz de verdad; algunas fallan, como los apliques, y las
# lamparitas de las mesillas siempre (la casa lleva días sin que nadie la arregle). En los apartamentos (los pisos y la
# habitación de cada jefe), todas las que están encendidas: la instalación eléctrica está fallando. Cada una a su aire: la
# semilla sale de su sitio, así que dos lámparas no fallan a la vez.
# Su propia sombra se quita: la luz sale de dentro de su hueco y lo dejaría todo a oscuras.
func poner_lampara(mueble: Node2D, m: Dictionary) -> void:
	mueble.get_node("Sombra").free()
	var luz := LAMPARA.instantiate()
	luz.semilla = fposmod(sin(m.x * 12.9898 + m.y * 78.233) * 43758.5453, 1.0)
	var apartamento: bool = sitio.tipo in ["apartamento", "jefe"] and sitio.get("tienda", "") == ""
	luz.parpadea = apartamento or m.tipo == "nightstand" or luz.semilla < 0.2
	luz.alto = {"lamp": 72.0, "cazalampara": 102.0, "cazamesilla": 78.0}.get(m.tipo, 56.0)   # (la de astas del cazador, más alta)
	luz.radio = 150.0 if m.tipo == "nightstand" else 210.0
	luz.mapa = self
	luz.zona = m.zona
	if sitio.has("apt"):   # en un apartamento, solo alumbra su habitación (y las tapas de los muros)
		luz.get_node("LuzCosas").range_item_cull_mask = Luz.CAPA_COSAS | Luz.capa_sala(m.zona)
	mueble.add_child(luz)


# La luz de los faroles colgados en la pared de arriba de una sala (PANELES_TIENDA, "mueble-cazafarol": los del baño y el pasillo del cazador), que
# parpadea de vez en cuando, como todas las de los apartamentos
func poner_faroles() -> void:
	if not sitio.has("apt") or sitio.apt.get("especial", "") == "":
		return
	for s in sitio.apt.salas:
		for p in PANELES_TIENDA.get("%s-%s" % [s.uso, sitio.apt.especial], {}).get(sitio.apt.entrada.lado, []):
			if p[0] != "mueble-cazafarol":
				continue
			var luz := LAMPARA.instantiate()
			luz.name = "Farol"   # no-tr
			luz.position = Vector2((s.c0 + p[1]) * CASILLA, s.f0 * CASILLA + 1.0)
			luz.semilla = fposmod(sin(luz.position.x * 12.9898 + luz.position.y * 78.233) * 43758.5453, 1.0)
			luz.parpadea = true
			luz.alto = 80.0 - 2.0 * p[3]   # (en la llama)
			luz.radio = 330.0 if s.uso == "pasillo" else 240.0   # (que llegue a las esquinas)
			luz.suelo = Vector2(0, 46)   # (por delante del lavabo, para que no lo deje todo en sombra)
			luz.mapa = self
			luz.zona = s.id
			luz.get_node("LuzCosas").range_item_cull_mask = Luz.CAPA_COSAS | Luz.capa_sala(s.id)
			cosas.add_child(luz, true)   # (con su nombre, aunque haya varios: Farol, Farol2...)


# El fuego de la chimenea del cazador (chimenea.gd) y su luz naranja, que llena el salón: una lámpara sin bombilla, delante del poyete
# (sin la sombra de la chimenea, que la dejaría a oscuras, como en las lámparas). La cocina de hierro, igual, pero sin llamas: su fuego
# va en el dibujo (mueble-cazahierro-luz.png)
func poner_chimenea(mueble: Node2D, m: Dictionary) -> void:
	mueble.get_node("Sombra").free()
	var luz := LAMPARA.instantiate()
	luz.alto = 60.0
	luz.radio = 300.0
	luz.suelo = Vector2(0, 24)
	luz.mapa = self
	luz.zona = m.zona
	luz.get_node("LuzCosas").range_item_cull_mask = Luz.CAPA_COSAS | Luz.capa_sala(m.zona)
	mueble.add_child(luz)
	luz.get_node("Bombilla").visible = false
	for nombre in ["LuzSuelo", "LuzCosas"]:   # no-tr (nombres de nodo)
		luz.get_node(nombre).color = Color(1.0, 0.62, 0.3)
	if m.tipo == "cazahierro":
		luz.radio = 250.0
		return
	var fuego := CHIMENEA.new()
	fuego.name = "Fuego"   # no-tr
	fuego.luz = luz
	fuego.mapa = self
	fuego.zona = m.zona
	mueble.add_child(fuego)


# (27 nov, el dueño) La luz de color que echan en el suelo de delante los muebles que lucen (Catalogo.MUEBLES "luz": los puestos de la sala
# de juegos de la electrónica, con sus torres y pantallas encendidas), como la de los neones: una lámpara sin bombilla ni polvo, floja,
# sin sombras (son muchas juntas; en la web pesan) y que solo alumbra su habitación
func poner_luz_de_color(mueble: Node2D, m: Dictionary, color: Color) -> void:
	var luz := LAMPARA.instantiate()
	luz.semilla = fposmod(sin(m.x * 12.9898 + m.y * 78.233) * 43758.5453, 1.0)
	luz.alto = 90.0
	luz.radio = 140.0
	luz.fuerza = 0.5
	luz.suelo = Vector2(0, 12)
	luz.mapa = self
	luz.zona = m.zona
	if sitio.has("apt"):
		luz.get_node("LuzCosas").range_item_cull_mask = Luz.CAPA_COSAS | Luz.capa_sala(m.zona)
	mueble.add_child(luz)
	luz.get_node("Bombilla").visible = false
	luz.get_node("Polvo").visible = false
	luz.get_node("LuzSuelo").shadow_enabled = false
	for nombre in ["LuzSuelo", "LuzCosas"]:   # no-tr (nombres de nodo)
		luz.get_node(nombre).color = color


# Los apliques de la pared de arriba del pasillo (planta.gd): su dibujo y su luz. El nodo va en el pie de la
# cara del muro, para ordenarse con ella; el charco de luz cae 60 unidades más abajo, en el suelo.
func poner_apliques() -> void:
	for a in sitio.get("apliques", []):
		var luz := LAMPARA.instantiate()
		luz.position = Vector2(a.x, MURO + 1)
		luz.semilla = a.semilla
		luz.parpadea = a.parpadea
		luz.alto = 78.0   # (subidos el 8 nov, como pidió el dueño: antes, a 38)
		luz.suelo = Vector2(0, 60)
		# si el centro de la luz cae dentro de un mueble, su sombra lo dejaría todo a oscuras: más abajo
		for m in muebles:
			var hueco := Rect2(m.datos.x - m.datos.w / 2.0, m.datos.y - m.datos.h / 2.0, m.datos.w, m.datos.h)
			if hueco.grow(4.0).has_point(luz.position + luz.suelo):
				luz.suelo.y = hueco.end.y + 8.0 - luz.position.y
		var dibujo := Sprite2D.new()
		dibujo.texture = APLIQUE
		dibujo.scale = Vector2(2, 2)
		dibujo.position = Vector2(0, -76)
		luz.add_child(dibujo)
		luz.move_child(dibujo, 0)
		cosas.add_child(luz)


# Las dos líneas de neón de la pared de arriba del pasillo de Torre Velaria (neon_torre.gd; 6 dic, el dueño), que hacen de
# lámparas: de punta a punta, y la de abajo sin pasar por las puertas ni el ascensor
const NEON_TORRE := preload("res://scripts/mapa/neon_torre.gd")
# (20 dic, el dueño) las estancias con los tubos de luz roja, por el tipo de sala: la de las colonias del animalario, como las
# salas de verdad de las ratas topo
const LUZ_ROJA := {"animalario": ["tienda"]}
func poner_neon_torre() -> void:
	if LUZ_ROJA.has(sitio.get("tienda", "")):
		poner_neon_por_estancias()
		return
	var neon := NEON_TORRE.new()
	# (19 dic, el dueño: la alarma del pasillo, también con su sirena; y la de la Sala de especímenes)
	neon.suena = sitio.tipo == "pasillo" or sitio.get("tienda", "") == "especimenes"
	neon.position = Vector2(0, MURO + 1)
	neon.desde = MURO
	neon.hasta = sitio.ancho - MURO
	for s in sitio.salidas:
		if s.dir == "arriba":
			neon.huecos.append([s.en - 50.0, s.en + 50.0] if s.tipo == "ascensor" else [s.en - 38.0, s.en + 38.0])
			if sitio.get("tienda", "") != "":
				continue
			if s.tipo == "ascensor":   # (y las alarmas, arriba en la pared blanca: a los lados del ascensor
				neon.alarmas.append_array([s.en - 56.0, s.en + 56.0])
			else:   # y en medio de la pared blanca de la derecha de cada puerta, entre su marco y la cristalera de al lado,
				# encima del lector de tarjetas, puerta.gd; no en la de la sala de mantenimiento, que ahí, en el mismo sitio, tiene
				# su placa)
				var hasta: float = sitio.ancho - MURO
				for e in sitio.get("escaparates", []):
					if e.x > s.en:
						hasta = minf(hasta, e.x - Planta.CRISTALERA / 2.0)
				if s.get("placa", "") == "llave":
					for p in puertas:
						if p.indice == sitio.salidas.find(s):
							p.placa_centro = roundf((s.en + 36.0 + hasta) / 4.0) * 2.0 - s.en
							p.queue_redraw()
				else:
					neon.alarmas.append(roundf((s.en + 30.0 + hasta) / 4.0) * 2.0)
					# (y el cartel con el símbolo de la sala, en medio de la pared blanca de la izquierda, entre la cristalera y
					# el marco, donde estaba la fuente de agua: puerta.gd, cartel_centro; 9 dic, el dueño)
					var desde := float(MURO)
					for e in sitio.get("escaparates", []):
						if e.x < s.en:
							desde = maxf(desde, e.x + Planta.CRISTALERA / 2.0)
					for p in puertas:
						if p.indice == sitio.salidas.find(s):
							p.cartel_centro = roundf((desde + s.en - 30.0) / 4.0) * 2.0 - s.en
							p.queue_redraw()
	if sitio.get("tienda", "") == "especimenes":
		for x in PELIGROS.especimenes.ALARMAS[sitio.apt.entrada.lado]:
			neon.alarmas.append(roundf((MURO + x * CASILLA) / 2.0) * 2.0)
	if sitio.get("tienda", "") == "laboratorio":   # (las del laboratorio, en marcha siempre, como las del pasillo)
		for s in sitio.apt.salas:
			if s.f0 <= Tienda.BORDE:
				neon.alarmas.append_array(alarmas_laboratorio(s))
	capas_de_alarmas(neon)
	cosas.add_child(neon)


# En la sala que tiene estancias con luz roja (LUZ_ROJA), los tubos de la pared de arriba no van seguidos de punta a punta: cada
# estancia lleva los suyos, de su color
func poner_neon_por_estancias() -> void:
	for s in sitio.apt.salas:
		if s.f0 > Tienda.BORDE:
			continue   # (las de abajo: poner_neon_tabiques)
		var neon := NEON_TORRE.new()
		neon.rojo = s.uso in LUZ_ROJA[sitio.tienda]
		neon.position = Vector2(0, MURO + 1)
		neon.desde = s.c0 * CASILLA
		neon.hasta = (s.c0 + s.ancho) * CASILLA
		for salida in sitio.salidas:
			if salida.dir == "arriba":
				neon.huecos.append([salida.en - 38.0, salida.en + 38.0])
		if sitio.tienda == "animalario":   # (sus luces de alarma, apagadas hasta el fallo de seguridad, terrario_reina.gd)
			alarmas_animalario(neon, s)
			capas_de_alarmas(neon)
		cosas.add_child(neon)


# La pared de una sala va en la capa de luz de esa sala (separar_salas): para que la luz roja de sus alarmas la tiña, como la del
# pasillo, tiene que alumbrar esa capa
func capas_de_alarmas(neon: Node2D) -> void:
	for x in neon.alarmas:
		var sala := zona_en(to_global(neon.position + Vector2(x, 20)))
		if sala >= 0:
			neon.capas_alarma[x] = Luz.capa_sala(sala)


# Dónde van las luces de alarma de una estancia del laboratorio (personal_laboratorio.gd, ALARMAS), en unidades
func alarmas_laboratorio(s: Dictionary) -> Array:
	return PELIGROS.personal.ALARMAS[sitio.apt.entrada.lado].get(s.uso, []).map(func(x): return roundf((s.c0 + x) * CASILLA / 2.0) * 2.0)


# Y las de cada estancia del animalario, en los huecos entre sus muebles: apagadas hasta el fallo de seguridad (terrario_reina.gd)
func alarmas_animalario(neon: Node2D, s: Dictionary) -> void:
	neon.alarmas = PELIGROS.terrario.ALARMAS[sitio.apt.entrada.lado].get(s.uso, []).map(func(x): return roundf((s.c0 + x) * CASILLA / 2.0) * 2.0)
	neon.alarma = false


# (9 dic, el dueño) los mismos tubos en la pared de arriba de las estancias del laboratorio de la torre que no dan al muro de fuera
# (tienen un tabique encima: Tienda.PLANOS "laboratorio"), de punta a punta de su pared, sin tapar sus puertas
func poner_neon_tabiques() -> void:
	if not sitio.has("apt") or sitio.apt.salas.size() < 2:
		return
	for s in sitio.apt.salas:
		if s.f0 <= Tienda.BORDE:
			continue
		var neon := NEON_TORRE.new()
		if sitio.get("tienda", "") == "laboratorio":
			neon.alarmas = alarmas_laboratorio(s)
		neon.rojo = s.uso in LUZ_ROJA.get(sitio.tienda, [])
		if sitio.get("tienda", "") == "animalario":
			alarmas_animalario(neon, s)
		neon.position = Vector2(0, s.f0 * CASILLA + 1)
		neon.desde = s.c0 * CASILLA
		neon.hasta = (s.c0 + s.ancho) * CASILLA
		for p in s.puertas:
			if p.ancho > 1 and p.f == s.f0 - 1:   # (las puertas de ese tabique)
				var en: float = (p.c + p.ancho / 2.0) * CASILLA
				if es_ducha(p):   # (la ducha de aire: su marco llega hasta arriba, así que tampoco pasa por delante el tubo de arriba)
					var medio: float = DUCHA_AIRE.MEDIO_MARCO + 2.0
					neon.huecos.append([en - medio, en + medio])
					neon.huecos_arriba.append([en - medio, en + medio])
				else:
					neon.huecos.append([en - 38.0, en + 38.0])
		capas_de_alarmas(neon)
		cosas.add_child(neon)


# Los tres neones de la galería del centro comercial (neon_galeria.gd), que hacen de lámparas: en medio de los tres huecos
# de la pared de arriba que eligió el dueño (17 nov): de la pared de la izquierda al escaparate izquierdo de la primera
# tienda (el casete), del escaparate derecho de esa tienda al ascensor (el radiocasete) y del ascensor al escaparate
# izquierdo de la segunda tienda (el tocadiscos). Los escaparates no salen en todas las plantas, pero su sitio se deja
# libre siempre (Planta.ESCAPARATE_A, ESCAPARATE_MEDIO)
const NEON_GALERIA := preload("res://scripts/mapa/neon_galeria.gd")
const ASCENSOR_MEDIO := 48.0   # la mitad del ancho del ascensor del centro comercial, con su marco
func poner_neones_galeria() -> void:
	var de_arriba: Array = sitio.salidas.filter(func(s): return s.dir == "arriba" and s.tipo == "puerta")
	var ascensor: Array = sitio.salidas.filter(func(s): return s.dir == "arriba" and s.tipo == "ascensor")
	if de_arriba.size() < 2 or ascensor.is_empty():
		return
	de_arriba.sort_custom(func(p, q): return p.en < q.en)
	var puertas: Array = de_arriba.map(func(s): return float(s.en))
	# (cada tienda, con la distancia de sus escaparates: los del súper van más separados)
	var esc: Array = de_arriba.map(func(s): return Planta.escaparate_a(s.get("neon", "")) + Planta.ESCAPARATE_MEDIO)
	var asc := float(ascensor[0].en)
	var huecos := [[MURO, puertas[0] - esc[0], "casete", Color("#e070ff")],
		[puertas[0] + esc[0], asc - ASCENSOR_MEDIO, "radiocasete", Color("#9c8cff")],
		[asc + ASCENSOR_MEDIO, puertas[1] - esc[1], "tocadiscos", Color("#c878ff")]]
	# las palmeras de la pared de arriba (catalogo.gd, "galeria"; su casilla cuenta desde la esquina del suelo, que está
	# en MURO) también ocupan sitio: si una cae en un hueco, el neón va en el trozo más grande que le deja libre
	for c in Catalogo.SALAS.galeria.colocados.abajo:
		if c.size() > 2:   # (solo los de la pared de arriba)
			continue
		var medio: float = Catalogo.MUEBLES[c[0]].len / 2.0
		var x: float = MURO + c[1] * CASILLA
		for h in huecos:
			if x + medio > h[0] and x - medio < h[1]:
				if (x - medio) - h[0] >= h[1] - (x + medio):
					h[1] = x - medio
				else:
					h[0] = x + medio
	for i in huecos.size():
		var h: Array = huecos[i]
		var neon := NEON_GALERIA.new()
		neon.nombre = h[2]
		neon.color = h[3]
		neon.semilla = fposmod(float(sitio.get("surtido", 0)) * 0.001 + i * 0.37, 1.0)
		neon.position = Vector2(roundf((h[0] + h[1]) / 4.0) * 2.0, MURO + 1)
		cosas.add_child(neon)


# Los peligros de una tienda (peligros.gd): el frío de la cámara, el fuego de la cocina y el agua con corriente; y
# la porquería de la habitación del Glotón, las mancuernas del gimnasio del Gymbro, los cubos de la portera y el borde
# en llamas de la habitación del jefe de bomberos.
# Van en el suelo, por debajo de los personajes (lo que va en la pared, el cuadro y el cable, lo ponen ellos en cosas)
func poner_peligros() -> void:
	for d in sitio.get("peligros", []):
		var nodo: Node2D = PELIGROS[d.tipo].new()
		nodo.montar(d, self)
		add_child(nodo)
		peligros.append(nodo)


# Las tiendas que tienen un neón dentro de cada escaparate, por detrás del cristal (neon_galeria.gd; 17 nov, el dueño): el
# escaparate vacío, partido en el fondo (debajo del neón) y los reflejos del cristal (encima): escaparate-<tipo>-fondo.png y
# escaparate-<tipo>-cristal.png, de tools/escaparate_farmacia.py. El neón de la izquierda y el de la derecha, cada uno con su
# dibujo (neon-<nombre>.png: tools/neones_galeria.py), el color de su luz y la altura de su medio (para que quede en medio
# del cristal, a píxel justo con el escaparate). Parpadean de vez en cuando, sin chispas (detrás del cristal no saldrían)
const ESCAPARATES_NEON := {"farmacia": [["farmacia-cruz", Color("#3dff7a"), 51.0],
	["farmacia-botella", Color("#4dff6a"), 49.0]],
	# la ferretería (17 nov, el dueño): a la izquierda, un panel de herramientas (dibujo fijo: panel-herramientas.png, sin color
	# ni parpadeo) y, a la derecha, un neón de herramientas; los dos con la verja por delante (escaparate-verja: verja-escaparate.png)
	# la tienda de electrónica (17 nov, el dueño): el ordenador rosa a la izquierda y el mando de consola de colores a la derecha
	"electronica": [["electronica-ordenador", Color("#ff4fd0"), 50.0], ["electronica-mando", Color("#a9b8ff"), 50.0]],
	# el restaurante (17 nov, el dueño): la hamburguesa a la izquierda y el trozo de pizza a la derecha
	"restaurante": [["restaurante-hamburguesa", Color("#ffb42e"), 50.0], ["restaurante-pizza", Color("#ffb42e"), 50.0]],
	# la tienda de ropa (17 nov, el dueño): las compras (bolsa, caja, bolso y tacón) a la izquierda y la etiqueta SALE a la derecha
	"ropa": [["ropa-compras", Color("#ff3df0"), 50.0], ["ropa-sale", Color("#3dc8ff"), 50.0]],
	# la joyería (17 nov, el dueño): el diamante en neón blanco a la izquierda y los lingotes en neón amarillo dorado a la derecha
	"joyeria": [["joyeria-diamante", Color("#dcecff"), 50.0], ["joyeria-lingotes", Color("#ffc21e"), 50.0]],
	"ferreteria": [["panel-herramientas", Color.TRANSPARENT, 50.0],
	["ferreteria-herramientas", Color("#9fd8ff"), 50.0]]}
# Los escaparates de las tiendas, en la pared de arriba de la galería (planta.gd): el dibujo apoyado encima del
# rodapié y, a veces, un salpicón o unas huellas de sangre en el cristal. Van en el pie de la cara del muro, como
# los apliques, para ordenarse con ella.
func poner_escaparates() -> void:
	for e in sitio.get("escaparates", []):
		var su_puerta: Array = sitio.salidas.filter(func(s): return s.dir == "arriba" and s.get("neon", "") == e.tienda)
		var a_la_derecha: bool = not su_puerta.is_empty() and e.x > su_puerta[0].en
		if ESCAPARATES_NEON.has(e.tienda):
			# (la farmacia: el escaparate vacío con un neón dentro: el fondo, el neón y, encima, los reflejos del cristal)
			var cual: Array = ESCAPARATES_NEON[e.tienda][1 if a_la_derecha else 0]
			var vitrina := Node2D.new()
			vitrina.position = Vector2(e.x, MURO + 1)
			var capas := []
			for parte in ["fondo", "cristal"]:   # no-tr (nombres de archivo)
				var capa := Sprite2D.new()
				capa.texture = load("res://assets/sprites/escaparate-%s-%s.png" % [e.tienda, parte])
				capa.centered = false
				capa.scale = Vector2(2, 2)
				var tam := capa.texture.get_size()
				capa.position = Vector2(-tam.x, -9 - tam.y * 2)   # el pie, 4 píxeles por encima del suelo (el rodapié)
				capas.append(capa)
			vitrina.add_child(capas[0])
			if cual[1].a == 0.0:
				# (un dibujo fijo, sin luz: el panel de herramientas de la ferretería, centrado en el cristal)
				var fijo := Sprite2D.new()
				fijo.texture = load("res://assets/sprites/%s.png" % cual[0])
				fijo.scale = Vector2(2, 2)
				fijo.position = Vector2(0, -cual[2])
				vitrina.add_child(fijo)
			else:
				var neon := NEON_GALERIA.new()
				neon.nombre = cual[0]
				neon.color = cual[1]
				neon.medio = cual[2]
				neon.halo = false
				neon.tramo = 7.0   # (fallan menos que los de la pared: de vez en cuando, como el letrero del súper)
				neon.semilla = fposmod(float(sitio.get("surtido", 0)) * 0.001 + e.x * 0.0137, 1.0)
				vitrina.add_child(neon)
			vitrina.add_child(capas[1])
			if e.tienda == "ferreteria" and not a_la_derecha:   # (la verja, por delante de todo, del tamaño del escaparate; solo en el del panel: en el del neón no se apreciaba)
				var verja := Sprite2D.new()
				verja.texture = load("res://assets/sprites/verja-escaparate.png")
				verja.centered = false
				verja.scale = Vector2(2, 2)
				verja.position = Vector2(-44, -9 - 37 * 2)
				vitrina.add_child(verja)
			cosas.add_child(vitrina)
			continue
		var nodo := Node2D.new()
		nodo.position = Vector2(e.x, MURO + 1)
		var dibujo := Sprite2D.new()
		# (la tienda que tiene un escaparate distinto a cada lado, como el súper, bebidas y comida: el de la derecha de su
		# puerta es escaparate-<tipo>-derecha)
		var ruta := "res://assets/sprites/escaparate-%s.png" % e.tienda
		var derecha := "res://assets/sprites/escaparate-%s-derecha.png" % e.tienda
		if ResourceLoader.exists(derecha) and a_la_derecha:
			ruta = derecha
		dibujo.texture = load(ruta)
		dibujo.centered = false
		dibujo.scale = Vector2(2, 2)
		var t := dibujo.texture.get_size()
		# el pie, 4 píxeles por encima del suelo (el rodapié); las cristaleras de la torre, más arriba (planta.gd, "pie")
		dibujo.position = Vector2(-t.x, -e.get("pie", 9.0) - t.y * 2)
		nodo.add_child(dibujo)
		if not limpio and dado_restos.randf() < 0.6:
			var mancha := Sprite2D.new()
			mancha.texture = load("res://assets/sprites/resto-%s.png" % ["salpicon", "huellas"][dado_restos.randi() % 2])
			mancha.scale = Vector2(2, 2)
			mancha.flip_h = dado_restos.randf() < 0.5
			mancha.position = dibujo.position + Vector2(dado_restos.randf_range(0.25, 0.75) * t.x * 2, t.y * 0.8)
			nodo.add_child(mancha)
		cosas.add_child(nodo)


# M95: lo que va colgado en la pared de arriba del pasillo de los Apartamentos (planta.gd, "colgados"): los cuadros
# y, en la planta baja, la manguera de incendios y el extintor (de GPT: tools/pasillo_gpt.py). Cada uno con su medio a
# "alto" unidades por encima del suelo y una sombra suave en la pared, como el cartel de MANTENIMIENTO. Van en el pie
# de la cara del muro, como los apliques, para ordenarse con ella.
func poner_colgados() -> void:
	for c in sitio.get("colgados", []):
		var nodo := Node2D.new()
		nodo.position = Vector2(c.x, MURO + 1)
		var textura: Texture2D = load("res://assets/sprites/%s.png" % c.dibujo)
		var sombra := Sprite2D.new()
		sombra.texture = textura
		sombra.scale = Vector2(2, 2)
		sombra.position = Vector2(2, 2 - c.alto)
		sombra.modulate = Color(0, 0, 0, 0.25)
		nodo.add_child(sombra)
		var dibujo := Sprite2D.new()
		dibujo.texture = textura
		dibujo.scale = Vector2(2, 2)
		dibujo.position = Vector2(0, -c.alto)
		nodo.add_child(dibujo)
		cosas.add_child(nodo)


# Las salas de la tienda que están destrozadas (Tienda.TIPOS "destrozada": las que ya se han rehecho; vacío = toda la tienda como siempre)
# Un trozo del suelo de una sala (en píxeles del dibujo, como el lienzo): su dibujo repetido o, si lleva varios para mezclar
# (MEZCLA_TIENDA), a cuadros de TROZO_SUELO, cada uno del que le toque, siempre el mismo
func pintar_suelo(lienzo: CanvasItem, sala: int, trozo: Rect2, desfase: Vector2) -> void:
	var suelos: Array = estilos[sala].get("suelos", [])
	if suelos.is_empty():
		lienzo.draw_texture_rect_region(estilos[sala].suelo, trozo, Rect2(trozo.position + desfase, trozo.size))
		return
	var t := float(TROZO_SUELO)
	for by in range(floori(trozo.position.y / t), ceili(trozo.end.y / t)):
		for bx in range(floori(trozo.position.x / t), ceili(trozo.end.x / t)):
			var parte := trozo.intersection(Rect2(bx * t, by * t, t, t))
			if parte.has_area():
				lienzo.draw_texture_rect_region(CARA.elegir(suelos, bx, by), parte, Rect2(parte.position + desfase, parte.size))


func destrozadas() -> Array:
	return Tienda.TIPOS.get(sitio.get("tienda", ""), {}).get("destrozada", [])


# Las salas de la tienda sin nada encima (Tienda.TIPOS "despejadas": "suelo", sin restos, charcos de sangre ni la capa de suciedad; "pared", sin
# restos ni sangre en la pared), mientras se rehacen (la ferretería, 20 nov, el dueño)
func despejada(sala: int, donde: String) -> bool:
	if not sitio.has("apt") or sala < 0 or sala >= sitio.apt.salas.size():
		return false
	return sitio.apt.salas[sala].uso in Tienda.TIPOS.get(sitio.get("tienda", ""), {}).get("despejadas", {}).get(donde, [])


func sala_destrozada(sala: int) -> bool:
	if not sitio.has("apt"):
		return false   # (los sitios que no son apartamentos, como la sala de pruebas, no tienen salas)
	return sala >= 0 and sala < sitio.apt.salas.size() and sitio.apt.salas[sala].uso in destrozadas()


# La sangre de las paredes de las salas destrozadas (sangre-pared-N, de tools/sangre_pared.py: los charcos de los apartamentos, con
# regueros): una cada poco, sin repetir dibujo seguido, a alturas distintas
func sangre_de_pared(ancho: float) -> Array:
	var lista := []
	var tramos := maxi(1, floori(ancho / 100.0))   # (los tramos estrechos, como los de los lados de una puerta, uno)
	var anterior := -1
	for i in tramos:
		if dado_restos.randf() > 0.85:
			continue
		var tramo: float = minf(50.0, ancho / 2.0)   # en píxeles del dibujo
		var cabe := []
		for k in range(1, 13):
			if load("res://assets/sprites/sangre-pared-%d.png" % k).get_width() <= tramo - 2.0 and k != anterior:
				cabe.append(k)
		if cabe.is_empty():
			continue
		var n: int = cabe[dado_restos.randi() % cabe.size()]
		anterior = n
		var t: Texture2D = load("res://assets/sprites/sangre-pared-%d.png" % n)
		var x := i * tramo + dado_restos.randf_range(0.0, maxf(0.0, tramo - t.get_width()))
		var y := -dado_restos.randf_range(t.get_height() + 6.0, 50.0)   # sin pisar el rodapié ni la moldura
		lista.append({"dibujo": t, "x": floorf(x), "y": floorf(y)})
	return lista


# Los restos sueltos del suelo de una tienda o de la galería: en casillas de suelo rodeadas de suelo (para que no
# se monten en un muro), con giro y volteo al azar
func preparar_restos() -> void:
	var libres := []
	for f in range(1, filas - 1):
		for c in range(1, cols - 1):
			if dueno[f * cols + c] >= 0 and not (es_muro(c - 1, f) or es_muro(c + 1, f) or es_muro(c, f - 1) or es_muro(c, f + 1)) 					and not sala_destrozada(dueno[f * cols + c]) and not despejada(dueno[f * cols + c], "suelo"):   # (las salas rehechas llevan su sangre: manchas_de_las_salas)
				libres.append(Vector2(c, f))
	if libres.is_empty():
		return
	var azotea: bool = sitio.get("estilo", "") == "azotea"
	if sitio.has("helipuerto"):   # en la azotea, nada encima del aro ni de la H, ni debajo de los aparatos
		var lejos := func(c: Vector2) -> bool:
			var pos := (c + Vector2(0.5, 0.5)) * CASILLA
			return pos.distance_to(sitio.helipuerto) > Planta.AZOTEA_ARO_LIBRE and Planta.lejos_de_muebles(sitio, pos, 16.0)
		libres = libres.filter(lejos)
	var cuantos := clampi(roundi(libres.size() * RESTOS_POR_CASILLA), 4, RESTOS_AZOTEA_MAX if azotea else 24)
	var lista: Array = RESTOS_AZOTEA if azotea else RESTOS_SUELO
	for i in cuantos:
		var casilla: Vector2 = libres[dado_restos.randi() % libres.size()]
		var nombre: String = lista[dado_restos.randi() % lista.size()]
		restos.append({"dibujo": load("res://assets/sprites/resto-%s.png" % nombre),
			"pos": (casilla + Vector2(0.5, 0.5)) * CASILLA + Vector2(dado_restos.randi_range(-4, 4), dado_restos.randi_range(-4, 4)) * 2.0,
			"giro": dado_restos.randi() % 4, "espejo": dado_restos.randf() < 0.5})


# L36: las manchas de sangre sueltas del suelo del pasillo de dentro de los pisos (de GPT: tools/manchas_gpt.py; antes
# iba una pintada en el suelo, que se repetía igual por todo el pasillo): de 6 a 8 en cada pasillo, distintas, en casillas al
# azar separadas entre sí, giradas de 90 en 90 grados y volteadas al azar, y solo donde caben enteras sobre su suelo. Cada una,
# con salpicones de gotas alrededor, lanzadas hacia fuera, como los de los tiros (Mancha.salpicon: cuadraditos, la gota gorda
# en cruz y la fina alargada). Se pintan con los restos (dibujar_fondo). Con su propio dado (de la semilla del sitio): al
# volver, siguen igual
const MANCHAS_PASILLO := 12   # sangre-suelo-1.png ... -12.png
const SALPICON_COLORES := [Color("#b8141a", 0.95), Color("#8a0d12", 0.95), Color("#d2302a", 0.9)]
func manchas_del_pasillo() -> void:
	for s in sitio.apt.salas:
		if s.uso == "pasillo" and s.get("tipo", "") in ["piso", "cazador"]:
			manchas_en_sala(s, 41, -1)
		elif s.get("tipo", "") == "cazador":   # (1 ene 2027, el dueño) el piso del cazador, entero: sus suelos no llevan sangre pintada
			manchas_en_sala(s, 41, -3)


# La sangre de las salas de una tienda que están destrozadas (Tienda.TIPOS "destrozada": el aseo, los probadores y el almacén de la
# tienda de ropa), la misma de los pasillos de los pisos (sangre-suelo-N, con sus salpicones), y nada más: más charcos cuantas más
# casillas tiene la sala
func manchas_de_las_salas() -> void:
	if not sitio.has("apt"):   # (la azotea, el vestíbulo, los pasillos de la torre...: sin salas que destrozar)
		return
	for s in sitio.apt.salas:
		if sala_destrozada(s.id) and not despejada(s.id, "suelo"):
			manchas_en_sala(s, 53, -2)


# Las manchas de sangre de una sala (cuantas = -1: de 6 a 8, como el pasillo de un piso; -2: según lo grande que sea la sala; -3: las
# del piso del cazador, menos, y donde se vean: ni debajo de un mueble ni en las tres últimas filas que tapa la pared de las de abajo)
func manchas_en_sala(s: Dictionary, semilla: int, cuantas: int) -> void:
	var dado := RandomNumberGenerator.new()
	dado.seed = int(sitio.get("surtido", 0)) + semilla + s.id
	var casillas := []
	var del_cazador := cuantas == -3
	var tapadas := 3 if del_cazador and s.f0 + s.fondo < filas - 3 else 0
	for f in range(s.f0, s.f0 + s.fondo - tapadas):
		for c in range(s.c0, s.c0 + s.ancho):
			if dueno[f * cols + c] == s.id:
				casillas.append(Vector2(c, f))
	var dibujos := range(1, MANCHAS_PASILLO + 1)
	var puestas := []
	if cuantas == -1:
		cuantas = dado.randi_range(6, 8)
	elif cuantas == -2:
		cuantas = clampi(roundi(casillas.size() / 20.0) + dado.randi_range(0, 1), 2, 7)
	elif del_cazador:
		cuantas = clampi(roundi(s.ancho * s.fondo / 50.0) + dado.randi_range(0, 1), 2, 7)
	var lejos := 5.0 if s.uso == "pasillo" else 3.5   # (las salas de las tiendas, más pequeñas: los charcos, más juntos)
	var estorbos := []
	if del_cazador:
		if s.uso != "bano":
			lejos = 5.0
		for m in sitio.muebles:   # (el hueco de cada mueble y lo que su dibujo tapa por encima)
			if m.zona == s.id:
				estorbos.append(Muebles.hueco(m).grow_individual(0, 40, 0, 0))
	for intento in 300:
		if puestas.size() >= cuantas or casillas.is_empty() or dibujos.is_empty():
			break
		var casilla: Vector2 = casillas[dado.randi() % casillas.size()]
		var i_dibujo := dado.randi() % dibujos.size()
		var textura: Texture2D = load("res://assets/sprites/sangre-suelo-%d.png" % dibujos[i_dibujo])
		var giro := dado.randi() % 4
		var espejo := dado.randf() < 0.5
		if puestas.any(func(p): return p.distance_to(casilla) < lejos):
			continue
		# entera sobre el suelo de la sala: ni encima de un tabique ni asomando a otra habitación
		var tam := textura.get_size() * 2.0
		if giro % 2 == 1:
			tam = Vector2(tam.y, tam.x)
		var pos := (casilla + Vector2(0.5, 0.5)) * CASILLA
		var hueco := Rect2(pos - tam / 2.0, tam)
		if estorbos.any(func(e): return e.intersects(hueco.grow(-6.0))):
			continue
		var cabe := true
		for f in range(floori(hueco.position.y / CASILLA), floori((hueco.end.y - 1.0) / CASILLA) + 1):
			for c in range(floori(hueco.position.x / CASILLA), floori((hueco.end.x - 1.0) / CASILLA) + 1):
				if c < 0 or f < 0 or c >= cols or f >= filas or dueno[f * cols + c] != s.id:
					cabe = false
		if not cabe:
			continue
		puestas.append(casilla)
		dibujos.remove_at(i_dibujo)
		restos.append({"dibujo": textura, "pos": pos, "giro": giro, "espejo": espejo})
		salpicar_mancha(dado, pos, tam, s.id)


# Los salpicones de alrededor de una mancha del pasillo (manchas_del_pasillo): gotas que salen del borde hacia fuera, en
# cuadraditos de 2 unidades como las de Mancha.salpicon; la gorda, una cruz de 4 o 6, y la fina, un trazo de 1 a 5
# cuadraditos hacia donde iba. Solo las que caen en el suelo del pasillo ("sala")
func salpicar_mancha(dado: RandomNumberGenerator, pos: Vector2, tam: Vector2, sala: int) -> void:
	var celda := func(centro: Vector2, lado: float, color: Color) -> void:
		var c := floori(centro.x / CASILLA)
		var f := floori(centro.y / CASILLA)
		if c < 0 or f < 0 or c >= cols or f >= filas or dueno[f * cols + c] != sala:
			return
		salpicones.append([Rect2(((centro - Vector2(lado, lado) / 2.0) / 2.0).round() * 2.0, Vector2(lado, lado)), color])
	for k in dado.randi_range(12, 20):
		var dir := Vector2.from_angle(dado.randf() * TAU)
		var punto := pos + Vector2(dir.x * tam.x, dir.y * tam.y) * 0.4 + dir * dado.randf_range(4.0, 40.0)
		var color: Color = SALPICON_COLORES[dado.randi() % SALPICON_COLORES.size()]
		if dado.randf() < 0.3:
			var g := 4.0 if dado.randf() < 0.6 else 6.0
			celda.call(punto, g, color)
			celda.call(punto + Vector2(g / 2.0, 0), g - 2.0, color)
			celda.call(punto - Vector2(g / 2.0, 0), g - 2.0, color)
			celda.call(punto + dir * (g / 2.0 + 2.0), 2.0, color)
		else:
			var pasos := dado.randi_range(1, 5)
			for i in pasos:
				celda.call(punto - dir * i * 2.0, 4.0 if i == 0 and pasos > 3 else 2.0, color)


# Los restos de una cara de muro de "ancho" unidades: [{dibujo, x, y}] en píxeles del dibujo, contando desde la
# esquina de abajo a la izquierda de la cara (cara_pared.gd los pinta encima del papel)
func restos_de_pared(ancho: float) -> Array:
	var lista := []
	var tramos := floori(ancho / RESTOS_PARED_CADA)
	for i in tramos:
		if dado_restos.randf() > RESTOS_PARED_SUERTE:
			continue
		var t: Texture2D = load("res://assets/sprites/resto-%s.png" % RESTOS_PARED[dado_restos.randi() % RESTOS_PARED.size()])
		var tramo := RESTOS_PARED_CADA / 2.0   # en píxeles del dibujo
		var x := i * tramo + dado_restos.randf_range(0.0, maxf(0.0, tramo - t.get_width()))
		var y := -dado_restos.randf_range(t.get_height() + 6.0, 44.0)   # sin pisar el rodapié ni la moldura
		lista.append({"dibujo": t, "x": floorf(x), "y": floorf(y)})
	return lista


# Las fregonas y los cubos colgados de una cara de muro del cuarto de la limpieza de la portera (planta.gd pone
# apt.tipo = "portera"): uno detrás de otro, con un hueco al azar entre ellos, colgados de lo alto, justo debajo de la
# moldura, menos delante de la puerta. Con su propio dado (de la semilla del sitio): al volver, siguen igual
func colgados(cara: Node2D) -> Array:
	var dado := RandomNumberGenerator.new()
	dado.seed = int(sitio.get("surtido", 0)) + 29 + int(cara.position.x)
	var puertas: Array = sitio.salidas.filter(func(s): return s.dir == "arriba").map(func(s): return s.en)
	var lista := []
	var x := dado.randf_range(4.0, 16.0)   # en píxeles del dibujo, desde el borde izquierdo de la cara
	while true:
		var t: Texture2D = COLGADOS[dado.randi() % COLGADOS.size()]
		var w := t.get_width()
		if x + w > cara.ancho / 2.0 - 4.0:
			break
		# lo que ocupa, en unidades del mapa (la puerta mide 2 casillas: con un poco de margen a cada lado)
		var desde: float = cara.position.x + x * 2.0
		if not puertas.any(func(en): return desde < en + 44.0 and desde + w * 2.0 > en - 44.0):
			lista.append({"dibujo": t, "x": floorf(x), "y": -46.0 if t == COLGADOS[0] else -44.0})
		x += w + dado.randf_range(COLGADOS_HUECO[0], COLGADOS_HUECO[1])
	return lista


# ═════════════ Niebla ═════════════

func preparar_niebla() -> void:
	vistas = sitio.get_or_add("vistas", {})
	for s in sitio.apt.salas:
		niebla[s.id] = 0.0 if vistas.has(s.id) else 1.0
	# De qué habitación es cada casilla (-1 los muros) y si se le pinta niebla encima. Las casillas que tapa la
	# cara de un muro de más abajo (las dos últimas filas antes de un tabique) no: ya las tapa esa cara, que
	# lleva la niebla de su habitación (si no, la cara de una habitación descubierta quedaría a oscuras)
	sala_casilla.resize(cols * filas)
	con_niebla.resize(cols * filas)
	for f in filas:
		for c in cols:
			sala_casilla[f * cols + c] = -1 if es_muro(c, f) else sala_de(c, f)
			con_niebla[f * cols + c] = 0 if es_muro(c, f) or tapada(c, f) else 1
	# Se pinta de una vez, con el shader de la niebla y una textura de una casilla por píxel (ver el shader)
	mascara = Image.create(cols, filas, false, Image.FORMAT_RGBA8)
	pintar_mascara()
	textura_niebla = ImageTexture.create_from_image(mascara)
	velo = Node2D.new()
	velo.name = "Niebla"
	velo.light_mask = 0   # las lámparas no la aclaran
	velo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR   # para difuminar entre casillas
	var sombra := ShaderMaterial.new()
	sombra.shader = NIEBLA
	sombra.set_shader_parameter("oscuro", OSCURO)
	sombra.set_shader_parameter("fondo", NIEBLA_FONDO)
	velo.material = sombra
	velo.draw.connect(func():
		velo.draw_texture_rect(textura_niebla, Rect2(0, 0, cols * CASILLA, filas * CASILLA), false))
	add_child(velo)
	actualizar_niebla(0.0)


# La textura de la niebla: en rojo, lo oscura que está cada casilla (los muros toman la más oscura de al lado,
# para que la niebla no se aclare al llegar a una pared, solo al llegar a una puerta); en verde, si se pinta
func pintar_mascara() -> void:
	for f in filas:
		for c in cols:
			var n := 0.0
			var sala := sala_casilla[f * cols + c]
			if sala >= 0:
				n = niebla.get(sala, 0.0)
			else:
				for df in [-1, 0, 1]:
					for dc in [-1, 0, 1]:
						var c2: int = c + dc
						var f2: int = f + df
						if c2 >= 0 and f2 >= 0 and c2 < cols and f2 < filas and sala_casilla[f2 * cols + c2] >= 0:
							n = maxf(n, niebla.get(sala_casilla[f2 * cols + c2], 0.0))
			mascara.set_pixel(c, f, Color(n, con_niebla[f * cols + c], 0.0, 1.0))


# ¿Tapa esta casilla de suelo la cara de un muro de debajo?
func tapada(c: int, f: int) -> bool:
	if cajas and alzados.has(Vector2i(c, f)):
		return true   # la tapa un tabique que sube
	for k in [1, 2]:
		if es_muro(c, f + k) and f + k + 1 < filas and not es_muro(c, f + k + 1):
			return true
	return false


# Descubre la habitación en la que está Johnny y, si está en una puerta o pegado a ella, las dos que comunica;
# y va aclarando las descubiertas
func actualizar_niebla(delta: float) -> void:
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	if johnny and johnny.get_parent() == cosas:
		var c := int(johnny.position.x / CASILLA)
		var f := int(johnny.position.y / CASILLA)
		var aqui := zona_en(johnny.position)
		if aqui >= 0:
			vistas[aqui] = true
		for d in sitio.apt.puertas:
			if d.get("cerrada", false) or not d.get("abierta", true):
				continue   # una puerta cerrada (puerta_bano.gd) no deja ver lo de dentro
			if c >= d.c - 1 and c <= d.c + d.ancho and f >= d.f - 1 and f <= d.f + d.fondo:
				vistas[d.a] = true
				vistas[d.b] = true
	var cambia := delta == 0.0
	for sala in niebla:
		if vistas.has(sala) and niebla[sala] > 0.0:
			niebla[sala] = maxf(0.0, niebla[sala] - delta * ACLARA)
			cambia = true
	if not cambia:
		return
	pintar_mascara()
	textura_niebla.update(mascara)
	for sala in caras:
		for cara in caras[sala]:
			if cara.niebla != niebla.get(sala, 0.0):
				cara.niebla = niebla.get(sala, 0.0)
				cara.queue_redraw()
	for m in muebles:
		var n: float = niebla.get(m.zona, 0.0)
		m.modulate = Color(1, 1, 1).lerp(OSCURO, 0.4 * n)   # poco: encima ya va la niebla, y se intuye la silueta


# ¿Está esto en una habitación que aún no se ha pisado? (entonces ni se ve ni se le apunta)
func oculto(pos: Vector2) -> bool:
	return niebla.get(zona_en(pos), 0.0) > 0.5


# La primera pared (o puerta cerrada, o barricada) que corta la línea de "a" a "b", como la que devuelve intersect_ray
# ("position", "normal"...), o {} si el camino está libre. Los muebles no cuentan: lo que se lanza vuela por encima
func muro_entre(a: Vector2, b: Vector2) -> Dictionary:
	var excluir: Array[RID] = []
	for i in 16:
		var rayo := PhysicsRayQueryParameters2D.create(a, b, 1, excluir)
		var choque := get_world_2d().direct_space_state.intersect_ray(rayo)
		if choque.is_empty() or not choque.collider.is_in_group("muebles"):
			return choque
		excluir.append(choque.rid)
	return {}


func _process(delta: float) -> void:
	if not niebla.is_empty():
		actualizar_niebla(delta)
		for z in get_tree().get_nodes_in_group("zombis"):
			z.visible = not oculto(z.global_position)
		separar_salas()
	if not expo_sprites.is_empty():
		# los zombis de la exposición giran por sus 8 direcciones
		var antes := int(expo_t / 0.7)
		expo_t += delta
		if int(expo_t / 0.7) != antes:
			for s in expo_sprites:
				girar_expo(s, RUMBOS[int(expo_t / 0.7) % RUMBOS.size()])


# Cada cosa del mapa (muros, muebles, puertas, zombis, cuerpos, objetos, aliados, Johnny...) va en la capa de
# luz de la habitación en la que tiene los pies (Luz.capa_sala), y las lámparas y la linterna solo alumbran la
# suya: así su luz (la que no hace sombras) no se cuela por las paredes. Las sombras no bastarían: con la vista
# desde arriba, la cara de un muro se dibuja encima del suelo de la habitación de detrás. Solo se cambia lo
# que ha cambiado de habitación (lo nuevo empieza en la capa 1); lo que está en un muro se queda en la 1
func separar_salas() -> void:
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	if johnny and zona_en(johnny.global_position) >= 0:
		Luz.capa_johnny = Luz.capa_sala(zona_en(johnny.global_position))
	for cosa in cosas.get_children():
		var sala := zona_en(cosa.global_position)
		if sala < 0 or cosa.get_meta("sala", -1) == sala:
			continue
		cosa.set_meta("sala", sala)
		Luz.poner_capa(cosa, Luz.capa_sala(sala))


# ═════════════ Exposición (modo pruebas) ═════════════

# Todos los muebles del catálogo con sus variantes y su dibujo de lado, a su tamaño real y con su nombre debajo
# (el rectángulo claro es el hueco que ocupa en el suelo); y debajo, todos los enemigos del bestiario, girando.
# Nada choca: es para mirar.
func poner_exposicion() -> void:
	var x := float(MURO + 30)
	var y := float(MURO + 150)    # el pie de la fila
	var alto_fila := 0.0
	for tipo in Catalogo.MUEBLES:
		var p: Dictionary = Catalogo.MUEBLES[tipo]
		var ids := ["mueble-" + tipo]
		for letra in MUEBLE.LETRAS:
			if not MUEBLE.existe("mueble-%s-%s" % [tipo, letra]):
				break
			ids.append("mueble-%s-%s" % [tipo, letra])
		for id in ids.duplicate():
			if MUEBLE.existe(id + "-lado"):
				ids.append(id + "-lado")
		ids = ids.filter(func(id): return MUEBLE.existe(id))   # (el váter y el lavabo del vestuario solo son de lado)
		for id in ids:
			var lado: bool = id.ends_with("-lado")
			var tex: Texture2D = load(MUEBLE.ruta(id))
			var w: float = maxf(tex.get_width() * 2.0, p.dep if lado else p.len)
			if x + w > sitio.ancho - MURO - 30:
				x = MURO + 30
				y += alto_fila + 70
				alto_fila = 0.0
			alto_fila = maxf(alto_fila, tex.get_height() * 2.0)
			var pie := Vector2(x + w / 2.0, y)
			var hueco := ColorRect.new()
			hueco.color = Color(1, 1, 1, 0.18)
			hueco.size = Vector2(p.dep, p.len) if lado else Vector2(p.len, p.dep)
			hueco.position = pie - Vector2(hueco.size.x / 2.0, hueco.size.y)
			add_child(hueco)
			move_child(hueco, 1)
			var sprite := Sprite2D.new()
			sprite.texture = tex
			sprite.scale = Vector2(2, 2)
			sprite.centered = false
			sprite.offset = Vector2(-floorf(tex.get_width() / 2.0), -tex.get_height())
			sprite.position = pie
			cosas.add_child(sprite)
			etiqueta(id.trim_prefix("mueble-"), pie + Vector2(0, 6))
			x += maxf(w + 24, 110.0)
	# y debajo, todos los enemigos: los durmientes y, en otra fila, los jefes
	y += 110
	for fam in Bestiario.familias():
		y = poner_expo_familia(fam, y)
	if y > sitio.alto - MURO:
		push_warning("Exposición: no caben todos (llegan a %d de %d): subir EXPO_FILAS en planta.gd" % [y, sitio.alto - MURO])


# Los enemigos de una familia del bestiario, uno al lado de otro y a su tamaño del juego, con los pies en la misma línea.
# Salen de Bestiario.LISTA: uno nuevo aparece aquí solo. Devuelve por dónde va la siguiente fila
func poner_expo_familia(fam: String, y: float) -> float:
	var filas := [[]]   # cada fila, sus [clave, hoja, ancho]
	var x := 0.0
	for id in Bestiario.de_familia(fam, true):
		for hoja in [Bestiario.LISTA[id].hoja] + EXPO_ROPAS.get(id, []):
			var hueco := maxf(Bestiario.tamano(id).x + 40.0, 190.0)   # (190: lo que ocupa el nombre más largo)
			if x + hueco > sitio.ancho - MURO * 2 - 40:
				filas.append([])
				x = 0.0
			filas[-1].append([id, hoja, hueco])
			x += hueco
	for fila in filas:
		y += fila.map(func(f): return Bestiario.tamano(f[0]).y).max()
		x = MURO + 20
		for f in fila:
			var pie := Vector2(x + f[2] / 2.0, y)
			poner_expo_enemigo(f[0], load(f[1]), pie)
			etiqueta(f[0], pie + Vector2(0, 8))
			x += f[2]
		y += 70
	return y


func poner_expo_enemigo(id: String, hoja: Resource, pie: Vector2) -> void:
	var d: Dictionary = Bestiario.LISTA[id]
	var sprite: Node2D
	var ancho := 0
	if hoja is SpriteFrames:
		sprite = AnimatedSprite2D.new()
		sprite.sprite_frames = hoja
		sprite.play("reposo_s")
		ancho = hoja.get_frame_texture("reposo_s", 0).get_width()
		expo_sprites.append(sprite)
	else:   # (el maniquí y la planta madre son un dibujo suelto: no giran)
		sprite = Sprite2D.new()
		sprite.texture = hoja
		ancho = hoja.get_width()
	sprite.centered = false
	sprite.offset = Vector2(-floorf(ancho / 2.0), -d.recorte.end.y)   # (los pies, donde acaba lo dibujado)
	sprite.scale = Vector2.ONE * d.escala
	sprite.position = pie
	sprite.set_meta("expo", id)
	cosas.add_child(sprite)


# Uno de la exposición, mirando hacia un rumbo: a los que no tienen dibujo hacia la izquierda se les da la vuelta al de la
# derecha (la reina), y los que solo lo tienen de frente (la masa) se quedan como están
func girar_expo(sprite: AnimatedSprite2D, rumbo: String) -> void:
	var espejo := rumbo.replace("o", "e")
	if sprite.sprite_frames.has_animation("reposo_" + rumbo):
		sprite.flip_h = false
		sprite.play("reposo_" + rumbo)
	elif sprite.sprite_frames.has_animation("reposo_" + espejo):
		sprite.flip_h = true
		sprite.play("reposo_" + espejo)


func etiqueta(texto: String, pos: Vector2) -> void:
	var nombre := Label.new()
	nombre.text = texto
	nombre.theme = Tema.crear()   # la fuente pixel art, a 16 para que se vea nítida
	nombre.add_theme_color_override("font_outline_color", Color.BLACK)
	nombre.add_theme_constant_override("outline_size", 4)
	nombre.size = Vector2(200, 20)
	nombre.position = pos - Vector2(100, 0)
	nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nombre.z_index = 5
	add_child(nombre)


# La llave del apartamento de la jefa: tiene una luz blanca alrededor y sube y baja hasta que Johnny la pisa. En el centro
# comercial, la llave maestra (la suelta el guardia al caer). (Hasta el 1 dic, también la llave dorada de la cámara acorazada
# de la joyería: ahora se abre con la rueda de combinación, joyeria.gd)
func poner_llave(pos: Vector2) -> void:
	var zona := Area2D.new()
	zona.name = "Llave"
	zona.position = pos
	zona.collision_layer = 0
	zona.collision_mask = 2
	var forma := CollisionShape2D.new()
	var circulo := CircleShape2D.new()
	circulo.radius = 22.0
	forma.shape = circulo
	zona.add_child(forma)
	# la llave, con una luz alrededor para distinguirla, como la de las armas de rareza (partida.gd, soltar_arma), pero
	# blanca. Alumbra todas las capas (luz.gd): si no, en un apartamento, donde cada habitación
	# tiene la suya, no alumbraría el suelo
	var resplandor := PointLight2D.new()
	resplandor.name = "Resplandor"
	resplandor.texture = load("res://escenas/luces/luz_suave.tres")
	resplandor.texture_scale = 0.3
	resplandor.color = Color.WHITE
	resplandor.range_item_cull_mask = Luz.TODAS
	resplandor.position = Vector2(0, -16)
	zona.add_child(resplandor)
	var dibujo := Sprite2D.new()
	dibujo.texture = TARJETA if Edificios.datos(Edificios.elegido).get("cerrojo", "") == "tarjeta" else LLAVE
	# la llave (32×32), al tamaño de un bidón de ácido en el suelo
	dibujo.offset = Vector2(0, -16)
	zona.add_child(dibujo)
	cosas.add_child(zona)
	var vaiven := dibujo.create_tween().set_loops()
	vaiven.tween_property(dibujo, "position:y", -6.0, 0.6).set_trans(Tween.TRANS_SINE)
	vaiven.tween_property(dibujo, "position:y", 0.0, 0.6).set_trans(Tween.TRANS_SINE)
	zona.body_entered.connect(func(cuerpo):
		if cuerpo.is_in_group("jugador"):
			llave_cogida.emit()
			zona.queue_free())


# "Hornear" la navegación: Godot mira los muros y los muebles (grupo "obstaculos") y recorta del suelo todo
# lo que choca, dejando el sitio justo para el radio de un zombi (como en la sala de la fase 1). Por eso ningún zombi
# lleva un cuerpo de choque mucho mayor que agent_radius: no cabría por donde le manda el camino (zombi_venenoso.gd)
func hornear(navegacion: NavigationRegion2D) -> void:
	var poligono := NavigationPolygon.new()
	poligono.add_outline(PackedVector2Array([Vector2.ZERO, Vector2(sitio.ancho, 0), Vector2(sitio.ancho, sitio.alto),
		Vector2(0, sitio.alto)]))
	poligono.parsed_geometry_type = NavigationPolygon.PARSED_GEOMETRY_STATIC_COLLIDERS
	poligono.source_geometry_mode = NavigationPolygon.SOURCE_GEOMETRY_GROUPS_WITH_CHILDREN
	poligono.source_geometry_group_name = &"obstaculos"
	poligono.agent_radius = 18.0
	navegacion.navigation_polygon = poligono
	navegacion.bake_navigation_polygon(false)


# Otra vez, cuando algo deja de chocar (la puerta del baño del superviviente, al abrirse)
func rehornear() -> void:
	hornear(get_node("Navegacion"))


# Un punto de suelo con sitio alrededor y a más de "distancia" de "lejos_de" (para las teclas de prueba)
func punto_libre(lejos_de: Vector2, distancia: float) -> Vector2:
	for i in 300:
		var pos := Vector2(randf_range(MURO + 30, sitio.ancho - MURO - 30), randf_range(MURO + 30, sitio.alto - MURO - 30))
		if pos.distance_to(lejos_de) < distancia:
			continue
		if hay_sitio(pos):
			return pos
	return Vector2(sitio.ancho / 2.0, sitio.alto / 2.0)


# ¿Hay suelo alrededor de ese punto para que quepa alguien? (él y cuatro puntos a su alrededor)
func hay_sitio(pos: Vector2) -> bool:
	for d in [Vector2.ZERO, Vector2(-26, -26), Vector2(26, -26), Vector2(-26, 26), Vector2(26, 26)]:
		if zona_en(pos + d) < 0:
			return false
	return true


# Un punto de suelo con sitio alrededor en esa columna "x", a la altura que toque (Vector2.INF si no hay ninguno)
# El suelo libre más cercano a "pos" (un punto dentro de un muro, de un mueble o fuera del mapa): el punto andable más
# cercano del mapa de navegación (el que usan los zombis) y, si todavía no lo hay o cae mal, el centro de la casilla de
# suelo más cercana con sitio para que quepa alguien. Vector2.INF si no hay ninguna (10 nov: un vecino de la portera salió
# dentro del muro de abajo, se quedó fuera de la sala sin poder matarlo y el combate no se terminaba nunca)
func suelo_cerca(pos: Vector2) -> Vector2:
	var p := NavigationServer2D.map_get_closest_point(get_world_2d().navigation_map, pos)
	if zona_en(p) >= 0 and p.distance_to(pos) < CASILLA * 8:
		return p
	var c0 := floori(pos.x / CASILLA)
	var f0 := floori(pos.y / CASILLA)
	for r in range(0, maxi(cols, filas) + absi(c0) + absi(f0)):
		var mejor := Vector2.INF
		for f in range(f0 - r, f0 + r + 1):
			for c in range(c0 - r, c0 + r + 1):
				if maxi(absi(c - c0), absi(f - f0)) != r:
					continue   # (solo el anillo de casillas a "r" de distancia)
				var q := Vector2(c + 0.5, f + 0.5) * CASILLA
				if hay_sitio(q) and q.distance_to(pos) < mejor.distance_to(pos):
					mejor = q
		if mejor != Vector2.INF:
			return mejor
	return Vector2.INF


func punto_libre_en_x(x: float) -> Vector2:
	for i in 40:
		var pos := Vector2(x, randf_range(MURO + 30, sitio.alto - MURO - 30))
		if hay_sitio(pos):
			return pos
	return Vector2.INF


# El medio del sitio donde se puede estar: en un apartamento o una tienda, el centro de su sala principal (la del
# jefe, la de venta) y, si cae en un mueble o fuera del suelo, el punto andable más cercano. Ahí sale el jefe
func centro_libre() -> Vector2:
	var p := Vector2(sitio.ancho / 2.0, sitio.alto / 2.0)
	if sitio.has("apt") and not sitio.apt.salas.is_empty() and sitio.apt.salas[0].has("c0"):
		var s: Dictionary = sitio.apt.salas[0]
		p = Vector2(s.c0 + s.ancho / 2.0, s.f0 + s.fondo / 2.0) * CASILLA
	return NavigationServer2D.map_get_closest_point(get_world_2d().navigation_map, p)
