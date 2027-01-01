"""El cazador a 48 px: el candidato que eligió el dueño (el 10 de la lámina, A09; 1 ene 2027), con los ojos morados como los demás
durmientes (salieron grises) y la sombra de debajo en verde. py tools/durmiente_cazador_48_elegido.py -> elegido-A09.png"""
from PIL import Image
D = 'assets/sources/durmiente-cazador-48/'
CLARO, OSCURO = (190, 110, 255), (122, 40, 205)
PIEL, SOMBRA, HONDA = (113, 128, 86), (80, 92, 51), (62, 72, 40)
PINTA = {(28, 22): CLARO, (29, 22): OSCURO, (34, 22): CLARO, (35, 22): OSCURO,
         (28, 23): SOMBRA, (29, 23): HONDA, (30, 23): PIEL, (33, 23): PIEL, (34, 23): HONDA, (35, 23): SOMBRA}

i = Image.open(D + 'tanda1/A09.png').convert('RGBA')
for donde, color in PINTA.items():
    i.putpixel(donde, color + (255,))
i.save(D + 'elegido-A09.png')
