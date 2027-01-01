# El cazador: el durmiente del piso del cazador

**Hecho el 1 ene 2027, el combate y su dibujo** (el leñador): se juega en F9 → «Ir a» → «Piso del cazador (Apartamentos)». El piso
(`docs/CODIGO.md`, «El piso del cazador») **sale en la partida desde el 1 ene 2027**, abajo, «Cuándo sale».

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
| `scripts/zombis/niebla_cazador.gd` | La niebla morada de cuando es invisible: dos cintas de PixelLab (`py tools/niebla_cazador.py` → `assets/sprites/niebla-cazador.png`), al 25 % (`TENUE`, el dueño) y con rastro |
| `tools/durmiente_cazador_48.py` y `hoja_112.py durmiente-cazador-48` | Su dibujo: los fotogramas con nuestras hachas, y la hoja (`assets/sprites/zombi-cazador`) |

**Qué se ve en cada estado:** hachas cruzadas al correr (`andar`) y al descansar tras un hachazo (`guardia`, el torso de la carrera sobre las piernas
de pie): lo para todo. Caídas (`atrapado`, `ciego`): se le puede pegar. Al poner el cepo no las lleva, y el cepo sale cuando toca el suelo (`EN_EL_SUELO`).
El cepo se le cierra en el pie que no mueve (`PIE_ATRAPADO`). El hachazo cae en el cuarto fotograma, a los 0,2 s (`AMAGO`): si cambia uno, cambiar el otro.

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

**El cazador, a 48 px y entero en PixelLab, sin GPT** (el dueño, 1 ene 2027: «con el estilo nuevo»), con la receta de los demás durmientes de los
Apartamentos (`docs/HERRAMIENTAS.md`, «El científico, a 48 px»; sus textos, en `assets/sources/durmiente-cientifico-48/textos-pixellab.txt`).
Lo que se calcula (1 ene quedaban 155,75 generaciones):

| Paso | Generaciones |
|---|---|
| 16 candidatos de frente, con el vecino, el policía y el militar como estilo (`create_image_pro_from_style`) | 10 por tanda |
| Girarlo (`rotate_image`; las de la izquierda, en espejo) | 1 por toma, unas 4 |
| Correr con las hachas cruzadas, hachazo, poner el cepo, atrapado, ciego y muerte (PixMiniMax, cinco direcciones) | 5 cada una: 30 |
| Los cuerpos tumbados de frente y de espaldas (`transfer_outfit`) | 20 |

Unas **65** si sale todo a la primera; con repeticiones, **entre 90 y 110**.

**Va por aquí** (1 ene, quedan 92,5): elegido el 10, girado y con la **carrera, el hachazo, poner el cepo, atrapado, ciego y la muerte hechos en sus ocho lados** (al poner el cepo, las hachas desaparecen, el dueño) (`py tools/durmiente_cazador_48.py`
→ `assets/sources/durmiente-cazador-48/animaciones`). Por dirección, **1 con 8 fotogramas y 2 con 12**. Puesto en el
juego. El hacha es siempre la nuestra (`tools/hacha_cazador_48.py`): PixelLab la cambia en cada toma. Textos y tomas,
en su `textos-pixellab.txt`.

Texto de los candidatos: "A zombie lumberjack standing still, full body, front view facing the viewer, same height and proportions as the style
characters, strong but lean build with broad shoulders. Green skin, glowing purple eyes, mouth closed, hard angry face, neatly trimmed dark brown
beard. He wears a plain black cap, a red and black checkered flannel shirt with big squares, blue jeans with a brown belt and black boots. He holds
one small hatchet in each hand, arms hanging down at his sides, slightly away from the body, both hatchet heads pointing down."

El cepo (abierto y cerrado) y la llave, ya con GPT (`py tools/muebles_gpt.py cepo_abierto cepo_cerrado objeto_llave_cazador`). Cerrado, la mandíbula de atrás va
detrás de la pierna y la de delante, por encima de la bota (`DELANTE` en `cepo.gd`). Prueba: `--cepos` (él en cada estado y los cepos, con luz).

## Su carrera (1 ene 2027, el dueño)

- **Más rápido:** corre a 205 (antes 182). Johnny, a 210 con la vida entera; en cuanto pierde un tercio (178), el cazador es más rápido que él. Invisible
  va igual de rápido (el dueño; al principio, a 150).
- **Si se le cambia la velocidad, gira en proporción** (`giro`, en su `_ready`): más rápido y con el giro de antes, al dar la vuelta se abría y se saltaba sus
  propios cepos (pasaba a 29 y saltan a 26, `Cepo.PISA_EL`).
- **Deja copias de sí mismo** al correr, como el rastro del puntero del ratón: `scripts/zombis/estela_cazador.gd` (una cada 38 unidades, 1,3 s en borrarse: unas siete a la
  vez; el dueño las pidió más largas y brillantes). Son luz morada que se suma a lo de detrás: pintadas encima, parecían siete leñadores en fila. Solo en
  la primera mitad: invisible tiene su niebla. Más juntas se hacían una mancha. Prueba: `--estela-cazador`.

## Cómo se cubre (1 ene 2027, el dueño: «como el de los tentáculos»)

- Con el mismo **campo de fuerza morado** (`efectos/campo_fuerza.gd`): solo se ve cuando algo choca en él, y se enciende por donde le dan. Antes, unas chispas.
  Se probó a enseñar solo el trozo del impacto, sin la cúpula, en los dos (1 ene 2027, commits 6a05dae6a y 1f02a9cc2): al dueño no le gustó y se volvió a esta.
- **Lo para todo:** armas a distancia y especiales (`frena_armas`), y también los golpes y los arrojables (`parar`), que al de los tentáculos sí le hacen daño.
- **Atrapado o ciego no lo lleva** (es cuando se le puede pegar), **ni invisible**: a oscuras, el destello diría dónde está.
- Prueba: `--campo-cazador` (todas las armas, un golpe, una granada, atrapado e invisible).

## Cuándo sale (1 ene 2027, el dueño)

- **Uno por partida como mucho, en la 1ª o la 2ª planta** de los Apartamentos, en una de sus puertas normales (`Planta.PLANTAS_CAZADOR`). Ni en la
  baja (es el principio y solo tiene dos pisos) ni en la 3ª (perder ahí la partida duele mucho y la escopeta casi no se aprovecha).
- **Hasta que se entra en él por primera vez, en todas las partidas; después, en una de cada dos** (`Planta.SALE_CAZADOR`, `sortear_cazador`). «Entrar» es
  tenerlo apuntado en el bestiario.
- Se sortea al empezar la partida y se guarda con ella (`partida_guardada.gd`, `"cazador"`). De su piso no se sale hasta ganarle, como en los demás.
- En él no están nunca la llave de la jefa, el superviviente ni la página del dosier; las noticias sí pueden salir en su tele. Prueba: `--piso-en-partida`.

## Lo que falta

1. Ajustado: el dueño deja los números como están (1 ene 2027), y luego sube la velocidad de su carrera.
2. El visto bueno del dueño a su dibujo en el juego (el 1 ene pidió aclararlo: el acero de las hachas, la gorra y la ropa, `aclara` en `tools/durmiente_cazador_48.py`).
3. El visto bueno a su niebla de invisible, ya puesta (1 ene, quedan 84,5 generaciones).
4. Hecho (1 ene 2027): las luces del piso, aligeradas para la web; va a unos 8 ms por fotograma, también en el combate (`docs/WEB.md`, «Las sombras de las luces»).
5. Hecho: sale en la partida y su ficha cuenta para el logro del bestiario (46), con una frase que insinúa cómo ganarle sin decirlo (el dueño).
