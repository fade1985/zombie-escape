"""Monta las animaciones del vecino a 48 px (31 dic, el dueño: como el militar, al estilo de Johnny).

  py tools/durmiente_vecino_48.py       luego, py tools/hoja_112.py durmiente-vecino-48 → assets/sprites/zombi-vecino
                                        → assets/sources/durmiente-vecino-48/animaciones/<animación>/<dirección>/

Coge las tomas buenas de PixelLab (pixellab/), las pone en una casilla de 92 y elige los fotogramas. La camisa no es igual por los
dos lados (el pico cuelga de su cadera derecha), así que las direcciones del oeste son dibujos propios y no el espejo de las del
este; menos la de espaldas (noroeste), que sí lo es, con la sangre del brazo vuelta a poner en el izquierdo.
"""
import glob
import os
import shutil
from PIL import Image, ImageOps
from ojos_mutageno_48 import ojos

R = 'assets/sources/durmiente-vecino-48/'
P = R + 'pixellab/'
L = R + 'animaciones/'
C = 92
NEGRO = (5, 4, 4, 255)
DIRS = ['south', 'south-east', 'east', 'north-east', 'north', 'west', 'south-west']
# de qué carpeta sale cada animación, si no es de la suya
TOMA = {('zarpazo', 'north'): 'zarpazo2', ('muerte', 'south'): 'caida_s_talla', ('muerte', 'north'): 'caida_n_talla_b',
        ('golpe', 'north'): 'golpe3', ('golpe', 'south'): 'golpefrente1'}
# qué fotogramas, si no son todos menos el primero (que es la pose quieta)
ORDEN = {('andar', 'south'): range(10), ('andar', 'south-east'): range(12), ('andar', 'south-west'): range(10),
         ('andar', 'east'): range(2, 10), ('andar', 'west'): range(1, 13), ('andar', 'north-east'): range(12),
         ('andar', 'north'): range(10),
         ('zarpazo', 'north'): [1, 2, 3, 4, 5, 6, 7, 0],
         ('golpe', 'south'): [2, 3, 3, 3, 2, 7, 8, 8],
         ('golpe', 'north'): [2, 3, 3, 6, 6, 7, 8, 8],   # (sin los del medio, que se agacha demasiado)
         # de frente y de espaldas, recto hacia atrás, hasta un cuerpo a su tamaño (cuerpo-a-tamano/; 1 ene: con las de antes encogía)
         ('muerte', 'south'): [1, 2, 3, 4, 5, 8, 8, 8, 8, 8, 8, 8],
         ('muerte', 'north'): [2, 4, 5, 6, 7, 9, 10, 11, 12, 16, 16, 16]}
BAJA = {('south', 3): 1, ('north', 2): 2, ('north', 4): 5, ('north', 5): 4, ('north', 6): 1}   # las caídas: los que flotaban, al suelo


def azul(p):
    return p[3] > 127 and p[2] > 90 and p[2] > p[0] + 15


def abre(anim, d, k):
    f = Image.open(f'{P}{TOMA.get((anim, d), anim)}/{d}/frame_{k:03d}.png').convert('RGBA')
    s = Image.new('RGBA', (C, C))
    if TOMA.get((anim, d), '').startswith('caida_'):   # su lienzo va aparte: se cuadra con él de pie, que es su primer fotograma
        a = Image.open(f'{R}final/{d}.png').convert('RGBA').getbbox()
        b = Image.open(f'{P}{TOMA[(anim, d)]}/{d}/frame_000.png').convert('RGBA').getbbox()
        s.paste(f, (18 + a[0] - b[0], 18 + a[1] - b[1] + BAJA.get((d, k), 0)))
        return s
    q = (C - f.width) // 2
    s.paste(f, (q, q))
    if q:   # lo que tocaba el borde de la casilla pequeña se quedó sin contorno
        for y in range(f.height):
            for x, fuera in ((f.width - 1, 1), (0, -1)):
                if f.getpixel((x, y))[3] > 127 and max(f.getpixel((x, y))[:3]) > 40:
                    s.putpixel((x + q + fuera, y + q), NEGRO)
    return s


def con_pelo(f):
    """El golpe de frente, en lo más echado hacia atrás: la cabeza salía calva; se pone la del fotograma de antes, un poco más baja."""
    antes = abre('golpe', 'south', 2)
    f.paste((0, 0, 0, 0), (34, 0, 54, 35))
    cabeza = antes.crop((34, 0, 54, 34))
    f.alpha_composite(cabeza, (33, 2))
    return f


def al_oeste(f, brazo):
    f = ImageOps.mirror(f)
    if brazo:   # la sangre del brazo izquierdo
        for y in (41, 42):
            xs = [x for x in range(20, 52) if azul(f.getpixel((x, y)))]
            if xs:
                f.putpixel((xs[0], y), (61, 8, 17, 255))
                f.putpixel((xs[0] + 1, y), (50, 10, 23, 255))
    return f


def sangre(f):
    """La sangre de la camisa, más clara: con la luz del juego se veía negra, como un agujero."""
    p = f.load()
    for y in range(f.height):
        for x in range(f.width):
            r, g, b, a = p[x, y]
            if a > 127 and 34 < r < 110 and g < r * 0.36 and b < r * 0.62:
                p[x, y] = (min(132, int(r * 1.9)), int(g * 1.5), int(b * 1.4), a)
            elif a > 127 and r >= 110 and g < r * 0.3 and b < r * 0.35:   # (la de la caída de frente, demasiado viva)
                p[x, y] = (128, 14, 26, a)
    return f


def guarda(fs, ruta):
    os.makedirs(ruta, exist_ok=True)
    for k, f in enumerate(fs):
        f = ojos(sangre(f.copy()), ruta.split('/')[-1], '/muerte/' in ruta)   # (copia: del noreste sale luego el noroeste)
        f.save(f'{ruta}/frame_{k:03d}.png')


if __name__ == '__main__':
    shutil.rmtree(L, ignore_errors=True)
    os.makedirs(L + 'rotaciones')
    for d in DIRS + ['north-west']:
        s = Image.open(f'{R}final/{d}.png').convert('RGBA').crop((4, 4, 52, 52))   # (la pose de pie, a 48)
        ojos(sangre(s), d)
        s.save(f'{L}rotaciones/{d}.png')
    for anim in ('andar', 'zarpazo', 'golpe', 'muerte'):
        for d in DIRS:
            n = len(glob.glob(f'{P}{TOMA.get((anim, d), anim)}/{d}/*.png'))
            fs = [abre(anim, d, k) for k in ORDEN.get((anim, d), range(1, n))]
            if (anim, d) == ('golpe', 'south'):
                fs[1:4] = [con_pelo(f) for f in fs[1:4]]
            guarda(fs, f'{L}{anim}/{d}')
            if d == 'north-east':
                guarda([al_oeste(f, anim == 'andar' or (anim != 'muerte' and k >= len(fs) - 1)) for k, f in enumerate(fs)],
                       f'{L}{anim}/north-west')
    print('hecho:', L)
