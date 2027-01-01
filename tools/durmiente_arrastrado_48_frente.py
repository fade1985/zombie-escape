"""El arrastrado a 48 px, de frente: repasa el elegido por el dueño (tanda1/C00 → elegido-C00.png) y lo pone en el lienzo de 64 de
los giros (giros/south64.png). Las manchas verdosas del hombro, del marrón de la chaqueta; las uñas y las manos, del verde de la cara.
Después: py tools/durmiente_arrastrado_48_vistas.py (las 8 vistas)."""
from PIL import Image

D = 'assets/sources/durmiente-arrastrado-48/'
MARRON = [(0, 0, 0), (39, 21, 11), (62, 43, 23), (79, 56, 34), (99, 67, 41), (109, 73, 46)]

if __name__ == '__main__':
    i = Image.open(D + 'original-C00.png').convert('RGBA')
    p = i.load()
    for y in range(48):
        for x in range(48):
            r, v, a, t = p[x, y]
            if t < 128 or max(r, v, a) < 40:
                continue
            luz = (r + v + a) / 3
            if 18 <= y <= 27 and (x >= 31 or x <= 15) and r - a < 36 and v > a:   # el hombro
                p[x, y] = MARRON[min(5, int(luz // 22) + 1)] + (255,)
            elif y >= 32 and (x <= 18 or x >= 29):   # las manos
                if min(r, v, a) > 120:
                    p[x, y] = (154, 188, 122, 255)
                elif y >= 34 and r > v:
                    p[x, y] = (60, 79, 56, 255)
    for q in ((12, 23), (31, 18)):   # (dos píxeles sueltos del borde)
        p[q] = (5, 5, 5, 255)
    i.save(D + 'elegido-C00.png')
    o = Image.new('RGBA', (64, 64))
    o.paste(i, (8, 8))
    o.save(D + 'giros/south64.png')
