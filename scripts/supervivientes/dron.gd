# El dron del informático joven de Torre Velaria (31 dic, el dueño): lo lanza él cuando te acompaña (aliado.gd, "dron"). Es un
# señuelo, como la atraedora pero sin explotar: mientras vuela, los durmientes que lo tienen cerca van a por él en vez de a por
# Johnny (grupo "senuelos"; zombi.gd, objetivo) y le pegan. Dura hasta que lo destruyen o se le acaba la batería. Los jefes no le
# hacen caso. Los números van en la habilidad del informático (supervivientes.gd, DATOS).
# Su dibujo (31 dic, de GPT: tools/dron_gpt.py), entero y roto: el roto, desde que le queda la mitad de la vida, echando humo y con
# una hélice menos. Las hélices, que giran, y la luz que pita se pintan aquí, a píxeles de 2 unidades.
class_name Dron
extends Node2D

const RADIO := 14.0      # para los zombis: a qué distancia le alcanzan (como Johnny)
const ALTO := 40.0       # lo que vuela por encima del suelo
const PITA := 0.7        # cada cuánto pita
const LUZ := Color("#ff5a4a")
const CASCO := [Color("#1a1c26"), Color("#4a5266"), Color("#7d879e"), Color("#c3cbdc")]

const HOJA := preload("res://assets/sprites/dron.png")
const CASILLA := Vector2(40, 26)
# Los motores, en píxeles de la casilla: los dos de atrás y los dos de delante (el último es el que se le rompe)
const MOTORES := [Vector2i(8, 2), Vector2i(32, 2), Vector2i(5, 11), Vector2i(35, 11)]
const PILOTO := Vector2i(19, 14)

var vida := 60
var vida_max := 60
var dura := 8.0
var atrae := 360.0
var t := 0.0
var pita_t := 0.0
var golpe_t := 0.0
var vivo := true
# (lo que algunos zombis le miran o le hacen a su presa, que en Johnny significa algo)
var velocity := Vector2.ZERO
var sin_mandos := 0.0


func _ready() -> void:
	vida_max = vida
	add_to_group("senuelos")
	var luce := CanvasItemMaterial.new()   # (que se vea a oscuras)
	luce.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = luce
	Sonido.tocar("puerta")


func _physics_process(delta: float) -> void:
	t += delta
	golpe_t = maxf(0.0, golpe_t - delta)
	pita_t -= delta
	if pita_t <= 0.0:
		pita_t = PITA
		Sonido.tocar("pitido")
		Particulas.anillo(self, global_position, 40.0, LUZ, 0.35)
	if roto() and randf() < 9.0 * delta:
		Particulas.soltar(get_parent(), global_position + Vector2(randf_range(4, 12), -ALTO - 6.0), Vector2(randf_range(-10, 10), -40), CASCO[1], 4.0, 0.6)
	if t >= dura:
		romperse()
	queue_redraw()


func recibir_dano(cantidad: int, _quien = null, _peligro := "") -> void:
	if not vivo:
		return
	vida -= cantidad
	golpe_t = 0.12
	Sonido.tocar("golpe")
	chispas(4)
	if vida <= 0:
		romperse()


func empujar(_fuerza: Vector2) -> void:
	pass


func pisar(_efecto: Dictionary) -> void:
	pass


func roto() -> bool:
	return vida * 2 <= vida_max


# Se cae a trozos: chispas y nada más (no hace daño a nadie)
func romperse() -> void:
	if not vivo:
		return
	vivo = false
	remove_from_group("senuelos")
	Sonido.tocar("chispa")
	chispas(16)
	queue_free()


func chispas(n: int) -> void:
	for i in n:
		Particulas.soltar(get_parent(), global_position + Vector2(0, -ALTO), Vector2.from_angle(randf() * TAU) * randf_range(50.0, 130.0),
			[LUZ, CASCO[2], CASCO[3]][i % 3], 2.0 * randi_range(1, 2), 0.4)


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, 22.0, Color(0, 0, 0, 0.35))
	var sitio := Vector2(randi_range(-1, 1) * 2.0 if golpe_t > 0.0 else 0.0, roundf(sin(t * 5.0) * 2.0) * 2.0 - ALTO)
	draw_set_transform(sitio)
	var origen := -CASILLA   # (la casilla, centrada: mide el doble en unidades)
	draw_texture_rect_region(HOJA, Rect2(origen, CASILLA * 2.0), Rect2(Vector2(CASILLA.x if roto() else 0.0, 0), CASILLA))
	draw_set_transform(sitio + origen)
	if fmod(t, PITA) < PITA / 2.0:   # la luz que pita
		pixel(PILOTO.x, PILOTO.y, 2, 2, LUZ.lightened(0.35))
		pixel(PILOTO.x - 1, PILOTO.y, 4, 2, Color(LUZ, 0.45))
	for m in MOTORES.size() - (1 if roto() else 0):
		var ancho: int = [7, 4, 1, 4][(int(t * 30.0) + m) % 4]   # las hélices, que giran
		pixel(MOTORES[m].x - ancho, MOTORES[m].y - 2, ancho * 2, 1, CASCO[3])
		pixel(MOTORES[m].x - 7, MOTORES[m].y - 2, 14, 1, Color(CASCO[3], 0.3))
	draw_set_transform(Vector2.ZERO)


func pixel(x: int, y: int, ancho: int, alto: int, color: Color) -> void:
	draw_rect(Rect2(x * 2, y * 2, ancho * 2, alto * 2), color)
