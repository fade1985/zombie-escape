# Un cepo del cazador (zombi_cazador.gd): se queda abierto en el suelo y se cierra con el primero que lo pisa, el cazador o Johnny.
#   - Él se queda atrapado y, entonces sí, se le puede hacer daño.
#   - Johnny, también: sin poder andar un momento (johnny.atrapado). Con el dash se cruza por encima sin que salte.
# Al ponerlo no salta con el cazador hasta que se aparta. Dibujos de GPT (tools/muebles_gpt.py). Cerrado, la mandíbula
# de delante va por encima de la bota: así parece que le agarra la pierna.
extends Node2D

const ABIERTO := preload("res://assets/sprites/cepo-abierto.png")
const CERRADO := preload("res://assets/sprites/cepo-cerrado.png")
const DELANTE := Rect2(0, 9, 28, 7)   # lo que va por encima de la bota: los dientes de abajo y su mandíbula
const PISA := 20.0         # a esta distancia salta con Johnny...
const PISA_EL := 26.0      # ...y con el cazador (más de lejos: que no lo esquive por un pelo al doblar un mueble)
const A_OSCURAS := preload("res://escenas/luces/suelo_a_oscuras.gdshader")
const APARTA := 46.0       # lo que tiene que alejarse el cazador para que valga con él
const SUJETA := 0.9        # lo que se queda Johnny sin andar
const DANO := 8
const SE_VA := 2.5         # lo que tarda en desaparecer, ya cerrado
const PIES := Vector2(0, 18)   # del centro de un personaje a sus pies
const SUBE := Vector2(0, -10)  # cerrado, un poco más arriba: los dientes de delante, sobre la bota

var cazador: Node2D
var cerrado := false
var suelto := false        # si el cazador ya se ha apartado de él
var t := 0.0
var dibujo: Sprite2D
var brillo: Sprite2D       # la copia que se ve un poco en las zonas oscuras, como la de la munición (efectos/billete.gd)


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
			cerrar(cazador.PIE_ATRAPADO.get(cazador.direccion, 0.0))
			cazador.global_position = global_position
			cazador.caer_en_cepo()
			return
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	if t > 0.3 and johnny and johnny.vivo and johnny.esquiva_t <= 0.0 and johnny.invulnerable <= 0.0 \
			and global_position.distance_to(johnny.global_position) < PISA:
		cerrar()
		global_position = johnny.global_position   # (se le cierra en el pie, no al lado)
		johnny.atrapar(SUJETA)
		johnny.recibir_dano(DANO, cazador if is_instance_valid(cazador) else null)


# "pie": lo que queda a un lado el pie que agarra (el cazador; zombi_cazador.PIE_ATRAPADO)
func cerrar(pie: Variant = null) -> void:
	cerrado = true
	t = 0.0
	Sonido.tocar("clonc")
	Sonido.tocar("tijeras")
	pintar()
	if pie != null:
		dibujo.position += Vector2(pie, 6)   # (sus pies, un poco más abajo que los de Johnny)


func pintar() -> void:
	dibujo.texture = CERRADO if cerrado else ABIERTO
	brillo.texture = dibujo.texture
	if cerrado:
		dibujo.position = PIES + SUBE
		for material_suyo in [null, brillo.material]:
			var delante := Sprite2D.new()
			delante.texture = CERRADO
			delante.region_enabled = true
			delante.region_rect = DELANTE
			delante.position.y = DELANTE.get_center().y - CERRADO.get_height() / 2.0
			delante.material = material_suyo
			delante.z_as_relative = false
			delante.z_index = 1
			dibujo.add_child(delante)
