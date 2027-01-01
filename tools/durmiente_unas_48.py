"""La de las uñas a 48 px: escoge los fotogramas de PixelLab (assets/sources/durmiente-unas-48/pixellab) y les pinta los ojos morados.
Las direcciones de la izquierda son el espejo de las de la derecha, con la mancha de sangre pintada en su lado izquierdo."""
import os
from PIL import Image, ImageOps

D = 'assets/sources/durmiente-unas-48/'
P = D + 'pixellab/'
DIRS = ['south', 'south-east', 'east', 'north-east', 'north']
ESPEJO = {'south-west': 'south-east', 'west': 'east', 'north-west': 'north-east'}
VIVO, IRIS, SANGRE = (190, 110, 255, 255), (122, 40, 205, 255), (92, 16, 10, 255)
C = 96   # la casilla (las vistas son de 80: 8 más por cada lado)
TOMAS = {
    # de lado y en diagonal, la segunda: en la primera se le hinchaba el pie de atrás. De espaldas en diagonal, otra: parecía saltar a la pata coja
    'andar': {'south': [('andar', k) for k in range(12)], 'south-east': [('andar_b', k) for k in range(12)], 'east': [('andar_b', k) for k in range(12)],
              'north-east': [('andar_ne2', k) for k in range(12)], 'north': [('andar', k) for k in range(12)]},
    # levantar las manos (3), aguantar apuntando, que es el aviso (3), el tirón al disparar (2: los fotogramas 6 y 7) y bajarlas (2). El tercer número
    # inclina el cuerpo hacia delante (o, de espaldas, hacia arriba) esos píxeles, sin mover los pies
    'lanzar': {
        'south': [('lanzar_b', k) for k in (1, 2, 3, 4, 4, 8)] + [('lanzar', 1), ('lanzar', 1), ('lanzar_b', 3), ('lanzar_b', 1)],
        'south-east': [('lanzar', k) for k in (1, 2, 3, 5)] + [('lanzar', 5, -1), ('lanzar', 6, -1), ('lanzar', 10, 1), ('lanzar', 10), ('lanzar', 2), ('lanzar', 1)],
        'east': [('lanzar', 2), ('lanzar', 3), ('lanzar', 4), ('lanzar', 5), ('lanzar', 5, -1), ('lanzar', 6, -1), ('lanzar', 7, 3), ('lanzar', 7, 2),
                 ('lanzar', 3), ('lanzar', 2)],
        'north-east': [('lanzar_c', 1), ('lanzar_c', 2), ('lanzar_b', 3), ('lanzar_b', 4), ('lanzar_b', 5, -1), ('lanzar_b', 6, -1), ('lanzar_b', 7, 3),
                       ('lanzar_b', 7, 2), ('lanzar_c', 2), ('lanzar_c', 1)],
        'north': [('lanzar_c', 2), ('lanzar_b', 2), ('lanzar_b', 8), ('lanzar_b', 4), ('lanzar_b', 5), ('lanzar_b', 6), ('lanzar_b', 5, 3), ('lanzar_b', 5, 2),
                  ('lanzar_b', 8), ('lanzar_c', 2)]},
    # de frente se iba hacia un lado (vale golpe_d, recto hacia atrás) y de espaldas le cambiaba el pelo (golpe_c)
    'golpe': {'south': [('golpe_d', k) for k in range(1, 9)], 'south-east': [('golpe', k) for k in range(1, 9)], 'east': [('golpe', k) for k in range(1, 9)],
              'north-east': [('golpe', k) for k in (2, 3, 4, 4, 5, 6, 7, 8)], 'north': [('golpe_c', k) for k in (2, 3, 4, 5, 5, 6, 7, 8)]},
    # de frente y de espaldas, hasta los cuerpos de tools/durmiente_unas_48_cuerpos.py
    'muerte': {'south': [('caida_s2', k) for k in range(1, 13)], 'south-east': [('muerte', k) for k in range(1, 13)],
               'east': [('muerte', k) for k in (1, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11)], 'north-east': [('muerte', k) for k in (2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 12)],
               'north': [('caida_n', k) for k in range(3, 15)]},
}


def alto(i):
    return i.getbbox()[1]


def ojos(i, d):   # el blanco de la cara, morado vivo, con el iris hacia la nariz (las uñas también son blancas: solo se mira la cabeza)
    if d.startswith('north'):
        return i
    p = i.load()
    b = {(x, y) for y in range(alto(i) + 5, alto(i) + 13) for x in range(38, 59) if p[x, y][3] and min(p[x, y][:3]) > 165
         and max(p[x, y][:3]) - min(p[x, y][:3]) < 40}
    medio = {'south': sum(x for x, _ in b) / max(len(b), 1), 'south-east': 53, 'east': -1}[d]
    for x, y in b:
        otro = x + 1 if x < medio else x - 1   # el vecino del lado de la nariz
        p[x, y] = IRIS if (otro, y) not in b and ((x - 1 if x < medio else x + 1), y) in b else VIVO
    return i


def sangre(i, d):   # la mancha, en su lado: sigue a la cabeza cuando sube o baja, y solo se pinta encima del vestido
    v = Image.open(f'{D}giros/final/{d}.png').convert('RGBA')
    dy = alto(i) - 8 - alto(v)
    for y in range(44, 60):
        for x in range(80):
            c = v.getpixel((x, y))
            if c[3] and c[0] > c[1] + 35 and c[0] > c[2] + 35:
                q = (x + 8, y + 8 + dy)
                f = i.getpixel(q)
                if f[3] and min(f[:3]) > 90 and f[0] >= f[1]:
                    i.putpixel(q, SANGRE)
    return i


def manga(i, d):   # de espaldas en diagonal, algún punto verde suelto en la manga: del color de la tela
    if d != 'north-east':
        return i
    p, t = i.load(), alto(i)
    tela = lambda c: c[3] and min(c[:3]) > 110 and c[0] >= c[1]
    for _ in range(2):
        for y in range(t + 17, t + 23):
            for x in range(50, 62):
                c = p[x, y]
                if c[3] and c[1] > c[0] + 8 and sum(tela(p[x + a, y + b]) for a in (-1, 0, 1) for b in (-1, 0, 1)) >= 3:
                    p[x, y] = (206, 200, 168, 255)
    return i


def tiron(i, d, n):   # inclina el cuerpo n píxeles hacia donde mira (de la cintura para arriba), o, de espaldas, sube las manos
    r = Image.new('RGBA', (C, C))
    for y in range(C):
        if d == 'north':
            r.paste(i.crop((0, y, C, y + 1)), (0, y))
            for x0, x1 in ((0, 37), (59, C)):   # solo las manos: la cabeza no se estira
                o = min(y + n, 46) if y < 46 else y
                r.paste(i.crop((x0, o, x1, o + 1)), (x0, y))
        else:
            m = n if y < 54 else round(n * (70 - y) / 16) if y < 70 else 0
            r.paste(i.crop((0, y, C, y + 1)), (m, y))
    return r


def hueso(i):   # las uñas amarillas de una toma, del color hueso de las demás
    p = i.load()
    for y in range(C):
        for x in range(C):
            c = p[x, y]
            if c[3] and c[0] > 190 and c[1] > 170 and c[2] < 185 and not (36 < x < 60):
                p[x, y] = (222, 218, 196, 255)
    return i


def vecinos(i, x, y, n):
    return [i.getpixel((a, b)) for a in range(max(0, x - n), min(C, x + n + 1)) for b in range(max(0, y - n), min(C, y + n + 1))]


# lo que no sale solo, mirado a mano: el ojo (V vivo, I iris), o cerrado y la boca sin dientes (N), por fotograma ya montado
A_MANO = {('golpe', 'south-east', 1): {(39, 39): 'V'}, ('golpe', 'south-east', 3): {(43, 39): 'V'}, ('golpe', 'south-east', 4): {(43, 41): 'I'},
          ('golpe', 'east', 1): {(41, 42): 'V', (42, 42): 'I'},
          ('muerte', 'south-east', 4): {(29, 55): 'I'}, ('muerte', 'east', 3): {(27, 57): 'V', (27, 59): 'I'}, ('muerte', 'east', 4): {(28, 57): 'V', (28, 59): 'I'},
          ('muerte', 'north-east', 3): {(44, 49): 'V', (45, 49): 'I', (46, 49): 'N', (45, 54): 'N', (46, 54): 'N'},
          ('muerte', 'north-east', 4): {(36, 64): 'N', (35, 65): 'N'}}
for _k in range(5, 12):
    A_MANO['muerte', 'south-east', _k] = {(32, 53): 'N', (28, 57): 'N'} if _k == 5 else {(32, 53): 'N'}
    A_MANO['muerte', 'east', _k] = {(30, 57): 'N', (30, 59): 'N'}
    A_MANO['muerte', 'north-east', _k] = {(30, 63): 'N', (31, 65): 'N', (36, 64): 'N', (35, 65): 'N'}


def a_mano(i, a, d, n):
    for q, c in A_MANO.get((a, d, n), {}).items():
        if i.getpixel(q)[3]:
            i.putpixel(q, {'V': VIVO, 'I': IRIS, 'N': (16, 33, 15, 255)}[c])
    return i


def trozos(s):   # los grupos de píxeles que se tocan
    s, r = set(s), []
    while s:
        pila, t = [s.pop()], set()
        while pila:
            x, y = pila.pop()
            t.add((x, y))
            for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if q in s:
                    s.remove(q)
                    pila.append(q)
        r.append(t)
    return r


def ojos_sueltos(i, d, cerrados, hasta):   # en el golpe y la muerte la cabeza se mueve: el blanco con piel y pelo cerca; al final de la muerte, cerrados
    verde = lambda c: c[3] and c[1] > c[0] + 12 and c[1] > c[2] + 12
    b = []
    for y in range(hasta):
        for x in range(C):
            c = i.getpixel((x, y))
            if c[3] and min(c[:3]) > 165 and max(c[:3]) - min(c[:3]) < 32:
                v = vecinos(i, x, y, 4)
                if sum(map(bool, map(verde, v))) >= 14 and sum(c[3] > 0 and 18 < c[0] < 45 and abs(c[0] - c[1]) < 8 for c in v) >= 6 \
                        and sum(c[3] > 0 and min(c[:3]) > 130 for c in v) <= 9 and sum(not c[3] for c in v) < 20:
                    b.append((x, y))
    medio = sum(x for x, _ in b) / max(len(b), 1) if d == 'south' else 99
    for x, y in b:
        otro = x + 1 if x < medio else x - 1
        i.putpixel((x, y), (16, 33, 15, 255) if cerrados else IRIS if (otro, y) not in b and ((x - 1 if x < medio else x + 1), y) in b else VIVO)
    return i


def sin_rojo(i):   # PixelLab le pintaba un chorro de sangre al darle
    p = i.load()
    for y in range(C):
        for x in range(C):
            if p[x, y][3] and p[x, y][0] > 90 and p[x, y][1] < 50 and p[x, y][2] < 50:
                p[x, y] = (0, 0, 0, 0)
    for t in trozos((x, y) for y in range(C) for x in range(C) if p[x, y][3]):
        if len(t) < 6:
            for q in t:
                p[q] = (0, 0, 0, 0)
    return i


def vestido(i, todo=False):   # el trozo de tela más grande (o todos los grandes, si un brazo lo parte en dos)
    tela = {(x, y) for y in range(C) for x in range(C) for c in (i.getpixel((x, y)),) if c[3] and min(c[:3]) > 90 and c[0] >= c[1] >= c[2] + 8}
    g = trozos(tela)
    if todo:
        return set().union(*(s for s in g if len(s) >= 15))
    return max(g, key=len, default=set())


def sangre_suelta(i, d, todo):   # la mancha, en el mismo sitio del vestido aunque se incline o se tumbe (la cabeza cae hacia la derecha)
    def caja(t):
        return min(x for x, _ in t), min(y for _, y in t), max(x for x, _ in t), max(y for _, y in t)
    v = Image.new('RGBA', (C, C))
    v.paste(Image.open(f'{D}giros/final/{d}.png').convert('RGBA'), (8, 8))
    m = [(x, y) for y in range(50, 66) for x in range(C) for c in (v.getpixel((x, y)),) if c[3] and c[0] > c[1] + 35 and c[0] > c[2] + 35]
    a, t = caja(vestido(v, todo)), vestido(i, todo)
    if not t:
        return i
    b = caja(t)
    fx, fy = (m[0][0] - a[0]) / (a[2] - a[0]), (m[0][1] - a[1]) / (a[3] - a[1])
    if b[2] - b[0] > (b[3] - b[1]) * 1.15:   # tumbada
        x0, y0 = round(b[2] - fy * (b[2] - b[0])), round(b[1] + fx * (b[3] - b[1]))
        f = [(0, 0), (-1, 0), (-1, 1), (-2, 1)]
    else:
        x0, y0 = round(b[0] + fx * (b[2] - b[0])), round(b[1] + fy * (b[3] - b[1]))
        f = [(x - m[0][0], y - m[0][1]) for x, y in m]
    for x, y in f:
        if (x0 + x, y0 + y) in t:
            i.putpixel((x0 + x, y0 + y), SANGRE)
    return i


def centrar(i, a, d, n):   # las caídas vienen en otro lienzo; y los pies, sin despegarse del suelo al sentarse
    if i.size != (C, C):
        r = Image.new('RGBA', (C, C))
        r.paste(i, ((C - i.width) // 2, (C - i.height) // 2))
        i = r
    if a == 'muerte' and d in ('south', 'north'):
        baja = 82 - i.getbbox()[3] if d == 'south' else {4: 3, 5: 6, 6: 4, 7: 1}.get(n, 0)
        r = Image.new('RGBA', (C, C))
        r.paste(i, (0, max(0, baja)))
        i = r
    return i


def fotogramas(a):
    R = {}
    for d in DIRS:
        if d in TOMAS[a]:
            R[d] = []
            for t, k, *n in TOMAS[a][d]:
                i = Image.open(f'{P}{t}/{d}/frame_{k:03d}.png').convert('RGBA')
                i.putalpha(i.getchannel('A').point(lambda v: 255 if v > 127 else 0))
                i = centrar(i, a, d, k)
                if a in ('golpe', 'muerte'):
                    i = ojos_sueltos(sin_rojo(i) if d == 'north-east' else i, d, a == 'muerte' and len(R[d]) >= 5, alto(i) + 14 if a == 'golpe' or len(R[d]) < 3 else C)
                    i = a_mano(i, a, d, len(R[d]))
                    if a == 'muerte' and d != 'south' and i.getbbox()[3] < 82:   # a media caída se quedaba en el aire y luego bajaba de golpe
                        r = Image.new('RGBA', (C, C))
                        r.paste(i, (0, 82 - i.getbbox()[3]))
                        i = r
                else:
                    i = ojos(i, d)
                if a == 'andar':
                    i = manga(i, d)
                elif t == 'lanzar' and d == 'south':
                    i = hueso(i)
                R[d].append(tiron(i, d, n[0]) if n else i)
    for e, d in ESPEJO.items():
        if d in R:
            R[e] = [ImageOps.mirror(i) for i in R[d]]
            if e != 'north-west':
                R[e] = [sangre_suelta(i, e, a == 'golpe') if a in ('golpe', 'muerte') else sangre(i, e) for i in R[e]]
    return R


if __name__ == '__main__':
    os.makedirs(f'{D}animaciones/rotaciones', exist_ok=True)   # las quietas, para tools/hoja_112.py
    for d in DIRS + list(ESPEJO):
        Image.open(f'{D}giros/final/{d}.png').convert('RGBA').save(f'{D}animaciones/rotaciones/{d}.png')
    for a in TOMAS:
        for d, l in fotogramas(a).items():
            os.makedirs(f'{D}animaciones/{a}/{d}', exist_ok=True)
            for k, i in enumerate(l):
                i.save(f'{D}animaciones/{a}/{d}/frame_{k:03d}.png')
