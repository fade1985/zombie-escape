# La tropa de élite de Velaria (6 dic, el dueño): los soldados que se llevan a Johnny en la llegada a la torre
# (llegada_torre.gd). Por dentro es un zombi más (está en el grupo "zombis"), así las armas de Johnny le hacen daño y cae
# como los demás, pero no persigue a nadie ni da zarpazos:
#   - "escena": anda hasta "meta" (si la tiene) y, quieto, mira hacia "mira". En la cinemática de la azotea y al llegar
#     a la Planta 40.
#   - "combate": se queda en su puesto y dispara ráfagas al zombi despierto más cercano que vea. Nunca dispara a Johnny,
#     ni sus balas dan a las otras élites (bala.gd). Los zombis van a por la élite más cercana (zombi.gd, objetivo).
# Su dibujo es el de PixelLab («Tropa élite Velaria 160», reducido: assets/sources/tropa-elite-48), montado como el de un
# superviviente (py tools/superviviente.py tropa-elite): quieto, andar, disparar ("ataque", el fogonazo ya va dibujado)
# y caer (solo mirando al sur, como los supervivientes; al morir se usa para todas las direcciones).
# Lo que dice va encima de su cabeza en rojo (decir), como todo lo que dicen los enemigos.
extends Zombi

const RAPIDEZ := 120.0        # andando en las escenas
const VISTA_DISPARO := 520.0  # a qué distancia ve y dispara a los zombis
const RAFAGA := 3             # balas de cada ráfaga
const RAFAGA_HUECO := 0.09    # entre bala y bala
const RAFAGA_CADA := 1.2      # entre ráfaga y ráfaga (con algo de azar)
const DANO_BALA := 3          # lo que quita cada bala (poco: la horda les tiene que poder)
const FOGONAZO := 0.33        # a los cuántos segundos de levantar el arma sale la primera bala (el fotograma 5 de 8)
const BALA := preload("res://escenas/armas/bala.tscn")
# La boca del arma en cada dirección, en píxeles del dibujo desde los pies (como Aliado.HOJAS): sacada del fogonazo de
# su animación de disparar
const BOCA := {"s": Vector2(4, -33), "se": Vector2(16, -34), "e": Vector2(16, -34), "ne": Vector2(13, -35),
	"n": Vector2(1, -36), "no": Vector2(-14, -35), "o": Vector2(-17, -34), "so": Vector2(-17, -34)}

var modo := "escena"
var meta := Vector2.INF       # adonde anda (INF: a ningún sitio)
var mira := Vector2.DOWN      # hacia dónde mira, quieto
var rapidez := RAPIDEZ
var rafaga := 0               # balas que le quedan de la ráfaga
var rafaga_t := 0.0
var espera := 0.0             # lo que le falta para la siguiente ráfaga
var accion_t := -1.0          # lo que lleva levantando el arma (-1: nada)
var blanco: Node2D = null     # a quién dispara
var dicho: Label = null       # la frase que tiene encima


func _ready() -> void:
	super()
	add_to_group("elites")
	se_enfurece = false
	espera = randf_range(0.2, RAFAGA_CADA)
	# su caída solo está dibujada mirando al sur: la misma para todas las direcciones (la "muerte" de los zombis)
	var hoja := sprite.sprite_frames
	if not hoja.has_animation("muerte_s") and hoja.has_animation("caer_s"):
		for d in DIRS:
			var nombre: String = "muerte_" + d
			hoja.add_animation(nombre)
			hoja.set_animation_loop(nombre, false)
			hoja.set_animation_speed(nombre, hoja.get_animation_speed("caer_s"))
			for i in hoja.get_frame_count("caer_s"):
				hoja.add_frame(nombre, hoja.get_frame_texture("caer_s", i), hoja.get_frame_duration("caer_s", i))


func _physics_process(delta: float) -> void:
	if estado == "muerto":
		return
	tiempo += delta
	sufrir(delta)   # (el fuego y los charcos le hacen lo mismo que a un zombi)
	if estado == "muerto":
		return
	if estado == "golpe":
		# sale despedido un poco y vuelve a lo suyo
		velocity = velocity.move_toward(Vector2.ZERO, FRENADA * delta)
		move_and_slide()
		if velocity.length() < 5.0:
			estado = "andar"
		return
	if modo == "combate":
		combatir(delta)
	else:
		andar_escena(delta)


# En las escenas: a su meta, derecho (sin chocar con nadie), y quieto mirando hacia "mira"
func andar_escena(delta: float) -> void:
	if meta != Vector2.INF and global_position.distance_to(meta) > 2.0:
		var paso := global_position.direction_to(meta) * minf(rapidez * delta, global_position.distance_to(meta))
		global_position += paso
		mirar_hacia(paso)
		poner_animacion("andar")
		sprite.speed_scale = rapidez / 110.0
		return
	meta = Vector2.INF
	mirar_hacia(mira)
	sprite.speed_scale = 1.0
	poner_animacion("reposo")


# En su puesto: ráfagas al zombi más cercano que vea
func combatir(delta: float) -> void:
	velocity = Vector2.ZERO
	espera -= delta
	if blanco == null or not is_instance_valid(blanco) or blanco.estado == "muerto":
		blanco = zombi_cercano()
	if blanco:
		mirar_hacia(blanco.global_position - global_position)
	else:
		mirar_hacia(mira)
	if accion_t < 0.0 and blanco and espera <= 0.0:
		# levanta el arma: la primera bala sale con el fogonazo del dibujo
		accion_t = 0.0
		rafaga = RAFAGA
		rafaga_t = FOGONAZO
		espera = RAFAGA_CADA * randf_range(0.8, 1.25)
		sprite.speed_scale = 1.0
		poner_animacion("ataque", true)
	if accion_t >= 0.0:
		accion_t += delta
		rafaga_t -= delta
		if rafaga > 0 and rafaga_t <= 0.0:
			rafaga -= 1
			rafaga_t = RAFAGA_HUECO
			if blanco and is_instance_valid(blanco) and blanco.estado != "muerto":
				disparar(blanco)
		poner_animacion("ataque")
		if sprite.is_playing() or rafaga > 0:
			return
		accion_t = -1.0
	sprite.speed_scale = 1.0
	poner_animacion("reposo")


# El zombi despierto más cercano que se ve (sin un muro en medio), que no sea otra élite
func zombi_cercano() -> Node2D:
	var mejor: Node2D = null
	var cerca := VISTA_DISPARO
	for z in get_tree().get_nodes_in_group("zombis"):
		if z.is_in_group("elites") or z.get("dormido") or z.get("estado") == "muerto" or not z.visible:
			continue
		var d := global_position.distance_to(z.global_position)
		if d >= cerca:
			continue
		var rayo := PhysicsRayQueryParameters2D.create(global_position, z.global_position, 1)
		if get_world_2d().direct_space_state.intersect_ray(rayo).is_empty():
			cerca = d
			mejor = z
	return mejor


# Una bala desde la boca de su arma (como las de los supervivientes: aliado.gd, disparar)
func disparar(z: Node2D) -> void:
	var hacia := global_position.direction_to(z.global_position).rotated(randf_range(-0.06, 0.06))
	var bala := BALA.instantiate()
	bala.velocidad = hacia * 640.0
	bala.dano = DANO_BALA
	bala.de_aliado = true   # (no le da a ninguna élite: bala.gd)
	bala.empuje = 0.0
	bala.sin_encoger = true   # (ni le empuja ni le para: si no, la horda no llega nunca a las élites)
	bala.radio = 4.0
	bala.vida = VISTA_DISPARO / 640.0
	get_parent().add_child(bala)
	Sonido.tocar("disparo_aliado")
	var b: Vector2 = BOCA[direccion] * 2.0
	var boca := global_position + Vector2(b.x, 27.0 + b.y)   # (los pies, 27 por debajo del centro: zombi_normal.tscn)
	var alt := 50.0
	bala.altura = alt
	bala.global_position = boca + Vector2(0, alt)
	Luz.destello(self, boca, 100.0, 0.07)


# Ni zarpazos ni despertar: las élites no van a por Johnny
func dar_zarpazo(_johnny: Node2D) -> void:
	pass


# Lo que le hacen los zombis (zombi.gd, dar_zarpazo: lo mismo que a Johnny): un golpe que le empuja un poco
func recibir_dano(cantidad: int, quien = null, _peligro := "") -> void:
	var fuerza := Vector2.ZERO
	if quien is Node2D:
		fuerza = (global_position - quien.global_position).normalized() * 60.0
	recibir_golpe(cantidad, fuerza)


# Para los zombis que le atacan (zombi.gd): su radio y si sigue en pie, como Johnny
const RADIO := 16.0
var vivo: bool:
	get: return estado != "muerto"


# Lo dice encima de su cabeza, en rojo (lo que dicen los enemigos), con la letra de los gritos de Johnny, y le sigue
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
	# pegada a un lado de la pantalla, la frase se corre hacia dentro lo justo para leerse entera (como partida.gran_aviso)
	var ancho: float = Tema.FUENTE.get_string_size(etiqueta.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x + 16.0
	var a_la_vista: Rect2 = get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()
	var margen := 12.0
	if ancho + margen * 2.0 <= a_la_vista.size.x:
		var centro := clampf(global_position.x, a_la_vista.position.x + margen + ancho / 2.0,
			a_la_vista.end.x - margen - ancho / 2.0)
		etiqueta.position.x += centro - global_position.x
	var tween := etiqueta.create_tween().set_parallel()
	tween.tween_property(etiqueta, "position:y", etiqueta.position.y - 20.0, dura).set_ease(Tween.EASE_OUT)
	tween.tween_property(etiqueta, "modulate:a", 0.0, 0.4).set_delay(dura - 0.4)
	tween.chain().tween_callback(etiqueta.queue_free)
