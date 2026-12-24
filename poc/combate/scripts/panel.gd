# F1: los números del tacto, para cambiarlos mientras se pelea (Ajustes.LISTA). Se guardan solos al cerrarlo
extends PanelContainer

var _filas := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	position = Vector2(16, 110)
	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color(0.05, 0.04, 0.09, 0.92)
	fondo.set_content_margin_all(12)
	add_theme_stylebox_override("panel", fondo)
	var tema := Theme.new()
	tema.default_font = preload("res://assets/fuentes/jersey-25.ttf")
	tema.default_font_size = 17
	theme = tema
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	add_child(v)
	for k in Ajustes.LISTA:
		var dato: Array = Ajustes.LISTA[k]
		var h := HBoxContainer.new()
		var nombre := Label.new()
		nombre.text = dato[0]
		nombre.custom_minimum_size.x = 225
		var barra := HSlider.new()
		barra.min_value = dato[2]
		barra.max_value = dato[3]
		barra.step = dato[4]
		barra.value = Ajustes.v[k]
		barra.custom_minimum_size.x = 130
		barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		barra.focus_mode = Control.FOCUS_NONE     # (que las teclas de jugar no muevan la barra)
		var valor := Label.new()
		valor.custom_minimum_size.x = 48
		valor.text = str(snappedf(Ajustes.v[k], dato[4]))
		barra.value_changed.connect(func(x: float):
			Ajustes.v[k] = x
			valor.text = str(snappedf(x, dato[4])))
		for n in [nombre, barra, valor]:
			h.add_child(n)
		v.add_child(h)
		_filas[k] = barra
	var boton := Button.new()
	boton.text = "Volver a los de fábrica"
	boton.focus_mode = Control.FOCUS_NONE
	boton.pressed.connect(func():
		Ajustes.de_fabrica()
		for k in _filas:
			_filas[k].value = Ajustes.v[k])
	v.add_child(boton)
