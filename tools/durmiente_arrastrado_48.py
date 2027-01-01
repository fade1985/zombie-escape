"""El arrastrado a 48 px: sus animaciones, repasadas y con los ojos del mutágeno (lienzo de 64). Las tres direcciones de la izquierda son el
espejo de las de la derecha (es simétrico). PixelLab: assets/sources/durmiente-arrastrado-48/textos-pixellab.txt."""
import colorsys
from PIL import Image

P = 'assets/sources/durmiente-arrastrado-48/pixellab/'
VIVO, IRIS, OSCURO = (190, 110, 255, 255), (122, 40, 205, 255), (60, 40, 22, 255)
ESPEJO = {'west': 'east', 'south-west': 'south-east', 'north-west': 'north-east'}
ANDA, OCHO = [('arrastrarse', k) for k in range(1, 9)], range(1, 9)
TODAS = ('south', 'south-east', 'east', 'north-east', 'north')
# de cada animación y dirección, los fotogramas en orden: (toma, número)
TOMAS = {
    'arrastrarse': {**{d: ANDA for d in TODAS}, 'north': [('arrastrarse_c', k) for k in OCHO]},
    'zarpazo': {d: [('zarpazo', k) for k in OCHO] for d in TODAS},
    'golpe': {**{d: [('golpe', k) for k in range(1, 5)] for d in TODAS},   # de espaldas, a mano con su cabeza (_golpe.py)
              'north': [('golpe_mano', k) for k in (1, 2, 3, 1)]},
    'muerte': {**{d: [('muerte', k) for k in OCHO] for d in TODAS}, 'south': [('muerte_s', k) for k in OCHO],
               # de espaldas, los pasos de en medio son los del final del zarpazo, al revés (muerte_n3, con los brazos estirados, no le gustó al dueño)
               'north': [('zarpazo', 8), ('zarpazo', 7), ('zarpazo', 5), ('muerte_n', 4), ('muerte_n', 5), ('muerte_n', 6), ('muerte_n', 7),
                         ('muerte_n', 8)]},
}


def ojos(i, d):   # el blanco, morado vivo, con el iris hacia donde mira
    if d.startswith('north'):
        return i
    p, filas = i.load(), []
    for y in range(18, 36):
        for x in range(64):
            if p[x, y][3] > 127 and min(p[x, y][:3]) >= 215:
                if filas and filas[-1][-1] == (x - 1, y):
                    filas[-1].append((x, y))
                else:
                    filas.append([(x, y)])
    filas.sort(key=lambda f: f[0][1])
    for f in [f for f in filas if f[0][1] > filas[0][0][1] + 1]:   # blancos que no son los ojos (en el cuello)
        for q in f:
            p[q] = OSCURO
    filas = sorted((f for f in filas if f[0][1] <= filas[0][0][1] + 1), key=lambda f: f[0][0])
    for k, f in enumerate(filas):
        for q in f:
            p[q] = VIVO
        if len(f) > 1:
            p[f[-1] if d != 'south' or k == 0 else f[0]] = IRIS
    return i


def limpio(i):   # restos de colores que no son suyos: rojo vivo en el pecho y azul en la solapa
    p = i.load()
    for y in range(64):
        for x in range(64):
            r, v, a, t = p[x, y]
            p[x, y] = (r, v, a, 255) if t > 127 else (0, 0, 0, 0)
            if t > 127 and (a > v + 20 and a > r or r > 150 and v < 75 and r > a + 90):
                p[x, y] = OSCURO
    return i


def sueltos(i):   # solo queda lo que va unido al cuerpo (también en diagonal)
    p, visto, grupos = i.load(), set(), []
    for y in range(64):
        for x in range(64):
            if p[x, y][3] and (x, y) not in visto:
                g, cola = [], [(x, y)]
                visto.add((x, y))
                while cola:
                    a, b = cola.pop()
                    g.append((a, b))
                    for q in [(a + m, b + n) for m in (-1, 0, 1) for n in (-1, 0, 1)]:
                        if 0 <= q[0] < 64 and 0 <= q[1] < 64 and p[q][3] and q not in visto:
                            visto.add(q)
                            cola.append(q)
                grupos.append(g)
    for g in sorted(grupos, key=len)[:-1]:
        for q in g:
            p[q] = (0, 0, 0, 0)
    return i


# El dueño (1 ene) lo veía muy largo: se le quita un trozo del torso, entre la herida y los hombros. La parte de la cintura (la que queda por
# debajo de "hasta" midiendo con "mide") se acerca a los hombros lo que dice "mueve"; de espaldas, los hombros bajan hacia la cintura.
CORTES = {'east': (lambda x, y: x, 19, (4, 0)), 'south-east': (lambda x, y: x, 18, (4, 0)),
          'north-east': (lambda x, y: x - y + 32, 18, (3, -2)), 'north': (lambda x, y: y, 34, (0, 2))}


def acorta(i, d):
    if d not in CORTES:
        return i
    mide, hasta, (mx, my) = CORTES[d]
    s = Image.new('RGBA', (64, 64))
    p, q = i.load(), s.load()
    for y in range(64):
        for x in range(64):
            a, b = x - mx, y - my
            if mide(a, b) < hasta:   # lo que se ha movido
                q[x, y] = p[a, b] if 0 <= a < 64 and 0 <= b < 64 else (0, 0, 0, 0)
            else:
                q[x, y] = p[x, y]
    return s


def cuadro(toma, d, k):
    f = Image.open(f'{P}{toma}/{d}/frame_{k:03d}.png').convert('RGBA')
    o = Image.new('RGBA', (64, 64))
    o.paste(f, ((64 - f.width) // 2, (64 - f.height) // 2))
    return acorta(aclara(ojos(sueltos(limpio(o)), d)), d)


# La chaqueta, más clara y más beis (el dueño, 1 ene: la luz cálida del juego la volvía naranja oscuro). Las sombras cambian menos, y lo
# más oscuro (el pelo es del mismo marrón), nada.
TELA, TELA_CLARA = (186, 142, 92), (218, 192, 152)


def aclara(i):
    s = i.copy()
    p = s.load()
    for y in range(64):
        for x in range(64):
            r, g, b, a = p[x, y]
            h, viva, luz = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            if a and 20 <= h * 360 <= 50 and viva > 0.3 and luz > 0.36:
                t = min(1, (luz - 0.35) / 0.38)
                p[x, y] = tuple(min(250, round(c * (1 - t) + c * t * n / v)) for c, v, n in zip((r, g, b), TELA, TELA_CLARA)) + (a,)
    return s


def baja_cintura(i):
    s = Image.new('RGBA', (64, 64))
    s.paste(i.crop((0, 27, 64, 64)), (0, 27))
    s.paste(i.crop((0, 0, 64, 25)), (0, 2))
    return s


def cuadros(anim, d):
    e = ESPEJO.get(d, d)
    fs = [cuadro(t, e, k) for t, k in TOMAS[anim][e]]
    if (anim, e) == ('muerte', 'south'):   # de frente, el torso solo se ve al caer: la cintura, dos píxeles más cerca
        fs = fs[:1] + [baja_cintura(f) for f in fs[1:]]
    return fs if e == d else [f.transpose(Image.FLIP_LEFT_RIGHT) for f in fs]


if __name__ == '__main__':   # → animaciones/, para tools/hoja_112.py (las del oeste las saca ella, en espejo)
    import os
    import shutil
    R = 'assets/sources/durmiente-arrastrado-48/'
    L = R + 'animaciones/'
    shutil.rmtree(L, ignore_errors=True)
    os.makedirs(L + 'rotaciones')
    for d in TODAS:
        acorta(aclara(ojos(sueltos(limpio(Image.open(f'{R}giros/final/{d}.png').convert('RGBA'))), d)), d).save(f'{L}rotaciones/{d}.png')
        for anim in TOMAS:
            os.makedirs(f'{L}{anim}/{d}')
            for n, f in enumerate(cuadros(anim, d)):
                f.save(f'{L}{anim}/{d}/frame_{n:03d}.png')
    print('hecho:', L)
