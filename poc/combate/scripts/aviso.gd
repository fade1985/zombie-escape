# El aviso de un ataque pintado en el suelo (sombreadores/aviso.gdshader). Amarillo: se puede parar; rojo: hay que esquivarlo
class_name Aviso
extends ColorRect

const SOMBREADOR: Shader = preload("res://sombreadores/aviso.gdshader")
const AMARILLO := Color("#ffc93c")
const ROJO := Color("#ff3b3b")
var _m: ShaderMaterial


static func crear(capa: Node, radio: float, arco: float, franja: float, rojo: bool) -> Aviso:
	var a := Aviso.new()
	var lado := radio + 6.0
	a.size = Vector2(lado, lado) * 2.0
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a._m = ShaderMaterial.new()
	a._m.shader = SOMBREADOR
	a._m.set_shader_parameter("tono", ROJO if rojo else AMARILLO)
	a._m.set_shader_parameter("radio", radio)
	a._m.set_shader_parameter("medio_lado", lado)
	a._m.set_shader_parameter("arco", arco)
	a._m.set_shader_parameter("franja", franja)
	a.material = a._m
	capa.add_child(a)
	return a


func poner(pos: Vector2, angulo: float, lleno: float, fuerza := 1.0) -> void:
	position = pos - size * 0.5
	_m.set_shader_parameter("centro", angulo)
	_m.set_shader_parameter("lleno", lleno)
	_m.set_shader_parameter("fuerza", fuerza)
