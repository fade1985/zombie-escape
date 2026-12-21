# Unas raíces del suelo de la planta madre del invernadero de la torre (21 dic, el dueño; planta_madre.gd): púas de raíz, como los
# neumatóforos de los manglares, que revientan el suelo donde está Johnny y hay que esquivar. La planta las saca cada pocos segundos
# esté Johnny en la estancia que esté. Primero avisan: el suelo se agrieta, sin abrirse (22 dic, el dueño: sin el aviso redondo de
# siempre, Aviso; solo las grietas); luego las púas salen rompiendo el suelo y, si Johnny sigue encima, le pinchan; se quedan un momento y se hunden, y el
# agujero se apaga.
# (22 dic, el dueño) rehechas con GPT y animadas en PixelLab (tools/raices_suelo.py): 33 fotogramas, la salida (0, el suelo agrietado,
# a SALIDA, las raíces fuera: el suelo se rompe a la vez que suben y las piedras solo se abren) y el hundimiento (con los trozos de
# suelo quietos, hasta el agujero, ULTIMO). Va en "cosas" (ordenado por su "y"), pero nunca tapa a Johnny (21 dic, el dueño): se
# ordena como si estuviera ORDEN más al fondo, a la altura de la punta de sus púas, así que quien las pisa va siempre delante.
# El nodo va ahí, y el dibujo, el aviso y el pinchazo, ORDEN más abajo: en el pie de las púas, donde está Johnny.
extends Node2D

const HOJA := preload("res://assets/sprites/planta-madre-raices-suelo.png")
const FOTOGRAMAS := 33
const SALIDA := 16            # el fotograma de las raíces fuera (del 0 al 16, salen; del 17 al 32, se hunden)
const ULTIMO := 32            # el agujero, ya hundidas
const PIE := Vector2(32, 51)  # el centro del suelo roto, en el dibujo
const APARECE := 0.3          # lo que tarda en verse el suelo agrietado
const AVISO := 0.95           # lo que avisa antes de salir (desde que se agrieta el suelo)
const SALE := 0.5             # lo que tardan en salir del todo, rompiendo el suelo
const PINCHA := 0.25          # a qué parte de la salida pinchan (ya casi arriba)
const ARRIBA := 0.7           # lo que se quedan fuera
const HUNDE := 0.75           # lo que tardan en hundirse
const APAGA := 0.3            # y en apagarse el agujero
const RADIO := 46.0           # hasta dónde pinchan al salir
const ORDEN := 110.0          # lo que se ordena más al fondo que su pie (lo alto de las púas)
const DANO := 15
const EMPUJON := 900.0        # (22 dic, el dueño) al pincharle, le aparta de un empujón: no se queda encima de las púas

var quien: Node               # quien las saca (el blanco de la planta madre), para Johnny (de quién es el golpe)
var t := 0.0
var pinchado := false         # (si ya ha pinchado a Johnny)
var salio := false
var sprite: Sprite2D


func _ready() -> void:
	name = "RaizSuelo"   # no-tr (nombre de nodo)
	add_to_group("raices_suelo")
	sprite = Sprite2D.new()
	sprite.texture = HOJA
	sprite.hframes = FOTOGRAMAS
	sprite.frame = 0
	sprite.centered = false
	sprite.scale = Vector2(2, 2)
	sprite.offset = -PIE
	sprite.position.y = ORDEN
	sprite.modulate.a = 0.0
	add_child(sprite)
	Sonido.tocar("crujido")


func _process(delta: float) -> void:
	t += delta
	# mientras es solo suelo (agrietado, o el agujero), a ras de suelo como los charcos (Johnny lo pisa por encima); las púas,
	# ordenadas con los demás
	z_index = -1 if sprite.frame <= 1 or sprite.frame >= ULTIMO - 2 else 0
	if t < AVISO:
		# el suelo se agrieta
		sprite.modulate.a = minf(1.0, t / APARECE)
		sprite.frame = 0
		return
	var s := t - AVISO
	if s < SALE:
		# salen rompiendo el suelo y, ya casi arriba, pinchan
		sprite.frame = mini(SALIDA, int(s / SALE * (SALIDA + 1)))
		if not pinchado and s >= SALE * PINCHA:
			pinchar()
		return
	if not salio:
		salio = true
		sprite.frame = SALIDA
		if not pinchado:
			pinchar()
	s -= SALE
	if s < ARRIBA:
		return
	s -= ARRIBA
	if s < HUNDE:
		sprite.frame = mini(ULTIMO, SALIDA + 1 + int(s / HUNDE * (ULTIMO - SALIDA)))
		return
	s -= HUNDE
	sprite.frame = ULTIMO
	sprite.modulate.a = 1.0 - s / APAGA
	if s >= APAGA:
		queue_free()


# Al salir: retumba y, si Johnny está encima, le pincha y le aparta de un empujón, hacia fuera de las púas (si está justo en
# medio, a un lado, al azar)
func pinchar() -> void:
	pinchado = true
	Sonido.tocar("pisoton")
	Sonido.tocar("crujido")
	Temblor.temblar(5.0)
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	if johnny == null or johnny.get("escena"):
		return
	var centro := global_position + Vector2(0, ORDEN)
	if johnny.global_position.distance_to(centro) < RADIO:
		set_meta("pincho", true)   # (para las pruebas)
		johnny.recibir_dano(DANO, quien if is_instance_valid(quien) else null)
		var hacia: Vector2 = johnny.global_position - centro
		if hacia.length() < 6.0:
			hacia = Vector2.LEFT if randf() < 0.5 else Vector2.RIGHT
		johnny.empujar(hacia.normalized() * EMPUJON)
