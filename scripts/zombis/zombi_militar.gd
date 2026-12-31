# El durmiente militar (31 dic, el dueño): un durmiente normal de zarpazos al que le lucen los ojos, morados como el mutágeno
# líquido de los tanques. La luz es una copia de su dibujo, encima, que solo pinta los ojos y su halo y a la que no le afecta la
# penumbra (ojos_mutageno.gdshader). Muerto o congelado, se le apagan.
extends Zombi

const OJOS := preload("res://escenas/personajes/ojos_mutageno.gdshader")

static var material_ojos: ShaderMaterial   # (el mismo para todos)

var ojos: AnimatedSprite2D


func _ready() -> void:
	super()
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


func _process(_delta: float) -> void:
	ojos.visible = congelado <= 0.0 and estado != "muerto"
