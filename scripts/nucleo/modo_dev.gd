# El modo dev: la tecla F10 (con el mando, los dos sticks pulsados a la vez: L3 + R3), desde cualquier sitio (solo vale en el editor, las pruebas y las versiones de prueba de la
# web), abre su panel (ui/panel_dev.gd). Aquí está lo que hacen sus botones:
#   Viajar       a cualquier sitio de cualquier planta de cualquier edificio, aunque su puerta esté cerrada
#   Johnny       invencible, munición sin fin, matar de un golpe, atravesar paredes, correr, puertas abiertas...
#                y dar o quitar armas, lanzables, munición, curas, comida, materiales, la llave, dólares y mutágeno
#   Enemigos y Pruebas   lo de la sala de pruebas (sala_armas.gd), que hasta el 23 dic tenía su propio panel y su tecla (F9)
# En la sala de pruebas, lo que solo cambia a Johnny (tocar) no activa nada: al salir, vuelve a estar como entró
# (salir_de_sala, y las armas y la mochila, sala_armas.gd). Fuera de ella, o con lo que cambia la partida: al usar lo primero (activar), la partida pasa a ser de prueba: todo se guarda en una copia en la memoria
# (Guardado.en_memoria) que se tira al salir de la partida. El archivo se queda como estaba, también la partida a medias.
# Es una herramienta: sus textos no se traducen
class_name ModoDev
extends Node

const PANEL := preload("res://scripts/ui/panel_dev.gd")
const CORRER := 2.2   # cuánto más deprisa anda con «Correr más»

var partida: Node
var panel := PANEL.new()
var activo := false        # ya se ha usado algo: esta partida no se guarda
var copia_mia := false     # la copia en la memoria la ha puesto el modo dev (y no el reto de prueba, garaje.gd)
var puertas := false       # «Puertas abiertas»: ninguna se cierra ni pide llave
var mascara := -1          # con qué chocaba Johnny antes de «Atravesar paredes» (-1: no está puesto)
var de_antes := {}         # cómo estaba Johnny antes de tocarle en la sala de pruebas (tocar)
var ordenes := {}          # el minijefe de cada planta de los edificios en los que no se está


func preparar(p: Node) -> void:
	partida = p
	name = "ModoDev"
	panel.dev = self
	panel.partida = p
	add_child(panel)


# ¿Es F10 o, con el mando, L3 + R3 (el segundo stick que se pulsa, con el otro ya pulsado)? Abre y cierra el panel
static func lo_pide(evento: InputEvent) -> bool:
	if evento is InputEventKey:
		return evento.pressed and not evento.echo and evento.keycode == KEY_F10
	if not (evento is InputEventJoypadButton and evento.pressed):
		return false
	var otro: int = {JOY_BUTTON_LEFT_STICK: JOY_BUTTON_RIGHT_STICK, JOY_BUTTON_RIGHT_STICK: JOY_BUTTON_LEFT_STICK}.get(evento.button_index, -1)
	return otro >= 0 and Input.is_joy_button_pressed(evento.device, otro)


func abrir_panel() -> void:
	var p := partida
	if p.terminada or p.cambiando or not p.johnny.vivo or p.presentacion.activa or p.johnny.escena \
			or is_instance_valid(p.llegada) or get_tree().paused:
		return
	get_tree().paused = true
	panel.abrir()


# Desde ahora, esta partida es de prueba
func activar() -> void:
	if activo:
		return
	activo = true
	partida.guarda_partida = false
	if Guardado.en_memoria.is_empty():
		Guardado.en_memoria = Guardado.cargar_archivo()
		copia_mia = true
	var letrero := Label.new()
	letrero.name = "Dev"
	letrero.theme = Tema.crear()
	letrero.text = "DEV"
	letrero.add_theme_color_override("font_color", Tema.AMARILLO)
	letrero.position = Vector2(12, 8)
	partida.get_node("Pantalla").add_child(letrero)


# ¿Está en la sala de pruebas (no en la exposición)?
func en_sala() -> bool:
	return sala() != null


func sala() -> SalaArmas:
	if partida.aqui != partida.planta.armas:
		return null
	for n in partida.mapa.get_children():
		if n is SalaArmas:
			return n
	return null


# Antes de cambiar algo que solo es de Johnny: en la sala de pruebas se apunta cómo estaba; fuera, la partida es de prueba
func tocar() -> void:
	if activo:
		return
	if not en_sala():
		activar()
	elif de_antes.is_empty():
		var j: Node2D = partida.johnny
		de_antes = {"invencible": j.invencible, "golpe_letal": j.golpe_letal, "rapidez_dev": j.rapidez_dev, "vida": j.vida,
			"tercios": j.tercios}


# Johnny se va de la sala de pruebas (sala_armas.gd): fuera los trucos, y sin salir más sano de lo que entró. Si la partida
# ya es de prueba, se los queda
func salir_de_sala() -> void:
	if not activo and not de_antes.is_empty():
		var j: Node2D = partida.johnny
		for k in ["invencible", "golpe_letal", "rapidez_dev"]:
			j.set(k, de_antes[k])
		if mascara >= 0:
			j.collision_mask = mascara
			mascara = -1
		j.tercios = mini(j.tercios, de_antes.tercios)
		j.vida = mini(j.vida, de_antes.vida)
		j.vida_cambiada.emit(j.vida, j.stats.vida_max)
	de_antes = {}


# La partida se va: vuelve el guardado de verdad (si detrás viene el reto de prueba, la copia ya es la suya)
func al_salir() -> void:
	if copia_mia and not Garaje.prueba:
		Guardado.olvidar_memoria()
	copia_mia = false


# ═════════════ Viajar ═════════════

func orden_de(edificio: String) -> Array:
	if edificio == partida.edificio:
		return partida.orden_jefes
	if not ordenes.has(edificio):
		ordenes[edificio] = Edificios.datos(edificio).get("minijefes", []).duplicate()
		ordenes[edificio].shuffle()
	return ordenes[edificio]


# Cómo es la planta "num" de ese edificio, sin ir todavía: {edificio, num, planta}. En la que se está, ella misma, con todo
# como esté. "pedido", lo que tiene que haber en ella: {"tienda": tipo} o {"jefe": tipo}
func mirar(edificio: String, num: int, pedido := {}) -> Dictionary:
	if pedido.is_empty() and edificio == partida.edificio and num == partida.planta.num:
		return {"edificio": edificio, "num": num, "planta": partida.planta}
	var ed := Edificios.datos(edificio)
	var orden := orden_de(edificio)
	if pedido.has("jefe"):
		var i := orden.find(pedido.jefe)
		orden[i] = orden[num - 1]
		orden[num - 1] = pedido.jefe
	var jefe: String = ed.final if num == Planta.PLANTAS else orden[num - 1] if num <= orden.size() else ""
	if not partida.ZOMBIS.has(jefe):
		jefe = ""
	if ed.generador == "tienda" and Planta.joyeria_planta == 0:
		Planta.joyeria_planta = randi_range(2, Planta.PLANTAS - 1)
	var fija := Planta.tienda_fija
	var tienda: String = pedido.get("tienda", "")
	if tienda != "":
		if ed.generador == "departamento":
			Planta.departamento_forzado = tienda
		elif tienda == "joyeria":
			Planta.joyeria_planta = num
		else:
			Planta.tienda_fija = {"planta": num, "tienda": tienda, "sala": "bano", "cuarto": ""}
	var hecha := Planta.generar(num, edificio, jefe)
	Planta.departamento_forzado = ""
	Planta.tienda_fija = fija
	if tienda != "":
		for s in hecha.sitios:
			for p in s.get("peligros", []) if s.get("tienda", "") == tienda and edificio == "torre" else []:
				p.prueba = true   # (su cinemática sale aunque ya se haya visto, como al probarla)
	return {"edificio": edificio, "num": num, "planta": hecha}


# Otras salas para las plantas a las que aún no se ha ido
func otro_sorteo() -> void:
	activar()
	Planta.semilla = randi_range(1, 2000000000)
	partida.semilla_propia = true


# A ese sitio de una planta de mirar()
func viajar(vista: Dictionary, sitio: int) -> void:
	if Garaje.activo:
		return
	activar()
	var p := partida
	if p.en_pruebas():
		for sala in get_tree().get_nodes_in_group("sala_pruebas"):
			sala.quedarse_con_lo_de_aqui()
	p.de_pruebas = {}
	if not is_same(vista.planta, p.planta):
		if p.edificio != vista.edificio:
			var orden := orden_de(vista.edificio)
			ordenes[p.edificio] = p.orden_jefes
			p.edificio = vista.edificio
			p.ed = Edificios.datos(p.edificio)
			p.orden_jefes = orden
			Sonido.edificio = p.edificio
		p.nueva_planta(vista.num, vista.planta)
	var a_la_entrada: bool = sitio == 0 and p.planta.sitios[0].tipo in ["pasillo", "jefe"]
	await p.montar(sitio, p.puerta_de_llegada() if a_la_entrada else 0)


# A la sala de pruebas, también desde la exposición (desde ahí, «Volver» sigue llevando adonde se estaba)
func ir_a_sala() -> void:
	if partida.en_pruebas():
		if not en_sala():
			await partida.montar(partida.planta.armas, 0)
		return
	await partida.pruebas()


# El sitio de esa planta con lo pedido (-1, ninguno)
func sitio_de(planta: Dictionary, pedido: Dictionary) -> int:
	for i in planta.sitios.size():
		var s: Dictionary = planta.sitios[i]
		if (pedido.has("jefe") and s.tipo == "jefe") or (pedido.has("tienda") and s.tipo != "jefe" and s.get("tienda", "") == pedido.tienda):
			return i
	return -1


# ═════════════ Dios ═════════════

func poner_invencible(si: bool) -> void:
	tocar()
	partida.johnny.invencible = si


func poner_sin_fin(si: bool) -> void:
	if en_sala():
		sala().con_sin_fin(si)   # (la de la sala, que al salir se quita)
		return
	activar()
	partida.johnny.municion_sin_fin = si


func poner_letal(si: bool) -> void:
	tocar()
	partida.johnny.golpe_letal = si


func poner_correr(si: bool) -> void:
	tocar()
	partida.johnny.rapidez_dev = CORRER if si else 1.0


func poner_atravesar(si: bool) -> void:
	tocar()
	var johnny: Node2D = partida.johnny
	if si == (mascara >= 0):
		return
	if si:
		mascara = johnny.collision_mask
		johnny.collision_mask = 0
		return
	johnny.collision_mask = mascara
	mascara = -1
	# si se ha quedado dentro de un muro o un mueble, o fuera del mapa, al hueco libre más cercano (o a la puerta)
	if johnny.encerrado() or partida.mapa.zona_en(johnny.position) < 0:
		var hueco: Vector2 = johnny.hueco_libre()
		if hueco == Vector2.INF:
			johnny.position = partida.mapa.puertas[0].llegada()
		else:
			johnny.global_position = hueco


func poner_puertas(si: bool) -> void:
	activar()
	puertas = si
	abrir_puertas()
	if si:
		partida.cerrada = false
	partida.actualizar_puertas()


# Con «Puertas abiertas», fuera las cerraduras de esta planta (las que no llevan a ningún sitio, no). No vuelven
func abrir_puertas() -> void:
	if not puertas:
		return
	for s in partida.planta.sitios:
		for salida in s.get("salidas", []):
			if salida.cerrojo != "nunca":
				salida.cerrojo = ""


func curar() -> void:
	tocar()
	var j: Node2D = partida.johnny
	j.tercios = 3
	j.vida = j.stats.vida_max
	j.estados = {}
	j.vida_cambiada.emit(j.vida, j.stats.vida_max)


# Un golpe enorme a cada zombi de aquí. Los que en ese momento son inmunes (algunos jefes) aguantan
func matar_todos() -> void:
	tocar()
	for z in get_tree().get_nodes_in_group("zombis"):
		if is_instance_valid(z) and z.has_method("recibir_golpe"):
			z.recibir_golpe(int(partida.johnny.DANO_LETAL), Vector2.RIGHT)


# Fuera todos los zombis y jefes de aquí (menos la diana), sin que cuenten como muertos
func borrar_zombis() -> void:
	tocar()
	var s := sala()
	for z in get_tree().get_nodes_in_group("zombis"):
		if s == null or z != s.diana:
			z.queue_free()
	partida.get_node("Pantalla/Jefa").hide()


# ═════════════ Inventario ═════════════
# Cada una devuelve lo que ha pasado, para enseñarlo abajo en el panel

func arma(id: String, calidad: int, dar: bool) -> String:
	tocar()
	var j: Node2D = partida.johnny
	if dar:
		partida.llevar_arma(id, calidad, true, false)
		return "En la mano: " + Armas.nombre(id, calidad)
	if id in partida.armas_guardadas:
		partida.armas_guardadas.erase(id)
	elif j.huecos.fuego == id:
		cambiar_hueco("fuego")
	elif j.huecos.cuerpo == id and id != Armas.SIEMPRE.cuerpo:
		cambiar_hueco("cuerpo")
	else:
		return "No la lleva (la fregona no se puede quitar)"
	for d in [j.calidades, j.quedan, j.cargadores]:
		d.erase(id)
	return "Quitada: " + Armas.nombre(id)


# Quita el arma de ese hueco: pasa a la mano la de repuesto o, si no hay, la de siempre
func cambiar_hueco(tipo: String) -> void:
	var j: Node2D = partida.johnny
	var otra: String = partida.repuesto(tipo)
	partida.armas_guardadas.erase(otra)
	if tipo == "fuego":
		j.vaciar_fuego()
	if otra != "" or tipo == "cuerpo":
		j.coger(otra if otra != "" else Armas.SIEMPRE.cuerpo)


func lanzable(id: String, calidad: int, dar: bool) -> String:
	tocar()
	var lz: Lanzables = partida.lanzables
	var k := Lanzables.clave(id, calidad)
	if dar:
		return "+1 " + lz.nombre(k) if lz.meter(k, 1) > 0 else "No cabe: ya lleva %d montones" % Lanzables.MANO
	for i in range(lz.mano.size() - 1, -1, -1):
		if Lanzables.tipo_de(lz.mano[i]) == id:
			var cual: String = lz.nombre(lz.mano[i])
			lz.quitar("l%d" % i, 1)
			return "-1 " + cual
	return "No lleva ninguno"


# La munición que no es un objeto de la mochila (balas, cartuchos...), de hueco en hueco; lo demás, de uno en uno
func objeto(id: String, dar: bool) -> String:
	tocar()
	var j: Node2D = partida.johnny
	var mochila: Array = partida.mochila
	if id in Armas.MUNICION and not id in Objetos.NOMBRES:
		var n: int = Armas.MUNICION[id].hueco
		if dar:
			n = j.meter_municion(id, n)
			return "+%d %s" % [n, Objetos.nombre(id)] if n > 0 else "No cabe más munición"
		n = mini(n, j.cuanta(id))
		j.municion[id] = j.cuanta(id) - n
		if j.municion[id] <= 0:
			j.municion.erase(id)
		return "-%d %s" % [n, Objetos.nombre(id)]
	if not dar:
		if not id in mochila:
			return "No lleva ninguno"
		mochila.erase(id)
		return "-1 " + Objetos.nombre(id)
	if not (j.sitio(id) > 0 if id in Armas.MUNICION else Objetos.cabe(mochila, id)):
		return "No cabe"
	mochila.append(id)
	return "+1 " + Objetos.nombre(id)


func cuantos(id: String) -> int:
	return partida.johnny.cuanta(id) if id in Armas.MUNICION else partida.mochila.count(id)


# Los dólares y el mutágeno van a los ahorrados (los de la copia), que son los que se pueden gastar en el ordenador
func dinero(n: int) -> void:
	activar()
	partida.dolares = 0 if n == 0 else partida.dolares
	partida.ahorrados = clampi(partida.ahorrados + n, 0, partida.TOPE - partida.dolares) if n != 0 else 0
	Guardado.cambiar(func(g): g.dolares = partida.ahorrados)


func mutageno(n: int) -> void:
	activar()
	partida.mutageno = 0 if n == 0 else partida.mutageno
	partida.mutageno_ahorrado = clampi(partida.mutageno_ahorrado + n, 0, partida.TOPE - partida.mutageno) if n != 0 else 0
	Guardado.cambiar(func(g): g.mutageno = partida.mutageno_ahorrado)


func llave(si: bool) -> void:
	activar()
	partida.planta.tiene_llave = si
	partida.actualizar_puertas()


# Se queda como al empezar: solo la fregona Normal
func vaciar() -> void:
	tocar()
	var j: Node2D = partida.johnny
	partida.mochila.clear()
	partida.armas_guardadas.clear()
	partida.lanzables.vaciar()
	j.municion = {}
	for d in [j.calidades, j.quedan, j.cargadores]:
		d.clear()
	j.vaciar_fuego()
	j.coger(Armas.SIEMPRE.cuerpo)
