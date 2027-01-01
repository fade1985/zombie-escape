"""Las 8 vistas del de los tentáculos a 48 px (1 ene 2027), de giros/b y giros/d a giros/final (lienzo de 80, todos pisando en la fila 74). Las de
la izquierda, en espejo. Los ojos, en blanco para animarlo.

    py tools/durmiente_tentaculos_48_vistas.py
"""
import os
from PIL import Image, ImageOps

D = 'assets/sources/durmiente-tentaculos-48/giros/'
DE = {'south': 'south80', 'south-east': 'd/south-east', 'east': 'd/east', 'north-east': 'b/north-east', 'north': 'b/north'}
ESPEJO = {'south-west': 'south-east', 'west': 'east', 'north-west': 'north-east'}


def limpia(i):
    p = i.load()
    for y in range(i.height):
        for x in range(i.width):
            r, g, b, a = p[x, y]
            if a < 128:
                p[x, y] = (0, 0, 0, 0)
                continue
            if g > 95 and g > b * 1.9 and g > r + 8:   # los verdes chillones sueltos, al verde de su piel
                l = g / 156
                r, g, b = round(125 * l), round(150 * l), round(94 * l)
            p[x, y] = (r, g, b, 255)
    for y in range(1, i.height - 1):   # los puntos sueltos pegados por fuera del borde
        for x in range(1, i.width - 1):
            if p[x, y][3] and max(p[x, y][:3]) > 40 and sum(p[x + a, y + b][3] > 0 for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))) <= 1:
                p[x, y] = (0, 0, 0, 0)
    return i


if __name__ == '__main__':
    os.makedirs(D + 'final', exist_ok=True)
    for d, f in DE.items():
        i = limpia(Image.open(f'{D}{f}.png').convert('RGBA'))
        o = Image.new('RGBA', i.size)
        o.paste(i, (0, 74 - i.getbbox()[3]))
        o.save(f'{D}final/{d}.png')
    for d, f in ESPEJO.items():
        ImageOps.mirror(Image.open(f'{D}final/{f}.png')).save(f'{D}final/{d}.png')
