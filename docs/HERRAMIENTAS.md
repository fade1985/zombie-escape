# Las herramientas (`tools/`)

Lo que hace cada herramienta de `tools/` y las recetas para rehacer cada dibujo (antes, el apartado `tools/` de
`docs/CODIGO.md`, que cuenta el juego en sí). Se usan con `py tools/<nombre>.py` desde la raíz del proyecto; las que
ya no usa nadie están en `tools/viejos/`.

- **Los mensajes de los jugadores:** `mensajes.py` lista los de «Contáctanos» (nuevos y analizados) y los marca (`docs/MENSAJES.md`).
- **Que la web pese menos** (`docs/WEB.md`): `menos_colores.py` deja los dibujos de GPT en 255 colores como mucho (pasarlo tras añadir
  dibujos nuevos) y `skins_web.py` junta las skins en `skins.zip`, que la web baja aparte.
- **El trailer:** `trailer.py` lo graba con el Movie Maker de Godot y lo monta con ffmpeg (ver `docs/TRAILER.md`).
- **El bot:** `bot.py` lanza al jugador automático (contra los jefes, partidas enteras o carreras) y hace los resúmenes
  (ver `docs/BOT.md`).
- **Lo dibujado en otro idioma** (sin usar desde el 6 dic: ningún ascensor lleva ya cartel de planta, que se lee en el HUD):
  `cartel_planta_idiomas.py` hace los carteles de planta con la palabra de cada idioma («FLOOR»,
  «ANDAR», «ETAGE»: `cartel-planta-N-<idioma>.png`).
- **El número de la planta, gastado:** los carteles limpios están en `assets/sources/cartel/limpios/` (ahí escriben `guias_cartel.py sprites`
  y `cartel_planta_idiomas.py`) y `cartel_roto.py` saca de ellos los del juego (`assets/sprites/cartel-planta-*.png`), con la pintura
  pelada, un desconchón y grietas. Si se toca un cartel, hay que pasarlo otra vez; la palabra se protege para que se lea.
- **Las puertas sucias:** `puertas_sucias.py` saca de cada puerta de madera limpia su copia `-sucia.png`, con mugre, arañazos, huellas de
  manos y sangre (lo que lleva cada una, a mano en `RECETAS`). Las de piso y las de dentro de frente son tres dibujos, para que no sean todas
  iguales. Las limpias se quedan para las zonas seguras (`ZONAS_SEGURAS` en `mapa.gd`). Si se regenera una puerta, hay que pasarlo otra vez.
- **Los iconos del escritorio de otro color:** `colorear_iconos.py` pone cada flecha de `escritorio-talentos.png` del color de su
  rama (Militar, Superviviente y Químico, de izquierda a derecha), la mirilla de `escritorio-armas.png` de metal (gris acero), la copa de `escritorio-logros.png` dorada, la carpeta de `escritorio-dosier.png` en marrón, el «play» de `escritorio-videos.png` en azul, el rojo de `escritorio-apagar.png` más oscuro y el cuaderno de `escritorio-colecciones.png` (Sujetos) y la interrogación de los sujetos sin ver (`assets/ui/interrogacion.png`) casi negros. `muebles_gpt.py`
  los saca amarillos: si se regeneran, hay que pasarlo otra vez (lo ya coloreado no lo vuelve a tocar: lo apunta dentro del PNG).
- **La ducha de aire del laboratorio** (19 dic, el dueño): `ducha_aire.py` reduce el dibujo de GPT (`ducha-aire-gpt.webp`) y lo parte en el
  marco y las dos hojas de cristal (`ducha-aire*.png`), y dibuja con números los 8 cuadros de los chorros (`ducha-aire-chorros.png`).
- **El armario del vestuario, con los trajes blancos** (19 dic, el dueño): `trajes_blancos.py` pasa a blanco los tres trajes azules del
  dibujo de GPT (`armario-batas-gpt.webp` → `armario-batas-blancas-gpt.webp`); luego `muebles_gpt.py labvarmario`.
- **El personal del laboratorio** (19 dic, el dueño): `personal_laboratorio.py` limpia el dibujo de GPT
  (`assets/sources/personal-laboratorio-gpt/`) y le aviva el morado del logo y de la pegatina; luego `superviviente_referencia.py`
  con su carpeta y 160, y así hasta la hoja del juego, `assets/sprites/personal-laboratorio` (los pasos, al principio de la
  herramienta; los textos de PixelLab, en `textos-pixellab.txt`). 47 de alto, por su `tamano.json`, que lee
  `superviviente_160_montar.py`. La idea de la cinemática de la fuga, en `idea-del-dueno.txt`.
  La explosión y el humo de esa fuga, de PixelLab (`assets/sources/fuga-laboratorio/`, con sus textos), los monta `fuga_laboratorio.py`.
  Las pantallas, pilotos y botones encendidos de sus aparatos (`mueble-lab*-luz.png`, que `luz_mueble.gd` pinta sin oscuridad) los saca
  `luces_laboratorio.py` del propio dibujo de cada mueble: si se cambia uno, revisar ahí dónde están sus luces y volver a pasarla.
  El líquido que GPT dibuja azul en esos muebles se pasa antes al morado del mutágeno con `liquido_laboratorio.py` (saca los `-morado.png`).
- **La alarma de Torre Velaria** (19 dic): `alarma_torre.py` ajusta la toma 4 de PixelLab a un toque por segundo, en bucle y al compás de la luz roja (`assets/sonidos/alarma-torre.ogg`).
- **El dron del informático joven** (31 dic; `assets/sources/dron-gpt/`, con `texto-gpt.txt`): `dron_gpt.py` reduce el entero y el roto a `assets/sprites/dron.png`.
  Las hélices y la luz que pita las pinta el juego (`supervivientes/dron.gd`): si cambia el tamaño, hay que mover allí `MOTORES` y `PILOTO`.
- **La élite electrocutada** (31 dic; en lo que muta la tropa de élite en la Sala de servidores; `assets/sources/durmiente-elite-gpt/`, con `texto-gpt.txt` y
  `textos-pixellab.txt`): `superviviente_referencia.py` con su carpeta y 160, `durmiente_elite.py retocar`, PixelLab, `durmiente_elite.py animaciones` (limpia lo
  bajado), `hoja_112.py durmiente-elite-gpt` y **siempre después** `durmiente_elite.py brillo` (las grietas de luz, que al reducirlas se apagan).
- **El durmiente científico** (20 dic; el de la Sala de especímenes, ya durmiente): `durmiente_cientifico.py` limpia su dibujo de GPT
  (`assets/sources/durmiente-cientifico-gpt/`); `superviviente_referencia.py` con su carpeta y 160, y `durmiente_cientifico.py borde`. Lo bajado de
  PixelLab se limpia con `durmiente_cientifico.py animaciones` (quita las estrellas de cómic del golpe) y la hoja, `assets/sprites/zombi-cientifico`,
  la monta `hoja_112.py durmiente-cientifico-gpt`: a la altura del científico vivo y con la piel del verde del vecino.
  Desde el 22 dic, con el borde menos negro: `borde_suave` en su ficha (`borde_suave.py`) aclara la segunda fila del borde y el
  pantalón; la línea negra de fuera, el pelo y los zapatos no se tocan. Vale para otros zombis: se pone en su ficha y se ajusta.
- **El durmiente sujeto de pruebas** (22 dic; el preso del mono naranja): la misma receta que el científico, sobre su carpeta
  (`assets/sources/durmiente-sujeto-gpt/`, con `texto-gpt.txt` y `textos-pixellab.txt`): `durmiente_sujeto.py` (el dibujo de GPT),
  `superviviente_referencia.py` con su carpeta y 160, `durmiente_sujeto.py borde`, PixelLab, `durmiente_sujeto.py animaciones`
  (quita las estelas del zarpazo y deja el golpe de espaldas a medio camino, `REPETIR`) y `hoja_112.py durmiente-sujeto-gpt`
  (`assets/sprites/zombi-sujeto`, con la ficha del científico: sale de su mismo tamaño).
- **La durmiente secretaria** (22 dic; con los cascos del teléfono): la misma receta que el sujeto, sobre su carpeta
  (`assets/sources/durmiente-secretaria-gpt/`, con `texto-gpt.txt` y `textos-pixellab.txt`) y con `durmiente_secretaria.py`
  (deja el golpe de espaldas a medio camino, `REPETIR`); `hoja_112.py durmiente-secretaria-gpt` → `assets/sprites/zombi-secretaria`
  (la ficha del sujeto, menos ancha: `ensanche` 1,15).
- **Los durmientes de uniforme** (31 dic; el policía y el militar de los Apartamentos; desde el 1 ene el juego usa los dos a 48 px, abajo): la misma receta que el directivo, los dos con
  `durmiente_uniforme.py <policia|militar>` (`borde`, `animaciones`), sobre sus carpetas (`assets/sources/durmiente-policia-gpt/` y
  `durmiente-militar-gpt/`, con sus textos): quita el hueco negro de entre las botas del militar, le aclara la venda (y al policía, el azul), que al reducirla
  se apagaba. `hoja_112.py durmiente-policia-gpt` → `assets/sprites/zombi-policia` (y lo mismo con `militar`). 98 generaciones los dos.
- **El durmiente militar, a 48 px** (31 dic; sustituye en el juego al detallado de arriba, que se veía borroso y desproporcionado al lado de
  Johnny): de `create_image_pro_from_style` con el Johnny de frente como estilo (25 candidatos de golpe, sin límite de colores), con la cabeza
  repasada a mano; girado con `create_character` v3, con casco de camuflaje por `create_character_state` y animado con PixMiniMax. Todo en `assets/sources/durmiente-militar-48/`
  (con `textos-pixellab.txt`). `py tools/durmiente_militar_48.py` (elige y corrige los fotogramas) y `py tools/hoja_112.py durmiente-militar-48`
  → `assets/sprites/zombi-militar`. El de antes, si hiciera falta: `hoja_112.py durmiente-militar-gpt` → `zombi-militar-gpt`.
- **El vecino, a 48 px** (31 dic; sustituye en el juego al de GPT): la misma receta que el militar a 48. Todo en `assets/sources/durmiente-vecino-48/`
  (con `textos-pixellab.txt`). `py tools/durmiente_vecino_48.py` y `py tools/hoja_112.py durmiente-vecino-48` → `assets/sprites/zombi-vecino`. Las
  tres direcciones del oeste son suyas, no el espejo (`"oeste_propio"` en `hoja.json`): el pico de la camisa cuelga siempre de la misma cadera.
  **Para que otro durmiente se mueva igual que uno ya aprobado:** `transfer_outfit` de PixelLab con los fotogramas del aprobado (a 64 px, hasta 15
  por 10 generaciones) y el nuevo de pie como referencia; las posturas salen idénticas.
- **La vecina, a 48 px** (1 ene; sustituye en el juego a la de GPT, con el mismo nombre de hoja): la receta del vecino, en
  `assets/sources/durmiente-vecina-48/` (con `textos-pixellab.txt`). `py tools/durmiente_vecina_48_vistas.py` (las 8 vistas),
  `durmiente_vecina_48_tumbada.py` (el cuerpo caído de espaldas), `durmiente_vecina_48.py` y `hoja_112.py durmiente-vecina-48` →
  `assets/sprites/zombi-vecina`. **El cuerpo en el suelo, del tamaño de cuando está de pie:** se cuentan los píxeles de los dos. Las flores de la bata salieron
  granates y parecían sangre: `flores()` las pasa a rosa y deja roja solo la mancha del pecho.
  Las muertes de frente y de espaldas del vecino y del militar, igual desde el 1 ene (antes encogían): su cuerpo caído, en `cuerpo-a-tamano/` de
  cada uno (`py tools/durmientes_48_tumbados.py` repasa el de espaldas), y la caída generada hasta él. Los tres juntos: `--captura --tres-zombis`.
- **El durmiente directivo** (22 dic; de traje y pelo blanco): la misma receta que la secretaria, sobre su carpeta
  (`assets/sources/durmiente-directivo-gpt/`, con `texto-gpt.txt` y `textos-pixellab.txt`) y con `durmiente_directivo.py`;
  `hoja_112.py durmiente-directivo-gpt` → `assets/sprites/zombi-directivo` (la ficha de la secretaria, con más `luz` y un
  `tinte` azul marino: el traje salía como una mancha negra).
- **El forense y el nomuerto** (23 dic; los dos de la morgue): la receta de la secretaria, sobre sus carpetas (`assets/sources/durmiente-forense-gpt/`
  y `assets/sources/nomuerto-gpt/`) y con `durmiente_forense.py` y `nomuerto.py`. `borde` quita además el fondo negro encerrado entre las piernas
  (`huecos`); `animaciones` deja blanca la mascarilla del forense (`blancos`) y agranda los ojos del nomuerto (`ojos`), que al reducir se perdían.
  `hoja_112.py <carpeta>` → `assets/sprites/zombi-forense` y `zombi-nomuerto` (la piel del nomuerto, que GPT dibujó gris, la pinta
  `borde` del verde de los demás, con las zonas de `PIEL`, y se animó ya verde).
- **El durmiente de fuego** (19 dic, el dueño; el personal, ya mutado): `durmiente_fuego.py` limpia su dibujo de GPT
  (`assets/sources/durmiente-fuego-gpt/`) y lo ensancha para que el cuerpo mida lo que el del personal; `superviviente_referencia.py`
  con su carpeta y 160, y `durmiente_fuego.py borde`. Los textos de PixelLab, en `textos-pixellab.txt`. Lo bajado se limpia con
  `durmiente_fuego.py animaciones` y la hoja, `assets/sprites/zombi-fuego`, la monta `hoja_112.py durmiente-fuego-gpt`.
  Su bola de fuego y el estallido (`bola/`, también de PixelLab), con `durmiente_fuego.py bola`: `assets/sprites/bola-mascara.png`.
  (En `llamarada/`, la llamarada que echaba hasta el 20 dic; ya no se usa.)
- **Los bidones amontonados del laboratorio** (16 dic, el dueño): `bidones_amontonados.py` hace `mueble-labrbidones.png` (la sala de
  residuos del laboratorio de la torre) con el bidón azul de GPT ya reducido (`muebles_gpt.py labrbidon`): ocho, en tres filas al
  tresbolillo como en la foto del dueño (`referencias/residuos-bidones.jpg`), las de atrás más oscuras. Si se rehace el bidón, se vuelve a pasar.
- **La puerta de la pared de abajo:** `puerta_abajo.py` hace `puerta-abajo.png`, el hueco en el muro con su marco y la hoja vista desde arriba
  (esa pared se ve por detrás), en tres modelos: madera sucia, madera limpia y cristal del centro comercial; la pinta `puerta.gd`.
- **La puerta automática del supermercado** (17 nov; la primera fachada propia de una tienda: se rehacen de una en una): de
  GPT (`assets/sources/puerta-super-gpt.webp`, 64x40 con `muebles_gpt.py puerta_super`), partida por `puerta_super.py` en el
  marco (caja del motor, cristales fijos, carril) y las dos hojas del medio. `puerta.gd` (`es_super`, `puerta_super`) pinta el
  oscuro de dentro, las hojas corridas y el marco encima: al acercarse Johnny (su sensor, una zona grande delante) se abren si
  la tienda no está cerrada con llave (con llave, la lucecita del sensor en rojo). Sus escaparates van más separados
  (`Planta.escaparate_a`) y son distintos, también de GPT (`muebles_gpt.py escaparate_super escaparate_super_derecha`):
  bebidas a la izquierda y comida a la derecha (una tienda con `escaparate-<tipo>-derecha.png` lo usa a la derecha de su
  puerta: `mapa.poner_escaparates`). Y su letrero, en vez del neón: «SUPERMARKET» en letras corpóreas azul marino (de GPT,
  `muebles_gpt.py letrero_super`), en inglés para todos los idiomas, como una marca (el dueño, 17 nov), con su resplandor azul
  por detrás (`letrero_halo.py`), fijo salvo unos 6 apagones por minuto (su lámpara con `tramo` 7 s en vez de 3,5:
  `lampara.gd`), en los que las letras se oscurecen y saltan chispas de la E caída, que también chisporrotea sola cada pocos
  segundos (`neon.gd`, `LETREROS`, `CHISPAS_EN`, `chispazo`; suena «chispa» si Johnny está cerca). Prueba:
  `--captura --edificio centro --puerta-super` (con fotos seguidas de las chispas y una del apagón). Desde el 17 nov la
  puerta automática no es solo del súper: `Planta.PUERTA_AUTOMATICA` (supermercado, farmacia) dice qué tiendas la llevan (la
  misma imagen; `puerta.gd es_super` y `Planta.escaparate_a`, que separa sus escaparates); para pasar otra tienda, añadirla
  ahí. Se prueba con `--puerta-super farmacia` (la tienda, detrás; sin letrero con chispas, esa parte se salta).
- **Los escaparates de la farmacia, con neones dentro** (17 nov, el dueño): a cada lado de su puerta, un escaparate vacío como el
  del súper pero más estrecho (de GPT, `muebles_gpt.py escaparate_farmacia`), con un neón colgado dentro, por detrás del cristal:
  la cruz verde de LEDs a la izquierda y la botella de tubo con su cruz a la derecha (de GPT, `assets/sources/centro/neon-farmacia-<nombre>-gpt.webp`,
  reducidas «como los muebles» por `py tools/neones_galeria.py farmacia-cruz farmacia-botella`, a 28 y 27 de alto para caber en el
  cristal: la cruz, a 28, con los LEDs regulares; es una chapa entera y apagada enseña los LEDs muertos). `escaparate_farmacia.py`
  parte el escaparate en el fondo (marco y cristal oscuro liso, debajo del neón) y los reflejos (encima), para que el neón se vea
  detrás del cristal. Los neones los pinta `neon_galeria.gd` (sin su halo, para no salirse del cristal); fallan menos que los de la
  pared (`tramo` 7), sin chispas (detrás del cristal no saldrían, el dueño). Qué tienda lleva neones y cuáles:
  `mapa.ESCAPARATES_NEON` (`poner_escaparates`). Las chispas de los letreros salen de `chispas_neon.gd`.
- **El letrero de la farmacia** (17 nov, el dueño): «PHARMACY» en tubos de neón verdes, de GPT
  (`assets/sources/centro/letrero-farmacia-gpt.webp`), en inglés como el del súper, con la Y suelta y torcida. Se reduce con
  `py tools/neones_galeria.py letrero-farmacia` (sale `letrero-farmacia.png` y, apagado, `letrero-farmacia-apagado.png`, 90x19) y
  su resplandor con `py tools/letrero_halo.py farmacia`. `neon.gd` lo trata como los letreros dibujados (`LETREROS`), pero al
  fallar la luz se ven los tubos de cristal sin luz (`tubos_apagados`); las chispas saltan de la punta rota de la Y (`CHISPAS_EN`). Prueba: `--puerta-super farmacia` (fotos `captura-puerta-super-neones*`).
- **La farmacia, rehecha por dentro** (24 nov, el dueño): con la misma distribución y tamaño que la ferretería y la tienda de ropa (50 × 30):
  arriba, el aseo (7 × 12), el almacén (17 × 12) y la rebotica (20 × 12, en el sitio del taller, con su puerta en medio; ahí sigue
  escondida la farmacéutica); abajo, la sala de venta (46 × 13). El plano de antes está en git. El aseo y el almacén, iguales que los de la
  ropa y la ferretería: su suelo y pared destrozados (`ESTILO_TIENDA`/`MEZCLA_TIENDA` "bano-farmacia" y "almacen-farmacia"), la suciedad
  y la sangre (`Tienda.TIPOS` "destrozada"), sus puertas metálicas (la de la rebotica a la sala de venta, la del almacén) y sin toalla
  ni balda. Mientras se rehízo (hasta el 25 nov, cuando el dueño la dio por terminada), llevó `"despejadas"` (sin nada por el suelo
  de la sala de venta y la rebotica ni en sus paredes ni en las del almacén); ya no: sale sucia y con sangre como las demás. El suelo y la pared de la sala de venta (porcelánico gris claro y pared blanca con franja verde y rodapié de
  aluminio) y de la rebotica (losetas de vinilo gris azulado y paneles de chapa blanca con perfiles de aluminio, de la foto del robot),
  destrozados, tres de cada, de GPT: `py tools/suelos_farmacia_gpt.py` (como la del taller de la ferretería; `assets/sources/suelos/<sala>-farmacia-suelo-destrozado<N>-gpt.webp`
  y `-pared-destrozada<N>-`, a `suelo-`/`pared-<sala>-farmacia-d<N>.png`), mezclados a trozos (`MEZCLA_TIENDA` "tienda-farmacia" y
  "rebotica-farmacia"). Los muebles, de GPT desde
  fotos suyas, con `py tools/muebles_farmacia_gpt.py [tipo ...]` (copia de la de la ferretería; `assets/sources/centro/<nombre>-gpt.webp`):
  el mostrador por los dos lados (`farmamostrador`, el del cliente, en la normal, y `farmamostrador2`, el de la farmacéutica, en la inversa),
  delante de la puerta de la rebotica, y un segundo mostrador (`farmamostrador3` y `farmamostrador4`, con otras cosas encima y otros
  destrozos; `mostrador-farmacia2-gpt.webp` y `-farmacia2-dentro-`) delante de la del almacén, cada uno centrado con su puerta; las góndolas de medicinas, de bebé y de vitaminas (`farmagondola1`, `2`, `3`; `gondola-vitaminas-gpt.webp`), una segunda vitrina
  (`farmavitrina2`, de gafas y aparatos; `vitrina-farmacia2-gpt.webp`), la mesa de cosmética (`farmacosmetica`),
  el expositor en torre (`farmatorre`) y el de cepillos con ruedas (`farmacepillos`), a la izquierda; la vitrina de cristal (`farmavitrina`),
  las sillas de espera (`farmasillas`) y la fuente de agua (`farmagarrafa`), a la derecha (en la normal, pegadas a la pared de
  arriba, entre las puertas del almacén y de la rebotica); libre el paso de la entrada
  (`tienda-farmacia` en `catalogo.gd`; en la inversa, en dos filas). En la rebotica, los robots dispensadores (`farmarobot` y, desde el 24 nov,
  `farmarobot2` a `4`: con el brazo arriba, con la puerta abierta y quemado; `robot-farmacia2-gpt.webp` a `4`) contra la pared de
  arriba: en la normal, los cuatro seguidos. Debajo, en la normal (24 nov, de fotos del dueño): las dos mesas en isla
  con su estante alto (`farmaisla1`, la de los microscopios, y `farmaisla2`, la del baño maría), una a cada lado del paso de la puerta, y a
  la derecha de la segunda el cubo de residuos (`farmaresiduos`); más abajo, la mesa de acero (`farmaacero`) con el carro de acero
  (`farmacarro`) a su izquierda; todo por encima de la fila 9, porque la pared de abajo tapa lo que queda detrás.
  La inversa (24 nov, el dueño), en la sala de venta, como la normal dada la vuelta de arriba abajo: los mostradores
  (el lado de dentro) abajo, delante de las puertas, y en su fila, con el pie alineado, la torre con la góndola de bebé y la mesa de
  cosmética (`"libre"`, no `"abajo"`: la pared de abajo tapa las últimas filas de la sala); contra la pared de arriba, a la izquierda de la
  entrada, las otras dos góndolas con los cepillos en medio, y a la derecha, con el mismo espacio entre todo, las dos vitrinas con las
  sillas y la garrafa en medio. La salida de la inversa, vista desde dentro (en la pared de arriba de la sala de venta), es la misma puerta
  automática de cristal de la fachada (`es_super()` en `puerta.gd`, también con `tienda == "farmacia"`). En la rebotica de la inversa, solo dos
  robots, uno a cada lado de la puerta y centrados en su trozo de pared, y lo demás como en la normal pero una casilla más abajo. (El taburete,
  `farmataburete`, está hecho pero el dueño lo quitó.)
  `--rodear-muebles --tipo farmacia --uso rebotica` comprueba los muebles de la rebotica en vez de los de la sala de venta. La prueba `--tiendas-fijas` saca también la rebotica y el taller
  (`captura-fija-<tipo>-<lado>-rebotica.png`, `-taller`). En el almacén, las estanterías de farmacia (`farmabalda1`, de cajitas de medicinas, `farmabalda2`, de material de curas, `farmabalda3`, de frascos y garrafas, y `farmabalda4`, la saqueada, mezcladas en los sitios de las de la ropa; el 24 nov, rehechas más bajas: la primera se salía por encima de la pared, y `muebles_farmacia_gpt.py` les pone un tope de alto, `ALTO_MAX`, 136 como las de la ferretería); en los sitios de las cajas de cartón, cinco palets
  de suero (`farmapalet1` a `5`, `palet-suero-gpt.webp` a `5`: cajas de botellas, medio vacío, cajas de bolsas, derrumbado y garrafas), que
  se pueden registrar como las cajas de la ropa (`MUEBLES_CON_PIEZA`); y la carretilla, la de la ropa con cajas de suero (`farmacarretilla`, `carretilla-farmacia-gpt.webp`). `--rodear-muebles --uso almacen`
  da FALLOS en la fila de abajo de los tres almacenes (ropa, ferretería y farmacia, el mismo sitio): los montones están a menos de un
  Johnny de la pared y entre ellos, pero no dejan rincones encerrados. Prueba: `--tiendas-fijas --tipo farmacia` y `--rodear-muebles --tipo farmacia`.
- **El supermercado, rehecho por dentro** (25 y 26 nov, el dueño; terminado): con la misma distribución y tamaño que la farmacia (50 × 30):
  arriba, el aseo (7 × 12), el almacén (17 × 12) y la cámara frigorífica (20 × 12, en el sitio del taller, con su puerta en medio y su frío,
  `Peligros.FRIO`); abajo, la sala de venta (46 × 13). (Su plano de antes, `supermercado-antiguo`, lo usó Atención al cliente en la torre
  hasta el 9 dic: ya no está.) El aseo y el almacén, como los de la farmacia: su suelo y pared
  destrozados (`ESTILO_TIENDA`/`MEZCLA_TIENDA` "bano-supermercado" y "almacen-supermercado"), la sangre, sus puertas metálicas (también la de
  la cámara a la sala de venta) y sin toalla ni balda; el almacén, colocado como el de la ropa, con sus propios muebles (26 nov: ver abajo). El suelo y la pared de la sala
  de venta (de una foto del dueño: porcelánico gris claro y, en la pared, listones verticales de madera clara sobre un panel de porcelánico
  gris y rodapié antracita), destrozados, tres de cada, de GPT: `py tools/suelos_supermercado_gpt.py` (copia de la de la farmacia;
  `assets/sources/suelos/venta-supermercado-suelo-destrozado<N>-gpt.webp` y `-pared-destrozada<N>-`, a `suelo-`/`pared-venta-supermercado-d<N>.png`),
  mezclados a trozos (`MEZCLA_TIENDA` "tienda-supermercado"; las baldosas rotas, la leche y la fruta, la madera arrancada y la quemada, los que
  menos). Los listones, unos 38 en la imagen de GPT, se emborronaban a 48 píxeles: la herramienta les marca una ranura oscura cada 3 píxeles
  después de reducir, solo donde hay madera (`listones`). Y la cámara, igual (otra foto del dueño: paneles de resina gris oscuro con juntas claras
  y paneles aislantes blancos con rodapié de acero inoxidable, con escarcha, hielo y sangre; `camara-supermercado-…-gpt.webp`, la misma herramienta,
  `ESTILO_TIENDA`/`MEZCLA_TIENDA` "camara-supermercado", y `"destrozada"` con "camara"). `--tiendas-fijas` saca también la cámara
  (`captura-fija-<tipo>-<lado>-camara.png`, con el marco de escarcha del frío). Los muebles de la cámara (25 nov, el dueño; de GPT desde fotos
  suyas, con `py tools/muebles_supermercado_gpt.py`, copia de la de la farmacia; `assets/sources/centro/<nombre>-gpt.webp`), medidos para que
  no sobre nada: la misma estantería de acero inoxidable helada con cuatro cargas (`camarabalda1` a `4`: verdura y fruta, carne envasada,
  lácteos y cajas, y saqueada con una balda caída; `estanteria-camara-verdura-gpt.webp`, `-carne-`, `-lacteos-`, `-saqueada-`; 85 × 136, con
  el tope de alto, `ALTO_MAX`), la burra de embutidos (`camaraburra`, `burra-embutidos-gpt.webp`, 88 × 129), el palé de cajas de verdura
  (`camarapale`, `pale-verduras-gpt.webp`) y el colgador de carne (`camaracolgador`, `colgador-carne-gpt.webp`, 160); todos con sus huecos
  quitados y con el doble de detalle. En la normal, las cuatro estanterías contra la pared de arriba, con el mismo hueco entre ellas y con
  las paredes; abajo, con el pie en la fila 8,25, la burra y el palé a la izquierda del paso de la puerta (casillas 8,5 a 11,5) y el colgador
  a la derecha, a 40 unidades o más de todo (Johnny pasa por 36). En la inversa, las estanterías de dos en dos a los lados de la puerta y
  lo demás igual (`camara-supermercado` en `catalogo.gd`). Prueba: `--rodear-muebles --tipo supermercado --uso camara`. Y el aparato del
  frío (el evaporador, con sus dos ventiladores; `evaporador-camara-gpt.webp`, `mueble-camaraevaporador.png`, 52 × 30, la misma herramienta),
  que no es un mueble: va colgado arriba en la pared, bajo la moldura, con `PANELES_TIENDA` de `mapa.gd` (desde el 25 nov vale para otras
  salas con la clave "<uso>-<tienda>", y con "alto", arriba en vez de sobre el rodapié): en la normal, en el hueco entre las dos estanterías de
  en medio; en la inversa, a la derecha de la puerta, antes de las estanterías (que a ese lado quedan a 16 unidades unas de otras). En la sala de venta,
  de momento, la línea de cajas (sus muebles de antes, en git): la misma caja de GPT con tres destrozos (abandonada a mitad de compra, con el
  monitor arrancado y saqueada), vista desde el cliente (`caja-super-gpt`, `caja-super2-`, `caja-super3-`; `supercaja1..3`) y desde la cajera
  (`-dentro-`; `supercaja1dentro..3dentro`), todas de 160 de ancho y 48 de hondo, y el arco antirrobo (`arco-antirrobo-gpt`, `superarco`,
  24 × 88). Tres cajas a cada lado de la entrada con 48 de pasillo entre ellas y con las paredes (3 × 160 + 4 × 48 = las 21 casillas de cada
  lado) y los arcos a los lados del paso; con el pie del mueble (no el de los trozos tirados de su dibujo) en la misma línea: en la normal,
  en la fila 9, junto a la entrada; en la inversa, en la fila 3,75, bajo la pared de la entrada y con paso por detrás. Las cajas sueltan
  piezas (`MUEBLES_CON_PIEZA`). Mientras se rehízo (hasta el 26 nov, cuando el
  dueño la dio por terminada), llevó `"despejadas"`. En la inversa, la salida vista desde dentro es la puerta automática de la fachada
  (`puerta.gd es_super`, como en la farmacia); en la normal, la misma vista desde arriba en el muro de abajo, que se abre igual (`es_super_abajo`,
  `py tools/puerta_abajo_super.py`). Prueba: `--tiendas-fijas --tipo supermercado` y `--rodear-muebles --tipo supermercado`.
- **La electrónica, rehecha por dentro** (26 a 28 nov, el dueño; terminada): con la misma distribución y tamaño que el supermercado (50 × 30):
  arriba, el aseo (7 × 12), el almacén (17 × 12) y las taquillas (20 × 12, en el sitio del taller, con su puerta en medio); abajo, la sala de
  venta (46 × 13), con el charco con corriente (`~` en el plano, `Peligros.agua`) a la izquierda, del mismo tamaño que antes (31 casillas).
  El cuadro eléctrico sigue saliendo en la pared de arriba del almacén o de las taquillas. (Su plano de antes, `electronica-antigua`, lo usó
  Informática en la torre hasta el 9 dic: ya no está.) El aseo y el almacén, como los del súper:
  su suelo y pared destrozados (`ESTILO_TIENDA`/`MEZCLA_TIENDA` "bano-electronica" y "almacen-electronica"), la sangre, sus puertas metálicas
  (también la de las taquillas a la sala de venta) y sin toalla ni balda; el almacén, colocado como el de la ropa, con sus propios
  muebles (28 nov, el dueño; de GPT, con los de la ferretería y la ropa de referencia; `tools/muebles_electronica_gpt.py`, con el doble de
  detalle): las estanterías `electrobalda1` a `4` (música portátil, ordenadores, teles y vídeo, y equipos de música y móviles;
  `estanteria-almacen-electronica-gpt.webp` a `4-`), los montones de cajas `electrocajas1` a `5` (radiocasetes, teles, ordenadores, móviles y
  altavoces; `cajas-electronica-gpt.webp` a `5-`) y la carretilla de mano azul con una tele (`electrocarretilla`,
  `carretilla-almacen-electronica-gpt.webp`); las estanterías y las cajas se abren (`MUEBLES_CON_PIEZA`). La sala de
  venta y las taquillas llevaron `"despejadas"` mientras se rehízo (hasta el 28 nov, cuando el dueño la dio por terminada); ya no:
  sale sucia y con sangre como las demás.
  Las taquillas son ahora la **sala de juegos en red** (26 nov, el dueño; de momento con el uso "taquillas" y ese nombre): su suelo y su pared
  (de una foto del dueño de un local de juegos en red: porcelánico blanco roto y pared de yeso blanco con una franja negra arriba con una
  tira de luz LED roja y rodapié negro), destrozados, tres de cada, de GPT: `py tools/suelos_electronica_gpt.py` (copia de la del súper;
  `assets/sources/suelos/juegos-electronica-suelo-destrozado<N>-gpt.webp` y `-pared-destrozada<N>-`, a `suelo-`/`pared-juegos-electronica-d<N>.png`),
  mezclados a trozos (`ESTILO_TIENDA`/`MEZCLA_TIENDA` "taquillas-electronica"; las baldosas rotas y la quemada, las que menos). La tira de luz,
  que al reducir se mezclaba con el negro y el blanco, se repinta roja viva después (`led`), en la misma fila en las tres paredes.
  Y luce como un neón rojo (27 nov, el dueño): la herramienta saca también la tira sola con su resplandor (`pared-juegos-electronica-d<N>-neon.png`,
  transparente en lo demás) y el juego la pinta encima de la pared sin que le afecte la oscuridad (`neon_pared.gd`, hija de la cara del muro,
  `cara_pared.gd` "neon"; las salas que la llevan, `NEON_PARED` de `mapa.gd`), tramo a tramo con el dibujo de pared que le toque (en la pared
  rota falta un trozo); zumba un poco y de vez en cuando falla un momento, como los neones.
  Sus muebles (27 nov, el dueño; de GPT desde fotos suyas, `py tools/muebles_electronica_gpt.py`, copia de la del súper, recortados de dos
  imágenes con tres piezas cada una, `puestos-juegos-gpt.webp` y `sillas-juegos-gpt.webp`): el puesto de dos jugadores (`juegospuesto1` a `3`:
  la mesa negra con sus dos monitores, teclados, ratones y auriculares, las dos torres de luces en el estante de arriba y sus dos sillas gamer
  delante; abandonado, destrozado y saqueado; 128 × 152, 64 de hondo, se registran, `MUEBLES_CON_PIEZA`) y la silla gamer suelta (`juegossilla1`
  a `3`: de espaldas, rajada y volcada; hechas, sin poner de momento). Colocación (`taquillas-electronica` en `catalogo.gd`, igual en las dos
  versiones): cuatro puestos contra la pared de arriba, de dos en dos a cada lado de un paso de 4 casillas (el de la puerta y, en la normal,
  el sitio del cuadro eléctrico), y tres sueltos más abajo con el pie en la fila 7, a 2,5 casillas entre ellos y a 1,5 de las paredes.
  Y dan luz como los neones (27 nov, el dueño): la herramienta saca de cada puesto lo que luce (los ventiladores de las torres, las pantallas
  encendidas y los teclados de luces; los píxeles claros y de color vivo, por encima de las sillas y sin el rojo de la sangre) con un
  resplandor alrededor (`mueble-juegospuesto<N>-luz.png`), y el juego lo pinta encima sin que le afecte la oscuridad (`luz_mueble.gd`, que
  pone `mueble.gd` a cualquier mueble con su `-luz.png`; tiembla y a veces parpadea); y cada puesto echa en el suelo de delante una luz
  azul morada floja, sin sombras y solo en su sala (`Catalogo.MUEBLES` "luz", `mapa.gd poner_luz_de_color`).
  Prueba: `--rodear-muebles --tipo electronica --uso taquillas`.
  `--tiendas-fijas` saca también esta sala (`captura-fija-electronica-<lado>-taquillas.png`).
  La sala de venta lleva (27 nov, el dueño) el mismo suelo y la misma pared, con su tira de neón (`ESTILO_TIENDA`/`MEZCLA_TIENDA`
  "tienda-electronica", `NEON_PARED`, y "tienda" en "destrozada").
  Sus muebles (27 nov, el dueño; una tienda de electrónica retro de segunda mano, de GPT desde fotos suyas, con la misma herramienta; recortados
  de `estanterias-retro-gpt.webp`, `piezas-retro-gpt.webp` e `islas-retro-gpt.webp`, tres piezas cada una, y la caja por los dos lados,
  `caja-retro-gpt.webp` y `-dentro-`): las estanterías de pared de radios antiguas, de equipos de música y de ordenadores beige (`retroestante1`
  a `3`, con el tope de alto, 136, unos 106 de ancho), el casetero (`retrocasetes`), el expositor de vinilos (`retrovinilos`, quitado el 28 nov) y el montón de torres
  viejas (`retrotorres`), de pared; el cajón de discos (`retrodiscos`), el carro de rejilla (`retrocarro`) y la mesa de ordenadores (`retromesa`),
  sueltos; y el mostrador de la caja (`retrocaja` y `retrocajadentro`, borrados el 28 nov: llevaban la portada de un disco de verdad). Colocación
  (`tienda-electronica` en `catalogo.gd`): el rincón del charco y su cable, libre; en la normal, el casetero a la izquierda de la puerta del almacén,
  las cuatro estanterías entre las puertas, los vinilos y las torres a la derecha, los sueltos con el pie en la fila 6 y la caja a la derecha
  de la entrada con el pie en la 9,5; en la inversa, el casetero, los vinilos y las torres a la izquierda de la entrada, la caja suelta a su
  derecha con el pie en la 3,75 y paso por detrás, las estanterías a continuación y los sueltos con el pie en la 8. Se registran las
  estanterías, el casetero, las torres, la mesa y la caja (`MUEBLES_CON_PIEZA`). Prueba: `--rodear-muebles --tipo electronica`.
  Prueba: `--tiendas-fijas --tipo electronica` y `--rodear-muebles --tipo electronica`.
  **El laberinto de agua y electricidad** (27 nov, el dueño; parte 1 de 5, notas de la sesión en la carpeta de notas compartidas): la sala de
  venta, inundada con el agua con corriente, y un solo camino seco de 2 casillas de ancho que da vueltas desde la entrada hasta la puerta de la
  sala de juegos, sin callejones ni atajos; la puerta del almacén queda rodeada de agua. Ya no va el charco del plano (`~`): el agua sale de
  `Tienda.LABERINTOS`, un dibujo de la sala de venta por versión tal como se ve (`~` agua, `.` seco, `C` donde cae el cable), que
  `Tienda.inundar` pasa a `apt.agua` y `apt.cable`; la inversa no es la normal volteada (las 3 últimas filas las tapa la pared y el camino no
  puede ir debajo de los muebles de la pared de arriba). `Peligros.agua` usa ese cable y no pide camino seco a todas las puertas. Tanta agua
  (434 casillas) ya no se calcula a cuadraditos como los charcos: la pinta la tarjeta gráfica de una vez
  (`escenas/armas/agua_corriente.gdshader`, con una textura de un texel por casilla, en `agua.gd hacer_dibujo`), con el mismo aspecto (contorno,
  bandas que se mecen, vetas de brillo y anillos de ondas) y el borde justo en las casillas, con las esquinas de fuera redondeadas; `agua.gd
  en_agua` mira lo mismo, así que lo que se ve seco está seco. Los rayos de cada calambrazo van a las casillas cerca del cable y las chispitas
  crecen con el agua. Sin atajos (el dueño): al meter el pie en el agua con corriente, calambrazo al momento, con su rayo, y Johnny vuelve a
  donde estaba en seco, también esquivando (`agua.gd rechazar`, `ultimo_seco`). Sus muebles (28 nov, el dueño) se rehacen: de momento solo los
  módulos de pared; la pared de teles planas (desde una foto suya; `teles-pared-gpt.webp`, recortada en `teles-pared1-gpt` a `3-`), cinco
  módulos que encajan pegados, `telespared1` (entero), `telespared2` (una tele rajada y otra colgando) y `telespared3` (con huecos vacíos), y de
  `teles-pared-b-gpt.webp` (`teles-pared4-gpt` y `5-`, algo más anchos, 119) `telespared4` (teles curvas y barras de sonido) y `telespared5` (la
  tele enorme rota, vídeos y mandos), contra la pared de arriba con el mismo hueco entre ellos y con las puertas o la pared (28 nov, el dueño):
  en la normal, entre las puertas (casillas 17 a 35), 4,5 unidades; en la inversa, de la entrada a la pared de la derecha (24 a 46), 25,8. Y dos
  módulos más de la misma pared con equipos de música antiguos (28 nov, el dueño, desde dos fotos suyas; `hifi-pared-gpt.webp`, recortada en
  `hifi-pared1-gpt` y `2-`): `hifipared1` (magnetófonos de bobinas, pletinas y ecualizador) y `hifipared2` (tocadiscos, receptores y un altavoz
  de madera tirado), a la izquierda, de la casilla 5 (el cable, en la 3, con su pared libre) a la puerta del almacén en la normal (21 unidades
  de hueco) y a la entrada en la inversa (95,7); y dos más (`hifi-pared-b-gpt.webp`, `hifipared3`, radiocasetes, auriculares y cintas, y
  `hifipared4`, la cadena y los altavoces): en la normal, a la derecha de la puerta de la sala de juegos (casillas 37 a 46, 11,3 de hueco), y en
  la inversa, con los otros dos, de la 5 a la entrada (los cuatro, 6,6). En el centro (28 nov, el dueño), en una fila, las cuatro góndolas bajas
  (desde tres fotos suyas; una por imagen, `gondola-walkman-gpt`, `-discman-`, `-pcs-` y `-moviles-`, del tamaño de las del súper, 160 × 74) en
  dos parejas pegadas, `gondolawalkman` y `gondoladiscman` a la izquierda y `gondolapcs` y `gondolamoviles` a la derecha, y la caja en medio (la
  nueva, 28 nov, el dueño, de GPT con la vieja de referencia para la forma: el mostrador blanco de la góndola con su vitrina rota de walkmans,
  discmans, móviles y auriculares; `electrocaja`, desde el cliente, con la registradora y el monitor de espaldas, en la normal, y
  `electrocajadentro`, desde dentro, en la inversa; de `caja-electronica-gpt.webp` y `-dentro-`, 192 de ancho como la vieja), con el mismo hueco, 5 casillas, entre la pared, las
  parejas, la caja y la otra pared, y centradas también de arriba abajo en lo que se ve del suelo. **El agua, con el laberinto nuevo** (28 nov, el
  dueño): el camino seco largo alrededor de la fila del centro (`Tienda.LABERINTOS`): en la normal, de la entrada (debajo de la caja) a la
  izquierda por debajo de la fila, arriba por su punta izquierda y a la derecha por encima hasta la puerta de la sala de juegos (casillas 35-36);
  en la inversa, lo mismo dado la vuelta. Los huecos entre las parejas y la caja son agua: sin atajos. `Tienda.SIN_AGUA` (vacía) quita el agua
  de las tiendas que se pongan en ella (sin inundar, `del_plano`, ni el peligro, `Peligros.de_tienda`; la sala de venta queda a oscuras, porque
  sus luces son las de la corriente); estuvo con "electronica" mientras se rehacían sus muebles, y así `--laberinto` solo saca la foto.
  `--laberinto` mira que el camino seco llegue a la sala de juegos y no al almacén, que no haya muebles en él y el calambrazo (Johnny, en el
  pasillo seco junto al hueco entre la caja y la pareja de la derecha, pisa el agua dos casillas hacia el hueco). **La alarma de incendios** (28 nov, el dueño: que se
  sepa de dónde sale el agua): mientras hay corriente llueve de los aspersores solo encima de la sala de venta (`agua.gd`, clase `Aspersores`:
  la lluvia del evento, `eventos.gd` `Lluvia`, pero dentro de lo que ocupa el agua, en sus coordenadas, más densa y más clara) y suena la
  sirena (`alarma`) al entrar y cada 12 s (`SIRENA`); al cortar la luz, o con el cable arreglado, se para todo. `--laberinto` lo mira. Antes (27-28 nov, en git)
  iba en dos zonas, música y electrónica, con filas de muebles bajos haciendo de paredes del laberinto; sus sprites siguen (`musica*`,
  `retro*`), menos las estanterías de vinilos, la de consolas y la mesa de consolas, borradas por copiar una portada de disco y consolas de
  verdad (las imágenes enteras de GPT se quedan en `assets/sources/`, que no entra en el juego). El cuadro eléctrico, siempre en la pared de
  arriba de la sala de juegos (`Peligros.agua`, usos ["taquillas"]): en la normal, en el paso de en medio; en la inversa, donde estaba el primer
  puesto de esa pared, que se quita. **La puerta del almacén, atascada por el cortocircuito** (28 nov, el dueño; `peligros/atasco.gd`):
  `Peligros.agua` marca su hueco ("atascada", en `apt.puertas`: sigue igual al volver) y, mientras hay corriente, la puerta no es libre (no la
  abre nadie, la navegación no cuenta con ella y no deja ver lo de dentro: `mapa.gd poner_hojas`), su marco echa chispas blancas y azuladas
  (`chispas_neon.gd`) con un rayito en zigzag y, si Johnny se arrima, tiembla, chispazo y «¡¡¡ESTÁ ATASCADA!!!», sin daño. Al cortar la luz se
  desatasca para siempre (aunque se vuelva a dar) y queda como una libre. Si el técnico es el superviviente, es la puerta de su escondite
  (`supervivientes.gd`): no se abre al limpiar la tienda sino al cortar la luz, aunque queden zombis (`ATASCO.poner` con `abrir_escondite`).
  **La lluvia en toda la tienda y los charcos del fondo** (28 nov, el dueño): los aspersores llueven encima de todas las habitaciones (la
  caja de `Aspersores` es lo que ocupan todas las salas), y en el almacén, la sala de juegos (2-3) y el aseo (1-2) hay charcos de agua sin
  corriente, los de la alarma de incendios de los pisos (`charco.gd` "agua": resbalan y no se secan), en suelo libre, sin muebles encima y
  lejos de las puertas (`agua.gd poner_charcos`; se reparten la primera vez y se apuntan en el peligro, "charcos"). **Su ventana** (28 nov,
  el dueño): al entrar la primera vez, «La tienda de electrónica» (`tutoriales.gd` "electronica", la pide `agua.gd _enter_tree`): el agua da
  calambre y echa para atrás aunque esquives; el camino seco lleva al cuadro de la sala de juegos, que corta la luz y desatasca el almacén. Y
  en «Peligros de las tiendas», la esquiva ya solo cruza el frío y el fuego, no el agua con corriente.
  **El técnico y los puestos** (28 nov, el dueño): su rescate (`averia.gd`) ya no tiene la fase de la palanca: su puerta solo se abre al
  cortar la luz, así que al unirse se pone a arreglar el cable enseguida (si se vuelve a dar la luz, se para y se queja, como antes); su
  ventana «El técnico» lo cuenta así. Al cortar la luz se apagan también las pantallas y torres de luces de los puestos de la sala de juegos
  y la luz que echan (`agua.gd poner_puestos`, `puestos` y `luces_puestos`), y las tiras de neón rojas de las paredes (`neones`: los
  `neon_pared.gd` del mapa, recogidos en `agua.gd _ready`). Prueba: `--captura --edificio centro --tecnico` (solo la
  avería; también va en `--rescate`): `captura-tecnico-juegos.png`, `-almacen`, `-horda` y `-fin`.
  Prueba: `--laberinto` (también la ventana, en la normal: `captura-tutorial-electronica.png`)
  (`captura-laberinto-<lado>.png`, `-cerca`, `-cuadro`, `-atascada`, con Johnny en el camino seco delante de la puerta, y `-almacen`, sin luz).
  El resto de la sala de venta (26 nov, el dueño; de GPT desde fotos suyas, misma herramienta y con el doble de detalle): los mostradores de
  carnicería, charcutería y pescadería vistos desde el cliente y desde dentro (`supercarne`, `supercharcu`, `superpescado` y sus `…dentro`; 208
  de ancho), la panadería (`superpan`, 192), la nevera alta de congelados (`supernevera`, 128 × 126), el arcón (`superarcon`), la nevera baja de
  carne envasada (`supercarnenevera`) y las góndolas de aceite, cajas e higiene (`supergondola1` a `3`), los tres últimos grupos de 160. En la
  normal, contra la pared de arriba (pie en la fila 1,5) los mostradores, la panadería y dos neveras altas, y en medio (fila 5,5), alineados con
  las cajas, las tres góndolas a un lado y arcón, carne y arcón al otro. En la inversa, la fila de en medio en la 7 y al fondo (fila 10,1) los
  mostradores «dentro», la panadería y un arcón. Las puertas del almacén (casillas 15-17) y de la cámara (35-37), libres. Todos sueltan piezas.
  El almacén (26 nov, el dueño): los muebles del de la ropa redibujados por GPT con comida, en una sola imagen (`almacen-supermercado-gpt.webp`)
  recortada en diez (`estante-super1` a `4`, `bultos-super1` a `5`, `carretilla-super`): `superestante1..4` (84 × 132: latas y botes, pasta y
  arroz, bebidas y saqueada), `superbultos1..5` (64 de ancho) y `supercarretilla` (46), en los mismos sitios. Las estanterías y las cajas sueltan piezas.
- **El restaurante, rehecho por dentro** (28 nov, el dueño; terminado el 29): con la misma distribución y tamaño que el supermercado (50 × 30):
  arriba, los dos aseos de los clientes (7 × 5 y 7 × 6, letra B), un pasillo (2 × 12, letra L, uso "pasaje", con el suelo y la pared del
  comedor), la cocina (17 × 12, con el fuego delante de sus fogones y freidoras, `Peligros.FUEGO`) y la cámara frigorífica (17 × 12, con su
  frío); abajo, el comedor (46 × 13). (28 nov, el dueño) el aseo de antes, de empleados y abierto a la cocina, partido en dos por un tabique:
  cada uno se abre al pasillo (puerta metálica) y lleva solo su lavabo y su retrete, sin taquilla ni banco (`Catalogo.SALAS`
  "bano-restaurante"); se llaman «Baño» (`Tienda.describir`) y el armarito va siempre en el de arriba (`Planta.armaritos`: en las tiendas,
  en el aseo más alto). Sus puertas (28 nov, el dueño: centradas, no tan abajo), en las dos primeras filas de cada aseo, que es el suelo
  que se ve (lo de abajo lo tapan la pared del medio y su cara); en la inversa, en las dos últimas del plano, que al voltearse quedan
  arriba (`Tienda.del_plano`); pegadas a la pared de encima, de ella no cae cara sobre la puerta y el tabique de los lados sube hasta lo
  alto (`mapa.puerta_de_lado`, en `cara_de_caja`; antes faltaba ese trozo de tabique). En el comedor, junto a la entrada al pasillo, el cartel de los baños (WC, de GPT:
  `restaurante-cartel-wc-gpt.webp`, a `mueble-comedorcartelwc.png`, 40 × 40; colgado en `PANELES_TIENDA`, solo en la normal: en la
  inversa el pasillo es tan ancho como su puerta y no queda pared al lado).
  Para hacer sitio al pasillo, la cámara, 3 casillas más estrecha (las cuatro estanterías, de dos en dos con el aparato del frío en medio). (Su plano de
  antes, `restaurante-antiguo`, lo usó Seguridad corporativa en la torre hasta el 9 dic: ya no está.) El aseo, como el de las demás (suelo, pared, sangre, puerta metálica, sin toalla ni balda: `ESTILO_TIENDA`/`MEZCLA_TIENDA`
  "bano-restaurante"), y la cámara, **igual que la del súper** (lo eligió el dueño): su suelo y pared (`camara-supermercado-d1..3`), sus
  muebles (`Catalogo.SALAS` "camara-restaurante") y el aparato del frío (`PANELES_TIENDA`). La puerta de la cocina al
  comedor, de madera, la de siempre (28 nov, el dueño; antes, metálica: `mapa.poner_hojas`); a la cámara (28 nov, el dueño) ya no se entra desde el comedor sino desde la cocina, por una
  puerta metálica en el tabique entre las dos (en las filas 5 y 6 de dentro,
  centrada en lo que se ve de la cocina; el fogón que había en esa pared, quitado; en la inversa, las estanterías de la cámara, como en
  la normal, y la burra y el palé, más abajo). La cocina y el comedor, con sus muebles de GPT (abajo). (29 nov, el dueño: terminado) ya no va `"despejadas"`: restos, sangre y suciedad por el suelo y cosas en las paredes. Prueba:
  `--tiendas-fijas --tipo restaurante`.
  El suelo y la pared del comedor (de una foto del dueño de una terraza: tarima de madera marrón oscura rojiza y pared de yeso melocotón
  con rodapié blanco), destrozados, tres de cada, de GPT: `py tools/suelos_restaurante_gpt.py` (`assets/sources/suelos/comedor-restaurante-suelo-destrozado<N>-gpt.webp`
  y `-pared-destrozada<N>-`, a `suelo-`/`pared-comedor-restaurante-d<N>.png`). El suelo, como la tarima de la ropa (`ropa_gpt.py`: 16 filas de
  tablas de 8 píxeles, las juntas pintadas aparte; antes se corre la imagen para que las juntas largas de GPT caigan justo arriba de cada
  fila); la pared, entera a 48 × 48 como la del súper. Mezclados a trozos (`MEZCLA_TIENDA` "tienda-restaurante": la quemadura y el boquete,
  d3, y el ketchup, d2, los que menos: 4 a 1 en el suelo y 3 a 1 en la pared).
  Y la cocina, igual (28 nov; de otra foto del dueño: baldosa crema antideslizante con junta gris y azulejo blanco brillante), con la misma
  herramienta: `cocina-restaurante-suelo-destrozado<N>-gpt.webp` y `-pared-destrozada<N>-`, a `suelo-`/`pared-cocina-restaurante-d<N>.png`.
  El suelo, 8 × 8 baldosas como el del súper; la pared, 6 × 6 azulejos de 8 píxeles, reducidos igual, azulejo a azulejo con la junta
  aparte (más ancha: los azulejos de GPT llevan el canto biselado y oscuro). Grasa, el aceite con comida (d2) y la quemadura y el hollín
  del fuego (d3), los que menos (`MEZCLA_TIENDA` "cocina-restaurante", 4 a 1 y 3 a 1).
  Los muebles del comedor (28 nov, el dueño; de GPT, con el estilo de su foto: madera clara, cuero coñac y verde salvia): 14 imágenes
  (`assets/sources/centro/restaurante-<nombre>-gpt.webp`) que `py tools/muebles_restaurante_gpt.py` reduce mezclando colores y pixela como
  los de la ropa (cada píxel, 2 × 2): `comedormesa2` (la mesa para dos con sus sillas), `comedormesa2rota` (la misma, volcada), `comedormesa4`
  (con mantel y cuatro sillas de madera iguales a las de la de dos: las de mimbre verdes, cambiadas el 28 nov), `comedorbarra` y `comedorbarradentro` (desde el cliente y desde el camarero, como
  las cajas del súper), `comedorbotellero`, `comedortaburete`, `comedorjardinera`, `comedoratril` y `comedoraparador`; las mesas chocan solo
  por la mesa y la silla de delante. Colocados a mano (`Catalogo.SALAS` "tienda-restaurante"): en la normal, la barra con cinco taburetes
  entre las dos puertas, delante de los dos botelleros (con paso por detrás), una jardinera (con un cuadro encima, centrados entre la puerta y el botellero) y el aparador contra la pared del
  fondo (sin nada colgado encima del aparador); encima de las mesas, esa pared, llena de jardineras con el mismo hueco, y tres apliques y dos espejos intercalados, también con
  el mismo hueco entre ellos y con las puntas (el banco corrido, `comedorbanco`, sigue en el catálogo pero no se pone: al dueño no le veía sentido), dos filas de mesas a cada lado y el atril junto a la entrada; en la inversa, la barra vista desde el camarero abajo, entre las
  puertas, y en la pared de arriba (29 nov, el dueño), un botellero a cada lado de la entrada (con el atril entre ella y el de la
  derecha), el aparador a la izquierda del de la izquierda (con el único cuadro encima) y tres jardineras a cada lado, con dos apliques
  y un espejo a la izquierda y tres apliques y dos espejos a la derecha; las mesas, arrimadas a las paredes y alineadas como en la
  normal (sin la de dos de la izquierda, la rota de la izquierda ni la de dos de la derecha). El aplique, el cuadro (torcido a propósito) y el espejo, colgados en la pared
  de arriba (`mapa.PANELES_TIENDA` "restaurante", con "alto"). La barra, los botelleros, el aparador y el atril se abren (`MUEBLES_CON_PIEZA`).
  Con el pasillo de los aseos (que se abre al comedor por las casillas 8-10), la barra y lo de detrás van 3 casillas más a la derecha, y la
  pared de encima de las mesas queda en tres trozos: en cada uno, una jardinera y, colgados, un aplique, un espejo y otro aplique.
  Prueba: `--tiendas-fijas --tipo restaurante` y `--edificio centro --rodear-muebles --tipo restaurante` (y `--uso camara`, `--uso bano`).
  (La palmera no llegó: de momento no hay.)
  Los muebles de la cocina (29 nov, el dueño; de GPT, desde cuatro fotos suyas: todo de acero inoxidable cepillado, con grasa, hollín y
  sangre): 11 imágenes más (`restaurante-cocina-<nombre>-gpt.webp`) con la misma herramienta: `cocinafogones` (seis fuegos con su horno),
  `cocinafreidora`, `cocinamesa`, `cocinaisla`, `cocinafregadero`, `cocinaestanteria`, `cocinanevera`, `cocinahorno`, `cocinacubo` y, colgadas
  en la pared (`PANELES_TIENDA` "cocina-restaurante", con "alto"), `cocinacampana` (encima de los fogones y la freidora) y `cocinautensilios`
  (encima del fregadero). Los fogones y la freidora son los focos del fuego: `Peligros.FOGONES` (con los de antes; lo usan `fuego.gd`, que
  pone las llamas a la altura de `LLAMAS_ALTO` de cada uno, y `cocinero.gd`). Colocados (`Catalogo.SALAS` "cocina-restaurante"): en la
  normal, contra la pared del fondo y con el mismo hueco entre todo, la nevera, el horno, los fogones y la freidora juntos y el fregadero;
  en medio, la isla y la estantería, y abajo, la mesa y el cubo. En la inversa, la puerta del comedor parte la pared del fondo: el fregadero
  a la izquierda; los fogones, la freidora y la nevera a la derecha; el horno, suelto en la fila de abajo. Se abren la nevera, el horno, la
  estantería y la isla. Prueba: `--tiendas-fijas --tipo restaurante` y `--edificio centro --rodear-muebles --tipo restaurante --uso cocina`.
- **La joyería, rehaciéndose por dentro** (29 nov, el dueño): con la misma distribución y tamaño que las demás (50 × 30): arriba, el aseo
  (7 × 12), la trastienda (17 × 12) y la cámara acorazada (20 × 12, con su puerta blindada en medio, en las casillas 37-38 como la de la
  rebotica de la farmacia; `joyeria.gd` no cambia: todo va por la sala y su puerta); abajo, la sala de venta (46 × 13). El plano de antes
  (34 × 30) está en git. El aseo, como el de la ropa y la farmacia (suelo, pared, muebles, puerta metálica, sin toalla ni balda; `"destrozada"`
  ["bano"]). La sala de venta, la trastienda y la cámara, de momento con los muebles de antes repartidos por el sitio nuevo, hasta que
  lleguen sus suelos, paredes y muebles de GPT (la trastienda, no: el 1 dic el dueño decidió dejarle el suelo y la pared de siempre,
  `"trastienda"` en `ESTILO_TIENDA`, y solo se le hicieron los muebles). La prueba `--tiendas-fijas --tipo joyeria` pone la joyería en la planta que mira (antes
  no encontraba la normal). Prueba: `--tiendas-fijas --tipo joyeria` y `--joyeria` (la cámara).
  La salida, con su puerta doble de acero de la fachada: en la normal, vista desde arriba (`puerta-abajo-joyeria.png`, de
  `tools/puerta_abajo_joyeria.py` y `joyeria-arriba` de GPT; `puerta.gd` `ABAJO_JOYERIA`), y en la inversa, de frente (`JOYERIA`, con
  `puerta.tienda`). La sala de venta (29 nov, de fotos de joyerías del dueño): suelo de porcelánico blanco (GPT lo dio en 6 × 6 baldosas:
  96 × 96, una casilla cada una) y pared blanca con rodapié de aluminio, destrozados, tres de cada (`py tools/suelos_joyeria_gpt.py`,
  `venta-joyeria-*`; `MEZCLA_TIENDA` "tienda-joyeria", 4 a 1 y 3 a 1), y `"despejadas"` mientras se rehace. Sus muebles de GPT
  (`py tools/muebles_joyeria_gpt.py`, `joyeria-<nombre>-gpt.webp`): las vitrinas altas (`joyavitrinaalta`, `joyavitrinacollares`, `joyatorre`)
  contra la pared de arriba con el mismo hueco entre todo en cada trozo (desde el 1 dic, iguales pero distintas, para
  que no se repitan en la misma pared: `joyavitrinaalta2` a `6`, `joyavitrinacollares2` y `3`, `joyatorre2` a `4`, al tamaño justo de la
  primera de su tipo, `MISMO_TAMANO` en `muebles_joyeria_gpt.py`), la baja en isla (`joyavitrinabaja`, dos filas de tres a cada lado
  del paso de la entrada, sin las de en medio y con casilla y tres cuartos entre ellas y dos entre las filas; desde el 1 dic, doce iguales
  pero distintas, `joyavitrinabaja1` a `12`, de `joyeria-vitrina-baja-<n>-gpt.webp`, una para cada sitio), el mostrador (`joyamostrador`, en medio, y `joyamostradordentro`, desde el dependiente, en la inversa, abajo entre
  las puertas) y, colgadas entre las vitrinas, las hornacinas iluminadas y los cuadros (`PANELES_TIENDA` "joyeria"). En la inversa (1 dic), en la pared de la entrada, a cada lado de la
  puerta: torre, vitrina alta, cuadro, vitrina alta y torre, con el mismo hueco entre todo, la pared y la puerta. Se abren el mostrador y
  las altas (`MUEBLES_CON_PIEZA`). La alfombra persa (`mueble-joyaalfombra.png`, a la mitad: `mapa.gd` `ALFOMBRA_JOYERIA`, en `dibujar_fondo`) va en el suelo en
  medio, delante del mostrador por el lado de los clientes (debajo en la normal, encima en la inversa: `apt.lado`).
  La cámara acorazada (30 nov, de fotos de cámaras de bancos del dueño): suelo de losas de hormigón pulido gris claro (4 × 4 losas de dos casillas,
  128 × 128) y, de pared, bloques grandes de hormigón gris oscuro a soga (8 filas de 4; 1 dic, de otra foto suya), destrozados, tres de cada (la misma
  herramienta, `acorazada-joyeria-*`; `MEZCLA_TIENDA` "acorazada-joyeria"), y `"despejadas"` mientras se rehace. Sus muebles, de GPT
  con `muebles_joyeria_gpt.py`: las estanterías de lingotes (`joyalingotes`, medio saqueada, `joyalingotesvacia` y, desde el 1 dic,
  `joyalingotes2` a `6`, iguales pero distintas: oro y plata, monedas, cofres, billetes y una balda doblada; a 96 × 136, como la
  primera): en la normal, seis seguidas en la pared de arriba, todas distintas; en la inversa, donde la puerta da a esa pared, dos
  en las puntas y dos a los lados de la puerta. Los bajos (1 dic): los bloques de cajas de seguridad en isla
  (`joyabloque` y `joyabloque1` a `7`, iguales pero distintos: los ocho de la cámara, cada uno en un sitio, repartidos de otra manera en
  la inversa), de dos en dos a cada lado, juntos y pegados a las paredes, en dos filas con sitio para pasar, y los palés de
  lingotes (`joyapale1` a `4`, iguales pero distintos: uno en cada sitio) abajo, juntos, dos en cada esquina (en la normal, a 9 casillas: más abajo los tapan los muebles altos de la
  sala de venta, que se dibujan por encima); sin cajas arrancadas (en medio cortaban el paso); el pasillo del centro, libre
  hasta la vitrina del premio, que sale al fondo y en medio (1 dic; `joyeria.gd`, `poner_premio`: en la normal, delante de las
  estanterías; en la inversa, junto a la pared de abajo). Se abren las estanterías y los bloques.
  La puerta blindada (30 nov, de una foto de una puerta acorazada del dueño): la hoja de GPT (`joyeria-puerta-camara-gpt.webp`, de acero
  antracita con sus bisagras a la izquierda, el volante, el teclado y el tirador), reducida con `py tools/puerta_camara_joyeria.py` a
  `puerta-camara-joyeria.png` (28 × 43, del tamaño de las demás hojas); la pinta `puerta_bano.gd` (`acero_de_frente`) y al abrirse gira
  sobre sus bisagras como las demás, pero como un bloque de acero de 16 de grueso (`acero_abierta`): detrás de la hoja girada, su cara
  de arriba y su canto, con la franja de acero del canto de GPT (`joyeria-puerta-camara-canto-gpt.webp`, en `puerta-camara-joyeria-canto.png`,
  8 × 43, sin los cierres que salían de ella), y los cinco cierres metidos en el canto, vistos de punta (redondos, los pinta el juego). Foto a medio abrir:
  `captura-joyeria-media.png` (`--joyeria`). (Antes se probó una plancha cuadrada con puerta redonda en un hueco de 3
  casillas: no casaba con las demás puertas.)
  **La rueda de combinación** (1 dic, el dueño; antes, la llave dorada que soltaba el guardia, quitada: el guardia solo suelta la
  maestra). Al arrimarse a la puerta por el lado de la tienda (`joyeria.gd`, `mirar_lector`, a `DELANTE`), sale en la pantalla
  `ui/rueda_caja.gd` (`RuedaCaja`), en el lado contrario al de Johnny, y el juego sigue: Johnny quieto y sin disparar (`sin_mandos`)
  mientras está con ella. Va del 0 al 99; izquierda y derecha (teclas, flechas, stick) la giran (un toque, un número; mantenida, cada vez
  más deprisa), y en el móvil y con el ratón se gira arrastrando alrededor (`Tactil.tapa`: los toques sobre la rueda no llegan al
  joystick). Tic en cada número (`Sonido`: `rueda_tic`); el número bueno, solo llegando por el lado que toca (derecha, izquierda,
  derecha: `SENTIDOS`, con su flecha), da un clic grave (`rueda_clic`) y un temblor, y desde ahí hay `MARGEN` segundos para pulsar usar
  (o esquivar, el A del mando) o tocar la rueda: 0,8 en la planta 1, 0,6 en la 2 y 0,4 de la 3 en adelante. Acierto: una de las tres
  lucecitas; fallo (otro número, el otro lado o tarde): golpe seco (`rueda_fallo`) y una de las tres oportunidades (`OPORTUNIDADES`); al
  tercero, la alarma de siempre. Con los tres números, la puerta se abre con su clac, sin alarma. Arriba, abajo o atacar sacan de la
  rueda; para que vuelva a salir hay que apartarse y volver. Se guarda en `planta.joyeria`: `combinacion` (tres números al azar, cada uno
  lejos del anterior: `combinacion()`), `fijados`, `fallos` y `rueda` (dónde se dejó). La primera vez, el tutorial «La rueda de la
  cámara» (`tutoriales.gd`, `rueda`). El dibujo, de GPT (de una foto del dueño, `assets/sources/rueda-caja-gpt.png`), partido en el aro
  quieto (`assets/ui/rueda-aro.png`) y el dial que gira (`rueda-dial.png`) por el círculo negro del dial, y reducido como los muebles
  con `py tools/rueda_caja_gpt.py`; sin ellos, la rueda se dibuja con código. Pruebas: `--rueda` (en la normal y en la inversa: sale,
  girar, el clic, un acierto, un fallo, salir y volver, abrir y la alarma; fotos `captura-rueda-*.png`) y `--joyeria` (la alarma tras
  tres fallos, el premio y el guardia).
  **Los muebles de la trastienda** (1 dic, el dueño; de GPT, con los de los almacenes de la electrónica y la farmacia de referencia,
  `joyeria-<pieza>-almacen-<n>-gpt.webp`, reducidos con `py tools/muebles_joyeria_gpt.py`), colocados como el almacén de la electrónica
  (`Catalogo.SALAS` "trastienda-joyeria", normal e inversa): las estanterías metálicas con joyas (`joyabalda1` a `4`: joyeros y cajas
  de relojes, bandejas de anillos y collares, cajitas de regalo y bolsitas, y la saqueada; con los huecos entre baldas transparentes,
  `CON_HUECOS`, y en la saqueada también los casi negros, `HUECO_OSCURO`), en los sitios de las cajas, palés (`joyapalet1` a `3`: con
  film rajado, con cofres y medio saqueado) y montones de cajas (`joyacajas1` a `3`) alternados, y la carretilla azul con una caja fuerte
  pequeña (`joyacarretilla`). Las estanterías, los palés y las cajas se abren (`MUEBLES_CON_PIEZA`). Prueba: `--tiendas-fijas --tipo joyeria`.
  **Terminada** (1 dic, el dueño): ya no va `"despejadas"`; la sala de venta y la cámara salen sucias y con sangre como las demás
  tiendas, y la trastienda también (`"destrozada"`, con su suelo y su pared de siempre: no está en `MEZCLA_TIENDA`).
- **La puerta de la ferretería** (17 nov, el dueño): de cristal, de una sola hoja (de GPT, `assets/sources/centro/puerta-ferreteria-gpt.webp`), con un
  cartel «OPEN» verde colgado por detrás del cristal (`cartel-open-gpt.webp`). `muebles_gpt.py puerta_ferreteria cartel_open` las reduce y
  `tools/puerta_ferreteria.py` las junta (cristal liso, cartel y, encima, los reflejos) en `puerta-ferreteria.png`, 30x43; la pinta `puerta.gd`
  (`FERRETERIA`) en la pared de arriba de la galería para la tienda `ferreteria`. De momento fija (no se abre sola). Prueba: `--puerta-super ferreteria`
  (si no sale en las 4 plantas de siempre, prueba otras semillas).
- **Los escaparates de la ferretería** (17 nov, el dueño): el escaparate vacío de la farmacia (`escaparate_farmacia.py ferreteria` saca
  `escaparate-ferreteria-fondo/cristal.png`), con la verja por delante de todo (`verja-escaparate.png`, de GPT, `muebles_gpt.py verja`). A la
  izquierda de la puerta, un panel de herramientas colgadas (dibujo fijo, `panel-herramientas.png`, `muebles_gpt.py panel_herramientas`);
  a la derecha, un neón de llave, destornillador y martillo (`neones_galeria.py ferreteria-herramientas`), sin verja (no se apreciaba). Capas, de abajo arriba: fondo,
  herramientas, reflejos del cristal y verja (`mapa.ESCAPARATES_NEON`; un color transparente = dibujo fijo, sin parpadeo).
- **El letrero de la ferretería** (17 nov, el dueño): «HARDWARE» en tubos de neón azul claro, de GPT
  (`assets/sources/centro/letrero-ferreteria-gpt.webp`, solo las letras), en inglés como los demás. `py tools/neones_galeria.py letrero-ferreteria`
  (sale `letrero-ferreteria.png`, 91x18, y el apagado) y `py tools/letrero_halo.py ferreteria`; en `neon.gd` (`LETREROS`, `CHISPAS_EN`: las chispas
  saltan de la esquina de abajo de la última E). Prueba: `--puerta-super ferreteria`.
- **El aseo y el almacén de la ferretería** (20 nov, el dueño): iguales que los de la tienda de ropa. La tienda, de 50 × 30 como la de ropa: arriba,
  el aseo (7 × 12), el almacén (17 × 12, con sus puertas en los mismos sitios que en la ropa) y el taller (20 × 12, con su puerta en medio), pared con pared
  (sin el trozo de sala de venta que subía entre el almacén y el taller); abajo, la sala de venta (46 × 13). La sala de venta y el
  taller, sin muebles de momento (`tienda-ferreteria` y `taller-ferreteria` vacíos). Su suelo y pared destrozados
  (`ESTILO_TIENDA`/`MEZCLA_TIENDA` "bano-ferreteria" y "almacen-ferreteria"), la suciedad y la sangre (`Tienda.TIPOS`
  "destrozada": ["bano", "almacen"]; el resto de la tienda sigue con sus restos de siempre y el suelo gris), sus muebles (los de
  `bano-ropa` y `almacen-ropa`), sus puertas metálicas y sin toalla ni balda. El plano de antes, `ferreteria-antigua`, para
  Marketing. Prueba: `--tiendas-fijas --tipo ferreteria` y `--rodear-muebles --tipo ferreteria`. El mostrador de cobro (24 nov, el
  dueño; GPT, desde una foto suya, a escala 1 y pixelado como los muebles de la ropa): el mismo por los dos lados, `ferremostrador`
  desde el del cliente (la tienda normal) y `ferremostrador2` desde el del dependiente (la inversa, que se entra por arriba), de
  `mostrador-ferreteria-gpt.webp` y `mostrador-ferreteria-dentro-gpt.webp` con `py tools/muebles_ferreteria_gpt.py`; centrado
  delante de la puerta del almacén, lo más cerca que deja pasar a Johnny entre los dos (`tienda-ferreteria` en `catalogo.gd`; en la
  inversa, la pared de abajo tapa sus últimas filas: el paso, el que se ve por encima de ella). Y tres palés de sacos de cemento (24 nov, el dueño; GPT, la misma herramienta):
  `ferrepale1` lleno, `ferrepale2` a medio gastar y `ferrepale3` con el plástico roto (`pale-cemento-gpt.webp`, `-cemento2-`,
  `-cemento3-`), seguidos en la mitad derecha de la sala de venta. Y dos montones de latas de pintura (24 nov, el dueño; GPT, la
  misma herramienta, con las latas del mismo tamaño en los dos): `ferrelatas1`, alto, y `ferrelatas2`, bajo y ancho
  (`latas-pintura-gpt.webp` y `latas-pintura2-gpt.webp`), juntos en la mitad izquierda (en la normal, algo más arriba que los palés). Y una
  transpaleta naranja de lado (`ferretranspaleta`, `transpaleta-gpt.webp`; la herramienta quita sus huecos cerrados de negro puro,
  `CON_HUECOS`: el asa y la rendija entre las horquillas), a la derecha de los palés, con las horquillas hacia ellos. Y una
  escalera de tijera de aluminio en diagonal (`ferreescalera`, `escalera-gpt.webp`; también con sus huecos quitados y, como es de
  barras finas, con el doble de detalle, `FINOS`), a la izquierda de las latas. Y una carretilla de obra roja en diagonal
  (`ferrecarretilla`, `carretilla-gpt.webp`; con sus huecos quitados y con el doble de detalle, como la escalera), delante de los
  palés, con paso entre medias. Y dos góndolas de panel perforado, el mismo mueble con distinto género (`ferregondola1`, de
  tornillería, y `ferregondola2`, de cerrajería y herramienta pequeña; `gondola-tornillos-gpt.webp` y `-tornillos2-`, con el doble
  de detalle), juntas abajo a la izquierda. En la inversa, que tiene menos suelo a la vista (la pared de abajo tapa sus últimas filas),
  van en dos filas: arriba las latas, la escalera, los palés y la transpaleta, y abajo, a la altura del mostrador, las góndolas y la carretilla. Los paneles de la
  pared de la sala de venta (23 nov, el dueño): ocho, todos distintos, a escala 1 (136x86), del rodapié a la moldura; dónde va cada uno,
  en `mapa.gd` (`PANELES_TIENDA`: con la puerta abajo, 3 + 3 + 2 entre las puertas del almacén y del taller, y con la puerta
  arriba, 4 + 4 a los lados de la entrada; desde el 24 nov, en cada trozo, el mismo espacio entre los paneles que entre ellos y las
  puertas o las esquinas, y un azul y un gris alternos; no se harán más) y se pintan en la cara del muro (`paneles_de_pared`, con
  "mitad" en `cara_pared.gd`). Cada panel, un panel
  perforado vacío de GPT con una herramienta de GPT colgada varias veces (ganchos, sombra, etiqueta naranja, huecos vacíos, alguna
  torcida y sangre por encima), montado a tamaño de GPT y reducido mezclando colores: `py tools/paneles_ferreteria.py [nombre]` (en su
  lista `PANELES`, cada uno con sus `huecos` y su `sangre`) saca `panel-<nombre>.png`. Hechos: `martillos` (panel gris,
  `panel-vacio-gpt.webp`, y `martillo-gpt.webp`, con la cabeza oscurecida para que destaque) y `alicates` (panel azul con tres tiros,
  `panel-vacio-azul-gpt.webp`, recortado por el marco, y `alicates-gpt.webp`, de un gancho entre los mangos), juntos en medio de la
  pared, `llaves` (el segundo panel azul, `panel-vacio-azul2-gpt.webp`, recortado por el marco, y `llave-inglesa-gpt.webp`, con su cromado,
  boca abajo, de un gancho metido en el agujero del mango), en el trozo de la derecha, y `taladros` (panel gris con remaches,
  `panel-vacio-remaches-gpt.webp`, y `taladro-gpt.webp`, de lado, con el cuerpo en dos ganchos: `apoyo`), en el de la izquierda. Y `cinta` (panel gris con cinta americana,
  `panel-vacio-cinta-gpt.webp`, y un rollo de cinta aislante blanco de GPT, `cinta-aislante-gpt.webp`, teñido de los colores de
  siempre, `COLORES_CINTA` y `colores`; de un gancho metido por el agujero, que se ve a través), entre los dos azules. Y `serruchos` (el tercer panel azul, el del marco negro,
  `panel-vacio-azul3-gpt.webp`, y `serrucho-gpt.webp`, que viene en horizontal y se pone de pie, `girar`; de un gancho metido por el
  hueco del mango, `colgar` "hueco"), junto al de taladros. Y `radiales` (el gris del marco de aluminio,
  `panel-vacio-aluminio-gpt.webp`, y `radial-gpt.webp`, vista desde arriba, tumbada, con el cuerpo en dos ganchos: `colgar` "cuerpo" y
  `apoyos`), el último de la derecha. Y `destornilladores` (el cuarto azul, el del marco metalizado,
  `panel-vacio-azul4-gpt.webp`, y `destornillador-gpt.webp`, de pie, de dos largos, del agujero del remate del mango: `colgar`
  "hueco"), el primero de la izquierda. (El de llaves inglesas, de GPT entero, se borró: está en git.)
  El taller, destrozado: baldosa de barro roja y pared de hormigón blanca, tres de cada (de GPT, desde una foto del dueño;
  `py tools/taller_ferreteria_gpt.py`: las baldosas, cada una por dentro y las juntas aparte, de un píxel) que se mezclan a trozos
  (`MEZCLA_TIENDA` "taller-ferreteria") (24 nov, el dueño: dos cargas tapadas con lona de GPT, `ferrelona1`, un palé de bloques, y `ferrelona2`, tablones y barras;
  `lona-bloques-gpt.webp` y `lona-tablones-gpt.webp`, con `py tools/muebles_ferreteria_gpt.py`; contra la pared de enfrente de la puerta,
  `taller-ferreteria` en `catalogo.gd`; y luego un banco de trabajo, un carro de herramientas, una hormigonera, unos bidones y una
  estantería, `ferrebanco`, `ferrecarro`, `ferrehormigonera`, `ferrebidones` y `ferreestanteria`: en la inversa, los altos en la
  pared de la puerta, para que se vean de frente; libre siempre el paso de la puerta al fondo). En el almacén (`almacen-ferreteria`, el mismo que el de la ropa), los
  montones de cajas son de ferretería (24 nov, GPT, `cajas-ferreteria-gpt.webp` a `cajas-ferreteria5-gpt.webp`, la misma herramienta):
  `ferrecajas1` a `ferrecajas5` (taladros, tornillería, pintura, azulejos y fontanería), en los sitios de los de ropa; y las estanterías, `ferrebalda1` a `ferrebalda4` (`estanteria-almacen-ferreteria-gpt.webp` a `-ferreteria4-gpt.webp`: metal
  oxidado con herramientas y cable, fontanería y jardín, electricidad, y una saqueada con una balda caída; del ancho de las de ropa,
  88, con los huecos entre baldas vacíos, y alternadas para que no haya dos iguales juntas). La carretilla de mano, también
  de ferretería: `ferrecarretillamano` (`carretilla-almacen-ferreteria-gpt.webp`, amarilla, con un saco de cemento y una caja; con el
  doble de detalle y el hueco del asa vacío). En la sala de venta, además (24 nov), un expositor de herramientas de jardín, una
  cesta de ofertas y un palé de rollos de malla y alambre (`ferrejardin`, `ferrecesta`, `ferremalla`; `expositor-jardin-gpt.webp`,
  `cesta-ofertas-gpt.webp`, `pale-malla-gpt.webp`; con el doble de detalle; el expositor, con los huecos entre los mangos vacíos),
  en el centro, a los lados del paso de la puerta. La puerta del taller a la sala de venta (24 nov, el dueño), la misma que la del almacén
  (`TRASTERO_METALIZADA`, `mapa.poner_hojas`). Y la salida de la inversa, vista desde dentro (en la pared de arriba), la misma puerta de cristal
  que se ve desde la galería pero con el cartel rojo de «CERRADO» (`puerta-ferreteria-cerrado.png`: `cartel-cerrado-gpt.webp`,
  `py tools/muebles_gpt.py cartel_cerrado && py tools/puerta_ferreteria.py ferreteria-cerrado`; `puerta.gd`, `FERRETERIA_CERRADO`,
  con `puerta.tienda`; a 24 píxeles de ancho las siete letras no se leen: se ve un cartel rojo con letras blancas). Y la sala de venta, igual: hormigón pulido gris y pared blanca con rodapié de chapa (la
  misma herramienta; igualados solo de luz, que la pintura amarilla dejaba un halo azul; los de la pintura, los que menos salen). Del 20 al 23 nov la pared fue toda de paneles perforados de chapa gris oscura;
  ahora vuelve a ser la blanca, con un panel de herramientas en cada hueco (abajo).
  Mientras se rehízo (hasta el 24 nov, cuando el dueño la dio por terminada), `Tienda.TIPOS` "despejadas" (`mapa.despejada`): sin nada por el
  suelo (restos, charcos ni la capa de suciedad) de la sala de venta y del taller, ni en las paredes de la sala de venta, del almacén y del
  taller. Ya no lo lleva: sale sucia y con sangre como las demás (`despejada` sigue, para la próxima tienda que se rehaga).
- **La puerta de la tienda de electrónica** (17 nov, el dueño): la misma puerta de cristal de la ferretería, algo más pequeña (28x43 → 28x40, con
  su cartel «OPEN» pequeño: `muebles_gpt.py puerta_electronica cartel_open_pequeno` y `puerta_ferreteria.py electronica`), dentro de un marco de
  neón rosa y cian abierto por abajo (de GPT, `assets/sources/centro/marco-electronica-gpt.webp`; `neones_galeria.py electronica-marco`, 44x47, con
  un ancho fijo `ANCHOS`). `puerta.gd` lo pone de hijo (`NEON_MARCO`, `neon_galeria.gd`): falla de vez en cuando, sin halo. Fija, no se abre sola.
- **Los escaparates de la tienda de electrónica** (17 nov, el dueño): como los de la farmacia (`escaparate_farmacia.py electronica`, el mismo marco
  vacío), con un neón de GPT dentro, detrás del cristal: el ordenador rosa a la izquierda y el mando de consola (azul lavanda, con el anillo verde, la
  barra amarilla y la cruceta rosa) a la derecha. `neones_galeria.py electronica-ordenador electronica-mando`; `mapa.ESCAPARATES_NEON`.
- **El letrero de la tienda de electrónica** (17 nov, el dueño): «ELECTRONICS» en tubos de neón rosa de un solo trazo, con una línea azul debajo (de GPT,
  `assets/sources/centro/letrero-electronica-gpt.webp`), en inglés como los demás. `py tools/neones_galeria.py letrero-electronica` (97x19, y el apagado) y
  `py tools/letrero_halo.py electronica`; `neon.gd` (`LETREROS`, `CHISPAS_EN`: las chispas saltan de la punta derecha de la línea azul).
- **La puerta del restaurante** (17 nov, el dueño): doble, de cristal sin marco, con pinzas de acero en las esquinas y dos barras largas en el medio (de GPT,
  `assets/sources/centro/puerta-restaurante-gpt.webp`; `muebles_gpt.py puerta_restaurante`, 36x43; `puerta.gd`, `RESTAURANTE`). Fija, no se abre sola. La tienda de ropa lleva la misma (17 nov, el dueño).
- **Los escaparates del restaurante** (17 nov, el dueño): el marco vacío de la farmacia (`escaparate_farmacia.py restaurante`) con un neón de GPT dentro, detrás
  del cristal: una hamburguesa (pan amarillo, lechuga verde, carne roja) a la izquierda y un trozo de pizza a la derecha (`neones_galeria.py
  restaurante-hamburguesa restaurante-pizza`; `mapa.ESCAPARATES_NEON`).
- **El letrero del restaurante** (17 nov, el dueño): «RESTAURANT» en tubos de neón rosa de un solo trazo, con una línea azul arriba y otra abajo (de GPT,
  `assets/sources/centro/letrero-restaurante-gpt.webp`), en inglés como los demás. `py tools/neones_galeria.py letrero-restaurante` (86x20, y el apagado) y
  `py tools/letrero_halo.py restaurante`; `neon.gd` (`LETREROS`, `CHISPAS_EN`: las chispas saltan de la punta derecha de la línea de abajo).
- **Los escaparates de la tienda de ropa** (17 nov, el dueño): el marco vacío de la farmacia (`escaparate_farmacia.py ropa`) con un neón de GPT dentro, detrás
  del cristal: las compras (bolsa, caja, bolso y zapato de tacón) a la izquierda y la etiqueta «SALE» inclinada a la derecha (`neones_galeria.py ropa-compras
  ropa-sale`; `mapa.ESCAPARATES_NEON`). Sustituyen al maniquí con sangre.
- **El letrero de la tienda de ropa** (17 nov, el dueño): «Fashion» (F mayúscula) en tubos de neón azul-cian de un solo trazo, con una línea rosa debajo (de GPT,
  `assets/sources/centro/letrero-ropa-gpt.webp`), en inglés como los demás. `py tools/neones_galeria.py letrero-ropa` (66x21, y el apagado) y
  `py tools/letrero_halo.py ropa`; `neon.gd` (`LETREROS`, `CHISPAS_EN`: las chispas saltan de la punta derecha de la línea rosa).
- **La puerta de la joyería** (17 nov, el dueño): doble, de acero inoxidable pulido, con una ventana alta de cristal en cada hoja, dos barras largas en el medio, el
  cilindro de la cerradura y la caja del cierrapuertas arriba (de GPT, `assets/sources/centro/puerta-joyeria-gpt.webp`; `muebles_gpt.py puerta_joyeria`, 34x43;
  `puerta.gd`, `JOYERIA`). Fija. Para probarla, `--puerta-super joyeria` le pone la joyería a la planta (no la sortea nadie: `Planta.joyeria_planta`).
- **Los escaparates de la joyería** (17 nov, el dueño): el marco vacío de la farmacia (`escaparate_farmacia.py joyeria`) con un neón de GPT dentro, detrás del
  cristal: el diamante en neón blanco a la izquierda y los lingotes en amarillo dorado a la derecha (`neones_galeria.py joyeria-diamante joyeria-lingotes`;
  `mapa.ESCAPARATES_NEON`). GPT hizo los lingotes en blanco: `neones_galeria.py` los pinta de dorado (`RECOLOREAR`: el color del borde del tubo y el de su
  centro), así que otro neón que salga del color equivocado se puede arreglar igual, sin pedirlo otra vez.
- **El letrero de la joyería** (17 nov, el dueño): «JEWELRY» en tubos de neón amarillo dorado de un solo trazo (de GPT,
  `assets/sources/centro/letrero-joyeria-gpt.webp`), en inglés como los demás. `py tools/neones_galeria.py letrero-joyeria` (94x19, y el apagado) y
  `py tools/letrero_halo.py joyeria`; `neon.gd` (`LETREROS`, `CHISPAS_EN`: las chispas saltan del pie de la pata de la R).
- **Las placas de los pisos, rotas:** `placas_rotas.py` hace las hojas `placa-rota-pared.png` (torcidas en su sitio, las de la pared de
  arriba) y `placa-rota-suelo.png` (arrancadas y tiradas, las de la de abajo), con las letras A, B, C y D, píxel a píxel; las pinta `puerta.gd`.
- **La puerta de la sala de mantenimiento en el pasillo y su cartel:** `puerta_servicio.py` dibuja píxel a píxel la puerta de acero
  (`puerta-servicio.png`, 36 × 43; antes, la de PixelLab, gris claro y lisa): acero apagado con grano, mugre que sube del suelo, la chapa
  de las patadas arañada, la mancha de las manos en la manilla, polvo en la rejilla y algo de óxido. `cartel_mantenimiento.py` reduce la
  imagen de GPT del cartel «SALA DE MANTENIMIENTO» (`assets/sources/cartel-mantenimiento-gpt.webp`, chapa esmaltada azul como el de
  TRASTEROS) mezclando colores (`pasar` de `muebles_gpt.py`): la placa sin letras (`cartel-mantenimiento-liso.png`, 64 × 15) y, aparte, la
  de GPT con sus letras (`cartel-mantenimiento.png`, ya sin usar). `puerta.gd` (`cartel_mantenimiento`) la pone a la derecha de la puerta
  (donde iba la placa de la llave inglesa, que ya no está), del tamaño del de TRASTEROS: estirada por en medio con lo que mida
  «MANTENIMIENTO» ya traducido, en una línea y con la letra a 16. Los apliques del pasillo no se ponen encima (`planta.gd`). Prueba:
  `--captura --cartel-sala`.
- **El pasillo de los Apartamentos, decorado (M95, 13 nov):** `pasillo_gpt.py` reduce «como los muebles» las imágenes de GPT de
  `assets/sources/pasillo/` (la manguera de incendios, el extintor y ocho cuadros: `manguera.png`, `extintor.png`, `cuadro-*.png`)
  y alarga la alfombra hasta lo que mide el pasillo (sus dos puntas y, en medio, un medallón repetido, antes de reducir:
  776 × 36) y luego la ensucia (M108, `ensuciar`, con semilla fija: sale siempre igual): camino pisado más gris y oscuro por
  el centro, manchones desteñidos, cercos de mugre, manchas de café, grasa y sangre vieja, calvas, polvo y migas (más por los
  bordes largos), algún mordisco en los bordes y las puntas deshilachadas, con flecos de 1 a 3 píxeles (por eso
  `alfombra-baja.png` mide 782 × 36). Lo sucio va tramado a puntitos, como en pixel art. Solo la alfombra:
  `py tools/pasillo_gpt.py alfombra`. `planta.gd` (`colgados`, `CUADROS`) cuelga en la pared de arriba cuadros distintos en cada
  planta (cinco; en la baja, cuatro), en los huecos entre puertas, apliques, macetas y carteles (a la derecha del todo no, por el
  cartel EXIT); en la planta baja, además, la manguera y el extintor junto al portal; en todas, otro extintor justo debajo del
  cartel EXIT de la salida de incendios (M94); y en todas las plantas (M99), la alfombra
  larga por el centro del suelo (`alfombra`). Los pinta `mapa.gd` (`poner_colgados`, con su sombra en la pared, y `dibujar_fondo`). Prueba: `--captura --pasillo-baja`.
- **Los baños de los pisos, con toallas (M96, 13 nov):** tres imágenes de GPT reducidas con `muebles_gpt.py` (`toallero.png`,
  la toalla gris en su barra negra; `toalla-gancho.png`, la blanca colgada de un gancho; `balda-bano.png`, la balda blanca con
  toallas). `planta.gd` (`colgados_bano`, con su propio dado) pone en la pared de arriba de cada baño una de las dos toallas al
  lado de la ducha y la balda en medio del hueco más ancho que quede, sin tapar el armarito, las puertas ni los muebles. Las
  pinta `mapa.gd` (`poner_caras`) como adornos de la cara del muro, con su sombra, así que se oscurecen con la niebla de
  la habitación. Prueba: `--captura --piso`.
- **Las manchas de sangre del pasillo de dentro de los pisos (L36, 13 nov):** el suelo de ese pasillo traía dos manchas pintadas
  que, al repetirse el trozo, salían iguales por todas partes; `dormitorios.py` las tapa (`tapar`: un rectángulo de tablas de las
  mismas filas, corrido a un lado) antes de reducir. Ahora van sueltas: `manchas_gpt.py` saca doce distintas, rojas y líquidas, de
  dos imágenes de GPT con fondo blanco (`assets/sources/pasillo/manchas-sangre-a-gpt.webp` y `-b-gpt.webp`: el blanco pasa a
  transparencia, para que los bordes finos dejen ver el suelo) y las reduce «como los muebles» (`sangre-suelo-1.png` ... `-12.png`).
  `mapa.gd` (`manchas_del_pasillo`) pone de 6 a 8 distintas en cada pasillo de piso, en casillas al azar separadas, giradas y
  volteadas, y solo donde caben enteras sobre su suelo (no encima de un tabique); se pintan con los restos. Cada una lleva
  alrededor salpicones de gotas lanzadas hacia fuera, en cuadraditos como los de los tiros (`salpicar_mancha`, `salpicones`).
  Prueba: `--captura --piso` (`captura-piso-<lado>-pasillo.png`).
- **Las traducciones:** `traducciones.py` recoge los textos del código, pone al día los `locale/*.po` y avisa de lo que falta
  o está mal (`py tools/traducciones.py`; antes de cada commit que toque textos). Ver `docs/IDIOMAS.md`.
- **La letra del juego:** `arreglar_tildes_fuente.py` pone bien las tildes (á é í ó ú y mayúsculas), el punto de la í y los ¿ ¡ de
  `assets/fuentes/zombie-scape-ui.ttf` (ver `docs/IDIOMAS.md`, «Las tildes de la letra del juego»); después, `--headless --path . --import`.
- **La sala de mantenimiento, sin sangre:** `sala_sin_sangre.py` ya solo limpia la mancha del marco de las puertas de dentro
  (`puerta-bano`). Los suelos, las paredes y los muebles de la sala ya no salen de ahí: son nuevos y limpios (de GPT o dibujados).
- **El vestuario de la sala de mantenimiento:** `vestuario_azulejo.py` dibuja su pared de azulejo blanco (`pared-vestuario`, 480x48,
  azulejos de 8) y su suelo de baldosa beis (`suelo-vestuario`, 128x128, baldosas de 16), como la foto del dueño: una cuadrícula
  limpia con algo de diferencia entre piezas y grano dentro de cada una.
- **El despacho de la sala de mantenimiento:** `despacho_ladrillo.py` saca su pared de ladrillo rojo visto (`pared-despacho`, 468x48) y
  su suelo de tarima envejecida (`suelo-despacho`, 128x128) de dos imágenes de GPT (`assets/sources/despacho-*-gpt.webp`). La pared no
  se reduce sin más: mide cada ladrillo de la imagen y lo vuelve a dibujar limpio (3 píxeles de ladrillo y 1 de junta).
- **El taller de la sala de mantenimiento:** `taller_vinilo.py` saca su suelo de vinilo gris con motitas (`suelo-taller`, 128x128) y
  su pared blanca con el zócalo del mismo vinilo (`pared-taller`) de dos imágenes de GPT (`assets/sources/taller-*-gpt.webp`).
  El baúl (`baul.png`, 42x23, también el de la sala de pruebas), un arcón de plástico negro: `baul_plastico.py` lo pasa a mano píxel a
  píxel copiando el dibujo de GPT (`assets/sources/baul-plastico-gpt.webp`; reducido sin más se emborronaba). Ocupa 78x36 en el suelo.
  El banco de trabajo (`banco-trabajo.png`, 48x58, acero gris con el tablero perforado naranja) y la estantería de entre los
  dos (`mueble-canshelf.png`, 40x68, acero galvanizado con cajas): `muebles_gpt.py` los saca de sus imágenes de GPT
  (`assets/sources/banco-trabajo-gpt.webp` y `estanteria-metal-gpt.webp`, en pixel art sobre negro puro) reduciéndolas
  mezclando colores, como las tuberías, para que conserven las sombras y el volumen. La estantería no pasa por
  `importar.py` (si se reimporta `mantenimiento/estanteria-botes.png`, la pisa). Para otro mueble de GPT, se añade a su lista.
  También sale así la mesa del ordenador del despacho (`mesa-ordenador.png`, 48x49, de nogal con el monitor y la torre beige de
  los 90; de `assets/sources/mesa-ordenador-gpt.webp`): el resplandor azul de la pantalla lo sigue poniendo `ordenador.gd`.
  `ordenador_mantenimiento.py` (la de PixelLab de antes) ya no se usa: si se pasa, la pisa.
  Y el corcho colgado en la pared del despacho, a la izquierda de la mesa (`corcho.png`, 44x29, sin marco, con papeles crema y
  chinchetas doradas; de `assets/sources/corcho-gpt.webp`): `mapa.gd` lo cuelga por su borde de abajo. `guias_mantenimiento.py
  corcho` (el de antes) ya no se usa: si se pasa, lo pisa.
  Y la papelera del despacho, a la derecha de la mesa (el `wastebasket` del catálogo, `mueble-wastebasket.png`, 14x21, de
  rejilla gris oscura con papeles blancos; de `assets/sources/papelera-gpt.webp`): ocupa 28x22 en el suelo. No pasa por
  `importar.py` (si se reimporta `despacho/papelera.png`, la pisa).
  Y la ducha del vestuario, que también sale en los dos baños de los pisos (el `showertray` del catálogo,
  `mueble-showertray.png`, 36x66, mampara de cristal azulado de frente con perfiles de aluminio sobre su plato blanco; de
  `assets/sources/ducha-gpt.webp`): ocupa 72x44 en el suelo (antes 72x64, para que el plato quede pegado a la pared), lo de más sube por la pared. No pasa por
  `importar.py` (si se reimporta `vestuario/plato-ducha.png`, la pisa).
  Y el lavabo de pie con su espejo, de lado (el `staffsink` del catálogo, `mueble-staffsink-lado.png`, 20x66, para la pared
  de la izquierda; en la de la derecha el juego le da la vuelta; de `assets/sources/lavabo-gpt.webp`): sale en el vestuario y
  en los baños de los pisos. No pasa por `importar.py` (si se reimporta `vestuario/lavabo-espejo-lado.png`, lo pisa).
  Y el váter, de lado (el `stafftoilet` del catálogo, `mueble-stafftoilet-lado.png`, 26x37, la cisterna en la pared de la
  izquierda y la tapa levantada; de `assets/sources/vater-gpt.webp`): igual que el lavabo, en el vestuario y en los baños de
  los pisos. No pasa por `importar.py` (si se reimporta `vestuario/vater-vestuario-lado.png`, lo pisa).
  Y el banco largo del vestuario, suelto en medio (el `lockerbench` del catálogo, `mueble-lockerbench.png`, 64x28, listones de
  haya sobre tubo gris con su zapatero; de `assets/sources/banco-vestuario-gpt.webp`). No pasa por `importar.py` (si se
  reimporta `vestuario/banco-vestuario.png`, lo pisa).
  Y la taquilla de las skins, en el vestuario (`taquilla.png`, 28x56, gris claro con tres puertas azules; de
  `assets/sources/taquilla-gpt.webp`): ocupa lo mismo en el suelo que la de antes y el «!» se pone solo encima. `taquilla.py`
  (la de antes, dibujada a mano) ya no se usa: si se pasa, la pisa.
  En las paredes de los lados del taller, debajo de sus puertas, tuberías (`boilerpipes`, las blancas de la caldera, a la izquierda;
  `firepipes`, las rojas de incendios, a la derecha, donde antes iba el carro de la limpieza): `taller_tuberias.py` las recorta de la
  imagen de GPT (`assets/sources/taller-tuberias-gpt.webp`) como originales de lado, y `importar.py` las pasa a sprite.
  La puerta del despacho al taller, metálica (`PUERTA_BANO.METAL`, la elige `mapa.poner_hojas`): `puerta_metal.py` saca las tres de las
  imágenes de GPT tal cual (`puerta-metal-gpt-2.webp`: la cerrada y la abierta; `puerta-metal-gpt-frente.webp`: la de frente, la que
  gira): les quita el fondo y las reduce; la abierta, metida en la forma de la de madera para que gire igual. Se abre hacia el
  despacho (`al_reves` en `puerta_bano.gd`: todo dado la vuelta alrededor del medio del hueco), no hacia el taller: abierta
  hacia allí se quedaba de pie junto al banco de trabajo y no dejaba usarlo.
  Las salidas de la sala (la de la pared de abajo y, girada, la de la derecha, que da a los trasteros; y la de los trasteros que
  vuelve a ella) llevan esa misma hoja, cerrada: `puerta_abajo_metal.py` la pone tumbada en el hueco de chapa gris de
  `puerta-abajo.png` (`puerta-abajo-metal.png`, que usa `puerta.gd`; el cuarto dibujo de `puerta-abajo.png` ya no se usa).
- **Efectos de pixelfx** (el plugin de efectos pixel art, MIT, `git clone https://github.com/patch-gg/pixelfx`):
  `pixelfx/exportar.mjs` saca un efecto en tres hojas para Godot (detrás del personaje, delante y el brillo, que se suma)
  y `pixelfx/escudo-fuego.js` es la burbuja de fuego del jefe de bomberos (`escudo-fuego-*.png`, en `bombero.gd`):
  `node tools/pixelfx/exportar.mjs <pixelfx> tools/pixelfx/escudo-fuego.js assets/sprites`.
  `pixelfx/reventon-veneno.js` es el reventón del gordo ("acid-splash" pasado a vista desde arriba, `reventon-veneno-*.png`):
  `node tools/pixelfx/exportar.mjs <pixelfx> tools/pixelfx/reventon-veneno.js assets/sprites`.
  `pixelfx/nube-gases.js` es la nube del Flatulento ("poison-cloud" desde arriba, `nube-gases-*.png`), igual.
  `pixelfx/escudo-cristal.js` es lo mismo en azul y más pequeño: la cúpula del científico jefe (`escudo-cristal-*.png`,
  en `cientifico_jefe.gd`; las balas rebotan en su borde igual que en la burbuja del bombero, con `colores_escudo()`).
  `pixelfx/explosion.js` y `exportar_explosion.mjs`: la explosión (`node tools/pixelfx/exportar_explosion.mjs <pixelfx>
  assets/sprites`, y copiar el origen que escribe en `ORIGEN` de `explosion.gd`). `hojas.mjs` pinta las capas que se le
  pidan ("front", y "back" para la explosión).
  `caida.py` monta la hoja del tropiezo de Johnny (`conserje-48-caida`: caer y levantarse de PixelLab, colocados para que
  no den saltos y quede tumbado en el suelo): `py tools/caida.py`. Luego `py tools/caida_skins.py` saca la de cada skin:
  busca en cada dibujo la cabeza de siempre y cuánto está girada, la borra y pega encima la de la skin girada igual
  (`cara.py` no sirve aquí: busca la cabeza derecha). Con `muestra`, `capturas/captura-caida-<skin>.png` para revisarla.
  `pixelfx/fogonazo.js` son los fogonazos ("muzzle-pistol", "muzzle-smg" y "muzzle-shotgun" partidos en llama y humo,
  sin casquillo) y `pixelfx/exportar_fogonazo.mjs` los saca girados y recortados (`fogonazo-<arma>-<parte>*.png`) y
  escribe las medidas para `TIPOS` de `fogonazo.gd`: `node tools/pixelfx/exportar_fogonazo.mjs <pixelfx> assets/sprites`.
  `pixelfx/chispa.js` es la chispa de las balas ("hit-spark" con tallas, colores y apuntando a cualquier lado) y
  `pixelfx/exportar_chispa.mjs` la saca (`chispa-bala*.png` y `chispa-perdigon*.png`) con las medidas para `chispa.gd`:
  `node tools/pixelfx/exportar_chispa.mjs <pixelfx> assets/sprites`. Los dos exportadores con variantes comparten
  `pixelfx/hojas.mjs` (dibujar cada variante, recortar y pegar en las hojas).
  `pixelfx/bocanadas.mjs` hace `bocanadas-fuego.png`, las bocanadas de fuego y de humo de "fire-breath" en 10 tamaños y
  10 edades, para el chorro del lanzallamas del bombero (`node tools/pixelfx/bocanadas.mjs <pixelfx> assets/sprites`).
- **La rata topo del animalario (20 dic):** `rata_topo_referencia.py` (la de GPT, sin bigotes, del verde de los durmientes y con las venas moradas → la referencia de 144 para PixelLab), `rata_topo_limpiar.py` (de `pixellab/` a `animaciones/`: quita motas, y alarga «meterse» y «salir» para que se hunda y asome del todo), `hoja_112.py rata-topo-gpt` (la hoja) y `rata_topo_tierra.py` (el agujero, el surco y el bulto, por código).
- **El cartel del invernadero (22 dic):** `cartel_invernadero.py` (la chapa del cartel del matraz con la flor de la foto del dueño, reducida, como la huella del animalario, `cartel_huella.py`).
- **El cartel de la morgue (23 dic):** `cartel_morgue.py` (la misma chapa con los cuatro nichos del dibujo del dueño, calcados a mano).
- **El cartel de los dormitorios de ensayo (25 dic):** `cartel_dormitorios.py` (la misma chapa con una cama de lado, dibujada a mano).
- **Los muebles de la sala de servidores (31 dic):** `py tools/muebles_gpt.py serarmario serarmario_abierto seraire sercuadro serbaterias serarco
  sermesa serrejilla sercomunicador` y después **siempre** `py tools/servidores.py`: parte el arco en dos mitades (una por columna) y hace lo que
  luce a oscuras (`-luz.png`; las lucecitas de los armarios parpadean, en tres cuadros). Los textos de GPT, en `assets/sources/servidores-gpt/`.
- **Los muebles de Recursos Humanos (31 dic):** `py tools/muebles_gpt.py rhpuesto rhdirectivo rhlibreria rharchivadores rhreuniones rhpantalla rhcocina` y después
  `py tools/rrhh.py` (lo que luce, la pantalla colgada y la cristalera, con los cristales verdes vaciados). Los textos de GPT, en `assets/sources/rrhh-gpt/`. Su
  cartel, `cartel_rrhh.py`.
- **Los muebles de la zona de residuos (31 dic):** `py tools/muebles_gpt.py rescontenedor rescontenedor_roto resbidones restanque rescompactadora rescubo
  restrampilla` y después `py tools/residuos.py` (lo que luce a oscuras: el mutágeno y los pilotos). Los textos de GPT, en `assets/sources/residuos-gpt/`. Su cartel,
  `cartel_residuos.py` (el de los especímenes, en rojo).
- **El cartel de la sala de servidores (31 dic):** `cartel_servidores.py` (la misma chapa con un armario de servidores, de la imagen del dueño, redibujada a mano).
- **El cartel del quirófano (26 dic):** `cartel_quirofano.py` (la misma chapa con la mesa de operaciones y su lámpara, de la imagen del dueño, redibujada a mano).
- **La reina de las ratas topo (20 dic):** `rata_reina_referencia.py` (la de GPT → la referencia de 176 para PixelLab), `rata_reina_nuca.py` (la pose de espaldas: la nuca a mano, que le asomaban las garras), `rata_reina_limpiar.py` (de `pixellab/crudo` a `placas/animaciones` y `heridas/animaciones`, que no van en git: quita las manchas rojas y lo suelto, pone todo en el mismo lienzo y alarga «meterse» y «salir»), `hoja_112.py rata-reina-gpt/placas` y `rata-reina-gpt/heridas` (con `"sin_oeste"` en la ficha: sin los dibujos hacia el oeste, la hoja pesa casi la mitad), `menos_colores.py rata-reina` y `rata_topo_tierra.py reina` (su tierra, al doble). Y `terrario_reina.py`: del dibujo del terrario, la reina y las crías en verde, para verlas mutar dentro. `cartel_huella.py`: el cartel de la huella de la puerta del animalario, con la chapa del cartel del matraz.
- **Hojas de PixelLab:** `bajar_zip.py`, `bajar.py`, `bajar_fotogramas.py` (bajar), `hacer_frames.py` (hoja →
  animaciones), `jefe_hoja.py` (jefes: `py tools/jefe_hoja.py gloton-72 jefe-gloton`; cada jefe en su ficha `JEFES`),
  `superviviente.py`, `zombi.py` + `png.py`, `piel.py`, `piel_verde.py` (la piel del verde del vecino, ver abajo), `espejo_oeste.py`, `hoja.py` (hoja de revisión); `hoja_112.py` (los zombis de 112 px, como la dependienta: hoja apretada, cada fotograma recortado con su `margin`; receta en `docs/ZOMBIS_112.md`). `reducir.py`: reduce un zombi detallado a la altura de Johnny con su borde negro; lo usan `hoja_112.py` y `zombi.py` si la ficha trae `"reducir"` (cómo, al principio del archivo).
- **El policía, a 48 px** (1 ene; sustituye en el juego al de GPT, con el mismo nombre de hoja): la receta del vecino, en
  `assets/sources/durmiente-policia-48/` (con `textos-pixellab.txt`). `py tools/durmiente_policia_48_vistas.py` (las 8 vistas: pelo, oreja y gorra),
  `durmiente_policia_48_tumbado.py` (los cuerpos caídos, los del militar y el vecino vestidos de policía), `durmiente_policia_48.py` y
  `hoja_112.py durmiente-policia-48` → `assets/sprites/zombi-policia`. Prueba: `--captura --durmiente-policia`.
- **El corredor, a 48 px** (1 ene; el zombi rápido: sustituye en el juego al crío, el dueño): un adulto con chándal rojo y gorra, con la receta del
  vecino, en `assets/sources/durmiente-corredor-48/` (con `textos-pixellab.txt`). `py tools/durmiente_corredor_48_vistas.py` (las 8 vistas),
  `durmiente_corredor_48.py` (su «andar» es una carrera; cada dirección, con sus fotogramas) y `hoja_112.py durmiente-corredor-48` →
  `assets/sprites/zombi-corredor` (`"oeste_propio"`; corre a 9 por segundo: lo que pide su velocidad para que no patine).
  Prueba: `--captura --durmiente-corredor`.
- **El arrastrado, a 48 px** (1 ene; el zombi lento: sustituye en el juego al de GPT): en `assets/sources/durmiente-arrastrado-48/` (con
  `textos-pixellab.txt`), lienzo de 64 y solo cinco direcciones (es simétrico: las del oeste, en espejo). `py tools/durmiente_arrastrado_48_frente.py`,
  `_guia.py` (las guías a la escala del vecino) y `_vistas.py` (las 8 vistas), `_tumbado.py` (los cuerpos caídos), `_golpe.py` (el golpe de espaldas,
  a mano con su misma cabeza: PixelLab la agacha siempre), `durmiente_arrastrado_48.py` (qué fotogramas, sus ojos el torso acortado, `CORTES`, y la chaqueta más clara, `aclara`) y `hoja_112.py
  durmiente-arrastrado-48` → `assets/sprites/zombi-arrastrado`. Prueba: `--captura --durmiente-arrastrado`.
- **El gordo, a 48 px** (1 ene; el que escupe: sustituye en el juego al de PixelLab de noviembre): en `assets/sources/durmiente-gordo-48/` (con
  `textos-pixellab.txt`), lienzo de 64, casilla de 96 y las ocho direcciones suyas. `py tools/durmiente_gordo_48_frente.py` (las ampollas), `durmiente_gordo_48_vistas.py`
  (las vistas quietas), `durmiente_gordo_48.py` (qué fotogramas, los ojos, la baba; `aparta` cambia un poco el morado de las ampollas para que
  el juego las distinga de los ojos) y `hoja_112.py durmiente-gordo-48` → `assets/sprites/zombi-gordo`. Abre la boca en el fotograma 3 del ataque: si cambia,
  `BOCA_ABIERTA` en `zombi_venenoso.gd`. Prueba: `--captura --durmiente-gordo`.
- **El inestable, a 48 px** (1 ene; el de la gabardina: sustituye al dinamitero, `explosivo-112-gpt`): en `assets/sources/durmiente-dinamitero-48/` (con
  `textos-pixellab.txt`), lienzo de 64 (80 con la gabardina abierta), casilla de 96; las direcciones de la izquierda, espejo de las de la derecha.
  `py tools/durmiente_dinamitero_48_frente.py` (la ropa oscura y las solapas), `durmiente_dinamitero_48_vistas.py` (las vistas quietas, cerrada y abierta),
  `durmiente_dinamitero_48.py` (qué fotogramas, los ojos; `aclara` sube la ropa, que con la luz del juego se quedaba negra) y `hoja_112.py durmiente-dinamitero-48`
  → `assets/sprites/zombi-inestable`. No tiene muerte: revienta; sus cachos, `py tools/cachos_mutados.py` (los de carne del dinamitero, más pequeños, verdes y quemados) → `cachos-mutados.png`. Prueba: `--captura --durmiente-inestable`.
- **El de los tentáculos, a 48 px** (1 ene; sustituye a `zombi-tentaculos-gpt`): en `assets/sources/durmiente-tentaculos-48/` (con `textos-pixellab.txt`), lienzo de
  80, casilla de 96; las direcciones de la izquierda, espejo de las de la derecha. `py tools/durmiente_tentaculos_48_frente.py` (los tentáculos, morados),
  `_vistas.py` (las vistas quietas), `_cuerpos.py` (los cuerpos caídos de frente y de espaldas), `durmiente_tentaculos_48.py` (qué fotogramas, los ojos, la ropa más
  clara) y `hoja_112.py durmiente-tentaculos-48` → `assets/sprites/zombi-tentaculos`. Lanza los tentáculos en el fotograma 4 del ataque: si cambia, `IMPACTO` en
  `zombi_tentaculos.gd`. Prueba: `--captura --durmiente-tentaculos`.
- **El científico, a 48 px** (1 ene; sustituye a `zombi-cientifico`): en `assets/sources/durmiente-cientifico-48/` (con `textos-pixellab.txt`), lienzo de 80, casilla de 96;
  las direcciones de la izquierda, espejo. `py tools/durmiente_cientifico_48_vistas.py` (las vistas quietas), `_cuerpos.py` (los cuerpos caídos, el de espaldas sin orejas),
  `durmiente_cientifico_48.py` (qué fotogramas y los ojos) y `hoja_112.py durmiente-cientifico-48` → `assets/sprites/zombi-cientifico-48`.
- **El cazador, a 48 px** (1 ene; `docs/CAZADOR.md`): en `assets/sources/durmiente-cazador-48/` (con `textos-pixellab.txt`), lienzo de 84, casilla de 96; las direcciones de
  la izquierda, espejo. `py tools/durmiente_cazador_48_cuerpos.py` (los cuerpos caídos), `durmiente_cazador_48.py` (qué fotogramas, los ojos, nuestra hacha en todos,
  `hacha_cazador_48.py`, y las poses de pie y de guardia) y `hoja_112.py durmiente-cazador-48` → `assets/sprites/zombi-cazador`. Prueba: `--captura --cepos`.
- **La de las uñas, a 48 px** (1 ene; sustituye a `zombi-unas`, el vecino flaquísimo): en `assets/sources/durmiente-unas-48/` (con `textos-pixellab.txt`), lienzo de 80,
  casilla de 96; las direcciones de la izquierda, espejo de las de la derecha, con la sangre del vestido siempre en su lado. `py tools/durmiente_unas_48_frente.py` (el dibujo de
  frente), `_vistas.py` (las vistas quietas), `_cuerpos.py` (los cuerpos caídos de frente y de espaldas), `durmiente_unas_48.py` (qué fotogramas, los ojos y la sangre) y
  `hoja_112.py durmiente-unas-48` → `assets/sprites/zombi-unas-48`. Lanza las uñas en el fotograma 6 de 10 del ataque: si cambia, `momento_zarpazo` en `zombi_unas.gd`.
  Pruebas: `--captura --durmiente-unas` y `--unas`.
- **Los ojos morados del mutágeno** (1 ene): al vecino, a la vecina, al policía y al corredor se los pinta `tools/ojos_mutageno_48.py` al guardar cada fotograma
  (lo llaman sus `durmiente_<quien>_48.py`; los originales de PixelLab siguen con los ojos blancos); al militar, su propia herramienta.
- **Un zombi hecho con GPT (la vecina, 8 nov; desde el 1 ene el juego usa la de 48 px, arriba):** `zombi_gpt.py` pasa las imágenes de GPT (`assets/sources/zombi-vecina-gpt/`:
  `personaje.webp` con las 5 vistas en fila y una por animación y vista, `andar-s.webp`, `ataque-e.webp`…, con los fotogramas
  en una o dos filas sobre negro puro) a los dibujos que monta `zombi.py`: quita el fondo, reduce mezclando colores como los
  muebles, con un contorno suave, y coloca cada fotograma midiendo la rejilla de GPT con un punto que no se mueve (la cabeza
  al andar, los pies en lo demás). Las 3 vistas del oeste salen en espejo. `py tools/zombi_gpt.py personaje`, luego
  `py tools/zombi_gpt.py <andar|ataque|golpe|muerte> <south|south-east|east|north-east|north>`, y después `zombi.py
  zombi-vecina-48 zombi-vecina` y `hacer_frames.py`. Sale en los apartamentos (`planta.gd`, `horda`), con el coste del vecino.
  **La médica con GPT (10 nov, M17):** `--zombi medica` (referencia `capturas/referencia-medica.png`, 1920 de ancho) con `personaje`, `andar`, `ataque` (el pinchazo), `muerte` (la caída) y `forzar` (solo `south` y `north`: agachada con la ganzúa; el fotograma 1 es ella de pie, solo para medir). Luego `py tools/medica_gpt_montar.py`, `py tools/superviviente.py medicagpt` y `hacer_frames.py assets/sprites/superviviente-medicagpt`. `aliado.gd` usa esa hoja para `medico` y, si la hoja tiene `forzar_<dir>`, `trastear()` no menea el cuerpo (`forzar_con_dibujo`): lo hace el dibujo. El policía, igual (`--zombi policia`, referencia `capturas/referencia-policia.png`; `py tools/medica_gpt_montar.py policia`, `py tools/superviviente.py policiagpt`): sus bocas de disparo salen del fogonazo que dibuja GPT en el fotograma 4. El militar, igual (`--zombi militar`, referencia `capturas/referencia-militar.png`; `py tools/medica_gpt_montar.py militar`, `py tools/superviviente.py militargpt`). **El técnico con PixelLab a 160 (1 dic):** sus 5 vistas de GPT (`assets/sources/superviviente-tecnico-gpt/personaje.webp`, referencia de estilo las del militar) pasan a referencias de 160 con `py tools/superviviente_referencia.py tecnico 160`; en PixelLab, «Técnico 160» (id `72454cd6-1842-462d-9aea-9368d2275ab3`), la de frente como referencia y las otras cuatro como sus direcciones, con andar (esqueleto), descarga, caída y arreglar el cable (textos y coste en `textos-pixellab.txt` de esa carpeta; lo bajado, en su `animaciones/`). `py tools/superviviente_160_montar.py tecnico` lo reduce todo con la misma escala al alto de Johnny (46, con `tools/reducir.py` y su `"k"`) a `superviviente-tecnico160-48`, y luego `py tools/superviviente.py tecnico160` y `hacer_frames.py assets/sprites/superviviente-tecnico160`. Arreglar el cable va como el «forzar» (de frente y de espaldas, en `averia.gd`); su bucle empieza ya arrodillado (`"forzar_desde"` en `animaciones/superviviente.json`). Prueba: `--captura --edificio centro --tecnico`. **El ferretero, igual (1 dic):** sus 5 vistas de GPT con la foto del dueño (casco y camisa naranjas, peto vaquero y martillo; el texto, en `texto-gpt.txt` de `assets/sources/superviviente-ferretero-gpt/`), «Ferretero 160» en PixelLab (id `f759dbd1-dbd3-4957-9a23-0c6b0fe34d80`) con andar (esqueleto), el martillazo (en `animaciones/descarga/`, que es como lo llama la herramienta) y la caída (textos en `textos-pixellab.txt`). `py tools/superviviente_160_montar.py ferretero`, `py tools/superviviente.py ferretero160` y `hacer_frames.py assets/sprites/superviviente-ferretero160`. No fuerza nada (su barricada pasa detrás de la puerta): el montaje quita las carpetas vacías. El martillazo no echa chispas que buscar: el golpe va a mano en `animaciones/superviviente.json` (`"golpe"`, el 5º o el 6º fotograma), y en `aliado.gd` su `"fogonazo"` pasa a 0,33. Prueba: `--captura --caza` (`captura-caza-martillazo.png`). **La farmacéutica, igual (1 dic):** sus 5 vistas de GPT con la foto del dueño (bata blanca, mascarilla y vaqueros; `assets/sources/superviviente-farmaceutica-gpt/`), «Farmacéutica 160» (id `9a0373d5-0fa4-4bdd-89c0-a1373aceba3b`) con andar y caída, sin acción, y su **cojera** dibujada (lo que anda herida en la escolta): en modo esqueleto con las poses escritas a mano (en `textos-pixellab.txt`; en modo v3 salió mal), 8 fotogramas como el andar, en `animaciones/cojear/`. `superviviente_160_montar.py` y `superviviente.py` la montan como `cojear` (`hacer_frames.py`: `cojear_<dir>`), y `aliado.gd` la pone al andar herida (`cojea_con_dibujo`) en vez de menear el cuerpo. Prueba: `--captura --edificio centro --farmaceutica` (`captura-escolta-cojea.png`). **Las tropas de élite de Velaria, igual (6 dic; aún sin meter en el juego, hasta que el dueño diga qué papel tienen):** sus 5 vistas de GPT con la foto del dueño y el logo de Velaria en los hombros y la espalda (`assets/sources/tropa-elite-gpt/`, con `texto-gpt.txt`), `py tools/superviviente_referencia.py assets/sources/tropa-elite-gpt/ 160` (las dos herramientas aceptan una carpeta en vez de un superviviente), «Tropa élite Velaria 160» en PixelLab (id `33dc312c-455e-44dd-aabf-578954199a66`) con andar (esqueleto, poco braceo: lleva el fusil), disparar (de espaldas, la toma «disparar arriba 2») y la caída (textos e ids en `textos-pixellab.txt`; lo bajado tal cual, en `descarga/`, y ordenado en `animaciones/`). `py tools/tropa_logo.py` pinta la luna y los parches con los colores del emblema (luna #8a72c0, aro #1d2440, fondo claro) en `animaciones/` y `py tools/superviviente_160_montar.py assets/sources/tropa-elite-gpt/` lo reduce al alto de Johnny en `assets/sources/tropa-elite-48/` (el disparo, en `accion/`). **El científico de Velaria, vivo (6 dic; aún sin meter en el juego):** el enemigo de la torre que, al entrar Johnny en su sala, grita «¡¡¡NUNCA NOS DETENDRÉIS!!!» y suelta a los durmientes de los tanques de mutágeno, que lo matan a él primero. Sus 5 vistas de GPT con la foto del dueño (`assets/sources/cientifico-gpt/`, con `texto-gpt.txt`; `personaje.webp` recortado a 600 de alto), «Científico Velaria 160» en PixelLab (id `886f526d-085c-4ad7-89a0-e39446b9c511`) con andar, y teclear en el panel, gritar señalando y encogerse de miedo (de frente y de espaldas; textos e ids en `textos-pixellab.txt`). `py tools/sin_motas.py` quita las motitas de temblar que PixelLab pinta al encogerse; `py tools/superviviente_160_montar.py assets/sources/cientifico-gpt/`, `py tools/superviviente.py cientifico` (`teclear`, `hablar` y `encogido`; solo `teclear` en bucle) y `hacer_frames.py assets/sprites/cientifico`.
  Sirve para otros zombis con `--zombi <nombre>` delante (cada uno en su ficha `ZOMBIS`: carpetas, hasta qué gris es fondo,
  lienzo del ataque, golpe y muerte, y si el golpe va con los pies clavados). El **vecino rehecho con GPT** (8 nov):
  `--zombi normal` → `assets/sources/zombi-normal-gpt-48` → `zombi.py zombi-normal-gpt-48 zombi-normal-gpt` (anda a 7
  fotogramas por segundo: `"fps_andar"` en su `zombi.json`). Los textos que se le pidieron a GPT, enteros, en
  `assets/sources/zombi-normal-gpt/textos-gpt.md` (con lo aprendido: el paso descrito fotograma a fotograma, los pies
  clavados al atacar y en el golpe, y en qué rodilla va el roto). Del 8 nov al 31 dic fue **el vecino del juego**
  (`zombi_normal.tscn`, y su ficha de Sujetos), con una sola ropa, la camisa azul: las 6 de colores del de PixelLab
  (`zombi-normal-rojo`, `-bata`…) ya no se usan. `--captura --vecino-gpt` lo pone junto al de PixelLab para comparar.
- **El jefe de seguridad con GPT (17 nov):** el guardia de la llave maestra (`zombi_guardia.tscn`) deja el dibujo del
  vigilante y lleva el suyo: `--zombi guardia` (carpeta `zombi-guardia-gpt`, con el `personaje.webp` del vecino de
  referencia de estilo y la foto recortada de un guardia; textos en su `textos-gpt.md`) → `zombi-guardia-gpt-48` →
  `zombi.py zombi-guardia-gpt-48 zombi-guardia` y `hacer_frames.py assets/sprites/zombi-guardia`. Al 87 % (`TAMANO`:
  GPT lo dibujó más grande y no cabía en 48), anda a 8 fotogramas por segundo y, huyendo, su andar va a ×2,4
  (`PASO_HUYENDO`), para que no patine. La ropa, gris marengo y no negra, para que el fondo negro no se la coma.
  Desde el 19 nov, con el contorno negro cerrado como los vigilantes (`"cerrar_borde"` en su `zombi.json`; foto de
  cerca al lado de Johnny en `--captura --guardia-f9`).
- **Los vigilantes con GPT (17 nov):** un hombre y una mujer con chaleco amarillo fosforito, en vez del vigilante de
  PixelLab: `--zombi vigilante` y `--zombi vigilante-mujer` (carpetas `zombi-vigilante-gpt` y `zombi-vigilante-mujer-gpt`,
  cada una con su `personaje.webp` y sus textos en `textos-gpt.md`) → `zombi.py ... zombi-vigilante` y
  `zombi-vigilante-mujer` (con el `zombi.json` del jefe de seguridad). Tan corpulentos como él (`TAMANO` 0,97 y 0,82,
  `ESTIRO` 1,2 y 1,22) para no parecer enanos al lado de Johnny. `zombi_vigilante.tscn` lleva las dos hojas en `ropas`:
  cada vigilante que sale (patrullas, joyería, el rugido del jefe, «¡A TRABAJAR!», refuerzos) es hombre o mujer al azar,
  mitad y mitad, con los mismos números. Lo aprendido: la frase de la piel verde en cada texto (si no, GPT la pinta gris)
  y, en las muertes, «cae hacia donde mira y la cabeza queda en ese lado» (una salió tumbada al revés en los últimos
  fotogramas y se giró en espejo en su hoja). Desde el 19 nov (lo pidió el dueño), con el contorno negro cerrado como el de
  Johnny: `"cerrar_borde": "#050202"` en sus dos `zombi.json` pinta de ese color los píxeles del borde que PixelLab
  dejaba del color de al lado (chaleco, piel), sin hacerlos más grandes; `--captura --vigilantes` los enseña. `--guardia` cuenta los dibujos de sus guardias y saca
  `captura-guardia-vigilantes.png` con uno de cada.
- **Chaleco amarillo neón (20 nov):** los vigilantes y el jefe de seguridad, con `"neon": {}` en sus tres `zombi.json`
  (lo pidió el dueño: GPT dejó el chaleco y las franjas reflectantes amarillo verdoso y en el juego parecían verdes).
  `zombi.py` busca en cada fotograma el chaleco y lo pasa a amarillo (sombras hacia el naranja, luces a amarillo puro,
  más vivo). La piel verde tiene el mismo tono, así que se separan por lo vivo que es el color: chaleco seguro si es
  bastante vivo para su claridad (`"alto"`, 0,5; a más claro, más vivo tiene que ser), y lo algo menos vivo (`"bajo"`,
  0,3: el borde de la franja del jefe) solo pegado a una zona con 3 píxeles seguros o más; lo casi negro, nunca (el
  contorno de las manos). El tono va en `"tono"` ([50, 60] grados). Se comprueba con `--captura --vigilantes` y
  `--captura --edificio centro --guardia`.
- **La piel de los durmientes, del verde del vecino (20 nov):** (el oficinista y el escolta se quitaron del juego el 22 dic) lo pidió el dueño: los once durmientes normales con la
  piel del mismo verde que el vecino (`zombi-normal-gpt`, la referencia, que no se toca): la vecina, el arrastrado (era
  marrón: solo cara, brazos y manos), el crío, el dinamitero, el de tentáculos (era casi blanco), la dependienta, los dos vigilantes, el guardia, el
  oficinista y el escolta. El gordo y los jefes, no (decidido por él). Va en su ficha, `"piel_verde": {...}` (en
  `zombi.json` para `zombi.py` y en `hoja.json` para `hoja_112.py`), y lo hace `tools/piel_verde.py` sobre cada dibujo ya
  terminado (al final, después del chaleco neón, que no se toca). **Receta:**
  1. Medir su piel: tono, claridad y viveza (la del vecino: tono ~78-80°, viveza 0,28 en las sombras y subiendo en las
     luces). Con eso, en la ficha, `"tono"`, `"viveza"` y `"claridad"` de su piel (lo que no cumpla, no cambia).
  2. Mirar lo elegido antes de tocar la hoja: `py tools/zombi.py <fuente> <hoja> --mascara <carpeta>` (o `py
     tools/hoja_112.py <carpeta> --mascara <carpeta>`) deja en esa carpeta la hoja con lo elegido pintado de rosa, sin
     tocar `assets/sprites`. Mirarla en las 8 vistas y en fotogramas de cada animación.
  3. Si se cuela algo: `"fuera"` (colores que no son piel aunque lo parezcan), `"mancha"` (tamaño mínimo), `"grueso":
     true` (fuera las rayas finas: la franja reflectante de los vigilantes) o `"luz"` (más oscura: el de tentáculos, tan
     pálido, salía verde lima). Si falta algo: `"sombra"` (las sombras de otro color pegadas a la piel) o `"huecos"` (lo de
     otro color encerrado entre piel, a 4 píxeles o menos por los dos lados: las sombras marrones alrededor de la boca) o
     `"barbilla"` (lo de debajo de la cara, tan ancho como ella: la mandíbula de otro color; `tools/zombi.py` le dice hacia
     dónde mira cada dibujo, para quitarla de espaldas con `"sin"`).
  4. Rehacer la hoja (sin `--mascara`) y probar con `--captura --durmientes` (los doce juntos, el vecino primero).
  Lo que lleva cada uno: la mayoría, `{}` (lo de siempre: tono 55-110°); el oficinista y el escolta, viveza desde 0,02-0,03
  (su piel es casi gris); el crío, viveza hasta 0,45 (si no, entra su pelo rubio) y sus sombras marrones; los vigilantes y el
  guardia, `"grueso"`; el arrastrado, tono desde 35°: solo la cara, los brazos y las manos (su cuerpo marrón es como su ropa; todo
  verde no le pegaba, lo eligió el dueño el 20 nov), `"huecos"` para las sombras marrones de la boca y `"barbilla"` para
  su mandíbula, que en su dibujo es del marrón del cuerpo (salía marrón al abrir la boca); la barbilla no se pone de
  espaldas (`"sin"`: ahí la mancha más alta es un trozo de mejilla y debajo está la espalda), ni con la cara de más de 10
  filas (la cabeza echada atrás: debajo está la camisa), y con `"lado"` coge también el borde oliva y marrón de la mitad
  de abajo de la cara (de perfil, la barbilla y la boca por delante); el de tentáculos, solo lo claro (lo de claridad media es el brillo del pantalón gris) y más oscuro. Sin la
  opción, todas las hojas salen idénticas a las de antes. Lo que no se ha podido: en el ataque de frente del vigilante, la
  cara se ve amarilla en algunos fotogramas (el paso del chaleco neón la toma por chaleco, y lo que pinta de amarillo no se
  toca), y en el de tentáculos quedan grises algunos píxeles claros de pies y brazos (iguales que los del pantalón).
- **El crío más real (8 nov):** el de PixelLab, con `"suave": 0.8` en su `zombi.json`: `zombi.py` le cambia el contorno
  casi negro por el color de dentro al 60 % y le da el retoque de los de GPT, algo más oscuro (lo eligió el dueño). Y sin el
  mechón rubio de la nuca en las vistas de perfil (`assets/sources/zombi-rapido-48/sin_mechon.py`, pasado una vez sobre sus
  dibujos) ni la sangre de la cara (boca y mejilla: `sin_sangre_cara.py`, igual). El **crío con GPT** (8 nov), entero: `--zombi rapido` → `assets/sources/zombi-rapido-gpt-48`
  → `zombi.py zombi-rapido-gpt-48 zombi-rapido-gpt` (corre a 10 fotogramas por segundo; el ataque, 0,6 s). Como corre,
  `zombi_gpt.py` pone su cabeza a la altura que la dibuja GPT y deja que los pies se levanten, en un lienzo de 64 (de
  perfil estira mucho la pierna). Textos, en `assets/sources/zombi-rapido-gpt/textos-gpt.md` (referencia
  `capturas/referencia-rapido.png`). Del 8 nov al 1 ene fue **el crío del juego** (ahora, el corredor) (`zombi_rapido.tscn` y su ficha de
  Sujetos); el de PixelLab (`zombi-rapido`) ya no se usa. `--captura --crio-gpt` lo pone junto al de PixelLab y
  `--captura --tres-zombis`, junto a la vecina y el vecino.
- **El gordo más real (8 nov):** el de PixelLab con `"suave": 0.8` en su `zombi.json`, como el crío (lo eligió el dueño
  en vez de rehacerlo con GPT). Ojo: la mejora solo cambia la capa de fuera del contorno; vale para los de contorno de
  un píxel (el crío, el gordo), no para el arrastrado de PixelLab, que lo tenía de dos. `--captura --gordo-real`.
  Desde el 20 nov (lo pidió el dueño), las fístulas y lo que le cuelga de la barriga, del verde de la piel del vecino en
  vez de rojo: `"heridas_verdes": {}` en su `zombi.json` (`zombi.py`, antes del `"suave"`). Es herida lo rojo salvo lo
  que está a 5 píxeles o menos de los dientes y los ojos (la boca se queda roja) y el rojo oscuro del borde de la figura
  (el contorno); lo rojo casi negro de dentro de la herida, rodeado de verde, pasa a verde oscuro. El tono, con `"tono"`
  (78 grados). También cambia la sangre que salta en el golpe (es del mismo rojo). La pierna de detrás, que PixelLab
  pinta en sombra de un rojo oscuro casi liso, no pasa a verde sino a carne en sombra: en lo bajo de la figura, las
  manchas grandes de casi un solo color, y de ellas solo lo oscuro. Y escupiendo hacia abajo ya no pinta el chorro hasta
  el suelo (acababa en una raya recta): `"cambiar": {"south": {"5": 6}}` en su `"ataque"` usa ahí el fotograma 6 de
  PixelLab (la boca llena de moco) en vez del 5. `"cambiar"` vale para cualquier animación de `zombi.py`.
- **El arrastrado con GPT (8 nov):** `--zombi lento` → `assets/sources/zombi-lento-gpt-48` → `zombi.py zombi-lento-gpt-48
  zombi-lento-gpt` (textos en `assets/sources/zombi-lento-gpt/textos-gpt.md`, referencia `capturas/referencia-lento.png`).
  Va por el suelo: arrastrarse en lienzo de 64, y en el ataque, el golpe y la muerte cada fotograma a la altura que lo
  dibuja GPT (`ALTURA_GPT`), de perfil y en diagonal de frente colocado por el final del cuerpo (no por las manos) y la
  muerte medida por el ancho. GPT rechazaba por violencia casi todo lo de espaldas (el muñón rojo): de espaldas se le
  pidió arrastrarse con una copia con el final del cuerpo en marrón (`capturas/lento-para-gpt-sin-rojo.png`) y
  `rojo_espalda.py` se lo vuelve a pintar; el ataque, el golpe y la muerte de espaldas, el golpe de perfil y el de
  diagonal de frente los monta `espaldas.py` con sus otros dibujos (pasarlo después de `zombi_gpt.py`).
  Desde el 9 nov, al 80 % y de perfil y en diagonal algo menos, para que no se vea más grande que de frente (`TAMANO` y
  `TAMANO_VISTA` en `zombi_gpt.py`; rehacerlo entero: `personaje`, `andar` de las 5 vistas, `ataque` y
  `muerte` de frente, en diagonal y de perfil, `golpe south`, `rojo_espalda.py`, `espaldas.py` y `zombi.py`), con su
  choque, sombra y altura a escala en `zombi_lento.tscn`. `--captura --lento-gpt` lo pone junto al vecino. Del 8 nov al 1 ene fue **el arrastrado del juego** (ahora, el de 48 px, arriba) (`zombi_lento.tscn`
  y su ficha de Sujetos), con una sola ropa, la marrón: el de PixelLab y sus 6 de colores (`zombi-lento-rojo`, `-bata`…)
  ya no se usan.
- **Johnny con un arma:** se monta con `tools/arma.py` del juego JS (`PYTHONPATH=tools py
  C:/Users/angel/Projects/game/tools/arma.py conserje-48-<arma>`; la receta, en la skill `arma-nueva` de ese juego).
  Si el arma se sale de la casilla, `celda`, `pivote` y `lienzo_ataque` en su `arma.json`; si el fogonazo no es
  naranja, sin `boca: fogonazo` y la boca a mano en `armas.gd`; `andar.ciclo` y `andar.espejo` para el andar. Retoques:
  `andar_arma.py`, `ritmo_andar.py`, `juntar_piernas.py`, `golpe_andando.py` (mete en la hoja el golpe dado mientras
  anda, dibujado entero por PixelLab: filas nuevas al final, animación `attackwalk`; después, `cara.py <skin> <arma>`
  con cada skin y `piernas.py <arma>`), `piernas.py` (las piernas de cada hoja de golpe, para partir a
  Johnny por la cintura al golpear andando: `<hoja>-piernas.png`; hay que volver a pasarlo si se rehace el paso o el golpe
  de una hoja, y `--ver` deja fotos para repasar el recorte), `zapato_negro.py`, `hoja_lanza_acido.py` (la del lanza
  ácido sale de la del lanzallamas), `hoja_lanza_rayos.py` (la del lanza rayos, blanco y gris: monta con `arma.py` y
  quita el parpadeo de espaldas, que confundía el arma con unos ojos; `PYTHONPATH=tools py tools/hoja_lanza_rayos.py`),
  `bate_metal.py` (el bate de aluminio con el mango de cinta negra: busca el bate de madera en cada dibujo por su forma,
  porque comparte los colores con la piel, y lo repinta; lee `assets/sources/conserje-48-bate/hoja-madera.png`, los
  golpes que no acierta van a mano en `AJUSTES` y `py tools/bate_metal.py muestra` deja antes y después en `capturas/`) y
  `cara.py` (las skins: `py tools/cara.py <skin> [arma]`). Al final de todos, `respiracion.py`: rehace el reposo de
  todas las hojas de Johnny y sus skins (solo sube el pecho, la cabeza quieta; dos respiraciones en 6 s, con el
  parpadeo) y conserva las puntas del lanza ácido. Va después porque los otros esperan el reposo viejo de 20 dibujos:
  si se rehace una hoja con ellos, se vuelve a pasar `py tools/respiracion.py` (las que ya están hechas no las toca).
- **La salida de incendios:** `puerta_salida.py` dibuja a mano, sin PixelLab, la puerta roja de las escaleras y el
  cartel EXIT (apagado y encendido): `py tools/puerta_salida.py`.
- **Bocetos para pedir muebles a PixelLab:** `guias_*.py`, `guia_cientifico.py`, `banco_mantenimiento.py`,
  `baul_mantenimiento.py`, `ordenador_mantenimiento.py`, `botiquin.py` (el del baño; sus bocetos, `guias_botiquin.py`),
  `taquilla.py`, `helicoptero_gpt.py` (el helicóptero de Velaria, de GPT), `tele.py` (la tele de las Noticias), `centro_sprites.py`, `importar.py` (muebles
  nuevos → sprites; lee `catalogo.gd`), `camas_viviendas.py` (el colchón con la colcha de cada superviviente), `trastero.py` (suelo, pared y puertas de los trasteros de las viviendas, y la pared con chapa lagrimada y la línea amarilla de su pasillo), `guias_trasteros.py` (las guías de PixelLab de las cajas y la carretilla de ese pasillo y de la estantería y el colchón de sus habitaciones; ya no se usa: ahora salen de GPT con `muebles_gpt.py`), `despixelar.py`, `dibujos_7b.py`, `cientifico_muerto.py` (el científico muerto de PixelLab; ya no se usa: pisaría el de GPT) y `cientifico_muerto_gpt.py` (el científico muerto de GPT, M14: lo reduce como los muebles y le separa la piel y el pelo en sus capas, que el juego pinta con los colores de cada página).
- **El inventario en la mochila (M100):** `inventario_gpt.py` reduce como los muebles la mochila (la de la referencia
  vaciada por GPT; la ensancha o estrecha para que su forro caiga donde van las casillas y escribe su `MOCHILA_EN`), el
  papel de la ficha, la cinta de los títulos y la etiqueta de la llave (`assets/sources/inventario/` → `assets/ui/inventario-*.png`).
- **Texturas:** `textura_suelo.py`, `textura_pared.py`, `textura_tapa.py`, `suelo_salon.py` (el suelo de nogal del salón), `piso_cazador_gpt.py` (las paredes y los suelos de las cinco estancias del piso del cazador, de GPT: la pared se repite seguida, sin espejo; si las piedras salen pequeñas, se usa solo la parte de abajo de la imagen (`desde`) y se engordan las juntas (`juntas`); si las losas de abajo no siguen en las de arriba, se dibuja la junta que falta (`junta`, `sigue`); si una losa cortada es de otro color a cada lado, se le copia otra encima (`losas`); si las filas de tablas no son igual de altas, se igualan (`filas`), y el suelo se corre media línea para que las juntas caigan en un píxel justo), `suelo_rejilla.py` (el suelo de rejillas de la cocina del cocinero: un panel por cuadro del damero), `azotea_gpt.py` (la azotea
  entera, de GPT; ver `FONDOS.md`).
- **Iconos:** `icono_*.py` (los objetos son todos de PixelLab, 32×32: ya no queda ninguno hecho con código),
  `hacer_casillas.py`, `recortes_bestiario.py`.
- **El logo** (`assets/ui/logo.png`, «JOHNNY RUSH» grande y «ZOMBIE ESCAPE» pequeño debajo; lo ponen `menu_principal.gd` y el final de
  `pruebas/trailer.gd`): no está dibujado a mano, lo genera `py tools/logo.py`; la pantalla de carga de la web, `assets/web/carga.html`, lleva una copia
  metida dentro: si cambia el logo, ver «La pantalla de carga» en `docs/WEB.md` (el programa de `src/titulo.js` del juego JS, pasado a
  Python: cada letra es una cuadrícula de 5×7 con relieve, babas y un filo crema). Las letras están en `LETRAS` (J, H, N, Y, R y U son
  las añadidas al pasar al nombre nuevo), los colores en `REPARTOS` (`py tools/logo.py todas` los enseña todos juntos; el elegido es
  `VARIANTE`) y `py tools/logo.py viejo` rehace el logo de antes, idéntico, para comprobar que el programa no ha cambiado.
- **Ver sin jugar:** `ver_dibujos.tscn` (foto de los dibujos hechos con código) y `probar_sonido.gd` (los efectos en
  `tools/efectos/*.wav`, que no van a git).
- **Música de 8 bits:** `motor-8bit.mjs` y las canciones (`turno-de-noche.mjs`; `el-ultimo-inquilino.mjs`, la del menú
  y los Apartamentos hasta el 10 nov, que ya no va en el juego: si se vuelve a sacar, borrar sus `.ogg` de `assets/musica/`;
  `villancico-8bit.mjs`, de prueba). `node tools/<canción>.mjs` saca el `.wav` y el `.ogg`; con `--veces 4`, en bucle.
  El motor tiene también instrumentos «de 16 bits» (sierra con varias voces y filtro, seno, FM, coro, reverberación de
  sala, la cinta que tiembla) y percusión de tráiler (`taiko`, `caja16`, `charles`, `platillo16`, `golpe`, `ascenso`):
  las canciones de explorar los edificios, hechas el 9 nov en tres estilos por edificio para elegir. Las elegidas,
  `ultimas-rebajas.mjs` y `junta-de-accionistas.mjs`; las otras se quedan por si acaso (`hilo-musical.mjs`,
  `caja-registradora.mjs`, `musica-en-espera.mjs`, `horas-extra.mjs`). El 10 nov, en el mismo estilo épico, las del
  menú (`el-conserje.mjs`, de una sola capa), los Apartamentos (`planta-por-planta.mjs`) y los jefes
  (`jefe-de-planta.mjs`, a -25 LUFS como las peleas): comparten los instrumentos de orquesta y el tema principal del
  juego, «el tema de Johnny», en `orquesta.mjs` (cada una lo toca en su tono con `enTono`). Cada una deja en `tools/efectos/elegir/` la
  canción entera y la base sola (con `index.html` para escucharlas todas) y, con `--juego`, sus capas en
  `assets/musica/` ya a su volumen (`sacarCancion`, que lo mide con ffmpeg). El 11 nov, la del menú pasó a ser de terror:
  `sin-luz.mjs` (re menor, zumbido grave, una caja de música con la cinta que tiembla, latido y notas que chocan);
  `el-conserje.mjs` se queda por si acaso, sin su `.ogg` en el juego.
  Por capas: cada instrumento dice su `capa` (y la percusión y demás, la suya en `capas` de `crearMotor`), `guardar()`
  saca un `.wav` por capa, a la misma ganancia, que sumados suenan como la canción entera, y la partitura pasa cada uno
  a su `.ogg`. El trailer suma las capas al montar.
