# Un cepo del cazador (zombi_cazador.gd): se queda abierto en el suelo y se cierra con el primero que lo pisa, el cazador o Johnny.
#   - Él se queda atrapado y, entonces sí, se le puede hacer daño.
#   - Johnny, también: sin poder andar un momento (johnny.atrapado). Con el dash se cruza por encima sin que salte.
# Al ponerlo no salta con el cazador hasta que se aparta. Dibujo provisional, hecho aquí: se cambiará por uno de GPT.
extends Node2D

const PISA := 20.0         # a esta distancia salta con Johnny...
const PISA_EL := 26.0      # ...y con el cazador (más de lejos: que no lo esquive por un pelo al doblar un mueble)
const A_OSCURAS := preload("res://escenas/luces/suelo_a_oscuras.gdshader")
const APARTA := 46.0       # lo que tiene que alejarse el cazador para que valga con él
const SUJETA := 0.9        # lo que se queda Johnny sin andar
const DANO := 8
const SE_VA := 2.5         # lo que tarda en desaparecer, ya cerrado
const PIES := Vector2(0, 18)   # del centro de un personaje a sus pies
const COLORES := {"o": Color("#17141f"), "g": Color("#8d93a1"), "c": Color("#c9ced8"), "s": Color("#555b69"), "r": Color("#7a4a2c")}
const ABIERTO := [
	"....o..o..o..o....",
	"..oocoocoocoocoo..",
	".ogcggcggcggcggco.",
	"oggooooooooooooggo",
	"ogo....ossso...ogo",
	"ogo...osgggso..ogo",
	"ogo...osgggso..ogo",
	"ogo....ossso...ogo",
	"oggooooooooooooggo",
	".ogcggcggcggcggco.",
	"..oocoocoocoocoo..",
	"....o..o..o..o....",
]
const CERRADO := [
	"..................",
	"..................",
	"...o.o.o.o.o.o....",
	"..ococococococo...",
	".oggggggggggggso..",
	".ococococococoso..",
	".ogogogogogogoso..",
	".oggggggggggggso..",
	"..osssssssssso....",
	"...oooooooooo.....",
	"..................",
	"..................",
]

var cazador: Node2D
var cerrado := false
var suelto := false        # si el cazador ya se ha apartado de él
var t := 0.0
var dibujo: Sprite2D
var brillo: Sprite2D       # la copia que se ve un poco en las zonas oscuras, como la de la munición (efectos/billete.gd)
static var dibujos := {}


func _ready() -> void:
	z_index = -1   # (en el suelo, como los charcos)
	dibujo = Sprite2D.new()
	dibujo.scale = Vector2(2, 2)
	dibujo.position = PIES
	add_child(dibujo)
	brillo = Sprite2D.new()
	brillo.material = ShaderMaterial.new()
	brillo.material.shader = A_OSCURAS
	dibujo.add_child(brillo)
	pintar()


func _physics_process(delta: float) -> void:
	t += delta
	if cerrado:
		modulate.a = clampf((SE_VA - t) / 0.6, 0.0, 1.0)
		if t >= SE_VA:
			queue_free()
		return
	if is_instance_valid(cazador) and cazador.estado != "muerto":
		var d := global_position.distance_to(cazador.global_position)
		if not suelto:
			suelto = d > APARTA
		elif d < PISA_EL and cazador.inmune():
			cerrar()
			cazador.global_position = global_position
			cazador.caer_en_cepo()
			return
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	if t > 0.3 and johnny and johnny.vivo and johnny.esquiva_t <= 0.0 and johnny.invulnerable <= 0.0 \
			and global_position.distance_to(johnny.global_position) < PISA:
		cerrar()
		johnny.atrapar(SUJETA)
		johnny.recibir_dano(DANO, cazador if is_instance_valid(cazador) else null)


func cerrar() -> void:
	cerrado = true
	t = 0.0
	Sonido.tocar("clonc")
	Sonido.tocar("tijeras")
	pintar()


func pintar() -> void:
	dibujo.texture = hacer_dibujo("cerrado" if cerrado else "abierto")
	brillo.texture = dibujo.texture


static func hacer_dibujo(cual: String) -> ImageTexture:
	if not dibujos.has(cual):
		var filas: Array = CERRADO if cual == "cerrado" else ABIERTO
		var img := Image.create(filas[0].length(), filas.size(), false, Image.FORMAT_RGBA8)
		for y in filas.size():
			for x in filas[y].length():
				if COLORES.has(filas[y][x]):
					img.set_pixel(x, y, COLORES[filas[y][x]])
		dibujos[cual] = ImageTexture.create_from_image(img)
	return dibujos[cual]
