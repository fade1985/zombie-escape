# El científico de Velaria, vivo (6 dic, el dueño): el de la Sala de especímenes de Torre Velaria (peligros/especimenes.gd,
# que le dice lo que hace). No anda nunca. Como las élites (elite.gd), por dentro es un zombi más (en el grupo "zombis": la
# puerta se cierra con él dentro y las armas de Johnny le hacen daño), pero no persigue a nadie ni da zarpazos. Está en el
# grupo "primero": mientras viva, los zombis van a por él antes que a por Johnny (zombi.gd, objetivo).
#   "teclear"   de espaldas, tecleando en el panel de mandos (en bucle)
#   "hablar"    vuelto hacia Johnny, gritando y señalando (una vez; lo que dice, encima en rojo: decir)
#   "encogido"  agachado en el suelo, tapándose la cabeza, y luego temblando (los últimos fotogramas, en bucle)
# Al morir, la caída de encogido a tendido en el suelo (morir_s, de PixelLab), mire hacia donde mire.
# Su dibujo: «Científico Velaria 160» de PixelLab (assets/sources/cientifico-gpt/textos-pixellab.txt), montado con
# py tools/superviviente_160_montar.py assets/sources/cientifico-gpt/, py tools/superviviente.py cientifico y
# py tools/hacer_frames.py assets/sprites/cientifico
extends Zombi

const TIEMBLA := 4   # los últimos fotogramas de encogido que se repiten: tiembla

var modo := "teclear"
var invertido := false         # sala con la puerta arriba: el panel mira hacia ella y él está entre la puerta y el panel (teclea de cara al sur, mira a Johnny al norte)
var dicho: Label = null       # la frase que tiene encima


func _ready() -> void:
	super()
	add_to_group("primero")
	se_enfurece = false
	var hoja := sprite.sprite_frames
	# su caída solo está dibujada mirando al sur: la misma para todas las direcciones (la "muerte" de los zombis)
	if not hoja.has_animation("muerte_s") and hoja.has_animation("morir_s"):
		for d in DIRS:
			copiar(hoja, "morir_s", "muerte_" + d, 0, false)
	# y temblar: los últimos fotogramas de encogido, en bucle
	for d in ["s", "n"]:
		if not hoja.has_animation("temblar_" + d) and hoja.has_animation("encogido_" + d):
			copiar(hoja, "encogido_" + d, "temblar_" + d, hoja.get_frame_count("encogido_" + d) - TIEMBLA, true)
	poner_modo("teclear")


func copiar(hoja: SpriteFrames, de: String, a: String, desde: int, bucle: bool) -> void:
	hoja.add_animation(a)
	hoja.set_animation_loop(a, bucle)
	hoja.set_animation_speed(a, hoja.get_animation_speed(de))
	for i in range(desde, hoja.get_frame_count(de)):
		hoja.add_frame(a, hoja.get_frame_texture(de, i), hoja.get_frame_duration(de, i))


func poner_modo(nuevo: String) -> void:
	modo = nuevo
	match modo:
		"teclear":
			direccion = "s" if invertido else "n"
			sprite.play("teclear_" + direccion)
		"hablar":
			direccion = "n" if invertido else "s"
			sprite.play("hablar_" + direccion)
		"encogido":
			direccion = "n" if invertido else "s"
			sprite.play("encogido_" + direccion)


func _physics_process(delta: float) -> void:
	if estado == "muerto":
		return
	tiempo += delta
	sufrir(delta)   # (el fuego y los charcos le hacen lo mismo que a un zombi)
	velocity = Vector2.ZERO
	if modo == "encogido" and sprite.animation.begins_with("encogido_") and not sprite.is_playing():
		sprite.play("temblar_" + direccion)


# No se encoge con los golpes (ya está como está) ni sale despedido: solo el destello y la sangre (zombi.gd)
func encogerse() -> void:
	pass


func dar_zarpazo(_johnny: Node2D) -> void:
	pass


# Inmune a los ataques de Johnny (6 dic, el dueño: sus golpes, balas, fuego y ácido; zombi.gd, inmune() → «¡INMUNE!»): solo le quitan
# vida los zarpazos de los zombis (recibir_dano). Si ya no queda ningún otro enemigo y sigue en pie, pierde la inmunidad
# (la puerta de la sala no se abre hasta que cae: especimenes.gd)
var de_zombi := false
func inmune() -> bool:
	return not de_zombi


# Los zarpazos de los zombis le llegan como a Johnny (zombi.gd: johnny.recibir_dano)
func recibir_dano(cantidad: int, quien = null, _peligro := "") -> void:
	var fuerza := Vector2.ZERO
	if quien is Node2D:
		fuerza = (global_position - quien.global_position).normalized() * 60.0
	var antes := de_zombi
	de_zombi = true
	recibir_golpe(cantidad, fuerza)
	de_zombi = antes


func morir() -> void:
	direccion = "s"
	super()


# Para los zombis que le atacan (zombi.gd): su radio y si sigue en pie, como Johnny
const RADIO := 16.0
var vivo: bool:
	get: return estado != "muerto"


# Lo que dice, encima de la cabeza en rojo, como todos los enemigos (como elite.gd)
func decir(texto: String, dura := 2.2) -> void:
	if is_instance_valid(dicho):
		dicho.queue_free()
	var etiqueta := Label.new()
	etiqueta.text = texto.to_upper()
	etiqueta.theme = Tema.crear()
	etiqueta.add_theme_font_size_override("font_size", 32)
	etiqueta.add_theme_color_override("font_color", Tema.ROJO)
	etiqueta.add_theme_constant_override("outline_size", 8)
	etiqueta.add_theme_color_override("font_outline_color", Color(0.11, 0.1, 0.17))
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.size = Vector2(900, 40)
	etiqueta.position = Vector2(-450, -altura - 70.0)
	etiqueta.z_index = 50
	etiqueta.z_as_relative = false
	var sin_luz := CanvasItemMaterial.new()   # (que no lo apague la penumbra)
	sin_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	etiqueta.material = sin_luz
	add_child(etiqueta)
	dicho = etiqueta
	# pegada a un borde de la pantalla, la frase se corre hacia dentro lo justo para leerse entera (como elite.gd): con la puerta
	# de la sala arriba, el científico queda junto al borde de arriba y la cámara no puede subir más
	var ancho: float = Tema.FUENTE.get_string_size(etiqueta.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x + 16.0
	var a_la_vista: Rect2 = get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()
	var margen := 12.0
	if ancho + margen * 2.0 <= a_la_vista.size.x:
		var centro := clampf(global_position.x, a_la_vista.position.x + margen + ancho / 2.0,
			a_la_vista.end.x - margen - ancho / 2.0)
		etiqueta.position.x += centro - global_position.x
	etiqueta.position.y = maxf(etiqueta.position.y, a_la_vista.position.y + margen + 20.0 - global_position.y)
	var tween := etiqueta.create_tween().set_parallel()
	tween.tween_property(etiqueta, "position:y", etiqueta.position.y - 20.0, dura).set_ease(Tween.EASE_OUT)
	tween.tween_property(etiqueta, "modulate:a", 0.0, 0.4).set_delay(dura - 0.4)
	tween.chain().tween_callback(etiqueta.queue_free)
