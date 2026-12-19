# La llamarada que echa por la máscara de gas el durmiente de fuego (zombi_fuego.gd; 19 dic, lo pidió el dueño): un chorro de
# fuego dibujado con PixelLab (assets/sprites/llamarada-mascara.png, tools/durmiente_fuego.py llamarada) que nace, arde en
# bucle y se apaga. Va de hija del zombi, en su boca. No gira mientras sopla, y la paran las paredes y los muebles: el
# fuego que se ve es el que quema (da_a)
class_name LlamaradaMascara
extends Node2D

const HOJA := preload("res://assets/sprites/llamarada-mascara.png")
const SOMBREADO := preload("res://escenas/armas/llamarada_mascara.gdshader")
const LARGO := 190.0         # hasta dónde llega (95 píxeles del dibujo)
const ABRE := 0.24           # medio cono, en radianes: lo que se abre el dibujo
const FPS := 14.0
const NACE := 3              # los fotogramas de cada parte, seguidos en la hoja
const ARDE := 8
const APAGA := 5
const LUZ := preload("res://escenas/luces/fuego.tscn")
const SALPICA := 0.2         # cada cuánto se aplasta el fuego en la pared

var angulo := 0.0
var parte := ""              # "" (no hay), "nace", "arde" o "apaga"
var t := 0.0
var cortes := PackedFloat32Array([0, 0, 0, 0, 0, 0, 0])
var luz: PointLight2D
var salpica := 0.0


func _ready() -> void:
	material = ShaderMaterial.new()
	material.shader = SOMBREADO
	material.set_shader_parameter("hoja", HOJA)
	material.set_shader_parameter("abre", ABRE)
	visible = false
	luz = LUZ.instantiate()
	luz.radio = 150.0
	luz.fuerza = 0.9
	luz.visible = false
	add_child(luz)


func _draw() -> void:
	# el cuadro donde cabe la llama girada hacia cualquier lado (el shader pinta solo lo que toca)
	draw_rect(Rect2(-204, -204, 408, 408), Color.WHITE)


func encender(a: float) -> void:
	angulo = a
	parte = "nace"
	t = 0.0
	salpica = 0.0
	material.set_shader_parameter("angulo", a)
	luz.position = Vector2.from_angle(a) * LARGO * 0.5
	medir()
	visible = true
	pintar()


func apagar() -> void:
	if parte == "nace" or parte == "arde":
		parte = "apaga"
		t = 0.0


func sopla() -> bool:
	return parte == "nace" or parte == "arde"


func _physics_process(delta: float) -> void:
	if parte == "":
		return
	t += delta
	if parte == "nace" and t * FPS >= NACE:
		parte = "arde"
		t = 0.0
	elif parte == "apaga" and t * FPS >= APAGA:
		parte = ""
		visible = false
		luz.visible = false
		return
	if sopla():
		medir()   # (una puerta que se abre, un mueble que se rompe)
		salpica -= delta
		var medio := cortes[3] * 2.0
		var suelo: Vector2 = get_parent().global_position + Vector2(position.x, 0)
		if parte == "arde" and medio < LARGO - 4.0 and salpica <= 0.0:
			salpica = SALPICA
			EfectoSuelo.soltar(get_parent().get_parent(), "pared-fuego", suelo + Vector2.from_angle(angulo) * medio)
	pintar()


func pintar() -> void:
	var f := int(t * FPS)
	match parte:
		"nace": f = mini(f, NACE - 1)
		"arde": f = NACE + f % ARDE
		"apaga": f = NACE + ARDE + mini(f, APAGA - 1)
	material.set_shader_parameter("fotograma", f)
	luz.visible = true
	luz.fuerza = 0.9 if sopla() else 0.9 * maxf(0.0, 1.0 - t * FPS / APAGA)


# Hasta dónde llega cada trozo del cono: por el suelo, desde el zombi, hasta la primera pared o mueble. Descontado lo que la
# máscara se adelanta a su cuerpo (de lado, medio paso; lo que está más alta no cuenta: es altura)
func medir() -> void:
	var espacio := get_world_2d().direct_space_state
	var desde: Vector2 = get_parent().global_position
	for i in cortes.size():
		var dir := Vector2.from_angle(angulo + ABRE * (i / 3.0 - 1.0))
		var choque := espacio.intersect_ray(PhysicsRayQueryParameters2D.create(desde, desde + dir * (LARGO + 10.0), 1))
		cortes[i] = 999.0 if choque.is_empty() else maxf(desde.distance_to(choque.position) - position.x * dir.x, 0.0) / 2.0
	material.set_shader_parameter("cortes", cortes)


# Lo larga que es ahora (al nacer, crece)
func largo() -> float:
	return LARGO * clampf((t * FPS + 1.0) / (NACE + 1.0), 0.0, 1.0) if parte == "nace" else LARGO


# ¿El fuego le da a ese? "punto", la altura de su cuerpo; "ancho", lo que abulta a cada lado
func da_a(punto: Vector2, ancho: float) -> bool:
	if not sopla():
		return false
	var d := punto - global_position
	var u := Vector2.from_angle(angulo)
	var lejos := d.dot(u)
	if lejos < -ancho or lejos > largo() + ancho * 0.5:
		return false
	return absf(d.cross(u)) <= maxf(lejos, 0.0) * tan(ABRE) + ancho
