# Los durmientes de 48 px (el militar, 31 dic; el vecino, la vecina, el policía, el corredor, el arrastrado, el gordo, el inestable y el científico, 1 ene; el dueño): durmientes normales de zarpazos a los
# que les lucen los ojos, morados como el mutágeno líquido de los tanques. La luz es una copia de su dibujo, encima, que solo pinta los ojos y su halo y a la que no le afecta la
# penumbra (ojos_mutageno.gdshader). Muertos, congelados o de espaldas, no se ven.
# El gordo (zombi_venenoso.gd) hereda de este: a él le lucen también las ampollas, que se ven por todos lados, también de espaldas.
# El inestable (zombi_explosivo.gd), también: a él le luce además el núcleo del pecho, cuando abre la gabardina.
# El de los tentáculos (zombi_tentaculos.gd), también: a él le lucen además los tentáculos, que se cargan de luz hasta que ataca.
# A los dos les crece una luz morada que da a la habitación (lucir): es su aviso, sin nada rojo en el suelo (1 ene, el dueño).
# La de las uñas (zombi_unas.gd), también: a ella, solo los ojos.
# Lo llevan zombi_rapido.tscn (el corredor), zombi_lento.tscn (el arrastrado) y zombi_normal.tscn, de la que heredan otros muchos: a los que no tienen los ojos pintados así (HOJAS) no les pone nada.
extends Zombi

const OJOS := preload("res://escenas/personajes/ojos_mutageno.gdshader")
const HOJAS := ["zombi-vecino.tres", "zombi-vecina.tres", "zombi-policia.tres", "zombi-militar.tres", "zombi-cazador.tres", "zombi-corredor.tres", "zombi-arrastrado.tres", "zombi-gordo.tres",
	"zombi-inestable.tres", "zombi-tentaculos.tres", "zombi-unas-48.tres", "zombi-cientifico-48.tres"]
const MORADO := Color(0.64, 0.36, 1.0)   # #a35cff, la luz del mutágeno (como la de los tanques)
const PECHO := -30.0       # a qué altura sale la luz de lucir()

static var material_ojos: ShaderMaterial   # (el mismo para todos)
static var material_ampollas: ShaderMaterial   # (el del gordo: los ojos y las ampollas)
static var material_nucleo: ShaderMaterial   # (el del inestable: los ojos y el núcleo del pecho)
static var material_tentaculos: ShaderMaterial   # (los ojos y los tentáculos)
static var suma: CanvasItemMaterial   # (el del resplandor, el mismo para todos)

var ojos: AnimatedSprite2D
var de_espaldas := false
var con_ampollas := false   # (o tentáculos: lo que luce también de espaldas)
var luz_mutageno: PointLight2D
var resplandor: Sprite2D


func _ready() -> void:
	super()
	if sprite.sprite_frames.resource_path.get_file() not in HOJAS:
		set_process(false)
		return
	if material_ojos == null:
		material_ojos = ShaderMaterial.new()
		material_ojos.shader = OJOS
		material_ampollas = ShaderMaterial.new()
		material_ampollas.shader = OJOS
		material_ampollas.set_shader_parameter("ampollas", true)
		material_nucleo = ShaderMaterial.new()
		material_nucleo.shader = OJOS
		material_nucleo.set_shader_parameter("nucleo", true)
		material_tentaculos = ShaderMaterial.new()
		material_tentaculos.shader = OJOS
		material_tentaculos.set_shader_parameter("tentaculos", true)
	ojos = AnimatedSprite2D.new()
	ojos.name = "Ojos"
	con_ampollas = sprite.sprite_frames.resource_path.get_file() == "zombi-gordo.tres"
	ojos.material = material_ampollas if con_ampollas else material_ojos
	if sprite.sprite_frames.resource_path.get_file() == "zombi-inestable.tres":
		ojos.material = material_nucleo
	elif sprite.sprite_frames.resource_path.get_file() == "zombi-tentaculos.tres":
		ojos.material = material_tentaculos
		con_ampollas = true
	ojos.sprite_frames = sprite.sprite_frames
	ojos.centered = false
	ojos.offset = sprite.offset
	ojos.self_modulate.r = randf()   # (el desfase de su temblor)
	sprite.add_child(ojos)
	# (enganchada a los cambios del dibujo, y no en cada paso: así no va nunca un fotograma por detrás)
	sprite.animation_changed.connect(seguir_dibujo)
	sprite.frame_changed.connect(seguir_dibujo)
	seguir_dibujo()


func seguir_dibujo() -> void:
	ojos.animation = sprite.animation
	ojos.frame = sprite.frame
	de_espaldas = String(sprite.animation).get_slice("_", 1).begins_with("n")   # (así no se dibuja para nada)


func _process(_delta: float) -> void:
	ojos.visible = congelado <= 0.0 and estado != "muerto" and (con_ampollas or not de_espaldas)


# La luz morada que da a la habitación, que crece con k (de 0 a 1), y su resplandor, por detrás del dibujo: así, de
# espaldas, también se ve por los bordes que se ha encendido. "cuanto": para que empiece poco a poco
func lucir(k: float, cuanto := 1.0) -> void:
	if luz_mutageno == null:
		luz_mutageno = Llamas.LUZ.instantiate()
		luz_mutageno.color = MORADO
		luz_mutageno.position = Vector2(0, PECHO)
		add_child(luz_mutageno)
		if suma == null:
			suma = CanvasItemMaterial.new()
			suma.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			suma.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		resplandor = Sprite2D.new()
		resplandor.texture = Luz.TEXTURA
		resplandor.material = suma
		resplandor.position = Vector2(0, PECHO)
		resplandor.show_behind_parent = true
		add_child(resplandor)
	var late := 0.9 + 0.1 * sin(tiempo * 30.0)
	luz_mutageno.fuerza = (0.3 + 1.1 * k) * cuanto
	luz_mutageno.texture_scale = lerpf(60.0, 190.0, k) / 128.0
	resplandor.scale = Vector2.ONE * lerpf(40.0, 115.0, k) * late / 128.0
	resplandor.modulate = Color(MORADO, (0.25 + 0.6 * k) * late * cuanto)


func apagar() -> void:
	if luz_mutageno:
		luz_mutageno.queue_free()
		resplandor.queue_free()
		luz_mutageno = null
