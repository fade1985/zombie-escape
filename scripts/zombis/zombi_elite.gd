# La élite electrocutada (31 dic, idea del dueño): un soldado de la tropa de élite de Velaria al que el mutágeno y las descargas de
# los servidores han mutado: torso y brazos verdes al aire, con el casco y los pantalones puestos, y rayos que le recorren el cuerpo
# (rayos_cuerpo.gd). Sale en la Sala de servidores (supervivientes/hackeo.gd) y en la sala de pruebas (F9).
#   - Persigue a Johnny. En cuanto le ve y le tiene a tiro (A_TIRO), se planta y junta las manos: AVISO segundos cargando, con una
#     bola de rayos que crece. Hasta APUNTA le sigue con la mirada; después, ya no gira.
#   - Suelta la descarga (descarga_rebota.gd): recta, rebota dos veces en paredes y muebles y se apaga.
#   - Entre todos no hay nunca más de A_LA_VEZ (cargando o en el aire): son doce y, si no, no habría por dónde esquivar.
#   - No da zarpazos, ni siquiera pegado a Johnny. Cargando, los golpes le quitan vida, pero no se lo cortan (el hielo, el rayo
#     y el gas, sí).
# Números provisionales: se ajustan jugando.
extends Zombi

const A_TIRO := 420.0
const CERCA := 140.0         # mientras descansa, no se acerca más
const AVISO := 0.85
const APUNTA := 0.55
const JUNTAS := 4            # el dibujo del ataque con las manos juntas, donde se queda mientras carga
const SUELTA := 5            # y el de lanzarla
const DURA := 0.35           # lo que se queda con los brazos echados
const ESPERA := 2.4          # de una a otra (y hasta un segundo más, al azar)
const A_LA_VEZ := 4
const ALTO := 44.0           # a qué altura tiene las manos
const LUMBRE := preload("res://escenas/personajes/lumbre_elite.gdshader")

var espera := 0.0
var t_ataque := 0.0
var angulo := 0.0
var rayos: RayosCuerpo
var lumbre: AnimatedSprite2D   # la copia de su dibujo que luce a oscuras
var bola := 0.0              # el radio de la bola de sus manos (0: no la hay)


func _ready() -> void:
	super()
	espera = randf_range(0.3, 2.2)
	lumbre = AnimatedSprite2D.new()
	lumbre.material = ShaderMaterial.new()
	lumbre.material.shader = LUMBRE
	lumbre.sprite_frames = sprite.sprite_frames
	lumbre.centered = false
	lumbre.offset = sprite.offset
	sprite.add_child(lumbre)
	rayos = RayosCuerpo.new()
	rayos.dibujo = sprite
	add_child(rayos)


func _process(_delta: float) -> void:
	lumbre.animation = sprite.animation
	lumbre.frame = sprite.frame
	lumbre.visible = congelado <= 0.0 and estado != "muerto"   # (congelado o muerto, se apaga)


func _physics_process(delta: float) -> void:
	espera -= delta
	rayos.visible = congelado <= 0.0 and estado != "muerto"
	rayos.carga = clampf(t_ataque / AVISO, 0.0, 1.0) if estado == "cargar" else 0.0
	super(delta)
	# la bola de rayos que le crece en las manos mientras carga (el aviso). De espaldas, detrás de él
	var antes := bola
	bola = 2.0 + 5.0 * minf(t_ataque / AVISO, 1.0) if estado == "cargar" else 0.0
	var detras := direccion.begins_with("n")
	rayos.bola = 0.0 if detras else bola
	rayos.manos = manos()
	if detras or antes > 0.0:
		queue_redraw()
	if estado != "cargar" and is_in_group("descargas"):   # (se la han cortado: el hielo, el gas…)
		remove_from_group("descargas")


func andar(delta: float, johnny: Node2D) -> void:
	if diana:
		quedarse(delta, johnny)
		return
	var ve := se_ve(johnny)
	if espera <= 0.0 and ve and distancia_a(johnny) < A_TIRO and not en_puerta():
		if DescargaRebota.cuantas(get_tree()) < A_LA_VEZ:
			estado = "cargar"
			add_to_group("descargas")   # (cuenta desde que carga)
			t_ataque = 0.0
			mirar_hacia(johnny.global_position - global_position)
			angulo = (johnny.global_position - global_position).angle()
			poner_animacion("ataque", true)
			Sonido.tocar("chisporroteo")
			return
		espera = randf_range(0.3, 0.9)
	if ve and distancia_a(johnny) < CERCA:
		pedir_velocidad(Vector2.ZERO)
		mirar_hacia(johnny.global_position - global_position)
		poner_animacion("reposo")
		return
	ir_hacia(delta, camino_hacia(johnny.global_position), velocidad)


func estado_propio(delta: float, johnny: Node2D) -> void:
	pedir_velocidad(Vector2.ZERO)
	t_ataque += delta * (ritmo if estado == "cargar" else 1.0)
	if estado == "cargar":
		if johnny and t_ataque < APUNTA:
			mirar_hacia(johnny.global_position - global_position)
			angulo = (johnny.global_position - global_position).angle()
			poner_animacion("ataque")
		if sprite.frame >= JUNTAS:
			sprite.pause()
			sprite.frame = JUNTAS
		if t_ataque >= AVISO:
			soltar()
	elif estado == "soltar" and t_ataque >= DURA:
		estado = "andar"
		espera = randf_range(ESPERA, ESPERA + 1.0) / ritmo   # (con la mejora del VD-7, menos)


func soltar() -> void:
	estado = "soltar"
	t_ataque = 0.0
	remove_from_group("descargas")
	sprite.play()
	sprite.frame = SUELTA
	var d := DescargaRebota.new()
	d.dueno = self
	d.position = global_position
	d.velocidad = Vector2.from_angle(angulo) * DescargaRebota.VELOCIDAD
	get_parent().add_child(d)
	Sonido.tocar("rayo")
	Luz.destello(get_parent(), global_position + manos(), 130.0, 0.25, 0.8, Color("#7fe4ff"))


# Dónde tiene las manos juntas, desde su centro
func manos() -> Vector2:
	return Vector2.from_angle(angulo) * Vector2(18, 10) + Vector2(0, -ALTO)


func _draw() -> void:
	if bola > 0.0 and direccion.begins_with("n"):
		DescargaRebota.pintar_bola(self, manos(), bola)


func morir() -> void:
	if is_in_group("descargas"):
		remove_from_group("descargas")
	bola = 0.0
	rayos.visible = false
	queue_redraw()
	super()


# Un golpe le quita vida, pero no le corta el ataque
func encogerse() -> void:
	if estado == "cargar" or estado == "soltar":
		velocity = Vector2.ZERO
		return
	super()
