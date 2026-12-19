# Un trabajador del laboratorio de Torre Velaria (19 dic, el dueño): una persona normal, con su mono blanco, capucha y máscara.
# Los pone y los maneja peligros/personal_laboratorio.gd. No es un enemigo (no está en el grupo "zombis"): las armas de Johnny
# no le hacen nada y se le puede pasar por delante y por detrás, como a los zombis y a los acompañantes.
#   "quieto"    de pie, respirando, mirando hacia "direccion" (los del laboratorio, de frente: "s")
#   "hablar"    (solo de lado, "e" y "o") explicándole algo al que tiene delante, en bucle
#   "quemarse"  (de frente y de lado) el traje le quema por dentro: se agarra el pecho, se encoge y se queda temblando
# Su dibujo: «Personal laboratorio Velaria 160» de PixelLab (tools/personal_laboratorio.py).
class_name Trabajador
extends Node2D

const HOJA := preload("res://assets/sprites/personal-laboratorio.tres")
const PIES := 27.0      # de su centro a sus pies, como los zombis
const TIEMBLA := 3      # los últimos fotogramas de quemarse que se repiten

var direccion := "s"
var modo := ""
var zona := -1
var sprite: AnimatedSprite2D


# "pies": dónde pisa
func montar(pies: Vector2, mira: String) -> void:
	position = pies - Vector2(0, PIES)
	direccion = mira
	var sombra := Sombra.new()
	sombra.position = Vector2(0, PIES)
	sombra.ancho = 48.0
	sombra.alto = 16.0
	add_child(sombra)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = HOJA
	sprite.centered = false
	sprite.offset = Vector2(-48, -78)
	sprite.position = Vector2(0, PIES)
	sprite.scale = Vector2(2, 2)
	add_child(sprite)
	sprite.animation_finished.connect(al_acabar)
	poner_modo("quieto")


func poner_modo(nuevo: String) -> void:
	if modo == nuevo:
		return
	modo = nuevo
	match modo:
		"quieto":
			sprite.play("reposo_" + direccion)
			# (que no respiren todos a la vez)
			sprite.set_frame_and_progress(randi() % HOJA.get_frame_count(sprite.animation), randf())
		"hablar", "quemarse":
			sprite.play(modo + "_" + direccion)


# Lo que dice, encima de la cabeza y en rojo, como los enemigos (19 dic, el dueño: van a mutar), "dura" segundos. Como el del científico
# de la Sala de especímenes (cientifico_vivo.gd). "sube": cuánto más arriba de lo normal
func decir(texto: String, dura: float, sube := 0.0) -> void:
	var frase := Label.new()
	frase.text = texto.to_upper()
	frase.theme = Tema.crear()
	frase.add_theme_font_size_override("font_size", 32)
	frase.add_theme_color_override("font_color", Tema.ROJO)
	frase.add_theme_constant_override("outline_size", 8)
	frase.add_theme_color_override("font_outline_color", Color(0.11, 0.1, 0.17))
	frase.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	frase.size = Vector2(1200, 40)
	frase.position = Vector2(-600, -132 - sube)
	frase.z_index = 50
	frase.z_as_relative = false
	var sin_luz := CanvasItemMaterial.new()   # (que no lo apague la penumbra)
	sin_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	frase.material = sin_luz
	add_child(frase)
	var tween := frase.create_tween().set_parallel()
	tween.tween_property(frase, "position:y", frase.position.y - 14.0, dura).set_ease(Tween.EASE_OUT)
	tween.tween_property(frase, "modulate:a", 0.0, 0.4).set_delay(dura - 0.4)
	tween.chain().tween_callback(frase.queue_free)


# Hablar se repite; quemarse se queda temblando en los últimos fotogramas
func al_acabar() -> void:
	if modo == "hablar":
		sprite.play()
	elif modo == "quemarse":
		sprite.play()
		sprite.set_frame_and_progress(HOJA.get_frame_count(sprite.animation) - TIEMBLA, 0.0)
