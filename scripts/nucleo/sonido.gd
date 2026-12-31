# Los efectos de sonido (como src/sfx.js del JS): no hay archivos de audio, cada efecto son unas notas
# sintetizadas (onda cuadrada, triangular, senoidal o de sierra que baja o sube de tono y se apaga, o ruido: un siseo).
# La primera vez que suena un efecto se "graba" en memoria y luego se reutiliza.
#
# Es un nodo que siempre está (autoload en project.godot), así que desde cualquier script:
#     Sonido.tocar("compra")
#
# Los buses de audio están en default_bus_layout.tres: Master (con un compresor para que muchos efectos a
# la vez no saturen), Efectos y Musica.
# Con --captura (la prueba sin jugar) arranca sin sonido, como el modo ?pruebas del JS.
#
# La música de fondo: canciones hechas aquí, partidas en capas (la base y la batería, la melodía o el ritmo) que
# suenan a la vez y siempre juntas, cada una en su .ogg (cada canción tiene su partitura en tools/<canción>.mjs, que saca
# assets/musica/<canción>-<capa>.ogg ya con su volumen). Suena en bucle sin cortes (el final empalma con el principio)
# y lo que cambia es qué capas se oyen: según el momento y cuántos zombis hay despiertos (MOMENTOS). Al cambiar a un
# momento con otra canción, la nueva entra mientras la vieja se apaga:
#     Sonido.musica("menu")       # "menu" (los menús y explorar las plantas), "horda", "jefe" o "" (se apaga despacio)
# Dentro de la partida, "menu" pone la canción de explorar de ese edificio (EXPLORAR): la partida dice en qué edificio se
# juega con Sonido.edificio (y el menú principal lo deja en "").
#     Sonido.jingle(true)         # la melodía corta de victoria (false: la de derrota)
#
# Cuando el juego no se ve o no se está usando (otra app u otra pestaña, la pantalla del móvil bloqueada, la ventana
# sin foco, en el ordenador y en el navegador) se quita todo el sonido, y vuelve al volver: si no, la música seguía
# sonando fuera del juego.
extends Node

const MEZCLA := 22050        # muestras por segundo: de sobra para estos pitidos y gasta la mitad
const VOCES := 16            # cuántos efectos pueden sonar a la vez
# Para que el mismo efecto no suene siempre idéntico (doscientos porrazos seguidos parecerían una máquina), cada vez
# que suena cambia un poco al azar el tono (un 6 % más agudo o más grave como mucho) y el volumen. Los que llevan
# ruido (los disparos de pistola, el chorro de ácido...) se graban además varias veces: el siseo sale distinto en cada una
const TONO := 0.06
const VOLUMEN := 1.5         # decibelios, más alto o más bajo
const VERSIONES := 3

# Cada efecto: sus notas [frecuencia, duración, onda, volumen, deslizar (Hz al final), retraso] y,
# si no debe repetirse muy seguido, "hueco" (milisegundos mínimos entre dos). Los números, los del JS.
# "fijo": suena siempre igual (los de los menús y los avisos y melodías: el jefe, la alarma, el latido...).
const EFECTOS := {
	"disparo": {"hueco": 60, "notas": [[620, 0.05, "cuadrada", 0.012, -250]]},        # shoot
	"golpe": {"hueco": 40, "notas": [[240, 0.06, "cuadrada", 0.025, -120]]},          # hit (zombi herido)
	"muerte": {"hueco": 50, "notas": [[300, 0.12, "triangulo", 0.07, 400]]},          # kill
	"moneda": {"hueco": 45, "notas": [[988, 0.05, "cuadrada", 0.025], [1319, 0.08, "cuadrada", 0.025, 0, 0.05]]},
	"mutageno": {"hueco": 45, "notas": [[420, 0.06, "seno", 0.035, 260], [760, 0.07, "seno", 0.03, 180, 0.05]]},   # el mutágeno (burbujeo)
	# un punto de mutágeno al llenar su barra (19 nov; partida.llenar_mutageno): seis notas rápidas hacia arriba, como subir
	# de nivel en una consola vieja (el dueño la eligió entre cinco)
	"mutageno_punto": {"fijo": true, "notas": [[523, 0.06, "cuadrada", 0.035, 0, 0.0], [659, 0.06, "cuadrada", 0.035, 0, 0.06],
		[784, 0.06, "cuadrada", 0.035, 0, 0.12], [1047, 0.06, "cuadrada", 0.035, 0, 0.18], [1319, 0.06, "cuadrada", 0.035, 0, 0.24],
		[1568, 0.2, "cuadrada", 0.035, 0, 0.30]]},
	"gema": {"fijo": true, "notas": [[1200, 0.08, "seno", 0.06], [1800, 0.15, "seno", 0.05, 0, 0.07]]},
	"dano": {"notas": [[180, 0.25, "sierra", 0.06, -90]]},                             # hurt
	"esquiva": {"notas": [[260, 0.12, "seno", 0.05, 420]]},                            # dash
	"puerta": {"notas": [[400, 0.1, "triangulo", 0.06, 200], [600, 0.15, "triangulo", 0.05, 300, 0.08]]},
	"limpio": {"fijo": true, "notas": [[523, 0.14, "cuadrada", 0.035, 0, 0.0], [659, 0.14, "cuadrada", 0.035, 0, 0.09],
		[784, 0.14, "cuadrada", 0.035, 0, 0.18], [1047, 0.14, "cuadrada", 0.035, 0, 0.27]]},   # clear
	"compra": {"fijo": true, "notas": [[880, 0.07, "cuadrada", 0.03], [1175, 0.1, "cuadrada", 0.03, 0, 0.07]]},   # buy
	"no": {"fijo": true, "notas": [[150, 0.15, "cuadrada", 0.04, -40]]},                             # nope
	"barrido": {"hueco": 40, "notas": [[520, 0.1, "triangulo", 0.035, -380]]},        # swing (cuerpo a cuerpo)
	# el combate nuevo (combate.gd): levantar la guardia, parar un golpe, el golpe cargado lleno y el golpe fuerte
	"alzar": {"notas": [[700, 0.07, "triangulo", 0.03, 500]]},
	"parry": {"notas": [[2093, 0.3, "seno", 0.07, -20], [3136, 0.24, "seno", 0.045, -20], [4186, 0.16, "triangulo", 0.03, 0],
		[110, 0.16, "seno", 0.12, -50]]},
	"cargado": {"notas": [[880, 0.12, "seno", 0.045, 440], [1320, 0.16, "triangulo", 0.025, 220]]},
	"golpazo": {"hueco": 40, "notas": [[110, 0.2, "seno", 0.13, -60], [900, 0.06, "ruido", 0.05, -600]]},
	"porrazo": {"hueco": 40, "notas": [[150, 0.09, "cuadrada", 0.05, -70], [90, 0.12, "triangulo", 0.06, -30]]},
	# la pistola suena distinta según dónde dispares (acustica_en, en mapa.gd): un chasquido de ruido, un golpe grave y lo
	# que rebota. Seca al aire libre o entre muebles blandos; con eco en pasillos y salas grandes; con un rebote
	# corto en los cuartos pequeños de azulejo o metal
	"pistola_seca": {"hueco": 50, "notas": [[4500, 0.05, "ruido", 0.05, -3200], [160, 0.09, "seno", 0.07, -110],
		[1500, 0.18, "ruido", 0.016, -1000, 0.03]]},
	"pistola_eco": {"hueco": 50, "notas": [[6000, 0.04, "ruido", 0.05, -4000], [2000, 0.12, "ruido", 0.03, -1600],
		[120, 0.13, "triangulo", 0.07, -70], [700, 0.4, "ruido", 0.014, -400, 0.06]]},
	"pistola_duro": {"hueco": 50, "notas": [[3000, 0.06, "ruido", 0.045, -2400], [140, 0.1, "seno", 0.07, -90],
		[2500, 0.04, "ruido", 0.022, -1800, 0.035], [1000, 0.12, "ruido", 0.01, -600, 0.05]]},
	"escopeta": {"notas": [[120, 0.2, "sierra", 0.07, -60], [700, 0.1, "cuadrada", 0.035, -600]]},
	# el lanzagranadas (6 nov): un «bloop» hueco y grave, con un soplo de ruido, y la granada sale silbando
	"lanzagranadas": {"notas": [[180, 0.16, "seno", 0.09, -110], [2500, 0.08, "ruido", 0.03, -1800],
		[70, 0.2, "triangulo", 0.07, -25, 0.01], [900, 0.25, "seno", 0.012, -500, 0.06]]},
	"pitido": {"fijo": true, "notas": [[1200, 0.06, "cuadrada", 0.03]]},                             # beep (mecha)
	"explosion": {"notas": [[90, 0.45, "sierra", 0.09, -60], [50, 0.5, "triangulo", 0.1, -20, 0.02],
		[400, 0.15, "cuadrada", 0.04, -350]]},
	"latigazo": {"notas": [[300, 0.12, "sierra", 0.05, 500]]},                         # whip
	"escupitajo": {"notas": [[260, 0.12, "seno", 0.06, -180]]},                        # spit
	"chof": {"hueco": 60, "notas": [[140, 0.12, "triangulo", 0.06, -80], [500, 0.06, "seno", 0.03, -300]]},
	"lanzar": {"notas": [[300, 0.16, "seno", 0.05, 260]]},                             # toss
	"fuego": {"notas": [[120, 0.5, "sierra", 0.05, -60], [700, 0.3, "sierra", 0.015, -500, 0.05]]},
	# la llamarada del lanzallamas: suena mientras sale, un rugido que se repite pisándose (llamarada.gd)
	"llamarada": {"hueco": 200, "notas": [[95, 0.26, "sierra", 0.035, -25], [420, 0.18, "sierra", 0.01, -250, 0.02]]},
	# el chorro del lanza ácido: un siseo de agua a presión (fino y grave a la vez) que se repite pisándose (llamarada.gd)
	"chorro_acido": {"hueco": 120, "notas": [[3200, 0.2, "ruido", 0.018, -1400], [900, 0.17, "ruido", 0.012, -300, 0.03]]},
	# el chorro del lanza hielo: un soplido de gas frío (más agudo y suave que el del ácido) con un tintineo de cristalitos
	"chorro_hielo": {"hueco": 130, "notas": [[5200, 0.22, "ruido", 0.014, -2600], [1700, 0.2, "ruido", 0.009, -500, 0.02],
		[3100, 0.04, "triangulo", 0.004, 500, 0.09]]},
	# el rayo del lanza rayos: un zumbido grave con chasquidos agudos, que se repite pisándose (llamarada.gd)
	"rayo": {"hueco": 90, "notas": [[110, 0.12, "sierra", 0.03, 50], [3000, 0.05, "ruido", 0.016, -2200, 0.015],
		[1700, 0.04, "cuadrada", 0.008, -900, 0.06]]},
	"gota": {"hueco": 150, "notas": [[1500, 0.06, "seno", 0.01, -900]]},   # la gota del lanza ácido llega al suelo (goteo.gd)
	"chisporroteo": {"hueco": 450, "notas": [[1800, 0.12, "sierra", 0.012, -900]]},    # sizzle (quemarse)
	"curar": {"notas": [[660, 0.1, "seno", 0.05, 200], [990, 0.16, "seno", 0.045, 300, 0.08]]},
	"disparo_aliado": {"hueco": 70, "notas": [[760, 0.05, "cuadrada", 0.018, -550]]},
	# el superviviente encerrado: tres golpes en la puerta y un grito (de cerca y, desde el pasillo, flojito)
	"socorro": {"fijo": true, "notas": [[170, 0.07, "cuadrada", 0.06, -60, 0.0], [170, 0.07, "cuadrada", 0.06, -60, 0.15],
		[170, 0.07, "cuadrada", 0.06, -60, 0.3], [760, 0.4, "seno", 0.025, -260, 0.45]]},
	"socorro_lejos": {"fijo": true, "notas": [[150, 0.06, "cuadrada", 0.02, -50, 0.0], [150, 0.06, "cuadrada", 0.02, -50, 0.15],
		[150, 0.06, "cuadrada", 0.02, -50, 0.3], [700, 0.35, "seno", 0.01, -240, 0.45]]},
	# una puerta de dentro que se abre (mapa/puerta_bano.gd): el chirrido de las bisagras y el golpecito contra el tope
	"crujido": {"hueco": 120, "notas": [[190, 0.2, "sierra", 0.016, 130], [300, 0.1, "sierra", 0.01, -110, 0.15],
		[95, 0.07, "triangulo", 0.045, -30, 0.26]]},
	# la rata topo del animalario (zombi_rata.gd): la tierra y las placas del suelo que se levantan
	"cavar": {"hueco": 110, "notas": [[900, 0.14, "ruido", 0.022, -600], [82, 0.12, "triangulo", 0.05, -30],
		[1500, 0.04, "ruido", 0.012, -700, 0.06]]},
	# la ducha de aire del laboratorio de la torre (mapa/ducha_aire.gd): sus puertas de cristal, que se deslizan, y el soplido al limpiar
	"corredera": {"hueco": 120, "notas": [[1100, 0.22, "ruido", 0.014, -500], [130, 0.07, "triangulo", 0.035, -40, 0.2]]},
	"ducha_aire": {"hueco": 300, "notas": [[5200, 1.1, "ruido", 0.03, -1800], [1600, 1.3, "ruido", 0.022, -500, 0.04]]},
	"portazo": {"notas": [[110, 0.16, "cuadrada", 0.07, -50], [70, 0.22, "triangulo", 0.08, -20, 0.03]]},
	"clonc": {"hueco": 70, "notas": [[1500, 0.04, "cuadrada", 0.04, -400], [620, 0.16, "triangulo", 0.05, -120, 0.02]]},   # el escudo del antidisturbios
	"boing": {"hueco": 120, "notas": [[150, 0.22, "triangulo", 0.08, 330], [300, 0.12, "seno", 0.03, 200, 0.06]]},   # la mascota salta o rebota
	"pisoton": {"notas": [[75, 0.3, "triangulo", 0.12, -40], [150, 0.14, "cuadrada", 0.05, -90]]},   # la mascota cae del salto
	"cuchillos": {"hueco": 80, "notas": [[1300, 0.1, "sierra", 0.016, -800], [900, 0.08, "sierra", 0.012, -500, 0.05]]},   # el cocinero los lanza
	"clavado": {"hueco": 60, "notas": [[1100, 0.03, "cuadrada", 0.02, -600], [200, 0.08, "triangulo", 0.05, -70, 0.01]]},    # y se clavan
	"silbato": {"fijo": true, "notas": [[2700, 0.1, "seno", 0.045, 150], [2900, 0.4, "seno", 0.05, -200, 0.13]]},   # el guardia
	"tijeras": {"hueco": 60, "notas": [[2400, 0.03, "cuadrada", 0.03, -800], [1900, 0.05, "cuadrada", 0.03, -600, 0.07]]},   # la modista
	"alfiler": {"hueco": 40, "notas": [[2600, 0.03, "triangulo", 0.012, 900]]},
	"chillido": {"notas": [[1150, 0.3, "sierra", 0.035, -450], [980, 0.45, "cuadrada", 0.022, -380, 0.1]]},   # el grito de la dependienta
	# el personal del laboratorio de la torre, mientras les quema el traje: sube de golpe y cae largo (peligros/personal_laboratorio.gd)
	"alarido": {"hueco": 180, "notas": [[560, 0.16, "sierra", 0.026, 230], [790, 0.55, "sierra", 0.024, -360, 0.15], [400, 0.5, "triangulo", 0.03, -170, 0.17]]},
	"jefe": {"fijo": true, "notas": [[110, 0.6, "sierra", 0.06, -40], [82, 0.8, "sierra", 0.05, -20, 0.2]]},
	"rugido": {"notas": [[160, 0.5, "sierra", 0.07, -90], [120, 0.6, "cuadrada", 0.04, -60, 0.05]]},
	"rotor": {"fijo": true, "hueco": 200, "notas": [[64, 0.07, "cuadrada", 0.03, -15], [60, 0.07, "cuadrada", 0.025, -15, 0.2]]},   # el helicóptero de Velaria
	# la escalera de cuerda del helicóptero se desenrolla: una fila de chasquidos, cada vez más seguidos y graves
	"cuerda": {"notas": [[1100, 0.03, "cuadrada", 0.02, -500, 0.0], [980, 0.03, "cuadrada", 0.02, -500, 0.2],
		[1100, 0.03, "cuadrada", 0.02, -500, 0.4], [900, 0.03, "cuadrada", 0.022, -450, 0.58], [1000, 0.03, "cuadrada", 0.022, -450, 0.74],
		[820, 0.03, "cuadrada", 0.024, -400, 0.9], [900, 0.03, "cuadrada", 0.024, -400, 1.04], [760, 0.03, "cuadrada", 0.026, -350, 1.16],
		[820, 0.03, "cuadrada", 0.026, -350, 1.27], [700, 0.04, "cuadrada", 0.03, -300, 1.37]]},
	"jeringa": {"notas": [[1800, 0.05, "seno", 0.03, 400], [240, 0.5, "sierra", 0.05, -150, 0.08]]},   # el gerente se pincha
	"mordisco": {"hueco": 60, "notas": [[520, 0.04, "cuadrada", 0.04, -300], [170, 0.09, "cuadrada", 0.05, -90, 0.06]]},   # el ¡ÑAM! del glotón (skin)
	"escobazo": {"hueco": 90, "notas": [[900, 0.12, "sierra", 0.018, -700]]},          # broom (la portera)
	# el Gymbro de metal (sus suplementos, gymbro.gd): un golpe que le da en el acero, el metal que le sube por el cuerpo
	# y el que le revienta al quedarse sin armadura. Tonos que no casan entre sí (como una campana) y se apagan despacio
	"acero": {"hueco": 70, "notas": [[3500, 0.03, "ruido", 0.03, -2000], [740, 0.4, "seno", 0.05, -8],
		[1187, 0.3, "seno", 0.03, -10], [1960, 0.2, "seno", 0.02, -15], [160, 0.07, "cuadrada", 0.03, -50]]},
	"metalizar": {"notas": [[220, 0.6, "sierra", 0.03, 500], [880, 0.7, "seno", 0.04, 0, 0.45],
		[1397, 0.6, "seno", 0.03, 0, 0.45], [2217, 0.4, "seno", 0.02, 0, 0.45], [3000, 0.1, "ruido", 0.02, -1500, 0.45]]},
	"chatarra": {"notas": [[2600, 0.25, "ruido", 0.04, -1800], [620, 0.3, "seno", 0.04, -200],
		[990, 0.25, "seno", 0.03, -300, 0.05], [1450, 0.2, "seno", 0.025, -400, 0.1], [110, 0.2, "cuadrada", 0.04, -40]]},
	"deshielo": {"hueco": 80, "notas": [[3200, 0.06, "ruido", 0.035, -1500], [2600, 0.07, "triangulo", 0.02, -300, 0.04],
		[3400, 0.06, "triangulo", 0.016, -400, 0.09], [2900, 0.08, "triangulo", 0.012, -500, 0.15]]},   # el hielo que revienta (zombi.deshelar)
	"cristal": {"hueco": 60, "notas": [[2200, 0.08, "cuadrada", 0.025, -800], [1500, 0.12, "triangulo", 0.03, 600, 0.03]]},
	"latido": {"fijo": true, "notas": [[70, 0.12, "seno", 0.18, -20], [60, 0.14, "seno", 0.14, -15, 0.16]]},   # heartbeat
	"disparo_zombi": {"hueco": 80, "notas": [[330, 0.08, "seno", 0.025, -150]]},       # enemyShot
	# armas de fuego: sin balas, sacar el cargador, meterlo, meter un cartucho y cambiar de arma
	# el superviviente forzando la cerradura en la horda (aliado.trastear): dos clics metálicos cortos
	"ganzua": {"hueco": 300, "notas": [[2300, 0.02, "cuadrada", 0.008], [1800, 0.025, "cuadrada", 0.007, 0, 0.07]]},
	"click": {"fijo": true, "hueco": 200, "notas": [[1600, 0.03, "cuadrada", 0.025]]},
	# la rueda de la cámara acorazada de la joyería (rueda_caja.gd, 1 dic): el tic de cada número, el clic grave del número
	# bueno (un chasquido y un golpecito hueco) y el golpe seco de un fallo
	"rueda_tic": {"hueco": 35, "notas": [[3200, 0.012, "ruido", 0.018, -1800], [2100, 0.012, "cuadrada", 0.006]]},
	"rueda_clic": {"fijo": true, "notas": [[2600, 0.02, "ruido", 0.05, -1800], [180, 0.09, "seno", 0.09, -70],
		[95, 0.08, "triangulo", 0.05, -20, 0.01]]},
	"rueda_fallo": {"fijo": true, "notas": [[1400, 0.04, "ruido", 0.05, -1100], [110, 0.16, "cuadrada", 0.06, -45],
		[70, 0.14, "triangulo", 0.07, -20, 0.02]]},
	"recargar": {"notas": [[520, 0.05, "cuadrada", 0.025, -200], [260, 0.06, "triangulo", 0.04, -80, 0.06]]},
	"recargado": {"notas": [[300, 0.05, "cuadrada", 0.035, 200], [1400, 0.04, "cuadrada", 0.025, 0, 0.07]]},
	"cartucho": {"notas": [[700, 0.04, "cuadrada", 0.025, -300], [1200, 0.03, "cuadrada", 0.02, 0, 0.05]]},
	"cambiar": {"fijo": true, "notas": [[420, 0.07, "triangulo", 0.035, 260]]},                      # swap
	# el inventario y el baúl, arrastrando con el ratón o el dedo: un «pop» al levantar algo y un «toc» al dejarlo
	"coger": {"fijo": true, "hueco": 60, "notas": [[600, 0.06, "seno", 0.05, 500]]},
	"soltar": {"fijo": true, "hueco": 60, "notas": [[260, 0.07, "triangulo", 0.07, -120], [1300, 0.02, "cuadrada", 0.01, -500]]},
	# los peligros del centro comercial: el calambrazo del agua, la chispa del cable pelado y el cuadro eléctrico
	"calambre": {"hueco": 300, "notas": [[95, 0.2, "cuadrada", 0.045, 25], [1500, 0.12, "sierra", 0.018, -1000, 0.01],
		[2600, 0.06, "cuadrada", 0.01, -1800, 0.08]]},
	"chispa": {"hueco": 150, "notas": [[2800, 0.03, "cuadrada", 0.007, -2000]]},
	"palanca": {"notas": [[220, 0.04, "cuadrada", 0.06, -120], [95, 0.1, "triangulo", 0.07, -30, 0.04]]},
	"apagon": {"notas": [[180, 0.7, "sierra", 0.03, -150, 0.05]]},                      # se va la corriente
	"encendido": {"notas": [[60, 0.45, "sierra", 0.03, 180, 0.05], [1400, 0.05, "cuadrada", 0.012, 0, 0.4]]},
	# el pitido de la tableta de la presidenta (laboratorio.gd) y un escape (las válvulas de riego, el laboratorio, las nubes de gas)
	"camara": {"hueco": 250, "notas": [[1900, 0.05, "cuadrada", 0.008, 0]]},
	"siseo": {"hueco": 300, "notas": [[5000, 0.5, "ruido", 0.012, -2000]]},
	# el presentador (minijefe de Torre Velaria): el acople del micrófono con su grito, el clac del foco al encenderse y
	# el estallido del cañón de confeti
	"microfono": {"hueco": 300, "notas": [[2400, 0.35, "seno", 0.02, 900, 0.0], [150, 0.4, "sierra", 0.06, -60, 0.05],
		[110, 0.35, "cuadrada", 0.035, -40, 0.1]]},
	"foco": {"hueco": 200, "notas": [[140, 0.06, "cuadrada", 0.06, -60], [900, 0.25, "seno", 0.012, 300, 0.05]]},
	# el becario: la fotocopiadora al copiar (el zumbido de la luz que pasa), las copias al deshacerse en papeles y el
	# traqueteo del carrito del correo
	"fotocopia": {"hueco": 300, "notas": [[180, 0.5, "sierra", 0.03, 120, 0.0], [1400, 0.4, "seno", 0.012, 600, 0.05]]},
	"papeles": {"hueco": 60, "notas": [[2500, 0.18, "ruido", 0.03, -1200, 0.0], [1200, 0.12, "ruido", 0.015, -400, 0.06]]},
	"carrito": {"hueco": 300, "notas": [[90, 0.5, "cuadrada", 0.03, 30, 0.0], [600, 0.45, "ruido", 0.012, -200, 0.0]]},
	"confeti": {"hueco": 120, "notas": [[260, 0.08, "cuadrada", 0.06, -180], [3000, 0.25, "ruido", 0.02, -1500, 0.02]]},
	# los eventos sorpresa (eventos.gd): la sirena de la alarma de incendios
	# (la de Torre Velaria es otra: alarma_torre, más abajo)
	"alarma": {"fijo": true, "hueco": 400, "notas": [[720, 0.4, "triangulo", 0.03, 380, 0.0], [1100, 0.4, "triangulo", 0.03, -380, 0.4],
		[720, 0.4, "triangulo", 0.03, 380, 0.8], [1100, 0.4, "triangulo", 0.03, -380, 1.2]]},
}

var grabados := {}       # nombre → sus versiones ya sintetizadas (AudioStreamWAV): una, o VERSIONES si lleva ruido
var ultimo := {}         # nombre → cuándo sonó (ms), para el "hueco"
var voces: Array[AudioStreamPlayer] = []
var siguiente := 0

# Cada canción: sus capas (assets/musica/<canción>-<capa>.ogg) y cuántos compases tiene (los de su partitura), para
# que empiece siempre al principio de uno. Dos capas por canción: la base, que suena siempre, y la que sube y baja
# (con tres, la web gastaba demasiada memoria: cada capa se guarda allí descomprimida, y otra vez cada vez que empieza)
const CANCIONES := {
	"sin-luz": {"compases": 24, "capas": ["base"]},                          # el menú principal (una sola capa; de terror, desde el 11 nov)
	"turno-de-noche": {"compases": 52, "capas": ["base", "melodia"]},        # las hordas
	"jefe-de-planta": {"compases": 44, "capas": ["base", "intensa"]},        # las salas de los jefes
	"planta-por-planta": {"compases": 36, "capas": ["base", "ritmo"]},       # explorar los Apartamentos
	"ultimas-rebajas": {"compases": 36, "capas": ["base", "ritmo"]},         # explorar el Centro comercial
	"junta-de-accionistas": {"compases": 36, "capas": ["base", "ritmo"]},    # explorar Torre Velaria
}
# Cada momento: su canción y qué capas se oyen según cuántos zombis hay despiertos (filas [desde cuántos, capas], de
# menos a más). Explorando, el ritmo entra en cuanto se despierta uno; en la horda, la melodía, cuando son MUCHOS; en
# la sala del jefe, la capa intensa entra cuando sale él (el jefe también está en el grupo "zombis")
const MUCHOS := 6
const MOMENTOS := {
	"menu": {"cancion": "sin-luz", "capas": [[0, ["base"]]]},
	"horda": {"cancion": "turno-de-noche", "capas": [[0, ["base"]], [MUCHOS, ["base", "melodia"]]]},
	"jefe": {"cancion": "jefe-de-planta", "capas": [[0, ["base"]], [1, ["base", "intensa"]]]},
	"explorar_apartamentos": {"cancion": "planta-por-planta", "capas": [[0, ["base"]], [1, ["base", "ritmo"]]]},
	"explorar_centro": {"cancion": "ultimas-rebajas", "capas": [[0, ["base"]], [1, ["base", "ritmo"]]]},
	"explorar_torre": {"cancion": "junta-de-accionistas", "capas": [[0, ["base"]], [1, ["base", "ritmo"]]]},
}
# La canción de explorar de cada edificio: su momento (el ritmo entra en cuanto se despierta un zombi). Fuera de la
# partida (edificio ""), "menu" es la del menú principal
const EXPLORAR := {"apartamentos": "explorar_apartamentos", "centro": "explorar_centro", "torre": "explorar_torre"}
var edificio := ""       # el edificio de la partida que se juega ("" en el menú principal)
const FUNDIDO := 3.0     # segundos que tarda en pasar de una canción a otra
const SUBE := 1.0        # segundos que tarda una capa en entrar...
const BAJA := 3.0        # ...y en irse,
const ESPERA := 5.0      # cuando lleva estos sin hacer falta (si no, con cada zombi que muere iría a saltos)
const MIRAR := 0.5       # cada cuánto se cuentan los zombis despiertos
var momento := ""        # lo que suena ahora
var cancion := ""        # y su canción
var capas := {}          # canción → sus reproductores, uno por capa ({capa: AudioStreamPlayer})
var fila := 0            # la fila de capas que suena (la de MOMENTOS[momento].capas)
var calma := 0.0         # segundos que lleva haciendo falta una fila más baja
var mirar := 0.0         # lo que falta para volver a contar los zombis
var final: AudioStreamPlayer   # el de la melodía corta del final (jingle)
var quieto := false      # sin sonido a propósito (el ajuste de Opciones, o la prueba con --captura)
var fuera := false       # el juego no se ve: sin sonido hasta que vuelva
var al_ocultar: JavaScriptObject   # (web) el aviso del navegador cuando la página se oculta o vuelve a verse


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS    # los clics de los menús suenan también en pausa
	for i in VOCES:
		var v := AudioStreamPlayer.new()
		v.bus = &"Efectos"
		add_child(v)
		voces.append(v)
	final = reproductor_musica()
	# (el trailer se graba con sus sonidos, y cualquier prueba con --grabar: para grabarla con el Movie Maker, --write-movie)
	if Captura.activa() and not ("--trailer" in OS.get_cmdline_user_args() or "--grabar" in OS.get_cmdline_user_args()):
		silenciar(true)
	musica_si(Guardado.cargar().ajustes.musica)
	poner_volumen()
	if OS.has_feature("web"):
		# en el navegador, sus avisos de "la página se ha ocultado" (cambiar de pestaña, bloquear el móvil...) y de
		# "la página ha perdido el foco": con la ventana detrás de otra o en otra pantalla, la página no está oculta
		# y la música seguía (como en el JS, que también miraba el foco)
		al_ocultar = JavaScriptBridge.create_callback(_visibilidad)
		JavaScriptBridge.get_interface("document").addEventListener("visibilitychange", al_ocultar)
		var ventana := JavaScriptBridge.get_interface("window")
		ventana.addEventListener("blur", al_ocultar)
		ventana.addEventListener("focus", al_ocultar)


func _visibilidad(_args: Array) -> void:
	fuera = bool(JavaScriptBridge.eval("document.hidden || !document.hasFocus()", true))
	aplicar_silencio()


# Fuera del navegador: cuando la ventana pierde el foco o la app pasa a segundo plano
func _notification(que: int) -> void:
	if OS.has_feature("web"):
		return
	if que == NOTIFICATION_APPLICATION_FOCUS_OUT or que == NOTIFICATION_APPLICATION_PAUSED:
		fuera = true
		aplicar_silencio()
	elif que == NOTIFICATION_APPLICATION_FOCUS_IN or que == NOTIFICATION_APPLICATION_RESUMED:
		fuera = false
		aplicar_silencio()


# Suena un efecto (si no sonó hace nada y lleva "hueco"), con su tono y su volumen un poco cambiados (si no es "fijo")
func tocar(nombre: String) -> void:
	var e: Dictionary = EFECTOS.get(nombre, {})
	if e.is_empty():
		push_error("Sonido: no existe el efecto " + nombre)
		return
	var ahora := Time.get_ticks_msec()
	if e.has("hueco") and ultimo.has(nombre) and ahora - int(ultimo[nombre]) < int(e.hueco):
		return
	ultimo[nombre] = ahora
	var versiones: Array = grabados.get_or_add(nombre, [])
	var grabado: AudioStreamWAV
	if versiones.size() < (VERSIONES if con_ruido(e.notas) else 1):
		grabado = sintetizar(e.notas)   # (las primeras veces que suena, se va grabando cada versión)
		versiones.append(grabado)
	else:
		grabado = versiones.pick_random()
	var varia: float = 0.0 if e.get("fijo", false) else TONO
	var v := voces[siguiente]
	siguiente = (siguiente + 1) % VOCES
	v.stream = grabado
	v.pitch_scale = 1.0 + randf_range(-varia, varia)
	v.volume_db = randf_range(-VOLUMEN, VOLUMEN) if varia > 0.0 else 0.0
	v.play()


# El gruñido de zombi del botón JUGAR del menú principal (menu_principal.gd) y del rugido del jefe de seguridad del centro
# comercial (zombi_guardia.gd, 17 nov); solo esos dos, a petición del dueño. De PixelLab
# (11 nov: los hechos con código sonaban a perro, a pájaro y a helicóptero). De seis tomas, el dueño eligió la primera, al
# doble de velocidad sin cambiarle el tono (ffmpeg atempo=2: 0,74 s), en mono, a -20 LUFS y con el final suave; el original,
# en tools/efectos/pixellab/grunido-1.wav (fuera de git). Va por su propio reproductor: si se pulsa otra vez mientras
# suena, empieza de nuevo (si no, se amontonarían); y no más de uno cada GRUNIDO_HUECO ms
const GRUNIDO: AudioStream = preload("res://assets/sonidos/grunido.ogg")
const GRUNIDO_HUECO := 150
var voz_grunido: AudioStreamPlayer
var ultimo_grunido := -100000

func grunir() -> void:
	var ahora := Time.get_ticks_msec()
	if ahora - ultimo_grunido < GRUNIDO_HUECO:
		return
	ultimo_grunido = ahora
	if voz_grunido == null:
		voz_grunido = AudioStreamPlayer.new()
		voz_grunido.bus = &"Efectos"
		voz_grunido.stream = GRUNIDO
		add_child(voz_grunido)
	voz_grunido.play()


# La sirena de la alarma de Torre Velaria (19 dic, el dueño): un zumbador con eco de PixelLab (tools/alarma_torre.py), en bucle y al compás de la
# luz roja de las paredes (neon_torre.gd). No se enciende y se apaga: mientras alguien la pida en cada fotograma, suena; si nadie la
# pide (se sale de allí, la pausa...), se va en un momento. "volumen", en decibelios; "compas", por dónde va el ciclo de la luz
const ALARMA_TORRE: AudioStream = preload("res://assets/sonidos/alarma-torre.ogg")   # (el bucle, en su .import)
const ALARMA_FUERTE := -17.0   # en la llegada, en el laboratorio y con las cámaras
const ALARMA_FLOJA := -24.0    # la del pasillo, que no para nunca
const ALARMA_OLVIDA := 250     # ms sin pedirla para que se vaya
const ALARMA_CAMBIA := 0.3     # lo que tarda en irse
var voz_alarma: AudioStreamPlayer
var alarma_quiere := 0.0       # lo fuerte que se ha pedido (de 0 a 1)

func alarma_torre(volumen: float, compas := 0.0) -> void:
	ultimo["alarma_torre"] = Time.get_ticks_msec()
	alarma_quiere = db_to_linear(volumen)
	if voz_alarma == null:
		voz_alarma = AudioStreamPlayer.new()
		voz_alarma.bus = &"Efectos"
		voz_alarma.stream = ALARMA_TORRE
		add_child(voz_alarma)
	if not voz_alarma.playing:
		voz_alarma.volume_linear = alarma_quiere
		voz_alarma.play(fposmod(compas, ALARMA_TORRE.get_length()))


func seguir_alarma(delta: float) -> void:
	if voz_alarma == null or not voz_alarma.playing:
		return
	var hasta := alarma_quiere if Time.get_ticks_msec() - int(ultimo.get("alarma_torre", -ALARMA_OLVIDA)) < ALARMA_OLVIDA else 0.0
	voz_alarma.volume_linear = move_toward(voz_alarma.volume_linear, hasta, delta / ALARMA_CAMBIA * db_to_linear(ALARMA_FUERTE))
	if voz_alarma.volume_linear <= 0.0001:
		voz_alarma.stop()


func con_ruido(notas: Array) -> bool:
	return notas.any(func(n: Array): return n[2] == "ruido")


# ── Música ──

func reproductor_musica() -> AudioStreamPlayer:
	var r := AudioStreamPlayer.new()
	r.bus = &"Musica"
	add_child(r)
	return r


# Cambia de momento. Si es otra canción, la nueva entra mientras la vieja se apaga; si es la misma (de la horda al
# jefe, o volver enseguida a la que se estaba apagando), sigue por donde iba y solo cambian sus capas
func musica(nuevo: String) -> void:
	if nuevo == "menu":
		nuevo = EXPLORAR.get(edificio, "menu")
	if nuevo == momento:
		return
	momento = nuevo
	var antes := cancion
	cancion = MOMENTOS[nuevo].cancion if nuevo != "" else ""
	if cancion != antes:
		for r in capas.get(antes, {}).values():
			fundir(r, 0.0, FUNDIDO if cancion != "" else 1.5, true)
	if cancion == "":
		return
	var arranca: bool = not capas.has(cancion) or not capas[cancion].values()[0].playing
	if arranca:
		poner_cancion()
	calma = 0.0
	mirar = MIRAR
	poner_fila(fila_de(despiertos()), FUNDIDO if cancion != antes else SUBE)


# Pone las capas de la canción a sonar en bucle, todas calladas (las sube poner_fila) y empezando a la vez al principio
# de un compás al azar, para que no suene siempre igual. En la web, siempre desde el principio: allí Godot, al acabar
# la canción, no vuelve al principio sino adonde empezó, y se repetía sin parar solo el último trozo (a veces, 9 segundos)
func poner_cancion() -> void:
	var c: Dictionary = CANCIONES[cancion]
	var r: Dictionary = capas.get_or_add(cancion, {})
	for capa in c.capas:
		if not r.has(capa):
			var ogg: AudioStreamOggVorbis = load("res://assets/musica/%s-%s.ogg" % [cancion, capa])
			ogg.loop = true   # el final empalma con el principio
			r[capa] = reproductor_musica()
			r[capa].stream = ogg
	var largo: float = r[c.capas[0]].stream.get_length()
	var desde: float = 0.0 if OS.has_feature("web") else randi_range(0, c.compases - 1) * largo / c.compases
	# Todas en el mismo instante: con el candado, el ordenador no se pone a mezclar el sonido entre una y otra (si lo
	# hiciera, alguna capa empezaría un poquito tarde y se oiría la batería descompasada del bajo)
	AudioServer.lock()
	for capa in c.capas:
		r[capa].volume_db = -80.0
		r[capa].play(desde)
	AudioServer.unlock()


# Cada medio segundo cuenta los zombis despiertos y sube o baja las capas: suben en cuanto hacen falta y bajan cuando
# llevan ESPERA segundos sin hacer falta
func _process(delta: float) -> void:
	seguir_alarma(delta)
	if cancion == "":
		return
	mirar -= delta
	if mirar > 0.0:
		return
	mirar = MIRAR
	var quiere := fila_de(despiertos())
	calma = calma + MIRAR if quiere < fila else 0.0
	if quiere > fila or calma >= ESPERA:
		poner_fila(quiere, SUBE if quiere > fila else BAJA)
		calma = 0.0


# Cuántos zombis hay despiertos: los dormidos de los apartamentos no cuentan, ni los que se están muriendo
func despiertos() -> int:
	var n := 0
	for z in get_tree().get_nodes_in_group("zombis"):
		if not z.get("dormido") and z.get("estado") != "muerto":
			n += 1
	return n


# La fila de capas del momento que toca con tantos zombis despiertos
func fila_de(zombis: int) -> int:
	var filas: Array = MOMENTOS[momento].capas
	var f := 0
	for i in filas.size():
		if zombis >= filas[i][0]:
			f = i
	return f


# Sube las capas de la fila y baja las demás, sin pararlas: siguen sonando calladas, al compás de las otras
func poner_fila(f: int, segundos: float) -> void:
	fila = f
	var suenan: Array = MOMENTOS[momento].capas[f][1]
	var r: Dictionary = capas[cancion]
	for capa in r:
		fundir(r[capa], 1.0 if capa in suenan else 0.0, segundos)


# Las capas que se oyen ahora (para la prueba --musica)
func capas_sonando() -> Array:
	var r: Dictionary = capas.get(cancion, {})
	return r.keys().filter(func(capa): return r[capa].playing and r[capa].volume_db > -40.0)


# Sube o baja el volumen de un reproductor poco a poco (con «parar», al llegar a 0 además se para). Si aún iba por la
# mitad de otro fundido, ese se corta: si no, al cambiar dos veces de momento muy seguido, el viejo pararía la canción nueva
func fundir(r: AudioStreamPlayer, hasta: float, segundos: float, parar := false) -> void:
	if not r.playing:
		return
	if r.has_meta("fundido"):
		(r.get_meta("fundido") as Tween).kill()
	var t := r.create_tween().set_ignore_time_scale()   # (no se frena en los parones de los golpes, Temblor.parar)
	r.set_meta("fundido", t)
	t.tween_method(func(v: float): r.volume_db = maxf(linear_to_db(v), -80.0), db_to_linear(r.volume_db), hasta, segundos)
	if parar:
		t.tween_callback(func():
			r.stop()
			liberar())


# Suelta las canciones que ya no suenan y que no van a volver pronto: la del menú en la partida, la de explorar de otro
# edificio y la de los jefes al salir de su sala. Así, en la web, no se guardan más de dos canciones a la vez (cada
# una ocupa allí mucha memoria, ver docs/WEB.md), y tres solo en la sala del jefe; la de las hordas se queda siempre
func liberar() -> void:
	var quedan := ["turno-de-noche", MOMENTOS[EXPLORAR.get(edificio, "menu")].cancion, cancion]
	for c in capas.keys():
		if c in quedan or capas[c].values().any(func(r: AudioStreamPlayer): return r.playing):
			continue
		for r in capas[c].values():
			r.queue_free()
		capas.erase(c)


# La melodía corta del final (como music.jingle del JS): sube si se gana, baja si se pierde. La música se apaga
func jingle(gana: bool) -> void:
	musica("")
	var notas := [0, 4, 7, 12, 7, 12, 16] if gana else [7, 6, 5, 4, 3, 2, 0]
	var raiz := 392.0 if gana else 196.0
	var dur := 0.12 if gana else 0.2
	var lista := []
	for i in notas.size():
		var largo := dur * (4.0 if i == notas.size() - 1 else 1.4)
		# el volumen del JS (0,05) por el de su música (0,55): las canciones ya están a ese nivel
		lista.append([raiz * pow(2.0, notas[i] / 12.0), largo, "cuadrada", 0.05 * 0.55, 0, 0.05 + i * dur])
	final.stream = sintetizar(lista)
	final.volume_db = 0.0
	final.play()


# Quita o pone todo el sonido (efectos y música)
func silenciar(si: bool) -> void:
	quieto = si
	aplicar_silencio()


func silenciado() -> bool:
	return quieto


func aplicar_silencio() -> void:
	AudioServer.set_bus_mute(0, quieto or fuera)


# El volumen de todo (Opciones → Audio, de 0 a 100; si no se dice, el guardado): 100 es el de siempre y 0, nada. Va al
# cuadrado, como lo oye el oído: a 50 suena a la mitad (sin eso, casi igual que a 100)
func poner_volumen(valor := -1) -> void:
	if valor < 0:
		valor = int(Guardado.ajuste("volumen"))
	AudioServer.set_bus_volume_db(0, linear_to_db(pow(valor / 100.0, 2.0)) if valor > 0 else -80.0)


# La música encendida o apagada (el ajuste del menú de pausa)
func musica_si(si: bool) -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Musica"), not si)


# Mezcla las notas de un efecto en un sonido de 16 bits, como hacía el navegador con sus osciladores:
# el tono va de la frecuencia a frecuencia + deslizar, y el volumen cae hasta casi nada, los dos en curva
func sintetizar(notas: Array) -> AudioStreamWAV:
	var largo := 0.0
	for n in notas:
		largo = maxf(largo, nota(n, 5, 0.0) + n[1] + 0.02)
	var muestras := PackedFloat32Array()
	muestras.resize(int(largo * MEZCLA) + 1)
	for n in notas:
		var f0: float = n[0]
		var dur: float = n[1]
		var onda: String = n[2]
		var vol: float = n[3]
		var f1 := maxf(30.0, f0 + nota(n, 4, 0.0))
		var empieza := int(nota(n, 5, 0.0) * MEZCLA)
		var cuantas := int(dur * MEZCLA)
		var fase := 0.0
		var azar := 0.0
		for i in cuantas:
			var t := float(i) / cuantas
			var antes := fase
			fase = fmod(fase + f0 * pow(f1 / f0, t) / MEZCLA, 1.0)
			# el ruido: un número al azar nuevo en cada vuelta (cuanto más agudo, más fino el siseo)
			if onda == "ruido" and fase < antes:
				azar = randf_range(-1.0, 1.0)
			muestras[empieza + i] += (azar if onda == "ruido" else forma(onda, fase)) * vol * pow(0.0001 / vol, t)
	var datos := PackedByteArray()
	datos.resize(muestras.size() * 2)
	for i in muestras.size():
		datos.encode_s16(i * 2, int(clampf(muestras[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MEZCLA
	wav.data = datos
	return wav


func nota(n: Array, i: int, si_no: float) -> float:
	return float(n[i]) if n.size() > i else si_no


# Una vuelta de cada onda (fase de 0 a 1), entre -1 y 1
func forma(onda: String, fase: float) -> float:
	match onda:
		"cuadrada": return 1.0 if fase < 0.5 else -1.0
		"triangulo": return 4.0 * fase - 1.0 if fase < 0.5 else 3.0 - 4.0 * fase
		"sierra": return 2.0 * fase - 1.0
	return sin(fase * TAU)
