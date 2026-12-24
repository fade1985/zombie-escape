# Prueba de combate

Un combate nuevo hecho desde cero para ver si gusta más que el del juego. Es un **proyecto de Godot aparte**: tiene sus
copias de los dibujos y la música, no usa nada de `scripts/` y el juego no lo ve (`poc/.gdignore`). Se puede cambiar o
borrar sin miedo.

**Jugar:** doble clic en `JUGAR.bat` (o abrir esta carpeta con Godot). Conviene empezar por el entrenamiento.

## Mandos

| | Teclado y ratón | Mando |
|---|---|---|
| Moverse / apuntar | WASD / ratón | stick izquierdo / derecho |
| Atacar (mantener: cargado) | clic izquierdo, J | X, RT |
| Parry | clic derecho, E, K | RB, B |
| Esquivar | Espacio, Mayús, L | A, LB |
| Zafarrancho | Q, F | Y, LT |
| Arma | 1 2 3, rueda | cruceta |
| Ajustar los números en vivo | F1 | |

## Cómo funciona

- **Amarillo se para, rojo se esquiva.** El suelo se llena y, un instante antes del golpe, destello y campanita: ahí se pulsa.
- **Cadena** de 4 golpes; el cuarto es un molinete que lanza. **Cargado:** manda volando; soltarlo justo al llenarse pega más.
- **Parry → contraataque:** atacar enseguida cruza al enemigo de lado a lado. También devuelve los escupitajos.
- **Esquiva perfecta:** los enemigos van a cámara lenta y Johnny no; atacar es otro contraataque. Esquivar + atacar: **embestida**.
- **Postura** (barra amarilla): llena, el enemigo queda ROTO y atacar es un **remate**. Los parrys la llenan mucho.
- **Choques:** lanzados contra la pared o contra otros, se hacen daño («¡CRAC!», «¡CARAMBOLA!»).
- **Vida naranja:** lo perdido se recupera en parte si se contesta pegando pronto.
- **Ritmo** (D a S): sube variando de jugada, baja al recibir; da algo de fuerza y rapidez y mete la capa intensa de la música.
- **Zafarrancho:** con la barra azul llena, Johnny recorre la pantalla y todos los golpes caen a la vez.
- Contra lo tosco: esquivar y parar cortan cualquier gesto, los botones se recuerdan un instante, el golpe busca a su
  objetivo y un parry que llega 5 centésimas tarde vale.
- Contra aporrear: un zombi que ya está pegando (contorno amarillo) no se corta con golpes de la cadena.

## Dónde está cada cosa

| Archivo (`scripts/`) | Qué es |
|---|---|
| `ajustes.gd` | Los números del tacto (los de F1). F1 los guarda en cada ordenador; los que gusten se copian aquí |
| `jugador.gd` | Johnny: estados, golpes, parry, esquiva, contraataque, remate, zafarrancho y las tres armas |
| `enemigo.gd` | Todos los enemigos y el jefe; lo que cambia de uno a otro, en `TIPOS` |
| `arena.gd` | La sala, las oleadas, los turnos de ataque, el ritmo y el entrenamiento |
| `tiempo.gd` | Parón, cámara lenta, temblor y acercones |
| `particulas.gd`, `tajo.gd`, `aviso.gd`, `sonido.gd`, `hud.gd`, `panel.gd` | Efectos, avisos del suelo, sonidos, marcador y F1 |
| `prueba.gd` | El jugador automático |

## Probar

`"<Godot>_console.exe" --headless --fixed-fps 60 --path poc/combate -- --bot --olas 6 --maestria 0.9` (0 = solo aporrea,
1 = lo para todo), `-- --entreno`, `-- --mandos`; con `--fotos <carpeta>` y sin `--headless`, guarda fotos. Lo que se
busca: que con maestría 0 se pierda hacia el jefe y con 0,9 se reciban pocos golpes. Si toca un guion, la salida dice `SCRIPT ERROR`.

Los textos están solo en español a propósito: no pasan por `Idioma.t` hasta que se decida llevarlo al juego.
