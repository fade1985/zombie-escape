# Los sonidos, sintetizados al arrancar (como en el juego: nota = [Hz, duración, onda, volumen, deslizar, retraso]), y la
# música en dos capas: la base suena siempre y la intensa entra cuando el ritmo del combate sube.
extends Node

const MEZCLA := 22050
const EFECTOS := {
	"aire": [[620, 0.09, "ruido", 0.10, -420], [420, 0.08, "triangulo", 0.05, -300]],
	"aire_fuerte": [[420, 0.17, "ruido", 0.16, -330], [260, 0.16, "triangulo", 0.10, -190]],
	"golpe": [[170, 0.09, "cuadrada", 0.13, -110], [95, 0.13, "seno", 0.34, -50], [2400, 0.03, "ruido", 0.14, -1500]],
	"golpe_fuerte": [[130, 0.16, "cuadrada", 0.15, -90], [75, 0.30, "seno", 0.50, -40], [1700, 0.08, "ruido", 0.22, -1300]],
	"corte": [[3200, 0.07, "ruido", 0.16, -2300], [150, 0.10, "seno", 0.30, -70], [1900, 0.05, "sierra", 0.05, -1200]],
	"parry": [[2093, 0.30, "seno", 0.20, -20], [3136, 0.24, "seno", 0.13, -20], [4186, 0.16, "triangulo", 0.08], [5200, 0.03, "ruido", 0.24, -2000], [110, 0.16, "seno", 0.36, -50]],
	"brillo": [[1760, 0.05, "seno", 0.10], [2637, 0.10, "seno", 0.09, 0, 0.03]],
	"peligro": [[196, 0.16, "sierra", 0.09, -20], [185, 0.16, "cuadrada", 0.05, -20]],
	"esquiva": [[300, 0.13, "seno", 0.10, 420], [1500, 0.10, "ruido", 0.05, -900]],
	"perfecta": [[523, 0.45, "seno", 0.13, -260], [784, 0.45, "seno", 0.10, -390], [1568, 0.3, "triangulo", 0.05, -900]],
	"contra": [[880, 0.10, "sierra", 0.08, 900], [90, 0.32, "seno", 0.5, -45], [2600, 0.12, "ruido", 0.24, -2100]],
	"roto": [[1200, 0.08, "ruido", 0.24, -600], [660, 0.10, "cuadrada", 0.07, -300], [440, 0.22, "cuadrada", 0.07, -240, 0.07]],
	"remate": [[60, 0.45, "seno", 0.6, -25], [900, 0.25, "ruido", 0.32, -800], [180, 0.2, "sierra", 0.12, -120], [1047, 0.2, "triangulo", 0.07, 0, 0.05]],
	"pared": [[80, 0.22, "seno", 0.5, -40], [500, 0.14, "ruido", 0.26, -430]],
	"escudo": [[740, 0.12, "cuadrada", 0.06, -60], [1480, 0.10, "triangulo", 0.08, -90], [3000, 0.03, "ruido", 0.12, -1000]],
	"dano": [[200, 0.22, "sierra", 0.16, -120], [80, 0.2, "seno", 0.35, -35]],
	"cargado": [[880, 0.06, "seno", 0.12], [1320, 0.14, "seno", 0.12, 0, 0.05]],
	"escupe": [[360, 0.16, "ruido", 0.15, -200], [240, 0.14, "seno", 0.12, -140]],
	"rango": [[659, 0.07, "cuadrada", 0.05], [880, 0.07, "cuadrada", 0.05, 0, 0.06], [1319, 0.14, "cuadrada", 0.05, 0, 0.12]],
	"oleada": [[392, 0.14, "cuadrada", 0.06], [523, 0.14, "cuadrada", 0.06, 0, 0.12], [784, 0.3, "cuadrada", 0.06, 0, 0.24]],
	"listo": [[784, 0.08, "triangulo", 0.12], [1175, 0.08, "triangulo", 0.12, 0, 0.07], [1568, 0.22, "triangulo", 0.12, 0, 0.14]],
	"especial": [[110, 0.6, "sierra", 0.12, 330], [220, 0.6, "seno", 0.2, 660]],
	"tajo": [[4200, 0.06, "ruido", 0.16, -2600], [1400, 0.05, "sierra", 0.05, 700]],
	"muerte_johnny": [[330, 0.7, "sierra", 0.12, -280], [165, 0.9, "seno", 0.3, -120]],
	"arma": [[520, 0.04, "cuadrada", 0.05], [780, 0.06, "cuadrada", 0.05, 0, 0.04]],
	"nope": [[150, 0.10, "cuadrada", 0.05, -40]],
	"salto": [[120, 0.25, "seno", 0.3, 160], [400, 0.12, "ruido", 0.1, 200]],
}

var _grabados := {}
var _ultimo := {}
var _voces: Array[AudioStreamPlayer] = []
var _siguiente := 0
var _base: AudioStreamPlayer
var _intensa: AudioStreamPlayer
var intensidad := 0.0      # de 0 a 1: la pone la arena según el ritmo


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 20:
		var voz := AudioStreamPlayer.new()
		voz.bus = &"Efectos"
		add_child(voz)
		_voces.append(voz)
	for nombre in EFECTOS:
		_grabados[nombre] = [_sintetizar(EFECTOS[nombre]), _sintetizar(EFECTOS[nombre])]
	_base = _capa("res://assets/musica/jefe-de-planta-base.ogg", -13.0)
	_intensa = _capa("res://assets/musica/jefe-de-planta-intensa.ogg", -60.0)
	_base.play()
	_intensa.play()


func _capa(ruta: String, volumen: float) -> AudioStreamPlayer:
	var r := AudioStreamPlayer.new()
	var pista: AudioStreamOggVorbis = load(ruta)
	pista.loop = true
	r.stream = pista
	r.volume_db = volumen
	r.bus = &"Musica"
	add_child(r)
	return r


func _process(_delta: float) -> void:
	var quiere := lerpf(-46.0, -11.0, sqrt(clampf(intensidad, 0.0, 1.0)))
	_intensa.volume_db = lerpf(_intensa.volume_db, quiere, 1.0 - exp(-Tiempo.real * 2.5))
	# En la cámara lenta la música se frena: se oye que el mundo va despacio
	var tono := lerpf(0.72, 1.0, Tiempo.mundo)
	_base.pitch_scale = tono
	_intensa.pitch_scale = tono


func musica_si(si: bool) -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Musica"), not si)


# "tono" sube o baja la nota: los golpes de una cadena suben un poco cada uno
func tocar(nombre: String, tono := 1.0, volumen := 0.0) -> void:
	var ahora := Time.get_ticks_msec()
	if ahora - int(_ultimo.get(nombre, -1000)) < 28:   # (diez golpes en el mismo instante suenan como uno)
		return
	_ultimo[nombre] = ahora
	var voz := _voces[_siguiente]
	_siguiente = (_siguiente + 1) % _voces.size()
	voz.stream = _grabados[nombre].pick_random()
	voz.pitch_scale = tono * randf_range(0.95, 1.05)
	voz.volume_db = volumen + randf_range(-1.0, 1.0)
	voz.play()


func _sintetizar(notas: Array) -> AudioStreamWAV:
	var largo := 0.0
	for n in notas:
		largo = maxf(largo, _dato(n, 5) + n[1] + 0.02)
	var muestras := PackedFloat32Array()
	muestras.resize(int(largo * MEZCLA) + 1)
	for n in notas:
		var f0: float = n[0]
		var f1 := maxf(30.0, f0 + _dato(n, 4))
		var vol: float = n[3]
		var onda: String = n[2]
		var empieza := int(_dato(n, 5) * MEZCLA)
		var cuantas := int(n[1] * MEZCLA)
		var fase := 0.0
		var azar := 0.0
		for i in cuantas:
			var t := float(i) / cuantas
			var antes := fase
			fase = fmod(fase + f0 * pow(f1 / f0, t) / MEZCLA, 1.0)
			if onda == "ruido" and fase < antes:
				azar = randf_range(-1.0, 1.0)
			var s := azar
			match onda:
				"cuadrada": s = 1.0 if fase < 0.5 else -1.0
				"triangulo": s = 4.0 * absf(fase - 0.5) - 1.0
				"sierra": s = 2.0 * fase - 1.0
				"seno": s = sin(fase * TAU)
			muestras[empieza + i] += s * vol * pow(0.001 / vol, t)
	var datos := PackedByteArray()
	datos.resize(muestras.size() * 2)
	for i in muestras.size():
		datos.encode_s16(i * 2, int(clampf(muestras[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MEZCLA
	wav.data = datos
	return wav


func _dato(n: Array, i: int) -> float:
	return float(n[i]) if n.size() > i else 0.0
