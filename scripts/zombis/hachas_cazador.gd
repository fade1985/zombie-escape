# Las hachas del cazador (zombi_cazador.gd), PROVISIONALES mientras lleve un dibujo prestado: cruzadas por delante mientras lo para todo,
# en alto y abajo al dar el hachazo, y caídas a los lados cuando está atrapado o ciego (así se ve cuándo se le puede pegar).
extends Node2D

const COLORES := {"o": Color("#17141f"), "g": Color("#9aa1ae"), "c": Color("#dfe4ec"), "r": Color("#8a5230"), "m": Color("#63381f")}
const HACHA := [
	"..oooo....",
	".ocggoo...",
	"ocggggrmo.",
	"ocggggrmo.",
	".ocggoomo.",
	"..oooormo.",
	".....ormo.",
	".....ormo.",
	".....ormo.",
	".....ormo.",
	".....ormo.",
	".....ormo.",
	"......oo..",
]
const AGARRE := Vector2(7, 11)   # por dónde la coge, en píxeles de su dibujo

var cazador: Node2D
static var dibujo: ImageTexture


func _ready() -> void:
	name = "Hachas"   # no-tr (nombre de nodo)
	if dibujo == null:
		var img := Image.create(HACHA[0].length(), HACHA.size(), false, Image.FORMAT_RGBA8)
		for y in HACHA.size():
			for x in HACHA[y].length():
				if COLORES.has(HACHA[y][x]):
					img.set_pixel(x, y, COLORES[HACHA[y][x]])
		dibujo = ImageTexture.create_from_image(img)


func _process(_delta: float) -> void:
	visible = cazador.estado != "muerto" and cazador.visto > 0.05
	modulate.a = cazador.visto
	show_behind_parent = false
	z_index = 0
	# de espaldas las lleva por delante del cuerpo, así que se ven detrás de él
	if String(cazador.direccion).begins_with("n") and cazador.estado != "hachazo":
		cazador.move_child(self, 0)
	else:
		cazador.move_child(self, -1)
	queue_redraw()


func _draw() -> void:
	var giro := 0.7      # cruzadas por delante del pecho
	var mano := Vector2(9, 6)
	var cruzadas := true
	if cazador.dormido or cazador.estado in ["cepo", "ciego"]:
		giro = 2.6       # colgando, con el filo hacia el suelo
		mano = Vector2(15, 2)
		cruzadas = false
	elif cazador.estado == "hachazo":
		var k := clampf(cazador.t_estado / cazador.AMAGO, 0.0, 1.0)
		giro = lerpf(-0.2, -0.7, k) if not cazador.dado else 1.5
		mano = Vector2(14, -10 if not cazador.dado else 2)
		cruzadas = false
	for lado in [-1.0, 1.0]:
		# (la de cada mano; cruzadas, cada filo queda al otro lado)
		draw_set_transform(Vector2(mano.x * lado, mano.y), (-giro if cruzadas else giro) * lado, Vector2(-2.0 * lado, 2.0))
		draw_texture(dibujo, -AGARRE)
	draw_set_transform(Vector2.ZERO)
