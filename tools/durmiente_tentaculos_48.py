"""El de los tentáculos a 48 px: escoge los fotogramas de PixelLab (assets/sources/durmiente-tentaculos-48/pixellab) y les pinta los ojos morados.
Las direcciones de la izquierda son el espejo de las de la derecha."""
from PIL import Image, ImageOps

P = 'assets/sources/durmiente-tentaculos-48/pixellab/'
DIRS = ['south', 'south-east', 'east', 'north-east', 'north']
ESPEJO = {'south-west': 'south-east', 'west': 'east', 'north-west': 'north-east'}
VIVO, IRIS = (190, 110, 255, 255), (122, 40, 205, 255)
C = 96   # la casilla
TOMAS = {
    # (la primera, pixellab/andar, apenas movía los tentáculos). Cada una, hasta donde cierra el bucle, en las piernas y en los tentáculos
    'andar': {d: [(toma, k) for k in range(a, b)] for d, toma, a, b in
              (('south', 'andar_v2', 0, 12), ('south-east', 'andar_v2', 0, 13), ('east', 'andar_v1', 0, 11), ('north-east', 'andar_v1', 0, 12),
               ('north', 'andar_v1', 3, 11))},
    # cuatro fotogramas echándolos atrás (el aviso) y cuatro del golpe; los borrones de PixelLab, fuera. De frente, otra toma: le salían seis tentáculos
    'latigazo': {d: [(toma, k) for k in ks] for d, toma, ks in
                 (('south', 'latigazo_s1', (1, 2, 3, 3, 6, 7, 9, 11)), ('south-east', 'latigazo', (2, 4, 5, 6, 8, 9, 10, 11)),
                  ('north-east', 'latigazo', (1, 2, 4, 7, 10, 10, 11, 12)),
                  ('north', 'latigazo', (2, 4, 5, 6, 8, 9, 10, 11)))} | {
        # de perfil, dos tentáculos por cada hombro (el dueño: en la primera iban los cuatro por el mismo): el aviso de una toma y el golpe de otra
        'east': [('latigazo_e1', k) for k in (1, 2, 3, 4)] + [('latigazo_e3', k) for k in (5, 7, 8, 11)]},
    # de frente abría la boca con dientes y de perfil se le hacía hocico: otra toma
    'golpe': {d: [(toma, k) for k in (2, 3, 4, 5, 6, 7, 8, 0)] if toma == 'golpe' else [(toma, k) for k in range(1, 9)] for d, toma in
              (('south', 'golpe_b'), ('south-east', 'golpe'), ('east', 'golpe_b'), ('north-east', 'golpe'), ('north', 'golpe_b'))},
    # de frente y de espaldas, hasta los cuerpos de tools/durmiente_tentaculos_48_cuerpos.py
    'muerte': {'south': [('caida_s', k) for k in (1, 2, 3, 4, 5, 6, 7, 8, 8, 8, 8, 8)], 'south-east': [('muerte', k) for k in range(1, 13)],
               'east': [('muerte', k) for k in range(1, 13)], 'north-east': [('muerte', k) for k in range(1, 13)],
               'north': [('caida_n', k) for k in range(1, 13)]},
}


def ventosas(i):   # los brillos blancos de los tentáculos, violeta claro (si no, parecerían ojos)
    p = i.load()
    for y in range(2, i.height - 2):
        for x in range(2, i.width - 2):
            if p[x, y][3] and min(p[x, y][:3]) > 165:
                cerca = [p[x + a, y + b] for a in (-2, -1, 0, 1, 2) for b in (-2, -1, 0, 1, 2)]
                if sum(c[2] > c[1] + 50 for c in cerca) > sum(c[1] > c[2] + 20 for c in cerca):
                    p[x, y] = (205, 150, 245, 255)
    return i


def ojos(i, d):   # el blanco, morado vivo, con el iris hacia donde mira (de espaldas no hay)
    ventosas(i)
    if d.startswith('north'):
        return i
    p = i.load()
    b = {(x, y) for y in range(i.height) for x in range(i.width) if p[x, y][3] and min(p[x, y][:3]) > 185
         and max(p[x, y][:3]) - min(p[x, y][:3]) < 32}
    medio = sum(x for x, _ in b) / len(b) if b else 0
    for x, y in b:
        derecha = d != 'south' or x < medio   # de frente, hacia la nariz
        p[x, y] = IRIS if ((x + 1 if derecha else x - 1), y) not in b and ((x - 1 if derecha else x + 1), y) in b else VIVO
    return i


def calva(i):   # en la muerte de espaldas en diagonal, ya en el suelo, la cara salía a rayas: la calva, lisa
    p = i.load()
    verde = {(x, y) for x in range(i.width) for y in range(50, i.height) if p[x, y][3] and p[x, y][1] > p[x, y][0] + 8 and p[x, y][1] > p[x, y][2] + 25}
    x0 = min(x for x, _ in verde)
    filas = [y for x, y in verde if x < x0 + 6]
    y0, y1 = min(filas) - 1, max(filas) + 1
    for y in range(y0 - 1, y1 + 2):
        for x in range(x0 - 1, x0 + 12):
            c = p[x, y]
            r = ((x - x0 - 5.5) / 6.2) ** 2 + ((y - (y0 + y1) / 2) / ((y1 - y0) / 2)) ** 2
            if r < 0.95 and (c[2] <= c[1] + 20 or r < 0.6):
                luz = (y - y0) / (y1 - y0) + (x - x0) * 0.02
                p[x, y] = (139, 160, 104, 255) if luz < 0.5 else (129, 154, 94, 255) if luz < 0.78 else (96, 118, 70, 255)
            elif 0.95 <= r < 1.32 and c[2] <= c[1] + 20:
                p[x, y] = (5, 2, 2, 255)
    return i


def aclara(i, k=1.45):   # la luz del juego deja casi negro lo oscuro: la ropa gris, más clara (como en el inestable)
    p = i.load()
    for y in range(i.height):
        for x in range(i.width):
            r, g, b, a = p[x, y]
            if a and 24 < max(r, g, b) < 125 and max(r, g, b) - min(r, g, b) < 18:
                p[x, y] = tuple(min(255, round(v * k)) for v in (r, g, b)) + (a,)
    return i


def cuadros(anim, d):
    if d in ESPEJO:
        return [ImageOps.mirror(f) for f in cuadros(anim, ESPEJO[d])]
    s = []
    for toma, k in TOMAS[anim][d]:
        f = Image.open(f'{P}{toma}/{d}/frame_{k:03d}.png').convert('RGBA')
        o = Image.new('RGBA', (C, C))
        o.paste(f, ((C - f.width) // 2, (C - f.height) // 2))
        o = ojos(o, d)
        aclara(o)
        s.append(calva(o) if (anim, d) == ('muerte', 'north-east') and k >= 6 else o)
    return s


if __name__ == '__main__':   # → animaciones/, para tools/hoja_112.py
    import os
    import shutil
    R = 'assets/sources/durmiente-tentaculos-48/'
    L = R + 'animaciones/'
    shutil.rmtree(L, ignore_errors=True)
    os.makedirs(L + 'rotaciones')
    for d in DIRS + list(ESPEJO):
        f = ojos(Image.open(f'{R}giros/final/{ESPEJO.get(d, d)}.png').convert('RGBA'), ESPEJO.get(d, d))
        aclara(f)
        (ImageOps.mirror(f) if d in ESPEJO else f).save(f'{L}rotaciones/{d}.png')
        for anim in TOMAS:
            os.makedirs(f'{L}{anim}/{d}')
            for n, f in enumerate(cuadros(anim, d)):
                f.save(f'{L}{anim}/{d}/frame_{n:03d}.png')
    print('hecho:', L)
