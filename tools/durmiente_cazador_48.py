"""Monta las animaciones del cazador a 48 px (las hachas cruzadas al correr).

  py tools/durmiente_cazador_48_vistas.py  las 8 vistas quieto (giros/final)
  py tools/durmiente_cazador_48.py         → assets/sources/durmiente-cazador-48/animaciones/<animación>/<dirección>/ y el GIF de muestra

Coge las tomas buenas de PixelLab (pixellab/), elige los fotogramas que se repiten sin salto y los repasa. Las del oeste, en espejo.
"""
import os
import shutil
from PIL import Image, ImageOps
from hacha_cazador_48 import cambia
from ojos_mutageno_48 import ojos

R = 'assets/sources/durmiente-cazador-48/'
P = R + 'pixellab/'
L = R + 'animaciones/'
DIRS = ['south', 'south-east', 'east', 'north-east', 'north']
ORDEN = {('correr', 'south'): range(3, 9), ('correr', 'south-east'): range(4, 12), ('correr', 'east'): range(4, 12),
         ('correr', 'north-east'): range(3, 10), ('correr', 'north'): range(3, 8)}
for d in DIRS:   # el impacto, en el cuarto
    ORDEN['hachazo', d] = [1, 2, 3, 4, 5, 7] if 'north' in d else [1, 2, 3, 5, 6, 7]
    ORDEN['poner', d] = {'east': [2, 3, 4, 6, 7, 8], 'south': [1, 2, 3, 5, 6, 7], 'north': [1, 2, 3, 5, 6, 7]}.get(d, [1, 2, 3, 4, 6, 7])
    ORDEN['ciego', d] = range(3, 9)
    ORDEN['atrapado', d] = range(3, 9) if d == 'south' else range(2, 8)
ORDEN.update({('muerte', 'south'): range(6), ('muerte', 'south-east'): [0, 1, 2, 4, 5, 12], ('muerte', 'east'): [1, 2, 3, 4, 5, 12],
              ('muerte', 'north-east'): [1, 2, 3, 4, 5, 12], ('muerte', 'north'): [4, 5, 6, 7, 8, 16]})   # acaba tumbado: el último se queda
BAJA, ABRE = 13, 4   # de espaldas en diagonal, las hachas asomaban por encima de la gorra como cuernos: bajan a los hombros (el dueño) y se abren
BAJA_NORTE = 6     # y de espaldas, lo mismo
N = (0, 0, 0, 0)


def limpio(f):   # sin medias tintas en el borde
    f.putdata([p[:3] + (255,) if p[3] > 127 else N for p in f.get_flattened_data()])
    return f


def hachas_abajo(f):   # noreste: las separa del cuerpo y las pone detrás, a los lados de la gorra
    t = f.getbbox()[1]
    izq = min(x for x in range(f.width) for y in range(t, t + 8) if f.getpixel((x, y))[3])   # el filo de la izquierda
    cuerpo, sale = f.copy(), Image.new('RGBA', f.size)
    for y in range(t, t + 11):
        n = y - t
        for x in range(f.width):
            c = f.getpixel((x, y))
            u = x - izq
            lado = -1 if u < 11 and n <= 8 or u <= 5 and n == 9 or u <= 4 and n == 10 else 0
            if u >= 15 and n <= 8 or u >= 16 and n == 9 or u >= 20 and n == 10:
                lado = 1
            if c[3] and lado and not (n == 8 and u == 10):
                cuerpo.putpixel((x, y), N)
                sale.putpixel((x + lado * ABRE, y + BAJA), c)
    for y in range(t, t + 12):   # lo que quede suelto encima de la gorra (una fila de menos de tres píxeles)
        fila = [x for x in range(f.width) if cuerpo.getpixel((x, y))[3]]
        if fila and len(fila) < 3:
            for x in fila:
                cuerpo.putpixel((x, y), N)
    return con_hachas_detras(sale, cuerpo)


def cabeza_fija(f, d):   # norte: la gorra y las hachas salían con motas sueltas distintas en cada fotograma: todas, las del 5
    bueno = Image.open(f'{P}correr/{d}/frame_005.png').convert('RGBA')
    alto = lambda i: min(y for y in range(i.height) if sum(1 for x in range(i.width) if i.getpixel((x, y))[3] > 127) >= 4)
    a, b = alto(f), alto(bueno)
    c = bueno.crop((0, b, f.width, b + 15))
    f.paste(Image.new('RGBA', (f.width, a + 15)), (0, 0))
    f.paste(c, (0, a))
    return f


# el hacha de frente (la izquierda; la otra, en espejo): del tamaño de las demás vistas, con el filo asomando por el hombro (el dueño)
HACHA = ["....BBBBBBB...",   # el talón, gris y cuadrado, y el blanco solo en el filo (el dueño)
         "...BBdggggB...",
         ".BBBgggggdB...",
         "BWgggggggdB...",
         "BWWggggggBB...",
         ".BWgggBBmB....",
         ".BWWggBBmmB...",
         "..BWWB..BmmB..",
         "..BBBB...BmmB.",
         "..........BmmB",
         "...........BmB"]
GRIS = (72, 72, 68)
TINTA = {'B': (5, 2, 2), 'W': (235, 235, 240), 'g': GRIS, 'd': (62, 70, 74), 'm': (106, 78, 56)}


def hachas_de_frente(f):   # de frente salían más pequeñas que en las demás vistas, y no asomaban por los hombros
    t = f.getbbox()[1]
    izq = min(x for x in range(f.width) for y in range(t + 5, t + 10) if f.getpixel((x, y))[3])   # el borde de la gorra
    lados = (lambda x: izq + x, lambda x: izq + 13 - x)   # (la cabeza mide 14 de ancho: el espejo)
    for lado in lados:
        for y in range(t + 15, t + 24):   # fuera las pequeñas: cuadros de la camisa
            for x in range(-5, 7):
                r, v, a, _ = f.getpixel((lado(x), y))
                metal = max(r, v, a) > 50 and max(r, v, a) - min(r, v, a) < 30
                mango = y > t + 17 and r >= 88 and 60 < v < r - 8   # (la barba es más oscura, y la piel, más verde que roja)
                if metal or mango:
                    f.putpixel((lado(x), y), ((126, 33, 28) if (x // 2 + (y - t) // 2) % 2 else (70, 22, 17)) + (255,))
        for n, fila in enumerate(HACHA):
            for x, q in enumerate(fila):
                if q != '.':
                    f.putpixel((lado(x - 10), t + 11 + n), TINTA[q] + (255,))
    return f


def con_hachas_detras(suyas, cuerpo):   # de espaldas: la misma hacha que de frente, donde iban las suyas, detrás del cuerpo
    filos = [(x, y) for y in range(suyas.height) for x in range(suyas.width) if claro(suyas.getpixel((x, y)))]
    izq, der = min(filos), max(filos, key=lambda q: q[0])
    alto = min(izq[1], der[1]) - 4
    sale = Image.new('RGBA', cuerpo.size)
    for px, s in ((izq[0], 1), (der[0], -1)):
        for n, fila in enumerate(HACHA):
            for x, q in enumerate(fila):
                if q != '.':
                    sale.putpixel((px + (x - 1) * s, alto + n), TINTA[q] + (255,))
    sale.alpha_composite(cuerpo)
    return sale


def claro(c):
    return c[3] and min(c[:3]) > 140


def hachas_de_diagonal(f):   # sureste: las mismas cabezas que de frente, encima de las suyas (los mangos ya los tiene)
    t = f.getbbox()[1]
    filos = [(x, y) for y in range(t + 11, t + 20) for x in range(f.width) if claro(f.getpixel((x, y)))]
    izq, der = min(filos), max(filos, key=lambda q: q[0])
    for (px, py), s in ((izq, 1), (der, -1)):
        for y in range(py + 2, py + 6):   # lo que asoma de las suyas por debajo: en la manga, negro; fuera, nada
            for x in range(px - 3 * s, px + 6 * s, s):
                r, v, a, o = f.getpixel((x, y))
                if o and (max(r, v, a) - min(r, v, a) < 30 or a > r + 15):
                    f.putpixel((x, y), N if s < 0 and x > der[0] - 5 else TINTA['B'] + (255,))
        for n, fila in enumerate(HACHA[:9]):
            for x, q in enumerate(fila[:11 if n < 5 else 8 if n < 7 else 6]):
                if q != '.':
                    f.putpixel((px + (x - 1) * s, py - 5 + n), TINTA[q] + (255,))
    return f


def hachas_de_lado(f):   # este: el blanco, solo en los dos filos
    t = f.getbbox()[1]
    filos = [(x, y) for y in range(t + 10, t + 20) for x in range(44, f.width) if f.getpixel((x, y))[3] and min(f.getpixel((x, y))[:3]) > 90
             and max(f.getpixel((x, y))[:3]) - min(f.getpixel((x, y))[:3]) < 30]
    a, b = min(filos)[0], max(filos)[0]
    for x, y in filos:
        if a + 1 < x < b - 2:
            f.putpixel((x, y), GRIS + (255,))
    return f


def ojos_de_frente(f):   # de frente, cada ojo son dos píxeles claros seguidos debajo de la visera (ojos() no los reconoce)
    t = f.getbbox()[1]
    for y in range(t + 6, t + 13):
        antes = None
        for x in range(34, 51):
            if min(f.getpixel((x, y))[:3]) > 190:
                f.putpixel((x, y), (122, 40, 205, 255) if antes == x - 1 else (190, 110, 255, 255))
                antes = x
    return f


def hachas_abajo_norte(f):   # norte: iban a la altura de la gorra; bajan, por detrás de los hombros
    t = f.getbbox()[1]
    cuerpo, sale = f.copy(), Image.new('RGBA', f.size)
    for y in range(t + 2, t + 13):
        for x in range(f.width):
            fuera = 1 if y > t + 10 else 0   # (ahí abajo, el borde del cuello es suyo)
            if f.getpixel((x, y))[3] and (x <= 35 - fuera or x >= 50 + fuera):
                cuerpo.putpixel((x, y), N)
                p = f.getpixel((x, y))
                if 28 < x < 57 and max(p[:3]) > 80 and p[1] >= p[0] - 4:   # el talón, gris (salía verdoso)
                    p = GRIS + (255,)
                sale.putpixel((x, y + BAJA_NORTE), p)
    return con_hachas_detras(sale, cuerpo)


ARRIBA, ABAJO, IZQ, DER = (0, -1), (0, 1), (-1, 0), (1, 0)
NO, NE, SO, SE = (-1, -1), (1, -1), (-1, 1), (1, 1)


# Al poner el cepo no se ven las hachas (el dueño).
# Por fotograma: lo que se borra de las de las manos, y la pierna o la bota que tapaban.
LIBRES = {
    ('south', 1): ([(12, 55, 31, 68)], []), ('south', 2): ([(15, 62, 29, 77), (28, 71, 36, 77)], []),
    ('south', 3): ([(15, 62, 29, 77), (28, 72, 36, 77)], []), ('south', 5): ([(15, 62, 29, 77), (28, 71, 36, 77)], []),
    ('south', 6): ([(15, 62, 32, 76)], []), ('south', 7): ([(15, 59, 31, 75)], []),
    ('south-east', 1): ([(34, 56, 41, 66), (55, 52, 70, 67)], [(34, 57, 40, 58, 'vaquero'), (34, 59, 39, 60, 'vaquero'), (34, 61, 37, 62, 'vaquero'), (34, 63, 35, 65, 'vaquero')]),
    ('south-east', 2): ([(40, 59, 49, 69), (57, 52, 72, 68)], [(44, 59, 49, 66, 'vaquero'), (44, 67, 49, 69, 'bota')]),
    ('south-east', 3): ([(41, 67, 53, 82), (56, 60, 72, 76)], [(45, 67, 51, 69, 'bota')]),
    ('south-east', 4): ([(41, 67, 53, 82), (55, 60, 72, 76)], [(45, 67, 51, 69, 'bota')]),
    ('south-east', 6): ([(40, 66, 53, 82), (56, 60, 72, 76)], [(44, 66, 51, 69, 'bota')]),
    ('south-east', 7): ([(37, 63, 43, 76), (54, 60, 70, 75)], []),
    ('east', 2): ([(43, 60, 52, 66), (53, 55, 65, 74), (50, 55, 52, 60), (47, 66, 52, 69)], [(42, 61, 47, 66, 'vaquero'), (47, 67, 51, 69, 'bota')]),
    ('east', 3): ([(46, 62, 51, 66), (52, 58, 67, 75), (49, 67, 51, 69)], [(47, 67, 50, 69, 'bota')]),
    ('east', 4): ([(50, 63, 55, 77), (55, 61, 70, 77)], []),
    ('east', 6): ([(50, 63, 55, 77), (54, 61, 70, 77)], []),
    ('east', 7): ([(45, 62, 51, 66), (52, 57, 67, 75), (48, 66, 51, 69), (49, 71, 51, 74)], [(47, 67, 50, 69, 'bota')]),
    ('east', 8): ([(41, 59, 63, 69), (48, 55, 63, 60)], [(41, 60, 46, 66, 'vaquero'), (41, 67, 47, 69, 'bota')]),
    ('north-east', 1): ([(59, 53, 73, 71), (50, 62, 56, 69)], []), ('north-east', 2): ([(60, 55, 74, 74), (52, 67, 57, 74)], []),
    ('north-east', 3): ([(61, 55, 74, 74), (52, 67, 57, 74)], []), ('north-east', 4): ([(61, 55, 74, 74), (51, 67, 57, 74)], []),
    ('north-east', 6): ([(60, 54, 73, 72), (51, 65, 56, 72)], []), ('north-east', 7): ([(56, 53, 70, 70), (48, 58, 51, 63)], []),
    ('north', 1): ([(14, 55, 23, 70, True), (24, 55, 32, 70)], []), ('north', 2): ([(14, 64, 26, 77, True), (27, 64, 31, 77), (32, 71, 33, 77)], []),
    ('north', 3): ([(14, 64, 26, 77, True), (27, 64, 31, 77), (32, 71, 33, 77)], []), ('north', 5): ([(14, 64, 26, 77, True), (27, 64, 31, 77), (32, 71, 33, 77)], []),
    ('north', 6): ([(14, 64, 26, 77, True), (27, 64, 31, 77), (32, 71, 33, 77)], []), ('north', 7): ([(14, 57, 23, 71, True), (24, 57, 31, 71)], []),
}
# de espaldas, las manos quedaban huecas al quitar los mangos: dónde empieza cada una (la derecha, en espejo)
MANOS = {1: (27, 59), 2: (28, 69), 3: (28, 69), 5: (28, 69), 6: (28, 67), 7: (27, 60)}
MANO = ('BVVVVB', 'BVVVvB', 'BVvVvB', 'BvVvvB', '.BBBB.')


def con_manos(f, k):
    x0, y0 = MANOS[k]
    tinta = {'B': (0, 0, 0, 255), 'V': (139, 160, 90, 255), 'v': (88, 112, 60, 255)}
    for lado in (lambda x: x, lambda x: 83 - x):
        for y in range(y0 - 4, 80):                         # por encima de la mano, solo las motas sueltas de fuera
            for x in range(12, x0 + 4 if y >= y0 else 27):
                f.putpixel((lado(x), y), (0, 0, 0, 0))
        for j, fila in enumerate(MANO):
            for i, c in enumerate(fila):
                if c in tinta:
                    f.putpixel((lado(x0 - 1 + i), y0 + j), tinta[c])
    return f


def sin_hachas(d, k):
    borra, rellena = LIBRES[d, k]
    if d in ('south', 'north'):
        borra = borra + [(83 - x1, y0, 83 - x0, y1, *q) for x0, y0, x1, y1, *q in borra]
    return borra, [], rellena


def par(borra, h):   # de frente y de espaldas, lo mismo a los dos lados
    voltea = lambda v: (-v[0], v[1])
    return (borra + [(83 - x1, y0, 83 - x0, y1, *t) for x0, y0, x1, y1, *t in borra],
            [h, ((83 - h[0][0], h[0][1]), voltea(h[1]), voltea(h[2]), h[3], h[4])])


# las hachas de cada fotograma (ver hacha_cazador_48.py)
HACHAS = {
    ('hachazo', 'south', 1): par([(12, 48, 23, 62)], ((24, 54), IZQ, ABAJO, 2, 'detras')),
    ('hachazo', 'south', 2): par([(14, 13, 27, 26)], ((22, 27), ARRIBA, IZQ, 3, 'detras')),
    ('hachazo', 'south', 3): par([(27, 6, 37, 20)], ((27, 20), NE, NO, 2, 'detras')),
    ('hachazo', 'south', 5): par([(22, 62, 31, 76), (32, 71, 34, 76)], ((30, 62), SO, SE, 1, 'delante')),
    ('hachazo', 'south', 6): par([(22, 62, 31, 76), (32, 71, 34, 76)], ((30, 62), SO, SE, 1, 'delante')),
    ('hachazo', 'south', 7): par([(22, 60, 32, 76)], ((29, 60), SO, SE, 1, 'delante')),
    ('hachazo', 'south-east', 1): ([(26, 20, 37, 29), (26, 30, 35, 33), (53, 20, 68, 33)],
                                   [((33, 33), ARRIBA, IZQ, 4, 'detras'), ((59, 33), ARRIBA, DER, 4, 'detras')]),
    ('hachazo', 'south-east', 2): ([(15, 12, 26, 28), (41, 6, 51, 20)], [((26, 23), IZQ, ARRIBA, 2, 'detras'), ((51, 21), NO, NE, 2, 'detras')]),
    ('hachazo', 'south-east', 3): ([(13, 12, 25, 28), (37, 6, 47, 20)], [((25, 22), IZQ, ARRIBA, 2, 'detras'), ((48, 21), NO, NE, 2, 'detras')]),
    ('hachazo', 'south-east', 5): ([(57, 57, 70, 71)], [((40, 61), ABAJO, DER, 2, 'delante'), ((57, 59), SE, SO, 2, 'detras')]),
    ('hachazo', 'south-east', 6): ([(57, 57, 70, 71)], [((40, 61), ABAJO, DER, 2, 'delante'), ((57, 59), SE, SO, 2, 'detras')]),
    ('hachazo', 'south-east', 7): ([(55, 56, 69, 71)], [((38, 60), ABAJO, DER, 2, 'delante'), ((55, 58), SE, SO, 2, 'detras')]),
    ('hachazo', 'east', 1): ([(48, 32, 68, 51)], [((55, 43), NE, SE, 1, 'detras'), ((48, 45), NE, SE, 2, 'delante')]),
    ('hachazo', 'east', 2): ([(26, 6, 53, 21), (34, 21, 38, 24), (47, 21, 50, 24)], [((49, 24), NO, NE, 2, 'detras'), ((37, 24), NO, NE, 2, 'detras')]),
    ('hachazo', 'east', 3): ([(17, 8, 32, 28), (32, 6, 43, 20)], [((43, 21), NO, NE, 2, 'detras'), ((32, 23), IZQ, ARRIBA, 3, 'detras')]),
    ('hachazo', 'east', 5): ([(51, 57, 69, 73)], [((57, 58), SE, SO, 2, 'detras'), ((50, 60), SE, SO, 2, 'delante')]),
    ('hachazo', 'east', 6): ([(50, 56, 68, 73)], [((55, 57), SE, SO, 2, 'detras'), ((48, 60), SE, SO, 2, 'delante')]),
    ('hachazo', 'east', 7): ([(50, 55, 66, 73)], [((52, 56), SE, SO, 2, 'detras'), ((45, 59), SE, SO, 2, 'delante')]),
    ('hachazo', 'north-east', 1): ([(52, 16, 64, 31), (51, 16, 51, 25)], [((56, 31), ARRIBA, DER, 3, 'detras')]),
    ('hachazo', 'north-east', 2): ([(22, 6, 51, 21), (30, 21, 33, 23), (48, 21, 50, 23)], [((33, 23), NO, NE, 2, 'detras'), ((48, 23), NO, NE, 2, 'detras')]),
    ('hachazo', 'north-east', 3): ([(20, 6, 48, 20), (28, 20, 31, 22)], [((31, 22), NO, NE, 2, 'detras'), ((47, 22), NO, NE, 2, 'detras')]),
    ('hachazo', 'north-east', 4): ([(60, 55, 72, 73), (57, 65, 59, 73)], [((59, 62), DER, ABAJO, 2, 'detras')]),
    ('hachazo', 'north-east', 5): ([(59, 54, 71, 73), (56, 64, 58, 73)], [((58, 61), DER, ABAJO, 2, 'detras')]),
    ('hachazo', 'north-east', 7): ([(55, 53, 69, 71)], [((55, 59), DER, ABAJO, 2, 'detras')]),
    ('hachazo', 'north', 1): par([(17, 28, 23, 40, True), (24, 28, 27, 40)], ((24, 41), ARRIBA, IZQ, 2, 'detras')),
    ('hachazo', 'north', 2): par([(20, 12, 32, 26)], ((27, 26), ARRIBA, IZQ, 2, 'detras')),
    ('hachazo', 'north', 3): par([(22, 5, 34, 21)], ((30, 21), ARRIBA, IZQ, 2, 'detras')),
    ('hachazo', 'north', 4): par([(25, 59, 33, 67), (25, 68, 31, 71)], ((32, 62), SO, SE, 1, 'detras')),
    ('hachazo', 'north', 5): par([(25, 59, 33, 67), (25, 68, 31, 71)], ((32, 61), SO, SE, 1, 'detras')),
    ('hachazo', 'north', 7): par([(25, 57, 33, 67)], ((32, 59), SO, SE, 1, 'detras')),
    # atrapado: se inclina a un lado, así que de frente y de espaldas cada hacha va a su altura
    ('atrapado', 'south', 3): ([(18, 54, 27, 68), (55, 58, 65, 70)], [((28, 56), SO, SE, 1, 'detras'), ((56, 58), SE, SO, 1, 'detras')]),
    ('atrapado', 'south', 4): ([(17, 54, 27, 67), (56, 58, 66, 70)], [((27, 56), SO, SE, 1, 'detras'), ((57, 59), SE, SO, 1, 'detras')]),
    ('atrapado', 'south', 5): ([(16, 53, 27, 66), (56, 58, 67, 70)], [((27, 55), SO, SE, 1, 'detras'), ((58, 59), SE, SO, 1, 'detras')]),
    ('atrapado', 'south', 6): ([(16, 52, 26, 65), (57, 58, 68, 70)], [((26, 54), SO, SE, 1, 'detras'), ((59, 59), SE, SO, 1, 'detras')]),
    ('atrapado', 'south', 7): ([(17, 53, 27, 66), (56, 57, 67, 69)], [((27, 55), SO, SE, 1, 'detras'), ((58, 58), SE, SO, 1, 'detras')]),
    ('atrapado', 'south', 8): ([(18, 54, 28, 67), (55, 57, 66, 69)], [((28, 56), SO, SE, 1, 'detras'), ((57, 58), SE, SO, 1, 'detras')]),
    ('atrapado', 'south-east', 2): ([(31, 59, 34, 68), (54, 54, 66, 67)], [((34, 58), ABAJO, DER, 2, 'delante'), ((55, 55), SE, SO, 1, 'detras')]),
    ('atrapado', 'south-east', 3): ([(31, 59, 35, 70), (55, 54, 67, 68)], [((35, 59), ABAJO, DER, 2, 'delante'), ((56, 56), SE, SO, 1, 'detras')]),
    ('atrapado', 'south-east', 4): ([(32, 59, 36, 70), (56, 55, 68, 69)], [((36, 59), ABAJO, DER, 2, 'delante'), ((57, 57), SE, SO, 1, 'detras')]),
    ('atrapado', 'south-east', 5): ([(31, 59, 36, 70), (55, 55, 67, 69)], [((36, 59), ABAJO, DER, 2, 'delante'), ((57, 57), SE, SO, 1, 'detras')]),
    ('atrapado', 'south-east', 6): ([(31, 59, 35, 70), (55, 54, 67, 68)], [((35, 59), ABAJO, DER, 2, 'delante'), ((56, 56), SE, SO, 1, 'detras')]),
    ('atrapado', 'south-east', 7): ([(31, 60, 34, 69), (54, 54, 66, 68)], [((34, 59), ABAJO, DER, 2, 'delante'), ((55, 56), SE, SO, 1, 'detras')]),
    ('atrapado', 'east', 2): ([(36, 59, 46, 67), (47, 54, 52, 65)], [((36, 58), SE, SO, 1, 'delante')], [(37, 59, 45, 66, 'vaquero')]),
    ('atrapado', 'east', 3): ([(32, 58, 40, 69)], [((34, 57), ABAJO, IZQ, 3, 'delante')], [(37, 60, 41, 67, 'vaquero')]),
    ('atrapado', 'east', 4): ([(28, 57, 38, 69)], [((32, 56), ABAJO, IZQ, 3, 'delante')], [(37, 60, 41, 66, 'vaquero')]),
    ('atrapado', 'east', 5): ([(28, 56, 37, 69)], [((31, 55), ABAJO, IZQ, 3, 'delante')], [(37, 59, 41, 66, 'vaquero')]),
    ('atrapado', 'east', 6): ([(32, 58, 40, 69)], [((34, 57), ABAJO, IZQ, 3, 'delante')], [(37, 60, 41, 67, 'vaquero')]),
    ('atrapado', 'east', 7): ([(36, 60, 46, 68), (47, 55, 52, 65)], [((36, 59), SE, SO, 1, 'delante')], [(37, 60, 45, 67, 'vaquero')]),
    ('atrapado', 'north-east', 2): ([(51, 55, 63, 67), (28, 56, 33, 65)], [((52, 57), DER, ABAJO, 2, 'detras'), ((31, 57), ABAJO, IZQ, 1, 'detras')]),
    ('atrapado', 'north-east', 3): ([(51, 54, 62, 65), (27, 55, 32, 64)], [((51, 56), DER, ABAJO, 2, 'detras'), ((30, 56), ABAJO, IZQ, 1, 'detras')]),
    ('atrapado', 'north-east', 4): ([(50, 53, 61, 60), (51, 61, 61, 65, True), (26, 55, 31, 63)], [((50, 55), DER, ABAJO, 2, 'detras'), ((29, 55), ABAJO, IZQ, 1, 'detras')]),
    ('atrapado', 'north-east', 5): ([(50, 53, 60, 60), (51, 61, 60, 65), (25, 55, 31, 63)], [((50, 55), DER, ABAJO, 2, 'detras'), ((28, 55), ABAJO, IZQ, 1, 'detras')]),
    ('atrapado', 'north-east', 6): ([(51, 54, 62, 65), (27, 56, 32, 64), (33, 59, 33, 63, True)], [((51, 56), DER, ABAJO, 2, 'detras'), ((30, 56), ABAJO, IZQ, 1, 'detras')]),
    ('atrapado', 'north-east', 7): ([(52, 54, 63, 66), (28, 57, 33, 65)], [((52, 56), DER, ABAJO, 2, 'detras'), ((31, 57), ABAJO, IZQ, 1, 'detras')]),
    ('atrapado', 'north', 2): ([(20, 57, 27, 69), (56, 57, 64, 69)], [((27, 59), SO, SE, 1, 'detras'), ((56, 59), SE, SO, 1, 'detras')]),
    ('atrapado', 'north', 3): ([(19, 57, 26, 69), (56, 57, 64, 69)], [((26, 59), SO, SE, 1, 'detras'), ((57, 59), SE, SO, 1, 'detras')]),
    ('atrapado', 'north', 4): ([(19, 58, 27, 70), (57, 58, 65, 70)], [((26, 60), SO, SE, 1, 'detras'), ((58, 60), SE, SO, 1, 'detras')]),
    ('atrapado', 'north', 5): ([(46, 36, 46, 36, True), (19, 57, 26, 69), (56, 57, 64, 69)], [((26, 59), SO, SE, 1, 'detras'), ((57, 59), SE, SO, 1, 'detras')]),
    ('atrapado', 'north', 6): ([(20, 56, 27, 68), (55, 57, 64, 69)], [((27, 58), SO, SE, 1, 'detras'), ((57, 58), SE, SO, 1, 'detras')]),
    ('atrapado', 'north', 7): ([(47, 26, 47, 33, True), (21, 56, 28, 67), (55, 56, 63, 67)], [((28, 58), SO, SE, 1, 'detras'), ((56, 58), SE, SO, 1, 'detras')]),
}


# la fila de los ojos de cada fotograma (con los brazos en alto, lo de más arriba son las hachas y no la gorra)
OJOS = {('hachazo', 'south'): {1: 31, 2: 30, 3: 30, 5: 35, 6: 35, 7: 33},
        ('hachazo', 'south-east'): {1: 30, 2: 30, 3: 30, 5: 34, 6: 34, 7: 32},
        ('hachazo', 'east'): {1: 30, 2: 30, 3: 30, 5: 33, 6: 32, 7: 31},
        ('poner', 'south'): {1: 36, 2: 49, 3: 50, 5: 49, 6: 42, 7: 36},
        ('poner', 'south-east'): {1: 33, 2: 40, 3: 48, 4: 49, 6: 47, 7: 40},
        ('poner', 'east'): {2: 35, 3: 39, 4: 43, 6: 44, 7: 38, 8: 32},
        ('atrapado', 'south'): {3: 34, 4: 35, 5: 36, 6: 36, 7: 35, 8: 34},
        ('atrapado', 'south-east'): {2: 31, 3: 32, 4: 33, 5: 33, 6: 33, 7: 32},
        ('atrapado', 'east'): {2: 30, 3: 33, 4: 35, 5: (35, 36), 6: (33, 34), 7: 31}}
# de espaldas, al agacharse se quedaba sin cabeza: la de su primer fotograma, asomando por encima de los hombros (fila en la que acaba lo
# que había, y fila en la que empieza la cabeza)
CABEZA = {2: (47, 41), 3: (47, 42), 5: (47, 42), 6: (46, 40)}


def con_cabeza(f, k):
    acaba, empieza = CABEZA[k]
    f.paste(Image.new('RGBA', (f.width, acaba + 1)), (0, 0))
    primero = limpio(Image.open(f'{P}poner/north/frame_001.png').convert('RGBA'))
    sale = Image.new('RGBA', f.size)
    sale.paste(primero.crop((35, 32, 49, 42)), (35, empieza))
    sale.alpha_composite(f)
    return sale


def ojos_en(f, y, lado):
    x = 36
    while x < 58:
        n = 0
        while min(f.getpixel((x + n, y))[:3]) > 190 and f.getpixel((x + n, y))[3]:
            n += 1
        for k in range(n):
            vivo = k == n - 1 if lado else k == 0   # (de lado mira a la derecha: lo vivo, delante)
            f.putpixel((x + k, y), ((190, 110, 255) if vivo else (122, 40, 205)) + (255,))
        x += n + 1
    return f


# atrapado, en la diagonal de frente, la pierna de este lado se perdía detrás del hacha: la de su fotograma 2 (a la derecha, hacia arriba)
PIERNA = {3: (1, 1), 4: (2, 2), 5: (2, 2), 6: (1, 1)}


# ciego: la mano con la que se tapa los ojos suelta el hacha (de frente se quedaba flotando) y solo lleva la otra
CIEGO = {
    ('south', 3): ([(48, 14, 62, 29, True)], (28, 58)), ('south', 4): ([(45, 9, 54, 23, True), (47, 24, 50, 25, True)], (27, 57)),
    ('south', 5): ([(36, 9, 49, 23, True)], (27, 57)), ('south', 6): ([(34, 9, 45, 24, True)], (26, 56)),
    ('south', 7): ([(33, 9, 43, 24, True)], (27, 56)), ('south', 8): ([(32, 9, 43, 23, True)], (28, 56)),
    ('south-east', 3): ([(26, 56, 34, 67)], (29, 56)), ('south-east', 4): ([(26, 57, 34, 68)], (29, 57)),
    ('south-east', 5): ([(27, 57, 34, 68)], (30, 57)), ('south-east', 6): ([(28, 56, 34, 68)], (31, 56)),
    ('south-east', 7): ([(28, 56, 34, 68)], (31, 56)), ('south-east', 8): ([(27, 55, 34, 67)], (30, 55)),
    ('east', 3): ([(37, 60, 45, 67)], (37, 59)), ('east', 4): ([(34, 59, 43, 68)], (35, 59)), ('east', 5): ([(32, 59, 42, 68)], (33, 59)),
    ('east', 6): ([(31, 58, 40, 68)], (32, 58)), ('east', 7): ([(32, 59, 42, 68)], (33, 59)), ('east', 8): ([(34, 59, 43, 68)], (35, 59)),
    # en la diagonal de espaldas le salían tres brazos: fuera el que colgaba a la izquierda
    ('north-east', 3): ([(51, 54, 62, 66), (24, 39, 33, 49, True), (24, 50, 34, 64, True)], (52, 57)),
    ('north-east', 4): ([(49, 55, 60, 66), (24, 39, 34, 54, True), (24, 55, 35, 64, True)], (50, 57)),
    ('north-east', 5): ([(49, 56, 59, 67), (24, 39, 35, 62, True)], (50, 58)),
    ('north-east', 6): ([(49, 59, 59, 67), (52, 68, 59, 69), (24, 40, 36, 58, True), (24, 59, 34, 64, True)], (50, 59)),
    ('north-east', 7): ([(51, 59, 62, 67), (53, 68, 62, 69), (24, 40, 36, 58, True), (24, 59, 35, 64, True)], (52, 59)),
    ('north-east', 8): ([(53, 58, 63, 69), (24, 41, 36, 58, True), (24, 59, 35, 64, True)], (54, 58)),
    ('north', 3): ([], (27, 60)), ('north', 4): ([], (26, 59)), ('north', 5): ([], (26, 58)),
    ('north', 6): ([], (25, 58)), ('north', 7): ([], (26, 59)), ('north', 8): ([], (27, 60)),
}
SUBE = {'south-east': {3: 0, 4: 1, 5: 1, 6: 0, 7: -1, 8: -1}, 'north': {3: 0, 4: -1, 5: -2, 6: -2, 7: -1, 8: 0}}
MANGA = {'south-east': {39: (50, 56), 40: (50, 55), 41: (49, 54), 42: (49, 53), 43: (48, 52), 44: (48, 51), 45: (48, 49)},   # del codo al hombro
         'north': {33: (48, 50), 34: (48, 51), 35: (48, 51), 36: (48, 51), 37: (48, 50), 38: (48, 49)}}                       # el codo levantado
ROJOS = ((125, 30, 25, 255), (92, 22, 20, 255), (62, 13, 12, 255))


MOTAS = {('south', 5): [(35, 36), (28, 44)], ('south', 6): [(35, 56)], ('south', 7): [(28, 47)], ('south', 8): [(35, 36), (36, 36)],
         ('north-east', 3): [(33, 65), (41, 65), (41, 66)], ('north-east', 4): [(33, 38), (34, 38)], ('north-east', 5): [(34, 38)],
         ('north-east', 8): [(34, 39), (34, 40), (35, 39), (35, 40), (35, 41)]}


def manga(f, d, k):   # por detrás de lo que ya hay
    tela = {(x, y + SUBE[d][k]): ROJOS[(x // 2 % 2) + (y // 2 % 2)] for y, (a, b) in MANGA[d].items() for x in range(a, b + 1)}
    capa = Image.new('RGBA', f.size)
    for x, y in tela:
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            capa.putpixel((x + a, y + b), (5, 2, 2, 255))
    for q, c in tela.items():
        capa.putpixel(q, c)
    capa.alpha_composite(f)
    if d == 'north':                                        # el codo va por delante del borde recto que traía
        for (x, y), c in tela.items():
            if x >= 48:
                capa.putpixel((x, y), c)
    return capa


def ciego(f, d, k):
    borra, mano = CIEGO[d, k]
    x, y = mano
    if d in MANGA:
        f = manga(f, d, k)
    if d in ('south', 'north'):
        h = (mano, SO, SE, 1, 'detras')
        borra = borra + [(x - 10, y - 2, x, y + 11)]
    else:
        h = {'south-east': (mano, ABAJO, DER, 2, 'detras'), 'east': (mano, SE, SO, 1, 'delante'), 'north-east': (mano, DER, ABAJO, 2, 'detras')}[d]
    f = cambia(f, borra, [h], [(38, 60, 45, 66, 'vaquero')] if d == 'east' else [])
    for q in MOTAS.get((d, k), ()):
        f.putpixel(q, (0, 0, 0, 0))
    if d == 'north-east':                                   # el borde de la espalda, donde estaba el brazo que sobraba
        hueco = [(x, y) for y in range(34, 68) for x in range(28, 42) if not f.getpixel((x, y))[3]
                 and f.getpixel((x + 1, y))[3] and max(f.getpixel((x + 1, y))[:3]) > 40 and not any(f.getpixel((i, y))[3] for i in range(28, x))]
        for q in hueco:
            f.putpixel(q, (5, 2, 2, 255))
    return ImageOps.mirror(f) if d == 'north' else f        # de espaldas, el hacha en la misma mano que en las demás vistas


# muerte: de frente y de espaldas son las caídas hasta un cuerpo preparado (durmiente_cazador_48_cuerpos.py), que ya acaban con nuestras hachas
MUERTE = {
    ('south', 0): par([(17, 58, 28, 70)], ((29, 57), SO, SE, 1, 'detras')), ('south', 1): par([(15, 59, 25, 69)], ((25, 58), SO, SE, 1, 'detras')),
    ('south', 2): par([(10, 60, 18, 70)], ((19, 62), IZQ, ABAJO, 2, 'detras')), ('south', 3): par([(7, 53, 17, 63)], ((18, 59), IZQ, ABAJO, 2, 'detras')),
    ('south-east', 0): ([(33, 58, 39, 67), (54, 54, 66, 67)], [((35, 57), ABAJO, DER, 2, 'delante'), ((54, 55), SE, SO, 2, 'detras')], [(35, 59, 39, 65, 'vaquero'), (35, 66, 39, 67, 'bota')]),
    ('south-east', 1): ([(33, 59, 39, 68), (55, 55, 66, 67)], [((35, 58), ABAJO, DER, 2, 'delante'), ((55, 56), SE, SO, 2, 'detras')], [(35, 59, 39, 66, 'vaquero'), (35, 67, 39, 68, 'bota')]),
    ('south-east', 2): ([(32, 57, 38, 65), (52, 52, 63, 63)], [((32, 58), SE, SO, 1, 'delante'), ((52, 54), DER, ABAJO, 3, 'detras')]),
    ('south-east', 4): ([(18, 48, 28, 53), (50, 34, 61, 41)], [((23, 56), IZQ, ABAJO, 1, 'detras'), ((52, 42), ARRIBA, DER, 2, 'detras')]),
    ('south-east', 5): ([(20, 65, 32, 74), (57, 44, 68, 51)], [((32, 65), SO, SE, 1, 'detras'), ((57, 49), DER, ABAJO, 1, 'detras')]),
    ('east', 1): ([(41, 61, 50, 69), (51, 57, 59, 68)], [((40, 61), SE, SO, 1, 'delante'), ((50, 59), DER, ABAJO, 1, 'detras')], [(41, 60, 48, 66, 'vaquero'), (41, 67, 49, 69, 'bota')]),
    ('east', 2): ([(41, 62, 50, 70), (50, 58, 59, 68)], [((40, 62), SE, SO, 1, 'delante'), ((50, 60), DER, ABAJO, 1, 'detras')], [(41, 61, 48, 67, 'vaquero'), (41, 68, 49, 70, 'bota')]),
    ('east', 3): ([(45, 56, 54, 65), (52, 49, 62, 60)], [((45, 58), DER, ABAJO, 3, 'delante'), ((52, 54), DER, ARRIBA, 2, 'detras')], [(45, 57, 50, 65, 'vaquero')]),
    ('east', 4): ([(38, 49, 47, 56), (44, 42, 53, 50)], [((40, 56), ARRIBA, DER, 1, 'delante'), ((46, 50), ARRIBA, DER, 2, 'detras')]),
    ('east', 5): ([(42, 57, 51, 65), (46, 49, 55, 56)], [((44, 65), DER, ABAJO, 1, 'delante'), ((48, 57), ARRIBA, DER, 1, 'detras')], [(43, 58, 51, 65, 'vaquero')]),
    ('east', 12): ([(45, 69, 56, 75), (49, 53, 58, 58)], [((45, 70), DER, ABAJO, 2, 'delante'), ((48, 58), DER, ARRIBA, 1, 'detras')]),
    ('north-east', 1): ([(57, 51, 67, 62), (57, 54, 62, 57, True), (35, 57, 39, 62)], [((57, 56), DER, ABAJO, 2, 'detras'), ((34, 53), ABAJO, IZQ, 2, 'detras')]),
    ('north-east', 2): ([(57, 45, 67, 56), (56, 51, 59, 53, True)], [((57, 53), NE, SE, 1, 'detras')]),
    ('north-east', 3): ([(42, 49, 51, 57), (42, 41, 54, 49)], [((43, 57), ARRIBA, DER, 1, 'delante'), ((47, 49), ARRIBA, DER, 2, 'detras')]),
    ('north-east', 4): ([(46, 57, 55, 66), (48, 46, 59, 54)], [((47, 66), DER, ABAJO, 1, 'delante'), ((51, 54), ARRIBA, DER, 1, 'detras')], [(46, 58, 55, 66, 'vaquero')]),
    ('north-east', 5): ([(47, 64, 57, 74), (51, 51, 62, 59)], [((48, 69), DER, ABAJO, 2, 'delante'), ((51, 57), DER, ARRIBA, 1, 'detras')], [(50, 63, 56, 67, 'vaquero')]),
    ('north', 4): par([(19, 54, 25, 64)], ((25, 57), SO, SE, 1, 'detras')), ('north', 5): par([(17, 46, 22, 58), (20, 44, 25, 49, True)], ((22, 54), IZQ, ABAJO, 1, 'detras')),
    ('north', 6): par([(12, 40, 25, 49)], ((22, 50), ARRIBA, IZQ, 1, 'detras')), ('north', 7): par([(8, 44, 18, 54)], ((19, 53), NO, SO, 1, 'detras')),
    ('north', 8): par([(5, 49, 15, 60)], ((16, 56), IZQ, ABAJO, 2, 'detras')),
}
MUERTE['south-east', 12], MUERTE['north-east', 12] = MUERTE['south-east', 5], MUERTE['north-east', 5]
BARBA = {3: (30, 49, 36, 58), 4: (26, 50, 32, 61), 5: (25, 52, 31, 64), 12: (25, 52, 31, 64)}   # al noreste la perdía al caer
OJOS_MUERTE = {('south-east', 0): 31, ('south-east', 1): 32, ('south-east', 2): 35, ('east', 1): 32, ('east', 2): 33, ('east', 3): 35}
MARRON = ((84, 60, 41, 255), (66, 45, 29, 255), (46, 31, 20, 255))


def muere(d, k):
    carpeta = {'south': 'caida_s', 'north': 'caida_n'}.get(d, 'muerte')
    f = limpio(Image.open(f'{P}{carpeta}/{d}/frame_{k:03d}.png').convert('RGBA'))
    if f.width > 84:
        x = (f.width - 84) // 2
        f = f.crop((x, 6, x + 84, 90))
    if d == 'north-east':
        x0, y0, x1, y1 = BARBA.get(k, (0, 0, -1, -1))
        for y in range(f.height):
            for x in range(f.width):
                c = f.getpixel((x, y))
                if x0 <= x <= x1 and y0 <= y <= y1 and c[3] and c[1] > c[0] + 8 and c[1] > c[2] + 8:
                    f.putpixel((x, y), MARRON[0 if c[1] > 130 else 1 if c[1] > 90 else 2])
                elif x >= 46 and y >= 57 and c[3] and c[0] > c[1] + 40 and c[0] > 2 * c[1]:   # una mancha roja en la rodilla: el barro
                    f.putpixel((x, y), MARRON[0])
    hebilla = {(x, y): f.getpixel((x, y)) for x in range(37, 48) for y in range(50, 63) if min(f.getpixel((x, y))) > 120} if d == 'south' else {}
    if d == 'south' and k < 2:
        f = ojos_de_frente(f)
    elif (d, k) in OJOS_MUERTE:
        f = ojos_en(f, OJOS_MUERTE[d, k], d == 'east')
    elif (d, k) == ('east', 4):
        f = ojos(f, d, muerte=True)
    if (d, k) in MUERTE:                                    # (lo blanco que quede, a negro: los ojos, ya cerrados)
        f = cambia(f, *MUERTE[d, k])
        for q, c in hebilla.items():
            f.putpixel(q, c)
    return f


def abre(anim, d, k):
    if anim == 'muerte':
        return muere(d, k)
    f = limpio(Image.open(f'{P}{anim}/{d}/frame_{k:03d}.png').convert('RGBA'))
    if (anim, d) == ('correr', 'north-east'):
        f = hachas_abajo(f)
    if (anim, d) == ('correr', 'north'):
        f = hachas_abajo_norte(limpio(cabeza_fija(f, d)))
    if (anim, d) == ('poner', 'north') and k in CABEZA:
        f = con_cabeza(f, k)
    if anim == 'ciego':                                     # se tapa los ojos: no hay que pintarlos
        return ciego(f, d, k)
    if (anim, d) in OJOS:
        filas = OJOS[anim, d][k]
        for y in (filas if isinstance(filas, tuple) else (filas,)):   # con la cabeza torcida, en dos filas
            f = ojos_en(f, y, d == 'east')
    else:
        f = ojos_de_frente(f) if d == 'south' else ojos(f, d)
    if anim == 'poner':
        f = cambia(f, *sin_hachas(d, k))
        return con_manos(f, k) if d == 'north' else f
    if (anim, d) == ('atrapado', 'south-east') and k in PIERNA:
        suya = limpio(Image.open(f'{P}atrapado/south-east/frame_002.png').convert('RGBA')).crop((35, 60, 40, 71))
        f.paste(suya, (35 + PIERNA[k][0], 60 - PIERNA[k][1]))
    if (anim, d, k) in HACHAS:
        return cambia(f, *HACHAS[anim, d, k])
    if anim != 'correr':
        return f
    return {'south': hachas_de_frente, 'south-east': hachas_de_diagonal, 'east': hachas_de_lado}.get(d, lambda i: i)(f)


# ── De pie ── "rotaciones", con nuestras hachas (las poses de giros/final llevaban las suyas), y "guardia", parado y con las hachas cruzadas
# (lo que hace entre hachazo y hachazo: con ellas bajadas parecería que se le puede pegar): el torso de la carrera sobre las piernas de pie
PIE = {'north': par([(12, 54, 31, 66)], ((28, 57), SO, SE, 1, 'detras')),
       'north-east': ([(28, 57, 34, 65), (52, 55, 64, 66)], [((32, 58), ABAJO, IZQ, 1, 'detras'), ((52, 58), DER, ABAJO, 2, 'detras')])}
# por dirección: la fila del cinturón en la carrera y en la pose de pie, lo que se corre a los lados, y de dónde a dónde van las piernas y las botas
GUARDIA = {'south': (52, 53, 0, (34, 49), (32, 51)), 'south-east': (50, 51, -1, (35, 48), (35, 51)), 'east': (52, 53, -2, (33, 48), (32, 49)),
           'north-east': (49, 50, -1, (34, 48), (34, 50)), 'north': (49, 50, 0, (34, 49), (32, 51))}


def de_pie(d):
    if d in ('south', 'south-east', 'east'):
        return muere(d, 1 if d == 'east' else 0)
    f = Image.open(f'assets/sources/durmiente-cazador-48/giros/final/{d}.png').convert('RGBA')
    return cambia(f.crop((-2, -2, 82, 82)), *PIE[d])


def guardia(d):
    corre, pie, dx, piernas, botas = GUARDIA[d]
    if d == 'east':                                         # (las de haber puesto el cepo, sin el brazo que las tapaba)
        abajo = cambia(abre('poner', d, ORDEN['poner', d][5]), [(30, 50, 39, 60, True)], [], [(35, 54, 39, 60, 'vaquero')])
    else:
        abajo = Image.open(f'assets/sources/durmiente-cazador-48/giros/final/{d}.png').convert('RGBA').crop((-2, -2, 82, 82))
    sale = Image.new('RGBA', (84, 84))
    for y in range(pie, 84):
        a, b = piernas if y < 67 else botas
        for x in range(a, b + 1):
            c = abajo.getpixel((x, y))
            if c[3]:
                sale.putpixel((x, y), (0, 0, 0, 255) if x in (a, b) or es_piel(c) else c)
    arriba = abre('correr', d, ORDEN['correr', d][4]).crop((0, 0, 84, corre))
    sale.alpha_composite(arriba.crop((-dx, corre - pie, 84 - dx, corre)).crop((0, 0, 84, pie)))
    return sale


def es_piel(c):
    return c[1] > c[0] + 8 and c[1] > c[2] + 8


# La luz del juego dejaba casi negras las hachas, la gorra y la ropa (1 ene, el dueño: más claro): el acero, bastante; lo demás, lo justo. El
# contorno, los filos, los ojos y la piel, como estaban
ACERO = {(72, 72, 68): (158, 163, 168), (62, 70, 74): (132, 141, 152)}
CLAREA = {'gris': 1.45, 'rojo': 1.28, 'vaquero': 1.45, 'marron': 1.5}


def aclara(f):
    f = f.copy()
    for y in range(f.height):
        for x in range(f.width):
            c = f.getpixel((x, y))
            r, g, b = c[:3]
            if not c[3] or max(r, g, b) < 21 or min(r, g, b) > 120 or es_piel(c) or b > g * 1.5 and b > 150:
                continue
            if c[:3] in ACERO:
                f.putpixel((x, y), ACERO[c[:3]] + (255,))
                continue
            que = 'rojo' if r > 2.2 * g else 'marron' if r > b + 10 else 'vaquero' if b > r + 8 else 'gris'
            f.putpixel((x, y), tuple(min(255, round(v * CLAREA[que])) for v in (r, g, b)) + (255,))
    return f


def muestra(anim, ruta, caja=(11, 4, 73, 76), final=0):   # las cinco direcciones a la vez, para enseñarlas
    tomas = [[Image.open(f'{L}{anim}/{d}/{n}').convert('RGBA') for n in sorted(os.listdir(f'{L}{anim}/{d}'))] for d in DIRS]
    fotos = []
    for t in range(48):   # cada una a su paso: el ciclo entero dura lo mismo en todas
        ancho = (caja[2] - caja[0]) * 4
        m = Image.new('RGB', ((ancho + 2) * 5, 310), (92, 82, 76))
        for n, fs in enumerate(tomas):
            b = fs[int(t % 12 / 12 * len(fs))].crop(caja).resize((ancho, 288), 0)
            m.paste(b, (n * (ancho + 2), 10), b)
        fotos.append(m)
    fotos[0].save(ruta, save_all=True, append_images=fotos[1:12], duration=[55 if not final else 70] * 11 + [55 + final], loop=0)


if __name__ == '__main__':
    for cual, hace in (('rotaciones', de_pie), ('guardia', guardia)):
        shutil.rmtree(L + cual, ignore_errors=True)
        os.makedirs(L + cual)
        for d in DIRS:
            f, pie = aclara(hace(d)), GUARDIA[d][1]
            baja = f.copy()                                 # (la guardia respira: el torso, un píxel más abajo, y vuelta)
            baja.paste((0, 0, 0, 0), (0, 0, 84, pie + 1))
            baja.alpha_composite(f.crop((0, 0, 84, pie)), (0, 1))
            for q in {d, d.replace('east', 'west')}:
                if cual == 'guardia':
                    os.makedirs(f'{L}{cual}/{q}')
                for n, g in enumerate((f, baja) if cual == 'guardia' else (f,)):
                    g = g if q == d else g.transpose(Image.FLIP_LEFT_RIGHT)
                    g.save(f'{L}{cual}/{q}/frame_{n:03d}.png' if cual == 'guardia' else f'{L}{cual}/{q}.png')
    for anim in ('correr', 'hachazo', 'poner', 'atrapado', 'ciego', 'muerte'):
        shutil.rmtree(L + anim, ignore_errors=True)
        for d in DIRS:
            oeste = d.replace('east', 'west') if 'east' in d else ''
            for q in filter(None, (d, oeste)):
                os.makedirs(f'{L}{anim}/{q}')
            for n, k in enumerate(ORDEN[anim, d]):
                f = aclara(abre(anim, d, k))
                f.save(f'{L}{anim}/{d}/frame_{n:03d}.png')
                if oeste:
                    f.transpose(Image.FLIP_LEFT_RIGHT).save(f'{L}{anim}/{oeste}/frame_{n:03d}.png')
        muestra(anim, f'capturas/cazador-{anim}.gif', *(((3, 6, 81, 78), 1200) if anim == 'muerte' else ()))
    print('hecho:', L)
