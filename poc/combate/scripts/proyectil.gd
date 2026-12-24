# El escupitajo del venenoso. Con un parry o de un batazo vuelve a quien lo lanzó
class_name Proyectil
extends Node2D

var arena: Node2D
var dueno: Node2D
var vel := Vector2.ZERO
var dano := 12.0
var enemigo := true
var vida := 4.0
var _t := 0.0


func _ready() -> void:
	add_to_group("proyectiles")
	z_index = 5
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m


func devolver(quien: Node2D, letrero: String) -> void:
	enemigo = false
	vida = 3.0
	dano = 46.0
	var a: float = quien.angulo
	if is_instance_valid(dueno) and dueno.vida > 0.0:
		a = global_position.direction_to(dueno.global_position).angle()
	vel = Vector2.from_angle(a) * 980.0
	if letrero != "":
		arena.fx.texto(global_position - Vector2(0, 60), letrero, Color("#7df5ff"), 28)
	arena.fx.chispas(global_position, vel.normalized(), 12, Color("#7df5ff"), 0.8, 34.0)


func _physics_process(delta: float) -> void:
	var dt: float = delta * (Tiempo.mundo if enemigo else 1.0)
	_t += dt
	vida -= dt
	global_position += vel * dt
	if vida <= 0.0 or arena.en_pared(global_position, 8.0):
		reventar()
		return
	if enemigo:
		if global_position.distance_to(arena.jugador.global_position) < 30.0 and arena.jugador.recibir_proyectil(self):
			reventar()
	else:
		arena.fx.soltar(global_position, -vel.normalized(), 0.4, 120.0, Color("#7df5ff"), 5.0, 0.25, 34.0)
		for e in arena.enemigos.duplicate():
			if e.vida > 0.0 and e.global_position.distance_to(global_position) < e.radio + 22.0:
				e.recibir(dano, vel.normalized(), {"empuje": 260.0, "postura": 40.0, "lanza": 480.0, "fuerte": true, "tipo": "devuelto"})
				Tiempo.parar(0.06)
				Tiempo.temblar(0.3)
				Sonido.tocar("golpe_fuerte")
				reventar()
				return
	queue_redraw()


func reventar() -> void:
	arena.fx.chispas(global_position, Vector2.UP, 10, Color("#8be04a") if enemigo else Color("#7df5ff"), PI, 34.0, 220.0)
	queue_free()


func _draw() -> void:
	draw_set_transform(Vector2(0, 0), 0.0, Vector2(1, 0.45))
	draw_circle(Vector2.ZERO, 10.0, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2(0, -34))
	var c := Color("#8be04a") if enemigo else Color("#7df5ff")
	var osc := Color("#2f6b1e") if enemigo else Color("#1f7fb0")
	var cola := -vel.normalized()
	for i in 4:
		var s := 14.0 - i * 3.0
		draw_rect(Rect2((cola * i * 9.0 - Vector2(s, s) * 0.5).snapped(Vector2(2, 2)), Vector2(s, s)), osc)
	draw_rect(Rect2(-9, -9, 18, 18), osc)
	draw_rect(Rect2(-7, -7, 14, 14), c)
	draw_rect(Rect2(-5, -5, 6, 4), Color.WHITE)
