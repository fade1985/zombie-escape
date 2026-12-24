# Un enemigo de la prueba. Todos usan este mismo guion; lo que cambia está en TIPOS.
# Reglas que siguen todos, para que perder sea siempre culpa de uno y no de la pantalla:
#   - ningún golpe sin aviso: el suelo se llena y, un instante antes (Ajustes "aviso_brillo"), destello y campanita: ahí se pulsa
#   - amarillo se para, rojo se esquiva
#   - atacan por turnos (arena.pide_turno): los demás rondan sin pegar
#   - la POSTURA: los golpes, y sobre todo los parrys, la llenan; llena del todo, el enemigo queda ROTO y se le puede rematar
#   - lanzados por los aires chocan contra las paredes y entre ellos, y se hacen daño
class_name Enemigo
extends CharacterBody2D

enum E {LLEGA, BUSCA, AVISO, SIGUE, HERIDO, ATURDIDO, ROTO, VUELA, MUERTO}

const DIRS := ["e", "se", "s", "so", "o", "no", "n", "ne"]
const HOJA := "res://assets/sprites/%s.tres"
# De cada golpe: aviso (segundos), alcance, arco (grados), dano, avance (lo que se echa encima al pegar), rojo, forma ("",
# "circulo", "franja", "salto", "carga", "escupe", "llama"), anim e impacto (el fotograma en que da). Un ataque es una serie de golpes
const TIPOS := {
	"normal": {"hojas": ["zombi-normal-gpt", "zombi-vigilante"], "pies": Vector2(48, 78), "radio": 18.0, "vida": 70.0, "postura": 60.0,
		"peso": 1.0, "velocidad": 118.0, "ronda": 165.0, "impacto": 5, "alto": 92.0, "ataques": [
			{"desde": 118.0, "recupera": 0.6, "golpes": [{"aviso": 0.7, "alcance": 84.0, "arco": 100.0, "dano": 12.0, "avance": 46.0}]}]},
	"rapido": {"hojas": ["zombi-rapido-gpt"], "pies": Vector2(48, 78), "radio": 15.0, "vida": 44.0, "postura": 40.0,
		"peso": 0.8, "velocidad": 205.0, "ronda": 230.0, "impacto": 4, "alto": 82.0, "ataques": [
			{"desde": 250.0, "recupera": 0.7, "golpes": [{"aviso": 0.6, "alcance": 62.0, "arco": 130.0, "dano": 10.0, "avance": 170.0, "forma": "franja"}]}]},
	"unas": {"hojas": ["zombi-unas"], "pies": Vector2(47, 84), "radio": 18.0, "vida": 105.0, "postura": 75.0,
		"peso": 1.2, "velocidad": 140.0, "ronda": 185.0, "impacto": 3, "alto": 116.0, "ataques": [
			{"desde": 150.0, "recupera": 0.75, "golpes": [{"aviso": 0.7, "alcance": 112.0, "arco": 90.0, "dano": 11.0, "avance": 36.0},
				{"aviso": 0.46, "alcance": 112.0, "arco": 90.0, "dano": 11.0, "avance": 44.0}]}]},
	"directivo": {"hojas": ["zombi-directivo"], "pies": Vector2(48, 78), "radio": 18.0, "vida": 90.0, "postura": 66.0,
		"peso": 1.1, "velocidad": 125.0, "ronda": 170.0, "impacto": 3, "alto": 94.0, "ataques": [   # (el que descoloca: tarda en soltar el golpe)
			{"desde": 125.0, "recupera": 0.7, "golpes": [{"aviso": 1.15, "alcance": 96.0, "arco": 120.0, "dano": 17.0, "avance": 70.0}]}]},
	"venenoso": {"hojas": ["zombi-venenoso"], "pies": Vector2(72, 118), "radio": 24.0, "vida": 95.0, "postura": 66.0,
		"peso": 1.8, "velocidad": 95.0, "ronda": 330.0, "impacto": 3, "alto": 122.0, "ataques": [
			{"desde": 480.0, "recupera": 1.0, "golpes": [{"aviso": 0.8, "forma": "escupe", "alcance": 60.0, "arco": 40.0, "dano": 12.0}]}]},
	"gigante": {"hojas": ["zombi-gigante"], "pies": Vector2(50, 85), "radio": 30.0, "vida": 420.0, "postura": 110.0, "grande": true,
		"peso": 4.0, "velocidad": 105.0, "ronda": 190.0, "impacto": 5, "alto": 176.0, "ataques": [
			{"desde": 165.0, "recupera": 0.8, "golpes": [{"aviso": 0.85, "alcance": 135.0, "arco": 120.0, "dano": 20.0, "avance": 40.0}]},
			{"desde": 140.0, "recupera": 0.9, "golpes": [{"aviso": 0.95, "alcance": 165.0, "forma": "circulo", "rojo": true, "dano": 22.0}]},
			{"min": 170.0, "desde": 460.0, "recupera": 0.9, "golpes": [{"aviso": 1.05, "alcance": 125.0, "forma": "salto", "rojo": true, "dano": 22.0, "anim": "salto", "impacto": 8}]}]},
	"jefe": {"hojas": ["jefe-antidisturbios"], "pies": Vector2(64, 97), "radio": 32.0, "vida": 2300.0, "postura": 220.0, "grande": true, "jefe": true,
		"peso": 6.0, "velocidad": 130.0, "ronda": 170.0, "impacto": 4, "alto": 170.0, "anim": "porrazo", "ataques": [
			{"desde": 160.0, "recupera": 0.8, "golpes": [{"aviso": 0.75, "alcance": 125.0, "arco": 120.0, "dano": 15.0, "avance": 40.0},
				{"aviso": 0.5, "alcance": 125.0, "arco": 120.0, "dano": 15.0, "avance": 50.0},
				{"aviso": 0.5, "alcance": 125.0, "arco": 120.0, "dano": 18.0, "avance": 60.0}]},
			{"desde": 160.0, "recupera": 0.7, "golpes": [{"aviso": 0.6, "alcance": 105.0, "arco": 110.0, "dano": 10.0, "avance": 60.0, "anim": "empujon", "impacto": 3},
				{"aviso": 0.95, "alcance": 130.0, "arco": 130.0, "dano": 20.0, "avance": 70.0}]},
			{"min": 190.0, "desde": 700.0, "recupera": 0.6, "golpes": [{"aviso": 0.9, "alcance": 560.0, "forma": "carga", "rojo": true, "dano": 24.0, "anim": "carga", "impacto": 4}]},
			{"min": 150.0, "desde": 900.0, "recupera": 0.5, "peso": 0.5, "golpes": [{"aviso": 0.9, "alcance": 50.0, "forma": "llama", "dano": 0.0, "anim": "silbato", "impacto": 5}]}],
		"ataques2": [
			{"desde": 175.0, "recupera": 0.7, "golpes": [{"aviso": 0.6, "alcance": 125.0, "arco": 120.0, "dano": 14.0, "avance": 60.0},
				{"aviso": 0.42, "alcance": 125.0, "arco": 120.0, "dano": 14.0, "avance": 60.0},
				{"aviso": 0.42, "alcance": 125.0, "arco": 120.0, "dano": 14.0, "avance": 60.0},
				{"aviso": 0.8, "alcance": 140.0, "arco": 140.0, "dano": 22.0, "avance": 90.0}]},
			{"desde": 170.0, "recupera": 0.6, "golpes": [{"aviso": 0.8, "alcance": 175.0, "forma": "circulo", "rojo": true, "dano": 22.0, "anim": "suelo", "impacto": 4},
				{"aviso": 0.55, "alcance": 125.0, "arco": 130.0, "dano": 16.0, "avance": 80.0}]},
			{"min": 170.0, "desde": 700.0, "recupera": 0.5, "golpes": [{"aviso": 0.7, "alcance": 560.0, "forma": "carga", "rojo": true, "dano": 22.0, "anim": "andar", "impacto": 4}]}]},
}

var arena: Node2D
var tipo := "normal"
var d: Dictionary
var vida := 1.0
var vida_max := 1.0
var postura := 0.0
var postura_t := 0.0
var radio := 18.0
var estado := E.LLEGA
var t := 0.0
var fase := 1
var ataque := {}
var paso := 0            # el golpe de la serie por el que va
var golpe := {}
var angulo := 0.0        # hacia dónde pega
var fijado := false      # ya no corrige la puntería
var brillado := false
var pegado := false
var meta := Vector2.ZERO
var espera := 1.0        # hasta el siguiente ataque
var rondar := 1.0        # hacia qué lado da vueltas
var mira := PI / 2
var altura := 0.0
var sube := 0.0
var chocados := []
var choque := {}         # el último golpe que lo lanzó
var dura := 0.3
var aviso: Aviso
var aguante := 0          # los golpes flojos seguidos que le han cortado
var furia := 0.0         # harto de cobrar: un rato en que los golpes flojos no le cortan
var maniqui := false     # el del entrenamiento: no se muere
var dano_visto := 0.0
var sprite: AnimatedSprite2D
var piel: ShaderMaterial
var destello := 0.0
var color_destello := Color.WHITE
var sacude := 0.0
var _choca := 0.0


func preparar(de: String, donde: Node2D) -> void:
	tipo = de
	arena = donde
	d = TIPOS[de]
	radio = d.radio
	vida_max = d.vida
	vida = vida_max


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 0
	collision_mask = 1
	var c := CollisionShape2D.new()
	var f := CircleShape2D.new()
	f.radius = radio
	c.shape = f
	add_child(c)
	sprite = AnimatedSprite2D.new()
	sprite.centered = false
	sprite.offset = -d.pies
	sprite.scale = Vector2(2, 2)
	sprite.sprite_frames = load(HOJA % d.hojas.pick_random())
	piel = ShaderMaterial.new()
	piel.shader = Jugador.CUERPO
	sprite.material = piel
	add_child(sprite)
	rondar = [-1.0, 1.0].pick_random()
	espera = randf_range(0.0, 0.5)
	mira = global_position.direction_to(arena.jugador.global_position).angle()
	modulate.a = 0.0
	animar()


func grande() -> bool:
	return d.get("grande", false)


func roto() -> bool:
	return estado == E.ROTO


func indefenso() -> bool:
	return estado == E.ATURDIDO or estado == E.ROTO


func atacando() -> bool:
	return estado == E.AVISO


func pasar(nuevo: E) -> void:
	if estado == E.AVISO and nuevo != E.AVISO:
		if nuevo in [E.HERIDO, E.VUELA, E.MUERTO, E.ROTO]:
			arena.sumar("_cortados")
		quitar_aviso()
	estado = nuevo
	t = 0.0


func quitar_aviso() -> void:
	if is_instance_valid(aviso):
		aviso.queue_free()
	aviso = null


func _physics_process(delta: float) -> void:
	# van al paso del mundo: en la cámara lenta, despacio (Johnny, no)
	var m: float = Tiempo.mundo
	var dt: float = delta * m
	t += dt
	_choca = maxf(_choca - dt, 0.0)
	furia = maxf(furia - dt, 0.0)
	modulate.a = move_toward(modulate.a, 1.0, dt * 4.0) if estado != E.MUERTO else modulate.a
	postura_t -= dt
	if postura_t <= 0.0 and estado != E.ROTO:
		postura = maxf(postura - dt * d.postura * 0.16, 0.0)
	match estado:
		E.LLEGA:
			velocity = global_position.direction_to(arena.jugador.global_position) * d.velocidad * 0.6
			if t > 0.45:
				pasar(E.BUSCA)
		E.BUSCA: _buscar(dt)
		E.AVISO: _avisar(dt)
		E.SIGUE:
			velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-dt * 12.0))
			if t > dura:
				espera = randf_range(0.15, 0.6) if not d.get("jefe", false) else randf_range(0.15, 0.5)
				pasar(E.BUSCA)
		E.HERIDO:
			velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-dt * 8.0))
			if t > dura:
				espera = maxf(espera, 0.05)
				pasar(E.BUSCA)
		E.ATURDIDO, E.ROTO:
			velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-dt * 7.0))
			if t > dura:
				if estado == E.ROTO:
					postura = 0.0
				espera = 0.4
				pasar(E.BUSCA)
		E.VUELA: _volar(dt)
		E.MUERTO: _muerto(dt)
	if velocity.is_finite() and m > 0.0:
		var v := velocity
		velocity = v * m
		move_and_slide()
		if get_slide_collision_count() > 0:
			var n := get_slide_collision(0).get_normal()
			if (estado == E.VUELA or estado == E.MUERTO) and v.dot(-n) > 240.0:
				chocar_pared(v, n)
			else:
				velocity = v.slide(n)
				if estado == E.BUSCA and velocity.length() < 40.0:   # (una columna justo en medio: rodearla)
					velocity += n.orthogonal() * rondar * d.velocidad
		else:
			velocity = v
	animar()


# ---------------------------------------------------------------- moverse y elegir

func _buscar(dt: float) -> void:
	var j: Jugador = arena.jugador
	var hacia := j.global_position - global_position
	var lejos := hacia.length()
	espera -= dt
	mira = lerp_angle(mira, hacia.angle(), 1.0 - exp(-dt * 10.0))
	var quiere := Vector2.ZERO
	var dir := hacia.normalized()
	if j.vida > 0.0 and espera <= 0.0 and arena.a_la_vista(global_position):
		var a := elegir(lejos)
		if not a.is_empty():
			if arena.pide_turno(self):
				empezar(a)
				return
		elif arena.hay_turno():
			quiere = dir * d.velocidad      # le toca: se acerca hasta tenerlo a tiro
	if quiere == Vector2.ZERO:
		# rondar: mantener la distancia dando vueltas alrededor
		var falta: float = lejos - d.ronda
		quiere = dir * clampf(falta / 40.0, -0.8, 1.0) * d.velocidad + dir.orthogonal() * rondar * d.velocidad * 0.42 * clampf(1.4 - absf(falta) / 160.0, 0.0, 1.0)
		if randf() < dt * 0.25:
			rondar *= -1.0
	for otro in arena.enemigos:
		if otro != self and otro.vida > 0.0:
			var sep: Vector2 = global_position - otro.global_position
			var hueco: float = radio + otro.radio + 26.0
			if sep.length() < hueco:
				quiere += sep.normalized() * (1.0 - sep.length() / hueco) * 220.0
	if lejos < radio + 30.0:
		quiere -= dir * 120.0
	velocity = velocity.lerp(quiere, 1.0 - exp(-dt * 8.0))


func elegir(lejos: float) -> Dictionary:
	var lista: Array = d.ataques2 if fase == 2 else d.ataques
	var vale := []
	for a in lista:
		if lejos <= a.desde and lejos >= a.get("min", 0.0):
			if a.golpes[0].get("forma", "") == "llama" and arena.enemigos.size() > 2:
				continue
			vale.append(a)
			if a.get("peso", 1.0) >= 1.0:
				vale.append(a)
	return vale.pick_random() if not vale.is_empty() else {}


# ---------------------------------------------------------------- atacar

func empezar(a: Dictionary) -> void:
	ataque = a
	paso = 0
	arena.sumar("_ataques")
	siguiente()


func siguiente() -> void:
	quitar_aviso()
	golpe = ataque.golpes[paso]
	fijado = false
	brillado = false
	pegado = false
	chocados = []
	angulo = global_position.direction_to(arena.jugador.global_position).angle()
	estado = E.AVISO
	t = 0.0
	var rojo: bool = golpe.get("rojo", false)
	var forma: String = golpe.get("forma", "")
	match forma:
		"circulo", "salto": aviso = Aviso.crear(arena.suelo_avisos, golpe.alcance, TAU, 0.0, rojo)
		"franja": aviso = Aviso.crear(arena.suelo_avisos, golpe.avance + golpe.alcance, 0.0, 74.0, rojo)
		"carga": aviso = Aviso.crear(arena.suelo_avisos, golpe.alcance, 0.0, 100.0, rojo)
		"escupe", "llama": aviso = null
		_: aviso = Aviso.crear(arena.suelo_avisos, golpe.alcance + golpe.get("avance", 0.0) * 0.6, deg_to_rad(golpe.arco), 0.0, rojo)
	if rojo:
		Sonido.tocar("peligro")
		arena.fx.brillo(self, d.alto, Aviso.ROJO, 40.0, 0.35)
	if forma == "salto":
		meta = arena.jugador.global_position


func dura_aviso() -> float:
	return golpe.aviso / Ajustes.v.enemigo_ritmo * (0.9 if fase == 2 and not golpe.has("rojo") else 1.0)


const EMBISTE := 0.13

func _avisar(dt: float) -> void:
	var total := dura_aviso()
	var falta := total - t
	var j: Jugador = arena.jugador
	var forma: String = golpe.get("forma", "")
	var hacia := j.global_position - global_position
	if pegado:      # la carga, ya lanzado
		_cargar(dt)
		return
	if falta > float(Ajustes.v.aviso_brillo) * 0.8 and not fijado:
		angulo = lerp_angle(angulo, hacia.angle(), 1.0 - exp(-dt * 12.0))
		if forma == "salto":
			meta = meta.lerp(j.global_position, 1.0 - exp(-dt * 6.0))
	else:
		fijado = true
	mira = angulo
	if not brillado and falta <= float(Ajustes.v.aviso_brillo) and not golpe.get("rojo", false) and forma != "llama":
		brillado = true
		arena.fx.brillo(self, d.alto * 0.62, Color("#fff2a8"), 44.0 if grande() else 34.0, 0.3)
		Sonido.tocar("brillo", 1.0 + 0.12 * paso)
	var lleno := clampf(t / total, 0.0, 1.0)
	if forma == "salto":
		var va := clampf((t - total * 0.35) / (total * 0.65), 0.0, 1.0)
		if va > 0.0:
			if altura == 0.0:
				Sonido.tocar("salto")
			altura = sin(va * PI) * 150.0 + 0.01
			velocity = (meta - global_position) / maxf(falta, 0.02)
		else:
			velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-dt * 12.0))
		aviso.poner(meta, 0.0, lleno)
	else:
		var avance: float = golpe.get("avance", 0.0)
		if falta < EMBISTE and avance > 0.0:
			# se echa encima, sin pasarse de largo
			var hasta: float = minf(avance, maxf(hacia.length() - radio - 26.0, 0.0)) if forma != "franja" else avance
			if chocados.is_empty():
				chocados.append(null)
				velocity = Vector2.from_angle(angulo) * hasta / EMBISTE
		else:
			velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-dt * 12.0))
			if aviso:
				aviso.poner(global_position, angulo, lleno)
		if aviso:
			aviso._m.set_shader_parameter("lleno", lleno)
	if falta <= 0.0:
		pegar()


func alcanza(pos: Vector2) -> bool:
	var hacia := pos - global_position
	var lejos := hacia.length() - Jugador.RADIO
	if golpe.get("forma", "") in ["circulo", "salto"]:
		return lejos <= golpe.alcance - 6.0
	return lejos <= golpe.alcance and (absf(angle_difference(angulo, hacia.angle())) <= deg_to_rad(golpe.arco) * 0.5 + 0.12 or lejos < radio)


func pegar() -> void:
	var j: Jugador = arena.jugador
	var forma: String = golpe.get("forma", "")
	altura = 0.0
	velocity *= 0.2
	if forma == "carga":
		pegado = true
		t = 0.0
		Sonido.tocar("aire_fuerte", 0.7)
		quitar_aviso()
		return
	quitar_aviso()
	if forma == "escupe":
		var p := Proyectil.new()
		p.arena = arena
		p.dueno = self
		p.dano = golpe.dano
		p.global_position = global_position + Vector2.from_angle(angulo) * 34.0
		p.vel = global_position.direction_to(j.global_position + j.velocity * 0.18) * 400.0
		arena.mundo.add_child(p)
		Sonido.tocar("escupe")
	elif forma == "llama":
		Sonido.tocar("brillo", 1.5)
		arena.refuerzos(["rapido", "normal"])
	else:
		if forma in ["circulo", "salto"]:
			arena.fx.anillo(global_position, golpe.alcance, Color("#ff8a5c"), 0.35, 14.0)
			arena.fx.polvo(global_position, 26)
			Tiempo.temblar(0.45)
			Sonido.tocar("pared")
		else:
			Tajo.lanzar(self, angulo, golpe.alcance, deg_to_rad(golpe.arco), Color("#ff9d6b"), 1.0 if paso % 2 == 0 else -1.0, 0.16, 0.3)
			Sonido.tocar("aire", 0.75)
		var antes := estado
		if alcanza(j.global_position):
			j.recibir_ataque(self, golpe.dano, not golpe.get("rojo", false))
		elif j.esquiva_hace < 0.35 and alcanza(j.esquiva_desde):
			j.rozado(self)
		if estado != antes or t < 0.001:    # (el parry ya lo ha aturdido, o ya va por el siguiente golpe)
			return
	acabar_golpe()


func acabar_golpe() -> void:
	paso += 1
	if paso < ataque.golpes.size() and arena.jugador.vida > 0.0:
		siguiente()
	else:
		dura = ataque.recupera
		pasar(E.SIGUE)


func _cargar(dt: float) -> void:
	var j: Jugador = arena.jugador
	velocity = Vector2.from_angle(angulo) * 760.0
	if randf() < dt * 60.0:
		arena.fx.polvo(global_position, 2, -velocity.normalized())
	if chocados.is_empty():
		var cerca := global_position.distance_to(j.global_position)
		if cerca < radio + Jugador.RADIO + 14.0:
			chocados.append(j)
			j.recibir_ataque(self, golpe.dano, false)
	if arena.en_pared(global_position + velocity.normalized() * (radio + 14.0), 2.0):
		Tiempo.temblar(0.6)
		Sonido.tocar("pared")
		arena.fx.polvo(global_position, 26)
		arena.fx.texto(global_position - Vector2(0, d.alto + 16), "¡CLONC!", Color.WHITE, 30)
		velocity = -velocity * 0.25
		sumar_postura(45.0)
		if estado != E.ROTO:
			aturdir(1.5)
	elif t > 1.3:
		acabar_golpe()


# Johnny le ha parado el golpe ("tarde": en el margen de gracia, cuando este ya iba por el siguiente)
func al_parry(tarde := false) -> void:
	var dir: Vector2 = arena.jugador.global_position.direction_to(global_position)
	sacude = 1.0
	brillar(Color("#fff2a8"), 1.0)
	sumar_postura(34.0)
	if estado == E.ROTO or estado == E.MUERTO:
		velocity = dir * 200.0
		return
	if d.get("jefe", false) and estado == E.AVISO and paso + 1 < ataque.golpes.size():
		velocity = dir * 120.0
		if not tarde:
			paso += 1
			siguiente()     # el jefe sigue con su serie: hay que pararla entera
		return
	velocity = dir * (260.0 / d.peso + 60.0)
	aguante = 0
	aturdir(0.85 if d.get("jefe", false) else 1.25)


func aturdir(segundos: float) -> void:
	dura = segundos
	pasar(E.ATURDIDO)


func sumar_postura(cuanta: float) -> void:
	if estado in [E.ROTO, E.MUERTO]:
		return
	postura += cuanta
	postura_t = 1.6
	if postura >= d.postura:
		postura = d.postura
		dura = 2.8 if grande() else 2.4
		altura = 0.0
		pasar(E.ROTO)
		Sonido.tocar("roto")
		if grande() or maniqui:     # (en los demás basta el contorno dorado que parpadea)
			arena.fx.texto(global_position - Vector2(0, d.alto + 14), "¡ROTO!", Color("#ffd23f"), 34 if grande() else 24, 0.9)
		arena.fx.chispas(global_position, Vector2.UP, 16, Color("#ffd23f"), PI, d.alto * 0.7)


# ---------------------------------------------------------------- recibir

func recibir(dano: float, dir: Vector2, op := {}) -> void:
	if estado == E.MUERTO or vida <= 0.0:
		return
	var fuerte: bool = op.get("fuerte", false)
	var pos := global_position
	# el escudo del jefe: por delante, los golpes flojos solo le cansan
	if d.get("jefe", false) and fase == 1 and not indefenso() and not fuerte and absf(angle_difference(mira, (-dir).angle())) < 1.1:
		dano *= 0.2
		op.postura = op.get("postura", 0.0) * 0.8
		Sonido.tocar("escudo")
		arena.fx.chispas(pos - dir * 24.0, -dir, 6, Color("#cfe8ff"), 0.9, 60.0)
		op.escudo = true
	if indefenso():
		dano *= 1.25
	arena.cuentas["d_" + op.get("tipo", "")] = int(arena.cuentas.get("d_" + op.get("tipo", ""), 0) + minf(dano, vida))
	vida -= dano
	if maniqui and vida <= 1.0:
		vida = vida_max
	dano_visto = 1.0
	if not op.get("escudo", false):
		brillar(Color.WHITE, 1.0)
		arena.fx.sangre(pos, dir, 12 if fuerte else 6, d.alto * 0.5)
		arena.fx.chispas(pos - dir * 8.0, dir, 6 if fuerte else 3, Color("#fff2c8"), 0.6, d.alto * 0.5)
	sacude = 1.0 if fuerte else 0.6
	arena.fx.texto(pos + Vector2(randf_range(-14, 14), -d.alto), str(roundi(dano)), Color("#ffd23f") if fuerte else Color.WHITE, 28 if fuerte else 21, 0.55)
	arena.acierto()
	if vida <= 0.0:
		morir(dir, op)
		return
	if d.get("jefe", false) and fase == 1 and vida < vida_max * 0.5:
		romper_escudo()
		return
	sumar_postura(op.get("postura", 0.0) * (0.55 if grande() and not fuerte else 1.0))
	var lanza: float = op.get("lanza", 0.0)
	# lanzado ya a pegar, solo le paran las jugadas gordas (cargado, contraataque, remate, rebotes...): no el aporreo
	var firme: bool = estado == E.AVISO and op.get("tipo", "") in ["cadena", "giro", "embestida"]
	if firme:
		return
	if lanza > 0.0 and d.peso < 3.0 and not (estado == E.ROTO and op.tipo == "cadena"):
		lanzar(dir, lanza / d.peso)
		return
	velocity += dir * op.get("empuje", 0.0) / d.peso
	velocity = velocity.limit_length(700.0)
	if estado == E.ROTO or estado == E.ATURDIDO or estado == E.VUELA or grande():
		return
	# a mitad del aviso ya no se le corta con un golpe flojo: aporrear sin mirar tiene su precio
	if not fuerte and furia > 0.0:
		return
	# ni se le puede tener parado para siempre: al segundo golpe flojo seguido se revuelve y contesta
	if not fuerte:
		aguante += 1
		if aguante >= 2 and not maniqui:
			aguante = 0
			furia = 1.6
			espera = 0.0
			brillar(Color("#ff8a5c"), 1.0)
	altura = 0.0
	dura = 0.42 if fuerte else 0.24
	pasar(E.HERIDO)


func lanzar(dir: Vector2, fuerza: float) -> void:
	velocity = dir * minf(fuerza, 950.0)
	sube = 170.0 + fuerza * 0.12
	chocados = [self]
	altura = maxf(altura, 1.0)
	pasar(E.VUELA)


func _caer(dt: float) -> bool:
	sube -= 900.0 * dt
	altura += sube * dt
	if altura <= 0.0:
		altura = 0.0
		sube = 0.0
		return true
	return false


func _volar(dt: float) -> void:
	velocity *= exp(-dt * 1.3)
	carambola()
	if _caer(dt):
		arena.fx.polvo(global_position, 10)
		dura = 0.65
		pasar(E.HERIDO)


# En el aire se lleva por delante a los que pilla
func carambola() -> void:
	if velocity.length() < 260.0:
		return
	for otro in arena.enemigos.duplicate():
		if otro in chocados or otro.vida <= 0.0 or otro.global_position.distance_to(global_position) > radio + otro.radio + 14.0:
			continue
		chocados.append(otro)
		var dir := (velocity.normalized() + global_position.direction_to(otro.global_position)).normalized()
		var v := velocity.length()
		velocity *= 0.6
		otro.recibir(14.0, dir, {"empuje": 260.0, "postura": 18.0, "lanza": v * 0.75, "fuerte": true, "tipo": "carambola"})
		if otro.estado == E.VUELA:
			otro.chocados.append(self)
		if vida > 0.0 and not maniqui:
			vida = maxf(vida - 8.0, 1.0)
		arena.fx.texto(otro.global_position - Vector2(0, otro.d.alto + 20), "¡CARAMBOLA!", Color("#ff9df0"), 26)
		arena.estilo("carambola", 14.0)
		Tiempo.parar(0.05)
		Tiempo.temblar(0.25)
		Sonido.tocar("golpe_fuerte", 1.15)


func chocar_pared(v: Vector2, n: Vector2) -> void:
	velocity = v.bounce(n) * 0.35
	if _choca > 0.0:
		return
	_choca = 0.4
	arena.fx.polvo(global_position, 18, n)
	arena.fx.anillo(global_position - Vector2(0, altura + 20), 60.0, Color.WHITE, 0.25)
	Tiempo.parar(0.05)
	Tiempo.temblar(0.4)
	Sonido.tocar("pared")
	arena.jugador.ha_hecho.emit("pared")
	if estado == E.VUELA:
		arena.fx.texto(global_position - Vector2(0, d.alto + 16), "¡CRAC!", Color("#ffb26b"), 28)
		arena.estilo("pared", 14.0)
		recibir(20.0, n, {"empuje": 0.0, "postura": 26.0, "fuerte": true, "tipo": "pared"})


func romper_escudo() -> void:
	fase = 2
	vida = vida_max * 0.5
	postura = 0.0
	quitar_aviso()
	sprite.sprite_frames = load(HOJA % "jefe-antidisturbios-sin")
	sprite.offset = -Vector2(43, 82)
	arena.fx.texto(global_position - Vector2(0, d.alto + 20), "¡ESCUDO ROTO!", Color("#ff6b5e"), 38, 1.4)
	arena.fx.chispas(global_position, Vector2.UP, 50, Color("#cfe8ff"), PI, 80.0, 700.0)
	arena.fx.anillo(global_position, 260.0, Color("#cfe8ff"), 0.6, 14.0)
	Tiempo.parar(0.25)
	Tiempo.temblar(1.0)
	Tiempo.acercar(1.2, 0.5)
	Sonido.tocar("remate")
	aturdir(1.6)


func sujetar() -> void:
	velocity = Vector2.ZERO
	t = 0.0
	altura = 0.0


# El remate: a los normales los mata; a los grandes les quita un buen trozo
func rematado(dir: Vector2) -> void:
	postura = 0.0
	if grande():
		aturdir(0.7)
		recibir(170.0 if d.get("jefe", false) else 150.0, dir, {"fuerte": true, "tipo": "remate"})
		velocity = dir * 260.0
	elif maniqui:
		recibir(1.0, dir, {"fuerte": true, "tipo": "remate", "lanza": 500.0})
	else:
		recibir(vida + 40.0, dir, {"fuerte": true, "tipo": "remate", "lanza": 700.0})


func morir(dir: Vector2, op: Dictionary) -> void:
	vida = 0.0
	velocity = dir * clampf(maxf(op.get("lanza", 0.0), op.get("empuje", 0.0) * 1.6) / d.peso, 160.0, 900.0)
	sube = 130.0
	altura = maxf(altura, 1.0)
	chocados = [self]
	pasar(E.MUERTO)
	z_index = 0
	arena.fx.sangre(global_position, dir, 20 if not grande() else 60, d.alto * 0.5)
	arena.mancha(global_position + dir * 30.0)
	arena.ha_muerto(self)


func _muerto(dt: float) -> void:
	if altura > 0.0 or sube > 0.0:
		velocity *= exp(-dt * 1.6)
		carambola()
		if _caer(dt):
			arena.mancha(global_position)
	else:
		velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-dt * 7.0))
		z_index = -1
	if t > 5.0:
		modulate.a = maxf(modulate.a - dt, 0.0)
		if modulate.a <= 0.0:
			queue_free()


# ---------------------------------------------------------------- dibujo

func brillar(color: Color, fuerza: float) -> void:
	color_destello = color
	destello = fuerza


func poner(anim: String, k: float) -> void:   # k: por dónde va la animación, de 0 a 1
	var nombre: String = anim + "_" + DIRS[posmod(roundi(mira / (PI / 4)), 8)]
	if not sprite.sprite_frames.has_animation(nombre):
		nombre = anim + "_s" if sprite.sprite_frames.has_animation(anim + "_s") else "quieto_s"
	if sprite.animation != nombre:
		sprite.animation = nombre
	sprite.pause()
	var n := sprite.sprite_frames.get_frame_count(nombre)
	sprite.frame = clampi(int(k * n), 0, n - 1)


var _paso := 0.0

func animar() -> void:
	var dt: float = get_physics_process_delta_time() * Tiempo.mundo
	destello = move_toward(destello, 0.0, get_physics_process_delta_time() * 7.0)
	sacude = move_toward(sacude, 0.0, get_physics_process_delta_time() * 4.0)
	dano_visto = maxf(dano_visto - get_physics_process_delta_time() * 0.4, 0.0)
	piel.set_shader_parameter("destello", destello)
	piel.set_shader_parameter("color_destello", color_destello)
	var borde := Color(0, 0, 0, 0)
	if estado == E.ROTO:
		borde = Color("#ffd23f", 1.0 if fmod(t, 0.24) < 0.14 else 0.35)
	elif arena.jugador.contra_t > 0.0 and arena.jugador.contra_a == self:
		borde = Color("#ffffff")
	elif estado == E.AVISO and golpe.get("rojo", false):
		borde = Color("#ff3b3b")
	elif estado == E.AVISO:
		borde = Color("#ffc93c")
	piel.set_shader_parameter("contorno", borde)
	var golpeado := "golpe" if sprite.sprite_frames.has_animation("golpe_s") else "quieto"
	var escala := Vector2(2, 2)
	match estado:
		E.LLEGA, E.BUSCA:
			_paso = fmod(_paso + dt * velocity.length() / 95.0, 1.0)
			if velocity.length() > 14.0:
				poner("andar", _paso)
			else:
				poner("quieto", 0.0)
		E.AVISO:
			var anim: String = golpe.get("anim", d.get("anim", "ataque"))
			var nombre: String = anim + "_e" if sprite.sprite_frames.has_animation(anim + "_e") else anim + "_s"
			var n := float(sprite.sprite_frames.get_frame_count(nombre))
			var imp: float = golpe.get("impacto", d.impacto)
			if pegado:
				if fase == 1:
					poner("correr", fmod(t * 2.6, 1.0))
				else:
					poner("andar", fmod(t * 2.4, 1.0))
			else:
				# echarse atrás despacio, aguantar y soltarlo de golpe: eso es lo que hace que se vea venir
				var total := dura_aviso()
				var k := minf(t / (total * 0.45), 1.0) * (imp - 1.2) / n
				if total - t < 0.07:
					k = (imp + 0.1) / n
				poner(anim, k)
				var tenso := clampf(t / total, 0.0, 1.0)
				escala = Vector2(2.0 + 0.10 * tenso, 2.0 - 0.10 * tenso) if total - t > 0.1 else Vector2(1.9, 2.14)
		E.SIGUE:
			var anim: String = golpe.get("anim", d.get("anim", "ataque"))
			var nombre: String = anim + "_e" if sprite.sprite_frames.has_animation(anim + "_e") else anim + "_s"
			var n := float(sprite.sprite_frames.get_frame_count(nombre))
			var imp: float = golpe.get("impacto", d.impacto)
			poner(anim, lerpf((imp + 0.1) / n, 0.99, clampf(t / dura, 0.0, 1.0)))
		E.HERIDO:
			poner(golpeado, clampf(t / dura, 0.0, 0.99))
		E.ATURDIDO, E.ROTO:
			poner(golpeado, 0.42 + 0.12 * sin(t * 7.0))
		E.VUELA:
			poner(golpeado, 0.5)
		E.MUERTO:
			poner("muerte", clampf(t / 0.55, 0.0, 0.99))
	sprite.scale = sprite.scale.lerp(escala, 0.3)
	sprite.position = Vector2(randf_range(-1.0, 1.0) * sacude * 6.0, -altura)
	queue_redraw()


func _draw() -> void:
	var k := clampf(1.0 - altura / 260.0, 0.45, 1.0)
	draw_set_transform(Vector2(0, -2), 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2.ZERO, (radio + 7.0) * k, Color(0, 0, 0, 0.38 * k))
	draw_set_transform(Vector2.ZERO)
	if estado == E.MUERTO or d.get("jefe", false):
		return
	var y: float = -d.alto - 12.0 - altura
	if vida < vida_max:
		draw_rect(Rect2(-22, y, 44, 6), Color(0.05, 0.03, 0.08, 0.85))
		draw_rect(Rect2(-20, y + 2, 40.0 * vida / vida_max, 2), Color("#ff5a4e"))
	if postura > 0.0:
		var a: float = 20.0 * minf(postura / d.postura, 1.0)
		draw_rect(Rect2(-22, y + 7, 44, 5), Color(0.05, 0.03, 0.08, 0.85))
		draw_rect(Rect2(-a, y + 8, a * 2.0, 3), Color("#ffd23f") if estado != E.ROTO else Color.WHITE)
