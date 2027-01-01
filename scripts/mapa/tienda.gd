# Las tiendas del centro comercial (el segundo edificio: docs/historial/CENTRO_COMERCIAL.md)
#
# Una tienda es como un apartamento (apartamento.gd): un rectángulo con su puerta al pasillo, con su sala de venta y,
# al fondo, sus habitaciones de dentro (almacén, cámara, taller...) y el aseo de empleados (M81). Desde la M77 cada
# tipo sale siempre igual, sacada de su plano (PLANOS) y con sus muebles puestos a mano (Catalogo.SALAS); antes se
# sorteaban (está en git, por si hiciera falta). Devuelve un plano igual que el de los apartamentos (cols, filas,
# dueno, salas, puertas, entrada...), así que el mapa, los muebles, los zombis, los botiquines, el superviviente y el
# científico funcionan igual que en un apartamento.
class_name Tienda

const CASILLA := 32
const BORDE := 2           # grosor del muro de fuera, en casillas

# Cada tipo de tienda: su nombre (el del letrero y el de la sala de venta) y sus habitaciones de dentro (solo para
# saberlas: las de verdad, con el aseo de empleados de todas, salen de su plano).
# "neon" es lo que pone el letrero de neón de encima de su puerta (neon.gd), con su color; su escaparate, el sprite
# escaparate-<tipo>.
# Lo que dice Johnny encima de la cabeza al acercarse a la puerta de una tienda de la pared de abajo de la galería, que no
# tiene letrero a la vista (partida.decir_tienda; 17 nov, el dueño): la tienda con su artículo, una frase entera por tienda
# para que cada idioma ponga el suyo
# [traducir]
const CON_ARTICULO := {"supermercado": "Un supermercado", "ferreteria": "Una ferretería",
	"electronica": "Una tienda de electrónica", "restaurante": "Un restaurante", "ropa": "Una tienda de ropa",
	"farmacia": "Una farmacia", "joyeria": "Una joyería"}
# [/traducir]

# Los textos (el nombre y el neón, y los de NOMBRES) están en español, en líneas con la marca de traducir al final
# (docs/IDIOMAS.md): son datos (se guardan así en la planta) y se enseñan ya traducidos con nombre(), neon() y
# Planta.nombre_de_sitio
const TIPOS := {
	"supermercado": {"nombre": "Supermercado", "neon": "SUPER", "salas": ["almacen", "camara"],   # [traducir]
		"color": Color("#5dff8a"),
		# (25 nov, el dueño) rehecho como la farmacia: su aseo y su almacén, colocados como los de la ropa, y su sala de venta y su cámara (en el
		# sitio del taller), con su suelo y pared de GPT, destrozados. (26 nov, el dueño: terminado) ya no va "despejadas": restos, sangre y
		# suciedad por el suelo y cosas en las paredes
		"destrozada": ["bano", "almacen", "tienda", "camara"]},
	"ferreteria": {"nombre": "Ferretería", "neon": "FERRETERIA", "salas": ["almacen", "taller"],   # [traducir]
		"color": Color("#ff9a3c"),
		# (20 nov, el dueño) su aseo y su almacén, rehechos como los de la tienda de ropa, su taller y su sala de venta: destrozados (ver "ropa",
		# abajo). (24 nov, el dueño: terminada) ya no va "despejadas": restos, sangre y suciedad por el suelo y cosas en las paredes
		"destrozada": ["bano", "almacen", "taller", "tienda"]},
	"electronica": {"nombre": "Electrónica", "neon": "ELECTRO", "salas": ["almacen", "taquillas"],   # [traducir]
		"color": Color("#4fe3ff"),
		# (26 nov, el dueño) rehecha como el supermercado: su aseo y su almacén, iguales que los de la ropa, y la sala de juegos en red (de
		# momento con el uso "taquillas", en el sitio del taller), con su suelo y pared de GPT, destrozados.
		# (27 nov, el dueño) y la sala de venta, con el mismo suelo y pared que la de juegos. (28 nov, el dueño: terminada) ya no va
		# "despejadas": restos, sangre y suciedad por el suelo y cosas en las paredes
		"destrozada": ["bano", "almacen", "taquillas", "tienda"]},
	"restaurante": {"nombre": "Restaurante", "neon": "BURGER", "salas": ["cocina", "camara"],   # [traducir]
		"color": Color("#ff4f5e"),
		# (28 nov, el dueño) rehecho como el supermercado: su aseo, igual que el de la ropa, la cocina en el sitio del almacén y la cámara
		# en el del taller, igual que la del súper (su suelo, pared y muebles), y su comedor y su cocina, con su suelo y pared de GPT,
		# destrozados. (29 nov, el dueño: terminado) ya no va "despejadas": restos, sangre y suciedad por el suelo y cosas en las paredes
		"destrozada": ["bano", "camara", "tienda", "cocina", "pasaje"]},
	# (18 nov, el dueño: la primera que se rehace por dentro. "sube": su pared, de 4 casillas en vez de 3, y sus puertas de
	# dentro, más altas: con la de siempre, la dependienta, de 112 px, era más alta que las puertas; Planta.generar, mapa.gd.
	# "destrozada": las salas que ya están rehechas (el aseo, los probadores, el almacén y, desde el 19 nov, la sala de venta, "tienda") con
	# el apocalipsis encima: la sangre de los pisos y la suciedad del suelo (mapa.sala_destrozada). "limpia": sin sangre ni pintadas, mapa.limpio)
	"ropa": {"nombre": "Tienda de ropa", "neon": "MODA", "salas": ["probadores", "almacen"],   # [traducir]
		"color": Color("#ff5fd0"), "sube": 4,
		"destrozada": ["bano", "probadores", "almacen", "tienda"]},
	"farmacia": {"nombre": "Farmacia", "neon": "FARMACIA", "salas": ["almacen", "rebotica"],   # [traducir]
		"color": Color("#3dff6e"),
		# (24 nov, el dueño) rehecha como la ferretería: su aseo y su almacén, iguales que los de la ropa, y su sala de venta y su
		# rebotica, con su suelo y pared de GPT, destrozados. (25 nov, el dueño: terminada) ya no va "despejadas": restos, sangre y
		# suciedad por el suelo y cosas en las paredes
		"destrozada": ["bano", "almacen", "tienda", "rebotica"]},
	# la joyería (parte 9): no entra en el sorteo de cada planta, sale una por partida (Planta.joyeria_planta).
	# Al fondo, la cámara acorazada: la sala opcional con riesgo (su puerta y su premio, en los trozos 2 y 3)
	"joyeria": {"nombre": "Joyería", "neon": "JOYAS", "salas": ["trastienda", "acorazada"],   # [traducir]
		"color": Color("#ffd23f"),
		# (29 nov, el dueño) rehecha como las demás (50 × 30): su aseo, igual que el de la ropa; la sala de venta, la trastienda y la
		# cámara, de momento con lo de antes, hasta que lleguen sus suelos, paredes y muebles de GPT. La sala de venta, con su suelo y
		# pared de GPT, destrozados; mientras se rehace, "despejadas" (sin restos ni sangre por el suelo ni nada en las paredes)
		# (30 nov, el dueño) y la cámara acorazada, igual. (1 dic, el dueño: terminada) ya no va "despejadas": restos, sangre y
		# suciedad por el suelo y cosas en las paredes, y la trastienda, destrozada como el almacén de las demás
		"destrozada": ["bano", "trastienda", "tienda", "acorazada"]},
	# Torre Velaria (el tercer edificio: docs/historial/PLAN_TERCER_EDIFICIO.md): sus salas son tiendas para el código, pero de la torre
	# ("edificio"); el "neon" es su rótulo iluminado. (9 dic, el dueño) sus seis departamentos de oficina (Atención al cliente,
	# Informática, Recursos Humanos, Marketing, Seguridad corporativa y Dirección), que tomaban prestado el plano de una tienda
	# del centro, se quitaron para rehacerlos uno a uno como la Sala de especímenes (están en git)
	# (6 dic, el dueño) la Sala de especímenes: la del científico de Velaria y los tanques de mutágeno. Del tamaño de las tiendas
	# del centro, pero diáfana (solo la sala grande, sin habitaciones: su plano, PLANOS "especimenes"), limpia, con su suelo y
	# pared de GPT (tools/especimenes_gpt.py) y los neones del pasillo en la pared de arriba (mapa.gd, poner_neon_torre).
	# (9 dic, el dueño) sale una en cada planta (Planta.generar); se mira sola con --departamentos --tipo especimenes
	"especimenes": {"nombre": "Sala de especímenes", "neon": "ESPECIMENES", "salas": [],   # [traducir]
		"color": Color("#c9fff4"), "edificio": "torre", "limpia": true},
	# (9 dic, el dueño) el laboratorio: del mismo tamaño que la Sala de especímenes y con su mismo suelo y pared en todas sus
	# estancias (Mapa.ESTILO_TIENDA "<estancia>-laboratorio"). Desde el 9 dic, en siete estancias (su plano, PLANOS "laboratorio"):
	# la sala grande es la sala limpia de producción ("venta": el nombre de la sala grande, si no es el de la tienda). Con sus
	# muebles de GPT, limpios (Catalogo.SALAS "<estancia>-laboratorio"); de momento sin escena. En la puerta, el cartel del
	# matraz (puerta.gd, CARTELES_SALA); se mira solo con --departamentos --tipo laboratorio
	"laboratorio": {"nombre": "Laboratorio", "neon": "LABORATORIO", "salas": ["esclusa", "calidad", "investigacion", "camara_fria", "lavado", "residuos"], "venta": "Sala limpia de producción",   # [traducir]
		"color": Color("#e6f7ff"), "edificio": "torre", "limpia": true},
	# (20 dic, el dueño) el animalario, donde Velaria prueba con ratas topo desnudas: del mismo tamaño, en cinco estancias (su plano,
	# PLANOS "animalario"); la sala grande es la de las colonias ("venta"), con luz roja (Mapa.LUZ_ROJA), las ratas topo y su reina
	# (peligros/terrario_reina.gd). Sale en la partida desde el 20 dic (Planta.SALAS_TORRE)
	"animalario": {"nombre": "Animalario", "neon": "ANIMALARIO", "salas": ["vestuario", "ensayos", "necropsia", "cuarentena"], "venta": "Sala de colonias",   # [traducir]
		"color": Color("#ffd9d2"), "edificio": "torre", "limpia": true},
	# (20 dic, el dueño) el invernadero, donde Velaria cultiva la flor de la que sale el VD-7: del mismo tamaño, en cuatro estancias (su
	# plano, PLANOS "invernadero"), todas con la luz blanca de la torre; la sala grande es la nave de cultivo ("venta"). Sale en la partida desde
	# el 22 dic (Planta.SALAS_TORRE); también se juega con el F10 («Viajar») y se mira con --departamentos --tipo invernadero
	"invernadero": {"nombre": "Invernadero", "neon": "INVERNADERO", "salas": ["trasplantes", "germinacion", "secadero"], "venta": "Nave de cultivo",   # [traducir]
		"color": Color("#ecd2ff"), "edificio": "torre", "limpia": true},
	# (22 dic, el dueño) la morgue, donde Velaria guarda a los sujetos que no aguantaron el ensayo: del mismo tamaño, en cuatro estancias
	# (su plano, PLANOS "morgue"); la sala grande es el depósito de cadáveres ("venta"). Su evento (23 dic): peligros/morgue.gd. Sale en
	# la partida desde el 23 dic (Planta.SALAS_TORRE); también se juega con el F10 («Viajar») y se mira con --departamentos --tipo morgue
	"morgue": {"nombre": "Morgue", "neon": "MORGUE", "salas": ["recepcion", "autopsias", "incinerador"], "venta": "Depósito de cadáveres",   # [traducir]
		"color": Color("#d6ecff"), "edificio": "torre", "limpia": true},
	# (25 dic, el dueño) los dormitorios de ensayo, donde dormían los sujetos de pruebas: del mismo tamaño, en cinco estancias (su plano,
	# PLANOS "dormitorios"); la sala grande es el dormitorio común ("venta"). Una sala normal, sin evento (lo decidió él). Sale en
	# la partida desde el 25 dic (Planta.SALAS_TORRE); también se juega en F10 («Viajar») y se mira con --departamentos --tipo dormitorios
	"dormitorios": {"nombre": "Dormitorios de ensayo", "neon": "DORMITORIOS", "salas": ["ingreso", "duchas", "observacion", "aislamiento"], "venta": "Dormitorio común",   # [traducir]
		"color": Color("#d6ecff"), "edificio": "torre", "limpia": true},
	# (25 dic, el dueño) el quirófano, donde Velaria operaba a los sujetos de pruebas: del mismo tamaño, en cinco estancias (su plano, PLANOS
	# "quirofano"); la sala grande es el quirófano ("venta"). Una sala normal, sin evento (lo decidió él). Sale en la
	# partida desde el 26 dic (Planta.SALAS_TORRE); también se juega en F10 («Viajar») y se mira con --departamentos --tipo quirofano
	"quirofano": {"nombre": "Quirófano", "neon": "QUIROFANO", "salas": ["preoperatorio", "lavado_cirujanos", "gases", "reanimacion"], "venta": "Sala de operaciones",   # [traducir]
		"color": Color("#d6ecff"), "edificio": "torre", "limpia": true},
	# (31 dic, el dueño) la sala de servidores, donde se rescatará al informático joven: la guarda la tropa de élite de Velaria. Del mismo
	# tamaño, en cinco estancias (su plano, PLANOS "servidores"); la sala grande es la de los armarios de servidores ("venta"). En la
	# partida desde el 31 dic (Planta.sueltas); también se juega en F10 («Viajar»)
	"servidores": {"nombre": "Sala de servidores", "neon": "SERVIDORES", "salas": ["accesos", "electrico", "climatizacion", "programacion"], "venta": "Nave de servidores",   # [traducir]
		"color": Color("#d6ecff"), "edificio": "torre", "limpia": true},
	# (31 dic, el dueño) la zona de residuos, donde va a parar todo lo que tira la farmacéutica: aquí se rescata a la limpiadora, encerrada
	# en el cuarto de la limpieza mientras una masa de mutágeno, escapada de los contenedores, intenta echar abajo su puerta. Del mismo
	# tamaño, en cinco estancias (su plano, PLANOS "vertedero"); la sala grande es la de los contenedores ("venta"). En la
	# partida desde el 31 dic (Planta.sueltas); también se juega en F10 («Viajar»)
	"vertedero": {"nombre": "Zona de residuos", "neon": "RESIDUOS", "salas": ["recogida", "mutageno", "compactado", "utiles"], "venta": "Nave de contenedores",   # [traducir]
		"color": Color("#d6ecff"), "edificio": "torre", "limpia": true},
	# (31 dic, el dueño) Recursos Humanos: las oficinas de los jefes, con secretarias y directivos. Detrás de una cristalera, en la
	# ventanilla, se esconde la secretaria a la que hay que rescatar (id "recepcionista"). En seis estancias (su plano, PLANOS "rrhh"),
	# siempre con la entrada abajo (Planta.SOLO_PUERTA_ARRIBA: la cristalera va en la pared de arriba de la oficina). En la
	# partida desde el 31 dic (Planta.sueltas); también se juega en F10 («Viajar»)
	"rrhh": {"nombre": "Recursos Humanos", "neon": "RECURSOS HUMANOS", "salas": ["ventanilla", "jefatura", "expedientes", "reuniones", "descanso"], "venta": "Oficina general",   # [traducir]
		"color": Color("#d6ecff"), "edificio": "torre", "limpia": true},
	# (9 dic) la sala del jefe de cada planta de la torre: el local diáfano y destrozado de generar (con "jefe"), que se llama así
	# mientras no esté su minijefe. Hasta ahora tomaba el tipo de un departamento al azar; "solo_jefe": nunca sale en otra puerta
	"oficina": {"nombre": "Oficina destrozada", "salas": [],   # [traducir]
		"color": Color("#dff1ff"), "edificio": "torre", "solo_jefe": true},
}
# [traducir]
const NOMBRES := {"almacen": "Almacén", "camara": "Cámara frigorífica", "taller": "Taller", "taquillas": "Taquillas",
	"cocina": "Cocina", "probadores": "Probadores", "rebotica": "Rebotica", "bano": "Aseo de empleados",
	"trastienda": "Trastienda", "acorazada": "Cámara acorazada", "pasaje": "Pasillo",
	# (9 dic, el dueño) las estancias del laboratorio de la torre
	"esclusa": "Vestuario y esclusa", "calidad": "Control de calidad", "investigacion": "Laboratorio de I+D",
	"camara_fria": "Cámara fría y almacén", "lavado": "Lavado y esterilización", "residuos": "Sala de residuos",
	# (20 dic, el dueño) y las del animalario
	"vestuario": "Vestuario", "ensayos": "Sala de ensayos", "necropsia": "Sala de necropsias", "cuarentena": "Cuarentena",
	# (20 dic, el dueño) y las del invernadero
	"trasplantes": "Vestíbulo de trasplantes", "germinacion": "Germinación", "secadero": "Secadero y extracción",
	# (22 dic, el dueño) y las de la morgue
	"recepcion": "Recepción de cuerpos", "autopsias": "Sala de autopsias", "incinerador": "Sala del incinerador",
	# (25 dic, el dueño) y las de los dormitorios de ensayo
	"ingreso": "Ingreso de sujetos", "duchas": "Aseos y duchas", "observacion": "Sala de observación", "aislamiento": "Habitación de aislamiento",
	# (25 dic, el dueño) y las del quirófano
	"preoperatorio": "Preoperatorio", "lavado_cirujanos": "Lavado de cirujanos", "gases": "Almacén de gases", "reanimacion": "Reanimación",
	# (31 dic, el dueño) y las de la sala de servidores
	"accesos": "Control de accesos", "electrico": "Cuarto eléctrico", "climatizacion": "Climatización", "programacion": "Sala de programación",
	# (31 dic, el dueño) y las de la zona de residuos
	"recogida": "Recogida de residuos", "mutageno": "Depósito de mutágeno", "compactado": "Sala de la compactadora", "utiles": "Cuarto de la limpieza",
	# (31 dic, el dueño) y las de Recursos Humanos
	"ventanilla": "Ventanilla", "jefatura": "Despacho de dirección", "expedientes": "Archivo de personal", "reuniones": "Sala de reuniones", "descanso": "Sala de descanso"}
# [/traducir]

# M77: las tiendas fijas, como el piso de los apartamentos (Apartamento.PLANO_PASILLO). Cada tipo de tienda que tiene
# aquí su plano sale siempre igual, dibujado con letras y con la puerta de entrada abajo (las de debajo de la galería, con
# la puerta arriba, salen volteadas); sus muebles, puestos a mano en los "colocados" de "<sala>-<tipo>" de
# Catalogo.SALAS (Muebles.de_tienda).
#   #  muro             (espacio)  hueco de una puerta          E  la puerta de entrada, en el muro de fuera
#   V  sala de venta    K  cámara frigorífica    A  almacén     B  aseo de empleados (M81: es de la habitación a la
#   T  taller           Q  taquillas             O  cocina         que da su puerta, con su botiquín en el armarito)
#   P  probadores       R  rebotica              Z  trastienda  X  cámara acorazada
#   L  pasaje (el pasillo de los aseos de los clientes del restaurante)
#   las estancias del laboratorio de la torre (9 dic):  G  vestuario y esclusa   C  control de calidad   D  laboratorio de I+D
#   F  cámara fría y almacén   H  lavado y esterilización   U  sala de residuos (la sala limpia de producción es la V)
#   y las del animalario (20 dic):  W  vestuario   Y  sala de ensayos   N  sala de necropsias   J  cuarentena   (las colonias, la V)
#   y las del invernadero (20 dic):  M  vestíbulo de trasplantes   I  germinación   S  secadero y extracción   (la nave de cultivo, la V)
#   y las de la morgue (22 dic; en minúscula, que ya no quedan mayúsculas):  r  recepción de cuerpos   a  sala de autopsias
#   i  sala del incinerador   (el depósito de cadáveres, la V)
#   y las de los dormitorios de ensayo (25 dic):  g  ingreso de sujetos   d  aseos y duchas   o  sala de observación
#   c  habitación de aislamiento   (el dormitorio común, la V)
#   y las del quirófano (25 dic):  p  preoperatorio   l  lavado de cirujanos   b  almacén de gases   n  reanimación
#   (la sala de operaciones, la V)
#   y las de la sala de servidores (31 dic):  k  control de accesos   t  cuarto eléctrico   v  climatización   h  sala de programación
#   (la nave de servidores, la V)
#   y las de la zona de residuos (31 dic):  e  recogida   m  depósito de mutágeno   x  sala de la compactadora   u  cuarto de la limpieza
#   (la nave de contenedores, la V)
#   y las de Recursos Humanos (31 dic):  q  ventanilla   f  despacho de dirección   y  archivo de personal   j  sala de reuniones
#   s  sala de descanso   (la oficina general, la V)
#   ~  sala de venta con el charco con corriente de la electrónica (Peligros.agua: "agua", sus casillas)
# Cada trozo seguido de una misma letra es una habitación. Los tabiques de lado a lado tapan las tres últimas filas de
# lo que queda encima (como en el piso). Todas las filas, igual de largas; la prueba --tiendas-fijas dice si algo ha
# quedado mal
const LETRAS := {"V": {"uso": "tienda"}, "K": {"uso": "camara"}, "A": {"uso": "almacen"}, "B": {"uso": "bano"},
	"T": {"uso": "taller"}, "Q": {"uso": "taquillas"}, "O": {"uso": "cocina"}, "P": {"uso": "probadores"},
	"R": {"uso": "rebotica"}, "Z": {"uso": "trastienda"}, "X": {"uso": "acorazada"},
	# (28 nov) el pasillo de los aseos de los clientes del restaurante ("pasaje": "pasillo" es el de las viviendas, con su propio suelo)
	"L": {"uso": "pasaje"},
	# (9 dic) las estancias del laboratorio de la torre (no se llaman como las de las tiendas: "camara" lleva el frío, Peligros.de_tienda)
	"G": {"uso": "esclusa"}, "C": {"uso": "calidad"}, "D": {"uso": "investigacion"}, "F": {"uso": "camara_fria"},
	"H": {"uso": "lavado"}, "U": {"uso": "residuos"},
	# (20 dic) y las del animalario
	"W": {"uso": "vestuario"}, "Y": {"uso": "ensayos"}, "N": {"uso": "necropsia"}, "J": {"uso": "cuarentena"},
	# (20 dic) y las del invernadero
	"M": {"uso": "trasplantes"}, "I": {"uso": "germinacion"}, "S": {"uso": "secadero"},
	# (22 dic) y las de la morgue
	"r": {"uso": "recepcion"}, "a": {"uso": "autopsias"}, "i": {"uso": "incinerador"},
	# (25 dic) y las de los dormitorios de ensayo
	"g": {"uso": "ingreso"}, "d": {"uso": "duchas"}, "o": {"uso": "observacion"}, "c": {"uso": "aislamiento"},
	# (25 dic) y las del quirófano
	"p": {"uso": "preoperatorio"}, "l": {"uso": "lavado_cirujanos"}, "b": {"uso": "gases"}, "n": {"uso": "reanimacion"},
	# (31 dic) y las de la sala de servidores
	"k": {"uso": "accesos"}, "t": {"uso": "electrico"}, "v": {"uso": "climatizacion"}, "h": {"uso": "programacion"},
	# (31 dic) y las de la zona de residuos
	"e": {"uso": "recogida"}, "m": {"uso": "mutageno"}, "x": {"uso": "compactado"}, "u": {"uso": "utiles"},
	# (31 dic) y las de Recursos Humanos
	"q": {"uso": "ventanilla"}, "f": {"uso": "jefatura"}, "y": {"uso": "expedientes"}, "j": {"uso": "reuniones"}, "s": {"uso": "descanso"}}
const PLANOS := {
	# el supermercado (25 nov, el dueño: rehecho como la farmacia, 50 × 30): arriba, de izquierda a derecha, el aseo de empleados
	# (7 × 12), el almacén (17 × 12; el aseo se abre a él) y la cámara frigorífica (20 × 12, con su puerta en medio, en el sitio del
	# taller); abajo, la sala de venta (46 × 13)
	"supermercado": [
		"##################################################",
		"##################################################",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#KKKKKKKKKKKKKKKKKKKK##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#KKKKKKKKKKKKKKKKKKKK##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#KKKKKKKKKKKKKKKKKKKK##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#KKKKKKKKKKKKKKKKKKKK##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#KKKKKKKKKKKKKKKKKKKK##",
		"##BBBBBBB AAAAAAAAAAAAAAAAA#KKKKKKKKKKKKKKKKKKKK##",   # no-tr
		"##BBBBBBB AAAAAAAAAAAAAAAAA#KKKKKKKKKKKKKKKKKKKK##",   # no-tr
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#KKKKKKKKKKKKKKKKKKKK##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#KKKKKKKKKKKKKKKKKKKK##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#KKKKKKKKKKKKKKKKKKKK##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#KKKKKKKKKKKKKKKKKKKK##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#KKKKKKKKKKKKKKKKKKKK##",
		"#################  ##################  ###########",   # no-tr
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"########################EE########################",
		"########################EE########################",
	],
	# (6 dic, el dueño) la Sala de especímenes de la torre: 50 × 30 como las tiendas, pero un solo rectángulo, sin habitaciones
	"especimenes": [
		"##################################################",
		"##################################################",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"########################EE########################",
		"########################EE########################",
	],
	# (9 dic, el dueño) el laboratorio de la torre, 50 × 30, en siete estancias como un laboratorio farmacéutico de verdad.
	# Arriba, de izquierda a derecha, el de I+D (D, 12 × 15), la sala limpia de producción (V, 20 × 15: la grande, en medio,
	# con puerta a las otras dos y a la cámara fría) y el de control de calidad (C, 12 × 15, junto a producción). Abajo, la
	# cámara fría y almacén (F, 17 × 10, junto a producción y a I+D), el vestuario y esclusa (G, 10 × 10: se entra por él y su
	# puerta del fondo da a producción, en línea con la entrada: lo sucio fuera, lo limpio dentro), y en la parte sucia, sin
	# pasar por producción, el lavado y esterilización (H, 9 × 10, se abre al vestuario) y los residuos (U, 7 × 10, al fondo,
	# se abren al lavado). Las puertas de los tabiques de los lados, donde se ven con la puerta abajo y con la puerta arriba
	"laboratorio": [
		"##################################################",
		"##################################################",
		"##DDDDDDDDDDDD#VVVVVVVVVVVVVVVVVVVV#CCCCCCCCCCCC##",
		"##DDDDDDDDDDDD#VVVVVVVVVVVVVVVVVVVV#CCCCCCCCCCCC##",
		"##DDDDDDDDDDDD#VVVVVVVVVVVVVVVVVVVV#CCCCCCCCCCCC##",
		"##DDDDDDDDDDDD#VVVVVVVVVVVVVVVVVVVV#CCCCCCCCCCCC##",
		"##DDDDDDDDDDDD#VVVVVVVVVVVVVVVVVVVV#CCCCCCCCCCCC##",
		"##DDDDDDDDDDDD#VVVVVVVVVVVVVVVVVVVV#CCCCCCCCCCCC##",
		"##DDDDDDDDDDDD VVVVVVVVVVVVVVVVVVVV CCCCCCCCCCCC##",   # no-tr
		"##DDDDDDDDDDDD VVVVVVVVVVVVVVVVVVVV CCCCCCCCCCCC##",   # no-tr
		"##DDDDDDDDDDDD#VVVVVVVVVVVVVVVVVVVV#CCCCCCCCCCCC##",
		"##DDDDDDDDDDDD#VVVVVVVVVVVVVVVVVVVV#CCCCCCCCCCCC##",
		"##DDDDDDDDDDDD#VVVVVVVVVVVVVVVVVVVV#CCCCCCCCCCCC##",
		"##DDDDDDDDDDDD#VVVVVVVVVVVVVVVVVVVV#CCCCCCCCCCCC##",
		"##DDDDDDDDDDDD#VVVVVVVVVVVVVVVVVVVV#CCCCCCCCCCCC##",
		"##DDDDDDDDDDDD#VVVVVVVVVVVVVVVVVVVV#CCCCCCCCCCCC##",
		"##DDDDDDDDDDDD#VVVVVVVVVVVVVVVVVVVV#CCCCCCCCCCCC##",
		"################  ######  ########################",   # no-tr
		"##FFFFFFFFFFFFFFFFF#GGGGGGGGGG#HHHHHHHHH#UUUUUUU##",
		"##FFFFFFFFFFFFFFFFF#GGGGGGGGGG#HHHHHHHHH#UUUUUUU##",
		"##FFFFFFFFFFFFFFFFF#GGGGGGGGGG#HHHHHHHHH#UUUUUUU##",
		"##FFFFFFFFFFFFFFFFF#GGGGGGGGGG#HHHHHHHHH#UUUUUUU##",
		"##FFFFFFFFFFFFFFFFF#GGGGGGGGGG#HHHHHHHHH#UUUUUUU##",
		"##FFFFFFFFFFFFFFFFF#GGGGGGGGGG HHHHHHHHH UUUUUUU##",   # no-tr
		"##FFFFFFFFFFFFFFFFF#GGGGGGGGGG HHHHHHHHH UUUUUUU##",   # no-tr
		"##FFFFFFFFFFFFFFFFF#GGGGGGGGGG#HHHHHHHHH#UUUUUUU##",
		"##FFFFFFFFFFFFFFFFF#GGGGGGGGGG#HHHHHHHHH#UUUUUUU##",
		"##FFFFFFFFFFFFFFFFF#GGGGGGGGGG#HHHHHHHHH#UUUUUUU##",
		"########################EE########################",
		"########################EE########################",
	],
	# (20 dic, el dueño) el animalario de la torre, 50 × 30, en cinco estancias como uno de verdad. Arriba, la sala de colonias (V,
	# 30 × 15: la grande, en línea con la entrada) y la de ensayos (Y, 15 × 15); abajo, la cuarentena (J, 14 × 10, aparte: no da a
	# las colonias), el vestuario (W, 16 × 10: se entra por él) y la sala de necropsias (N, 14 × 10, la parte sucia). Del vestuario
	# se da la vuelta entera: colonias, ensayos, necropsias y otra vez al vestuario; la cuarentena, al fondo, la única sin salida
	"animalario": [
		"##################################################",
		"##################################################",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#YYYYYYYYYYYYYYY##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#YYYYYYYYYYYYYYY##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#YYYYYYYYYYYYYYY##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#YYYYYYYYYYYYYYY##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#YYYYYYYYYYYYYYY##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#YYYYYYYYYYYYYYY##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV YYYYYYYYYYYYYYY##",   # no-tr
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV YYYYYYYYYYYYYYY##",   # no-tr
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#YYYYYYYYYYYYYYY##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#YYYYYYYYYYYYYYY##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#YYYYYYYYYYYYYYY##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#YYYYYYYYYYYYYYY##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#YYYYYYYYYYYYYYY##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#YYYYYYYYYYYYYYY##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#YYYYYYYYYYYYYYY##",
		"########################  ##############  ########",   # no-tr
		"##JJJJJJJJJJJJJJ#WWWWWWWWWWWWWWWW#NNNNNNNNNNNNNN##",
		"##JJJJJJJJJJJJJJ#WWWWWWWWWWWWWWWW#NNNNNNNNNNNNNN##",
		"##JJJJJJJJJJJJJJ#WWWWWWWWWWWWWWWW#NNNNNNNNNNNNNN##",
		"##JJJJJJJJJJJJJJ#WWWWWWWWWWWWWWWW#NNNNNNNNNNNNNN##",
		"##JJJJJJJJJJJJJJ#WWWWWWWWWWWWWWWW#NNNNNNNNNNNNNN##",
		"##JJJJJJJJJJJJJJ WWWWWWWWWWWWWWWW NNNNNNNNNNNNNN##",   # no-tr
		"##JJJJJJJJJJJJJJ WWWWWWWWWWWWWWWW NNNNNNNNNNNNNN##",   # no-tr
		"##JJJJJJJJJJJJJJ#WWWWWWWWWWWWWWWW#NNNNNNNNNNNNNN##",
		"##JJJJJJJJJJJJJJ#WWWWWWWWWWWWWWWW#NNNNNNNNNNNNNN##",
		"##JJJJJJJJJJJJJJ#WWWWWWWWWWWWWWWW#NNNNNNNNNNNNNN##",
		"########################EE########################",
		"########################EE########################",
	],
	# (20 dic, el dueño) el invernadero de la torre, 50 × 30, en cuatro estancias. Arriba, la nave de cultivo (V, 46 × 15: de lado a
	# lado); abajo, la germinación (I, 14 × 10), el vestíbulo de trasplantes (M, 16 × 10: se entra por él, en línea con la puerta de la
	# nave) y el secadero y extracción (S, 14 × 10). Las tres dan a la nave y entre sí: se da la vuelta entera, sin callejones. (21 dic,
	# el dueño) las tres puertas a la nave, una casilla a la derecha del centro: a la izquierda de cada pared va su válvula de riego, y la
	# puerta, en medio de los dos muebles de esa pared (Catalogo.SALAS "<uso>-invernadero")
	"invernadero": [
		"##################################################",
		"##################################################",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"#########  ##############  ##############  #######",   # no-tr
		"##IIIIIIIIIIIIII#MMMMMMMMMMMMMMMM#SSSSSSSSSSSSSS##",
		"##IIIIIIIIIIIIII#MMMMMMMMMMMMMMMM#SSSSSSSSSSSSSS##",
		"##IIIIIIIIIIIIII#MMMMMMMMMMMMMMMM#SSSSSSSSSSSSSS##",
		"##IIIIIIIIIIIIII#MMMMMMMMMMMMMMMM#SSSSSSSSSSSSSS##",
		"##IIIIIIIIIIIIII#MMMMMMMMMMMMMMMM#SSSSSSSSSSSSSS##",
		"##IIIIIIIIIIIIII MMMMMMMMMMMMMMMM SSSSSSSSSSSSSS##",   # no-tr
		"##IIIIIIIIIIIIII MMMMMMMMMMMMMMMM SSSSSSSSSSSSSS##",   # no-tr
		"##IIIIIIIIIIIIII#MMMMMMMMMMMMMMMM#SSSSSSSSSSSSSS##",
		"##IIIIIIIIIIIIII#MMMMMMMMMMMMMMMM#SSSSSSSSSSSSSS##",
		"##IIIIIIIIIIIIII#MMMMMMMMMMMMMMMM#SSSSSSSSSSSSSS##",
		"########################EE########################",
		"########################EE########################",
	],
	# (22 dic, el dueño) la morgue de la torre, 50 × 31, en cuatro estancias. Arriba, la sala de autopsias (a, 16 × 15) y el depósito de
	# cadáveres (V, 29 × 15: la grande); abajo, la recepción de cuerpos (r, 27 × 11: se entra por ella, en línea con la puerta del
	# depósito) y la sala del incinerador (i, 18 × 11). El camino de un cuerpo: recepción, depósito, autopsias e incinerador; se da la
	# vuelta por los dos lados, sin callejones
	"morgue": [
		"##################################################",
		"##################################################",
		"##aaaaaaaaaaaaaaaa#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##aaaaaaaaaaaaaaaa#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##aaaaaaaaaaaaaaaa#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##aaaaaaaaaaaaaaaa#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##aaaaaaaaaaaaaaaa#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##aaaaaaaaaaaaaaaa#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##aaaaaaaaaaaaaaaa VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",   # no-tr
		"##aaaaaaaaaaaaaaaa VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",   # no-tr
		"##aaaaaaaaaaaaaaaa#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##aaaaaaaaaaaaaaaa#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##aaaaaaaaaaaaaaaa#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##aaaaaaaaaaaaaaaa#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##aaaaaaaaaaaaaaaa#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##aaaaaaaaaaaaaaaa#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##aaaaaaaaaaaaaaaa#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"#########  #############  ############  ##########",   # no-tr
		"##rrrrrrrrrrrrrrrrrrrrrrrrrrr#iiiiiiiiiiiiiiiiii##",
		"##rrrrrrrrrrrrrrrrrrrrrrrrrrr#iiiiiiiiiiiiiiiiii##",
		"##rrrrrrrrrrrrrrrrrrrrrrrrrrr#iiiiiiiiiiiiiiiiii##",
		"##rrrrrrrrrrrrrrrrrrrrrrrrrrr#iiiiiiiiiiiiiiiiii##",
		"##rrrrrrrrrrrrrrrrrrrrrrrrrrr#iiiiiiiiiiiiiiiiii##",
		"##rrrrrrrrrrrrrrrrrrrrrrrrrrr iiiiiiiiiiiiiiiiii##",   # no-tr
		"##rrrrrrrrrrrrrrrrrrrrrrrrrrr iiiiiiiiiiiiiiiiii##",   # no-tr
		"##rrrrrrrrrrrrrrrrrrrrrrrrrrr#iiiiiiiiiiiiiiiiii##",
		"##rrrrrrrrrrrrrrrrrrrrrrrrrrr#iiiiiiiiiiiiiiiiii##",
		"##rrrrrrrrrrrrrrrrrrrrrrrrrrr#iiiiiiiiiiiiiiiiii##",
		"##rrrrrrrrrrrrrrrrrrrrrrrrrrr#iiiiiiiiiiiiiiiiii##",
		"########################EE########################",
		"########################EE########################",
	],
	# (25 dic, el dueño) los dormitorios de ensayo de la torre, 50 × 31, en cinco estancias. Arriba, la sala de observación (o, 16 × 15) y el
	# dormitorio común (V, 29 × 15: la grande); abajo, la habitación de aislamiento (c, 9 × 11: la única sin otra salida, se abre a observación), el
	# ingreso (g, 18 × 11: se entra por él, en línea con la puerta del dormitorio) y los aseos y duchas (d, 17 × 11). Se da la vuelta por
	# los dos lados del dormitorio: por observación y por los aseos
	"dormitorios": [
		"##################################################",
		"##################################################",
		"##oooooooooooooooo#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##oooooooooooooooo#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##oooooooooooooooo#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##oooooooooooooooo#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##oooooooooooooooo#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##oooooooooooooooo#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##oooooooooooooooo VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",   # no-tr
		"##oooooooooooooooo VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",   # no-tr
		"##oooooooooooooooo#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##oooooooooooooooo#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##oooooooooooooooo#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##oooooooooooooooo#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##oooooooooooooooo#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##oooooooooooooooo#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##oooooooooooooooo#VVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"#####  #######  ########  ############  ##########",   # no-tr
		"##ccccccccc#gggggggggggggggggg#ddddddddddddddddd##",
		"##ccccccccc#gggggggggggggggggg#ddddddddddddddddd##",
		"##ccccccccc#gggggggggggggggggg#ddddddddddddddddd##",
		"##ccccccccc#gggggggggggggggggg#ddddddddddddddddd##",
		"##ccccccccc#gggggggggggggggggg#ddddddddddddddddd##",
		"##ccccccccc#gggggggggggggggggg ddddddddddddddddd##",   # no-tr
		"##ccccccccc#gggggggggggggggggg ddddddddddddddddd##",   # no-tr
		"##ccccccccc#gggggggggggggggggg#ddddddddddddddddd##",
		"##ccccccccc#gggggggggggggggggg#ddddddddddddddddd##",
		"##ccccccccc#gggggggggggggggggg#ddddddddddddddddd##",
		"##ccccccccc#gggggggggggggggggg#ddddddddddddddddd##",
		"########################EE########################",
		"########################EE########################",
	],
	# (25 dic, el dueño) el quirófano de la torre, 50 × 31, en cinco estancias. Arriba, el lavado de cirujanos (l, 9 × 15), la sala de
	# operaciones (V, 24 × 15: la grande, en medio) y la reanimación (n, 11 × 15); abajo, el almacén de gases (b, 16 × 11) y el preoperatorio
	# (p, 29 × 11: se entra por él, en línea con la puerta de operaciones). Se da la vuelta por los dos lados, sin callejones
	"quirofano": [
		"##################################################",
		"##################################################",
		"##lllllllll#VVVVVVVVVVVVVVVVVVVVVVVV#nnnnnnnnnnn##",
		"##lllllllll#VVVVVVVVVVVVVVVVVVVVVVVV#nnnnnnnnnnn##",
		"##lllllllll#VVVVVVVVVVVVVVVVVVVVVVVV#nnnnnnnnnnn##",
		"##lllllllll#VVVVVVVVVVVVVVVVVVVVVVVV#nnnnnnnnnnn##",
		"##lllllllll#VVVVVVVVVVVVVVVVVVVVVVVV#nnnnnnnnnnn##",
		"##lllllllll#VVVVVVVVVVVVVVVVVVVVVVVV#nnnnnnnnnnn##",
		"##lllllllll VVVVVVVVVVVVVVVVVVVVVVVV nnnnnnnnnnn##",   # no-tr
		"##lllllllll VVVVVVVVVVVVVVVVVVVVVVVV nnnnnnnnnnn##",   # no-tr
		"##lllllllll#VVVVVVVVVVVVVVVVVVVVVVVV#nnnnnnnnnnn##",
		"##lllllllll#VVVVVVVVVVVVVVVVVVVVVVVV#nnnnnnnnnnn##",
		"##lllllllll#VVVVVVVVVVVVVVVVVVVVVVVV#nnnnnnnnnnn##",
		"##lllllllll#VVVVVVVVVVVVVVVVVVVVVVVV#nnnnnnnnnnn##",
		"##lllllllll#VVVVVVVVVVVVVVVVVVVVVVVV#nnnnnnnnnnn##",
		"##lllllllll#VVVVVVVVVVVVVVVVVVVVVVVV#nnnnnnnnnnn##",
		"##lllllllll#VVVVVVVVVVVVVVVVVVVVVVVV#nnnnnnnnnnn##",
		"########  ##############  ################  ######",   # no-tr
		"##bbbbbbbbbbbbbbbb#ppppppppppppppppppppppppppppp##",
		"##bbbbbbbbbbbbbbbb#ppppppppppppppppppppppppppppp##",
		"##bbbbbbbbbbbbbbbb#ppppppppppppppppppppppppppppp##",
		"##bbbbbbbbbbbbbbbb#ppppppppppppppppppppppppppppp##",
		"##bbbbbbbbbbbbbbbb#ppppppppppppppppppppppppppppp##",
		"##bbbbbbbbbbbbbbbb ppppppppppppppppppppppppppppp##",   # no-tr
		"##bbbbbbbbbbbbbbbb ppppppppppppppppppppppppppppp##",   # no-tr
		"##bbbbbbbbbbbbbbbb#ppppppppppppppppppppppppppppp##",
		"##bbbbbbbbbbbbbbbb#ppppppppppppppppppppppppppppp##",
		"##bbbbbbbbbbbbbbbb#ppppppppppppppppppppppppppppp##",
		"##bbbbbbbbbbbbbbbb#ppppppppppppppppppppppppppppp##",
		"########################EE########################",
		"########################EE########################",
	],
	# (31 dic, el dueño) la sala de servidores de la torre, 50 × 31, en cinco estancias. Arriba, la climatización (v, 11 × 15: de aquí salen
	# los conductos por los que irá el mutágeno), la nave de servidores (V, 23 × 15: la grande, en medio) y la sala de programación (h,
	# 10 × 15), donde estará encerrado el informático: una sola puerta, a la nave, para que cerrada no corte ningún paso; abajo, el cuarto
	# eléctrico (t, 14 × 11) y el control de accesos (k, 31 × 11: se entra por él, y la puerta de la nave no está en línea con la de
	# entrada, para que la tropa no dispare a Johnny nada más entrar). Se da la vuelta por la izquierda
	"servidores": [
		"##################################################",
		"##################################################",
		"##vvvvvvvvvvv#VVVVVVVVVVVVVVVVVVVVVVV#hhhhhhhhhh##",
		"##vvvvvvvvvvv#VVVVVVVVVVVVVVVVVVVVVVV#hhhhhhhhhh##",
		"##vvvvvvvvvvv#VVVVVVVVVVVVVVVVVVVVVVV#hhhhhhhhhh##",
		"##vvvvvvvvvvv#VVVVVVVVVVVVVVVVVVVVVVV#hhhhhhhhhh##",
		"##vvvvvvvvvvv#VVVVVVVVVVVVVVVVVVVVVVV#hhhhhhhhhh##",
		"##vvvvvvvvvvv#VVVVVVVVVVVVVVVVVVVVVVV#hhhhhhhhhh##",
		"##vvvvvvvvvvv VVVVVVVVVVVVVVVVVVVVVVV hhhhhhhhhh##",   # no-tr
		"##vvvvvvvvvvv VVVVVVVVVVVVVVVVVVVVVVV hhhhhhhhhh##",   # no-tr
		"##vvvvvvvvvvv#VVVVVVVVVVVVVVVVVVVVVVV#hhhhhhhhhh##",
		"##vvvvvvvvvvv#VVVVVVVVVVVVVVVVVVVVVVV#hhhhhhhhhh##",
		"##vvvvvvvvvvv#VVVVVVVVVVVVVVVVVVVVVVV#hhhhhhhhhh##",
		"##vvvvvvvvvvv#VVVVVVVVVVVVVVVVVVVVVVV#hhhhhhhhhh##",
		"##vvvvvvvvvvv#VVVVVVVVVVVVVVVVVVVVVVV#hhhhhhhhhh##",
		"##vvvvvvvvvvv#VVVVVVVVVVVVVVVVVVVVVVV#hhhhhhhhhh##",
		"##vvvvvvvvvvv#VVVVVVVVVVVVVVVVVVVVVVV#hhhhhhhhhh##",
		"#######  ######################  #################",   # no-tr
		"##tttttttttttttt#kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk##",
		"##tttttttttttttt#kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk##",
		"##tttttttttttttt#kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk##",
		"##tttttttttttttt#kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk##",
		"##tttttttttttttt#kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk##",
		"##tttttttttttttt kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk##",   # no-tr
		"##tttttttttttttt kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk##",   # no-tr
		"##tttttttttttttt#kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk##",
		"##tttttttttttttt#kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk##",
		"##tttttttttttttt#kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk##",
		"##tttttttttttttt#kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk##",
		"########################EE########################",
		"########################EE########################",
	],
	# (31 dic, el dueño) la zona de residuos de la torre, 50 × 31, en cinco estancias. Arriba, la nave de contenedores (V, 33 × 15: la más
	# grande de la torre, para que quepa la masa y sus trozos) y el cuarto de la limpieza (u, 12 × 15), donde estará encerrada la
	# limpiadora: una sola puerta, a la nave, la que aporrea la masa; abajo, el depósito de mutágeno (m, 11 × 11), la recogida (e, 16 × 11:
	# se entra por ella) y la sala de la compactadora (x, 17 × 11). Las tres de abajo dan a la nave y entre ellas, para poder dar la vuelta
	# por los dos lados y no quedarse acorralado
	"vertedero": [
		"##################################################",
		"##################################################",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#uuuuuuuuuuuu##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#uuuuuuuuuuuu##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#uuuuuuuuuuuu##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#uuuuuuuuuuuu##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#uuuuuuuuuuuu##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#uuuuuuuuuuuu##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV uuuuuuuuuuuu##",   # no-tr
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV uuuuuuuuuuuu##",   # no-tr
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#uuuuuuuuuuuu##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#uuuuuuuuuuuu##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#uuuuuuuuuuuu##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#uuuuuuuuuuuu##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#uuuuuuuuuuuu##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#uuuuuuuuuuuu##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#uuuuuuuuuuuu##",
		"######  #########  #############  ################",   # no-tr
		"##mmmmmmmmmmm#eeeeeeeeeeeeeeee#xxxxxxxxxxxxxxxxx##",
		"##mmmmmmmmmmm#eeeeeeeeeeeeeeee#xxxxxxxxxxxxxxxxx##",
		"##mmmmmmmmmmm#eeeeeeeeeeeeeeee#xxxxxxxxxxxxxxxxx##",
		"##mmmmmmmmmmm#eeeeeeeeeeeeeeee#xxxxxxxxxxxxxxxxx##",
		"##mmmmmmmmmmm#eeeeeeeeeeeeeeee#xxxxxxxxxxxxxxxxx##",
		"##mmmmmmmmmmm eeeeeeeeeeeeeeee xxxxxxxxxxxxxxxxx##",   # no-tr
		"##mmmmmmmmmmm eeeeeeeeeeeeeeee xxxxxxxxxxxxxxxxx##",   # no-tr
		"##mmmmmmmmmmm#eeeeeeeeeeeeeeee#xxxxxxxxxxxxxxxxx##",
		"##mmmmmmmmmmm#eeeeeeeeeeeeeeee#xxxxxxxxxxxxxxxxx##",
		"##mmmmmmmmmmm#eeeeeeeeeeeeeeee#xxxxxxxxxxxxxxxxx##",
		"##mmmmmmmmmmm#eeeeeeeeeeeeeeee#xxxxxxxxxxxxxxxxx##",
		"########################EE########################",
		"########################EE########################",
	],
	# (31 dic, el dueño) Recursos Humanos, en la torre, 50 × 31, en seis estancias. La oficina general (V, 30 × 18), por la que se entra; encima,
	# el despacho de dirección (f, 15 × 8) y la ventanilla (q, 14 × 8), donde estará la secretaria: entre ella y la oficina irá la cristalera, a la
	# izquierda de su única puerta; a la derecha, el archivo de personal (y, 15 × 8), la sala de reuniones (j, 15 × 9) y la de descanso (s, 15 × 8),
	# comunicadas entre sí y con la oficina, para poder dar la vuelta
	"rrhh": [
		"##################################################",
		"##################################################",
		"##fffffffffffffff#qqqqqqqqqqqqqq#yyyyyyyyyyyyyyy##",
		"##fffffffffffffff#qqqqqqqqqqqqqq#yyyyyyyyyyyyyyy##",
		"##fffffffffffffff#qqqqqqqqqqqqqq#yyyyyyyyyyyyyyy##",
		"##fffffffffffffff#qqqqqqqqqqqqqq#yyyyyyyyyyyyyyy##",
		"##fffffffffffffff#qqqqqqqqqqqqqq#yyyyyyyyyyyyyyy##",
		"##fffffffffffffff#qqqqqqqqqqqqqq#yyyyyyyyyyyyyyy##",
		"##fffffffffffffff#qqqqqqqqqqqqqq#yyyyyyyyyyyyyyy##",
		"##fffffffffffffff#qqqqqqqqqqqqqq#yyyyyyyyyyyyyyy##",
		"########  ##################  ##########  ########",   # no-tr
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#jjjjjjjjjjjjjjj##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#jjjjjjjjjjjjjjj##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#jjjjjjjjjjjjjjj##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#jjjjjjjjjjjjjjj##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV jjjjjjjjjjjjjjj##",   # no-tr
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV jjjjjjjjjjjjjjj##",   # no-tr
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#jjjjjjjjjjjjjjj##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#jjjjjjjjjjjjjjj##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#jjjjjjjjjjjjjjj##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV########  ########",   # no-tr
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#sssssssssssssss##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#sssssssssssssss##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#sssssssssssssss##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV sssssssssssssss##",   # no-tr
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV sssssssssssssss##",   # no-tr
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#sssssssssssssss##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#sssssssssssssss##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVV#sssssssssssssss##",
		"########################EE########################",
		"########################EE########################",
	],
	# la ferretería: arriba, de izquierda a derecha, el aseo de empleados, el almacén (el aseo se abre a él) y el taller, pared con
	# pared; abajo, la sala de venta. Desde el 20 nov (el dueño), el aseo y el almacén, como los de la tienda de ropa: las
	# habitaciones de arriba, de 12 de alto; el aseo, 7 × 12, y el almacén, 17 × 12, con sus puertas en los mismos sitios; sin el
	# trozo de sala de venta que subía entre el almacén y el taller, y tan grande como la tienda de ropa (50 × 30): el taller, de
	# 20 × 12 con su puerta en medio, y la sala de venta, de 46 × 13
	"ferreteria": [
		"##################################################",
		"##################################################",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#TTTTTTTTTTTTTTTTTTTT##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#TTTTTTTTTTTTTTTTTTTT##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#TTTTTTTTTTTTTTTTTTTT##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#TTTTTTTTTTTTTTTTTTTT##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#TTTTTTTTTTTTTTTTTTTT##",
		"##BBBBBBB AAAAAAAAAAAAAAAAA#TTTTTTTTTTTTTTTTTTTT##",   # no-tr
		"##BBBBBBB AAAAAAAAAAAAAAAAA#TTTTTTTTTTTTTTTTTTTT##",   # no-tr
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#TTTTTTTTTTTTTTTTTTTT##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#TTTTTTTTTTTTTTTTTTTT##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#TTTTTTTTTTTTTTTTTTTT##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#TTTTTTTTTTTTTTTTTTTT##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#TTTTTTTTTTTTTTTTTTTT##",
		"#################  ##################  ###########",   # no-tr
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"########################EE########################",
		"########################EE########################",
	],
	# la electrónica (26 nov, el dueño: rehecha como el supermercado, 50 × 30): arriba, de izquierda a derecha, el aseo de empleados
	# (7 × 12), el almacén (17 × 12; el aseo se abre a él) y las taquillas (20 × 12, con su puerta en medio, en el sitio del taller);
	# abajo, la sala de venta (46 × 13). (27 nov, el dueño) inundada: su agua con corriente, el laberinto de LABERINTOS
	"electronica": [
		"##################################################",
		"##################################################",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#QQQQQQQQQQQQQQQQQQQQ##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#QQQQQQQQQQQQQQQQQQQQ##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#QQQQQQQQQQQQQQQQQQQQ##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#QQQQQQQQQQQQQQQQQQQQ##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#QQQQQQQQQQQQQQQQQQQQ##",
		"##BBBBBBB AAAAAAAAAAAAAAAAA#QQQQQQQQQQQQQQQQQQQQ##",   # no-tr
		"##BBBBBBB AAAAAAAAAAAAAAAAA#QQQQQQQQQQQQQQQQQQQQ##",   # no-tr
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#QQQQQQQQQQQQQQQQQQQQ##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#QQQQQQQQQQQQQQQQQQQQ##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#QQQQQQQQQQQQQQQQQQQQ##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#QQQQQQQQQQQQQQQQQQQQ##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#QQQQQQQQQQQQQQQQQQQQ##",
		"#################  ##################  ###########",   # no-tr
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"########################EE########################",
		"########################EE########################",
	],
	# el restaurante (28 nov, el dueño: rehecho como el supermercado, 50 × 30): arriba, de izquierda a derecha, el aseo de empleados
	# (7 × 12), la cocina (17 × 12, en el sitio del almacén; el aseo se abre a ella; el fuego empieza delante de sus fogones y freidoras)
	# y la cámara frigorífica (20 × 12, en el sitio del taller); abajo, el comedor (46 × 13). (28 nov, el dueño) a la cámara se entra
	# desde la cocina (su puerta, en el tabique entre las dos, en las filas 5 y 6 de dentro) y no desde el comedor.
	# (28 nov, el dueño) el aseo de empleados pasa a ser los aseos de los clientes: partido en dos por un tabique (el de arriba, 7 × 5, con
	# el botiquín: Planta.armaritos; el de abajo, 7 × 6), con sus puertas a un pasillo nuevo (L, 2 × 12) que sale al comedor; la cocina,
	# igual de grande, 3 casillas más a la derecha (ya sin puerta al aseo) y la cámara, 3 más estrecha (17 × 12)
	"restaurante": [
		"##################################################",
		"##################################################",
		"##BBBBBBB LL#OOOOOOOOOOOOOOOOO#KKKKKKKKKKKKKKKKK##",   # no-tr
		"##BBBBBBB LL#OOOOOOOOOOOOOOOOO#KKKKKKKKKKKKKKKKK##",   # no-tr
		"##BBBBBBB#LL#OOOOOOOOOOOOOOOOO#KKKKKKKKKKKKKKKKK##",
		"##BBBBBBB#LL#OOOOOOOOOOOOOOOOO#KKKKKKKKKKKKKKKKK##",
		"##BBBBBBB#LL#OOOOOOOOOOOOOOOOO KKKKKKKKKKKKKKKKK##",   # no-tr
		"##########LL#OOOOOOOOOOOOOOOOO KKKKKKKKKKKKKKKKK##",   # no-tr
		"##BBBBBBB LL#OOOOOOOOOOOOOOOOO#KKKKKKKKKKKKKKKKK##",   # no-tr
		"##BBBBBBB LL#OOOOOOOOOOOOOOOOO#KKKKKKKKKKKKKKKKK##",   # no-tr
		"##BBBBBBB#LL#OOOOOOOOOOOOOOOOO#KKKKKKKKKKKKKKKKK##",
		"##BBBBBBB#LL#OOOOOOOOOOOOOOOOO#KKKKKKKKKKKKKKKKK##",
		"##BBBBBBB#LL#OOOOOOOOOOOOOOOOO#KKKKKKKKKKKKKKKKK##",
		"##BBBBBBB#LL#OOOOOOOOOOOOOOOOO#KKKKKKKKKKKKKKKKK##",
		"##########  #######  #############################",   # no-tr
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"########################EE########################",
		"########################EE########################",
	],
	# la tienda de ropa: a la izquierda, el aseo de empleados y el almacén (el aseo se abre a él); a la derecha, los
	# probadores; entre los dos, un trozo de tienda hasta el fondo, con el escaparate de maniquíes
	# la tienda de ropa (18 nov, el dueño: la primera que se rehace por dentro): 50 × 30, con la pared alta (TIPOS "sube").
	# Arriba, de izquierda a derecha: el aseo (7 × 12, se entra por el almacén), el almacén (17 × 12, hasta los
	# probadores) y tres probadores de 6 × 8, cada uno con su puerta a la sala de venta; lo demás, sala de venta
	"ropa": [
		"##################################################",
		"##################################################",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#PPPPPP#PPPPPP#PPPPPP##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#PPPPPP#PPPPPP#PPPPPP##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#PPPPPP#PPPPPP#PPPPPP##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#PPPPPP#PPPPPP#PPPPPP##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#PPPPPP#PPPPPP#PPPPPP##",
		"##BBBBBBB AAAAAAAAAAAAAAAAA#PPPPPP#PPPPPP#PPPPPP##",   # no-tr
		"##BBBBBBB AAAAAAAAAAAAAAAAA#PPPPPP#PPPPPP#PPPPPP##",   # no-tr
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#PPPPPP#PPPPPP#PPPPPP##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA###  #####  #####  ####",   # no-tr
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#VVVVVVVVVVVVVVVVVVVV##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#VVVVVVVVVVVVVVVVVVVV##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#VVVVVVVVVVVVVVVVVVVV##",
		"#################  #########VVVVVVVVVVVVVVVVVVVV##",   # no-tr
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"########################EE########################",
		"########################EE########################",
	],
	# la farmacia: arriba, de izquierda a derecha, el aseo de empleados, el almacén (el aseo se abre a él) y la rebotica (con la
	# farmacéutica escondida, detrás de su puerta a la sala de venta); abajo, la sala de venta. Desde el 24 nov (el dueño), con la
	# misma distribución y tamaño que la ferretería y la tienda de ropa (50 × 30): el aseo, 7 × 12, el almacén, 17 × 12, y la
	# rebotica, 20 × 12 con su puerta en medio (en el sitio del taller); la sala de venta, 46 × 13. El plano de antes, en git
	"farmacia": [
		"##################################################",
		"##################################################",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#RRRRRRRRRRRRRRRRRRRR##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#RRRRRRRRRRRRRRRRRRRR##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#RRRRRRRRRRRRRRRRRRRR##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#RRRRRRRRRRRRRRRRRRRR##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#RRRRRRRRRRRRRRRRRRRR##",
		"##BBBBBBB AAAAAAAAAAAAAAAAA#RRRRRRRRRRRRRRRRRRRR##",   # no-tr
		"##BBBBBBB AAAAAAAAAAAAAAAAA#RRRRRRRRRRRRRRRRRRRR##",   # no-tr
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#RRRRRRRRRRRRRRRRRRRR##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#RRRRRRRRRRRRRRRRRRRR##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#RRRRRRRRRRRRRRRRRRRR##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#RRRRRRRRRRRRRRRRRRRR##",
		"##BBBBBBB#AAAAAAAAAAAAAAAAA#RRRRRRRRRRRRRRRRRRRR##",
		"#################  ##################  ###########",   # no-tr
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"########################EE########################",
		"########################EE########################",
	],
	# la joyería: al fondo, el aseo de empleados, la trastienda (el aseo se abre a ella) y la cámara acorazada, con su
	# única puerta a la sala de venta (Planta la vuelve de acero y cerrada: joyeria.gd). Desde el 29 nov (el dueño), con la
	# misma distribución y tamaño que las demás (50 × 30): el aseo, 7 × 12, la trastienda, 17 × 12, y la cámara, 20 × 12 con su
	# puerta en medio; la sala de venta, 46 × 13. El plano de antes (34 × 30), en git
	"joyeria": [
		"##################################################",
		"##################################################",
		"##BBBBBBB#ZZZZZZZZZZZZZZZZZ#XXXXXXXXXXXXXXXXXXXX##",
		"##BBBBBBB#ZZZZZZZZZZZZZZZZZ#XXXXXXXXXXXXXXXXXXXX##",
		"##BBBBBBB#ZZZZZZZZZZZZZZZZZ#XXXXXXXXXXXXXXXXXXXX##",
		"##BBBBBBB#ZZZZZZZZZZZZZZZZZ#XXXXXXXXXXXXXXXXXXXX##",
		"##BBBBBBB#ZZZZZZZZZZZZZZZZZ#XXXXXXXXXXXXXXXXXXXX##",
		"##BBBBBBB ZZZZZZZZZZZZZZZZZ#XXXXXXXXXXXXXXXXXXXX##",   # no-tr
		"##BBBBBBB ZZZZZZZZZZZZZZZZZ#XXXXXXXXXXXXXXXXXXXX##",   # no-tr
		"##BBBBBBB#ZZZZZZZZZZZZZZZZZ#XXXXXXXXXXXXXXXXXXXX##",
		"##BBBBBBB#ZZZZZZZZZZZZZZZZZ#XXXXXXXXXXXXXXXXXXXX##",
		"##BBBBBBB#ZZZZZZZZZZZZZZZZZ#XXXXXXXXXXXXXXXXXXXX##",
		"##BBBBBBB#ZZZZZZZZZZZZZZZZZ#XXXXXXXXXXXXXXXXXXXX##",
		"##BBBBBBB#ZZZZZZZZZZZZZZZZZ#XXXXXXXXXXXXXXXXXXXX##",
		"#################  ##################  ###########",   # no-tr
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"##VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV##",
		"########################EE########################",
		"########################EE########################",
	],
}

# (27 nov, el dueño) la sala de venta inundada de la electrónica: el agua con corriente (Peligros.agua) y, entre ella, un camino
# seco, uno solo y sin atajos (el agua te echa para atrás, agua.gd), hasta la sala de juegos (donde está el cuadro que corta la
# luz). Un dibujo por versión, tal como se ve en la pantalla ("abajo": la puerta de la calle abajo; "arriba": la inversa), con una letra por casilla de la sala:
#   ~  agua         .  seco         C  agua, y ahí cae el cable pelado desde la pared de arriba
# (28 nov, el dueño) rehecho con los muebles de ahora: el camino largo alrededor de la fila del centro (góndolas y caja, Catalogo,
# "tienda-electronica"). En la normal, de la entrada (debajo de la caja) a la izquierda por debajo de la fila, arriba por su punta
# izquierda y a la derecha por encima hasta la puerta de la sala de juegos; en la inversa, lo mismo dado la vuelta (de la entrada de
# arriba a la izquierda por encima, abajo por la punta y a la derecha por debajo). Los huecos entre las parejas y la caja, agua: sin atajos.
# Las 3 últimas filas, que tapa la cara de la pared de abajo, agua menos el paso de la entrada (normal) o de la sala de juegos (inversa)
# Las tiendas con el agua quitada (sin su laberinto ni su charco con corriente: Peligros.de_tienda); se quitó a la electrónica del 28 nov
# mientras se rehacían sus muebles, y se vuelve a quitar poniéndola aquí
const SIN_AGUA: Array = []
const LABERINTOS := {
	"electronica": {
		"abajo": [
			"~~~C~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~..~~~~~~~~~",
			"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~..~~~~~~~~~",
			"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~..~~~~~~~~~",
			"~~~..................................~~~~~~~~~",
			"~~~..................................~~~~~~~~~",
			"~~~..~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
			"~~~..~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
			"~~~..~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
			"~~~.....................~~~~~~~~~~~~~~~~~~~~~~",
			"~~~.....................~~~~~~~~~~~~~~~~~~~~~~",
			"~~~~~~~~~~~~~~~~~~~~~~..~~~~~~~~~~~~~~~~~~~~~~",
			"~~~~~~~~~~~~~~~~~~~~~~..~~~~~~~~~~~~~~~~~~~~~~",
			"~~~~~~~~~~~~~~~~~~~~~~..~~~~~~~~~~~~~~~~~~~~~~",
		],
		"arriba": [
			"~~~C~~~~~~~~~~~~~~~~~~..~~~~~~~~~~~~~~~~~~~~~~",
			"~~~~~~~~~~~~~~~~~~~~~~..~~~~~~~~~~~~~~~~~~~~~~",
			"~~~~~~~~~~~~~~~~~~~~~~..~~~~~~~~~~~~~~~~~~~~~~",
			"~~~.....................~~~~~~~~~~~~~~~~~~~~~~",
			"~~~.....................~~~~~~~~~~~~~~~~~~~~~~",
			"~~~..~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
			"~~~..~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
			"~~~..~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
			"~~~..................................~~~~~~~~~",
			"~~~..................................~~~~~~~~~",
			"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~..~~~~~~~~~",
			"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~..~~~~~~~~~",
			"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~..~~~~~~~~~",
		],
	},
}

# Los tipos de local de ese edificio ("centro": las tiendas; "torre": sus salas), sin la joyería (no se sortea) ni la
# sala del jefe de la torre ("solo_jefe")
static func de_edificio(edificio: String) -> Array:
	return TIPOS.keys().filter(func(t): return t != "joyeria" and not TIPOS[t].get("solo_jefe", false) and TIPOS[t].get("edificio", "centro") == edificio)


# El plano de un local (PLANOS; el de otro tipo si lo dice su "plano")
static func plano_de(tipo: String) -> Array:
	return PLANOS[TIPOS.get(tipo, {}).get("plano", tipo)]


# El nombre de una tienda ("supermercado"...), ya traducido: para enseñarlo
static func nombre(tipo: String) -> String:
	return Idioma.t(TIPOS[tipo].nombre)


# Lo que pone su letrero de neón, ya traducido (corto y en mayúsculas: se pinta con la fuente del juego encima de la
# puerta, neon.gd)
static func neon(tipo: String) -> String:
	return Idioma.t(TIPOS[tipo].neon)


# Genera una tienda del tipo "tipo". "jefe": la del jefe de la planta (de momento, el mismo local diáfano y
# destrozado de la portera). "lado": dónde está la puerta al pasillo, "abajo" o "arriba". La semilla ya no se usa (M77: las
# tiendas son fijas); Planta la sigue sacando del dado para que lo demás de la planta salga igual
static func generar(_semilla: int, tipo: String, jefe := false, lado := "abajo") -> Dictionary:
	if jefe:
		var local := Apartamento.generar(true, lado)
		local.salas[0].nombre = "Tienda destrozada"   # [traducir]
		local.tipo = "tienda"   # sus muebles, los de "jefe-tienda" del catálogo (no los del salón de un piso)
		return local
	return del_plano(tipo, lado)   # M77: todas las tiendas, fijas (PLANOS)


# M77: la tienda de ese tipo, siempre la misma, sacada de su plano (PLANOS). "fijo": sus muebles son los puestos a mano
# (Muebles.de_tienda), no los del sorteo
static func del_plano(tipo: String, lado: String) -> Dictionary:
	# el charco (~) es sala de venta: se apuntan sus casillas y se lee como una V
	var plano: Array = plano_de(tipo).duplicate()
	var agua := []
	for f in plano.size():
		for c in plano[f].length():
			if plano[f][c] == "~":
				agua.append(Vector2i(c, f))
		plano[f] = plano[f].replace("~", "V")
	# la puerta del aseo de la tienda de ropa (18 nov, el dueño): movida para que quede en el medio de lo que se ve del aseo. En la tienda
	# normal, 3 filas más arriba que en el plano (con la pared alta, el aseo se ve más corto por arriba); en la inversa, una fila más
	# arriba (en el plano va una más abajo: al voltearse, sube)
	if tipo == "ropa":
		var sube_puerta: int = -3 if lado == "abajo" else 1
		var puerta: Array = []
		for f in plano.size():
			if plano[f].begins_with("##BBBBBBB "):
				puerta.append(f)
		for f in puerta:
			plano[f] = plano[f].substr(0, 9) + "#" + plano[f].substr(10)
		for f in puerta:
			plano[f + sube_puerta] = plano[f + sube_puerta].substr(0, 9) + " " + plano[f + sube_puerta].substr(10)
	# las puertas de los dos aseos del restaurante (28 nov, el dueño: centradas, no tan abajo): en el plano, en las dos primeras filas de
	# cada aseo (2-3 y 8-9), que en la normal la pared del medio y su cara tapan las de abajo y es lo que se ve del suelo; en la inversa,
	# en las dos últimas (5-6 y 12-13), que al voltearse quedan también arriba del suelo que se ve
	if tipo == "restaurante" and lado == "arriba":
		for f in [2, 3, 8, 9]:
			plano[f] = plano[f].substr(0, 9) + "#" + plano[f].substr(10)
		for f in [5, 6, 12, 13]:
			plano[f] = plano[f].substr(0, 9) + " " + plano[f].substr(10)
	# la puerta del vestuario al lavado del laboratorio de la torre (16 dic, el dueño: el fregadero, abajo a la izquierda del lavado): en la
	# normal, una fila más arriba que en el plano (22-23), para que quepa debajo; en la inversa, dos más abajo (25-26), que al voltearse
	# queda arriba del todo de lo que se ve del lavado (la pared de producción y su cara tapan sus tres filas de abajo), con el fregadero
	# debajo. La del lavado a los residuos, donde está
	if tipo == "laboratorio":
		for f in [23, 24]:
			plano[f] = plano[f].substr(0, 30) + "#" + plano[f].substr(31)
		for f in ([22, 23] if lado == "abajo" else [25, 26]):
			plano[f] = plano[f].substr(0, 30) + " " + plano[f].substr(31)
		# y en la inversa, la del lavado a los residuos, una fila más abajo en el plano (24-25), que al voltearse sube: así no queda
		# pegada al carro jaula de los residuos (16 dic, el dueño)
		if lado == "arriba":
			plano[23] = plano[23].substr(0, 40) + "#" + plano[23].substr(41)
			plano[25] = plano[25].substr(0, 40) + " " + plano[25].substr(41)
	var t := Apartamento.del_plano(plano, LETRAS)
	t.tipo = tipo
	t.fijo = true
	if not agua.is_empty():
		var filas: int = plano.size()
		t.agua = agua if lado == "abajo" else agua.map(func(k): return Vector2i(k.x, filas - 1 - k.y))
	describir(t)
	var malos := Apartamento.fallos(t)
	if t.salas.size() == 1:   # (la Sala de especímenes, diáfana: su única sala no tiene puertas a otras)
		malos = malos.filter(func(m): return not m.ends_with(" sin puerta"))   # no-tr
	if not malos.is_empty():
		push_error("El plano de la tienda %s (Tienda.PLANOS) está mal: %s" % [tipo, ", ".join(malos)])
	if lado == "arriba":
		Apartamento.voltear(t)
	t.lado = lado
	if LABERINTOS.has(tipo) and not SIN_AGUA.has(tipo):
		inundar(t, LABERINTOS[tipo][lado])
	return t


# La sala de venta inundada (LABERINTOS): sus casillas de agua ("agua") y la del cable ("cable"), ya en su sitio de la tienda
static func inundar(t: Dictionary, dibujo: Array) -> void:
	var venta: Dictionary = t.salas.filter(func(s): return s.uso == "tienda")[0]
	t.agua = []
	for f in dibujo.size():
		for c in dibujo[f].length():
			var k := Vector2i(venta.c0 + c, venta.f0 + f)
			if dibujo[f][c] != ".":
				t.agua.append(k)
			if dibujo[f][c] == "C":
				t.cable = k


# Como Apartamento.describir, con los nombres de las tiendas: la sala de venta se llama como la tienda
static func describir(t: Dictionary) -> void:
	for s in t.salas:
		var uso: String = s.uso
		s.uso = "salon"   # Apartamento.describir solo conoce los de los pisos: se le presta uno y se devuelve
		s.uso_real = uso
	Apartamento.describir(t)
	for s in t.salas:
		s.uso = s.uso_real
		s.erase("uso_real")
		s.nombre = TIPOS[t.tipo].get("venta", TIPOS[t.tipo].nombre) if s.uso == "tienda" else NOMBRES[s.uso]
		if t.tipo == "restaurante" and s.uso == "bano":   # (28 nov) los dos aseos del restaurante son de los clientes
			s.nombre = "Baño"
