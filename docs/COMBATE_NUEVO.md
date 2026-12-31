# El combate nuevo (rama `combate-nuevo`)

Se lee al seguir con el combate nuevo. Todo va en la rama **`combate-nuevo`**, no en `main`, hasta que el dueño lo dé por
bueno. Sale de la prueba aparte de `poc/combate` (su `LEEME.md`), que al dueño le gustó («más dinámico, bastante mejor»):
el combate de antes le parecía simplón y poco ágil; se busca divertido y dinámico, nada pesado ni tosco.

**Por dónde vamos (31 dic 2026):** fase 1 hecha y subida. **Falta que el dueño la juegue y diga qué le parece**; la fase 2
no se empieza sin su visto bueno.

## Cómo se retoma

1. `git switch combate-nuevo` y `git pull`.
2. Traer lo nuevo de `main` (`git merge origin/main`), a menudo, para que no se separen: el amigo del dueño sigue en `main`.
3. `-- --captura --combate` tiene que decir «TODO BIEN».
4. Para jugarlo: F9 (sala de pruebas), **sin** la ayuda *Disparo asistido* (con ella Johnny pega solo, sin cargar ni embestir).

## Las fases (cada una la prueba el dueño antes de pasar a la siguiente)

| Fase | Qué | Estado |
|---|---|---|
| 1 | Johnny: golpes, esquiva, parry y que se note el impacto. Armas de fuego y lanzables, igual | hecha, sin su visto bueno |
| 2 | Zombis: avisan el golpe con un destello, atacan por turnos, se les puede parar y romper la guardia, y rematar al que la tiene rota. Primero los normales, luego los especiales | por hacer |
| 3 | Árbol de talentos: los de abajo, con su explicación y en los siete idiomas | por hacer |
| 4 | Jefes, uno a uno: qué ataques suyos se pueden parar | por hacer |
| 5 | Dificultad: con el bot (`docs/BOT.md`) y el dueño jugando | por hacer |

## Qué es gratis y qué va al árbol

**Gratis desde la primera partida** (acordado): el combo de cuatro golpes, el golpe cargado, la esquiva que corta el ataque,
el parry básico (para el golpe y nada más), los avisos de los enemigos y el remate al que tiene la guardia rota.

**En el árbol** (acordado, sin hacer):
- *Superviviente*: la esquiva perfecta, que ralentiza el tiempo. Es el talento Reflejos cambiado: cada punto, más cámara
  lenta; y más fácil de alcanzar (hoy pide Corpulento entero, 9 de mutágeno). El golpe en área de Ninja saltaría tras una
  esquiva perfecta.
- *Militar*: el contraataque tras un parry, devolver con el parry lo que lanzan y, arriba del todo, Zafarrancho.

**Sin decidir** (se le preguntó al dueño y quedó pendiente): la **segunda esquiva seguida** y la **embestida** son gratis ahora
y no estaban en lo acordado. Propuesta de Claude: la segunda esquiva, talento barato de Superviviente; el combo, gratis entero.

## Lo que hay hecho (fase 1)

Está en `scripts/personajes/combate.gd` (los números, arriba del archivo), con llamadas cortas desde `johnny.gd` para chocar
poco con lo que se haga en `main`. Controles: `docs/CONTROLES.md`.

- **Cadena:** cuatro golpes, el último en redondo. Cada uno quita una parte del daño del arma (`FUERZA` 0,6); la cadena entera
  de la fregona tumba a un zombi normal. La motosierra va aparte: pocos golpes, lentos y con todo su daño.
- **Cargado:** se llena en 0,42 s; soltado justo al llenarse, «¡JUSTO!», pega más.
- **Imán:** Johnny se gira y se acerca al que tiene delante, si no va andando hacia atrás.
- **Esquiva:** corta cualquier gesto y se pueden dar dos seguidas. Atacar esquivando es la embestida.
- **Parry:** abierto 0,24 s y 0,32 s de espera si falla. De momento para **todo** golpe o proyectil que tenga dueño, también
  los de los jefes, hasta que la fase 4 decida cuáles. No para el agua, el fuego ni las explosiones.
- A los jefes les llega 0,6 del daño de cada golpe (`JEFE`), puesto a ojo hasta la fase 5.
- Asistido, joystick del móvil y bot: encadenan solos, sin cargar ni embestir.
- Lanzar perdió el clic derecho (se queda en Q y LT) y esquivar perdió LB (se queda en A): ahora son del parry.

## Qué preguntarle al dueño cuando lo juegue

- ¿Da tiempo a hacer el parry? (`PARRY`; el zarpazo de un zombi normal avisa entre 0,42 y 0,48 s)
- ¿Los golpes pesan lo justo? (el parón y el temblor: `impacto`)
- ¿Se acerca demasiado solo al enemigo? (`IMAN`)

## Sin probar

Un mando de verdad, un móvil de verdad, la prueba larga y la dificultad con el bot.

## Visto de paso, no es del combate

La prueba `--equilibrio` da dos números distintos de los esperados, igual que con el código de antes: Ajolote 1 cura 0 en
5,3 s (esperado 1) y el ácido del Glotón quema cada 0,3 s (esperado 1,0). Sin mirar si falla el juego o la prueba.
