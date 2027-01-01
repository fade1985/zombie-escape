"""El golpe del arrastrado, de espaldas: la cabeza se echa hacia atrás (hacia nosotros). Se monta a mano con SU cabeza, los mismos píxeles de la
vista quieta: PixelLab la agachaba y, con una cabeza dibujada aparte, salía más grande y con otro pelo. Atrás del todo, el pelo cuelga del revés
sobre el cuello de la chaqueta y arriba asoma la frente. El cuerpo con los codos fuera es de golpe_n. → pixellab/golpe_mano/north (1, 2 y 3)."""
import os
from PIL import Image

D = 'assets/sources/durmiente-arrastrado-48/'
N, V, VC = (5, 5, 5, 255), (126, 168, 98, 255), (153, 188, 120, 255)
ARRIBA, CUELLO = 12, 23   # la primera fila de la cabeza y la primera de la chaqueta

quieto = Image.open(D + 'giros/final/north.png').convert('RGBA')
codos = Image.open(D + 'pixellab/golpe_n/north/frame_003.png').convert('RGBA')


def sin_cabeza():
    i = quieto.copy()
    i.paste((0, 0, 0, 0), (0, 0, 64, CUELLO))
    return i


def con_codos():   # los brazos de golpe_n con el torso de siempre
    i = codos.copy()
    i.paste((0, 0, 0, 0), (0, 0, 64, 24))
    i.paste(quieto.crop((24, 23, 40, 32)), (24, 23))
    i.putpixel((22, 24), N)   # (un resto verde)
    for y in range(28, 32):   # las axilas
        for x in (24, 39):
            i.putpixel((x, y), N if y > 29 else (134, 97, 58, 255))
    return i


def atras():   # la cabeza echada hacia atrás: el pelo, del revés, y la frente encima
    c = Image.new('RGBA', (64, 64))
    pelo = quieto.crop((0, ARRIBA, 64, 20)).transpose(Image.FLIP_TOP_BOTTOM)   # (sin las orejas)
    c.paste(pelo, (0, 3))
    p = c.load()
    for y, fila in enumerate(('..########..', '.#vvVVVVvv#.', '#odvmmVmmvo#')):
        for x, q in enumerate(fila):
            if q != '.':
                p[26 + x, y] = {'#': N, 'o': (40, 25, 15, 255), 'd': (55, 37, 22, 255), 'm': (69, 47, 28, 255), 'v': V, 'V': VC}[q]
    for y in range(3, 5):   # (un resto de la oreja)
        for x in range(64):
            if p[x, y][3] and p[x, y][1] > p[x, y][0]:
                p[x, y] = N
    return c


if __name__ == '__main__':
    F = D + 'pixellab/golpe_mano/north/'
    os.makedirs(F, exist_ok=True)
    a = sin_cabeza()
    a.alpha_composite(quieto.crop((0, ARRIBA, 64, CUELLO)), (0, ARRIBA + 2))   # de camino: la misma cabeza, tapando ya el cuello
    a.save(F + 'frame_001.png')
    for k, cuerpo in ((2, con_codos()), (3, sin_cabeza())):
        cuerpo.alpha_composite(atras(), (0, ARRIBA + 4))
        cuerpo.save(F + f'frame_{k:03d}.png')
