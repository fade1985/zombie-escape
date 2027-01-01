# El bestiario: cada enemigo del juego con su nombre, una frase y su dibujo de frente, para el programa
# «Colecciones» del ordenador de la sala de mantenimiento (ui/ordenador.gd). Un enemigo se apunta como visto la
# primera vez que nace en una partida (partida.gd, meter_zombi; el maniquí vivo lo apunta modista.gd y el gerente
# mutado, gerente.gd) y queda en el guardado para siempre ("bestiario"). Los que aún no se han visto, el ordenador
# los enseña sin dibujo y con «?».
#
# Campos de cada entrada (la clave es el tipo del enemigo, el de Partida.ZOMBIS; el maniquí y el gerente mutado no
# nacen por ahí y llevan la suya):
#   nombre     el que se lee en la ficha
#   frase      lo que cuenta de él (una pista de cómo se le gana)
#   edificios  en cuáles sale ("apartamentos", "centro", "torre"): cada edificio enseña los suyos
#   hoja       su SpriteFrames (el maniquí, un PNG entero)
#   recorte    el trozo dibujado dentro de la celda del fotograma de frente (sin los márgenes vacíos). Lo escribe
#              `py tools/recortes_bestiario.py` (repetir si cambia una hoja): así el juego no tiene que leer la imagen
#   retrato    la animación de frente de la que se saca el dibujo ("quieto_s" si la tiene; si no, "reposo_s")
#   escala     a cuánto se dibuja en el juego (la del sprite en su escena: 2 casi todos, también la dependienta y el de
#              tentáculos desde que van reducidos, 19 nov; el gerente y el doctor Salas antes de cambiar, 1,2; el
#              Sujeto 1, 1,4). Con ella, el ordenador los enseña a todos en
#              proporción: el grande, grande y el pequeño, pequeño (ver tamano)
#   jefe       true en los jefes de planta y en el jefe final
#   oculto     true en los que aún no salen en la partida (solo en F9): tienen su ficha en el cartel de derrota y en la Exposición, pero
#              ni se apuntan, ni salen en «Sujetos», ni cuentan para el logro de completar el bestiario, que sería imposible
#
# PARA CAMBIAR los nombres o las frases, aquí. Lo único que no hay que tocar es la clave de una entrada ya
# publicada: el guardado apunta los vistos por su clave. Los nombres y las frases están en español entre las marcas
# de traducir (docs/IDIOMAS.md): quien los enseñe usa nombre(id) y frase(id), que los devuelven ya traducidos.
class_name Bestiario

# [traducir]
const LISTA := {
	"normal": {"nombre": "El vecino",
		"frase": "Llegó de madrugada en un camión de Velaria, a cambio de un piso gratis. Ahora es un durmiente: no saluda en la escalera, muerde.",
		"edificios": ["apartamentos", "centro", "torre"], "hoja": "res://assets/sprites/zombi-vecino.tres",
		"recorte": Rect2i(41, 31, 30, 49), "retrato": "reposo_s", "escala": 2, "jefe": false},
	"vecina": {"nombre": "La vecina",
		"frase": "Se pasaba el día pegada a la mirilla. Ahora baja en bata y rulos a ver qué es ese ruido, y el ruido eres tú.",
		"edificios": ["apartamentos"], "hoja": "res://assets/sprites/zombi-vecina.tres",
		"recorte": Rect2i(40, 31, 32, 49), "retrato": "reposo_s", "escala": 2, "jefe": false},
	# los de uniforme de los Apartamentos (31 dic, el dueño)
	"durmiente_policia": {"nombre": "El policía",
		"frase": "Vino porque los vecinos se quejaban del ruido. Ya no lee los derechos a nadie: va directo al zarpazo.",
		"edificios": ["apartamentos"], "hoja": "res://assets/sprites/zombi-policia.tres",
		"recorte": Rect2i(41, 31, 30, 49), "retrato": "reposo_s", "escala": 2, "jefe": false},
	"durmiente_militar": {"nombre": "El militar",
		"frase": "Lo mandaron a acordonar el edificio y se quedó dentro. Sigue sin dejar salir a nadie, pero ahora a zarpazos.",
		"edificios": ["apartamentos"], "hoja": "res://assets/sprites/zombi-militar.tres",
		"recorte": Rect2i(41, 32, 30, 48), "retrato": "reposo_s", "escala": 2, "jefe": false},
	# el de su piso (M126, zombi_cazador.gd). La frase insinúa cómo se le gana sin decirlo: el dueño quiere que se descubra (1 ene).
	# QUITARLE "oculto" cuando su piso salga en la partida (Planta.piso_cazador)
	"cazador": {"nombre": "El cazador",
		"frase": "Se ha pasado la vida poniendo trampas y nunca ha caído en una. Mientras cruce las hachas, ni lo intentes. Y a oscuras, manda él.",
		"edificios": ["apartamentos"], "hoja": "res://assets/sprites/zombi-cazador.tres",
		"recorte": Rect2i(31, 29, 34, 49), "retrato": "guardia_s", "escala": 2, "jefe": false, "oculto": true},
	"lento": {"nombre": "El arrastrado",
		"frase": "Le falta la mitad de abajo y no se ha enterado. Se arrastra con las manos y lo deja todo perdido.",
		"edificios": ["apartamentos", "centro", "torre"], "hoja": "res://assets/sprites/zombi-arrastrado.tres",
		"recorte": Rect2i(24, 27, 31, 28), "retrato": "reposo_s", "escala": 2, "jefe": false},
	"rapido": {"nombre": "El corredor",
		"frase": "Salió a correr el día del mutágeno y todavía no ha parado. Frena fatal: apártate y se pasa de largo.",
		"edificios": ["apartamentos", "centro", "torre"], "hoja": "res://assets/sprites/zombi-corredor.tres",
		"recorte": Rect2i(41, 31, 30, 49), "retrato": "reposo_s", "escala": 2, "jefe": false},
	"explosivo": {"nombre": "El inestable",
		"frase": "Un hombretón con gabardina. Cuando la abre no es para enseñarte nada bueno: corre.",
		"edificios": ["apartamentos", "centro", "torre"], "hoja": "res://assets/sprites/zombi-inestable.tres",
		"recorte": Rect2i(26, 18, 44, 61), "retrato": "quieto_s", "escala": 2, "jefe": false},
	"tentaculos": {"nombre": "El de los tentáculos",
		"frase": "Un campo de fuerza le para las balas y los chorros: a golpes, o con algo que lanzarle. Cuando más le brillen los tentáculos, apártate.",
		"edificios": ["apartamentos", "centro", "torre"], "hoja": "res://assets/sprites/zombi-tentaculos.tres",
		"recorte": Rect2i(22, 26, 52, 57), "retrato": "quieto_s", "escala": 2, "jefe": false},
	"venenoso": {"nombre": "El gordo",
		"frase": "Guarda las distancias y escupe un moco que deja el suelo envenenado.",
		"edificios": ["apartamentos", "centro", "torre"], "hoja": "res://assets/sprites/zombi-gordo.tres",
		"recorte": Rect2i(20, 20, 56, 59), "retrato": "quieto_s", "escala": 2, "jefe": false},
	# la de las uñas (23 nov; desde el 1 ene, una mujer)
	"unas": {"nombre": "La de las uñas",
		"frase": "No se corta las uñas desde el mutágeno: te las lanza de tres en tres. Cuando ponga las manos por delante, apártate de lado.",
		"edificios": ["apartamentos", "centro", "torre"], "hoja": "res://assets/sprites/zombi-unas-48.tres",
		"recorte": Rect2i(25, 30, 46, 52), "retrato": "quieto_s", "escala": 2, "jefe": false},
	"portera": {"nombre": "La portera",
		"frase": "Lo tenía todo controlado: las llaves, los recibos y ahora a los vecinos. La fregona no es para limpiar.",
		"edificios": ["apartamentos"], "hoja": "res://assets/sprites/jefe-portera.tres",
		"recorte": Rect2i(32, 36, 59, 70), "retrato": "quieto_s", "escala": 2, "jefe": true},
	"dependienta": {"nombre": "La dependienta",
		"frase": "Lleva 31 horas de pie y sigue sonriendo. Cuando grita «¡¡¡AAAHHH!!!», la tienda entera se despierta hecha una furia.",
		"edificios": ["centro"], "hoja": "res://assets/sprites/zombi-dependienta.tres",
		"recorte": Rect2i(23, 10, 18, 46), "retrato": "quieto_s", "escala": 2, "jefe": false},
	"vigilante": {"nombre": "El vigilante",
		"frase": "Sigue haciendo la ronda. Si oye rugir a su jefe, viene corriendo con la porra por delante.",
		"edificios": ["centro"], "hoja": "res://assets/sprites/zombi-vigilante.tres",
		"recorte": Rect2i(34, 32, 27, 47), "retrato": "quieto_s", "escala": 2, "jefe": false},
	# el guardia, el jefe de seguridad (17 nov: con su propio dibujo, hecho con GPT)
	"guardia": {"nombre": "El guardia de la llave maestra",
		"frase": "Lleva la llave maestra de la planta y lo sabe. Hasta que ruge, nada le hace daño; en cuanto te ve, ruge y llama a sus guardias.",
		"edificios": ["centro"], "hoja": "res://assets/sprites/zombi-guardia.tres",
		"recorte": Rect2i(32, 32, 31, 47), "retrato": "quieto_s", "escala": 2, "jefe": false},
	# los de Torre Velaria. El oficinista y el escolta se quitaron del juego el 22 dic (el dueño)
	# el científico (22 dic): en la horda de la llegada a la torre y, él solo, en el invernadero; desde el 1 ene, también en los Apartamentos
	"durmiente_cientifico": {"nombre": "El científico",
		"frase": "Trabajaba en el somnífero de Velaria y acabó probando su propia medicina. Solo da zarpazos, pero nunca viene solo: que no te rodeen.",
		"edificios": ["apartamentos", "torre"], "hoja": "res://assets/sprites/zombi-cientifico-48.tres",
		"recorte": Rect2i(33, 27, 30, 52), "retrato": "reposo_s", "escala": 2, "jefe": false},
	# los otros de la llegada a la torre (SOLO_LLEGADA, abajo) y los del laboratorio y la Sala de especímenes (22 dic)
	"durmiente_sujeto": {"nombre": "El sujeto de pruebas",
		"frase": "Se apuntó a un ensayo de Velaria y le dieron un mono naranja. Nadie le ha dicho que ya ha terminado: sigue dando zarpazos.",
		"edificios": ["torre"], "hoja": "res://assets/sprites/zombi-sujeto.tres",
		"recorte": Rect2i(35, 29, 27, 50), "retrato": "reposo_s", "escala": 2, "jefe": false},
	# la élite electrocutada de la Sala de servidores (31 dic, idea del dueño; hackeo.gd y zombi_elite.gd)
	"durmiente_elite": {"nombre": "La élite electrocutada",
		"frase": "Le quitaron el fusil y le enchufaron a un servidor. Cuando junta las manos, lanza una descarga que rebota dos veces: no te fíes si pasa de largo.",
		"edificios": ["torre"], "hoja": "res://assets/sprites/zombi-elite.tres",
		"recorte": Rect2i(33, 27, 31, 52), "retrato": "reposo_s", "escala": 2, "jefe": false},
	# la masa de mutágeno de la Zona de residuos (31 dic, idea del dueño; masa_residuos.gd y zombi_masa.gd)
	"masa": {"nombre": "La masa de mutágeno",
		"frase": "Todo lo que Velaria tiró a la basura, junto y con hambre. Si la hieres, se parte en dos: más pequeñas y más rápidas. Cuando apriete los dientes, apártate de su lengua.",
		"edificios": ["torre"], "hoja": "res://assets/sprites/zombi-masa.tres",
		"recorte": Rect2i(39, 28, 114, 82), "retrato": "reposo_s", "escala": 2, "jefe": false},
	"durmiente_secretaria": {"nombre": "La secretaria",
		"frase": "«Velaria, ¿dígame?» Sigue con los cascos puestos, pero ya no pasa llamadas: da zarpazos. Que no te acorrale.",
		"edificios": ["torre"], "hoja": "res://assets/sprites/zombi-secretaria.tres",
		"recorte": Rect2i(37, 29, 22, 50), "retrato": "reposo_s", "escala": 2, "jefe": false},
	"durmiente_directivo": {"nombre": "El directivo",
		"frase": "Antes mandaba a otros a por ti; ahora viene en persona. El traje es caro, pero los zarpazos son de lo más corriente.",
		"edificios": ["torre"], "hoja": "res://assets/sprites/zombi-directivo.tres",
		"recorte": Rect2i(34, 29, 28, 50), "retrato": "reposo_s", "escala": 2, "jefe": false},
	# (su clave, "durmiente_fuego" y no "fuego", que en el cartel de derrota es el fuego del suelo: menus.gd, PELIGROS)
	"durmiente_fuego": {"nombre": "El durmiente de fuego",
		"frase": "Arde por dentro de su traje. Si coge aire, viene una bola de fuego: ruedas y no te toca. Con fuego no le harás nada.",
		"edificios": ["torre"], "hoja": "res://assets/sprites/zombi-fuego.tres",
		"recorte": Rect2i(33, 30, 31, 55), "retrato": "reposo_s", "escala": 2, "jefe": false},
	"engendro": {"nombre": "El engendro",
		"frase": "Velaria no llegó a terminarlo. Sale del tanque a medio hacer y con hambre: túmbalo antes de que se junte con los demás.",
		"edificios": ["torre"], "hoja": "res://assets/sprites/zombi-engendro.tres",
		"recorte": Rect2i(20, 9, 24, 47), "retrato": "reposo_s", "escala": 2, "jefe": false},
	"gigante": {"nombre": "El durmiente grande",
		"frase": "Si levanta los puños, apártate; si se agacha, va a saltar. Y cada golpe que le das te salpica ácido: no te quedes quieto.",
		"edificios": ["torre"], "hoja": "res://assets/sprites/zombi-gigante.tres",
		"recorte": Rect2i(14, 18, 72, 68), "retrato": "reposo_s", "escala": 2, "jefe": false},
	# los dos de la morgue (23 dic)
	"durmiente_forense": {"nombre": "El forense",
		"frase": "Abría a los muertos para saber qué les había pasado. Ahora se lo podrías preguntar a él, pero solo contesta con zarpazos.",
		"edificios": ["torre"], "hoja": "res://assets/sprites/zombi-forense.tres",
		"recorte": Rect2i(36, 29, 25, 50), "retrato": "reposo_s", "escala": 2, "jefe": false},
	"nomuerto": {"nombre": "El nomuerto",
		"frase": "Lo guardaron en un cajón con una etiqueta en el pie, y no se da por muerto. Se levantará una y otra vez: llévalo al fuego del incinerador.",
		"edificios": ["torre"], "hoja": "res://assets/sprites/zombi-nomuerto.tres",
		"recorte": Rect2i(36, 29, 24, 50), "retrato": "reposo_s", "escala": 2, "jefe": false},
	# las ratas topo del animalario (20 dic): la obrera y la reina, ya mutada
	"rata": {"nombre": "La rata topo",
		"frase": "Una obrera de la colonia, ciega y con hambre. Cuando la tierra venga hacia ti, apártate, y dale mientras olisquea.",
		"edificios": ["torre"], "hoja": "res://assets/sprites/rata-topo.tres",
		"recorte": Rect2i(15, 13, 36, 38), "retrato": "reposo_s", "escala": 2, "jefe": false},
	"reina": {"nombre": "La reina de las ratas topo",
		"frase": "Dormía tan tranquila hasta que su terrario se llenó de mutágeno. Los golpes le rebotan en las placas: dale cuando olisquea, hasta que se le rompan.",
		"edificios": ["torre"], "hoja": "res://assets/sprites/rata-reina.tres",
		"recorte": Rect2i(40, 42, 74, 74), "retrato": "reposo_s", "escala": 2, "jefe": false},
	# la planta madre del invernadero (22 dic): no nace por meter_zombi, la apunta planta_madre.gd al entrar Johnny en su nave
	"planta_madre": {"nombre": "La planta madre",
		"frase": "De ella salen todas las flores del VD-7. Cuando nada le haga daño, busca la válvula de riego que se ha soltado y ciérrala. El fuego le sienta fatal.",
		"edificios": ["torre"], "hoja": "res://assets/sprites/planta-madre-viva.png",
		"recorte": Rect2i(0, 0, 160, 109), "retrato": "", "escala": 2, "jefe": false},
	"directora": {"nombre": "La directora de Recursos Humanos",
		"frase": "Su sello cae del techo: si te pilla, te despide y te quedas sin el arma de fuego. Con su gente delante, aguanta el doble.",
		"edificios": ["torre"], "hoja": "res://assets/sprites/jefe-directora.tres",
		"recorte": Rect2i(23, 56, 41, 71), "retrato": "quieto_s", "escala": 2, "jefe": true},
	"informatico": {"nombre": "El informático",
		"frase": "Electrifica el suelo por franjas y apaga la luz de su sala. Enfadado, se reinicia junto a otro armario.",
		"edificios": ["torre"], "hoja": "res://assets/sprites/jefe-informatico.tres",
		"recorte": Rect2i(19, 19, 46, 70), "retrato": "quieto_s", "escala": 2, "jefe": true},
	"presentador": {"nombre": "El presentador",
		"frase": "Grita al micrófono, ciega con los focos y llena el suelo de confeti. Enfadado, levanta a su público.",
		"edificios": ["torre"], "hoja": "res://assets/sprites/jefe-presentador.tres",
		"recorte": Rect2i(25, 20, 51, 69), "retrato": "quieto_s", "escala": 2, "jefe": true},
	"becario": {"nombre": "El becario",
		"frase": "Se fotocopia a sí mismo: busca al único que tiene sombra. Embiste con el carrito del correo y lo pone todo perdido de café.",
		"edificios": ["torre"], "hoja": "res://assets/sprites/jefe-becario.tres",
		"recorte": Rect2i(37, 18, 37, 67), "retrato": "quieto_s", "escala": 2, "jefe": true},
	"antidisturbios": {"nombre": "El antidisturbios",
		"frase": "Con el escudo delante no le entra nada. Rodéalo: por la espalda duele el doble.",
		"edificios": ["centro"], "hoja": "res://assets/sprites/jefe-antidisturbios.tres",
		"recorte": Rect2i(29, 27, 63, 71), "retrato": "quieto_s", "escala": 2, "jefe": true},
	"cocinero": {"nombre": "El cocinero",
		"frase": "Sigue en su cocina, y la carta es cuchillos y aceite hirviendo. No te quedes bajo las marcas.",
		"edificios": ["centro"], "hoja": "res://assets/sprites/jefe-cocinero.tres",
		"recorte": Rect2i(30, 31, 64, 71), "retrato": "quieto_s", "escala": 2, "jefe": true},
	"modista": {"nombre": "La modista",
		"frase": "Se esconde entre los maniquíes y te cose a alfileres. Fíjate en cuál le brillan los ojos.",
		"edificios": ["centro"], "hoja": "res://assets/sprites/jefe-modista.tres",
		"recorte": Rect2i(40, 21, 29, 71), "retrato": "quieto_s", "escala": 2, "jefe": true},
	# el maniquí vivo (maniqui_vivo.gd) no tiene hoja: su dibujo es el mueble entero
	"maniqui": {"nombre": "El maniquí",
		"frase": "Quieto mientras lo miras. No le des la espalda.",
		"edificios": ["centro"], "hoja": "res://assets/sprites/mueble-tallmannequin.png",
		"recorte": Rect2i(0, 0, 30, 69), "retrato": "", "escala": 2, "jefe": false},
	"mascota": {"nombre": "La mascota",
		"frase": "Un oso de peluche gigante con alguien dentro. Embiste, salta y, si se estrella, ve estrellitas.",
		"edificios": ["centro"], "hoja": "res://assets/sprites/jefe-mascota.tres",
		"recorte": Rect2i(18, 23, 52, 69), "retrato": "quieto_s", "escala": 2, "jefe": true},
	"gerente": {"nombre": "El gerente",
		"frase": "Arturo Salcedo, director del centro. Sus contratos cortan y su jeringuilla lleva VD-7.",
		"edificios": ["centro"], "hoja": "res://assets/sprites/jefe-gerente.tres",
		"recorte": Rect2i(40, 37, 77, 117), "retrato": "quieto_s", "escala": 1.2, "jefe": true},
	"gerente_mutado": {"nombre": "El gerente mutado",
		"frase": "Ya no le hace falta dormir. Ni el traje. Cuatro tentáculos y el helicóptero esperando en la azotea.",
		"edificios": ["centro"], "hoja": "res://assets/sprites/jefe-gerente-mutado.tres",
		"recorte": Rect2i(17, 31, 127, 127), "retrato": "quieto_s", "escala": 2, "jefe": true},
	# los minijefes de los Apartamentos (docs/historial/JEFES_APARTAMENTOS.md)
	"gloton": {"nombre": "El Glotón",
		"frase": "Va a gatas y quiere comerte: cuando abra la boca, sal del cono. Su sangre es ácida: cada golpe tuyo te salpica.",
		"edificios": ["apartamentos"], "hoja": "res://assets/sprites/jefe-gloton.tres",
		"recorte": Rect2i(33, 26, 66, 66), "retrato": "quieto_s", "escala": 2, "jefe": true},
	"gymbro": {"nombre": "El Gymbro",
		"frase": "Gira con los brazos abiertos, salta encima de ti y te tira pesas. Con sus suplementos, la armadura se come la mitad del daño.",
		"edificios": ["apartamentos"], "hoja": "res://assets/sprites/jefe-gymbro.tres",
		"recorte": Rect2i(31, 34, 70, 66), "retrato": "quieto_s", "escala": 2, "jefe": true},
	"bombero": {"nombre": "El jefe de bomberos",
		"frase": "El fuego no le hace nada: cambia de arma. Cuando gire, corre delante del cono de fuego, hacia donde marcan las flechas. De cerca, cuidado con el hacha.",
		"edificios": ["apartamentos"], "hoja": "res://assets/sprites/jefe-bombero.tres",
		"recorte": Rect2i(27, 36, 68, 70), "retrato": "quieto_s", "escala": 2, "jefe": true},
	# el jefe final de los Apartamentos (la azotea) y en lo que se convierte (lo apunta cientifico_jefe.gd al mutar)
	"cientifico_jefe": {"nombre": "El doctor Salas",
		"frase": "Héctor Salas, director del estudio del VD-7. Tira probetas, mejora a sus sujetos y se esconde en una cúpula de cristal: rómpela.",
		"edificios": ["apartamentos"], "hoja": "res://assets/sprites/jefe-cientifico.tres",
		"recorte": Rect2i(28, 33, 61, 119), "retrato": "quieto_s", "escala": 1.2, "jefe": true},
	"criatura": {"nombre": "La criatura",
		"frase": "Lo que queda del doctor con su propia dosis: la boca del Glotón, los brazos del Gymbro y el fuego del bombero. Sal de sus franjas y de su onda.",
		"edificios": ["apartamentos"], "hoja": "res://assets/sprites/jefe-criatura.tres",
		"recorte": Rect2i(22, 47, 116, 115), "retrato": "quieto_s", "escala": 2, "jefe": true},
	# el jefe final de Torre Velaria (el laboratorio de la planta 10)
	"sujeto_1": {"nombre": "El Sujeto 1",
		"frase": "Una copia de Johnny hecha con su sangre: rueda para librarse de las balas, barre con la fregona y tira cubos de agua. A media vida se parte en dos.",
		"edificios": ["torre"], "hoja": "res://assets/sprites/jefe-sujeto-1.tres",
		"recorte": Rect2i(26, 40, 98, 126), "retrato": "quieto_s", "escala": 1.4, "jefe": true},
}
# [/traducir]


# El nombre y la frase de uno, ya traducidos
static func nombre(id: String) -> String:
	return Idioma.t(LISTA[id].nombre) if id in LISTA else ""


static func frase(id: String) -> String:
	return Idioma.t(LISTA[id].frase) if id in LISTA else ""


# Qué enemigo es un nodo (su clave de LISTA), o "" si no es ninguno o ya no está. Cada uno la lleva desde que nace
# (la meta "tipo": partida.gd, meter_zombi; el maniquí, modista.gd; los mutados, al mutar): el cartel de derrota dice
# quién te ha pillado (johnny.gd, golpe_de)
static func de(nodo) -> String:
	if not is_instance_valid(nodo) or not nodo is Node:
		return ""
	return nodo.get_meta("tipo", "")


# Los de la llegada a la torre (llegada_torre.gd), que se juega una vez (la secretaria y el directivo salen también con la
# directora, el presentador y, los tres, en la horda del pasillo, que no sale en todas las partidas). Quien ya la haya superado los tiene
# por vistos (guardado.gd, cargar_archivo): si no, no podría completar nunca el bestiario ni su logro
const SOLO_LLEGADA := ["durmiente_sujeto", "durmiente_secretaria", "durmiente_directivo"]


# Los que cuentan: todos menos los que aún no salen en la partida ("oculto")
static func contados() -> Array:
	return LISTA.keys().filter(func(id): return not LISTA[id].get("oculto", false))


# Las familias de Colecciones (una pestaña cada una): los "durmientes" (los zombis de siempre) y los "sonambulos"
# (los jefes: los de planta y los finales)
static func familias() -> Array:
	return ["durmientes", "sonambulos"]


static func familia(id: String) -> String:
	return "sonambulos" if LISTA[id].get("jefe", false) else "durmientes"


# Los de una familia, ordenados por dónde salen: primero los de todos los edificios y luego los de cada edificio, en
# el orden de Edificios.LISTA (y entre ellos, en el de LISTA). Sin los ocultos, salvo que se pidan (la Exposición)
static func de_familia(fam: String, con_ocultos := false) -> Array:
	var suyos := (LISTA.keys() if con_ocultos else contados()).filter(func(id): return familia(id) == fam)
	var lista := suyos.filter(func(id): return LISTA[id].edificios.size() >= Edificios.LISTA.size())
	for ed in Edificios.LISTA:
		lista += suyos.filter(func(id): return not id in lista and LISTA[id].edificios[0] == ed)
	return lista


# Cuántos de este se han matado (s es el guardado; se cuentan desde el 8 nov)
static func matados(s: Dictionary, id: String) -> int:
	return int(s.get("matados", {}).get(id, 0))


# Los que salen en un edificio, en el orden de LISTA
static func de_edificio(edificio: String) -> Array:
	return contados().filter(func(id): return edificio in LISTA[id].edificios)


# ¿Ya se ha visto alguna vez? (s es el guardado)
static func visto(s: Dictionary, id: String) -> bool:
	return id in s.get("bestiario", [])


# ¿Visto por primera vez y aún sin elegir en Sujetos? (lleva el «!» hasta que se hace clic en su casilla)
static func es_nuevo(s: Dictionary, id: String) -> bool:
	return id in s.get("sujetos_nuevos", [])


# Elegido en Sujetos: se le quita el «!» (y al icono, si era el último)
static func mirado(id: String) -> void:
	Guardado.cambiar(func(g): g.sujetos_nuevos.erase(id))


# ── Apuntar ──
# Se llama cada vez que nace un enemigo (muchas veces por sala), así que no puede reescribir el guardado cada
# vez: se recuerda lo que ya está apuntado y solo se escribe la primera vez que se ve uno nuevo. Lo recordado se
# vuelve a leer si cambia el archivo de guardado (la prueba con --captura usa otro) o si alguien más lo ha
# escrito desde entonces (coger un objeto, comprar...), por si lo han cambiado
static var apuntados := {}        # {id: true}: lo que ya está en el guardado
static var apuntados_de := ""     # de qué archivo son (Guardado.archivo)
static var apuntados_en := -1     # con cuántas escrituras llevaba el guardado al leerlos (Guardado.escrituras)


static func apuntar(id: String) -> void:
	if not id in LISTA or LISTA[id].get("oculto", false):
		return
	if apuntados_de != Guardado.archivo or apuntados_en != Guardado.escrituras:
		apuntados = {}
		for v in Guardado.cargar().bestiario:
			apuntados[v] = true
		apuntados_de = Guardado.archivo
		apuntados_en = Guardado.escrituras
	if id in apuntados:
		return
	Guardado.cambiar(func(g):
		if not id in g.bestiario:
			g.bestiario.append(id)
			if not id in g.sujetos_nuevos:
				g.sujetos_nuevos.append(id))
	apuntados[id] = true
	apuntados_en = Guardado.escrituras   # la escritura es nuestra: lo recordado sigue valiendo


# «Colecciones completas» del panel de pruebas (ui/panel_pruebas.gd): todo encontrado y visto, para probar el programa Colecciones
static func todo_visto() -> void:
	Guardado.cambiar(func(g):
		g.encontrados = Objetos.NOMBRES.keys()
		g.bestiario = contados()
		g.sujetos_nuevos = contados())


# Lo que mide en el juego, en unidades del juego: el trozo dibujado por la escala de su sprite. Con esto el ordenador
# los enseña a todos en la misma proporción (17 nov; antes, cada uno lo más grande que cabía en su hueco, y el
# dinamitero salía más pequeño que el vecino y el gordo, enorme)
static func tamano(id: String) -> Vector2:
	var d: Dictionary = LISTA[id]
	return Vector2(d.recorte.size) * float(d.escala)


# ── El retrato ──
# El dibujo de frente de cada uno, recortado a los píxeles dibujados (sin los márgenes vacíos de la celda de la
# hoja), para que en la ficha salgan centrados y a su tamaño. Se hace una vez por enemigo y se recuerda
static var retratos := {}   # {id: Texture2D}


static func retrato(id: String) -> Texture2D:
	if not id in retratos:
		retratos[id] = recortar(id)
	return retratos[id]


# Un AtlasTexture con solo el trozo dibujado del primer fotograma de la animación de frente (o del PNG entero, si
# la "hoja" es un PNG): el "recorte" calculado por tools/recortes_bestiario.py o, si una entrada no lo trae, el que
# salga de mirar la imagen. Si algo falla, una textura vacía y un aviso: nunca null
static func recortar(id: String) -> Texture2D:
	if not id in LISTA:
		push_warning("Bestiario: «%s» no está en la lista" % id)
		return PlaceholderTexture2D.new()
	var d: Dictionary = LISTA[id]
	var recurso: Resource = load(d.hoja)
	var hoja: Texture2D = null   # el PNG entero
	var celda := Rect2i()        # dónde está el fotograma dentro del PNG
	if recurso is SpriteFrames:
		var frames := recurso as SpriteFrames
		if frames.has_animation(d.retrato) and frames.get_frame_count(d.retrato) > 0:
			var fotograma: Texture2D = frames.get_frame_texture(d.retrato, 0)
			if fotograma is AtlasTexture:
				hoja = (fotograma as AtlasTexture).atlas
				celda = Rect2i((fotograma as AtlasTexture).region)
				# (hoja apretada, tools/hoja_112.py: el trozo va en su sitio de la casilla; el recorte cuenta desde la casilla)
				celda.position -= Vector2i((fotograma as AtlasTexture).margin.position)
			elif fotograma:
				hoja = fotograma
				celda = Rect2i(0, 0, fotograma.get_width(), fotograma.get_height())
	elif recurso is Texture2D:
		hoja = recurso as Texture2D
		celda = Rect2i(0, 0, hoja.get_width(), hoja.get_height())
	if hoja == null:
		push_warning("Bestiario: no hay dibujo para «%s» (%s, %s)" % [id, d.hoja, d.retrato])
		return PlaceholderTexture2D.new()
	var usado: Rect2i = d.get("recorte", Rect2i())
	if usado.size.x <= 0 or usado.size.y <= 0:
		# sin recorte calculado: se mira la imagen (en el escritorio va bien; en la web, mejor tenerlo calculado)
		var imagen: Image = hoja.get_image()
		usado = imagen.get_region(celda).get_used_rect() if imagen else Rect2i()
	if usado.size.x <= 0 or usado.size.y <= 0:
		push_warning("Bestiario: el dibujo de «%s» está vacío" % id)
		return PlaceholderTexture2D.new()
	var atlas := AtlasTexture.new()
	atlas.atlas = hoja
	atlas.region = Rect2(celda.position + usado.position, usado.size)
	return atlas
