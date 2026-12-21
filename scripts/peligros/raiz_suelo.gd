# Unas raíces del suelo de la planta madre del invernadero de la torre (21 dic, el dueño; planta_madre.gd): púas de raíz, como los
# neumatóforos de los manglares, que revientan el suelo donde está Johnny y hay que esquivar. La planta las saca cada pocos segundos
# esté Johnny en la estancia que esté. Primero avisan: el suelo se agrieta (el último fotograma, solo el suelo reventado) y el aviso
# redondo de siempre (Aviso) se va llenando; luego las púas salen de golpe y, si Johnny sigue encima, le pinchan; se quedan un
# momento y se hunden, y el suelo reventado se apaga.
# El dibujo y la animación, enteros de PixelLab (tools/raices_suelo.py): 9 fotogramas de las púas hundiéndose, del todo fuera (0) a
# solo el suelo reventado (8). Hacia atrás, salen. Va en "cosas" (ordenado por su "y"), pero nunca tapa a Johnny (21 dic, el dueño):
# se ordena como si estuviera ORDEN más al fondo, a la altura de la punta de sus púas, así que quien las pisa va siempre delante.
# El nodo va ahí, y el dibujo, el aviso y el pinchazo, ORDEN más abajo: en el pie de las púas, donde está Johnny.
extends Node2D

const HOJA := preload("res://assets/sprites/planta-madre-raices-suelo.png")
const FOTOGRAMAS := 9
const PIE := Vector2(32, 52)  # el pie de las púas, en el dibujo
const APARECE := 0.15         # lo que tarda en verse el suelo agrietado
const AVISO := 0.95           # lo que avisa antes de salir (desde que se agrieta el suelo)
const SALE := 0.16            # lo que tardan en salir del todo
const ARRIBA := 0.7           # lo que se quedan fuera
const HUNDE := 0.75           # lo que tardan en hundirse
const APAGA := 0.3            # y en apagarse el suelo reventado
const RADIO := 46.0           # hasta dónde pinchan al salir
const ORDEN := 110.0          # lo que se ordena más al fondo que su pie (lo alto de las púas)
const DANO := 15

var quien: Node               # quien las saca (el blanco de la planta madre), para Johnny (de quién es el golpe)
var t := 0.0
var tiempo := 0.0
var pinchado := false         # (si ya ha pinchado a Johnny)
var salio := false
var sprite: Sprite2D


func _ready() -> void:
	name = "RaizSuelo"   # no-tr (nombre de nodo)
	add_to_group("raices_suelo")
	sprite = Sprite2D.new()
	sprite.texture = HOJA
	sprite.hframes = FOTOGRAMAS
	sprite.frame = FOTOGRAMAS - 1
	sprite.centered = false
	sprite.scale = Vector2(2, 2)
	sprite.offset = -PIE
	sprite.position.y = ORDEN
	sprite.modulate.a = 0.0
	add_child(sprite)
	Sonido.tocar("crujido")


func _process(delta: float) -> void:
	t += delta
	tiempo += delta
	var ultimo := FOTOGRAMAS - 1
	# mientras solo es suelo reventado, a ras de suelo como los charcos (Johnny lo pisa por encima); las púas, ordenadas con los demás
	z_index = -1 if sprite.frame == ultimo else 0
	if t < AVISO:
		# el suelo se agrieta y el aviso se va llenando
		sprite.modulate.a = minf(1.0, t / APARECE)
		sprite.frame = ultimo
		Aviso.abanico(self, Vector2(0, ORDEN), 0.0, PI, RADIO, clampf(t / AVISO, 0.0, 1.0), tiempo)
		return
	var s := t - AVISO
	if s < SALE:
		# salen de golpe (la animación, hacia atrás), y a media subida pinchan
		sprite.frame = ultimo - mini(ultimo, int(s / SALE * FOTOGRAMAS))
		if not pinchado and s >= SALE * 0.4:
			pinchar()
		return
	if not salio:
		salio = true
		sprite.frame = 0
		if not pinchado:
			pinchar()
	s -= SALE
	if s < ARRIBA:
		return
	s -= ARRIBA
	if s < HUNDE:
		sprite.frame = mini(ultimo, int(s / HUNDE * FOTOGRAMAS))
		return
	s -= HUNDE
	sprite.frame = ultimo
	sprite.modulate.a = 1.0 - s / APAGA
	if s >= APAGA:
		queue_free()


# Al salir: retumba y, si Johnny está encima, le pincha
func pinchar() -> void:
	pinchado = true
	Sonido.tocar("pisoton")
	Sonido.tocar("crujido")
	Temblor.temblar(5.0)
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	if johnny == null or johnny.get("escena"):
		return
	if johnny.global_position.distance_to(global_position + Vector2(0, ORDEN)) < RADIO:   # (lo mismo que marca el aviso)
		set_meta("pincho", true)   # (para las pruebas)
		johnny.recibir_dano(DANO, quien if is_instance_valid(quien) else null)
