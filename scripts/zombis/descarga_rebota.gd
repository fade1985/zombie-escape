# La descarga de la élite electrocutada (zombi_elite.gd; 31 dic, idea del dueño): una bola de rayos que va recta y rebota REBOTES veces
# en las paredes y los muebles; al chocar otra vez, se apaga. Con cada rebote quita menos (DANO) y se ve más pequeña. Rodando se
# cruza sin que haga nada. También le da al dron señuelo (supervivientes/dron.gd).
class_name DescargaRebota
extends Node2D

const REBOTES := 2
const VELOCIDAD := 290.0     # (Johnny corre a 210)
const DANO := [12, 8, 5]     # recién lanzada, tras un rebote y tras dos
const TALLA := [7.0, 5.5, 4.0]   # su radio, en píxeles del dibujo
const RADIO := 11.0
const VIDA := 5.0            # por si no choca con nada
const FORMAS := 18.0
const ALTO := 30.0           # a qué altura vuela

var velocidad := Vector2.ZERO
var dueno: Node2D = null
var rebotes := 0
var t := 0.0
var forma := -1


func _ready() -> void:
	add_to_group("balas_zombi")   # (el bot las esquiva y los jefes las borran, como las demás balas)
	add_to_group("descargas")
	z_index = 5
	material = CanvasItemMaterial.new()
	material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED


# Las que hay en el aire y los que están cargando una
static func cuantas(arbol: SceneTree) -> int:
	return arbol.get_nodes_in_group("descargas").size()


func _physics_process(delta: float) -> void:
	t += delta
	if t > VIDA:
		apagarse()
		return
	var despues := global_position + velocidad * delta
	var rayo := PhysicsRayQueryParameters2D.create(global_position, despues, 1)
	var choque := get_world_2d().direct_space_state.intersect_ray(rayo)
	if choque.is_empty():
		global_position = despues
	else:
		global_position = choque.position + choque.normal * 2.0
		if rebotes >= REBOTES or choque.normal == Vector2.ZERO:
			apagarse()
			return
		rebotes += 1
		velocidad = velocidad.bounce(choque.normal)
		chispazo()
	for quien in get_tree().get_nodes_in_group("jugador") + get_tree().get_nodes_in_group("senuelos"):
		if not quien.get("vivo") or (quien.get("esquiva_t") != null and quien.esquiva_t > 0.0):
			continue
		if global_position.distance_to(quien.global_position) < RADIO + 14.0:
			quien.recibir_dano(DANO[rebotes], dueno if is_instance_valid(dueno) else null)
			apagarse()
			return
	var f := int(t * FORMAS)
	if f != forma:
		forma = f
		queue_redraw()


func chispazo() -> void:
	Sonido.tocar("chispa")
	Luz.destello(get_parent(), global_position + Vector2(0, -ALTO), 90.0, 0.18, 0.6, Color("#7fe4ff"))
	for i in 8:
		Particulas.soltar(get_parent(), global_position + Vector2(0, -ALTO), Vector2.from_angle(randf() * TAU) * randf_range(50, 130),
			[RayosCuerpo.CUERPO, RayosCuerpo.BLANCO][i % 2], 2, 0.3)


func apagarse() -> void:
	chispazo()
	queue_free()


func _draw() -> void:
	# su luz en el suelo, para que se vea por dónde va, y la bola
	Formas.disco(self, Vector2.ZERO, 14.0, Color(0.13, 0.66, 0.94, 0.22))
	pintar_bola(self, Vector2(0, -ALTO), TALLA[rebotes])


# Una bola de rayos: el centro blanco, su halo y unas puntas en zigzag, distintas cada vez que se pinta
static func pintar_bola(lienzo: CanvasItem, donde: Vector2, r: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var puntas := []
	for i in 5:
		var a := TAU * i / 5.0 + rng.randf_range(-0.6, 0.6)
		Relampago.trazar(puntas, rng, donde, donde + Vector2.from_angle(a) * r * rng.randf_range(2.8, 4.4), 0.3, 0.0)
	Relampago.pintar_con(lienzo, puntas, [1.0, -1.0, 0.0], [], [RayosCuerpo.AZUL, RayosCuerpo.CUERPO, RayosCuerpo.BLANCO], Vector2.ZERO)
	Relampago.disco(lienzo, donde, r, RayosCuerpo.AZUL, Vector2.ZERO)
	Relampago.disco(lienzo, donde, r * 0.75, RayosCuerpo.CUERPO, Vector2.ZERO)
	Relampago.disco(lienzo, donde, r * 0.5, RayosCuerpo.BLANCO, Vector2.ZERO)
