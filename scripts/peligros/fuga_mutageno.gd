# El humo de la fuga de mutágeno del laboratorio (19 dic, el dueño) y las máquinas que revientan. Lo maneja la cinemática
# (personal_laboratorio.gd):
#   - reventar(mueble): su explosión morada; la máquina se queda rota (romper), rodeada de su mutágeno y soltando humo y chispas.
#   - el humo sale de las máquinas reventadas y va llenando la sala y después las demás: bocanadas repartidas por el suelo de cada
#     estancia, que aparecen según les llega. Unas van por debajo de los personajes y otras, más flojas, por encima.
#   - aclarar(): se queda en un poco de humo por el suelo, para que se vea bien la pelea; irse(): se va del todo.
# No hace daño. Sus dibujos, de PixelLab (tools/fuga_laboratorio.py)
extends Node2D

const ESTALLIDO := preload("res://assets/sprites/estallido-mutageno.png")
const HUMO := preload("res://assets/sprites/humo-mutageno.png")
const CRISTALES := preload("res://assets/sprites/cachos-cristal-chico.png")   # (más pequeños que los de los tanques de mutágeno)
const CHARCO := preload("res://escenas/armas/charco.tscn")
# El mutágeno de sus probetas que se derrama alrededor de cada máquina: [a cuánto de su centro, lo grande que es (el de un tanque, 1)]
const CHARCOS := {"lablinea": [[-64.0, 0.77], [64.0, 0.77]], "labcabina": [[0.0, 1.0]], "labbrazo": [[0.0, 0.77]], "labguantes": [[0.0, 0.77]]}
const LADO := 96.0
const CADA := 82.0           # lo que separa una bocanada de la de al lado
const CORRE := 230.0         # lo deprisa que se extiende el humo (unidades por segundo)
const ABAJO := 0.62          # lo que tapan las bocanadas de debajo de los personajes, con todo el humo...
const ARRIBA := 0.34         # ...y las de encima
const QUEDA := 0.22          # lo que queda de las de abajo al aclararse (las de encima se van)
const MORADO := Color("#8a3fe0")
const CHISPAS := [Color("#ffffff"), Color("#e6cdff"), Color("#c898fa")]

var mapa: Node
var bocanadas: Array = []    # {pos, sala, llega, fase, espejo, encima}
var rotas: Array = []        # las máquinas reventadas
var estallidos: Array = []   # {nodo, t}
var t := -1.0                # lo que lleva saliendo humo (-1: aún no)
var fuerza_abajo := ABAJO
var fuerza_arriba := ARRIBA
var encima: Node2D           # donde se pintan las bocanadas de encima


func montar(m: Node) -> void:
	mapa = m
	name = "FugaMutageno"   # no-tr (nombre de nodo)
	z_index = -1             # por debajo de los personajes y los muebles
	var luce := CanvasItemMaterial.new()
	luce.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED   # (que se vea a oscuras)
	material = luce
	encima = Node2D.new()
	encima.material = luce
	encima.z_index = 5
	encima.draw.connect(pintar.bind(true))
	add_child(encima)


# Empieza a salir humo desde "foco": a cada estancia le llega según lo lejos que está. Y una bocanada encima de cada uno de los que
# hablan ("tapa", en la estancia "sala"), que se les vea entre el gas como al resto
func soltar(foco: Vector2, tapa: Array, sala: int) -> void:
	t = 0.0
	var dado := RandomNumberGenerator.new()
	dado.seed = 19
	for s in mapa.sitio.apt.salas:
		var zona := Rect2(Vector2(s.c0, s.f0) * 32.0, Vector2(s.ancho, s.fondo) * 32.0).grow_individual(-56, -40, -56, -56)
		var cols := maxi(1, roundi(zona.size.x / CADA) + 1)
		var filas := maxi(1, roundi(zona.size.y / CADA) + 1)
		for f in filas:
			for c in cols:
				var pos := zona.position + Vector2(zona.size.x * c / maxf(1.0, cols - 1), zona.size.y * f / maxf(1.0, filas - 1))
				pos += Vector2(dado.randf_range(-20, 20), dado.randf_range(-16, 16))
				bocanadas.append({"pos": pos, "sala": s.id, "llega": pos.distance_to(foco) / CORRE, "fase": dado.randf() * 8.0,
					"espejo": dado.randf() < 0.5, "encima": (c + f) % 2 == 1})
	for pos in tapa:
		bocanadas.append({"pos": pos + Vector2(dado.randf_range(-12, 12), 0), "sala": sala, "llega": pos.distance_to(foco) / CORRE,
			"fase": dado.randf() * 8.0, "espejo": dado.randf() < 0.5, "encima": true})


func aclarar() -> void:
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "fuerza_abajo", QUEDA, 4.0)
	tw.tween_property(self, "fuerza_arriba", 0.0, 2.5)


# Sin cinemática (ya vista): el humo, como queda al aclararse, con las máquinas ya rotas soltando chispas
func ya_aclarado(maquinas: Array, sala: int) -> void:
	rotas = maquinas
	soltar(maquinas[0].position if not maquinas.is_empty() else Vector2.ZERO, [], sala)
	t = 60.0   # (ya ha llegado a todas partes)
	fuerza_abajo = QUEDA
	fuerza_arriba = 0.0


func irse() -> void:
	create_tween().tween_property(self, "fuerza_abajo", 0.0, 3.0)
	rotas.clear()


# Una máquina revienta: la explosión, justo delante de ella, los cristales que saltan y el destello
func reventar(mueble: Node2D) -> void:
	rotas.append(mueble)
	romper(mueble, mapa.cosas)
	var s := Sprite2D.new()
	s.texture = ESTALLIDO
	s.hframes = 5
	s.vframes = 3
	s.centered = false
	s.offset = Vector2(-48, -86)
	s.scale = Vector2(2, 2)
	s.position = Vector2(0, -24)
	s.material = material
	var pie := Node2D.new()   # (en el pie de la máquina, un pelo por delante, para que la tape)
	pie.position = mueble.position + Vector2(0, 2)
	pie.add_child(s)
	mapa.cosas.add_child(pie)
	estallidos.append({"nodo": pie, "dibujo": s, "t": 0.0})
	Sonido.tocar("explosion")
	Sonido.tocar("cristal")
	Temblor.temblar(13.0)
	Luz.destello(self, mueble.position + Vector2(0, -30), 260.0, 0.7, 1.3, Color("#b070ff"))
	Cachos.lanzar(mapa.cosas, mueble.position + Vector2(0, 6), 16, {"hoja": CRISTALES, "color": MORADO, "efecto": "sangre-morada", "salpicones": 30,
		"mancha": 0.0})


# La deja rota, también al volver al sitio: su dibujo roto (mueble-<tipo>-rota.png), las pantallas apagadas para siempre
# (luz_mueble.gd) y el mutágeno de sus probetas por el suelo a su alrededor (como el de los tanques: especimenes.gd, poner_charco)
static func romper(mueble: Node2D, cosas: Node) -> void:
	var dibujo: Sprite2D = mueble.get_node("Sprite")
	dibujo.texture = load("res://assets/sprites/mueble-%s-rota.png" % mueble.datos.tipo)
	dibujo.offset.y = -dibujo.texture.get_height()   # (el brazo caído la deja más baja)
	var luz := mueble.get_node_or_null("Luz")
	if luz:
		luz.visible = false
	for c in CHARCOS.get(mueble.datos.tipo, []):
		var charco: Node2D = CHARCO.instantiate()
		charco.tipo = "mutageno"
		charco.escala = c[1]
		charco.position = mueble.position + Vector2(c[0], -mueble.datos.h / 2.0 + 8.0)
		cosas.add_child(charco)
		charco.z_index = -6   # (_ready lo pone en -1: aquí, por debajo del humo y de los muebles)
		charco.z_as_relative = false


func _process(delta: float) -> void:
	for e in estallidos:
		e.t += delta
		var f := int(e.t * 14.0)
		if f >= 13:
			e.nodo.queue_free()
		else:
			e.dibujo.frame = f
	estallidos = estallidos.filter(func(e): return e.t * 14.0 < 13.0)
	if t < 0.0:
		return
	t += delta
	for m in rotas:   # las máquinas reventadas, echando chispas y humillo
		if not is_instance_valid(m) or mapa.niebla.get(m.zona, 0.0) > 0.5:
			continue
		if randf() < 5.0 * delta:
			for i in 4:
				Particulas.soltar(self, m.position + Vector2(randf_range(-26, 26), randf_range(-50, -24)),
					Vector2(randf_range(-70, 70), randf_range(-110, -30)), CHISPAS[i % 3], 2, randf_range(0.25, 0.5))
		if randf() < 9.0 * delta:
			Particulas.soltar(self, m.position + Vector2(randf_range(-20, 20), -44), Vector2(randf_range(-8, 8), randf_range(-46, -26)),
				Color(MORADO.lightened(randf() * 0.35), 0.7), 2.0 * randi_range(2, 4), randf_range(0.7, 1.2))
	queue_redraw()
	encima.queue_redraw()


func _draw() -> void:
	pintar(false)


func pintar(las_de_encima: bool) -> void:
	var lienzo: Node2D = encima if las_de_encima else self
	var fuerza := fuerza_arriba if las_de_encima else fuerza_abajo
	if t < 0.0 or fuerza <= 0.01:
		return
	for b in bocanadas:
		if b.encima != las_de_encima or t < b.llega or mapa.niebla.get(b.sala, 0.0) >= 1.0:
			continue
		var k := smoothstep(0.0, 1.4, t - b.llega)
		var f := int(t * 5.0 + b.fase) % 8
		# deriva despacio alrededor de su sitio, en píxeles del dibujo
		var pos: Vector2 = b.pos + Vector2(sin(t * 0.5 + b.fase) * 14.0, cos(t * 0.37 + b.fase * 2.0) * 8.0 + (1.0 - k) * 26.0)
		pos = (pos / 2.0).round() * 2.0
		lienzo.draw_set_transform(pos, 0.0, Vector2(-1.0 if b.espejo else 1.0, 1.0))
		lienzo.draw_texture_rect_region(HUMO, Rect2(-LADO, -LADO, LADO * 2.0, LADO * 2.0),
			Rect2(f % 4 * LADO, f / 4 * LADO, LADO, LADO), Color(0.85, 0.82, 0.9, fuerza * k))
	lienzo.draw_set_transform(Vector2.ZERO)
