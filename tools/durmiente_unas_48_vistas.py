# La de las uñas a 48 px: sus 8 vistas limpias (1 ene), de rotate_image (giros/4, seed 304) a giros/final, en lienzo de 80. Las de la izquierda, en
# espejo de las de la derecha; la mancha de sangre va siempre en su lado izquierdo: se ve de frente, en south-east, south-west y west
from PIL import Image

D = 'assets/sources/durmiente-unas-48/'
V, I = (190, 110, 255, 255), (122, 40, 205, 255)   # los ojos del mutágeno: fuera claro, dentro oscuro
TELA, PIEL, SANGRE = (206, 200, 168, 255), (105, 140, 97, 255), (92, 16, 10, 255)


def rojo(c):
    return c[3] and c[0] > c[1] + 35 and c[0] > c[2] + 35


def limpiar(i, sangre=False):
    """Fuera los rojos sueltos (si sangre, solo los de encima de la cintura) y los puntos azules o morados."""
    p = i.load()
    for y in range(80):
        for x in range(80):
            c = p[x, y]
            if c[3] < 128:
                p[x, y] = (0, 0, 0, 0)
                continue
            p[x, y] = c = (*c[:3], 255)
            if rojo(c) and not (sangre and y > 48):
                p[x, y] = TELA if y > 42 else (25, 26, 24, 255)
            elif c[2] > c[1] + 6 and min(c[:3]) < 170:
                p[x, y] = (5, 2, 1, 255) if sum(c[:3]) < 330 else TELA
    return i


def ojos(i, puntos):
    for q, c in puntos.items():
        i.putpixel(q, c)
    return i


def blancos(i):
    return [(x, y) for y in range(28, 40) for x in range(25, 58) if i.getpixel((x, y))[3] and min(i.getpixel((x, y))[:3]) > 165]


def espejo(i):   # el centro del cuerpo está entre la 39 y la 40
    return i.transpose(Image.FLIP_LEFT_RIGHT)


# la cara de perfil (west), desde x=28 y y=27: el pelo le tapaba la nariz y quedaba plana. Flequillo,
# un mechón por delante (como en las diagonales), poca frente, el cuello atrás, bajo la mandíbula, y la nariz apenas insinuada, como en las otras vistas (la primera, con mucha frente y mucha nariz, no le gustó al dueño)
CARA = ['  KNNNNK ',
        ' .KNNNNK ',
        ' .KNKKGK ',
        ' .KNKGGK ',
        ' .KNKGLG ',
        ' .KNKKVIK',
        ' .KNKGSGK',
        ' .KNGGGGG',
        ' .KNKGGGo',
        ' .KNKKKGo',
        ' .KNKGGGoK',
        '  KNNKKooK',
        '  KNKNKooK',
        '  .KNKKKKK',
        '  .KKKTTTRK',
        '     KTTTRK',
        '       TTRK',
        '       TRK']
COLOR = {'.': (0, 0, 0, 0), 'K': (5, 2, 1, 255), 'N': (25, 26, 24, 255), 'G': (105, 148, 96, 255), 'L': (120, 172, 106, 255), 'o': (70, 100, 59, 255),
         'T': TELA, 'R': (166, 158, 132, 255), 'S': (76, 77, 79, 255), 'V': V, 'I': I}

if __name__ == '__main__':
    abrir = lambda v: Image.open(f'{D}giros/4/{v}.png').convert('RGBA')
    f = Image.new('RGBA', (80, 80))
    f.paste(Image.open(D + 'frente-1.png'), (8, 12))
    se = abrir('south-east'); w = abrir('west')
    bse, bw = blancos(se), blancos(w)
    print('blancos', bse, bw)
    se = limpiar(se)
    w = limpiar(w, True)
    y = bse[0][1]
    se = ojos(se, {q: (I if q[0] in (max(a for a, _ in bse if a < 45), ) else V) for q in bse})
    w = ojos(w, {q: (I if q[0] == max(a for a, _ in bw) else V) for q in bw})
    for b, l in enumerate(CARA):
        for a, c in enumerate(l):
            if c != ' ':
                w.putpixel((28 + a, 27 + b), COLOR[c])
    e = espejo(w)
    for a in range(80):
        for b in range(80):
            if rojo(e.getpixel((a, b))):
                e.putpixel((a, b), TELA)
    sw = espejo(se)
    R = {'south': f, 'south-east': se, 'east': e, 'north-east': limpiar(abrir('north-east')), 'north': limpiar(abrir('north')), 'west': w, 'south-west': sw}
    R['north-west'] = espejo(R['north-east'])
    for x, y in ((37, 51), (37, 52), (38, 52), (38, 53)):
        sw.putpixel((x, y), SANGRE)
    import os
    os.makedirs(D + 'giros/final', exist_ok=True)
    for k, i in R.items():
        i.save(f'{D}giros/final/{k}.png')
