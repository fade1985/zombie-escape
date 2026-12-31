# Controles y sala de pruebas

## Jugar

El mando sigue lo habitual en juegos de dos sticks: gatillos para atacar (RT) y lanzar (LT), y el parry en
LB para no soltar el stick derecho al apuntar. Todo se puede cambiar en Opciones.

Lo que se enseña en pantalla sigue a lo último que ha tocado el jugador (`Controles.con_mando`, M44): un botón o un
stick del mando y el HUD dibuja los botones del mando junto a sus casillas (cambiar de arma, de lanzable, las curas:
A, B, X, Y redondos y de su color, LB/RB alargados, LT/RT gatillos, la cruceta con su brazo en amarillo); una tecla, un
clic o mover el ratón y vuelven las teclas, siempre las que tenga puestas en Opciones. Los tutoriales, el relato y el
cartel del final hablan igual de botones o de teclas. Se prueba con `-- --captura --hudmando`.

| Acción | Teclado y ratón | Mando |
|---|---|---|
| Moverse | WASD o flechas | stick izquierdo |
| Esquivar (dos seguidas; corta el golpe que esté dando) | Espacio o Mayús | A |
| Parry (parar el golpe justo antes de que llegue) | clic derecho o K | LB |
| Atacar | ratón + clic o J; solo, con la ayuda *Disparo asistido* | RT. En el modo libre, con el stick derecho suelto, RT ataca hacia donde mira Johnny (sin mirilla); con el stick empujado (ataque fijado), sale una mirilla delante de Johnny y RT ataca hacia ella (14 nov). En el móvil, su joystick derecho sí ataca |
| Interactuar: abrir y cerrar puertas de los baños y muebles de la sala de mantenimiento | E (desde el 13 nov; J y el clic solo atacan, también delante de un mueble o una puerta) | B (RT solo ataca) |
| Cambiar de arma (cuerpo a cuerpo / distancia) | Z o rueda | Y |
| Recargar | R | X |
| Lanzar (mantener para apuntar, soltar para lanzar) | Q | LT |
| Cambiar lo que se lanza (3 a mano) | F | RB |
| Usar las vendas (curan 25) | 1 | cruceta izquierda |
| Usar el botiquín (devuelve un tercio y cura 40) | 2 | cruceta derecha |
| Inventario | Tab o I | Select |
| Pausa | Esc | Start |

**El combate cuerpo a cuerpo** (rama `combate-nuevo`, `personajes/combate.gd`; prueba `--combate`): cada toque de atacar es un
golpe de una cadena de cuatro (el último, en redondo); mantener carga un golpe fuerte que sale al soltar (justo al
llenarse, «¡JUSTO!», más fuerte); atacar mientras esquiva es una embestida; y el parry para el golpe, o lo que le
lancen, si llega con la guardia abierta (0,24 s). Con *Disparo asistido* y con el joystick del móvil los golpes salen
solos y seguidos, sin cargar. Las armas de fuego siguen disparando mientras se mantiene.

El ratón, jugando (`ui/raton.gd`): en el modo asistido se esconde (solo sale mientras se apunta un lanzable con él); en
el libre es una mirilla de pixel art; con un menú abierto, la flecha de siempre.

- **El mando en los menús:** **A confirma** (pulsa el botón marcado) y **B vuelve** (cierra lo que esté abierto: la
  pausa, Opciones, un tutorial, el inventario y el baúl, la taquilla, el ordenador, una página del dosier, el panel de
  pruebas y «Elige edificio»; los textos de la historia los saltan), igual que Intro y Esc; la cruceta o el stick mueven
  la marca. Godot, de serie, no trae ni A ni B en esas dos acciones: los pone `project.godot` (`ui_accept` y `ui_cancel`;
  «Restablecer controles» los conserva) y todos los menús los miran a través de ellas, sin botones a mano. No chocan con
  el juego: jugando, A esquiva y B no hace nada; y en Opciones, lo que se pulsa mientras una casilla espera botón es
  para ella (se puede dejar A o B en cualquier acción sin que abra ni cierre nada). El cartel del final y la ficha de un
  tutorial no hacen caso a A las primeras décimas, para que un esquivar de última hora no los cierre. Se prueba con
  `-- --captura --mando`.
- **Mandos que el navegador no reconoce (web, M73):** casi todos los mandos llegan a la web ya ordenados por el navegador
  («standard») y Godot sabe qué es cada botón. Algunos (sobre todo un mando USB en el móvil) llegan en bruto: Godot tomaba
  sus números tal cual y el L2, que en bruto es el botón 6, era para él Start (abría la pausa además de lanzar), y Start
  esquivaba. Al enchufar uno así, `Controles.ordenar_mando` le da el orden estándar del navegador (`ORDEN_WEB`); a los
  reconocidos no los toca. Se prueba solo en la web, con un mando de mentira que la prueba enchufa desde el navegador:
  exportar a `web/` (de desarrollo), arrancar su servidor y `py tools/medir_web.py 45 --captura --mandoweb`.
- **Opciones** (menú y pausa): **brillo** (en Pantalla, una barra con un punto que se arrastra, de 0 a 100 de 5 en 5, 50 = sin
  tocar y en la mitad al empezar; también con un clic en la barra, la rueda o, con ella elegida, las flechas izquierda y derecha), **idioma** (español o inglés; si nunca se ha elegido, el del sistema), música, sonido, **volumen** (en Audio, una barra como la del brillo, de 0 a 100 de 5 en 5, 100 = el de siempre; a 0 no se oye nada y Música y Sonido se ponen en No; al subirlo desde menos de 10 hasta 10 o más, los dos en Sí; prueba `--volumen`), **temblor de pantalla** (*Normal*, *Suave* a la mitad o *Sin temblor*: lo que
  tiembla la cámara y lo que se frena el juego al golpear; no cuenta como ayuda, no apaga logros), la pestaña **Ayudas** (*Vida entera*, *Pistola sin
  fin*, *Lanzar apuntando solo*, *Disparo asistido* (Johnny apunta y ataca solo; sin ella, el modo libre, el de
  siempre: ya no hay tecla para cambiarlo); no cambian récords, pero con cualquiera encendida esa partida no da logros, aunque se
  apague luego; los ya conseguidos se conservan y se cobran; *Tutoriales: Sí/No* y *Que vuelvan a salir todos* están
  abajo en la lista de **Tutorial**), la
  lista de controles (pulsar la casilla y luego la tecla; si ya la usaba otra acción, se intercambian) y la pestaña
  **Créditos** (con qué se ha hecho el juego y las letras de otros; su botón *Licencias* enseña los textos legales enteros,
  que se bajan con la rueda, las flechas o la cruceta).
- **Tutoriales:** la primera vez que se encuentra algo nuevo (empezar, el pasillo, la primera pelea, recargar, perder
  un tercio, la primera cura, objeto, billete, pieza o arma, el primer jefe, la mutación, el ascensor, la azotea, la
  planta con un superviviente y el rescate de cada uno, cada evento sorpresa, el ordenador, la taquilla, el banco, el
  baúl, el centro comercial, sus peligros, la joyería y la alerta) sale una ventana con el juego parado: qué pasa y con
  qué teclas (las del jugador, las del mando si hay uno enchufado o los botones del móvil). **Entendido**, Esc o B la
  cierran. Todo lo que el jugador tiene que saber va en estas ventanas (16 nov, lo pidió el dueño): los avisos blancos
  de abajo (`partida.decir`) ya no se ven, así que no sirven para explicar nada. El botón **Tutorial** del menú
  principal y de la pausa las vuelve a enseñar; las que aún no han salido, con «???» (menos *Cómo se juega* y *Moverse y esquivar*).
  En la **primera partida**, al empezar sale *Moverse y esquivar* (las teclas de moverse y de la esquiva) y, después,
  la planta baja enseña lo demás justo cuando hace falta (`guia.gd`): en la primera pelea, las ventanas *Atacar*,
  *Cambiar de arma* y *Munición y recarga* (con medio cargador), y tras cada una la casilla del HUD que toca latiendo
  hasta que se hace; y una flecha en el suelo hacia donde hay que ir. El botón
  *Que vuelvan a salir todos* (abajo en Tutorial) también la reactiva: sale en la próxima partida de los Apartamentos
  aunque no sea la primera (`guia_otra_vez` en el guardado; se apaga sola al empezarla).
- **Textos de la historia:** la introducción (la primera partida) y el final de cada edificio (la primera vez que se
  completa) salen sobre negro, línea a línea. Cualquier tecla, clic, toque o botón del mando saca la siguiente y, con
  todas a la vista, cierra; Esc o B lo saltan entero. Salen una sola vez (`relatos` en el guardado).
- **Munición:** va por tipos (balas de pistola, que también gasta la MP5; cartuchos; gasolina, ácido y baterías) en 8
  huecos de dos cargadores. Una caja da un cargador del arma a distancia de la mano. Toda la munición se puede guardar
  en el baúl (un hueco entero de una vez, o arrastrándolo) y sale de él hasta un hueco por pulsación (24 balas, 12
  cartuchos; la gasolina, el ácido y las baterías, de una en una) o lo que quepa.
- **Lanzables:** en montones de 2 (más con la calidad y los talentos): solo los 3 a mano, uno de cada clase (desde el
  13 nov no hay de repuesto). Con su montón lleno, no se coge otro de esos; al acabarse uno, su hueco queda libre.
- **Vida en tercios:** el tercio que pierdes ya no se cura y, por cada uno, Johnny anda un 15 % más lento (210, 179 y
  147; el zombi rápido va a 165). Solo el botiquín devuelve un tercio perdido.
- **Curas:** las vendas (25 de vida, sin pasar del tercio en el que estás) y el botiquín (devuelve un tercio perdido y
  cura 40) van en la mochila y en el baúl como los demás objetos, pero en la mochila caben como mucho 2 botiquines y
  3 vendas (lo que sobra se queda en el suelo y, al pisarlo, avisa). A la
  derecha de la barra de vida salen sus casillas (solo las que llevas, con cuántas y su tecla); pulsar la tecla lo usa
  al momento, y si no sirve (vida llena; el botiquín, además, sin tercios perdidos) avisa y no gasta nada. Los
  armaritos de los baños se abren como el ordenador (delante, con E o B; en el móvil, «Abrir») y sueltan
  lo suyo (se recoge pasando por encima): uno solo por apartamento, en un baño al azar, con un botiquín o unas vendas a medias. La Farmacéutica te prepara un botiquín cada partida, y las vendas
  también salen en el centro comercial.
- **Dólares:** se guardan al acabar la partida: todos si completas el edificio y la mitad si caes o abandonas.
  El talento Sanitario sigue cambiando lo que curan. En la sala de pruebas el 1 y el 2 sacan zombis.
- **Inventario «todo a la vista»:** Johnny en medio con sus armas (dos de cada tipo: la de la mano y la de repuesto) y
  sus 3 arrojables; la mochila y la munición (8 de cada) y, debajo, las 2 casillas de las curas (M67: las vendas y el
  botiquín no ocupan sitio en «Objetos»); a la derecha, la ficha de lo elegido (debajo del nombre, solo su familia:
  Cuerpo a cuerpo, A distancia, Especial o Arrojable) con sus botones (**Ponérmela**, **Usar**, **Tirar al suelo**, **Destruir**).
  **Destruir** (botón rojo, también en el baúl) quita para siempre la casilla elegida entera: lo de la mochila y la
  munición, y en el baúl también sus objetos, armas y paquetes de arrojables (para hacer sitio); no las armas ni los
  arrojables que lleva Johnny. Pide confirmación: sale en el centro «¿Estás seguro?» con lo que se
  perdería, y Sí lo destruye (No, Esc o B lo dejan). No tiene atajo del mando ni se arrastra.
  - Flechas o mando: la ficha sigue a la marca; Intro o A salta al botón principal; Y lo hace directamente; X o Supr
    tira; B, Esc o Tab cierran.
  - Ratón o dedo: se toca, o se **arrastra** (se encienden los sitios donde vale soltar; encima de Johnny, se pone el
    arma o se usa la cura; en la zona roja de la ficha, se tira la casilla entera; donde no vale, vuelve y tiembla).
  - **Colocar a mano** (16 nov): lo de Objetos, Munición y Curas (y en el baúl, sus casillas) se arrastra a otra casilla
    de su grupo: si está vacía va allí y si tiene algo, se cambian. Con el mando o el teclado, **Mover** en la ficha: la
    marca lleva lo levantado (medio transparente) por las casillas, las vacías incluidas, y A o Intro lo suelta; Cancelar,
    B o Esc lo dejan donde estaba. Lo nuevo va al primer hueco libre y lo demás no se mueve. **Ordenar** (al lado de
    Seguir; en el baúl, arriba a la derecha) lo coloca todo agrupado por tipo: armas cuerpo a cuerpo, a distancia y
    especiales, lanzables, munición, curas, materiales y comida.
- **Elige edificio:** **<** y **>** cambian la mejora del compuesto VD-7 (completar el edificio abre la siguiente, hasta la 5: cada una, enemigos un 20 % más fuertes en vida, daño, velocidad y ataque). El Reto del día no sale hasta completar algún edificio. Cada edificio cerrado dice debajo lo que pide para abrirse: completar el de antes, conseguir sus dosieres y ver todos sus vídeos.
  El botón **Reto del día**: el garaje subterráneo, 25 oleadas de durmientes con un jefe cada 5, una vez al día en cada
  edificio. Cada día tiene una condición, la misma para todo el mundo (algo que no vale: cuerpo a cuerpo, a distancia,
  especiales, lanzables o curas); se ve al pasar por el botón (solo la condición y tu récord: 16 nov) y, debajo, tu récord de oleadas con ella en ese edificio.

## La sala de pruebas

Todo lo de probar está en un solo sitio. **F9**, desde cualquier sitio de cualquier planta, lleva a la **sala de
pruebas**; **F9** otra vez vuelve justo adonde estabas (por su puerta no se sale, para no salir sin querer). Con la puerta de un apartamento cerrada, no se
puede ir. Solo funciona al jugar desde el editor, en las pruebas `--captura` y en las versiones de prueba de las ramas
en Vercel (se exportan de desarrollo, `docs/WEB.md`): en la web de verdad y en el `.exe`, F9 no hace nada. Lo que pasa allí no cuenta: los zombis no sueltan
nada, no se apuntan en las Colecciones y, al salir, Johnny vuelve a llevar lo que llevaba (armas, balas, mochila y
arrojables).

- **La diana:** un zombi en el centro que no muere ni ataca. Al entrar no está: se pone con su interruptor del panel (P). **Coma** y **punto** pasan por todas las armas de la
  tienda; munición sin fin, pero hay que recargar.
- **Las líneas de ayuda**, en el suelo: alcance (blanco), a quién apunta (amarillo), por dónde irá la bala (azul a
  rayas), dónde le da a cada zombi (rojo) y el camino de cada bala (verde si da, naranja si pasa rozando, rojo con X
  si choca).
- **El panel de daño**, arriba a la izquierda: la ficha del arma y el recuento (disparos, aciertos, daño por
  segundo...). **Retroceso** pone el recuento a cero.
- **Guion (-):** saca y esconde de golpe las líneas de ayuda y el panel de daño. La sala **empieza con ellos
  escondidos**; si los sacas, se quedan así hasta que acabe la partida.
- **El baúl de pruebas** (arriba a la izquierda): todas las armas y los arrojables en cada calidad, para cogerlos y
  cambiarlos. Es de mentira: el baúl de verdad y la partida guardada no se tocan.
- **Atajos**, también con el panel cerrado: **1…8**, un zombi de cada tipo; **Mayús + 1…0**, un jefe (portera,
  antidisturbios, cocinero, modista, mascota, gerente, Glotón, Gymbro, jefe de bomberos, científico jefe). Salen con
  las opciones del panel (a media vida, quieto, cuántos). El número de cada uno está en su botón.
- **El panel de pruebas** (**P**; P, Esc o B lo cierran). Con el juego parado, por pestañas:

| Pestaña | Qué tiene |
|---|---|
| Jefes | un botón por jefe (atajo: **Mayús + 1…0**), también el **jefe de seguridad** del centro comercial (hace su ronda, ruge y llama a sus guardias; a él no le valen las dos casillas); **A media vida** (sale ya enfadado) y **Quieto** (ataca y avisa, pero no se mueve) |
| Zombis | un botón por tipo (atajo: **1…8**: normal, lento, rápido, explosivo, tentáculos, venenoso, vigilante, dependienta; sin atajo, al final, la **Vecina**), **Cuántos** (1, 3, 5 o 10) y **Borrar todos** |
| Ayudas | se encienden y se apagan: cada línea de ayuda, el panel de daño, los avisos de los jefes en el suelo, la penumbra y **Esconder todo** (como el guion) |
| Johnny | **Invencible**, **Munición sin fin**, la **Diana** (ponerla o quitarla) y **Siguiente skin** (no se guarda) |
| Ir a | la **Exposición** (todos los muebles y zombis; F9 vuelve), la **Azotea**, el **Superviviente** (su apartamento ya sin zombis; en el centro comercial, cada vez el siguiente) y la sala de cada minijefe del edificio, en la planta que le tocó; detrás, los de los **otros edificios** («Sala: Antidisturbios (Centro comercial)»): la partida se cambia a ese edificio y **deja de guardarse** (no pisa la guardada). A la sala de cualquier minijefe se llega **con las armas, balas y arrojables que se lleven en ese momento** en la sala de pruebas (sin la munición sin fin), y por eso la partida también deja de guardarse. El **Animalario** (Torre Velaria): sus ratas topo y la escena de la reina, entera cada vez (también deja de guardarse). El **Invernadero** (Torre Velaria). La **Morgue** (Torre Velaria), que se está haciendo: con sus muebles y sujetos de pruebas. Y los **Dormitorios de ensayo** (Torre Velaria), con sujetos de pruebas. Y el **Quirófano** (Torre Velaria), con forenses y sujetos de pruebas. **Recursos Humanos** (Torre Velaria), vacía. Y la **Zona de residuos** (Torre Velaria), con el rescate de la limpiadora de noche. Y la **Sala de servidores** (Torre Velaria), con el rescate del informático joven. Y el **Reto del día** (el garaje) de este edificio, un botón por condición (la de hoy pone «(hoy)»): deja la partida (la guardada sigue, al principio de la planta) y es **de prueba**, con una copia del guardado en la memoria, así que no gasta el reto de hoy ni guarda récords, dólares ni nada del baúl; al volver al menú, todo como estaba (`-- --captura --reto-f9`) |
| Varios | **Mutaciones**, **Soltar un objeto**, **Piezas al baúl** (10 de cada familia y unas armas y arrojables mejorados, al baúl de verdad, para probar el banco), **Colecciones completas** y **Científico muerto** (la página siguiente; no se guarda) |

En **Elige edificio**, la **N** abre todos los edificios hasta cerrar el juego.

**Pruebas sin jugar** (`--captura`, ver CLAUDE.md): la lista de opciones (`--jefe X`, `--armas`, `--inventario`,
`--evento X`...) está al principio de `scripts/pruebas/partida_prueba.gd`, con el archivo de cada una; encima de
cada prueba se explica lo que comprueba y las fotos que saca.

## El modo dev (F10)

**F10** (con el mando, los dos sticks pulsados a la vez: **L3 + R3**), desde cualquier sitio, para el juego y abre el panel del
modo dev (F10, L3 + R3, Esc o B lo cierran; dentro, la cruceta o el stick izquierdo mueven la marca y A pulsa). Vale donde vale F9: en
el editor, en las pruebas y en las versiones de prueba; en la web de verdad y en el `.exe` no hace nada.

| Pestaña | Qué tiene |
|---|---|
| Viajar | se elige **edificio**, **planta** y **sitio** (pasillo, mantenimiento, trasteros, cada piso, tienda o departamento, y el jefe), aunque su puerta esté cerrada. **Lo que hay ahora en esta planta**: lo que le ha tocado; en la que se está, los sitios siguen como estén. **Las demás salas** y **Los demás jefes**: lo que no ha tocado; al pedirlo, la planta se monta de nuevo con ello. **Cambiarlas al azar** cambia lo que toca en las demás plantas (en la que se está, no) |
| Dios | **Invencible**, **Munición sin fin** (hay que recargar), **Un golpe mata**, **Atravesar paredes**, **Correr más**, **Puertas abiertas** (ni llaves ni encierro; las cerraduras quitadas no vuelven), **Curar del todo** y **Matar a todos** (los jefes que en ese momento son inmunes aguantan) |
| Inventario | con **Modo: DAR** o **QUITAR** y la **Calidad**: armas, lanzables, munición, curas, materiales, comida, la llave, dólares y mutágeno. Respeta lo que cabe. **Vaciarlo todo** deja solo la fregona |

Al usar lo primero (abrir el panel no cuenta), sale **DEV** arriba a la izquierda y la partida **deja de guardarse**: juega con
una copia del guardado en la memoria, que se tira al salir de la partida. Ni récords, ni logros, ni dólares, ni baúl, ni lo
que se cambie en Opciones se queda, y «Continuar partida» sigue al principio de la planta en la que estaba. Desde el garaje
del Reto del día no se puede viajar. Se prueba con `-- --captura --dev viajar` y `--dev trucos`.

## La sala de mantenimiento

La partida empieza aquí. Tres estancias de 10 × 10 una al lado de otra (arriba pone en cuál estás):

**Abrir los muebles** (el ordenador, la taquilla, el banco de trabajo y el baúl): ya no se abren solos al arrimarse.
Con Johnny delante (sin letrero) se abren con la acción **Interactuar** (`usar`): **E** en el teclado (se cambia en
Opciones → Controles, «Interactuar»), **B** en el mando y, en el móvil, el botón **Abrir** que sale entonces encima del
arco de botones. Desde el 13 nov atacar (J, el clic, RT) **solo ataca**, también delante de un mueble o una puerta
(`mapa/zona_usar.gd`; se prueba con `-- --captura --sala` y `--clic-mueble`). Para que se sepa que se usan, les sale un
**contorno amarillo** cuando Johnny está delante, esté el ratón donde esté (`-- --captura --contorno-mueble`).

**Cerrar las puertas** de dentro (pisos, tiendas y la sala de mantenimiento; no las de los trasteros): igual que los
muebles. Desde el principio: las que empiezan cerradas, además de abrirse solas al arrimarse, se abren igual a mano y
desde algo más lejos. Delante de una abierta sale su contorno amarillo y se cierra con **E**, con B en el mando o con el
botón **Cerrar** del móvil. **Con las puertas, Johnny ataca sin tocarlas:** J, el clic o RT solo atacan, y la puerta se
queda como está
(`-- --captura --puertas`, «Puertas, atacando»). Si hay alguien en el hueco no se cierra (tiembla). Cerrada así, no se vuelve a abrir sola hasta
que Johnny se aparta y vuelve a arrimarse; sin moverse, se abre otra vez con E. Los zombis la siguen abriendo
empujando (`mapa/puerta_bano.gd`; `-- --captura --puertas`). La de lado, abierta, se queda de pie por encima del hueco
y se cierra también junto a su parte de arriba. Si Johnny está delante de dos cosas a la vez (la puerta del taller y el
banco), manda la más cercana: solo esa sale con el contorno y solo esa se usa.

- **Los «!» de la primera vez:** la taquilla, el ordenador, el banco, el baúl y la puerta de los trasteros llevan un «!»
  hasta que se abren (o se entra) y sale su tutorial; el del ordenador sigue mientras haya algo nuevo dentro. En la
  primera partida no se sale al pasillo hasta quitarlos todos (Johnny dice «¡CREO QUE MEJOR INVESTIGO UN POCO MÁS!») y
  después sale la flecha de la guía. Con los tutoriales apagados no hay «!».
- **Despacho** (en medio): la puerta de abajo sale al pasillo. La mesa del **ordenador** (ConserjeOS: talentos,
  tienda de armas, logros, Dosier, Vídeos y Colecciones; cada programa lleva un «!» hasta leer su tutorial, que sale
  al abrirlo la primera vez, y mientras quede alguno no se sale de la sala), un corcho y una papelera. Johnny empieza cada partida solo
  con la fregona: la primera pistola es el **regalo de bienvenida** de la tienda (gratis una sola vez, con un «!» en su
  casilla; hasta cogerla no se sale de la sala) y luego cuesta $10, como el cuchillo. La tienda vende armas cuerpo a
  cuerpo, A distancia y especiales, en calidad Normal, y los arrojables de uno en uno (molotov y granada $5,
  atraedora y congeladora $10) mientras quepan; las armas, para esa partida, y los arrojables que sobren, al baúl. Si
  compras un arma y ya llevas dos de ese tipo, la de la mano baja al repuesto y la de repuesto va al baúl en ese momento;
  si el baúl está lleno, la de la mano se queda en el suelo.
- **Vestuario** (izquierda): ducha, lavabo, váter y banco, de adorno, y la **taquilla** de Johnny para elegir skin
  (las que no tienes salen con «???» y cómo se consiguen): el portero (la portera; fregona +100 %), el glotón (el
  Glotón; quien te hace daño lo paga: un jefe pierde el 3 % de su vida), el gymbro (el Gymbro; cuerpo a cuerpo +50 %) y
  el bombero (el jefe de bomberos; lo que quema +50 % y el fuego no le hace nada). Lo que dan se suma a los talentos.
- **Taller** (derecha): el **banco de trabajo**, que sube de calidad, nivel a nivel, las armas y los
  paquetes de arrojables (los que lleva y los del baúl) con las piezas de su familia (los materiales: en los Apartamentos, dentro
  de los armarios, las mesillas, los escritorios y las librerías; en el centro y la torre, los sueltan los jefes): las armas, 3 para Poco común, 6 para Rara y 10 para Épica; los arrojables, que se gastan, 1, 2 y 4. Valen las
  de la mochila (se gastan primero) y las del baúl. Se maneja como el baúl: elegir la casilla y «Mejorar» (o Y en el
  mando). La **Épica** trae un truco: cuerpo a cuerpo, cada 4 golpes uno es crítico (con un anillo morado en cada zombi que pilla); a distancia,
  las balas atraviesan a un zombi (estela morada); especiales, el zombi que matan revienta y prende, echa ácido o da
  calambre a los de al lado; arrojables, al romperse o explotar sueltan 2 más pequeños. Y el **baúl**
  (32 casillas; lo guardado no se pierde si Johnny cae; se maneja como el inventario y se arrastra de una mitad a la
  otra). Guarda objetos, munición (las balas y los cartuchos, una casilla cada uno), armas (la fregona Normal de la mano, solo si lleva otra cuerpo a cuerpo de repuesto, que pasa a la mano, para que siempre tenga con qué pegar: `inventario.fregona_sola`, M61; cualquier arma a distancia sin otra de repuesto, también: Johnny se queda sin arma a distancia hasta que la saca, `Armas.SIN_FUEGO`, con el hueco de fuego en `""`; al completar el edificio la fregona y la pistola Normales no pasan al baúl) y arrojables (los del mismo
  tipo y calidad juntos, hasta 99, y salen de 5 en 5), cada arma en su casilla y todo con el borde del color de su
  **calidad** (gris Normal, verde Poco común, azul Rara, morado Épica). Lo que lleva encima se pierde si cae; al
  completar el edificio, sus armas y todos sus arrojables pasan solos al baúl. La joyería del centro comercial da un arma Épica. Por la puerta de la derecha, los **trasteros** de los rescatados (arriba pone «Trasteros»; en el código, «viviendas»): al acercarse a uno sale
  con el contorno amarillo y la E abre una ventana con su vida (su comida favorita, en amarillo) y dos botones: «Seguir» y «Dar de
  comer», que le da su comida (de la mochila o del baúl) y te acompaña una partida (uno a la vez); sin ella, ese botón sale apagado
  (M124; la ventana, 17 nov).

Al caer el jefe de una planta (de la 1ª en adelante), Johnny arregla el **ascensor** del pasillo: baja a esta sala y
vuelve a la misma planta, delante del ascensor. En la planta baja sigue averiado y la azotea no tiene.

**La rueda de la cámara acorazada** (joyería del centro comercial, 1 dic): sale sola al arrimarse a la puerta blindada. Izquierda y
derecha (teclas de andar, flechas o stick izquierdo) la giran; se fija con **Interactuar** (E, B) o con **esquivar** (espacio, A);
arriba, abajo o atacar sacan de ella (con el ratón, un clic fuera de la rueda). Con el ratón y en el móvil se gira arrastrando
alrededor y se fija con un toque o un clic sin arrastrar (`ui/rueda_caja.gd`; los toques encima no mueven el joystick:
`Tactil.tapa`). Prueba: `--captura --edificio centro --rueda`.

## Móvil (táctil)

`scripts/ui/tactil.gd`, solo mientras se juega. Joystick izquierdo (mitad izquierda de la pantalla); abajo a la
derecha, según el modo: joystick derecho (libre, el de siempre) o esquivar grande (con *Disparo asistido*).
En arco: el parry (el escudo), esquivar, las dos armas (tocar la otra la saca; tocar la de a distancia en la mano recarga) y lanzar (arrastrar y
soltar), con el botoncito de cambiar lanzable; delante de un mueble de la sala de mantenimiento, encima, **Abrir**. Arriba a la derecha: inventario y pausa, y a su izquierda las vendas y el botiquín (solo salen si llevas; tocar uno lo usa). El botón del arma de fuego lleva las balas que le quedan en el cargador.
El HUD (M114): abajo solo van los botones (las casillas de armas, lanzables y curas no salen: ya están en los botones); la
vida con sus balas, arriba a la izquierda, con el minimapa debajo, y el nombre del sitio y la barra del jefe en el hueco de
arriba (si la del jefe no cabe, debajo de la vida). Prueba: `--hud-movil`. En los menús el dedo hace
de ratón. En táctil la pantalla se agranda sin redondear.
Con un ratón (un móvil Android con ratón y teclado, o un ordenador con pantalla táctil), al moverlo o hacer clic se
esconden los botones y se apunta con él como en el ordenador; al tocar la pantalla vuelven (`Tactil.con_dedo`).

En Opciones → General, apartado **Móvil** (solo en táctil): tamaño de los botones (0,8 a 1,4), transparencia (100 a
30 %) y vibración (35 ms al recibir un golpe y al esquivar; en iPhone no hay). En el móvil, esa pestaña va dentro de
una caja con barra (no cabe entera en los 640 de alto).

Probarlo en el navegador integrado: menos de 768 de ancho (p. ej. 740×360) y toques con `TouchEvent` desde
JavaScript (los clics llegan como ratón).

## Guardado

`%APPDATA%\Johnny Rush\guardado.json`. Hay **tres huecos** («Partida 1, 2 y 3», el botón al lado de Opciones en el
menú principal): cada uno con su progreso (`guardado.json`, `guardado-2.json`, `guardado-3.json`) y los ajustes de
Opciones, de todos, en `guardado-ajustes.json`. Para empezar de cero, «Borrar partida» en su tarjeta (pide pulsarlo dos
veces) o usar un hueco vacío. El guardado de antes de los huecos es el hueco 1. La prueba con `--captura` usa
`guardado-prueba.json` (y `--huecos`, los suyos). En la web va en el navegador (IndexedDB). En la versión de Windows (`docs/ESCRITORIO.md`)
es el mismo archivo. **Pantalla completa:** F11 o Alt+Intro (o su botón en Opciones y en el menú); se recuerda. En la web,
Esc abre la pausa sin quitarla en Chrome y Edge, y para salir se mantiene pulsado (ver `docs/WEB.md`).

La partida a medias se guarda al llegar a cada planta: si se cierra el juego, el menú enseña **Continuar partida**
(con el edificio y la planta) y se vuelve al principio de esa planta, igual y con lo que se llevaba al llegar. Lo
hecho dentro de la planta se pierde. JUGAR, con una partida guardada, pide pulsarlo dos veces: la nueva la pisa.
El garaje del reto del día no se guarda a medias.
