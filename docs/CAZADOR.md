# El cazador: el durmiente del piso del cazador

**Sin empezar** (dictado por el dueño el 1 ene 2027). Se espera a que se renueve PixelLab (31 ene 2027): quedaban 155 generaciones y no
quiere dejarlo a medias. Es el enemigo del piso del cazador (`docs/CODIGO.md`, «El piso del cazador»), que ya está hecho y sin salir en la
partida (`Planta.piso_cazador`, a 0).

## Cómo es (decidido por el dueño, 1 ene 2027)

**Aspecto.** El típico leñador: camisa a cuadros negros y rojos, vaqueros, botas negras, barba arreglada y gorra. Fuerte pero esbelto, con la
piel verde y los **ojos morados** por el mutágeno. Un hacha en cada mano.

**En el piso no hay ningún otro durmiente**: el combate es algo frenético. **El jugador lo descubre a base de prueba y error**: sin ventana de
tutorial ni avisos que lo expliquen (es la excepción a «explicar con ventanas»).

**Empieza** en el salón, de espaldas, mirando sus trofeos, hasta que ve a Johnny.

**Ninguna arma le hace daño** salvo atrapado en un cepo o ciego por la luz.

**Primera mitad de la vida**
- Persigue a Johnny corriendo, con las **hachas cruzadas por delante**, como defendiéndose de todos los ataques. Ataca bastante rápido y, si le
  pilla, le da seguro.
- Cada pocos segundos pone **cepos** por el suelo. Hay que hacer que caiga en uno: se queda aturdido y entonces sí recibe daño.
- El aturdimiento dura **como máximo un par de segundos**; luego vuelve a ser invulnerable.
- Los cepos **también pillan a Johnny**, pero con el **dash** se atraviesan.

**Segunda mitad: invisible**
- Se vuelve invisible e inmune y **se apagan todas las luces del piso, la linterna de Johnny incluida, menos una** lámpara.
- Solo se le ven los **ojos** y una **niebla morada** que persigue a Johnny, para poder escapar con el dash o alejándose. Si le pilla, le quita vida.
- Hay que buscar la lámpara encendida casi a ciegas por el piso, pero que se vea con facilidad moviéndose un poco.
- Con esa luz aparece y se queda **ciego** unos segundos: recibe daño. Si no muere, **esa luz se apaga**, vuelve a ser invisible y hay que buscar
  **otra** que esté encendida.
- Solo valen las **lámparas**: ni el molotov ni el fuego cuentan como luz.

**Al morir suelta la llave** del armero y del baúl del dormitorio (hoy se abren con la E, sin llave).

**El premio, ya hecho:** la escopeta del armero es **Poco común**, para que no se rompa al acabar la partida y vuelva al baúl con una de
durabilidad. Si Johnny lleva ya dos armas a distancia, primero tiene que soltar una.

## Detalles por confirmar al programarlo

- Se entiende que el cazador aparece **al entrar él en la luz** de la lámpara persiguiendo a Johnny, sin tocar ningún botón.
- Lámparas que valen: las de astas, las de las mesillas y los faroles (hay por lo menos una en cada estancia). La chimenea y el fogón se apagan
  y no cuentan, por ser fuego.
- La siguiente luz, siempre en otra estancia. Si se acaban, se vuelve a empezar: que nunca se quede sin salida.
- Los cepos que queden puestos al apagarse las luces: quitarlos (a oscuras serían injustos).
- Cuánto sujeta y cuánto quita un cepo a Johnny, la vida del cazador y cada cuánto pone cepos: se ajusta jugándolo.

## Lo que ya hay en el juego y sirve

- El aturdimiento de un enemigo (`aturdir`, en `armas/armas_creadas.gd`), la oscuridad de todo el sitio (`Luz.evento`, la del apagón de
  `nucleo/eventos.gd`) y las lámparas que se apagan y se encienden (`luz/lampara.gd`; la chimenea, `mapa/chimenea.gd`).
- El armero y el baúl que se abren una vez (`mapa/mueble.gd`): falta que pidan la llave.
- Lo nuevo: los cepos, que pare todos los ataques, volverse invisible con sus ojos y su niebla morada, apagar la linterna y dejar una sola
  lámpara encendida.
- La prueba `--pelea-cazador` (que nadie se enganche en los muebles) vale también para él.

## Dibujos y coste

- **PixelLab**, a 112 px y solo cinco direcciones (`docs/ZOMBIS_112.md`), calculado con lo que costaron los demás: el personaje (4), correr
  con las hachas cruzadas, los hachazos, poner el cepo, atrapado en el cepo y ciego (unas 15 cada animación) y la muerte (5). Unas **85 generaciones** si sale todo a
  la primera; con repeticiones, **entre 110 y 130**.
- **GPT** (no gasta PixelLab): el cazador de frente, que es la referencia para PixelLab, el cepo abierto y cerrado, y la llave.

## Orden propuesto

1. Ya se puede: el cazador de frente, los cepos y la llave, con GPT (el dueño da antes la foto de referencia).
2. Ya se puede: el combate entero en la sala de pruebas (F9), **con el dibujo prestado de otro durmiente**, hasta que se juegue bien. Así se
   sabe qué animaciones hacen falta de verdad antes de gastar.
3. Desde el 31 ene 2027: las animaciones en PixelLab y cambiar el dibujo prestado.
4. La llave en el armero y el baúl, el bestiario, las traducciones y decidir cada cuánto sale el piso en la partida.
