# El cazador: el durmiente del piso del cazador

**Sin empezar** (dictado por el dueño el 1 ene 2027). Se espera a que se renueve PixelLab (31 ene 2027): quedaban 155 generaciones y no
quiere dejarlo a medias. Es el enemigo del piso del cazador (`docs/CODIGO.md`, «El piso del cazador»), que ya está hecho y sin salir en la
partida (`Planta.piso_cazador`, a 0).

## Lo que ha pedido el dueño

- Un durmiente nuevo, con su propia mecánica. En el piso **no hay ningún otro durmiente**: el combate es algo frenético.
- **Primera mitad de la vida.** En cuanto ve a Johnny, le persigue corriendo, con **un hacha en cada mano**, y le golpea mientras huye.
  Ataca bastante rápido: si le pilla, le da seguro. Johnny puede pegarle, pero a costa de llevarse también el golpe.
- **La manera segura: sus cepos.** Cada pocos segundos pone cepos por el suelo. Hay que hacer que caiga en su propia trampa: se queda
  aturdido y se aprovecha para quitarle vida.
- **A la mitad de la vida** se vuelve **invisible** y se van las luces de la habitación, **incluida la linterna de Johnny**. Mientras es
  invisible es inmune y, si pilla a Johnny, le quita vida.
- **Para que aparezca**, Johnny tiene que buscar una **fuente de luz**: el cazador se queda **ciego unos segundos** y se aprovecha para
  matarlo del todo.
- **Al morir suelta una llave**, la que abre el **armero y el baúl** del dormitorio (hoy se abren con la E, sin llave).

## Por decidir con el dueño

1. **Las armas a distancia.** Con una pistola se le podría disparar huyendo, sin usar los cepos. Propuesta: mientras corre, para las balas
   con las hachas (casi no le hacen daño); en el cepo y ciego, el daño entero.
2. **Los cepos y Johnny.** ¿Le pillan también a él? Propuesta: sí, un momento y con algo de daño, y a la vista desde que los pone.
3. **Qué luces sirven.** Propuesta: se apagan las de todo el piso, y en cada estancia hay una que se enciende con la E (chimenea, lámparas,
   faroles, la tele, la nevera al abrirla). Cada una, una sola vez: si falla, a otra estancia.
4. **Cómo se le intuye siendo invisible.** Propuesta: se oyen sus pasos, deja pisadas de sangre y se le ven los ojos muy cerca.
5. **El fuego.** ¿El molotov y las llamas cuentan como luz? Propuesta: sí, como premio a quien se le ocurra.
6. **Cómo empieza.** Propuesta: de espaldas en el salón, mirando sus trofeos, hasta que ve a Johnny.

## Lo que ya hay en el juego y sirve

- El aturdimiento de un enemigo (`aturdir`, en `armas/armas_creadas.gd`), la oscuridad de todo el sitio (`Luz.evento`, la del apagón de
  `nucleo/eventos.gd`) y las lámparas que se apagan y se encienden (`luz/lampara.gd`; la chimenea, `mapa/chimenea.gd`).
- El armero y el baúl que se abren una vez (`mapa/mueble.gd`): falta que pidan la llave.
- Lo nuevo: los cepos, volverse invisible, apagar la linterna, encender una luz con la E y cegarle.
- La prueba `--pelea-cazador` (que nadie se enganche en los muebles) vale también para él.

## Dibujos y coste

- **PixelLab**, a 112 px y solo cinco direcciones (`docs/ZOMBIS_112.md`), calculado con lo que costaron los demás: el personaje (4), correr,
  los hachazos, poner el cepo, atrapado en el cepo y ciego (unas 15 cada animación) y la muerte (5). Unas **85 generaciones** si sale todo a
  la primera; con repeticiones, **entre 110 y 130**.
- **GPT** (no gasta PixelLab): el cazador de frente, que es la referencia para PixelLab, el cepo abierto y cerrado, y la llave.

## Orden propuesto

1. Ya se puede: el cazador de frente, los cepos y la llave, con GPT (el dueño da antes la foto de referencia).
2. Ya se puede: el combate entero en la sala de pruebas (F9), **con el dibujo prestado de otro durmiente**, hasta que se juegue bien. Así se
   sabe qué animaciones hacen falta de verdad antes de gastar.
3. Desde el 31 ene 2027: las animaciones en PixelLab y cambiar el dibujo prestado.
4. La llave en el armero y el baúl, el bestiario, las traducciones y decidir cada cuánto sale el piso en la partida.
