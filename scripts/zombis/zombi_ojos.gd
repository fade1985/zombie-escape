# Los durmientes de 48 px (el militar, 31 dic; el vecino, la vecina, el policía, el corredor y el arrastrado, 1 ene; el dueño): durmientes normales de zarpazos a los
# que les lucen los ojos, morados como el mutágeno líquido de los tanques. La luz es una copia de su dibujo, encima, que solo pinta los ojos y su halo y a la que no le afecta la
# penumbra (ojos_mutageno.gdshader). Muertos, congelados o de espaldas, no se ven.
# Lo llevan zombi_rapido.tscn (el corredor), zombi_lento.tscn (el arrastrado) y zombi_normal.tscn, de la que heredan otros muchos: a los que no tienen los ojos pintados así (HOJAS) no les pone nada.
extends Zombi

const OJOS := preload("res://escenas/personajes/ojos_mutageno.gdshader")
const HOJAS := ["zombi-vecino.tres", "zombi-vecina.tres", "zombi-policia.tres", "zombi-militar.tres", "zombi-corredor.tres", "zombi-arrastrado.tres"]

static var material_ojos: ShaderMaterial   # (el mismo para todos)

var ojos: AnimatedSprite2D
var de_espaldas := false


func _ready() -> void:
	super()
	if sprite.sprite_frames.resource_path.get_file() not in HOJAS:
		set_process(false)
		return
	if material_ojos == null:
		material_ojos = ShaderMaterial.new()
		material_ojos.shader = OJOS
	ojos = AnimatedSprite2D.new()
	ojos.name = "Ojos"
	ojos.material = material_ojos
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
	ojos.visible = congelado <= 0.0 and estado != "muerto" and not de_espaldas
