"""Monta las animaciones de la vecina a 48 px (1 ene, el dueño: como el vecino y el militar, al estilo de Johnny).

  py tools/durmiente_vecina_48_vistas.py   las 8 vistas quieta (giros/final): los rulos de la nuca y la sangre, solo en su lado
  py tools/durmiente_vecina_48.py          → assets/sources/durmiente-vecina-48/animaciones/<animación>/<dirección>/
  py tools/hoja_112.py durmiente-vecina-48 → assets/sprites/zombi-vecina-48

Coge las tomas buenas de PixelLab (pixellab/), las pone en una casilla de 92 y elige los fotogramas. La sangre está solo en su lado
izquierdo del pecho, así que las direcciones del oeste son suyas y no el espejo; menos la de espaldas (noroeste) en el golpe y la
muerte. El golpe de frente y de espaldas es el del vecino, vestido de vecina (vestida/, transfer_outfit de PixelLab).
Las caídas de frente, de espaldas y de lado acaban en un cuerpo hecho a su tamaño (tumbada/; el de espaldas,
tools/durmiente_vecina_48_tumbada.py): con los de antes se la veía más pequeña en unas que en otras.
"""
import os
import shutil
from PIL import Image, ImageOps
from ojos_mutageno_48 import ojos

R = 'assets/sources/durmiente-vecina-48/'
P = R + 'pixellab/'
L = R + 'animaciones/'
C = 92
DIRS = ['south', 'south-east', 'east', 'north-east', 'north', 'north-west', 'west', 'south-west']
TOMA = {('zarpazo', 'south'): 'zarpazo-frente-a', ('golpe', 'south'): 'vestida', ('golpe', 'north'): 'vestida',
        ('muerte', 'south'): 'caida_s_a', ('muerte', 'north'): 'caida_n_c',
        ('muerte', 'east'): 'caida_e_a', ('muerte', 'west'): 'caida_o_a'}
ESPEJO = {('golpe', 'north-west'), ('muerte', 'north-west')}   # (los suyos salían del revés)
TUMBARSE = 'caida_n_f'   # de espaldas, la caída son dos tomas: se sienta (caida_n_c) y se tumba (esta, que empieza en su fotograma 4)
QUIETA = -1   # en vez de un fotograma, ella de pie
ORDEN = {('andar', 'south'): range(1, 10), ('andar', 'south-east'): range(9), ('andar', 'east'): range(12),
         ('andar', 'north-east'): range(10), ('andar', 'north'): range(3, 12), ('andar', 'north-west'): range(11),
         ('andar', 'west'): range(12), ('andar', 'south-west'): range(9),
         ('golpe', 'south'): [5, 6, 6, 6, 5, 7, QUIETA, QUIETA],
         ('golpe', 'north'): [8, 9, 9, 10, 10, 11, QUIETA, QUIETA],
         ('muerte', 'south'): [1, 2, 3, 4, 5, 6, 7, 8, 8, 8, 8, 8],
         ('muerte', 'north'): [1, 2, 3, 102, 103, 104, 105, 106, 107, 112, 112, 112],   # 100 y pico: la segunda parte (TUMBARSE)
         ('muerte', 'east'): [1, 2, 3, 4, 5, 6, 7, 8, 8, 8, 8, 8], ('muerte', 'west'): [1, 2, 3, 4, 5, 6, 7, 8, 8, 8, 8, 8],
         # sin los fotogramas en los que se hace una bola en el aire
         ('muerte', 'south-east'): [1, 2, 3, 6, 7, 7, 7, 7, 7, 7, 7, 7],
         ('muerte', 'north-east'): [1, 2, 3, 5, 6, 6, 6, 6, 6, 6, 6, 6]}
BAJA = {('muerte', 'south-east', 3): 4, ('muerte', 'south-east', 6): 3, ('muerte', 'north-east', 3): 4, ('muerte', 'south-west', 3): 4,
        ('muerte', 'south-west', 4): 4}   # los que flotaban, al suelo


def quieta(d):
    s = Image.new('RGBA', (C, C))
    s.paste(Image.open(f'{R}giros/final/{d}.png').convert('RGBA'), (18, 18))
    return s


def cabeza(f):
    """La cabeza de la vestida (rulos borrosos), cambiada por la suya de pie: los rulos enteros y, más abajo, solo la cara."""
    q = quieta('south')
    ancho = lambda i, y0: [x for y in range(y0, y0 + 8) for x in range(C) if i.getpixel((x, y))[3] > 127]
    y0, y1 = q.getbbox()[1], f.getbbox()[1]
    a, b = ancho(q, y0), ancho(f, y1)
    dx = round((min(b) + max(b) - min(a) - max(a)) / 2)
    for y in range(17):
        for x in range(32, 61) if y < 11 else range(40, 52):
            p = q.getpixel((x, y0 + y))
            if p[3] > 127:
                f.putpixel((x + dx, y1 + y), p)
    return f


def rulos(f):
    """Con la cabeza echada hacia atrás, el pelo salía gris azulado y sin rulos: se tiñe de sus rosas."""
    y0 = f.getbbox()[1]
    for y in range(y0, y0 + 12):
        for x in range(C):
            r, g, b, a = f.getpixel((x, y))
            if 127 < a and r + g + b <= 215 and b > g + 4:   # (el contorno, que era morado)
                f.putpixel((x, y), (10, 2, 6, 255))
            elif a > 127 and b > g + 4:
                k = (r + g + b) / 3
                f.putpixel((x, y), (238, 159, 208, 255) if k > 165 else (201, 118, 171, 255) if k > 110 else (138, 74, 116, 255))
    g = f.copy()   # y el contorno, entero
    for y in range(y0 - 1, y0 + 12):
        for x in range(1, C - 1):
            if g.getpixel((x, y))[3] < 128 and any(g.getpixel(q)[3] > 127 and sum(g.getpixel(q)[:3]) > 215
                                                   for q in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1))):
                f.putpixel((x, y), (10, 2, 6, 255))
    return f


def mano(f):
    """El golpe de espaldas: la mano derecha venía cortada; se le acaba la punta."""
    v, o, n = (125, 161, 102, 255), (72, 111, 57, 255), (2, 3, 9, 255)
    ox, oy = 14, 17
    for y, c in ((24, v), (25, v), (26, o), (27, o)):
        f.putpixel((ox + 51, oy + y), c)
        f.putpixel((ox + 52, oy + y), n)
    for x in (51,):
        f.putpixel((ox + x, oy + 23), n)
        f.putpixel((ox + x, oy + 28), n)
    return f


def abre(anim, d, k):
    if k == QUIETA:
        return quieta(d)
    if k >= 100:
        a, b = abre(anim, d, 4).getbbox(), Image.open(f'{P}{TUMBARSE}/{d}/frame_000.png').convert('RGBA').getbbox()
        s = Image.new('RGBA', (C, C))
        s.paste(Image.open(f'{P}{TUMBARSE}/{d}/frame_{k - 100:03d}.png').convert('RGBA'), (a[0] - b[0], a[1] - b[1]))
        return s
    t = TOMA.get((anim, d), anim)
    f = Image.open(f'{P}{t}/{d}/frame_{k:03d}.png').convert('RGBA')
    s = Image.new('RGBA', (C, C))
    if t == 'vestida':
        s.paste(f, (14, 17))
        if d == 'south' and k in (0, 1, 2, 7):
            cabeza(s)
        elif d == 'south':
            rulos(s)
        if d == 'north' and k in (9, 10):
            mano(s)
    elif t.startswith('caida_'):   # cada toma tiene su lienzo: se cuadra con ella de pie, que es su primer fotograma
        a, b = quieta(d).getbbox(), Image.open(f'{P}{t}/{d}/frame_000.png').convert('RGBA').getbbox()
        s.paste(f, (a[0] - b[0], a[1] - b[1]))
    else:
        q = (C - f.width) // 2
        s.paste(f, (q, q + BAJA.get((anim, d, k), 0)))
    return s


# las flores de la bata (el dueño, 1 ene): salieron granates y con la luz del juego parecían sangre. El tono claro y el oscuro
FLOR = ((240, 164, 178), (214, 122, 146))


def flores(f):
    """Aclara las flores: lo rojizo rodeado de tela clara. La sangre (casi sin verde) y lo que la toca, el cuello, el cinturón y las suelas, no."""
    s = f.load()
    # las motas del mismo rojo que la sangre, lejos de la mancha del pecho (la más grande), son flores también
    rojo = {(x, y) for y in range(f.height) for x in range(f.width)
            if s[x, y][3] > 127 and s[x, y][0] > 80 and s[x, y][1] < s[x, y][0] * 0.24}
    grupos = []
    while rojo:
        g, cola = set(), [rojo.pop()]
        while cola:
            x, y = cola.pop()
            g.add((x, y))
            cerca = {q for q in rojo if abs(q[0] - x) <= 2 and abs(q[1] - y) <= 2}
            rojo -= cerca
            cola += cerca
        grupos.append(g)
    grupos.sort(key=len, reverse=True)
    for g in grupos[1 if grupos and len(grupos[0]) >= 6 else 0:]:
        for q in g:
            s[q] = (150, 64, 58, 255)   # (un granate de flor: lo de abajo lo aclara si está en la tela)
    p = f.copy().load()
    ve = lambda x, y: p[x, y] if 0 <= x < f.width and 0 <= y < f.height else (0, 0, 0, 0)
    sangre = lambda c: c[3] > 127 and c[0] > 80 and c[1] < c[0] * 0.24
    tela = lambda c: c[3] > 127 and c[0] > 160 and c[1] > c[0] * 0.8 and c[0] > c[2] + 20
    flor = lambda c: c[3] > 127 and c[0] > 98 and c[0] * 0.24 <= c[1] < c[0] * 0.52 and c[2] < c[0] * 0.5
    lados = ((1, 0), (-1, 0), (0, 1), (0, -1))
    todos = [(x, y) for y in range(f.height) for x in range(f.width)]
    malos = {q for q in todos if flor(p[q]) and any(sangre(ve(q[0] + a, q[1] + b)) for a, b in lados)}
    hechas = {q for q in todos if flor(p[q]) and q not in malos and any(tela(ve(q[0] + a, q[1] + b)) for a, b in lados)}
    for _ in range(2):   # y sus vecinas del mismo color (el centro de la flor)
        hechas |= {q for q in todos if flor(p[q]) and q not in malos and any((q[0] + a, q[1] + b) in hechas for a, b in lados)}
    # los sueltos: un granate cualquiera con tela o flor por los cuatro lados, y el rojo vivo que salió en alguna manga
    clara = lambda c: c[3] > 127 and c[0] > 120 and c[1] > c[0] * 0.72
    for x, y in todos:
        c = p[x, y]
        if c[3] > 127 and c[0] > 98 and c[1] < c[0] * 0.7 and c[2] < c[0] * 0.7:
            vecinos = [(x + a, y + b) for a, b in lados]
            if (c[0] > 165 and c[1] < 60) or (c[1] > c[0] * 0.24 and all(clara(ve(*v)) or v in hechas for v in vecinos)):
                hechas.add((x, y))
    for q in hechas:
        s[q] = FLOR[0 if p[q][0] >= 150 else 1] + (255,)
    return f


def guarda(fs, ruta):
    os.makedirs(ruta, exist_ok=True)
    for k, f in enumerate(fs):
        f = ojos(flores(f.copy()), ruta.split('/')[-1], '/muerte/' in ruta)   # (copia: del noreste sale luego el noroeste)
        f.save(f'{ruta}/frame_{k:03d}.png')


if __name__ == '__main__':
    shutil.rmtree(L, ignore_errors=True)
    os.makedirs(L + 'rotaciones')
    for d in DIRS:
        ojos(flores(quieta(d).crop((22, 22, 70, 70))), d).save(f'{L}rotaciones/{d}.png')
    for anim in ('andar', 'zarpazo', 'golpe', 'muerte'):
        for d in DIRS:
            de = 'north-east' if (anim, d) in ESPEJO else d
            fs = [abre(anim, de, k) for k in ORDEN.get((anim, de), range(1, 13 if anim == 'muerte' else 9))]
            if de != d:
                fs = [ImageOps.mirror(f) for f in fs]
            guarda(fs, f'{L}{anim}/{d}')
    print('hecho:', L)
