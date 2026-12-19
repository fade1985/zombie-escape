# La ducha de aire del laboratorio de la torre (19 dic, el dueño): la descontaminación por la que se pasa del vestuario a la sala de
# producción. Es una puerta de dentro como las demás (puerta_bano.gd, "libre": choca cerrada, tapa la luz y lo de dentro, la abre Johnny
# arrimándose y los zombis empujándola), pero con otro dibujo y automática:
#   - un marco de acero metido en la pared (ducha-aire.png, de tools/ducha_aire.py, del dibujo de GPT) y dos hojas de cristal que se
#     meten hacia los lados, detrás de los postes;
#   - se cierra sola cuando no queda nadie cerca (CIERRA): no hace falta usarla a mano;
#   - al pasar Johnny, limpia (LIMPIA segundos): chorros de aire de las boquillas, su resplandor azul, el polvo que se le desprende y la
#     luz del dintel en rojo; al terminar, otra vez en verde. No le frena ni le encierra.
# La pone mapa.gd (poner_hojas)
extends "res://scripts/mapa/puerta_bano.gd"

const DIBUJO_MARCO := preload("res://assets/sprites/ducha-aire.png")
const HOJA_A := preload("res://assets/sprites/ducha-aire-hoja-a.png")
const HOJA_B := preload("res://assets/sprites/ducha-aire-hoja-b.png")
const CHORROS := preload("res://assets/sprites/ducha-aire-chorros.png")   # 8 cuadros, uno al lado del otro
const CUADROS := 8
const PASO_CUADRO := 0.05    # lo que dura cada cuadro de los chorros
const MEDIO_MARCO := 44.0    # la mitad de lo que mide el marco de ancho, en unidades (los neones de la pared se cortan ahí: mapa.gd)
const PIE := 8.0             # lo que sale del pie de la pared hacia la sala de abajo (así no pasa por encima del tabique)
const HUECO_HOJAS := Vector2(14, 14)   # dónde empiezan las hojas en el dibujo, en unidades
const LAMPARA := Vector2(44, 7)        # el centro de la luz del dintel, en unidades
const ROJA := Color("#ff3b3b")
const VERDE := Color("#4be07a")
const AZUL := Color("#8fd0ff")
const LIMPIA := 1.5          # lo que dura la limpieza, en segundos
const ANTES := 14.0          # a cuánto del hueco empieza
const CIERRA := 1.2          # los segundos que espera sin nadie cerca para cerrarse
const LEJOS := 24.0          # y lo lejos que hay que irse (además del arrimo)

var ciclo := 0.0             # lo que le queda de limpiar
var dentro := false          # Johnny está pasando (hasta que no sale, no vuelve a empezar)
var sola := 0.0              # el tiempo que lleva abierta sin nadie cerca
var polvo := 0.0
var luces: Node2D            # la luz del dintel y los chorros: lucen por sí mismos
var foco: PointLight2D       # el resplandor azul, solo mientras limpia


func montar(datos: Dictionary) -> void:
	sonido = "corredera"
	super(datos)
	luces = Node2D.new()
	var material_ := CanvasItemMaterial.new()
	material_.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	luces.material = material_
	luces.draw.connect(pintar_luces)
	add_child(luces)
	foco = PointLight2D.new()
	foco.texture = Luz.TEXTURA
	foco.texture_scale = 110.0 / 128.0
	foco.color = AZUL
	foco.range_item_cull_mask = Luz.TODAS
	foco.position = Vector2(0, -8)
	foco.enabled = false
	add_child(foco)


# Automática: ni se abre ni se cierra a mano
func poner_uso() -> void:
	pass


# La esquina de arriba a la izquierda del dibujo
func esquina() -> Vector2:
	return Vector2(-DIBUJO_MARCO.get_width(), caja.end.y - position.y + PIE - DIBUJO_MARCO.get_height() * 2.0)


func _physics_process(delta: float) -> void:
	super(delta)
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	var pasa := johnny != null and caja.grow_individual(0, ANTES, 0, ANTES).has_point(johnny.global_position)
	if pasa and not dentro and abriendo and ciclo <= 0.0:
		ciclo = LIMPIA
		Sonido.tocar("ducha_aire")
	dentro = pasa
	if abriendo and abierta >= 1.0:
		sola = 0.0 if alguien_cerca() else sola + delta
		if sola >= CIERRA:
			sola = 0.0
			cerrar()


func alguien_cerca() -> bool:
	var zona := arrimo.grow(LEJOS)
	for grupo in ["jugador", "aliados", "zombis"]:
		for c in get_tree().get_nodes_in_group(grupo):
			if c is Node2D and c.get("estado") != "muerto" and zona.has_point(c.global_position):
				return true
	return false


func _process(delta: float) -> void:
	super(delta)
	if ciclo <= 0.0:
		return
	ciclo = maxf(0.0, ciclo - delta)
	foco.enabled = ciclo > 0.0
	foco.energy = 0.9 * fuerza()
	luces.queue_redraw()
	polvo -= delta
	if dentro and polvo <= 0.0:
		polvo = 0.04
		soltar_polvo()


# Lo fuerte que soplan los chorros: entran de golpe y se van apagando al final
func fuerza() -> float:
	return clampf((LIMPIA - ciclo) / 0.12, 0.0, 1.0) * clampf(ciclo / 0.35, 0.0, 1.0)


# El polvo que se le desprende a Johnny: motas blancas azuladas que salen de él y caen
func soltar_polvo() -> void:
	var johnny := get_tree().get_first_node_in_group("jugador") as Node2D
	if johnny == null:
		return
	for i in 2:
		var lado := -1.0 if randf() < 0.5 else 1.0
		Particulas.soltar(self, johnny.global_position + Vector2(lado * randf_range(6, 16), randf_range(-34, 10)),
			Vector2(lado * randf_range(10, 45), randf_range(15, 70)), Color("#e8f6ff") if randf() < 0.6 else AZUL, 2.0, randf_range(0.35, 0.7))


func pintar_luces() -> void:
	var arriba := esquina()
	var color := ROJA if ciclo > 0.0 else VERDE
	var centro := arriba + LAMPARA
	luces.draw_rect(Rect2(centro - Vector2(6, 4), Vector2(12, 8)), Color(color, 0.25))
	luces.draw_rect(Rect2(centro - Vector2(4, 6), Vector2(8, 12)), Color(color, 0.25))
	luces.draw_rect(Rect2(centro - Vector2(4, 4), Vector2(8, 8)), color)
	luces.draw_rect(Rect2(centro - Vector2(2, 4), Vector2(4, 2)), color.lightened(0.6))
	if ciclo <= 0.0:
		return
	var tam := DIBUJO_MARCO.get_size()
	var cuadro := int((LIMPIA - ciclo) / PASO_CUADRO) % CUADROS
	luces.draw_texture_rect_region(CHORROS, Rect2(arriba, tam * 2.0), Rect2(Vector2(tam.x * cuadro, 0), tam), Color(1, 1, 1, fuerza()))


func _draw() -> void:
	var temblor := sin(tiempo * 70.0) * 2.0 * minf(1.0, golpes / 0.15) if golpes > 0.0 else 0.0
	var arriba := esquina()
	# las hojas, cada una hacia su lado: lo que ya está detrás del poste no se ve
	var tam := HOJA_A.get_size()
	var queda := roundf(tam.x * (1.0 - abierta))   # (píxeles del dibujo que aún se ven)
	if queda > 0.0:
		var en := arriba + HUECO_HOJAS + Vector2(temblor, 0)
		var trozo := Vector2(queda, tam.y)
		draw_texture_rect_region(HOJA_A, Rect2(en, trozo * 2.0), Rect2(Vector2(tam.x - queda, 0), trozo))
		draw_texture_rect_region(HOJA_B, Rect2(en + Vector2((tam.x * 2.0 - queda) * 2.0, 0), trozo * 2.0), Rect2(Vector2.ZERO, trozo))
	draw_texture_rect(DIBUJO_MARCO, Rect2(arriba, DIBUJO_MARCO.get_size() * 2.0), false)
