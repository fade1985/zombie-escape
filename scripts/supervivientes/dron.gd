# El dron del informático joven de Torre Velaria (31 dic, el dueño): lo lanza él cuando te acompaña (aliado.gd, "dron"). Es un
# señuelo, como la atraedora pero sin explotar: mientras vuela, los durmientes que lo tienen cerca van a por él en vez de a por
# Johnny (grupo "senuelos"; zombi.gd, objetivo) y le pegan. Dura hasta que lo destruyen o se le acaba la batería. Los jefes no le
# hacen caso. Los números van en la habilidad del informático (supervivientes.gd, DATOS). Dibujo provisional, con código, a
# píxeles de 2 unidades.
class_name Dron
extends Node2D

const RADIO := 14.0      # para los zombis: a qué distancia le alcanzan (como Johnny)
const ALTO := 34.0       # lo que vuela por encima del suelo
const PITA := 0.7        # cada cuánto pita
const LUZ := Color("#ff5a4a")
const CASCO := [Color("#1a1c26"), Color("#4a5266"), Color("#7d879e"), Color("#c3cbdc")]

var vida := 60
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
	draw_circle(Vector2.ZERO, 12.0, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2(randf_range(-3, 3) if golpe_t > 0.0 else 0.0, roundf(sin(t * 5.0) * 2.0) * 2.0 - ALTO))
	pixel(-8, -3, 16, 7, CASCO[0])       # el cuerpo, con su contorno
	pixel(-7, -2, 14, 5, CASCO[1])
	pixel(-7, -2, 14, 1, CASCO[3])
	pixel(-6, -1, 12, 1, CASCO[2])
	pixel(-2, 0, 4, 2, LUZ if fmod(t, PITA) < PITA / 2.0 else LUZ.darkened(0.5))   # el piloto que pita
	for lado in [-1, 1]:
		pixel(lado * 10 - 1, -5, 2, 5, CASCO[0])   # los brazos y las hélices, que giran
		var ancho := 5 if int(t * 24.0) % 2 == 0 else 2
		pixel(lado * 10 - ancho, -7, ancho * 2, 1, CASCO[3])
	draw_set_transform(Vector2.ZERO)


func pixel(x: int, y: int, ancho: int, alto: int, color: Color) -> void:
	draw_rect(Rect2(x * 2, y * 2, ancho * 2, alto * 2), color)
