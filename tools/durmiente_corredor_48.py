"""Monta las animaciones del corredor a 48 px (el durmiente rápido, con chándal y gorra, al estilo de Johnny).

  py tools/durmiente_corredor_48_vistas.py  las 8 vistas quieto (giros/final)
  py tools/durmiente_corredor_48.py         → assets/sources/durmiente-corredor-48/animaciones/<animación>/<dirección>/

Coge las tomas buenas de PixelLab (pixellab/), las pone en una casilla de 92 y elige los fotogramas. Su «andar» es una carrera. La
marca blanca está solo en su lado izquierdo del pecho, así que las direcciones del oeste son suyas y no el espejo.
"""
import os
import shutil
from PIL import Image
from ojos_mutageno_48 import ojos

R = 'assets/sources/durmiente-corredor-48/'
P = R + 'pixellab/'
L = R + 'animaciones/'
C = 92
DIRS = ['south', 'south-east', 'east', 'north-east', 'north', 'north-west', 'west', 'south-west']
# las repetidas: de espaldas giraba la cabeza; el golpe de frente se iba a un lado y el de la diagonal de espaldas, hacia delante
TOMA = {('andar', 'north'): 'correr_b', ('andar', 'north-east'): 'correr_b', ('zarpazo', 'north'): 'zarpazo_c',
        ('golpe', 'south'): 'golpe_c', ('golpe', 'north-east'): 'golpe_b',
        ('muerte', 'south'): 'caida_s', ('muerte', 'north'): 'caida_n'}
ORDEN = {('andar', 'south'): range(5, 11), ('andar', 'south-east'): range(4, 11), ('andar', 'east'): range(1, 12),
         ('andar', 'north-east'): range(2, 10), ('andar', 'north'): range(2, 10), ('andar', 'north-west'): range(4, 12),
         ('andar', 'west'): range(1, 12), ('andar', 'south-west'): range(3, 11),
         ('zarpazo', 'north'): [1, 2, 3, 5, 6, 6, 7, 8],
         # el golpe se nota desde el primer fotograma
         ('golpe', 'south'): [1, 2, 3, 4, 5, 6, 7, 8], ('golpe', 'north-east'): [2, 3, 4, 5, 5, 6, 7, 8],
         ('golpe', 'north'): [2, 3, 3, 4, 5, 6, 7, 8],
         ('muerte', 'south'): [1, 2, 3, 4, 5, 6, 7, 8, 8, 8, 8, 8],
         ('muerte', 'north'): [1, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13],
         # sin los fotogramas en los que se hace una bola en el aire
         ('muerte', 'south-east'): [1, 2, 3, 6, 7, 8, 8, 8, 8, 8, 8, 8],
         ('muerte', 'south-west'): [1, 2, 3, 6, 7, 8, 8, 8, 8, 8, 8, 8]}


def quieto(d):
    s = Image.new('RGBA', (C, C))
    s.paste(Image.open(f'{R}giros/final/{d}.png').convert('RGBA'), (18, 18))
    return s


def suela(f):   # al correr en la diagonal derecha de espaldas, la suela salía verde: gris, como en las demás
    p = f.load()
    for y in range(46, f.height):
        for x in range(f.width // 2 + 4):
            r, v, a, t = p[x, y]
            if t > 127 and v > 45 and v > r + 10:
                p[x, y] = (176, 176, 182, 255)
    return f


def con_ojos(f, d, muerte=False):   # el morado, solo en los ojos: nada en el blanco del cuello ni de la marca, que tocan el rojo
    s = f.copy()
    g = ojos(f, d, muerte)
    a, p = s.load(), g.load()
    for y in range(2, g.height - 2):
        for x in range(2, g.width - 2):
            if p[x, y] != a[x, y] and any(a[x + i, y + j][0] > 90 and a[x + i, y + j][1] < 60 and a[x + i, y + j][3] > 127
                                          for i in (-2, -1, 0, 1, 2) for j in (-1, 0, 1, 2)):
                p[x, y] = a[x, y]
    return g


def abre(anim, d, k):
    t = TOMA.get((anim, d), 'correr' if anim == 'andar' else anim)
    f = Image.open(f'{P}{t}/{d}/frame_{k:03d}.png').convert('RGBA')
    if (anim, d) == ('andar', 'north-east'):
        f = suela(f)
    s = Image.new('RGBA', (C, C))
    de_pie = quieto(d).getbbox()
    if t.startswith('caida_'):   # cada toma tiene su lienzo: se cuadra con él de pie, que es su primer fotograma
        b = Image.open(f'{P}{t}/{d}/frame_000.png').convert('RGBA').getbbox()
        x, y = de_pie[0] - b[0], de_pie[1] - b[1]
    else:
        x = y = (C - f.width) // 2
    if anim == 'muerte':   # al caer flotaba un poco: al suelo
        y += max(0, de_pie[3] - (f.getbbox()[3] + y))
    s.paste(f, (x, y))
    return s


if __name__ == '__main__':
    shutil.rmtree(L, ignore_errors=True)
    os.makedirs(L + 'rotaciones')
    for d in DIRS:
        con_ojos(quieto(d).crop((22, 22, 70, 70)), d).save(f'{L}rotaciones/{d}.png')
    for anim in ('andar', 'zarpazo', 'golpe', 'muerte'):
        for d in DIRS:
            os.makedirs(f'{L}{anim}/{d}')
            for n, k in enumerate(ORDEN.get((anim, d), range(1, 13 if anim == 'muerte' else 9))):
                con_ojos(abre(anim, d, k), d, anim == 'muerte').save(f'{L}{anim}/{d}/frame_{n:03d}.png')
    print('hecho:', L)
