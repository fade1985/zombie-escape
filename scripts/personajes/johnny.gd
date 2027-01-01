# Johnny, el conserje: se mueve con WASD, las flechas o el stick izquierdo del mando, y pone la animación
# de andar, de reposo o de ataque mirando hacia una de las 8 direcciones.
#
# Armas (los números están en armas.gd). Como en el juego de navegador, lleva dos: una de cuerpo a cuerpo y
# otra de fuego, y se cambia entre ellas con Q, la rueda del ratón o el botón Y del mando. Para probar, las
# teclas 1 a 6 ponen cualquiera de las seis. R (o el botón X del mando) recarga: cada arma lleva solo su cargador, y la
# munición de reserva va por tipos, compartida por las armas que la gastan (Armas.MUNICION). El lanzallamas, el lanza ácido
# y el lanza rayos no disparan: mientras se ataca echan un chorro continuo (llamarada.gd) y gastan su depósito, que se llena
# con un objeto de la mochila (el lanzallamas, con una gasolina; el lanza ácido, con un bidón de ácido; el lanza rayos,
# con una batería: el "relleno" de armas.gd).
# Dos modos de atacar: el libre es el de siempre y el asistido es una ayuda (Opciones → Ayudas, "Disparo
# asistido"; con ella encendida no se consiguen logros, logros.gd). Se nota al momento, también desde la pausa:
#   asistido  apunta y ataca solo, como en el juego (src/aim.js): busca el zombi más cercano que vea y, si
#             está a tiro, le pega o le dispara. El jugador solo se preocupa de moverse
#   libre     apunta con el ratón (y ataca con el clic o J) o con el stick derecho del mando (que solo apunta: se
#             ataca con RT, hacia donde se apuntó). Con una ayuda suave: si apuntas casi encima de un zombi, se tuerce un poco hacia él
#
# Tiene vida: los zarpazos se la quitan y, cuando cambia, lo avisa con la señal "vida_cambiada". La vida va
# en tres tercios: el tercio que pierde ya no se cura (solo el botiquín lo devuelve), y por cada uno anda un 15 %
# más lento (LENTO_TERCIO; en el JS, un 25 %). Con la ayuda "Vida entera" (Opciones > Ayudas) no se pierden tercios; con "Pistola sin fin", la pistola no
# gasta balas.
# Sus atributos (vida máxima, velocidad, daño, ritmo, alcance...) están en "stats" (mejoras.gd): los números
# de las armas se multiplican por ellos.
#
# Esquiva (Espacio, Mayús o el botón A del mando): un acelerón corto en el que no le hacen daño, y se recarga
# en poco menos de un segundo (como el dash del JS). Los talentos (talentos.gd) le dan, además de números:
# Ajolote (recupera vida poco a poco, hasta la mitad), Durito (cada golpe quita menos), Reflejos (de vez en cuando
# esquiva solo un golpe), Acero (un escudo al empezar cada planta), Mirilla (crítico seguro cada 3 disparos), Ninja
# (golpe en área al acabar la esquiva, como mucho cada 5 s), Desfibrilador (resucita una vez por partida), Segundo
# aliento (se cura una vez por planta al bajar de un tercio: quitar_vida()), Adrenalina (más daño y velocidad por debajo
# de la mitad: adrenalina()) y los de Químico (Pararrayos: pararrayos()).
#
# Las skins (skins.gd): vestir() le cambia las hojas por las de esa skin (las de siempre con otra cabeza); al
# empezar se pone la que dice el guardado. El portero, además, pega con la fregona un 100 % más (arma_de()), y con
# el glotón quien le hace daño lo paga (devolver()).
extends CharacterBody2D

signal vida_cambiada(vida: int, maxima: int)   # la barra de vida de la pantalla escucha esta señal
signal murio
signal arma_cambiada(texto: String)            # el cartel del arma (y sus balas) de la pantalla escucha esta
signal resucito                                # Desfibrilador: la partida saca el aviso

const ARRANQUE := 14.0     # lo rápido que llega a su velocidad (y frena): igual que en el juego
# Unidades que avanza en un ciclo de andar (dos pasos), según hacia dónde da el paso. Medido en el dibujo: de lado
# el pie apoyado se va hacia atrás más que de frente o de espaldas. Con 140 (lo del juego viejo) los pies patinaban
# y parecía que flotaba; pegados del todo serían 62 y 52, pero las piernas irían a toda prisa: esto es el término medio
const PASO := {"e": 96.0, "o": 96.0, "se": 84.0, "so": 84.0, "ne": 84.0, "no": 84.0, "s": 84.0, "n": 84.0}
const RADIO := 18.0        # su círculo de choque (los zombis lo usan para saber si está a tiro)

const ATASCO := 1.0         # segundos queriendo andar sin moverse y sin poder moverse hacia ningún lado: entonces se le
						   # saca al hueco libre más cercano (desatascar)
const INVULNERABLE := 0.7  # segundos sin recibir daño después de un zarpazo (parpadea; M72: antes 0,9, como en el juego JS)
# Lo que anda más lento por cada tercio de vida perdido: con 210 (mejoras.gd), 179 y 147. Con un tercio perdido aún
# huye del zombi rápido (165); con dos, ya no. En el JS era 0,25 (aquí serían 210, 158 y 105)
const LENTO_TERCIO := 0.15
const SALTO := 64.0         # si se mueve más que esto de una vez, es que le han llevado (otra habitación, un evento)
const ESQUIVA := 0.16      # lo que dura el acelerón de la esquiva
const ESQUIVA_RAPIDEZ := 3.3   # x su velocidad durante la esquiva
const REGENERA_CADA := 10.0 # Ajolote: segundos entre cura y cura (hasta el 27 oct, 3; hasta el 11 nov, 5: el talento se redujo a la mitad)
const REGENERA_TOPE := 0.5 # Ajolote: solo cura hasta esta parte de la vida máxima (M15, 28 oct: antes, hasta llenarla)
const NINJA_ESPERA := 5.0  # Ninja: segundos como poco entre golpe y golpe (las esquivas de en medio no pegan; hasta el 28 oct, 3)
const NINJA_JEFE := 0.02
const NINJA_IMPORTANTE := 0.25   # al guardia y al zombi de la llave (Zombi.importante), parte de su vida (antes, de un golpe)   # Ninja: la parte de su vida máxima que le quita a un jefe
# Ningún golpe que recibe baja de esta parte de lo que era, por mucho que lo rebajen Durito y la mutación Insensible
# (antes, como poco 1: con las dos, un zombi normal le quitaba 1). Con Durito solo no cambia nada (10 → 5)
const GOLPE_MINIMO := 0.3
const CAIDA := 0.22        # tropezón (caer): lo que tarda la sombra en alargarse al caer y en encogerse al levantarse
# El tropezón con dibujos (tools/caida.py): se cae de espaldas, se queda tumbado y se levanta, sin el arma. Su hoja
# (y la de cada skin), los pies en esa hoja y dónde le queda la cabeza tumbado en cada dirección (las estrellitas)
const HOJA_CAIDA := preload("res://assets/sprites/conserje-48-caida.tres")
const PIES_CAIDA := Vector2(32, 56)
const LEVANTARSE := 5.0 / 12.0   # lo que dura levantarse (5 fotogramas a 12 por segundo)
const CABEZA_TUMBADO := {"s": Vector2(-13, -18), "se": Vector2(-31, -8), "e": Vector2(-39, -2), "ne": Vector2(-26, -2),
	"n": Vector2(5, -3), "no": Vector2(32, -5), "o": Vector2(26, -12), "so": Vector2(27, -28)}
const LEVANTADO := 0.6     # recién levantado, este rato sin volver a tropezar
const AZUL := Color("#9fe8ff")
const MORDISCO := Color("#ff5d5d")   # el «¡ÑAM!» del glotón sobre el que le ha hecho daño
const VERDE := Color("#7be07b")      # el «¡Segundo aliento!»
const ROJO := Color("#ff8a5c")       # el «¡Adrenalina!»

const MIRAR_CERCA := 360.0 # con un arma de cuerpo a cuerpo, a qué distancia empieza a mirar a un zombi
const EMPUJE := 170.0      # empuje base de un golpe a un zombi normal (el del arma lo multiplica)
const PARADA_FUERTE := 0.03   # lo que dura de más el parón de un golpe crítico o que mata (el de cada arma, "parada")
const PARADA_GRACIA := 0.12   # el parón del golpe de gracia (Épica)
const PARADA_DANO := 0.06     # el parón cuando le hacen daño a Johnny
const PATADA := 6.0        # disparando andando: lo que el disparo empuja a Johnny hacia atrás (KICK del JS)...
const PATADA_T := 0.12     # ...y lo que tarda en volver (la escopeta empuja 1,6 veces más)
const CAMBIO := 0.15       # lo que tarda en cambiar de arma antes de poder atacar
const BALA := preload("res://escenas/armas/bala.tscn")
# Munición de reserva (AMMO en src/weapons.js), contada en cargadores del arma: la que trae un arma a distancia nueva y
# la que da una caja de munición (si le cabe: cuánta cabe lo dicen los huecos de munición, Armas.MUNICION)
const RESERVA_INICIO := 2
const RESERVA_CAJA := 1

const MODOS := {"asistido": "Asistido", "libre": "Apuntar libre"}   # [traducir]
const AYUDA_ANGULO := 0.2  # modo libre: radianes (unos 11°) de margen para que el apunte se tuerza hacia un zombi

# Nombre corto de cada dirección, empezando por el este y girando hacia abajo (sentido de las agujas
# del reloj, porque en pantalla la Y crece hacia abajo)
const DIRS := ["e", "se", "s", "so", "o", "no", "n", "ne"]

var direccion := "s"   # hacia dónde mira
var stats := Mejoras.base()   # sus atributos (mejoras.gd)
var vida := 100
var tercios := 3          # los tercios de vida que le quedan (el que se pierde ya no se cura)
var vivo := true
var golpe_de := ""         # quién o qué le ha quitado vida la última vez: un enemigo (su clave del Bestiario) o un
						   # peligro (Menus.PELIGROS); "" si no se sabe. El cartel de derrota dice quién le ha pillado
var invulnerable := 0.0    # tiempo que le queda sin poder recibir daño
var estados := {}          # lo que le han puesto los charcos (estados.gd): fuego, veneno, lejía...
var pisando := {}          # los estados de los charcos que pisa en este paso
var estado_dano := 0.0     # el daño de los estados que se va sumando hasta llegar a un punto entero
var acido_t := 0.0         # lo que lleva algo que corroe encima (CORROEN): las manchas de ácido crecen, como en los zombis
var llamas: Llamas         # las llamas que le salen si arde
var a_la_vista := 0        # Ansiedad: los zombis despiertos que se ven en pantalla
var escudo := 0.0          # Acero y Endurecimiento: lo que le queda de escudo en esta planta (se gasta antes que la vida)
var escudo_mut := 0.0      # lo que queda del escudo de Endurecimiento: se da una vez por partida y lo gastado no vuelve
						   # (16 nov). Va dentro de "escudo": cada golpe gasta antes lo de Acero (el de cada planta)
var escudo_tope := 0.0     # lo que tenía de escudo al empezar la planta (o al ganarlo): lo lleno de su barra (hud.gd)
var despedido_t := 0.0     # sin poder usar el arma de fuego (el sello de la directora: despedir())
var esquiva_t := 0.0       # lo que le queda al acelerón de la esquiva (0 = no está esquivando)
var atascado_t := 0.0      # lo que lleva queriendo andar sin moverse (desatascar)
var esquiva_espera := 0.0  # lo que falta para poder esquivar otra vez
var esquiva_dir := Vector2.DOWN
var estela_t := 0.0        # para soltar las copias transparentes de la estela
var sola_t := 0.0          # Reflejos: lo que falta para la siguiente esquiva automática
var regenera_t := 0.0      # Ajolote
var ninja_t := 0.0         # Ninja: lo que falta para que el golpe al acabar la esquiva vuelva a estar listo
var pararrayos_t := 0.0    # Pararrayos: lo que falta para que vuelva a saltar el rayo
var disparos := 0          # Mirilla: los disparos que lleva
var resucitado := false    # Desfibrilador: solo una vez por partida
var copia_usada := false   # la «Copia de seguridad» de la skin del becario (skins.gd): solo una vez por partida
var aliento_usado := false   # Segundo aliento: ya ha curado en esta planta (partida.nueva_planta lo quita)
var con_adrenalina := false  # Adrenalina: si en el paso de antes estaba por debajo de la mitad (para avisar al entrar)
var atrapado := 0.0        # lo que le queda en un cepo del cazador (zombis/cepo.gd): no anda ni esquiva, pero puede atacar
var sin_mandos := 0.0      # lo que le queda sin hacer caso a los mandos: tras un relato (ver_relato, en partida.gd) o
						   # petrificado por el rugido del jefe de seguridad (zombi_guardia.gd)
var caido_t := 0.0        # lo que le queda tirado en el suelo por un tropezón (caer; 0 = de pie)
# La llegada a la torre (llegada_torre.gd): en sus escenas no hace caso a los mandos y anda solo hasta "escena_meta" (INF:
# quieto); "esposado", hasta que coge la llave de las esposas (los zombis van antes a por las élites: zombi.gd)
var escena := false
var escena_meta := Vector2.INF
var esposado := false
var dormido := false       # tirado en el suelo al despertarse tras una derrota (despertar): sin estrellitas
var caido_max := 0.0       # lo que dura ese tropezón
var levantado_t := 0.0     # lo que le queda sin poder volver a tropezar
var sombra_ancho := 0.0    # lo ancha que es su sombra de pie (tumbado, se alarga)
var estrellas: EfectoSuelo   # las estrellitas que le dan vueltas a la cabeza cuando está en el suelo

var huecos := Armas.SIEMPRE.duplicate()   # las dos armas que lleva (al empezar, solo la fregona: el hueco de fuego, "")
var calidades := {}        # la calidad de las armas que lleva, en la mano o de repuesto (Armas.CALIDADES): {id: 2};
						   # la que no está, Normal. Lleva una de cada arma, así que basta con su id (partida.llevar_arma)
var quedan := {}           # las partidas que les quedan después de esta (Armas.nuevas: la durabilidad): {id: 1}; la que
						   # no está, las de una nueva de su calidad (la que se encuentra o se compra en esta partida)
var mano := "cuerpo"       # cuál de las dos tiene en la mano
var balas := 0             # balas que quedan en el cargador del arma de fuego
var municion := {}         # la munición de reserva, por tipos (Armas.MUNICION): {"balas": 24, ...}. La gasolina, los
						   # bidones de ácido y las baterías no están aquí: son objetos de la mochila de la partida (cuanta)
var sin_balas_sola := false   # se ha pasado sola a la de cuerpo a cuerpo al quedarse sin balas
var cargadores := {}       # lo que quedaba en el cargador de las armas de fuego que ha dejado: {id: balas} (las de
						   # depósito, los segundos que les quedaban)
var recargando := 0.0      # tiempo que falta para acabar de recargar (0 = no recarga)
# Al acabar de recargar, las balas entran en el HUD una detrás de otra (ui/hud.gd, mirar_balas): hasta que no han
# entrado todas, no dispara (17 nov, lo pidió el dueño: si no, la recarga no se notaba). "metiendo", lo que les falta
var metiendo := 0.0
const METER_PASO := 0.03   # lo que va de una bala a la siguiente al entrar
const METER_TOPE := 0.4    # como mucho, lo que va de la primera a la última (la gatling, con su cinta de 100 o más)
const METER_DURA := 0.2    # lo que tarda cada una en asentarse
var deposito := 0.0        # el lanzallamas, el lanza ácido y el lanza rayos: los segundos de chorro que le quedan en el depósito
var municion_sin_fin := false   # la sala de pruebas: se recarga sin gastar munición (ni gasolina, ni bidones, ni baterías)
var combate: CombateNuevo = null   # el experimento del «Combate nuevo» (combate_nuevo.gd): solo lo pone la sala de pruebas
var invencible := false    # la sala de pruebas: no pierde vida
var golpe_letal := false   # el modo dev (modo_dev.gd): cada golpe o bala quita DANO_LETAL...
var rapidez_dev := 1.0     # ...y anda y esquiva más deprisa
const DANO_LETAL := 99999.0
var gracia := 0            # el golpe de gracia de las Épicas cuerpo a cuerpo: los golpes que han dado desde el último
						   # crítico seguro (Armas.TRUCO; golpear)
var mirando_chorro := ""   # hacia dónde miraba echando el chorro en el paso de antes (mirar_con_chorro)
const CAMBIA_CHORRO := 0.105   # lo que tiene que ganar otra dirección para cambiar a ella echando el chorro (6°)
const MARGEN_CHORRO := 0.052   # lo que el zombi queda por dentro del borde del cono cuando se le gira el chorro (3°)
var llamarada: Llamarada   # la llama del lanzallamas (y el chorro del lanza ácido): sale mientras se ataca con él
var goteo: Goteo           # la gota de ácido que cuelga de la boquilla del lanza ácido mientras no echa el chorro
var espera := 0.0          # tiempo que falta para poder atacar otra vez
var ataque_t := -1.0       # tiempo desde que empezó el ataque en curso (-1 = no está atacando)
var ataque_dur := 0.0      # lo que dura ese ataque
var golpe_pendiente := false   # golpe cuerpo a cuerpo que aún no ha llegado (pega a mitad de animación)
var golpe_angulo := 0.0        # y hacia dónde va
var patada_t := -1.0           # tiempo desde el último disparo andando (-1 = nada): el retroceso de todo el cuerpo
var patada := Vector2.ZERO     # hacia dónde y cuánto empuja ese disparo
var giro_t := 0.0              # la gatling: cuánto llevan girando sus cañones ("arranque" en armas.gd)...
var giro_paso := -10           # ...y en qué paso de física se pidió disparar por última vez (si no es el de antes, se paran)

var fregona_ancha := false   # la limpiadora de noche está rescatada: le ha arreglado la fregona (barre más ancho)
var skin := ""             # la skin puesta (skins.gd; "" = el conserje de siempre): sus hojas y su ventaja
var modo := "libre"        # cómo se ataca (ver arriba)
var asistido_puesto := false   # cómo estaba la ayuda "Disparo asistido" la última vez que se miró (mirar_asistido)
var con_raton := false     # modo libre: si se está apuntando con el ratón (se ha movido hace poco)
var mirilla_mando: Sprite2D = null   # la mirilla que se mueve con el stick derecho del mando (modo libre): ver poner_mirilla_mando()
const DISTANCIA_MIRILLA := 170.0     # a cuánto de Johnny sale esa mirilla, en la dirección que se apunta
var ultimo_apunte := Vector2.DOWN   # modo libre, con el mando: hacia donde se empujó el stick derecho por última vez (RT ataca hacia ahí)
var ante_mueble: Area2D = null  # la zona del mueble de la sala de mantenimiento en la que está (zona_usar.gd): se usa con la E ("usar"); atacar (J, el clic) solo ataca

const ALTO_DIBUJO := 44.0   # lo que mide en píxeles del dibujo, de los pies a la cabeza (para el fuego del shader)
# Los estados de charco que le corroen: con ellos se le ven encima las manchas de ácido, como a los zombis (M65): el
# veneno del gordo (su moco y el charco que deja al reventar), el ácido de la fregona de la portera y la porquería del Glotón
const CORROEN := ["veneno", "acido", "porqueria"]

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var efectos: AnimatedSprite2D = $Efectos   # fogonazo, humo y casquillo al disparar andando
@onready var piernas: AnimatedSprite2D = $Sprite/Piernas   # las piernas andando debajo de un golpe (cintura.gdshader)


func _ready() -> void:
	mirilla_mando = Sprite2D.new()
	mirilla_mando.texture = Raton.dibujar(1)
	mirilla_mando.scale = Vector2(2, 2)   # (cada píxel del dibujo, 2 unidades, como los demás dibujos del juego)
	mirilla_mando.z_index = 60
	mirilla_mando.top_level = true        # (no gira ni se mueve con Johnny: se coloca en el mundo)
	var luz := CanvasItemMaterial.new()
	luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED   # (se ve también a oscuras)
	mirilla_mando.material = luz
	mirilla_mando.visible = false
	add_child(mirilla_mando)
	get_tree().process_frame.connect(poner_mirilla_mando)   # (también con el juego parado, para esconderla)
	set_notify_transform(true)   # para saber cuándo le llevan de golpe a otro sitio (_notification)
	efectos.animation_finished.connect(efectos.hide)
	# (al empezar todavía no hay cámara: el fogonazo del arma que lleva se prepara un poco después)
	get_tree().create_timer(0.5).timeout.connect(preparar_fogonazo)
	# Arde como los zombis: las llamas se las pinta su shader (cintura.gdshader, con el fuego de quemaduras.gdshaderinc)
	# en el cuerpo y en las piernas de andar; de Llamas solo queda la luz naranja
	llamas = Llamas.new()
	llamas.alto = 70.0
	llamas.fuerza = 0.0
	llamas.cuerpo = false
	add_child(llamas)
	var semilla := randf() * 100.0
	for s in [sprite, piernas]:
		s.material.set_shader_parameter("semilla", semilla)
		s.material.set_shader_parameter("alto", ALTO_DIBUJO)
	llamarada = Llamarada.new()
	add_child(llamarada)
	goteo = Goteo.new()
	add_child(goteo)
	var aura := AuraArma.new()   # la luz y las chispas del color de la calidad del arma que lleva
	aura.name = "Aura"
	add_child(aura)
	estrellas = EfectoSuelo.new()   # (las de pixelfx, "estrellitas": se enseñan en actualizar_estrellas)
	estrellas.tipo = "estrellitas"
	estrellas.escala = 0.75
	estrellas.name = "Estrellas"
	estrellas.visible = false
	add_child(estrellas)
	sombra_ancho = $Sombra.ancho
	vida = stats.vida_max
	balas = base(huecos.fuego).cargador
	municion = {Armas.municion(huecos.fuego): Armas.datos(huecos.fuego).cargador * RESERVA_INICIO}
	skin = Skins.puesta()   # la skin que lleva puesta (antes de coger el arma: cada skin tiene sus hojas)
	sostener(mano)
	# Al empezar, que la barra se ponga llena
	vida_cambiada.emit.call_deferred(vida, stats.vida_max)
	# El modo de atacar: asistido si está puesta la ayuda; si no, libre
	var guardado := Guardado.cargar()
	asistido_puesto = Guardado.ajuste("disparo_asistido")
	modo = "asistido" if asistido_puesto else "libre"
	fregona_ancha = "limpiadora" in guardado.rescatados


# Si se mueve el ratón (o se hace clic), se apunta con él; si se empuja el stick derecho, con el mando. Con los botones
# del móvil a la vista, no: ahí manda el dedo (tactil.gd)
func _input(evento: InputEvent) -> void:
	if (evento is InputEventMouseMotion or evento is InputEventMouseButton) \
			and evento.device != InputEvent.DEVICE_ID_EMULATION and not (Tactil.activo and Tactil.con_dedo):
		con_raton = true
	elif evento is InputEventJoypadMotion and absf(evento.axis_value) > 0.4 and evento.axis in [JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y]:
		con_raton = false


# Le pone unos atributos nuevos (al empezar la partida con los talentos, o al comprar uno en el ordenador).
# La vida de más viene llena (sin curar los tercios perdidos) y, si acaba de tener Acero (o Blindaje), su escudo de más.
# Con menos (al resetear los talentos, M32), no se queda por encima de lo que ahora le toca
func poner_stats(nuevos: Dictionary) -> void:
	var antes: Dictionary = stats
	stats = nuevos
	if stats.vida_max > antes.vida_max:
		vida = mini(vida + stats.vida_max - antes.vida_max, vida_tope())
	vida = mini(vida, vida_tope())
	if stats.escudo > antes.escudo:
		escudo += stats.escudo - antes.escudo
	escudo = minf(escudo, stats.escudo + escudo_mut)   # (lo que queda de Endurecimiento no lo quita)
	escudo_tope = minf(maxf(escudo_tope, escudo), stats.escudo + escudo_mut)
	vida_cambiada.emit(vida, stats.vida_max)


# La vida a la que puede llegar curándose: la de los tercios que le quedan
func vida_tope() -> int:
	return roundi(tercios_vivos() * stats.vida_max / 3.0)


# Los tercios que cuentan: con la ayuda "Vida entera", siempre los tres
func tercios_vivos() -> int:
	return 3 if Guardado.ajuste("vida_entera") else tercios


# Ayuda "Pistola sin fin": la pistola no gasta balas ni se recarga
func pistola_sin_fin() -> bool:
	return huecos.fuego == "pistola" and Guardado.ajuste("pistola_sin_fin")


# El botiquín, además de curar, devuelve un tercio perdido (si le falta alguno): sube el tope antes de curar
func devolver_tercio() -> void:
	tercios = mini(tercios + 1, 3)


func curar(cantidad: int) -> void:
	if not vivo or vida >= vida_tope():
		return
	vida = mini(vida + cantidad, vida_tope())
	vida_cambiada.emit(vida, stats.vida_max)
	avisar_adrenalina()


# Adrenalina: al bajar de la mitad de la vida, lo dice encima de Johnny (cada vez que vuelve a bajar)
func avisar_adrenalina() -> void:
	var ahora := adrenalina()
	if ahora and not con_adrenalina:
		Zombi.texto_flotante(get_parent(), global_position + Vector2(-50, -70), Idioma.t("¡Adrenalina!"), ROJO, 18)
	con_adrenalina = ahora


# Si se ha encendido o apagado la ayuda "Disparo asistido" (Opciones → Ayudas, también desde la pausa), cambia el modo.
# Solo cuando cambia la ayuda: así las pruebas pueden ponerle el modo que quieran (o "quieto") sin que se lo quite
func mirar_asistido() -> void:
	var ahora: bool = Guardado.ajuste("disparo_asistido")
	if ahora == asistido_puesto:
		return
	asistido_puesto = ahora
	if modo in MODOS:
		poner_modo("asistido" if ahora else "libre")


func poner_modo(nuevo: String) -> void:
	modo = nuevo


# El arma que tiene en la mano: sus datos, con los atributos de Johnny ya aplicados
func arma() -> Dictionary:
	return arma_de(huecos[mano])


# Los datos de un arma con los atributos de Johnny ya aplicados (la de la mano o, para la ficha del inventario,
# cualquiera de las que lleva). Lo que dan de daño los talentos y la skin se SUMA (+50 % y +50 % = +100 %, no × 2,25);
# la calidad del arma, que ya va en base(), sí multiplica
func arma_de(id: String) -> Dictionary:
	var w := base(id)
	var extra: float = stats.dano - 1.0 + (stats.dano_cuerpo if w.tipo == "cuerpo" else stats.dano_fuego) - 1.0
	if id == "fregona":
		extra += Skins.fregona(skin) - 1.0   # el portero: +100 % (solo la fregona de siempre)
		if fregona_ancha:
			w.arco = w.arco * Supervivientes.FREGONA_ANCHA   # la arreglada por la limpiadora de noche
	if w.tipo == "cuerpo":
		extra += Skins.cuerpo(skin) - 1.0    # el gymbro: +50 % (la fregona, el bate y el cuchillo)
	if w.has("efecto"):
		extra += stats.dano_quimico - 1.0    # Catalizador: el chorro de fuego, el de ácido y el rayo
	if w.get("efecto", "") in ArmasCreadas.QUEMAN:
		# el bombero: +50 % la llamarada, y lo que sigue ardiendo el zombi (× 1,5); el Catalizador, también lo que arde
		w.quema = Skins.quema(skin) + stats.dano_quimico - 1.0
		extra += Skins.quema(skin) - 1.0
	if adrenalina():
		extra += Talentos.ADRENALINA.dano    # Adrenalina: por debajo de la mitad de la vida
	w.dano = DANO_LETAL if golpe_letal else w.dano * (1.0 + extra)
	# (Frenesí, los golpes; Gatillo fácil, los disparos)
	w.ritmo = w.ritmo * stats.ritmo * (stats.ritmo_cuerpo if w.tipo == "cuerpo" else stats.ritmo_fuego)
	w.alcance = w.alcance * stats.alcance * (stats.alcance_cuerpo if w.tipo == "cuerpo" else 1.0)
	if w.get("efecto", "") == "rayo":
		w.saltos = w.saltos + stats.saltos   # Alto voltaje: salta a más zombis
	if w.tipo == "fuego":
		w.velocidad = w.velocidad * stats.velocidad_bala
		w.recarga = w.recarga * stats.recarga   # Gatillo fácil: recarga antes
	elif stats.ansiedad:
		var ansiedad: Dictionary = Mutaciones.MUT.ansiedad   # Ansiedad: +10 % por zombi a la vista, hasta +50 %
		w.ritmo = w.ritmo * (1.0 + minf(ansiedad.tope, ansiedad.cada_zombi * a_la_vista))
	if combate and id == CombateNuevo.ARMA:
		w = combate.ajustar(w)
	return w


# La calidad de un arma que lleva (0 = Normal)
func calidad(id: String) -> int:
	return calidades.get(id, 0)


# Las partidas que le quedan a un arma que lleva, después de esta (la durabilidad: Armas.nuevas)
func quedan_de(id: String) -> int:
	return int(quedan.get(id, Armas.nuevas(calidad(id))))


# Los datos de un arma que lleva con su calidad, sin los atributos de Johnny (el cargador o el depósito de verdad)
func base(id: String) -> Dictionary:
	return Armas.con_calidad(id, calidad(id))


# El daño de un golpe o una bala: a veces, crítico (el doble; con Veterano, el triple). "seguro": crítico sí o sí
# (Mirilla)
func con_critico(dano: float, seguro := false) -> int:
	return roundi(dano * (stats.critico_x if seguro or randf() < stats.critico else 1.0))


# Adrenalina (talento de Superviviente): por debajo de la mitad de la vida, más daño (arma_de) y más velocidad
func adrenalina() -> bool:
	return stats.adrenalina and vivo and vida < stats.vida_max * Talentos.ADRENALINA.vida



# Johnny se dibuja con interpolación (pantalla.gd): entre su sitio del paso de física anterior y el de ahora. Si le
# llevan de golpe a otro sitio, se le dice a Godot que empiece de cero, para que no se le vea cruzar la pantalla
var sitio_dibujo := Vector2.ZERO


func _notification(que: int) -> void:
	if que == NOTIFICATION_TRANSFORM_CHANGED and is_inside_tree():
		if global_position.distance_squared_to(sitio_dibujo) > SALTO * SALTO:
			reset_physics_interpolation()
		sitio_dibujo = global_position

# La salida de emergencia (18 nov, lo pidió el dueño: Johnny se quedó atrapado entre un fogón y la pared de la Cocina
# central, sin poder salir, y tuvo que abandonar la partida). Si lleva ATASCO segundos queriendo andar y no se mueve,
# se mira si de verdad no puede moverse hacia ningún lado (empujar una pared no cuenta: hacia atrás sí puede); si es
# así, aparece en el hueco libre más cercano, con una nubecita de polvo
func desatascar(delta: float, pedido: Vector2) -> void:
	if pedido.length() < 0.5 or esquiva_t > 0.0 or get_real_velocity().length() > 20.0:
		atascado_t = 0.0
		return
	atascado_t += delta
	if atascado_t < ATASCO:
		return
	atascado_t = 0.0
	if not encerrado():
		return
	var salida := hueco_libre()
	if salida == Vector2.INF:
		return
	print("Johnny atascado en %s: sale a %s" % [global_position.round(), salida.round()])
	for i in 8:
		Particulas.soltar(self, global_position + Vector2(0, 14), Vector2.from_angle(i * TAU / 8.0) * 60.0,
			Color(0.75, 0.7, 0.62, 0.8), 3, 0.35)
	global_position = salida
	velocity = Vector2.ZERO
	reset_physics_interpolation()


# ¿No puede dar ni un paso hacia ningún lado? (dentro de un mueble o entre dos, sin hueco)
func encerrado() -> bool:
	for i in 8:
		if not test_move(global_transform, Vector2.from_angle(i * TAU / 8.0) * 6.0):
			return false
	return true


# El sitio libre más cercano donde cabe Johnny entero (sin muro ni mueble), en anillos de 8 en 8 unidades hasta 240,
# dentro del suelo del mapa. Vector2.INF si no hay ninguno
func hueco_libre() -> Vector2:
	var espacio := get_world_2d().direct_space_state
	var consulta := PhysicsShapeQueryParameters2D.new()
	var circulo := CircleShape2D.new()
	circulo.radius = 20.0   # (Johnny mide 18 de radio: con un poco de holgura)
	consulta.shape = circulo
	consulta.collision_mask = collision_mask
	consulta.exclude = [get_rid()]
	var mapa := get_tree().get_first_node_in_group("mapa")
	for r in range(8, 248, 8):
		var vueltas := maxi(8, roundi(TAU * r / 12.0))
		for i in vueltas:
			var p := global_position + Vector2.from_angle(i * TAU / vueltas) * r
			if mapa and mapa.has_method("zona_en") and mapa.zona_en(p) < 0:
				continue
			consulta.transform = Transform2D(0.0, p)
			if espacio.intersect_shape(consulta, 1).is_empty():
				return p
	return Vector2.INF


func _physics_process(delta: float) -> void:
	espera -= delta
	invulnerable -= delta
	esquiva_espera -= delta
	ninja_t -= delta
	pararrayos_t -= delta
	sola_t -= delta
	levantado_t -= delta
	despedido_t -= delta
	# Parpadea mientras es invulnerable (medio transparente a ratos)
	sprite.modulate.a = 0.45 if invulnerable > 0.0 and int(invulnerable * 18.0) % 2 == 0 else 1.0
	# El retroceso de disparar andando: el dibujo entero va un poquito hacia atrás y vuelve enseguida
	var atras := Vector2.ZERO
	if patada_t >= 0.0:
		patada_t += delta
		atras = patada * maxf(0.0, 1.0 - patada_t / PATADA_T)
		if patada_t >= PATADA_T:
			patada_t = -1.0
	# Los cañones de la gatling cogiendo velocidad: Johnny tiembla un poquito, cada vez más
	if girando():
		var arranque: float = arma().arranque
		if giro_t < arranque:
			var fuerza := 0.5 + giro_t / arranque
			atras += Vector2(randf_range(-fuerza, fuerza), randf_range(-fuerza, fuerza)).round()
	sprite.position = Vector2(0, 16) + atras
	efectos.position = sprite.position
	if not vivo:
		return
	# Los estados de los charcos: el daño poco a poco (sin parpadear), el tinte, las llamas y las gotitas. Si te
	# acompaña la farmacéutica, el veneno y el ácido hacen la mitad (aliado.gd)
	for nombre in Aliado.CHARCOS:
		if pisando.has(nombre):
			pisando[nombre] = pisando[nombre].merged({"dps": pisando[nombre].get("dps", 0.0) * Aliado.charcos_a_medias(get_tree())}, true)
	# (los Guantes de goma quitan una parte: un 10 % por punto)
	estado_dano += Estados.actualizar(estados, pisando, delta) * (1.0 - stats.resiste_quimico)
	pisando = {}
	if estado_dano >= 1.0:
		var entero := int(estado_dano)
		estado_dano -= entero
		Sonido.tocar("chisporroteo")
		quitar_vida(entero, charco_que_quema())
		if not vivo:
			return
	# (el tinte de los estados, sin el naranja del fuego ni el verde de lo que corroe: eso ya lo pone el shader, con las
	# llamas y con las manchas de ácido, M65)
	var corroe := CORROEN.any(func(nombre: String) -> bool: return estados.has(nombre))
	acido_t = acido_t + delta if corroe else 0.0
	var tintes := estados
	if estados.has("fuego") or corroe:
		tintes = estados.duplicate()
		for nombre in ["fuego"] + CORROEN:
			tintes.erase(nombre)
	sprite.modulate = Color(Estados.tinte(tintes, Time.get_ticks_msec() / 1000.0), sprite.modulate.a)
	llamas.fuerza = 1.0 if estados.has("fuego") else 0.0
	arder(llamas.fuerza, Zombi.cuanto_acido(acido_t))
	if corroe or has_node("LuzAcido"):
		var luz := Brillo.luz_acido(self, 56.0)
		luz.visible = corroe
		luz.fuerza = 0.55
	Estados.efectos(self, estados, velocity, delta, 60.0, RADIO)
	if stats.ansiedad:
		contar_a_la_vista()
	# Tirado en el suelo por un tropezón: ni anda, ni ataca, ni rueda hasta que se levanta
	if caido_t > 0.0:
		seguir_caido(delta)
		return
	if escena:
		andar_en_escena(delta)
		return
	# Recién cerrado un relato (la pantalla negra con texto): quieto y sin hacer caso a los mandos un momento, para que
	# el clic o la tecla con que se ha pasado el texto no le haga atacar ni moverse (10 nov)
	if sin_mandos > 0.0:
		sin_mandos -= delta
		velocity = Vector2.ZERO
		if sprite.animation != "reposo_" + direccion:
			sprite.play("reposo_" + direccion)
		return

	if Input.is_action_just_pressed("cambiar_arma"):
		cambiar_mano()
	if Input.is_action_just_pressed("recargar"):
		empezar_recarga()
	mirar_asistido()
	# Pistola sin fin: si se pone la ayuda con el cargador a medias, se llena (y deja de recargar)
	if pistola_sin_fin() and balas < base("pistola").cargador:
		balas = base("pistola").cargador
		recargando = 0.0
		avisar_arma()
	if recargando > 0.0:
		recargando -= delta
		if recargando <= 0.0:
			terminar_recarga()
	metiendo = maxf(0.0, metiendo - delta)

	# Ajolote: recupera vida poco a poco, hasta la mitad de la vida (REGENERA_TOPE: lo demás, con botiquines y vendas)
	var tope_lobezno := mini(vida_tope(), roundi(stats.vida_max * REGENERA_TOPE))
	if stats.regenera > 0 and vida < tope_lobezno:
		regenera_t += delta
		var cada: float = REGENERA_CADA
		if regenera_t >= cada:
			regenera_t -= cada
			curar(mini(stats.regenera, tope_lobezno - vida))

	# Lo que pide el jugador: un vector de largo 0 a 1 (el stick a medias da menos de 1)
	var pedido := Input.get_vector("izquierda", "derecha", "arriba", "abajo")
	if atrapado > 0.0:
		atrapado -= delta
		pedido = Vector2.ZERO
		velocity = Vector2.ZERO
	elif Input.is_action_just_pressed("esquivar") and esquiva_espera <= 0.0:
		esquivar(pedido)
	if combate:
		combate.paso(delta)
	if esquiva_t > 0.0:
		# Durante la esquiva va lanzado, dejando una estela; al acabar frena (y Ninja pega)
		esquiva_t -= delta
		estela_t -= delta
		if estela_t <= 0.0:
			estela_t = 0.03
			soltar_estela()
		if esquiva_t <= 0.0 and stats.ninja and ninja_t <= 0.0:
			ninja_t = NINJA_ESPERA
			golpe_ninja()
	else:
		# Acelera suave hacia la velocidad deseada, como en el juego
		# (en la lejía cuesta frenar y girar: menos agarre)
		var k := 1.0 - exp(-delta * ARRANQUE * maxf(0.08, Estados.agarre(estados)))
		var rapidez: float = stats.velocidad * (1.0 - LENTO_TERCIO * (3 - tercios_vivos()))   # más lento por cada tercio perdido
		rapidez *= Estados.frenado(estados)   # el frío de la cámara, el calambrazo del agua
		if adrenalina():
			rapidez *= 1.0 + Talentos.ADRENALINA.velocidad
		rapidez *= rapidez_dev
		rapidez *= Skins.rapidez(skin)   # (la mascota, skins.gd: un 15 % más)
		if girando():
			rapidez *= arma().get("lenta", 1.0)   # la gatling pesa: mientras dispara, anda más despacio
		velocity += (pedido * rapidez - velocity) * k
		if combate:
			velocity = combate.mover(velocity, pedido * rapidez, delta)
	# move_and_slide mueve el cuerpo y, si choca con una pared, lo hace resbalar a lo largo de ella
	move_and_slide()
	desatascar(delta, pedido)
	if pedido.length() > 0.1:
		direccion = direccion_de(pedido)

	# (las pruebas le ponen "quieto", que no está en MODOS: ni apunta ni ataca solo, y no le mueve el ratón)
	match modo:
		"asistido":
			apuntar_y_atacar()
		"libre":
			apuntar_libre()

	# El golpe cuerpo a cuerpo hace daño cuando el arma llega a su sitio, no al empezar a moverla
	if ataque_t >= 0.0:
		ataque_t += delta
		if golpe_pendiente and ataque_t >= ataque_dur * arma().momento:
			golpe_pendiente = false
			golpear(golpe_angulo)
		if ataque_t >= ataque_dur:
			ataque_t = -1.0

	animar()
	gotear()


# En una escena (la llegada a la torre): anda derecho hasta escena_meta, sin chocar con nadie, y luego se queda quieto
func andar_en_escena(delta: float) -> void:
	velocity = Vector2.ZERO
	if escena_meta != Vector2.INF:
		var falta := escena_meta - global_position
		if falta.length() > 2.0:
			velocity = falta.normalized() * escena_rapidez
			global_position += falta.limit_length(escena_rapidez * delta)
			direccion = direccion_de(falta)
		else:
			escena_meta = Vector2.INF
	animar()


var escena_rapidez := 120.0   # lo deprisa que anda en las escenas (como las élites que le escoltan)
# Johnny sin nada en las manos (6 dic, el dueño: en la llegada a la torre va desarmado, ni la fregona): el Johnny de
# PixelLab de siempre (assets/sources/conserje-48/walk), montado con py tools/superviviente.py conserje-manos
const HOJA_MANOS := preload("res://assets/sprites/conserje-manos.tres")
const PIES_MANOS := Vector2(48, 78)   # (los pies en su casilla, como los de los supervivientes)


# Con las manos vacías (la llegada a la torre): hasta volver a su hoja (volver_a_su_hoja o sostener)
func poner_sin_armas() -> void:
	partir_cintura(false)
	efectos.hide()
	sprite.sprite_frames = Skins.hoja(HOJA_MANOS, skin)
	sprite.offset = -PIES_MANOS
	sprite.play("reposo_" + direccion)


# La esquiva: sale lanzado hacia donde se mueve (o, quieto, hacia donde mira) y un momento no le hacen daño
func esquivar(pedido: Vector2) -> void:
	if combate:
		combate.al_esquivar()
	esquiva_dir = pedido.normalized() if pedido.length() > 0.1 else Vector2.from_angle(DIRS.find(direccion) * PI / 4)
	velocity = esquiva_dir * stats.velocidad * ESQUIVA_RAPIDEZ * rapidez_dev
	esquiva_t = ESQUIVA
	esquiva_espera = stats.esquiva_espera
	invulnerable = maxf(invulnerable, 0.3)
	estela_t = 0.0
	Sonido.tocar("esquiva")
	Tactil.vibracion()


# Una copia de Johnny, azulada y medio transparente, que se queda atrás y se apaga
func soltar_estela() -> void:
	var copia := Sprite2D.new()
	copia.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	copia.centered = sprite.centered
	copia.offset = sprite.offset
	copia.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# entera (sin partir por la cintura)
	var material: ShaderMaterial = sprite.material.duplicate()
	material.set_shader_parameter("parte", 0)
	material.set_shader_parameter("fuego", 0.0)   # (la estela no arde)
	copia.material = material
	copia.modulate = Color(AZUL, 0.5)
	get_parent().add_child(copia)
	copia.global_transform = sprite.global_transform
	copia.z_index = -1
	var tween := copia.create_tween()
	tween.tween_property(copia, "modulate:a", 0.0, 0.2)
	tween.tween_callback(copia.queue_free)


# Ninja: al acabar la esquiva, un barrido en círculo con el arma cuerpo a cuerpo. Los zombis que pilla mueren
# al momento; a un jefe le quita un 2 % de su vida máxima (NINJA_JEFE). Como mucho uno cada NINJA_ESPERA segundos,
# aunque esquive más (hasta el 27 oct, uno en cada esquiva y un 10 % a los jefes: 10 esquivas tumbaban a cualquiera)
func golpe_ninja() -> void:
	if Garaje.prohibido(huecos.cuerpo):   # (el garaje del reto del día, «Sin cuerpo a cuerpo»: tampoco este)
		return
	var w: Dictionary = base(huecos.cuerpo)
	var alcance: float = w.alcance * stats.alcance * stats.alcance_cuerpo + RADIO
	for zombi in get_tree().get_nodes_in_group("zombis"):
		var hacia: Vector2 = zombi.global_position - global_position
		if hacia.length() > alcance + zombi.radio or ArmasCreadas.tapado(self, global_position, zombi.global_position):
			continue   # (ni a través de las paredes)
		var dano: int = ceili(zombi.vida_max * NINJA_JEFE)
		if zombi is Zombi:
			dano = ceili(zombi.vida_max * NINJA_IMPORTANTE) if zombi.importante else zombi.vida + 1
		zombi.recibir_golpe(dano, hacia.normalized() * EMPUJE * 1.5)
	# el barrido se ve aunque no pille a nadie: un aro azul que se abre y se apaga
	var aro := Line2D.new()
	aro.width = 3.0
	aro.default_color = AZUL
	for i in 33:
		aro.add_point(Vector2.from_angle(i * TAU / 32) * alcance)
	get_parent().add_child(aro)
	aro.global_position = global_position
	aro.scale = Vector2(0.5, 0.5)
	var tween := aro.create_tween().set_parallel()
	tween.tween_property(aro, "scale", Vector2.ONE, 0.25)
	tween.tween_property(aro, "modulate:a", 0.0, 0.25)
	tween.chain().tween_callback(aro.queue_free)


# Busca el zombi más cercano que vea y, si está a tiro, le ataca (como autoAim en src/aim.js)
func apuntar_y_atacar() -> void:
	var w := arma()
	var objetivo := buscar_objetivo(w)
	if objetivo == null:
		# Sin nadie a tiro, aprovecha para recargar
		if w.tipo == "fuego":
			empezar_recarga()
		return
	var hacia: Vector2 = objetivo.global_position - global_position
	direccion = direccion_de(hacia)   # mira al zombi aunque ande hacia otro lado
	var a_tiro: bool = w.tipo == "fuego" or hacia.length() - objetivo.radio <= w.alcance
	if a_tiro:
		intentar_atacar(hacia.angle())


# La mirilla del mando (13 nov): jugando con el mando en el modo libre, mientras se empuja el stick derecho (el "ataque
# fijado", 14 nov), una mirilla como la del ratón delante de Johnny, en la dirección en que apunta. Con el stick suelto
# no sale: RT ataca hacia donde mira Johnny (apuntar_libre). Con el ratón, el móvil, el modo asistido o un menú abierto,
# escondida
func poner_mirilla_mando() -> void:
	# (al salir del juego Johnny deja el árbol antes de borrarse y la señal aún llega: sin árbol, nada que hacer)
	if not is_inside_tree():
		return
	var ver := Controles.con_mando and modo == "libre" and vivo and not con_raton and not get_tree().paused 			and not (Tactil.activo and Tactil.con_dedo)
	if ver:
		var stick := Input.get_vector("apuntar_izquierda", "apuntar_derecha", "apuntar_arriba", "apuntar_abajo")
		ver = stick.length() > 0.5 and not Input.is_action_pressed("lanzar")
	mirilla_mando.visible = ver
	if ver:
		mirilla_mando.global_position = (global_position + ultimo_apunte.normalized() * DISTANCIA_MIRILLA).round()


# Modo libre: apunta con el stick derecho (solo apunta; ataca RT) o con el ratón (y ataca con el clic o J). En el móvil, su
# joystick derecho apunta y ataca
func apuntar_libre() -> void:
	var stick := Input.get_vector("apuntar_izquierda", "apuntar_derecha", "apuntar_arriba", "apuntar_abajo")
	var apunte := Vector2.ZERO
	var ataca := Input.is_action_pressed("atacar") or (combate != null and combate.guardado > 0.0)
	# mientras se apunta un lanzable (con el gatillo o desde el botón del móvil), el stick es para él
	var lanzando := Input.is_action_pressed("lanzar") or Input.is_action_just_released("lanzar")
	if stick.length() > 0.5 and not lanzando:
		apunte = stick
		ultimo_apunte = stick
		# el stick del mando solo apunta (se ataca con RT); el joystick del móvil, que es el único botón, también ataca
		if Tactil.activo and Tactil.con_dedo:
			ataca = true
	elif con_raton:
		apunte = get_global_mouse_position() - global_position
		if apunte.length() < 1.0:
			apunte = Vector2.ZERO   # con el ratón justo encima de Johnny no hay hacia dónde
	elif ataca and Controles.con_mando:
		# RT con el stick suelto (14 nov, lo pidió el dueño): hacia donde mira Johnny (al andar, hacia donde anda; quieto,
		# hacia donde miró la última vez). Con el stick empujado, hacia la mirilla (arriba)
		apunte = Vector2.from_angle(DIRS.find(direccion) * PI / 4)
	# (no «length() < 1»: el stick va de 0 a 1 y, sin llegar al tope, Johnny no miraba hacia él ni RT atacaba, 14 nov)
	if apunte == Vector2.ZERO:
		return
	direccion = direccion_de(apunte)   # mira hacia donde apunta aunque ande hacia otro lado
	# (delante de un mueble o una puerta también se ataca: se usan con E, B en el mando o su botón en el móvil)
	if ataca:
		intentar_atacar(ayuda_apunte(apunte.angle()))


# La ayuda del modo libre: si hay un zombi a la vista casi en la línea de tiro, apunta justo a él
func ayuda_apunte(angulo: float) -> float:
	var w := arma()
	var alcance: float = w.alcance + 40.0 if w.tipo == "cuerpo" else w.alcance
	var mejor := angulo
	var margen := AYUDA_ANGULO
	for zombi in get_tree().get_nodes_in_group("zombis"):
		var hacia: Vector2 = zombi.global_position - global_position
		if hacia.length() - zombi.radio > alcance or not se_ve(zombi) or zombi.get("sentado"):
			continue
		var desvio := absf(angle_difference(angulo, hacia.angle()))
		if desvio < margen:
			margen = desvio
			mejor = hacia.angle()
	return mejor


# Ataca hacia ese ángulo si ya puede (ha pasado el hueco entre ataques y, si es de fuego, tiene bala). El lanzallamas,
# en cada paso en que se ataca con él, echa fuego. En el garaje del reto del día, el arma que hoy no vale no ataca
# (garaje.gd, la condición del día): solo el aviso
func intentar_atacar(angulo: float) -> void:
	if Garaje.prohibido(huecos[mano]):
		Garaje.avisar(self)
		return
	var w := arma()
	if w.has("arranque"):
		# la gatling: sus cañones tienen que girar "arranque" segundos seguidos antes de que salga la primera bala
		var paso := Engine.get_physics_frames()
		if paso != giro_paso:
			giro_t = giro_t + get_physics_process_delta_time() if paso - giro_paso == 1 else 0.0
			giro_paso = paso
		if giro_t < w.arranque:
			direccion = direccion_de(Vector2.from_angle(angulo))
			return
	if espera > 0.0 or not (w.tipo == "cuerpo" or lista_para_disparar()):
		return
	if combate:
		if not combate.puede():
			return
		combate.empezar(angulo)
		w = arma()   # (el golpe del combo que toca)
	direccion = direccion_de(Vector2.from_angle(angulo))
	if w.has("deposito"):
		echar_fuego(angulo, w)
		return
	espera = 1.0 / w.ritmo
	atacar(angulo)


# El lanzallamas (y el lanza ácido y el lanza rayos): la llamarada sale de la boca del tubo (llamarada.gd; si en este paso no se llama
# aquí, se apaga) y el depósito se va gastando. Sale recta, sin doblarse, por donde apunta el tubo del dibujo ("cano"
# en armas.gd), y su cono, ancho (45°), pilla al zombi aunque no esté justo en esa línea. Johnny mira hacia donde el
# tubo apunte más hacia el zombi al que apunta (si la línea de tiro pasa por uno, blanco_en_linea, como la bala) o
# hacia donde apunta (mirar_con_chorro). Si aun así el zombi queda fuera del cono (Johnny solo tiene 8 dibujos), el
# chorro se gira desde el tubo hacia él lo justo para que entre, por el borde y con un poco de margen (MARGEN_CHORRO),
# sin llegar a apuntarle de lleno. Sin sacudida ni retroceso: quieto, Johnny se queda en la postura de apuntar
# (animar). Al vaciarse el depósito, se llena solo si lleva con qué (gasolina, bidones de ácido o baterías)
func echar_fuego(angulo: float, w: Dictionary) -> void:
	var blanco := blanco_en_linea(angulo, w)
	var hacia := Vector2.INF
	# (a quemarropa, con el zombi más cerca que la boca, no: desde la boca quedaría hacia atrás)
	if blanco and (blanco.global_position - suelo_de_boca(w, direccion)).dot(Vector2.from_angle(angulo)) > blanco.radio:
		hacia = blanco.global_position
	direccion = mirar_con_chorro(angulo, w, hacia)
	var a := deg_to_rad(w.cano[direccion])
	if hacia != Vector2.INF:
		# en la pantalla, como se ve: de la boca al cuerpo del zombi, y cuánto se aparta del tubo
		var boca := suelo_de_boca(w, direccion) - Vector2(0, Llamarada.ALTURA)
		var desvio := angle_difference(a, (hacia - Vector2(0, Llamarada.ALTURA_CUERPO) - boca).angle())
		var sobra := absf(desvio) - (Llamarada.abre_de(w) - MARGEN_CHORRO)
		if sobra > 0.0:
			a += signf(desvio) * sobra
	llamarada.mantener(ante_pared(suelo_de_boca(w, direccion)), a, w)
	deposito = maxf(0.0, deposito - get_physics_process_delta_time())
	if deposito <= 0.0:
		empezar_recarga()
		avisar_arma()


# El suelo debajo de la boca del arma mirando hacia "d" (como la bala, en tiro())
func suelo_de_boca(w: Dictionary, d: String) -> Vector2:
	var boca: Vector2 = w.boca[d] * 2.0
	return global_position + Vector2(boca.x, 16.0 + boca.y + 50.0)


# Hacia dónde mira Johnny echando el chorro: la dirección cuyo tubo, en el dibujo ("cano" en armas.gd), apunte más
# hacia el zombi (de la boca a su cuerpo) o, sin zombi, hacia donde apunta (la línea de tiro), que es por donde saldrá
# el chorro. Las diagonales del dibujo van más tumbadas que 45°: mirando solo el
# ángulo, a un zombi algo más abajo que la diagonal le apuntaría con el tubo casi de lado, y así mira hacia abajo. Si
# la de antes casi vale igual (CAMBIA_CHORRO), se queda en ella: que no baile entre dos y el chorro salte de boca
func mirar_con_chorro(angulo: float, w: Dictionary, hacia: Vector2) -> String:
	var baja := Vector2(0, (Llamarada.ALTURA - Llamarada.ALTURA_CUERPO) / w.alcance)
	var desvios := {}
	var mejor := direccion
	for d in DIRS:
		var eje := Vector2.from_angle(angulo) + baja
		if hacia != Vector2.INF:
			eje = hacia - Vector2(0, Llamarada.ALTURA_CUERPO) - (suelo_de_boca(w, d) - Vector2(0, Llamarada.ALTURA))
		desvios[d] = absf(angle_difference(eje.angle(), deg_to_rad(w.cano[d])))
		if desvios[d] < desvios.get(mejor, INF):
			mejor = d
	if desvios.has(mirando_chorro) and desvios[mirando_chorro] < desvios[mejor] + CAMBIA_CHORRO:
		mejor = mirando_chorro
	mirando_chorro = mejor
	return mejor


# Un "rayo" de Johnny al zombi: si choca con algo de la capa 1 (paredes y muebles), no lo ve
func se_ve(zombi: Node2D) -> bool:
	var rayo := PhysicsRayQueryParameters2D.create(global_position, zombi.global_position, 1)
	return get_world_2d().direct_space_state.intersect_ray(rayo).is_empty()


# El zombi más cercano dentro del alcance que no quede detrás de una pared o de un mueble
func buscar_objetivo(w: Dictionary) -> Node2D:
	var alcance: float = MIRAR_CERCA if w.tipo == "cuerpo" else w.alcance
	var mejor: Node2D = null
	var mapa := get_tree().get_first_node_in_group("mapa")
	for zombi in get_tree().get_nodes_in_group("zombis"):
		var distancia: float = global_position.distance_to(zombi.global_position) - zombi.radio
		# a los de una habitación a oscuras no se les apunta
		if mapa and mapa.oculto(zombi.global_position):
			continue
		# ni a la modista quieta entre los maniquíes: hay que encontrarla (o pegarle a mano)
		if zombi.has_method("escondida") and zombi.escondida():
			continue
		# ni al público sentado del plató (presentador.gd): se le dispara solo a propósito
		if zombi.get("sentado"):
			continue
		if distancia >= alcance or not se_ve(zombi):
			continue
		mejor = zombi
		alcance = distancia
	return mejor


func atacar(angulo: float) -> void:
	var w := arma()
	ataque_t = 0.0
	var nombre := "ataque_" + direccion
	# Golpea mientras anda: si la hoja del arma trae ese golpe dibujado entero, con las piernas andando
	# (tools/golpe_andando.py: lo traen las cinco armas de golpe), se usa ese y no hace falta partirlo por la cintura
	if w.tipo == "cuerpo" and velocity.length() > 20.0 and sprite.sprite_frames.has_animation("ataqueandando_" + direccion):
		nombre = "ataqueandando_" + direccion
	var largo_anim := sprite.sprite_frames.get_frame_count(nombre) / sprite.sprite_frames.get_animation_speed(nombre)
	if w.tipo == "cuerpo":
		# La animación del golpe dura medio segundo como mucho (la motosierra, su "golpe_dura": se ve subir), y nunca
		# más que el hueco entre golpes
		ataque_dur = minf(w.get("golpe_dura", 0.5), 0.95 / w.ritmo)
		Sonido.tocar("barrido")
		golpe_pendiente = true
		golpe_angulo = angulo
	else:
		disparar(angulo)
		# La bala ya ha salido: la animación solo acompaña, y nunca dura más que el hueco entre disparos
		ataque_dur = minf(largo_anim, 0.95 / w.ritmo)
	var ritmo_anim := largo_anim / ataque_dur
	if w.tipo == "fuego" and velocity.length() > 20.0:
		# Disparando mientras anda: sigue andando y los efectos del disparo se pintan encima (si su hoja no los
		# tiene, sigue andando sin gesto y sin retroceso)
		ataque_t = -1.0   # las piernas siguen con la animación de andar
		if efectos.sprite_frames.has_animation("efectos_" + direccion):
			efectos.speed_scale = ritmo_anim
			efectos.play("efectos_" + direccion)
			efectos.set_frame_and_progress(0, 0.0)
			efectos.show()
			# como andando no se ve el retroceso de los brazos, el disparo empuja a Johnny entero hacia atrás (la
			# gatling no: con tantas balas, iría dando tirones)
			if not w.get("sin_patada", false):
				patada = -Vector2.from_angle(angulo) * PATADA * (1.6 if w.get("perdigones", 1) > 1 else 1.0)
				patada_t = 0.0
	else:
		if sprite.animation.begins_with("andar"):
			# Si golpea andando, las piernas siguen el paso desde donde iba (animar() las enseña)
			piernas.play(sprite.animation)
			piernas.set_frame_and_progress(sprite.frame, sprite.frame_progress)
		sprite.speed_scale = ritmo_anim
		sprite.play(nombre)
		sprite.set_frame_and_progress(0, 0.0)


# Golpe cuerpo a cuerpo: pega a todos los zombis que estén dentro del abanico (meleeHit en el juego). Con una Épica,
# el golpe de gracia: cada Armas.TRUCO.gracia golpes que dan, ese es crítico seguro para todos los que pilla, con un
# destello morado
func golpear(angulo: float) -> void:
	var w := arma()
	var mitad := deg_to_rad(w.arco) / 2.0
	var tocados := 0
	var fuerte := false   # algún golpe crítico o que mata (el parón dura más)
	var de_gracia: bool = w.calidad >= Armas.EPICA and gracia >= Armas.TRUCO.gracia - 1
	Tajo.lanzar(self, angulo, w)   # (el golpe de un arma mejorada deja su estela del color de la calidad)
	for zombi in get_tree().get_nodes_in_group("zombis"):
		var hacia: Vector2 = zombi.global_position - global_position
		var distancia := hacia.length()
		if distancia - zombi.radio > w.alcance or ArmasCreadas.tapado(self, global_position, zombi.global_position):
			continue   # (ni a través de las paredes)
		# angle_difference da lo que hay que girar de un ángulo al otro (de -180° a 180°)
		var desvio := absf(angle_difference(angulo, hacia.angle()))
		if desvio <= mitad + 0.2 or distancia < zombi.radio + 12.0:
			var dano := con_critico(w.dano, de_gracia)
			Zombi.critico = dano > roundi(w.dano)   # (su número sale en amarillo)
			var sentencia := combate != null and combate.antes_de_dar(zombi, dano)
			zombi.recibir_golpe(dano, hacia.normalized() * EMPUJE * w.empuje)
			if combate:
				combate.despues_de_dar(zombi, sentencia)
				fuerte = fuerte or combate.lanza()
			var vida = zombi.get("vida")
			if Zombi.critico or (vida != null and vida <= 0):
				fuerte = true
			Zombi.critico = false
			tocados += 1
			if de_gracia:
				Particulas.anillo(get_parent(), zombi.global_position + Vector2(0, -20), zombi.radio + 10.0, Armas.color(Armas.EPICA), 0.3)
	# los hilos de la modista (hilo_modista.gd): el golpe los corta
	for hilo in get_tree().get_nodes_in_group("hilos"):
		hilo.cortar_golpe(global_position, angulo, w.alcance, mitad)
	if tocados > 0 and w.calidad >= Armas.EPICA:
		gracia = 0 if de_gracia else gracia + 1
		if de_gracia:
			Temblor.temblar(4.0)
	if tocados > 0:
		Sonido.tocar("porrazo")
		# el parón del golpe: más largo cuanto más pesa el arma ("parada" en armas.gd), si es crítico o mata, y mucho más
		# el golpe de gracia; y el temblor (como en el JS): más fuerte cuantos más pilla
		Temblor.parar(PARADA_GRACIA if de_gracia else w.get("parada", 0.05) + (PARADA_FUERTE if fuerte else 0.0))
		Temblor.temblar(3.0 + tocados)


# Pegado a una pared (o a un mueble), la boca del arma queda al otro lado: la bala nacería ya pasada la pared y la
# atravesaría. Si entre Johnny y "punto" hay algo de la capa 1, devuelve el sitio justo delante de ese choque, y la bala
# (o la granada, el chorro...) sale de ahí y da en la pared
func ante_pared(punto: Vector2) -> Vector2:
	var rayo := PhysicsRayQueryParameters2D.create(global_position, punto, 1)
	var pared := get_world_2d().direct_space_state.intersect_ray(rayo)
	if pared.is_empty():
		return punto
	return pared.position - global_position.direction_to(punto) * 2.0


# De dónde sale la bala y hacia dónde va: [salida, ángulo]. Sale de la boca del arma, como se ve en el dibujo (en
# píxeles del dibujo desde los pies, x2 para pasar a unidades; los pies van 16 unidades por debajo del centro de
# Johnny). La bala de verdad va 50 más abajo, a ras de suelo, y se dibuja 50 más arriba (ver bala.gd): así sale de la
# boca y choca con lo que hay a la altura de los pies. Si la línea de tiro (desde el centro de Johnny) pasa por un
# zombi, la bala va derecha de la boca a él: paralela a esa línea, con la boca lejos del centro pasaría por el lado.
# Las armas creadas a distancia (las gotas y las chispas) van como siempre, paralelas
func tiro(angulo: float, w: Dictionary, hacia: String) -> Array:
	var boca: Vector2 = w.boca[hacia] * 2.0
	var salida := ante_pared(global_position + Vector2(boca.x, 16.0 + boca.y + 50.0))
	var blanco := blanco_en_linea(angulo, w)
	if blanco == null or w.has("efecto"):
		return [salida, angulo]
	if (blanco.global_position - salida).dot(Vector2.from_angle(angulo)) > blanco.radio:
		return [salida, (blanco.global_position - salida).angle()]
	# A quemarropa (el zombi está más cerca que la boca): sale de Johnny, porque de la boca nacería detrás del zombi
	return [global_position, (blanco.global_position - global_position).angle()]


# El zombi al que apunta la línea de tiro: el más cercano, a tiro y a la vista, cuyo círculo de acierto (el de
# bala.gd: su radio, el de la bala y 3 de margen) cruza la línea que sale del centro de Johnny
func blanco_en_linea(angulo: float, w: Dictionary) -> Node2D:
	var u := Vector2.from_angle(angulo)
	var radio_bala := 3.0 if w.get("perdigones", 1) > 1 else 4.0
	var mejor: Node2D = null
	var cerca := INF
	for zombi in get_tree().get_nodes_in_group("zombis"):
		var hacia: Vector2 = zombi.global_position - global_position
		var delante := hacia.dot(u)
		if delante <= 0.0 or delante >= cerca or hacia.length() - zombi.radio > w.alcance:
			continue
		if absf(hacia.cross(u)) > zombi.radio + radio_bala + 3.0 or not se_ve(zombi):
			continue
		mejor = zombi
		cerca = delante
	return mejor


# Saca la bala (o los perdigones) por la boca del arma, como se ve en el dibujo, hacia el zombi al que apunta
func disparar(angulo: float) -> void:
	var w := arma()
	if not pistola_sin_fin():
		balas -= 1
	disparos += 1
	var seguro: bool = stats.mirilla and disparos % 6 == 0   # Mirilla: uno de cada 6 disparos, crítico seguro
	var t := tiro(angulo, w, direccion)
	var salida: Vector2 = t[0]
	angulo = t[1]
	if w.has("efecto"):
		# las armas creadas a distancia: gotas de fuego o ácido, o chispas (armas_creadas.gd)
		ArmasCreadas.disparar(self, angulo, w, salida)
		oir_disparo()
		if balas <= 0:
			empezar_recarga()
		avisar_arma()
		return
	if w.get("granada", false):
		# el lanzagranadas: una granada de 40 mm que revienta al tocar algo (granada_40.gd), con la onda de la de mano
		var g := Granada40.new()
		g.velocidad = Vector2.from_angle(angulo + (randf() - 0.5) * w.temblor) * w.velocidad
		g.dano_zombis = con_critico(w.dano, seguro)
		g.radio = Lanzables.GRANADA.radio
		g.vida = w.alcance / w.velocidad
		get_parent().add_child(g)
		g.global_position = salida
		Sonido.tocar("lanzagranadas")
		Fogonazo.soltar(get_parent(), w.get("fogonazo", huecos[mano]), salida - Vector2(0, 50), angulo,
			salida.y if sin(angulo) < -0.3 else maxf(salida.y, global_position.y + 2.0))
		Temblor.temblar(5.0)
		Luz.destello(self, salida - Vector2(0, 50), 170.0, 0.12)
		oir_disparo()
		if balas <= 0:
			empezar_recarga()
		avisar_arma()
		return
	for i in w.perdigones:
		var desvio := 0.0
		if w.perdigones > 1:
			desvio = (float(i) / (w.perdigones - 1) - 0.5) * w.abertura   # abiertos en abanico
		desvio += (randf() - 0.5) * w.temblor
		var rapidez: float = w.velocidad * (randf_range(0.9, 1.1) if w.temblor > 0.0 else 1.0)
		var bala := BALA.instantiate()
		bala.velocidad = Vector2.from_angle(angulo + desvio) * rapidez
		bala.dano = con_critico(w.dano, seguro)
		bala.empuje = w.empuje
		bala.radio = 3.0 if w.perdigones > 1 else 4.0
		bala.critico = bala.dano > roundi(w.dano)
		bala.atraviesa = Armas.TRUCO.atraviesa if w.calidad >= Armas.EPICA else 0   # (el truco de la Épica)
		bala.calidad = w.calidad
		bala.vida = w.alcance / w.velocidad
		get_parent().add_child(bala)
		bala.global_position = salida
	var mapa := get_tree().get_first_node_in_group("mapa")
	Sonido.tocar("escopeta" if w.perdigones > 1 else "pistola_" + (mapa.acustica_en(global_position) if mapa else "seca"))
	soltar_casquillo(angulo, w.perdigones > 1)
	# El fogonazo de pixelfx (fogonazo.gd), donde se ve la boca: se ordena como las balas, pero hacia los lados y hacia
	# abajo, siempre delante de Johnny
	var orden := salida.y if sin(angulo) < -0.3 else maxf(salida.y, global_position.y + 2.0)
	Fogonazo.soltar(get_parent(), w.get("fogonazo", huecos[mano]), salida - Vector2(0, 50), angulo, orden)
	if w.perdigones > 1:
		Temblor.temblar(4.0)   # la escopeta da un buen golpe
	# El fogonazo alumbra un instante alrededor (más con la escopeta)
	Luz.destello(self, salida - Vector2(0, 50), 170.0 if w.perdigones > 1 else 120.0, 0.12 if w.perdigones > 1 else 0.08)
	oir_disparo()
	if balas <= 0:
		empezar_recarga()
	avisar_arma()


# El casquillo sale despedido por la derecha del arma, salta, rebota y se queda en el suelo un buen rato
# (los de la escopeta, rojos y más gordos)
func soltar_casquillo(angulo: float, cartucho: bool) -> void:
	var mapa := get_tree().get_first_node_in_group("mapa")
	var suelo: Node = mapa.cosas if mapa and "cosas" in mapa else get_parent()
	var lado := Vector2.from_angle(angulo + PI / 2.0 + randf_range(-0.4, 0.4))
	var v := lado * randf_range(70.0, 120.0) - Vector2.from_angle(angulo) * randf_range(10.0, 40.0)
	var color := Color("#c0392b") if cartucho else Color("#e8b84a")
	var marca := Color("#8e2a20") if cartucho else Color("#b8892e")
	Particulas.volar(self, global_position + Vector2(0, 14), 40.0, Vector2(v.x, v.y * 0.6), randf_range(110.0, 160.0),
		color, 4.0, suelo, marca, Vector2(6, 4) if cartucho else Vector2(4, 2), false, false, 2, "Casquillos")   # no-tr (nombre de nodo)


# El disparo se oye: despierta a los zombis dormidos que haya cerca. Dentro de un apartamento, a todos los de todas sus
# habitaciones, que van a por Johnny (9 nov, lo pidió el dueño: las armas a distancia y las especiales alertan a todo el piso)
func oir_disparo() -> void:
	var todos := en_apartamento()
	for zombi in get_tree().get_nodes_in_group("zombis"):
		if zombi.has_method("oir_disparo"):
			zombi.oir_disparo(global_position, todos)


func en_apartamento() -> bool:
	var mapa := get_tree().get_first_node_in_group("mapa")
	return mapa != null and mapa.sitio.get("tipo", "") == "apartamento"


# Antes de disparar: ¿hay bala en el cargador (o fuego en el depósito)? Si no, recarga. La escopeta puede disparar
# a mitad de recarga (con lo que lleve metido); las demás, no
# ¿Están girando los cañones de la gatling? (se ha pedido disparar con ella en este paso de física o en el de antes)
func girando() -> bool:
	return Engine.get_physics_frames() - giro_paso <= 1 and arma().has("arranque")


func lista_para_disparar() -> bool:
	if metiendo > 0.0:
		return false   # (las balas aún están entrando en el HUD)
	if recargando > 0.0:
		if not arma().cartucho or balas <= 0:
			return false
		recargando = 0.0   # dispara y deja de meter cartuchos
	if cargado() > 0.0:
		return true
	if reserva() > 0:
		empezar_recarga()
		return false
	# sin balas (o sin con qué llenar el depósito): a la fregona (o la que lleve)
	sin_municion_aviso()
	sostener("cuerpo")
	sin_balas_sola = true
	return false


# Lo que le queda en el arma de fuego (las balas del cargador o, en las de depósito, sus segundos)
func cargado() -> float:
	return deposito if Armas.datos(huecos.fuego).has("deposito") else float(balas)


# Lo que tiene para volver a llenarla: la munición de su tipo (las balas de reserva, o las gasolinas, los bidones de
# ácido o las baterías de la mochila; en la sala de pruebas, sin fin)
func reserva() -> int:
	return 99 if municion_sin_fin else cuanta(Armas.municion(huecos.fuego))


# Cuánta lleva de un tipo de munición (Armas.MUNICION): la gasolina, el bidón de ácido y la batería, los de la mochila
# de la partida
func cuanta(tipo: String) -> int:
	if tipo in Objetos.NOMBRES:
		var partida := get_tree().current_scene
		return partida.mochila.count(tipo) if "mochila" in partida else 0
	return municion.get(tipo, 0)


# Los huecos de munición llenos: [[tipo, cuánta], ...], cada tipo en tantos huecos como le hagan falta (en cada uno
# caben los "hueco" de Armas.MUNICION), en el orden de Armas.MUNICION
func huecos_municion() -> Array:
	var lista := []
	for tipo in Armas.MUNICION:
		var n := cuanta(tipo)
		var cabe: int = Armas.MUNICION[tipo].hueco
		while n > 0:
			lista.append([tipo, mini(n, cabe)])
			n -= cabe
	return lista


# Cuánta más le cabe de ese tipo: lo que falta para llenar sus huecos y lo que cabe en los libres
func sitio(tipo: String) -> int:
	var otros := huecos_municion().filter(func(h): return h[0] != tipo).size()
	return maxi(0, (Armas.HUECOS_MUNICION - otros) * Armas.MUNICION[tipo].hueco - cuanta(tipo))


# Mete munición de ese tipo (la que quepa) y devuelve cuánta ha metido. La gasolina, los bidones de ácido y las
# baterías no: se cogen del suelo como los demás objetos (partida.soltar_objeto)
func meter_municion(tipo: String, cuanto: int) -> int:
	var mete := mini(cuanto, sitio(tipo))
	if mete > 0:
		municion[tipo] = municion.get(tipo, 0) + mete
	return mete


# El aviso de que no le queda con qué disparar («¡Sin balas!», «¡Sin cartuchos!», «¡Sin gasolina!»...)
func sin_municion_aviso() -> void:
	var texto: String = Armas.municion_sin(Armas.municion(huecos.fuego))
	Zombi.texto_flotante(get_parent(), global_position + Vector2(-50, -70), texto, Color("#ff9f1c"), 18)
	Sonido.tocar("click")


# El sello de la directora de Recursos Humanos (cae_encima.gd): «¡DESPEDIDO!», y "segundos" sin poder usar el arma de
# fuego (sostener() y cambiar_mano() no le dejan sacarla): solo la de cuerpo a cuerpo
func despedir(segundos: float) -> void:
	despedido_t = maxf(despedido_t, segundos)
	Zombi.texto_flotante(get_parent(), global_position + Vector2(-60, -100), Idioma.t("¡DESPEDIDO!"), Color("#ff5d73"), 26,
		false, 1.2)
	if mano == "fuego":
		sostener("cuerpo")


# Ha cogido munición (una caja; o del suelo, una gasolina, un bidón de ácido o una batería). Si es de la que gasta su arma de fuego
# y se había pasado sola a la de cuerpo a cuerpo por quedarse sin, vuelve a sacarla; y si la tiene vacía, la recarga
func coger_municion(tipo: String) -> void:
	if Armas.municion(huecos.fuego) != tipo:
		return
	if sin_balas_sola:
		sostener("fuego")
	if mano == "fuego" and cargado() <= 0.0:
		empezar_recarga()
	avisar_arma()


# Empieza a recargar, si hace falta y le queda munición de reserva. Las que se llenan con un objeto de la mochila (su
# "relleno"), solo vacías (con la R a medias no se tira media gasolina ni media batería) y si llevan con qué llenarlas
func empezar_recarga() -> void:
	var w := arma()
	if w.tipo != "fuego" or recargando > 0.0 or pistola_sin_fin():
		return
	if w.has("relleno"):
		if cargado() > 0.0 or reserva() <= 0:
			return
	elif balas >= w.cargador or reserva() <= 0:
		return
	recargando = w.recarga
	Sonido.tocar("recargar")
	avisar_arma()


# Mete el cargador entero o, en la escopeta, un cartucho (y sigue con el siguiente). Las que se llenan con un objeto
# de la mochila gastan uno (una gasolina, un bidón de ácido o una batería) y se llenan enteras: el depósito o el cargador
func terminar_recarga() -> void:
	var w := arma()
	recargando = 0.0
	var tipo := Armas.municion(huecos.fuego)
	if w.has("relleno"):
		if reserva() <= 0:   # (lo ha tirado desde el inventario mientras tanto)
			avisar_arma()
			return
		if not municion_sin_fin:
			var mochila: Array = get_tree().current_scene.mochila
			mochila.remove_at(mochila.rfind(tipo))
		if w.has("deposito"):
			deposito = w.deposito
		else:
			meter(w.cargador - balas)
			balas = w.cargador
		Sonido.tocar("recargado")
		avisar_arma()
		return
	Sonido.tocar("cartucho" if w.cartucho else "recargado")
	var mete: int = mini(1 if w.cartucho else w.cargador - balas, reserva())
	if not w.cartucho:   # (la escopeta, cartucho a cartucho, puede disparar a mitad de recarga)
		meter(mete)
	balas += mete
	if not municion_sin_fin:
		municion[tipo] = municion.get(tipo, 0) - mete
		if municion[tipo] <= 0:
			municion.erase(tipo)
	if w.cartucho and balas < w.cargador and reserva() > 0:
		recargando = w.recarga
	avisar_arma()


# Lo que tardan "n" balas en entrar en el HUD (ui/hud.gd usa paso_meter para que vayan a la vez)
func meter(n: int) -> void:
	if n > 0:
		metiendo = paso_meter(n) * (n - 1) + METER_DURA


static func paso_meter(n: int) -> float:
	return minf(METER_PASO, METER_TOPE / maxf(n - 1, 1))


# El arma de fuego para la que es una caja de munición: la que saca con Q o, si se llena con un objeto de la mochila
# (el lanzallamas, el lanza ácido y el lanza rayos no gastan balas), la de repuesto. "" si ninguna gasta balas o
# ya no le cabe ninguna de las suyas (la caja se queda en el suelo). Con la de la mano llena, la de repuesto
func arma_de_caja() -> String:
	var partida := get_tree().current_scene
	var de_repuesto: String = partida.repuesto("fuego") if partida.has_method("repuesto") else ""
	for id in [huecos.fuego, de_repuesto]:
		if id != "" and not Armas.datos(id).has("relleno") and sitio(Armas.municion(id)) > 0:
			return id
	return ""


# ¿Le cabe más munición? (para que la caja de munición vaya hacia él)
func quiere_municion() -> bool:
	return arma_de_caja() != ""


# Recoge una caja de munición: un cargador más del arma de arma_de_caja (lo que quepa). Si se había pasado sola a la
# de cuerpo a cuerpo por quedarse sin balas, vuelve a sacar la de fuego
func sumar_municion() -> void:
	var id := arma_de_caja()
	if id == "":
		return
	var tipo := Armas.municion(id)
	# con la skin del presentador (skins.gd), un 30 % más (redondeando hacia arriba)
	meter_municion(tipo, ceili(Armas.datos(id).cargador * RESERVA_CAJA * Skins.municion(skin) - 0.0001))
	coger_municion(tipo)


# Coge un arma (teclas 1 a 6, la tienda, el inventario o el baúl): va a su hueco y se la pone en la mano. Si es
# de fuego, con lo que le quedaba en el cargador al dejarla (las de depósito, lo que les quedaba en él) o, si es
# nueva, con el cargador lleno y RESERVA_INICIO cargadores de su munición (los que quepan; las que se llenan con un
# objeto de la mochila, solo llenas: la gasolina, el ácido o las baterías se buscan)
func coger(id: String) -> void:
	var w := base(id)   # (con su calidad: el cargador o el depósito, del tamaño de la suya)
	if w.tipo == "fuego":
		var vieja: String = huecos.fuego
		if vieja != "":
			cargadores[vieja] = deposito if Armas.datos(vieja).has("deposito") else balas
		balas = w.cargador
		deposito = w.get("deposito", 0.0)
		if cargadores.has(id):
			if w.has("deposito"):
				deposito = minf(cargadores[id], w.deposito)
			else:
				balas = mini(cargadores[id], w.cargador)
			cargadores.erase(id)
		elif not w.has("relleno"):
			meter_municion(Armas.municion(id), Armas.datos(id).cargador * RESERVA_INICIO)
	huecos[w.tipo] = id
	sostener(w.tipo)


# Deja el hueco de fuego vacío (la pistola, al baúl, sin otra arma a distancia que la sustituya): en la mano, la de cuerpo a cuerpo
func vaciar_fuego() -> void:
	huecos.fuego = ""
	balas = 0
	deposito = 0.0
	sostener("cuerpo")


# Cambia a la otra arma (Q, rueda del ratón o botón Y)
func cambiar_mano() -> void:
	if huecos.fuego == "":   # (sin arma a distancia no hay a qué cambiar)
		return
	if despedido_t > 0.0 and mano == "cuerpo":   # despedido (despedir()): el arma de fuego, todavía no
		Zombi.texto_flotante(get_parent(), global_position + Vector2(-50, -70), Idioma.t("¡DESPEDIDO!"), Color("#ff5d73"), 18)
		Sonido.tocar("click")
		return
	# a la de fuego sin balas (o sin con qué llenar el depósito) no se cambia
	if mano == "cuerpo" and cargado() <= 0.0 and reserva() <= 0:
		sin_municion_aviso()
		return
	sostener("fuego" if mano == "cuerpo" else "cuerpo")
	Sonido.tocar("cambiar")
	espera = maxf(espera, CAMBIO)   # un instante para cambiar de arma


# El fogonazo del arma de fuego que lleva y la chispa de las balas, preparados para que el primer disparo no pare el
# juego (fogonazo.gd y chispa.gd)
func preparar_fogonazo() -> void:
	if is_inside_tree():
		Fogonazo.precalentar(get_parent(), Armas.datos(huecos.get("fuego", "")).get("fogonazo", huecos.get("fuego", "")))
		Chispa.precalentar(get_parent())
		if stats.resucitar and not resucitado:   # el desfibrilador (M55), para que no pare el juego al caer
			EfectoSuelo.precalentar(get_parent(), "desfibrilador")
		# (y el de las mutaciones, que también sale al llenar la barra del mutágeno: partida.llenar_mutageno)
		EfectoSuelo.precalentar(get_parent(), "mutar")


# Se pone en la mano el arma de ese hueco: lo que estaba haciendo con la otra se corta
func sostener(hueco: String) -> void:
	if despedido_t > 0.0:
		hueco = "cuerpo"   # despedido (despedir()): solo la de cuerpo a cuerpo
	mano = "cuerpo" if huecos[hueco] == "" else hueco   # (el hueco de fuego vacío no se puede poner en la mano)
	preparar_fogonazo()
	sin_balas_sola = false
	recargando = 0.0
	ataque_t = -1.0
	golpe_pendiente = false
	efectos.hide()
	var w := arma()
	# Cada arma tiene su hoja de Johnny (y cada skin la suya); los pies van en el mismo sitio aunque sea más alta
	partir_cintura(false)
	var hoja := Skins.hoja(w.hoja, skin)
	sprite.sprite_frames = hoja
	efectos.sprite_frames = hoja
	piernas.sprite_frames = hoja
	poner_mascara_piernas(w)
	sprite.offset = -w.pies
	efectos.offset = -w.pies
	piernas.offset = -w.pies
	sprite.speed_scale = 1.0
	sprite.play("reposo_" + direccion)
	avisar_arma()


# Le cuenta a la pantalla qué arma lleva, cuántas balas le quedan y cuál es la otra
func avisar_arma() -> void:
	var w := arma()
	var texto: String = Objetos.nombre(huecos[mano])
	if w.has("deposito"):
		texto += "   %d s · %s x%d" % [ceili(deposito), Idioma.minusculas(Objetos.nombre(w.relleno)), reserva()]
	elif w.tipo == "fuego":
		texto += "   %d/%d" % [balas, w.cargador]
		if w.has("relleno"):   # el lanza rayos: cuántas baterías le quedan
			texto += " · %s x%d" % [Idioma.minusculas(Objetos.nombre(w.relleno)), reserva()]
		if recargando > 0.0:
			texto += "   " + Idioma.t("recargando…")
	var otra: String = huecos["fuego" if mano == "cuerpo" else "cuerpo"]
	if otra != "":
		texto += "\n[Q] " + Objetos.nombre(otra)
	arma_cambiada.emit(texto)


func animar() -> void:
	var rapidez := velocity.length()
	# Mientras dura el ataque se deja su animación (se puso al empezarlo). Si es un golpe y va andando, el
	# cuerpo da el golpe y las piernas siguen andando debajo, para que no parezca que flota
	if ataque_t >= 0.0:
		# (con el golpe dibujado entero andando, no se parte: ver acompasar_golpe)
		var partir: bool = rapidez > 20.0 and arma().tipo == "cuerpo" and not acompasar_golpe(rapidez)
		partir_cintura(partir)
		if partir:
			var p := paso()
			var andar: String = "andar_" + p[0]
			if piernas.animation != andar:
				var fotograma := piernas.frame
				piernas.play(andar)
				piernas.set_frame_and_progress(fotograma % piernas.sprite_frames.get_frame_count(andar), 0.0)
			piernas.speed_scale = ritmo_andar(piernas, rapidez) * p[1]
		return
	if piernas.visible:
		# Acaba un golpe dado andando: sigue con el paso por donde iban las piernas
		partir_cintura(false)
		if rapidez > 20.0:
			var andar := "andar_" + direccion
			sprite.play(andar)
			sprite.set_frame_and_progress(piernas.frame % sprite.sprite_frames.get_frame_count(andar), piernas.frame_progress)
	if rapidez > 20.0:
		cambiar_animacion("andar_" + direccion)
		# Entero no puede girar las piernas: si va de espaldas a donde mira, el paso va marcha atrás
		sprite.speed_scale = ritmo_andar(sprite, rapidez) * paso()[1]
	else:
		# quieto echando fuego con el lanzallamas: en la postura de apuntar, sin respirar
		cambiar_animacion(("quieto_" if llamarada.pedida else "reposo_") + direccion)
		sprite.speed_scale = 1.0


# Mientras golpea con un arma que trae el golpe andando dibujado entero ("ataqueandando_<dirección>"): si echa a andar a
# mitad del golpe de pie, o se para a mitad del golpe andando, cambia de uno a otro por donde iba, para que no dé el
# golpe andando con las piernas quietas ni al revés. Dice si la hoja tiene ese golpe (y entonces no se parte por la cintura)
func acompasar_golpe(rapidez: float) -> bool:
	var hacia := String(sprite.animation).get_slice("_", 1)
	var hoja := sprite.sprite_frames
	if arma().tipo != "cuerpo" or not hoja.has_animation("ataqueandando_" + hacia) or not hoja.has_animation("ataque_" + hacia):
		return false
	var toca := ("ataqueandando_" if rapidez > 20.0 else "ataque_") + hacia
	if sprite.animation != toca:
		var dibujos := hoja.get_frame_count(toca)
		var por_donde := clampf(ataque_t / ataque_dur, 0.0, 0.999) * dibujos
		sprite.play(toca)
		sprite.speed_scale = dibujos / hoja.get_animation_speed(toca) / ataque_dur
		sprite.set_frame_and_progress(int(por_donde), por_donde - int(por_donde))
	return true


# El lanza ácido gotea por la boquilla (goteo.gd) mientras lo lleva en la mano de pie, sin echar el chorro y con
# ácido en el depósito: se le dice dónde está el labio de la boquilla en el dibujo de ahora (las "puntas" de su hoja,
# que solo tiene las del reposo). Andando o echando el chorro no se le dice, y la gota se suelta
func gotear() -> void:
	# La motosierra: de la punta de la espada, manchada de sangre, cae una gota de vez en cuando mientras no golpea
	# (quieto o andando; la punta es la del dibujo quieto: al andar se mueve un píxel arriba o abajo, no se nota)
	var w := Armas.datos(huecos[mano])
	if w.get("sangra", false):
		if ataque_t < 0.0:
			goteo.gotear(sprite.global_position + w.punta[direccion] * 2.0, direccion, true)
		return
	var puntas: Dictionary = sprite.sprite_frames.get_meta("puntas", {})
	var dibujo := String(sprite.animation)
	if deposito <= 0.0 or llamarada.pedida or not puntas.has(dibujo) or Armas.datos(huecos[mano]).get("efecto", "") != "acido":
		return
	var p: Array = puntas[dibujo]
	goteo.gotear(sprite.global_position + p[sprite.frame % p.size()] * 2.0, direccion)


# El paso va según lo que avanza de verdad: más despacio al arrancar y al frenar.
# Cada dirección tiene su número de fotogramas; la hoja los pone a su velocidad (12 por segundo)
func ritmo_andar(dibujo: AnimatedSprite2D, rapidez: float) -> float:
	var fotogramas := dibujo.sprite_frames.get_frame_count(dibujo.animation)
	var fps := dibujo.sprite_frames.get_animation_speed(dibujo.animation)
	var hacia := String(dibujo.animation).trim_prefix("andar_")
	return (rapidez / PASO.get(hacia, 84.0) * fotogramas) / fps


# Hacia dónde dan el paso las piernas y si van hacia delante (1) o marcha atrás (-1). Johnny puede mirar a un
# zombi y andar hacia otro lado: si anda más o menos hacia donde mira, las piernas van hacia donde anda; si
# anda de espaldas, son las de mirar al frente pero hacia atrás (como quien recula); de lado, las de mirar al frente
func paso() -> Array:
	var mira := Vector2.from_angle(DIRS.find(direccion) * PI / 4)
	var giro := rad_to_deg(absf(mira.angle_to(velocity)))
	if giro < 67.5:
		return [direccion_de(velocity), 1.0]
	if giro > 112.5:
		return [direccion_de(-velocity), -1.0]
	return [direccion, 1.0]


# Tropieza y se cae (las mancuernas del gimnasio del Gymbro: peligros/tropiezos.gd): se queda tirado "segundos",
# sin andar, atacar ni rodar, y luego se levanta. No quita vida (lo malo es lo que pase mientras). Rodando no se
# tropieza, ni recién levantado. Devuelve si se ha caído
func caer(segundos: float) -> bool:
	if not vivo or esquiva_t > 0.0 or caido_t > 0.0 or levantado_t > 0.0 or Skins.firme(skin):   # (el antidisturbios, no)
		return false
	var iba := velocity
	quedarse_quieto()
	velocity = iba * 0.4   # resbala un poco al caer
	efectos.hide()
	partir_cintura(false)
	# los dibujos de caerse (sin el arma: la suelta al caer), mirando hacia donde miraba
	sprite.sprite_frames = Skins.hoja(HOJA_CAIDA, skin)
	sprite.offset = -PIES_CAIDA
	sprite.speed_scale = 1.0
	sprite.play("caer_" + direccion)
	caido_t = segundos
	caido_max = segundos
	Sonido.tocar("golpe")
	Temblor.temblar(6.0)
	Tactil.vibracion()
	return true


# Al empezar tras una derrota (partida.despertar): ya tumbado en el suelo, como dormido, y se levanta al cabo de
# "segundos" (los dibujos del tropezón, sin golpe ni estrellitas)
func despertar(segundos: float) -> void:
	quedarse_quieto()
	efectos.hide()
	partir_cintura(false)
	sprite.sprite_frames = Skins.hoja(HOJA_CAIDA, skin)
	sprite.offset = -PIES_CAIDA
	sprite.speed_scale = 1.0
	sprite.animation = "caer_" + direccion
	sprite.frame = sprite.sprite_frames.get_frame_count(sprite.animation) - 1
	sprite.pause()
	caido_t = segundos
	caido_max = segundos + CAIDA   # (la sombra ya empieza larga)
	dormido = true


# En el suelo: se cae (y se queda en el último dibujo, tumbado), le dan vueltas unas estrellitas y, al final, se
# levanta (sus dibujos de levantarse) y vuelve a su hoja de siempre
func seguir_caido(delta: float) -> void:
	caido_t -= delta
	velocity *= exp(-delta * 7.0)
	move_and_slide()
	tumbar(clampf(minf(caido_max - caido_t, caido_t) / CAIDA, 0.0, 1.0))
	if caido_t <= LEVANTARSE and sprite.animation != "levantarse_" + direccion:
		sprite.play("levantarse_" + direccion)
	actualizar_estrellas()
	if caido_t <= 0.0:
		caido_t = 0.0
		dormido = false
		levantado_t = LEVANTADO
		tumbar(0.0)
		volver_a_su_hoja()
		actualizar_estrellas()


# Tras el tropezón, la hoja del arma que lleva (y su skin), de pie
func volver_a_su_hoja() -> void:
	var w := arma()
	sprite.sprite_frames = Skins.hoja(w.hoja, skin)
	sprite.offset = -w.pies
	sprite.play("reposo_" + direccion)


# Lo tumbado que está (0, de pie; 1, en el suelo): la sombra se alarga
func tumbar(k: float) -> void:
	$Sombra.ancho = lerpf(sombra_ancho, sombra_ancho * 1.9, k)
	$Sombra.queue_redraw()


# Las estrellitas (y los pajaritos) que dan vueltas sobre la cabeza mientras está en el suelo: el efecto
# "estrellitas" de pixelfx (efecto_suelo.gd), que se enseña encima de la cabeza o se esconde
func actualizar_estrellas() -> void:
	estrellas.visible = vivo and not dormido and caido_t > LEVANTARSE and caido_max - caido_t >= CAIDA * 2.0
	if estrellas.visible:
		estrellas.position = ((CABEZA_TUMBADO[direccion] + Vector2(0, -12)) / 2.0).round() * 2.0


# Parte a Johnny por la cintura (golpe arriba, piernas de andar abajo) o lo deja entero
# Se queda quieto del todo (la presentación del jefe, ui/presentacion.gd): corta el golpe o el disparo que llevara a
# medias y deja el dibujo en reposo, para que no siga moviendo las piernas mientras está parado
func quedarse_quieto() -> void:
	velocity = Vector2.ZERO
	ataque_t = -1.0
	golpe_pendiente = false
	patada_t = -1.0
	partir_cintura(false)
	sprite.speed_scale = 1.0
	cambiar_animacion("reposo_" + direccion)


# El fuego en su dibujo (0 = nada, 1 = ardiendo) y las manchas de ácido (0-1, crecen), como Zombi.quemaduras: en el
# cuerpo, con la copia que brilla a oscuras (brillo.gd), y en las piernas de andar
func arder(fuerza: float, acido := 0.0) -> void:
	Zombi.quemaduras(sprite, fuerza, acido, tiempo_fuego())
	piernas.material.set_shader_parameter("fuego", fuerza)
	piernas.material.set_shader_parameter("acido", acido)
	piernas.material.set_shader_parameter("t", fmod(tiempo_fuego(), 100.0))


func tiempo_fuego() -> float:
	return Time.get_ticks_msec() / 1000.0


func partir_cintura(si: bool) -> void:
	piernas.visible = si
	sprite.material.set_shader_parameter("parte", 1 if si else 0)


# Le dice al shader qué píxeles de la hoja de esa arma son piernas: su máscara (assets/sprites/<hoja>-piernas.png, de
# tools/piernas.py; la misma para todas las skins, que solo cambian la cabeza). Solo la tienen las armas de golpe; sin
# ella, el shader lo adivina por el color (y falla). Se pone al cambiar de arma, no cada vez que golpea
func poner_mascara_piernas(w: Dictionary) -> void:
	var ruta: String = w.hoja.resource_path.trim_suffix(".tres") + "-piernas.png"
	var mascara: Texture2D = load(ruta) if ResourceLoader.exists(ruta) else null
	for dibujo: AnimatedSprite2D in [sprite, piernas]:
		dibujo.material.set_shader_parameter("mascara", mascara)
		dibujo.material.set_shader_parameter("con_mascara", mascara != null)


# Le pone una skin (skins.gd; "" = el conserje de siempre): las hojas de esa skin para el arma que lleva, sin
# cortar lo que estaba haciendo (sigue con la misma animación, en el mismo punto)
func vestir(id: String) -> void:
	skin = id
	var hoja := Skins.hoja(arma().hoja, skin)
	for dibujo: AnimatedSprite2D in [sprite, efectos, piernas]:
		var animacion := dibujo.animation
		var fotograma := dibujo.frame
		var avance := dibujo.frame_progress
		var andando := dibujo.is_playing()
		dibujo.sprite_frames = hoja
		dibujo.animation = animacion
		if andando:
			dibujo.play(animacion)
		dibujo.set_frame_and_progress(fotograma, avance)


# Lo llaman los zombis al darle un zarpazo. "quien": el que se lo hace (el zombi o el jefe; en lo que se lanza, el que
# lo lanzó), para el glotón (devolver()) y el cartel de derrota (golpe_de); nada si no es de nadie (charcos, agua con
# corriente, explosiones). Sin tipo: lo que se lanza puede llegar cuando su dueño ya no está. "peligro": lo que no es
# de nadie, para el cartel de derrota (Menus.PELIGROS: "agua", "cable", "granada"; la explosión del dinamitero, el suyo)
func recibir_dano(cantidad: int, quien = null, peligro := "") -> void:
	if not vivo or invulnerable > 0.0:
		return
	# Reflejos: cada pocos segundos, un golpe se esquiva solo
	if stats.esquiva_sola > 0 and sola_t <= 0.0:
		sola_t = stats.esquiva_sola
		invulnerable = 0.5
		Zombi.texto_flotante(get_parent(), global_position + Vector2(-40, -70), Idioma.t("¡Esquivado!"), AZUL, 18)
		Sonido.tocar("esquiva")
		return
	invulnerable = maxf(INVULNERABLE, Skins.aguante(skin))   # (el antidisturbios, skins.gd: más rato)
	# Durito quita un poco a cada golpe (sin bajar de GOLPE_MINIMO de lo que era); lo que queda se lo lleva el escudo,
	# si le queda (quitar_vida())
	# la mejora del compuesto VD-7 (alerta.gd): lo que hace un enemigo (y la explosión del dinamitero), más fuerte
	if quien != null or peligro == "explosivo":
		cantidad = roundi(cantidad * Alerta.dano())
	var minimo := maxi(1, roundi(cantidad * GOLPE_MINIMO))
	var dano := maxi(minimo, roundi(cantidad * stats.dano_recibido) - stats.armadura)
	Sonido.tocar("dano")
	Temblor.temblar(9.0)
	Temblor.parar(PARADA_DANO)   # (un instante congelado: que se note que te han dado)
	Tactil.vibracion()
	golpe_de = peligro if peligro != "" else Bestiario.de(quien)
	quitar_vida(dano)
	devolver(quien)
	pararrayos(quien)


# Pararrayos (talento de Químico): al que te acaba de pegar de cerca le salta un rayo que le quita Talentos.PARARRAYOS.dano
# (con el Catalizador, más), lo aturde y salta a otro de al lado con medio daño (ArmasCreadas.descarga; con Alto voltaje, de ese a otro más por punto). Como mucho
# cada PARARRAYOS.cada segundos; a los jefes les quita vida, pero no se aturden
func pararrayos(quien) -> void:
	var p: Dictionary = Talentos.PARARRAYOS
	if not stats.pararrayos or pararrayos_t > 0.0 or not vivo or not is_instance_valid(quien) \
			or not quien.has_method("recibir_golpe") or quien.get("estado") == "muerto" \
			or global_position.distance_to(quien.global_position) > p.alcance \
			or ArmasCreadas.tapado(self, global_position, quien.global_position):
		return
	pararrayos_t = p.cada
	var dano := roundi(p.dano * stats.dano_quimico)
	ArmasCreadas.rayo(get_parent(), global_position + Vector2(0, -30), quien.global_position + Vector2(0, -40))
	Sonido.tocar("chispa")
	quien.recibir_golpe(dano, (quien.global_position - global_position).normalized() * EMPUJE * 0.5)
	ArmasCreadas.descarga(quien, dano, p.aturde, stats.saltos)   # (con Alto voltaje, salta a más)


# El glotón (skins.gd): el que le ha hecho daño lo paga. Un zombi normal (o un maniquí de la modista) muere al momento;
# un jefe pierde una parte de su vida máxima, directa a la vida (morder(): ni su armadura ni su escudo la paran)
func devolver(quien) -> void:
	var parte := Skins.mordisco(skin)
	if parte <= 0.0 or not is_instance_valid(quien) or quien.get("estado") == "muerto":
		return
	if quien.has_method("morder"):
		quien.morder(ceili(quien.vida_max * parte))
	else:
		var dano: int = quien.vida + 1
		quien.recibir_golpe(dano, (quien.global_position - global_position).normalized() * EMPUJE)
	Zombi.texto_flotante(get_parent(), quien.global_position + Vector2(-30, -60), Idioma.t("¡ÑAM!"), MORDISCO, 18)
	Sonido.tocar("mordisco")


# Lo llaman los charcos en cada paso mientras los pisa (charco.gd): apunta sus estados. La esquiva cruza
# cualquier charco sin que le pase nada. Con la skin del bombero, el fuego tampoco (lo demás del charco, sí); con la del
# antidisturbios, "tirado" (lo que ponen las cargas y los golpes que tumban) tampoco
func pisar(estados_charco: Dictionary) -> void:
	if vivo and esquiva_t <= 0.0:
		var pisados := estados_charco
		if ignifugo() and pisados.has("fuego"):
			pisados = estados_charco.duplicate()
			pisados.erase("fuego")
		if Skins.firme(skin) and pisados.has("tirado"):   # (el antidisturbios: las cargas no le tiran)
			pisados = pisados.duplicate()
			pisados.erase("tirado")
		Estados.pisar(pisando, pisados)


# Si el fuego no le hace nada (la skin del bombero): ni el fuego del suelo ni los charcos (pisar()), ni las bolas
# de fuego (bola_fuego.gd), ni el cono del jefe de bomberos (bombero.gd), ni la botella de su molotov (proyectil.gd)
func ignifugo() -> bool:
	return Skins.ignifugo(skin)


# Ansiedad: cuántos zombis despiertos hay en la pantalla (sin contar los de habitaciones a oscuras)
func contar_a_la_vista() -> void:
	a_la_vista = 0
	var mapa := get_tree().get_first_node_in_group("mapa")
	for zombi in get_tree().get_nodes_in_group("zombis"):
		var d: Vector2 = zombi.global_position - global_position
		if absf(d.x) < 480.0 and absf(d.y) < 320.0 and not zombi.get("dormido") and not (mapa and mapa.oculto(zombi.global_position)):
			a_la_vista += 1


# Un cepo del cazador le sujeta (zombis/cepo.gd)
func atrapar(segundos: float) -> void:
	if vivo:
		atrapado = maxf(atrapado, segundos)
		velocity = Vector2.ZERO


# Un empujón (el fregonazo de la portera, su grito): se suma a su velocidad y su frenada lo va parando
func empujar(fuerza: Vector2) -> void:
	if vivo:
		velocity += fuerza


# "de": quién o qué se la quita, para el cartel de derrota (golpe_de); sin nada, se queda el de antes (recibir_dano ya
# lo ha apuntado)
func quitar_vida(cantidad: int, de := "") -> void:
	if invencible:
		return
	if de != "":
		golpe_de = de
	# El escudo (Acero, Blindaje, Endurecimiento): mientras le quede, todo lo que le quitan (golpes, charcos, el ácido
	# del Glotón) sale del escudo y la vida no se toca; lo que sobra del golpe que lo rompe, de la vida
	if escudo > 0.0:
		var parado := minf(escudo, cantidad)
		escudo -= parado
		escudo_mut = minf(escudo_mut, escudo)   # (gasta antes lo de Acero: lo de Endurecimiento, lo último)
		cantidad = roundi(cantidad - parado)
		if cantidad <= 0:
			return
	vida = max(vida - cantidad, 0)
	# Al bajar de un tercio, ese tercio se pierde (vidaTope en el JS); con la ayuda "Vida entera", no
	if not Guardado.ajuste("vida_entera"):
		var tercio: float = stats.vida_max / 3.0
		tercios = mini(tercios, maxi(1, ceili(vida / tercio - 0.000001)))
	vida_cambiada.emit(vida, stats.vida_max)
	# Segundo aliento: la primera vez en cada planta que baja de un tercio de la vida (sin caer), se cura un poco. Y
	# recupera un tercio, como con un botiquín: si no, con un solo tercio la cura no le subiría de ahí
	if stats.aliento > 0 and not aliento_usado and vida > 0 and vida < stats.vida_max / 3.0:
		aliento_usado = true
		devolver_tercio()
		curar(stats.aliento)
		Zombi.texto_flotante(get_parent(), global_position + Vector2(-70, -70), Idioma.t("¡Segundo aliento!"), VERDE, 18)
		Sonido.tocar("curar")
	if vida > 0:
		avisar_adrenalina()
	if vida == 0 and stats.resucitar and not resucitado:
		# Desfibrilador: la primera vez que cae, vuelve con la mitad de la vida (15 nov: antes, con toda), en el tercio
		# del medio
		resucitado = true
		vida = ceili(stats.vida_max / 2.0)
		tercios = 2
		invulnerable = 2.0
		vida_cambiada.emit(vida, stats.vida_max)
		EfectoSuelo.soltar(self, "desfibrilador", Vector2.ZERO)   # (M55: las dos descargas y el latido; le sigue)
		resucito.emit()
		return
	if vida == 0 and Skins.copia(skin) > 0 and not copia_usada:
		# la skin del becario (skins.gd, «Copia de seguridad»): una vez por partida, se levanta con 25 de vida
		copia_usada = true
		vida = mini(Skins.copia(skin), stats.vida_max)
		tercios = maxi(tercios, 1)
		invulnerable = 2.0
		vida_cambiada.emit(vida, stats.vida_max)
		Zombi.texto_flotante(get_parent(), global_position + Vector2(-80, -80), Idioma.t("¡Copia de seguridad!"),
			VERDE, 20, false, 1.2)
		Sonido.tocar("curar")
		EfectoSuelo.soltar(self, "mutar", Vector2.ZERO)
		return
	if vida == 0:
		vivo = false
		ataque_t = -1.0
		velocity = Vector2.ZERO
		var tumbado := caido_t > 0.0
		caido_t = 0.0   # (si estaba tirado por un tropezón, se queda en el suelo, pero sin estrellitas)
		actualizar_estrellas()
		efectos.hide()
		partir_cintura(false)
		# Se muere cayéndose de espaldas (los dibujos del tropezón, que se queda en el último: tumbado) y en rojo. Si
		# ya estaba en el suelo, se queda tumbado
		sprite.speed_scale = 1.0
		sprite.sprite_frames = Skins.hoja(HOJA_CAIDA, skin)
		sprite.offset = -PIES_CAIDA
		if tumbado:
			sprite.animation = "caer_" + direccion
			sprite.frame = sprite.sprite_frames.get_frame_count(sprite.animation) - 1
			sprite.pause()
			tumbar(1.0)
		else:
			sprite.play("caer_" + direccion)
			create_tween().tween_method(tumbar, 0.0, 1.0, CAIDA)   # (la sombra se alarga mientras cae)
		sprite.modulate = Color(1, 0.35, 0.35)
		murio.emit()


# El charco que le está quitando vida (de los que lleva encima, el que más quita): fuego, veneno, ácido, lejía...
# Para el cartel de derrota (golpe_de)
func charco_que_quema() -> String:
	var peor := ""
	for nombre in estados:
		if estados[nombre].get("dps", 0.0) > estados.get(peor, {}).get("dps", 0.0):
			peor = nombre
	return peor


# Una de las 8 direcciones según un vector: angle() da el ángulo en radianes y lo pasamos a uno de los
# 8 trozos de 45°
func direccion_de(v: Vector2) -> String:
	return DIRS[wrapi(roundi(v.angle() / (PI / 4)), 0, 8)]


# Pone una animación. Si solo cambia la dirección (andar_s → andar_se), sigue por el mismo
# fotograma, para que al girar no se le junten los pies de golpe
func cambiar_animacion(nombre: String) -> void:
	if sprite.animation == nombre:
		return
	var mismo_estado := sprite.animation.get_slice("_", 0) == nombre.get_slice("_", 0)
	var fotograma := sprite.frame
	var avance := sprite.frame_progress
	sprite.play(nombre)
	if mismo_estado:
		# Las direcciones no tienen todas los mismos fotogramas: si nos pasamos, volvemos a empezar
		sprite.set_frame_and_progress(fotograma % sprite.sprite_frames.get_frame_count(nombre), avance)
