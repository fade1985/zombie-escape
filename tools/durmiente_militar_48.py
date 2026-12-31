"""Prepara el durmiente militar de 48 px (31 dic; sustituye al detallado de durmiente-militar-gpt) para tools/hoja_112.py.

De assets/sources/durmiente-militar-48/ coge lo que dio PixelLab (rotaciones2/ y pixellab/<animación>/) y deja en
animaciones/ los fotogramas ya elegidos y corregidos:
  - rotaciones: la diagonal de frente, un píxel más baja; el perfil, con la cabeza dibujada a mano sobre la
    forma de la de Johnny (perfil-nuevo.png: al de PixelLab le salía la frente y se le metía la nuca). Con esas vistas se
    hicieron las animaciones: personaje 78459e42 de PixelLab y, las de perfil, 9cc2568f;
  - andar: el tramo que encadena de cada dirección (el sur y el norte, de la toma de pasos largos);
  - zarpazo, golpe y muerte: sin el fotograma 0 (la pose de pie) y con los arreglos de ORDEN;
  - el pelo, que salió verde oscuro, a casi negro.

Uso (desde la carpeta del proyecto):
  py tools/durmiente_militar_48.py
  py tools/hoja_112.py durmiente-militar-48      → assets/sprites/zombi-militar
"""
import colorsys, os, shutil
from PIL import Image, ImageOps

RAIZ = 'assets/sources/durmiente-militar-48'
SALIDA = f'{RAIZ}/animaciones'
DIRS = ['south', 'south-east', 'east', 'north-east', 'north']
# qué fotogramas de PixelLab se usan, en orden
ANDAR = {'south': ('andar-largo', range(2, 11)), 'south-east': ('andar', range(2, 12)), 'east': ('andar', range(1, 12)),
         'north-east': ('andar', range(2, 12)), 'north': ('andar-largo', range(2, 11))}
ORDEN = {('golpe', 'north'): [1, 2, 2, 2, 2, 1, 7, 8],                         # (se agachaba demasiado: a medio camino)
         ('muerte', 'south'): [1, 2, 3, 3, 5, 6, 7, 8, 9, 10, 11, 12],         # (en el 4 se quedaba calvo)
         ('muerte', 'north-east'): [3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 12, 12]}  # (tardaba en caer)


def hexa(s):
    return tuple(int(s[k:k + 2], 16) for k in (0, 2, 4)) + (255,)


def pelo(f):
    """El verde muy oscuro y apagado del pelo, a un casi negro cálido con la misma luz."""
    px = f.load()
    for y in range(f.height):
        for x in range(f.width):
            c = px[x, y]
            if c[3]:
                h, l, s = colorsys.rgb_to_hls(c[0] / 255, c[1] / 255, c[2] / 255)
                if 60 <= h * 360 <= 170 and 0.06 <= l <= 0.22 and s < 0.3:
                    r, g, b = colorsys.hls_to_rgb(25 / 360, l, 0.10)
                    px[x, y] = (round(r * 255), round(g * 255), round(b * 255), 255)
    return f


def rotaciones():
    vista = {d: Image.open(f'{RAIZ}/rotaciones2/{d}.png').convert('RGBA') for d in ('south', 'south-west', 'north-east', 'north')}
    i = vista.pop('south-west')
    arriba = i.crop((0, 1, 48, 3))
    i.paste((0, 0, 0, 0), (0, 1, 48, 2))
    i.paste(arriba, (0, 2))
    vista['south-east'] = ImageOps.mirror(i)
    vista['east'] = Image.open(f'{RAIZ}/perfil-nuevo.png').convert('RGBA')
    return vista


def leer(anim, d, n):
    return Image.open(f'{RAIZ}/pixellab/{anim}/{d}/frame_{n:03d}.png').convert('RGBA')


def arreglar(anim, d, n, f):
    if (anim, d, n) == ('zarpazo', 'north-east', 5):   # unas motas debajo de la mano
        f.paste((0, 0, 0, 0), (50, 50, 68, 55))
        f.putpixel((48, 48), (0, 0, 0, 0))
    if (anim, d, n) == ('andar', 'south-east', 7):     # media cabeza a oscuras: la del fotograma siguiente
        f = cabeza_de(f, leer(anim, d, 8))
    return f


def cabeza_de(f, otro, alto=13):
    """Le pone a `f` la cabeza de `otro` (sus `alto` primeras filas), donde mejor encaja con la suya."""
    y0, y1 = f.getbbox()[1], otro.getbbox()[1]
    trozo = otro.crop((0, y1, otro.width, y1 + alto))
    def falla(dx):
        return sum((f.getpixel((x, y0 + y))[3] > 0) != (0 <= x - dx < f.width and trozo.getpixel((x - dx, y))[3] > 0)
                   for y in range(alto - 3) for x in range(f.width))
    dx = min(range(-6, 7), key=falla)
    f.paste((0, 0, 0, 0), (0, y0, f.width, y0 + alto - 2))
    f.alpha_composite(trozo.crop((0, 0, trozo.width, alto - 2)), (max(dx, 0), y0), (max(-dx, 0), 0))
    return f


shutil.rmtree(SALIDA, ignore_errors=True)
os.makedirs(f'{SALIDA}/rotaciones')
for d, i in rotaciones().items():
    pelo(i).save(f'{SALIDA}/rotaciones/{d}.png')
for anim in ('andar', 'zarpazo', 'golpe', 'muerte'):
    for d in DIRS:
        de, cuales = ANDAR[d] if anim == 'andar' else (anim, ORDEN.get((anim, d), range(1, 13 if anim == 'muerte' else 9)))
        os.makedirs(f'{SALIDA}/{anim}/{d}')
        for k, n in enumerate(cuales):
            pelo(arreglar(de, d, n, leer(de, d, n))).save(f'{SALIDA}/{anim}/{d}/frame_{k:03d}.png')
print('hecho:', SALIDA)
