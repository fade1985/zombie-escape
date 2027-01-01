"""El gordo a 48 px: escoge los fotogramas de PixelLab (assets/sources/durmiente-gordo-48/pixellab) y les pinta los ojos morados.
cuadros(animación, dirección) → lista de lienzos de 96×96 (tumbado ocupa 75 de ancho)."""
from PIL import Image

P = 'assets/sources/durmiente-gordo-48/pixellab/'
VIVO, IRIS = (190, 110, 255, 255), (122, 40, 205, 255)
DIRS = ['south', 'south-east', 'east', 'north-east', 'north', 'north-west', 'west', 'south-west']
VUELTA = range(1, 13)
# animación → dirección → [(toma, fotograma)]
TOMAS = {
    # en las diagonales de espaldas se ponía de perfil: otras tomas; y de frente y de espaldas abría las piernas a los lados (el dueño): desde los pies juntos
    'andar': {**{d: [('andar', k) for k in VUELTA] for d in DIRS}, 'south': [('andar_s3', k) for k in range(1, 11)], 'north': [('andar_n3', k) for k in range(1, 11)],
              'north-east': [('andar_c', k) for k in VUELTA], 'north-west': [('andar_b', k) for k in VUELTA]},
    # escupe: se echa atrás (tres fotogramas), la cabeza adelante con la boca abierta (el cuarto: ahí sale el moco) y vuelve
    'escupir': {d: [(t, k) for k in ks] for d, t, ks in (
        ('south', 'escupir_b', (1, 2, 4, 5, 6, 7, 8, 0)), ('south-east', 'escupir_b', (1, 2, 3, 4, 5, 6, 7, 8)),
        ('east', 'escupir_c', (1, 2, 3, 4, 5, 6, 7, 8)), ('north-east', 'escupir_c', (1, 2, 3, 5, 6, 7, 8, 0)),
        ('north', 'escupir_c', (1, 2, 3, 5, 6, 7, 8, 0)), ('north-west', 'escupir_b', (1, 2, 3, 5, 6, 7, 8, 0)),
        ('south-west', 'escupir_b', (1, 2, 3, 4, 5, 6, 7, 8)))},
    # el golpe se nota desde el primer fotograma
    'golpe': {**{d: [('golpe', k) for k in (2, 3, 4, 5, 6, 7, 8, 0)] for d in DIRS}, 'north': [('golpe', k) for k in (3, 4, 5, 5, 6, 7, 8, 0)],
              'north-east': [('golpe', k) for k in (4, 5, 5, 6, 6, 7, 8, 0)]},
    # de frente y de espaldas, hasta un cuerpo a su tamaño (cuerpo-a-tamano/)
    'muerte': {**{d: [('muerte', k) for k in range(1, 13)] for d in DIRS}, 'south': [('caida_s', min(k, 8)) for k in range(1, 13)],
               'north': [('caida_n', k) for k in range(1, 13)]},
}
TOMAS['escupir']['west'] = [('escupir_c', 1), ('escupir_c', 2), ('escupir_c', 3), ('escupir_b', 5), ('escupir_b', 6), ('escupir_c', 7), ('escupir_c', 8),
                            ('escupir_c', 0)]   # (en la c sacaba la lengua)


def aparta(i):   # las ampollas son casi del morado de los ojos: un poco distintas, para que el brillo del juego (ojos_mutageno.gdshader) las distinga: lucen menos
    p = i.load()
    for y in range(i.height):
        for x in range(i.width):
            c = p[x, y]
            if c[3] and any(max(abs(a - b) for a, b in zip(c[:3], o[:3])) < 8 for o in (VIVO, IRIS)):
                p[x, y] = (c[0], c[1] + 9, c[2] - 12, c[3])
    return i


def ojos(i, d):   # el blanco, morado vivo, con el iris hacia donde mira
    aparta(i)
    if d.startswith('north'):
        return i
    p = i.load()
    arriba = i.getbbox()[1]
    b = {(x, y) for y in range(arriba, arriba + 16) for x in range(i.width) if p[x, y][3] and min(p[x, y][:3]) > 200
         and max(p[x, y][:3]) - min(p[x, y][:3]) < 24}
    medio = sum(x for x, _ in b) / len(b) if b else 0
    for x, y in b:
        derecha = d.endswith('east') or d == 'south' and x < medio   # de frente, hacia la nariz
        p[x, y] = IRIS if ((x + 1 if derecha else x - 1), y) not in b else VIVO
    return i


def crema(c):
    return c[3] and c[0] > 130 and c[0] > c[2] + 25 and c[1] > 100 and c[0] > c[1]


def azul(c):
    return c[3] and c[2] > c[0] + 12 and c[2] > c[1] + 8 and c[0] < 80


def otro_lado(i):
    """De espaldas, a mitad del andar PixelLab le cambiaba de lado las ampollas de la cabeza y los brazos: el cuerpo de la cintura para arriba (con
    las manos), del revés; las piernas, las suyas."""
    p = i.load()
    filas = {y: [x for x in range(84) if crema(p[x, y])] for y in range(84)}
    bajo = max(y for y, xs in filas.items() if len(xs) > 15)
    eje = min(filas[bajo - 3]) + max(filas[bajo - 3])   # el centro del faldón, por dos
    s = Image.new('RGBA', (84, 84))
    q = s.load()
    for y in range(84):
        pantalon = [x for x in range(84) if azul(p[x, y])]
        for x in range(84):
            dentro = y > bajo + 1 and (y > bajo + 5 or pantalon and min(pantalon) - 1 <= x <= max(pantalon) + 1)
            a = x if dentro else eje - x
            if y > bajo + 1 and not dentro and pantalon and min(pantalon) - 1 <= a <= max(pantalon) + 1:
                continue   # (el pantalón del revés no: solo las manos)
            q[x, y] = p[a, y] if 0 <= a < 84 else (0, 0, 0, 0)
    return s


def sueltos(i):   # píxeles crema perdidos, lejos de la camiseta: del color de al lado
    p = i.load()
    for y in range(1, 83):
        for x in range(1, 83):
            cerca = [p[x + a, y + b] for a in (-1, 0, 1) for b in (-1, 0, 1) if a or b]
            if p[x, y][3] and sum(1 for c in cerca if c[3]) < 2:
                p[x, y] = (0, 0, 0, 0)
            elif crema(p[x, y]) and sum(map(bool, map(crema, cerca))) < 2:
                p[x, y] = min(cerca, key=lambda c: sum(c[:3]) if c[3] else 999)
    return i


DEL_REVES = {('andar_n3', k) for k in range(2, 7)}


def cuadro(toma, d, k):   # en el centro de un lienzo de 84 (cada toma viene en uno de su tamaño)
    f = Image.open(f'{P}{toma}/{d}/frame_{k:03d}.png').convert('RGBA')
    o = Image.new('RGBA', (84, 84))
    o.paste(f, ((84 - f.width) // 2, (84 - f.height) // 2))
    if (toma, k) in DEL_REVES:
        o = otro_lado(o)
    if (toma, k) == ('andar_n3', 1):   # aquí tenía una a cada lado de la cabeza
        b = o.getbbox()
        for y in range(b[1], b[1] + 6):
            for x in range(b[0], (b[0] + b[2]) // 2):
                c = o.getpixel((x, y))
                if c[3] and c[2] > 120 and c[2] > c[1] + 50:
                    o.putpixel((x, y), (107, 153, 76, 255))
    return ojos(sueltos(o) if d == 'north' else o, d)


def ojos_cayendo(i, d):   # al caer la cabeza está arriba o, ya tumbado, en el lado hacia el que cae
    aparta(i)
    p = i.load()
    x0, y0, x1, y1 = i.getbbox()
    tumbado = y1 - y0 < 44 and d != 'south'
    for y in range(y0, y1):
        for x in range(x0, x1):
            if not p[x, y][3] or min(p[x, y][:3]) <= 200 or max(p[x, y][:3]) - min(p[x, y][:3]) >= 24:
                continue
            cerca = [p[x + a, y + b] for a in (-1, 0, 1) for b in (-1, 0, 1)]
            if any(c[3] and c[2] > 120 and c[2] > c[1] + 40 and c not in (VIVO, IRIS) for c in cerca):
                continue   # el brillo de una ampolla
            if (x < x0 + 20 if d.endswith('east') else x > x1 - 22) if tumbado else y < y0 + 16:
                p[x, y] = VIVO
    return i


def limpio(i):   # fuera lo que vuela suelto (gotas, polvo): solo el cuerpo
    p = i.load()
    quedan = {(x, y) for y in range(i.height) for x in range(i.width) if p[x, y][3]}
    while quedan:
        isla, cola = set(), [quedan.pop()]
        while cola:
            x, y = cola.pop()
            isla.add((x, y))
            for q in [(x + a, y + b) for a in (-1, 0, 1) for b in (-1, 0, 1)]:
                if q in quedan:
                    quedan.remove(q)
                    cola.append(q)
        if len(isla) < 60:
            for q in isla:
                p[q] = (0, 0, 0, 0)
    return i


def baba_colgando(o, dx):
    """Al escupir abajo a la derecha la baba le rodeaba la boca entera: solo en el labio de abajo y colgando, como abajo a la izquierda (el dueño)."""
    p = o.load()
    for y in range(31 + dx, 44 + dx):   # el cerco, del color de la piel: más oscura hacia el lado de allá
        for x in range(57 + dx, 66 + dx):
            r, g, b, a = p[x, y]
            if a and g > 170 and g > r + 40:
                p[x, y] = (72, 112, 56, 255) if x - dx >= 63 or y - dx >= 41 else (95, 146, 76, 255) if y - dx > 33 else (82, 128, 64, 255)
    labio = [(58, 40), (64, 40)] + [(x, 41) for x in range(58, 65)]
    gotas = [(59, y) for y in (42, 43, 44)] + [(63, y) for y in (42, 43, 44, 45)]
    for x, y in labio + gotas:
        p[x + dx, y + dx] = (128, 240, 60, 255)
    return o


def suelto(anim, toma, d, k):
    f = limpio(Image.open(f'{P}{toma}/{d}/frame_{k:03d}.png').convert('RGBA'))
    p = f.load()
    if anim == 'escupir':   # la boca, negra por dentro: sin lengua
        for y in range(f.height):
            for x in range(f.width):
                if p[x, y][3] and p[x, y][0] > 120 and p[x, y][1] < 70 and p[x, y][0] > p[x, y][2] + 40:
                    p[x, y] = (0, 0, 0, 255)
    if (toma, k) == ('caida_s', 3):   # los dientes
        p[45, 33] = p[46, 33] = (0, 0, 0, 255)
    o = Image.new('RGBA', (C, C))
    y = (C - f.height) // 2
    if anim == 'muerte' and k:   # al caer flotaba un poco: al suelo
        y += max(0, SUELO - (f.getbbox()[3] + y))
    o.paste(f, ((C - f.width) // 2, y))
    if (toma, d) == ('escupir_b', 'south-east') and k in (4, 5, 6):
        baba_colgando(o, int(k > 4))
    return ojos_cayendo(o, d) if anim == 'muerte' else ojos(o, d)


C, SUELO = 96, 78


def cuadros(anim, d):
    if anim != 'andar':
        return [suelto(anim, t, d, k) for t, k in TOMAS[anim][d]]
    s = []
    for t, k in TOMAS[anim][d]:
        o = Image.new('RGBA', (C, C))
        o.paste(cuadro(t, d, k), (6, 6))
        s.append(o)
    return s


if __name__ == '__main__':   # → animaciones/, para tools/hoja_112.py
    import os
    import shutil
    R = 'assets/sources/durmiente-gordo-48/'
    L = R + 'animaciones/'
    shutil.rmtree(L, ignore_errors=True)
    os.makedirs(L + 'rotaciones')
    for d in DIRS:
        ojos(Image.open(f'{R}giros/final/{d}.png').convert('RGBA'), d).save(f'{L}rotaciones/{d}.png')
        for anim in TOMAS:
            os.makedirs(f'{L}{anim}/{d}')
            for n, f in enumerate(cuadros(anim, d)):
                f.save(f'{L}{anim}/{d}/frame_{n:03d}.png')
    print('hecho:', L)
