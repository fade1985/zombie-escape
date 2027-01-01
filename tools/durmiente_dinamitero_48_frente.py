"""El dinamitero a 48 px, quieto y de frente: del B12 (gabardina beis), con la gabardina y el sombrero oscuros y el pecho limpio (1 ene 2027, el dueño).
Guarda oscuro-<tono>.png en assets/sources/durmiente-dinamitero-48/ (se usa el carbon).

Uso: py tools/durmiente_dinamitero_48_frente.py
"""
import colorsys
from PIL import Image

D = 'assets/sources/durmiente-dinamitero-48/'
# de lo más oscuro a lo más claro de la tela
TONOS = {'carbon': [(17, 17, 21), (32, 32, 39), (46, 47, 56), (61, 63, 74), (84, 87, 100)],
         'marron': [(20, 15, 15), (40, 30, 28), (58, 44, 39), (78, 60, 51), (102, 81, 67)],
         'morado': [(18, 14, 26), (34, 27, 47), (50, 41, 67), (68, 57, 88), (91, 78, 113)]}


def es_tela(c):   # los beis y marrones; ni la sangre, ni la piel, ni los ojos, ni el contorno
    h, s, v = colorsys.rgb_to_hsv(*(q / 255 for q in c[:3]))
    return c[3] and v > 0.1 and 14 <= h * 360 <= 65 and s > 0.1


def oscuro(i, rampa):
    i = i.copy()
    p = i.load()
    arriba = i.getbbox()[1]
    for y in range(i.height):
        for x in range(i.width):
            c = p[x, y]
            if y < arriba + 9 and c[3] and max(c[:3]) > 25 or es_tela(c) and y < arriba + 50:
                l = (c[0] * 3 + c[1] * 4 + c[2]) / 8 * (1.5 if y < arriba + 9 else 1)   # (el sombrero ya era más oscuro)
                p[x, y] = rampa[0 if l < 45 else 1 if l < 85 else 2 if l < 125 else 3 if l < 165 else 4] + (255,)
    return i


def solapas(i, rampa):
    """Al quitarle lo del pecho, lo oscuro de la camisa se comía la solapa (el dueño): el pico del cuello, a mano, y la solapa de la derecha, la de la
    izquierda en espejo."""
    p = i.load()
    tinta = {'S': (21, 21, 25, 255), 'K': rampa[1] + (255,), 'L': rampa[3] + (255,)}
    for y, fila in enumerate(('SSS', 'SSS', 'KSS', 'LKS', 'LKS', 'LLK', 'KLK', 'LKK')):   # x 29 a 31, desde y 19
        for x, c in enumerate(fila):
            p[29 + x, 19 + y] = tinta[c]
    for y in range(19, 24):
        p[28, y] = tinta['L']
    p[28, 24] = tinta['L']
    for y in range(18, 27):
        for x in range(23, 32):
            if y > 18 or x < 28:
                p[63 - x, y] = p[x, y]
    for y in range(27, 30):   # de ahí al cinturón, lisa, con su línea de cierre
        for x in range(26, 37):
            p[x, y] = tinta['K' if x == 30 else 'L']
    p[31, 27] = tinta['K']
    for y in (34, 35, 36):   # la hebilla, un cuadrito claro, como en las diagonales
        p[30, y] = rampa[2] + (255,)
        for x in (31, 32, 33):
            p[x, y] = tinta['K'] if (x, y) == (32, 35) else (128, 131, 136, 255)


if __name__ == '__main__':
    i = Image.open(D + 'ojos-B12.png').convert('RGBA')
    p = i.load()
    y0 = i.getbbox()[1]
    for y in range(y0 + 14, y0 + 27):   # lo que le asomaba por el pecho
        for x in range(24, 41):
            r, g, b, a = p[x, y]
            rojo = r > 42 and r > g * 1.5
            if a and (rojo or r > 170 and r > b * 1.35 and 28 < x):
                p[x, y] = (34, 32, 36, 255) if 29 <= x <= 34 else (150, 124, 90, 255)
    i.save(D + 'limpio-B12.png')
    for n, r in TONOS.items():
        o = oscuro(i, r)
        solapas(o, r)
        o.save(f'{D}oscuro-{n}.png')
