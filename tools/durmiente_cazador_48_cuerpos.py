"""Los cuerpos caídos, de frente y de espaldas, del cazador a 48 px (1 ene 2027), sobre lo que dio transfer_outfit (cuerpo-a-tamano/s2 y n0):
la piel, como de pie; de espaldas, sin orejas; y nuestras hachas junto a las manos. Salen s.png y n.png (y pie-south y pie-north), en lienzo de 96:
son el final y el principio de las dos caídas."""
import os
import sys
sys.path.insert(0, os.path.dirname(__file__))
from PIL import Image
from hacha_cazador_48 import cambia
B = 'assets/sources/durmiente-cazador-48/'
K = B + 'cuerpo-a-tamano/'
NADA, NEGRO = (0, 0, 0, 0), (5, 2, 2, 255)
IZQ, DER, ABAJO = (-1, 0), (1, 0), (0, 1)
MANOS = {'s': (25, 67), 'n': (21, 66)}                      # la de la izquierda; la otra, en espejo

for de, a in (('s2', 's'), ('n0', 'n')):
    i = Image.open(K + de + '.png').convert('RGBA')
    c = i.crop(i.getbbox())
    s = Image.new('RGBA', (96, 96))
    x0 = 48 - c.width // 2
    s.paste(c, (x0, 82 - c.height))
    p = s.load()
    for y in range(96):
        for x in range(96):
            r, v, z, t = p[x, y]
            if t < 128:
                p[x, y] = NADA
            elif v > r + 15 and v > z + 15:                 # la piel, el verde de cuando está de pie
                if a == 'n' and y > 68 and 34 < x < 62:     # las orejas, fuera
                    p[x, y] = NEGRO
                else:
                    claro = (r + v + z) / 3
                    p[x, y] = (138, 158, 89, 255) if claro > 105 else (112, 132, 74, 255) if claro > 75 else (72, 90, 46, 255)
            else:
                p[x, y] = (r, v, z, 255)
    x, y = MANOS[a]
    h = cambia(Image.new('RGBA', s.size), [], [((x, y), IZQ, ABAJO, 4, 'detras'), ((95 - x, y), DER, ABAJO, 4, 'detras')])
    h.alpha_composite(s)                                    # en el suelo, por debajo de la mano
    h.save(K + a + '.png')
for d in ('south', 'north'):
    i = Image.open(f'{B}giros/blancos/{d}.png').convert('RGBA')
    s = Image.new('RGBA', (96, 96))
    s.paste(i, (8, 8))
    s.save(f'{K}pie-{d}.png')
