# La estela del cazador cuando corre a la vista (zombi_cazador.gd; 1 ene 2027, el dueño): copias de sí mismo que se quedan por donde va pasando y se
# borran enseguida, como el rastro del puntero del ratón, de lo rápido que va. Cada una es su dibujo de ese momento, en morado claro y
# con luz propia, que es lo que le da el destello. Se pintan justo detrás de él (y con él, por delante o por detrás de los muebles).
extends Node2D

const CADA := 38.0              # deja una cada tantas unidades que corre (más juntas, se hacían una mancha)...
const DURA := 1.3               # ...y tarda esto en borrarse (corriendo se ven unas siete; el dueño las pidió más largas y brillantes)
const TENUE := 0.8              # lo que se ve la más nueva
const COLOR := Color(0.75, 0.5, 1.7)   # (morado, y por encima de 1: que brille)

var cazador: Node2D
var copias: Array = []          # [el dibujo, dónde, edad]
var ultima := Vector2.INF
var antes := Vector2.ZERO       # dónde estaba él en el paso de antes y en este (para saber dónde se le ve: interpolación)
var ahora := Vector2.ZERO


func _ready() -> void:
	name = "Estela"   # no-tr (nombre de nodo)
	var sin_luz := CanvasItemMaterial.new()
	sin_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	sin_luz.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD   # suman luz a lo de detrás: brillan sin taparlo (tapando, parecían siete leñadores)
	material = sin_luz


# Solo mientras corre y se le ve (invisible, lo suyo es la niebla)
func corriendo() -> bool:
	return cazador.estado == "andar" and not cazador.dormido and cazador.visto >= 1.0 and cazador.fase == 1 \
		and cazador.velocity.length() > cazador.velocidad * 0.5


func _physics_process(_delta: float) -> void:
	antes = ahora if ahora != Vector2.ZERO else global_position
	ahora = global_position
	var sprite: AnimatedSprite2D = cazador.sprite
	if not corriendo():
		ultima = Vector2.INF
	elif ultima == Vector2.INF:
		ultima = sprite.global_position
	elif ultima.distance_to(sprite.global_position) >= CADA:
		ultima = sprite.global_position
		copias.append([sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame), ultima, 0.0])


func _process(delta: float) -> void:
	if copias.is_empty():
		return
	for c in copias:
		c[2] += delta
	copias = copias.filter(func(c): return c[2] < DURA)
	queue_redraw()


func _draw() -> void:
	var sprite: AnimatedSprite2D = cazador.sprite
	var aqui := antes.lerp(ahora, Engine.get_physics_interpolation_fraction())   # (se mueve con él: cada copia, donde se quedó)
	for c in copias:
		draw_set_transform(c[1] - aqui, 0.0, sprite.scale)
		draw_texture(c[0], sprite.offset, Color(COLOR, TENUE * (1.0 - c[2] / DURA)))
	draw_set_transform(Vector2.ZERO)
