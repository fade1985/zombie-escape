# El tiempo y la cámara, que es de donde sale casi todo el "peso" de los golpes:
#   parar(s)         el parón: todo se congela un instante al dar un golpe
#   ralentizar(s, k) cámara lenta SOLO para los enemigos (mundo): Johnny sigue a su velocidad. Es el premio de la esquiva perfecta
#   temblar(k)       el temblor, de 0 a 1; se suma y se calma solo
#   empujon(v)       un tirón de la cámara hacia un lado, en la dirección del golpe
#   acercar(k, s)    un acercón de la cámara
extends Node

const CONGELADO := 0.02

var mundo := 1.0            # a qué velocidad van los enemigos (1 = normal)
var trauma := 0.0
var tiron := Vector2.ZERO
var zoom := 1.0
var real := 0.0             # lo que ha durado de verdad esta imagen, sin contar parones
var _paron := 0.0
var _escala := 1.0          # la velocidad del juego puesta en la imagen anterior: con ella viene calculado "delta"
var _lento_t := 0.0
var _lento_k := 1.0
var _zoom_t := 0.0
var _zoom_k := 1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = -100


func _process(delta: float) -> void:
	real = minf(delta / _escala, 0.05)
	if get_tree().paused:
		_poner(1.0)
		return
	_paron = maxf(_paron - real, 0.0)
	_poner(CONGELADO if _paron > 0.0 else 1.0)
	if _paron > 0.0:
		return
	_lento_t = maxf(_lento_t - real, 0.0)
	mundo = move_toward(mundo, _lento_k if _lento_t > 0.0 else 1.0, real * (14.0 if _lento_t > 0.0 else 3.0))
	trauma = maxf(trauma - real * 2.4, 0.0)
	tiron = tiron.lerp(Vector2.ZERO, 1.0 - exp(-real * 16.0))
	_zoom_t = maxf(_zoom_t - real, 0.0)
	zoom = lerpf(zoom, _zoom_k if _zoom_t > 0.0 else 1.0, 1.0 - exp(-real * (18.0 if _zoom_t > 0.0 else 7.0)))


func _poner(k: float) -> void:
	_escala = k
	Engine.time_scale = k


func parar(segundos: float) -> void:
	_paron = maxf(_paron, segundos * Ajustes.v.paron)


func ralentizar(segundos: float, k := 0.2) -> void:
	if segundos > 0.0:
		_lento_t = maxf(_lento_t, segundos)
		_lento_k = k


func normal() -> void:
	_lento_t = 0.0


func lento() -> bool:
	return _lento_t > 0.0


func temblar(k: float) -> void:
	trauma = minf(trauma + k * Ajustes.v.temblor, 1.0)


func empujon(fuerza: Vector2) -> void:
	tiron += fuerza * Ajustes.v.temblor


func acercar(k: float, segundos: float) -> void:
	_zoom_k = k
	_zoom_t = segundos


func reiniciar() -> void:
	_paron = 0.0
	_lento_t = 0.0
	_zoom_t = 0.0
	mundo = 1.0
	trauma = 0.0
