# La bola de fuego que lanza por la máscara de gas el durmiente de fuego (zombi_fuego.gd; 20 dic, el dueño: antes echaba una
# llamarada). Vuela, choca y quema como la del jefe de bomberos (bola_fuego.gd), pero con su propio dibujo, hecho con PixelLab
# (assets/sprites/bola-mascara.png, tools/durmiente_fuego.py bola): arde en bucle mientras vuela y, al dar en algo, revienta.
# Sale a la altura de la máscara y va bajando hasta el pecho de Johnny
class_name BolaMascara
extends BolaFuego

const HOJA := preload("res://assets/sprites/bola-mascara.png")
const SOMBREADO := preload("res://escenas/armas/bola_mascara.gdshader")
const FPS := 14.0
const FPS_ESTALLIDO := 20.0
const ESTALLIDO := 7         # los fotogramas del estallido
const PECHO := 16.0          # a qué altura acaba
const TAPADA := 46.0         # lanzada hacia arriba, lo que tarda en salir de detrás de su cabeza

var baja_en := 200.0         # en cuánto camino baja hasta el pecho (lo lejos que estaba Johnny)
var hacia_arriba := false
var sale_de := 0.0           # la altura de la máscara
var andado := 0.0
var reventando := false


func _ready() -> void:
	sale_de = alto
	super()
	material = ShaderMaterial.new()
	material.shader = SOMBREADO
	material.set_shader_parameter("hoja", HOJA)
	colocar()


func _physics_process(delta: float) -> void:
	if reventando:
		t += delta
		if t * FPS_ESTALLIDO >= ESTALLIDO:
			queue_free()
			return
		luz.fuerza = 1.1 * (1.0 - t * FPS_ESTALLIDO / ESTALLIDO)
		material.set_shader_parameter("fotograma", 8 + int(t * FPS_ESTALLIDO))
		return
	andado += velocidad.length() * delta
	alto = lerpf(sale_de, PECHO, minf(andado / baja_en, 1.0))
	super(delta)
	if not reventando:
		colocar()


func colocar() -> void:
	z_index = 0 if hacia_arriba and andado < TAPADA else 5
	luz.position = Vector2(0, -alto)
	var cae := velocidad.length() / baja_en * (sale_de - PECHO) if andado < baja_en else 0.0
	material.set_shader_parameter("angulo", (velocidad + Vector2(0, cae)).angle())
	material.set_shader_parameter("fotograma", int(t * FPS) % 8)


func apagarse() -> void:
	if reventando:
		return
	reventando = true
	t = 0.0
	remove_from_group("balas_zombi")
	soltar_chispas()
	z_index = 5
	luz.texture_scale = 130.0 / 128.0
	luz.fuerza = 1.1
	material.set_shader_parameter("eje", Vector2(32, 32))
	material.set_shader_parameter("angulo", 0.0)
	material.set_shader_parameter("fotograma", 8)
	queue_redraw()


func _draw() -> void:
	# el cuadro donde cabe la bola girada hacia cualquier lado (el shader pinta solo lo que toca)
	var centro := Vector2(0, -alto).snapped(Vector2(2, 2))
	draw_set_transform(centro)
	draw_rect(Rect2(-96, -96, 192, 192), Color.WHITE)
