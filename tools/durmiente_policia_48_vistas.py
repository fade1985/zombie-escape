"""Las 8 vistas del policía a 48 px, quieto: escoge de los giros de PixelLab y los repasa (giros/ → giros/final/).
Las diagonales y la espalda, del giro b; los perfiles, del c (en el b el ojo parecía un parche). La nuca salía calva: pelo corto.
Después: py tools/durmiente_policia_48.py (las animaciones)."""
import os
from PIL import Image
D = 'assets/sources/durmiente-policia-48/'
DE = {'south': 'b', 'south-east': 'b', 'east': 'c', 'north-east': 'b', 'north': 'b', 'north-west': 'b', 'west': 'c', 'south-west': 'b'}
PELO, PELO_OSCURO = (62, 44, 34, 255), (40, 28, 24, 255)

FRENTE = {'south-east': [(23, 11), (24, 11), (25, 11), (26, 11), (23, 12), (24, 12), (25, 12), (23, 13), (24, 13), (23, 14)],
          'south-west': [(32, 11), (31, 11), (30, 11), (29, 11), (32, 12), (31, 12), (30, 12), (32, 13), (31, 13), (32, 14)],
          'south': [(23, 11), (23, 12), (24, 12), (32, 11), (32, 12), (31, 12)]}


def nuca(c):
    return c[3] > 127 and c[1] > c[0] + 15 and c[1] > c[2] + 15 and c[1] < 118   # el verde en sombra de detrás de la cabeza


def main():
    os.makedirs(D + 'giros/final', exist_ok=True)
    for d, g in DE.items():
        i = Image.open(f'{D}giros/{g}/{d}.png').convert('RGBA')
        if d.startswith('north'):   # la gorra, un píxel más baja: salía más alta que de frente
            i.paste(i.crop((0, 0, 56, 7)), (0, 1))
            i.paste((0, 0, 0, 0), (0, 0, 56, 1))
        p = i.load()
        if d.startswith('north'):
            oreja = {'north': (23, 33), 'north-east': (0, 31), 'north-west': (25, 56)}[d]
            for y in range(12, 15):
                for x in range(oreja[0], oreja[1]):
                    if nuca(p[x, y]):
                        p[x, y] = PELO if y < 14 else PELO_OSCURO
        elif d in ('east', 'west'):
            for y, n in ((11, 9), (12, 7), (13, 4), (14, 3), (15, 3), (16, 2)):   # por encima de la oreja, con patilla, y hasta el cuello
                piel = [x for x in range(56) if p[x, y][1] > p[x, y][0] + 11 and p[x, y][1] > 60 and p[x, y][3] > 127]
                if y == 16:
                    piel = [x for x in range(56) if p[x, y][1] > 50 and p[x, y][3] > 127]
                piel = piel if d == 'east' else piel[::-1]
                for k, x in enumerate(piel[:n]):
                    p[x, y] = PELO_OSCURO if k == 0 or y == 16 else PELO
            for x, y, c in ((28, 13, (128, 164, 111)), (29, 13, (115, 151, 96)), (28, 14, (99, 147, 83)), (29, 14, (34, 51, 40)),
                            (28, 15, (77, 109, 70)), (29, 15, (77, 109, 70)), (30, 12, PELO[:3]), (30, 13, PELO[:3])):   # la oreja y la patilla de delante
                if d == 'east' or (x, y) != (30, 13):   # (al oeste el ojo está más cerca de la oreja: sin patilla ahí)
                    p[x if d == 'east' else 57 - x, y] = c + (255,)
            for y in range(18, 27):   # el parche de la manga, dorado como en las demás
                for x in range(56):
                    r, v, a, _ = p[x, y]
                    if r > 225 and v > 190 and a > 120 and a < 190:
                        p[x, y] = (232, 184, 72, 255)
        for x, y in FRENTE.get(d, ()):   # de frente y en sus diagonales, el pelo que asoma bajo la gorra, hasta la oreja
            p[x, y] = PELO_OSCURO if p[x, y - 1][:3] < (20, 20, 20) or x in (23, 32) else PELO
        for y in (13, 14):   # en las diagonales de frente, fuera la oreja del lado de allá: era un bulto verde en la cara (el dueño)
            if d in ('south-east', 'south-west'):
                dentro, fuera = (34, 35) if d == 'south-east' else (21, 20)
                p[dentro, y], p[fuera, y] = (2, 5, 2, 255), (0, 0, 0, 0)
        i.save(f'{D}giros/final/{d}.png')


if __name__ == '__main__':
    main()
