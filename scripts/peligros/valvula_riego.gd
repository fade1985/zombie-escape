# Una válvula de riego del invernadero de la torre (21 dic, el dueño; planta_madre.gd): hay tres, una en la pared de arriba de cada
# estancia pequeña (germinación, secadero y vestíbulo de trasplantes). Riegan a la planta madre. Empiezan envueltas en sus raíces;
# cuando a la planta le bajan la vida hasta un umbral, suelta una al azar (soltar: abierta, chorreando; 22 dic, el dueño: sin «!» encima) y
# se vuelve inmune hasta que Johnny la cierra. Se usa como los muebles (22 dic, el dueño; zona_usar.gd): delante de ella, con su
# contorno amarillo, la E, el B del mando o el botón «Cerrar» del móvil; solo mientras está abierta. Cerrada, ya no se abre.
# Los dibujos, de GPT (assets/sources/planta-madre-gpt, reducidos con tools/muebles_gpt.py): cerrada, abierta y envuelta, encajados
# uno encima de otro. El nodo va en el pie de la pared, en "cosas", para ordenarse con la cara del muro, y con la luz de su sala.
# {x, y (el pie de la pared), alcance, sala, estado} en los datos de la planta madre (peligros.gd)
extends Node2D

const ZONA_USAR := preload("res://scripts/mapa/zona_usar.gd")
const DIBUJOS := {"cerrada": preload("res://assets/sprites/valvula-riego-cerrada.png"),
	"abierta": preload("res://assets/sprites/valvula-riego-abierta.png"),
	"envuelta": preload("res://assets/sprites/valvula-riego-envuelta.png")}
const ABAJO := 14.0          # lo que baja la tubería por el suelo, por delante del pie de la pared (se mete en el suelo)
const AGUA := [Color("#9fd8ff"), Color("#e8f6ff"), Color("#5fb0e8")]
const RAIZ := [Color("#6b5a4a"), Color("#4a3c32"), Color("#7a2f8f")]

var datos: Dictionary
var planta: Node
var mapa: Node
var sprite: Sprite2D
var zona: Area2D             # delante de ella: ahí se usa (zona_usar.gd)
var sacude := 0.0
var gotea := 0.0


func montar(d: Dictionary, p: Node, m: Node) -> void:
	datos = d
	planta = p
	mapa = m
	name = "ValvulaRiego"   # no-tr (nombre de nodo)
	position = Vector2(d.x, d.y + 1)
	sprite = Sprite2D.new()
	sprite.centered = false
	sprite.scale = Vector2(2, 2)
	add_child(sprite)
	# la zona de delante, la misma que la del armarito y el cuadro eléctrico
	zona = ZONA_USAR.new()
	zona.montar_rect(Rect2(-46, -11, 92, d.alcance + 10))
	zona.al_pie = true
	zona.cierra = true
	zona.puede = func() -> bool: return datos.estado == "abierta"
	add_child(zona)
	zona.usar.connect(cerrar)
	poner()
	set_meta("sala", d.sala)   # (con la luz de lo que está en un muro, como la planta madre)


func poner() -> void:
	var tex: Texture2D = DIBUJOS[datos.estado]
	sprite.texture = tex
	sprite.offset = Vector2(-tex.get_width() / 2.0, -tex.get_height() + ABAJO / 2.0)
	# el contorno es una copia del dibujo que había al montarla: que siga al de ahora
	if zona.contorno:
		zona.contorno.texture = tex
		zona.contorno.offset = sprite.offset


# La planta la suelta: las raíces se apartan y el agua sale a presión
func soltar() -> void:
	datos.estado = "abierta"
	poner()
	sacude = 0.4
	Sonido.tocar("crujido")
	Sonido.tocar("siseo")
	for i in 16:
		Particulas.soltar(self, global_position + Vector2(randf_range(-16, 16), -randf_range(20, 120)),
			Vector2(randf_range(-160, 160), randf_range(-120, 40)), RAIZ[i % 3], randf_range(3, 5), 0.5)


func _physics_process(delta: float) -> void:
	sacude = maxf(0.0, sacude - delta)
	sprite.position.x = (2.0 if int(sacude * 30.0) % 2 == 1 else 0.0) if sacude > 0.0 else 0.0
	if datos.estado != "abierta":
		return
	# chorrea mientras está abierta
	gotea -= delta
	if gotea <= 0.0:
		gotea = 0.12
		var lado := -1.0 if randf() < 0.5 else 1.0
		Particulas.soltar(self, global_position + Vector2(lado * 12.0, -randf_range(50, 80)),
			Vector2(lado * randf_range(40, 110), randf_range(-60, 10)), AGUA.pick_random(), 2, 0.4)


# Johnny la cierra: la rueda gira (se sacude), deja de salir agua y la planta se marchita un poco más
func cerrar() -> void:
	if datos.estado != "abierta":
		return
	datos.estado = "cerrada"
	poner()
	sacude = 0.3
	Sonido.tocar("palanca")
	Sonido.tocar("siseo")
	for i in 8:
		Particulas.soltar(self, global_position + Vector2(0, -60), Vector2(randf_range(-70, 70), randf_range(-80, 20)),
			AGUA[i % 2], 2, 0.3)
	if is_instance_valid(planta):
		planta.valvula_cerrada()
