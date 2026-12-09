# Una bala (o un perdigón de la escopeta): vuela en línea recta y se acaba al chocar con una pared o un
# mueble, al dar a un zombi o al llegar a su alcance. La de un arma Épica a distancia atraviesa zombis ("atraviesa",
# Armas.TRUCO) y deja la estela morada. Como en el juego (src/game-combate.js), la bala "de
# verdad" va a la altura de los pies, y el dibujo sale a la altura del cañón y baja enseguida a la del cuerpo.
extends Node2D

const ALTURA_CUERPO := 22.0   # a qué altura sobre los pies se dibuja la bala cuando ya va lanzada
const BAJADA := 14.0          # lo rápido que baja el dibujo desde el cañón
const EMPUJE := 170.0         # empuje base de un zombi normal (el del arma lo multiplica)
# Los colores de la trazadora (TRACER del JS), de la punta a la cola; las críticas, más rojizas
const TRAZA := [Color("#fffbe0"), Color("#ffe066"), Color("#ffb020"), Color("#f0701a"), Color("#b8400e")]
const TRAZA_CRITICA := [Color("#ffffff"), Color("#ffe9a8"), Color("#ff9a3c"), Color("#ff4d2e"), Color("#b3122a")]
const LINEA := Color("#1d1b2c")
const COLA := 15.0            # lo largo de la cola fina (píxeles del dibujo, detrás del cuerpo); la de los perdigones, menos
const COLA_PERDIGON := 9.0
const PARED := Color("#8f8a96")   # el color de los trocitos de pared (Impacto)

var velocidad := Vector2.ZERO
var dano := 0
var empuje := 1.0
var sin_encoger := false   # (las de las élites de la torre, elite.gd: no paran al zombi, que la horda tiene que llegarles)
var radio := 4.0
var critico := false        # las críticas se ven más rojizas (y saltan más chispas)
var calidad := 0            # la calidad del arma de Johnny que la dispara (Armas.CALIDADES): su trazadora, del color de la calidad
var atraviesa := 0          # a cuántos zombis más puede dar (la Épica a distancia): al darle a uno, sigue
var tocados: Array = []     # los que ya ha atravesado (no les vuelve a dar)
var vida := 1.0             # segundos que le quedan (alcance ÷ velocidad)
var normal_pared := Vector2.UP   # hacia dónde mira la pared en la que ha dado (para Impacto)
var altura := 50.0          # a qué altura sobre la bala de verdad se dibuja
var de_aliado := false      # la ha disparado un superviviente, no Johnny (se lo dice a los jefes: el Glotón no salpica)
var recorrido := 0.0        # lo que lleva volado (la cola no sale por detrás de la boca del arma)
var chispitas: Array = []   # las que suelta la cola: {p (en el mundo, ya a la altura del dibujo), v, t, max}
var soltar_en := 0.03       # cuánto falta para la siguiente chispita


func _physics_process(delta: float) -> void:
	vida -= delta
	if vida <= 0.0:
		queue_free()
		return
	altura += (ALTURA_CUERPO - altura) * (1.0 - exp(-delta * BAJADA))
	recorrido += velocidad.length() * delta
	mover_chispitas(delta)

	var antes := global_position
	var despues := antes + velocidad * delta
	# ¿Hay una pared o un mueble entre donde estaba y donde va a estar? (capa de choque 1)
	var rayo := PhysicsRayQueryParameters2D.create(antes, despues, 1)
	var pared := get_world_2d().direct_space_state.intersect_ray(rayo)
	if pared:
		global_position = pared.position
		normal_pared = pared.normal
		# la tarta de la mascota (tarta.gd): se le caen las velas
		if is_instance_valid(pared.collider) and pared.collider.has_method("tocada_bala"):
			pared.collider.tocada_bala(velocidad)
		# junto a una cámara de seguridad de Torre Velaria (peligros/camaras.gd), la rompe
		for camaras in get_tree().get_nodes_in_group("camaras"):
			camaras.romper_en(pared.position)
		chocar(true)
		return
	global_position = despues
	# ¿Ha dado a una cámara de seguridad de la torre? (pasando junto a ella, pegada a la pared)
	for camaras in get_tree().get_nodes_in_group("camaras"):
		if camaras.romper_en(global_position):
			chocar(true)
			return
	# ¿Ha dado a una pelota de goma del antidisturbios (pelota_goma.gd)? La rompe
	for pelota in get_tree().get_nodes_in_group("pelotas_goma"):
		if pelota.romper_en(global_position):
			chocar(true)
			return

	# ¿Ha dado a algún zombi?
	for zombi in get_tree().get_nodes_in_group("zombis"):
		if zombi in tocados or (de_aliado and zombi.is_in_group("elites")):   # (las élites no se dan entre ellas: elite.gd)
			continue
		# (la burbuja del jefe de bomberos para la bala en su borde, tal como se ve: bombero.gd, escudo_toca)
		var escudo: bool = zombi.has_method("escudo_toca") and zombi.escudo_toca(global_position + Vector2(0, -altura))
		if escudo or global_position.distance_to(zombi.global_position) < zombi.radio + radio + 3.0:
			# (el Sujeto 1, a veces, rueda de lado y la bala le pasa de largo: sujeto_1.gd, esquivar_bala)
			if zombi.has_method("esquivar_bala") and zombi.esquivar_bala(velocidad):
				tocados.append(zombi)
				continue
			var fuerza := velocidad.normalized() * EMPUJE * empuje
			Zombi.critico = critico   # (su número sale en amarillo)
			Zombi.de_bala = true
			Zombi.sin_encoger = sin_encoger
			if de_aliado and zombi is Minijefe:
				zombi.recibir_golpe(dano, fuerza, false, true)
			else:
				zombi.recibir_golpe(dano, fuerza)
			Zombi.critico = false
			Zombi.de_bala = false
			Zombi.sin_encoger = false
			if escudo:
				rebotar(zombi)
				return
			if atraviesa > 0:   # (la Épica: lo atraviesa y sigue)
				atraviesa -= 1
				tocados.append(zombi)
				chocar(false, true)
				continue
			chocar()
			return
	queue_redraw()


# Al chocar: contra un zombi, la chispa de pixelfx (chispa.gd), del color de la estela y más pequeña si es un perdigón;
# contra un muro, el impacto de Sprite Fusion (impacto.gd). Salen a la altura a la que se ve la bala. Si lo atraviesa
# ("sigue"), la chispa sale pero la bala no se acaba. (El destello cuadrado y las chispas sueltas de antes, bulletImpact
# del JS, solo quedan contra la pared con el impacto viejo, para compararlos en la prueba --impacto)
func chocar(pared := false, sigue := false) -> void:
	var donde := global_position + Vector2(0, -altura)
	var atras := (-velocidad).angle()
	var colores := estela()
	if pared and Impacto.activo:   # contra la pared, el impacto de Sprite Fusion (impacto.gd), del color de la estela
		Impacto.soltar(self, donde, velocidad.angle(), normal_pared.angle(), altura, PARED,
			Impacto.TALLA if radio >= 4.0 else Impacto.TALLA_PERDIGON, [Color.WHITE] + colores)
		if not sigue:
			queue_free()
		return
	if not pared:
		Chispa.soltar(get_parent(), global_position, altura, velocidad.angle(),
			Chispa.color_de(critico, calidad, atraviesa > 0 or not tocados.is_empty()), radio < 4.0)
		if not sigue:
			queue_free()
		return
	Particulas.soltar(self, donde, Vector2.ZERO, colores[0], 10.0 if critico else 8.0, 0.07)
	var n := (7 if critico else 5) - (2 if radio < 4.0 else 0)   # los perdigones sueltan menos chispas
	for i in n:
		var v := Vector2.from_angle(atras + randf_range(-1.1, 1.1)) * randf_range(110.0, 300.0)
		Particulas.soltar(self, donde, v, colores[1 + i % 3], 4.0 if i < 2 else 2.0, randf_range(0.14, 0.28))
	for i in 3:   # (y unos trocitos de pared)
		var v := Vector2.from_angle(atras + randf_range(-0.8, 0.8)) * randf_range(30.0, 90.0) + Vector2(0, -20)
		Particulas.soltar(self, donde, v, Color("#b9bec9") if i else Color("#e3e6ec"), 4.0, randf_range(0.25, 0.4))
	if not sigue:
		queue_free()


# Ha dado en la burbuja de fuego del jefe de bomberos (o en la cúpula del científico): se queda en su borde y rebota con
# el impacto de las paredes (impacto.gd), en colores de fuego (o de cristal) y el doble de grande, con las chispas hacia
# fuera
func rebotar(zombi: Node2D) -> void:
	var centro: Vector2 = zombi.centro_burbuja()
	var normal := (global_position + Vector2(0, -altura) - centro).normalized()
	global_position = centro + normal * zombi.radio_burbuja() + Vector2(0, altura)
	normal_pared = normal
	zombi.onda_en(global_position + Vector2(0, -altura))
	var colores: Array = [Color.WHITE] + Llamas.FUEGO.slice(0, 4)
	var base: Color = Llamas.FUEGO[2]
	if zombi.has_method("colores_escudo"):   # (la cúpula del científico: de cristal)
		colores = zombi.colores_escudo()
		base = colores[2]
	Impacto.soltar(self, global_position + Vector2(0, -altura), velocidad.angle(), normal.angle(), altura,
		base, Impacto.TALLA * 2.0 if radio >= 4.0 else Impacto.TALLA_PERDIGON * 2.0, colores)
	queue_free()


# Los colores de la trazadora y de sus chispas: la de la Épica, morada; la crítica, rojiza; las de un arma mejorada,
# del color de su calidad (Armas.traza)
func estela() -> Array:
	if atraviesa > 0 or not tocados.is_empty():
		return Armas.traza(Armas.EPICA)
	if critico:
		return TRAZA_CRITICA
	return Armas.traza(calidad) if calidad > 0 else TRAZA


# Las chispitas que va soltando la cola (como las del "bullet-tracer" de pixelfx): salen de la cola hacia atrás, caen
# y se enfrían. Las de los perdigones, menos
func mover_chispitas(delta: float) -> void:
	for c in chispitas:
		c.t -= delta
		c.v *= exp(-delta * 3.0)
		c.v.y += 260.0 * delta
		c.p += c.v * delta
	chispitas = chispitas.filter(func(c): return c.t > 0.0)
	soltar_en -= delta
	if soltar_en > 0.0 or recorrido < 30.0:
		return
	var grande := radio >= 4.0
	soltar_en = randf_range(0.03, 0.07) * (1.0 if grande else 2.0)
	var u := velocidad.normalized()
	var atras := randf_range(4.0, minf(recorrido, (COLA if grande else COLA_PERDIGON) * 2.0))
	var vida := randf_range(0.1, 0.25)
	chispitas.append({"p": global_position + Vector2(0, -altura) - u * atras,
		"v": -u * randf_range(20.0, 120.0) + u.orthogonal() * randf_range(-80.0, 80.0), "t": vida, "max": vida})


# La trazadora (drawTracer del JS, con lo del "bullet-tracer" de pixelfx): cuadraditos de pixel art en fila hacia
# atrás, encajados en la cuadrícula del dibujo. Delante, el cuerpo gordo: la punta casi blanca y una estela corta que
# pasa de amarillo a naranja, con borde oscuro. Detrás, una cola fina de un píxel que se va enfriando hasta el color más
# oscuro, parpadea (cada fotograma, un poco distinta) y en la punta fría se rompe a trozos; y las chispitas que suelta.
# Así vale para cualquier ángulo sin verse borrosa. Los perdigones, más finos y con la cola más corta
func _draw() -> void:
	var u := velocidad.normalized()
	var gordo := 2 if radio >= 4.0 else 1          # lado de la punta, en píxeles del dibujo
	var colores := estela()
	var paso := gordo * 2.0                         # los trozos van pegados uno detrás de otro
	var punta := Vector2(0, -altura)
	# la cola fina, desde el final del cuerpo (que no salga por detrás de la boca del arma)
	var cuerpo := paso * 4.0
	var largo := minf((COLA if gordo == 2 else COLA_PERDIGON) * 2.0, recorrido - cuerpo)
	var d := 0.0
	while d < largo:
		var k := d / largo
		var calor := 1.0 - k + randf_range(-0.12, 0.12)
		if k < 0.55 or randf() >= (k - 0.55) * 1.6:   # (la punta fría, a trozos)
			var c: Color = colores[2] if calor > 0.62 else (colores[3] if calor > 0.3 else colores[4])
			c.a = 1.0 if k < 0.8 else (1.0 - k) / 0.2
			cuadradito(punta - u * (cuerpo + d), 1, c)
		d += 2.0
	for c in chispitas:
		var col: Color = colores[1] if c.t > c.max * 0.6 else (colores[2] if c.t > c.max * 0.3 else colores[3])
		cuadradito(c.p - global_position, 1, col)
	for k in range(2, -1, -1):
		cuadradito(punta - u * k * paso, gordo + 2, LINEA)
	for k in range(colores.size() - 1, -1, -1):
		var c: Color = colores[k]
		c.a = 0.5 if k == 4 else (0.8 if k == 3 else 1.0)
		cuadradito(punta - u * k * paso, gordo if k < 3 else maxi(1, gordo - 1), c)


# Un cuadradito de "lado" píxeles del dibujo, con el centro en "centro", encajado en la cuadrícula del mundo
func cuadradito(centro: Vector2, lado: int, color: Color) -> void:
	var s := lado * 2.0
	var esquina := ((global_position + centro - Vector2(s, s) / 2.0) / 2.0).round() * 2.0 - global_position
	draw_rect(Rect2(esquina, Vector2(s, s)), color)
