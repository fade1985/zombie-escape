# El trailer

El trailer lo graba el propio juego: Johnny juega solo una serie de escenas preparadas, con los textos en pantalla,
y al final sale el logo. Así sale siempre igual de limpio y se vuelve a sacar con un comando cada vez que cambien
los dibujos.

## Sacarlo

Desde la carpeta del juego:

```
py tools/trailer.py
```

Tarda unos 6-10 minutos (el Movie Maker de Godot graba fotograma a fotograma, más despacio que de verdad) y deja en
`exportar/trailer/` (no va en git):

- `trailer.mp4`: el trailer, 1920×1080 a 60 fps, con los sonidos del juego y la canción «Turno de noche».
- `trailer.gif`: 6 segundos de pelea, pequeño, para redes y la página de Steam.
- `fotogramas/`: lo grabado, por si se quiere montar otra vez (`py tools/trailer.py --montar`, en segundos) con otra
  música u otro volumen. Ocupa unos gigas: se puede borrar.

Para verlo sin grabar (con la ventana normal, para probar cambios): `"<Godot>_console.exe" --path . -- --captura --trailer`.

## Cómo va

- **Las escenas y los textos:** `scripts/pruebas/trailer.gd` (`grabar_trailer()`), una escena detrás de otra. Cada
  una monta un sitio (`entrar()`), le mete zombis (`soltar_zombis()`), le da un arma a Johnny y pone su texto
  (`rotulo()`). Johnny va en el modo asistido (apunta y dispara solo), con munición sin fin y sin poder caer.
- **La pantalla:** 960×540 (16:9, lo que piden Steam y YouTube) agrandada por 2. `tools/trailer.py` lo pone en un
  `override.cfg` mientras graba y lo quita al acabar.
- **El sonido:** en el trailer suenan los efectos (la prueba normal va sin sonido) y la música se apaga: la pone el
  montaje entera, sin cortes entre escenas.

## El guion de ahora

| Texto | Lo que se ve |
|---|---|
| Eres Johnny. El conserje. | La sala de mantenimiento, con la fregona |
| El edificio está infestado. | Un piso a oscuras, con la linterna, y zombis |
| Limpia piso a piso. | Una habitación llena y la escopeta |
| Busca armas. | El bate y la MP5 |
| Compra lo que necesites. | La tienda del ordenador; luego el lanzallamas, el lanza ácido y el lanza rayos |
| Guarda lo que encuentres. | El inventario |
| Sobrevive a ellos. | El Glotón (con su presentación) y el Gymbro |
| Nunca es el mismo edificio. | Cuatro pisos distintos, muy seguidos |
| *(logo)* Próximamente en Steam | — |

No sale nada de fabricar armas (el banco quedó con dos recetas: no se anuncia).

## La intro de Kling (en marcha, 17 dic)

Una intro de 34 s hecha con vídeos de Kling, distinta del trailer grabado: cuatro vídeos cortos (Kling se pierde en
uno largo) que acaban **en la imagen del menú**, para pasar de la intro al menú sin corte. Kling no pinta el logo (deforma
las letras): se pone encima el de verdad (`assets/ui/logo.png`) en los 3 últimos segundos, con el rayo del final.

| # | Dura | Qué pasa |
|---|---|---|
| 1 | 10 s | La ciudad bajo la lluvia, el edificio infestado, el coche de policía |
| 2 | 10 s | Johnny se aprieta la cinta roja y tumba al primer zombi con la fregona |
| 3 | 8 s | Escopeta, lanzallamas y el Glotón rompiendo la pared |
| 4 | 6 s | Desde un plano abierto de la calle, la cámara se acerca hasta quedar en la imagen del menú; encima, el logo |

**Las imágenes de inicio** (Johnny tiene que ser el mismo en todo, así que Kling anima desde una imagen y no se lo
inventa): las tres primeras, de GPT con el fondo del menú de modelo (`assets/sources/intro-gpt/`, `*-gpt.webp`); la
cuarta empieza en el fondo del menú ensanchado por GPT y acaba en el propio fondo del menú. `py tools/intro_gpt.py` las reduce «como los muebles» a 480×270 (el tamaño de píxel del
menú) y las deja a 1920×1080 en `*-kling.png`, que son las que se suben.

**Los vídeos** (Kling, «imagen a vídeo», 16:9, con sonido; el modelo 4.5 Preview si la cuenta lo tiene; la cuenta
gratuita saca 480p y 10 s como mucho). Los textos, en inglés:

- **1.** Detailed 16-bit pixel art animation with visible square pixels and the same palette as the first frame; rain falls the whole time. 0–4s: slow crane down from the sky toward the red brick apartment building while lightning flashes once behind the clouds. 4–7s: cut to a medium shot of one green-lit window; dark zombie silhouettes slam against the glass and a bloody hand slides down the pane. 7–10s: cut to street level: an abandoned police car seen from the side, its rear on the left and its front with the headlights on the right, only the driver's front door open (hinged at the front of the car, next to the windshield), red and blue lights spinning, rain bouncing off the hood, the building entrance crossed with yellow caution tape and glowing green from inside. Sound: heavy rain, distant thunder, muffled zombie groans, a police siren winding down. No text, no subtitles, no logos.
- **2.** Detailed 16-bit pixel art animation with visible square pixels and the same palette and character as the first frame. 0–3s: extreme close-up of his hands pulling the knot of the red headband tight while the ceiling light flickers. 3–6s: cut to a low tracking shot of his brown boots stepping forward through a puddle, the mop head dragging behind. 6–10s: cut to a wide corridor shot with a locked camera: three zombies lurch out of the apartment doors toward him; he spins the mop like a staff and knocks the first zombie to the floor with a splash of green slime. Sound: dripping water, buzzing fluorescent tube, heavy footsteps, a wet thud. No text, no subtitles, no logos.
- **3.** Detailed 16-bit pixel art animation with visible square pixels and the same palette and character as the first frame. 0–3s: locked over-the-shoulder shot; he fires the shotgun three times, each muzzle flash lights the hallway and the zombies are blown backwards. 3–5s: cut to a side shot; he sweeps a flamethrower across the corridor and orange fire fills the frame. 5–8s: cut to a frontal shot with a strong camera shake: the wall at the end of the corridor bursts apart and an enormous bloated glutton zombie boss with a swollen grey-green belly and a gaping mouth with a long tongue roars straight at the camera as dust and debris fly. Sound: shotgun blasts, the roar of flames, a deep monstrous roar, crumbling concrete. No text, no subtitles, no logos.
- **4.** (imagen de inicio `4-menu-kling.png` y de final `4-menu-final-kling.png`) Detailed 16-bit pixel art animation with visible square pixels; start exactly on the first frame and end exactly on the last frame. One slow, steady push-in from the wide street view to the closer shot of the janitor facing the building, settling still on the last frame. The whole time: rain falls and ripples in the puddles, the street lamp flickers, the police car lights spin and reflect red and blue on the wet ground, zombie silhouettes move behind the green windows, the ends of the janitor's red headband flutter in the wind. One lightning flash in the last second. Sound: rain, distant siren, low groans, one thunder clap at the end. No text, no subtitles, no logos.

**Ojo con el coche de policía del vídeo 1:** en la primera toma Kling le dio la vuelta (morro a la izquierda) y dejó la
puerta abierta detrás, como si se abriera al revés (el dueño). El texto de arriba ya dice hacia dónde mira y qué puerta
está abierta, como en el menú (detrás a la izquierda, morro a la derecha, la puerta del conductor abierta).

**El montaje:** con música del juego (`jefe-de-planta-intensa` o `turno-de-noche`) y los cortes en los golpes. Cada vídeo
se encoge a 480×270 y se agranda sin filtro, para que todo quede con píxeles de verdad aunque Kling los suavice.
