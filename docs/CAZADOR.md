# El cazador: el durmiente del piso del cazador

**Programado el 1 ene 2027 con un dibujo prestado**, sin gastar PixelLab: se juega en F9 → «Ir a» → «Piso del cazador (Apartamentos)». Falta su
dibujo, que espera a que se renueve PixelLab (31 ene 2027: quedaban 155 generaciones y el dueño no quiere dejarlo a medias). El piso
(`docs/CODIGO.md`, «El piso del cazador») aún no sale en la partida (`Planta.piso_cazador`, a 0).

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

**Al morir suelta la llave** del armero y del baúl del dormitorio: sin ella, «¡¡¡NECESITO UNA LLAVE!!!».

**El premio, ya hecho:** la escopeta del armero es **Poco común**, para que no se rompa al acabar la partida y vuelva al baúl con una de
durabilidad. Si Johnny lleva ya dos armas a distancia, primero tiene que soltar una.

## Cómo está hecho

| Archivo | Qué hace |
|---|---|
| `scripts/zombis/zombi_cazador.gd` (y su escena) | El combate entero; los números, arriba del todo |
| `scripts/zombis/cepo.gd` | El cepo: se cierra con el primero que lo pisa. Con el cazador, solo cuando ya se ha apartado de él |
| `scripts/zombis/hachas_cazador.gd` | Las hachas, **provisionales**: cruzadas mientras lo para todo, caídas cuando se le puede pegar |
| `scripts/zombis/niebla_cazador.gd` | La niebla morada de cuando es invisible |
| `tools/cazador_prestado.py` | El dibujo **prestado**: el vecino con la camisa roja |

Lo que toca fuera: `corte` en `luz/lampara.gd` (una lámpara sin corriente), `Luz.sin_linterna`, `johnny.atrapado` (el cepo: ni anda ni esquiva,
pero puede atacar), `Planta.ante_trofeos` (dónde espera) y `partida.soltar_llave_cazador` (`sitio.llave_cazador`).

Lo que se decidió al programarlo:
- **Se ciega al entrar él en la luz**, sin pulsar nada: en la misma estancia y dentro del 75 % de lo que alumbra la lámpara (`EN_LA_LUZ`). Con
  una distancia fija más corta se le veía iluminado y seguía invisible.
- Valen las lámparas de astas, las de las mesillas y los faroles; la chimenea y el fogón se apagan y no cuentan.
- La siguiente luz está siempre en otra estancia que la de Johnny, la suya y la de antes, y nunca se acaban.
- Los cepos puestos desaparecen al irse la luz, y a oscuras ya no pone más.
- **A media vida cambia siempre**, aunque el golpe diera para matarlo entero.
- No se congela, no se duerme con el gas, no arde mientras lo para todo y Ninja no lo mata de un golpe.
- En su piso no hay superviviente, ni apagón, ni el científico muerto (su página para el juego y se pisaba sin querer a oscuras), y él no
  lleva la llave de la jefa.

**Pruebas:** `--combate-cazador` (regla a regla, con fotos) y `--combate-cazador --jugado` (con `--fixed-fps 60` delante: el bot lo juega entero;
`--arma`, `--semilla`). El bot sabe lo que hay que hacer: gana siempre, en 30-110 s, y recibe de 0 a 2 golpes. No dice lo difícil que es para
quien lo descubre por primera vez: eso, jugándolo.

## Dibujos y coste

- **PixelLab**, a 112 px y solo cinco direcciones (`docs/ZOMBIS_112.md`), calculado con lo que costaron los demás: el personaje (4), correr
  con las hachas cruzadas, los hachazos, poner el cepo, atrapado en el cepo y ciego (unas 15 cada animación) y la muerte (5). Unas **85 generaciones** si sale todo a
  la primera; con repeticiones, **entre 110 y 130**.
- **GPT** (no gasta PixelLab): el cazador de frente, que es la referencia para PixelLab, el cepo abierto y cerrado, y la llave.

## Lo que falta

1. Que el dueño lo juegue en F9 y ajustar los números.
2. Ya se puede: el cazador de frente, los cepos y la llave, con GPT (el dueño da antes la foto de referencia).
3. Desde el 31 ene 2027: las animaciones en PixelLab y cambiar el dibujo prestado y las hachas.
4. El bestiario, aligerar las luces del piso en la web y decidir cada cuánto sale en la partida.
