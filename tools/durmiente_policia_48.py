"""Monta las animaciones del policía a 48 px (como el vecino, la vecina y el militar, al estilo de Johnny).

  py tools/durmiente_policia_48_vistas.py   las 8 vistas quieto (giros/final)
  py tools/durmiente_policia_48_tumbado.py  los dos cuerpos caídos, de frente y de espaldas (cuerpo-a-tamano/)
  py tools/durmiente_policia_48.py          → assets/sources/durmiente-policia-48/animaciones/<animación>/<dirección>/

Coge las tomas buenas de PixelLab (pixellab/), las pone en una casilla de 92 y elige los fotogramas. La placa está solo en su lado
izquierdo del pecho, así que las direcciones del oeste son suyas y no el espejo.
"""
import os
import shutil
from PIL import Image
from ojos_mutageno_48 import ojos

R = 'assets/sources/durmiente-policia-48/'
P = R + 'pixellab/'
L = R + 'animaciones/'
C = 92
DIRS = ['south', 'south-east', 'east', 'north-east', 'north', 'north-west', 'west', 'south-west']
# el golpe b: en el primero, de frente se iba hacia un lado y en las diagonales de espaldas se le despegaba la gorra
TOMA = {('golpe', 'south'): 'golpe_b', ('golpe', 'north-east'): 'golpe_b', ('golpe', 'north-west'): 'golpe_b',
        ('muerte', 'south'): 'caida_s_talla', ('muerte', 'north'): 'caida_n_talla'}
ORDEN = {('andar', 'south'): range(1, 9), ('andar', 'south-east'): range(2, 10), ('andar', 'east'): range(1, 11),
         ('andar', 'north-east'): range(2, 11), ('andar', 'north'): range(1, 11), ('andar', 'north-west'): range(1, 11),
         ('andar', 'west'): range(12), ('andar', 'south-west'): range(2, 11),
         # el golpe se nota desde el primer fotograma
         ('golpe', 'south'): [3, 4, 5, 5, 5, 6, 7, 8], ('golpe', 'north-east'): [2, 3, 4, 4, 5, 6, 7, 8],
         ('golpe', 'north-west'): [2, 3, 3, 4, 5, 6, 7, 8], ('golpe', 'north'): [2, 3, 3, 4, 5, 6, 7, 8],
         ('muerte', 'south'): [1, 2, 3, 4, 5, 6, 7, 8, 8, 8, 8, 8],
         ('muerte', 'north'): [2, 4, 5, 6, 7, 9, 11, 12, 13, 14, 15, 16],
         # sin los fotogramas en los que se hace una bola en el aire
         ('muerte', 'south-east'): [1, 2, 3, 6, 7, 8, 8, 8, 8, 8, 8, 8]}
# los que flotaban, al suelo
BAJA = {('muerte', 'south'): {3: 2, 4: 4}, ('muerte', 'north'): {4: 3, 5: 5, 6: 7, 7: 3},
        ('muerte', 'south-east'): {2: 2, 3: 8, 6: 5, 7: 3}, ('muerte', 'east'): {2: 6, 3: 6, 4: 3, 5: 2},
        ('muerte', 'north-east'): {1: 4, 2: 9}, ('muerte', 'north-west'): {3: 5, 4: 8, 5: 6},
        ('muerte', 'west'): {3: 2, 4: 1, 5: 4, 6: 1}, ('muerte', 'south-west'): {4: 5, 5: 6, 6: 2}}


def quieto(d):
    s = Image.new('RGBA', (C, C))
    s.paste(Image.open(f'{R}giros/final/{d}.png').convert('RGBA'), (18, 18))
    return s


def abre(anim, d, k):
    t = TOMA.get((anim, d), anim)
    f = Image.open(f'{P}{t}/{d}/frame_{k:03d}.png').convert('RGBA')
    s = Image.new('RGBA', (C, C))
    baja = BAJA.get((anim, d), {}).get(k, 0)
    if t.startswith('caida_'):   # cada toma tiene su lienzo: se cuadra con él de pie, que es su primer fotograma
        a, b = quieto(d).getbbox(), Image.open(f'{P}{t}/{d}/frame_000.png').convert('RGBA').getbbox()
        s.paste(f, (a[0] - b[0], a[1] - b[1] + baja))
    else:
        q = (C - f.width) // 2
        s.paste(f, (q, q + baja))
    return s


if __name__ == '__main__':
    shutil.rmtree(L, ignore_errors=True)
    os.makedirs(L + 'rotaciones')
    for d in DIRS:
        ojos(quieto(d).crop((22, 22, 70, 70)), d).save(f'{L}rotaciones/{d}.png')
    for anim in ('andar', 'zarpazo', 'golpe', 'muerte'):
        for d in DIRS:
            os.makedirs(f'{L}{anim}/{d}')
            for n, k in enumerate(ORDEN.get((anim, d), range(1, 13 if anim == 'muerte' else 9))):
                ojos(abre(anim, d, k), d, anim == 'muerte').save(f'{L}{anim}/{d}/frame_{n:03d}.png')
    print('hecho:', L)
