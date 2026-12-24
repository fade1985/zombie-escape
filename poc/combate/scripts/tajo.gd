# El haz de un golpe (sombreadores/tajo.gdshader): una media luna que sigue a quien pega y se borra sola
class_name Tajo
extends ColorRect

const SOMBREADOR: Shader = preload("res://sombreadores/tajo.gdshader")
var _t := 0.0
var _dura := 0.2


static func lanzar(quien: Node2D, angulo: float, radio: float, arco: float, color: Color, sentido := 1.0, dura := 0.2, grueso := 0.45) -> void:
	var haz := Tajo.new()
	var lado := radio + 8.0
	haz.size = Vector2(lado, lado) * 2.0
	haz.position = Vector2(-lado, -lado - 26.0)
	haz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	haz.z_index = 6
	haz._dura = dura
	var m := ShaderMaterial.new()
	m.shader = SOMBREADOR
	m.set_shader_parameter("tono", color)
	m.set_shader_parameter("radio", radio)
	m.set_shader_parameter("medio_lado", lado)
	m.set_shader_parameter("centro", angulo)
	m.set_shader_parameter("arco", minf(arco, TAU - 0.01))
	m.set_shader_parameter("sentido", sentido)
	m.set_shader_parameter("grueso", grueso)
	haz.material = m
	quien.add_child(haz)


func _process(delta: float) -> void:
	_t += delta / _dura
	if _t >= 1.0:
		queue_free()
		return
	(material as ShaderMaterial).set_shader_parameter("t", _t)
