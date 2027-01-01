# La partida: genera la planta (planta.gd), monta el sitio en el que está Johnny (mapa.gd) y, al cruzar una
# puerta, funde a negro y monta el del otro lado. Lo que se deja atrás no se tira: su mapa se guarda entero, con los
# zombis, los cuerpos, la sangre y lo que haya por el suelo, y al volver sigue todo como estaba (mapas). Lleva también
# la pantalla (vida, arma, avisos) y las reglas del mapa:
#   - Al entrar en un apartamento la puerta se cierra, y no se abre hasta que no queda ni un zombi.
#   - El apartamento de la jefa está cerrado con llave; la lleva un zombi al azar de los otros apartamentos y la suelta
#     al caer (zombi_de_la_llave).
#   - Al entrar, aparece la portera. Cuando cae, se abren las escaleras a la planta siguiente y Johnny arregla
#     el ascensor, que solo baja a la sala de mantenimiento y vuelve a esa planta (arreglar_ascensor).
#   - Después de la última planta, el edificio está limpio: cartel de victoria.
# La partida empieza en la sala de mantenimiento de la planta baja (por su puerta de la derecha se va a las viviendas
# de los supervivientes rescatados, mapa/viviendas.gd). Abajo, en la franja del muro, va el HUD (hud.gd)
# con el minimapa en el medio y, arriba del todo, el nombre del sitio (lugar). Esc o Start abren la pausa (menus.gd).
#
# Dinero y guardado (como game.js y game-combate.js del JS): los zombis sueltan billetes a veces (la portera,
# varios). Los dólares de la partida se guardan al acabarla: todos si completas el edificio; si caes (o abandonas),
# ninguno (M116, 16 nov: antes, la mitad). Al acabar
# (ganes, caigas o abandones) se guardan los récords y los zombis matados (guardado.gd).
#
# El ordenador de la sala de mantenimiento (ui/ordenador.gd): al arrimarse a su mesa, el juego se pausa y sale
# ConserjeOS, para comprar puntos de talento, subir talentos y comprar armas con los dólares ahorrados. Los
# talentos (talentos.gd) se aplican a Johnny al empezar la partida y al comprarlos. La taquilla (ui/taquilla.gd),
# igual: al arrimarse sale la ventanita para elegir la skin de Johnny (skins.gd).
#
# Para probar: F9, desde cualquier sitio, lleva a la sala de pruebas (sala_armas.gd) y, otra vez, de vuelta adonde
# se estaba. Allí, 1 a 8 sacan un zombi y Mayús + 1 a 0, un jefe, y la P abre el panel de pruebas (ui/panel_pruebas.gd): sacar jefes y zombis, encender y apagar las
# ayudas, ir a la exposición o a la sala de un jefe... Lo que pasa en la sala no cuenta (en_pruebas).
#
# Los tutoriales (tutoriales.gd, ui/tutorial.gd): la primera vez que Johnny se encuentra algo nuevo, una ventana con el
# juego parado explica qué pasa y cómo se hace (tutorial(); los de lo que cambia en Johnny o en la mochila, en
# mirar_tutoriales). En la sala de pruebas no salen, ni en la partida de prueba salvo en la suya (--tutorial).
#
# Con "-- --captura" no se juega esta, sino la partida de prueba (escenas/partida_prueba.tscn): la misma partida
# más las fotos y las comprobaciones, que están en scripts/pruebas/partida_prueba.gd.
extends Node2D

const ZOMBIS := {
	"normal": preload("res://escenas/personajes/zombi_normal.tscn"),
	# la vecina: dibujada entera con GPT (tools/zombi_gpt.py, 8 nov), igual que el vecino; sale en los apartamentos
	"vecina": preload("res://escenas/personajes/zombi_vecina.tscn"),
	# el policía y el militar (31 dic, el dueño): dos durmientes normales más, de zarpazos, de los apartamentos (tools/durmiente_uniforme.py)
	"durmiente_policia": preload("res://escenas/personajes/zombi_policia.tscn"),
	"durmiente_militar": preload("res://escenas/personajes/zombi_militar.tscn"),
	"cazador": preload("res://escenas/personajes/zombi_cazador.tscn"),   # el de su piso (M126; zombis/zombi_cazador.gd)
	"lento": preload("res://escenas/personajes/zombi_lento.tscn"),
	"rapido": preload("res://escenas/personajes/zombi_rapido.tscn"),
	"explosivo": preload("res://escenas/personajes/zombi_explosivo.tscn"),
	"tentaculos": preload("res://escenas/personajes/zombi_tentaculos.tscn"),
	"venenoso": preload("res://escenas/personajes/zombi_venenoso.tscn"),
	"portera": preload("res://escenas/personajes/portera.tscn"),
	"guardia": preload("res://escenas/personajes/zombi_guardia.tscn"),   # el de la llave maestra (centro comercial)
	"vigilante": preload("res://escenas/personajes/zombi_vigilante.tscn"),       # los del centro comercial
	"dependienta": preload("res://escenas/personajes/zombi_dependienta.tscn"),
	"unas": preload("res://escenas/personajes/zombi_unas.tscn"),   # el de las uñas: en todos los edificios desde el nivel 3
	"gigante": preload("res://escenas/personajes/zombi_gigante.tscn"),   # el durmiente grande de la Sala de especímenes (especimenes.gd)
	# el engendro (7 dic, de prueba): un durmiente normal, deforme y sin terminar, que sale de los tanques pequeños de la
	# Sala de especímenes (especimenes.gd); su dibujo, de 112 px reducido al alto de Johnny (assets/sources/engendro-gpt)
	"engendro": preload("res://escenas/personajes/zombi_engendro.tscn"),
	# el científico de la Sala de especímenes, ya convertido en durmiente (20 dic): uno normal, de zarpazos (de momento, solo F9)
	"durmiente_cientifico": preload("res://escenas/personajes/zombi_cientifico.tscn"),
	# el sujeto de pruebas de Velaria, ya convertido en durmiente (22 dic): gente normal encerrada con el mono naranja de
	# preso; uno normal, de zarpazos (de momento, solo F9; su dibujo, en assets/sources/durmiente-sujeto-gpt)
	"durmiente_sujeto": preload("res://escenas/personajes/zombi_sujeto.tscn"),
	# una secretaria de Velaria, ya convertida en durmiente (22 dic): con los cascos del teléfono, la blusa de volantes y la
	# falda de tubo; una normal, de zarpazos (en la horda de la llegada a la torre y en F9; su dibujo, en
	# assets/sources/durmiente-secretaria-gpt)
	"durmiente_secretaria": preload("res://escenas/personajes/zombi_secretaria.tscn"),
	# los dos de la morgue de la torre (23 dic, el dueño; de momento, solo F9): el forense, con delantal verde, mascarilla y guantes, y el
	# nomuerto, un muerto de los nichos, calvo, con la bata y la etiqueta en el pie. Normales, de zarpazos
	"durmiente_forense": preload("res://escenas/personajes/zombi_forense.tscn"),
	# la élite electrocutada de la Sala de servidores (31 dic): lanza descargas que rebotan (zombis/zombi_elite.gd)
	"durmiente_elite": preload("res://escenas/personajes/zombi_elite.tscn"),
	"nomuerto": preload("res://escenas/personajes/zombi_nomuerto.tscn"),
	# la masa de mutágeno de la Zona de residuos (31 dic): se divide en dos cada cuarto de vida (zombis/zombi_masa.gd)
	"masa": preload("res://escenas/personajes/zombi_masa.tscn"),
	# un directivo de Velaria, ya convertido en durmiente (22 dic): de traje, camisa blanca, corbata rosa y pelo blanco; uno
	# normal, de zarpazos (en la horda de la llegada a la torre y en F9; su dibujo, en assets/sources/durmiente-directivo-gpt)
	"durmiente_directivo": preload("res://escenas/personajes/zombi_directivo.tscn"),
	"durmiente_fuego": preload("res://escenas/personajes/zombi_fuego.tscn"),   # el durmiente de fuego del laboratorio de la torre (de momento, solo F9)
	# la rata topo obrera del animalario de la torre (20 dic): ataca por debajo del suelo (zombi_rata.gd)
	"rata": preload("res://escenas/personajes/zombi_rata.tscn"),
	"reina": preload("res://escenas/personajes/zombi_reina.tscn"),   # la reina de las ratas topo, mutada (animalario de la torre)
	"antidisturbios": preload("res://escenas/personajes/antidisturbios.tscn"),   # minijefes del centro comercial
	"mascota": preload("res://escenas/personajes/mascota.tscn"),
	"cocinero": preload("res://escenas/personajes/cocinero.tscn"),
	"modista": preload("res://escenas/personajes/modista.tscn"),
	"gerente": preload("res://escenas/personajes/gerente.tscn"),   # el jefe final del centro comercial (la azotea)
	"gloton": preload("res://escenas/personajes/gloton.tscn"),     # minijefes de los Apartamentos (docs/historial/JEFES_APARTAMENTOS.md)
	"gymbro": preload("res://escenas/personajes/gymbro.tscn"),
	"bombero": preload("res://escenas/personajes/bombero.tscn"),
	"cientifico_jefe": preload("res://escenas/personajes/cientifico_jefe.tscn"),   # el jefe final de los Apartamentos (la azotea)
	"directora": preload("res://escenas/personajes/directora.tscn"),   # minijefes de Torre Velaria (docs/historial/PLAN_TERCER_EDIFICIO.md)
	"informatico": preload("res://escenas/personajes/informatico.tscn"),
	"presentador": preload("res://escenas/personajes/presentador.tscn"),
	"becario": preload("res://escenas/personajes/becario.tscn"),
	"sujeto_1": preload("res://escenas/personajes/sujeto_1.tscn"),   # el jefe final de Torre Velaria (el laboratorio de la planta 10)
}
# Los jefes de planta: barra de vida grande, un 35 % más duros en cada planta (JEFE_POR_PLANTA) y, al caer, billetes,
# munición, objetos y la mutación (el jefe final de un edificio, el gerente, sin lo de la planta ni la mutación: final_de())
const JEFES := ["portera", "antidisturbios", "cocinero", "modista", "mascota", "gerente", "gloton", "gymbro", "bombero",
	"cientifico_jefe", "directora", "informatico", "presentador", "becario", "sujeto_1"]
const MAPA := preload("res://scripts/mapa/mapa.gd")
const MINIMAPA := preload("res://scripts/ui/minimapa.gd")
const BILLETE := preload("res://scripts/efectos/billete.gd")
const HUD := preload("res://scripts/ui/hud.gd")
const AMBIENTE := preload("res://scripts/ui/ambiente.gd")
const MENUS := preload("res://scripts/ui/menus.gd")
const ORDENADOR := preload("res://scripts/ui/ordenador.gd")
const TAQUILLA := preload("res://scripts/ui/taquilla.gd")
const PRESENTACION := preload("res://scripts/ui/presentacion.gd")
const CIENTIFICO := preload("res://scripts/mapa/cientifico.gd")
const TERMINAL := preload("res://scripts/mapa/terminal.gd")   # los ordenadores del código de Torre Velaria
const INVENTARIO := preload("res://scripts/ui/inventario.gd")
const PANEL_PRUEBAS := preload("res://scripts/ui/panel_pruebas.gd")
const REFUERZOS := 4               # los guardias que llegan al rugido del guardia en la planta baja... (M83: antes 2)
const REFUERZOS_POR_PLANTA := 2    # ...y 2 más en cada planta de arriba (17 nov: 4, 6, 8...; lo pidió el dueño)
const REFUERZOS_VELOCIDAD := 165.0 # y lo deprisa que corren (M83: antes 85, la de un vigilante normal)
# Lo que suelta el guardia además de la llave maestra (17 nov): un dólar por cada guardia que ha llamado y uno más (en la
# planta baja, 5; en la primera, 7...): guardias_del_rugido() + 1. Y llena la barra del mutágeno (MUTAGENO_ZOMBI)
# Los zombis aguantan más según el edificio (12 nov: con la pistola y la fregona se pasaba el juego entero), además de lo
# de cada planta (ZOMBI_POR_PLANTA): los Apartamentos son los de siempre. Los jefes de planta, algo menos por edificio
# (ya suben JEFE_POR_PLANTA); el jefe final y el guardia, con su vida de siempre (el guardia ya sube por planta)
const VIDA_EDIFICIO := {"apartamentos": 1.0, "centro": 1.5, "torre": 2.0}
const VIDA_EDIFICIO_JEFE := {"apartamentos": 1.0, "centro": 1.3, "torre": 1.6}
const JEFE_POR_PLANTA := 1.35     # los jefes de planta, su vida por cada planta que se sube (M72: antes 1,25)
const ZOMBI_POR_PLANTA := 0.1     # los demás zombis, vida y zarpazo de más por cada planta (M72: antes, nada)
const BILLETE_ZOMBI := 0.8         # lo que suelta cada durmiente además del mutágeno (15 nov, lo pidió el dueño): un billete
								   # el 80 % de las veces (soltar_premio_durmiente; antes, un 7 %)
# La sangre de cada tipo de zombi: el color de su piel (los trozos al reventar) y el de su mancha (del JS)
const PIELES := {"normal": Color("#8fc46a"), "lento": Color("#8fc46a"), "rapido": Color("#9ed36d"),
	"explosivo": Color("#c3d96b"), "tentaculos": Color("#86b8aa"), "venenoso": Color("#b5e655"), "portera": Color("#cbb994"),
	"vigilante": Color("#a6d655"), "dependienta": Color("#93c46a"), "guardia": Color("#a6d655"),
	"unas": Color("#768650"), "engendro": Color("#8fc46a"), "durmiente_cientifico": Color("#8fc46a"), "durmiente_sujeto": Color("#8fc46a"), "durmiente_elite": Color("#8fa055"), "durmiente_secretaria": Color("#8fc46a"), "durmiente_directivo": Color("#8fc46a"), "durmiente_policia": Color("#8fc46a"), "durmiente_militar": Color("#8fc46a"), "durmiente_forense": Color("#8fc46a"), "nomuerto": Color("#8fc46a"), "rata": Color("#8fc46a"), "reina": Color("#8fc46a"), "durmiente_fuego": Color("#d8d4cc"),
	"antidisturbios": Color("#3b4252"), "cocinero": Color("#8a9a6a"), "modista": Color("#93b07a"),
	"mascota": Color("#c9a13b"), "gerente": Color("#8f9f80"), "gloton": Color("#b9a06e"), "gymbro": Color("#c2b48a"),
	"bombero": Color("#6b6158"), "cientifico_jefe": Color("#d9d6c8"), "directora": Color("#9aa88a"),
	"informatico": Color("#a3a98c"), "presentador": Color("#a9a56e"), "becario": Color("#9fae86"),
	"sujeto_1": Color("#d6d2c4")}
const MANCHAS := {"explosivo": Color("#2b2633"), "venenoso": Color("#8fd13f"), "tentaculos": Color("#7b4fa0"), "masa": Color("#7a3dc8")}
const SANGRE := Color("#7a1f1a")   # la sangre de los demás: rojo oscuro (antes, verde oliva #5b7d3a)
const MUNICION_ZOMBI := 0.1        # ...y el 10 %, munición de un arma de fuego que lleve (sin ninguna, el billete; 16 nov: antes
								   # 0,2; 15 nov: antes 0,06, y solo si no había soltado otra cosa)
const ICONO_MP5 := preload("res://assets/ui/iconos/municion-mp5.png")   # la caja de munición con la MP5 en la mano
const BILLETES_JEFA := 10          # lo único que suelta cada jefe al caer, también el de la azotea (16 nov: antes 8, más
								   # munición, dos objetos y, fuera de los Apartamentos, cuatro materiales; hasta el 27 oct, 3)
# El mutágeno ya no cae al suelo (19 nov, lo pidió el dueño): cada zombi que matas llena una barra, encima de la de vida
# (hud.gd), y cada vez que llega al 100 % da un mutágeno y vuelve a empezar (llenar_mutageno). Lo que llena cada uno, en
# puntos de la barra (el que no está, como el vecino: el policía, el militar, dependienta, vigilante, maniquí...). Los jefes
# y los zombis que llama un jefe, nada
const MUTAGENO_ZOMBI := {"lento": 1, "normal": 2, "vecina": 2, "rapido": 3, "venenoso": 4, "tentaculos": 5,
	"explosivo": 5, "guardia": 5, "unas": 4, "durmiente_fuego": 5, "planta_madre": 20}
const MUTAGENO_OTRO := 2
const MUTAGENO_BARRA := 100   # lo que hay que llenar para un mutágeno
const CHAPA_UI := preload("res://scripts/ui/chapa.gd")   # (su MAXIMO, el tope)
# El tope de los dólares (lo ahorrado más lo de la partida: cartera) y del mutágeno: lo que cabe en el marcador del
# inventario, «MAX» (15 nov, lo pidió el dueño). Al llegar, los enemigos dejan de soltarlos y lo que hay en el suelo no
# se coge, hasta que se gaste algo
const TOPE: int = CHAPA_UI.MAXIMO
const ICONOS_LANZABLES := {"molotov": preload("res://assets/ui/iconos/molotov.png"),
	"granada": preload("res://assets/ui/iconos/granada.png"), "atraedora": preload("res://assets/ui/iconos/atraedora.png"),
	"congeladora": preload("res://assets/ui/iconos/congeladora.png")}
const FUNDIDO := 0.25      # segundos del fundido a negro al cruzar una puerta
const DESPERTAR := 2.4     # tras una derrota, lo que tarda Johnny en levantarse al empezar (despertar)
# [traducir]
const FRASES_DESPERTAR := [   # lo que dice al levantarse (una al azar), encima de su cabeza (gran_aviso)
	"¡¡¡UF!!! ¡¡¡VAYA PESADILLA!!!",
	"¿¿¿ME HE VUELTO A DORMIR EN EL TRABAJO???",
	"¡¡¡JURARÍA QUE ME ESTABAN MORDIENDO!!!",
	"¡¡¡OTRA VEZ ESE SUEÑO DE DURMIENTES!!!",
]
# [/traducir]
const ARRIBA_EXTRA := 44   # lo que la cámara deja ver por encima del mapa (la cara del muro de arriba y su moldura)

var planta: Dictionary
var planta_real := {}       # la llegada a la torre (llegada_torre.gd): la Planta 14 mientras se ve la azotea de la cinemática
var llegada: Node = null    # la llegada a la torre, mientras dura (llegada_torre.gd)
var aqui := 0              # el sitio de la planta en el que está Johnny
var mapa: Node2D
# Los mapas de los sitios de esta planta en los que ya se ha entrado (sitio -> mapa). El que no está en uso se queda
# fuera de la escena: ahí no se mueve nada hasta que Johnny vuelve. Al dejar la planta se tiran (tirar_mapas)
var mapas := {}
var guarda_mapas := true   # si se guardan (la partida de prueba hace uno nuevo cada vez, salvo en la suya: --volver)
var cambiando := false     # durante el fundido no se puede cruzar otra puerta
var latido := 0.0         # cuenta atrás hasta el siguiente latido (con poca vida)
var cerrada := false       # si la puerta del apartamento en el que está se ha cerrado
var jefa: Node2D = null
var guardia: Node2D = null   # el guardia de seguridad, si está en el pasillo en el que está Johnny
# el edificio que se juega (lo elige el menú; su ficha, en edificios.gd)
var edificio: String = Edificios.elegido
var ed: Dictionary = Edificios.datos(edificio)
var jefa_salio := false    # si ya ha aparecido la portera en este apartamento
var orden_jefes: Array = []   # el minijefe de cada planta, sorteado al empezar (edificios.gd)
var planta_pagina5 := 1       # la planta (1 a 4) donde puede salir la página 5 del dosier en esta partida (pagina_aqui)
var sala_mantenimiento := {}  # la sala de mantenimiento de la planta baja, para bajar a ella en el ascensor
var sala_viviendas := {}      # y las viviendas de los rescatados, detrás de su puerta de la derecha (viviendas.gd)
var captura := false       # si es la partida de prueba (la pone pruebas/partida_prueba.gd)
var luz := Luz.new()       # la penumbra (luz.gd)
var menus := MENUS.new()   # la pausa y el cartel del final
var ordenador := ORDENADOR.new()   # la pantalla de ConserjeOS
var taquilla := TAQUILLA.new()     # la ventanita de la taquilla de las skins de Johnny (skins.gd)
var panel_pruebas := PANEL_PRUEBAS.new()   # el panel de la sala de pruebas (tecla P allí dentro)
var dev := ModoDev.new()           # el modo dev (tecla F10, desde cualquier sitio: modo_dev.gd)
var de_pruebas := {}       # de dónde se vino a la sala de pruebas (F9): {planta, sitio, pos}, para volver allí
var presentacion := PRESENTACION.new()   # la presentación de cada jefe al aparecer (ui/presentacion.gd)
var presentar_en_prueba := false   # en la partida de prueba la presentación se salta, salvo en la suya (--presentacion)
const JEFE_TARDA := 0.6            # lo que tarda el jefe en salir al entrar en su sala
var lanzables := Lanzables.new()   # el molotov y la granada (lanzables.gd)
var mutaciones := Mutaciones.new() # las mutaciones de esta partida (mutaciones.gd)
var inventario := INVENTARIO.new() # las pantallas del inventario y el baúl
var supervivientes := Supervivientes.new()   # el superviviente de la partida, la horda y los vecinos
var logros := Logros.new()         # los retos del ordenador (logros.gd)
var eventos := Eventos.new()       # los eventos sorpresa de algunas plantas (eventos.gd)
var garaje := Garaje.new()         # las oleadas del garaje del reto del día (garaje.gd), si se juega
var joyeria := Joyeria.new()       # la cámara acorazada de la joyería del centro comercial (joyeria.gd)
var guia := Guia.new()             # el tutorial disimulado de la primera partida (guia.gd)
var mochila: Array = []    # los objetos recogidos en esta partida (objetos.gd), uno por cada: al baúl si ganas
var orden_casillas := {}   # en qué casilla del inventario va cada cosa, si el jugador las ha movido u ordenado: {"objetos",
						   # "municion", "curas": [nombre de lo de cada casilla, ...]} (ui/inventario.gd, colocar; 16 nov)
var armas_guardadas: Array = []   # las de repuesto: como mucho una de cuerpo a cuerpo y una a distancia (llevar_arma)
var ahorrados := 0         # los dólares guardados de otras partidas
var dolares := 0           # los recogidos en esta partida
var mutageno := 0          # el mutágeno cogido en esta partida (15 nov): lo da la barra (llenar_mutageno) y se gasta en los
						   # talentos del ordenador. Al completar el edificio, el que quede pasa al guardado; si caes
						   # o abandonas, se pierde (terminar)
var mutageno_barra := 0    # lo que lleva llena la barra del mutágeno, de 0 a 99 (llenar_mutageno)
var mutageno_ahorrado := 0 # el mutágeno guardado de otras partidas ("mutageno" del guardado): se ve sumado al de esta
						   # (mutageno_total) y al comprar talentos se gasta después del de esta (Talentos.subir)
var muertos := 0           # zombis matados en esta partida
var matados := {}          # los mismos, por tipo ({"normal": 12, ...}): al acabar, a los de siempre (Colecciones)
var duracion := 0.0        # segundos jugados (sin contar la pausa)
var raton := Raton.new()
var terminada := false
var al_empezar := {}       # lo que ya se tenía al empezar (logros, skins, páginas...): el cartel del final enseña lo
						   # nuevo (conseguido())
var avisos_dichos := {}   # los avisos de Johnny que solo salen una vez (aviso_una_vez): «portal», «ascensor_2»...
var cola_tutoriales: Array = []   # los tutoriales que esperan a salir (tutorial()); el primero, el que sale o va a salir
var tutoriales_prueba := false    # en la partida de prueba no salen, salvo en la suya (--tutorial)
var guiado_prueba := false        # ni la guía de la primera partida, salvo en la suya (--guiado)
var relatos_prueba := false       # ni los textos de la historia, salvo en la suya (--relato)
var guarda_partida := true        # si se apunta la partida a medias al empezar cada planta (partida_guardada.gd; la de
								  # prueba, no, salvo en la suya: --continuar)
var semilla_propia := false       # si la semilla de las plantas (Planta.semilla) la ha puesto esta partida: se quita al salir

@onready var johnny := $Johnny
@onready var lugar: Label = $Pantalla/Lugar
var lugar_grande := true   # el nombre del sitio puede ir con la letra grande (no en la franja del HUD del ordenador: hud.gd)
@onready var aviso: Label = $Pantalla/Mensaje
var aviso_tween: Tween     # el que va borrando el aviso (decir)
var de_prueba := 0         # «Científico muerto» del panel de pruebas: la página del siguiente (probar_cientifico)
@onready var negro: ColorRect = $Pantalla/Negro


func _ready() -> void:
	Controles.aplicar()   # las teclas cambiadas en Opciones (por si se abre la partida directamente)
	Sonido.edificio = edificio   # al explorar, la música de este edificio (Sonido.EXPLORAR)
	RenderingServer.set_default_clear_color(Color(0.05, 0.04, 0.06))
	# los textos de la pantalla, con la fuente pixel art de los menús
	for etiqueta in [lugar, aviso]:
		etiqueta.theme = Tema.crear()
	# las explicaciones blancas de abajo en el centro (decir) ya no se ven: el dueño las quitó todas. Se siguen
	# escribiendo en la etiqueta, escondida, porque las pruebas las leen
	aviso.visible = false
	# el nombre del sitio, arriba del todo, se quita mientras está la barra de vida del jefe con su nombre (van en el mismo
	# sitio) y vuelve cuando se va
	$Pantalla/Jefa.visibility_changed.connect(func(): lugar.visible = not $Pantalla/Jefa.visible)
	johnny.murio.connect(_al_morir_johnny)
	johnny.resucito.connect(func():
		Sonido.tocar("limpio")
		decir(Idioma.t("¡Desfibrilador! Vuelves con toda la vida (solo una vez por edificio)"), 3.5))
	johnny.avisar_arma()
	add_child(luz)
	luz.seguir_a(johnny)
	var minimapa := MINIMAPA.new()
	minimapa.name = "Minimapa"
	minimapa.partida = self
	minimapa.theme = Tema.crear()
	$Pantalla.add_child(minimapa)
	$Pantalla.move_child(minimapa, negro.get_index())   # por debajo del fundido a negro
	var hud := HUD.new()
	hud.name = "HUD"
	hud.johnny = johnny
	hud.partida = self
	$Pantalla.add_child(hud)
	$Pantalla.move_child(hud, minimapa.get_index())
	$Pantalla.move_child(lugar, hud.get_index())   # (el nombre del sitio, encima del fondo de la franja del HUD)
	# El viñeteado y la pantalla roja, por debajo de todo lo demás de la pantalla
	var ambiente := AMBIENTE.new()
	ambiente.johnny = johnny
	$Pantalla.add_child(ambiente)
	$Pantalla.move_child(ambiente, 0)
	add_child(menus)
	menus.continuar.connect(seguir)
	menus.abandonar.connect(terminar.bind(false, true))
	menus.reintentar.connect(func():   # «Jugar otra vez»: el mismo edificio, desde la sala de mantenimiento
		get_tree().paused = false
		get_tree().reload_current_scene())
	menus.menu_principal.connect(ir_al_menu)
	add_child(ordenador)
	ordenador.apagado.connect(func(): get_tree().paused = false)
	add_child(inventario)
	inventario.cerrado.connect(func(): get_tree().paused = false)
	add_child(taquilla)
	# el ratón: escondido jugando en el modo asistido, la mirilla en el libre y la flecha en los menús (ui/raton.gd)
	raton.johnny = johnny
	raton.partida = self
	add_child(raton)
	add_child(panel_pruebas)
	panel_pruebas.partida = self   # (los atajos funcionan sin haber abierto antes el panel)
	dev.preparar(self)
	add_child(dev)
	presentacion.preparar(self)
	lanzables.johnny = johnny
	lanzables.partida = self
	add_child(lanzables)
	mutaciones.johnny = johnny
	mutaciones.presentacion = presentacion
	add_child(mutaciones)
	add_child(supervivientes)
	supervivientes.preparar(self)
	add_child(logros)
	logros.preparar(self)
	add_child(eventos)
	eventos.preparar(self)
	add_child(garaje)
	garaje.preparar(self)
	add_child(joyeria)
	joyeria.preparar(self)
	add_child(guia)
	guia.preparar(self)
	# Los controles del móvil (solo salen en pantallas táctiles)
	var tactil := Tactil.new()
	tactil.partida = self
	tactil.johnny = johnny
	add_child(tactil)
	get_viewport().size_changed.connect(reencuadrar)

	guarda_partida = not captura
	guarda_mapas = not captura
	if OS.has_feature("web") and not captura:
		# (web) pestaña oculta o ventana sin foco: se pausa como con Esc
		al_ocultar = JavaScriptBridge.create_callback(_pestana_oculta)
		JavaScriptBridge.get_interface("document").addEventListener("visibilitychange", al_ocultar)
		JavaScriptBridge.get_interface("window").addEventListener("blur", al_ocultar)
	Tutoriales.marcas = not captura   # (los «!» de la sala de mantenimiento: en la partida de prueba, solo en la suya)
	if captura:
		preparar_prueba()   # el guardado de prueba, la alerta y el evento que se piden
	# partida nueva desde la pantalla de carga del menú (partida_guardada.gd): empieza en negro y se aclara al estar
	# lista (entrar_de_negro)
	var de_carga := PartidaGuardada.entrada
	PartidaGuardada.entrada = false
	if de_carga:
		negro.modulate.a = 1.0
	# «Continuar partida» del menú: la partida a medias, al principio de la planta en la que iba (partida_guardada.gd)
	var foto := PartidaGuardada.continuar
	PartidaGuardada.continuar = {}
	if not foto.is_empty():
		continuar_partida(foto)
		return
	if guarda_partida and Planta.semilla == 0:
		# una partida normal también lleva su semilla: así su planta sale igual si se cierra el juego y se continúa
		Planta.semilla = randi_range(1, 2000000000)
		semilla_propia = true
	# Empieza una partida: se apunta, y se cuenta con los dólares ahorrados. Si la de antes acabó en derrota, Johnny se
	# despierta en la sala de mantenimiento (despertar)
	var despierta: bool = Guardado.cargar().pesadilla
	var s := Guardado.cambiar(func(g):
		g.pesadilla = false
		g.partidas += 1
		Guardado.edificio(g, edificio).partidas += 1)
	ahorrados = s.dolares
	mutageno_ahorrado = s.mutageno
	# la primera partida enseña a jugar en la planta baja de los Apartamentos (guia.gd)
	guia.activa = (s.partidas == 1 or s.guia_otra_vez) and edificio == "apartamentos" and not Garaje.activo \
		and Guardado.ajuste("tutoriales") and (not captura or guiado_prueba)
	if guia.activa and s.guia_otra_vez:
		Guardado.cambiar(func(g): g.guia_otra_vez = false)   # (repetida una vez: vale solo para esta partida)
	al_empezar = {"logros": s.logros.keys(), "skins": s.skins.duplicate(), "paginas": s.paginas.duplicate(),
		"bestiario": s.bestiario.duplicate(), "encontrados": s.encontrados.duplicate(),
		"mejor_planta": Guardado.edificio(s, edificio).mejor_planta}
	# los talentos comprados, y empieza con la vida llena y el escudo de Acero
	aplicar_talentos(s.talentos)
	johnny.vida = johnny.stats.vida_max
	lanzables.reiniciar(johnny.stats)
	Armas.sin_gasto = false
	Armas.gastadas = []
	dar_fregona()
	if Garaje.activo:   # el garaje del reto del día (garaje.gd): ni sala de mantenimiento, ni plantas
		empezar_garaje()
		return
	supervivientes.elegir()
	# la joyería del centro comercial (parte 9): una por partida, en una planta al azar de la 1ª a la 3ª
	Planta.joyeria_planta = randi_range(2, Planta.PLANTAS - 1) if ed.generador == "tienda" else 0
	# y el piso del cazador, en los Apartamentos (en las pruebas, solo con --con-cazador: quieren la planta de siempre)
	Planta.piso_cazador = Planta.sortear_cazador(Bestiario.visto(s, "cazador")) if edificio == "apartamentos" \
		and (not captura or "--con-cazador" in OS.get_cmdline_user_args()) else 0
	var botiquin := supervivientes.botiquin_al_empezar()   # la mejora de la farmacéutica
	# los minijefes, uno por planta en orden al azar (sin repetir)
	orden_jefes = ed.get("minijefes", []).duplicate()
	orden_jefes.shuffle()
	planta_pagina5 = randi_range(1, Planta.PLANTAS - 1)   # (la 5, si ya toca, en una sola planta al azar)
	if captura:
		ordenar_jefes_prueba()   # el jefe que se quiere ver, en la 1ª planta
	if guarda_partida and not llegada_pendiente():   # (en la llegada a la torre, al acabarla: llegada_torre.gd)
		PartidaGuardada.apuntar(self, 1)
	nueva_planta(1)
	if llegada_pendiente():
		await llegada_torre()
		return
	# en la sala de mantenimiento, en medio (en medio del despacho)
	montar(planta.mantenimiento, 0, false)
	johnny.position = Vector2(planta.sitios[aqui].ancho / 2.0, planta.sitios[aqui].alto / 2.0)
	johnny.get_node("Camara").reset_smoothing()
	if de_carga:
		# si sale un relato (ya en negro) o Johnny despierta de la pesadilla (despertar: se aclara él), ellos quitan el
		# negro; si no, la entrada suave
		var relato: String = "intro" if edificio == "apartamentos" else RELATO_AL_EMPEZAR.get(edificio, "")
		if relato != "" and puede_relato(relato):
			negro.modulate.a = 0.0
		elif not (despierta and not captura):
			await entrar_de_negro("captura-entrada-nueva.png")
	# la historia empieza con la introducción: sale ya, en negro desde el primer fotograma. Con el juego parado no corre
	# nada; la guía, el aviso de abajo y las ventanas empiezan al cerrarla
	if edificio == "apartamentos":
		await ver_relato("intro")
	elif RELATO_AL_EMPEZAR.has(edificio):
		# el final del edificio de antes: antes salía al irse en su helicóptero; desde el 16 nov (el de los Apartamentos) y
		# el 18 nov (el del centro comercial), al empezar el edificio siguiente por primera vez
		await ver_relato(RELATO_AL_EMPEZAR[edificio])
	if despierta and not captura:
		await despertar()
	if captura:
		empezar_prueba()
	else:
		await mutacion_al_empezar()
		# (sin la frase del objetivo, que ya lo explica el ordenador: solo la alerta y el botiquín, si los hay)
		var al_empezar: Array = []
		if Alerta.nivel > 0:
			al_empezar.append("%s: %s" % [Alerta.nombre_largo(), Alerta.regla(Alerta.nivel, edificio)])
		if botiquin:
			al_empezar.append(Idioma.t("La Farmacéutica te ha preparado un botiquín: está en la mochila"))
		if not al_empezar.is_empty():
			decir("\n".join(al_empezar), 4.0)
		supervivientes.avisar_pista(4.8)   # (la recepcionista rescatada: dónde está la llave o el código)
		get_tree().create_timer(0.8, false).timeout.connect(tutorial.bind("jugar"))


# El garaje del reto del día (garaje.gd): un solo sitio (Planta.garaje), con Johnny junto al baúl del centro, y las
# oleadas, al rato (con su tutorial, la primera vez). El intento de hoy se gasta al entrar (garaje.gastar). No se apunta
# a medias (no se continúa) ni lleva la guía de la primera partida
func empezar_garaje() -> void:
	garaje.gastar()
	guarda_partida = false
	guarda_mapas = false
	guia.activa = false
	planta = Planta.garaje(edificio)
	await montar(0, 0, false)
	johnny.position = Vector2(planta.sitios[0].ancho / 2.0, planta.sitios[0].alto / 2.0 + 70.0)
	johnny.get_node("Camara").reset_smoothing()
	johnny.escudo = johnny.stats.escudo + johnny.escudo_mut   # (Acero, como al empezar cada planta)
	johnny.escudo_tope = johnny.escudo
	if negro.modulate.a > 0.0:   # (desde la pantalla de carga del menú)
		await entrar_de_negro("captura-entrada-nueva.png")
	if captura:
		empezar_prueba()
		return
	garaje.arrancar()
	tutorial("garaje")   # (con la ventana abierta el juego para: las oleadas esperan a que se cierre)


# La entrada desde la pantalla de carga del menú (partida nueva, reto del día o partida continuada), con todo ya montado
# y la pantalla aún en negro. Primero un fotograma con el juego en marcha: el HUD se coloca solo en su _process (con el
# juego parado no corre) y, al ponerse su franja de abajo, la cámara se reencuadra; si no, salía al acabar la entrada,
# de golpe (dos esperas: la señal llega al empezar el fotograma, antes de los _process; la segunda, con ellos ya
# hechos). Luego, con el juego parado, se va el negro y, un momento después, los zombis empiezan a moverse (antes salía
# todo de golpe y ya andando). En las pruebas, "foto" a media entrada
func entrar_de_negro(foto: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	johnny.get_node("Camara").reset_smoothing()
	get_tree().paused = true
	var aclarar := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	aclarar.tween_property(negro, "modulate:a", 0.0, 0.6)
	if captura:
		await get_tree().create_timer(0.3, true).timeout
		Captura.foto(foto)
	await aclarar.finished
	await get_tree().create_timer(0.4, true).timeout
	get_tree().paused = false
	johnny.sin_mandos = 0.2


# Empieza con una partida guardada (partida_guardada.gd): todo como estaba al llegar a su planta, sin volver a contar
# la partida, y Johnny entra por las escaleras (en la planta baja, en la sala de mantenimiento)
func continuar_partida(foto: Dictionary) -> void:
	# viene de la pantalla de carga del menú (partida_guardada.gd): empieza en negro y se aclara cuando todo está puesto
	negro.modulate.a = 1.0
	PartidaGuardada.poner(self, foto)
	ahorrados = Guardado.cargar().dolares
	mutageno_ahorrado = Guardado.cargar().mutageno
	var num: int = foto.planta
	var baja: Array = foto.get("baja", [-1, -1])
	if num > 1 and baja[0] >= 0:
		# la sala de mantenimiento y las viviendas de la planta baja (para el ascensor: arreglar_ascensor), hechas solas
		# con lo sorteado que apunta la foto. Las puertas que no son las suyas las cambia arreglar_ascensor
		sala_mantenimiento = Planta.mantenimiento(0)
		sala_mantenimiento.surtido = baja[0]
		if baja[1] >= 0:
			sala_viviendas = Viviendas.generar(baja[1], -1, 1)
	elif num > 1:
		# (una foto de antes del 21 nov, sin eso: se sacan de la planta baja entera, que se genera otra vez)
		var entera := Planta.generar(1, edificio, jefe_de(1))
		sala_mantenimiento = entera.sitios[entera.mantenimiento]
		if entera.viviendas >= 0:
			sala_viviendas = entera.sitios[entera.viviendas]
	nueva_planta(num)
	if num == 1:
		await montar(planta.mantenimiento, 0, false)
		johnny.position = Vector2(planta.sitios[aqui].ancho / 2.0, planta.sitios[aqui].alto / 2.0)
	else:
		await montar(0, puerta_de_llegada(), false)
	await entrar_de_negro("captura-continuar-entrada.png")
	if captura:
		empezar_prueba()
		return
	decir("%s · %s" % [Idioma.t("Partida recuperada"), Planta.nombre_de(planta)], 3.0)


func _exit_tree() -> void:
	if al_ocultar != null:
		JavaScriptBridge.get_interface("document").removeEventListener("visibilitychange", al_ocultar)
		JavaScriptBridge.get_interface("window").removeEventListener("blur", al_ocultar)
	if semilla_propia:
		Planta.semilla = 0   # (la siguiente partida sortea la suya)
	dev.al_salir()
	tirar_mapas()


# Lo que hace la partida de prueba al empezar (pruebas/partida_prueba.gd). En la partida de verdad, nada
func preparar_prueba() -> void:
	pass


func ordenar_jefes_prueba() -> void:
	pass


func empezar_prueba() -> void:
	pass


# "hecha": la planta ya generada, si se ha mirado antes de ir (el modo dev, modo_dev.gd)
func nueva_planta(num: int, hecha := {}) -> void:
	guardar_guardia()   # el guardia es de la planta que se deja: se apunta antes de cambiarla (la azotea ni tiene)
	tirar_mapas()
	planta = hecha if not hecha.is_empty() else Planta.generar(num, edificio, jefe_de(num))
	Registro.apuntar("Planta %d de %s%s" % [num, edificio, " (azotea)" if planta.get("azotea", false) else ""])   # no-tr (para el registro: registro.gd)
	if ed.cerrojo == "tarjeta" and tiene_tarjeta():
		planta.tiene_llave = true   # (la torre: con la tarjeta de nivel 1, todas las puertas del pasillo abiertas)
	if planta.mantenimiento >= 0:
		sala_mantenimiento = planta.sitios[planta.mantenimiento]
	if planta.viviendas >= 0:
		sala_viviendas = planta.sitios[planta.viviendas]
	supervivientes.nueva_planta()
	logros.planta_nueva()
	eventos.nueva_planta()
	guia.nueva_planta()   # (después de los eventos: en la planta baja de la guía no hay)
	# Acero: escudo nuevo en cada planta; Endurecimiento, solo lo que le quede (lo gastado no vuelve: 16 nov)
	johnny.escudo = johnny.stats.escudo + johnny.escudo_mut
	johnny.escudo_tope = johnny.escudo
	johnny.aliento_usado = false   # (y el Segundo aliento vuelve a estar listo)
	dev.abrir_puertas()   # (solo con sus «Puertas abiertas»)


# ¿Lleva Johnny la tarjeta de nivel 1 de Torre Velaria? (6 dic, el dueño) Abre todas las puertas del pasillo de cada
# planta, como la llave maestra del centro. La primera vez se gana en el evento de la llegada a la torre (llegada_torre.gd);
# en las partidas siguientes se empieza con ella
func tiene_tarjeta() -> bool:
	return not llegada_pendiente()


# ¿Toca la llegada a la torre? La primera vez que se juega la torre, hasta superarla ("llegada_torre" en el guardado). En
# las pruebas, solo en la suya (--llegada): las demás de la torre empiezan como si ya estuviera hecha
func llegada_pendiente() -> bool:
	if edificio != "torre" or Garaje.activo or Guardado.cargar().get("llegada_torre", false):
		return false
	return not captura or "--llegada" in OS.get_cmdline_user_args()


# La llegada a la torre (llegada_torre.gd): en vez de empezar en la sala de mantenimiento, la cinemática en la azotea (si
# no se ha visto) y el evento de la Planta 14. El final del centro comercial sale antes, sobre el negro
const LLEGADA := preload("res://scripts/nucleo/llegada_torre.gd")
func llegada_torre() -> void:
	llegada = LLEGADA.new()
	llegada.partida = self
	add_child(llegada)
	await llegada.montar_inicio()
	if RELATO_AL_EMPEZAR.has(edificio):
		await ver_relato(RELATO_AL_EMPEZAR[edificio])
	if captura:
		empezar_prueba()   # (la prueba --llegada la juega ella: prueba_varias.gd)
		return
	llegada.jugar()


# El minijefe de la planta "num": el que le tocó en el sorteo, si ya está hecho (tiene su
# escena en ZOMBIS); si no, "" (el jefe del edificio: la portera)
func jefe_de(num: int) -> String:
	# en la azotea, el jefe final del edificio (el gerente), si ya está hecho
	if ed.get("azotea", false) and num == Planta.PLANTAS:
		return ed.final if ZOMBIS.has(ed.final) else ""
	if num > orden_jefes.size() or not ZOMBIS.has(orden_jefes[num - 1]):
		return ""
	return orden_jefes[num - 1]


# Los atributos de Johnny con los talentos comprados y las mutaciones de la partida (al empezar, al comprar
# un talento en el ordenador y al elegir una mutación)
func aplicar_talentos(talentos: Dictionary) -> void:
	var st := Mutaciones.aplicar(Talentos.aplicar(Mejoras.base(), talentos), mutaciones.tengo)
	johnny.poner_stats(st)


# Tras caer la portera: pausa y dos mutaciones para elegir una (si quedan y no lleva ya 4)
func abrir_mutacion() -> void:
	if terminada or not johnny.vivo or mutaciones.tengo.size() >= Mutaciones.MAXIMO:
		return
	var opciones := mutaciones.sortear()
	if opciones.is_empty():
		return
	# si en ese momento hay otra pantalla abierta (la pausa), se espera a que se cierre
	if get_tree().paused:
		await get_tree().create_timer(0.3, false).timeout
		abrir_mutacion()
		return
	EfectoSuelo.precalentar(johnny.get_parent(), "mutar")   # (que no dé un tirón al elegir)
	get_tree().paused = true
	if puede_tutorial("mutaciones"):
		await ver_tutorial("mutaciones")   # la primera vez, antes de las cartas, qué son
	menus.mutacion(opciones, elegir_mutacion)


# La skin del Sujeto 1 (skins.gd): al empezar la partida, el recuadro de las mutaciones para elegir una. Espera a que
# la elija (con el juego parado) para que el aviso de la planta salga después
func mutacion_al_empezar() -> void:
	if not Skins.mutacion(johnny.skin) or not mutaciones.tengo.is_empty():
		return
	await get_tree().create_timer(0.6, false).timeout
	await abrir_mutacion()
	while menus.abierto == "mutacion":
		await get_tree().process_frame


func elegir_mutacion(id: String) -> void:
	if id in mutaciones.tengo:
		return
	mutaciones.tengo.append(id)
	Sonido.tocar("compra")
	var antes: int = johnny.stats.escudo_mut
	aplicar_talentos(Guardado.cargar().talentos)
	# Endurecimiento: su escudo ya, una sola vez (lo gastado no vuelve en las plantas siguientes: johnny.escudo_mut)
	var gana: int = johnny.stats.escudo_mut - antes
	if gana > 0:
		johnny.escudo_mut += gana
		johnny.escudo += gana
		johnny.escudo_tope += gana
	get_tree().paused = false
	EfectoSuelo.soltar(johnny, "mutar", Vector2.ZERO)   # (M54: el ADN que sube, las ondas y las burbujas; le sigue)
	var m := Mutaciones.mutacion(id)
	decir(Idioma.t("¡%s!  %s") % [m.nombre, m.desc], 4.0)


# Johnny se ha arrimado a la mesa del ordenador: se pausa el juego y se enciende
func abrir_ordenador() -> void:
	if terminada or cambiando or not johnny.vivo:
		return
	get_tree().paused = true
	if puede_tutorial("ordenador"):
		await ver_tutorial("ordenador")
	ordenador.encender(self)


func puerta_de_tipo(tipo: String) -> int:
	var salidas: Array = planta.sitios[0].salidas
	for i in salidas.size():
		if salidas[i].tipo == tipo:
			return i
	return 0


# La salida por la que se llega a la planta en la que se está: el portal de la izquierda en la planta baja y la escalera
# de la azotea; en las demás plantas, las escaleras de la derecha (las mismas por las que se salió de la de abajo)
func puerta_de_llegada() -> int:
	var i := puerta_de_tipo("llegada")
	return i if planta.sitios[0].salidas[i].tipo == "llegada" else puerta_de_tipo("escaleras")


# Monta el sitio "idx" y pone a Johnny delante de su salida "por". La primera vez se hace su mapa; al volver, se saca
# el que se guardó al salir, con todo como estaba (lo que no hay que repetir va con "nuevo")
func montar(idx: int, por: int, fundir := true) -> void:
	cambiando = true
	if fundir:
		# (el fundido no se frena en los parones de los golpes, Temblor.parar)
		await create_tween().set_ignore_time_scale().tween_property(negro, "modulate:a", 1.0, FUNDIDO).finished
	# Johnny pasa de un mapa a otro; el viejo se quita de la escena antes de poner el nuevo (si no, su
	# navegación y sus muros se mezclarían con los del nuevo). Y con él, los de su equipo
	supervivientes.recoger()
	eventos.recoger()
	joyeria.recoger()
	guia.recoger()
	johnny.get_parent().remove_child(johnny)
	if mapa:
		dejar_mapa()
	guardar_guardia()
	jefa = null
	jefa_salio = false
	$Pantalla/Jefa.hide()
	aqui = idx
	var sitio: Dictionary = planta.sitios[idx]
	sitio.visitado = true
	var nuevo: bool = not mapas.has(idx)
	if nuevo:
		hacer_mapa(idx, sitio)
	else:
		sacar_mapa(idx)
	mapa.cosas.add_child(johnny)
	johnny.position = mapa.puertas[por].llegada()
	johnny.velocity = Vector2.ZERO
	# En la sala de un jefe que aún no ha caído, Johnny no se mueve desde que entra hasta que acaba la presentación del
	# jefe (ni en el fundido ni en lo que tarda en salir; luego le para la presentación). Si ya había salido, no se repite
	var presentara: bool = sitio.tipo == "jefe" and not sitio.limpio and not jefa_salio and (not captura or presentar_en_prueba)
	if presentara:
		johnny.set_physics_process(false)
		johnny.quedarse_quieto()
	supervivientes.al_montar(idx, sitio)
	joyeria.al_montar(idx, sitio, nuevo)   # la puerta blindada de la cámara acorazada (o, abierta, la vitrina del premio)
	encuadrar(sitio)
	johnny.get_node("Camara").reset_smoothing()
	eventos.al_montar(idx, sitio, nuevo)   # (antes de la luz: el apagón la cambia)
	luz.poner_sitio(sitio.tipo)

	# Los zombis que esperan dentro, dormidos (la primera vez y si el piso aún no se ha limpiado)
	for z in [] if sitio.limpio or not nuevo else sitio.zombis:
		var zombi := meter_zombi(z.tipo, z.pos)
		zombi.dormido = true
		zombi.zona = mapa.zona_en(z.pos)
		if z.get("llave", false):
			zombi_de_la_llave(zombi, z)
	if nuevo and sitio.tipo == "pasillo" and planta.get("guardia", {}).get("vivo", false):
		poner_guardia()
	cerrada = false
	actualizar_puertas()
	poner_lugar()
	guia.al_montar()
	if sitio.tipo == "viviendas":
		tutorial("trasteros")   # (cómo van los supervivientes: el «!» de su puerta en la sala de mantenimiento)
	if sitio.get("peligros", []).any(func(p): return p.tipo in ["frio", "fuego", "agua"]):
		tutorial("peligros")   # (la cámara frigorífica, la cocina o el agua de las tiendas del centro comercial)
	if fundir:
		await create_tween().set_ignore_time_scale().tween_property(negro, "modulate:a", 0.0, FUNDIDO).finished
	cambiando = false
	Sonido.musica("jefe" if sitio.tipo == "jefe" and not sitio.limpio else "menu")   # ("menu": la de explorar el edificio)
	# En el apartamento de la jefa, aparece ella (si aún no ha caído ni está ya ahí)
	if sitio.tipo == "jefe" and not sitio.limpio and not jefa_salio:
		await get_tree().create_timer(JEFE_TARDA).timeout
		# se le suelta justo antes de la presentación, que lo vuelve a parar en el acto (sin un fotograma de por medio)
		# y lo suelta al acabar
		if presentara:
			johnny.set_physics_process(true)
		if aqui == idx and not jefa_salio:
			jefa_salio = true
			Sonido.tocar("jefe")
			# en medio de la sala (la pelea empieza en el centro, nunca junto a una pared); en la azotea, en el helipuerto
			jefa = meter_zombi(planta.jefe, sitio.helipuerto if sitio.has("helipuerto") else mapa.centro_libre())
			logros.jefe_sale(jefa)   # (empieza su pelea: Sin un rasguño y Visto y no visto)
			# (en la azotea, espera en el aro a que Johnny entre en las líneas blancas: mirar_ring)
			if sitio.has("helipuerto") and jefa is Minijefe:
				jefa.esperando = true
			# (en el laboratorio de la torre, la presidenta maneja la sala mientras dura la pelea: laboratorio.gd)
			if mapa.laboratorio:
				mapa.laboratorio.jefe = jefa
			# y su presentación: la cámara lo enfoca mientras grita y sale su nombre (en la prueba, solo en la suya)
			if presentara:
				await presentacion.presentar(self, jefa, $Pantalla/Jefa/Nombre.text)
				tutorial("jefes")   # (cómo se esquivan sus ataques; también en la primera partida, la de la guía)
			if sitio.has("helipuerto") and aqui == idx and jefa is Minijefe and jefa.esperando:
				decir(Idioma.t("Te espera en el helipuerto, dentro de las líneas blancas"), 3.0)
				tutorial("azotea")   # (lo mismo, y lo del helicóptero, en su ventana: el aviso de abajo no se ve)


# Johnny sale del mapa: se quita de la escena y, si no se guarda, se tira. Se apunta lo que hará falta al volver
func dejar_mapa() -> void:
	mapa.quedan = get_tree().get_nodes_in_group("zombis").size()
	mapa.jefe = jefa if is_instance_valid(jefa) else null
	mapa.jefe_salio = jefa_salio
	remove_child(mapa)
	if not se_guarda():
		mapa.queue_free()


# Si el mapa de ahora se guarda al salir: no el de la planta que se deja (nueva_planta ya ha vaciado "mapas"), ni la
# sala de pruebas ni la exposición (hacer_mapa)
func se_guarda() -> bool:
	return mapas.get(aqui) == mapa


# La primera vez que se entra en un sitio: se hace su mapa
func hacer_mapa(idx: int, sitio: Dictionary) -> void:
	mapa = MAPA.new()
	mapa.name = "Mapa"
	if guarda_mapas and sitio.tipo not in ["armas", "expo"]:
		mapas[idx] = mapa
	var llave := Vector2.INF
	if planta.llave.sitio == idx and not planta.tiene_llave and not planta.get("llave_usada", false):
		llave = planta.llave.pos
	# primero en la escena (para hornear su navegación hace falta que esté dentro) y por debajo de la pantalla
	add_child(mapa)
	move_child(mapa, 0)
	mapa.montar(sitio, llave)
	mapa.llave_cogida.connect(_al_coger_llave)
	if mapa.ordenador:
		mapa.ordenador.usar.connect(abrir_ordenador)
		mapa.banco.usar.connect(abrir_cosas.bind("banco"))
		mapa.taquilla.usar.connect(abrir_taquilla)
	if mapa.baul:   # (el de la sala de mantenimiento o el de pruebas)
		mapa.baul.usar.connect(abrir_cosas.bind("baul"))
	if mapa.tele_salon:   # (la tele del salón que enseña las noticias, M91)
		mapa.tele_salon.usar.connect(abrir_tele)
	for mueble in mapa.muebles:   # (el armario, la mesilla, el escritorio y la librería: Objetos.MUEBLES_CON_PIEZA; y la
		# nevera y la encimera, con la comida de los supervivientes: Objetos.MUEBLES_CON_COMIDA)
		if mueble.datos.tipo in Objetos.MUEBLES_CON_PIEZA or mueble.datos.tipo in Objetos.MUEBLES_CON_COMIDA:
			mueble.usar.connect(abrir_mueble.bind(mueble))
		elif mueble.datos.tipo in Objetos.MUEBLES_CON_PREMIO:
			mueble.usar.connect(abrir_premio.bind(mueble))
	for armarito in mapa.armaritos:
		armarito.johnny = johnny
		armarito.usar.connect(abrir_armarito.bind(armarito))
	poner_cientifico(idx)
	poner_terminales(idx)
	for puerta in mapa.puertas:
		puerta.empujada.connect(cruzar)
		puerta.cerca.connect(decir_tienda)


# En la primera partida (la de la guía, guia.gd) no se sale de la sala de mantenimiento al pasillo mientras quede alguno
# de sus «!» (mapa.marcas_sala: la taquilla, el ordenador, el banco, el baúl y la puerta de los trasteros), para que el
# que empieza lo abra todo y lea sus tutoriales. Hasta entonces, tampoco sale la flecha de la guía (guia.destino). El
# del ordenador cuenta solo por lo que hay que ver (ordenador.falta_ver): un enemigo nuevo en Sujetos o un logro sin
# cobrar dejan su «!», pero no encierran a nadie en la sala (L37)
func falta_sala() -> bool:
	if not guia.activa or mapa == null or planta.sitios[aqui].tipo != "mantenimiento":
		return false
	var s := Guardado.cargar()
	return mapa.marcas_sala.any(func(m): return m.activa and (m != mapa.ordenador.marca or mapa.ordenador.falta_ver(s)))


# Se vuelve a un sitio: su mapa guardado, otra vez a la escena, y el jefe, si se quedó dentro (con su barra de vida)
func sacar_mapa(idx: int) -> void:
	mapa = mapas[idx]
	add_child(mapa)
	move_child(mapa, 0)
	mapa.al_entrar()
	jefa = mapa.jefe if is_instance_valid(mapa.jefe) else null
	jefa_salio = mapa.jefe_salio
	$Pantalla/Jefa.visible = jefa != null and jefa.estado != "muerto"


# Se deja la planta o la partida: los mapas guardados, a la basura. Están fuera de la escena, así que no se irían solos
# (el de ahora se va con montar o con la escena)
func tirar_mapas() -> void:
	for m in mapas.values():
		if m != mapa:
			m.free()
	mapas = {}


# El panel de pruebas: ese sitio se hace de nuevo la próxima vez que se entre
func olvidar_mapa(idx: int) -> void:
	if mapas.has(idx) and mapas[idx] != mapa:
		mapas[idx].free()
	mapas.erase(idx)


# Si cambia lo que se ve (F11, agrandar la ventana del navegador), la cámara se vuelve a encuadrar en el mismo sitio
func reencuadrar() -> void:
	if not planta.is_empty():
		encuadrar(planta.sitios[aqui])


# Los límites de la cámara: el mapa entero (y un poco por arriba). Si el mapa es más pequeño que la pantalla,
# se centra. En el ordenador, la franja del HUD tapa el trozo de abajo (Pantalla.franja_hud): el juego se ve solo encima,
# así que la cámara mira la mitad de la franja más abajo (Johnny queda en medio de lo que se ve) y puede bajar eso más
# allá del mapa (lo que queda debajo del mapa lo tapa la franja)
func encuadrar(sitio: Dictionary) -> void:
	var camara: Camera2D = johnny.get_node("Camara")
	var franja := Pantalla.franja_hud
	var pantalla := get_viewport_rect().size - Vector2(0, franja)
	var x0 := 0.0
	var x1: float = sitio.ancho
	var y0 := -float(sitio.get("arriba_extra", ARRIBA_EXTRA))
	var y1: float = sitio.alto
	if x1 - x0 < pantalla.x:
		x0 = (x1 - pantalla.x) / 2.0
		x1 = x0 + pantalla.x
	if y1 - y0 < pantalla.y:
		var medio := (y0 + y1) / 2.0
		y0 = medio - pantalla.y / 2.0
		y1 = y0 + pantalla.y
	camara.limit_left = int(x0)
	camara.limit_right = int(x1)
	camara.limit_top = int(y0)
	camara.limit_bottom = int(y1 + franja)
	camara.position.y = roundf(franja / 2.0)


# La luz de cada puerta: roja si no se puede pasar
func actualizar_puertas() -> void:
	var sitio: Dictionary = planta.sitios[aqui]
	for i in mapa.puertas.size():
		var salida: Dictionary = sitio.salidas[i]
		var abierta: bool = salida.cerrojo == ""
		if salida.cerrojo in ["llave", "maestra"] and planta.tiene_llave:
			abierta = true
		if salida.cerrojo == "jefa" and planta.jefa_muerta:
			abierta = true
		if sitio.tipo != "pasillo" and cerrada:
			abierta = false
		mapa.puertas[i].abierta = abierta


func poner_lugar() -> void:
	var sitio: Dictionary = planta.sitios[aqui]
	var texto := cartel_sencillo(sitio)
	if texto == "":
		# (el garaje y los demás que no tienen cartel_sencillo, como antes: la planta, el sitio y la habitación)
		# (la sala de mantenimiento y las viviendas siempre están en la planta baja, aunque se haya bajado en el ascensor)
		# (los nombres, ya traducidos: Planta.nombre_de y Planta.nombre_de_sitio, y lo mismo mapa.nombre_zona)
		var de_planta: String = Planta.nombre_planta(1) if sitio.tipo in ["mantenimiento", "viviendas"] else Planta.nombre_de(planta)
		var nombre := Planta.nombre_de_sitio(sitio)
		texto = de_planta if sitio.tipo in ["pasillo", "garaje"] or sitio.get("azotea", false) else "%s · %s" % [de_planta, nombre]
		var zona: String = mapa.nombre_zona(mapa.zona_en(johnny.position))
		if zona != "" and zona != nombre:   # (la tienda de un minijefe y su sala se llaman igual)
			texto += " · " + zona
	# (siempre en mayúsculas, en todas las plantas y sitios: 17 nov)
	lugar.text = (texto + eventos.etiqueta() + garaje.etiqueta()).to_upper()
	# arriba del todo, grande como el grito de la llave; si en esta pantalla no cabe entero (un evento, el reto, otro
	# idioma...), con la letra pequeña (la fuente solo se ve nítida a 16 o 32)
	var cabe := lugar_grande and lugar.get_theme_font("font").get_string_size(lugar.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x + 16 <= lugar.size.x
	if lugar.get_theme_font_size("font_size") != (32 if cabe else 16):   # (solo si cambia: se mira a menudo)
		lugar.add_theme_font_size_override("font_size", 32 if cabe else 16)
		lugar.add_theme_constant_override("outline_size", 8 if cabe else 4)


# El cartel de arriba, solo con dónde estás (L41, 16 nov): «Sala de mantenimiento», «Trasteros» (las viviendas de los
# rescatados), «Azotea» y, en el pasillo, la planta: «Planta 2» («Planta baja» en la de la calle; en la torre, «Planta 14» y
# «Planta 10»). Dentro, sin la habitación: en los Apartamentos, «Apartamento 3ºB» (también en el del jefe); en el centro
# comercial, el nombre de la tienda («Ferretería», «Tienda de ropa», también la del minijefe); y en la torre, «Oficina 2»
# (numero_oficina). Ya traducido. "" si es de los que van como antes (el garaje, la exposición, la sala de pruebas)
func cartel_sencillo(sitio: Dictionary) -> String:
	match sitio.tipo:
		"mantenimiento":
			return Idioma.t("Sala de mantenimiento")
		"viviendas":
			return Idioma.t("Trasteros")
	if sitio.get("azotea", false):
		return Planta.nombre_de_sitio(sitio)   # (la azotea; en la torre, el laboratorio)
	if planta.get("garaje", false):
		return ""
	var edificio: String = planta.get("edificio", "apartamentos")
	if sitio.tipo == "pasillo":
		if edificio == "torre":
			# (6 dic, el dueño) las puertas de la torre no tienen rótulo: delante de una, qué departamento hay detrás
			var detras := departamento_cerca()
			return Planta.nombre_torre(planta.num) + ("" if detras == "" else " · " + detras)
		return Planta.nombre_planta(1) if planta.num == 1 else Idioma.t("Planta %d") % Planta.numero_visible(planta.num)
	if sitio.tipo in ["apartamento", "jefe"] and sitio.has("apt"):
		match edificio:
			"apartamentos":
				return Idioma.t("Apartamento %s") % Planta.nombre_de_sitio(sitio)
			"torre":
				return Idioma.t("Oficina %d") % numero_oficina(sitio)
			_:
				return Planta.nombre_de_sitio(sitio)   # (la tienda del centro comercial, como en su ficha)
	return ""


# En el pasillo de Torre Velaria, la sala que hay detrás de la puerta de la pared de arriba a la que está Johnny delante
# (cerca de ella, a menos de 2 casillas de su centro y de 4 de la pared), ya traducido: «Sala de especímenes», o «Cerrado» en
# las que no se abren (9 dic, el dueño: Planta.generar). Las puertas no llevan rótulo (6 dic, el dueño): lo dice el cartel
# del HUD (cartel_sencillo). "" si no (y en la del jefe, que no se dice qué hay detrás)
func departamento_cerca() -> String:
	for puerta in mapa.puertas:
		var salida: Dictionary = planta.sitios[aqui].salidas[puerta.indice]
		if salida.dir != "arriba" or salida.get("tipo", "") != "puerta":
			continue
		if salida.get("cerrada_sala", false) or salida.get("a", -1) >= 0:
			if absf(johnny.position.x - puerta.position.x) < 64.0 and johnny.position.y < puerta.position.y + 128.0:
				if salida.get("cerrada_sala", false):
					return Idioma.t("Cerrado")
				var tipo: String = planta.sitios[salida.a].get("tienda", "")
				return Tienda.nombre(tipo) if Tienda.TIPOS.has(tipo) and planta.sitios[salida.a].tipo != "jefe" else ""
	return ""


# El número de una oficina de la torre en el cartel (L41): las puertas de su planta, de izquierda a derecha (y, a la misma
# altura, primero la de arriba), contando desde 1. También cuenta la del minijefe
func numero_oficina(sitio: Dictionary) -> int:
	var puertas := []
	for s in planta.sitios:
		if s.tipo != "pasillo":
			continue
		for salida in s.salidas:
			var a: int = salida.get("a", -1)
			if salida.tipo == "puerta" and a >= 0 and planta.sitios[a].tipo in ["apartamento", "jefe"]:
				puertas.append({"en": salida.en, "arriba": salida.dir == "arriba", "sitio": planta.sitios[a]})
		break
	puertas.sort_custom(func(x, y): return x.en < y.en or (x.en == y.en and x.arriba and not y.arriba))
	for i in puertas.size():
		if is_same(puertas[i].sitio, sitio):
			return i + 1
	return 1


# Johnny ha empujado la salida "i" del sitio en el que está
# Al acercarse a la puerta de una tienda de la pared de abajo de la galería (puerta.gd: cerca), que no tiene letrero a la
# vista, Johnny dice qué tienda es encima de la cabeza, como el grito de «¡¡¡LA LLAVE!!!» (gran_aviso, en mayúsculas):
# «¡¡¡UNA FERRETERÍA!!!» (Tienda.CON_ARTICULO). (También en el aviso de abajo, escondido, que es el que leen las pruebas)
func decir_tienda(i: int) -> void:
	if cambiando or not johnny.vivo:
		return
	var salida: Dictionary = planta.sitios[aqui].salidas[i]
	var tipo: String = planta.sitios[salida.a].get("tienda", "") if salida.get("a", -1) >= 0 else ""
	if tipo in Tienda.CON_ARTICULO:
		var texto := Idioma.t(Tienda.CON_ARTICULO[tipo])
		decir(texto)
		gran_aviso(Idioma.t("¡¡¡%s!!!") % texto.to_upper())   # (con sus tres signos a cada lado, como «¡¡¡LA LLAVE!!!»)


func cruzar(i: int) -> void:
	if cambiando or not johnny.vivo:
		return
	if aqui == planta.armas:
		return   # de la sala de pruebas no se sale por la puerta (para no salir sin querer): solo con F9
	if eventos.horda_en_marcha():
		# (18 nov, lo pidió el dueño) con la horda en el pasillo no se entra en ninguna parte: hay que acabar con ella
		decir(Idioma.t("¡¡¡PRIMERO, LA HORDA!!!"))   # (el aviso de abajo, escondido: el que leen las pruebas)
		gran_aviso(Idioma.t("¡¡¡PRIMERO, LA HORDA!!!"))
		Sonido.tocar("no")
		return
	var sitio: Dictionary = planta.sitios[aqui]
	var salida: Dictionary = sitio.salidas[i]
	# (y nunca sin haber cogido el regalo de bienvenida, la pistola y los lanzables: Johnny empieza solo con la fregona,
	# tienda_armas.gd, regalo_pendiente)
	if sitio.tipo == "mantenimiento" and salida.tipo == "puerta" and salida.get("a", -1) == 0:
		if guia.activa:
			for marca in mapa.marcas_sala:
				marca.refrescar()   # (por si se acaba de cerrar un tutorial: se miran cada segundo)
		if falta_sala() or preload("res://scripts/ui/tienda_armas.gd").regalo_pendiente(Guardado.cargar()):
			# (como el de «¡¡¡LA LLAVE!!!», pero por encima del letrero de la guía y más rato, que es más larga)
			gran_aviso(Idioma.t("¡¡¡MEJOR INVESTIGO UN POCO MÁS!!!"), Tema.AMARILLO, 160.0, 2.2)
			Sonido.tocar("no")
			return
	var arreglo := supervivientes.averia.no_cruzar()   # el técnico, que no se va sin arreglar el cable
	if arreglo == "":
		arreglo = supervivientes.tornos.no_cruzar()   # la recepcionista, abriendo los tornos
	if arreglo != "":
		decir(arreglo)
		Sonido.tocar("no")
		return
	if sitio.tipo != "pasillo" and cerrada:
		if supervivientes.en_horda():
			decir(Idioma.t("Aguanta: aún está forzando la cerradura"))
		elif not mapa.peligros.any(func(p): return p.has_method("al_probar_puerta") and p.al_probar_puerta()):   # (la morgue de la torre tiene su frase)
			gran_aviso(Idioma.t("¡¡¡SE HA ATASCADO!!!"))   # (cada vez: la puerta se abre al no quedar zombis)
		Sonido.tocar("no")
		return
	var espera := supervivientes.escolta.no_cruzar()   # la farmacéutica herida, lejos o en el suelo
	if espera != "":
		decir(espera)
		Sonido.tocar("no")
		return
	match salida.cerrojo:
		"nunca":
			if salida.tipo == "ascensor":
				aviso_una_vez("ascensor_%d" % planta.num, Idioma.t("¡¡¡TENGO QUE REPARARLO!!!"))
			elif salida.tipo == "llegada" and not sitio.get("azotea", false):
				aviso_una_vez("portal", Idioma.t("¡¡¡ESTÁ BLOQUEADO!!!"))   # (el portal de la planta baja)
			elif salida.get("cerrada_sala", false):
				# (las puertas cerradas de la torre, sin nada detrás: Planta.generar, 9 dic. Cada vez, como «¡¡¡SE HA ATASCADO!!!»)
				decir(Planta.aviso_de(salida))   # (el aviso de abajo, escondido: el que leen las pruebas)
				gran_aviso(Idioma.t("¡¡¡ESTÁ CERRADO!!!"))
				Sonido.tocar("no")
			else:
				decir(Planta.aviso_de(salida))   # (ya traducido)
				Sonido.tocar("no")
			return
		"llave":
			# (en la torre, el informático joven del equipo teclea el código sin tenerlo)
			var sin_codigo: bool = ed.cerrojo == "codigo" and not planta.tiene_llave and supervivientes.abre_codigo()
			if sin_codigo:
				planta.tiene_llave = true
			if not planta.tiene_llave:
				aviso_una_vez("jefe_%d" % planta.num, falta_llave())
				return
			salida.cerrojo = ""
			# La llave maestra (centro comercial) no se gasta: abre todas las puertas de la planta, sin más avisos (al
			# cambiar de planta se queda en la de antes: tiene_llave es de cada planta)
			if not ed.cerrojo in ["maestra", "tarjeta"]:
				# La llave se gasta al abrir: la puerta queda abierta para siempre
				planta.tiene_llave = false
				planta.llave_usada = true
				decir(Idioma.t("El informático joven se salta el teclado: la puerta se abre") if sin_codigo else
					{"codigo": Idioma.t("Tecleas el código: la puerta se abre")}.get(
					ed.cerrojo, Idioma.t("Abres con la llave")))
				Sonido.tocar("compra")
		"maestra":
			# (centro comercial) las tiendas y la sala de mantenimiento, cerradas hasta coger la llave maestra del guardia:
			# Johnny dice lo mismo que ante la puerta del jefe de los Apartamentos, una vez por puerta y planta
			if not planta.tiene_llave:
				aviso_una_vez("cerrada_%d_%d" % [planta.num, i], falta_llave())
				return
		"jefa":
			if not planta.jefa_muerta:
				aviso_una_vez("escaleras_%d" % planta.num, falta_llave())   # (la salida de incendios)
				return
	Sonido.tocar("puerta")
	if salida.tipo == "escaleras":
		subir()
		return
	await montar(salida.a, salida.vuelta)
	if planta.sitios[aqui].tipo != "pasillo":
		return
	tutorial({"maestra": "centro", "codigo": "torre", "tarjeta": "torre"}.get(ed.cerrojo, "apartamentos"))
	# (M123, 16 nov) al salir con la llave del jefe a la planta baja, donde está la sala de mantenimiento: que pase por ella
	# antes de la pelea; y al salir de la sala sin ningún lanzable encima, que los lleve
	if planta.tiene_llave and planta.num == 1:
		tutorial("antes_jefe")
	if sitio.get("tipo", "") == "mantenimiento" and lanzables.tipos().is_empty():
		tutorial("lanzables_siempre")
	if salida.tipo == "ascensor":
		decir(Planta.nombre_de(planta), 2.5)   # de vuelta de la sala de mantenimiento: en qué planta se está
	elif planta.get("ascensor_nuevo", false):
		# al salir al pasillo tras acabar con el jefe (con el ascensor ya a la vista), Johnny cuenta que lo ha arreglado
		planta.erase("ascensor_nuevo")
		decir(Idioma.t("Johnny: «¡He podido arreglar el ascensor! Ya puedo bajar a la planta baja, a la sala de mantenimiento»"), 5.0)
		tutorial("ascensor")


# El ascensor (M5): al caer el jefe de la planta, Johnny lo arregla. Solo baja a la sala de mantenimiento de la
# planta baja (la misma del principio, que se añade a esta planta como un sitio más, y con ella las viviendas de su
# puerta de la derecha) y vuelve aquí, nunca a otra planta. En la planta baja no hace falta (la sala está ahí mismo)
# y la azotea no tiene
func arreglar_ascensor() -> void:
	var i := puerta_de_tipo("ascensor")
	var ascensor: Dictionary = planta.sitios[0].salidas[i]
	if planta.num == 1 or ascensor.tipo != "ascensor" or sala_mantenimiento.is_empty():
		return
	planta.mantenimiento = planta.sitios.size()
	# la sala, con su puerta cambiada: lleva al ascensor de esta planta (lo demás, lo de siempre)
	var sala: Dictionary = sala_mantenimiento.duplicate()
	sala.salidas = sala.salidas.map(func(s): return s.duplicate())
	sala.salidas[0].merge({"tipo": "ascensor", "vuelta": i}, true)
	planta.sitios.append(sala)
	# y las viviendas, con su puerta a esta sala
	if sala_viviendas.is_empty():
		return
	planta.viviendas = planta.sitios.size()
	var casas: Dictionary = sala_viviendas.duplicate()
	casas.salidas = [casas.salidas[0].duplicate()]
	casas.salidas[0].a = planta.mantenimiento
	planta.sitios.append(casas)
	sala.salidas[1].a = planta.viviendas
	ascensor.merge({"a": planta.mantenimiento, "vuelta": 0, "cerrojo": "", "aviso": ""}, true)
	planta.ascensor_nuevo = true   # (el aviso de Johnny, al salir al pasillo: ver cruzar)


# Por las escaleras, a la planta siguiente (o, después de la última, se acabó)
func subir() -> void:
	logros.planta_pasada()
	if planta.num >= Planta.PLANTAS:
		cambiando = true
		terminar(true)
		return
	var premio := eventos.superado()   # el apagón o el incendio de la planta que se deja: sus dólares (eventos.gd)
	var superado := eventos.evento if premio != "" else ""
	if guarda_partida:
		PartidaGuardada.apuntar(self, planta.num + 1)   # lo que se lleva al llegar a ella, por si se cierra el juego
	nueva_planta(planta.num + 1)
	await montar(0, puerta_de_llegada())
	var texto: String = Planta.nombre_de(planta)
	if planta.get("azotea", false):   # (en la torre, la planta 10, el laboratorio)
		texto = Idioma.t("%s · ¡El último combate del edificio!") % Planta.nombre_de(planta) if planta.edificio == "torre" 			else Idioma.t("Azotea · ¡El último combate del edificio!")
	decir(texto if premio == "" else "%s · %s" % [texto, premio], 2.5 if premio == "" else 3.5)
	supervivientes.avisar_pista(3.0 if premio == "" else 4.0)   # (la recepcionista rescatada: dónde está la llave o el código)
	if planta.num >= 3:
		logros.cumplir("sube_conserje")
	if superado != "":
		soltar_municion_armas(johnny.position + Vector2(40, 30))   # (y munición de sus armas: 16 nov)
		logros.cumplir({"apagon": "se_fue_la_luz", "incendio": "simulacro"}[superado])


func _physics_process(delta: float) -> void:
	if not terminada:
		duracion += delta
	if mapa == null or cambiando:
		return
	# Con poca vida (menos del 30 %) se oye el corazón
	latido -= delta
	if johnny.vivo and johnny.vida < johnny.stats.vida_max * 0.3 and latido <= 0.0:
		latido = 0.9
		Sonido.tocar("latido")
	mirar_tutoriales()
	var sitio: Dictionary = planta.sitios[aqui]
	poner_lugar()
	if sitio.tipo == "pasillo" or sitio.limpio:
		return
	if sitio.get("fuga", false):
		# (el laboratorio y el animalario de la torre, hasta su cinemática: aún no hay zombis, pero ya no se sale; 20 dic, el dueño)
		if not cerrada:
			cerrar_salida()
		return
	rescatar_atascados(delta)
	var quedan: bool = not get_tree().get_nodes_in_group("zombis").is_empty() or (sitio.tipo == "jefe" and not jefa_salio) \
		or sitio.get("pendiente", false)   # (la morgue de la torre, hasta quemar a los nomuertos: peligros/morgue.gd)
	mirar_ring(sitio)
	# Nada más entrar, la puerta se cierra detrás de Johnny: ya no se vuelve al pasillo hasta matarlos a todos (9 nov;
	# antes se cerraba al alejarse 110 de ella y daba tiempo a darse la vuelta y salir)
	if not cerrada and quedan:
		cerrar_salida()
		guia.mostrar("atacar")   # (la primera pelea, en la primera partida; guia.gd)
	elif not quedan:
		sitio.limpio = true
		cerrada = false
		if sitio.tipo == "jefe":
			planta.jefa_muerta = true
			arreglar_ascensor()
			Sonido.musica("menu")
			var quien := Idioma.t(planta.el_jefe)   # («la portera», «the super»): con la primera letra en mayúscula
			quien = quien.left(1).to_upper() + quien.substr(1)
			decir((Idioma.t("¡%s ha caído!") if sitio.get("azotea", false) else Idioma.t("¡%s ha caído! Las escaleras ya están abiertas")) % quien, 4.0)
			if sitio.get("azotea", false) and final_de(planta.jefe).is_empty():
				fin_del_edificio()   # (el jefe de relleno de una azotea sin su final: el de verdad lo llama al caer)
		else:
			decir(Idioma.t("¡Piso limpio! La puerta se ha abierto"))
			encender_tele(sitio)
			# con alguien en los trasteros, las cocinas ya se abren: la primera vez, su ventana (17 nov)
			if Objetos.hay_comida() and not Garaje.activo:
				tutorial("cocinas")
			logros.cumplir("primer_turno")
		actualizar_puertas()
		Sonido.tocar("limpio")
		get_tree().create_timer(0.25).timeout.connect(Sonido.tocar.bind("puerta"))
		supervivientes.piso_limpio(aqui)


# La puerta por la que ha entrado Johnny se cierra detrás de él: no se sale hasta que no quede ningún zombi
func cerrar_salida() -> void:
	if dev.puertas:   # (el modo dev, con las puertas abiertas)
		return
	cerrada = true
	actualizar_puertas()
	decir(Idioma.t("¡La puerta se ha cerrado detrás de ti!"))
	Sonido.tocar("portazo")


# El helipuerto (la azotea): el jefe espera en el aro amarillo (minijefe.gd, esperando) y, en cuanto Johnny entra en
# las líneas blancas (planta.gd, PLATAFORMA), empieza la pelea. Los acompañantes que se hayan quedado fuera entran con
# él. (Era una plataforma elevada con su rampa: desde el 11 nov la azotea entera es la imagen de GPT, a ras de suelo)
func mirar_ring(sitio: Dictionary) -> void:
	if not sitio.has("helipuerto") or not jefa_salio:
		return
	if not (is_instance_valid(jefa) and jefa is Minijefe and jefa.esperando):
		return
	if not mapa.en_plataforma(johnny.global_position, johnny.RADIO + 6.0):
		return
	jefa.esperando = false
	var lado := -1.0
	for a in get_tree().get_nodes_in_group("aliados"):
		if not mapa.en_plataforma(a.global_position, 16.0):
			a.global_position = mapa.a_la_plataforma(johnny.global_position + Vector2(36.0, 40.0 * lado), 24.0)
			lado = -lado


# El científico muerto de esta planta, si está en este sitio y su página falta por encontrar (historia.gd). Si
# ya se encontró en otra partida, no sale: la historia no se repite
func poner_cientifico(idx: int) -> void:
	var c: Dictionary = planta.get("cientifico", {})
	if c.is_empty() or c.sitio != idx:
		return
	# la primera página que te falte (si ya la has cogido en esta planta, la que cogiste)
	var pagina: Dictionary = c.pagina if c.cogida else pagina_aqui()
	if pagina.is_empty():
		return
	var cuerpo := CIENTIFICO.new()
	cuerpo.montar(pagina, c.pos)
	cuerpo.johnny = johnny
	cuerpo.mapa = mapa
	cuerpo.zona = mapa.zona_en(c.pos)
	mapa.cosas.add_child(cuerpo)
	if c.cogida:
		cuerpo.vaciar()
	else:
		cuerpo.cogida.connect(_al_coger_pagina.bind(pagina))


# ── El código de Torre Velaria: sus tres cifras, en tres ordenadores de los departamentos (Planta.codigo) ──

# Los ordenadores de este sitio, la primera vez que se entra (luego se quedan en su mapa, leídos o no)
func poner_terminales(idx: int) -> void:
	for d in planta.get("codigo", {}).get("terminales", []):
		if d.sitio != idx:
			continue
		var terminal := TERMINAL.new()
		terminal.montar(d, mapa, johnny)
		mapa.cosas.add_child(terminal)
		terminal.leido.connect(_al_leer_terminal)


# Johnny ha leído una cifra: salta el «control de productividad» (se despiertan los zombis de aquí) y, con las tres,
# la sala del jefe se puede abrir (como con la llave: tiene_llave)
func _al_leer_terminal() -> void:
	var leidos: Array = planta.codigo.terminales.filter(func(d): return d.leido)
	var cifras := ""
	for d in planta.codigo.terminales:
		cifras += str(d.cifra) if d.leido else "_"
	gran_aviso(cifras.replace("", " ").strip_edges(), Tema.AMARILLO)
	for z in get_tree().get_nodes_in_group("zombis"):
		if z.get("dormido"):
			z.despertar()
	if leidos.size() < planta.codigo.terminales.size():
		decir(Idioma.t("Cifra %d de %d. ¡Control de productividad: despiertan todos!") % [leidos.size(),
			planta.codigo.terminales.size()], 3.0)
		return
	planta.tiene_llave = true
	Sonido.tocar("compra")
	var sala: String = Edificios.MINIJEFES.get(planta.jefe, {}).get("la_tienda", "")
	sala = Idioma.t(sala) if sala != "" else Idioma.t("la sala de %s") % Idioma.t(planta.el_jefe)
	decir(Idioma.t("Ya tienes el código: abre %s") % sala, 3.5)


func _al_coger_pagina(p: Dictionary) -> void:
	planta.cientifico.cogida = true
	planta.cientifico.pagina = p
	leer_pagina(p)
	encender_tele()   # (si el apartamento de la tele ya estaba limpio)


# Ha caído el jefe final (el gerente mutado, en la azotea): cuando se ha visto caer, el juego sigue y
# llega el helicóptero de Velaria a por Johnny (helicoptero.gd). La
# azotea no tiene más salida: el helicóptero suelta una escalera de cuerda y, al llegar Johnny a ella, se acaba el
# edificio (subir_al_helicoptero)
func fin_del_edificio() -> void:
	var donde := aqui
	await get_tree().create_timer(1.6, false).timeout
	if donde != aqui:
		return
	if mapa.laboratorio:
		# en el laboratorio de la torre no baja el helicóptero: se abre la puerta del helipuerto y se sube por ella
		mapa.laboratorio.abrir_salida(subir_al_helicoptero)
		decir(Idioma.t("¡El ascensor del helipuerto se ha abierto! Sube por él"), 4.0)
		return
	var heli := Helicoptero.new()
	heli.destino = planta.sitios[aqui].get("helipuerto", johnny.position)
	heli.johnny = johnny
	heli.escalera_lista.connect(func(): decir(Idioma.t("¡Acércate a la escalera para subir al helicóptero!"), 4.0))
	heli.agarrada.connect(subir_al_helicoptero)
	mapa.cosas.add_child(heli)
	decir(Idioma.t("¡Un helicóptero de Velaria viene a por ti!"), 4.0)


# El final de un edificio que no sale al irse en el helicóptero sino al empezar el siguiente por primera vez (lo pidió el
# dueño: el de los Apartamentos el 16 nov y el del centro comercial el 18 nov): {edificio que empieza: relato que sale}
const RELATO_AL_EMPEZAR := {"centro": "apartamentos", "torre": "centro"}


# Johnny ha llegado a la escalera de cuerda del helicóptero: se acaba el edificio, como al subir las últimas escaleras
func subir_al_helicoptero() -> void:
	if cambiando or terminada or not johnny.vivo:
		return
	cambiando = true   # (que no pase nada detrás del final del edificio)
	if not edificio in RELATO_AL_EMPEZAR.values():   # (esos salen al empezar el edificio siguiente: RELATO_AL_EMPEZAR)
		await ver_relato(edificio)
	subir()


# Apunta la página para siempre y la enseña con el juego parado
func leer_pagina(p: Dictionary) -> void:
	Historia.apuntar(p.id)
	Sonido.tocar("compra")
	var paginas: Array = Historia.dosier(edificio).paginas
	get_tree().paused = true
	menus.pagina(p, paginas.find(p) + 1, paginas.size(), func(): get_tree().paused = false)


# M91: la tele de la planta se enciende (pantalla en blanco y un «!» encima) al limpiar su apartamento, si has cogido la
# página del dosier de esta planta y queda una noticia de este edificio por ver (se mira al limpiar y al coger la página)
func encender_tele(_sitio := {}) -> void:
	for otro in planta.sitios:
		if otro.has("tele") and otro.limpio and otro.tele.estado == "apagada" and tele_con_pagina() \
				and not Historia.noticias_pendientes(edificio, Guardado.cargar()).is_empty():
			otro.tele.estado = "encendida"
			Sonido.tocar("compra")
			if mapa.tele_salon and mapa.sitio == otro:
				mapa.tele_salon.encender()


# La noticia se hace con la documentación que Johnny le pasa a la periodista: la tele de la planta solo se enciende si en
# esta planta ya has cogido la página del dosier del muerto (o si en esta planta no hay ninguna que coger: así las noticias
# de páginas ya cogidas no se quedan sin ver)
func tele_con_pagina() -> bool:
	return planta.get("cientifico", {}).get("cogida", false) or pagina_aqui().is_empty()


# La página que lleva el científico de esta planta, o {} si aquí no sale (Historia.pagina_de_planta: cada página tiene su
# planta mínima y la 5 solo sale tras completar el edificio, en la planta sorteada al empezar)
func pagina_aqui() -> Dictionary:
	if planta.get("cientifico", {}).is_empty():
		return {}
	return Historia.pagina_de_planta(Guardado.cargar(), edificio, planta.num, planta_pagina5)


# Con la tele del salón encendida y el clic delante de ella: salen seguidas, con el juego parado, todas las noticias de este
# edificio que aún no has visto y cuya página ya tienes (si cogiste páginas sin ver su tele, se ponen al día). Cada una
# vista entera queda en VIDEOS.EXE del ordenador; al acabar la última, la tele se apaga para siempre. Si la cierras antes,
# sigue encendida con las que falten
func abrir_tele() -> void:
	var tele: Node2D = mapa.tele_salon
	if Historia.noticias_pendientes(edificio, Guardado.cargar()).is_empty() or terminada or tele == null:
		return
	get_tree().paused = true
	poner_noticia(tele)


func poner_noticia(tele: Node2D) -> void:
	var n: Dictionary = Historia.noticias_pendientes(edificio, Guardado.cargar())[0]
	menus.noticia(n, func(entera: bool):
		if entera:
			Historia.ver_noticia(n.id)
			if not Historia.noticias_pendientes(edificio, Guardado.cargar()).is_empty():
				poner_noticia(tele)   # (la siguiente, sin soltar la pausa)
				return
			tele.apagar()   # (sin frase al acabar: ya lo explica el ordenador)
		get_tree().paused = false)


# Un grito grande encima de Johnny, como el de «¡¡¡LA LLAVE!!!», para lo que no hay que perderse (lo nuevo en el ordenador,
# un logro, una skin): letra de 32, amarilla, que sube y se apaga en 1,4 s. Va además del aviso de abajo, que se lee peor
# ("alto": lo que sube por encima de Johnny; "dura": lo que tarda en irse, más en una frase larga)
# Si Johnny está tan al borde de la pantalla que la frase se cortaría, se corre hacia dentro hasta verse entera
func gran_aviso(texto: String, color := Tema.AMARILLO, alto := 110.0, dura := 1.4) -> void:
	if johnny == null or not johnny.is_inside_tree():
		return
	var etiqueta := Zombi.texto_flotante(johnny.get_parent(), johnny.global_position + Vector2(0, -alto), texto, color, 32,
		true, dura)
	var sin_luz := CanvasItemMaterial.new()   # (que no lo apague la penumbra de los pisos)
	sin_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	etiqueta.material = sin_luz
	# Con Johnny pegado a un lado de la pantalla, la frase se corre hacia dentro lo justo para leerse entera (sigue a la
	# altura de su cabeza). "a_la_vista" es el trozo del mapa que se ve ahora mismo
	var a_la_vista: Rect2 = get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()
	var ancho: float = etiqueta.get_minimum_size().x
	var margen := 12.0
	if ancho + margen * 2.0 <= a_la_vista.size.x:
		etiqueta.global_position.x = clampf(etiqueta.global_position.x, a_la_vista.position.x + margen,
			a_la_vista.end.x - ancho - margen)


# Un aviso de Johnny encima de su cabeza (como el de la llave) que solo sale la primera vez: las siguientes, ni frase ni
# sonido. "clave" dice cuándo vuelve a valer (con el número de la planta, una vez por planta)
func aviso_una_vez(clave: String, texto: String) -> void:
	if avisos_dichos.has(clave):
		return
	avisos_dichos[clave] = true
	gran_aviso(texto)
	Sonido.tocar("no")


# Lo que dice Johnny ante la puerta del jefe o la salida de incendios cerradas: le falta la llave (o el código). En el
# centro comercial, también ante las tiendas y la sala de mantenimiento, hasta coger la llave maestra
func falta_llave() -> String:
	return {"codigo": Idioma.t("¡¡¡NECESITO EL CÓDIGO!!!"), "tarjeta": Idioma.t("¡¡¡NECESITO UNA TARJETA!!!")}.get(
		ed.cerrojo, Idioma.t("¡¡¡NECESITO UNA LLAVE!!!"))


func _al_coger_llave() -> void:
	planta.tiene_llave = true
	Sonido.tocar("compra")
	if ed.cerrojo in ["maestra", "tarjeta"]:
		# la llave maestra (o la tarjeta de la torre): abre todas las puertas de la planta a la vez (sus luces se ponen
		# verdes) y solo se grita
		actualizar_puertas()
		gran_aviso(Idioma.t("¡¡¡LA TARJETA!!!") if ed.cerrojo == "tarjeta" else Idioma.t("¡¡¡LA LLAVE!!!"))
	else:
		decir(Idioma.t("Has cogido la llave del %s") % nombre_jefa(), 3.0)
		gran_aviso(Idioma.t("¡¡¡LA LLAVE!!!"))   # un grito grande encima de Johnny, para que se vea que la ha cogido


# ── El guardia de seguridad (centro comercial): lleva la llave maestra y ronda el pasillo ──

# Lo saca en el pasillo, lejos de la puerta por la que llega Johnny, con la vida que le quedara
func poner_guardia() -> void:
	var g: Dictionary = planta.guardia
	var sitio: Dictionary = planta.sitios[aqui]
	var puntas := [Vector2(Planta.MURO + 70, sitio.alto / 2.0), Vector2(sitio.ancho - Planta.MURO - 70, sitio.alto / 2.0)]
	guardia = meter_zombi("guardia", mapa.punto_libre(johnny.position, 500.0))
	guardia.importante = true
	guardia.vida_max = int(guardia.vida_max * (1.0 + 0.2 * (planta.num - 1)))   # cada planta, algo más duro
	guardia.vida = guardia.vida_max if g.vida < 0 else g.vida
	guardia.puntas = puntas
	guardia.alerta = g.alerta
	guardia.rugido.connect(_al_rugir)


# Al salir del pasillo, se apunta cómo estaba (si vuelves, sigue igual de herido y de alerta)
func guardar_guardia() -> void:
	if guardia and is_instance_valid(guardia) and guardia.estado != "muerto":
		planta.guardia.vida = guardia.vida
		planta.guardia.alerta = guardia.alerta
	guardia = null


# Los guardias que llama con el rugido: 4 en la planta baja y 2 más en cada planta de arriba
func guardias_del_rugido() -> int:
	return REFUERZOS + REFUERZOS_POR_PLANTA * maxi(planta.num - 1, 0)


# El rugido: llegan sus guardias corriendo por las dos puntas del pasillo (sin más aviso: el «¡¡¡GRRR!!!» lo dice todo)
func _al_rugir() -> void:
	# Johnny, petrificado por el rugido (zombi_guardia.gd): lo dice encima de la cabeza, para que se entienda por qué
	# no se mueve (dura lo mismo que el rugido)
	gran_aviso(Idioma.t("¡¡¡QUÉ SUSTO!!!"), Tema.AMARILLO, 110.0, preload("res://scripts/zombis/zombi_guardia.gd").RUGIDO_DURA)
	var sitio: Dictionary = planta.sitios[aqui]
	for i in guardias_del_rugido():
		var x: float = Planta.MURO + 50 if i % 2 == 0 else sitio.ancho - Planta.MURO - 50
		var donde := Vector2(x, sitio.alto / 2.0 + randf_range(-60, 60))
		if donde.distance_to(johnny.position) < 250.0:
			donde.x = sitio.ancho - donde.x   # no encima de Johnny: por la otra punta
		var refuerzo: Node2D = meter_zombi("vigilante", donde)
		refuerzo.set_meta("llamado", true)   # (los guardas que llama el guardia no sueltan nada: lo mismo que los vecinos de un jefe)
		refuerzo.velocidad = REFUERZOS_VELOCIDAD * Alerta.velocidad()   # (con la mejora del VD-7, también: alerta.gd)
		if refuerzo.get("agente") != null:
			refuerzo.agente.max_speed = refuerzo.velocidad


# Ha caído: suelta la llave maestra donde estaba (se queda en el suelo del pasillo hasta que Johnny la coja), sin
# más aviso: la llave brilla en el suelo
func _al_caer_guardia(zombi: Node2D) -> void:
	planta.guardia.vivo = false
	planta.llave = {"sitio": aqui, "pos": zombi.position}
	mapa.call_deferred("poner_llave", zombi.position)
	# (hasta el 1 dic, en la planta de la joyería soltaba también la llave dorada de su cámara acorazada: ahora se abre con
	# la rueda de combinación, joyeria.gd)


# En los Apartamentos, el zombi que lleva la llave del apartamento de la jefa (planta.gd lo elige al azar entre los de
# la planta): es un zombi como los demás (no se le ve nada) y, al caer, suelta la llave donde estaba. "dato" es su apunte en la lista de zombis del sitio: al caer se le quita la llave,
# para que no vuelva a llevarla si Johnny sale del sitio sin limpiar y vuelve a entrar
func zombi_de_la_llave(zombi: Node2D, dato: Dictionary) -> void:
	zombi.set_meta("llave", true)
	guia.marcar_llave(zombi)   # (en la primera partida, con su llavecita encima)
	zombi.importante = true
	zombi.murio.connect(func():
		dato.erase("llave")
		planta.llave = {"sitio": aqui, "pos": zombi.position}
		mapa.call_deferred("poner_llave", zombi.position)
		decir(Idioma.t("¡Ha caído el durmiente de la llave! Ha soltado la llave del %s") % nombre_jefa(), 3.0))


# El nombre del apartamento de la jefa ("2ºC"...), ya traducido ("2C")
func nombre_jefa() -> String:
	for s in planta.sitios:
		if s.tipo == "jefe":
			return Planta.nombre_de_sitio(s)
	return ""


# Un aviso en el centro de la pantalla que se va solo (hoy escondido: ver _ready). Durante la presentación de un jefe no sale: se guarda (el
# último) y sale al acabar (ui/presentacion.gd)
func decir(texto: String, segundos := 2.2) -> void:
	if presentacion.activa:
		presentacion.pendiente = [texto, segundos]
		return
	aviso.text = texto
	aviso.modulate.a = 1.0
	if aviso_tween:
		aviso_tween.kill()   # que el aviso de antes, al irse, no se lleve este
	var tween := aviso.create_tween()
	aviso_tween = tween
	tween.tween_interval(segundos)
	tween.tween_property(aviso, "modulate:a", 0.0, 0.5)


func _al_morir_johnny() -> void:
	if guarda_partida:
		PartidaGuardada.borrar()   # ya, por si se cierra el juego antes del cartel de derrota
	# Un momento para verlo caer, y el cartel de derrota (sin letrero encima)
	await get_tree().create_timer(1.0).timeout
	terminar(false)


# Tras una derrota (M31), la partida nueva empieza como si todo hubiera sido una pesadilla: la pantalla sale de negro,
# Johnny está tumbado en el suelo de la sala de mantenimiento, se levanta (sus dibujos del tropezón) y dice una de
# FRASES_DESPERTAR. Así se entiende por qué vuelve a estar allí y el edificio otra vez lleno de zombis
func despertar() -> void:
	negro.modulate.a = 1.0
	johnny.despertar(DESPERTAR)
	create_tween().tween_property(negro, "modulate:a", 0.0, 0.8)
	await get_tree().create_timer(0.6, false).timeout
	gran_aviso(Idioma.t(FRASES_DESPERTAR.pick_random()), Tema.AMARILLO, 110.0, DESPERTAR)
	await get_tree().create_timer(DESPERTAR, false).timeout


# Los dólares que salen en el HUD: los ahorrados más los de esta partida
func cartera() -> int:
	return ahorrados + dolares


# El mutágeno que se ve (en el inventario y en el árbol de talentos) y que se puede gastar: el guardado más el de
# esta partida
func mutageno_total() -> int:
	return mutageno_ahorrado + mutageno


# Un zombi caído llena la barra del mutágeno (MUTAGENO_ZOMBI): cada vez que llega al 100 %, un mutágeno más, y la barra
# sigue con lo que sobra. El HUD (hud.gd) ve el cambio y lo anima; aquí, el sonido, el efecto de la mutación en Johnny
# (el ADN que sube, "mutar") y un «+1» encima de su cabeza (gran_aviso). En el tope (TOPE, «MAX») ya no se llena
func llenar_mutageno(puntos: int) -> void:
	if puntos <= 0 or mutageno_total() >= TOPE:
		return
	mutageno_barra += puntos
	var ganados := 0
	while mutageno_barra >= MUTAGENO_BARRA and mutageno_total() < TOPE:
		mutageno_barra -= MUTAGENO_BARRA
		mutageno += 1
		ganados += 1
	if mutageno_total() >= TOPE:
		mutageno_barra = 0
	if ganados > 0:
		Sonido.tocar("mutageno_punto")
		if johnny and johnny.vivo:
			EfectoSuelo.soltar(johnny, "mutar", Vector2.ZERO)
			gran_aviso("+%d" % ganados, CHAPA_UI.MORADO)   # (encima de su cabeza, con la letra de sus gritos, como «¡¡¡LA LLAVE!!!», en el morado del mutágeno)


# Lo que llena la barra un zombi de este tipo
func mutageno_de(tipo: String) -> int:
	return MUTAGENO_ZOMBI.get(tipo, MUTAGENO_OTRO)


# Los dólares que aún caben hasta el tope (TOPE, contando lo ahorrado)
func cabe_dolares() -> int:
	return maxi(0, TOPE - cartera())


# Suma dólares a la partida sin pasar del tope. Devuelve los que han entrado
func sumar_dolares(n: int) -> int:
	var entran := mini(n, cabe_dolares())
	dolares += entran
	return entran


# Suelta billetes donde ha caído un zombi (en el tope, MAX, ninguno)
func soltar_billetes(cuantos: int, donde: Vector2) -> void:
	if cabe_dolares() <= 0:
		return
	for i in cuantos:
		var billete := BILLETE.new()
		billete.johnny = johnny
		billete.position = donde
		billete.puede = func() -> bool: return cabe_dolares() > 0
		billete.cogido.connect(func():
			var vale := sumar_dolares(valor_billete())
			Sonido.tocar("moneda")
			numero(billete.position, "+$%d" % vale, Tema.VERDE))
		mapa.cosas.add_child.call_deferred(billete)


var no_puedo_mas_hasta := 0   # hasta cuándo (Time.get_ticks_msec) no vuelve a decir «No puedo llevar más»


# Lo que vale un billete al cogerlo: $1 (con la skin del gerente, la mitad de las veces $2: Skins.comision)
func valor_billete() -> int:
	return 2 if randf() < Skins.comision(johnny.skin) else 1


# Un molotov o una granada en el suelo: se coge pasando por encima, si cabe en la mochila
# Un lanzable en el suelo, de la clave "k" (el tipo y, si no es Normal, su calidad: Lanzables.clave). "tirado": lo ha
# tirado Johnny desde el inventario (no vuelve hasta que se aparte), con las partidas que le quedaban ("quedan",
# Armas.nuevas; -1, las de uno nuevo)
func soltar_lanzable(k: String, donde: Vector2, tirado := false, quedan := -1) -> void:
	var tipo := Lanzables.tipo_de(k)
	var calidad := Lanzables.calidad_de(k)
	var cosa := BILLETE.new()
	cosa.johnny = johnny
	cosa.icono = ICONOS_LANZABLES[tipo]
	cosa.tamano = 1.0
	cosa.tirado = tirado
	cosa.position = donde
	cosa.puede = lanzables.cabe.bind(k)
	cosa.al_no_caber = no_puedo_mas
	if calidad > 0:   # (como las armas mejoradas: un brillo del color de su calidad)
		var brillo := PointLight2D.new()
		brillo.texture = load("res://escenas/luces/luz_suave.tres")
		brillo.texture_scale = 0.2
		brillo.color = Armas.color(calidad)
		brillo.range_item_cull_mask = Luz.TODAS
		brillo.position = Vector2(0, -8)
		cosa.add_child(brillo)
	cosa.cogido.connect(func():
		if quedan >= 0:
			lanzables.meter_de_baul(k, 1, quedan)   # (con sus partidas, como al sacarlo del baúl)
		else:
			lanzables.sumar(k)
		Sonido.tocar("compra")
		var texto: String
		match tipo:
			"molotov": texto = Idioma.t("+1 molotov")
			"granada": texto = Idioma.t("+1 granada")
			"atraedora": texto = Idioma.t("+1 atraedora")
			_: texto = Idioma.t("+1 congeladora")
		numero(cosa.position, texto, Armas.color(calidad) if calidad > 0 else Lanzables.COLORES[tipo]))
	mapa.cosas.add_child.call_deferred(cosa)


# Una caja de munición: un cargador más para el arma de fuego (johnny.sumar_municion). Va hacia Johnny solo si le cabe.
# Con "tipo", la que ha tirado Johnny desde el inventario: vuelve entera
# ("cuanta" de ese tipo), si le cabe. "salida": hacia dónde sale despedida (la del baúl del cazador: abrir_premio)
func soltar_municion(donde: Vector2, tipo := "", cuanta := 0, salida := Vector2.ZERO) -> void:
	var cosa := BILLETE.new()
	cosa.johnny = johnny
	if tipo == "":
		cosa.que_icono = icono_caja   # cambia si Johnny cambia de arma antes de cogerla
		cosa.icono = icono_caja()
	else:
		cosa.icono = icono_municion(tipo)
	cosa.tamano = 32.0 / cosa.icono.get_width()
	cosa.a_oscuras = true
	cosa.add_to_group("cajas_municion")
	cosa.position = donde
	if tipo == "":
		cosa.puede = johnny.quiere_municion
		# (solo si lleva un arma que gaste balas: sin ella la caja no es para él, y no dice nada)
		cosa.al_no_caber = func():
			for id in [johnny.huecos.fuego, repuesto("fuego")]:
				if id != "" and not Armas.datos(id).has("relleno"):
					no_puedo_mas()
					return
	else:
		cosa.tirado = salida == Vector2.ZERO
		cosa.salida = salida
		cosa.puede = func() -> bool: return johnny.sitio(tipo) >= cuanta
		cosa.al_no_caber = no_puedo_mas
	cosa.cogido.connect(func():
		if tipo == "":
			johnny.sumar_municion()
			tutorial("balas_jefes")   # (con el primer cargador, que guarde las balas para los jefes: 16 nov; antes, en la primera pelea)
		else:
			johnny.meter_municion(tipo, cuanta)
			johnny.coger_municion(tipo)
		Sonido.tocar("recargado")
		numero(cosa.position, Idioma.t("+munición"), Color("#ffd23f")))
	mapa.cosas.add_child.call_deferred(cosa)


# La munición que suelta un enemigo al morir: solo la de las armas de fuego que lleva Johnny, la de la mano o la de
# repuesto (una de las dos, al azar). Si gasta balas, cartuchos, cinta o granadas, una caja (soltar_municion); si es una
# especial, lo que la llena (una gasolina, un bidón de ácido o una batería: soltar_objeto). Si solo lleva la de cuerpo
# a cuerpo, nada (15 nov, M113)
func soltar_municion_zombi(donde: Vector2) -> bool:
	var armas := [johnny.huecos.fuego, repuesto("fuego")].filter(func(id): return id != "")
	if armas.is_empty():
		return false
	var id: String = armas.pick_random()
	if Armas.datos(id).has("relleno"):
		soltar_objeto(Armas.datos(id).relleno, donde)
	else:
		soltar_municion(donde)
	return true


# Lo que suelta un durmiente además del mutágeno (16 nov): un billete el 90 % de las veces y munición de
# un arma de fuego que lleve el 10 % (MUNICION_ZOMBI: soltar_municion_zombi, una u otra si lleva dos). Sin arma de fuego, también el billete
func soltar_premio_durmiente(donde: Vector2) -> void:
	if randf() < MUNICION_ZOMBI and soltar_municion_zombi(donde):
		return
	soltar_billetes(1, donde)


# El premio de munición de los eventos (eventos.gd; 16 nov): una de cada arma de fuego que lleve Johnny, la de la mano y
# la de repuesto (una caja, o lo que llena una especial: soltar_municion_zombi). Sin ninguna, nada
func soltar_municion_armas(donde: Vector2) -> void:
	for id in [johnny.huecos.fuego, repuesto("fuego")]:
		if id == "":
			continue
		if Armas.datos(id).has("relleno"):
			soltar_objeto(Armas.datos(id).relleno, donde)
		else:
			soltar_municion(donde)


# La munición que gastan las armas de fuego que lleva Johnny, la de la mano y la de repuesto (Armas.municion: en las
# especiales, lo que las llena). Vacía si solo lleva la de cuerpo a cuerpo
func municion_que_lleva() -> Array:
	var lista := []
	for id in [johnny.huecos.fuego, repuesto("fuego")]:
		if id != "" and not Armas.municion(id) in lista:
			lista.append(Armas.municion(id))
	return lista


# Las familias de las armas que lleva Johnny ahora (la de la mano, las de repuesto y los lanzables, si lleva alguno):
# "cuerpo", "distancia", "especial" y "arrojable". Los muebles solo dan materiales de estas (Objetos.pieza_de_mueble)
func familias_que_lleva() -> Array:
	var lista := []
	for id in johnny.huecos.values() + armas_guardadas:
		if id != "" and not Armas.familia(id) in lista:
			lista.append(Armas.familia(id))
	for m in lanzables.montones():
		if m[1] > 0 and not "arrojable" in lista:
			lista.append("arrojable")
	return lista


# El dibujo de la munición de un tipo (Armas.MUNICION)
func icono_municion(tipo: String) -> Texture2D:
	return load("res://assets/ui/iconos/%s.png" % Armas.MUNICION[tipo].icono)


# El dibujo de una caja de munición del suelo: el de la munición que daría al cogerla (la del arma de
# johnny.arma_de_caja; la MP5 gasta las balas de la pistola, pero se pinta su caja verde). Si ahora no es para ninguna
# (las lleva llenas), el de la munición del arma de fuego que lleva en la mano o, si esa se llena con un objeto de la
# mochila, la de repuesto; y si ninguna gasta balas, las de pistola
func icono_caja() -> Texture2D:
	var id: String = johnny.arma_de_caja()
	if id == "":
		for otra in [johnny.huecos.fuego, repuesto("fuego")]:
			if otra != "" and not Armas.datos(otra).has("relleno"):
				id = otra
				break
	if id == "mp5":
		return ICONO_MP5
	var tipo := Armas.municion(id) if id != "" else ""
	return icono_municion(tipo if tipo in Armas.MUNICION else "balas")


# Johnny pisa algo del suelo que no le cabe (un objeto, un arrojable o munición, con todo su sitio lleno): lo dice
# encima de su cabeza, con el grito grande y amarillo de «¡¡¡LA LLAVE!!!» (gran_aviso). Como mucho una vez cada 1,5 s, para que un montón de cosas juntas no lo repita sin parar
func no_puedo_mas() -> void:
	var ahora := Time.get_ticks_msec()
	if ahora < no_puedo_mas_hasta:
		return
	no_puedo_mas_hasta = ahora + 1500
	gran_aviso(Idioma.t("¡¡¡NO PUEDO LLEVAR MÁS!!!"))


# Un objeto en el suelo: se coge pasando por encima, si cabe en la mochila (la gasolina, el
# bidón de ácido y la batería, si caben en la munición: johnny.sitio). "tirado": lo ha tirado Johnny desde el inventario (no vuelve
# a la mochila hasta que se aparte). "salida": hacia dónde sale despedido, en vez de a un lado al azar (el armarito del baño).
# "anunciado": su nombre ya salió en amarillo sobre Johnny al abrir el mueble o el armarito, así que al cogerlo no sale
# también el «+1» blanco pequeño (eran dos textos para lo mismo; L40, 16 nov)
func soltar_objeto(id: String, donde: Vector2, tirado := false, salida := Vector2.ZERO, anunciado := false) -> void:
	var cosa := BILLETE.new()
	cosa.johnny = johnny
	cosa.salida = salida
	cosa.icono = load("res://assets/ui/iconos/%s.png" % Objetos.icono(id))
	cosa.tamano = 32.0 / cosa.icono.get_width()   # los de 16×16, cada píxel 2 unidades (el botiquín es de 32×32)
	cosa.a_oscuras = id in Armas.MUNICION   # la gasolina, el bidón de ácido y la batería se ven a oscuras, como la munición
	cosa.tirado = tirado
	cosa.position = donde
	cosa.puede = func() -> bool: return johnny.sitio(id) > 0 if id in Armas.MUNICION else Objetos.cabe(mochila, id)
	cosa.al_no_caber = no_puedo_mas
	cosa.cogido.connect(func():
		mochila.append(id)
		Objetos.apuntar_encontrado(id)   # para las Colecciones del ordenador
		Sonido.tocar("compra")
		if not anunciado:
			numero(cosa.position, "+1 " + Objetos.nombre(id), Tema.TINTA)
		johnny.coger_municion(id))   # si es una gasolina, el lanzallamas vacío se llena con ella (el lanza ácido, con un bidón, y el lanza rayos, con una batería)
	mapa.cosas.add_child.call_deferred(cosa)


# Un arma en el suelo (tirada desde el inventario, o la que suelta Johnny al llevar ya dos de ese tipo), con su
# calidad (las mejoradas, con un brillo de su color): al volver a cogerla, al repuesto si está libre (llevar_arma)
func soltar_arma(id: String, donde: Vector2, calidad := 0, quedan := -1) -> void:
	var cosa := BILLETE.new()
	cosa.johnny = johnny
	cosa.icono = Objetos.textura(Objetos.icono(id))
	cosa.tamano = 1.0 if Objetos.de_tienda(cosa.icono) else 1.4   # el dibujo de la tienda (de 48) a × 1 (el icono viejo, de 32, iba a × 1,4)
	cosa.tirado = true
	cosa.position = donde
	if calidad > 0:
		var brillo := PointLight2D.new()
		brillo.texture = load("res://escenas/luces/luz_suave.tres")
		brillo.texture_scale = 0.25
		brillo.color = Armas.color(calidad)
		brillo.range_item_cull_mask = Luz.TODAS   # (si no, en un apartamento, con una capa de luz por habitación, no alumbra el suelo)
		brillo.position = Vector2(0, -10)
		cosa.add_child(brillo)
	cosa.cogido.connect(func():
		llevar_arma(id, calidad, false, true, quedan)   # (con las partidas que le quedaban: Armas.nuevas)
		Sonido.tocar("compra")
		numero(cosa.position, Armas.nombre(id, calidad), Armas.color(calidad) if calidad > 0 else Tema.TINTA))
	mapa.cosas.add_child.call_deferred(cosa)


# Johnny lleva como mucho dos armas de cada tipo (cuerpo a cuerpo y a distancia): la de la mano y la de repuesto
# (armas_guardadas), y una de cada arma, cada una con su calidad (johnny.calidades). Al llevarse otra (comprarla,
# sacarla del baúl o de la vitrina de la joyería), va a la mano y la que llevaba pasa al repuesto; si ya tenía una de
# repuesto, la de la mano se queda en el suelo, a sus pies (hasta el 15 nov, lo comprado iba a la mano y la tienda
# mandaba antes la de repuesto al baúl, M26; ahora lo comprado va al baúl). Si ya llevaba esa misma arma, se cambian: la nueva ocupa
# su sitio (llena) y la vieja se queda en el suelo. La que coge del suelo ("a_la_mano" falso) va al repuesto si está
# libre, para no cambiarle el arma en plena pelea. Con "al_suelo" falso (al sacarla del baúl), la que sobra no se deja
# en el suelo: solo se devuelve, para guardarla en su lugar. Devuelve la que sobra ({"id", "calidad"}; vacío si ninguna)
func llevar_arma(id: String, calidad := 0, a_la_mano := true, al_suelo := true, quedan := -1) -> Dictionary:
	var tipo: String = Armas.datos(id).tipo
	var fuera := {}
	if id == johnny.huecos[tipo] or id in armas_guardadas:
		fuera = {"id": id, "calidad": johnny.calidad(id), "quedan": johnny.quedan_de(id)}
		johnny.calidades[id] = calidad
		poner_quedan(id, quedan)
		johnny.cargadores.erase(id)   # (la nueva viene llena)
		if id == johnny.huecos[tipo]:
			johnny.coger(id)
			var w: Dictionary = johnny.base(id)
			if tipo == "fuego":
				johnny.balas = w.cargador
				johnny.deposito = w.get("deposito", 0.0)
	elif not a_la_mano and repuesto(tipo) == "":
		armas_guardadas.append(id)
		johnny.calidades[id] = calidad
		poner_quedan(id, quedan)
	else:
		var vieja: String = johnny.huecos[tipo]
		if vieja == "":   # (sin arma a distancia: la nueva ocupa el hueco vacío y no hay nada que mandar al repuesto)
			pass
		elif repuesto(tipo) == "":
			armas_guardadas.append(vieja)
		else:
			fuera = {"id": vieja, "calidad": johnny.calidad(vieja), "quedan": johnny.quedan_de(vieja)}
		if not fuera.is_empty():
			johnny.calidades.erase(vieja)
			johnny.quedan.erase(vieja)
		johnny.calidades[id] = calidad
		poner_quedan(id, quedan)
		johnny.coger(id)
	if not fuera.is_empty() and al_suelo:
		soltar_arma(fuera.id, johnny.position + Vector2(0, 34), fuera.calidad, fuera.quedan)
	return fuera


# Al empezar: la fregona mejorada, si hay una apartada (Objetos.apartar_fregona), a la mano en lugar de la Normal. Gasta
# una partida, como al sacarla del baúl (Armas.estrenar, que la marca "usada": en una partida a medias que se continúa
# no gasta otra). Si es la última, lo dice
func dar_fregona() -> void:
	var f: Dictionary = Guardado.cargar().fregona
	if f.is_empty() or johnny.huecos.cuerpo != Armas.SIEMPRE.cuerpo:
		return
	var partidas := Armas.estrenar(f)
	Guardado.cambiar(func(g): g.fregona = f)
	johnny.calidades[f.id] = int(f.calidad)
	poner_quedan(f.id, partidas)
	if partidas == 0:
		decir.call_deferred(Idioma.t("%s: es su última partida; al acabarla, se destruye.") % Armas.nombre(f.id, int(f.calidad)), 4.0)


# Las partidas que le quedan a un arma que se lleva (la durabilidad: Armas.nuevas); -1, las de una nueva de su calidad
func poner_quedan(id: String, quedan: int) -> void:
	if quedan < 0:
		johnny.quedan.erase(id)
	else:
		johnny.quedan[id] = quedan


# La secretaria se une al equipo (supervivientes.mirar_durabilidad): lo que ha salido del baúl en esta partida recupera la partida que
# había gastado (Armas.gastadas), lo lleve Johnny o lo haya vuelto a guardar
func devolver_partidas() -> void:
	if Armas.gastadas.is_empty():
		return
	var lleva: Array = johnny.huecos.values() + armas_guardadas
	var pendientes := []   # lo que no lleva encima (o de lo que quede algo en el baúl)
	for g in Armas.gastadas:
		if g.n:
			var k := Lanzables.clave(g.id, g.calidad)
			if lanzables.total_clave(k) > 0:
				lanzables.quedan[k] = lanzables.quedan_de(k) + 1
			pendientes.append(g)
		elif g.id in lleva and johnny.calidad(g.id) >= g.calidad:   # (o la ha mejorado en el banco)
			lleva.erase(g.id)
			poner_quedan(g.id, johnny.quedan_de(g.id) + 1)
			if g.id == Armas.SIEMPRE.cuerpo:
				pendientes.append(g)   # (y la fregona apartada, por si se la deja en el suelo)
		else:
			pendientes.append(g)
	Guardado.cambiar(func(s):
		var hechas := []
		for g in pendientes:
			if g.id == Armas.SIEMPRE.cuerpo and s.fregona.get("usada", false):
				s.fregona.quedan = Armas.quedan_de(s.fregona) + 1
				continue
			for i in s.baul_equipo.size():
				var e: Dictionary = s.baul_equipo[i]
				if not i in hechas and e.id == g.id and int(e.get("calidad", 0)) >= g.calidad and e.has("n") == g.n and e.get("usada", false):
					e.quedan = Armas.quedan_de(e) + 1
					hechas.append(i)
					break)
	Armas.gastadas = []


# Lo que lleva encima que vuelve al baúl al acabar la partida (Armas.al_baul), como en el guardado ("baul_equipo"): sus
# armas y todos sus montones de arrojables, cada uno con las partidas que le quedan ("quedan": la durabilidad,
# Armas.nuevas; los que no tienen ninguna se destruyen: Objetos.cerrar_baul) y los arrojables, con cuántos hay en "n"
# (en el baúl se juntan los del mismo tipo, calidad y partidas: Objetos.arrojables_al_baul)
func equipo_encima() -> Array:
	var lista := []
	for id in johnny.huecos.values() + armas_guardadas:
		if Armas.al_baul(id, johnny.calidad(id)):
			lista.append({"id": id, "calidad": johnny.calidad(id), "quedan": johnny.quedan_de(id)})
	for m in lanzables.montones():
		if m[1] > 0:
			lista.append({"id": Lanzables.tipo_de(m[0]), "calidad": Lanzables.calidad_de(m[0]), "n": m[1],
				"quedan": lanzables.quedan_de(m[0])})
	return lista


# El arma de repuesto de ese tipo ("cuerpo" o "fuego"), o "" si no lleva
func repuesto(tipo: String) -> String:
	for id in armas_guardadas:
		if Armas.datos(id).tipo == tipo:
			return id
	return ""


# Delante del armarito de un baño: se abre y suelta lo suyo al suelo (un botiquín o unas vendas, planta.gd armaritos),
# hacia Johnny, que lo coge pasando por encima (si no le cabe, se queda allí). Se usa luego con su tecla o desde el inventario
func abrir_armarito(armarito: Node2D) -> void:
	armarito.vaciar()
	Sonido.tocar("puerta")
	tutorial("curas")   # (la primera vez que se abre uno: cómo se usan las vendas y los botiquines, M110)
	var dentro: String = armarito.datos.get("dentro", "botiquin")
	gran_aviso(Objetos.nombre(dentro).to_upper())   # (lo que da, encima de Johnny)
	soltar_objeto(dentro, armarito.position + Vector2(0, 8), false, Vector2(randf_range(-40.0, 40.0), randf_range(110.0, 160.0)), true)


# Delante de un mueble que se abre (el armario, la mesilla, el escritorio o la librería; Fase 4): se abre una vez y, a
# veces, suelta un material (Objetos.pieza_de_mueble) hacia Johnny, que lo coge pasando por encima; si no, «Vacío».
# Solo de las familias de las armas que lleva (familias_que_lleva)
func abrir_mueble(mueble: Node2D) -> void:
	if mueble.datos.get("abierto", false):
		return
	mueble.abrir()
	Sonido.tocar("puerta")
	var medio: Vector2 = mueble.position + Vector2(0, -mueble.datos.h / 2.0)
	# (la nevera y la encimera, la comida favorita de un superviviente de los trasteros: M124)
	var comida: bool = mueble.datos.tipo in Objetos.MUEBLES_CON_COMIDA
	var pieza := Objetos.comida_de_mueble() if comida else Objetos.pieza_de_mueble(familias_que_lleva())
	if pieza == "":
		gran_aviso(Idioma.t("Vacío").to_upper())
		return
	gran_aviso(Objetos.nombre(pieza).to_upper())   # (lo que da, encima de Johnny)
	# sale del borde del mueble que mira a Johnny, despedido hacia él
	var hacia: Vector2 = (johnny.position - medio).normalized()
	var borde := Vector2(mueble.datos.w, mueble.datos.h) / 2.0 + Vector2(10, 10)
	var donde := medio + hacia * minf(borde.x / maxf(absf(hacia.x), 0.01), borde.y / maxf(absf(hacia.y), 0.01))
	soltar_objeto(pieza, donde, false, hacia * randf_range(110.0, 160.0), true)
	if comida:
		tutorial("comida")   # (para qué sirve: dársela en los trasteros)


# Los muebles que dan siempre lo mismo (Objetos.MUEBLES_CON_PREMIO; 1 ene 2027, el dueño). El armero del cazador: la escopeta, a la mano
# como la de la vitrina de la joyería (llevar_arma). Si Johnny ya lleva una, o ya lleva dos armas a distancia (antes tiene que soltar
# una), lo dice y el armero se queda cerrado, por si luego la quiere. Su baúl: los montones de cartuchos, al suelo, hacia él (lo que no le quepa, allí se queda)
func abrir_premio(mueble: Node2D) -> void:
	if mueble.datos.get("abierto", false):
		return
	# (1 ene 2027, el dueño) los del cazador, con la llave que suelta él al caer
	if not mapa.sitio.get("llave_cazador", false):
		Sonido.tocar("no")
		gran_aviso(Idioma.t("¡¡¡NECESITO UNA LLAVE!!!"))
		return
	var premio: Dictionary = Objetos.MUEBLES_CON_PREMIO[mueble.datos.tipo]
	if premio.has("arma"):
		if premio.arma == johnny.huecos.fuego or premio.arma in armas_guardadas:
			Sonido.tocar("no")
			gran_aviso(Idioma.t("¡¡¡YA LLEVO UNA!!!"))
			return
		var tipo: String = Armas.datos(premio.arma).tipo
		if johnny.huecos[tipo] != "" and repuesto(tipo) != "":
			Sonido.tocar("no")
			gran_aviso(Idioma.t("¡¡¡TENGO QUE SOLTAR UN ARMA!!!"))
			return
		mueble.abrir()
		Sonido.tocar("compra")
		gran_aviso(Armas.nombre(premio.arma, premio.calidad).to_upper())
		llevar_arma(premio.arma, premio.calidad)
		return
	mueble.abrir()
	Sonido.tocar("puerta")
	gran_aviso(Objetos.nombre(premio.municion).to_upper())
	var medio: Vector2 = mueble.position + Vector2(0, -mueble.datos.h / 2.0)
	var hacia: Vector2 = (johnny.position - medio).normalized()
	var borde := Vector2(mueble.datos.w, mueble.datos.h) / 2.0 + Vector2(10, 10)
	var donde := medio + hacia * minf(borde.x / maxf(absf(hacia.x), 0.01), borde.y / maxf(absf(hacia.y), 0.01))
	for i in premio.montones:
		var giro: float = (i - (premio.montones - 1) / 2.0) * 0.9   # (abiertos en abanico, que se vean los dos)
		soltar_municion(donde, premio.municion, Objetos.monton(premio.municion), hacia.rotated(giro) * 150.0)


# La llave del armero y del baúl del cazador, en el suelo donde cae él (M126): se queda apuntada en su piso
func soltar_llave_cazador(donde: Vector2) -> void:
	var sitio: Dictionary = mapa.sitio
	var cosa := BILLETE.new()
	cosa.name = "LlaveCazador"   # no-tr (nombre de nodo)
	cosa.johnny = johnny
	cosa.icono = preload("res://assets/sprites/objeto-llave-cazador.png")
	cosa.tamano = 1.0
	cosa.a_oscuras = true
	cosa.position = donde
	cosa.cogido.connect(func():
		sitio.llave_cazador = true
		Sonido.tocar("compra")
		gran_aviso(Idioma.t("¡¡¡LA LLAVE!!!")))
	mapa.cosas.add_child.call_deferred(cosa)


# Cura "cura" de vida, con el número verde y las chispas encima de "sobre" (el armarito o Johnny)
func curar_con(cura: int, sobre: Node2D) -> void:
	johnny.curar(cura)
	Sonido.tocar("gema")
	numero(sobre.position + Vector2(0, -40), "+%d" % cura, Tema.VERDE)
	for i in 12:
		Particulas.soltar(sobre, sobre.global_position + Vector2(0, -50),
			Vector2.from_angle(randf() * TAU) * randf_range(40.0, 120.0), Tema.VERDE, 4.0, 0.6)


# Usar un objeto de curar de la mochila (Objetos.USABLES: las vendas y el botiquín) desde el inventario o desde su tecla
# (1 y 2; casillas junto a la barra de vida, ui/hud.gd): se gasta y cura lo suyo (el botiquín, antes, devuelve un tercio
# perdido). Si no se puede (con la vida llena), no se gasta y devuelve por qué
func usar_objeto(id: String) -> String:
	if not id in mochila or not id in Objetos.USABLES:
		return Idioma.t("No se puede usar")
	if Garaje.prohibido(id):   # (el garaje del reto del día, «Sin curas»: garaje.gd)
		return Garaje.no_vale()
	if not puede_curar(id):
		if johnny.tercios_vivos() < 3:   # (las vendas no devuelven el tercio perdido: lo dice, que si no parece un fallo)
			return Idioma.t("Las vendas no curan un tercio perdido: para eso, el botiquín")
		return Idioma.t("Tienes la vida al máximo: guárdalo para luego")
	mochila.remove_at(mochila.rfind(id))
	if Objetos.USABLES[id].get("tercio", false):
		johnny.devolver_tercio()
	curar_con(cura_de(id), johnny)
	logros.curado = true   # (ya no vale para Sin tiritas)
	return ""


# ¿Le sirve ahora a Johnny? Las vendas, si le falta vida en su tercio; el botiquín, también si ha perdido un tercio
func puede_curar(id: String) -> bool:
	var tercio: bool = Objetos.USABLES[id].get("tercio", false) and johnny.tercios_vivos() < 3
	return johnny.vida < johnny.vida_tope() or tercio


# La tecla de un objeto de curar (1 las vendas, 2 el botiquín): lo usa sin abrir el inventario. Con la vida llena avisa
# y no lo gasta (en la sala de pruebas no vale: allí el 1 y el 2 sacan zombis, ui/panel_pruebas.gd; _unhandled_input)
func usar_cura(id: String) -> void:
	if terminada or cambiando or not johnny.vivo or get_tree().paused or presentacion.activa or not id in mochila:
		return
	var no := usar_objeto(id)
	if no != "":
		Sonido.tocar("no")
		numero(johnny.position + Vector2(0, -50), Idioma.t("¡Hoy no vale!") if Garaje.prohibido(id)
			else Idioma.t("Tercio perdido: usa un botiquín") if johnny.tercios_vivos() < 3
			else Idioma.t("Tienes la vida al máximo"), Tema.TINTA)


# Lo que cura un objeto de curar: lo suyo (Objetos.USABLES: vendas 25, botiquín 40), más el talento Sanitario
func cura_de(id: String) -> int:
	# (con la skin del cocinero, un 50 % más: Skins.cura)
	return roundi((Objetos.USABLES[id].cura + johnny.stats.botiquin_extra) * Skins.cura(johnny.skin))


# El inventario (Tab, I o Select), el baúl o el banco de trabajo: se para el juego y sale su pantalla
func abrir_cosas(que: String) -> void:
	if terminada or cambiando or not johnny.vivo or get_tree().paused or presentacion.activa:
		return
	get_tree().paused = true
	if que in ["banco", "baul"] and puede_tutorial(que):
		await ver_tutorial(que)
	inventario.abrir(que, self)


# La taquilla de las skins de Johnny (ui/taquilla.gd): se para el juego y sale su ventanita
func abrir_taquilla() -> void:
	if terminada or cambiando or not johnny.vivo or get_tree().paused or presentacion.activa:
		return
	get_tree().paused = true
	if puede_tutorial("taquilla"):
		await ver_tutorial("taquilla")
	taquilla.abrir(self)


# La ventana del tutorial de algo nuevo (tutoriales.gd), si aún no se ha visto: en cuanto no haya otra pantalla abierta,
# ni la presentación de un jefe, ni se esté cambiando de sitio. Si llegan varios, salen uno detrás de otro
func tutorial(id: String) -> void:
	if not puede_tutorial(id) or id in cola_tutoriales:
		return
	cola_tutoriales.append(id)
	if cola_tutoriales.size() > 1:
		return   # (ya hay otro esperando o abierto: este sale después)
	while not cola_tutoriales.is_empty():
		while terminada or get_tree().paused or presentacion.activa or cambiando or not johnny.vivo:
			if terminada:
				cola_tutoriales.clear()
				return
			await get_tree().create_timer(0.3, false).timeout   # (con el juego parado no corre)
		if puede_tutorial(cola_tutoriales[0]):   # (por si se ha ido a la sala de pruebas mientras esperaba)
			await ver_tutorial(cola_tutoriales[0])
		cola_tutoriales.pop_front()


# Los tutoriales de lo que cambia en Johnny o en la mochila (los demás los pide quien toca, con tutorial())
func mirar_tutoriales() -> void:
	if johnny.recargando > 0.0:
		tutorial("municion")
	if johnny.tercios_vivos() < 3:
		tutorial("tercios")
	if dolares > 0:
		tutorial("dolares")
	if mutageno > 0:
		tutorial("mutageno")
	if johnny.huecos.cuerpo != "fregona" or johnny.huecos.fuego not in ["", "pistola"] or not armas_guardadas.is_empty():
		tutorial("armas")
	# con la primera arma a distancia en la mano, cómo se cambia de una a otra (M97; hasta el 15 nov, al coger la
	# pistola del regalo en la tienda, que ahora va al baúl)
	if johnny.huecos.fuego != "" and not guia.activa:   # (en la primera partida lo saca la guía, en la primera pelea)
		tutorial("cambiar_arma")
	# y con el primer lanzable encima, cómo se lanzan (15 nov; antes, en la primera pelea). Si se ha comprado antes, ya
	# salió en la tienda (ui/ordenador.gd, comprar_lanzable)
	if lanzables.montones().any(func(m): return m[1] > 0):
		tutorial("lanzables")
	# lo primero que entra en la mochila: su ventana (las curas, los materiales) y, detrás, la del inventario (16 nov:
	# antes solo con los demás objetos, y los durmientes ya no sueltan objetos)
	for id in mochila:
		if id in Objetos.USABLES:
			tutorial("curas")
		elif id in Objetos.PIEZAS:
			tutorial("piezas")
		tutorial("inventario")


# En la sala de pruebas no salen, ni en la partida de prueba (salvo en la suya, --tutorial)
func puede_tutorial(id: String) -> bool:
	return Tutoriales.toca(id) and not en_pruebas() and (not captura or tutoriales_prueba)


# La enseña ya y espera a que se cierre. El juego, parado mientras tanto; luego, como estaba (el ordenador, el baúl y la
# mutación la sacan con el juego ya parado, y se abren detrás)
func ver_tutorial(id: String) -> void:
	Tutoriales.apuntar(id)
	# «Cómo se juega» (17 nov, con «Moverse y esquivar» dentro): en la primera partida, la de la guía, sin la línea de
	# atacar, que la cuenta la ventana «Atacar» en la primera pelea; en las demás, entera, y «Atacar» ya no sale
	var sin_atacar := id == "jugar" and guia.activa
	if id == "jugar" and not guia.activa:
		Tutoriales.apuntar("atacar")
	var parado := get_tree().paused
	get_tree().paused = true
	await Tutorial.ventana(self, id, sin_atacar).cerrado
	get_tree().paused = parado


# Un texto de la historia (historia.gd, RELATOS), una sola vez: no sale en el garaje del reto del día, ni en la sala de pruebas, ni
# en la partida de prueba (salvo en la suya, --relato). Una partida continuada no pasa por la introducción, pero el final
# del edificio sí le sale
func puede_relato(id: String) -> bool:
	return not id in Guardado.cargar().relatos and not Garaje.activo and not en_pruebas() and (not captura or relatos_prueba)


# Lo enseña, si toca, con el juego parado, y espera a que se cierre. Se apunta al cerrarlo: si se cierra el juego a
# medias, sale otra vez
func ver_relato(id: String) -> void:
	if not puede_relato(id):
		return
	get_tree().paused = true
	await Relato.abrir(self, id).cerrado
	Historia.apuntar_relato(id)
	get_tree().paused = false
	# Johnny no hace caso a los mandos mientras se va el negro y medio segundo más: la pulsación que ha cerrado el
	# texto no le hace atacar
	johnny.sin_mandos = Relato.FUNDIDO + 0.5


# Un texto que sube y se desvanece (al coger un billete)
func numero(donde: Vector2, texto: String, color: Color) -> void:
	var etiqueta := Label.new()
	etiqueta.text = texto
	etiqueta.theme = Tema.crear()
	etiqueta.add_theme_color_override("font_color", color)
	etiqueta.position = donde + Vector2(-14, -50)
	etiqueta.z_index = 50
	mapa.cosas.add_child(etiqueta)
	var tween := etiqueta.create_tween().set_parallel()
	tween.tween_property(etiqueta, "position:y", etiqueta.position.y - 30, 0.7)
	tween.tween_property(etiqueta, "modulate:a", 0.0, 0.7).set_delay(0.3)
	tween.chain().tween_callback(etiqueta.queue_free)


var al_ocultar: JavaScriptObject   # (web) el aviso del navegador cuando la página se oculta o pierde el foco


# Fuera del navegador: al cambiar de ventana o minimizar, se pausa (nunca en las pruebas)
func _notification(que: int) -> void:
	if que == NOTIFICATION_APPLICATION_FOCUS_OUT and not OS.has_feature("web"):
		pausar_por_foco()


func _pestana_oculta(_args: Array) -> void:
	if bool(JavaScriptBridge.eval("document.hidden || !document.hasFocus()", true)):   # no-tr
		pausar_por_foco()


# Pausa solo si se está jugando y no hay otra pantalla abierta
func pausar_por_foco() -> void:
	if captura or not is_inside_tree() or johnny == null or get_tree().paused or cambiando:
		return
	pausar()


# Esc o Start: el juego se para y sale el menú de pausa
func pausar() -> void:
	if terminada or not johnny.vivo or menus.abierto != "" or presentacion.activa:
		return
	get_tree().paused = true
	menus.pausa(self)


func seguir() -> void:
	menus.cerrar()
	get_tree().paused = false


# Se acabó la partida (endRun en game.js): se guardan los récords y los dólares (si no ganas, la mitad). Si se
# abandona desde la pausa, no hay cartel: directo al menú principal
func terminar(gano: bool, abandona := false) -> void:
	if terminada:
		return
	terminada = true
	if Garaje.activo:   # el garaje del reto del día lleva su final (garaje.gd)
		garaje.terminar(gano, abandona)
		return
	if guarda_partida:
		PartidaGuardada.borrar()
	if gano:
		logros.partida_ganada()
	if abandona:
		Sonido.musica("")
	else:
		Sonido.jingle(gano)
	var record := [false]   # en una lista, para que la función de dentro pueda cambiarlo
	var abierta := [0]      # la mejora del VD-7 que se abre al ganar (alerta.gd; 0: ninguna)
	var rotas := []         # las armas y los arrojables que se han quedado sin partidas (Objetos.cerrar_baul), para el cartel
	var salvados := dolares if gano else 0   # los que pasan a la cartera (si caes o abandonas, ninguno: M116)
	var nuevo := supervivientes.rescatado_nuevo() if gano else {}
	logros.guardar_armas()   # (los durmientes de cada arma de esta partida, para sus logros: M122)
	var equipo := equipo_encima()   # (vuelve al baúl ganes o no, si le quedan partidas: Objetos.cerrar_baul)
	var s := Guardado.cambiar(func(g):
		# el superviviente rescatado en esta partida se viene a vivir a las viviendas (su puerta ya estará abierta)
		if not nuevo.is_empty() and not nuevo.id in g.rescatados:
			g.rescatados.append(nuevo.id)
		# el que te acompañaba desde los trasteros vuelve al suyo, ganes, caigas o abandones: para que vuelva a venir,
		# otra vez su comida favorita (M124, supervivientes.gd: pedir_vecino)
		g.acompanante = ""
		g.muertos += muertos
		for id in matados:   # los de cada tipo, para las fichas de Colecciones
			g.matados[id] = int(g.matados.get(id, 0)) + matados[id]
		if logros.sin_logros():
			g.muertos_con_ayudas += muertos   # con ayudas no suman para el logro Exterminador
		var e := Guardado.edificio(g, edificio)
		g.mejor_planta = maxi(g.mejor_planta, planta.num)
		e.mejor_planta = maxi(e.mejor_planta, planta.num)
		# las armas y los arrojables que lleva vuelven al baúl (equipo_encima) ganes, caigas o abandones, aunque no quepan,
		# si les quedan partidas; los que no, se destruyen, también los del baúl que han salido en esta (la durabilidad)
		rotas.append_array(Objetos.cerrar_baul(g, equipo))
		if gano:
			# los objetos de la mochila pasan al baúl (si caes, se pierden), también las vendas y el botiquín; la munición
			# (la gasolina, el bidón de ácido...), no: se pierde siempre al acabar (Objetos.cerrar_baul, 16 nov)
			for id in mochila:
				if not id in Armas.MUNICION:
					g.baul[id] = g.baul.get(id, 0) + 1
			g.victorias += 1
		g.dolares = mini(g.dolares + salvados, TOPE)
		g.dolares_total += salvados
		if gano:   # el mutágeno de esta partida se guarda solo si completas el edificio (si caes o abandonas, se pierde)
			g.mutageno = mini(g.mutageno + mutageno, TOPE)
		if not gano and not abandona:
			g.pesadilla = true   # la próxima partida empieza con Johnny despertándose (despertar)
		if gano:
			e.victorias += 1
			e.completado = true
			# completarlo con una alerta abre la siguiente (alerta.gd)
			if Alerta.nivel >= e.alerta_max and Alerta.nivel < Alerta.MAX:
				e.alerta_max = Alerta.nivel + 1
				abierta[0] = e.alerta_max
			if e.mejor_tiempo == 0.0 or duracion < e.mejor_tiempo:
				# (la primera vez no es «nueva mejor marca»: no había otra que mejorar; L45, 16 nov)
				record[0] = e.mejor_tiempo > 0.0
				e.mejor_tiempo = duracion)
	logros.revisar()   # (lo que acaba de guardarse: el superviviente rescatado, el edificio completado...)
	if abandona:
		ir_al_menu()
		return
	get_tree().paused = true
	var apartamentos := 0
	var visitados := 0
	for sitio in planta.sitios:
		if sitio.has("apt") and sitio.tipo not in ["viviendas", "mantenimiento"]:
			apartamentos += 1
			if sitio.get("visitado", false):
				visitados += 1
	var tiempo := ""
	if gano:
		tiempo = "%d:%02d" % [int(duracion) / 60, int(duracion) % 60]   # no-tr
	menus.fin({
		"gano": gano,
		"titulo": Idioma.t("¡Edificio completado!") if gano else Idioma.t("¡Derrota!"),
		"sub": ((Idioma.t("Has limpiado %s de arriba abajo") % Idioma.t(ed.el_nombre)) if nuevo.is_empty()
			else (Idioma.t("Has limpiado %s de arriba abajo. %s se viene a vivir a su habitación, junto a la sala de mantenimiento")
				% [Idioma.t(ed.el_nombre), Supervivientes.nombre_de(nuevo)])) if gano
			else (Idioma.t("Caíste en la %s de %s") % [Idioma.minusculas(Planta.nombre_de(planta)), Idioma.t(ed.el_nombre)]),
		"plantas": "%d / %d" % [Planta.PLANTAS if gano else planta.num - 1, Planta.PLANTAS],
		"muertos": muertos,
		"visitados": "%d / %d" % [visitados, apartamentos],
		"tiempo": tiempo,
		"nueva_marca": gano and record[0],   # (el récord del edificio, si ya había uno: L45)
		"dolares": dolares,
		"salvados": salvados,
		"cartera": s.dolares,
		"alerta": Alerta.nivel,
		"abierta": abierta[0],
		"asesino": "" if gano else johnny.golpe_de,
		"conseguido": conseguido(Guardado.cargar()) + filas_rotas(rotas),   # (con los logros que acaba de dar el repaso)
	})


# Las armas y los arrojables que se han quedado sin partidas al acabar esta (la durabilidad: Objetos.cerrar_baul), para
# el cartel del final: una fila [icono, nombre, valor], como las de conseguido; ninguna si no se ha roto nada
func filas_rotas(rotas: Array) -> Array:
	if rotas.is_empty():
		return []
	var nombres: Array = rotas.map(func(e): return Armas.nombre(e.id, int(e.calidad)))
	return [[Objetos.icono(rotas[0].id), Idioma.n("Sin partidas: se ha roto", "Sin partidas: se han roto", rotas.size()),
		", ".join(nombres) if rotas.size() <= 2 else "+%d" % rotas.size()]]


# Lo conseguido en esta partida, para el cartel del final: lo que hay en el guardado "s" y no había al empezar
# (al_empezar). Cada fila, [icono, nombre, valor], ya traducida; si no hay nada nuevo, ninguna
func conseguido(s: Dictionary) -> Array:
	var filas: Array = []
	if al_empezar.is_empty():
		return filas
	var nuevos := func(lista: Array, antes: Array) -> Array: return lista.filter(func(id): return not id in antes)
	# los logros (se cobran en el ordenador: si ya se han cobrado todos, no se dice)
	var logros_nuevos: Array = nuevos.call(s.logros.keys(), al_empezar.logros)
	var sin_cobrar := logros_nuevos.any(func(id): return s.logros[id] == "conseguido")
	if logros_nuevos.size() == 1:
		filas.append(["trofeo", Idioma.t("Logro: %s") % Logros.nombre_de(logros_nuevos[0]),
			Idioma.t("cóbralo en el ordenador") if sin_cobrar else ""])
	elif logros_nuevos.size() > 1:
		filas.append(["trofeo", Idioma.n("%d logro nuevo", "%d logros nuevos", logros_nuevos.size()) % logros_nuevos.size(),
			Idioma.t("cóbralos en el ordenador") if sin_cobrar else ""])
	# las skins (con la cara de la primera), las páginas del dosier y lo nuevo de Colecciones
	var skins: Array = nuevos.call(s.skins, al_empezar.skins)
	if not skins.is_empty():
		var cara := "res://assets/ui/iconos/skin-%s.png" % skins[0]
		filas.append(["skin-" + skins[0] if ResourceLoader.exists(cara) else "skin-conserje",
			Idioma.n("Skin nueva", "Skins nuevas", skins.size()), ", ".join(skins.map(func(id): return Skins.nombre(id)))])
	var paginas: Array = nuevos.call(s.paginas, al_empezar.paginas)
	if not paginas.is_empty():
		filas.append(["dosier", Idioma.t("Páginas del dosier"), "+%d" % paginas.size()])
	var vistos: Array = nuevos.call(s.bestiario, al_empezar.bestiario)
	if not vistos.is_empty():
		filas.append(["zombi", Idioma.n("Nuevo en el bestiario", "Nuevos en el bestiario", vistos.size()),
			", ".join(vistos.map(func(id): return Bestiario.nombre(id))) if vistos.size() <= 2 else "+%d" % vistos.size()])
	# la planta más alta a la que se ha llegado en este edificio
	if planta.num > maxi(al_empezar.mejor_planta, 1):
		filas.append(["escalera", Idioma.t("¡Nueva mejor marca!"), Planta.nombre_de(planta)])
	return filas


func ir_al_menu() -> void:
	var arbol := get_tree()
	arbol.paused = false
	# (16 dic, el dueño: al abandonar en la llegada a la torre, la pantalla se quedó en negro) change_scene_to_file saca la partida del
	# árbol en el acto, pero no la borra hasta el final del fotograma: lo que estaba esperando un fotograma (los «await
	# get_tree().process_frame» de llegada_torre.gd, las misiones, los jefes...) seguía en ese rato, ya fuera del árbol, y get_tree()
	# era null (el error paraba el juego). Ahora la partida se queda en el árbol, quieta, hasta borrarse, y el menú se pone al irse
	var vieja := arbol.current_scene
	if vieja == null:
		arbol.change_scene_to_file("res://escenas/menu_principal.tscn")
		return
	vieja.process_mode = Node.PROCESS_MODE_DISABLED
	vieja.tree_exited.connect(arbol.change_scene_to_file.bind("res://escenas/menu_principal.tscn"), CONNECT_DEFERRED | CONNECT_ONE_SHOT)
	vieja.queue_free()


# Al caer un zombi: deja su mancha en el suelo (addDecal del JS) y, si muere a golpes o a tiros (no quemado ni por los
# charcos), un charco que se va extendiendo. Los zombis que sangran ya no revientan en trozos de piel, gotas por todos
# lados y un anillo blanco (killEnemy del JS): el dueño lo veía irreal (8 nov). Les queda la sangre que salta del golpe
# que los mata, hacia donde va el golpe (zombi.gd: recibir_golpe). Siguen reventando el explosivo (su explosión: trozos
# del morado del mutágeno y sin anillo) y los jefes (los trozos de su color)
func sangre(tipo: String, zombi: Node2D) -> void:
	if zombi.get("en_anicos"):   # muerto congelado: ha reventado en hielo (zombi.reventar_hielo), sin sangre
		Temblor.temblar(3.0)
		return
	var color: Color = MANCHAS.get(tipo, SANGRE)
	var jefa := tipo in JEFES
	if jefa or tipo == "explosivo":
		var trozos: Color = Color("#a35cff") if tipo == "explosivo" else PIELES.get(tipo, PIELES.normal)
		Particulas.reventon(zombi, zombi.global_position, trozos, 12, zombi.radio, tipo != "explosivo", color, zombi.get_parent())
	# de un golpe fuerte (un crítico, una explosión...), además revienta en sangre (M49; efecto_suelo.gd)
	if zombi.get("muerte_fuerte") and not jefa and tipo != "explosivo":
		EfectoSuelo.soltar(zombi.get_parent(), EfectoSuelo.SANGRE.get(tipo, "sangre"), zombi.global_position + Vector2(0, 10))
	# el temblor al matar (y, a la portera, el golpe final: tiembla mucho y el juego se para un instante)
	if jefa:
		Temblor.temblar(20.0)
		Temblor.parar(0.35)
	else:
		Temblor.temblar(3.0)
	var donde := zombi.position + Vector2(0, 10)
	if tipo != "explosivo" and (jefa or zombi.get("a_golpes")):
		Mancha.charco(zombi.get_parent(), donde, randf_range(48.0, 58.0) * (1.5 if jefa else 1.0), color)
	else:
		Mancha.sangre(zombi.get_parent(), donde, randf_range(14.0, 20.0) * (1.8 if jefa else 1.0), color)


# Red de seguridad (10 nov): un zombi (o un jefe) con el centro dentro de un muro o fuera del mapa no se puede matar, y
# mientras quede uno la puerta no se abre y el combate no se termina. Si lleva ahí medio segundo seguido (lo normal es que
# no pase nunca: los empujones van con move_and_slide y paran en la pared), vuelve al suelo libre más cercano y, si no
# hay ninguno, se quita sin contarlo.
const ATASCADO := 0.5
func rescatar_atascados(delta: float) -> void:
	for z in get_tree().get_nodes_in_group("zombis"):
		if z.get("estado") == "muerto" or z.get("bajo_tierra"):   # (la rata topo pasa por debajo de los tabiques)
			continue
		if mapa.zona_en(z.position) >= 0:
			if z.has_meta("atascado"):
				z.remove_meta("atascado")
			continue
		var t: float = z.get_meta("atascado", 0.0) + delta
		z.set_meta("atascado", t)
		if t < ATASCADO:
			continue
		z.remove_meta("atascado")
		var suelo: Vector2 = mapa.suelo_cerca(z.position)
		print("Zombi atascado en ", z.position.round(), ": ", "al suelo en %s" % suelo.round() if suelo != Vector2.INF else "quitado")
		if suelo == Vector2.INF:
			z.remove_from_group("zombis")
			z.queue_free()
			continue
		z.position = suelo
		if "velocity" in z:
			z.velocity = Vector2.ZERO
		if "zona" in z:
			z.zona = mapa.zona_en(suelo)   # (la sala por la que se mueve)


# Saca un zombi del tipo que se pida (o la portera) en ese sitio del mapa. Durante la pelea del helipuerto, encima de
# él (los que llama el jefe, aunque los pida cerca del borde)
func meter_zombi(tipo: String, donde: Vector2) -> Node2D:
	if mapa.sitio.has("helipuerto") and jefa_salio and is_instance_valid(jefa) and jefa is Minijefe and not jefa.esperando:
		donde = mapa.a_la_plataforma(donde, 30.0)
	# nunca dentro de un muro ni fuera del mapa (los que llama un jefe, si los pide junto a la pared): al suelo más cercano.
	# Si no, se queda encerrado donde no se le puede matar y la puerta no se abre nunca (10 nov, la portera)
	if mapa.zona_en(donde) < 0:
		var suelo: Vector2 = mapa.suelo_cerca(donde)
		if suelo != Vector2.INF:
			donde = suelo
	var zombi: Node2D = ZOMBIS[tipo].instantiate()
	zombi.set_meta("tipo", tipo)   # quién es (Bestiario.de): el cartel de derrota dice quién te ha pillado
	var de_mentira := en_pruebas()   # en la sala de pruebas no cuentan: ni se apuntan, ni sueltan nada
	if not de_mentira:
		Bestiario.apuntar(tipo)   # visto: al bestiario de las Colecciones del ordenador
	zombi.position = donde
	if "color_sangre" in zombi:
		zombi.color_sangre = MANCHAS.get(tipo, SANGRE)
	if "talla_restos" in zombi:
		zombi.talla_restos = {"rata": "pequeno", "venenoso": "grande", "reina": "grande"}.get(tipo, "mediano")
	# Al caer: se cuenta, y a veces suelta un billete (la portera, varios)
	if zombi.has_signal("prendido") and not de_mentira:   # la portera no arde
		zombi.prendido.connect(logros.zombi_prendido)
	zombi.murio.connect(func():
		if de_mentira:
			sangre(tipo, zombi)
			return
		muertos += 1
		contar_matado(Bestiario.de(zombi))   # el de ahora: el gerente o el doctor, ya mutados, cuentan como lo que son
		var ardia: bool = zombi.get("arder_t") != null and zombi.arder_t > 0.0
		logros.zombi_muerto(johnny.huecos[johnny.mano], ardia)
		if Garaje.activo:   # en el garaje, solo su sangre y a veces munición (garaje.gd)
			garaje.al_caer(zombi, tipo)
			return
		if tipo in JEFES:
			logros.jefe_muerto(tipo, zombi)
		sangre(tipo, zombi)
		if tipo == "guardia":
			_al_caer_guardia(zombi)
		if tipo == "cazador":
			soltar_llave_cazador(zombi.position)
		# Lo que suelta (15 nov, lo pidió el dueño). Ya nadie suelta lanzables (antes, a veces un molotov o una granada:
		# se compran en la tienda). Cada durmiente llena la barra del mutágeno (llenar_mutageno, 19 nov) y suelta una
		# cosa más (soltar_premio_durmiente: un billete o munición), y con la skin del doctor Salas, la mitad de las
		# veces otra (Skins.doble); ya no sueltan objetos (las vendas, la gasolina, la batería, el bidón de ácido del
		# gordo: Objetos.que_suelta). El guardia, sus billetes, su mutágeno y a veces un objeto, como antes. Los jefes,
		# solo sus billetes (16 nov: ni munición, ni objetos, ni materiales; no llenan la barra: dan su mutación)
		var tienda: String = planta.sitios[aqui].get("tienda", "")
		# (la munición que sale, solo la de las armas que lleva Johnny: la de la mano y la de repuesto)
		var queda := municion_que_lleva()
		if zombi.has_meta("llamado"):
			pass   # los que llama un jefe no sueltan nada: ni billetes, ni mutágeno, ni munición (M119, 16 nov)
		elif tipo in JEFES:
			soltar_billetes(BILLETES_JEFA, zombi.position)
		elif tipo == "guardia":
			soltar_billetes(guardias_del_rugido() + 1, zombi.position)
			llenar_mutageno(mutageno_de(tipo))
		else:
			llenar_mutageno(mutageno_de(tipo))
			for i in (2 if randf() < Skins.doble(johnny.skin) else 1):
				if zombi.has_meta("sin_municion"):   # (la horda de la llegada a la torre: llegada_torre.gd)
					soltar_billetes(1, zombi.position)
				else:
					soltar_premio_durmiente(zombi.position)
		# Caníbal: cada zombi que matas te cura
		if johnny.stats.canibal > 0.0:
			johnny.curar(maxi(1, roundi(johnny.stats.canibal * johnny.stats.vida_max)))
		# algunos jefes, la primera vez, sueltan una skin (skins.gd: la portera, el portero; el Glotón, el glotón; el
		# Gymbro, el gymbro), para siempre (se pone en la taquilla)
		var skin := Skins.de_jefe(tipo)
		if skin != "" and Skins.desbloquear(skin):
			Sonido.tocar("compra")
			gran_aviso(Idioma.t("¡¡¡SKIN NUEVA!!!"))
			decir(Idioma.t("Skin nueva: %s. Póntela en la taquilla de la sala de mantenimiento") % Skins.nombre(skin), 4.0)
		# el jefe final (el gerente mutado): su página del dosier y el helicóptero de Velaria
		if tipo in JEFES and not final_de(tipo).is_empty():
			fin_del_edificio()
		# la portera: un poco después de caer su cuerpo, las mutaciones (el jefe final, no: se acaba el edificio)
		if tipo in JEFES and final_de(tipo).is_empty():
			await get_tree().create_timer(2.0, false).timeout
			abrir_mutacion())
	if tipo in JEFES:
		# Cada planta, un 35 % más dura (JEFE_POR_PLANTA)
		# El jefe final (el gerente), con su vida justa: ya está en la última planta
		var de_final := final_de(tipo)
		var por_planta := pow(JEFE_POR_PLANTA, planta.num - 1) if de_final.is_empty() else 1.0
		zombi.vida_max = int(zombi.vida_max * por_planta * (VIDA_EDIFICIO_JEFE.get(edificio, 1.0) if de_final.is_empty() else 1.0))
		# Su barra de vida grande, arriba (ui/barra_jefe.gd), y los vecinos que llama
		var barra_jefa: BarraJefe = $Pantalla/Jefa
		var el: String = Idioma.t(de_final.get("el_final", Edificios.MINIJEFES.get(tipo, {}).get("el", "la portera")))
		$Pantalla/Jefa/Nombre.text = el.left(1).to_upper() + el.substr(1)
		barra_jefa.jefe = zombi
		zombi.vida_cambiada.connect(func(vida, maxima):
			barra_jefa.max_value = maxima
			barra_jefa.value = vida
			barra_jefa.visible = vida > 0 and not presentacion.activa)   # (durante la presentación, oculta)
		# la armadura (los suplementos del Gymbro enfadado), en una barra fina debajo de la de vida
		var barra_armadura := armadura_jefe()
		barra_armadura.hide()
		if zombi.has_signal("armadura_cambiada"):
			zombi.armadura_cambiada.connect(func(armadura, maxima):
				barra_armadura.max_value = maxima
				barra_armadura.value = armadura
				barra_armadura.visible = armadura > 0)
		# los vecinos que llama: no sueltan nada al caer (M119; ver arriba, "llamado")
		zombi.pide_zombi.connect(func(t: String, donde_t: Vector2): meter_zombi(t, donde_t).set_meta("llamado", true))
	elif "velocidad" in zombi:
		# Cada planta, más duros: ZOMBI_POR_PLANTA más de vida y de zarpazo por planta (M72: antes, iguales en todas). El
		# guardia, solo el zarpazo: su vida ya sube en poner_guardia(). En la sala de pruebas, como en la planta baja
		var mas: float = 1.0 + ZOMBI_POR_PLANTA * (planta.num - 1) if not de_mentira else 1.0
		if tipo != "guardia":
			var del_edificio: float = VIDA_EDIFICIO.get(edificio, 1.0) if not de_mentira and zombi.vida_max > 5 else 1.0
			zombi.vida_max = roundi(zombi.vida_max * mas * del_edificio)
		if "dano" in zombi:
			zombi.dano = roundi(zombi.dano * mas)
	mejora_vd7(zombi)
	garaje.endurecer(zombi, tipo)   # (en el garaje, cada oleada más duros: garaje.gd)
	mapa.cosas.add_child(zombi)
	return zombi


# La mejora del compuesto VD-7 (alerta.gd, M121): cada enemigo que sale, jefes incluidos, con un 20 % más por nivel de
# vida, de velocidad al andar y de velocidad de ataque ("ritmo": zombi.gd, minijefe.gd y portera.gd; el daño que hacen,
# en johnny.recibir_dano). En la sala de pruebas, también (para probarlo). Sin mejora también pasa por aquí: la base
# (Alerta.BASE) los deja a todos un 20 % más flojos
func mejora_vd7(zombi: Node2D) -> void:
	zombi.vida_max = maxi(1, roundi(zombi.vida_max * Alerta.vida()))
	# (solo si es un número: el Sujeto 1 tiene una función velocidad(), y "in" también la encuentra; a él, como a los
	# demás minijefes, lo acelera "rapido")
	if "velocidad" in zombi and zombi.velocidad is float:
		zombi.velocidad *= Alerta.velocidad()
	if "rapido" in zombi:
		zombi.rapido = Alerta.velocidad()
	if "ritmo" in zombi:
		zombi.ritmo = Alerta.ataque()


# La barra de armadura de los jefes (la del Gymbro): se hace la primera vez que hace falta, pegada debajo de la
# barra de vida grande, del ancho de su hueco y más fina, de color acero (la pinta la barra del jefe, con el mismo
# estilo: ui/barra_jefe.gd, pintar_armadura)
func armadura_jefe() -> ProgressBar:
	var barra: ProgressBar = $Pantalla/Jefa.get_node_or_null("Armadura")   # no-tr (nombre de nodo)
	if barra:
		return barra
	barra = ProgressBar.new()
	barra.name = "Armadura"
	barra.show_percentage = false
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	barra.position = Vector2(BarraJefe.HUECO.position.x - 2, BarraJefe.ALTO)
	barra.size = Vector2(BarraJefe.HUECO.size.x + 4, 8)
	barra.add_theme_stylebox_override("background", StyleBoxEmpty.new())
	barra.add_theme_stylebox_override("fill", StyleBoxEmpty.new())
	barra.draw.connect(Callable($Pantalla/Jefa, "pintar_armadura").bind(barra))
	barra.visible = false
	$Pantalla/Jefa.add_child(barra)
	return barra


# El edificio del que "tipo" es el jefe final (el gerente, del centro comercial; edificios.gd, "final"), o {}
func final_de(tipo: String) -> Dictionary:
	for e in Edificios.LISTA.values():
		if e.get("final", "") == tipo:
			return e
	return {}


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("pausa") and not cambiando:
		get_viewport().set_input_as_handled()
		pausar()
		return
	if evento.is_action_pressed("inventario") and not cambiando:
		get_viewport().set_input_as_handled()
		abrir_cosas("inventario")
		return
	for id in Objetos.USABLES:
		if evento.is_action_pressed(Objetos.USABLES[id].accion, false, true) and not cambiando and aqui != planta.armas:
			get_viewport().set_input_as_handled()
			usar_cura(id)
			return
	if ModoDev.lo_pide(evento) and (OS.is_debug_build() or captura) and not cambiando and not presentacion.activa:   # (el modo dev: donde F9)
		get_viewport().set_input_as_handled()
		dev.abrir_panel()
		return
	if not (evento is InputEventKey and evento.pressed and not evento.echo) or cambiando or presentacion.activa:
		return
	if evento.keycode == KEY_F9 and (OS.is_debug_build() or captura):   # (la sala de pruebas: en el editor y en las versiones de prueba de la web, no en el juego terminado)
		pruebas()
	elif evento.keycode == KEY_P and aqui == planta.armas:
		abrir_panel_pruebas()
	elif aqui == planta.armas and panel_pruebas.atajo(evento):
		pass   # (1 a 8, un zombi; Mayús + 1 a 0, un jefe: ui/panel_pruebas.gd)


# ═════════════ La sala de pruebas ═════════════

# F9: a la sala de pruebas (sala_armas.gd) desde donde se esté y, desde ella (o desde la exposición, a la que se va
# con su panel), de vuelta al mismo sitio y al mismo punto. Con la puerta del apartamento cerrada, no se puede
func pruebas() -> void:
	if cambiando or terminada or not johnny.vivo:
		return
	if en_pruebas():
		var volver := de_pruebas
		de_pruebas = {}
		if volver.is_empty() or not is_same(volver.planta, planta):
			# (se ha cambiado de planta desde el panel: a la sala de mantenimiento o, si no la hay, al pasillo)
			await montar(maxi(planta.mantenimiento, 0), 0)
			return
		await montar(volver.sitio, 0)
		johnny.position = volver.pos
		johnny.get_node("Camara").reset_smoothing()
		return
	if cerrada:
		decir("Con la puerta cerrada no se puede ir a la sala de pruebas")   # no-tr (herramienta interna: F9)
		Sonido.tocar("no")
		return
	sitio_pruebas()
	de_pruebas = {"planta": planta, "sitio": aqui, "pos": johnny.position}
	await montar(planta.armas, 0)
	decir("Sala de pruebas · P: panel de pruebas · guion: líneas y daño · F9: volver", 3.5)   # no-tr


# La sala de pruebas y la exposición, como dos sitios más de la planta (la planta baja ya las trae: planta.gd)
func sitio_pruebas() -> void:
	if planta.armas >= 0:
		return
	planta.armas = planta.sitios.size()
	planta.sitios.append(Planta.sala_armas(-1))
	planta.expo = planta.sitios.size()
	planta.sitios.append(Planta.exposicion(planta.armas))


# Uno más de este tipo matado en esta partida (al acabar pasa al guardado, "matados": las fichas de Colecciones)
func contar_matado(id: String) -> void:
	if id in Bestiario.LISTA:
		matados[id] = matados.get(id, 0) + 1


# Si Johnny está en la sala de pruebas o en la exposición: lo que pasa ahí no cuenta
func en_pruebas() -> bool:
	return aqui == planta.armas or aqui == planta.expo


# La P en la sala de pruebas: se para el juego y sale el panel de pruebas (ui/panel_pruebas.gd)
func abrir_panel_pruebas() -> void:
	if terminada or cambiando or not johnny.vivo or get_tree().paused or presentacion.activa:
		return
	get_tree().paused = true
	panel_pruebas.abrir(self)


# El panel de pruebas: un científico muerto a los pies de Johnny, cada vez con la siguiente página de todos los edificios (su
# piel y su pelo, o su ropa). Solo para verlo: su página se coge, pero no se lee ni se guarda
func probar_cientifico() -> void:
	var paginas := []
	for d in Historia.DOSIERES.values():
		paginas.append_array(d.paginas)
	var p: Dictionary = paginas[de_prueba % paginas.size()]
	de_prueba += 1
	var cuerpo := CIENTIFICO.new()
	cuerpo.montar(p, johnny.position + Vector2(0, 70))
	cuerpo.johnny = johnny
	mapa.cosas.add_child(cuerpo)
	decir("Científico de prueba: " + p.cuerpo)   # no-tr


# El panel de pruebas: derecho a la azotea, sin subir planta a planta
func ir_a_azotea() -> void:
	nueva_planta(Planta.PLANTAS)
	await montar(0, puerta_de_llegada())
	decir("Azotea · ¡El último combate del edificio!", 2.5)   # no-tr (panel de pruebas)


# El panel de pruebas (los de los Apartamentos: el Glotón, el Gymbro, el jefe de bomberos y la portera): derecho a su
# habitación, sin jugar hasta ella. Rehace la planta que le tocó en el sorteo de esta partida (como recién llegado) y
# Johnny entra por la puerta: el jefe sale como siempre, con su presentación (acaba cuando ya ha salido)
func ir_al_jefe(tipo: String) -> void:
	# desde la sala de pruebas (su panel): con las armas que lleve ahora, no con las de antes de entrar; como son de
	# prueba, esta partida deja de guardarse
	if en_pruebas():
		for sala in get_tree().get_nodes_in_group("sala_pruebas"):
			sala.quedarse_con_lo_de_aqui()
		guarda_partida = false
	# (el panel de pruebas: un minijefe de otro edificio) la partida se cambia a ese edificio y deja de guardarse,
	# para no pisar la guardada de verdad con una de prueba
	if not orden_jefes.has(tipo):
		for otro in Edificios.LISTA:
			if Edificios.LISTA[otro].get("minijefes", []).has(tipo):
				edificio = otro
				ed = Edificios.datos(edificio)
				Sonido.edificio = edificio
				orden_jefes = ed.get("minijefes", []).duplicate()
				guarda_partida = false
				decir("Ahora en %s (de prueba: esta partida ya no se guarda)" % ed.nombre)   # no-tr
				break
	var num := orden_jefes.find(tipo) + 1
	if num <= 0 or jefe_de(num) != tipo:
		decir("Ese jefe no está en este edificio")   # no-tr
		return
	nueva_planta(num)
	for i in planta.sitios.size():
		if planta.sitios[i].tipo == "jefe":
			await montar(i, 0)
			return


# El panel de pruebas (F9, «Ir a»): el animalario de la torre, con sus ratas topo y su reina, sin buscarlo por las plantas. La escena
# del terrario sale siempre y no se apunta como vista (con "de_prueba" a false, como en la partida)
func ir_al_animalario(de_prueba := true) -> void:
	await ir_a_sala_de_torre("animalario", de_prueba)


# Y al piso del cazador de los Apartamentos (Apartamento.PLANO_CAZADOR), sin esperar a que toque (Planta.sortear_cazador)
func ir_al_cazador() -> void:
	if en_pruebas():
		for sala in get_tree().get_nodes_in_group("sala_pruebas"):
			sala.quedarse_con_lo_de_aqui()
	guarda_partida = false
	if edificio != "apartamentos":
		edificio = "apartamentos"
		ed = Edificios.datos(edificio)
		Sonido.edificio = edificio
		orden_jefes = ed.get("minijefes", []).duplicate()
	var el_suyo := Planta.piso_cazador
	Planta.piso_cazador = 2
	nueva_planta(2)
	Planta.piso_cazador = el_suyo
	for i in planta.sitios.size():
		if planta.sitios[i].get("apt", {}).get("especial", "") == "cazador":
			await montar(i, 0)
			return


# Y a cualquier sala de Torre Velaria (Tienda.TIPOS), aunque aún no salga en la partida: el invernadero
func ir_a_sala_de_torre(tipo: String, de_prueba := true) -> void:
	if en_pruebas():
		for sala in get_tree().get_nodes_in_group("sala_pruebas"):
			sala.quedarse_con_lo_de_aqui()
	guarda_partida = false
	if edificio != "torre":
		edificio = "torre"
		ed = Edificios.datos(edificio)
		Sonido.edificio = edificio
		orden_jefes = ed.get("minijefes", []).duplicate()
	Planta.departamento_forzado = tipo
	if tipo == "servidores":
		supervivientes.poner_rescate(Supervivientes.DATOS.programador, 1)   # (el informático joven, que está ahí: hackeo.gd)
	elif tipo == "rrhh":
		supervivientes.poner_rescate(Supervivientes.DATOS.recepcionista, 1)   # (la secretaria, en su primer piso: huida.gd)
	elif tipo == "vertedero":
		supervivientes.poner_rescate(Supervivientes.DATOS.limpiadora, 1)   # (la limpiadora de noche: masa_residuos.gd)
	nueva_planta(1)
	Planta.departamento_forzado = ""
	for i in planta.sitios.size():
		if planta.sitios[i].get("tienda", "") == tipo:
			for p in planta.sitios[i].get("peligros", []):
				p.prueba = de_prueba
			await montar(i, 0)
			return


# El panel de pruebas: a la sala donde se esconde ahora la secretaria (huida.gd), sin jugar las plantas enteras. La primera vez, y después
# de rescatarla o perderla, a Recursos Humanos
func ir_con_la_secretaria() -> void:
	if edificio != "torre" or en_pruebas() or not supervivientes.huida.es_el_suyo() or supervivientes.rescate.planta < planta.num:
		await ir_a_sala_de_torre("rrhh")
		return
	if supervivientes.rescate.planta != planta.num:
		nueva_planta(supervivientes.rescate.planta)
	await montar(planta.superviviente.sitio, 0)


# El panel de pruebas: mete en el baúl de verdad 10 piezas de cada familia (Objetos.PIEZAS) y unas armas y paquetes de
# arrojables de cada calidad (PRUEBA_EQUIPO), para probar el baúl y el banco (aunque no quepan)
const PRUEBA_EQUIPO := [{"id": "bate", "calidad": 1}, {"id": "escopeta", "calidad": 2}, {"id": "lanzallamas", "calidad": 3},
	{"id": "pistola", "calidad": 2}, {"id": "molotov", "calidad": 2, "n": 4}, {"id": "congeladora", "calidad": 3, "n": 3}]

func dar_objetos() -> void:
	Guardado.cambiar_real(func(g):
		for id in Objetos.PIEZAS:
			g.baul[id] = g.baul.get(id, 0) + 10
		g.baul_equipo.append_array(PRUEBA_EQUIPO.duplicate(true)))
	decir("10 piezas de cada familia y unas armas y arrojables mejorados al baúl")   # no-tr
