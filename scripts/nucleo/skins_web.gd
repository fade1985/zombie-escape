# Las skins en la web (20 dic, lo pidió el dueño para que la página cargue antes): sus hojas pesan casi 14 MB y quien empieza no
# tiene ninguna, así que no van con el juego, sino aparte, en skins.zip (lo hace tools/skins_web.py al publicar; docs/WEB.md). Se baja
# de fondo, jugando, la primera vez que hace falta una hoja (Skins.hoja) o al ganar la primera skin (Skins.desbloquear). Mientras
# llega, Johnny sale como siempre, y en cuanto está, se le pone lo suyo. En el ordenador (el .exe y el editor) va todo dentro y
# esto no hace nada.
class_name SkinsWeb

const ARCHIVO := "skins.zip"               # no-tr (al lado de la página)
const DONDE := "/tmp/skins.zip"            # en la memoria del navegador, sin guardarse con las partidas
const ESPERAS := [3.0, 10.0, 30.0, 90.0]   # si falla la descarga, cuánto se espera para volver a probar (segundos)

static var estado := ""      # "" sin pedir, "bajando", "lista" o "fallo" (no-tr)
static var intento := 0


# Si en este juego las skins van aparte y aún no han llegado
static func falta() -> bool:
	return OS.has_feature("web") and estado != "lista"


static func pedir() -> void:
	if estado == "bajando" or not falta():
		return
	if ResourceLoader.exists("res://assets/sprites/conserje-48-guardia-%s.tres" % Skins.LISTA.keys()[0]):
		estado = "lista"   # (una web exportada con todo dentro)
		return
	estado = "bajando"
	intento = 0
	bajar.call_deferred()   # (puede pedirse mientras se monta la sala)


# Lo baja el navegador (fetch), de una vez: con HTTPRequest de Godot va a un trozo pequeño por fotograma y, en la web, tardaba más de
# veinte segundos (y el archivo que dejaba no se podía abrir)
const PIDE := "fetch(new URL('%s', document.baseURI)).then(r => { if (!r.ok) throw 'código ' + r.status; return r.arrayBuffer(); }).then(b => window.llegaSkins(b)).catch(e => window.llegaSkins(String(e)))"   # no-tr
static var aviso: JavaScriptObject   # (hay que tenerlo guardado: si no, el navegador avisa a nadie)

static func bajar() -> void:
	if aviso == null:
		aviso = JavaScriptBridge.create_callback(ha_llegado)
		JavaScriptBridge.get_interface("window").llegaSkins = aviso   # no-tr
	JavaScriptBridge.eval(PIDE % ARCHIVO, true)


# "datos": [lo que ha bajado] o, si ha fallado, [por qué]
static func ha_llegado(datos: Array) -> void:
	var arbol := Engine.get_main_loop() as SceneTree
	var que := ""
	if datos[0] is JavaScriptObject and JavaScriptBridge.is_js_buffer(datos[0]):
		var f := FileAccess.open(DONDE, FileAccess.WRITE)
		if f:
			f.store_buffer(JavaScriptBridge.js_buffer_to_packed_byte_array(datos[0]))
			f.close()
		if f and ProjectSettings.load_resource_pack(DONDE, false):
			estado = "lista"
			Registro.apuntar("Skins: descargadas")   # no-tr
			vestir(arbol)
			return
		que = "no se puede abrir"   # no-tr
	else:
		que = str(datos[0])
	Registro.apuntar("Skins: no se han podido descargar (%s)" % que)   # no-tr
	if intento >= ESPERAS.size():
		estado = "fallo"   # (se vuelve a pedir la próxima vez que haga falta una)
		return
	arbol.create_timer(ESPERAS[intento], true).timeout.connect(bajar)
	intento += 1


# A Johnny, que estaba como siempre, las hojas de la skin que lleva, sin cortar lo que esté haciendo (sea el arma que sea o
# tirado en el suelo: las de cada skin tienen las mismas animaciones)
static func vestir(arbol: SceneTree) -> void:
	for johnny in arbol.get_nodes_in_group("jugador"):
		if str(johnny.get("skin")) in Skins.LISTA:
			for dibujo: AnimatedSprite2D in [johnny.sprite, johnny.efectos, johnny.piernas]:
				cambiar(dibujo, Skins.hoja(dibujo.sprite_frames, johnny.skin))


static func cambiar(dibujo: AnimatedSprite2D, hoja: SpriteFrames) -> void:
	if hoja == dibujo.sprite_frames or not hoja.has_animation(dibujo.animation):
		return
	var animacion := dibujo.animation
	var fotograma := dibujo.frame
	var avance := dibujo.frame_progress
	var andando := dibujo.is_playing()
	dibujo.sprite_frames = hoja
	dibujo.animation = animacion
	if andando:
		dibujo.play(animacion)
	dibujo.set_frame_and_progress(fotograma, avance)
