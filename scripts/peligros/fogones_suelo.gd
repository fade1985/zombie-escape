# El suelo de la sala del incinerador de la morgue de Torre Velaria (22 dic, el dueño: igual que el de la cocina del cocinero y que
# funcione igual). El suelo es de rejillas de acero como las suyas, pero más pequeñas (3×3 casillas,
# justas en la sala) y sin ellas en la franja de arriba, la de los muebles (peligros.gd, FRANJA_FOGONES; las pinta mapa.gd, dibujar_fondo).
# Mientras Johnny está dentro, cada
# CADA segundos se pone al rojo en damero (FogonesDamero): primero unos cuadros y luego los otros. Quema a Johnny y también a los
# durmientes que pille encima, dormidos o no: les quita lo mismo y los deja ardiendo. Con la sala limpia se apaga.
# {tipo, sala, casillas (Rect2i, las de las rejillas)} en los datos (peligros.gd, de_tienda)
extends Node2D

const CADA := 9.0        # como los del cocinero en su primera fase (cocinero.gd, ESPERAS y AVISO_DAMERO)
const PRIMERA := 4.0     # lo que tarda la primera vez, al entrar
const AVISO := 1.1
const CELDA := 96.0

var datos: Dictionary
var mapa: Node
var espera := PRIMERA


func montar(d: Dictionary, m: Node) -> void:
	datos = d
	mapa = m
	name = "FogonesSuelo"   # no-tr (nombre de nodo)


func _physics_process(delta: float) -> void:
	var johnny := get_tree().get_first_node_in_group("jugador")
	if johnny == null or not johnny.vivo or mapa.sitio.get("limpio", false) or mapa.zona_en(johnny.global_position) != datos.sala:
		return
	espera -= delta
	if espera <= 0.0:
		espera = CADA
		encender()


func encender() -> void:
	var f := FogonesDamero.new()
	f.aviso = AVISO
	f.quema_zombis = true
	f.celda = CELDA
	f.efecto = "fogon-llamas-chico"
	f.cuarto = Rect2(Vector2(datos.casillas.position) * 32.0, Vector2(datos.casillas.size) * 32.0)
	f.position = f.cuarto.get_center()
	get_parent().add_child(f)
