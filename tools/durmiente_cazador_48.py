"""Monta las animaciones del cazador a 48 px (las hachas cruzadas al correr).

  py tools/durmiente_cazador_48_vistas.py  las 8 vistas quieto (giros/final)
  py tools/durmiente_cazador_48.py         → assets/sources/durmiente-cazador-48/animaciones/<animación>/<dirección>/ y el GIF de muestra

Coge las tomas buenas de PixelLab (pixellab/), elige los fotogramas que se repiten sin salto y los repasa. Las del oeste, en espejo.
"""
import os
import shutil
from PIL import Image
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
    # al poner el cepo, las hachas quedan planas a los lados, con las manos en el suelo
    ('poner', 'south', 1): par([(12, 55, 25, 68)], ((25, 59), IZQ, ABAJO, 3, 'detras')),
    ('poner', 'south', 2): par([(15, 62, 29, 76)], ((29, 69), IZQ, ABAJO, 2, 'detras')),
    ('poner', 'south', 3): par([(15, 62, 29, 76)], ((29, 70), IZQ, ABAJO, 2, 'detras')),
    ('poner', 'south', 5): par([(15, 62, 29, 76)], ((29, 69), IZQ, ABAJO, 2, 'detras')),
    ('poner', 'south', 6): par([(15, 62, 30, 76)], ((30, 67), IZQ, ABAJO, 3, 'detras')),
    ('poner', 'south', 7): par([(15, 59, 30, 75)], ((28, 60), SO, SE, 1, 'detras')),
    ('poner', 'south-east', 1): ([(56, 52, 70, 67)], [((35, 58), ABAJO, DER, 1, 'delante'), ((56, 54), SE, SO, 1, 'detras')]),
    ('poner', 'south-east', 2): ([(58, 52, 72, 68)], [((41, 62), DER, ABAJO, 1, 'delante'), ((59, 59), DER, ABAJO, 3, 'detras')]),
    ('poner', 'south-east', 3): ([(44, 69, 52, 82), (57, 60, 72, 76)], [((42, 70), DER, ABAJO, 2, 'delante'), ((57, 66), DER, ABAJO, 3, 'detras')]),
    ('poner', 'south-east', 4): ([(44, 69, 52, 82), (56, 60, 72, 76)], [((42, 70), DER, ABAJO, 2, 'delante'), ((56, 67), DER, ABAJO, 3, 'detras')]),
    ('poner', 'south-east', 6): ([(44, 68, 52, 82), (57, 60, 72, 76)], [((42, 69), DER, ABAJO, 2, 'delante'), ((57, 66), DER, ABAJO, 3, 'detras')]),
    ('poner', 'south-east', 7): ([(37, 68, 43, 76), (55, 60, 70, 75)], [((38, 64), SE, SO, 1, 'delante'), ((55, 62), SE, SO, 1, 'detras')]),
    ('poner', 'east', 2): ([(53, 55, 65, 74), (51, 55, 52, 64)], [((51, 58), DER, ABAJO, 3, 'detras'), ((45, 62), DER, ABAJO, 3, 'delante')]),
    ('poner', 'east', 3): ([(53, 58, 67, 75), (52, 69, 52, 75)], [((53, 61), DER, ABAJO, 3, 'detras'), ((48, 64), DER, ABAJO, 3, 'delante')]),
    ('poner', 'east', 4): ([(52, 61, 70, 77)], [((56, 64), DER, ABAJO, 3, 'detras'), ((50, 67), DER, ABAJO, 3, 'delante')]),
    ('poner', 'east', 6): ([(51, 61, 70, 77)], [((55, 64), DER, ABAJO, 3, 'detras'), ((50, 67), DER, ABAJO, 3, 'delante')]),
    ('poner', 'east', 7): ([(53, 57, 67, 75), (52, 69, 52, 75)], [((52, 60), DER, ABAJO, 3, 'detras'), ((47, 64), DER, ABAJO, 3, 'delante')]),
    ('poner', 'east', 8): ([(51, 55, 63, 72)], [((50, 58), DER, ABAJO, 2, 'detras'), ((43, 61), DER, ABAJO, 2, 'delante')]),
    ('poner', 'north-east', 1): ([(60, 53, 73, 71)], [((60, 62), DER, ABAJO, 1, 'detras')]),
    ('poner', 'north-east', 2): ([(61, 55, 74, 74)], [((61, 66), DER, ABAJO, 1, 'detras')]),
    ('poner', 'north-east', 3): ([(61, 55, 74, 74)], [((61, 66), DER, ABAJO, 1, 'detras')]),
    ('poner', 'north-east', 4): ([(61, 55, 74, 74)], [((61, 66), DER, ABAJO, 1, 'detras')]),
    ('poner', 'north-east', 6): ([(60, 54, 73, 72)], [((60, 64), DER, ABAJO, 1, 'detras')]),
    ('poner', 'north-east', 7): ([(56, 53, 70, 70)], [((57, 59), DER, ABAJO, 2, 'detras')]),
    ('poner', 'north', 1): par([(14, 55, 23, 70, True), (24, 55, 27, 70)], ((27, 61), IZQ, ABAJO, 1, 'detras')),
    ('poner', 'north', 2): par([(14, 64, 27, 77)], ((28, 70), IZQ, ABAJO, 1, 'detras')),
    ('poner', 'north', 3): par([(14, 64, 27, 77)], ((28, 70), IZQ, ABAJO, 1, 'detras')),
    ('poner', 'north', 5): par([(14, 64, 27, 77)], ((28, 70), IZQ, ABAJO, 1, 'detras')),
    ('poner', 'north', 6): par([(14, 64, 27, 77)], ((28, 70), IZQ, ABAJO, 1, 'detras')),
    ('poner', 'north', 7): par([(14, 57, 23, 71, True), (24, 57, 26, 71)], ((26, 61), IZQ, ABAJO, 1, 'detras')),
}


# la fila de los ojos de cada fotograma (con los brazos en alto, lo de más arriba son las hachas y no la gorra)
OJOS = {('hachazo', 'south'): {1: 31, 2: 30, 3: 30, 5: 35, 6: 35, 7: 33},
        ('hachazo', 'south-east'): {1: 30, 2: 30, 3: 30, 5: 34, 6: 34, 7: 32},
        ('hachazo', 'east'): {1: 30, 2: 30, 3: 30, 5: 33, 6: 32, 7: 31},
        ('poner', 'south'): {1: 36, 2: 49, 3: 50, 5: 49, 6: 42, 7: 36},
        ('poner', 'south-east'): {1: 33, 2: 40, 3: 48, 4: 49, 6: 47, 7: 40},
        ('poner', 'east'): {2: 35, 3: 39, 4: 43, 6: 44, 7: 38, 8: 32}}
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


def abre(anim, d, k):
    f = limpio(Image.open(f'{P}{anim}/{d}/frame_{k:03d}.png').convert('RGBA'))
    if (anim, d) == ('correr', 'north-east'):
        f = hachas_abajo(f)
    if (anim, d) == ('correr', 'north'):
        f = hachas_abajo_norte(limpio(cabeza_fija(f, d)))
    if (anim, d) == ('poner', 'north') and k in CABEZA:
        f = con_cabeza(f, k)
    if (anim, d) in OJOS:
        f = ojos_en(f, OJOS[anim, d][k], d == 'east')
    else:
        f = ojos_de_frente(f) if d == 'south' else ojos(f, d)
    if (anim, d, k) in HACHAS:
        return cambia(f, *HACHAS[anim, d, k])
    if anim != 'correr':
        return f
    return {'south': hachas_de_frente, 'south-east': hachas_de_diagonal, 'east': hachas_de_lado}.get(d, lambda i: i)(f)


def muestra(anim, ruta):   # las cinco direcciones a la vez, para enseñarlas
    tomas = [[Image.open(f'{L}{anim}/{d}/{n}').convert('RGBA') for n in sorted(os.listdir(f'{L}{anim}/{d}'))] for d in DIRS]
    fotos = []
    for t in range(48):   # cada una a su paso: el ciclo entero dura lo mismo en todas
        m = Image.new('RGB', (1250, 310), (92, 82, 76))
        for n, fs in enumerate(tomas):
            b = fs[int(t % 12 / 12 * len(fs))].crop((11, 4, 73, 76)).resize((248, 288), 0)
            m.paste(b, (n * 250, 10), b)
        fotos.append(m)
    fotos[0].save(ruta, save_all=True, append_images=fotos[1:12], duration=55, loop=0)


if __name__ == '__main__':
    for anim in ('correr', 'hachazo', 'poner'):
        shutil.rmtree(L + anim, ignore_errors=True)
        for d in DIRS:
            oeste = d.replace('east', 'west') if 'east' in d else ''
            for q in filter(None, (d, oeste)):
                os.makedirs(f'{L}{anim}/{q}')
            for n, k in enumerate(ORDEN[anim, d]):
                f = abre(anim, d, k)
                f.save(f'{L}{anim}/{d}/frame_{n:03d}.png')
                if oeste:
                    f.transpose(Image.FLIP_LEFT_RIGHT).save(f'{L}{anim}/{oeste}/frame_{n:03d}.png')
        muestra(anim, f'capturas/cazador-{anim}.gif')
    print('hecho:', L)
