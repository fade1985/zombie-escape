# El personal del laboratorio de Torre Velaria (19 dic, el dueño): personas normales trabajando, con su mono blanco, en todas sus
# estancias. Casi todos, quietos y de frente; en producción, dos que se miran y hablan por turnos. No es un peligro todavía: va con
# ellos (peligros.gd, "personal") para que aquí mismo se haga la cinemática de la fuga del mutágeno, en la que mutan en durmientes de
# fuego (la idea entera, en assets/sources/personal-laboratorio-gpt/idea-del-dueno.txt). Mientras tanto, en el laboratorio no hay horda
# (planta.gd).
# Prueba: --captura --edificio torre --departamentos --tipo laboratorio
extends Node2D

# Dónde pisa cada uno, en casillas de su estancia (como los muebles "libre" de Catalogo.SALAS): [x, y] o [x, y, hacia dónde mira].
# Los que miran de lado son los que hablan. Con la puerta abajo, las tres filas de abajo de las estancias de arriba (producción, I+D
# y calidad) las tapa el tabique; con la puerta arriba, las de las otras cuatro
const SITIOS := {
	"abajo": {
		"tienda": [[8.9, 7.6, "e"], [11.1, 7.6, "o"], [3.4, 7.0], [16.6, 7.0]],
		"investigacion": [[3.0, 5.2], [8.6, 5.2], [6.0, 10.6]],
		"calidad": [[9.0, 6.7], [9.0, 11.7]],
		"camara_fria": [[4.6, 4.6], [10.4, 5.4]],
		"esclusa": [[2.4, 8.2], [8.2, 8.4]],
		"lavado": [[4.4, 4.2], [4.2, 8.6]],
		"residuos": [[3.6, 5.2]],
	},
	"arriba": {
		"tienda": [[8.9, 8.6, "e"], [11.1, 8.6, "o"], [3.4, 7.8], [16.6, 7.8]],
		"investigacion": [[3.0, 5.6], [8.6, 5.6], [6.0, 12.4]],
		"calidad": [[9.0, 7.0], [9.0, 13.4]],
		"camara_fria": [[4.6, 3.6], [10.4, 3.6]],
		"esclusa": [[2.4, 6.3], [8.2, 6.0]],
		"lavado": [[4.4, 3.8], [7.2, 6.4]],
		"residuos": [[4.2, 4.0]],
	}}
const CASILLA := 32.0
const CUERPO := 56.0              # a menos de esto del científico muerto con su página no se pone a nadie
const TURNO := [2.2, 3.6]         # lo que habla cada uno antes de dejarle hablar al otro (segundos: de, a)

var datos: Dictionary
var mapa: Node
var todos: Array[Trabajador] = []
var hablan: Array[Trabajador] = []   # los dos que se miran
var turno := 0
var falta := 1.0                     # lo que queda para cambiar de turno


func montar(d: Dictionary, m: Node) -> void:
	datos = d
	mapa = m
	name = "PersonalLaboratorio"   # no-tr (nombre de nodo)
	var apt: Dictionary = m.sitio.apt
	var sitios: Dictionary = SITIOS[apt.entrada.lado]
	for s in apt.salas:
		for lugar in sitios.get(s.uso, []):
			var pies := Vector2(s.c0 + lugar[0], s.f0 + lugar[1]) * CASILLA
			if d.get("cuerpo", Vector2.INF).distance_to(pies) < CUERPO:
				continue
			var quien := Trabajador.new()
			quien.montar(pies.round(), lugar[2] if lugar.size() > 2 else "s")
			quien.zona = s.id
			m.cosas.add_child(quien)
			todos.append(quien)
			if lugar.size() > 2:
				hablan.append(quien)


# La conversación: habla uno mientras el otro escucha, y se turnan
func _process(delta: float) -> void:
	if hablan.size() < 2:
		return
	falta -= delta
	if falta > 0.0:
		return
	falta = randf_range(TURNO[0], TURNO[1])
	turno = 1 - turno
	hablan[turno].poner_modo("hablar")
	hablan[1 - turno].poner_modo("quieto")
