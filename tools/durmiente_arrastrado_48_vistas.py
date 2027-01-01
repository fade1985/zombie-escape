"""Las 8 vistas del arrastrado a 48 px, quieto (lienzo de 64): las del giro «e» con la chaqueta de tela (giros/e2), y los perfiles de los giros «g» y «h», repasadas → giros/final/.
Antes: tools/durmiente_arrastrado_48_frente.py y _guia.py (y PixelLab: textos-pixellab.txt)."""
import os
from PIL import Image

D = 'assets/sources/durmiente-arrastrado-48/giros/'
N, V, VC, R = (5, 5, 5, 255), (126, 168, 98, 255), (153, 188, 120, 255), (122, 20, 22, 255)
BAJA = {'north': -2, 'south': 0, 'east': 0, 'west': 0}
DIRS = ('south', 'south-east', 'east', 'north-east', 'north', 'north-west', 'west', 'south-west')


def sueltos(i):   # solo queda lo que va unido al cuerpo
    p, visto, grupos = i.load(), set(), []
    for y in range(64):
        for x in range(64):
            if p[x, y][3] and (x, y) not in visto:
                g, cola = [], [(x, y)]
                visto.add((x, y))
                while cola:
                    a, b = cola.pop()
                    g.append((a, b))
                    for q in ((a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1)):
                        if 0 <= q[0] < 64 and 0 <= q[1] < 64 and p[q][3] and q not in visto:
                            visto.add(q)
                            cola.append(q)
                grupos.append(g)
    for g in sorted(grupos, key=len)[:-1]:
        for q in g:
            p[q] = (0, 0, 0, 0)


def perfil(d):   # el cuerpo del giro «h» con la cabeza del «g», que son él (la de e2 era la del vecino); al oeste, su espejo
    i = Image.open(D + 'h/east.png').convert('RGBA')
    g = Image.open(D + 'g/east.png').convert('RGBA')
    p, q = i.load(), g.load()
    for y in range(14, 31):
        for x in range(34 if y < 25 else 37, 52):
            p[x, y] = q[x, y]
    for c, r in {(34, 24): N, (45, 26): VC, (46, 26): N, (44, 27): VC, (45, 27): N}.items():   # un resto gris y la nariz
        p[c] = r
    return i if d == 'east' else i.transpose(Image.FLIP_LEFT_RIGHT)


if __name__ == '__main__':
    os.makedirs(D + 'final', exist_ok=True)
    for d in DIRS:
        i = perfil(d) if d in ('east', 'west') else Image.open(f'{D}e2/{d}.png').convert('RGBA')
        p = i.load()
        for y in range(64):
            for x in range(64):
                r, v, a, t = p[x, y]
                p[x, y] = (r, v, a, 255) if t > 127 else (0, 0, 0, 0)
                if t > 127 and d.startswith('north') and y > 40 and 24 < x < 41 and (v > r or abs(r - v) < 20 and r > 70) and d == 'north':
                    p[x, y] = R   # (verdes sueltos en la herida)
                elif t > 127 and y > 39 and min(r, v, a) > 100 and max(r, v, a) - min(r, v, a) < 30:
                    p[x, y] = V   # (uñas grises)
        sueltos(i)
        o = Image.new('RGBA', (64, 64))
        o.paste(i, (0, BAJA.get(d, -1)))
        o.save(f'{D}final/{d}.png')
