# Lo común de la partida de prueba: el guardado de prueba, la alerta, el evento y el jefe que se piden.
# Es el primer eslabón de la cadena de archivos de la partida de prueba (ver partida_prueba.gd).
extends "res://scripts/nucleo/partida.gd"


func _ready() -> void:
	captura = true
	super()


# Compra un arma en la tienda del ordenador (ya abierto) y la saca del baúl a la mano, como hacía la tienda hasta el
# 15 nov (ahora lo comprado va al baúl): para las pruebas que compran un arma para usarla
func comprar_y_llevar(id: String) -> void:
	var antes: int = Guardado.cargar().baul_equipo.size()
	ordenador.comprar_arma(id)
	var g := Guardado.cargar()
	if g.baul_equipo.size() <= antes:
		return   # (no se ha comprado: no le llega o el baúl está lleno)
	var e: Dictionary = g.baul_equipo.pop_back()
	Guardado.escribir(g)
	llevar_arma(id, 0, true, true, Armas.estrenar(e))


func preparar_prueba() -> void:
	Guardado.usar("user://guardado-prueba")   # la prueba no toca el guardado de verdad (ni sus ajustes)
	# Johnny apunta y ataca solo (la ayuda "Disparo asistido"), como siempre en las pruebas: así limpia los
	# apartamentos y pelea con los jefes sin que nadie juegue. La que quiera el modo libre se lo pone (johnny.modo)
	Guardado.cambiar(func(g): g.ajustes.disparo_asistido = true)
	# Johnny ya no empieza con la pistola (Armas.SIEMPRE): las pruebas sí, como antes, con el regalo de bienvenida ya
	# cogido (si no, no saldría de la sala de mantenimiento). Salvo la del regalo (--regalo, prueba_sitios.gd)
	# (la llegada a la torre, --llegada con --edificio torre: Johnny llega sin nada, y desde el principio, con la azotea)
	if "--llegada" in OS.get_cmdline_user_args():
		Guardado.cambiar(func(g):
			g.llegada_torre = false
			g.llegada_azotea = false
			g.skin = "portero")   # (con una skin puesta: la llegada se la quita hasta la taquilla)
		johnny.skin = "portero"
	if not "--regalo" in OS.get_cmdline_user_args() and not ("--llegada" in OS.get_cmdline_user_args() and edificio == "torre"):
		Guardado.cambiar(func(g):
			g.regalo_cogido = true
			g.regalos_lanzables = preload("res://scripts/ui/tienda_armas.gd").REGALO_LANZABLES.duplicate())
		johnny.coger("pistola")
		johnny.sostener("cuerpo")
	# sin la fregona mejorada apartada de otra prueba (15 nov: partida.dar_fregona), salvo en la suya
	# (--fregona-mejorada, prueba_inventario.gd), que empieza con una Poco común sin estrenar
	Guardado.cambiar(func(g):
		g.baul_nuevo = false
		g.fregona = {"id": "fregona", "calidad": 1, "quedan": 2} if "--fregona-mejorada" in OS.get_cmdline_user_args() else {})
	SalaArmas.escondido = false   # la sala de pruebas, con sus líneas y su panel de daño a la vista (en el juego empieza sin ellos)
	# sin el repaso de los logros que salen del guardado (logros.gd, revisar): sus avisos saldrían en las fotos de
	# cualquier prueba; la de --logros lo hace a mano
	logros.repasar = false
	# con "--alerta 5", la prueba se juega con esa alerta (alerta.gd); sin él, sin alerta
	Alerta.nivel = int(Captura.dato("--alerta", "0"))
	# con "--evento apagon" (incendio, horda), la prueba de ese evento sorpresa (eventos.gd)
	eventos.forzado = Captura.dato("--evento")
	# con "--continuar", la partida a medias sí se guarda (partida_guardada.gd; prueba_varias.gd, probar_continuar)
	guarda_partida = "--continuar" in OS.get_cmdline_user_args()
	# con "--volver", los mapas se guardan al salir, como en el juego; en las demás, cada entrada hace uno nuevo (prueba_sitios.gd)
	guarda_mapas = "--volver" in OS.get_cmdline_user_args()
		# con "--lentos", avisa de cada fotograma lento (pruebas/lentos.gd), con cualquier prueba
	if "--lentos" in OS.get_cmdline_user_args():
		var lentos := preload("res://scripts/pruebas/lentos.gd").new()
		lentos.partida = self
		add_child(lentos)
	# con "--regalo", el regalo de bienvenida de la tienda sin coger y su tutorial sin ver (prueba_sitios.gd, probar_regalo)
	if "--regalo" in OS.get_cmdline_user_args():
		tutoriales_prueba = true
		Guardado.cambiar(func(g):
			g.regalo_cogido = false
			g.regalos_lanzables = []
			g.ajustes.tutoriales = true
			g.tutoriales.erase("tienda")
			g.tutoriales.erase("lanzables")
			g.tutoriales.erase("cambiar_arma")
			if not "baul" in g.tutoriales:
				g.tutoriales.append("baul")
			if not "ordenador" in g.tutoriales:
				g.tutoriales.append("ordenador"))
		Tutoriales.vistos_de = ""   # (que lo vuelva a leer)
	# con "--marcas-sala", los «!» de la sala de mantenimiento en la primera partida (prueba_sitios.gd, probar_marcas_sala):
	# con la guía y todos los tutoriales sin ver, y algo nuevo dentro del ordenador
	if "--marcas-sala" in OS.get_cmdline_user_args():
		guiado_prueba = true
		tutoriales_prueba = true
		Tutoriales.marcas = true
		Tutoriales.olvidar()
		Guardado.cambiar(func(g):
			g.partidas = 4   # (como en --guiado: la guía sale por «Que vuelvan a salir todos»)
			g.guia_otra_vez = true
			g.ajustes.tutoriales = true
			g.skins_nuevo = false
			g.sujetos_nuevos = ["normal"]   # (su «!» no se quita hasta hacer clic en él)
			for l in g.logros:
				if g.logros[l] == "conseguido":
					g.logros[l] = "cobrado")
	# con "--guiado", la guía de la primera partida (guia.gd; prueba_varias.gd, probar_guiado): como si fuera la primera
	if "--guiado" in OS.get_cmdline_user_args():
		guiado_prueba = true
		tutoriales_prueba = true   # (con las ventanas encendidas: así se ve que no sale ninguna)
		Tutoriales.olvidar()
		Guardado.cambiar(func(g):
			g.partidas = 4   # (no es la primera: sale por «Que vuelvan a salir todos», guia_otra_vez)
			g.guia_otra_vez = true
			g.ajustes.tutoriales = true)
	# con "--relato", los textos de la historia, también la introducción, que sale antes de empezar_prueba (prueba_varias.gd)
	if "--relato" in OS.get_cmdline_user_args():
		relatos_prueba = true
		Guardado.cambiar(func(g): g.relatos = [])
		call_deferred("probar_relato")


# En la prueba, el jefe que se ve es el de la 1ª planta (la segunda): que sea el antidisturbios, u otro con
# "--jefe cocinero", "--jefe modista" o "--jefe mascota"
func ordenar_jefes_prueba() -> void:
	var probar := Captura.dato("--jefe", "antidisturbios")
	if probar not in orden_jefes and "portera" in orden_jefes:
		# los Apartamentos sin --jefe: la portera en la planta baja, como siempre
		orden_jefes.erase("portera")
		orden_jefes.insert(0, "portera")
	if probar in orden_jefes:
		orden_jefes.erase(probar)
		orden_jefes.insert(1, probar)
	if "--joyeria" in OS.get_cmdline_user_args() or "--rueda" in OS.get_cmdline_user_args():
		Planta.joyeria_planta = 1   # la joyería en la planta baja, para ir derecho a su cámara acorazada
