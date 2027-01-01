# Mapa del código

Una línea o dos por archivo, para saber dónde mirar. Lo fino (números, por qué se hizo así) está en los comentarios
de cada script; lo que se hizo y cuándo, en git. Si algo cambia de sitio o aparece un archivo nuevo, se apunta aquí
en una línea.

## Raíz

- `project.godot`: escena de inicio, pantalla, pixel art nítido, teclas de cada acción, capas de choque.
- `default_bus_layout.tres`: buses de audio. `export_presets.cfg` y `vercel.json`: ver `WEB.md`.
- `api/contacto.js`: el programita de Vercel que recibe los mensajes de «Contáctanos» y abre con cada uno un aviso en
  GitHub (`docs/MENSAJES.md`). Se publica con la web.
- `locale/<idioma>.po` (`en`, `pt_BR`, `de`, `fr`, `ru`, `zh_CN`): las traducciones (el español es el idioma de origen: cada texto del código es su clave). La
  carga `project.godot` (`[internationalization]`) y la pone al día `tools/traducciones.py`. Todo en `docs/IDIOMAS.md`.

## escenas/

- `menu_principal.tscn`: la escena de inicio. `partida.tscn`: Johnny y la pantalla (el mapa lo monta `partida.gd`).
- `partida_prueba.tscn`: la misma con el script de prueba; el menú la abre en vez de la otra con `--captura`.
- `personajes/`: `johnny.tscn`, un `zombi_<tipo>.tscn` por tipo (sus números en el Inspector) y uno por jefe. Los
  shaders: `cintura` (Johnny partido por la cintura al golpear andando, solo para un arma de golpe que no traiga ese
  golpe dibujado entero: las cinco de ahora lo traen, `ataqueandando_<dirección>`, de `tools/golpe_andando.py`, y
  `johnny.atacar` usa ese; `johnny.acompasar_golpe` cambia entre el de pie y el de andando si se para o echa a andar a
  mitad. Si no lo trae, qué es pierna lo dice la imagen
  `assets/sprites/<hoja>-piernas.png` de cada arma de golpe, que saca `tools/piernas.py` y pone `johnny.poner_mascara_piernas`;
  de ella se pintan las piernas de andar y con ella se le quitan las suyas al golpe; prueba: `--captura --ataque-andando`;
  incluye `quemaduras.gdshaderinc` para arder
  como los zombis, `johnny.arder`, y de `Llamas` solo le queda la luz; prueba: `--captura --johnny-ardiendo`; y las manchas de ácido
  de los zombis cuando lleva algo que corroe, `Johnny.CORROEN`: el veneno del gordo, el charco de ácido y la porquería del Glotón,
  M65; prueba: `--captura --reventon`), `destello` + `quemaduras.gdshaderinc` (destello,
  hielo, fuego y ácido de los enemigos; el "vomito" de los bañados por la Gastroenteritis, el estado `vomito` que pone
  su charco, solo para verse, 2 s, prueba `--captura --vomito`; y el "metal" del Gymbro con suplementos, que sube desde los pies y se desconcha
  con "pelado") y `brillo`.
- `armas/`: `bala`, `bala_zombi`, `proyectil`, `charco` y `explosion`; los shaders `llamarada` (lanzallamas: chorro a presión al estilo del "flamethrower" de pixelfx, con piloto azul, lenguas que suben y algo de humo en la punta) y
  `chorro_acido` (lanza ácido) y `chorro_hielo` (lanza hielo: una nube de congelación, bocanadas de niebla que salen sin prisa,
  se hinchan, se juntan y bajan, con cristalitos; el lanza hielo no hace daño, solo congela); el rayo del lanza rayos no tiene: se dibuja a código en `llamarada.gd`.
- `luces/`: `lampara.tscn`, `fuego.tscn`, `luz_suave.tres` y los shaders `niebla` y `suelo_a_oscuras`.

## scripts/

**Las carpetas** (9 dic: antes había 136 scripts sueltos en `scripts/`; abajo se nombran sin carpeta, búscalos aquí):
- `nucleo/`: la partida y lo que la sostiene (`partida`, `partida_guardada`, `guardado`, los autoloads `idioma`,
  `pantalla`, `registro`, `sonido` y `temblor`, `controles`, `calentador`, `eventos`, `historia`, `guia`, `tutoriales`,
  `contacto`, `llegada_torre`).
- `datos/`: tablas y reglas sin dibujo (`armas`, `edificios`, `mejoras`, `mutaciones`, `talentos`, `skins`, `estados`,
  `objetos`, `logros`, `bestiario`, `alerta`).
- `personajes/`: Johnny y lo que comparten todos los cuerpos (`persona`, `sombra`, `cuerpo`, `quemado`, `disuelto`, `barra_zombi`).
- `zombis/`: `zombi` y todos los que heredan de él (`zombi_*`, `elite`, `cientifico_vivo`) y `bala_zombi`.
- `jefes/`: `minijefe`, `portera`, cada jefe y `maniqui_vivo`; `jefes/ataques/`: lo que lanzan o ponen en su sala
  (cuchillos, sartenes, confeti, el helicóptero, los avisos del suelo, el vapor de la rabia…).
- `supervivientes/`: `supervivientes`, `aliado` y el rescate propio de cada uno (`averia`, `barricada`, `escolta`, `hackeo`, `tornos`), con `comunicador` y `dron`, los del informático joven.
- `armas/`: lo que dispara o lanza Johnny (`bala`, `granada`, `granada_40`, `proyectil`, `armas_creadas`, `lanzables`,
  `llamarada`, `goteo`, `fogonazo`, `aura_arma`, `tajo`).
- `efectos/`: partículas, llamas, charcos, explosiones, rayos y ayudas de dibujo (`formas`, `poligono`, `lienzo_pixelado`, `recorte`).
- `mapa/` (también `sala_armas`, `garaje` y `joyeria`), `peligros/`, `luz/`, `ui/` (también `minimapa`) y `pruebas/`, como antes.
- `ui/inventario/`: las 8 piezas de abajo de `ui/inventario.gd` (10 dic; ver `inventario.gd`, más abajo).

**Johnny y sus armas**
- `johnny.gd`: moverse (18 nov: si se queda encajado más de 1 s, `desatascar` lo saca al hueco libre más cercano; `--atasco-johnny`), vida, apuntar y atacar (`tiro`, `blanco_en_linea`), recibir daño (`recibir_dano(cantidad,
  quien, peligro)`; quién le ha quitado vida la última vez queda en `golpe_de`: un enemigo, por su meta `"tipo"`, que
  lee `Bestiario.de` y le ponen al nacer `partida.meter_zombi`, la modista a sus maniquíes y los jefes al mutar; o un
  peligro de `Menus.PELIGROS`: el charco que más quema, `charco_que_quema`, el agua con corriente, el cable pelado o su
  granada, `explosion.de`), tropezar (`caer`) y despertarse tumbado tras una derrota (`despertar`), las skins (`vestir`, y sus ventajas en `arma()`, `ignifugo()`, `devolver()`), la
  munición (`municion`, `reserva()`, `meter_municion()`, `arma_de_caja()`) y el depósito del lanzallamas y el lanza
  ácido (`echar_fuego`, `rellenos()`, `coger_relleno`). `mejoras.gd`: sus atributos.
- `armas.gd`: los números de cada arma (`DATOS`, `PRECIOS`), su hoja y su `boca`, la munición (`MUNICION`) y lo que
  llena cada depósito (`relleno`, `RELLENOS`). El lanza ácido, por dentro, se llama `desintegrador`. El lanza hielo
  (`lanza_hielo`) se llena con la bombona de nitrógeno (`nitrogeno`); su hoja, `tools/hoja_lanza_hielo.py` (la del lanza
  ácido con otros colores), y sus iconos, `tools/icono_lanza_hielo.py` e `icono_nitrogeno.py`. `familia()`:
  cuerpo a cuerpo, A distancia o especial (por dentro, las dos últimas son de tipo `"fuego"`). Las **calidades**
  (`CALIDADES`: Normal, Poco común, Rara y Épica, con su color, su daño, lo de su familia y las piezas que cuesta
  subir a ella en el banco, `coste()`: los arrojables, más baratos; `con_calidad()`, `que_da()`, `al_baul()`,
  `pieza()`): cada arma que lleva Johnny tiene la suya (`johnny.calidades`, `johnny.base()`; lleva una
  de cada arma: `partida.llevar_arma`) y el baúl guarda armas y paquetes de arrojables con la suya. **Durabilidad**
  (9 nov, `nuevas()`): un arma o un montón de arrojables dura la partida en curso y tantas más como su calidad (Normal
  0, Poco común 1, Rara 2, Épica 3); `johnny.quedan`, `lanzables.quedan` y "quedan" en el baúl. Sacarlo del baúl gasta
  una (`estrenar()`, marca "usada"); mejorarlo suma una. Al acabar la partida (ganes, caigas o abandones),
  `Objetos.cerrar_baul` devuelve al baúl lo que lleva con partidas y destruye lo que no tiene (también lo "usado" del
  baúl); el cartel lo dice (`partida.filas_rotas`). También borra **toda la munición del baúl** (`Armas.MUNICION`: balas,
  cartuchos, gasolina…) y la de la mochila no entra al ganar: la munición no pasa de una partida a otra (16 nov). La **fregona mejorada** (15 nov) no se queda en el baúl: se aparta
  en "fregona" del guardado (`Objetos.apartar_fregona`, también la de un guardado de antes que estaba en el baúl) y
  Johnny empieza cada partida con ella, gastando una (`partida.dar_fregona`, con `estrenar`); al quedarse sin partidas se
  rompe (el cartel lo dice) y vuelve la Normal. Si se deja en el suelo, al acabar vuelve igual (`Objetos.cerrar_baul`,
  F22). Prueba: `--fregona-mejorada`. La ficha lo enseña como «Durabilidad: N», el mismo número en el baúl y encima: las partidas que le quedan (`texto_partidas()`, `durabilidad()`). Sin estrenar, de 1 (Normal) a 4 (Épica); al sacarla del baúl baja 1 al momento y con 0, en rojo, es su última partida (16 nov; con el M115 lo que llevabas contaba la partida en curso y decía uno más). Prueba: `--durabilidad`. La **Épica**
  (`EPICA`) trae además un truco de su familia (`TRUCO`, `truco()`): golpe de gracia (cada 4 golpes, uno crítico:
  `johnny.golpear`), balas que atraviesan (`bala.gd`, `atraviesa`, estela morada), estallido (el zombi que mata
  revienta y pasa su efecto: `ArmasCreadas.estallido`, desde `llamarada.gd` y `chorro.gd`) y racimo (2 más pequeños
  al romperse o explotar: `soltar_racimo` de `proyectil.gd` y `granada.gd`). `bala.gd`. Lo que **se ve de la calidad**
  del arma en la mano (`AURA`, `traza()`; la Normal, nada): `aura_arma.gd` (hija de Johnny: la luz del color, el halo y
  las chispas de la punta del arma, que sale de `boca` o, en cuerpo a cuerpo, de `punta`), `tajo.gd` (el haz del
  golpe, que suelta `johnny.golpear` y sigue el `gesto` del dibujo de cada arma: de lado, de arriba abajo, de abajo arriba o recto) y la trazadora de la bala (`bala.calidad`). Se prueba con `--aura` y `--tajos`. Al pasar a un arma Normal, `AuraArma.cambiar` repinta una vez más (`queue_redraw`) para borrar el halo: si no, se quedaba una mancha verde quieta en el suelo (`--luz-verde`).
- `armas_creadas.gd`: lo que hacen las armas con `efecto` (la descarga que aturde y salta, prender, la herida de
  ácido `Herida` y `con_acido`, `QUEMAN`); `chorro.gd`, las gotas de fuego y las chispas (ya no las echa ningún arma).
- `llamarada.gd`: la llama continua del lanzallamas, el chorro del lanza ácido, el rayo del lanza rayos y la niebla del
  lanza hielo (cono, daño cada 0,25 s, empuje, luz; `variante`: "llama", "acido", "rayo" o "hielo". El hielo enfría a los
  zombis, `zombi.enfriar`: azules y lentos (`helor`, `HELOR_*`) y, con "congela" segundos de chorro, congelados "congelado"
  segundos; los copos que caen, `copos`. El rayo se dibuja a código —zigzag, ramitas y
  arcos—, tiene un cono más estrecho (`ABRE_RAYO`), aturde y la descarga salta de un zombi a otro: `buscar_blancos`,
  `electrocutar`). `goteo.gd`: la gota que cuelga de la boquilla del lanza ácido, y la de sangre de la punta de la
  motosierra (`sangra` en `armas.gd`). La **motosierra** (6 nov): golpe lento y fuerte por encima de la cabeza
  (`golpe_dura`: su golpe dura 0,7 s y no 0,5), casilla de 112×112; su hoja sale de PixelLab y la sangre de la espada
  la pinta `tools/sangre_motosierra.py` (receta en `assets/pixellab.json` → `conserje-48-motosierra`); prueba `--motosierra`. La **katana**
  (6 nov): envainada a la cadera; el golpe es desenvainar con un corte de abajo arriba que deja una media luna de luz
  (casilla de 96×96 con los pies en 48,84; receta en `assets/pixellab.json` → `conserje-48-katana`); prueba `--katana`.
  La **gatling** (6 nov): arma a distancia con su propia munición, la cinta de balas (`"cinta"` en `Armas.MUNICION`);
  los cañones giran medio segundo antes de la primera bala (`arranque`; `johnny.gd`: `giro_t`, `girando()`), Johnny
  anda más despacio mientras dispara (`lenta`) y sin el empujón del dibujo (`sin_patada`); usa el fogonazo de la MP5
  (`fogonazo`). Receta en `assets/pixellab.json` → `conserje-48-gatling`; prueba `--gatling`.
  El **lanzagranadas** (6 nov): arma a distancia con su propia munición, las granadas de 40 mm (`"granadas_40"` en
  `Armas.MUNICION`); con `"granada": true` no dispara balas sino `granada_40.gd`, que vuela despacio y revienta al
  tocar a un zombi, una pared o al llegar a su alcance con la explosión de la granada de mano (también a Johnny, como
  mucho `Lanzables.DANO_JOHNNY`). Tambor de 6 que se recarga de una en una (`cartucho`); usa el fogonazo de la escopeta
  y su sonido `"lanzagranadas"`. Receta en `assets/pixellab.json` → `conserje-48-lanzagranadas`; prueba `--lanzagranadas`.
- `lanzables.gd`: molotov, granada, atraedora y congeladora. Desde el 15 nov Johnny no empieza con ninguno (`reiniciar`,
  `inicio` 0) ni los suelta ningún zombi, ni la barricada ni los supervivientes: se compran en la tienda (van al baúl) y
  se sacan del baúl (las pruebas sí empiezan con 2 molotovs y 2 granadas, como antes: `partida_prueba.empezar_prueba`,
  salvo las de `SIN_LANZABLES`). Su tutorial sale con el primero que se consigue (`partida.mirar_tutoriales` y
  `ordenador.comprar_lanzable`). Dentro de un apartamento, al explotar o romperse se oyen como
  un disparo y despiertan a todo el piso, que va a por Johnny (`ruido`, M107, 15 nov: lo llaman `granada.explotar` y
  `proyectil.caer`; prueba `--arrojable-alerta`). Van en **montones** (M18, 28 oct): cada hueco lleva un montón
  de una clave de hasta `MONTON` (2 desde la M74; más con la calidad y el Artificiero o Criogenia: `maximo`). 3 a mano (`mano`, sus cuentas en
  `en_mano`; desde el 16 nov también dos o tres de la misma clave; F cambia el que se lanza, `elegido`, y `tipo` es su
  clave; `poner` los prepara en las pruebas; en el inventario se arrastran de un hueco a otro de la mano: `mover_en_mano`)
  y de repuesto (`REPUESTO`, ninguno desde el 13 nov; `repuesto` y sus cuentas en `en_repuesto`). Sin tope por tipo: se coge mientras quepa (`cabe`, `meter`: primero en sus montones
  sin llenar, luego en uno nuevo). Al acabarse el de la mano entra otro de repuesto (`repasar`, `relevo`: el de su
  clave, uno de su tipo o el primero). Un montón se señala por su sitio, el nombre de su casilla en el inventario
  (`"l1"`, `"e3"`: `clave_en`, `cuantos_en`, `sitio_de`, `quitar`, `mejorar`); `a_la_mano` y `al_repuesto`, por su
  número. Lo que cuesta uno en la tienda (`PRECIOS`). La clave de un montón es el tipo y, si no es Normal, la calidad
  detrás (`"molotov:2"`; `clave`, `tipo_de`, `calidad_de`; el banco lo sube con `mejorar`). Al acabar la partida
  vuelven al baúl los que tienen partidas por delante (la durabilidad: `Armas.nuevas`; los Normales se rompen); allí se
  juntan los del mismo tipo, calidad y partidas en casillas de un montón como el de la mano, con los talentos del guardado
  (`Objetos.monton_arrojables`, `cabe_en_monton`; `Objetos.arrojables_al_baul`, `caben_arrojables`; si sube el Artificiero, los
  llenos no cambian) y salen de montón en montón («Sacar 2»). Se prueba con `--montones` y `--casillas-baul`. A los jefes, el fuego y las explosiones les hacen la mitad (`A_JEFES`,
  `a_jefe`: lo miran `explosion.gd`, `charco.gd` y `proyectil.gd`).
  `granada.gd`: también la atraedora y la congeladora (cada una con su propio dibujo, su icono: `DIBUJOS_PROPIOS`).
  Rebota en las paredes también en el aire (`choque_hasta`, con `mapa.muro_entre`) y en los muebles solo a ras de suelo;
  por eso lanzar de un toque (`mas_cercano`) no le apunta a un zombi tras una pared. Todo lo que vuela en parábola
  (`proyectil.gd`: el molotov de Johnny y lo que lanzan los zombis y los jefes) pasa por encima de los muebles pero no de
  las paredes (hay techo): se rompe contra ellas, de este lado (`mirar_paredes`, y la marca de los jefes ya sale ahí).
  Su explosión (y el congelado de la congeladora) tampoco pasa las paredes (`explosion.paredes`; desde el 10 nov, todas
  las explosiones, también la del zombi explosivo y la de Mezcla explosiva). Ningún daño de Johnny pasa una pared, puerta
  cerrada o barricada (los muebles, sí): el golpe cuerpo a cuerpo, el barrido de Ninja, Pararrayos, la descarga, el
  estallido de las Épicas, el fuego del molotov al romperse y los charcos (de todos, para Johnny y para los zombis) lo
  miran con `ArmasCreadas.tapado`. Se prueba con
  `--granada-pared` (lo demás, con un tabique fino).
- `personajes/combate_nuevo.gd` (23 dic): experimento del cuerpo a cuerpo con la fregona, solo en la sala de pruebas (F10, Pruebas,
  «Combate nuevo»); fuera, `johnny.combate` es null. Prueba: `--captura --combate`.
- `sala_armas.gd`: la sala de pruebas (se va y se vuelve con el panel del F10): la diana, todas las armas,
  las líneas de ayuda, el panel de daño y el baúl de pruebas (`Guardado.baul_prueba`: el de verdad no se toca). Al
  salir, Johnny vuelve a llevar lo que llevaba. Su panel es el del modo dev (`ui/panel_dev.gd`).

**Zombis, jefes y lo que hacen daño**
- `zombi.gd`: la base de todos (perseguir con navegación, zarpazos, arder y el ácido con su shader, `contagiar`,
  `enfurecer`, la furia del grito de la dependienta (18 nov: +25 % de velocidad, de ritmo de ataque y de vida mientras ella viva, ardiendo en rojo con el fuego del shader en rojos, `furia` en `quemaduras.gdshaderinc`; antes, M80, una burbuja dorada), la `diana` de la sala de armas, la señal `herido`). Normal, lento, rápido y vigilante solo cambian
  números en su `.tscn`. Heredan: `zombi_explosivo.gd` («El inestable»: desde el 1 ene, con dibujo de 48 px, `zombi-inestable`, casilla de 96, y sin dinamita: hereda de `zombi_ojos.gd`, al abrir la gabardina se le enciende el núcleo de mutágeno del pecho (`nucleo` en `ojos_mutageno.gdshader`; su luz y su resplandor, `lucir`, que también se ve de espaldas) y su explosión es morada, `mutageno` en `explosion.gd` y `recorte.gdshaderinc`; misma vida, velocidad, mecha y daño; sus cachos (30), más pequeños, verdes y quemados, `cachos-mutados.png`; pruebas `--durmiente-inestable` y `--cachos`. Antes, «El dinamitero», desde el 20 nov: el hombretón de la gabardina rehecho en PixelLab a 112 px y reducido (un cuarto más alto que Johnny, con la cabeza agrandada y la gabardina azul marino), `assets/sources/explosivo-112-gpt/`, ver `docs/ZOMBIS_112.md`; prueba `--explosivo-nuevo`; desde el 19 nov, lo pidió el dueño, revienta sin dejar cuerpo: `caer_muerto` lo esconde y `cachos.gd` lanza 12 cachos de carne de PixelLab, `assets/sprites/cachos-carne.png`, hecha con `assets/sources/zombi-explosivo-gpt/carne.py`, que vuelan hacia todos los lados, sueltan gotas y al caer dejan su mancha y salpicaduras; no atraviesan paredes; en el sitio deja la marca negra de la explosión, `Mancha.quemado`, y encima un reventón de sangre con salpicaduras alrededor; se prueba con `--cachos`; 20 nov: con muchos reventando a la vez daba tirones, sobre todo por la sangre: `Mancha` quita las gotas de más una vez por fotograma y no en cada una, la marca negra sale de una plantilla por radio con las celdas seguidas de una fila en un rectángulo, y las gotas en el aire comparten su consulta de choque; se mide con `--explosivos-carga`; ni los cachos, ni su sangre, ni la marca pasan las paredes: `recorte.gd`, prueba `--explosivo-pared`), `zombi_tentaculos.gd` (desde el 1 ene, con dibujo de 48 px, `zombi-tentaculos`, casilla de 96, y
  hereda de `zombi_ojos.gd`; misma vida, velocidad y daño. Su aviso es la luz de los tentáculos, `carga`, de 0 a 1: se encienden poco a poco mientras
  espera, `ESPERANDO`, a tope en el golpe, `lucir`, y luego se apagan; llega al shader en el verde de `self_modulate`; sin nada rojo en el suelo, y el
  inestable tampoco. El golpe es el de su dibujo (el dueño: nada de tentáculos largos pintados con código, que llegaban a 220): `LARGO` 78, en un
  `ABANICO` hacia donde apuntó. Le protege un campo de fuerza, `efectos/campo_fuerza.gd` (+ `campo_fuerza.gdshader`; solo se ve donde algo choca): las armas a
  distancia y las especiales no le hacen nada (`frena_armas`, que miran con `CampoFuerza.protege`: `bala.gd`, `explosion.gd` con `de_arma`, la del lanzagranadas,
  `llamarada.gd`, que además corta el chorro en el campo, `frenar`, y `armas_creadas.gd`); los golpes y los arrojables, sí. En el garaje del reto «Sin cuerpo a cuerpo»
  no lleva campo, que sería imposible matarlo. El cazador se cubre con el mismo (`docs/CAZADOR.md`). Pruebas `--durmiente-tentaculos`, `--tentaculos` y `--campo-fuerza`),
  `zombi_venenoso.gd`,
  `zombi_dependienta.gd` (grita «¡¡¡AAAHHH!!!» una sola vez al despertar y enfurece a todos los demás zombis que hay (a ella no, `se_enfurece`), hasta que muere; luego pelea como un durmiente más; los jefes y el jefe de seguridad no se enfurecen, `se_enfurece`; `--captura --edificio centro --grito`; su dibujo, desde el 18 nov, el de 112 px de PixelLab; desde el 19 nov (lo pidió el dueño), reducido a la altura de Johnny y con su borde negro (`"reducir"` en su ficha: casilla de 64 con los pies en 32,55, a escala 2 como los zombis de 48), que monta `tools/hoja_112.py` (receta en `docs/ZOMBIS_112.md`) con su animación `grito` en las 8 direcciones, siempre de cara; sale en las tiendas del centro comercial a suertes, una como mucho, y en la de ropa siempre una: si no le toca, `Planta.horda` cambia por ella uno de los de siempre, 19 nov; `--captura --edificio centro --dependientas` lo mira en 200 plantas; `--captura --dependienta` la pone al lado de Johnny y de otros zombis y saca fotos de seis andando hacia él) y `zombi_guardia.gd` (el guardia de la llave maestra, el jefe de seguridad: hasta que ruge no le hace daño nada, `inmune()`, y encima sale «¡INMUNE!» en gris, `zombi.avisar_inmune`; hace la ronda y, al ver a Johnny, ruge una sola vez, siempre de frente a la pantalla, con «¡¡¡GRRR!!!» en rojo encima y su animación `grito` (solo `grito_s`); mientras ruge, Johnny se queda petrificado (`johnny.sin_mandos`, lo mismo que tras un relato: ni anda ni ataca) y dice encima «¡¡¡QUÉ SUSTO!!!» (`partida._al_rugir`, con `gran_aviso`); suena el gruñido del botón JUGAR (`Sonido.grunir`); y va a por él con sus guardias; 17 nov: antes pitaba, huía y se cansaba). Los guardias que trae su rugido (`partida._al_rugir`: `guardias_del_rugido()`, 4 en la planta baja y 2 más por planta) llevan la marca `llamado`, como los vecinos que llama un jefe: al caer no sueltan nada (ni dólares, ni mutágeno, ni munición); solo suelta él, además de la llave maestra (y, en la planta de la Joyería, la llave dorada), un dólar y un mutágeno por cada guardia que llama y uno más (5 y 5 en la planta baja, 7 y 7 en la primera...; `--captura --edificio centro --guardia`). El rugido de GPT (`rugir-<vista>.webp`) lo pasa `zombi_gpt.py` devolviéndole el verde a la piel (`PIEL_GRIS`: GPT se la dio gris) y `zombi.py` lo monta si hay carpeta `rugir/` (solo la vista `south`: solo hace falta `rugir-s.webp`).
  `zombi_elite.gd`, la élite electrocutada de la Sala de servidores (31 dic, idea del dueño; tipo `"durmiente_elite"`; en lo que muta la tropa de élite con
  `hackeo.gd`): junta las manos (`AVISO`) y lanza una descarga, `descarga_rebota.gd`, que rebota dos veces en paredes y muebles, cada vez más floja; entre todos,
  nunca más de `A_LA_VEZ`. Le recorren rayos por la silueta (`efectos/rayos_cuerpo.gd`) y luce a oscuras (`lumbre_elite.gdshader`). Prueba: `--durmiente-elite` y `--edificio torre --servidores`;
  `zombi_fuego.gd`, el durmiente de fuego del laboratorio de Torre Velaria (19 dic; tipo `"durmiente_fuego"`; sale en la fuga): a tiro, coge aire (`AVISO`) y
  escupe por la máscara una bola de fuego que va recta (20 dic, el dueño; antes, una llamarada): `bola_mascara.gd`, que hereda de la del
  bombero (`bola_fuego.gd`) con su dibujo de PixelLab girado a píxeles por su shader, y revienta al dar en Johnny, en paredes o en muebles; `lumbre.gdshader` hace brillar a oscuras las llamas de su dibujo. Prueba: `--captura --durmiente-fuego`.
  `zombi_unas.gd`, la de las uñas (23 nov; desde el 1 ene, una mujer de manos enormes, con dibujo de 48 px, `zombi-unas-48`, en `docs/HERRAMIENTAS.md`): copiado del oficinista (que se quitó del juego el 22 dic, con el escolta), guarda las
  distancias y cada 1-1,3 s (algo más al empezar la partida), si ve a Johnny y hay paso libre, se planta y dispara 3 uñas en abanico (12° entre una y
  otra; `bala_zombi.gd`, forma `"una"`, desde la punta de sus manos, `salida`). Sin zarpazo: acorralado, dispara a quemarropa.
  Sale en todos los edificios desde el nivel 3 (`planta.gd`, `horda`, con el inestable) y en el garaje desde la
  oleada 7 (`garaje.gd`, `tipos`), menos en la horda del pasillo y el garaje de la torre, que solo sacan a los suyos (`Planta.GENTE_TORRE`, engendros y de fuego). Pruebas: `--captura --unas` y `--durmiente-unas`.
  El cuerpo de choque de un zombi no puede ser mucho mayor que el radio de la navegación (18, `mapa.hornear`): si no,
  no cabe por los caminos que le salen. Por eso el del venenoso mide 18 aunque su `radio`, el de los golpes, sea 30.
  `zombi_gigante.gd`, el durmiente grande de la Sala de especímenes (6 dic; escena `zombi_gigante.tscn`, tipo `"gigante"` de `partida.gd`; no sale en ninguna horda: solo del tanque ancho, `especimenes.gd` `soltar_gigante`): hereda de `zombi.gd`, con el cuerpo del Gymbro (desde el 7 dic, verde, desnudo y liso como un maniquí y con las ampollas moradas, como el engendro). Puñetazo de arriba abajo con aviso en abanico (`Aviso.golpe`, 26), salto como el del Gymbro con su círculo rojo (22; si le aturden o le congelan en el aire, le hace efecto al caer), y al pegarle salpica ácido hasta Johnny con su charco (como el Glotón). No se encoge ni tiene muerte dibujada. Su dibujo: GPT (`frente-desnudo.webp`, texto en `texto-gpt-desnudo.txt`; el de antes, con calzoncillos, `frente.webp`) → `py tools/durmiente_grande_referencia.py 160 desnudo` → «Durmiente grande desnudo 160» en PixelLab (id `07b39687-bfec-4f39-81a3-d88d435d189e`; textos y costes, 65 generaciones, en `assets/sources/durmiente-grande-gpt/textos-pixellab-desnudo.txt`; el viejo, «Durmiente grande 160», sigue en PixelLab y sus animaciones en `animaciones-con-ropa/`, fuera de git) → `py tools/hoja_112.py durmiente-grande-gpt` (ficha `hoja.json`: reducido a 0,45, casilla 100; `"ampollas"` las pasa al morado del mutágeno, y `"efectos"` y `"sangre"` quitan las salpicaduras del tiro de la muerte y las rayas blancas del golpe de lado). Prueba: `--captura --gigante`.
  `zombi_cientifico.tscn`, el durmiente científico de la torre y, desde el 1 ene, también de los Apartamentos y su garaje (en `Planta.UNIFORMADOS`), con dibujo de 48 px (`zombi-cientifico-48`, casilla de 96) y los ojos morados que lucen (`zombi_ojos.gd`) (tipo `"durmiente_cientifico"` de `partida.gd`): un durmiente normal
  de zarpazos (`zombi.gd`, sin script propio); sale en la horda del pasillo de la torre (`eventos.gd`, `tipos_horda`), en la de la llegada a la torre, en el invernadero (él solo) y en la sala de pruebas; con su ficha en el bestiario. Prueba: `--captura --durmiente-cientifico`.
  `zombi_sujeto.tscn`, el durmiente sujeto de pruebas de la torre (22 dic; tipo `"durmiente_sujeto"` de `partida.gd`): gente normal que
  Velaria encerró para probar sus medicamentos, con el mono naranja de preso. Igual que el científico: un durmiente normal de zarpazos,
  de momento solo en la sala de pruebas. Prueba: `--captura --durmiente-sujeto`.
  `zombi_secretaria.tscn`, la durmiente secretaria de la torre (22 dic; tipo `"durmiente_secretaria"` de `partida.gd`): una
  secretaria de Velaria con los cascos del teléfono, la blusa blanca de volantes y la falda de tubo. Igual que el científico: una
  durmiente normal de zarpazos; sale en la horda del pasillo de la torre (`eventos.gd`, `tipos_horda`), en la de la llegada a la torre (`llegada_torre.gd`) y en la sala de pruebas. Prueba: `--captura --durmiente-secretaria`.
  `zombi_directivo.tscn`, el durmiente directivo de la torre (22 dic; tipo `"durmiente_directivo"` de `partida.gd`): un directivo
  de Velaria de traje, camisa blanca, corbata rosa y pelo blanco. Igual que el científico: un durmiente normal de zarpazos;
  sale en la horda del pasillo de la torre (`eventos.gd`, `tipos_horda`), en la de la llegada a la torre (`llegada_torre.gd`) y en la sala de pruebas. Prueba: `--captura --durmiente-directivo`.
  `zombi_normal.tscn`, el vecino, desde el 31 dic con dibujo de 48 px como Johnny (`zombi-vecino`, casilla de 112, los pies en 56,78). Es la escena de la que heredan casi todos los durmientes: los que llevan hoja de casilla 96 ponen su propio `offset` (-48, -78). Prueba: `--captura --durmiente-vecino`. `zombi_vecina.tscn`, la vecina, igual desde el 1 ene (`zombi-vecina`, también de 112): `--captura --durmiente-vecina`.
  `zombi_rapido.tscn`, el corredor (tipo `"rapido"`; desde el 1 ene, adulto y con dibujo de 48 px, `zombi-corredor`; antes, el crío, con la misma velocidad, vida y daño): si ve a Johnny va derecho a por él (`directo`) y frena para darse la vuelta. También le lucen los ojos (`zombi_ojos.gd`) y es el que sale con globo en el combate de la mascota. Prueba: `--captura --durmiente-corredor`.
  `zombi_lento.tscn`, el arrastrado (tipo `"lento"`; desde el 1 ene, con dibujo de 48 px, `zombi-arrastrado`, casilla de 80, y la misma velocidad, vida y daño): avanza a tirones (`a_tirones`) y deja rastro de sangre. También le lucen los ojos (`zombi_ojos.gd`). Prueba: `--captura --durmiente-arrastrado`.
  `zombi_venenoso.tscn`, el gordo (desde el 1 ene, con dibujo de 48 px, `zombi-gordo`, casilla de 96, y la misma velocidad, vida y veneno): `zombi_venenoso.gd` hereda de `zombi_ojos.gd`, y a él le lucen también las ampollas, algo menos que los ojos y por todos lados (`ampollas` en `ojos_mutageno.gdshader`). El moco no sale hasta que abre la boca (`BOCA_ABIERTA`). Su charco al morir (`reventon`) va por debajo de los cuerpos. Prueba: `--captura --durmiente-gordo`.
  `zombi_policia.tscn` y `zombi_militar.tscn`, los de uniforme de los Apartamentos (31 dic, el dueño; tipos `"durmiente_policia"` y
  `"durmiente_militar"` de `partida.gd`): durmientes normales de zarpazos, como el vecino (no disparan); los dos, con dibujo de 48 px como Johnny (casilla de 112, los pies en 56,78; el policía, desde el 1 ene). A los cuatro de 48 px (vecino, vecina, policía y militar) les lucen los ojos, morados como el mutágeno de los tanques: `zombi_ojos.gd`, que lleva `zombi_normal.tscn` (a los que heredan de ella y no están en su lista `HOJAS` no les pone nada), y `ojos_mutageno.gdshader`, que los reconoce por el color. Entran en el sorteo de los
  apartamentos (`Planta.UNIFORMADOS`, en `horda`) y de su garaje como el vecino y la vecina, sin límite y desde la planta baja; con su
  ficha en el bestiario y en la sala de pruebas. Pruebas: `--captura --durmiente-policia` y `--durmiente-militar` (cuentan también cuántos salen).
  `zombi_forense.tscn` y `zombi_nomuerto.tscn`, los dos de la morgue de la torre (23 dic; tipos `"durmiente_forense"` y `"nomuerto"` de
  `partida.gd`): el forense, con delantal verde, mascarilla y guantes azules, y el nomuerto, un muerto de los nichos, calvo y con la cabeza cosida, con bata y
  etiqueta en el pie. De zarpazos los dos; el nomuerto (`zombi_nomuerto.gd`), en el evento de la morgue
  (`se_levanta`), se vuelve a levantar al matarlo y solo acaba con él el suelo del incinerador. Pruebas: `--captura --durmiente-forense` y `--nomuerto`.
  `zombi_engendro.tscn`, el engendro de la Sala de especímenes (7 dic, de prueba; tipo `"engendro"` de `partida.gd`): un durmiente normal (`zombi.gd`, sin script propio), flaco, deforme y sin terminar. Es lo único que sale de los tanques pequeños (`especimenes.gd`, `escena()`; 7 dic, el dueño). Sus ampollas, del morado del mutágeno (`"ampollas"` en su ficha). Su dibujo: GPT pasado al verde del vecino con heridas rojas (`tools/engendro_verde.py`) → `py tools/engendro_referencia.py 112` → «Engendro 112» en PixelLab (id `5be4d303-cdde-467e-9cd0-874c1e543267`; textos y costes, 38 generaciones, en `assets/sources/engendro-gpt/textos-pixellab.txt`) → `py tools/hoja_112.py engendro-gpt` (reducido al alto de Johnny, como la dependienta; `"efectos"` en su ficha quita las rayas blancas del zarpazo y el chorro de sangre de la muerte). El zarpazo se rehízo el 7 dic en las 5 direcciones con el mismo gesto (pixminimax, «zarpazo-mm»); sus estelas de colores las quitó `py tools/sin_estelas.py` (rayas finas de colores vivos fuera del cuerpo, y con un recuadro, los arcos gruesos; cómo, en los textos de PixelLab). Prueba: `--captura --engendro`.
  `zombi_rata.gd`, la rata topo obrera del animalario de la torre (20 dic; escena `zombi_rata.tscn`, tipo `"rata"` de `partida.gd`; sale en el animalario, no en las hordas, y en el bestiario). Del tamaño de un perro, verde y con las venas moradas del mutágeno. Ataca por debajo del suelo: `meterse` (cava; hasta medio cuerpo dentro, un golpe se lo corta), `bajo` (la tierra levantada va hacia Johnny a 185, él corre a 210; por debajo de los muebles, de los tabiques y de las puertas cerradas; nada le hace daño: su `radio` pasa a `INTOCABLE`), `temblor` (0,6 s de aviso), `salir` (muerde, 8) y `olisquear` (2,4 s fuera: cuando hay que darle). Dormida, se despierta como todos (si Johnny entra en su habitación o dispara); despierta, si él está en otra habitación va a por él por debajo de los tabiques (`viaje`: no gasta turno; al llegar ataca, si hay turno, o sale a unos pasos de él, `hueco_cerca`); mientras va enterrada, `partida.rescatar_atascados` no la saca del muro. La reina hace lo mismo. Prueba: `--captura --edificio torre --tabiques` (`--arriba`). Como mucho `turnos` (4) atacando a la vez (sus números van en variables porque la reina los cambia); las demás le rondan. La tierra (agujero, surco y bulto): `efectos/tierra_topo.gd` (`TierraTopo`), dibujada por `tools/rata_topo_tierra.py`. El dibujo: `assets/sources/rata-topo-gpt` (ids, textos y costes en `textos-pixellab.txt`). Prueba: `--captura --edificio torre --rata` (y `--gif`). (22 dic, el dueño) Antes de salir, el montón de tierra crece hasta donde llega su mordisco y se pone rojo (`efectos/suelo_topo.gd`, con `recorte_brilla.gdshader` para que se vea a oscuras), en lugar del círculo rojo; el círculo sigue ahí sin pintar (`Aviso.oculto`) porque es como lo ve el bot. La reina, igual, el doble de grande.
  `zombi_reina.gd`, la reina de las ratas topo, mutada (20 dic; hereda de `zombi_rata.gd`; escena `zombi_reina.tscn`, tipo `"reina"`; sale de su terrario, `terrario_reina.gd`, o suelta en la sala de pruebas). El doble de grande y el mismo ataque por debajo del suelo, más lento (150), con más daño (20, y lanza a Johnny hacia donde no haya un mueble) y un aviso el doble de ancho (92). **Con placas**, los golpes le rebotan («¡CLONC!», le llega `REBOTA`, la décima parte, sin sangre) y el fuego le hace la mitad, menos mientras `olisquear` (3,2 s: cuando hay que darle); no baja de media vida (`morir` lo impide): ahí se le rompen (`romperse`: no se le puede hacer nada mientras). **Herida** (`quedarse_herida`: cambia de hoja), todo le duele, pero va más deprisa (115 andando, 178 por debajo) y avisa y olisquea menos. No se congela del todo ni Ninja la mata de un golpe. Vida 260 (provisional). Sus dos hojas solo tienen los dibujos hacia el este: `mirar_hacia` les da la vuelta (`flip_h`). El dibujo: GPT (`assets/sources/rata-reina-gpt`) → PixelLab (ids, textos y 108 generaciones en `textos-pixellab.txt`) → `tools/rata_reina_limpiar.py` → `tools/hoja_112.py`. Prueba: `--captura --edificio torre --reina` (`--gif`).
  `barra_zombi.gd`: su barrita de vida. `sombra.gd`: la sombra de los pies de todos (una imagen por tamaño, compartida, y por debajo de los personajes, `z_index` -1, para que se dibujen juntas: con hordas grandes, en la web, ahorra mucho).
  `tentaculo.gd` (`Tentaculo`; se pinta con `trozos`, no con `draw_circle`: en la web se atascaba, ver `docs/WEB.md`): el tentáculo largo que pega, pintado con código, de los
  latigazos del gerente mutado (el zombi de tentáculos ya no lo usa): levantado y enroscado durante el aviso, estirado como un látigo en el golpe; avisa
  con lo mismo que las cargas de los jefes (`Aviso`, la franja de flechas) y, como ellas, se para en las paredes
  y los muebles (`apuntar`). Cada uno le da sus colores, sacados de su hoja (`PALETA`: contorno, capas y
  ventosas, de aro o de puntitos), y sus medidas; los del zombi, oscurecidos como su dibujo en el juego (el
  shader de los zombis multiplica el dibujo por sí mismo y salen más oscuros que en la hoja).
  `lengua.gd` (`Lengua`, hereda de `Tentaculo`): las lenguas del latigazo del Glotón y de la criatura del
  científico (19 nov, para que el golpe no se vea plano: `sombra()` en el suelo por debajo del jefe, `estela()` clara
  mientras salen disparadas y `chasquido()` en cada punta al pegar, el "latigazo" de `efecto_suelo.gd`, hecho con
  pixelfx en `tools/pixelfx/latigazo.js`; las del Glotón, más gruesas). Encima de las capas, la carne: dos venas
  moradas que culebrean, bultos y ampollas amarillas como los granos del Glotón (`con_detalles`; cada lengua, los suyos).
  En los fotogramas del golpe del Glotón (5 a 8) se borraron las lenguas de PixelLab, que chocaban con estas
  (`tools/gloton_sin_lengua.py`), y lo que eso dejó (agujeros en la boca, hilos oscuros colgando, trocitos sueltos) se limpió
  el 21 nov con `tools/gloton_restos.py`. En los de la criatura (3 a 8), lo que sobresalía del cuerpo de las suyas se borró con `tools/criatura_sin_lengua.py` (21 nov; las que cuelgan por delante del pecho se quedan). Lo mismo (franja de aviso, se paran en las paredes, capas con los colores de su hoja, sin ventosas
  y con el contorno de un píxel, `borde`), pero con otra forma: en el aviso no se pintan (las enrosca su dibujo) y
  en el golpe salen disparadas de la boca (`BOCAS`, medida en cada fotograma del golpe, del 5 al 8, en cada dirección: la lengua sigue a la cabeza;
  `boca()`), caen
  sobre el aviso culebreando y se recogen por el mismo camino (`lanzada`). Se prueban con `--lenguas`. Las del Glotón y las de la criatura, y su sombra, se pintan en un `LienzoPixelado`
  (`lienzo_pixelado.gd`, 21 nov): un visor a mitad de tamaño que se enseña al doble sin suavizar, para que cada píxel
  de la lengua mida lo mismo que uno de su dibujo y caiga en su cuadrícula (pintadas a 1 × 1 se veían más finas que él).
  Las 8 direcciones de cerca, con `--lenguas-bocas` (y `--lenguas-bocas --de-criatura`).
- `portera.gd`: la jefa por defecto, por estados.
- `minijefe.gd`: lo común de los jefes (vida y barra, enfadarse a media vida, llamar zombis, `danar()`,
  `quitar_vida()`, `morder()`, la embestida con su `franja()` y el atontado). El vapor de la cabeza al enfadarse
  (también el de la portera) es `vapor_rabia.gd`; todos los avisos en el suelo de los jefes son `aviso.gd` (los
  pinta el shader `escenas/personajes/aviso.gdshader`, en cuadraditos de pixel art): las cargas (flechas que se
  encienden hasta la pared; también los latigazos de tentáculos y lenguas), los golpes, saltos y círculos (se
  llenan hacia fuera; pueden llegar hasta las paredes, cambiar de color y llevar ondas; con `oculto`, no se pintan
  pero siguen ahí para el bot, como el del aspirado del Glotón mientras aspira; los golpes cuerpo a cuerpo, los saltos de la mascota y del Gymbro, el círculo de la portera y la onda de
  la criatura, `Aviso.golpe`, se cortan donde chocarían con una pared o un mueble, porque no los atraviesan: solo
  dan a Johnny si no está `Aviso.tapado`, un rayo de la capa 1), las barras rectas (alfileres, rayas de los disparos: contratos, cuchillos y bolas de fuego de la
  criatura; se cortan donde el disparo se pararía en una pared o un mueble y ahí acaban en la estrella de las
  cargas; `Aviso.alcance`, medido en cada fotograma con un círculo del ancho de la barra y la capa 1). El cono del
  giro del bombero se llena de lado, hacia donde girará, con flechas dentro que corren hacia ahí (`flechas`) y, como las marcas en el suelo de lo que
  lanzan los jefes (`proyectil.gd`: molotovs, sartenes, probetas, cafés y cubos, que son un `Aviso.abanico` aplastado),
  un estilo más flojo (`sutil`; el borrador, en `tools/pixelfx/_giro.js`). Los golpes, círculos y barras van con el estilo del borrador A de pixelfx
  (`tools/pixelfx/aviso-a.js` y `_aviso.js`, que no se exportan: solo para probar ideas): toda la zona oscura desde el
  principio, con dos bordes (el de dentro late cada vez más deprisa), el relleno de color con su frente claro y un
  fogonazo blanco justo antes de pegar (`relleno()` y, en las rayas finas, `hilo()`, con contorno oscuro). Se prueban con
  `--golpes`, `--franja`, `--avisos`, `--marcas`, `--disparos` (las barras junto a la pared y en campo abierto) y
  `--golpes-pared` (cada golpe, salto y onda con Johnny tras la pared, y su aviso cortado). Heredan:
  - Apartamentos: `gloton.gd` (+ `lengua.gd`; su aspirado avisa con el abanico rojo de siempre, cortado en el borde de
    la elipse o en la pared, `puntas_aspirado`, y al aspirar el aviso se oculta y se ve el aire, pintado con código en la
    cuadrícula de los píxeles, `pintar_aire`: polvo y arcos de succión por el suelo, corrientes que se juntan y se
    retuercen al entrarle en la boca y un remolino en ella, más cuanto más fuerte aspira; prueba: `--captura --jefe
    gloton --aire`), `gymbro.gd` (+ `pesa.gd`; con los suplementos se vuelve de metal, que se desconcha según pierde armadura y revienta
  en esquirlas al acabarse, con los sonidos "acero", "metalizar" y "chatarra"; prueba: `--captura --jefe gymbro --metal`), `bombero.gd` (+ `bola_fuego.gd` y `chorro_fuego.gd`, el fuego de los conos del giro: bocanadas de pixelfx que vuelan hasta la pared, se aplastan contra ella y acaban en humo; las balas rebotan en el borde de su burbuja, `bala.rebotar`, con un fogonazo y una onda, `bombero.onda_en`).
  - Centro comercial: `antidisturbios.gd` (rehecho el 21 nov, `docs/JEFES_CENTRO.md`: dos fases; con escudo no baja de media vida y se le agrieta al estrellarse cargando contra las taquillas de su oficina, `jefe-antidisturbios` en el catálogo, con islas de `pasillo` propio; a la 3ª revienta y pasa a la fase 2. Lanza `pelota_goma.gd`, que rebotan y se acumulan y se rompen de un disparo, `bala.gd`, y botes de gas, el proyectil `gas`, que deja una nube, `nube_gas.gd`, con el humo de pixelfx `efecto_suelo` "gas"; sin escudo, `barrido_electrico.gd`, olas de chispas de pared a pared que solo se pasan por el hueco (esquivando, también dan), y el combo de 3 porrazos con la porra clavada; al reventar el escudo cambia a la hoja `jefe-antidisturbios-sin`, otro offset; `--captura --edificio centro --jefe antidisturbios --muro`), `cocinero.gd` (rehecho el 23 nov, `docs/JEFES_CENTRO.md`: su Cocina central, `jefe-cocinero` en el catálogo, tiene tres fogones o freidoras en cada pared y la olla gigante en medio, el mueble `bigpot` puesto con `en_medio`; va a removerla y se cura por cada saco de ingredientes que quede, `saco_ingredientes.gd`, y sin ninguno se pone enfermo; el suelo de rejillas, `suelo-rejilla`, `ESTILO_TIENDA` "jefe-cocinero" en `mapa.gd`; el damero, `fogones_damero.gd`, cuadros de 4×4 casillas con las llamas de pixelfx `efecto_suelo` "fogon-llamas"; sartenes que rebotan, `sarten_rebota.gd`; a media vida, la hoja `jefe-cocinero-sin`, la cruz, la ola de aceite, `ola_aceite.gd`, el combo y la lluvia, `cuchillo.gd` (un cuchillo de cocinero de 22×6 píxeles girado de antemano en 32 posiciones para que los píxeles sigan rectos, con estela y sombra al volar y un temblor al clavarse); `--captura --edificio centro --jefe cocinero --banquete`; la sala, `--cocina`), `modista.gd` (rehecha el 24 nov, `docs/JEFES_CENTRO.md`, «El desfile»: se esconde entre los maniquíes de su Taller de costura y solo ella respira; cada maniquí lleva un señuelo, `Senuelo`, del grupo "zombis", que si le pegas y no es ella revienta en alfileres; tira carretes que dejan hilos, `hilo_modista.gd`, que enredan y con «¡A TENSAR!» barren la sala girando sobre su carrete y atan a Johnny (el estado "atado", `estados.gd`), y solo se cortan a golpes (`johnny.gd` `golpear`; los gordos, con dos); la nube de retales de pixelfx `efecto_suelo` "retales"; a media vida se apagan las luces y sale el foco, `foco_modista.gd`, que la congela a ella y para a los maniquíes vivos, `maniqui_vivo.gd`; corre de pared a pared con las tijeras; a oscuras ataja golpes y contesta, el tirón, el desfile de alfileres, hilos invisibles y los maniquíes vivos con sus mismos ojos; `--captura --edificio centro --jefe modista --desfile`),
    `mascota.gd`.
  - Torre Velaria: `directora.gd` (la directora de Recursos Humanos, + `cae_encima.gd`: su sello gigante y las cajas de cartón,
    que caen del techo con su marca en el suelo; el sello «despide» a Johnny, `johnny.despedir()`: unos segundos sin el arma de
    fuego. Su Despacho de Recursos Humanos, `jefe-directora` en el catálogo, con muebles fijos de la torre; prueba
    `--captura --edificio torre --jefe directora --despacho`). `informatico.gd` (el informático: tira teclados en abanico,
    `teclado.gd`; el cortocircuito, `cortocircuito.gd`: franjas del suelo que dan corriente por turnos, con chispitas antes; el
    apagón de su sala unos segundos, `Luz.evento`; enfadado se «reinicia» junto a otro armario. Pinta las lucecitas de los armarios
    de servidores, que lucen a oscuras. Su Centro de datos, `jefe-informatico` en el catálogo: pared de armarios y filas sueltas,
    `islas`; prueba `--captura --edificio torre --jefe informatico --datos`). `presentador.gd` (el presentador: el grito al
    micrófono, un cono en el suelo y una onda que empuja; los focos de su sala, cuyo haz sigue a Johnny y, si los mira, ponen la
    pantalla blanca; los cañones de confeti, `confeti.gd`, que revientan donde estaba Johnny. Sienta a su público de secretarias y directivos (`Planta.EMPLEADOS`)
    en las butacas, `sentado` en `zombi.gd`: no se despiertan solos, el apuntado automático no los elige y, enfadado, los levanta a
    todos; si muere, se desploman con él. Su Plató de presentaciones, `jefe-presentador` en el catálogo: escenario con pantalla,
    atril y focos en la pared de arriba y filas de butacas, `islas` con `arriba`; prueba
    `--captura --edificio torre --jefe presentador --plato`). `becario.gd` (el becario: corre a la fotocopiadora más cercana y,
    con un destello, salen sus copias, `copia_becario.gd`, iguales pero sin sombra y más claras, que mueren de un golpe y no
    pegan hasta que se enfada; él se cambia de sitio con una y es el único que se refleja en el frontal de las fotocopiadoras
    cercanas. El carrito del correo, dibujado con código, embiste por una franja roja, `embestir` de `minijefe.gd`. Los vasos de
    café, `"cafe"` en `proyectil.gd`, dejan el charco `"cafe"` de `charco.gd`, que resbala. Si muere, las copias se deshacen en
    papeles. Su Sala de fotocopias, `jefe-becario` en el catálogo: tres fotocopiadoras, impresoras, archivadores y lámparas arriba,
    fuentes y plantas a los lados y dos filas de escritorios, `islas` con `arriba`; prueba
    `--captura --edificio torre --jefe becario --fotocopias`).
  - Jefes finales de la azotea, que mutan a media vida (`mutar()`) y al caer llaman a `fin_del_edificio()`:
    `gerente.gd` (+ `contrato.gd`; los tentáculos del mutado, `tentaculo.gd`: salen de tres puntos de su
    espalda, `RAICES`, y se mueven con el cuerpo en cada fotograma del latigazo, `MUEVE`) y `cientifico_jefe.gd`
    (el doctor Salas; las lenguas de la criatura, `lengua.gd`; lo seguido que ataca la criatura se mide con `--criatura`). `helicoptero.gd`: el que llega al final (su cuerpo,
    `helicoptero.png`, de GPT con `tools/helicoptero_gpt.py`, que le quita las aspas; los rotores y la luz de la aleta, por código) y suelta su escalera de cuerda sobre
    el helipuerto; al llegar Johnny a ella (`agarrada`) se acaba el edificio (`partida.subir_al_helicoptero`). Con
    `aterrizar` se posa en el helipuerto en vez (`posado`): la llegada a la torre.
- **La llegada a Torre Velaria** (6 dic): `llegada_torre.gd` (la monta `partida.llegada_torre` la primera vez, mientras
  `llegada_pendiente()`: hasta superarla, "llegada_torre" en el guardado; la cinemática en la azotea, solo una vez,
  "llegada_azotea"). La cinemática en la azotea del centro (el helicóptero se posa, la escolta, la media luna; Esc la
  salta) y el evento del pasillo de la Planta 14 (alarma, `neon_torre.alarma`; tres tandas de durmientes por la izquierda, sujetos de pruebas, científicos, secretarias y directivos desde el 22 dic; al
  caer la primera élite, la llave de las esposas, la MP5, solo con su cargador, y el bate; los durmientes de la horda no sueltan
  munición, meta "sin_municion"; al acabar, la tarjeta de nivel 1 como la llave de la
  planta, y `tiene_tarjeta()` ya es cierto, y la alarma sigue para siempre (19 dic); su dibujo, `assets/ui/iconos/tarjeta.png`, de GPT con `tools/muebles_gpt.py`,
  en el suelo y en la mochila de la torre). Johnny va solo mientras tanto (`johnny.escena`, `escena_meta`, `esposado`), con las
  manos vacías (`poner_sin_armas`: la hoja `conserje-manos`, `py tools/superviviente.py conserje-manos`). Llega sin skin
  (`Skins.poner("")`): sin ninguna hasta que se ponga una en la taquilla. Al irse de la
  azotea, la fila pasa por encima del aire acondicionado y baja por el hueco hasta la puerta (`recorrer`).
  `elite.gd` (`tropa_elite.tscn`): la tropa de élite de Velaria, un zombi por dentro (las armas le hacen daño) que no
  persigue a nadie: anda en las escenas y en "combate" dispara ráfagas a los durmientes; sus balas no le dan a otra élite
  ni empujan ni paran (`bala.sin_encoger`, `Zombi.sin_encoger`). Los durmientes van a por la élite más cercana
  (`Zombi.objetivo`). Su hoja, `py tools/superviviente.py tropa-elite`. Prueba: `--captura --edificio torre --llegada`.
- `bala_zombi.gd` (el agua sucia de la portera, gotas de pixel art, rojiza si está enfadada; el polvo de su giro; los
  alfileres de la modista; las uñas de hueso de la de las uñas,
  `dibujar_una`), `salpicadura.gd`
  (lo que salpica una gota al chocar y su manchita, que se seca), `proyectil.gd` (lo que va en parábola: moco, lejía, molotov del bombero, sartén, probetas) y
  `explosion.gd` (lo que se ve es la explosión de pixelfx: `tools/pixelfx/explosion.js`, una copia de "small-explosion" más
  grande y sin las piedras ni la tierra, que caían en raya vista desde arriba, ni la raya del suelo que brillaba y se quedaba sola al final, opción "marca", 20 nov; la exporta `exportar_explosion.mjs` en
  `explosion.png` y `explosion-brillo.png`, con sus dos capas; las pequeñas, a la mitad; la del inestable, morada con los mismos dibujos, `mutageno`. Prueba: `--captura --explosion`).
- `recorte.gd` (10 nov): ningún efecto se pinta encima de las paredes ni al otro lado. La explosión, los de pixelfx
  (`efecto_suelo.gd`, salvo los golpes contra la pared), los charcos, las quemaduras, la ceniza y las partículas llevan
  uno de sus materiales (`escenas/armas/recorte.gdshader`, y `recorte_suma` para las capas de brillo). El mapa, al
  montarse, le pasa sus muros como una máscara de un punto por casilla, y cada píxel solo se pinta si entre el centro
  del efecto y él no hay muro (por las puertas abiertas, sí pasa). Lo que sube (explosión, llamas) se mira a la altura
  del suelo: se corta en las paredes de los lados y la de abajo, pero por delante de la de arriba se sigue viendo, como
  un personaje. Prueba: `--captura --efectos-pared`. Desde el 20 nov, también lo que vuela con su altura (modo
  "vuela", `recorte_vuela.gdshader`: los cachos del zombi explosivo llevan su altura en el rojo del color): cada píxel mira
  el suelo de debajo, lo tapa la cara del tabique de delante (`cara_pared.gd`, 96 de alto) y no se ve por encima de la de
  detrás. Para lo que no usa ese shader, lo mismo en `Recorte.muro_en`, `techo` y `tapa` (las gotas en el aire de
  `particulas.gd` chocan con el techo y las tapa la cara; las de `Mancha` no se pintan en una casilla de muro).
  `Mancha.sangre` lleva el recorte "suelo". Prueba: `--captura --explosivo-pared`.
  Desde el 20 nov (lo pidió el dueño: que nada atraviese las paredes), también el cuerpo de un zombi muerto: el shader
  de los zombis (`destello.gdshader`) y su copia que brilla (`brillo.gdshader`) incluyen `recorte_cuerpo.gdshaderinc`,
  que mete el recorte en los huecos `VERTICE` y `RECORTE` de `quemaduras.gdshaderinc`. Va apagado y `zombi.recortar_cuerpo`
  lo enciende al morir, en el modo "aire" (en vida no hace falta: choca con las paredes, y así no cuesta nada). Y el
  charco de sangre del que muere a tiros o golpes (`Mancha.charco`), las brasas y el humo de los quemados y sus restos
  (`quemado.gd`, también los del ácido). Prueba: `--captura --muerto-pared` (un gordo y un vecino muertos contra la pared).
- `poligono.gd` (11 nov): un polígono de color pintado con `draw_polygon`. **No usar `Polygon2D` para nada que cambie
  cada fotograma** (el rayo de la linterna, la pantalla de la tele): en la web de Godot 4.7.2, al redibujarse con los
  mismos puntos actualiza su malla atando los índices al búfer equivocado y Chrome llena la consola de avisos de WebGL
  («element array buffers can not be bound to a different target», «bufferSubData: no buffer»). Es un fallo de Godot
  (godotengine/godot#124726), arreglado para la 4.8; con ella se podría volver a `Polygon2D`.
- `charco.gd` (todos los charcos) y `estados.gd` (lo que hacen: veneno, frío, calambrazo, tirado, `frenado`...).
  Los líquidos (veneno, ácido, vómito, lejía, agua, aceite y café; también el agua con corriente de Electrónica, `peligros/agua.gd`) se pintan
  igual, con `Charco.preparar_liquido` y `pintar_liquido`: cuadraditos de un píxel del dibujo (`GOTA`), contorno oscuro, bandas
  que se mecen, luz de arriba a la izquierda y un brillo en vetas; el agua, con anillos de ondas (`pintar_ondas`).
  Los cuadraditos los pinta la tarjeta gráfica (11 nov): `Charco.hacer_dibujo` los guarda una vez en una textura (un texel por
  cuadradito) que lleva un hijo `Sprite2D` del charco, y `escenas/armas/liquido.gdshader` hace con ella lo mismo que hacía el
  código; cada vez solo se le pasan el tiempo (`t`) y lo que lleva hecho (`e`). El fuego del molotov y del aceite, igual, con
  `fuego_suelo.gdshader` (sus llamas y ascuas las sigue pintando el charco). Los dos llevan el recorte de las paredes del
  charco (`recorte.gdshaderinc`) y precisión alta (`highp`, para los móviles), y están en `calentador.gd`. Antes costaban
  0,7 ms cada charco y 1,1 ms cada fuego cada vez que se pintaban; ahora, casi nada (`--charcos` lo mide: «Pintar charcos»).
  El fuego (molotov, el del aceite al arder y el de la cocina del restaurante, `peligros/fuego.gd`), el aceite hirviendo del cocinero y la porquería del Glotón (`peligros/porqueria.gd`,
  quieta: se pinta una vez) van con el mismo cuadradito y el mismo dibujo.
  El gordo (`zombi_venenoso.gd`) revienta al morir: `efecto_suelo.gd`, tipo `reventon` (la corona y las gotas de veneno, hojas de pixelfx) y
  el charco grande `reventon`, con burbujas gordas como las de "toxic-puddle" (`charco.pintar_burbujas_gordas`).
  `efecto_suelo.gd` hace los efectos de pixelfx que salen una vez en el suelo (sus tres hojas y el precalentado para que
  el primero no pare el juego); los otros tipos son `gases`, la nube del Flatulento (`mutaciones.gd`), del tamaño de su radio,
  y `molotov`, la botella al romperse (`proyectil.llamarada`: el chasquido, la gasolina que prende, llamas, chispas y
  cristales que saltan y resbalan; un efecto hecho para el juego, `tools/pixelfx/molotov.js`, exportado con
  `exportar.mjs`; se precalienta al lanzarla). Prueba: `--captura --molotov`.
  Y `sangre` (roja), `sangre-verde` (el venenoso) y `sangre-morada` (el de tentáculos): el zombi que muere de un golpe fuerte
  (un crítico, uno que empuja como una explosión, `Zombi.MUERTE_FUERTE`, o uno que le sobra media vida: `zombi.muerte_fuerte`)
  revienta en sangre (`partida.sangre`): un efecto hecho para el juego, `tools/pixelfx/reventon-sangre.js` y sus colores
  `-verde.js` y `-morada.js`; se precalienta al aparecer el primer zombi de cada color. Prueba: `--captura --reventon-sangre`.
  Y `chispazo`: la electricidad al dar a un zombi (M50), el `zap-hit` de pixelfx desde arriba (`tools/pixelfx/chispazo.js`):
  un nudo de rayitos a la altura del cuerpo, chispas que hacen eses y una quemadura de helecho en el suelo. Lo sueltan el
  lanza rayos en cada zombi que toca (`llamarada.golpe_de_rayo`; se precalienta al sacarlo) y `ArmasCreadas.rayo`.
- `relampago.gd` (`Relampago`): el rayo que salta de un sitio a otro (la descarga de un zombi a otro, el estallido de las
  Épicas de rayo y Pararrayos; lo suelta `ArmasCreadas.rayo`, con el chispazo donde da). Dibujado a código como los rayos de
  pixelfx: zigzag partido por la mitad con ramas, borde, cuerpo celeste y centro blanco, rehecho 20 veces por segundo y fuera
  en 0,22 s. Prueba: `--captura --chispazos`. El rayo continuo del lanza rayos (`llamarada.trazar_rayo`, en cada paso, y
  `dibujar_rayo`) se traza y se entinta con lo mismo (`Relampago.trazar`, `pintar_con` y `disco`): es la "tormenta" del
  borrador A de pixelfx (`tools/pixelfx/rayo-tormenta.js`, con `_rayo.js`): tronco con fogonazo blanco de vez en cuando,
  dos hebras finas que cambian a otro ritmo, nudos de luz que corren hacia los zombis, latigazos a los lados y un nudo que
  chisporrotea en la boca y en cada zombi, con un halo que suma luz (`llamarada.halo`). Prueba: `--captura
  --pistola-electrica` (con `--rafaga`, fotos seguidas del rayo para hacer un GIF).
- Escarcha (M51; `efecto_suelo.gd`, `escarcha` y `escarcha-zombi`): la congeladora ya no explota en fuego. Su explosión
  (`explosion.gd`, `helada`) hace el mismo daño pero suelta el estallido de escarcha de pixelfx (`tools/pixelfx/escarcha.js`,
  a la escala de su radio), con luz fría y sin quemadura en el suelo. Cada zombi que se congela (la congeladora y la cámara
  frigorífica, `zombi.congelar`) suelta la pequeña (`escarcha-zombi.js`). La congeladora usa el congelado de verdad
  (`zombi.congelar`: azul hielo con el shader, el dibujo parado, copos; cuenta para Mezcla explosiva). Prueba: `--captura --escarcha`.
  Y `deshielo`: cuando se le acaba el congelado (`zombi.deshelar`), el hielo revienta en trozos
  (`tools/pixelfx/deshielo.js`, la idea del `ice-shatter` de pixelfx), con su sonido (`deshielo`).
  Mientras está congelado le envuelve el `bloque-hielo` (15 nov; `tools/pixelfx/bloque-hielo.js`, el bloque facetado del
  `ice/freeze`): un `EfectoSuelo` hijo del zombi con `bucle` (tras formarse, repite sus últimos fotogramas hasta que se
  quita). Añicos: un golpe o una bala a un congelado lo mata de una vez (número azul hielo y esquirlas en vez
  de sangre): `zombi.reventar_hielo`: sin cuerpo ni sangre, el efecto `anicos` (`tools/pixelfx/anicos.js`)
  y un charco de agua que solo se ve y se seca (`charco.gd`, `deshielo`). Prueba: `--anicos`.
  Los jefes (`Minijefe` y la portera) llevan su frío aparte (`hielo_jefe.gd`, `HieloJefe`): se enfrían a la mitad,
  se congelan solo 2 s (con el mismo bloque, más grande), congelados todo golpe es crítico y, al deshelarse, 3 s sin
  frío. Prueba: `--lanza-hielo` (el Gymbro) y `--anicos` (la portera).
- Golpes de los jefes (M58; `efecto_suelo.gd`, `pisoton` y `golpe-pared`, con la idea del `dirt-explosion` de pixelfx):
  el pisotón (`tools/pixelfx/golpe-suelo.js`: polvo, grietas, una onda por el suelo y cascotes) al aterrizar el Gymbro y
  la mascota y en el puñetazo del científico, a la escala de su zona (`EfectoSuelo.ONDA_PISOTON`); y el golpe contra la
  pared (`golpe-pared.js`: nube de yeso y cascotes) en `minijefe.estrellarse`. Se precalientan en `minijefe._ready`.
  Prueba: `--captura --impactos` (`--golpes` es otra: el aviso de los golpes cuerpo a cuerpo).
- La llamada de la atraedora (M52; `efecto_suelo.gd`, `llamada`): en cada pitido (`granada.gd`), dos ondas amarillas que
  se abren por el suelo y el ring-ring del despertador (`tools/pixelfx/llamada.js`); va de hija de la granada. Como pita
  cada vez más deprisa, las ondas también. Prueba: `--captura --llamada`.
- El lanzallamas y el lanza ácido al dar (M59 y M60; `efecto_suelo.gd`): en cada pellizco (`llamarada.quemar`), en cada
  zombi tocado, `chorro-fuego` (una bocanada que lo lame y sube) o `chorro-acido` (gotas, burbujas y vapor), y, si el chorro
  se corta en una pared, `pared-fuego` o `pared-acido` (más anchos; el ácido chorrea). Un efecto con cuatro versiones:
  `tools/pixelfx/chorro-golpe.js`, `-acido.js`, `chorro-pared.js` y `-acido.js`. Se precalientan al sacar el arma.
  El lanza hielo, `chorro-hielo` y `pared-hielo` (niebla que cae, esquirlas que escarchan el suelo y cristalitos:
  `chorro-golpe-hielo.js` y `chorro-pared-hielo.js`, el tipo "hielo" de `chorro-golpe.js`).
  Pruebas: `--captura --lanzallamas`, `--desintegrador` y `--lanza-hielo`.
- Recoger y curar (M53 y M56; `efecto_suelo.gd`): `recoger`, el destello dorado al coger algo del suelo (`billete.gd`:
  billetes, lanzables, objetos, armas y munición; `tools/pixelfx/recoger.js`), y `curacion`, la médica cura a Johnny
  (`aliado.curar`; `curacion.js`, rehecha en la M66: un círculo de luz verde con un anillo a sus pies, una columna de luz que
  le sube alrededor, cruces con borde y chispitas, de hijo de Johnny; ya no hay raya de la médica a Johnny). Prueba: `--captura --recoger-curar`.
- El desfibrilador (M55; `efecto_suelo.gd`, `desfibrilador`): cuando Johnny cae con el talento y vuelve con toda la vida
  (`johnny.recibir_dano`), dos descargas en el pecho (rayitos, chispas y un anillo eléctrico) y luego un latido verde de
  electrocardiograma sobre la cabeza (`tools/pixelfx/desfibrilador.js`, de hijo de Johnny). Se precalienta en
  `johnny.preparar_fogonazo` si tiene el talento. Prueba: `--captura --desfibrilador`.
- Elegir una mutación (M54; `efecto_suelo.gd`, `mutar`, en vez del anillo morado de antes): en `partida.elegir_mutacion`,
  Johnny se enciende de morado, dos hebras de ADN le suben enroscadas, ondas blandas por el suelo y burbujitas
  (`tools/pixelfx/mutar.js`, de hijo de Johnny). Se precalienta al abrir el recuadro. Prueba: `--captura --mutaciones`.
- El recuadro de elegir mutación (`menus.mutacion`, desde el 16 nov): arriba la frase del virus como el grito de la llave
  (letra pixelada a 32 con contorno, en blanco) y «¡¡¡DIFERENTE!!!»; dos tarjetas-botón con el dibujo grande del efecto
  (`assets/ui/mutaciones/<id>.png`, 100×100 a escala 2, de GPT con `tools/muebles_gpt.py`) y, debajo y fuera, el nombre y
  lo que hace con la letra lisa. Se elige con el ratón, 1 y 2 o el mando. La prueba `--mutaciones` saca también
  `captura-mutacion-larga.png` con las dos explicaciones más largas, para ver que no se sale en ningún idioma.
- El rugido de los jefes (M57; `efecto_suelo.gd`, `rugido`): en su presentación (`ui/presentacion.gd`), al gritar, ondas
  de sonido que salen de la cabeza (con borde oscuro, para que se lean en cualquier suelo), un destello rojizo y una onda
  de polvo a sus pies con piedrecitas (`tools/pixelfx/rugido.js`). Va junto al jefe, no de hijo (hay jefes que crecen);
  los que entran escondidos (la Modista) no lo llevan. Prueba: `--captura --presentacion` (`captura-presentacion-rugido.png`).
- Los tentáculos de Tentacular (M29; `efecto_suelo.gd`, `tentaculos`, en vez del anillo morado): cuando la mutación
  empuja (`mutaciones.actuar`), seis tentáculos le salen a Johnny de la cintura, restallan ondulando hasta donde llega el
  empujón (escala: su radio / `EfectoSuelo.RADIO_TENTACULOS`), dan en el suelo (onda y baba) y se recogen enroscándose; los
  que van hacia arriba de la pantalla, detrás de él (`tools/pixelfx/tentaculos.js`, de hijo de Johnny). Se precalienta en
  `mutaciones._physics_process`. Prueba: `--captura --tentacular` (`--tentaculos` es la del zombi de tentáculos).
- `fogonazo.gd`: el fogonazo de pixelfx de los disparos de Johnny (pistola, MP5 y escopeta; lo suelta `johnny.disparar`).
  Dos partes con su color y su brillo: la llama, ya girada en 9 ángulos (hacia la izquierda, dada la vuelta; la pistola
  con 2 formas y la MP5 con 3, que se turnan) y el humo, en 5 rumbos y sin girar (siempre sube). Se ordena como las balas
  y se precalienta al coger el arma (`johnny.preparar_fogonazo`). El fogonazo dibujado en las hojas de Johnny sigue
  debajo. Prueba: `--captura --fogonazos`. También los supervivientes que disparan (`aliado.disparar`, con
  `Aliado.FOGONAZO_ARMA`): el policía, el de la pistola, y el militar, el de la MP5; se precalienta al aparecer
  (`aliado.preparar_fogonazo`). Prueba: `--captura --fogonazos-aliados`.
- `chispa.gd`: la chispa de pixelfx ("hit-spark") de las balas al dar a un zombi (la suelta `bala.chocar`): del color de
  la estela (normal, crítica, cada calidad; la Épica que atraviesa, morada), más pequeña con los perdigones, en 5
  direcciones (hacia la izquierda, dada la vuelta) y con las chispas cayendo al suelo. Por encima de los personajes.
  Contra las paredes sigue `impacto.gd`. Se precalienta con el fogonazo. Prueba: `--captura --chispas`.
- La trazadora de las balas (`bala.gd`, `_draw`), en código y no con hojas para que valga para cualquier ángulo y color:
  el cuerpo gordo de siempre y, como el "bullet-tracer" de pixelfx, una cola fina que se enfría, parpadea y acaba a
  trozos, y chispitas que suelta y caen (`mover_chispitas`). Prueba: `--captura --trazadora`.
- `peligros/`: `peligros.gd` (sus números y dónde va cada uno al generar la planta). Del centro comercial: `frio.gd`,
  `fuego.gd`, `agua.gd` (con `arreglar()`) y `cuadro.gd` (18 nov: la palanca se baja con {usar}, con `zona_usar.gd` y su contorno amarillo, no al acercarse). De las habitaciones de los jefes de los Apartamentos:
  `porqueria.gd` (Glotón), `tropiezos.gd` (mancuernas del Gymbro, cubos de la portera: sus dos dibujos, `cubo-de-pie.png` y `cubo-volcado.png`, salen de `tools/cubos.py`; la mancuerna, `mancuerna.png`, de `tools/mancuernas.py`, y la dibuja `Pesa.dibujar`, de `pesa.gd`, que usan también las pesas que lanza el Gymbro; se prueba con `--gimnasio` y `--pesas`; al tropezar, Johnny se cae de espaldas, se queda tumbado y se levanta con sus dibujos de PixelLab, sin el arma: `johnny.caer`, hoja `conserje-48-caida`, que monta `tools/caida.py`, y la de cada skin, `tools/caida_skins.py`; se prueba con una skin con `--skin X`), `cerco.gd` (bombero) y
  `luz_jefe.gd` (la luz fija de esas habitaciones) y `bidones.gd` (M16: tres bidones de pie en la elipse limpia, de fuego en la
  del Glotón y de ácido en la del bombero, `Peligros.bidones`; se empujan como los muebles, con `zona_usar.gd` y su contorno,
  ruedan en línea recta hacia el jefe y, si le dan, lo atontan 5 s, `Minijefe.atontar`, y revientan en su charco; si no,
  contra la pared. De un solo uso. Contra la burbuja del giro del bombero no le hacen nada. Dibujos `bidon-<fuego|acido>[-tumbado].png`,
  de `tools/bidones.py`: de GPT si está `assets/sources/bidon-…-gpt.webp`, si no, provisionales. Prueba:
  `--captura --jefe gloton --bidon` o `--jefe bombero --bidon`).
  El viento del ventanal roto, las cámaras de seguridad y el gas de las rejillas de los antiguos departamentos de Torre
  Velaria se **borraron** el 31 dic (el dueño: no se van a usar); si hicieran falta, están en git antes de ese día.
  **Sala de especímenes** (6 dic, `peligros/especimenes.gd`; tipo `especimenes` de `Tienda.TIPOS`, sala diáfana de 50×30 con suelo/pared/techo de GPT, `tools/especimenes_gpt.py`): 8 tanques de mutágeno (muebles `tanque`/`tanque_roto`, `tools/tanques_especimenes.py`; los cristales que saltan al reventar, `assets/sprites/cachos-cristal.png`, los recorta `py -I tools/cristales_especimenes.py` de la hoja de GPT) con un engendro cada uno (`zombi_engendro.tscn`; 7 dic, el dueño: solo engendros) y el panel de mandos; el científico vivo (`cientifico_vivo.gd`, un Zombi por dentro como las élites, grupo "primero") se gira y dice «¿¿¿TÚ QUIÉN ERES???», vuelve al panel («¡¡¡NO SÉ QUÉ ESTÁ PASANDO!!!», una pausa y «¡¡¡NO PUEDO CONTENERLOS!!!»: 19 dic, el dueño, `FRASES`), revientan los tanques y se encoge pidiendo ayuda (`AYUDA`); Johnny sigue sin poder moverse, con la cámara en él, hasta que los durmientes le matan (20 dic, el dueño; como mucho `ESPERA_MAX`); si le matan, cae con la animación `morir`. En la pared de arriba, cuatro luces de alarma (`ALARMAS`, donde había un armario de datos) con la sirena: fuerte hasta que empieza la pelea y después floja, como en el pasillo. Su suelo, sus muros y la cara de la pared van a trozos de 12 casillas (`mapa.gd`, `partir` y `poner_caras`): Godot alumbra cada dibujo con 16 luces como mucho. Detrás del panel, el tanque ancho (`tanque_ancho`) revienta a la vez y suelta al durmiente grande (`zombi_gigante.gd`). En la pared lucen, sin oscuridad (capas `-luz`, `tools/luces_especimenes.py`), las lucecitas verdes y rojas de los armarios de bases de datos (`armariodatos`) y las mirillas de mutágeno de las tuberías de los lados (`tubosala`) y la rayita morada de los conectores de las mangueras (`anclaje`); el panel de mandos (de frente y por detrás) tiene lucecitas que parpadean y una pantalla con una gráfica: su capa `-luz` trae 8 cuadros uno al lado del otro y `luz_mueble.gd` los turna (vale para cualquier mueble: si la capa mide varias veces el ancho del dibujo, `mueble.gd` le pone esos cuadros). La cinemática sale una sola vez (20 dic, el dueño; "cinematicas" en el guardado): en las demás salas se empieza justo después (`ya_reventados`), sin parar a Johnny. Prueba: `--captura --edificio torre --especimenes` (y `--arriba`), y la sala vacía con `--departamentos --tipo especimenes`.
  **Laboratorio** (9 dic, tipo `laboratorio` de `Tienda.TIPOS`; no confundir con el de la planta 10, `laboratorio.gd`): del
  tamaño de la Sala de especímenes (50×30) y con su mismo suelo y pared en todo él (`Mapa.ESTILO_TIENDA` `<estancia>-laboratorio`).
  Desde el 9 dic, en **siete estancias** como un laboratorio farmacéutico de verdad (su plano, `Tienda.PLANOS` `laboratorio`, letras
  `G C D F H U` de `Tienda.LETRAS`; nombres en `Tienda.NOMBRES`): arriba, el **Laboratorio de I+D** (`investigacion`), la **Sala limpia
  de producción** (la sala grande, uso `tienda`: se llama así por el `"venta"` de su tipo) y el **Control de calidad** (`calidad`);
  abajo, la **Cámara fría y almacén** (`camara_fria`; sin el frío de la `camara` de las tiendas), el **Vestuario y esclusa**
  (`esclusa`: se entra por él y su puerta del fondo da a producción, en línea con la entrada) y, en la parte sucia, sin pasar por
  producción, el **Lavado y esterilización** (`lavado`, se abre al vestuario) y la **Sala de residuos** (`residuos`, se abre al
  lavado). Producción tiene puerta a I+D, a control de calidad y a la cámara fría. Sus muebles de GPT, limpios (`lab*` del
  catálogo, `Catalogo.SALAS` `<estancia>-laboratorio`; `tools/muebles_gpt.py`): en producción, las cabinas robóticas, las líneas
  de envasado con su panel, los brazos robóticos y las cabinas de guantes; en calidad, los microscopios, los tubos de ensayo y
  las sillas; en I+D, las campanas, dos estanterías de reactivos y los reactores; en la cámara fría, las otras dos estanterías y
  los contenedores de cápsulas; el vestuario, el lavado y los residuos, vacíos (se les harán muebles de GPT). Las estancias con
  un tabique encima llevan también los tubos de luz de la torre en él (`mapa.poner_neon_tabiques`). Sale en cada planta en la
  segunda puerta normal (`Planta.generar`); en su puerta (si es de las de arriba), el cartel del matraz. Prueba: `--captura
  --edificio torre --departamentos` (`--tipo laboratorio`, solo el laboratorio: dice si el plano está bien, los muebles de cada
  estancia y saca `captura-torre-laboratorio-<lado>-<estancia>.png`, Johnny en cada una; `captura-torre-pasillo-laboratorio.png`, su puerta).
  **Animalario** (20 dic, tipo `animalario` de `Tienda.TIPOS`; en la partida desde ese día, `Planta.SALAS_TORRE`): donde Velaria prueba con ratas topo desnudas. Del tamaño del laboratorio, con su
  suelo, su pared y sus puertas de acero, en **cinco estancias** (`Tienda.PLANOS` `animalario`, letras `W Y N J`): el **Vestuario**
  (`vestuario`, se entra por él), la **Sala de colonias** (la grande, uso `tienda`, en línea con la entrada), la **Sala de ensayos**
  (`ensayos`), la **Sala de necropsias** (`necropsia`) y la **Cuarentena** (`cuarentena`, la única sin otra salida); se da la vuelta
  entera del vestuario a colonias, ensayos, necropsias y vestuario. Los tubos de luz de las colonias son rojos (`Mapa.LUZ_ROJA`,
  `neon_torre.gd` `rojo`). Sus muebles, de GPT (`anim*`, `tools/muebles_gpt.py`, originales en `assets/sources/animalario-gpt`; sus textos, en `texto-gpt.txt`):
  en las colonias, la estantería de jaulas entera y reventada (`animjaulas`, `animjaulas_rota`)
  y, en la pared de arriba, el muro de colonias, las cajas de las ratas unidas por tubos (`animcolonia`, `animcolonia_rota`);
  en el centro, el terrario con la reina dormida (`animterrario`, con su luz dentro y sus pilotos: `tools/luces_laboratorio.py`), y su
  versión reventada y vacía (`animterrario_rota`). **La reina sale** (20 dic, `peligros/terrario_reina.gd`, peligro `terrario`): al
  entrar no hay ni una rata y las puertas de dentro no se abren (`cerrar_puertas`), menos la del vestuario a las colonias. Al pasarla Johnny, saltan las alarmas de las cinco estancias (`ALARMAS`, apagadas hasta entonces: `Mapa.alarmas_animalario`), encima del terrario se lee en rojo «¡¡¡SOBRECARGA EN EL SISTEMA!!!» (`letrero`), el terrario se
  llena de mutágeno (pintado por código, `pintar`), ella se pone verde dentro (`terrario-reina-mutada.png`, de `tools/terrario_reina.py`), raja
  el cristal en tres golpes y revienta: cae delante de un salto (`zombi_reina.gd`, `saltar_desde`) y a pelear. Con ella salen las 18 obreras (`SITIOS`, por
  todas las estancias menos el vestuario): las de las colonias, del suelo (`brotar`) y despiertas; las demás, dormidas hasta que Johnny entre o dispare (a golpes, no). Y se abren las puertas de dentro. Mientras viva la reina,
  por cada obrera que cae viene otra de 3 a 5 s después, por debajo del suelo desde otra estancia (`reponer`; con la marca `llamado`: no suelta nada). La cinemática (Johnny quieto y la
  cámara en el terrario, 8 s), solo la primera vez (`cinematicas`, `"reina"`); en los demás animalarios se empieza como queda al acabar (`ya_salida`): terrario roto, puertas sin cerrar y todas dormidas, la reina también. Hasta que sale, `sitio.fuga`: ni limpio ni
  abierto. Para jugarlo: F10 → «Viajar» → Torre Velaria → «Animalario» (ahí la cinemática sale siempre y no se apunta). Su suelo va
  en cuadros (`partir`), que no le cabían las luces. Prueba: `--captura --edificio torre --terrario` (`--arriba`, `--gif`);
  y, en la pared de arriba, a la derecha, el puesto de vigilancia (`animpuesto`: la cámara de los túneles y una gráfica que corre,
  `ONDAS` de `tools/luces_laboratorio.py`), y dos carros de comida (`animcarro`). Las otras cuatro estancias
  (`Catalogo.SALAS`, `<estancia>-animalario`) llevan muebles del laboratorio (`lab*`) y cuatro suyos: la mesa de necropsias (`animnecropsia`), las jaulas
  de aislamiento con su filtro de aire, en la cuarentena (`animfiltro`), y en ensayos, la mesa de operaciones con la lámpara encendida
  (`animoperaciones`; `BOMBILLAS` de `tools/luces_laboratorio.py`) y la báscula (`animbascula`); y el fregadero de necropsias (`animfregadero`), el del laboratorio más grande. El centro y el paso entre puertas, libres: ahí puede salir el
  científico muerto. Prueba: `--captura --edificio torre --departamentos --tipo animalario` (y `--abiertas`).
  **Morgue** (22 dic, tipo `morgue` de `Tienda.TIPOS`; en la partida desde el 23 dic, `Planta.SALAS_TORRE`): una horda de secretarias y forenses (`Planta.SOLO_DE`) y luego su evento. Suelo, pared,
  puertas y luz del laboratorio, en **cuatro estancias** (`Tienda.PLANOS` `morgue`, letras `r a i`, en minúscula): la **Recepción de cuerpos**
  (`recepcion`, se entra por ella), el **Depósito de cadáveres** (la grande, uso `tienda`), la **Sala de autopsias** (`autopsias`) y la **Sala del
  incinerador** (`incinerador`). Muebles (`mor*`, de fotos del dueño y GPT; textos en
  `assets/sources/morgue-gpt/`): los cajones (`morcajones`, `morcajones_abierto`), que llenan la pared de arriba del depósito; la camilla
  (`morcamilla`); la mesa de autopsias y su lámpara (`mormesa`, `morlampara`); el mostrador (`mormostrador`); el incinerador, con el fuego
  temblando (`morincinerador`, `FUEGO` de `tools/luces_laboratorio.py`), y las bolsas (`morbolsas`).
  El suelo del incinerador (`peligros/fogones_suelo.gd`) es de rejillas como la cocina del cocinero, de 3×3 casillas (`suelo-rejilla-chica`,
  `fogon-llamas-chico`), menos la franja de los muebles, y quema igual, en damero (`FogonesDamero`), cada
  9 s mientras Johnny está dentro y hasta limpiar la sala; quema a Johnny (12) y también a los durmientes (12 y siguen ardiendo).
  **Su evento** (23 dic, el dueño; `peligros/morgue.gd`): muertos todos, la puerta sigue cerrada (`sitio.pendiente`, `partida.gd`) y Johnny lo dice al
  probarla; al volver al depósito, doce nomuertos se levantan de las camillas (`morcamilla_vacia`, de `tools/camilla_vacia.py`) y salen de los
  cajones; se levantan una y otra vez hasta que los pilla el suelo del incinerador (`FogonesDamero.quemar_zombis` → `quemar_del_todo`), y solo
  entonces cuentan y dan premio. Con dos levantados sin quemar a ninguno, una pista; con otros dos, la segunda.
  Se juega en F10 → «Viajar» → Torre Velaria → «Morgue». Pruebas: `--captura --edificio torre --morgue` y `--morgue-evento`; su puerta, `--entrar-morgue`.
  **Dormitorios de ensayo** (25 dic, tipo `dormitorios` de `Tienda.TIPOS`; en la partida desde ese día, `Planta.SALAS_TORRE`; en su puerta,
  el cartel de la cama, `tools/cartel_dormitorios.py`): una sala normal, sin evento (el dueño), con una horda solo de sujetos de pruebas (`Planta.SOLO_DE`). Suelo, pared,
  puertas y luz del laboratorio, en **cinco estancias** (`Tienda.PLANOS` `dormitorios`, letras `g d o c`): el **Ingreso de sujetos** (`ingreso`, se
  entra por él), el **Dormitorio común** (la grande, uso `tienda`), los **Aseos y duchas** (`duchas`), la **Sala de observación** (`observacion`) y
  la **Habitación de aislamiento** (`aislamiento`, la única sin otra salida, se abre a observación).
  Muebles (`dor*`, de fotos del dueño y GPT, `tools/muebles_gpt.py`; textos en `assets/sources/dormitorios-gpt/`): la cama de hospital, hecha y
  deshecha (`dorcama`, `dorcama_deshecha`), el monitor con su gotero (`dormonitor`, con los latidos corriendo), las taquillas (`dortaquillas`), el inodoro
  (`dorinodoro`) y el puesto de vigilancia (`dorpuesto`); lo que luce, en `tools/luces_laboratorio.py`. Los demás, del laboratorio, la morgue y los
  vestuarios. Se juega en F10 → «Viajar» → Torre Velaria → «Dormitorios de ensayo»
 . Pruebas: `--captura --edificio torre --dormitorios`; su puerta, `--entrar-dormitorios`.
  **Quirófano** (25 dic, tipo `quirofano` de `Tienda.TIPOS`; en la partida desde el 26 dic, `Planta.SALAS_TORRE`; en su
  puerta, el cartel de la mesa con su lámpara, `tools/cartel_quirofano.py`): una sala normal, sin evento (el dueño), con una horda de forenses, que hacen de cirujanos, y sujetos de pruebas
  (`Planta.SOLO_DE`). Suelo, pared, puertas y luz del laboratorio, en **cinco estancias** (`Tienda.PLANOS` `quirofano`, letras `p l b n`): el
  **Preoperatorio** (`preoperatorio`, se entra por él), la **Sala de operaciones** (la grande, en medio, uso `tienda`), el **Lavado de cirujanos**
  (`lavado_cirujanos`), el **Almacén de gases** (`gases`) y la **Reanimación** (`reanimacion`).
  Muebles (`qui*`, de fotos del dueño y GPT, `tools/muebles_gpt.py`; textos en `assets/sources/quirofano-gpt/`): la mesa de operaciones (`quimesa`),
  la máquina de anestesia (`quianestesia`, con sus líneas corriendo), el robot cirujano (`quirobot`, justo detrás de la mesa, con los brazos encima),
  la mesa del instrumental (`quiinstrumental`), el fregadero (`quifregadero`) y las jaulas de bombonas (`quibombonas`, de adorno: no explotan); lo que
  luce, en `tools/luces_laboratorio.py`. Los demás, del laboratorio, la morgue (la camilla, vacía) y los dormitorios. Se juega en F10 → «Viajar» → Torre Velaria → «Quirófano»
 . Pruebas: `--captura --edificio torre --quirofano` (`probar_sala_normal`, la misma de los dormitorios); su puerta, `--entrar-quirofano`.
  **Sala de servidores** (31 dic, tipo `servidores` de `Tienda.TIPOS`; en la partida desde ese día; con el evento de `hackeo.gd`): donde se
  rescata al informático joven. Con él por rescatar sale **solo en su planta** (`Planta.tienda_fija`), con la tropa de élite y la escena; desde que vive en los trasteros entra en el
  sorteo con las demás (`Planta.sueltas`) y la guardan 16 élites electrocutadas (`Planta.ELITES`), sin escena. Prueba: `--servidores-partida`. Suelo, pared, puertas y luz del laboratorio, en **cinco estancias** (`Tienda.PLANOS`
  `servidores`, letras `k t v h`): el **Control de accesos** (`accesos`, se entra por él), la **Nave de servidores** (la grande, uso `tienda`), el
  **Cuarto eléctrico** (`electrico`), la **Climatización** (`climatizacion`) y la **Sala de programación** (`programacion`, la del informático, con una
  sola puerta). Se juega en F10 → «Viajar» → Torre Velaria → «Sala de servidores». Prueba: `--captura --edificio torre --servidores`. Los muebles (`ser*`, de las fotos del
  dueño: `tools/muebles_gpt.py` y `tools/servidores.py`) están en `Catalogo.SALAS` (`tienda-servidores`, `accesos-servidores`…) y las
  rejillas, en `PANELES_TIENDA` (`mapa.gd`): del centro de la de la nave (`Hackeo.REJILLA`) sale el gas. El arco de seguridad son dos
  muebles, uno por columna, para pasar por debajo; los puestos de la élite (`Hackeo.PUESTOS`) van en los pasillos entre armarios.
  **Zona de residuos** (31 dic, tipo `vertedero` de `Tienda.TIPOS`; en la partida desde ese día): donde se rescata a la limpiadora de noche (idea del dueño; `supervivientes/masa_residuos.gd`,
  id `limpiadora`). Como la de servidores: con ella por rescatar, solo en su planta; después, a sorteo (`Planta.sueltas`), con la masa en medio de la nave y sin escena (`Planta.horda`). No tiene ordenador: `salas_de_torre`
  no deja una planta sin ninguno, y si la página del dosier no cabe en otra sala, va en esta (nunca en la nave ni con ella). Prueba: `--vertedero-partida`. `zombis/zombi_masa.gd` (tipo `"masa"` de `partida.gd`) aporrea su puerta, que aguanta siempre, hasta que Johnny le pega o se le arrima; cada cuarto de vida que
  pierde se divide en dos (1, 2, 4 y 8: `TAMANOS`, con su vida, velocidad, daño y ritmo) y ataca con un lengüetazo que avisa. Su dibujo, de GPT, en cuatro tamaños (`tools/masa_gpt.py`); la primera, algo más alta que el durmiente grande. Todas sus animaciones,
  de PixelLab (`assets/sources/masa-gpt/`; `tools/masa_hoja.py` monta `masa-0.png` a `masa-3.png`): reposo, andar, dividirse, morir y el lengüetazo en ocho direcciones, que llega hasta donde se ve la punta (`PUNTAS`).
  `masa.gdshader` solo enseña su casilla y la estrecha en las puertas y junto a las paredes. La que se divide no muere: pasa a ser una de las dos, y solo cuentan las ocho
  últimas. Con todas muertas se abre la puerta y se une. Su dibujo, de GPT y animado en PixelLab (`assets/sources/superviviente-limpiadora-gpt/`, hoja
  `superviviente-limpiadora160`; el bote que vuela, `tools/lejia_bote.py`). Su habilidad, la lejía (`supervivientes/lejia.gd`, `aliado.tirar_lejia`): empapa a los tres durmientes más cercanos (`zombi.lejia`,
  × `Zombi.CON_LEJIA` de daño) y no vuelve a tirar hasta 12 s después de que muera el último. Suelo, pared, puertas y luz del laboratorio, en **cinco estancias** (`Tienda.PLANOS` `vertedero`, letras `e m x u`): la **Recogida de residuos**
  (se entra por ella), la **Nave de contenedores** (33 × 15, uso `tienda`), el **Depósito de mutágeno**, la **Sala de la compactadora** y el **Cuarto de la limpieza**
  (`utiles`, una sola puerta, a la nave). Sus muebles, `Catalogo.SALAS` `<uso>-vertedero` (en la nave, solo contra la pared: ahí se pelea). Se juega en F10 → «Viajar» → Torre Velaria → «Zona de residuos». Prueba: `--captura --edificio torre --vertedero`.
  **Recursos Humanos** (31 dic, tipo `rrhh` de `Tienda.TIPOS`; en la partida desde ese día, `Planta.sueltas`): donde empieza el rescate de la secretaria (id `recepcionista`, idea del
  dueño; `supervivientes/huida.gd`), detrás de una cristalera (`cristalera.gd`: el marco, de GPT; ella, el cristal y las grietas, detrás). En **seis estancias** (`Tienda.PLANOS` `rrhh`, letras `q f y j s`): la
  **Oficina general** (30 × 18, uso `tienda`, se entra por ella), la **Ventanilla** (la de ella, con una sola puerta), el **Despacho de dirección**, el **Archivo de personal**, la
  **Sala de reuniones** y la **Sala de descanso**. Siempre con la entrada abajo (`Planta.SOLO_PUERTA_ARRIBA`), y por eso nunca
  en la misma planta que el invernadero. Sus muebles, `Catalogo.SALAS` `<uso>-rrhh`; las noticias, en uno de los puestos (`Planta.TELE_EN`). Diez secretarias y directivos aporrean el cristal (con la física
  parada) hasta que Johnny los llama. Se juega en F10 → «Viajar» → Torre Velaria → «Recursos Humanos». Pruebas: `--captura --edificio torre --rrhh` y `--rrhh-partida`.
  **Invernadero** (20 dic, tipo `invernadero` de `Tienda.TIPOS`; en la partida desde el 22 dic, `Planta.SALAS_TORRE`; con una
  horda solo de durmientes científicos (`Planta.SOLO_DE`; 22 dic, el dueño) y la planta madre, sin planta trampa: lo decidió el dueño; en su puerta, el cartel de la flor): donde Velaria cultiva la flor del VD-7. Del tamaño de las demás, con el suelo, la pared,
  las puertas y la luz blanca del laboratorio (el dueño: ni niebla ni luz morada), en **cuatro estancias** (`Tienda.PLANOS` `invernadero`, letras `M I S`): el
  **Vestíbulo de trasplantes** (`trasplantes`, se entra por él), la **Nave de cultivo** (la grande, uso `tienda`, de lado a lado), la
  **Germinación** (`germinacion`) y el **Secadero y extracción** (`secadero`); las tres pequeñas dan a la nave y al vestíbulo. Los muebles de la
  nave (`inv*`, `tools/muebles_gpt.py`; fotos, textos y originales en `assets/sources/invernadero-gpt`): dos depósitos de riego con el mutágeno en la ventanita y, para que
  parezca de laboratorio (el dueño), cámaras de cultivo de cristal en tres columnas a cada lado (con su depósito de riego encima), con la flor del VD-7 (`invcamara`) y con brotes (`invcamarabrotes`); el centro, libre para la planta madre.
  Las mesas abiertas y la maceta (`invflores`, `invflores2`, `invbrotes`, `invmaceta`, que iba a ser la planta trampa) siguen en el catálogo, sin usar.
  La germinación tiene la incubadora de semillas (`invincubadora`), la estantería de cultivo con luces (`investanteria`) y la cámara de crecimiento de dos puertas (`invcrecimiento`).
  El secadero, el evaporador rotativo (`invevaporador`, suelto en medio), el frigorífico de muestras (`invfrigorifico`) y el secador de bandejas (`invsecador`).
  El vestíbulo de trasplantes, la mesa de trasplantes (`invmesa`), el fregadero doble (`invfregadero`) y la balda colgada (`invbalda`, con 20 píxeles transparentes debajo). Se juega en
  F10 → «Viajar» → Torre Velaria → «Invernadero». Pruebas: `--captura --edificio torre --invernadero` y
  `--departamentos --tipo invernadero`.
  **La planta madre** (20-21 dic, el dueño; `peligros/planta_madre.gd`, peligro `planta_madre` de `peligros.gd`): la flor gigante
  pegada a la pared de arriba de la nave, con sus raíces por la pared (dibujos de GPT en `assets/sources/planta-madre-gpt`, cinco estados
  que se van marchitando: `poner_estado`). No se mueve, pero pelea como un enemigo fuerte de sala (no es el jefe de la planta): su
  `Blanco` (un CharacterBody2D en el grupo "zombis", delante del pie de la pared) recibe balas, golpes, explosiones y fuego (el fuego,
  el doble), y lleva la barra de vida de los zombis (`barra_zombi.gd`, más ancha, `VIDA` 360; gris mientras es inmune). Ataca con el
  **ácido** del engendro (`escupir`, cada `ACIDO_CADA`, solo con Johnny en la nave) y con las **raíces del suelo**
  (`peligros/raiz_suelo.gd`, cada `RAIZ_CADA`, en cualquier estancia): avisan solo con el suelo agrietado bajo Johnny (sin el aviso
  redondo, `Aviso`: el dueño), las púas salen rompiendo el suelo (las piedras solo se abren) y pinchan si no se aparta (`DANO`), y se hunden con los trozos de
  suelo quietos; dibujos de GPT (las raíces fuera y el suelo solo agrietado) animados en PixelLab (`tools/raices_suelo.py` monta la hoja
  `planta-madre-raices-suelo.png`, 33 fotogramas, desde `assets/sources/planta-madre-gpt/pixellab/raices-suelo-gpt`), ordenada `ORDEN`
  más atrás para no tapar nunca a Johnny. Al 75, 50 y 25 % de vida (`UMBRALES`) suelta una de sus **tres válvulas de riego** al azar y se vuelve
  inmune (la primera vez Johnny grita «¡¡¡ALGO ANDA MAL!!!» y «¡¡¡DEBERÍA REVISAR LAS VÁLVULAS!!!»): `peligros/valvula_riego.gd`, una
  pegada a la izquierda de la pared de arriba de cada estancia pequeña (a su derecha, los dos muebles de esa pared con la puerta a la
  nave en medio), envuelta en raíces, abierta (chorreando, sin «!» encima: el dueño) o cerrada (tres dibujos de GPT
  encajados, `tools/muebles_gpt.py` `valvula_*`). Johnny la cierra usándola como un mueble
  (`zona_usar.gd`: contorno amarillo y la E, B o el botón «Cerrar»; 22 dic, el dueño), no solo con acercarse: la planta deja de ser inmune
  y se marchita un estado más. Muerta, la sala cuenta como limpia (`datos.hecho`) y sigue muerta al volver. Como no
  nace por `meter_zombi`, ella misma se apunta en el bestiario (al entrar Johnny en la nave) y se cuenta al morir (`contar`: 20 de mutágeno y un premio).
  Prueba de la sala entera, desde su puerta: `--captura --edificio torre --entrar-invernadero`; de ella:
  `--captura --edificio torre --planta-madre` (con la foto del invernadero entero y las válvulas marcadas,
  `captura-planta-madre-valvulas-mapa.png`).
  Y `laboratorio.gd`, la planta 10 de la torre (`planta.gd`, `laboratorio`, en lugar de la azotea; suelo y pared
  `laboratorio`): la cabina blindada de la presidenta (dibujada con código, con `presidenta.png` dentro, de
  `py tools/presidenta_hoja.py`), las 6 cápsulas (muebles `capsule`/`capsuleopen`; de ellas salen sujetos de pruebas, `SUJETO`), las mesas (`labbench`), los láseres, el gas
  (a los zombis los pone frenéticos al momento) y la puerta del helipuerto, que se abre al caer el jefe (`partida.gd`,
  `fin_del_edificio`: no baja el helicóptero). La partida le pasa el jefe (`mapa.laboratorio.jefe`); a media vida, o con
  `romper_cabina()`, la cabina se rompe y queda en automático. Prueba: `--captura --edificio torre --laboratorio`.
  El jefe de la planta 10 es `sujeto_1.gd` (el Sujeto 1, extends `Minijefe`; números en sus `const`): anda hacia Johnny,
  rueda de lado cuando le van a dar (la bala le pregunta, `esquivar_bala()` en `bala.gd`: 1 de cada 3, como mucho cada 2,5 s),
  fregonazo en abanico (`Aviso.golpe`) y cubos de agua en curva (`proyectil.gd` "cubo", con su anillo; dejan el charco
  "agua_cubo" de `charco.gd`, que resbala 6 s). A media vida se parte (`partir()`): llama a `romper_cabina()`, saca dos mitades
  (la misma escena con `mitad = true`, más pequeñas y rápidas) y él se queda de **mando** invisible, fuera del grupo
  "zombis": su vida es la suma de las dos (la barra) y cae cuando caen las dos, así `partida.gd` y `laboratorio.gd` lo tratan
  como a cualquier jefe. Al caer una, la otra se enfada (`enfadar()`). Prueba: `--captura --edificio torre --jefe sujeto_1
  --sujeto`.
- `calentador.gd` (monta los shaders grandes al abrir el menú, en una pantallita escondida, para que no paren el juego la
  primera vez que se usan: `docs/WEB.md`; si se añade un shader grande, va en su lista).
- `mutaciones.gd`, `llamas.gd` (colores y luz del fuego), `quemado.gd` (el cuerpo que muere ardiendo; cada hoja se lee de la
  tarjeta gráfica una sola vez, `solidos_de`), `disuelto.gd` (el que muere con ácido encima: hereda de `quemado.gd`;
  le cubre el ácido, se deshace a agujeros con los valores `comido` y `deshecho` del shader de quemaduras y deja un charco
  verdoso sin daño y sus huesos; si además arde, gana el fuego; se prueba con `--disuelto`), `cuerpo.gd` (el cuerpo de un enemigo al caer: si tendido se metería en una
  pared, resbala hasta quedar sobre el suelo; se prueba con `--cuerpo-pared`), `brillo.gd`
  (lo que luce a oscuras), `particulas.gd`, `cachos.gd` (los cachos de carne del zombi explosivo), `impacto.gd` (la bala que da en una pared: el efecto Impact de la librería
  de efectos de Sprite Fusion, pasado a GDScript, más pequeño y del color de la estela; se prueba con `--impacto`),
  `mancha.gd`, `temblor.gd` (temblor de pantalla y parón de los golpes: el de
  cuerpo a cuerpo dura la `parada` de cada arma en `armas.gd`, más si mata o es crítico y más aún el golpe de gracia; hay
  también al matar a un jefe, en las explosiones que pillan a alguien y cuando le hacen daño a Johnny. No se suman, tras
  uno hay un respiro sin otro corto y la pausa lo corta; la música y el fundido a negro no se frenan. El ajuste
  «Temblor de pantalla» de Opciones (`ajustes.temblor`: 1, 0,5 o 0; `intensidad()`) multiplica el temblor y lo que dura
  cada parón: con 0 no hay ninguno de los dos. Se prueba con `--sensacion` y `--temblor`. También quita el ruido de
  la cámara (`quitar_ruido`): pegada a un borde del mapa, sus restos de redondeo la hacían vibrar un píxel con algunos
  tamaños de ventana; se prueba con `--camara-abajo --ancho 1366 --alto 705`).
- `persona.gd`: una persona dibujada con formas, para quien no tenga hoja de PixelLab.

**Partida y progreso**
- `partida.gd`: la planta en juego (cambiar de sitio, puertas, llave o llave maestra y su guardia, jefes, escaleras,
  ascensor, dinero, soltar objetos y munición, pausa, fin). Ningún zombi se queda donde no se le puede matar (10 nov):
  `meter_zombi` lleva al suelo más cercano (`mapa.suelo_cerca`) al que se pida dentro de un muro o fuera del mapa, y
  `rescatar_atascados` (la red de seguridad, en cada combate) devuelve al suelo al que lleve medio segundo con el centro
  en un muro, o lo quita sin contarlo; prueba `--jefe portera --atascado`. Cada planta, más dura (M72, en `meter_zombi`): los jefes de
  planta, `JEFE_POR_PLANTA` (×1,35) de vida por planta, y los demás zombis, `ZOMBI_POR_PLANTA` (+10 %) de vida y de
  zarpazo por planta, y de vida además `VIDA_EDIFICIO` (×1 Apartamentos, ×1,5 centro, ×2 torre; los jefes de planta, `VIDA_EDIFICIO_JEFE` ×1,3 y ×1,6: con la pistola y la fregona ya no se pasa el juego) (el guardia, solo el zarpazo: su vida ya sube en `poner_guardia`); prueba `--dificultad`, que da
  los números de cada planta y los de antes. Desde la planta baja, además, zarpazos más fuertes (el `dano` de cada
  escena de zombi: normal y lento 12, rápido 10, dependienta 8, vigilante y guardia 15) y menos respiro tras un golpe
  (`johnny.INVULNERABLE`, 0,7 s). Tras una derrota (M31: `pesadilla` en el guardado), la
  partida siguiente empieza con `despertar`: sale de negro, Johnny tumbado en la sala de mantenimiento se levanta
  (`johnny.despertar`, con los dibujos del tropezón) y dice una de `FRASES_DESPERTAR`; prueba `--despertar`. Salir de un sitio no lo reinicia: `montar` hace su mapa solo
  la primera vez (`hacer_mapa`) y al salir lo guarda entero en `mapas`, fuera de la escena, donde nada se mueve; al
  volver lo saca tal cual (`sacar_mapa`; lo que no hay que repetir va con `nuevo`, y `supervivientes.recoger` y
  `joyeria.recoger` quitan lo que ellos vuelven a poner). Lo que esté fuera del mapa y apunte a algo de dentro tiene que
  soltarlo al salir (la caza de los aliados) o mirar `is_inside_tree()` (las gotas de `particulas.gd`), porque los
  zombis guardados siguen existiendo. Al dejar la planta se tiran (`tirar_mapas`). En la partida de prueba no se guardan
  (`guarda_mapas`), salvo con `--volver` y `--volver-torre` (las salas de Torre Velaria): las demás pruebas cambian la ficha de un sitio y cuentan con que se rehaga. La
  sala de pruebas y la exposición empiezan siempre de cero. La llave de los Apartamentos no está en el suelo: la lleva
  un zombi al azar de los apartamentos normales (`planta.gd` lo elige con `llave: true`; `zombi_de_la_llave`) y la
  suelta al caer. Y la entrada a la sala de pruebas (`pruebas`,
  `sitio_pruebas`, `en_pruebas`: allí los zombis no cuentan ni sueltan nada). Avisa a la prueba en
  `preparar_prueba()`, `ordenar_jefes_prueba()` y `empezar_prueba()` (en la partida de verdad no hacen nada).
- `edificios.gd`: la ficha de cada edificio (apartamentos, centro y torre), `MINIJEFES` y el sorteo de qué jefe va en cada planta
  (`orden_jefes`, `jefe_de()`). Cuándo se abre cada uno, `abierto()`: con los tres `requisitos()` del edificio de antes
  (su ficha `abre`) cumplidos (completarlo, todas las páginas de su dosier y todos sus vídeos, desde el 10 nov); salen en
  la tarjeta cerrada de «Elige edificio», uno por renglón y en verde los cumplidos (`--edificios`: fotos
  `captura-edificios-nada/medias/todo.png`). La Torre pide los vídeos del Centro, que aún no tiene teles (M92). `porcentaje()`: el tanto por ciento de
  un edificio al lado de «Completado» (un tercio por completarlo, otro por su dosier y otro por sus vídeos; `cuentas()`).
- `alerta.gd` (la «mejora del compuesto VD-7», M121, 16 nov: niveles 1 a 5, cada uno +20 % de vida, daño, velocidad y ataque a todos los enemigos, `Alerta.vida()`/`dano()`/`velocidad()`/`ataque()`; se aplica en `partida.mejora_vd7()` y en `johnny.recibir_dano`; el ataque, con `ritmo` en zombis y minijefes y `rapido` en los minijefes; prueba `--alerta N`), `eventos.gd` (eventos sorpresa: apagón, incendio y horda; en el incendio, los aspersores dejan charcos y en 4 de ellos (2 en los sitios pequeños) cae un cable pelado que electrocuta sin parar, con los rayos siempre a la vista y un calambrazo cada 0,5 s a quien lo pise, `Cable`, se prueba con `--evento incendio`; la horda no empieza hasta que Johnny llega al medio del pasillo y, a los 2 s del cartel, sale toda de golpe por los dos extremos, `soltar`; se prueba con `--evento horda`), `garaje.gd` (el reto del
  día desde el 16 nov, M125: un garaje subterráneo con 25 oleadas de durmientes, un jefe del edificio cada 5 y $N por
  la oleada N, que te llevas siempre; las constantes del principio son la dificultad. Cada día, una condición sacada de
  la fecha, `CONDICIONES`: una familia de cosas que no vale, `prohibido()`, que miran el baúl y el inventario, `johnny.intentar_atacar`,
  `lanzables.lanzar` y `partida.usar_objeto`. Se juega una vez al día en cada edificio (`gastar()`, al entrar) y guarda el
  récord de oleadas de cada condición, `Guardado.GARAJE` en «garajes»; el botón de «Elige edificio» lo enseña debajo y su
  cuadro, solo la condición («Sin armas a distancia») y el récord con ella (16 nov). Pruebas `--reto si` (desde el botón) y `--garaje` (las oleadas). Hasta el 16 nov el reto era
  `reto.gd`, un edificio con una regla rara: quitado) y `joyeria.gd` (la cámara acorazada, su rueda de combinación, `ui/rueda_caja.gd`, y su premio). Los engancha `partida.gd` (`preparar`, `al_montar`, `recoger`).
- `skins.gd`: las skins de Johnny (`LISTA`, sus ventajas, `de_jefe()`, `siguiente()` para la Z, `hoja()`): el portero, el
  glotón, el gymbro, el bombero, el doctor Salas (M36: `doble()`; desde el 15 nov, la mitad de las veces el durmiente
  suelta otra cosa más, otro billete o munición, en `partida.gd`; se consigue matando al doctor Salas), el cocinero (M90: `cura()`, las vendas y los
  botiquines curan un 50 % más, en `partida.cura_de`), el antidisturbios (M90: `aguante()`, tras un golpe 1,2 s sin
  recibir otro en vez de 0,7, y `firme()`, nada le tira al suelo; en `johnny.gd`: `recibir_dano`, `pisar` y `caer`) y
  la modista (M90: `camuflaje()`, los zombis dormidos no se despiertan porque Johnny entre en su habitación y le ven a
  la mitad de distancia; en `zombi.vigilar` y en `zombi_guardia.gd`), la mascota (M90: `rapidez()`, anda un 15 % más
  rápido; en `johnny.gd`, al andar) y el gerente (M90: `comision()`, la mitad de los billetes valen $2; en
  `partida.valor_billete`). Y las cinco de Torre Velaria (parte 9): la directora (`despido()`, «Despido»: el primer golpe
  a un zombi dormido, o dormido por el gas, lo mata; en `zombi.recibir_golpe`, que mira la skin con `puesta_en()`), el
  informático (`invisible()`, las cámaras no le ven, en `peligros/camaras.ve`; y `linterna()`, la linterna llega un 50 %
  más lejos, en `luz/luz.gd`, `_process`), el presentador (`municion()`, las cajas de munición dan un 30 % más, en
  `johnny.sumar_municion`), el becario (`copia()`, «Copia de seguridad»: una vez por partida, al caer, se levanta con
  25 de vida; en `johnny.recibir_dano`, después del desfibrilador, con `copia_usada`, que va en la partida guardada) y el
  Sujeto 1 (`mutacion()`, empieza cada partida eligiendo una mutación: `partida.mutacion_al_empezar`). En la taquilla
  (`ui/taquilla.gd`) ya no caben todas: la lista se desliza (`ALTO_LISTA`).
- `objetos.gd`: los objetos (gasolina, bidón de ácido, batería y vendas), los de curar (`USABLES`: las vendas, 25, y el
  botiquín, 40 (M72: antes 50), que además devuelve un tercio de vida perdido, `johnny.devolver_tercio`; van como las demás cosas de
  la mochila y del baúl, con su `TOPE` en la mochila: 2 y 3, pero en su grupo «Curas» (`CURAS`, 4 casillas, M67: `casillas` las
  pone al final y `ocupadas` cuenta solo las de «Objetos»); se usan con la tecla 1 y la 2,
  `partida.usar_cura`, con casillas junto a la barra de vida en `ui/hud.gd` y botones en `ui/tactil.gd`; el botiquín y las
  vendas los sueltan los armaritos de los baños, uno por apartamento con botiquín o vendas a medias (`Planta.armaritos`, M12; se abren con el clic como el ordenador, `zona_usar.gd`, M11), `partida.abrir_armarito`, y el botiquín lo prepara la Farmacéutica), qué sale en
  cada tienda (`TIENDAS`), los que suelta un solo zombi (`DE_UN_ZOMBI`), la mochila y el baúl de 32 casillas (lo que cabe en cada una, `monton`: la munición, un hueco de munición, `Armas.MUNICION.hueco`;
  las curas, su `TOPE`; las piezas, `MONTON`, 99. El baúl guarda cuántos hay y `objetos_baul` los reparte, `caben_baul` dice
  cuántos más entran y `tanda`, cuántos salen: la munición, la casilla entera. Puede pasar de 32: no deja guardar más;
  prueba `--casillas-baul`). Y las **piezas**
  de mejora de las armas (`PIEZAS`, «materiales» en el juego: cuerpo a cuerpo, a distancia, especial y arrojable): no salen
  al azar ni de los zombis (Fase 4, 15 nov): en los Apartamentos, de los muebles que se abren (`MUEBLES_CON_PIEZA`: el
  armario, la mesilla, el escritorio y la librería; `mueble.gd` les pone la zona de `zona_usar.gd` y `partida.abrir_mueble`
  los abre una vez, `datos.abierto`, con un 35 % de material, `pieza_de_mueble()`; desde el 16 nov solo de las familias de las
  armas que lleva Johnny en ese momento, `partida.familias_que_lleva()`: la de la mano, las de repuesto y los lanzables); en el centro
  comercial y en la torre, cada jefe (`piezas_de_jefe()`, 4, en `partida.meter_zombi`). Su ficha dice para qué armas son (`PIEZA_PARA`); se gastan en el banco
  de trabajo (`inventario.gd`). Sus iconos, `assets/ui/iconos/obj-pieza_*.png` (32×32; desde el 15 nov, de GPT con `tools/muebles_gpt.py`: engranaje de bronce, de plata y de oro y matraz verde; los de antes eran de PixelLab).
  `talentos.gd` (**el jugador los ve como «mutaciones»** desde el 15 nov, lo pidió el dueño: el programa es MUTACIONES.EXE,
  el botón «Resetear mutaciones» y el árbol ya no tiene nombre en la barra de tareas; por dentro siguen siendo talentos, y
  las mutaciones de los jefes, `mutaciones.gd`, se llaman para el jugador «efectos secundarios»). Tres ramas, `RAMAS`:
  Militar, Superviviente y Químico, cada talento una línea en `LISTA` y lo que hace
  en `aplicar_uno`, sobre los atributos de `mejoras.gd`; para lo que no es un número, `Mejoras.de_johnny` se los da a
  quien no tiene a Johnny a mano. Químico (M14): Catalizador suma daño al lanzallamas, al lanza ácido, al lanza rayos, al
  molotov y a la congeladora (`johnny.arma_de`, `lanzables.lanzar`); Guantes de goma quita daño de los estados
  (`johnny.gd`); Incendiario alarga lo que arden (`zombi.prender` y `contagiar`); Desatascador sube lo que come el ácido
  (`ArmasCreadas.con_acido`); Criogenia las hace durar más congeladas (`granada.gd`; desde el 15 nov ya no da congeladoras);
  Reacción en cadena y Residuo tóxico, al morir el zombi (`zombi.quimica_al_morir`: el estallido de las Épicas y un
  charco `residuo`, `charco.gd`), y Pararrayos, al recibir un golpe (`johnny.pararrayos`, con `Talentos.PARARRAYOS`).
  En el ordenador, las tres ramas a la vez (`arbol_talentos.gd`, ver más abajo). Se prueba con `--quimico`. Cada punto
  se compra en su talento. Desde el 15 nov, con **mutágeno** (el guardado más el de la partida, `partida.mutageno_total`; antes, desde el 6 nov,
  con los dólares ahorrados, y antes, con puntos de talento): dentro de cada talento el 1.º punto cuesta 1, el 2.º 1,
  el 3.º 2, el 4.º 2 y el 5.º 3 (`Talentos.PRECIOS`); los de un solo punto, 3 (`PRECIO_UNICO`); el árbol entero,
  192 (hasta el 19 nov, 40 veces más: 25 a 125, cuando cada durmiente soltaba un mutágeno). `Talentos.precio(s, id)` es lo del punto siguiente, `motivo(s, id, mutageno)` dice si se puede («sin_mutageno»
  si no llega) y `subir(id, partida)` lo cobra: primero del cogido en esta partida (`partida.mutageno`, el que se
  perdería al caer) y lo que falte, del guardado ("mutageno"); lo de la partida se quita también de la partida guardada
  a medias (`PartidaGuardada.gastar_mutageno`: si no, cerrar el juego y seguirla lo devolvería). Se prueba en
  `--comprar-talentos`. Lo comprado es para siempre
  (en "talentos" del guardado). Un guardado de antes del cambio empieza el árbol de cero, una sola vez y sin devolver
  nada (`guardado.gd`, la marca `talentos_mutageno`); `dolares_talentos` ya no existe.
  «Resetear mutaciones» (M32; antes «Resetear talentos»): quita todos los puntos, gratis pero sin devolver lo gastado (desde el 6 nov; antes devolvía
  todo menos 20 $), con una ventanita que pregunta «¿Seguro?» (`Talentos.resetear`, `ordenador.resetear_talentos`, `preguntar_reseteo`, `aviso`); se prueba con
  `--comprar-talentos` (también los precios, la partida a medias y el guardado viejo). Revisión de
  Militar y Superviviente (M15): Durito llega a 3 (`guardado.gd` devuelve en dólares los puntos que sobren si un talento
  admite menos; desde el 15 nov ya no, porque el árbol de esos guardados empieza de cero), Ajolote cura solo hasta la mitad (`johnny.REGENERA_TOPE`), Ninja cada 5 s (`NINJA_ESPERA`), Puntería
  también lanza más lejos (`alcance_lanzar`, `lanzables.alcance()`) y Mirilla da un crítico de cada 3 disparos. Cada
  tarjeta con puntos dice lo que da ahora y con otro (`Talentos.efecto`), y los críticos salen en amarillo, grandes y con
  «!» (`Zombi.numero_golpe`, con `Zombi.critico`, que ponen `johnny.golpear` y `bala.gd`). Se prueba con
  `--equilibrio-talentos`. Niveles 4 y 5 (M16): cada rama llega a 36 puntos, con un talento de 3 puntos debajo de cada
  uno del nivel 3 y una «corona» de 1 punto que pide los tres del 4 al máximo (`"pide"` admite una lista:
  `Talentos.requisitos`, `faltan` y `nombres`, que usa la tarjeta bloqueada del ordenador). Militar: Frenesí y Gatillo
  fácil (`ritmo_cuerpo`, `ritmo_fuego` y `recarga`, en `johnny.arma_de`), Racimo (se suma al racimo de las Épicas en
  `lanzables.lanzar`) y Veterano (`critico` y `critico_x`, en `johnny.con_critico`). Superviviente: Blindaje (más
  `escudo`), Sombra (`esquiva_espera`), Segundo aliento (`johnny.quitar_vida`, una vez por planta: `aliento_usado`, que
  quita `partida.nueva_planta`) y Adrenalina (`johnny.adrenalina()`, con `Talentos.ADRENALINA`: el daño en `arma_de` y
  `lanzables.adrenalina()`, la velocidad al andar y el aviso en `avisar_adrenalina`). Químico: Napalm (`charco.extra`,
  desde `proyectil.caer`), Pegajoso (`zombi.ir_hacia`), Alto voltaje (`saltos`: el rayo del lanza rayos y el de
  Pararrayos) y Mezcla explosiva (`zombi.quimica_al_morir` con `efectos_puestos`; la marca del rayo, `zombi.electrico`,
  la pone `ArmasCreadas.aturdir`; la explosión lleva `a_johnny = false`, `explosion.gd`). Se prueba con
  `--talentos-altos`). Desde el 11 nov (bloque J) todos los talentos hacen la mitad (el precio no cambia): lo que daba +10 % da +5 %; lo que daba un objeto entero por punto (Artificiero, Durito, Criogenia, Racimo, Alto voltaje) da 1 cada 2 puntos (`int(n / 2.0)`); el Ajolote cura cada 10 s (`REGENERA_CADA`); Larguirucho ×1,5, Mirilla 1 de cada 6, Veterano ×2,5 y +5 %, Fabricante ×1,15 y ×1,25, Pararrayos 10 de daño y 0,5 s, Mezcla explosiva radio 45 y 15 de daño, Adrenalina +15 % y +10 %), y desde el 15 nov (lo pidió el dueño): Artificiero +1 de cada lanzable por punto (en cada montón, `Lanzables.extra_talentos`; al empezar, solo molotovs y granadas, los que se tienen de salida), Racimo 1 por punto y en todos los lanzables, Durito 2 menos por punto, Reflejos cada 10 s con un punto (10,5 − 0,5 por punto), Desfibrilador con la mitad de la vida (y el tercio del medio), Blindaje 5 por punto, Criogenia sin congeladoras, Alto voltaje 1 durmiente más por punto, y el charco de Residuo tóxico y la explosión de Mezcla explosiva (15) también le hacen daño a Johnny,
  `billete.gd` (lo que hay en el suelo: billetes, objetos, cajas), `minimapa.gd`.
- **Lo que suelta un durmiente** (15 nov, lo pidió el dueño; `partida.gd`, `zombi.murio`): una cosa (y llena la barra
  del mutágeno), un billete el 80 % de las veces y munición de un arma de fuego que lleve el 20 % (`soltar_premio_durmiente`,
  `BILLETE_ZOMBI`, `MUNICION_ZOMBI`; sin arma de fuego, el billete). Ya no sueltan objetos (`Objetos.que_suelta` solo lo
  mira el guardia) ni lanzables. Los jefes y el guardia, como antes, sin lanzables. Prueba: `--botin`.
- **El mutágeno** (15 nov; con barra desde el 19 nov, lo pidió el dueño): ya no cae al suelo. Cada zombi que muere llena
  una barra (`partida.llenar_mutageno`, puntos de `MUTAGENO_ZOMBI`: arrastrado 1, vecino y vecina 2, corredor 3, gordo 4,
  tentáculos e inestable 5, el guardia 5, los demás 2, `MUTAGENO_OTRO`; los jefes y los que llama un jefe, nada; ni en
  el garaje) y, cada vez que llega a 100 (`MUTAGENO_BARRA`), da un mutágeno y sigue con lo que sobra: el sonido
  `"mutageno_punto"`, el efecto de las mutaciones en Johnny (`EfectoSuelo` "mutar") y un «+1» grande y morado encima de su cabeza (`gran_aviso`). La barra, en el HUD justo
  encima de la de vida (`hud.gd`, `pintar_mutageno`/`mover_mutageno`: del tamaño y con el marco de la de vida, líquido morado
  oscuro, el tanto por ciento con las cifras a cuadraditos de la vida, `pintar_cifras`, burbujas, un brillo que la
  recorre y, al completarse, destello blanco; el escudo va encima de ella, `alto_encima`). Lo lleno va en `partida.mutageno_barra`. Se
  cuenta en `partida.mutageno` y los dos van en la partida guardada a medias (`PartidaGuardada`). Los guardados de antes
  del 19 nov dividen su mutágeno entre 40 una vez (marca `mutageno_barra` de `guardado.gd`). Prueba: `--mutageno`. Al completar el edificio, el que quede pasa al guardado ("mutageno",
  `partida.terminar`; lo pidió el dueño el 15 nov); si caes o abandonas, el de esa partida se pierde, y el guardado no
  (`partida.mutageno_ahorrado`). Prueba: `--mutageno-guardado`. La primera vez que se coge, su tutorial («mutageno», en `mirar_tutoriales`; prueba `--tutorial-mutageno`). Se ve, el guardado más el de la partida
  (`mutageno_total`, también para el tope), en el inventario, debajo de los dólares, en la pantallita de `chapa.gd` en morado (`CHAPA.MORADO`, el de su barra; hasta el 19 nov, verde, la piel de los
  durmientes) y con una hélice de ADN dibujada a cuadraditos en vez del «$» (`dibujar_marcador(..., adn)`, `ADN`). Los dos
  marcadores del inventario miden lo mismo (`fijo`, `medida_fija`): 4 casillas (`CIFRAS`) con un «8» apagado en cada una vacía (las cifras de todos los marcadores son de reloj
  digital desde el 15 nov: siete rayas con las puntas en pico, dibujadas a cuadraditos, cada cifra con las suyas encendidas
  y las demás apagadas: `RAYAS`, `ENCENDIDAS`, `dibujar_cifra`)
  debajo de la cifra y, de 10.000 en adelante (`MAXIMO`), «8MAX» (la «A», más ancha que un 8, va centrada a mano). Y 10.000
  es el tope de verdad (`partida.TOPE`, 15 nov): con la cartera (lo ahorrado más lo de la partida) o el mutágeno en MAX,
  los enemigos dejan de soltarlos, lo que hay en el suelo no se coge (`puede`), los fajos (eventos, joyería) suman solo
  lo que cabe (`sumar_dolares`, `cabe_dolares`), lo ahorrado al acabar no pasa de ahí y, al cobrar un logro, se suma
  solo lo que cabe: el logro queda cobrado igual y lo demás se pierde para siempre (`Logros.cobrar`, `Logros.TOPE`; lo
  avisa el tutorial de Logros y el mensaje del archivador). Lo prueba `--mutageno`. Cuánto
  da una partida: `--durmientes-planta` (unos 300 en los Apartamentos y 340 en el centro y la torre, más las hordas).
  Prueba: `--mutageno`. Se gasta en los talentos del ordenador (ver `talentos.gd`, arriba), que lo enseñan arriba a la
  izquierda, igual que el inventario, en vez de lo ahorrado (`CHAPA.dibujar_mutageno`).
- `idioma.gd` (autoload `Idioma`: el idioma del juego y `Idioma.t("texto")` / `Idioma.n("uno", "varios", n)` para traducir,
  también desde los `static`; se elige en Opciones, se guarda en `ajustes.idioma` y avisa con la señal `cambiado`; con
  `--captura` es español salvo con `--ingles`, y al cerrar cuenta los textos sin traducir. Cómo se escribe un texto,
  las tablas `# [traducir]` y la herramienta: `docs/IDIOMAS.md`; nombres fijos del inglés: `docs/GLOSARIO_EN.md`).
- Los datos con texto (`armas.gd`, `objetos.gd`, `lanzables.gd`, `talentos.gd`, `logros.gd`, `mutaciones.gd`, `skins.gd`,
  `eventos.gd`, `averia.gd`, `joyeria.gd`, `barricada.gd`) guardan los textos en español en tablas `# [traducir]` y
  **sus funciones los devuelven ya traducidos** (`Armas.nombre`, `Objetos.nombre`, `Lanzables.uno/varios`,
  `Talentos.nombre_de/desc_de/nombre_rama`, `Logros.nombre_de/desc_de/nombre_tema`, `Skins.nombre/como/efecto`...): quien
  los enseña usa esas funciones, no la tabla directa (`docs/IDIOMAS.md`).
- `partida_guardada.gd` (la partida a medias: al empezar cada planta, una foto de lo que lleva la partida en `en_curso`
  del guardado; «Continuar partida» del menú vuelve al principio de esa planta, que sale igual porque la semilla de
  la partida, `Planta.semilla`, va en la foto; se borra al acabar la partida. Una foto de antes del 13 nov con
  arrojables de repuesto (ya no hay): pasan al baúl al continuar, `sobrantes_al_baul`)
- `guardado.gd` (el guardado; al cargar quita lo que ya no está en el juego; el baúl son `baul`, los objetos, y
  `baul_equipo`, las armas y los arrojables con su calidad; aparte, `fregona`, la fregona mejorada (15 nov); los arrojables, juntos hasta lo que cabe en un montón (`Objetos.monton_arrojables`); un guardado de antes de eso
  (sin `montones_baul`) reparte al cargar sus montones de 99, una vez y sin perder nada aunque pase de 32 casillas. Tres huecos
  (M45): el progreso de cada uno en `guardado.json` (el 1, el de siempre), `guardado-2.json` y `guardado-3.json`; los
  ajustes de Opciones, de los tres, en `guardado-ajustes.json` con el hueco en uso. `base` es el nombre sin `.json`
  (la prueba usa `usar("user://guardado-prueba")`), `elegir_hueco`, `hueco_usado`, `borrar_hueco`), `huecos.gd`
  (`Huecos`, la pantalla «Elige partida» del menú: una tarjeta por hueco con su resumen o «Vacía», y «Borrar partida»
  con confirmación; elegir uno monta el menú otra vez; se prueba con `--huecos`), `logros.gd` (40 desde el M17, 28 oct, y 42 con los dos de la torre, 5 nov; 84 desde el M122, 16 nov: los de cada arma, tres por arma (10, 50 y 200 durmientes con ella, sumando partidas, en "logros_cuentas" → "con_arma"), hechos solos con `de_armas()` en los apartados Cuerpo a cuerpo, A distancia y Especiales, y en el ordenador solo se ve el nivel que toca, `toca_ver()`; prueba `--logros`; uno =
  una línea en `LISTA`, con su apartado del ordenador, `tema`, de `TEMAS`. Los que salen de algo guardado llevan `mira`
  —skins, bestiario, páginas, objetos, rescatados, talentos, edificio completado— y los da por conseguidos el repaso,
  `revisar()`: al empezar, cada vez que se escribe el guardado (`Guardado.escrituras`), al acabar y al abrir el
  programa Logros; `meta()` y `hecho()` dicen cuánto piden y cuánto llevan. Lo que solo cuentan los logros —jefes,
  victorias, armas con las que se ha matado, reglas del reto— va en `logros_cuentas` del guardado. Los de jefes, en
  `jefe_sale` y `jefe_muerto`; los de ganar, en `partida_ganada`; varios a la vez salen en un solo aviso, `avisar`. En
  la partida de prueba el repaso va apagado, `repasar`, salvo en `--logros`. Con una de las ayudas de `AYUDAS`
  encendida, `sin_logros()` es cierto toda la partida y `cumplir` no apunta nada; los zombis de esas partidas van
  aparte, en `muertos_con_ayudas`, y no suman para Exterminador),
  `historia.gd` (dosier, noticias y relatos, con la historia resumida arriba; se edita sin tocar los `id` y todos los
  textos se ven con `--historia`, y los relatos con `--relato`; los de Torre Velaria, solos, con `--historia-torre`. En la
  torre las páginas dicen su planta como «planta 14» o «planta 13» (`donde(p, edificio)`) y la última la suelta el Sujeto 1
  en el «laboratorio») y `bestiario.gd` (sus fichas;
  `recorte` lo calcula `tools/recortes_bestiario.py`; `"oculto"`, los que aún no salen en la partida (ahora, ninguno): ni se apuntan ni cuentan, `contados()`; `SOLO_LLEGADA`, los que solo salen en la llegada a la torre: quien ya la
  ha superado los tiene por vistos, `guardado.gd`). Un enemigo visto por primera vez va a `sujetos_nuevos` del
  guardado: su casilla, su pestaña y el icono de Sujetos llevan el «!» hasta que se hace clic en él (`es_nuevo`,
  `mirado`; 15 nov). Prueba: `--sujetos-nuevos`.
- `tutoriales.gd`: los tutoriales (`LISTA`: grupo, título, icono, cuándo sale y sus líneas, con las teclas entre
  llaves, que salen las del jugador, las del mando o los botones del móvil: `texto()`, `tecla()`), los vistos
  (`Guardado` → `tutoriales`; `toca`, `apuntar`, `olvidar`) y el ajuste «Tutoriales: Sí/No» (abajo en la lista de Tutorial, con «Que vuelvan a salir todos»). Cada uno sale una sola vez: los
  pide `partida.tutorial(id)` (la mayoría, en `mirar_tutoriales`; el ordenador, la taquilla, el banco, el baúl y la
  mutación sacan el suyo antes de abrirse; las vendas y el botiquín sacan los dos «curas», uno solo para las dos curas (M110)
  y fuera de la guía, que solo enseña las vendas: M62; el de los trasteros, al entrar en las viviendas), `eventos.gd`,
  `supervivientes.gd` y el menú (el de la alerta). Se prueba con `--tutorial`. `marca(id)` dice si va un «!» encima del
  mueble de la sala de mantenimiento que enseña ese tutorial (taquilla, ordenador, banco, baúl y la puerta de los
  trasteros: `mapa.marcas_sala`); `marcas` los apaga en la partida de prueba (salvo `--marcas-sala`).
- `guia.gd`: el tutorial disimulado de la primera partida (la planta baja de los Apartamentos, con los tutoriales
  encendidos). Su flecha, con la tele de las noticias encendida (al coger la página del dosier), lleva antes a la tele
  que al jefe (`tele_por_ver`, 15 nov). Al empezar, la ventana *Cómo se juega* sin la línea de atacar
  (`partida.ver_tutorial`, `Tutoriales.texto(id, sin_atacar)`; hasta el 17 nov era *Moverse y esquivar*, que se unió a ella). En la primera pelea saca las ventanas de `PASOS`: *Atacar* (al
  despertarse el primer zombi o al cerrarse la puerta: `guia.mostrar("atacar")` en partida.gd; *Lanzables* sale con el primero que se consigue),
  *Cambiar de arma* (si no salió ya) y *Munición y recarga* con medio cargador; tras cada una, la casilla
  del HUD que toca late (`hud.latido`) hasta que se hace o pasan `DURA` segundos. Hasta el 15 nov (M109) eso eran
  letreros encima de Johnny. *Atacar* solo sale con la guía: al ver *Cómo se juega* se apunta también
  (`partida.ver_tutorial`). Además, una flecha en el suelo hacia la puerta que toca, una llavecita sobre el zombi de la
  llave y un primer apartamento fácil (3 zombis, sin la llave, vendas en el armarito). Lo demás (*Vendas*, *Jefes*,
  *La vida en tercios*...), con sus ventanas de siempre. Con la guía, no se sale de la sala de mantenimiento al pasillo mientras quede algún «!»
  en ella (`partida.falta_sala`: Johnny dice «¡CREO QUE MEJOR INVESTIGO UN POCO MÁS!» y no sale la flecha; el del ordenador
  cuenta solo por sus tutoriales y el regalo, `ordenador.falta_ver`: un enemigo nuevo en Sujetos o un logro sin cobrar
  no encierran a nadie, L37; se prueba con `--marcas-sala`). Sale en la partida 1 o si se pidió con «Que vuelvan a salir todos» (`Tutoriales.olvidar`
  apunta `guia_otra_vez`). Se prueba con `--guiado` y, con un jugador que no hace caso, `--guiado --sin-hacer`. La
  ventana de los tercios sí sale con la guía, al perder el primero (M35; `--guiado --tercios`).
- `supervivientes.gd` (el encerrado en su baño, la horda, los vecinos; la horda dura 1 minuto de cerradura con unos 150 zombis en grupos cada vez más seguidos y por tramos de 20 s, `HORDA` y `TIPOS`, M40) y `aliado.gd` (cada superviviente que te
  acompaña; sus hojas, en `HOJAS`; sus disparos despiertan a los zombis dormidos, como los de Johnny, M43, `--oido-aliados`; en la horda, delante de la puerta, trastea en la cerradura: echado hacia ella, a empujones, con chispitas que lucen a oscuras y un clic, `trastear`, M63). Los rescates propios: `escolta.gd` (farmacéutica), `averia.gd` (técnico),
  `barricada.gd` (ferretero) y, en la torre, cada uno en su sala nueva desde el 31 dic, `hackeo.gd` (el informático joven de la
  torre, id `programador`; 31 dic, el dueño: en la Sala de servidores, habla por `comunicador.gd`, suelta el mutágeno por los conductos y la
  tropa de élite muta; acompañando, `dron.gd`, un señuelo del grupo `senuelos` al que van los durmientes hasta romperlo; su precio de empleado,
  `Supervivientes.precio`, y lo de acompañar: `abre_codigo`), la
  limpiadora de noche, id `limpiadora`: encerrada en el cuarto de la limpieza de la Zona de residuos, con la masa de mutágeno en la puerta (`masa_residuos.gd`, 31 dic);
  ya rescatada, la fregona barre 200° en vez de 140°, `Supervivientes.FREGONA_ANCHA`;
  acompañando, tira lejía, `lejia.gd`, y
  `huida.gd` (la secretaria, id `recepcionista`; 31 dic, idea del dueño; en la partida desde ese día; con los tres de la torre rescatados, el logro «Horas extra»; su dibujo, de GPT y animado en PixelLab, `assets/sources/superviviente-secretaria-gpt/`, hoja `superviviente-secretaria160`: agachada, `encogido_s`, y huyendo, `correr_<dir>`): se la persigue por las
  cuatro plantas, primero en Recursos Humanos y luego en una habitación pequeña de otra sala (`Huida.ESCONDITES`: Cuarentena del animalario,
  Habitación de aislamiento de los dormitorios y Almacén de gases del quirófano, a sorteo). Cerrada hasta limpiar la sala; al acercarse Johnny se
  escapa (`Aliado` en modo `huye`) y pasa a la planta siguiente (`Supervivientes.mover_rescate`); en la última se une. Si en una planta no se la
  encuentra, se pierde. El evento de la sala no pone a nadie en su habitación (`sitio.escondite`). Ya rescatada, al llegar a cada planta dice dónde
  está lo que abre la sala del jefe, `Supervivientes.pista` y `avisar_pista`; acompañando, las armas que salen del baúl no gastan partida
  (`Armas.sin_gasto`) y las que ya la habían gastado la recuperan (`Armas.gastadas`, `partida.devolver_partidas`); `--edificio torre --rrhh`.
  `tornos.gd` es su rescate de antes, detrás del mostrador del vestíbulo (`Planta.mostrador`): sin usar.
- **Interpolación de física** (`project.godot`): para que en pantallas de 120 o 144 Hz no vaya a saltitos, Godot dibuja en
  sitios intermedios entre paso y paso de física. `pantalla.gd` la apaga para todo el juego y solo la lleva Johnny
  (`johnny.tscn`, con todo lo que le cuelga y su cámara, que va al ritmo de la física): lo que se mueve en cada fotograma en
  vez de en cada paso temblaría con ella. Si a Johnny le llevan de golpe más de `SALTO` (otra habitación, un evento), él
  mismo se lo dice a Godot (`_notification`). Lo que cuelgue de Johnny y se mueva solo, en `_physics_process` (como
  `aura_arma.gd`). Se mide con `--suavidad` (con `--disable-vsync --max-fps 144` delante, como en una pantalla de 144 Hz).
- `registro.gd` (autoload `Registro`, el primero de todos): el registro de errores para que el jugador lo mande. Godot ya
  escribe la consola en `user://logs/godot.log` (en Windows, `%APPDATA%\Johnny Rush\logs`, los 5 últimos); esto le pone
  al arrancar una cabecera (versión del juego, `application/config/version`, sistema, procesador, tarjeta, memoria,
  pantalla e idioma), las migas `Registro.apuntar("...")` (la planta a la que llega, en `partida.gd`), y los errores y
  avisos con su archivo, línea y trazas del script, contados en `errores` y `avisos`. Guarda las últimas 400 líneas en
  memoria para la web, que no tiene archivo (hasta el 10 nov hubo un botón en Opciones para abrirlo o copiarlo; ahora está
  «Contáctanos», que no lo manda). Al cerrar el juego escribe el resumen, «Registro al cerrar: N
  errores y M avisos» con cada uno distinto y cuántas veces salió: así se ve de un vistazo si una prueba `--captura` (o
  la partida de un jugador) ha ido limpia. Detrás, Godot suelta al apagarse unas líneas de «leaked at exit» y «resources
  still in use»: son los dibujos y letras que guardan las `static var` de los scripts, no afectan y se dejan (9 nov).
  Se prueba con `--registro`.
- `skins_web.gd` (`SkinsWeb`): en la web, baja aparte las hojas de las skins la primera vez que hacen falta (`docs/WEB.md`); en el `.exe`, nada.
- `contacto.gd` (`Contacto`): «Contáctanos» de Opciones → General (la página, `contacto()` de `opciones.gd`). Manda el
  mensaje del jugador (solo el texto, sin datos técnicos) a `api/contacto.js`,
  en Vercel, que abre un aviso en el repositorio privado de mensajes. En las pruebas no sale nada del ordenador. Todo en
  `docs/MENSAJES.md`; se prueba con `--contacto`.
- `pantalla.gd` (autoload): cómo llena la imagen la ventana (`escala_para`, sin bordes y con los píxeles exactos si se puede;
  la prueba es `--escala`) y la pantalla completa del ordenador; arranca como se dejó y la cambian F11 y Alt+Intro
  (`Tactil.pantalla_completa()` la cambia y la guarda). Se prueba con `--pantalla`. Y el **brillo** de Opciones → Pantalla
  (`poner_brillo`, ajuste «brillo» de 0 a 100, 50 = sin tocar): una capa por encima de todo que vuelve a pintar la pantalla
  más clara o más oscura (`escenas/luces/brillo_pantalla.gdshader`); en 50 no está. Se prueba con `--brillo`. Ver `docs/ESCRITORIO.md`. También pone
  el tope de imágenes por segundo: 240 siempre (`TOPE`, por si el vsync falla y la gráfica se pone a tope) y 30 con el juego en
  segundo plano (`FUERA`: otra ventana delante o minimizado; las pruebas `--captura` no se frenan). En la web, pide
  al navegador que deje Esc para el juego mientras dura la pantalla completa (`QUEDARSE_ESC`, ver `docs/WEB.md`), y a cada
  mando que se enchufa le pasa `Controles.ordenar_mando` (M73).
- `formas.gd` (`Formas`): `disco`, `arco`, `poligono` y `polilinea`, lo mismo que `draw_circle`, `draw_arc`, `draw_colored_polygon` y
  `draw_polyline` pero pintado con primitivas: en la web, 200 polígonos por fotograma tardan un segundo (`docs/WEB.md`).
  Todo el juego pinta con ellas. Se prueba con `--formas` (píxel a píxel contra las de CanvasItem) y `--dibujos`.
- `sonido.gd` (autoload: efectos sintetizados y música; el gruñido de zombi al pulsar JUGAR en el menú principal (solo ahí), `grunir`:
  `assets/sonidos/grunido.ogg` (`GRUNIDO`, de PixelLab, al doble de velocidad: los hechos con código sonaban a perro y a
  helicóptero), por su propio reproductor (si se pulsa otra vez, empieza de nuevo); cada efecto cambia un poco al azar de tono y de volumen cada
  vez que suena, salvo los `"fijo"` de los menús y los avisos, y los que llevan ruido se graban en 3 versiones; se
  prueba con `--sensacion`. La música va por capas: cada canción son dos `.ogg` que suenan a la vez, la base y la que
  sube y baja, y `MOMENTOS` dice cuáles se oyen según el momento (`Sonido.musica("menu" | "horda" | "jefe" | "")`) y
  los zombis despiertos, que cuenta cada medio segundo: explorando, el ritmo entra con uno; en la horda, la melodía,
  con `MUCHOS` (6); con el jefe, la capa intensa, cuando sale. Suben en 1 s y bajan tras 5 s sin hacer falta. En la
  partida, `"menu"` pone la canción de explorar de ese edificio (`EXPLORAR`, por `Sonido.edificio`, que pone la partida
  y el menú principal deja en `""`; fuera, la del menú, de una sola capa); `liberar` suelta las canciones que ya no
  tocan, para que en la web no haya más de dos guardadas (tres en la sala del jefe). Se prueba con `--musica`), `controles.gd` (las teclas cambiadas en Opciones; y `con_mando`, si se juega con el mando: lo último que se ha tocado,
  que mira `pantalla.gd` con `fijarse`, M44; y `ordenar_mando`, que en la web da el orden estándar a los mandos que el
  navegador no reconoce, para que su L2 no sea Start, M73, ver `docs/CONTROLES.md`).

**ui/**
- `hud.gd`: desde el 19 nov, en el ordenador, la pantalla va **partida en HUD y juego**: el HUD en su franja de abajo
  (`FRANJA`, 100 de alto, con fondo liso y una raya arriba: `pintar_fondo`), en una fila y a su tamaño (`ESCALA_FRANJA`, 1;
  en el móvil sigue `ESCALA`, 1,5, encima del juego y sin franja): la vida con las balas, el mutágeno y el escudo encima; las
  curas; el nombre del sitio con el minimapa debajo (a 2/3, `MAPA_FRANJA`), y las armas. `Pantalla.franja_hud` dice lo que
  tapa la franja (0 en el móvil y fuera de la partida): con ella `partida.encuadrar` corre la cámara (mira la mitad de la
  franja más abajo que Johnny, `Camara.position`, y su límite de abajo pasa del mapa lo que tapa la franja), el viñeteado
  (`ambiente.gd`) y las flechas del borde (`supervivientes.flecha`) se quedan en el juego y la presentación del jefe no baja
  del mapa. Prueba: `--franja-hud`. El HUD (con la barra del escudo, M22: pegada encima de la de vida, a media altura, con su marco `barra-escudo.png`,
  sacado de `barra-vida.png` cogiendo solo algunas de sus filas para que no se deformen los remaches; mientras se ve,
  las balas y el depósito suben encima de ella; `mover_escudo`, `pintar_escudo`, `con_escudo`; se prueba con
  `--escudo`). El escudo (Acero, Blindaje, Endurecimiento: `johnny.escudo`, M23) se gasta antes que la vida: en
  `johnny.quitar_vida`, todo lo que le quitan (golpes, charcos, el ácido del Glotón) sale del escudo, ya rebajado por
  Durito, y lo que sobra del golpe que lo rompe, de la vida.
- `cuenta_atras.gd` (`CuentaAtras.dibujar`, M64): la cuenta atrás de arriba, la misma para la horda del rescate, la
  barricada, la avería y la joyería: la barra en el marco de la barra de vida (`barra-vida.png`, ×1,5), llena como la
  sangre (brillo arriba, sombra abajo) y el texto encima con contorno, sin caja; los últimos diez segundos, el número
  en grande. Cada uno le pasa su texto, sus colores y lo hecho.
- `barra_jefe.gd` (la barra de los jefes, con la de armadura), `presentacion.gd` (la entrada de cada
  jefe), `menus.gd` (pausa y fin; desde el 11 nov, al ganar el cartel solo trae tiempo, dólares, enemigos derrotados y la nueva mejor marca, sin frase de debajo; desde el 14 nov, al ganar y al caer, dos botones: «Jugar otra vez» (señal `reintentar`: `partida` recarga la escena, el mismo edificio desde la sala de mantenimiento; sin la tecla R, que quitó el M102) y «Menú principal»; el cartel del final dice al caer
  quién te ha pillado, `quien_te_pilla`: el dibujo, el nombre y la frase del bestiario o el icono y el consejo de su
  peligro; lo conseguido en la partida, que saca `partida.conseguido` comparando el guardado con `al_empezar`; sus botones
  no hacen caso hasta pasado `ESPERA_FIN`; se prueba con `--derrota`), `menu_principal.gd` (menú y «Elige edificio»; al abrir el juego, encima, el aviso de fotosensibilidad, `aviso_luces.gd`
  (`AvisoLuces`, una vez por cada vez que se abre el juego; cualquier tecla, clic, toque o botón lo quita; prueba `--aviso`); desde el 11 nov, la tarjeta de un edificio completado solo dice «Récord: m:ss», el reto del día es un botón grande con «Premio $10» debajo y su cuadro al pasar el ratón (`boton_reto`, `cuadro_reto`; prueba `--edificios`); desde el 16 nov (M120), el reto del día solo sale tras completar algún edificio (si no, un letrero gris) y encima del selector de mejora pone «Compuesto VD-7»; en la web, «Salir» no puede cerrar la pestaña y abre una despedida, M46, `--despedida`; al lado de Tutorial y Opciones, el hueco en uso, «Partida 1», que abre `huecos.gd`; si se cambia el idioma en Opciones, se
  monta otra vez), `opciones.gd` (con el botón de idioma; al cambiarlo se rehace entera, `reconstruir`; la lista de idiomas, con botones que llenan el sitio hasta «Volver»; Contáctanos, también para avisar de un texto mal
  traducido (desde el 12 nov, en vez del botón aparte con un formulario de Google); el temblor de
  pantalla (`TEMBLORES`) y, en el móvil, todo dentro de una caja con barra porque no cabe; la pestaña Créditos, con `AUTORES` y
  `LETRAS_DE_OTROS`, y sus licencias, `texto_de_licencias`: las de esas letras y las de Godot y sus piezas), `tactil.gd`
  (controles del móvil), `tema.gd` (aspecto; a la letra normal le faltan `·` `×` `<` `>` `…` `—`: los saca de Jersey 25, su
  respaldo; `crear_liso()`, el mismo tema con la letra lisa Rubik, para los tutoriales y el aviso de fotosensibilidad), `ambiente.gd` (viñeteado, poca vida, escarcha), `botones.gd`
  (autoload: el saltito de los botones), `tele.gd` (la emisión de las noticias, solo la pantalla con los subtítulos debajo, a `escala` 2 en la tele de los salones y 1,5 en el reproductor; con `continuo` pasa sola de un trozo al siguiente, como un vídeo, y avisa con `acabada`; mientras sale cada subtítulo, la reportera «habla» con pitidos de 8 bits sin palabras, `voz_reportera.gd` (M93: sílabas de onda cuadrada con la nota y el largo al azar, por el bus de Efectos y su propio altavoz, que se calla al saltar la frase, en la pausa y al cerrar; prueba `--voz-reportera`, que deja una muestra en `capturas/voz-reportera.wav`); `adelantar()` es el clic izquierdo del que tiene prisa, en la tele del salón y en el reproductor (también A del mando, Intro o Espacio en la del salón): acaba la frase de golpe y, ya acabada, pasa a la siguiente; `reproductor.gd` es el reproductor de los 90 de VIDEOS.EXE: el mueble, la calle de detrás (la del 14, la del centro o la de la torre, según el
  `sitio` de la noticia) y la reportera son dibujos de PixelLab de `assets/ui/tele/`; la boca al hablar y el parpadeo, a mano. Lo que dice la reportera va con letras de 18 y por
  trozos, los que caben en el cuadro (`partir`, que mide con el mismo texto; en chino, letra a letra): al pulsar, el siguiente).
- `arbol_talentos.gd`: el árbol de talentos de ConserjeOS (MUTACIONES.EXE desde el 15 nov; antes TALENTOS.EXE), desde el 6 nov. Una chapa oscura con las tres
  ramas a la vez, cada una de su color (`COLORES`: Militar rojo, Superviviente verde, Químico amarillo), dibujada con
  código (`_draw`): cada talento es un hexágono con su icono y sus cuadraditos, y las rayas al que pide se encienden al
  llenarlo. Encima de cada hexágono, un botón transparente `b_<id>`. La ficha (qué hace, ahora y con otro, qué abre y
  el pie: desde el 15 nov solo el precio, en un marcador con la hélice y sin las rayas apagadas de las cifras, verde si
  llega y gris si no: `marcador_precio`, `CHAPA.dibujar_marcador` con `solo_luz`) sale al lado del que está bajo el ratón o, con el teclado, el mando o el dedo, del marcado
  (`quien`, `modo`); con el dedo, el primer toque solo la enseña y el segundo compra (`al_pulsar`, `listo`). Las flechas
  van de hexágono en hexágono sin escaparse al escritorio (`poner_vecinos`). Arriba a la izquierda, el mutágeno (`mutageno`,
  el guardado más el de la partida, en el mismo marcador fijo que el inventario, sin dibujo al lado: `CHAPA.dibujar_mutageno`). Prueba: `--arbol-talentos`
  (también mide el pie más largo en cada idioma). La chapa y sus colores los comparte con la tienda de armas: están en
  `chapa.gd`.
- `chapa.gd`: lo que comparten el árbol de talentos y la tienda de armas: los colores de la chapa oscura (`BORDE`,
  `CHAPA`, `REMACHE`, `TEXTO`, `AMARILLO`...), `dibujar` (el marco con sus remaches), `dibujar_ahorrado` (el billete y
  la pantallita de caja registradora, con el «$» pegado a la cifra; `caja_ahorrado` dice dónde acaba; con `fijo`, la
  de 4 casillas del inventario, sin el billete: la de la tienda de armas desde el 15 nov) y
  `dibujar_mutageno` (el marcador fijo del inventario, con la hélice en morado, en el árbol de talentos).
- `tienda_armas.gd`: la tienda de armas de ConserjeOS (ARMAS.EXE), desde el 6 nov. Todo a la vez, sin desplazarse: a la
  izquierda, una fila por grupo (`GRUPOS`: Cuerpo a cuerpo, A distancia y Especiales, de `Armas.familia`, y Arrojables,
  de `Lanzables.PRECIOS`) con sus casillas (el icono, sin precio: sale en la ficha; lo que llevas y lo lleno, con el borde verde, sin letrero (el botón de la ficha dice «LLENO» desde el 15 nov); desde el 16 nov, lo que te llega con el borde amarillo y lo que no, con el dibujo muy oscuro:
  `estado`). A la derecha, la ficha fija de lo elegido: el dibujo ×3, los medidores de 10 cuadraditos (`medidas`,
  `valor`; cada uno contra el arma de la tienda que más tiene de eso, `maximos`; los llenos, con los colores de las barras
  del inventario, `INVENTARIO.color_barra`, desde el 15 nov), qué hace (`INVENTARIO.QUE_HACE`; sus
  números y cuántos llevas ya no, desde el 11 nov) y el botón de comprar (`b_comprar`, sin foco: compra lo de la ficha). Desde el 15 nov solo enseña el precio, en un
  marcador como el de lo ahorrado pero sin rayas apagadas (`CHAPA.dibujar_marcador` con `solo_luz`): amarillo si llega y
  gris si no (`dibujar_comprar`); con el baúl lleno (lo comprado va allí desde el 15 nov), «Baúl lleno» y no se compra
  (`estado` "lleno"). Sin nada
  elegido (al abrir con el ratón), la ficha dice que se pase por un arma y lo de esta partida (`nota`); cómo va la
  tienda lo cuenta su tutorial («tienda», la primera vez que se abre: `ordenador.abrir`). El regalo de bienvenida
  (desde el 10 nov Johnny empieza solo con la fregona: `Armas.SIEMPRE`): la primera pistola, gratis una sola vez
  (Guardado `regalo_cogido`, `es_regalo`), y desde el 15 nov también un molotov, una granada y una atraedora
  (`REGALO_LANZABLES`, Guardado `regalos_lanzables`), con un «!» en cada casilla (`regalos_a_la_vista`), «¡COMPRA UN
  ARMA!» en la ficha vacía y «Regalo de bienvenida» en su botón. Va al baúl, como todo lo comprado. Mientras quede algo
  sin coger (`regalo_pendiente`), ARMAS.EXE y la mesa del ordenador llevan su «!» (`novedades`) y no se sale de la sala
  de mantenimiento (`partida.cruzar`). Se prueba con `--regalo`. Lo elegido es, con el ratón, la última casilla por la que pasó (se queda al ir hacia «Comprar»); con
  el teclado, el mando o el dedo, la marcada (`quien`); tras comprar se rehace con lo comprado elegido. Con el dedo, el
  primer toque enseña y el segundo compra (`al_pulsar`, `listo`). Los textos largos se parten a mano (`partir`; en
  chino, letra a letra). Prueba: `--tienda-armas` (con fotos en alemán, ruso y chino). Las armas que tienen sus
  dibujos de la tienda (`assets/ui/tienda/<id>.png`, 48 en diagonal, para la casilla, y `<id>-grande.png`, 96x48 en
  horizontal, para la ficha a ×2; `dibujo_tienda`, de PixelLab: `assets/pixellab.json` → `tienda-dibujos`) los usan; las
  demás, el icono de siempre. Desde el 16 nov el dibujo de 48 sale en **todos** los sitios donde hay un arma (también la
  fregona): `Objetos.textura(nombre)` da el de la tienda si lo hay y, si no, el icono de 32 (`Objetos.de_tienda` dice
  cuál es). Lo usan el HUD, los botones del móvil, la pausa (`Tema.icono_y_texto`), el inventario, el baúl y el banco
  (`inventario.dibujo`: en las casillas pequeñas, en el cuadro de 32 del icono viejo), las armas del suelo
  (`partida.soltar_arma`, a ×1) y el premio de la joyería (64 de lado). Cada sitio lo pone en el cuadro que ocupaba el
  icono viejo. Prueba: `--dibujos-armas` (y `--edificio centro --joyeria`).
- `archivador_logros.gd`: los logros de ConserjeOS (LOGROS.EXE), desde el 7 nov. La misma chapa oscura, como un
  archivador: arriba, lo ahorrado y, a la derecha, «Logros 10/42» y «Por cobrar $X». A la izquierda, un botón por página
  (`b_tema_<tema>`): «Resumen» y uno por apartado de `Logros.TEMAS`, con su barrita, su cuenta y un «!» si tiene algo por
  cobrar; las barras, en amarillo mientras falta y en verde al completarlas. A la derecha, la página (`pagina`, que se queda al rehacer la ventana):
  el Resumen enseña lo que hay por cobrar (los que no caben, «Y N más»; si no hay nada, «Casi lo tienes»: los que se
  hacen varias veces y van más avanzados) y «Cómo vas», una barra con todos y una por apartado; un apartado, sus logros
  en filas (`b_<id>`: icono, nombre, su barra si `meta` > 1, lo que pide cortado con «...» y la placa del premio: apagada,
  amarilla «Cobrar $X» o verde «Hecho»). Pulsar una fila cobra (`ordenador.cobrar_logro`); lo que pide, entero, sale en la
  línea de abajo. `programa_logros` lo monta, le pone a cada botón su línea de abajo y decide qué se marca. Prueba:
  `--archivador-logros`.
- `carpeta_dosier.gd`: el Dosier de ConserjeOS (DOSIER.TXT), desde el 7 nov. La ventana va maximizada (tapa los iconos)
  y, encima de la chapa oscura, una carpeta de archivo marrón con una pestaña por edificio (`b_edificio_<id>`, «Apartamentos
  2/5»). A la izquierda, las páginas del edificio como fichas (`b_<id>`: en papel las
  encontradas, con «Página N» y su título; arrancadas las que faltan, solo con «Página N»); a la derecha, la hoja de la que se mira,
  con un clip (cambia al pasar por una ficha, `ver`). El edificio y la página se quedan al rehacer la ventana
  (`recordado`, `recordada`). Sin desplazarse. `programa_dosier` lo monta y le pone a cada botón su línea de abajo (quién
  la llevaba o dónde buscarla). Prueba: `--dosier-carpeta` (también si cabe cada hoja, en alemán, ruso y chino).
- `hoja_dosier.gd`: una página del dosier dibujada como expediente de Velaria Corp. (`Historia.hoja()` y
  `hoja_arrancada()`; la usan la ventanita de página encontrada, `menus.pagina`, y la carpeta). Papel viejo con motitas y
  un cerco de café; el logo de Velaria (`assets/ui/velaria-logo.png`, 24x24, de `tools/logo_velaria.py`, sacado de la imagen de GPT: una luna creciente
  morada en un círculo azul marino; lo eligió el dueño el 7 nov y es el logo de Velaria para todo), «Investigación del sueño», código de
  barras y referencia (`VD7-AP-01`: edificio y número); la franja con el edificio, «HALLADO EN» y n / total; el tipo, el
  título, el sello de «CONFIDENCIAL»; el texto a todo lo ancho (la foto del muerto se quitó el 7 nov) y la nota en un
  pósit (amarillo, con la esquina doblada, pequeño y casi cuadrado: las notas son cortas; la nota, letra a letra como escrita a mano con boli, `a_mano_en`, siempre a 16), pegado abajo a la derecha; las últimas líneas del texto se estrechan para dejarle sitio. Mide de alto lo que necesita: si pasa de `alto_max`, prueba con la letra más pequeña y la
  cabecera compacta (`PRUEBAS`); nunca corta texto. La arrancada es el trozo de arriba, roto, con `Historia.falta()`.
- `ordenador.gd`: ConserjeOS (talentos, tienda de armas, logros, Dosier, Vídeos, Colecciones). Colecciones es solo el bestiario desde el 8 nov, titulado «Sujetos» (desde el 11 nov también su icono y su ventana, SUJETOS.EXE; por dentro sigue siendo "colecciones"). Desde el 11 nov todas las ventanas van maximizadas y sin la barra de explicación de abajo (`info` se sigue montando escondida: las pruebas leen su texto) (los objetos y las páginas ya no salen; las páginas, en DOSIER.TXT),
  maximizado: arriba lo visto con su barra, dos pestañas (`Bestiario.familias()`: los durmientes, zombis de siempre, y los
  sonámbulos, los jefes) con las páginas de 12 a su derecha, a la izquierda la ficha (`ficha_bestiario`: el enemigo grande y moviéndose bajo la lámpara de `assets/ui/foco-sujetos.png` (de GPT, `tools/foco_sujetos.py`), con polvo y algún parpadeo; si falta, una interrogación casi negra
  grande, `assets/ui/interrogacion.png`, la de GPT con el dibujo de la «!»; debajo, con la letra lisa, su nombre, dónde sale, su frase y cuántos se han matado, `matados` del guardado, que suma `partida.contar_matado` al acabar) y a la
  derecha la cuadrícula (`casilla_zombi`; jefes con marco dorado; los que faltan, con la interrogación). Se prueba con `--coleccion`. Al comprar o subir algo
  el programa se rehace entero: `marcar` deja cada desplazamiento en su sitio sin que se note (arriba, al abrirlo; se
  prueba con `--ordenador-arriba`, con clics de verdad). Con el teclado o el mando, Godot solo pasa a un botón que se
  vea: `encadenar` le dice a cada botón de una lista con desplazamiento cuál tiene encima y debajo (`--ordenador-teclado`). La tienda es
  `tienda_armas.gd` (`programa_armas` la monta y le pone a cada casilla su línea de abajo). Desde el 15 nov lo comprado
  va al baúl, sin estrenar (`comprar_arma`; los arrojables, de uno en uno, `comprar_lanzable`, a su casilla con
  `Objetos.arrojables_al_baul`), y el baúl lleva un «!» hasta abrirlo (Guardado `baul_nuevo`, `mapa.marcas_sala`). Con el
  baúl lleno no se compra. Antes iba a la mano (y con dos armas de ese tipo, la de repuesto al baúl: `repuesto_al_baul`,
  quitado). Las pruebas que compran un arma para usarla la sacan con `comprar_y_llevar` (`prueba_comun.gd`); la tienda
  se prueba con `--tienda` y `--tienda-armas`. Cada programa se abre con sus desplazamientos arriba (`marcar()`: marca el botón y, pasado un fotograma, ya colocado todo, deja cada desplazamiento en su sitio; al volver a abrir el mismo tras comprar o subir algo, donde estaban). Se prueba con `--ordenador-arriba`. Los iconos con algo nuevo (`MESA.novedades`: cada programa con su tutorial sin ver, que sale al abrirlo la primera vez, `MESA.TUTORIAL_DE`; Colecciones y Logros por cobrar; la tienda sin el regalo cogido. El rótulo amarillo, solo con lo de verdad nuevo, no por el tutorial; se prueba con `--marcas-sala`)
  llevan el rótulo en amarillo y un «!» que bota en la esquina (`marca_nuevo`); se ponen y se quitan con `poner_aviso`, y
  `refrescar_avisos()` los pone al día con el guardado al abrir Colecciones o cobrar un logro, sin tener
  que apagar (y al apagar también se pone al día el «!» de la mesa). Y los avisos de sucesos, además de la
  línea de abajo (`partida.decir`), dan un grito grande encima de Johnny como el de la llave (`partida.gran_aviso`:
  nuevas, logro y skin nueva); la skin sin ver se apunta en `skins_nuevo` del guardado hasta que se abre la taquilla.
  Se prueba con `--novedades` y `--avisos-ordenador` (que se quitan al mirar o cobrar).
- **Las noticias (M91):** ya no están en el ordenador. Cada planta generada tiene **una tele** que enseña las noticias de
  Canal 8: `Planta.tele_de_la_planta` marca un mueble `tv` de un salón de un apartamento normal, al azar (`tele: true` en el
  mueble y `sitio.tele = {"estado": "apagada"}`; `mapa.gd` le cuelga `tele_salon.gd` y su zona de uso). Al limpiar ese
  apartamento (`partida.encender_tele`) y si queda alguna noticia sin ver de ese edificio, se enciende («encendida»: pantalla
  en blanco, luz, «!» encima). Con el clic delante (`partida.abrir_tele`) sale `menus.noticia` con el juego parado: la primera
  todas las noticias del edificio que no están en `videos_vistos` y cuya página ya se tiene, **seguidas** (`Historia.noticias_pendientes`,
  `partida.poner_noticia`; así se pone al día quien cogió páginas sin ver su tele), cada una vista seguida (`Tele.continuo`), solo la pantalla de la tele grande con los subtítulos debajo. Cada una vista entera queda en `videos_vistos`; al acabar la última, la tele se apaga para siempre («vista»);
  si se cierra antes (Apagar o Esc), sigue encendida con las que falten. Cada ranura de guardado lleva sus vistas. **VIDEOS.EXE**
  (`programa_videos`, en el ordenador): pestañas por edificio como el Dosier y «Vídeo 1, 2…» (los no vistos, apagados), y el vídeo en
  un reproductor multimedia de los 90 (`reproductor.gd`: pausa, parar, anterior, siguiente y contador; barra y volumen de adorno). Se prueba con `--noticias`.
  **En la torre** no hay teles: las noticias salen en uno de los ordenadores ya dibujados de sus salas (31 dic, el dueño), uno por planta
  (`Planta.TELE_EN`, "salas"; el invernadero no tiene). El mismo `tele_salon.gd`, con la pantalla de cada mueble en `PANTALLAS` y, los que se
  ven por detrás (`DE_ESPALDAS`), solo el resplandor y el «!». Se prueba con `--edificio torre --noticias-torre`.
  **Ligado al dosier:** ya no suelta páginas ningún jefe. Cada planta tiene su muerto con una página (`planta.cientifico`) y
  lleva la **primera que te falte** del edificio (`Historia.pendiente`; si no la coges, la lleva el de la planta siguiente),
  pero cada página tiene su planta mínima (`Historia.pagina_de_planta`, `partida.pagina_aqui`): la 1 en cualquiera, la 2 desde la
  primera, la 3 desde la segunda, la 4 en la tercera; si la que toca aún no sale en esa planta, allí no hay muerto. La 5 solo
  sale con el edificio completado, y en una sola planta por partida (`partida.planta_pagina5`, sorteada al empezar). La noticia N
  se hace con la página N: la tele solo se enciende si has cogido la página de esa planta (`partida.tele_con_pagina`; o si en esa
  planta no hay página que coger) y queda alguna noticia cuya página ya tienes. Se prueba con `--dosier-plantas`. Al coger la página con el apartamento de la tele ya limpio, se enciende al momento.
- `inventario.gd`: **partido en 9 piezas** (10 dic; antes, un solo archivo de 3.200 líneas). Son 9 archivos encadenados:
  cada uno «se apoya» en el anterior (`extends`), como las pruebas, y el de arriba del todo, `ui/inventario.gd`, es el que
  usa el juego (`partida.gd`, las pruebas, la tienda de armas y el ordenador lo cargan igual que antes). Para el juego es una sola
  cosa: lo de una pieza se usa desde cualquier otra con su nombre, sin más. Dónde está cada cosa, de abajo arriba:
  - `ui/inventario/piezas.gd`: lo que recuerda la pantalla abierta (`abierto`, `sel`, `arrastre`, `llevando`…), las
    medidas y los dibujos (`ORIGEN`, `FICHA`, `MOCHILA`, los colores del banco, `QUE_HACE`), los «ladrillos» (`boton`,
    `rotulo`, `cinta`, `casilla_inv`, `dibujo`, `estampa`, `renglon`, `tecla`, `estilo`…) y las reglas pequeñas que miran
    todas (`existe`, `elegido`, `no_vale`, `se_saca`, `que_hace`, `cosas_baul`, `color_barra`, `familia_nombre`…).
    Y una lista de **avisos**: las funciones de más arriba que también llaman las de abajo (`pintar`, `tocar`, `cerrar`,
    `usar`, `tirar`, `pintar_ficha`, `levantar`…). Una pieza solo ve lo suyo y lo de debajo, así que esas se repiten ahí
    vacías y la de verdad ocupa su lugar: **si se cambia lo que recibe una, se cambia también su aviso** (si no, Godot
    se queja al arrancar). Una función nueva que se use desde una pieza de más abajo, igual: su aviso en esa lista.
  - `colocar.gd`: en qué casilla va cada cosa (`colocar`, `pintar_grupo`, `colocar_en`), «Mover» (`llevando`,
    `mover_marca`) y «Ordenar».
  - `mochila.gd`: la pantalla del inventario (`pintar_inventario`, partida en `johnny_y_sus_armas`, `lanzables_a_mano`,
    `llave_y_marcadores` y `grupos_del_centro`), las mutaciones, Johnny (`muneco`) y los arrojables.
  - `baul_guardar.gd`: guardar y sacar del baúl (`guardar`, `sacar`, `guardar_todo`, `meter_en_baul`…) y «Destruir».
  - `baul.gd`: la pantalla del baúl y su ficha (`ficha_baul`, con un trozo por cosa: `ficha_baul_arma`,
    `ficha_baul_lanzables`, `ficha_baul_mochila`, `ficha_baul_municion`, `ficha_baul_guardado`).
  - `banco.gd`: el banco de trabajo y `mejorar`.
  - `ficha.gd`: la ficha del inventario (`pintar_ficha`, `ficha_arma` con sus barras, `ficha_objeto`…) y la línea de teclas.
  - `arrastrar.gd`: arrastrar con el ratón o el dedo (`levantar`, `destinos`, `soltar_en`, los saltitos).
  - `ui/inventario.gd` (la puerta): abrir, cerrar, `pintar`, el foco, tocar una casilla, el teclado y el mando (`_input`)
    y lo que hacen los botones del inventario (`usar`, `poner_guardada`, `mover_lanzable` y `tirar`, con un trozo por
    cosa: `tirar_municion`, `tirar_de_la_mochila`, `tirar_lanzables`, `tirar_guardada`, `tirar_de_la_mano`).

  El inventario «todo a la vista», desde el M100 (13 nov) dentro de una mochila abierta de GPT (la
  referencia vaciada, `assets/ui/inventario-mochila.png`; sin el marco gris ni el título), más pequeño que antes para que
  se vea la mochila entera (casillas de 48, armas de 64, Johnny a ×3; la letra, igual), con la ficha en un papel
  cuadriculado con clip (`FICHA`, letra oscura), los títulos de grupo en tiras de cinta (`cinta`) y la llave en una
  etiqueta de cartón (`hueco_llave`) con el dinero a su derecha en la pantallita de la tienda de armas
  (`chapa.gd`). Sin números «x/y»: ni en los títulos ni en las casillas de armas y arrojables; sin «F cambia». Los
  cuadraditos de las barras de la ficha, por colores (`color_barra`: rojos hasta 3, amarillos de 4 a 7, verdes de 8
  a 10). Los cuatro dibujos, de `tools/inventario_gpt.py` (prueba: `--mochila`). Arriba, en medio y encima de la
  cremallera, las 4 casillas de las mutaciones de los jefes que lleva (`fila_mutaciones`, 17 nov; en el juego,
  «efectos secundarios»), con sus dibujos a la mitad (`assets/ui/mutaciones/mini`, de `tools/muebles_gpt.py`): al pasar
  por una se despliega debajo su recuadro (`globo_mutacion`: nombre con la letra del juego y lo que hace con la lisa; en
  las vacías, «Efecto secundario»). Prueba: `--inventario-mutaciones`. Dentro:
  (en medio, la mochila y la munición, 8 y 8, y abajo, centradas, las 2 casillas
  de las curas, `cuadro`; desde el 13 nov no hay arrojables de repuesto, `Lanzables.REPUESTO` es 0; las curas siguen siendo casillas "m" de la mochila, las últimas), el baúl (`pintar_baul`, `cosas_baul`: objetos, armas y
  arrojables; `guardar_equipo`, `sacar_equipo`), el banco de trabajo (`pintar_banco`, con el banco de frente de fondo, `assets/ui/banco-fondo.png` de GPT, y los textos de encima de la madera en oscuro, `TINTA_BANCO`; desde el M105, 15 nov, la ficha va dentro del tablero claro, justo debajo de las casillas, y las del baúl caben en el alto de 2 filas; `en_banco`, `no_mejora`,
  `mejorar`: sube un nivel un arma o un paquete, de lo que lleva o del baúl, con las piezas de la mochila y del baúl;
  en el juego se llaman «materiales de fabricación» desde el 11 nov, por dentro siguen siendo "pieza_*"). El baúl y el
  banco ya no llevan la línea de teclas de abajo (`pintar_ayuda`, solo en el inventario) ni la frase de qué es debajo
  del nombre; el banco solo dice lo que cuesta, sin lo que tienes ni lo que falta
  y arrastrar con ratón o dedo (`levantar`, `destinos`, `soltar_en`). Desde el 16 nov, cada cosa de Objetos, Munición, Curas y el
  baúl va en la casilla que le da el jugador: los datos no guardan casillas, así que encima va una lista de qué va en cada una
  (`partida.orden_casillas` y, el baúl, «orden_baul» del guardado; `colocar`, `pintar_grupo`, sitios «M3», «U0», «C1», «B12»);
  las claves «m3», «b12» siguen siendo las de los datos. Se mueve arrastrando a otra casilla del grupo (`colocar_en`: va o se
  cambian) o con «Mover» de la ficha (`llevando`, `mover_marca`: mando y teclado), y «Ordenar» lo agrupa por tipo (`ordenar`,
  `tipo_orden`). Prueba: `--ordenar`. Los lanzables se tiran al suelo como las armas,
  de uno en uno o el montón en la zona roja, y vuelven con su calidad y sus partidas (`partida.soltar_lanzable` con
  "tirado"; 15 nov, prueba `--tirar-lanzables`). `taquilla.gd`: la ventanita de las skins (las que no se tienen, con la interrogación de Sujetos en la vista y en su carta; la frase de cada carta, con la letra lisa; la lista mide justo las cartas enteras que caben y la rueda, la barra y la cruceta la mueven de carta en carta, sin cortar ninguna: `igualar` y `rueda`, M112).
- `raton.gd`: el ratón durante la partida: escondido jugando en el modo asistido (salvo apuntando un lanzable), la
  mirilla (dibujada en el código, `MIRILLA`) en el libre y la flecha con un menú abierto. Prueba: `--captura --raton`.
- `tutorial.gd`: la ventana de un tutorial nuevo (`ventana`, con el juego parado; no hace caso las primeras décimas); con la misma pinta, `charla` (lo que cuenta un vecino de los trasteros, con varios botones: `eleccion`)
  y el apartado Tutorial del menú principal y de la pausa (`lista`: los temas por grupos, los no vistos con «???»,
  y la ficha del elegido). La ficha (`ficha()`): el icono, el título y las líneas (sin fotos desde el 8 nov).
- `confirmar.gd` (`Confirmar`): la ventanita «¿Estás seguro?» en el centro de la pantalla, con lo que se perdería y
  Sí / No (el foco empieza en No; el elegido, sea cual sea, se ve en rojo, y el ratón encima también lo elige; Esc o B
  dicen que no). La usan «Borrar partida» (`huecos.gd`) y «Destruir» del
  inventario y del baúl. `Confirmar.preguntar(dueño, detalle).respondido` dice si se ha dicho que sí.
- `relato.gd`: los textos de la historia sobre negro (`Historia.RELATOS`): la introducción y un final por edificio, cada
  uno una sola vez (`relatos` en el guardado; no salen en el reto, y una partida continuada no pasa por la introducción
  pero sí saca el final). Las líneas salen solas,
  cualquier pulsación saca la siguiente y cierra al final; Esc o B la saltan. La abre `partida.ver_relato`: la
  introducción, al final de `_ready`, y los finales, en `subir_al_helicoptero`, antes del cartel del final (menos el de
  los Apartamentos: desde el 16 nov sale al elegir el centro comercial por primera vez, también en `_ready`).
- `panel_dev.gd`: el panel del modo dev (F10, desde cualquier sitio), el único desde el 23 dic: viajar, trucos,
  inventario y lo de la sala de pruebas (jefes, a media vida o quietos, y el jefe de seguridad con su ronda y su rugido
  conectado a `partida._al_rugir`; zombis, líneas de ayuda, diana, skins, piezas al baúl...). Lo que hacen sus botones está en
  `nucleo/modo_dev.gd` (`partida.dev`): `activar()` pasa la partida a `Guardado.en_memoria`; `tocar()`, lo mismo salvo en la sala
  de pruebas, donde apunta cómo estaba Johnny y `salir_de_sala()` lo deja igual. Ver `docs/CONTROLES.md`.

**mapa/**
- `mapa.gd`: monta un sitio (suelos, paredes, choques, muebles, peligros, niebla, navegación; escaparates y neones del
  centro, la azotea, las viviendas). Estilos de cada sala: `ESTILO_DE`, `ESTILO_TIENDA`, `PASILLOS`.
  `acustica_en(pos)`: cómo suena ahí la pistola, "seca", "eco" o "duro", según el sitio y el uso de la habitación.
  `poner_caras` pone la cara (el papel, de 3 casillas) a cada pared con suelo debajo, y a los tabiques que cuelgan de una
  pared con suelo encima (`tabique_colgado`) les sube la tapa del muro hasta lo alto de la pared de al lado (`tapa` de
  `cara_pared.gd`), para que cada habitación quede cerrada a su altura y no se vea el suelo de arriba en un hueco.
- `planta.gd`: la planta, sus zombis y sus salas especiales (mantenimiento, exposición, pruebas de armas, azotea).
  Los zombis de un piso (`horda`): un presupuesto (`BASE`, `POR_NIVEL`, el coste de cada tipo en `COSTE`) repartido por
  el tamaño de las habitaciones y, aparte, `EXTRA_POR_SALA` (2) zombis baratos (lentos, normales o rápidos) en cada
  habitación de los pisos de los Apartamentos: los que quepan, lejos de la
  puerta (`LEJOS_PUERTA`), de los muebles y de los otros. Sin esos 2 había unos 13 por piso; con ellos, unos 27. La prueba
  `--zombis-sala` los cuenta por habitación. En las tiendas del centro comercial, `EXTRA_TIENDA` (M84): 14 de más en la
  sala de venta, 1 en los baños y 3 en las demás salas; de unos 9 por tienda a unos 27. Los cuenta `--zombis-tienda`.
  La sala de mantenimiento se ve como las viviendas ("cajas": vestuario, despacho y taller, cada uno en su caja de
  tabiques con oscuro alrededor), y también los dos edificios enteros: el pasillo de los Apartamentos, sus pisos, las
  habitaciones de sus jefes, y la galería del centro comercial, sus tiendas y las de sus minijefes. Con "cajas", solo hay cara de pared donde el tabique de arriba sigue a los lados
  (`mapa.cara_de_caja`): encima de una puerta de lado entre dos estancias no sale cara, el tabique se ve plano.
  Por dónde se llega: solo la planta baja (el portal del edificio) tiene una puerta de llegada a la izquierda; en las
  demás plantas se entra por las escaleras de la derecha, las mismas por las que se sale de la de abajo, y el pasillo no
  tiene puerta a la izquierda; y la azotea (desde el 28 oct) tiene su puerta de llegada a la derecha, como la salida de
  incendios (`puerta_de_llegada()` de `partida.gd` da la que toca; se prueba con `--llegada`).
  La azotea (la misma en el centro comercial y en los Apartamentos; desde el 11 nov) es entera una imagen de GPT
  (`azotea-gpt.png`, de `tools/azotea_gpt.py`; `mapa.al_aire`: sin caras ni tapas, la imagen hace de suelo, muros y
  barandilla): el helipuerto de hormigón verde a ras de suelo, con su aro amarillo y su H, las líneas blancas, la
  barandilla de los cuatro lados, la caseta de arriba a la izquierda y la pasarela de la derecha, donde está la puerta de
  llegada (`AZOTEA_ENTRADA`). Los muros siguen la barandilla (`AZOTEA_MURO_ARRIBA` 4 filas, `AZOTEA_MURO_ABAJO` 3, a los
  lados 2). Sin aparatos. Lo de dentro de las líneas blancas (`PLATAFORMA`, `plataforma()`) es el ring del jefe final:
  espera en el aro (`AZOTEA_ARO`; `esperando` en `minijefe.gd`) y, al entrar Johnny en las líneas, empieza la pelea
  (`partida.mirar_ring`). No choca nada: se entra y se sale andando. No tiene más puerta que la de llegada: se sale por la escalera del helicóptero. Se prueba con `--azotea`.
  **El piso del cazador** (1 ene 2027, el dueño; `Apartamento.PLANO_CAZADOR`): más ancho y menos hondo que los
  demás (60×24 casillas), con dos filas de estancias anchas, para que luzca la pared de arriba: el salón de trofeos con la tele (34×10) y el
  dormitorio (21×10); debajo, la cocina (24×9), el pasillo con la entrada (20×9) y el baño (10×9), con su puerta al dormitorio. Dentro
  solo está el cazador (`docs/CAZADOR.md`, también cuándo sale: uno por partida como mucho, `Planta.sortear_cazador`). El salón y el dormitorio ya
  tienen su pared de piedra y su tarima, la cocina, sus tablas de pino y sus losas, el baño, su piedra redondeada y sus losas claras, y el pasillo, su pared encalada y su tarima de roble claro (`Mapa.ESTILO_FIJO`, `tools/piso_cazador_gpt.py`). El salón ya tiene
  sus muebles, de GPT (`caza*` en `Catalogo.MUEBLES`, `tools/muebles_gpt.py`): chimenea con su fuego y su luz (`mapa/chimenea.gd`, con las
  llamas de `Llamas.llama`; no quema), oso disecado, dos sofás (uno por detrás, de cara a la tele), mesa, dos lámparas de astas y el mueble con la tele, que puede dar las noticias
  (`cazatele` en `Planta.TELE_EN` y `tele_salon.gd`); el ciervo y el jabalí, colgados (`Mapa.PANELES_TIENDA`, `"salon-cazador"`), y la piel
  de oso, en el suelo (`dibujar_fondo`). El dormitorio, también: cama de troncos, mesillas con su lamparita, armario y escritorio (se registran como los de los demás pisos: `Objetos.MUEBLES_CON_PIEZA`), el lobo colgado, la alfombra de lana, el armero, que da siempre una escopeta Poco común (si Johnny ya lleva una, o ya lleva dos armas a distancia, se queda cerrado), y el baúl, dos montones de 12 cartuchos (`Objetos.MUEBLES_CON_PREMIO`, `partida.abrir_premio`). La cocina, también: nevera y encimera con fregadero (se abren como las de los demás pisos, `Objetos.MUEBLES_CON_COMIDA`),
  arcón, cocina de leña encendida (su luz, en `Mapa.poner_chimenea`, sin llamas: el fuego de las rendijas es `mueble-cazahierro-luz.png`), mesa de despiece, mesa
  de comer y una lámpara de astas; el pez, los embutidos y las hachuelas, colgados. El baño, también: lavabo, váter de cisterna alta, bañera y alfombrilla (`dibujar_fondo`); el espejo, el toallero y el farol, colgados,
  y la luz del farol, en `Mapa.poner_faroles`. Conserva el botiquín de los demás pisos, pero no su balda ni su toalla. El pasillo, también: banco con botas, leñero, estante
  de cañas y alfombra larga; el perchero, el cuadro, las raquetas y dos faroles, colgados. Las cinco estancias están en `<uso>-cazador` de `Catalogo.SALAS`.
  La sangre: sueltas por el suelo de todas (`Mapa.manchas_en_sala`, sin caer debajo de los muebles) y alguna en las paredes, a mano (`Mapa.SANGRE_PARED`).
  Sus pruebas: `--piso-cazador` (todo en su sitio), `--pelea-cazador` (que nadie se enganche en los muebles), `--combate-cazador` (su durmiente, `zombis/zombi_cazador.gd`: está solo en el piso y suelta la llave del armero y del baúl; todo, en `docs/CAZADOR.md`) y `--fluidez-cazador` (lo que cuesta dibujarlo). Sin esperar a que toque: F10 → «Viajar» → «Piso del cazador».
  Prueba: `--piso-cazador`.
  `apartamento.gd` da cada piso, que es siempre el mismo (dibujado con letras en `PLANO_PASILLO`, volteado cuando la
  puerta da arriba; sus muebles, solo los puestos a mano: `colocados` en `catalogo.gd`, por ahora el dormitorio de matrimonio con la
  puerta abajo), y la habitación de cada jefe; `tienda.gd` da cada tienda: desde la M77, todas fijas, dibujadas con letras en `Tienda.PLANOS` (la electrónica, con su
  charco: `~`; todas con su aseo de empleados y su botiquín, M81), leídas con `Apartamento.del_plano` y con sus muebles puestos a mano
  (`colocados` de `<sala>-<tipo>` en `catalogo.gd`, `Muebles.de_tienda`; se miran con `--tiendas-fijas`); **pared alta** (18 nov, el dueño; de momento solo la tienda de ropa, la primera que
  se rehace por dentro): con `"sube": 4` en `Tienda.TIPOS`, su pared mide 4 casillas en vez de 3 (`sitio.sube`, puesto en
  `Planta.generar`, que también sube `arriba_extra`; `mapa.sube` lo pasa a las caras, `cara_pared.gd alto`, a los tabiques
  de arriba, `tabique.gd sube`, y al dintel) y sus puertas de dentro, de 86 a 118 de alto (`puerta_bano.gd alargar`): con la
  de siempre, la dependienta (105 de alto) no cabía por ellas. Los dibujos de la pared y de las puertas no se estiran: se
  alargan repitiendo su franja de en medio (`alargar.gd`). Se mira con `--puerta-dependienta` (la dependienta delante de
  cada puerta y dentro del hueco, con lo alto de cada uno); desde el 18 nov la tienda de ropa tiene **plano nuevo** (50 × 30: el aseo de
  7 × 12, el almacén de 17 × 12 y tres probadores de 6 × 8 en la pared de arriba; sin el pasillo del medio) y está
  **vacía** mientras el dueño la rehace (sin muebles: los `colocados` de `*-ropa`, vacíos; y sin restos de sangre y
  pintadas, `"limpia"` en `Tienda.TIPOS` y `mapa.limpio`, como la galería; el botiquín del aseo sigue); la galería, igual
  (`colocados` de `"galeria"`, se mira con `--galeria`; desde el 17 nov vacía mientras el dueño la rehace: sin muebles ni restos
  sueltos de sangre y pintadas, `mapa.galeria`; solo las puertas de las tiendas, sus escaparates y letreros, el ascensor, las
  salidas; tampoco apliques: se sortean y se quitan en `planta.gd`; ni el número de la planta junto al ascensor, `sin_cartel`; la luz la dan tres neones dibujados de GPT en los huecos de
  la pared de arriba, un casete, un radiocasete y un tocadiscos, que parpadean como los apliques: `neon_galeria.gd`, puestos
  por `mapa.poner_neones_galeria`, de `tools/neones_galeria.py`, encendidos y apagados; `--galeria` saca también
  `captura-galeria-<planta>-luz.png`, con la penumbra). Las salas de Torre Velaria (el tercer edificio,
  `docs/historial/PLAN_TERCER_EDIFICIO.md`) también son tipos de `Tienda.TIPOS`, con `"edificio": "torre"`. Desde el 9 dic (el dueño)
  solo queda la **Sala de especímenes**: los seis departamentos de antes (Atención al cliente, Informática, Recursos Humanos,
  Marketing, Seguridad corporativa y Dirección), con sus planos prestados del centro, sus muebles y sus suelos, se quitaron
  para rehacerlos uno a uno como ella. En cada planta (`Planta.generar`, `ed.generador == "departamento"`): la puerta del
  jefe (tipo `"oficina"`, «Oficina destrozada», `"solo_jefe"`: no sale en el sorteo, `Tienda.de_edificio`) y las de
  `Planta.salas_de_torre` (o `Planta.departamento_forzado`): de las siete (Sala de especímenes, laboratorio, animalario, invernadero, morgue, dormitorios de ensayo y quirófano; y la de servidores y la Zona de residuos, con su superviviente ya rescatado), dos en la 14 y tres en las demás, a
  sorteo, y el animalario, en cualquiera de sus puertas (20 dic; prueba: `--salas-torre`). Como ya las llenan, la página del científico muerto
  vuelve a salir: en el animalario, fuera de las colonias. Si sobrara alguna puerta, iría **cerrada**: puerta sin sala (`"a": -1`, `"cerrojo": "nunca"`,
  `"cerrada_sala": true`) con su cartel «CERRADO» (`puerta.gd`, `cartel_cerrado`), «Cerrado» en el del HUD
  (`partida.departamento_cerca`) y «¡¡¡ESTÁ CERRADO!!!» al empujarla (`partida.cruzar`). Su pasillo (6 dic), el mismo en todas las plantas, también la baja: el de
  `Catalogo.SALAS["torre"]` (cuatro kentias; las dos fuentes de agua, quitadas el 9 dic), suelo y pared de GPT (`tools/pasillo_torre_gpt.py`),
  cristaleras de arriba abajo en la pared de arriba (`Planta.cristaleras_torre`, en `escaparates`), dos líneas de neón con
  sus luces y las alarmas rojas que se encienden y se apagan (`neon_torre.gd`, a los lados del ascensor y encima del lector de
  cada puerta), puertas de cristal con lector de tarjetas (`puerta.gd`, `lector`), limpio y sin rótulos (a la izquierda de la
  puerta de arriba de algunas salas (las de abajo, sin él: 9 dic, el dueño), donde estaba la fuente de agua, un cartel con su símbolo, 18 × 18 de GPT: `puerta.gd` `CARTELES_SALA` y
  `cartel_centro`, que pone `mapa.poner_neon_torre`; el de biopeligro en la Sala de
  especímenes y el del matraz para el laboratorio; `tools/muebles_gpt.py` `cartel_*`, 9 dic): delante de una puerta,
  el cartel del HUD dice qué departamento hay detrás (`partida.departamento_cerca`). El vestíbulo de mármol
  (`"vestibulo"`) y el mostrador de la recepcionista quedan sin usar (ahora es la secretaria: `huida.gd`). Se
  miran con `--edificio torre --torre` y `--edificio torre --departamentos` (`--tipo X`);
  `viviendas.gd`, el pasillo de los rescatados (nueve habitaciones: las de la torre, `TORRE`, la cuarta de arriba, la
  cuarta de abajo y la del fondo, con su puerta de lado; las de quien aún no está en `Supervivientes.DATOS`, cerradas). Se ve como una casa por dentro desde arriba ("cajas" en el sitio): cada
  habitación y el pasillo, cerrados por sus tabiques de una casilla de grueso, lisos y de un gris muy oscuro (`tabique.gd` y
  `mapa.poner_tabiques`); solo la pared de arriba de cada uno tiene altura (su cara y, encima, su tabique, con los de los
  lados subiendo hasta él), los demás tabiques se ven planos y el muro que sobra alrededor se ve oscuro,
  como fuera del mapa (`mapa.FUERA`). Las de arriba tapan sus tres últimas filas (la pared del pasillo) y el pasillo, las suyas (la de las
  de abajo): `Viviendas.TAPADAS`. Sus habitaciones son los trasteros del edificio: todas iguales, de chapa
  crema acanalada con el suelo de hormigón gris azulado y la puerta azul lisa con pomo de metal (`suelo-`, `pared-`,
  `techo-` y `puerta-trastero`, de `tools/trastero.py`; la puerta, `trastero` en `puerta_bano.gd`). Cada una lleva un colchón en el suelo en la esquina de arriba a la derecha, con la
  almohada descolocada y la colcha del color del superviviente, y una estantería metálica vacía en la esquina de arriba a
  la izquierda (algo separada de ella): `colocados` de `habitacion-<id>` en `catalogo.gd`. Los dos, y la puerta azul de
  frente, de GPT desde el 10 nov (M8), reducidos con `tools/muebles_gpt.py` (`colchon_trastero`, `estanteria_trastero`,
  `puerta_trastero`); los colores de la colcha, con `tools/camas_viviendas.py` (a partir de
  `assets/sources/viviendas/colchon-gpt.png`), y las puertas abiertas y de lado, con `tools/trastero.py`. Los de PixelLab
  de antes, en `assets/sources/salas/descartes/`.
  El pasillo es el de una zona de trasteros: el mismo suelo de hormigón con una línea amarilla pintada a lo largo
  (`linea-trastero`, la pinta `mapa.dibujar_fondo` a la altura que dice `"linea"` en la sala del pasillo) y la misma
  chapa con una franja de chapa lagrimada abajo (`pared-trastero-pasillo`), las dos de `tools/trastero.py`; contra la
  pared de arriba, cajas de cartón apiladas (`boxstack`, `boxpile`) y carretillas cargadas (`handtruck`), de imágenes
  de GPT reducidas con `tools/muebles_gpt.py` (`colocados` de `pasillo-viviendas` en `catalogo.gd`, lejos de las puertas), y
  en la pared de arriba, a la izquierda de la primera puerta, el cartel de «TRASTEROS» (`cartel_trasteros.gd`: la placa
  azul vieja de una imagen de GPT sin letras, `cartel-trasteros.png` de `tools/cartel_trasteros.py`, estirada por en medio, y
  encima «TRASTEROS» traducido con `Tema.FUENTE` a 16). El pasillo empieza y acaba donde las habitaciones (`ENTRADA` y `FINAL`, 0).
- `catalogo.gd` (qué muebles lleva cada sala), `muebles.gd` (dónde va cada uno; `islas`, `fijos`, `de_piso` para los puestos a mano; `fijos` parte la fila de la pared en dos si la puerta está en esa pared; 18 nov: `repasar(sitio)`, al final de generar cada sala, quita el mueble que tape una puerta o deje un trozo de suelo sin salida y lo dice con «Muebles · en «X» se quitan por cortar el paso»; `--captura --muebles-paso [--semillas N]` lo mira en muchos edificios y dibuja los planos), `mueble.gd` (el armario, la mesilla, el escritorio y la librería se abren y a veces dan un material: `Objetos.MUEBLES_CON_PIEZA`; la nevera y la encimera de las cocinas, si ya vive alguien en los trasteros, la comida favorita de uno de ellos: `Objetos.MUEBLES_CON_COMIDA`, M124).
- **La comida favorita** (M124, 16 nov): cada superviviente tiene la suya (`"comida"` en `Supervivientes.DATOS`; los objetos, `Objetos.COMIDAS`: dónut, manzana, lata de judías, yogur, bocadillo, bebida energética, pizza, termo de café y ensalada). Sale de la nevera y la encimera (35 %, `COMIDA_MUEBLE`, solo la de los que ya viven en los trasteros: `comida_de_mueble`), va en la mochila y pasa al baúl como lo demás, pero no sale al azar ni cuenta para el logro de los objetos. En los trasteros (desde el 16 nov, sin el icono de su comida debajo del nombre), delante de él sale con el contorno amarillo de los muebles (`zona_usar.montar_animado`: una copia de su animación que solo pinta el borde) y se usa la E (`zona_usar.gd`; en el móvil, «Hablar»): desde el 17 nov abre con el juego parado una ventana como las de tutorial (`Tutorial.charla`) con lo que cuenta de su vida (`Supervivientes.VIDAS`, su comida entre asteriscos, que `vida_de` pinta en amarillo) y dos botones: «Seguir» y «Dar de comer» (`dar_de_comer`: su comida de la mochila o, si no, del baúl, y te acompaña), apagado si no la llevas, con una nota de dónde sale (`pedir_vecino`). Antes, sin ella, la pedía en blanco (`PIDE`, quitado). Acompaña **una partida**: al acabarla (`partida.terminar`) `acompanante` vuelve a `""`. Su tutorial, `comida` (al abrir la primera nevera con comida). Pruebas: `--captura --comida` y `--captura --charla` (el contorno y la ventana).
- **Cortinas de los probadores** (18 nov, el dueño; de GPT): en la tienda de ropa (pared alta), las puertas de los probadores son una cortina roja (`cortina` en `puerta_bano.gd`, la pone `mapa.poner_hojas`): dibujo entero de 32 × 61 (`cortina-probador`, cerrada, y `cortina-probador-abierta`, recogida a la izquierda; `tools/cortina_gpt.py`, de `assets/sources/ropa/cortina-*-gpt.webp`); al abrirse se desliza (`cortina_de_frente`). Se mira con `--puerta-dependienta`.
- **Espejos de los probadores** (18 nov, el dueño; de GPT): `espejoprobador` en `catalogo.gd` (36 × 50, `tools/muebles_gpt.py`, `assets/sources/ropa/espejo-probador-gpt.webp`), uno en la pared del fondo de cada probador, apoyado en el rodapié (11 píxeles del suelo) (`probadores-ropa`; con la entrada por arriba, la tienda inversa, sin espejos).
- **Puf de los probadores** (18 nov, el dueño; de GPT): `pufprobador` en `catalogo.gd` (18 × 20, `tools/muebles_gpt.py`, `assets/sources/ropa/puf-probador-gpt.webp`), blanco, en la esquina de arriba a la izquierda de cada probador (en la tienda inversa, la de abajo a la izquierda), aunque tape un poco el espejo.
- **Gancho de los probadores** (18 nov, el dueño; de GPT): `ganchoprobador` en `catalogo.gd` (10 × 16 de perfil, solo tiene dibujo de lado `mueble-ganchoprobador-lado`, con la placa a la izquierda: en la pared derecha sale en espejo; `tools/muebles_gpt.py`, `assets/sources/ropa/perchero-probador-gpt.webp`), colgado a media altura (20 píxeles transparentes debajo), dos en la pared derecha de cada probador (con 7 píxeles de aire a la izquierda del dibujo para que no se meta en el tabique).
- **Alfombrilla de los probadores** (18 nov, el dueño; de GPT): `alfombra-probador` (66 × 44, con las esquinas redondeadas, `tools/muebles_gpt.py`, `assets/sources/ropa/alfombra-probador-gpt.webp`), blanca; no es un mueble sino una pieza del suelo, pintada en `mapa.dibujar_fondo` delante del espejo de cada probador (a casilla y tres cuartos de la pared del fondo; en la tienda inversa, abajo).
- **Aseo de la tienda de ropa** (18 nov, el dueño): suelo y pared del vestuario de Johnny de la sala de mantenimiento (`"bano-ropa"` en `Mapa.ESTILO_TIENDA`, con un tercer dato opcional: el techo, `bano-b`).
- **Aseo de la tienda de ropa, muebles** (18 nov, el dueño): sin toalla ni balda (`Planta.colgados_bano` no pone nada en la tienda de ropa), con el armarito del botiquín, una taquilla azul arriba a la derecha (`taquillaropa`, copia de adorno de `taquilla.png`, la de las skins de Johnny: `mueble-taquillaropa.png`) y el lavabo y el váter en la pared de la derecha, encima de la puerta al almacén (`bano-ropa` en `catalogo.gd`; en la tienda inversa, la taquilla abajo).
- **Cambios del 18 nov (tienda de ropa):** el aseo lleva el lavabo y el váter en la pared de la izquierda y la taquilla arriba a la derecha, también en la tienda inversa; el puf de los probadores, arriba a la izquierda en las dos; y el almacén (`"almacen-ropa"` en `Mapa.ESTILO_TIENDA`) con el suelo de hormigón de los trasteros (`suelo-trastero`, sin su línea amarilla, que se pinta aparte) y la pared de chapa de su pasillo (`pared-trastero-pasillo`, techo `trastero`).
- **Más cambios al aseo de la tienda de ropa** (18 nov, el dueño): lavabo y váter más separados; el banco del vestuario de Johnny en vertical abajo a la derecha (`lockerbench` con su dibujo de lado, `mueble-lockerbench-lado.png`, de `tools/banco_vestuario_lado.py`: 14 × 44, choque de 88); y la puerta del aseo, en la tienda normal subida dos filas para quedar en el medio de lo que se ve (`Tienda.del_plano`; en la inversa, donde está en el plano). Ojo: en la tienda normal el aseo se ve con las 4 primeras filas ocupadas por la pared alta, así que las posiciones de los muebles de sus paredes laterales se cuentan desde el suelo y llegan hasta la fila 8.
- **Almacén de la tienda de ropa** (18 nov, el dueño): suelo de los trasteros sin la línea amarilla y pared de su pasillo; muebles de los trasteros (`almacen-ropa` en `catalogo.gd`): `storageshelf` en la pared de arriba (normal: cinco con la misma separación; inversa: dos a cada lado de la puerta), montones de `boxstack` abajo (normal: dos a cada lado de la puerta; inversa: cinco con la misma separación) y el `handtruck` de frente, algo separado de la pared derecha. **Ojo con la tienda normal:** la pared alta de la sala de venta tapa las 4 últimas filas de las salas de arriba (el aseo y el almacén se ven con 8 de sus 12 filas), así que lo que iría en su pared de abajo se pone a 8 filas (`"libre"`). `--tiendas-fijas` saca además `captura-fija-<tipo>-<lado>-almacen.png` y `...-abiertas.png`. La puerta del aseo va 3 filas más arriba que en el plano en la normal y 1 en la inversa (`Tienda.del_plano`).
- **Estanterías del almacén de la tienda de ropa, con ropa doblada** (18 nov, el dueño; de GPT): `ropashelf`, `ropashelf2`, `ropashelf3` y `ropashelf4` en `catalogo.gd` (la `storageshelf` de los trasteros con montones de ropa en las tres baldas de abajo, cuatro repartos distintos: `tools/ropa_estanterias.py`, de `assets/sources/ropa/montones-ropa-gpt.webp`, seis montones reducidos a 15 × 9).
- **Apocalipsis en la tienda de ropa** (18 nov, el dueño): ya no es `"limpia"`; `Tienda.TIPOS["ropa"]."destrozada"` (aseo, probadores y almacén) pone en esas salas solo la sangre de los pasillos de los pisos (`sangre-suelo-N` con sus salpicones: `mapa.manchas_de_las_salas`, `manchas_en_sala`, más charcos cuanto más grande la sala), sin papeles, cristales ni pintadas, y nada en las paredes; desde el 19 nov, también la sala de venta (`"tienda"`), con su suciedad del suelo y la sangre de las paredes.
- **Suciedad del suelo de la tienda de ropa** (18 nov, el dueño): sobre el suelo de las salas destrozadas, una capa transparente con las grietas, huecos, arañazos y manchas del suelo del pasillo del ascensor (`suciedad-suelo.png`, de `tools/suciedad_suelo.py`, sacada de `suelo-pasillo.png`; se pinta en `mapa.dibujar_fondo`).
- **Sangre en las paredes de la tienda de ropa** (18 nov, el dueño; GPT no dejó pedirla): `sangre-pared-1..12.png`, los charcos de `sangre-suelo-N` (los de los pasillos de los pisos) con regueros que chorrean (`tools/sangre_pared.py`), puestos en las caras de las paredes de las salas destrozadas (`mapa.sangre_de_pared`, desde `poner_caras`).
- **Puertas metálicas de la tienda de ropa** (18 nov, el dueño): la del aseo, la metálica de la sala de mantenimiento (`METAL`); la del almacén (a la sala de venta), la de los trasteros de las viviendas pero en gris acero (`TRASTERO_METALIZADA`: `puerta-trastero-metal.png` y `-abierta`, de `tools/trastero_metal.py`). `puerta_bano.metalizada` las marca (marco de acero); las pone `mapa.poner_hojas`.
- **Sala de venta de la tienda de ropa** (18 nov, el dueño; GPT, ropa de los años 90): 15 muebles a **escala 1** (`"escala": 1.0` en `catalogo.gd`, que lee `mueble.gd`; desde el 28 nov, elegido por el dueño, **pixelados**: el mismo detalle que el resto del juego, cada píxel un cuadrado de 2 × 2, `PIXEL` en la herramienta; antes, el doble de detalle, como la dependienta; `tools/venta_ropa_gpt.py`, de `assets/sources/ropa/venta-*-gpt.webp`): de pared `ropamodulo`, `ropabarra`, `ropazapatos`, `ropavitrina`, `ropaoval`; de suelo `ropaperchero1`/`2`, `roparuedas`, `ropamesa`, `ropatarimas`, los maniquíes `ropamaniqui1..4` y la caja `ropamostrador` (vista desde el lado del cliente). Puestos todos con `"libre"` (`tienda-ropa` en `catalogo.gd`). **Ojo con las filas:** en la normal la fila 0 es el suelo del entrante de los probadores y la pared de la izquierda tiene la base en la fila 4 (la pared alta tapa las salas de arriba, no la sala de venta); en la inversa, la fila 0 es la base de la pared de arriba. Desde el 19 nov la inversa lleva los mismos 14 que la normal, uno de cada y sin la vitrina: los de suelo en espejo (la fila, 17 menos la de la normal) y los de pared contra la pared de la entrada, a sus lados. **Destrozados** (19 nov, el dueño, GPT): los 15 salen rotos, de `venta-<id>-destrozado-gpt` (las limpias se guardan); los altos de `tools/venta_ropa_gpt.py`, para que midan lo mismo que los limpios. GPT ya los hizo en dorado menos el zapatero (`a_dorado_zapatero_roto`, una máscara a mano de postes y baldas) y el marco plateado de la vitrina (`a_dorado_vitrina`: todo menos lo de dentro del cristal).
- **Suelo y pared destrozados de la tienda de ropa** (19 nov, el dueño; GPT): tres suelos y tres paredes (`tools/ropa_gpt.py`, de `assets/sources/suelos/ropa-suelo-destrozado<N>-gpt.webp` y `ropa-pared-destrozada<N>-gpt.webp` → `suelo-ropa-d<N>`, `pared-ropa-d<N>`; los suelos, igualados de color) que en la sala de venta y los probadores destrozados se **mezclan a trozos** (`MEZCLA_TIENDA` en `mapa.gd`, con su peso: el suelo quemado y la pared del boquete, menos): cada trozo de suelo de 128 píxeles (`mapa.pintar_suelo`) y cada tramo de pared del ancho de su dibujo (`cara_pared.gd`, `paredes`) sale de uno, **siempre el mismo en el mismo sitio** (`CARA.elegir`, sin azar). El suelo y la pared limpios (`suelo-ropa`, `pared-ropa`) se quedan para las salas sin destrozar.
- **Puf y alfombrilla de los probadores, destrozados** (19 nov, el dueño; GPT, ya en beige y la alfombrilla ya redondeada): `puf-probador-destrozado-gpt.webp` y `alfombra-probador-destrozada-gpt.webp` (`tools/muebles_gpt.py`, que con ellos no tiñe ni redondea; la alfombrilla se recorta por su contorno, `RECORTE`, sin los flecos de fuera, para que mida lo mismo, 66 × 44). Las limpias se guardan.
- **Almacén de la tienda de ropa, destrozado** (19 nov, el dueño; GPT): las cuatro estanterías con ropa (`estanteria<N>-destrozada-gpt.webp`) y los montones de cajas (`cajas-destrozadas-gpt.webp` y `cajas-destrozadas<N>-gpt.webp`: cinco, cada uno destrozado de otra forma, `cajasropa` a `cajasropa5`, uno distinto en cada sitio) salen de `tools/muebles_gpt.py` (`ropashelf`…, `cajasropa`; `tools/ropa_estanterias.py` ya no se pasa); y tres suelos de hormigón y tres paredes de tablas (`assets/sources/suelos/almacen-ropa-*-destrozad*-gpt.webp` → `suelo-almacen-ropa-d<N>` de 128 y `pared-almacen-ropa-d<N>` de 48 × 48, en `tools/ropa_gpt.py`) mezclados como los de la sala de venta (`"almacen-ropa"` en `MEZCLA_TIENDA`). Los trasteros de los Apartamentos siguen con lo suyo. La carretilla, también destrozada (`carretilla-destrozada-gpt.webp` → `carretillaropa`, del tamaño de la `handtruck`, que sigue en el pasillo de los trasteros de las viviendas).
- **Aseo de la tienda de ropa, destrozado** (19 nov, el dueño; GPT): la taquilla, el lavabo, el váter y el banco (de frente y «en vertical») del vestuario de Johnny, destrozados, en `tools/muebles_gpt.py` (`taquilla_ropa`, `lavabo_ropa`, `vater_ropa`, `banco_ropa`, `banco_ropa_lado`), con tipos propios en `catalogo.gd` (`taquillaropa`, `staffsinkropa`, `stafftoiletropa`, `lockerbenchropa`) para que el vestuario de la sala de mantenimiento y los baños de los pisos sigan igual; y tres suelos de baldosa y tres paredes de azulejo (`assets/sources/suelos/aseo-ropa-*-gpt.webp` → `suelo-aseo-ropa-d<N>` y `pared-aseo-ropa-d<N>`, en `tools/ropa_gpt.py`) mezclados igual (`"bano-ropa"` en `MEZCLA_TIENDA`). A estos se les iguala el color de fondo, del todo en los bordes, para que los trozos no se vean como cuadrados distintos.
- **Puertas y cortinas de la tienda de ropa, destrozadas** (19 nov, el dueño; GPT), con la misma forma y tamaño que las de antes: las cortinas de los probadores (`tools/cortina_gpt.py`, de `cortina-*-destrozada-gpt.webp`, ya en beige: sin `a_beige`; tres, rotas cada una de otra forma, `cortina-probador`, `-probador2` y `-probador3` con su `-abierta`: `CORTINAS` y `CORTINAS_ABIERTAS` en `puerta_bano.gd`, y cada probador lleva siempre la suya por orden, `cortina_n`, que pone `mapa.poner_hojas`; lo recogido de cada una, `CORTINA_RECOGIDA`), la entrada vista desde dentro (`tools/puerta_abajo_ropa.py`, de `puerta-entrada-arriba-destrozada-gpt.webp`, la hoja de 11 de alto como la de antes); en la inversa, la entrada de la pared de arriba es la de la fachada destrozada, de frente (`puerta-ropa-destrozada.png`, `tools/muebles_gpt.py` `puerta_ropa_destrozada`; `puerta.gd` `RESTAURANTE_ROPA`, con `puerta.tienda`); desde la galería sigue limpia y las metálicas (`tools/puertas_ropa_destrozadas.py`: cada columna del dibujo viejo toma su columna de la imagen de GPT y se reduce mezclando colores, con el contorno, la línea oscura y la sombra del suelo de antes): la del aseo, `METAL_ROPA` (`puerta-aseo-ropa-lado-cerrada` y `-abierta-lado`), y la del almacén, `TRASTERO_METALIZADA` (`puerta-almacen-ropa` y `-abierta`; de lado, las del aseo). La metálica de la sala de mantenimiento (`METAL`) sigue igual.
- **Muebles que se abren en la tienda de ropa** (19 nov, el dueño): todos los de la sala de venta menos los maniquíes, la taquilla del aseo y las estanterías y cajas del almacén van en `Objetos.MUEBLES_CON_PIEZA` (se abren una vez, con su contorno amarillo, y a veces sueltan un material). Las cajas del almacén son `cajasropa` (el mismo dibujo que `boxstack`, `mueble-cajasropa.png`), para que las de los trasteros de las viviendas sigan sin abrirse. `--tiendas-fijas` dice cuántos se abren y saca `captura-fija-<tipo>-<lado>-abrir.png` y `...-abierto.png` (Johnny abriendo la caja).
- **Puerta de entrada de la tienda de ropa, desde dentro** (19 nov, el dueño; de GPT): en la tienda normal, la del muro de abajo es la puerta doble de cristal negro de su fachada vista desde arriba (`puerta-abajo-ropa.png`, 72 × 64 al doble de detalle, de `tools/puerta_abajo_ropa.py` y `assets/sources/ropa/puerta-entrada-arriba-gpt.webp`; `puerta.gd` `ABAJO_ROPA`, con `puerta.tienda`, que pone `mapa.gd`). `--tiendas-fijas` saca `captura-fija-<tipo>-<lado>-entrada.png` (Johnny delante, sin marcador ni minimapa).
- **Puerta de entrada de la electrónica, desde dentro** (28 nov, el dueño): en la inversa, la de la pared de arriba es la misma de la fachada, de frente (`puerta-electronica.png`, `ELECTRONICA`, sin el marco de neón); en la normal, la del muro de abajo es la puerta metálica de una hoja con su pomo (`puerta-abajo-metal.png`, `ABAJO_METAL`). Las dos en `puerta.gd`, con `puerta.tienda`; se ven en las fotos de `--edificio centro --laberinto`.
- `trabajador.gd`: un trabajador del laboratorio de la torre (19 dic, el dueño), una persona normal con su mono blanco: quieto, hablando de
  lado o quemándose (`poner_modo`). No es un enemigo ni choca. Los pone `peligros/personal_laboratorio.gd` (`SITIOS`: dónde pisa cada uno,
  en casillas de su estancia, con la puerta abajo y arriba): 16, quietos y de frente, y dos en producción que se miran y hablan por turnos.
  Va como un peligro más (`"personal"`, `peligros.gd`) y ahí está **la cinemática de la fuga** (~18 s, la primera vez que Johnny pisa
  producción): el laboratorio, con la luz baja de toda la torre, se queda a oscuras (`neon_torre.corte`), solo con las alarmas de la pared, que
  parpadean desde que se entra y no paran nunca, como las del pasillo (`alarmas_laboratorio`, en `mapa.gd`); la sirena, hasta la pelea (la del pasillo no para, más floja: `neon_torre.suena`; las dos, `Sonido.alarma_torre`: un zumbador en bucle que suena mientras se pida);
  (tantas luces no caben en un solo suelo, 16 por dibujo: en el laboratorio va en un trozo por estancia, `mapa.partir`); los dos dicen las `FRASES`, revientan seis máquinas, el humo lo llena todo
  (`peligros/fuga_mutageno.gd`, no hace daño) y los 16 mutan en durmientes de fuego: los 4 de producción van a por Johnny y los demás
  esperan dormidos. `sitio.fuga` (`planta.gd`): hasta que pasa, la sala no cuenta como limpia, la salida ya está cerrada (`partida.cerrar_salida`) y las puertas de dentro
  también (`bloqueada` en `puerta_bano.gd`: tiemblan y Johnny dice «¡¡¡ESTÁ CERRADA!!!»), menos la ducha de aire; al acabar se abren todas menos la
  salida, que espera a que mueran todos (20 dic, el dueño). **La cinemática sale una sola vez** ("cinematicas" en el guardado,
  `Guardado.cinematica_vista`): en los demás laboratorios se empieza como queda al acabar (`ya_mutados`), con los 16 durmientes dormidos en su
  sitio. Luego, como cualquiera, y con todos muertos vuelven los neones. En las pruebas no salta (`parada`) salvo en `--fuga`. El laboratorio no lleva más horda. Tampoco
  sale allí el muerto con la página del dosier (el dueño): como la torre solo tiene de momento esa sala y la de especímenes, que tampoco lo
  lleva, sus páginas no salen hasta que haya otro departamento. Prueba: la del laboratorio, que dice si
  alguno pisa un mueble, una pared o una puerta.
- `ducha_aire.gd`: la ducha de aire del laboratorio de la torre (19 dic, el dueño), la descontaminación en la puerta del vestuario a
  producción. Extiende `puerta_bano.gd`: marco de acero y dos hojas de cristal que se deslizan, automática (se cierra sola al irse todos; sin
  zona para usarla a mano); al pasar Johnny, chorros, resplandor azul, polvo y la luz en rojo, sin frenarle. La pone `mapa.gd poner_hojas`.
  Dibujos: `tools/ducha_aire.py`. Prueba: `--captura --edificio torre --ducha`.
- `puerta_bano.gd`: las puertas de dentro. Una en cada hueco entre habitaciones de los pisos, las tiendas y la sala de
  mantenimiento (`libre`, las pone `mapa.poner_hojas`): cerradas al empezar, las abren Johnny y los suyos al arrimarse y
  los zombis despiertos empujando medio segundo, y se quedan abiertas (`abierta` en su hueco). Johnny las cierra a mano
  como se usa el baúl (`zona_usar.gd`, con «Cerrar» en el móvil; `cerrar`, `poner_uso`): no si hay alguien en el hueco
  (tiembla), y cerrada a mano no se reabre sola hasta que Johnny y los suyos se van de delante (`espera`), salvo para un acompañante que se ha quedado pegado a ella por el lado contrario al de Johnny, que la abre él (`atrancado`, `lado_de`; `--puerta-aliado`, 11 nov); usándola
  otra vez se abre (`-- --captura --puertas`). Cerradas paran la luz,
  las balas, la vista de los zombis y la niebla. Y las cerradas con llave (su hueco lleva `cerrada`): el baño del
  superviviente, las viviendas sin rescatar y la cámara acorazada de la joyería (`acero`). Las viviendas de los ya
  rescatados llevan la suya abierta del todo (`libre` y `abierta` desde el principio: no choca ni tapa la luz; la
  pone `mapa.poner_viviendas`). Llenan el hueco: de frente,
  con su marco y, encima, el dintel (un trozo de `cara_pared.gd` con `desde`, que pone `mapa.poner_caras`); de lado,
  sobre su umbral. De frente, abierta del todo es un dibujo de PixelLab (`puerta-bano-abierta.png`, la puerta casi de
  canto con su canto, su pomo y su sombra; la hace `tools/puerta_abierta.py`: guía con nuestra puerta, PixelLab,
  recolor al marrón de la cerrada); mientras gira, se tuerce por código a 63 grados (`GIRO`). La de lado (tabiques
  verticales; `hoja_de_lado`) cerrada es `puerta-bano-lado-cerrada.png`, un tablón de madera fino con su pomo de latón
  que sobresale por los dos lados (16 × 32, dibujado en `py tools/puerta_lado_cerrada.py` con la madera y el pomo de la
  puerta de frente: a 5 píxeles de ancho PixelLab no puede dibujar nada); al abrirse gira la puerta de verdad hacia la habitación de
  la derecha y abierta del todo (153 grados, `GIRO_LADO`) es `puerta-bano-abierta-lado.png`: de pie junto a la pared, con
  la bisagra arriba del hueco (`py tools/puerta_abierta.py guia lado`). La blindada de acero y la del almacén con
  tablas siguen con la hoja vista desde arriba. Dentro de una abierta (`zombi.en_puerta`, en su `arrimo`) los zombis pasan
  apretados: sin esquivarse ni chocar entre ellos (`zombi.pedir_velocidad`), y el venenoso y el de tentáculos no se
  plantan ahí a atacar, para no taponarla. Se prueba con `--puertas` y, con un grupo de cada tipo, `--atasco-puertas`.
- `puerta.gd` (las salidas) y `cartel_salida.gd`: las de la pared de arriba se ven de frente; las de la de abajo, que se ve por detrás,
  son el hueco en el muro con la hoja vista desde arriba (`puerta-abajo.png`). La salida de incendios es la puerta de las escaleras, al fondo del
  pasillo, en el muro de la derecha. Se abre cuando cae el jefe de la planta (`jefa_muerta` en `partida.gd`, que llama a
  `actualizar_puertas`). Vista desde arriba, es una hoja de chapa roja fina metida en el hueco, con su barra antipánico
  de aluminio sobresaliendo hacia el pasillo y las escaleras detrás (`puerta-salida.png`, 36 × 36). Encima, en la pared de
  arriba, un cartel EXIT (`cartel-salida-apagado.png` / `-encendido.png`, 36 × 13) que `mapa.gd` crea junto a la puerta y
  que la puerta enciende (`abierta`): apagado es verde oscuro y sin luz; al caer el jefe arranca con unos parpadeos y se
  queda verde vivo, sin que le afecte la penumbra, con halo y una luz verde de verdad (la de `lampara.gd`); si Johnny
  vuelve a una planta ya pasada, nace encendido. Dibujados a mano con `py tools/puerta_salida.py` (a esa anchura PixelLab
  no dibuja). Se prueba con `--salida`.
- `cara_pared.gd`, `neon.gd` (el letrero de neón de las tiendas y el rótulo iluminado de los departamentos de la torre), `neon_torre.gd` (las dos líneas de neón y las alarmas del pasillo de la torre); `tele_salon.gd` (M91: la tele de un salón que enseña las noticias, ver abajo), `ordenador.gd` (la mesa; `novedades(s)` dice qué programas tienen algo nuevo), `arrimable.gd`, `zona_usar.gd` (la zona de delante de esos muebles: con Johnny en ella, se abren con la acción `usar` (E, B en el mando, el botón del móvil; desde el 13 nov atacar solo ataca, también delante de ellos); `johnny.ante_mueble` dice delante de cuál está; `--armarito-clic`),
  `exclamacion.gd` (el «!» que bota encima de la mesa del ordenador y de la taquilla mientras haya algo nuevo, y encima
  del banco, el baúl y la puerta de los trasteros mientras no se haya visto su tutorial; se
  pone con una `condicion` y se mira cada segundo; su dibujo, de GPT, `assets/sprites/exclamacion.png`, y el pequeño de los
  iconos del escritorio y de Logros, `assets/ui/exclamacion-pequena.png`, los dos de `tools/muebles_gpt.py`)
  (baúl, banco, taquilla), `armarito.gd`, `cientifico.gd` (el muerto con su página), `terminal.gd` (los ordenadores con
  las tres cifras del código de la sala del jefe en Torre Velaria: `Planta.codigo` y `partida.poner_terminales`).

**luz/**: `luz.gd` (penumbra de cada sitio, luz de Johnny y su linterna de pecho: el cono del suelo, el foco en el pecho y el rayo tenue entre los dos; fogonazos; prueba `--captura --linterna`), `lampara.gd`, `fuego.gd`.

**pruebas/**: lo que solo se usa con `--captura`.
- `captura.gd` (clase `Captura`): `activa()`, `dato("--jefe", "antidisturbios")` y `foto("captura-x.png")` (la guarda en `capturas/`, que lleva un `.gdignore` para que Godot no la importe).
  Y el seguro de las pruebas: el menú pasa a la partida con `Captura.ir_a_la_partida()`, que antes de abrir la de prueba
  mira que compile (si no, `diagnosticar()` carga uno a uno los archivos de `scripts/pruebas/` para que cada uno cuente su
  error y su línea) y, si no, cierra con el código 2; y `vigilar()` (puesto por el menú con `--captura`, salvo en el trailer)
  cierra con el código 1 al primer error de script a mitad de una prueba, y con su reloj, si la prueba se cuelga sin error
  (150 s; la larga, 900; `--limite N` lo cambia), diciendo si el juego estaba en pausa (una página del dosier o el relato
  paran los `create_timer(s, false)`: en la prueba, esperar ahí con `create_timer(s, true)`). En los dos casos dice
  `ERROR DE LA PRUEBA: …` en la terminal: nunca más una prueba en negro que no acaba.
- La partida de prueba va en una cadena de archivos por tema, cada uno hereda del anterior: `prueba_comun.gd` (hereda
  de `partida.gd`) → `prueba_jefes_salas.gd` → `prueba_jefes.gd` → `prueba_armas.gd` → `prueba_skins.gd` →
  `prueba_inventario.gd` → `prueba_fotos.gd` → `prueba_sitios.gd` → `prueba_reglas.gd` → `prueba_larga.gd` →
  `trailer.gd` → `prueba_bot.gd` → `partida_prueba.gd`, el último, que los tiene todos. Al principio de `partida_prueba.gd` está la lista de opciones
  (`--jefe`, `--armas`, `--inventario`...) con el archivo de cada una.
- **El jugador automático (el bot, `docs/BOT.md`):** `bot.gd` es su cerebro (un nodo que pulsa los botones de andar
  y apunta y ataca con Johnny en el modo `"quieto"`; ve los avisos de los jefes, `aviso.gd`, las balas, lo que lanzan, los
  charcos y los peligros del suelo, y juega a tres niveles: `NIVELES`); `prueba_bot.gd` (en la cadena) lo pone a pelear
  con cada jefe (`--bot-jefes`), a jugar partidas enteras (`--bot-partida`) o carreras de partidas seguidas con su propio
  guardado, comprando en el ordenador y sacando del baúl (`--bot-carrera`), y lo apunta todo en `capturas/bot/`;
  `py tools/bot.py` lo lanza y hace los resúmenes. Sin pantalla (`--headless`), `Captura.foto` no hace nada.
- `prueba_idioma.gd` (`PruebaIdioma`, fuera de la cadena: la lanza el menú con `--idioma`): el menú, Opciones y «Elige
  edificio» en el idioma de la prueba y el cambio de idioma en caliente. `--ingles` pone cualquier prueba en inglés.
- `prueba_aviso.gd` (`PruebaAviso`, fuera de la cadena: la lanza el menú con `--aviso`): el aviso de fotosensibilidad sale,
  no se quita sin querer ni pulsa el botón de detrás, se quita pasado el rato y no vuelve a salir.
- `prueba_grunido.gd` (`PruebaGrunido`, fuera de la cadena: la lanza el menú con `--grunido`): el gruñido suena al pulsar
  JUGAR y no con otro botón, no se amontona y no va en bucle.
- `prueba_huecos.gd` (`PruebaHuecos`, fuera de la cadena: la lanza el menú con `--huecos`): con sus propios archivos,
  el guardado viejo pasa al hueco 1, cambiar de hueco no cambia los ajustes, la pantalla «Elige partida» y borrar un hueco.
- `prueba_mando.gd` (`PruebaMando`, fuera de la cadena: la lanza el menú con `--mando`): A y B del mando en el menú
  principal (JUGAR, «Elige edificio», Opciones, Tutorial) y los botones de mando de mentira que usa también
  `probar_mando()` de `prueba_varias.gd` (la pausa, Opciones, un tutorial, el inventario, la taquilla, el ordenador, una
  página, el panel de pruebas y el cartel del final). También `mando_web` (`--mandoweb`, la lanza `partida_prueba.gd`, solo
  en la web): enchufa desde el navegador un mando de mentira sin orden estándar y otro con él, y mira que el L2 lance sin
  abrir la pausa (M73).

## assets/

- `sprites/`: las hojas (`.png` + `.json`) y sus animaciones (`.tres`). Hoja nueva →
  `py tools/hacer_frames.py assets/sprites/<nombre>`.
- `musica/`: «Sin luz» (el menú principal, de terror desde el 11 nov: solo `sin-luz-base.ogg`), «Turno de noche» (las hordas:
  `turno-de-noche-base.ogg` y `-melodia.ogg`), «Jefe de planta» (los jefes: `-base.ogg` y `-intensa.ogg`) y las de
  explorar cada edificio: «Planta por planta» (Apartamentos), «Últimas rebajas» (Centro comercial) y «Junta de
  accionistas» (Torre Velaria), con `-base.ogg` y `-ritmo.ogg`. Épicas menos la de las hordas y la del menú; las capas
  que suenan a la vez (`CANCIONES`, `MOMENTOS` y `EXPLORAR` de `sonido.gd`). En el ordenador cada canción empieza en un compás al azar; en la web, siempre al principio
  (ver `docs/WEB.md`).
- `sonidos/`: el gruñido de zombi del botón JUGAR (`grunido.ogg`, de PixelLab, ver
  `pixellab.json` «grunidos-botones») y la alarma de Torre Velaria (`alarma-torre.ogg`, también de PixelLab, con `tools/alarma_torre.py`; los demás efectos se sintetizan en `sonido.gd`).
- `ui/` (HUD, menús e iconos; `ui/tutorial/`, las fotos de las fichas de los tutoriales), `fuentes/` (la de siempre, nítida a 16 y 32, y `jersey-25.ttf` de los jefes, nítida a
  25 y 50, que va siempre con su licencia `jersey-25-OFL.txt`; y `rubik.ttf`, la letra lisa que eligió el dueño el 11 nov 2026,
  la de los tutoriales y el aviso de fotosensibilidad, con su chino `noto-sans-sc-recortada.woff2` (`tools/recortar_noto_sc.py`); ver
  `docs/IDIOMAS.md`), `tiles/`, `pruebas/` (montajes para revisar dibujos).
- `sources/`: originales (con `.gdignore`). `pixellab.json`: todo lo generado en PixelLab (no va en el juego exportado: solo lo
  usan las herramientas).
- Los dibujos se importan **sin relleno en lo transparente** (`fix_alpha_border=false`, también por defecto para los nuevos, en
  `[importer_defaults]` de `project.godot`) y con la compresión WebP sin pérdida al máximo (`rendering/textures/webp_compression`):
  se ven idénticos y pesan un tercio menos (M47, ver «Lo que pesa la web» en `docs/WEB.md`).
- `web/carga.html`: la página de la web, con su pantalla de carga (ver `docs/WEB.md`).

## tools/

Lo que hace cada herramienta y las recetas para rehacer cada dibujo están en `docs/HERRAMIENTAS.md`.

## docs/

- `historial/`: los planes ya terminados (`CENTRO_COMERCIAL.md`, `JEFES_APARTAMENTOS.md`). Solo para saber por qué se
  decidió algo; lo que vale es el código.
- `MENSAJES.md`: «Contáctanos», adónde llegan los mensajes de los jugadores y cómo los analiza Claude.
- `IDIOMAS.md` (cómo se traduce el juego y cómo se escribe un texto nuevo) y `GLOSARIO_EN.md` (cómo se dice cada nombre en inglés).
- `PIXEL_ART.md`, `PIXELLAB.md`, `ZOMBIS.md`, `FONDOS.md`, `MAPA.md`: del juego JS y de lo dibujado después; valen
  para las ideas y los números.
