"""Monta las animaciones del científico a 48 px (como los demás durmientes, al estilo de Johnny).

  py tools/durmiente_cientifico_48_vistas.py   las 8 vistas quieto (giros/final y giros/blancos)
  py tools/durmiente_cientifico_48_cuerpos.py  los dos cuerpos caídos, de frente y de espaldas
  py tools/durmiente_cientifico_48.py          → assets/sources/durmiente-cientifico-48/animaciones/<animación>/<dirección>/

Coge las tomas buenas de PixelLab (pixellab/), las pone en una casilla de 96 y elige los fotogramas. Solo se animan cinco direcciones:
las de la izquierda son el espejo. Los ojos salen de PixelLab en blanco y aquí se pintan de morado."""
import os
import shutil
from PIL import Image

R = 'assets/sources/durmiente-cientifico-48/'
L = R + 'animaciones/'
C = 96
DIRS = ['south', 'south-east', 'east', 'north-east', 'north']
CLARO, OSCURO = (190, 110, 255, 255), (122, 40, 205, 255)
# de qué toma y qué fotogramas (en el andar, los que cierran el bucle; en el zarpazo, el que da es el quinto). Del primer zarpazo solo valen
# las diagonales, sin el fotograma de la estela verde; de perfil, el mismo brazo de principio a fin: lo levanta en lado_a y lo baja en zarpazo_b; el golpe se nota desde el primer fotograma
TOMAS = {
    'andar': {'south': ('andar', range(1, 11)), 'south-east': ('andar', range(1, 12)), 'east': ('andar', range(1, 13)),
              'north-east': ('andar', range(1, 12)), 'north': ('andar', range(1, 11))},
    'zarpazo': {'south': ('zarpazo_b', [1, 2, 3, 3, 4, 5, 6, 7]), 'south-east': ('zarpazo', [1, 2, 3, 3, 5, 6, 7, 8]),
                'east': ('zarpazo_b', [('lado_a', 2), ('lado_a', 3), ('lado_a', 4), ('lado_a', 4), 4, 5, 6, 7]), 'north-east': ('zarpazo', [1, 2, 3, 3, 5, 6, 7, 8]),
                'north': ('zarpazo_b', [1, 2, 3, 4, 5, 6, 7, 8])},
    'golpe': {'south': ('golpe', [1, 2, 3, 3, 4, 5, 6, 7]), 'south-east': ('golpe', [2, 2, 3, 3, 4, 5, 6, 7]),
              'east': ('golpe', [2, 2, 3, 4, 5, 6, 7, 8]), 'north-east': ('golpe', [1, 2, 3, 4, 5, 6, 7, 8]),
              'north': ('golpe', [2, 3, 3, 4, 5, 6, 7, 8])},
    'muerte': {'south': ('caida_s', [1, 2, 3, 4, 5, 6, 12, 12, 12, 12, 12, 12]), 'south-east': ('muerte', range(1, 13)),
               'east': ('muerte', range(1, 13)), 'north-east': ('muerte', range(1, 13)),
               'north': ('caida_n2', [2, 3, 4, 5, 6, 7, 8, 9, 16, 16, 16, 16])}}
# los que flotaban al caer, al suelo
BAJA = {('muerte', 'north'): {3: 1, 4: 2, 5: 4, 6: 5, 7: 2},
        ('muerte', 'south-east'): {5: 3}, ('muerte', 'east'): {5: 2}, ('muerte', 'north-east'): {4: 2, 5: 4, 6: 3}}


def ojos(i, d):
    """Los ojos son grupitos de píxeles blancos dentro de la cabeza (entre el pelo y la barba) y pegados a la piel: el primero, del morado
    claro y los demás, del hondo (de perfil, al revés: mira adelante). Vale también tumbado; la bata, blanca, no se toca."""
    p = i.load()
    dentro = lambda q: 0 <= q[0] < C and 0 <= q[1] < C and p[q][3] > 127
    pelo = [(x, y) for y in range(C) for x in range(C) if dentro((x, y)) and p[x, y][0] > 55 and p[x, y][0] > p[x, y][1] * 1.25 and p[x, y][0] > p[x, y][2] * 1.5]
    if d == 'north' or not pelo:
        return i
    x0, x1 = min(q[0] for q in pelo), max(q[0] for q in pelo)
    y0, y1 = min(q[1] for q in pelo), max(q[1] for q in pelo)
    blanco = lambda q: dentro(q) and min(p[q][:3]) > 140
    piel = lambda q: dentro(q) and p[q][1] > 75 and p[q][1] > p[q][0] + 12 and p[q][1] > p[q][2] + 20
    visto, grupos = set(), []
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if (x, y) in visto or not blanco((x, y)):
                continue
            grupo, cola = [], [(x, y)]
            visto.add((x, y))
            while cola:
                u, w = cola.pop()
                grupo.append((u, w))
                for q in ((u + 1, w), (u - 1, w), (u, w + 1), (u, w - 1)):
                    if q not in visto and blanco(q):
                        visto.add(q)
                        cola.append(q)
            cerca = {(u + k, w + j) for u, w in grupo for k in (-1, 0, 1) for j in (-1, 0, 1)}
            if len(grupo) <= 5 and sum(map(piel, cerca)) >= (1 if len(grupo) <= 2 else 3) and max(min(p[q][:3]) for q in grupo) > 190:
                grupos.append((sum(map(piel, cerca)), sorted(grupo, key=lambda q: (q[0], q[1]), reverse=d == 'east')))
    if not grupos:
        return i
    mejor = max(grupos, key=lambda g: g[0])[1]   # el que más piel tiene alrededor es un ojo seguro; el otro, cerca de él (de perfil, no hay otro)
    for _, grupo in grupos:
        if grupo is not mejor and ((d == 'east' and abs(grupo[0][0] - mejor[0][0]) > 2) or abs(grupo[0][1] - mejor[0][1]) > 4 or abs(grupo[0][0] - mejor[0][0]) > 9):
            continue
        for n, q in enumerate(grupo):
            p[q] = CLARO if n == 0 else OSCURO
    return i


def abre(anim, toma, d, k):
    f = Image.open(f'{R}pixellab/{toma}/{d}/frame_{k:03d}.png').convert('RGBA')
    s = Image.new('RGBA', (C, C))
    q = (C - f.width) // 2
    s.paste(f, (q, q + BAJA.get((anim, d), {}).get(k, 0)))
    return limpia(s)


def limpia(i):
    """Fuera las motas sueltas; y la corbata, azul (al caer, una toma la pintó roja)."""
    p, visto = i.load(), set()
    for y in range(C):
        for x in range(C):
            r, v, a, t = p[x, y]
            if t and r > 70 and v < 95 and r > a + 35 and r > v * 1.9:
                p[x, y] = (38, 94, 134, 255) if r > 180 else (20, 62, 97, 255)
    for y in range(C):
        for x in range(C):
            if p[x, y][3] and (x, y) not in visto:
                grupo, cola = [], [(x, y)]
                visto.add((x, y))
                while cola:
                    u, w = cola.pop()
                    grupo.append((u, w))
                    for q in ((u + k, w + j) for k in (-1, 0, 1) for j in (-1, 0, 1)):
                        if 0 <= q[0] < C and 0 <= q[1] < C and q not in visto and p[q][3]:
                            visto.add(q)
                            cola.append(q)
                if len(grupo) < 30:
                    for q in grupo:
                        p[q] = (0, 0, 0, 0)
    return i


def retoca(i, anim, toma, d, k):
    """A mano: de espaldas, al echar la cabeza atrás, la frente asomaba con una raya negra debajo, como una diadema; y de lado, al levantar
    el brazo, le aparecía un bolsillo que no tiene."""
    p, (x0, y0, x1, _) = i.load(), i.getbbox()
    if (anim, d) == ('golpe', 'north'):
        for y in range(y0 + 1, y0 + 8):
            for x in range(36, 60):
                r, v, a, t = p[x, y - 1]
                if t and v > r + 12 and v > 80 and max(p[x, y][:3]) < 40:
                    p[x, y] = (61, 43, 26, 255)
    if toma == 'lado_a':
        for y in range(60, 66):
            for x in range(45, 50):
                if min(p[x, y][:3]) > 110:
                    p[x, y] = (214, 215, 213, 255)
    return i


def guarda(i, anim, d, nombre):
    vistas = {d: i}
    if 'east' in d:
        vistas[d.replace('east', 'west')] = i.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    for v, j in vistas.items():
        os.makedirs(f'{L}{anim}/{v}' if nombre else f'{L}{anim}', exist_ok=True)
        j.save(f'{L}{anim}/{v}/{nombre}.png' if nombre else f'{L}{anim}/{v}.png')


if __name__ == '__main__':
    shutil.rmtree(L, ignore_errors=True)
    for d in DIRS:
        guarda(Image.open(f'{R}giros/final/{d}.png').convert('RGBA'), 'rotaciones', d, '')   # (las de pie, en su lienzo de 80)
    for anim, tomas in TOMAS.items():
        for d, (toma, cuales) in tomas.items():
            for n, k in enumerate(cuales):
                de, k = k if isinstance(k, tuple) else (toma, k)
                guarda(retoca(ojos(abre(anim, de, d, k), d), anim, de, d, k), anim, d, f'frame_{n:03d}')
    print('hecho:', L)
