# La partida de prueba ("-- --captura", ver CLAUDE.md): la partida de siempre (partida.gd) y, encima, las fotos
# y las comprobaciones que van saliendo en la terminal. La monta escenas/partida_prueba.tscn, que es la escena de
# la partida con este script en vez del suyo; con --captura, el menú abre esa en vez de la normal.
#
# Las pruebas van repartidas por temas en una cadena de archivos: cada uno hereda del anterior y este, el último, los
# tiene todos. Así, para tocar una prueba basta con abrir su archivo:
#   prueba_comun.gd (hereda de partida.gd) → prueba_jefes_salas.gd → prueba_jefes.gd → prueba_armas.gd →
#   prueba_skins.gd → prueba_inventario.gd → prueba_fotos.gd → prueba_sitios.gd → prueba_varias.gd →
#   prueba_larga.gd → trailer.gd → prueba_bot.gd → partida_prueba.gd
# Una función solo puede llamar a las de su archivo o a las de los de antes en la cadena (si no, Godot no compila y
# arranca la partida normal): lo que usen varios archivos va en el primero de ellos. Prueba nueva: su función en el
# archivo de su tema, su opción en empezar_prueba() (abajo) y su línea en esta lista.
#
# Sin nada más, la prueba larga (_process, en prueba_larga.gd): un apartamento, el jefe, los menús, el ordenador, el
# inventario, las armas de efecto, la historia, las Colecciones... y se cierra. Con algo más, solo una parte:
#   --edificio centro   en el centro comercial (vale también con las demás; lo lee menu_principal.gd)
#   --edificios         solo la pantalla «Elige edificio»: las tarjetas como están en el guardado y con los requisitos
#                       del centro comercial sin cumplir, a medias y cumplidos (se cierra sin entrar; menu_principal.gd)
#   --despedida         la despedida de «Salir» en la web (M46), aunque no sea la web   [menu_principal.gd]
#   --aviso             el aviso de fotosensibilidad del menú: sale, no se salta sin querer, no pulsa el botón de
#                       detrás y sale una sola vez (lo lanza menu_principal.gd)          [prueba_aviso.gd]
#   --grunido           el gruñido de zombi: suena al pulsar JUGAR y con ningún otro botón, no se amontona y no
#                       va en bucle (lo lanza menu_principal.gd)                         [prueba_grunido.gd]
#   --huecos            los tres huecos de guardado: el guardado viejo pasa al hueco 1, cambiar de hueco, los ajustes de
#                       todos, la pantalla «Elige partida» y borrar uno (sus propios archivos)  [prueba_huecos.gd;
#                       lo lanza menu_principal.gd]
#   --dev viajar|trucos el modo dev (F10): viajar por los tres edificios, o sus trucos y el inventario; y que el guardado de
#                       verdad no cambia nada                                              [prueba_varias.gd]
#   --jefe X            el jefe de la 1ª planta (centro: el antidisturbios si no se dice; Apartamentos: la portera, en la
#                       planta baja). OJO: solo elige el jefe; a secas, sin otra opción de esta lista, es la prueba larga
#   --porqueria, --gimnasio, --cubos, --llamas   (con --jefe gloton, gymbro, portera o bombero) la habitación de ese
#                       jefe; con --llamas, también su giro con el lanzallamas            [prueba_jefes_salas.gd]
#   --bidon             (con --jefe gloton o bombero) los bidones contra el jefe (M16): ruedan, lo atontan y
#                       revientan en su charco; con el bombero, también contra su burbuja  [prueba_jefes_salas.gd]
#                       (--gimnasio y --cubos, con --skin X: el tropiezo de Johnny con esa skin)
#   --atascado          (con --jefe X; sin él, la portera) que ningún zombi se quede metido en un muro o fuera de la
#                       sala del jefe: los que llama junto a la pared, metidos a la fuerza y empujados contra ella; y
#                       que el combate se termina                                          [prueba_jefes.gd]
#   --aspirar           (con --jefe gloton) su sangre ácida y lo que tira al aspirar a 3, 5, 8 y 12 casillas, normal y
#                       enfadado                                                           [prueba_jefes.gd]
#   --aire              (con --jefe gloton) cómo se ve su aspirado: el aviso rojo y el aire que se le mete en la
#                       boca, flojo, fuerte y mirando hacia arriba                         [prueba_jefes.gd]
#   --sangre            (con --jefe gloton) su sangre ácida: el chorro llega hasta donde estaba Johnny y deja allí
#                       su charco (dos, enfadado)                                          [prueba_jefes.gd]
#   --pesas             (con --jefe gymbro) sus suplementos, su salto y las pesas que lanza, en el aire y en el suelo
#                                                                                          [prueba_jefes.gd]
#   --cambios           (con --edificio centro --jefe modista) cuántas veces se cambia de maniquí en 20 s, normal y
#                       enfadada (M88)                                                     [prueba_jefes.gd]
#   --maniquies         (con --edificio centro --jefe modista) los maniquíes vivos de la modista: despiertan, andan
#                       y se rompen, con fotos (M89)                                       [prueba_jefes.gd]
#   --muro              (con --edificio centro --jefe antidisturbios) el antidisturbios rehecho (21 nov): las taquillas,
#                       el tope de media vida con escudo, pelotas, gas, las grietas hasta romperlo, el barrido y el
#                       combo con la porra clavada, con fotos                               [prueba_jefes.gd]
#   --ir-sala-otro      el panel de pruebas lleva a la sala de un minijefe de otro edificio: desde el último sitio de la
#                       1ª planta de los Apartamentos, a la del antidisturbios (con --sala X, a la de ese minijefe);
#                       cambia de edificio y deja de guardarse                             [prueba_jefes.gd]
#   --cocina            (con --edificio centro --jefe cocinero) la Cocina central: los fogones y las freidoras
#                       de las paredes y la olla gigante en medio, con foto               [prueba_jefes.gd]
#   --choques           (con --jefe X) con qué chocan las balas en la sala del jefe: rayos por toda la sala; lo que no
#                       es pared ni mueble se apunta (25 nov: ¿la sangre del suelo para las balas?)   [prueba_jefes.gd]
#   --desfile           (con --edificio centro --jefe modista) la modista rehecha (24 nov): esconderse entre los
#                       maniquíes, los hilos y los carretes, tensar, el maniquí que revienta, descubierta, el
#                       apagón con el foco, congelada y el corte de pared a pared, con fotos   [prueba_jefes.gd]
#   --banquete          (con --edificio centro --jefe cocinero) el cocinero rehecho (23 nov): la olla y los sacos,
#                       el damero, las sartenes, curarse, el guiso malo, la fase 2 sin gorro, la cruz, la ola de
#                       aceite y el combo con los cuchillos clavados, con fotos            [prueba_jefes.gd]
#                       (con --puerta-arriba, solo la cocina detrás de una puerta que se abre por arriba: ningún mueble
#                       delante de la puerta, captura-cocina-puerta-arriba.png)
#   --fiesta            (con --edificio centro --jefe mascota) la mascota rehecha (24 nov), fase 1: las cajas sorpresa,
#                       las pelotas al chocar, el salto que las dispara, comerse una caja (sentada, le entra más,
#                       revientan las pelotas) y la caja nueva, con fotos                   [prueba_jefes.gd]
#   --tren              (con --edificio centro --jefe mascota) el tren de juguete (25 nov): las vías, el aviso,
#                       la vuelta, Johnny y la mascota sentada atropellados, con fotos  [prueba_jefes.gd]
#   --descosida         (con --edificio centro --jefe mascota) la mascota, fase 2 (25 nov): se descose, el relleno
#                       que suelta y el fuego que corre por él, ella quemándose, la tarta y sus velas, el crío con
#                       globo (al morir, dos pelotas) y la caja, con fotos                [prueba_jefes.gd]
#   --crios             (con --edificio centro --jefe mascota) cuántos críos salen en 20 s, normal y enfadada, cuántos
#                       a la vez como mucho y a qué distancia de Johnny (M85)              [prueba_jefes.gd]
#   --metal             (con --jefe gymbro) el cuerpo de metal de sus suplementos: sube, se desconcha y revienta; y
#                       sus sonidos nuevos, en .wav                                         [prueba_jefes.gd]
#   --gotas             (con --jefe portera) el abanico de agua sucia y sus salpicaduras    [prueba_jefes_salas.gd]
#   --vapor             el vapor de la cabeza de cada minijefe al enfadarse                [prueba_jefes_salas.gd]
#   --destello-jefe     el destello blanco y la sangre de un golpe a varios jefes (portera y minijefes) [prueba_jefes_salas.gd]
#   --contacto-jefe     pegarse a un jefe (portera y minijefes) sin que ataque no quita vida [prueba_jefes_salas.gd]
#   --franja            el aviso de las cargas (antidisturbios y mascota), a medio llenar   [prueba_jefes_salas.gd]
#   --rebote            (con --edificio centro --jefe mascota) la mascota enfadada rebota en la pared y avisa con su
#                       franja antes de volver a salir                                     [prueba_jefes_salas.gd]
#   --golpes            el aviso de los golpes cuerpo a cuerpo de cada jefe                 [prueba_jefes_salas.gd]
#   --avisos            el resto de los avisos de los jefes (lenguas, rayas, círculos...)  [prueba_jefes_salas.gd]
#   --marcas            las marcas en el suelo de lo que lanzan los jefes (molotov, sartén, probeta, café y cubo),
#                       en pleno vuelo y a punto de caer                                    [prueba_jefes_salas.gd]
#   --ir-jefe           derecho a la habitación de cada jefe (Glotón, Gymbro, portera, bombero) [prueba_jefes_salas.gd]
#   --sala-bot          (con --edificio torre) el bot intenta pasarse la Sala de especímenes con la puerta abajo y arriba
#                       (la pelea con los durmientes y el grande; sale por la puerta si gana) [prueba_bot.gd]
#   --bot-jefes         el jugador automático (bot.gd) pelea solo con cada jefe del edificio, a tres niveles, y apunta
#                       cada pelea en capturas/bot/ (--peleas, --niveles, --jefes, --semilla; docs/BOT.md)  [prueba_bot.gd]
#   --bot-partida       el bot juega una partida entera, de la sala de mantenimiento hasta morir o acabar el edificio
#                       (--nivel, --semilla; docs/BOT.md)                                   [prueba_bot.gd]
#                       Con --bot-carrera X, una partida de una carrera (partidas seguidas con el guardado
#                       user://carrera-X; --nueva lo empieza de cero, --despistado no vuelve al ordenador)
#   --piso-en-partida   el piso del cazador en la partida: cuánto sale, que en su planta no falte nada (--cuantas N), que se guarde y que,
#                       al entrar con un acompañante, se cierre, se apunte y se abra al caer él   [prueba_bot.gd]
#   --sombras-iguales   que con las sombras repartidas entre las lámparas (Luz.repartir_sombras) se vea igual que sin repartir, y
#                       cuántas se calculan menos, en toda una planta   [prueba_bot.gd]
#   --con-cazador   con el piso del cazador a sorteo, como en la partida (en las demás pruebas no sale): con --bot-partida
#   --cepos       los dibujos del cazador en cada estado y los de su cepo, con Johnny pillado en otro (captura-cepos-*.png)
#   --campo-cazador     el campo de fuerza con el que se cubre: todas las armas a distancia y especiales, un golpe y una granada, y que
#                       atrapado o invisible no lo lleve (captura-combate-campo-*); con --seguidas, solo fotos seguidas para un GIF [prueba_bot.gd]
#   --combate-cazador   el combate del cazador, regla a regla: dormido, lo para todo, cepos, invisible, lámparas y la llave. Con
#                       --jugado (y --fixed-fps 60 delante), lo juega entero y dice si se gana y lo que quita (--arma, --semilla) [prueba_bot.gd]
#   --estela-cazador    (con --fixed-fps 60 delante) fotos seguidas de él corriendo con sus copias, captura-estela-*.png [prueba_bot.gd]
#   --pelea-cazador     (con --fixed-fps 60 delante, para que vaya a toda prisa) el piso del cazador y uno normal, llenos de
#                       zombis de todos los tipos: Johnny rodea cada mueble con todos detrás y luego el bot pelea; que no se
#                       enganche nadie                                                       [prueba_bot.gd]
#   --fluidez-cazador   (con --disable-vsync delante) lo que tarda cada fotograma en un piso normal y en el del cazador, sin
#                       zombis y con 20; también en la web (py tools/medir_web.py 60 --captura --fluidez-cazador) [prueba_bot.gd]
#   --bot-garaje        el bot juega el garaje del reto del día hasta caer o superar las 25 oleadas, con el equipo y los
#                       talentos de --mejoras nuevo|medio|maximo (--nivel, --semilla, --condicion; docs/BOT.md) [prueba_bot.gd]
#   --presentacion      (con --jefe X, si se quiere) la entrada del jefe al aparecer         [prueba_jefes.gd]
#   --direcciones       (con --jefe X) el jefe quieto en su sala mirando a las 8 direcciones  [prueba_jefes.gd]
#   --azotea            la azotea (la imagen de GPT entera): los muros por la barandilla, el jefe esperando en el aro y el jefe final
#                       (el científico; con --edificio centro, el gerente)                    [prueba_jefes.gd]
#   --garaje            el garaje del reto del día (M125): el baúl en el centro (y para el juego), los jefes de cada 5
#                       oleadas, la 1ª y la 5ª con su jefe, sus dólares y su descanso, y el cartel al caer [prueba_varias.gd]
#   --cupula            la cúpula de cristal del científico jefe con balas de verdad: rebotan en su borde con su onda,
#                       el daño se lo lleva ella y, rota, ya le dan a él                      [prueba_jefes.gd]
#   --criatura          la criatura del científico, con Johnny quieto cerca 10 s: cuántos ataques hace (M69) [prueba_jefes.gd]
#   --latigazos        el gerente mutado en la sala de pruebas: sus tres latigazos con Johnny abajo, arriba, de
#                       lado, en diagonal, por detrás y junto a una pared                  [prueba_varias.gd]
#   --lenguas           las lenguas del Glotón (también enfadado) y de la criatura del científico, en la sala de
#                       pruebas: avisando y dando el golpe en varias direcciones y junto a una pared [prueba_varias.gd]
#   --lenguas-bocas     el Glotón de cerca dando el latigazo en las 8 direcciones: que las lenguas salgan de su
#                       boca (una por fotograma del golpe) y se vean a la medida de sus píxeles; con --de-criatura,
#                       las de la criatura del científico                                  [prueba_varias.gd]
#   --disparos          las barras de aviso de los disparos de los jefes (contratos, alfileres, cuchillos y bolas de
#                       fuego) en la sala de pruebas: junto a la pared (que las corta) y en campo abierto [prueba_varias.gd]
#   --golpes-pared      ¿los golpes de los jefes (cuerpo a cuerpo, saltos, círculo y onda) atraviesan las paredes?
#                       Cada uno con Johnny justo al otro lado de la pared y, de control, en campo abierto; y su
#                       aviso, cortado en la pared                                        [prueba_varias.gd]
#   --cuerpo-pared      el cuerpo de un enemigo que muere pegado a cada pared (también la dependienta, de 112 px) queda sobre el suelo, y sin pared cerca
#                       cae donde estaba                                                  [prueba_varias.gd]
#   --armas             la sala de pruebas (F9): la diana, las armas y las líneas de ayuda   [prueba_armas.gd]
#   --sala-pruebas      la sala de pruebas: el baúl de pruebas, el panel (P), un jefe quieto,
#                       apagar y encender ayudas y volver con F9                          [prueba_armas.gd]
#   --reto-f9           el Reto del día de prueba desde el panel del F10 («Viajar»): el garaje con la condición elegida,
#                       sin gastar el de hoy ni tocar el guardado                         [prueba_armas.gd]
#   --guardia-f9        el jefe de seguridad desde el panel de F9: sale con su ronda, ruge y llama a sus guardias [prueba_armas.gd]
#   --lanzallamas, --desintegrador, --pistola-electrica   cada arma de efecto: comprarla, su daño, su depósito o su
#                       batería, las 8 direcciones y las 4 skins                           [prueba_armas.gd]
#                       (con --rafaga, además, fotos seguidas del chorro: -rayo-01.png... para un GIF)
#   --lanza-hielo       el lanza hielo: comprarlo, el chorro, enfriar y congelar zombis, congelar a un jefe (poco y
#                       con críticos), la pared, la bombona de nitrógeno y dos skins       [prueba_armas.gd]
#   --anicos            el lanza hielo, parte 2: el bloque de hielo de los congelados, que mueren de un golpe y
#                       revientan en añicos, el charco de agua y la portera congelada      [prueba_armas.gd]
#   --motosierra        la motosierra: comprarla, la gota de sangre, el golpe por encima de la cabeza (a quién le
#                       da), las 8 direcciones y dos skins                                 [prueba_armas.gd]
#   --bate              el bate de metal: quieto, el golpe, las 8 direcciones y dos skins   [prueba_armas.gd]
#   --katana            la katana: comprarla, el corte de abajo arriba (a quién le da), las 8 direcciones y dos
#                       skins                                                              [prueba_armas.gd]
#   --gatling           la gatling: comprarla, su cinta de balas, el arranque de los cañones, la ráfaga, lo
#                       despacio que anda disparando, las 8 direcciones y dos skins        [prueba_armas.gd]
#   --lanzagranadas     el lanzagranadas: comprarlo, sus granadas de 40 mm, la granada volando y reventando
#                       (también a Johnny, pegado), la recarga de una en una, las 8 direcciones
#                       y dos skins                                                        [prueba_armas.gd]
#   --relieve           el relieve con la luz (mapas de normales): Johnny y dos zombis con y sin relieve, con una
#                       lámpara a cada lado                                                [prueba_varias.gd]
#   --impacto           el impacto de bala de Sprite Fusion (impacto.gd) junto al de siempre, contra la pared
#                                                                                          [prueba_armas.gd]
#   --bala-pared        pegado a una pared, las balas no nacen al otro lado: dan en ella     [prueba_armas.gd]
#   --recarga-hud       al acabar de recargar (pistola y gatling), no dispara hasta que las balas han entrado en el
#                       HUD                                                                [prueba_armas.gd]
#   --raton-movil       en una pantalla táctil, el ratón esconde los botones del móvil y apunta (el clic ataca con
#                       el ratón quieto); tocar la pantalla los vuelve a sacar                [prueba_varias.gd]
#   --tintes            el fuego y el ácido pintados en los enemigos, con luz y a oscuras    [prueba_armas.gd]
#   --fuego-acido       el fuego se contagia y el ácido come la armadura                     [prueba_armas.gd]
#   --molotov-carga     cuánto tarda cada fotograma al caer un molotov entre muchos zombis; con --zombis N, cuántos (12) [prueba_armas.gd]
#   --apunte            lo que se ve en el suelo al apuntar el molotov y la granada, a cuadraditos  [prueba_armas.gd]
#   --granada-pared     las granadas chocan con las paredes (y vuelan por encima de los muebles) y su explosión no las
#                       pasa: dónde explotan, a quién le dan y a quién apunta lanzar de un toque; y el rebote
#                       cuando el rayo no dice hacia dónde mira la pared (cara_de_la_pared) [prueba_armas.gd]
#   --efectos-pared     lo que se ve de cada efecto pegado a una pared (explosión, quemadura, escarcha, atraedora,
#                       molotov y su fuego, charcos, sangre) no se pinta encima de la pared  [prueba_armas.gd]
#   --efectos-apartamento  lo mismo en un apartamento: un tabique de pie, la pared de abajo y la de arriba de uno
#                       tumbado y un hueco de puerta (por ahí sí pasan)                      [prueba_armas.gd]
#   --charcos           los líquidos (veneno, ácido, vómito, lejía, agua de cubo, aceite que luego arde y café) junto al fuego  [prueba_armas.gd]
#   --reventon          el gordo revienta al morir (M38): la corona y las gotas, y el charco grande con sus burbujas
#                       gordas, hasta que se seca; y Johnny dentro, con las manchas de ácido (M65) [prueba_armas.gd]
#   --muerto-pared      un gordo y un vecino mueren pegados a una pared: ni el cuerpo ni lo que sueltan se pintan encima [prueba_armas.gd]
#   --epicas            el truco de la Épica de cada familia: golpe de gracia, balas que atraviesan, estallido y
#                       racimo                                                             [prueba_armas.gd]
#   --aura              lo que se ve de la calidad del arma en la mano: la luz, las chispas y la estela del golpe y de la
#                       bala, con luz y a oscuras                                           [prueba_armas.gd]
#   --luz-verde         el halo de un arma Poco común se va al guardarla (antes se quedaba una mancha verde quieta en
#                       el suelo): foto en la sala de mantenimiento                         [prueba_armas.gd]
#   --combate           el «Combate nuevo» de la sala de pruebas (combate_nuevo.gd): combo, clic guardado, embestida,
#                       bolos y pared, apagado y encendido, y que al salir se quita       [prueba_armas.gd]
#   --tajos             el haz de color del golpe de cada arma cuerpo a cuerpo mejorada, que sigue el gesto de su
#                       dibujo, en 8 direcciones                                            [prueba_armas.gd]
#   --disuelto          los zombis que mueren con ácido se deshacen (disuelto.gd): uno normal, uno de tentáculos
#                       y uno que además arde (gana el fuego)                               [prueba_armas.gd]
#   --fogonazos         el fogonazo de pixelfx (fogonazo.gd) de la pistola, la MP5 y la escopeta en las 8 direcciones,
#                       su humo y una ráfaga de la MP5                                      [prueba_armas.gd]
#   --raton             el ratón en la partida: escondido (asistido), mirilla (libre), flecha en los menús [prueba_varias.gd]
#   --reventon-sangre   los zombis que mueren de un golpe fuerte revientan en sangre (M49)      [prueba_armas.gd]
#   --recoger-curar     el destello al recoger billetes (M53) y la curación de la médica (M56) [prueba_armas.gd]
#   --desfibrilador     Johnny cae con el talento Desfibrilador: las descargas y el latido (M55) [prueba_armas.gd]
#   --tentacular        la mutación Tentacular empuja a los zombis y le salen los tentáculos (M29) [prueba_armas.gd]
#   --llamada           la atraedora llama a los zombis: una onda amarilla en cada pitido (M52) [prueba_armas.gd]
#   --impactos          los golpes de los jefes: el pisotón al aterrizar y el golpe contra la pared (M58) [prueba_armas.gd]
#   --escarcha          la congeladora explota en escarcha y los zombis congelados también la sueltan (M51) [prueba_armas.gd]
#   --chispazos         la descarga salta de un zombi a otro: relámpagos y chispazos (M50)      [prueba_armas.gd]
#   --molotov           el molotov al romperse (el efecto de pixelfx, M48)                     [prueba_armas.gd]
#   --explosion         la explosión de pixelfx (granada, zombi explosivo): normal y pequeña   [prueba_armas.gd]
#   --mecha             el aviso del zombi explosivo (el de los jefes), en medio y cortado por una pared [prueba_armas.gd]
#   --cachos            el zombi explosivo revienta en cachos de carne que salen volando (cachos.gd)   [prueba_armas.gd]
#   --explosivo-pared   el zombi explosivo revienta pegado a un tabique: ni sus cachos ni su sangre ni su marca pasan al otro lado [prueba_armas.gd]
#   --explosivos-carga  cuánto tarda cada fotograma cuando revientan muchos explosivos a la vez; con --zombis N, cuántos (12) [prueba_armas.gd]
#   --explosivo-nuevo   el explosivo rehecho (20 nov, algo más alto que Johnny y con la cabeza agrandada): su tamaño, sus animaciones en 8 direcciones y abriendo la gabardina [prueba_armas.gd]
#   --gastro-objetivo   el vómito de Gastroenteritis no va a por el Glotón, Salas ni el gordo (no les quema) [prueba_armas.gd]
#   --vomito            los zombis bañados en vómito (Gastroenteritis), junto a uno con ácido   [prueba_armas.gd]
#   --johnny-ardiendo   Johnny ardiendo con el fuego de los zombis (su shader), con luz y a oscuras [prueba_armas.gd]
#   --oido-aliados      los disparos del policía despiertan a un zombi dormido cerca de él, y no a uno lejos (M43)
#                                                                                          [prueba_armas.gd]
#   --fogonazos-aliados el fogonazo de pixelfx del policía (pistola) y del militar (MP5) al disparar a un zombi
#                       [prueba_armas.gd]
#   --chispas           la chispa de pixelfx (chispa.gd) de las balas al dar a un zombi: desde 8 lados, cada color
#                       (normal, crítica, calidades) y la de los perdigones                [prueba_armas.gd]
#   --trazadora         la trazadora de las balas (bala.gd) en pleno vuelo: pistola de cada calidad, crítica, MP5 y
#                       escopeta, hacia la derecha y en diagonal                           [prueba_armas.gd]
#   --sensacion         que golpear se note: el parón de cada golpe (cada arma, al matar, el de gracia, explosiones,
#                       daño a Johnny; sin sumarse, el respiro y la pausa) y el tono de los sonidos [prueba_armas.gd]
#   --temblor           el ajuste «Temblor» de Opciones: el botón (Normal, Suave, No), que
#                       se guarda y que multiplica el temblor y el parón de los golpes          [prueba_armas.gd]
#   --musica            la música por capas: qué capas se oyen explorando, con zombis, en la horda y con el jefe,
#                       que van a la par y las de explorar el centro y la torre (va sin sonido: lo dice en la
#                       terminal)                                                             [prueba_armas.gd]
#   --skins             las skins: desbloqueo, taquilla, caras y lo que hace cada una        [prueba_skins.gd]
#   --skins-torre       las cinco skins de Torre Velaria: desbloqueo, taquilla, caras, Despido, linterna,
#                       munición, Copia de seguridad y la mutación al empezar                [prueba_skins.gd]
#   --taquilla-scroll   la lista de la taquilla sin cartas cortadas (M112): rueda, barra y cruceta, en
#                       todos los idiomas                                                   [prueba_skins.gd]
#   --inventario        la pantalla del inventario; luego, las vendas y el botiquín          [prueba_inventario.gd]
#   --inventario-mutaciones  las 4 casillas de las mutaciones encima de la mochila y su recuadro (ratón y mando) [prueba_inventario.gd]
#   --mochila           el inventario en la mochila (M100): cintas, papel y etiqueta de la llave, sin ella y con ella,
#                       en español, portugués y ruso                                     [prueba_inventario.gd]
#   --arrastrar         arrastrar con el ratón o el dedo en el inventario y en el baúl       [prueba_inventario.gd]
#   --baul              la pantalla del baúl: guardar, sacar y el baúl lleno                 [prueba_inventario.gd]
#   --baulpistola       dejar la pistola Normal en el baúl: Johnny sin arma a distancia (Q, HUD, banco) y sacarla [prueba_inventario.gd]
#   --baul-directo      Ctrl + clic en el baúl: la casilla pasa entera al otro lado sin pulsar el botón [prueba_inventario.gd]
#   --casillas-baul     lo que cabe en cada casilla del baúl: munición, curas, lanzables (Artificiero y calidad),
#                       sacar una casilla entera y un guardado viejo de 99 repartido   [prueba_inventario.gd]
#   --ordenar           el inventario y el baúl ordenables a mano (16 nov): arrastrar a un hueco o encima de otra cosa,
#                       «Mover» con el mando, lo nuevo al primer hueco y «Ordenar», en los dos   [prueba_inventario.gd]
#   --durabilidad       lo que duran las armas y los arrojables: la ficha, sacar del baúl, el aviso y lo que vuelve o se rompe al caer [prueba_inventario.gd]
#   --baulfregona       la fregona Normal en el baúl: sola no se guarda; con otra de repuesto, sí (M61) [prueba_inventario.gd]
#   --repuesto          dos armas de cada tipo: la de la mano y la de repuesto               [prueba_inventario.gd]
#   --tienda            la tienda de armas: sus secciones y que lo comprado va al baúl (con el baúl lleno, no se
#                       compra)                                                              [prueba_inventario.gd]
#   --piezas            las piezas de mejora: quién las suelta, la mochila, el baúl, «Piezas al baúl» y los 5 objetos
#                       quitados                                                       [prueba_inventario.gd]
#   --objetos           qué objetos salen al azar en cada sitio de los dos edificios, y el baúl con las piezas [prueba_larga.gd]
#   --tele-detras       la tele del salón se usa por delante, por detrás y por los lados, pero no desde el otro lado de la pared [prueba_larga.gd]
#   --noticias          la tele del salón con la noticia (se enciende al limpiar, se usa con el clic) y VIDEOS.EXE con su reproductor [prueba_larga.gd]
#   --voz-reportera     la voz de 8 bits de la reportera (M93): saca capturas/voz-reportera.wav para escucharla y cuenta
#                       cuándo empieza y se calla (al acabar cada subtítulo, con el clic y en la pausa)  [prueba_larga.gd]
#   --dosier-plantas    en qué plantas sale cada página del dosier (la 5, tras completar el edificio) y la tele que pone
#                       seguidas las noticias que faltan                                [prueba_larga.gd]
#   --coleccion         el programa Colecciones del ordenador (los sujetos): las pestañas, las páginas, la ficha
#                       grande bajo el foco, las interrogaciones de los que faltan y los matados de cada zombi      [prueba_larga.gd]
#   --novedades         los avisos de lo nuevo: el «!» de la mesa del ordenador, de la taquilla y de los iconos, y el
#                       grito grande de los logros y las skins                         [prueba_larga.gd]
#   --avisos-ordenador  los «!» de los iconos de ConserjeOS se quitan al mirar o cobrar lo nuevo, sin apagar [prueba_larga.gd]
#   --ordenador-arriba  cada programa del ordenador recién abierto empieza arriba y, al subir un talento, se queda
#                       donde estaba, también con clics de verdad                             [prueba_larga.gd]
#   --ataque-andando    cada arma atacando mientras Johnny anda (las de golpe, hacia los cuatro lados): fotos del golpe o el disparo y de después, recortadas alrededor de Johnny (las piernas, las marcas) [prueba_larga.gd]
#   --mirilla-mando     con el mando: stick suelto, sin mirilla y RT hacia donde mira; stick empujado, mirilla que lo sigue (y escondida con ratón, asistido, pausa) [prueba_larga.gd]
#   --ordenador-b       el botón B del mando en el ordenador de la sala: cierra el programa y luego apaga el ordenador [prueba_larga.gd]
#   --ordenador-teclado con el teclado o el mando se llega a todas las tarjetas de cada programa [prueba_larga.gd]
#   --ordenador-iconos  los iconos del escritorio del ordenador con el ratón encima: el dibujo y el rótulo, dentro del
#                       marco de madera (fotos captura-ordenador-icono-*.png, ampliadas)       [prueba_larga.gd]
#   --arbol-talentos    la ficha del árbol de talentos del ordenador con el ratón (sale al pasar por encima), el
#                       mando (sigue a la marca) y el dedo (el primer toque la enseña, el segundo compra) [prueba_larga.gd]
#   --cartera-tienda    la tienda de armas enseña lo ahorrado más lo de la partida y compra gastando primero lo de la
#                       partida (y lo quita de la foto de la partida a medias)              [prueba_larga.gd]
#   --pausa-foco        perder el foco abre el menú de pausa (nunca con otra pantalla abierta)  [prueba_larga.gd]
#   --tienda-armas      la tienda de armas del ordenador: la ficha explica la tienda al abrir y sigue al ratón, al
#                       mando y al dedo; se compra con «Comprar», con A y con dos toques     [prueba_larga.gd]
#   --muertos-dosier    (con --edificio X) los muertos que llevan las páginas del dosier de ese edificio, en fila sobre
#                       un fondo liso: todos con bata (M86)                                [prueba_varias.gd]
#   --historia          todos los textos de la historia: cada página del dosier en su hoja y cada noticia en la
#                       tele, trozo a trozo, para ver si caben                         [prueba_larga.gd]
#   --historia-torre    la historia de Torre Velaria: las cinco hojas, el Dosier con páginas arrancadas (dónde
#                       buscarlas), las cinco noticias delante de la torre (y si caben en ruso y chino) y el
#                       relato del final                                                 [prueba_larga.gd]
#   --calidades         las calidades de las armas y los arrojables: lo que dan, una de cada arma, el baúl, caer y
#                       completar el edificio                                          [prueba_inventario.gd]
#   --banco-mejorar     el banco de trabajo: subir de calidad armas y arrojables (los que lleva y los del baúl)
#                       gastando piezas                                                [prueba_inventario.gd]
#   --municion          la munición por tipos y los arrojables (3 a mano; sin repuesto desde el 13 nov) [prueba_inventario.gd]
#   --tirar-lanzables   los lanzables se tiran al suelo desde el inventario (uno y el montón entero) y se recogen
#                       con su calidad y sus partidas                                      [prueba_inventario.gd]
#   --dibujos-armas     los dibujos de la tienda de armas en todos los sitios donde sale un arma: HUD, suelo, móvil,
#                       pausa, inventario, baúl y banco (el premio de la joyería, con --joyeria) [prueba_inventario.gd]
#   --montones          los arrojables en montones de 2: el de la mano lleno, la mano llena, dos o tres montones del
#                       mismo a mano (16 nov: F, arrastrarlos a otro hueco, juntarlos, sacarlos del baúl), al acabarse uno, el
#                       baúl (juntos, de 2 en 2), completar el edificio y una partida guardada con montones de
#                       repuesto (13 nov: todos al baúl)                                [prueba_inventario.gd]
#   --infinito          el HUD con la ayuda de balas infinitas (el «∞» dibujado a mano)    [prueba_inventario.gd]
#   --municion-suelo    la munición, un molotov y una granada en el suelo (con luz y a oscuras), la caja según el arma y un
#                       molotov en vuelo                                                   [prueba_inventario.gd]
#   --municion-zombi    la munición que suelta un durmiente: solo la de las armas que lleva (la mano y el repuesto;
#                       las especiales, su gasolina, bidón o batería; solo cuerpo a cuerpo, nada) [prueba_inventario.gd]
#   --botin             lo que suelta un durmiente (15 nov): un billete (80 %) o munición (20 %; y llena la barra del mutágeno;
#                       sin arma de fuego, el billete); con la skin del doctor Salas, a veces otra cosa; nunca
#                       lanzables ni objetos                                                 [prueba_inventario.gd]
#   --fregona-mejorada  la fregona mejorada (15 nov): empieza con ella, gasta una por partida, no se queda en el baúl
#                       y, al romperse, el cartel del final lo dice y vuelve la Normal       [prueba_inventario.gd]
#   --mutageno          la barra del mutágeno (19 nov): lo que llena cada zombi, al 100 % da uno (y su destello), va en
#                       la partida guardada y sale en el inventario, debajo de los dólares  [prueba_inventario.gd]
#   --atraedora         la atraedora (dinamita con despertador) y la congeladora (extintor con temporizador) en vuelo,
#                       en el HUD y en el inventario                                       [prueba_inventario.gd]
#   --fotos-tiendas, --fotos-luz, --fotos-ayudas, --fotos-supervivientes   fotos para mirar (--fotos-tiendas con
#                       --edificio centro: el charco con corriente de Electrónica, también sin el destello: captura-peligro-agua-quieta.png)  [prueba_fotos.gd]
#   --linterna          la linterna de pecho de Johnny a oscuras, mirando en 5 direcciones   [prueba_fotos.gd]
#   --grito             (con --edificio centro) el grito de la dependienta, «¡¡¡AAAHHH!!!», su furia (18 nov) y su tutorial [prueba_fotos.gd]
#   --sala              la sala de mantenimiento: sus tres estancias y sus muebles (se abren con
#                       E, no al arrimarse; en el móvil, con «Abrir»)               [prueba_sitios.gd]
#   --exposicion        la Exposición: que estén todos los enemigos del bestiario y quepan (fotos de cada fila) [prueba_sitios.gd]
#   --regalo            Johnny empieza solo con la fregona y sin lanzables y no sale de la sala sin el regalo de
#                       bienvenida (la pistola, un molotov, una granada y una atraedora): el «!» de ARMAS.EXE, el
#                       tutorial de la tienda, «¡COMPRA UN ARMA!», los «!» del regalo, «Regalo de bienvenida», cogerlo
#                       gratis (al baúl, con el tutorial de los lanzables), que luego cuesta lo de siempre, el «!» del
#                       baúl y sacarlo de allí (con «Cambiar de arma»)                       [prueba_sitios.gd]
#   --marcas-sala       en la primera partida, los «!» de la sala de mantenimiento (taquilla, ordenador, banco, baúl y
#                       puerta de los trasteros): no se sale al pasillo hasta quitarlos, cada mueble con su tutorial,
#                       el de los trasteros al entrar y, al final, la flecha de la guía     [prueba_sitios.gd]
#   --clic-mueble       delante del baúl de la sala: un clic lejos o encima no lo abre (Johnny ataca), y E sí
#                                                                                    [prueba_sitios.gd]
#   --armarito-clic     el armarito del baño: el clic encima no lo abre (Johnny ataca), E sí
#                       y el tutorial de las curas sale la primera vez que se abre            [prueba_sitios.gd]
#   --muebles-materiales  el armario, la mesilla, el escritorio y la librería se abren con E y sueltan un material (o
#                       «Vacío»), una sola vez, y el tutorial de los materiales al cogerlo  [prueba_sitios.gd]
#   --muebles-familias  los muebles solo dan materiales de las familias de las armas que lleva Johnny (cuerpo a cuerpo, a
#                       distancia, especial y lanzables: partida.familias_que_lleva)       [prueba_sitios.gd]
#   --cama              (F23) el dormitorio de matrimonio, con la puerta del piso abajo y arriba: el choque de la cama y
#                       de las mesillas, del tamaño de su dibujo (mejor con --debug-collisions)  [prueba_sitios.gd]
#   --mueble-puerta     (F25) delante de un mueble y de una puerta a la vez, la E es para el mueble; tocando la puerta,
#                       para la puerta                                                    [prueba_sitios.gd]
#   --contorno-mueble   el contorno amarillo de los muebles de la sala: solo con Johnny delante (ya no con el ratón
#                       encima)                                        [prueba_sitios.gd]
#   --ascensor          el ascensor arreglado: bajar a la sala y volver                      [prueba_sitios.gd]
#   --viviendas         las viviendas de los rescatados                                      [prueba_sitios.gd]
#   --comida            (M124) la nevera y la encimera dan la comida favorita de los de los trasteros, su tutorial, y en
#                       los trasteros, con E y «Dar de comer»: sin ella, apagado; con ella (mochila o baúl), te acompaña [prueba_sitios.gd]
#   --charla            (17 nov) en los trasteros: el contorno amarillo del vecino con Johnny delante y, con la E, la
#                       ventana de su vida (su comida en amarillo, «Seguir» y «Dar de comer»; captura-charla-*.png) [prueba_sitios.gd]
#   --atasco-johnny     la salida de emergencia de Johnny: metido en un mueble y queriendo andar, sale al hueco libre
#                       más cercano; empujando una pared, no se mueve                    [prueba_sitios.gd]
#   --muebles-paso      muchas plantas de los tres edificios: ningún mueble tapa una puerta ni deja suelo al que no se
#                       llega (Muebles.repasar; --semillas N, 12 si no se dice)         [prueba_sitios.gd]
#   --pasillo           el pasillo de las 4 plantas con ascensor: su cartel, sin muebles, y el nombre de la planta y de sus
#                       puertas en el idioma de la prueba (con --lang en, un número más que en español)   [prueba_sitios.gd]
#   --cartel-sala       la puerta de acero de la sala de mantenimiento en el pasillo de la planta baja y su cartel, en
#                       español, inglés, francés, ruso y chino                               [prueba_sitios.gd]
#   --pasillo-baja      M95: el pasillo de la planta baja con su alfombra, la manguera, el extintor y los cuadros, en tres
#                       fotos, y el de la 2ª planta con la misma alfombra (M99); y qué cuadros lleva cada planta
#                       (distintos, 4 en la baja y 5 en las demás), y el extintor bajo el EXIT de cada planta (M94;
#                       la foto, con --salida)                                             [prueba_sitios.gd]
#   --llegada           por dónde se llega a cada planta: el portal a la izquierda, las demás (y la azotea) por la derecha [prueba_sitios.gd]
#   --llegada           (con --edificio torre) la primera llegada a Torre Velaria (llegada_torre.gd): la cinemática en la
#                       azotea (el helicóptero se posa, la escolta, la media luna, hacia la escalera) y el evento de la
#                       Planta 14 (alarma, horda, las élites disparando, la llave y las armas, Johnny suelto y la tarjeta al
#                       final), con fotos captura-llegada-*.png                               [prueba_varias.gd]
#   --llegada --abandonar  (con --edificio torre) abandonar la partida en plena cinemática de la llegada a la torre: sin
#                       errores (antes se paraba en negro: partida.gd, ir_al_menu)            [prueba_varias.gd]
#   --portal            el felpudo de rejilla metálica del portal, delante de la puerta de la calle [prueba_sitios.gd]
#   --salida            la salida de incendios del fondo del pasillo (escaleras): cerrada y, al caer la jefa, abierta [prueba_sitios.gd]
#   --piso              el piso de los apartamentos (siempre el mismo): puerta abajo y arriba, y su pasillo con las
#                       manchas de sangre sueltas (L36), y sus baños con las toallas (M96)  [prueba_sitios.gd]
#   --piso-cazador      el piso del cazador: puerta abajo y arriba, sus cinco estancias y sus muebles [prueba_sitios.gd]
#   --zombis-sala       cuántos zombis hay en cada habitación de los apartamentos (y de cada tipo), y que no se amontonen [prueba_sitios.gd]
#   --durmientes-planta cuántos durmientes trae cada planta de cada edificio y la partida entera (el mutágeno que da) [prueba_sitios.gd]
#   --tiendas-fijas     (con --edificio centro; --tipo X, solo esa) las tiendas fijas (M77), con la puerta abajo y
#                       arriba: su plano con letras, sus muebles, el aseo de empleados y la tienda entera (también con la luz del juego, -luz) [prueba_sitios.gd]
#   --laberinto         (con --edificio centro) la electrónica inundada (27 nov): el camino seco llega a la sala de juegos (y al
#                       almacén no), ningún mueble lo tapa, el agua se pisa donde se ve y lo que tarda en montarse; la puerta del almacén,
#                       atascada hasta cortar la luz; fotos  [prueba_sitios.gd]
#   --rodear-muebles    (con --edificio centro; --tipo X, otra tienda: ropa si no) que los muebles sueltos de la sala de venta,
#                       normal e inversa, se rodean y no hay rincones encerrados entre ellos (con el cuerpo de Johnny) [prueba_sitios.gd]
#                       (--uso X, los de otra sala de la tienda: --uso rebotica, el laboratorio de la farmacia)
#   --dependientas      (con --edificio centro) en 200 plantas, que cada tienda de ropa tiene justo una dependienta [prueba_sitios.gd]
#   --puerta-dependienta (con --edificio centro; --tipo X, otra tienda: ropa si no) la dependienta (112 px) delante de
#                       cada puerta de frente de la tienda y dentro del hueco, con Johnny al lado: si cabe [prueba_sitios.gd]
#   --torre             (con --edificio torre) Torre Velaria, de arriba abajo: sus plantas (14, 13, 12, 11 y
#                       10), sus salas (el jefe, una Sala de especímenes y las demás puertas cerradas) y las puertas
#                       con la tarjeta de nivel 1 y sin ella, con fotos (captura-torre-pasillo.png y
#                       captura-torre-sin-tarjeta.png)                                       [prueba_sitios.gd]
#   --especimenes       (con --edificio torre; --arriba, con la puerta arriba) la Sala de especímenes: la escena del científico de
#                       Velaria y los ocho tanques de mutágeno, jugada entera con Johnny quieto, con fotos de cada momento [prueba_sitios.gd]
#   --departamentos     (con --edificio torre; --tipo X, solo ese) los pasillos de la torre, con sus puertas cerradas (su
#                       cartel, el del HUD y empujar una), y sus salas, con la puerta abajo y arriba, sin zombis: sus
#                       muebles y una foto de cada (y del laboratorio, de cada estancia; con --abiertas,
#                       con todas sus puertas de dentro abiertas)                          [prueba_sitios.gd]
#   --invernadero       (con --edificio torre) el invernadero, entrando como desde F9 (siempre con la puerta abajo): quién hay en
#                       cada estancia, con fotos de la entrada y de la nave de cultivo      [prueba_sitios.gd]
#   --morgue-evento     (con --edificio torre) el evento de la morgue entero, con la puerta abajo y arriba: la puerta cerrada y sus frases,
#                       los nomuertos, que se levantan, las pistas y el suelo que los quema [prueba_sitios.gd]
#   --morgue            (con --edificio torre) la morgue, entrando como desde F9, con la puerta abajo y arriba: quién hay en cada
#                       estancia (solo secretarias y forenses), con una foto de cada una y la planta entera [prueba_sitios.gd]
#   --dormitorios       (con --edificio torre) lo mismo, en los dormitorios de ensayo (solo sujetos de pruebas) [prueba_sitios.gd]
#   --quirofano         (con --edificio torre) lo mismo, en el quirófano (forenses y sujetos de pruebas) [prueba_sitios.gd]
#   --vertedero         (con --edificio torre) la zona de residuos: la masa de mutágeno que se divide, el rescate de la limpiadora y su
#                       lejía; con --lado abajo o arriba, solo esa mitad [prueba_sitios.gd]
#   --servidores        (con --edificio torre; --lado abajo o arriba, solo esa mitad) el rescate del informático joven en la sala de servidores, con la puerta abajo y arriba: la
#                       tropa, el comunicador, el gas, que mutan, se une y su dron, con fotos (hackeo.gd) [prueba_sitios.gd]
#   --planta-madre      (con --edificio torre) la planta madre del invernadero y cómo se marchita, con fotos; y que el
#                       invernadero nunca sale del revés; y su pelea: balas, fuego, inmune, ácido y muerte [prueba_sitios.gd]
#   --ducha             (con --edificio torre) la ducha de aire del laboratorio, con la puerta abajo y arriba: Johnny la cruza,
#                       limpia, se cierra sola y un zombi la abre, con fotos                 [prueba_sitios.gd]
#   --despacho          (con --edificio torre --jefe directora) la directora de Recursos Humanos en su despacho: el sello
#                       (despedido: sin arma de fuego), la lluvia de cajas, la evaluación (mitad de daño), enfadada (tres
#                       sellos) y su muerte, con fotos                                      [prueba_jefes.gd]
#   --datos             (con --edificio torre --jefe informatico) el informático en su Centro de datos: los teclados,
#                       el cortocircuito (franjas), el apagón (con las lucecitas de los armarios), enfadado (se
#                       reinicia junto a otro armario) y su muerte, con fotos                [prueba_jefes.gd]
#   --plato             (con --edificio torre --jefe presentador) el presentador en su Plató: el público sentado, el
#                       grito al micrófono (empuja), los focos (ciegan si los miras), el confeti, enfadado (el público
#                       se levanta) y su muerte, con fotos                                  [prueba_jefes.gd]
#   --fotocopias        (con --edificio torre --jefe becario) el becario en su Sala de fotocopias: las copias (sin
#                       sombra; el de verdad se refleja en la máquina), el carrito del correo, el café que resbala,
#                       enfadado (más copias, que pegan) y su muerte (las copias se deshacen), con fotos [prueba_jefes.gd]
#   --laboratorio       (con --edificio torre) la planta 10, el laboratorio (parte 6): la cabina de la presidenta, un
#                       láser, las cápsulas, el gas, la cabina rota y la puerta del helipuerto, con fotos [prueba_jefes.gd]
#   --sujeto            (con --edificio torre --jefe sujeto_1) el Sujeto 1, el jefe final de la torre (parte 6): el
#                       fregonazo, los cubos de agua, rodar, partirse en dos, una mitad enfadada y la puerta del
#                       helipuerto al caer las dos, con fotos                              [prueba_jefes.gd]
#   --sujetos-nuevos    el «!» de un enemigo nuevo en Sujetos (icono, pestaña y casilla): no se quita al abrir, sí al
#                       hacer clic en él                                                    [prueba_varias.gd]
#   --pasillo-sos       el superviviente encerrado: en el pasillo, solo el «!» de su puerta y el del minimapa; y en el
#                       minimapa, lo que te dejas en cada apartamento (llave, dosier, tele, carita)  [prueba_varias.gd]
#   --minimapa-cosas    el minimapa dentro de un apartamento (M111): la tele, la página del dosier y la llave en su
#                       habitación, en fila, y que se van al cogerlas; el «!» y la carita del superviviente [prueba_varias.gd]
#   --frases            los avisos de Johnny encima de su cabeza (la puerta del jefe, el ascensor, la salida de
#                       incendios, «¡SE HA ATASCADO!») y lo que dice el superviviente al entrar en su baño y al unirse
#                                                                                         [prueba_varias.gd]
#   --eventos-planta    en 200 plantas, que nunca coincidan dos eventos (superviviente, tele, científico) en un mismo
#                       apartamento                                                       [prueba_sitios.gd]
#   --escondites        (con --edificio centro) en qué tienda y sala se esconde el superviviente sin su tienda (M81)
#                                                                                         [prueba_sitios.gd]
#   --galeria           (con --edificio centro) la galería de las cuatro primeras plantas, entera, con sus muebles
#                       puestos a mano (M77)                                                  [prueba_sitios.gd]
#   --puerta-super      (con --edificio centro) la puerta automática del súper de la galería, de cerca: cerrada con
#                       llave, sin abrirse, abriéndose y cerrándose (17 nov); con una tienda detrás (--puerta-super
#                       farmacia), la de esa tienda (Planta.PUERTA_AUTOMATICA), y los neones de dentro de sus
#                       escaparates si los lleva (mapa.ESCAPARATES_NEON)                        [prueba_sitios.gd]
#   --tienda-cerca      (con --edificio centro) Johnny delante de cada puerta de tienda de la pared de abajo de la
#                       galería: dice qué tienda es encima de la cabeza (Tienda.CON_ARTICULO)   [prueba_sitios.gd]
#   --zombis-tienda     (con --edificio centro) cuántos zombis hay en cada tienda y en cada sala   [prueba_sitios.gd]
#   --dificultad        lo que cambia de una planta a otra (M72): vida y zarpazo de los zombis, vida de la portera y los
#                       botiquines y vendas de los armaritos (M12: un armarito por apartamento); solo números [prueba_sitios.gd]
#   --minimapa          el minimapa: dentro de la sala de mantenimiento, en el pasillo (todos los pisos iguales), en un
#                       piso al entrar y tras pasar a otra habitación, con las cámaras del técnico y en el jefe [prueba_sitios.gd]
#   --minimapa-hud      el minimapa abajo en el medio (M104): alineado con la barra de vida, a 960 de ancho con curas y
#                       lanzables, y en el móvil arriba, bajo la vida (M114); dice si pisa algo  [prueba_sitios.gd]
#   --franja-hud        la franja del HUD del ordenador (19 nov): en un apartamento con zombis, a 960 de ancho, Johnny en
#                       medio de lo que se ve del juego, y con escudo todo dentro de la franja; y en el móvil, sin franja
#                       [prueba_sitios.gd]
#   --hud-movil         el HUD del móvil (M114): la vida y el minimapa arriba a la izquierda, sin casillas repetidas, en
#                       los dos modos de atacar, a 960 de ancho y con la barra de un jefe; dice si algo pisa algo [prueba_sitios.gd]
#   --volver            salir de un sitio y volver lo deja como estaba: un piso a medias, ya limpio, el pasillo, el jefe,
#                       el superviviente, los eventos, la sala de pruebas y lo que ocupa una planta entera; con
#                       --edificio centro --joyeria, también el guardia y la joyería         [prueba_sitios.gd]
#   --noticias-torre    (con --edificio torre) las noticias en los ordenadores de la torre (31 dic): cada planta tiene uno y, en cada sala
#                       y con la puerta arriba y abajo, se enciende, se usa y se abre la noticia, con fotos   [prueba_sitios.gd]
#   --volver-torre      (con --edificio torre) lo mismo con cada sala de Torre Velaria, ya limpia, y con el invernadero: sus muebles,
#                       charcos, luces y la planta madre siguen como estaban (21 dic)          [prueba_sitios.gd]
#   --puertas           las puertas de dentro de los pisos (con --edificio centro, de las tiendas) y de la sala de
#                       mantenimiento: cerradas, Johnny y un zombi las abren, Johnny las cierra a mano (como el
#                       baúl) y las vuelve a abrir, y siguen abiertas; delante de una, J, el clic, RT y el
#                       joystick del móvil siguen atacando (J y el clic, además, la abren o cierran) [prueba_sitios.gd]
#   --puerta-aliado     un acompañante se queda al otro lado de una puerta cerrada a mano por Johnny y la abre él para
#                       llegar a Johnny (con la médica del mismo lado que Johnny, no)           [prueba_sitios.gd]
#   --atasco-puertas    varios zombis de cada tipo (--zombis N, 18) salen a la vez por una misma puerta de un piso, sin
#                       ver a Johnny y viéndole: que pasen todos y sin parones              [prueba_sitios.gd]
#   --congelados        los zombis de los apartamentos de varias plantas (--plantas N, 4), despiertos, con Johnny
#                       cambiando de habitación: que ninguno se quede quieto lejos de él     [prueba_sitios.gd]
#   --vueltas           F24: Johnny entra en cada habitación con durmientes de varias plantas (--plantas N, 4):
#                       que ninguno se quede dando vueltas sobre sí mismo sin ir a por él    [prueba_sitios.gd]
#   --cocinas           con alguien en los trasteros, al limpiar un piso sale la ventana «Las cocinas» [prueba_sitios.gd]
#   --cientifico-durmientes  en 8 plantas de cada edificio: el científico muerto en el medio de su habitación y los
#                       durmientes de más con la mejora 2 del VD-7 (+40 %)                [prueba_sitios.gd]
#   --cartel            L41: lo que pone arriba en el pasillo y en cada puerta de las plantas 1 y 2 (con --edificio centro:
#                       el nombre de la tienda; torre: «Oficina N», de izquierda a derecha)   [prueba_sitios.gd]
#   --guardia           (con --edificio centro) el guardia de la llave maestra: de cerca, su rugido (una vez, «¡¡¡GRRR!!!»
#                       en rojo), sus guardias (4 + 2 por planta, hombre o mujer al azar), la persecución y lo que
#                       sueltan  [prueba_sitios.gd]
#   --joyeria           (con --edificio centro) la cámara acorazada de la joyería: la alarma tras tres fallos en la
#                       rueda, el premio y el guardia, que solo suelta la maestra            [prueba_sitios.gd]
#   --rueda             (con --edificio centro) la rueda de combinación de la cámara, en la normal y en la inversa:
#                       girar, el clic, un acierto, un fallo, salir y volver, abrir y la alarma   [prueba_sitios.gd]
#   --maestra           (con --edificio centro) la llave maestra del guardia: las puertas del pasillo cerradas (y su
#                       frase), la llave en el suelo, al cogerla todas abiertas, el mapa antes y después (candados,
#                       calavera y casco), «Maestra» en el inventario y, en la planta de arriba, sin ella; y los
#                       bancos de la galería: Johnny a su lado y que no se atraviesan          [prueba_sitios.gd]
#   --tiendas           (con --edificio centro) cada tienda de las cuatro primeras plantas, entera, también la del
#                       minijefe                                                           [prueba_sitios.gd]
#   --acustica          cómo suena la pistola en cada habitación de la planta baja y en la azotea: seca, con eco o
#                       con un rebote corto (con --edificio centro, en las tiendas)          [prueba_sitios.gd]
#   --alerta N          la mejora N del compuesto VD-7 (1 a 5, M121): la vida, la velocidad, el ataque y el daño de
#                       un durmiente y dos jefes, con ella y sin ella; y el cartel del final  [prueba_varias.gd]
#   --llave             la llave de la jefa en el suelo, con su luz blanca, con y sin ella, y al lado una página del
#                       dosier con el mismo resplandor                                      [prueba_varias.gd]
#   --curas             las vendas y el botiquín: casillas del HUD, teclas 1 y 2, el tercio que devuelve el botiquín, la
#                       velocidad por tercios, baúl, el armarito del baño y la mitad de los dólares al caer [prueba_inventario.gd]
#   --guiado --tercios  en la primera partida, al perder el primer tercio sale la ventana de los tercios (M35)
#                                                                                          [prueba_varias.gd]
#   --tutorial          los tutoriales: la ventana, la cola, el de las curas al coger un botiquín, la lista desde la pausa, el del
#                       baúl antes del baúl y el botón «Tutoriales: No»                         [prueba_varias.gd]
#   --tutorial-mutageno el primer mutágeno que coge Johnny trae su tutorial (15 nov)     [prueba_varias.gd]
#   --tutorial-rescate  al entrar donde está el superviviente, la ventana de su rescate, y en el pasillo de su planta,
#                       la de los supervivientes (con --edificio centro o torre, los de allí; 16 nov) [prueba_varias.gd]
#   --tutoriales-alto   la ventana de cada tutorial, una a una: que la más alta quepa en la pantalla (con --lang, en
#                       otro idioma)                                                    [prueba_varias.gd]
#   --tutoriales-torre  (con --edificio torre) el tutorial «Torre Velaria» (el código). (El de «Peligros de la torre», dormido
#                       desde el 9 dic con el viento, las cámaras y el gas de los departamentos) [prueba_varias.gd]
#   --relato            los textos de la historia sobre negro: la introducción, los dos finales, cómo se pasan y se
#                       saltan, el cartel del final y que quedan apuntados (mirarlos también con --lang ru y
#                       --lang zh_CN, por si se sale alguna línea)                           [prueba_varias.gd]
#   --mando             A confirma y B vuelve en los menús, con botones del mando de verdad: el menú principal, la pausa,
#                       Opciones, un tutorial, el inventario, la taquilla, el ordenador, una página, el panel de pruebas
#                       y el cartel del final; que A siga esquivando (project.godot pone A en ui_accept y B en ui_cancel)
#                                                                  [prueba_varias.gd, pruebas/prueba_mando.gd]
#   --apuntar-mando     el stick derecho del mando solo apunta (no ataca): RT ataca, hacia donde se apuntó, también
#                       delante de una puerta (que se abre con B); el joystick del móvil sí ataca [prueba_varias.gd]
#   --mandoweb          solo en la web (py tools/medir_web.py 40 --captura --mandoweb): un mando que el navegador no
#                       reconoce; su L2 lanza y ya no abre la pausa (M73)               [pruebas/prueba_mando.gd]
#   --formas            que las formas de formas.gd (disco, arco, polígono, polilínea) salgan como las de CanvasItem: dos
#                       fotos y su diferencia píxel a píxel                                  [prueba_varias.gd]
#   --dibujos           lo que cuesta cada tipo de dibujo (rectángulos, círculos, abanicos y anillos de primitivas) según cuántos por
#                       fotograma, con las llamadas, los triángulos y si la página estaba a la vista; en la web, 200
#                       círculos tardan 1 s y 12 800 rectángulos, 17 ms (docs/WEB.md)        [prueba_varias.gd, pruebas/dibujos.gd]
#   --lentos            (con cualquier otra) avisa de cada fotograma que tarda más de 60 ms, con cuántos dibujos llevaba, y da
#                       un resumen al acabar: para cazar en la web lo que la atasca (docs/WEB.md) [pruebas/lentos.gd]
#   --rendimiento       cuánto tarda cada fotograma durante el latigazo del Glotón (3 y 6 lenguas); en la web, el atasco
#                       de los draw_circle (docs/WEB.md)                                       [prueba_varias.gd]
#   --horda-grande      cuánto cuesta una horda de 50, 100, 150 y 200 zombis (el fotograma, el proceso y la física), y
#                       con 150 sin esquivarse, quietos, sin dibujar y sin sombra; --zombis N, solo con N. Mejor con --disable-vsync delante [prueba_varias.gd]
#   --registro          el registro de errores (registro.gd): la cabecera, la planta, un aviso contado, copiarlo, el
#                       godot.log, y que en Opciones → General ya está «Contáctanos» en su lugar [prueba_varias.gd]
#   --contacto          «Contáctanos» de Opciones → General (contacto.gd): escribir, el máximo, que solo va el texto
#                       y el envío, que no sale del ordenador; con --contacto-url URL, sí, a esa
#                       dirección (un servidor de prueba)                                     [prueba_varias.gd]
#   --brillo            el «Brillo» de Opciones → Pantalla: la barra (de 0 a 100 de 5 en 5, en la mitad al empezar,
#                       moverla y flechas), que se guarda, y lo clara que sale la pantalla a 0, 50 y 100 (fotos) [prueba_varias.gd]
#   --volumen           el «Volumen» de Opciones → Audio: la barra (de 0 a 100, a 100 al empezar), que se guarda y cambia
#                       el volumen; a 0, Música y Sonido en No; al subirlo a 10, los dos en Sí (fotos) [prueba_varias.gd]
#   --pantalla          la pantalla completa del ordenador: F11 y Alt+Intro la ponen y la quitan, se guarda, y Esc abre
#                       y cierra la pausa sin quitarla (la web es cosa del navegador: ver pantalla.gd) [prueba_varias.gd]
#   --escala            que la imagen llene la ventana: la escala de cada pantalla y al cambiar de tamaño [prueba_varias.gd]
#   --camara-abajo      Johnny anda por el medio y por el borde de abajo de un piso: cuánto se mueve la imagen en cada
#                       fotograma (si va a tirones, vibra); con --deck, a la escala de verdad  [prueba_varias.gd]
#   --guiado            el tutorial disimulado de la primera partida: la ventana «Cómo se juega» (sin atacar) del principio
#                       (foto captura-guiado-ventana-<idioma>; mirarla con --lang ru y --lang zh_CN), las de la primera
#                       pelea en orden (Atacar, Lanzables, Cambiar de arma, Munición y recarga, Vendas: fotos
#                       captura-guiado-ventana-<id>; sin letreros encima de Johnny, M109), el latido del HUD tras cada
#                       una (captura-guiado-latido-armas y -balas), la flecha del suelo, el apartamento fácil y la
#                       llavecita del zombi de la llave                                       [prueba_varias.gd]
#   --guiado --sin-hacer  la guía con un jugador que no hace lo que le piden: la casilla que late se cansa, «Jefes» sale
#                       con la guía y lo ya enseñado no se repite en la partida siguiente, tras morir (F18) [prueba_varias.gd]
#   --idioma            solo el menú, Opciones (4 pestañas, la lista de idiomas, Contáctanos y las licencias), el cambio de
#                       idioma en caliente y «Elige edificio»; con
#                       --alerta 3 --reto, con su alerta y su reto             [prueba_idioma.gd; lo lanza menu_principal.gd]
#   --ingles            (con cualquier prueba) el juego en inglés; al cerrar, cuenta los textos sin traducir [idioma.gd]
#   --lang X            lo mismo con otro idioma: pt_BR, de, fr, ru o zh_CN (--ingles es --lang en)       [idioma.gd]
#   --deck              (con cualquier prueba) como en la Steam Deck: ventana de 1280×800 y la escala del juego de verdad
#                       (×1,25), no la entera de las pruebas; para ver si todo cabe y se lee   [pantalla.gd]
#   --letras            si cada letra de las traducciones la tiene alguna fuente (el cirílico, el chino...) y cuánto mide
#                       una línea con cada una                                                [prueba_letras.gd]
#   --medidas           los textos cortos que en cada idioma salen más anchos que en español (se pasan de su caja); con
#                       --todo, todos y no solo los 25 peores                                  [prueba_letras.gd]
#   --tildes            una foto ampliada por idioma (captura-tildes-<idioma>.png) con las tildes, ñ, ü, ¿ y ¡: que ninguna
#                       salga al revés ni cambiada                                             [prueba_letras.gd]
#   --suavidad          Johnny anda 2 s y cuenta cuánto se mueven él y el suelo en cada fotograma (los tirones) [prueba_varias.gd]
#   --hud               las armas y los lanzables en la esquina del HUD: quietos, al cambiar (Q y F), el modo de
#                       atacar con la ayuda Disparo asistido, en el móvil y la vida        [prueba_varias.gd]
#   --hudmando          las teclas pegadas a las casillas del HUD (cambiar de arma y de lanzable, las curas): con el
#                       teclado, las suyas; tocando el mando, los dibujos de sus botones (M44)  [prueba_varias.gd]
#   --mutaciones        solo el recuadro de las mutaciones: foto, elegir una, ver lo que cambia y el efecto (M54) [prueba_larga.gd]
#                       y la foto con las dos explicaciones más largas (captura-mutacion-larga.png)
#   --pausa             solo la pausa (sus números y las armas) y el cartel del final                [prueba_larga.gd]
#   --derrota           el cartel de derrota: quién te ha pillado (un zombi, explosiones, el fuego), lo conseguido en
#                       la partida y «Menú principal», su único botón; y por el fuego, por un jefe y ganando [prueba_varias.gd]
#   --despertar         tras una derrota (M31): la partida empieza en negro, Johnny tumbado en la sala de mantenimiento,
#                       se levanta y dice su frase                                            [prueba_varias.gd]
#   --morir             Johnny se muere y se cae de espaldas, antes del cartel de derrota       [prueba_varias.gd]
#   --continuar         la partida a medias: se guarda al subir a la 1ª planta, el menú enseña «Continuar partida» y,
#                       al continuarla, la planta y lo que se llevaba son iguales (y la sala de mantenimiento y las
#                       viviendas de la baja); fotos de la pantalla de carga y de la entrada  [prueba_varias.gd]
#   --cargando          partida nueva desde el menú (y tras abandonar): «Cargando…» y la entrada suave desde negro,
#                       como al continuar; fotos de la carga, a media entrada y ya dentro     [partida_prueba.gd]
#   --escudo            el escudo de Acero: se gasta antes que la vida, y su barra encima de la de vida [prueba_varias.gd]
#   --dependienta       la dependienta (del alto de Johnny desde el 19 nov) al lado de Johnny y de otros zombis, y seis andando
#                       hacia Johnny desde seis lados (fotos para un GIF) [prueba_varias.gd]
#   --unas              la de las uñas (23 nov) al lado de Johnny y de otros zombis; tres disparándole (3 uñas en
#                       abanico, cuántas le dan y cuántas se paran), uno muerto y su retrato del bestiario [prueba_varias.gd]
#   --sala-entera       (con --edificio torre) la Sala de especímenes entera, puerta abajo y arriba, antes y después de que
#                       revienten los tanques (captura-sala-<lado>-antes/despues.png; a oscuras, -oscuras.png)             [prueba_varias.gd]
#   --engendro          el engendro de la Sala de especímenes (7 dic, de prueba): su tamaño al lado de Johnny y de los vecinos,
#                       andando, dando zarpazos (sin las rayas blancas), cayendo (sin el chorro de sangre) y muerto [prueba_varias.gd]
#   --durmiente-cientifico  lo mismo que --engendro, con el científico de 48 px (1 ene): también sus ojos a oscuras, cuántos salen en los Apartamentos y su ficha
#             del bestiario (captura-durmiente_cientifico-...) [prueba_varias.gd]
#   --durmiente-sujeto  lo mismo, con el durmiente sujeto de pruebas de la torre (22 dic, mono naranja) [prueba_varias.gd]
#   --durmiente-secretaria  lo mismo, con la durmiente secretaria de la torre (22 dic, con los cascos) [prueba_varias.gd]
#   --durmiente-vecino y --durmiente-vecina  lo mismo, con el vecino (31 dic; captura-normal-...) y la vecina (1 ene; captura-vecina-...)
#             a 48 px, y sus fichas del bestiario (captura-bestiario-normal.png y _vecina) [prueba_varias.gd]
#   --durmiente-policia y --durmiente-militar  lo mismo, con los de uniforme de los apartamentos (31 dic); y cuántos salen en ellos y sus
#             fichas del bestiario (captura-bestiario-durmiente_policia.png y _militar) [prueba_varias.gd]
#   --durmiente-arrastrado  lo mismo, con el arrastrado, el zombi lento (1 ene; captura-lento-...) [prueba_varias.gd]
#   --durmiente-gordo   lo mismo, con el gordo de 48 px, el que escupe (1 ene; captura-venenoso-...) [prueba_varias.gd]
#   --durmiente-inestable  lo mismo, con el inestable, el de la gabardina (1 ene; sustituye al dinamitero): también el núcleo encendiéndose y
#                       su explosión morada, a oscuras y con luz (captura-explosivo-...) [prueba_varias.gd]
#   --durmiente-unas    lo mismo, con la de las uñas de 48 px (1 ene; captura-unas-...); sus disparos, en --unas [prueba_varias.gd]
#   --durmiente-tentaculos  lo mismo, con el de los tentáculos (1 ene): también su luz cargándose hasta el golpe, a oscuras y con luz, y que no
#                       avise en rojo (captura-tentaculos-carga-...) [prueba_varias.gd]
#   --campo-fuerza      el campo de fuerza del de los tentáculos (1 ene): todas las armas a distancia y especiales contra él, los golpes y los
#                       arrojables (captura-campo-<arma>-N.png) [prueba_varias.gd]
#   --durmiente-corredor  lo mismo, con el corredor, el zombi rápido (1 ene; captura-rapido-...; sustituye al crío) [prueba_varias.gd]
#   --durmiente-directivo  lo mismo, con el durmiente directivo de la torre (22 dic, de traje y pelo blanco) [prueba_varias.gd]
#   --durmiente-forense, --nomuerto  lo mismo, con los dos de la morgue de la torre (23 dic) [prueba_varias.gd]
#   --durmiente-elite    lo mismo, con la élite electrocutada de la Sala de servidores (31 dic) [prueba_varias.gd]
#   --rata              (con --edificio torre) la rata topo del animalario (20 dic) en la sala de colonias: su tamaño, un ataque
#                       entero por debajo del suelo, que apartándose no muerde, que bajo tierra no se le da, cinco a la vez
#                       y cómo caen (con --gif, fotos seguidas del ataque) [prueba_varias.gd]
#   --tabiques          (con --edificio torre; con --arriba, la puerta arriba) las ratas topo van a por Johnny por debajo de los
#                       tabiques (20 dic): tras un tiro, cuándo llegan, mordiscos, y que ninguna sale en una pared [prueba_varias.gd]
#   --rrhh              (con --edificio torre) la secretaria (supervivientes/huida.gd): la cristalera, perseguirla por las cuatro plantas,
#                       perderla, y las armas que no gastan durabilidad con ella (--persecucion o --lo-demas: solo esa mitad; --muebles: las seis estancias; --puestos: las noticias) [prueba_sitios.gd]
#   --rrhh-partida      (con --edificio torre) la secretaria y Recursos Humanos en la partida (31 dic): a quién le toca, su puerta en el
#                       pasillo, la escena, la sala a sorteo ya rescatada y el logro «Horas extra» [prueba_sitios.gd]
#   --vertedero-partida (con --edificio torre) la Zona de residuos en la partida (31 dic): en la planta de la limpiadora de noche y solo ahí,
#                       con su escena; ya rescatada, a sorteo y con la masa en la nave (--en-su-planta o --suelta: solo esa mitad) [prueba_sitios.gd]
#   --servidores-partida (con --edificio torre) la Sala de servidores en la partida (31 dic): en la planta del informático joven y solo ahí, con
#                       su escena; ya rescatado, a sorteo y guardada por la élite electrocutada [prueba_sitios.gd]
#   --salas-torre       (con --edificio torre) qué salas tocan en cada planta (de las siete, dos en la 14 y tres en las demás, a sorteo), su
#                       puerta con el cartel de la huella, entrar por ella como en la partida, y las fichas de las ratas topo [prueba_varias.gd]
#   --entrar-vertedero  (con --edificio torre) lo mismo, la Zona de residuos con la limpiadora ya rescatada [prueba_varias.gd]
#   --entrar-morgue     (con --edificio torre) la puerta de la morgue en el pasillo, con su cartel, y entrar por ella [prueba_varias.gd]
#   --entrar-dormitorios  lo mismo, con la de los dormitorios de ensayo [prueba_varias.gd]
#   --entrar-quirofano  lo mismo, con la del quirófano [prueba_varias.gd]
#   --entrar-invernadero (con --edificio torre) el invernadero en la partida (22 dic): su puerta con su cartel, entrar por ella,
#                       matar a todos y a la planta madre cerrando sus válvulas, que se abra la salida, y su ficha [prueba_varias.gd]
#   --terrario          (con --edificio torre; con --arriba, la puerta arriba) la reina de las ratas topo sale de su terrario (20 dic):
#                       antes, sin ratas y con las puertas cerradas; la escena; las de las demás estancias, dormidas hasta un tiro; por
#                       cada una que cae viene otra hasta que cae la reina; y la segunda vez, sin escena (con --gif, fotos seguidas) [prueba_varias.gd]
#   --reina             (con --edificio torre) la reina de las ratas topo, mutada (20 dic): su tamaño, un ataque entero, que los
#                       golpes rebotan menos cuando olisquea, cómo se le rompen las placas a media vida (ni un golpe enorme la
#                       mata antes), el ataque herida y cómo muere (con --gif, fotos seguidas) [prueba_varias.gd]
#   --fuga              (con --edificio torre) la cinemática de la fuga del laboratorio, con la puerta abajo y arriba [prueba_sitios.gd]
#   --durmiente-fuego   el durmiente de fuego del laboratorio (19 dic): su tamaño, lanzando bolas de fuego a los 8 lados, lo que quitan,
#                       que apartándose no dan, que la pared las para, que el fuego no le quema y cómo cae [prueba_varias.gd]
#   --boca-gatling      la gatling disparando hacia los 8 lados: el fogonazo y la bala salen por la boca del cañón [prueba_varias.gd]
#   --gigante           el durmiente grande de la Sala de especímenes (6 dic): su tamaño al lado de otros, el puñetazo con su aviso,
#                       el salto, y las ampollas (un tiro salpica ácido hacia Johnny y deja su charco) [prueba_varias.gd]
#   --vecina            la vecina hecha con GPT (en todas las vistas) junto al vecino: andar, atacar, golpe y muerte [prueba_varias.gd]
#   --vecino-gpt        el vecino rehecho con GPT junto al de PixelLab, quietos en dos filas en sus 8 direcciones:
#                       andar, atacar, golpe y muerte (el de GPT es el vecino del juego desde el 8 nov) [prueba_varias.gd]
#   --crio-gpt          lo mismo con el crío (el de PixelLab; y a su lado el de GPT cuando esté su hoja) [prueba_varias.gd]
#   --puerta-cierra     nada más entrar en un apartamento, la puerta se cierra detrás de Johnny [prueba_varias.gd]
#   --disparo-alerta    en un apartamento, un disparo de Johnny despierta a todos los zombis de todas las habitaciones [prueba_varias.gd]
#   --arrojable-alerta  en un apartamento, el molotov y la granada de Johnny despiertan a todos los zombis (M107) [prueba_varias.gd]
#   --reglas-t2         la Tanda 2 (16 nov): los que llama un jefe no sueltan nada (M119), el dinamitero despierta a todo
#                       el apartamento (M118) y las ventanas nuevas con su disparador (M123)  [prueba_varias.gd]
#   --atontado-pared    los jefes que cargan (también la portera), al estrellarse, se quedan atontados 3 s (en la azotea,
#                       lo de siempre); la portera embistiendo de verdad contra una pared y el antidisturbios cargando
#                       contra ella de frente y rozándola de lado (también se atonta) [prueba_varias.gd]
#   --ritmo-bombero     cuántos ataques empieza el jefe de bomberos en 30 s, normal y enfadado [prueba_varias.gd]
#   --acido-zombis      cada zombi y cada jefe encima de un charco de ácido: todos se queman menos el
#                       gordo, el Glotón y el doctor Salas [prueba_varias.gd]
#                       (con --con-vomito, el charco del vómito de Gastroenteritis en vez del de ácido)
#   --crio-carrera      cómo corre el crío hacia Johnny, que va y viene: su camino antes (rojo) y ahora (verde) [prueba_varias.gd]
#   --lento-gpt         lo mismo con el arrastrado de GPT (el de antes del 1 ene), al lado del vecino (para ver su tamaño) [prueba_varias.gd]
#   --gordo-real        el gordo (venenoso) más real (contorno suave, como el crío), quieto en sus 8 direcciones: andar, atacar, golpe y muerte [prueba_varias.gd]
#   --tres-zombis       la vecina, el vecino y el militar (los tres a 48 px) juntos, por tríos en sus 8 direcciones (mismas fotos) [prueba_varias.gd]
#   --vigilantes        el vigilante y la vigilante, juntos en sus 8 direcciones: andar, atacar, golpe y muerte (con su
#                       contorno negro cerrado desde el 19 nov; fotos captura-vigilante-gpt-*.png) [prueba_varias.gd]
#   --durmientes        los doce durmientes normales en fila (el vecino, la vecina, el arrastrado, el crío, el dinamitero,
#                       el de tentáculos, la dependienta, los dos vigilantes, el guardia, la secretaria y el directivo), con
#                       la piel del mismo verde: reposo, andar, atacar, golpe y muerte (captura-durmientes-*.png) [prueba_varias.gd]
#   --tentaculos        el zombi de tentáculos: andar, avisar y dar el latigazo, el golpe y la muerte, y su tentáculo
#                       con Johnny abajo, arriba, de lado, en diagonal y junto a una pared [prueba_varias.gd]
#   --reto si           el reto del día, el garaje (M125), entrando por su botón de «Elige edificio» (las tarjetas con su
#                       récord y el cuadro de la condición): el tutorial, lo que no vale con cada condición, el récord
#                       al caer y el logro de las 5 condiciones (--condicion X fuerza esa); vale con --edificio X [prueba_varias.gd]
#   --equilibrio        los números del equilibrio: talentos y skin sumados, daño mínimo, Ninja, Ajolote, los
#                       premios (jefes, apagón e incendio), el tope de curas y los armaritos, y los
#                       números de jefes, mutaciones y aliados                             [prueba_varias.gd]
#   --logros            las ayudas de Opciones apagan los logros: el aviso, el ordenador, cobrar y Exterminador; y los
#                       42 logros (M17; los dos de la torre, del 5 nov): el repaso del guardado, los de jefes, racha, arsenal, ganar, garaje y horda, y
#                       el ordenador por apartados                                          [prueba_varias.gd]
#   --vida-colores      la barra de vida del HUD por tercios: verde, amarilla y roja        [prueba_varias.gd]
#   --archivador-logros el programa Logros del ordenador (el archivador): el Resumen, las páginas, cobrar con el
#                       teclado, «Casi lo tienes», muchos por cobrar y el aviso de las ayudas [prueba_varias.gd]
#   --dosier-carpeta    el Dosier del ordenador (la carpeta): las pestañas, las fichas, la hoja arrancada, el teclado
#                       y si cada hoja cabe (en la carpeta y en la ventanita), también en alemán, ruso y chino [prueba_varias.gd]
#   --quimico           la rama Químico de los talentos: cada talento con sus números, las fotos del nivel 3 y el
#                       árbol con las tres ramas en el ordenador                            [prueba_varias.gd]
#   --equilibrio-talentos  Durito hasta 3 (y los puntos de más, devueltos), Ajolote hasta la mitad, el alcance de
#                       Puntería, Mirilla (1 de cada 3, en amarillo) y la ficha con solo «Ahora»     [prueba_varias.gd]
#   --talentos-altos    los niveles 4 y 5 de las tres ramas: cada talento con sus números, fotos del racimo, el
#                       Segundo aliento, la Adrenalina, el rayo de Alto voltaje y la Mezcla explosiva, y las coronas
#                       en el ordenador                                                      [prueba_varias.gd]
#   --comprar-talentos  los talentos se compran con el mutágeno de la partida, punto a punto (sus precios, sin
#                       mutágeno bastante, lo que se le quita a la partida a medias), el botón «Resetear mutaciones»
#                       (M32: pregunta, no devuelve nada y Johnny pierde lo que le daban) y un guardado de antes del
#                       mutágeno, que empieza el árbol de cero una sola vez                  [prueba_varias.gd]
#   --mutageno-guardado el mutágeno de la partida se guarda solo si completas el edificio (al caer o abandonar,
#                       se pierde) y el inventario enseña el guardado más el de la partida   [prueba_varias.gd]
#   --caza              el acompañante (el ferretero) va a por los zombis que ve, con su martillazo (captura-caza-*.png) [prueba_varias.gd]
#   --gastro            el vómito de la Gastroenteritis no cruza las paredes                 [prueba_varias.gd]
#   --flatulento        el alcance de la mutación Flatulento (140): quién se paraliza a 50, 110 y 190, y su nube [prueba_varias.gd]
#   --endurecimiento    el escudo de Endurecimiento (50) se da una vez: lo gastado no vuelve al subir de planta [prueba_varias.gd]
#   --dinero            cuántos durmientes hay de media en cada planta de cada edificio (para la cuenta del dinero) [prueba_varias.gd]
#   --rescate           el superviviente encerrado en su baño (y su horda, con él trasteando en la cerradura:
#                       captura-horda-trastea-*.png y -chispas.png), los vecinos de las viviendas, la barricada,
#                       la escolta y la avería: lo mismo que en la prueba larga          [supervivientes.gd, probar()]
#   --tecnico           (con --edificio centro) solo la avería del técnico: su puerta atascada hasta cortar la luz, los puestos
#                       de juegos apagados, el arreglo a oscuras y su mejora (28 nov)    [averia.gd, probar()]
#   --farmaceutica      (con --edificio centro) solo la escolta de la farmacéutica, cojeando herida hasta las escaleras
#                       (captura-escolta.png y captura-escolta-cojea.png)               [escolta.gd, probar()]
#   --evento X          ese evento sorpresa: apagon (con un superviviente pidiendo ayuda a oscuras: fotos
#                       apagon-socorro-*), incendio u horda (dice qué zombis salen en cada planta;
#                       con --num N, la horda de esa planta); vale con --edificio X          [eventos.gd, probar()]
#   --banco             lo quitado desaparece del guardado; luego el banco, las armas de efecto y Colecciones (con
#                       --edificio torre, también la ficha de la secretaria: captura-bestiario-torre.png)
#                                                                                            [prueba_larga.gd]
#   --trailer           el trailer: Johnny juega solo unas escenas con textos y el título (docs/TRAILER.md) [trailer.gd]
extends "res://scripts/pruebas/prueba_bot.gd"


# Ya en la sala de mantenimiento: la prueba que se haya pedido (si no, la larga, que sigue en _process)
# Las pruebas que miran cómo empieza Johnny de verdad, sin lanzables (15 nov: se compran en la tienda y van al baúl)
const SIN_LANZABLES := ["--regalo", "--tienda", "--guiado", "--marcas-sala", "--botin", "--fregona-mejorada", "--bot-carrera",
	"--bot-garaje"]


func empezar_prueba() -> void:
	var args := OS.get_cmdline_user_args()
	# Johnny ya no empieza con lanzables (Lanzables.reiniciar): las demás pruebas sí, como antes del 15 nov, con 2
	# molotovs y 2 granadas a mano (más los del Artificiero), para que sus cuentas no cambien
	if not Array(args).any(func(a): return a in SIN_LANZABLES) and lanzables.mano.is_empty():
		for k in ["molotov", "granada"]:
			lanzables.poner(k, 2 + Lanzables.extra_talentos(k, johnny.stats))
		lanzables.tipo = "molotov"
	if "--trailer" in args:
		grabar_trailer()
	elif "--sala-bot" in args:
		set_process(false)   # sin la prueba larga
		probar_sala_bot()
	elif "--bot-jefes" in args:
		set_process(false)   # sin la prueba larga
		probar_bot_jefes()
	elif "--sombras-iguales" in args:
		set_process(false)
		probar_sombras_iguales()
	elif "--piso-en-partida" in args:
		set_process(false)
		probar_piso_en_partida()
	elif "--cepos" in args:
		set_process(false)
		probar_cepos()
	elif "--estela-cazador" in args:
		set_process(false)
		probar_estela_cazador()
	elif "--campo-cazador" in args:
		set_process(false)
		probar_campo_cazador()
	elif "--combate-cazador" in args:
		set_process(false)
		if "--jugado" in args:
			probar_cazador_bot()
		else:
			probar_cazador()
	elif "--pelea-cazador" in args:
		set_process(false)
		probar_pelea_cazador()
	elif "--fluidez-cazador" in args:
		set_process(false)
		probar_fluidez_cazador()
	elif "--bot-partida" in args:
		set_process(false)
		probar_bot_partida()
	elif "--bot-garaje" in args:
		set_process(false)
		probar_bot_garaje()
	elif "--volver" in args:
		set_process(false)   # sin la prueba larga
		probar_volver()
	elif "--minimapa" in args:
		set_process(false)
		probar_minimapa()
	elif "--hud-movil" in args:
		set_process(false)
		probar_hud_movil()
	elif "--minimapa-hud" in args:
		set_process(false)
		probar_minimapa_hud()
	elif "--franja-hud" in args:
		set_process(false)
		probar_franja_hud()
	elif "--fotos-tiendas" in args:
		fotos_tiendas()
	elif "--grito" in args:
		probar_grito()
	elif "--fotos-luz" in args:
		fotos_luz()
	elif "--linterna" in args:
		fotos_linterna()
	elif "--fotos-ayudas" in args:
		fotos_ayudas()
	elif "--fotos-supervivientes" in args:
		fotos_supervivientes()
	elif "--gastro" in args:
		set_process(false)   # sin la prueba larga
		probar_gastro()
	elif "--flatulento" in args:
		set_process(false)   # sin la prueba larga
		probar_flatulento()
	elif "--dinero" in args:
		set_process(false)   # sin la prueba larga
		probar_dinero()
	elif "--endurecimiento" in args:
		set_process(false)   # sin la prueba larga
		probar_endurecimiento()
	elif "--caza" in args:
		set_process(false)   # sin la prueba larga
		probar_caza()
	elif "--porqueria" in args:
		set_process(false)   # sin la prueba larga
		probar_porqueria()
	elif "--aspirar" in args:
		set_process(false)   # sin la prueba larga
		await probar_aspirar()
		get_tree().quit()
	elif "--aire" in args:
		set_process(false)   # sin la prueba larga
		await probar_aire()
		get_tree().quit()
	elif "--sangre" in args:
		set_process(false)   # sin la prueba larga
		await probar_sangre_gloton()
		get_tree().quit()
	elif "--cambios" in args:
		set_process(false)   # sin la prueba larga
		await probar_cambios()
		get_tree().quit()
	elif "--maniquies" in args:
		set_process(false)   # sin la prueba larga
		await probar_maniquies()
		get_tree().quit()
	elif "--despacho" in args:
		set_process(false)   # sin la prueba larga
		await probar_despacho()
		get_tree().quit()
	elif "--datos" in args:
		set_process(false)   # sin la prueba larga
		await probar_datos()
		get_tree().quit()
	elif "--plato" in args:
		set_process(false)   # sin la prueba larga
		await probar_plato()
		get_tree().quit()
	elif "--fotocopias" in args:
		set_process(false)   # sin la prueba larga
		await probar_fotocopias()
		get_tree().quit()
	elif "--sujeto" in args:
		set_process(false)   # sin la prueba larga
		await probar_sujeto()
		get_tree().quit()
	elif "--laboratorio" in args:
		set_process(false)   # sin la prueba larga
		await probar_laboratorio()
		get_tree().quit()
	elif "--cocina" in args:
		set_process(false)   # sin la prueba larga
		await probar_cocina()
		get_tree().quit()
	elif "--ir-sala-otro" in args:
		set_process(false)   # sin la prueba larga
		await probar_ir_sala_otro()
		get_tree().quit()
	elif "--desfile" in args:
		set_process(false)   # sin la prueba larga
		await probar_desfile()
		get_tree().quit()
	elif "--choques" in args:
		set_process(false)   # sin la prueba larga
		await probar_choques()
		get_tree().quit()
	elif "--banquete" in args:
		set_process(false)   # sin la prueba larga
		await probar_banquete()
		get_tree().quit()
	elif "--muro" in args:
		set_process(false)   # sin la prueba larga
		await probar_muro()
		get_tree().quit()
	elif "--atascado" in args:
		set_process(false)   # sin la prueba larga
		await probar_atascado()
		get_tree().quit()
	elif "--fiesta" in args:
		set_process(false)   # sin la prueba larga
		await probar_fiesta()
		get_tree().quit()
	elif "--tren" in args:
		set_process(false)   # sin la prueba larga
		await probar_tren()
		get_tree().quit()
	elif "--descosida" in args:
		set_process(false)   # sin la prueba larga
		await probar_descosida()
		get_tree().quit()
	elif "--crios" in args:
		set_process(false)   # sin la prueba larga
		await probar_crios()
		get_tree().quit()
	elif "--metal" in args:
		set_process(false)   # sin la prueba larga
		await probar_metal()
		get_tree().quit()
	elif "--pesas" in args:
		set_process(false)   # sin la prueba larga
		await probar_pesas()
		get_tree().quit()
	elif "--gimnasio" in args:
		set_process(false)   # sin la prueba larga
		probar_gimnasio()
	elif "--cubos" in args:
		set_process(false)   # sin la prueba larga
		probar_cubos()
	elif "--vapor" in args:
		set_process(false)   # sin la prueba larga
		probar_vapor()
	elif "--destello-jefe" in args:
		set_process(false)   # sin la prueba larga
		probar_destello_jefe()
	elif "--contacto-jefe" in args:
		set_process(false)   # sin la prueba larga
		probar_contacto_jefe()
	elif "--franja" in args:
		set_process(false)   # sin la prueba larga
		probar_franja()
	elif "--rebote" in args:
		set_process(false)   # sin la prueba larga
		probar_rebote()
	elif "--golpes" in args:
		set_process(false)   # sin la prueba larga
		probar_golpes()
	elif "--avisos" in args:
		set_process(false)   # sin la prueba larga
		probar_avisos()
	elif "--marcas" in args:
		set_process(false)   # sin la prueba larga
		probar_marcas()
	elif "--gotas" in args:
		set_process(false)   # sin la prueba larga
		probar_gotas()
	elif "--llamas" in args:
		set_process(false)   # sin la prueba larga
		probar_llamas()
	elif "--bidon" in args:
		set_process(false)   # sin la prueba larga
		probar_bidon()
	elif "--sala-pruebas" in args:
		set_process(false)   # sin la prueba larga
		probar_sala_pruebas()
	elif "--guardia-f9" in args:
		set_process(false)   # sin la prueba larga
		await probar_guardia_f9()
		get_tree().quit()
	elif "--reto-f9" in args:
		set_process(false)   # sin la prueba larga
		probar_reto_f9()
	elif "--ir-jefe" in args:
		set_process(false)   # sin la prueba larga
		probar_ir_jefe()
	elif "--presentacion" in args:
		set_process(false)   # sin la prueba larga
		probar_presentacion()
	elif "--direcciones" in args:
		set_process(false)   # sin la prueba larga
		probar_direcciones()
	elif "--azotea" in args:
		set_process(false)   # sin la prueba larga
		probar_azotea_sola()
	elif "--garaje" in args:
		set_process(false)   # sin la prueba larga
		probar_garaje()
	elif "--cupula" in args:
		set_process(false)   # sin la prueba larga
		probar_cupula()
	elif "--criatura" in args:
		set_process(false)   # sin la prueba larga
		probar_criatura()
	elif "--skins" in args:
		set_process(false)   # sin la prueba larga
		probar_skins()
	elif "--skins-torre" in args:
		set_process(false)   # sin la prueba larga
		probar_skins_torre()
	elif "--taquilla-scroll" in args:
		set_process(false)   # sin la prueba larga
		probar_taquilla_scroll()
	elif "--banco" in args:
		set_process(false)   # sin la prueba larga
		probar_banco()
	elif "--baul" in args:
		set_process(false)   # sin la prueba larga
		probar_baul()
	elif "--baul-directo" in args:
		set_process(false)   # sin la prueba larga
		probar_baul_directo()
	elif "--durabilidad" in args:
		set_process(false)   # sin la prueba larga
		probar_durabilidad()
	elif "--baulpistola" in args:
		set_process(false)   # sin la prueba larga
		probar_baul_pistola()
	elif "--baulfregona" in args:
		set_process(false)   # sin la prueba larga
		probar_baul_fregona()
	elif "--repuesto" in args:
		set_process(false)   # sin la prueba larga
		probar_repuesto()
	elif "--tienda" in args:
		set_process(false)   # sin la prueba larga
		probar_tienda()
	elif "--piezas" in args:
		set_process(false)   # sin la prueba larga
		probar_piezas()
	elif "--calidades" in args:
		set_process(false)   # sin la prueba larga
		probar_calidades()
	elif "--banco-mejorar" in args:
		set_process(false)   # sin la prueba larga
		probar_banco_mejorar()
	elif "--objetos" in args:
		set_process(false)   # sin la prueba larga
		await probar_objetos()
		get_tree().quit()
	elif "--tele-detras" in args:
		set_process(false)   # sin la prueba larga
		await probar_tele_detras()
		get_tree().quit()
	elif "--noticias" in args:
		set_process(false)   # sin la prueba larga
		await probar_noticias()
		get_tree().quit()
	elif "--voz-reportera" in args:
		set_process(false)   # sin la prueba larga
		await probar_voz_reportera()
		get_tree().quit()
	elif "--atasco-johnny" in args:
		set_process(false)   # sin la prueba larga
		await probar_atasco_johnny()
	elif "--muebles-paso" in args:
		set_process(false)   # sin la prueba larga
		probar_muebles_paso()
		get_tree().quit()
	elif "--dosier-plantas" in args:
		set_process(false)   # sin la prueba larga
		await probar_dosier_plantas()
		get_tree().quit()
	elif "--coleccion" in args:
		set_process(false)   # sin la prueba larga
		await probar_colecciones()
		get_tree().quit()
	elif "--novedades" in args:
		await probar_novedades()
		get_tree().quit()
	elif "--avisos-ordenador" in args:
		await probar_avisos_ordenador()
		get_tree().quit()
	elif "--arbol-talentos" in args:
		set_process(false)   # sin la prueba larga
		await probar_arbol_talentos()
		get_tree().quit()
	elif "--pausa-foco" in args:
		set_process(false)   # sin la prueba larga
		await probar_pausa_foco()
		get_tree().quit()
	elif "--cartera-tienda" in args:
		set_process(false)   # sin la prueba larga
		await probar_cartera_tienda()
		get_tree().quit()
	elif "--tienda-armas" in args:
		set_process(false)   # sin la prueba larga
		await probar_tienda_armas()
		get_tree().quit()
	elif "--ordenador-arriba" in args:
		set_process(false)   # sin la prueba larga
		await probar_ordenador_arriba()
		get_tree().quit()
	elif "--ordenador-iconos" in args:
		set_process(false)   # sin la prueba larga
		await probar_ordenador_iconos()
		get_tree().quit()
	elif "--ataque-andando" in args:
		set_process(false)   # sin la prueba larga
		await probar_ataque_andando()
		get_tree().quit()
	elif "--mirilla-mando" in args:
		set_process(false)   # sin la prueba larga
		await probar_mirilla_mando()
		get_tree().quit()
	elif "--ordenador-b" in args:
		set_process(false)   # sin la prueba larga
		await probar_ordenador_b()
		get_tree().quit()
	elif "--ordenador-teclado" in args:
		set_process(false)   # sin la prueba larga
		await probar_ordenador_teclado()
		get_tree().quit()
	elif "--muertos-dosier" in args:
		set_process(false)   # sin la prueba larga
		await probar_muertos_dosier()
		get_tree().quit()
	elif "--historia" in args:
		set_process(false)   # sin la prueba larga
		await probar_historia_entera()
		get_tree().quit()
	elif "--historia-torre" in args:
		set_process(false)   # sin la prueba larga
		await probar_historia_torre()
		get_tree().quit()
	elif "--municion" in args:
		set_process(false)   # sin la prueba larga
		probar_municion()
	elif "--infinito" in args:
		set_process(false)   # sin la prueba larga
		probar_infinito()
	elif "--tirar-lanzables" in args:
		set_process(false)   # sin la prueba larga
		probar_tirar_lanzables()
	elif "--dibujos-armas" in args:
		set_process(false)   # sin la prueba larga
		probar_dibujos_armas()
	elif "--montones" in args:
		set_process(false)   # sin la prueba larga
		probar_montones()
	elif "--casillas-baul" in args:
		set_process(false)   # sin la prueba larga
		probar_casillas_baul()
	elif "--ordenar" in args:
		set_process(false)   # sin la prueba larga
		probar_ordenar()
	elif "--municion-suelo" in args:
		set_process(false)   # sin la prueba larga
		probar_municion_suelo()
	elif "--municion-zombi" in args:
		set_process(false)   # sin la prueba larga
		probar_municion_zombi()
	elif "--botin" in args:
		set_process(false)   # sin la prueba larga
		probar_botin()
	elif "--fregona-mejorada" in args:
		set_process(false)   # sin la prueba larga
		probar_fregona_mejorada()
	elif "--mutageno" in args:
		set_process(false)   # sin la prueba larga
		probar_mutageno()
	elif "--atraedora" in args:
		set_process(false)   # sin la prueba larga
		probar_atraedora()
	elif "--inventario" in args:
		set_process(false)   # sin la prueba larga
		probar_inventario()
	elif "--inventario-mutaciones" in args:
		set_process(false)   # sin la prueba larga
		probar_inventario_mutaciones()
	elif "--mochila" in args:
		set_process(false)   # sin la prueba larga
		probar_mochila()
	elif "--arrastrar" in args:
		set_process(false)   # sin la prueba larga
		probar_arrastrar()
	elif "--lanzallamas" in args:
		set_process(false)   # sin la prueba larga
		probar_lanzallamas()
	elif "--anicos" in args:
		set_process(false)   # sin la prueba larga
		probar_anicos()
	elif "--lanza-hielo" in args:
		set_process(false)   # sin la prueba larga
		probar_lanza_hielo()
	elif "--desintegrador" in args:
		set_process(false)   # sin la prueba larga
		probar_desintegrador()
	elif "--pistola-electrica" in args:
		set_process(false)   # sin la prueba larga
		probar_pistola_electrica()
	elif "--motosierra" in args:
		set_process(false)   # sin la prueba larga
		probar_motosierra()
	elif "--bate" in args:
		set_process(false)   # sin la prueba larga
		probar_bate()
	elif "--katana" in args:
		set_process(false)   # sin la prueba larga
		probar_katana()
	elif "--gatling" in args:
		set_process(false)   # sin la prueba larga
		probar_gatling()
	elif "--lanzagranadas" in args:
		set_process(false)   # sin la prueba larga
		probar_lanzagranadas()
	elif "--relieve" in args:
		set_process(false)   # sin la prueba larga
		probar_relieve()
	elif "--impacto" in args:
		set_process(false)   # sin la prueba larga
		probar_impacto()
	elif "--bala-pared" in args:
		set_process(false)   # sin la prueba larga
		probar_bala_pared()
	elif "--recarga-hud" in args:
		set_process(false)   # sin la prueba larga
		probar_recarga_hud()
	elif "--raton-movil" in args:
		set_process(false)   # sin la prueba larga
		probar_raton_movil()
	elif "--tintes" in args:
		set_process(false)   # sin la prueba larga
		probar_tintes()
	elif "--charcos" in args:
		set_process(false)   # sin la prueba larga
		probar_charcos()
	elif "--reventon" in args:
		set_process(false)   # sin la prueba larga
		probar_reventon()
	elif "--muerto-pared" in args:
		set_process(false)   # sin la prueba larga
		probar_muerto_pared()
	elif "--fuego-acido" in args:
		set_process(false)   # sin la prueba larga
		probar_fuego_acido()
	elif "--molotov-carga" in args:
		set_process(false)   # sin la prueba larga
		probar_molotov_carga()
	elif "--cuerpo-pared" in args:
		set_process(false)   # sin la prueba larga
		probar_cuerpo_pared()
	elif "--apunte" in args:
		set_process(false)   # sin la prueba larga
		probar_apunte()
	elif "--granada-pared" in args:
		set_process(false)   # sin la prueba larga
		probar_granada_pared()
	elif "--efectos-pared" in args:
		set_process(false)   # sin la prueba larga
		probar_efectos_pared()
	elif "--efectos-apartamento" in args:
		set_process(false)   # sin la prueba larga
		probar_efectos_apartamento()
	elif "--epicas" in args:
		set_process(false)   # sin la prueba larga
		probar_epicas()
	elif "--trazadora" in args:
		set_process(false)   # sin la prueba larga
		probar_trazadora()
	elif "--chispas" in args:
		set_process(false)   # sin la prueba larga
		probar_chispas()
	elif "--raton" in args:
		set_process(false)   # sin la prueba larga
		probar_raton()
	elif "--recoger-curar" in args:
		set_process(false)   # sin la prueba larga
		probar_recoger_curar()
	elif "--desfibrilador" in args:
		set_process(false)   # sin la prueba larga
		probar_desfibrilador()
	elif "--tentacular" in args:
		set_process(false)   # sin la prueba larga
		probar_tentacular()
	elif "--llamada" in args:
		set_process(false)   # sin la prueba larga
		probar_llamada()
	elif "--impactos" in args:
		set_process(false)   # sin la prueba larga
		probar_impactos()
	elif "--escarcha" in args:
		set_process(false)   # sin la prueba larga
		probar_escarcha()
	elif "--chispazos" in args:
		set_process(false)   # sin la prueba larga
		probar_chispazos()
	elif "--reventon-sangre" in args:
		set_process(false)   # sin la prueba larga
		probar_reventon_sangre()
	elif "--molotov" in args:
		set_process(false)   # sin la prueba larga
		probar_molotov()
	elif "--explosion" in args:
		set_process(false)   # sin la prueba larga
		probar_explosion()
	elif "--mecha" in args:
		set_process(false)   # sin la prueba larga
		probar_mecha()
	elif "--cachos" in args:
		set_process(false)   # sin la prueba larga
		probar_cachos()
	elif "--explosivo-pared" in args:
		set_process(false)   # sin la prueba larga
		probar_explosivo_pared()
	elif "--explosivo-nuevo" in args:
		set_process(false)   # sin la prueba larga
		probar_explosivo_nuevo()
	elif "--explosivos-carga" in args:
		set_process(false)   # sin la prueba larga
		probar_explosivos_carga()
	elif "--gastro-objetivo" in args:
		set_process(false)   # sin la prueba larga
		probar_gastro_objetivo()
	elif "--vomito" in args:
		set_process(false)   # sin la prueba larga
		probar_vomito()
	elif "--johnny-ardiendo" in args:
		set_process(false)   # sin la prueba larga
		probar_johnny_ardiendo()
	elif "--oido-aliados" in args:
		set_process(false)   # sin la prueba larga
		probar_oido_aliados()
	elif "--fogonazos-aliados" in args:
		set_process(false)   # sin la prueba larga
		probar_fogonazos_aliados()
	elif "--fogonazos" in args:
		set_process(false)   # sin la prueba larga
		probar_fogonazos()
	elif "--combate" in args:
		set_process(false)   # sin la prueba larga
		probar_combate()
	elif "--tajos" in args:
		set_process(false)   # sin la prueba larga
		probar_tajos()
	elif "--disuelto" in args:
		set_process(false)   # sin la prueba larga
		probar_disuelto()
	elif "--aura" in args:
		set_process(false)   # sin la prueba larga
		probar_aura()
	elif "--luz-verde" in args:
		set_process(false)   # sin la prueba larga
		probar_luz_verde()
	elif "--despertar" in args:
		set_process(false)   # sin la prueba larga
		probar_despertar()
	elif "--morir" in args:
		set_process(false)   # sin la prueba larga
		probar_morir()
	elif "--derrota" in args:
		set_process(false)   # sin la prueba larga
		probar_derrota()
	elif "--sensacion" in args:
		set_process(false)   # sin la prueba larga
		probar_sensacion()
	elif "--temblor" in args:
		set_process(false)   # sin la prueba larga
		probar_temblor()
	elif "--musica" in args:
		set_process(false)   # sin la prueba larga
		probar_musica()
	elif "--ascensor" in args:
		set_process(false)   # sin la prueba larga
		probar_ascensor()
	elif "--rescate" in args:
		set_process(false)   # sin la prueba larga
		await supervivientes.probar()
		get_tree().quit()
	elif "--tecnico" in args:
		set_process(false)   # sin la prueba larga
		await supervivientes.averia.probar()
		get_tree().quit()
	elif "--farmaceutica" in args:
		set_process(false)   # sin la prueba larga
		await supervivientes.escolta.probar()
		get_tree().quit()
	elif "--viviendas" in args:
		set_process(false)   # sin la prueba larga
		probar_viviendas()
	elif "--acustica" in args:
		set_process(false)   # sin la prueba larga
		probar_acustica()
	elif "--armarito-clic" in args:
		set_process(false)   # sin la prueba larga
		probar_armarito_clic()
	elif "--muebles-materiales" in args:
		set_process(false)   # sin la prueba larga
		probar_muebles_materiales()
	elif "--muebles-familias" in args:
		set_process(false)   # sin la prueba larga
		probar_muebles_familias()
	elif "--comida" in args:
		set_process(false)   # sin la prueba larga
		probar_comida()
	elif "--charla" in args:
		set_process(false)   # sin la prueba larga
		probar_charla()
	elif "--cama" in args:
		set_process(false)   # sin la prueba larga
		probar_cama()
	elif "--mueble-puerta" in args:
		set_process(false)   # sin la prueba larga
		probar_mueble_puerta()
	elif "--contorno-mueble" in args:
		set_process(false)   # sin la prueba larga
		probar_contorno_mueble()
	elif "--clic-mueble" in args:
		set_process(false)   # sin la prueba larga
		probar_clic_mueble()
	elif "--sala" in args:
		set_process(false)   # sin la prueba larga
		probar_sala()
	elif "--exposicion" in args:
		set_process(false)   # sin la prueba larga
		probar_exposicion()
	elif "--regalo" in args:
		set_process(false)   # sin la prueba larga
		probar_regalo()
	elif "--marcas-sala" in args:
		set_process(false)   # sin la prueba larga
		probar_marcas_sala()
	elif "--pasillo" in args:
		set_process(false)   # sin la prueba larga
		probar_pasillo()
	elif "--cartel-sala" in args:
		set_process(false)   # sin la prueba larga
		probar_cartel_sala()
	elif "--pasillo-baja" in args:
		set_process(false)   # sin la prueba larga
		probar_pasillo_baja()
	elif "--llegada" in args and edificio == "torre" and "--abandonar" in args:
		set_process(false)   # sin la prueba larga
		probar_abandonar_llegada()
	elif "--llegada" in args and edificio == "torre":
		set_process(false)   # sin la prueba larga
		probar_llegada_torre()
	elif "--llegada" in args:
		set_process(false)   # sin la prueba larga
		probar_llegada()
	elif "--portal" in args:
		set_process(false)   # sin la prueba larga
		probar_portal()
	elif "--salida" in args:
		set_process(false)   # sin la prueba larga
		probar_salida()
	elif "--piso-cazador" in args:
		set_process(false)   # sin la prueba larga
		probar_piso_cazador()
	elif "--piso" in args:
		set_process(false)   # sin la prueba larga
		probar_piso()
	elif "--sujetos-nuevos" in args:
		set_process(false)   # sin la prueba larga
		probar_sujetos_nuevos()
	elif "--pasillo-sos" in args:
		set_process(false)   # sin la prueba larga
		probar_pasillo_sos()
	elif "--minimapa-cosas" in args:
		set_process(false)   # sin la prueba larga
		probar_minimapa_cosas()
	elif "--frases" in args:
		set_process(false)   # sin la prueba larga
		probar_frases()
	elif "--eventos-planta" in args:
		set_process(false)   # sin la prueba larga
		probar_eventos_planta()
	elif "--escondites" in args:
		set_process(false)   # sin la prueba larga
		probar_escondites()
	elif "--galeria" in args:
		set_process(false)   # sin la prueba larga
		probar_galeria()
	elif "--puerta-super" in args:
		set_process(false)   # sin la prueba larga
		probar_puerta_super()
	elif "--tienda-cerca" in args:
		set_process(false)   # sin la prueba larga
		probar_tienda_cerca()
	elif "--puerta-dependienta" in args:
		set_process(false)   # sin la prueba larga
		probar_puerta_dependienta()
	elif "--dependientas" in args:
		set_process(false)   # sin la prueba larga
		probar_dependientas()
	elif "--laberinto" in args:
		set_process(false)   # sin la prueba larga
		probar_laberinto()
	elif "--rodear-muebles" in args:
		set_process(false)   # sin la prueba larga
		probar_rodear_muebles()
	elif "--tiendas-fijas" in args:
		set_process(false)   # sin la prueba larga
		probar_tiendas_fijas()
	elif "--ducha" in args:
		set_process(false)   # sin la prueba larga
		probar_ducha()
	elif "--invernadero" in args:
		set_process(false)   # sin la prueba larga
		probar_invernadero()
	elif "--morgue" in args or "--morgue-evento" in args:
		set_process(false)   # sin la prueba larga
		probar_morgue()
	elif "--dormitorios" in args:
		set_process(false)   # sin la prueba larga
		probar_sala_normal("dormitorios", 5)
	elif "--quirofano" in args:
		set_process(false)   # sin la prueba larga
		probar_sala_normal("quirofano", 5)
	elif "--vertedero" in args:
		set_process(false)   # sin la prueba larga
		probar_vertedero()
	elif "--rrhh-partida" in args:
		set_process(false)   # sin la prueba larga
		probar_rrhh_partida()
	elif "--rrhh" in args:
		set_process(false)   # sin la prueba larga
		probar_huida()
	elif "--vertedero-partida" in args:
		set_process(false)   # sin la prueba larga
		probar_vertedero_partida()
	elif "--servidores-partida" in args:
		set_process(false)   # sin la prueba larga
		probar_servidores_partida()
	elif "--servidores" in args:
		set_process(false)   # sin la prueba larga
		probar_servidores()
	elif "--noticias-torre" in args:
		set_process(false)   # sin la prueba larga
		probar_noticias_torre()
	elif "--volver-torre" in args:
		set_process(false)   # sin la prueba larga
		probar_volver_torre()
	elif "--planta-madre" in args:
		set_process(false)   # sin la prueba larga
		probar_planta_madre()
	elif "--departamentos" in args:
		set_process(false)   # sin la prueba larga
		probar_departamentos()
	elif "--torre" in args:
		set_process(false)   # sin la prueba larga
		probar_torre()
	elif "--especimenes" in args:
		set_process(false)   # sin la prueba larga
		probar_especimenes()
	elif "--zombis-tienda" in args:
		set_process(false)   # sin la prueba larga
		probar_zombis_tienda()
	elif "--zombis-sala" in args:
		set_process(false)   # sin la prueba larga
		probar_zombis_sala()
	elif "--durmientes-planta" in args:
		set_process(false)   # sin la prueba larga
		probar_durmientes_planta()
	elif "--dificultad" in args:
		set_process(false)   # sin la prueba larga
		probar_dificultad()
	elif "--puertas" in args:
		set_process(false)   # sin la prueba larga
		probar_puertas()
	elif "--puerta-aliado" in args:
		set_process(false)   # sin la prueba larga
		probar_puerta_aliado()
	elif "--atasco-puertas" in args:
		set_process(false)   # sin la prueba larga
		probar_atasco()
	elif "--congelados" in args:
		set_process(false)   # sin la prueba larga
		probar_congelados()
	elif "--vueltas" in args:
		set_process(false)   # sin la prueba larga
		probar_vueltas()
	elif "--cientifico-durmientes" in args:
		set_process(false)   # sin la prueba larga
		probar_cientifico_durmientes()
	elif "--cocinas" in args:
		set_process(false)   # sin la prueba larga
		probar_cocinas()
	elif "--cartel" in args:
		set_process(false)   # sin la prueba larga
		probar_cartel()
	elif "--tiendas" in args:
		set_process(false)   # sin la prueba larga
		probar_tiendas()
	elif "--armas" in args:
		set_process(false)   # sin la prueba larga
		probar_armas()
	elif "--guardia" in args:
		set_process(false)   # sin la prueba larga
		probar_guardia()
	elif "--joyeria" in args:
		set_process(false)   # sin la prueba larga
		probar_joyeria()
	elif "--rueda" in args:
		set_process(false)   # sin la prueba larga
		probar_rueda()
	elif "--maestra" in args:
		set_process(false)   # sin la prueba larga
		probar_maestra()
	elif "--llave" in args:
		set_process(false)   # sin la prueba larga
		probar_llave()
	elif "--curas" in args:
		set_process(false)   # sin la prueba larga
		probar_curas_rapidas()
	elif "--suavidad" in args:
		set_process(false)   # sin la prueba larga
		probar_suavidad()
	elif "--hud" in args:
		set_process(false)   # sin la prueba larga
		probar_hud()
	elif "--hudmando" in args:
		set_process(false)   # sin la prueba larga
		probar_hud_mando()
	elif "--escudo" in args:
		set_process(false)   # sin la prueba larga
		probar_escudo()
	elif "--continuar" in args:
		set_process(false)   # sin la prueba larga
		probar_continuar()
	elif "--cargando" in args:
		# (la carga y la entrada ya han pasado al llegar aquí: menu_principal.gd y partida.gd, entrar_de_negro)
		set_process(false)   # sin la prueba larga
		await get_tree().create_timer(0.5).timeout
		Captura.foto("captura-cargando-dentro.png")
		print("Entrada desde la carga: negro al final = %.2f (esperado: 0.00)" % negro.modulate.a)
		get_tree().quit()
	elif "--mutaciones" in args:
		set_process(false)   # sin la prueba larga
		probar_mutaciones_solo()
	elif "--pausa" in args:
		set_process(false)   # sin la prueba larga
		probar_pausa_y_fin()
	elif "--latigazos" in args:
		set_process(false)   # sin la prueba larga
		probar_latigazos()
	elif "--lenguas-bocas" in args:
		set_process(false)   # sin la prueba larga
		probar_lenguas_bocas()
	elif "--lenguas" in args:
		set_process(false)   # sin la prueba larga
		probar_lenguas()
	elif "--golpes-pared" in args:
		set_process(false)   # sin la prueba larga
		probar_golpes_pared()
	elif "--disparos" in args:
		set_process(false)   # sin la prueba larga
		probar_disparos()
	elif "--vecino-gpt" in args:
		set_process(false)   # sin la prueba larga
		probar_vecino_gpt()
	elif "--crio-gpt" in args:
		set_process(false)   # sin la prueba larga
		probar_vecino_gpt("rapido", "crio")
	elif "--puerta-cierra" in args:
		set_process(false)   # sin la prueba larga
		probar_puerta_cierra()
	elif "--disparo-alerta" in args:
		set_process(false)   # sin la prueba larga
		probar_disparo_alerta()
	elif "--reglas-t2" in args:
		set_process(false)   # sin la prueba larga
		probar_reglas_t2()
	elif "--arrojable-alerta" in args:
		set_process(false)   # sin la prueba larga
		probar_arrojable_alerta()
	elif "--atontado-pared" in args:
		set_process(false)   # sin la prueba larga
		probar_atontado_pared()
	elif "--ritmo-bombero" in args:
		set_process(false)   # sin la prueba larga
		probar_ritmo_bombero()
	elif "--crio-carrera" in args:
		set_process(false)   # sin la prueba larga
		probar_crio_carrera()
	elif "--acido-zombis" in args:
		set_process(false)   # sin la prueba larga
		probar_acido_zombis()
	elif "--lento-gpt" in args:
		set_process(false)   # sin la prueba larga
		probar_vecino_gpt("lento", "lento", ["zombi-vecino", "zombi-lento-gpt"])   # (junto al vecino, para ver su tamaño)
	elif "--gordo-real" in args:
		set_process(false)   # sin la prueba larga
		probar_vecino_gpt("venenoso", "gordo", ["zombi-venenoso"])
	elif "--tres-zombis" in args:
		set_process(false)   # sin la prueba larga
		probar_vecino_gpt("normal", "tres", ["zombi-vecina", "zombi-vecino", "zombi-militar"])
	elif "--durmientes" in args:
		set_process(false)   # sin la prueba larga
		probar_durmientes()
	elif "--vigilantes" in args:
		set_process(false)   # sin la prueba larga
		probar_vecino_gpt("vigilante", "vigilante", ["zombi-vigilante", "zombi-vigilante-mujer"])
	elif "--dependienta" in args:
		set_process(false)   # sin la prueba larga
		probar_dependienta_nueva()
	elif "--unas" in args:
		set_process(false)   # sin la prueba larga
		probar_unas()
	elif "--sala-entera" in args:
		set_process(false)   # sin la prueba larga
		probar_sala_entera()
	elif "--entrar-morgue" in args:
		set_process(false)   # sin la prueba larga
		probar_entrar_sala("morgue")
	elif "--entrar-dormitorios" in args:
		set_process(false)   # sin la prueba larga
		probar_entrar_sala("dormitorios")
	elif "--entrar-vertedero" in args:
		set_process(false)   # sin la prueba larga
		Planta.sueltas = ["vertedero"]   # (como con la limpiadora ya rescatada)
		probar_entrar_sala("vertedero")
	elif "--entrar-quirofano" in args:
		set_process(false)   # sin la prueba larga
		probar_entrar_sala("quirofano")
	elif "--entrar-invernadero" in args:
		set_process(false)   # sin la prueba larga
		probar_entrar_invernadero()
	elif "--salas-torre" in args:
		set_process(false)   # sin la prueba larga
		probar_salas_torre()
	elif "--terrario" in args:
		set_process(false)   # sin la prueba larga
		probar_terrario()
	elif "--reina" in args:
		set_process(false)   # sin la prueba larga
		probar_reina()
	elif "--tabiques" in args:
		set_process(false)   # sin la prueba larga
		probar_tabiques()
	elif "--rata" in args:
		set_process(false)   # sin la prueba larga
		probar_rata()
	elif "--durmiente-cientifico" in args:
		set_process(false)   # sin la prueba larga
		probar_engendro("durmiente_cientifico")
	elif "--durmiente-sujeto" in args:
		set_process(false)   # sin la prueba larga
		probar_engendro("durmiente_sujeto")
	elif "--durmiente-secretaria" in args:
		set_process(false)   # sin la prueba larga
		probar_engendro("durmiente_secretaria")
	elif "--durmiente-vecino" in args:
		set_process(false)   # sin la prueba larga
		probar_engendro("normal")
	elif "--durmiente-vecina" in args:
		set_process(false)   # sin la prueba larga
		probar_engendro("vecina")
	elif "--durmiente-arrastrado" in args:
		set_process(false)   # sin la prueba larga
		probar_engendro("lento")
	elif "--durmiente-gordo" in args:
		set_process(false)   # sin la prueba larga
		probar_engendro("venenoso")
	elif "--durmiente-inestable" in args:
		set_process(false)   # sin la prueba larga
		probar_engendro("explosivo")
	elif "--campo-fuerza" in args:
		set_process(false)   # sin la prueba larga
		probar_campo_fuerza()
	elif "--durmiente-unas" in args:
		set_process(false)   # sin la prueba larga
		probar_engendro("unas")
	elif "--durmiente-tentaculos" in args:
		set_process(false)   # sin la prueba larga
		probar_engendro("tentaculos")
	elif "--durmiente-corredor" in args:
		set_process(false)   # sin la prueba larga
		probar_engendro("rapido")
	elif "--durmiente-policia" in args:
		set_process(false)   # sin la prueba larga
		probar_engendro("durmiente_policia")
	elif "--durmiente-militar" in args:
		set_process(false)   # sin la prueba larga
		probar_engendro("durmiente_militar")
	elif "--durmiente-directivo" in args:
		set_process(false)   # sin la prueba larga
		probar_engendro("durmiente_directivo")
	elif "--durmiente-forense" in args:
		set_process(false)   # sin la prueba larga
		probar_engendro("durmiente_forense")
	elif "--durmiente-elite" in args:
		set_process(false)   # sin la prueba larga
		probar_engendro("durmiente_elite")
	elif "--nomuerto" in args:
		set_process(false)   # sin la prueba larga
		probar_engendro("nomuerto")
	elif "--engendro" in args:
		set_process(false)   # sin la prueba larga
		probar_engendro()
	elif "--fuga" in args:
		set_process(false)   # sin la prueba larga
		probar_fuga()
	elif "--durmiente-fuego" in args:
		set_process(false)   # sin la prueba larga
		probar_durmiente_fuego()
	elif "--boca-gatling" in args:
		set_process(false)   # sin la prueba larga
		probar_boca_gatling()
	elif "--gigante" in args:
		set_process(false)   # sin la prueba larga
		probar_gigante()
	elif "--vecina" in args:
		set_process(false)   # sin la prueba larga
		probar_vecina()
	elif "--tentaculos" in args:
		set_process(false)   # sin la prueba larga
		probar_tentaculos()
	elif "--tutorial" in args:
		set_process(false)   # sin la prueba larga
		probar_tutorial()
	elif "--tutorial-mutageno" in args:
		set_process(false)   # sin la prueba larga
		probar_tutorial_mutageno()
	elif "--tutorial-rescate" in args:
		set_process(false)   # sin la prueba larga
		probar_tutorial_rescate()
	elif "--tutoriales-alto" in args:
		set_process(false)   # sin la prueba larga
		probar_tutoriales_alto()
	elif "--tutoriales-torre" in args:
		set_process(false)   # sin la prueba larga
		probar_tutoriales_torre()
	elif "--relato" in args:
		set_process(false)   # sin la prueba larga (la suya ya va: empieza en prueba_comun.gd, antes que esta)
	elif "--mando" in args:
		set_process(false)   # sin la prueba larga (el menú principal ya ha hecho su parte: menu_principal.gd)
		probar_mando()
	elif "--apuntar-mando" in args:
		set_process(false)   # sin la prueba larga
		probar_apuntar_mando()
	elif "--mandoweb" in args:
		set_process(false)   # sin la prueba larga
		PruebaMando.mando_web(self)
	elif "--formas" in args:
		set_process(false)   # sin la prueba larga
		probar_formas()
	elif "--dibujos" in args:
		set_process(false)   # sin la prueba larga
		probar_dibujos()
	elif "--horda-grande" in args:
		set_process(false)   # sin la prueba larga
		probar_horda_grande()
	elif "--registro" in args:
		set_process(false)   # sin la prueba larga
		probar_registro()
	elif "--contacto" in args:
		set_process(false)   # sin la prueba larga
		probar_contacto()
	elif "--brillo" in args:
		set_process(false)   # sin la prueba larga
		probar_brillo()
	elif "--volumen" in args:
		set_process(false)   # sin la prueba larga
		probar_volumen()
	elif "--rendimiento" in args:
		set_process(false)   # sin la prueba larga
		probar_rendimiento()
	elif "--pantalla" in args:
		set_process(false)   # sin la prueba larga
		probar_pantalla()
	elif "--escala" in args:
		set_process(false)   # sin la prueba larga
		probar_escala()
	elif "--camara-abajo" in args:
		set_process(false)   # sin la prueba larga
		probar_camara_abajo()
	elif "--sin-hacer" in args:
		set_process(false)   # sin la prueba larga
		probar_guia_sin_hacer()
	elif "--guiado" in args and "--tercios" in args:
		set_process(false)   # sin la prueba larga
		probar_guiado_tercios()
	elif "--guiado" in args:
		set_process(false)   # sin la prueba larga
		probar_guiado()
	elif "--equilibrio" in args:
		set_process(false)   # sin la prueba larga
		probar_equilibrio()
	elif "--logros" in args:
		set_process(false)   # sin la prueba larga
		probar_logros()
	elif "--dev" in args:
		set_process(false)   # sin la prueba larga
		probar_dev()
	elif "--vida-colores" in args:
		set_process(false)   # sin la prueba larga
		probar_vida_colores()
	elif "--archivador-logros" in args:
		set_process(false)   # sin la prueba larga
		probar_archivador_logros()
	elif "--dosier-carpeta" in args:
		set_process(false)   # sin la prueba larga
		probar_dosier_carpeta()
	elif "--quimico" in args:
		set_process(false)   # sin la prueba larga
		probar_quimico()
	elif "--equilibrio-talentos" in args:
		set_process(false)   # sin la prueba larga
		probar_equilibrio_talentos()
	elif "--talentos-altos" in args:
		set_process(false)   # sin la prueba larga
		probar_talentos_altos()
	elif "--comprar-talentos" in args:
		set_process(false)   # sin la prueba larga
		await probar_comprar_talentos()
		get_tree().quit()
	elif "--mutageno-guardado" in args:
		set_process(false)   # sin la prueba larga
		var escena := get_tree()   # (al abandonar, lo último de la prueba, la partida sale de la escena)
		await probar_mutageno_guardado()
		escena.quit()
	elif eventos.forzado != "":
		set_process(false)   # sin la prueba larga
		eventos.probar(eventos.forzado)
	elif Garaje.activo:   # (--reto: el botón «Reto del día» de «Elige edificio» abre el garaje)
		set_process(false)   # sin la prueba larga
		probar_reto()
	elif Alerta.nivel > 0:
		set_process(false)   # sin la prueba larga
		probar_alerta()
	else:
		contar_planta()
