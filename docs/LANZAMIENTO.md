# Lanzamiento · qué le falta al juego para venderlo

Lista escrita el 23 de octubre de 2026, cuando el juego ya tenía dos edificios, jefes con presentación, logros,
bestiario, dosier, reto del día, trajes, pantalla de opciones con cambio de teclas y el final del helicóptero.
Es la foto de **todo lo que hay que hacer cuando el juego esté pulido**, para no olvidarlo. No es una lista de
tareas en marcha: se retoma cuando el dueño lo diga, y entonces se decide el orden.

**Revisada entera el 18 de noviembre de 2026**, con una auditoría del proyecto que pidió el dueño (código, pruebas
guardadas, capturas, licencias y mercado). Para entonces el juego tenía **tres** edificios jugables con 15 jefes,
84 logros, seis traducciones y versión de Windows. Lo marcado «18 nov» sale de esa revisión; su resumen y el orden
que propone van justo debajo.

Lo que falta no es tanto "más juego" como lo que convierte un proyecto en un producto. El 23 oct, por dónde
empezar era **nombre, versión de Windows e inglés**, porque todo lo demás dependía de esos tres. Hechos el `.exe` y
los idiomas, el 18 nov lo primero pasa a ser **quién vende, las pruebas con desconocidos y la primera hora de
juego**; con lo que salga de ahí, la página de Steam.

## La revisión del 18 nov, en corto

- **El juego está mucho más hecho de lo que decía esta lista:** tres edificios (no dos), los niveles de dificultad
  del VD-7, el `.exe` de Windows y siete idiomas. Lo que falta ya no es contenido.
- **Lo que impide cobrar es de fuera del código:** no hay quién venda, nadie de fuera lo ha jugado, el juego
  entero está gratis en la web y no existe el material de tienda (apartados 1 y 3).
- **El mayor riesgo del juego en sí es la primera hora:** lo que se pierde al caer, el primer jefe a sorteo y las
  ventanas de tutorial (apartado 2). Sale de leer el código; hay que verlo con jugadores.
- **El dinero:** con lo que venden hoy juegos parecidos, lo más probable es que el primer año deje poco, puede que
  menos de lo que cuesta darse de alta para venderlo (apartado 5).
- **Cómo se hizo y qué no se comprobó:** leyendo el código, los docs, el historial de git, las salidas guardadas de
  `tools/antes_de_version.py` (17 nov) y unas 30 capturas, y buscando en internet las normas de Steam, las
  condiciones de las herramientas y los datos de mercado (sin nombrar el juego). **No se arrancó el juego ni
  ninguna prueba**, no se miró el repositorio en GitHub ni la web publicada (que el repositorio es público lo dice
  `docs/MENSAJES.md`) y las cifras de mercado son estimaciones a partir de reseñas, no ventas reales. Lo legal y lo
  fiscal es información general: no sustituye a una gestoría ni a un abogado.

**Orden propuesto** (para que lo decida el dueño):

1. **Ya:** hablar los dos de quién vende y cómo se reparte, dejarlo por escrito y consultar una gestoría. A la vez,
   los arreglos de una tarde del apartado 6 (tecla N, versión visible, créditos).
2. **Semanas 1–3:** de 10 a 20 desconocidos jugando la web que ya existe, viendo jugar en directo a cinco. Probar
   también con un mando físico y en un ordenador flojo.
3. **Semanas 3–4:** arreglar la primera hora con lo que salga, cerrar el nombre, dejar la web como demo y pasar el
   repositorio a privado.
4. **Semanas 4–6:** página de Steam (cápsulas, capturas, tráiler nuevo, textos y declaración de IA).
5. **Semanas 6–8:** logros de Steam, número de versión en el guardado, nube, y segunda ronda de pruebas con la demo.

Mientras tanto, aparcar: más dibujo del centro comercial (88 de los 150 últimos commits a 18 nov), idiomas nuevos,
el móvil, cambios de reglas sin datos de jugadores y la firma del `.exe`. Y no pagar altas ni cuotas hasta ver el
resultado del paso 2: si la gente no repite partida, lo demás no compensa.

## 1. Lo que impide venderlo hoy

- [ ] **Quién vende** (18 nov; antes solo estaba en «Pendiente de decidir»). Steam firma con **una** persona o
      empresa y paga a una cuenta bancaria a ese mismo nombre: no reparte entre dos. Hoy el juego no dice de quién es
      (`AUTORES` vacío en `scripts/ui/opciones.gd`; `company_name` y `copyright` vacíos en `export_presets.cfg`), no
      hay alta de autónomo ni empresa, y lo compartido (el repositorio del juego, el de los mensajes y el proyecto de
      Vercel, con la web y el buzón) está en la cuenta de uno de los dos (`docs/WEB.md`, `docs/MENSAJES.md`). Hace
      falta: decidir quién figura; un acuerdo corto por escrito entre los dos (de quién es el juego, cómo se
      reparte, quién es titular de cada cuenta de GitHub, Vercel, PixelLab, ChatGPT y Claude, y qué pasa si uno lo
      deja); y, mejor, una organización de GitHub y un equipo de Vercel donde los dos sean dueños. Va lo primero
      porque tiene plazos que no dependen del juego (ver «Lo legal y de cobrar»).
- [ ] **La web gratis y el repositorio público** (18 nov). El robot (`.github/workflows/web.yml`) exporta el juego
      **entero** en modo terminado y lo publica cada vez que se sube a `production` (la última, el 17 nov), y en el
      código no hay nada que distinga una demo (ni `custom_features` en el preset «Web» ni ningún
      `OS.has_feature("demo")`). Según `docs/MENSAJES.md` el repositorio del juego es público, y no tiene `LICENSE`
      (sin licencia nadie tiene permiso para reutilizarlo, pero todo está a la vista: código, dibujos, música y
      estas notas). No impide vender; quita motivos para pagar. Antes de abrir la página de la tienda hay que
      decidir las dos cosas juntas: qué queda gratis (ver «Demo») y si el repositorio pasa a privado (comprobando
      que la publicación de la web sigue funcionando). Hasta entonces esa web es la forma más barata de hacer las
      pruebas con desconocidos: no cerrarla antes de usarlas.
- [ ] **Versión de escritorio.** Hecho el 29 oct: el preset «Windows Desktop» (un solo `.exe`), la pantalla completa
      con F11 / Alt+Intro que se recuerda y la sala de pruebas fuera del juego exportado (`docs/ESCRITORIO.md`). Falta:
      probar el mando desde el primer menú, Linux (sello de Steam Deck) y Steam en sí; ~~el juego en 1280×800~~ (hecho el
      9 nov: nada se corta ni se solapa, y la letra se agranda, ver Accesibilidad; prueba `--deck`). El `.exe` ya
      lleva el icono de Johnny (rcedit, `docs/ESCRITORIO.md`). **Y firmar el `.exe`:** el 30 oct Windows (Control
      Inteligente de Aplicaciones) bloqueó el `.exe` recién exportado por no tener publicador conocido; un jugador con esa
      protección vería el mismo cartel (detalle en `docs/ESCRITORIO.md`).
      **18 nov:** el `.exe` del 17 nov pesa 177 MB (109 del motor y 68 del juego; comprimido para descargar, unos
      88) y lleva solo lo que debe: ni `assets/sources` ni docs ni tools (sí `scripts/pruebas/` y `vercel.json`, ver
      el apartado 6). Sigue sin firmar y con la empresa y el copyright vacíos.
      **Linux no hace falta para el sello de la Deck:** Valve acepta el `.exe` con Proton. Lo que falta para
      «Verificado» es probarlo en el aparato (o con Proton), medir los 30 fps a 1280×800 y que la única pantalla
      donde se escribe (Contáctanos) abra el teclado en pantalla; tal como está saldría como mucho «Jugable».
      Siguen pendientes el **mando físico** (todo lo probado es con pulsaciones simuladas,
      `capturas/antes_de_version/mando.txt`) y un **ordenador flojo** (todas las pruebas guardadas son del mismo
      portátil con RTX 5060; sin esa medida no se pueden escribir los requisitos mínimos de la página de Steam).
      **La firma:** el servicio barato de Microsoft (Artifact Signing, unos 10 $ al mes) no admite particulares de
      fuera de EE. UU. y Canadá, solo organizaciones; a un particular le queda un certificado de una entidad
      certificadora (del orden de 150–450 $ al año). El Control Inteligente de Aplicaciones comprueba todos los
      ejecutables, no solo los descargados: antes de gastar, probar si un `.exe` sin firmar instalado por Steam
      arranca con ese control encendido. Para vender solo en Steam, la firma puede esperar.
- [x] **Inglés.** Sin inglés se pierde casi todo el mercado de Steam. En marcha (29 oct 2026): el español es el idioma de
      origen y el inglés el segundo (`locale/en.po`, `Idioma.t`, selector en Opciones; cómo funciona y qué falta,
      en `docs/IDIOMAS.md`). Hecho: la infraestructura, el menú principal, «Elige edificio», Opciones y la interfaz
      (partida, pausa, HUD, inventario, baúl, tienda, ordenador) y los datos (armas, objetos, talentos, logros, mutaciones,
      trajes, eventos) y la voz del juego (historia, noticias, tutoriales, bestiario, supervivientes, gritos de los jefes).
      También el mundo (nombres de planta, sitio y tienda, neones y carteles) y lo dibujado en imágenes (cartel de
      planta y fotos de los tutoriales, con versión en inglés). **Todo el juego está ya pasado.** No hay nadie nativo que
      lo revise (decisión del dueño, 30 oct 2026): se sale con la traducción hecha y se corrige con los avisos de los
      jugadores, que avisan por Opciones → Contáctanos (también sirve para eso: lo dice su explicación; hasta el 12 nov 2026
      era un botón aparte con un formulario de Google).
      Hechos también **portugués de Brasil, alemán, francés, ruso y chino simplificado** (29 oct 2026; mismo plan, sin revisión
      nativa: el chino y el ruso, que son los que más pesan en Steam, ~22 % y ~9 %, son los primeros que vigilar). Fuentes nuevas para el
      cirílico y el chino, con licencia OFL (`docs/IDIOMAS.md`, «Las letras»; citadas en los créditos). Siguientes:
      turco, polaco, japonés y coreano («Añadir un idioma»).
      **18 nov:** las seis traducciones siguen completas (1.848 entradas cada una, ningún marcador descuadrado y
      ningún texto del juego que se salte la traducción). El inglés se lee natural; lo que falla son términos que
      cambian de una pantalla a otra («si caes» sale como *fall*, *die* y *go down*; `flat` y `centre` británicos;
      «50 %» con espacio). **En ruso y en chino el jefe final de la Torre tiene dos nombres** («Объект 1» y
      «Субъект 1»; «1号受试者» y «1号实验体»), con lo que deja de ir en serie con el «Sujeto 0».
      `tools/antes_de_version.py` juega solo en español y la prueba `--letras` no está en su lista, así que un texto
      que no quepa en ruso o en alemán no se ve antes de exportar. Las «fotos de los tutoriales» ya no existen, y
      los carteles de planta están en los seis idiomas. Antes de anunciar ruso y chino en Steam, que alguien que los
      hable juegue media hora. **El texto de la tienda no existe en ningún idioma** (ver «Página de Steam»). No
      añadir idiomas hasta la salida.
- [ ] **Nombre propio.** "Zombie Escape" lo tienen docenas de juegos de móvil y Steam: no se encuentra buscando
      ni se puede registrar. **Decidido el 30 oct: «Johnny Rush: Zombie Escape»** (puesto ya en `project.godot`, en el
      `.exe`, en los docs y en el logo del menú, `assets/ui/logo.png`, que sale de `tools/logo.py`). Al
      mirarlo (30 oct): ningún juego de Steam ni de itch.io se llama así, pero «It's a Wrap!» (Chanko Studios / AMC
      Games, 2023) tiene un protagonista llamado Johnny Rush; `johnnyrush.com` está registrado desde 2008 y los
      perfiles `JohnnyRush` de YouTube y GitHub existen; `.net`, `.io`, `.games` y `.gg` parecían libres e
      `johnnyrush.itch.io` también. **Marcas (30 oct, mirado en el USPTO y en TMview, que reúne la UE, EE. UU.,
      Reino Unido, la OMPI y decenas de oficinas más): no hay ninguna marca «JOHNNY RUSH»**, ni viva ni caducada,
      ni nada parecido en las clases 9 (juegos descargables) y 41 (juegos en línea). «RUSH» sí abunda en juegos, casi
      siempre con otra palabra delante (TOWER RUSH, WHALE RUSH!, KARTRIDER RUSH+...), y hay marcas «RUSH» vivas en la
      clase 41 de juegos y apuestas (en EE. UU., «RUSH» de Betting Games Network Ltd. para salones de videojuegos y
      «RUSH GAMES» de RSI IP Holding; en Japón, «Rush!» de ファンギルド, clases 9 y 41; en Reino Unido hay una
      solicitud pendiente, «RUSH: Xtreme», de SAYGAMES LTD, clase 9). Por eso conviene usar siempre el nombre entero,
      «Johnny Rush», y no «Rush» a secas. Ojo: es una consulta informal (TMview y el USPTO no son registros
      oficiales); antes de gastar en la página de Steam, que la mire alguien que sepa de marcas. Falta reservar dominio
      e itch.io y, si no encaja el personaje homónimo de Steam, replantearlo.
      **18 nov:** sigue igual: el nombre está puesto en todas partes pero sin cerrar (la consulta de marcas, el
      personaje homónimo, el dominio e itch.io). Tres apuntes nuevos: el nombre no cuenta el gancho del juego (el
      conserje que entra a limpiar; «Escape» dice lo contrario); dentro del juego ya no se dice «zombi» sino
      «durmiente» (13 nov), y el texto de la tienda tendrá que casarlo con el título; y el logo del menú ya no es
      `assets/ui/logo.png` sino `assets/ui/titulo.png` (sale de una imagen de GPT, `tools/menu_gpt.py`), mientras
      que el viejo sigue en el tráiler y en la pantalla de carga de la web. Cerrarlo antes de encargar cápsula o
      tráiler, porque cambiarlo después obliga a rehacer título, traducciones y materiales.
- [ ] **Pruebas con gente de fuera.** Hasta ahora lo han jugado los dos del equipo y el bot. Conseguir 10–20
      personas que no sepan nada del juego (itch.io con un formulario corto, Discord, amigos de amigos) y mirar:
      dónde mueren, dónde se aburren, cuánto dura una partida, si entienden el banco, el baúl y las mutaciones sin
      explicación, y si vuelven a jugar una segunda vez sin que nadie se lo pida.
      **18 nov: es lo primero.** Sigue sin haberlo jugado nadie de fuera, y la única medida de dificultad ya no
      vale: las carreras del bot son del 16 nov por la mañana (4 de 120 partidas pasaban el primer jefe y ninguna
      pasaba de la planta 2, `docs/BOT.md`) y después cambiaron cuatro reglas que pesan (los dólares al caer, la
      munición que ya no pasa de una partida a otra, los enemigos un 20 % más flojos y la horda). Además el bot
      jugaba con la portera siempre de primer jefe, sin la guía de la primera partida y con pistola de salida.
      Como el juego no manda ningún dato y «Contáctanos» envía solo el texto, esas preguntas no se contestan con un
      enlace y un formulario: hay que **ver jugar**. Cinco sesiones mirando la pantalla (en persona o por
      videollamada, sin ayudar) valen más que veinte formularios. Con guardado nuevo y con la versión a la vista en
      el menú, para que quien escriba pueda decirla. Sirve la web que ya existe. Mirar además: en qué planta caen en
      sus tres primeras partidas, cuánto tardan en dar el primer golpe y si a la cuarta partida les parece
      repetido. Antes, volver a lanzar las carreras del bot con el primer jefe sorteado.

## 2. Lo que lo haría comprarse y recomendarse

- [x] **Principio y final.** Una historia mínima: quién es Johnny, por qué el edificio está así, un final que
      cierre. (Hecho el 30 oct: una introducción y un final por edificio, texto sobre negro y saltable; `ui/relato.gd`,
      prueba `--relato`. De momento no se pueden volver a ver.)
- [ ] **Final verdadero.** Si se quiere, un final verdadero al desbloquear algo.
- [x] **Tutorial disimulado.** La primera partida guía al jugador por el primer piso con las ayudas del HUD que ya
      existen, sin pantallas de texto. (Hecho el 29 oct: `guia.gd`, prueba `--guiado`.)
      **18 nov: ya no es «sin pantallas de texto».** Desde el 15–16 nov todo se explica con ventanas que paran el
      juego (52 en `tutoriales.gd`); la guía (flecha en el suelo, primer piso fácil) sigue. Ver «La primera hora».
- [ ] **La primera hora** (18 nov; sale de leer el código, hay que verlo con jugadores). En Steam se puede devolver
      un juego con menos de dos horas jugadas, y lo primero que se encuentra quien empieza es esto:
      - **Al caer o abandonar se pierde lo no gastado:** los dólares de la partida (desde el 16 nov, M116; antes,
        la mitad), el mutágeno sin gastar, la mochila y el superviviente que se estaba rescatando (`partida.gd`,
        `salvados`). Se queda lo gastado en el ordenador antes de caer, lo guardado en el baúl, las armas mejoradas
        (con un uso menos), los logros con su premio y lo descubierto. La munición se pierde siempre, también al
        ganar. En el reto del día los dólares se guardan pase lo que pase.
      - **La segunda partida puede empezar peor que la primera:** la pistola y los lanzables de regalo son de
        calidad Normal y duran una sola partida; otra pistola cuesta 25 $ y, si se cayó sin gastar, no queda nada;
        sin arma de fuego no cae munición (`armas.gd`, `ui/tienda_armas.gd`). Los precios de la tienda se
        calcularon contando con guardar la mitad de los dólares al caer (comentario de `armas.gd`), regla que ya
        no existe.
      - **Quien se atasca en el primer jefe casi no puede mejorar a Johnny:** el mutágeno solo se guarda al ganar,
        una planta baja da unos 47–50 y los puntos cuestan 25, 50, 75, 100 y 125 (`talentos.gd`). El cartel de
        derrota enseña los dólares perdidos, pero no el mutágeno perdido (`ui/menus.gd`).
      - **El primer jefe se sortea entre los cuatro del edificio** (`partida.gd`, `orden_jefes.shuffle()`), y ni
        las pruebas ni el bot lo han probado así: ponen siempre a la portera la primera
        (`pruebas/prueba_comun.gd`). En la única comparación que hay (planta 2, antes de la rebaja del 20 %), el
        bot no ganó ni una vez al Glotón, al jefe de bomberos, al informático ni a la directora, y ganó siempre al
        cocinero, a la modista y al becario: la dificultad de una partida depende mucho del sorteo. Lo más
        barato: fijar el primer jefe (o el orden, de fácil a difícil) mientras el edificio no se haya completado
        nunca, y dejar el sorteo para después.
      - **Las ventanas:** en la primera partida no se sale de la sala de mantenimiento sin abrir cinco cosas y los
        seis programas del ordenador: 11 ventanas de tutorial, más «Cómo se juega», «Lanzables» y la introducción
        (`partida.gd`, `falta_sala`; `mapa/ordenador.gd`, `falta_ver`). Son cortas (unas 590 palabras entre
        todas), se cierran en medio segundo y se pueden apagar, pero vienen encendidas; en la primera planta
        pueden salir unas 15 más, y todas paran el juego. El aviso «¡¡¡MEJOR INVESTIGO UN POCO MÁS!!!» no dice qué
        falta, y uno de los «!» está en unos trasteros que en la primera partida están vacíos. Idea: salir al
        pasillo con lo mínimo y enseñar cada mueble la primera vez que sirva para algo.
      - **A favor:** la primera planta guiada está suavizada a propósito (sin evento, un primer piso con 3
        durmientes flojos, vendas seguras, flecha en el suelo), hay cuatro ayudas, «Continuar partida» y «Jugar
        otra vez» a un clic, y una partida perdida cuesta menos de 4 minutos.
- [ ] **Variedad entre partidas** (18 nov). Los planos y los muebles son fijos: el piso de los Apartamentos es
      siempre el mismo (se sorteaba hasta el 25 oct, `mapa/apartamento.gd`), cada tienda del Centro tiene su plano y
      los departamentos de la Torre toman prestados los de las tiendas (`mapa/tienda.gd`). Lo que sí cambia de una
      partida a otra: el jefe de cada planta y su puerta, qué tiendas o departamentos tocan, cuántos durmientes y de
      qué tipo, quién lleva la llave, a quién se rescata y el evento. Dentro de la partida se decide poco: 8
      efectos secundarios (se llevan 4 como mucho), 3 eventos con un 25 % por planta, y las armas se compran (solo
      se encuentra la Épica de la joyería, en el Centro). Preguntar a los probadores si a la cuarta partida les
      parece repetido antes de ampliar: lo barato es doblar los efectos secundarios y añadir algún evento; lo caro,
      planos nuevos. Ojo: el tráiler promete «Nunca es el mismo edificio».
- [ ] **El Centro y la Torre, sin probar por nadie más** (18 nov). Todas las partidas enteras del bot son de los
      Apartamentos (no sabe jugar la Torre), y la tanda de antes de versión no pelea con el bombero, el cocinero, la
      modista, la mascota, la directora, el presentador ni el becario. Que dos tercios del juego funcionen de
      principio a fin depende hoy de lo jugado a mano por los dos.
- [ ] **Horas de juego.** Un roguelike de precio bajo se espera que dé 8–15 horas hasta verlo todo. Lo barato es
      multiplicar lo que ya hay: niveles de ascensión (modificadores de dificultad acumulables, como Slay the
      Spire), los supervivientes rescatados como personajes jugables con su arma inicial, desbloqueos a largo plazo.
      Lo caro es un tercer edificio.
      **18 nov:** el tercer edificio (Torre Velaria, 5 nov) y los niveles de ascensión (5 mejoras del VD-7 por
      edificio, 16 nov) ya están hechos; de lo propuesto solo quedan los supervivientes como personajes jugables.
      Sobre el papel hay contenido de sobra (llenar el árbol cuesta 7.800 de mutágeno y una partida ganada
      limpiándolo todo da 300–340: entre 23 y 26 victorias), pero **nadie ha medido las horas**: el bot solo ha
      medido la primera planta (de 2 a 4 minutos) y una segunda, y no ha ganado nunca una partida. Lo único seguro
      es el mínimo: tres victorias y dos partidas de vuelta, porque la página 5 del dosier solo sale con el edificio
      ya completado y sin dosier y vídeos no se abre el siguiente (`edificios.gd`, `historia.gd`). Los niveles del
      VD-7 no dan premio; pensar si deben dar algo.
- [ ] **Sensación al jugar.** ~~Parada de un fotograma al golpear; sonidos con variaciones (que no suene el mismo
      archivo doscientas veces)~~ (hechas el 29 oct: `temblor.gd` y `sonido.gd`, prueba `--sensacion`); ~~música por capas que suba en hordas y jefes~~ (hecha el 29 oct: `sonido.gd`, prueba `--musica`); ~~pantalla de muerte que diga por qué
      has muerto y qué has desbloqueado, con "Otra vez" a un clic~~ (hecha el 29 oct: `menus.gd`, prueba `--derrota`); menú con algo de vida.
      (18 nov: el menú sigue quieto.)
- [ ] **La música procedural a largo plazo.** Comprobar que no cansa tras diez horas; si cansa, temas fijos para
      menú, jefes y final.
      (18 nov: hay 6 canciones y un único tema para los 15 jefes. Opciones → Audio tiene un solo volumen para todo:
      falta separar música y efectos.)
- [ ] **Accesibilidad.** ~~Sacudida de pantalla~~ (hecha el 29 oct: «Temblor de pantalla» en Opciones → General,
      `temblor.gd`; quita también el parón de los golpes) y parpadeos ajustables (~~aviso de fotosensibilidad~~: hecho el 11 nov, al abrir el juego, `aviso_luces.gd`; los parpadeos
      siguen sin ajuste), ~~texto
      legible a 1280×800 (Steam Deck)~~ (hecho el 9 nov: a ×1 las minúsculas medían 7 píxeles y Valve pide 9; ahora en
      pantallas que irían a ×1 la imagen crece lo justo, ×1,25 en la Deck, y miden 9. `pantalla.gd`; con `--deck`
      cualquier prueba se ve a 1280×800; revisados menú, Opciones, HUD, inventario, baúl, tiendas, ordenador, dosier,
      pausa y derrota, también en alemán y chino), charcos verdes y rojos distinguibles sin color, opción de ralentizar
      el juego.
      **18 nov:** siguen pendientes los parpadeos ajustables, los charcos distinguibles sin color y el ralentizar.
      Un apunte nuevo: usar cualquier ayuda quita los logros de esa partida; pensar si el «Disparo asistido», que
      es accesibilidad pura, debe quitarlos.
- [x] **Robustez.** ~~Guardar al cambiar de planta para no perder la partida si se cierra~~ (hecho el 29 oct:
      `partida_guardada.gd`, «Continuar partida» en el menú, prueba `--continuar`); ~~rendimiento con hordas
      grandes en un portátil flojo~~ (hecho el 9 nov, prueba `--horda-grande`: en la web, lo más flojo a mano, 150 zombis
      pasan de 23 a 12 ms por fotograma, de 43 a 81 fps, y 200 de 42 a 20 ms; allí pesa dibujar, no pensar. La sombra es
      una imagen y se dibuja por debajo de todos, junta; el shader de cada zombi no se toca sin fuego, ácido ni vómito. Sin
      cambiar cómo se mueven: bajar `max_neighbors` no ganaba nada); ~~cero errores en consola en una partida entera~~ (hecho el 9 nov: la
      prueba larga pasa con 0 errores y 0 avisos; lo dice «Registro al cerrar» de `registro.gd`); ~~archivo de registro que el
      jugador pueda mandar cuando algo falle~~ (hecho el 9 nov: `registro.gd`; el 10 nov su botón dio paso a «Contáctanos», `docs/MENSAJES.md`); ~~pruebas automáticas (`--captura`) antes de cada versión~~ (hecho el 9 nov:
      `py tools/antes_de_version.py`, la larga y 15 cortas en unos 5 minutos).
      **18 nov, matices** (la base es buena; esto es lo que le falta):
      - **El rendimiento «en un portátil flojo»** se midió en la web y en el equipo de siempre. En una gráfica
        integrada o en una Steam Deck no hay ninguna medida (ver «Versión de escritorio»).
      - **«TODO BIEN» comprueba menos de lo que parece.** `antes_de_version.py` (hoy 18 pruebas, no 15) da una
        prueba por buena si se cierra sola, sin `ERROR DE LA PRUEBA` ni `SCRIPT ERROR` y con «0 errores»: no
        compara lo obtenido con lo «esperado» (en las pruebas hay 12 llamadas a `fallar()` frente a unas 1.480
        líneas que imprimen «esperado») y lanza el editor, no el `.exe`. En la tanda del 17 nov
        (`capturas/antes_de_version/`) hay al menos ocho líneas que no coinciden y pasó igual: los precios de la
        tienda de armas (160, 160 y 120 frente a 60, 60 y 45) y el baúl y las colecciones en `larga.txt`; «8
        logros» frente a 9 y varias metas en `logros.txt`; el portapapeles en `registro.txt`; y el dibujo del
        superviviente en `rescate.txt`. Unas serán «esperados» sin poner al día y otras pueden ser fallos de
        verdad: hay que mirarlas una a una y hacer que una diferencia haga fallar la prueba.
      - **El guardado** se escribe de forma segura (temporal, copia `.bak` y tres huecos), pero **no lleva número
        de versión** (`guardado.gd`; la partida a medias sí, `VERSION := 1`) y ya hubo dos cambios que tiraron
        progreso de guardados viejos (el árbol de talentos el 15 nov y los récords del reto el 16). Antes de que
        juegue nadie de fuera: `version` en el guardado y pasos de adaptación numerados. Después de vender, ningún
        cambio que quite progreso sin compensar. Si el archivo y su copia están rotos, hoy se empieza de cero sin
        avisar.
      - **El registro ya no se puede mandar:** su botón se quitó el 10 nov y «Contáctanos» envía solo el texto,
        sin versión. Lo mínimo sin tocar la privacidad: añadir al mensaje la versión del juego y un botón para
        abrir la carpeta del registro.
      - **Versiones:** 0.1.0 desde el 9 nov, sin etiquetas en git y sin verse dentro del juego; el `.exe` se
        exporta de la carpeta de trabajo tal como esté, con los cambios a medias de quien esté trabajando. Hace
        falta una rutina mínima: subir el número, pasar las pruebas, exportar desde una copia limpia del commit,
        etiqueta `v0.x.y` y la versión en una esquina del menú.

## 3. Lo de fuera del juego

- [ ] **Página de Steam con meses de antelación.** Se abre antes de salir para juntar listas de deseos. Hace falta:
      cápsula (ilustración, no captura), 5–10 capturas buenas, tráiler de 30–60 s, descripción en inglés y
      español, etiquetas bien puestas.
      **18 nov: no hay nada hecho.** Conviene hacerlo cuando el aspecto del juego y el nombre estén quietos, no antes.
      - **Cápsulas.** Steam pide cuatro de tienda (cabecera 920×430, pequeña 462×174, principal 1232×706 y
        vertical 748×896) y cuatro de biblioteca (600×900, 920×430, fondo de 3840×1240 sin texto y logo con fondo
        transparente). Solo pueden llevar dibujo y el nombre del juego. La materia prima es la ilustración del
        menú (`assets/sources/menu-fondo-gpt.webp`, 1536×1024) y el título: cuenta el juego de un vistazo, pero es
        una imagen de IA y es donde más se nota (apartado 4); la vertical y el fondo de biblioteca piden otra
        composición.
      - **Capturas.** Mínimo 5, en 16:9 y de 1920×1080, con al menos 4 aptas para todos los públicos. Las fotos de
        `--captura` no valen tal cual: salen a 1239×640, son escenas de prueba, Johnny lleva un traje distinto en
        cada una y la carpeta se vacía con cada prueba. Se sacan jugando el `.exe` a pantalla completa en un
        monitor Full HD (×1,5) o con la herramienta del tráiler (960×540 por 2). Enseñar jefes, centro comercial,
        torre y el ordenador; los pisos de los Apartamentos salen casi negros en miniatura (del 57 al 83 % de la
        imagen).
      - **Tráiler.** La herramienta existe (`docs/TRAILER.md`), pero no hay vídeo grabado y el guion es del 29
        oct: rótulos fijos en español (Valve pide que el vídeo base sea el inglés), solo los Apartamentos y dos
        jefes, abre con Johnny andando por la sala (el primer disparo llega hacia el segundo 4–5), acaba con el
        logo viejo y promete «Nunca es el mismo edificio», que ya no es verdad. Es probable que la tienda del
        ordenador salga cortada (pide 556 de alto y el tráiler graba a 540).
      - **Texto.** No existe la descripción corta ni la larga en ningún idioma, ni la frase de venta. El gancho
        está (eres el conserje y te toca limpiar el edificio, empezando con la fregona), pero ni el nombre ni las
        capturas lo cuentan. Este texto sí conviene que lo lea un nativo.
      - **Listas de deseos.** El umbral de «Popular Upcoming» ya no son 7.000: Valve cambió esa lista en junio de
        2026 y las estimaciones hablan del orden de 100.000 (Valve no publica la cifra). Un juego modesto arranca
        con decenas o pocos cientos de listas y suma de 0 a 120 por semana; en el Next Fest de febrero de 2026, los
        juegos que llegaron con menos de 1.000 listas ganaron unas 320 de mediana. De cada 100 listas suelen salir
        de 10 a 15 ventas la primera semana, con diferencias enormes entre juegos. Lo habitual es abrir la página
        unos seis meses antes de salir.
- [ ] **Demo.** Un edificio limitado, con el progreso que pase al juego completo. Es la forma más barata de
      conseguir listas de deseos en el Steam Next Fest.
      **18 nov:** hoy la web ya da el juego completo. Para una demo hace falta un modo demo en el código (un preset
      con `custom_features="demo"` y `OS.has_feature("demo")` para cerrar el segundo y el tercer edificio). «Que el
      progreso pase al juego completo» solo sale gratis con una demo de Steam hecha del `.exe`, que guarda en la
      misma carpeta; en la web el guardado vive en el navegador y no se puede llevar al `.exe`. En itch.io un juego
      de navegador solo admite donativos (para ponerle precio hay que subirlo como descargable), pero la web cabe
      en sus límites y sirve de demo y para las pruebas; dentro de su marco, Esc saca de la pantalla completa
      (`docs/WEB.md`). Los portales web con anuncios no encajan tal cual por el peso (Poki recomienda de 5 a 8 MB;
      CrazyGames, 50 MB como máximo).
- [ ] **Dónde contar el juego.** Cuenta en una red (la que el equipo vaya a mantener de verdad), gifs cortos de
      cosas que llamen la atención (jefes, armas creadas, hordas), Discord pequeño para los probadores.
      (18 nov: sin empezar.)
- [ ] **Lo legal y de cobrar.** Cuenta de Steamworks; darse de alta como autónomo o empresa para poder facturar;
      formulario fiscal de Valve (W-8BEN); el IVA lo gestiona Valve. Revisar licencias de todo lo que no es
      nuestro: términos comerciales de PixelLab, fuentes, sonidos y su origen (la letra de los jefes, Jersey 25,
      es OFL: se puede vender, pero su licencia `assets/fuentes/jersey-25-OFL.txt` va con el juego y sale en los
      créditos). Clasificación por edades gratis desde Steam (cuestionario IARC). Créditos: hechos (29 oct), en
      Opciones → Créditos, con las letras, Godot y las herramientas (PixelLab, Claude) y todas las licencias; falta la línea
      de quién ha hecho el juego (`AUTORES`, en `opciones.gd`).
      **18 nov** (información general: que lo confirme una gestoría antes de dar ningún paso):
      - **Steam.** 100 $ por juego, no reembolsables: se recuperan en el pago siguiente a llegar a 1.000 $ de
        ingresos brutos ajustados. Un único titular, con la cuenta bancaria a su nombre. Entre pagar la cuota y
        poder publicar ese juego hay 21 días de espera, la página tiene que estar pública como «Próximamente» al
        menos dos semanas y la verificación fiscal puede tardar hasta 30 días.
      - **Darse de alta.** No hay un mínimo oficial de ingresos por debajo del cual no haga falta: depende de que
        la actividad sea habitual, y en Hacienda el alta (modelo 036) va antes de empezar. La cuota de autónomo
        más baja de 2026 sale a unos 206 € al mes (solo si se prevé ganar 670 € netos al mes o menos) y la tarifa
        plana de inicio, a 88,64 € al mes durante 12 meses: unos 2.470 € o unos 1.060 € al año, más la gestoría.
        Preguntar también cómo repartir entre los dos lo que cobre uno.
      - **Licencias y lo hecho con IA:** revisado, en el apartado 4. Lo de PixelLab, las letras y los sonidos sale
        bien; faltan ChatGPT y Gemini en los papeles y un aviso de licencia MIT.
      - **Clasificación por edades.** No es el cuestionario IARC, sino la encuesta de contenido del propio Steam
        (no hay que meter en Steam una nota USK sacada por IARC en otra tienda). En Alemania, desde el 15 nov
        2024, un juego sin clasificación no se enseña. Lo que vio la revisión para declarar: violencia frecuente
        contra durmientes con forma humana, sangre que mancha suelos y paredes, un enemigo corriente con aspecto
        de chaval, jeringas y pastillas inventadas y dos palabras malsonantes suaves. No hay opción para quitar la
        sangre.
      - **Privacidad.** «Contáctanos» manda solo el texto, pero el servidor usa la IP una hora para limitar el
        abuso, y el mensaje se guarda como aviso de GitHub y lo lee una herramienta de IA. Falta un aviso corto
        en la pantalla («no escribas datos personales; tu mensaje se guarda y lo leemos nosotros y una
        herramienta de IA») y una página de privacidad enlazada desde la tienda.
      - **Créditos.** Faltan `AUTORES`, ChatGPT y Gemini como origen de dibujos, los efectos (pixelfx y Sprite
        Fusion) y una línea de música y sonidos. Ya no llevan «todas las licencias»: falta el aviso MIT.
      - **El buzón y la web** cuelgan de una dirección `vercel.app` escrita dentro de cada `.exe` (`contacto.gd`),
        en una cuenta personal: pasarla a un dominio propio antes de vender, para poder mover el servidor sin
        romper las copias vendidas. El plan gratuito de Vercel (Hobby) es solo para uso personal o no comercial y
        puede cerrar un proyecto sin aviso: mirar qué plan tiene. La llave de GitHub del buzón caduca al año.
- [ ] **Precio y salida.** Con dos edificios, un Early Access honesto es defendible; si se sale completo, mejor
      con tres. Descuento de salida del 10–20 %.
      **18 nov:** ya hay tres edificios, así que la duda cambia. El acceso anticipado gasta el lanzamiento: entre
      los juegos que salieron de él en 2025 habiendo vendido más de 5.000 copias, solo el 20 % ingresó más en el
      primer mes de la versión 1.0 que en el primero del acceso anticipado, y tiene más devoluciones (12,4 % frente
      a 8 %, según una encuesta de GameDiscoverCo). El precio de 4,99 a 7,99 € es el normal del nicho; por debajo
      de 4 € casi ningún juego parecido pasa de 50 reseñas. Las cuentas, en el apartado 5.

## 4. Lo hecho con IA y las licencias (18 nov)

Casi nada del juego es «de otra persona», pero casi todo lo que el jugador ve, lee y oye está hecho con IA, y eso
tiene papeles que poner en orden.

| Qué | De dónde sale | Permiso | Qué falta |
|---|---|---|---|
| Personajes, animaciones, muebles, iconos, la letra de la interfaz y el gruñido de los botones | PixelLab (registro en `assets/pixellab.json`) | Sus condiciones (30 oct 2026) dicen que lo creado es del usuario y se puede usar comercialmente, sin distinguir planes; prohíben entrenar otros modelos con las imágenes y no dan garantías | Guardar una copia fechada de las condiciones |
| Fondo y título del menú, cinco zombis, tres supervivientes, armas de la tienda, iconos, muebles, puertas, escaparates, neones, el helicóptero y el logo de Velaria, entre otros | ChatGPT (más de 260 commits lo nombran desde el 28 oct; 17 herramientas `tools/*_gpt.py`) | Las condiciones europeas de OpenAI (16 ene 2026) dicen que el resultado es del usuario y se puede vender; no se puede presentar como hecho a mano | No hay registro de cuenta, plan ni textos pedidos, como sí lo hay de PixelLab. No sale en los créditos. Confirmar que las fotos de partida son propias (`assets/sources/puerta-metal-foto.webp` parece de catálogo) |
| Suelos y paredes del baño y suelo de mantenimiento | Gemini (`docs/FONDOS.md`) | Sin mirar | Leer sus condiciones. No sale en los créditos |
| Efectos (explosión, fogonazos, chispas, escudos, hielo; unas 170 hojas) y `scripts/impacto.gd` | pixelfx, de Patch, y Sprite Fusion, de Hugo Duprez: licencia MIT | Permite vender; pide que el aviso de copyright y el texto del permiso vayan con las copias | Añadir los dos avisos a Licencias (`texto_de_licencias()` en `opciones.gd`) y a los créditos, y un archivo de licencia en `tools/pixelfx/` |
| Música (6 canciones, 11 `.ogg`) y 84 efectos de sonido | Código propio (`tools/*.mjs`, `scripts/sonido.gd`), compuesto en sesiones de Claude. No hay nada bajado de internet | Ver la duda de Claude, abajo | Una línea en los créditos |
| Código, textos, historia y las seis traducciones | Con Claude | Ver la duda de Claude, abajo | Aclarar la duda |
| Cinco letras ajenas y el motor Godot | Licencias OFL 1.1 y MIT | Bien resuelto: citadas, y sus licencias viajan en el `.exe` y se leen en el juego | Nada |

- **La declaración de IA.** En la encuesta de contenido de Steam hay que describir lo generado con IA que va dentro
  del juego y que el jugador ve, oye o lee: dibujos, sonido, textos y traducciones. Las ayudas para programar no
  son el objeto de esa sección. Lo declarado se enseña en la página de la tienda, y itch.io pide marcarlo también.
  Aquí toca declarar los dibujos (PixelLab, ChatGPT y Gemini), el sonido (el gruñido de PixelLab y la música,
  compuesta con Claude y sintetizada con código), los textos y la historia, y las seis traducciones. Escribirla
  ya, concreta y con la verdad (qué se generó, con qué herramienta y qué se retocó a mano), y que los créditos
  digan lo mismo.
- **La duda de las condiciones de Claude.** Las condiciones de consumo de Anthropic para residentes en el Espacio
  Económico Europeo y Suiza (en vigor desde el 8 oct 2025), que según su web rigen los planes Pro y Max también al
  usar Claude Code, incluyen dentro de su apartado de garantías y limitación de responsabilidad un párrafo
  titulado «Non-commercial use only», en el que el usuario acepta no usar los servicios con fines comerciales o
  de negocio. Esas mismas condiciones ceden al usuario lo que produce Claude. No se ha encontrado ninguna
  aclaración oficial sobre si un particular europeo puede vender lo hecho con su suscripción. La vía que sí está
  escrita para uso comercial es la API o los planes Team y Enterprise, que van por las condiciones comerciales.
  Antes de cobrar: mirar con qué plan se ha trabajado, preguntarlo por escrito a Anthropic (o pasar el trabajo a
  esa vía) y guardar la respuesta.
- **Derechos sobre lo generado.** La Oficina de Copyright de EE. UU. dijo el 29 ene 2025 que lo generado solo con
  IA no tiene derechos de autor, y que sí se protege lo que una persona añade, cambia u ordena de forma creativa.
  En la práctica: los dibujos tal cual salen los podría copiar cualquiera; el juego como conjunto, su código y lo
  retocado a mano sí son propios. Un motivo más para no tener el repositorio abierto.
- **Nombres ajenos dentro del juego.** Un arma se llama «MP5» (nombre de un producto real) y una descripción en
  inglés dice «taser» (marca registrada). Cambiarlos por «Subfusil» / «SMG» y «stun gun» cuesta poco.

## 5. El mercado, con números (18 nov)

Todo son estimaciones a partir de las reseñas públicas de Steam; nadie publica sus ventas.

- **El rincón exacto** (juegos de pago con las etiquetas «roguelike de acción», «zombis» y «pixel art», salidos
  entre enero de 2025 y agosto de 2026): 47 juegos. 22 no llegan a 10 reseñas, la mitad no pasa de 13 y solo 5
  pasan de 200. Contado dos veces, por separado, con el mismo resultado.
- **Con editor o sin él:** el juego típico sin editor tiene 7 reseñas; con editor, 104. De los 5 que pasan de 200,
  cuatro tienen editor y el quinto es un estudio veterano. Con una demo y datos de jugadores se puede intentar
  buscar uno.
- **En todo Steam:** casi la mitad de los juegos de 2025 (9.269 de 19.008) tenía 10 reseñas o menos.
- **Lo que llega por copia:** de una copia de 5,99 € vendida en España a precio completo, unos 3,5 € (3,2
  contando devoluciones). De media mundial en el primer año, con rebajas y precios regionales, unos 2,3 € (de 2,0
  a 2,8).
- **El aviso de IA:** los juegos que lo llevan reciben de media alrededor de la mitad de reseñas que otros
  parecidos (dos estudios de 2026, que no demuestran que la causa sea la IA). En el rincón, ninguno de los 14 que
  lo llevan pasa de 33 reseñas. Hay excepciones recientes con dibujos de IA declarados y más de 500 reseñas, casi
  todas con editor. El aviso es cada vez más corriente (cerca de la mitad de los lanzamientos de octubre de 2026,
  según un recuento no oficial).
- **Referencias honradas** para dos autores nuevos: Letifer (4,99 €, 74 reseñas en diez meses) y DREADMARCH
  (4,99 €, 24 en seis meses). Dead Estate, OTXO y Whisper Mountain Outbreak tienen editor o estudio veterano: son
  el techo, no la referencia. Lanternborn (16 nov 2026, 3,89 €) declara sprites hechos con PixelLab: mirar dentro
  de dos o tres meses cuántas reseñas tiene y qué dicen de sus dibujos.

Escenarios del primer año para un juego de 5,99 €, autoeditado, sin seguidores y con aviso de IA:

| Escenario | Reseñas | Ingreso neto, a repartir entre los dos | Con qué frecuencia |
|---|---|---|---|
| Malo | menos de 10 | de 0 a 700 € | unas 6 de cada 10 veces |
| Normal | de 10 a 49 | de 700 a 3.500 € | 1 de cada 4 |
| Intermedio | de 50 a 149 | de 3.500 a 10.000 € | 1 de cada 15 o 20 |
| Bueno | de 150 a 499 | de 10.000 a 35.000 € | 1 de cada 20 o 30 |

Cómo sale: reseñas por 30 copias (margen de 20 a 50; en juegos muy pequeños lo medido es más bien por 20) por 2,3 €
por copia. Las frecuencias son un juicio a partir de muestras pequeñas, y son ingresos antes de impuestos y gastos.
Con esos números, **en el escenario más probable los ingresos no cubren ni la cuota de autónomo del primer año**
(apartado 3): por eso lo primero son las pruebas gratis con desconocidos y no gastar antes de ver su resultado.

Otras vías, miradas y descartadas por ahora: itch.io (sirve para pruebas y demo; se vende muy poco), portales web
con anuncios (no encajan por peso y son para juegos rápidos y gratuitos), móvil (otro modelo de negocio y cuentas
de pago), consolas, ayudas públicas y editoras (piden estar dado de alta, historial o datos de una demo). Los
concursos españoles con premio en dinero son una apuesta barata, pero muy competida.

## 6. Arreglos pequeños que salieron de la revisión (18 nov)

Para apuntar en `PENDIENTES.md` los que el dueño quiera. Casi todos son de horas.

- **Tecla N en «Elige edificio»** (`ui/menu_principal.gd`): abre los tres edificios también en el juego exportado.
  Ponerle la misma condición que a F10 (`OS.is_debug_build() or captura`).
- **Versión** a la vista en el menú, etiqueta de git por versión y `version` en el guardado.
- **Créditos:** `AUTORES`, ChatGPT y Gemini, los efectos con su aviso MIT, y música y sonidos (apartado 4).
- **Pruebas:** revisar las diferencias del 17 nov, que una diferencia haga fallar la prueba, añadir `--letras` y
  alguna pantalla en `ru`, `de` y `zh_CN` a `antes_de_version.py`, y pasar la larga también contra el `.exe`.
- **Lo que viaja en el `.exe`:** `scripts/pruebas/` (inofensivo hoy; cuando haya logros de Steam, que `--captura`
  no los toque) y `vercel.json` (añadirlo al filtro de exclusión del preset).
- **Textos:** un solo nombre para el Sujeto 1 en ruso y en chino; en inglés, unificar «si caes» y quitar `flat`,
  `centre` y el espacio de «50 %»; «MP5» y «taser».
- **Tráiler:** quitar «Nunca es el mismo edificio», pasar los rótulos por `Idioma.t` y poner el logo nuevo.
- **Primera hora:** enseñar el mutágeno perdido en el cartel de derrota y decir qué falta en el aviso de la sala.
- **Rótulos que se pisan** en el rescate: el nombre del sitio y la cuenta atrás (`ui/cuenta_atras.gd`).
- **Audio:** volumen de música y de efectos por separado.
- **Docs que ya no dicen lo que hace el juego:** `docs/CONTROLES.md`, `docs/BOT.md` y un comentario de `armas.gd`
  (la mitad de los dólares al caer); `docs/ESCRITORIO.md` («unos 150 MB»).
- **Limpieza:** ramas viejas ya incluidas en main, dos copias de trabajo antiguas (unos 800 MB) y las capturas
  sueltas de la raíz.
- **Steam, cuando toque:** GodotSteam para los 84 logros (un solo punto en el código, `Logros.cumplir`); el
  guardado en la nube se activa desde Steamworks sin código (Auto-Cloud sobre `%APPDATA%\Johnny Rush`, solo los
  tres huecos, sin los ajustes ni las copias), pero después de ponerle versión al guardado; y el teclado en
  pantalla para Contáctanos.

## Datos de referencia

| Dato | Referencia (octubre de 2026; revisado el 18 nov) |
|---|---|
| Precio orientativo | 4,99 a 7,99 € (por debajo de 4 € no funciona casi nada parecido) |
| Alta en Steam | 100 $ por juego, no reembolsables; se recuperan al llegar a 1.000 $ de ingresos brutos ajustados |
| Plazos de Steam | 21 días de espera tras pagar y al menos dos semanas de página «Próximamente» |
| Listas de deseos antes de salir | Ya no hay cifra mágica: «Popular Upcoming» pasó de unas 7.000 a unas 100.000 en junio de 2026. Sin seguidores, lo realista es llegar con 1.000–3.000 |
| Duración esperada | 8–15 horas hasta verlo todo (es el objetivo; nadie lo ha medido) |
| Lo que llega por copia de 5,99 € | unos 2,3 € de media (de 2,0 a 2,8) |
| Cuota de autónomo, si hace falta | 88,64 € al mes con tarifa plana (12 meses) o unos 206 € sin ella |

## Pendiente de decidir (preguntar al dueño cuando toque)

- Nombre definitivo del juego (y si el subtítulo debe contar lo del conserje).
- Salir completo o en Early Access; con dos o tres edificios (18 nov: ya hay tres).
- Quién figura como vendedor en Steam (uno de los dos, o una empresa de ambos) y cómo se reparte (18 nov: es lo
  primero).
- Qué red se mantiene para contar el juego.
- Si se contrata a alguien para la cápsula y el tráiler o se hace en casa (la cápsula es donde más se nota la IA).
- Qué es la web a partir de ahora (demo, privada para probadores o cerrada) y si el repositorio pasa a privado.
- Una fecha de «página de Steam abierta» y otra de salida, aunque luego se muevan.
- Cuánto se guarda al caer y si el primer jefe se fija en las primeras partidas (con datos de los probadores).
- Si se busca editor cuando haya demo y datos de jugadores.
- Con qué plan de Claude se sigue trabajando lo que se va a vender.

## Fuentes de la revisión del 18 nov

Consultadas el 18 de noviembre de 2026. Las normas cambian: mirarlas otra vez el día que toque cada paso.

- **Steam** (documentación de Steamworks, `partner.steamgames.com/doc/`): `gettingstarted/appfee`,
  `gettingstarted/onboarding`, `gettingstarted/contentsurvey` (y `/germany`), `finance/taxfaq`,
  `store/assets/standard`, `store/assets/libraryassets`, `store/trailer` y `steamdeck/compat`.
- **Condiciones de las herramientas:** `anthropic.com/legal/consumer-terms` y `/commercial-terms`;
  `pixellab.ai/termsofservice`; las condiciones de uso de OpenAI para Europa (16 ene 2026); la licencia de
  `github.com/patch-gg/pixelfx`; las condiciones de Vercel (19 oct 2026).
- **Otras tiendas:** `itch.io/docs/creators/html5` y `/payments`.
- **Autónomos:** tabla de cotización de 2026 de la Seguridad Social (`seg-social.es`, Orden PJC/297/2026).
- **Firma de Windows:** documentación de Microsoft sobre Artifact Signing y sobre la reputación de SmartScreen
  (`learn.microsoft.com`).
- **Derechos de autor e IA:** `copyright.gov/newsnet/2025/1060.html`.
- **Mercado:** la búsqueda pública de Steam por etiquetas (42804, 1659 y 3964); GamingOnLinux con datos de SteamDB
  (12 dic 2025); GameDiscoverCo (devoluciones, feb 2025; acceso anticipado, dic 2025); How To Market A Game (Next
  Fest de febrero de 2026 y el cambio de «Popular Upcoming», jun 2026); el censo de Sulka Haro sobre IA en Steam
  (jul 2026) y el estudio de Game Oracle recogido por Notebookcheck (jun 2026).
