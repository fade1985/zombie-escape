"""El gordo a 48 px, quieto y de frente: el B11 que eligió el dueño, con ampollas del morado del mutágeno (1 ene).
Parte de assets/sources/durmiente-gordo-48/ampollas/5.png (edit_image sobre tanda1/B11.png) y guarda ampollas-pocas.png (esas, con la de la
pierna derecha rehecha, que salía gris) y ampollas-muchas.png (con más), ya con los ojos morados.
Uso, desde la carpeta del proyecto: py tools/durmiente_gordo_48_frente.py"""
import colorsys
from PIL import Image

D = 'assets/sources/durmiente-gordo-48/'
VIVO, IRIS = (190, 110, 255, 255), (122, 40, 205, 255)


def morado(c):
    h, s, v = colorsys.rgb_to_hsv(c[0] / 255, c[1] / 255, c[2] / 255)
    return c[3] and 255 <= h * 360 <= 300 and s > 0.25


def copia(de, caja):   # solo lo morado de ese recuadro
    b = de.crop(caja)
    p = b.load()
    for y in range(b.height):
        for x in range(b.width):
            if not morado(p[x, y]):
                p[x, y] = (0, 0, 0, 0)
    return b.crop(b.getbbox())


def pon(i, b, x, y):   # sin salirse del cuerpo
    p, q = i.load(), b.load()
    for v in range(b.height):
        for u in range(b.width):
            if q[u, v][3] and p[x + u, y + v][3]:
                p[x + u, y + v] = q[u, v]


i = Image.open(D + 'ampollas/5.png').convert('RGBA')
p = i.load()
for y in range(10, 14):   # los ojos: el blanco, morado vivo, con el iris hacia dentro
    blancos = [x for x in range(24, 42) if min(p[x, y][:3]) > 190]
    for x in blancos:
        p[x, y] = IRIS if (x + 1 if x < 32 else x - 1) not in blancos else VIVO
GRANDE = copia(i, (18, 32, 25, 40))    # la de la barriga
HOMBRO = copia(i, (11, 12, 20, 20))
CHICA = copia(i, (25, 39, 30, 45))
MEDIA = copia(i, (53, 26, 60, 34))
print('tamaños', GRANDE.size, HOMBRO.size, CHICA.size, MEDIA.size)
orig = Image.open(D + 'tanda1/B11.png').convert('RGBA')
i.paste(orig.crop((44, 47, 52, 55)), (44, 47))
pon(i, GRANDE, 45, 48)
i.save(D + 'ampollas-pocas.png')
for b, x, y in ((GRANDE, 36, 36), (CHICA, 31, 33), (CHICA, 43, 36), (CHICA, 29, 41), (CHICA, 36, 7), (MEDIA, 12, 22), (CHICA, 47, 22),
                (CHICA, 50, 55), (MEDIA, 17, 55)):
    pon(i, b, x, y)
i.save(D + 'ampollas-muchas.png')
