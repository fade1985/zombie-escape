# El rescate propio de la limpiadora de noche de Torre Velaria, en la Zona de residuos (31 dic, idea del dueño). Al ir a tirar la basura,
# el mutágeno que se escapaba de los contenedores se había juntado en una masa que la quería atrapar, y se encerró en el cuarto de la
# limpieza. La masa (zombis/zombi_masa.gd) intenta echar abajo la puerta:
#   1. Al entrar, la salida se cierra, como en cualquier sala con durmientes. Ella grita desde dentro (supervivientes.actualizar_socorro).
#   2. La masa sigue con la puerta hasta que Johnny le pega o se le arrima. La puerta aguanta siempre: no hay prisa.
#   3. Cada cuarto de vida que pierde un trozo, se divide en dos: 1, 2, 4 y 8.
#   4. Con todas muertas la sala queda limpia, se abre su puerta (supervivientes.piso_limpio) y se une al arrimarse, sin horda.
#
# Lo monta supervivientes.gd (al_montar). En la partida desde el 31 dic (planta.gd, tienda_fija; ya rescatada, la masa
# sigue saliendo en la nave, sin escena: Planta.horda); también se juega en F10 → «Viajar» → «Zona de residuos».
# Prueba: --captura --edificio torre --vertedero
class_name MasaResiduos
extends Node

const TIPO := "masa"
# Lo que dice Johnny (encima de su cabeza)
# [traducir]
const AL_VERLA := "¡¡¡QUÉ ES ESA COSA!!!"
const AL_DIVIDIRSE := "¡¡¡SE HA PARTIDO EN DOS!!!"
# [/traducir]

var sup: Supervivientes
var mapa: Node2D = null
var nave: Dictionary = {}
var vista := false
var partida_ya := false      # ya se ha dividido alguna


# ¿Es este el rescate de ahora, y está Johnny en su sala?
func es_aqui() -> bool:
	return not sup.rescate.is_empty() and sup.rescate.def.get("rescate", "") == "masa" \
		and sup.partida.planta.get("superviviente", {}).get("activo", false) and sup.partida.mapa.sitio.get("tienda", "") == "vertedero" \
		and sup.partida.aqui == sup.partida.planta.get("superviviente", {}).get("sitio", -1)


# Recién montada la sala: si aún no se ha acabado con ella (sitio.fuga, planta.gd), la masa delante de su puerta
func montar() -> void:
	mapa = sup.partida.mapa
	vista = false
	partida_ya = false
	var sitio: Dictionary = mapa.sitio
	for s in sitio.apt.salas:
		if s.uso == "tienda":
			nave = s
	if not sitio.get("fuga", false) or sup.puerta == null:
		return
	var puerta: Node2D = sup.puerta
	var lado := signf((nave.c0 + nave.ancho / 2.0) * 32.0 - puerta.position.x)
	var lejos: float = ZombiMasa.PUNTAS[0][0 if lado < 0.0 else 4] * 2.0 - 12.0   # (que la punta de la lengua le dé a la puerta)
	var masa: ZombiMasa = sup.partida.meter_zombi(TIPO, puerta.position + Vector2(lado * lejos, 0))
	masa.aporrea = puerta
	masa.dividida.connect(al_dividirse, CONNECT_ONE_SHOT)
	sitio.fuga = false   # (desde ahora cuenta como cualquier sala: limpia al matarlas a todas)


func _physics_process(_delta: float) -> void:
	if vista or not is_instance_valid(mapa) or sup.partida.mapa != mapa or mapa.sitio.limpio or not es_aqui():
		return
	if mapa.zona_en(sup.johnny.position) == nave.id:
		vista = true
		sup.partida.gran_aviso(Idioma.t(AL_VERLA), Tema.AMARILLO, 110.0, 1.8)


func al_dividirse() -> void:
	if not partida_ya and is_instance_valid(mapa) and sup.partida.mapa == mapa:
		partida_ya = true
		sup.partida.gran_aviso(Idioma.t(AL_DIVIDIRSE), Tema.AMARILLO, 110.0, 1.8)
