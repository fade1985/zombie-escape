# Un maniquí del Taller de costura que ha cobrado vida (cuando la modista se enfada: modista.gd). Tiene el dibujo
# del mueble y solo se mueve cuando Johnny no lo mira: si Johnny lo tiene delante (hacia donde mira y sin nada en
# medio), se queda quieto como un mueble más, congelado en la postura en que lo pilla; en cuanto le da la espalda,
# se le acerca deprisa a saltitos tiesos, y si le toca le hace daño (bajo el foco de la pasarela, quieto también: foco_modista.gd).
# Se rompe a golpes (se desmorona en trozos), y
# cuando cae la modista se caen todos. Sus animaciones (M89) son de PixelLab, hechas sobre el dibujo del mueble
# (pixellab.json → maniqui-vivo): despertar, andar y romper, en hojas de fotogramas en fila.
# Está en el grupo "zombis" (con radio, vida y recibir_golpe): las balas, los golpes y las explosiones le dan.
extends CharacterBody2D

signal murio

# Cada hoja: su dibujo, cuántos fotogramas tiene, dónde quedan los pies en cada fotograma y cuántos pasan por segundo
const HOJA_DESPERTAR := {"tex": preload("res://assets/sprites/maniqui-vivo-despertar.png"), "n": 8, "pies": Vector2(40, 77)}
const HOJA_ANDAR := {"tex": preload("res://assets/sprites/maniqui-vivo-andar.png"), "n": 8, "pies": Vector2(40, 77)}
const HOJA_ROMPER := {"tex": preload("res://assets/sprites/maniqui-vivo-romper.png"), "n": 12, "pies": Vector2(48, 93)}
const PASOS_SEGUNDO := 10.0   # fotogramas por segundo al andar
const ROMPER := 0.9           # lo que tarda en desmoronarse
const VELOCIDAD := 165.0
const DANO := 10
const VISTA := 0.95        # medio ángulo de lo que ve Johnny por delante: si está dentro, lo está mirando
const LEJOS := 900.0       # más lejos que esto, Johnny ya no lo ve
const DESPERTAR := 0.7     # lo que tarda en cobrar vida (tiembla)
const PIE := 12.0          # sus pies, por debajo de su centro
# Sus ojos rojos, como los de la modista (25 nov, el dueño): a oscuras no se sabe cuál es ella (la delata su estela)
const OJOS := [Vector2(-5, -117), Vector2(1, -117)]

var radio := 18.0
var vida := 45
var vida_max := 45
var estado := "despertar"  # despertar, quieto, andar o muerto
var t := 0.0
var paso := randf()        # el tiempo que lleva andando (para su animación; cada uno empieza en un punto del paso)
var sprite: Sprite2D
var agente: NavigationAgent2D
var ojos: Node2D
var tiempo := randf() * 5.0


func _ready() -> void:
	add_to_group("zombis")
	collision_layer = 4    # como los zombis: choca con paredes y muebles, y no tapa la vista
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var choque := CollisionShape2D.new()
	choque.name = "Choque"
	var circulo := CircleShape2D.new()
	circulo.radius = radio
	choque.shape = circulo
	add_child(choque)
	sprite = Sprite2D.new()
	sprite.scale = Vector2(2, 2)
	sprite.centered = false
	sprite.position = Vector2(0, PIE)   # sus pies
	add_child(sprite)
	poner_hoja(HOJA_DESPERTAR)
	ojos = Node2D.new()
	ojos.name = "Ojos"   # no-tr (nombre de nodo)
	ojos.z_index = 2
	var sin_luz := CanvasItemMaterial.new()
	sin_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	ojos.material = sin_luz
	ojos.draw.connect(_pintar_ojos)
	add_child(ojos)
	agente = NavigationAgent2D.new()
	agente.radius = 18.0
	agente.path_desired_distance = 16.0
	agente.target_desired_distance = 16.0
	add_child(agente)


func _physics_process(delta: float) -> void:
	if estado == "muerto":
		return
	t += delta
	tiempo += delta
	ojos.queue_redraw()
	if estado == "despertar":
		# tiembla, da un tirón de cabeza y levanta los brazos (su animación, una vez)
		sprite.frame = mini(int(t / DESPERTAR * HOJA_DESPERTAR.n), HOJA_DESPERTAR.n - 1)
		if t >= DESPERTAR:
			estado = "quieto"
			poner_hoja(HOJA_ANDAR)
		return
	var johnny := get_tree().get_first_node_in_group("jugador")
	if johnny == null or not johnny.vivo or lo_mira(johnny) or FocoModista.alumbrado(get_tree(), global_position):
		# quieto como un mueble, congelado en el fotograma en que se ha quedado (a medio salto, torcido...); también
		# bajo el foco de la pasarela (foco_modista.gd)
		estado = "quieto"
		return
	estado = "andar"
	agente.target_position = johnny.global_position
	velocity = global_position.direction_to(agente.get_next_path_position()) * VELOCIDAD
	move_and_slide()
	# a saltitos: los fotogramas solo avanzan mientras anda
	paso += delta
	sprite.frame = int(paso * PASOS_SEGUNDO) % HOJA_ANDAR.n
	if absf(velocity.x) > 20.0:
		sprite.flip_h = velocity.x < 0.0
	if global_position.distance_to(johnny.global_position) < radio + johnny.RADIO + 4.0:
		johnny.recibir_dano(DANO, self)


# Los ojos (los mismos de la modista: Modista.pintar_ojo), encendiéndose al despertar y latiendo un poco
func _pintar_ojos() -> void:
	if estado == "muerto":
		return
	var k := (minf(1.0, t / DESPERTAR) if estado == "despertar" else 1.0) * 0.75 * (0.85 + 0.15 * sin(tiempo * 7.0))
	for p in OJOS:
		var q: Vector2 = Vector2(-p.x - 4.0, p.y) if sprite.flip_h else p
		load("res://scripts/jefes/modista.gd").pintar_ojo(ojos, q, k)


# ¿Lo está mirando Johnny? (lo tiene por delante, no muy lejos y sin nada en medio)
func lo_mira(johnny: Node2D) -> bool:
	var hacia: Vector2 = global_position - johnny.global_position
	if hacia.length() > LEJOS:
		return false
	var vista := Vector2.from_angle(johnny.DIRS.find(johnny.direccion) * PI / 4.0)
	if absf(vista.angle_to(hacia)) > VISTA:
		return false
	return johnny.se_ve(self)


func recibir_golpe(cantidad: int, fuerza: Vector2, _de_lleno := false) -> void:
	if estado == "muerto":
		return
	cantidad = ArmasCreadas.con_acido(self, cantidad)   # (con ácido, le quita más)
	vida = maxi(vida - cantidad, 0)
	Zombi.numero_golpe(get_parent(), global_position + Vector2(randf_range(-20, 0), -130), cantidad)
	Sonido.tocar("golpe")
	# saltan trocitos de plástico
	for i in 3:
		var v := (fuerza.normalized() if fuerza != Vector2.ZERO else Vector2.UP) * 90.0
		Particulas.soltar(self, global_position + Vector2(randf_range(-10, 10), -randf_range(30, 110)),
			v.rotated(randf_range(-0.8, 0.8)), Color("#e8dcc4"), 3, 0.4)
	if vida <= 0:
		morir()


# Daño sin golpe (el fuego del molotov)
func herir(cantidad: float, _color := Color.WHITE) -> void:
	recibir_golpe(maxi(1, roundi(cantidad)), Vector2.ZERO)


# Se rompe: se agrieta, pierde la cabeza y los brazos y se desmorona en un montón de trozos y tela, que se queda ahí
func morir() -> void:
	if estado == "muerto":
		return
	estado = "muerto"
	ojos.queue_redraw()
	remove_from_group("zombis")
	$Choque.set_deferred("disabled", true)
	z_index = -1
	Sonido.tocar("portazo")
	poner_hoja(HOJA_ROMPER)
	create_tween().tween_property(sprite, "frame", HOJA_ROMPER.n - 1, ROMPER).from(0)
	# el montón, en el suelo a los lados de sus pies (último fotograma de la hoja: 74 × 16 píxeles del dibujo)
	Cuerpo.resbalar(self, Rect2(global_position + sprite.position + Vector2(-74, -30), Vector2(148, 32)), 0.35)
	murio.emit()


# Cambia a otra hoja de fotogramas (con los pies siempre en el mismo sitio)
func poner_hoja(hoja: Dictionary) -> void:
	sprite.texture = hoja.tex
	sprite.hframes = hoja.n
	sprite.frame = 0
	sprite.offset = -hoja.pies
