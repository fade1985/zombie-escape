"""El nomuerto de la morgue de Torre Velaria (23 dic, el dueño): un muerto de los nichos, con bata de hospital, cabeza calva cosida
y la etiqueta en el pie. Pelea como un durmiente normal, pero se levanta hasta que lo quema el suelo del incinerador.

Se hace con la misma receta que el durmiente científico (tools/durmiente_cientifico.py), sobre su carpeta:
     py tools/nomuerto.py   (el dibujo de GPT, personaje-original.webp, con el fondo negro puro: personaje.webp)
     py tools/superviviente_referencia.py assets/sources/nomuerto-gpt/ 160
     py tools/nomuerto.py borde   (a las referencias de 160: el contorno de 1 píxel, sin motas sueltas)
     py tools/nomuerto.py animaciones   (lo bajado de PixelLab, pixellab/, limpio en animaciones/)
     py tools/hoja_112.py nomuerto-gpt   (la hoja del juego, assets/sprites/zombi-nomuerto; su ficha, hoja.json)
"""
import os
import sys
from PIL import Image, ImageDraw
import durmiente_cientifico
import durmiente_fuego

CARPETA = "assets/sources/nomuerto-gpt/"
durmiente_cientifico.CARPETA = CARPETA

# Fotogramas que se cambian por otro: (animación, dirección, fotograma) -> el que se pone en su lugar
# cuatro zarpazos traían estelas en el aire en un fotograma; el golpe de espaldas se agachaba demasiado; y la caída de cara empezaba con
# dos fotogramas quieto: se los salta
REPETIR = {("zarpazo", "south", 4): 5, ("zarpazo", "south-east", 4): 5, ("zarpazo", "east", 5): 6, ("zarpazo", "north-east", 5): 6}
REPETIR.update({("golpe", "north", n): 2 for n in (3, 4, 5, 6)})
REPETIR.update({("muerte", "south", n): min(n + 2, 12) for n in range(1, 13)})


# El fondo negro encerrado entre los brazos, las piernas y el cuerpo, que quedaba relleno: fuera, menos el contorno de 1 píxel
def huecos():
    for d in durmiente_fuego.VISTAS:
        f = CARPETA + f"referencia-160-{d}.png"
        im = Image.open(f).convert("RGBA")
        px = im.load()
        negro = {(x, y) for y in range(im.height) for x in range(im.width) if px[x, y][3] and max(px[x, y][:3]) <= 6}
        dentro = [(x, y) for x, y in negro if all((x + i, y + j) in negro for i in (-1, 0, 1) for j in (-1, 0, 1))]
        for q in dentro:
            px[q] = (0, 0, 0, 0)
        im.save(f)
        print("huecos", d, len(dentro))


# Los ojos, más grandes: al reducir el dibujo a tamaño de juego se perdían. Un ojo es una mancha clara de uno a cinco píxeles en mitad
# de una ojera oscura (así no coge la bata, la pulsera ni la etiqueta); se queda de 4 × 4, blanca, con la ojera más oscura
def ojos(im, vista):
    if vista in ("north", "north-east"):   # (de espaldas no se le ven)
        return im
    px = im.load()
    W, H = im.size
    izq, alto, der, bajo = im.getbbox()   # (la cabeza: lo de arriba, o lo de la izquierda si ya ha caído)
    claro = {(x, y) for y in range(H) for x in range(W) if px[x, y][3] and min(px[x, y][:3]) > 100 and (x < izq + 34 if der - izq > bajo - alto else y < alto + 25) and px[x, y][2] > 0.74 * px[x, y][1]}   # (blanco, no verde)
    while claro:
        grupo, cola = [], [claro.pop()]
        while cola:
            x, y = cola.pop()
            grupo.append((x, y))
            for q in [(x + i, y + j) for i in (-1, 0, 1) for j in (-1, 0, 1)]:
                if q in claro:
                    claro.remove(q)
                    cola.append(q)
        borde = {(x + i, y + j) for x, y in grupo for i in (-1, 0, 1) for j in (-1, 0, 1)} - set(grupo)
        if len(grupo) > 5 or any(not (0 <= x < W and 0 <= y < H) or not px[x, y][3] for x, y in borde):
            continue
        if sum(min(px[q][:3]) for q in borde) / len(borde) < (95 if vista == "east" else 76) and sum(px[q][2] > 0.74 * px[q][1] and max(px[q][:3]) > 75 for q in borde) < (6 if vista == "east" else 3):   # (sin bata alrededor)
            x0, y0 = min(x for x, y in grupo), min(y for x, y in grupo)
            for i in range(-2, 4):
                for j in range(-2, 4):
                    if 0 <= x0 + i < W and 0 <= y0 + j < H and px[x0 + i, y0 + j][3] and px[x0 + i, y0 + j][:3] != (255, 255, 255):
                        px[x0 + i, y0 + j] = tuple(round(v * 0.45) for v in px[x0 + i, y0 + j][:3]) + (255,)
            for i in range(-1, 3):
                for j in range(-1, 3):
                    if 0 <= x0 + i < W and 0 <= y0 + j < H and px[x0 + i, y0 + j][3]:
                        px[x0 + i, y0 + j] = (255, 255, 255, 255)
    return im


# (23 dic, el dueño) La piel, del verde de los demás durmientes: GPT lo dibujó gris azulado, casi del tono de la bata, así que la piel de
# cada vista se marca a mano (en píxeles de la referencia de 160). El verde, el de los textos de GPT del forense, según la luz
PIEL = {
    "south": [[(69, 2), (94, 2), (94, 27), (90, 30), (86, 35), (82, 36), (77, 35), (72, 30), (68, 27)],
        [(56, 56), (64, 60), (64, 80), (64, 98), (50, 100), (50, 80), (54, 62)],
        [(96, 59), (104, 57), (107, 75), (110, 100), (101, 99), (97, 92), (98, 84), (99, 75)],
        [(64, 118), (68, 114), (74, 116), (76, 122), (76, 158), (55, 158), (60, 145), (64, 130)],
        [(84, 118), (88, 115), (95, 116), (97, 120), (95, 135), (104, 158), (83, 158), (84, 130)]],
    "south-east": [[(74, 2), (100, 2), (100, 28), (93, 31), (90, 32), (87, 34), (84, 36), (78, 33), (73, 28), (74, 18)],
        [(58, 53), (62, 55), (69, 60), (68, 66), (67, 80), (71, 88), (71, 97), (66, 101), (58, 97), (57, 80), (57, 62)],
        [(95, 62), (101, 56), (104, 75), (107, 100), (95, 99), (94, 85), (96, 76)],
        [(61, 120), (66, 117), (69, 110), (72, 112), (73, 120), (71, 140), (80, 158), (60, 158), (60, 145), (63, 135)],
        [(81, 120), (86, 117), (91, 114), (93, 118), (92, 140), (104, 148), (104, 157), (80, 157), (81, 140)]],
    "east": [[(76, 2), (104, 2), (104, 34), (92, 36), (88, 36), (84, 35), (78, 30), (74, 28), (76, 18)],
        [(70, 57), (73, 54), (78, 58), (78, 68), (81, 80), (84, 89), (83, 97), (80, 100), (72, 98), (71, 88), (70, 76)],
        [(90, 70), (97, 84), (98, 92), (91, 99), (90, 96)],
        [(63, 121), (69, 119), (72, 113), (76, 112), (78, 120), (76, 135), (80, 141), (95, 147), (95, 158), (60, 158), (62, 148), (64, 135)]],
    "north-east": [[(76, 3), (102, 3), (102, 24), (97, 34), (90, 34), (90, 31), (80, 31), (79, 28), (76, 22)],
        [(56, 59), (66, 60), (65, 66), (62, 80), (61, 90), (60, 99), (55, 97), (55, 80)],
        [(87, 62), (97, 60), (99, 72), (104, 88), (105, 98), (98, 103), (94, 98), (92, 88), (88, 74)],
        [(60, 121), (66, 120), (71, 122), (71, 140), (76, 146), (76, 158), (60, 158), (60, 145)],
        [(75, 124), (80, 119), (88, 119), (88, 124), (85, 140), (99, 150), (99, 158), (74, 158), (75, 140)]],
    "north": [[(68, 4), (94, 4), (94, 27), (88, 31), (74, 31), (68, 27)],
        [(56, 58), (66, 61), (64, 72), (62, 88), (62, 100), (53, 100), (51, 88), (53, 75)],
        [(97, 61), (105, 57), (107, 75), (110, 90), (108, 100), (100, 100), (99, 88), (97, 72)],
        [(64, 118), (69, 113), (73, 116), (75, 120), (75, 158), (55, 158), (58, 150), (64, 140)],
        [(84, 120), (88, 117), (95, 117), (98, 120), (95, 140), (103, 150), (103, 158), (82, 158), (84, 140)]]}
VERDES = [(0, (8, 10, 6)), (62, (50, 61, 38)), (108, (95, 113, 67)), (150, (145, 164, 97)), (190, (188, 214, 133)), (255, (205, 228, 155))]


def verde():
    for d, trozos in PIEL.items():
        f = CARPETA + f"referencia-160-{d}.png"
        im = Image.open(f).convert("RGBA")
        zona = Image.new("1", im.size)
        for t in trozos:
            ImageDraw.Draw(zona).polygon(t, fill=1)
        px, z = im.load(), zona.load()
        cuello = max(y for x, y in trozos[0])
        claro = {(x, y) for y in range(cuello, im.height) for x in range(im.width) if px[x, y][3] and min(px[x, y][:3]) > 168}
        claro = {(x, y) for x, y in claro if sum((x + i, y + j) in claro for i in (-1, 0, 1) for j in (-1, 0, 1)) > 3}   # (la bata, no un brillo de la piel)
        for y in range(im.height):
            for x in range(im.width):
                r, g, b, a = px[x, y]
                if not a or not z[x, y] or (x, y) in claro or min(r, g, b) > 205 or max(r, g, b) < 34:   # (ni los ojos, ni la bata, ni el contorno)
                    continue
                if r > b + 12 or (b > 1.5 * max(r, 1) and b < 120):   # (ni la boca y la etiqueta, ni el ribete azul marino)
                    continue
                luz = max(r, g, b)
                for (l0, c0), (l1, c1) in zip(VERDES, VERDES[1:]):
                    if l0 <= luz <= l1:
                        px[x, y] = tuple(round(p + (q - p) * (luz - l0) / (l1 - l0)) for p, q in zip(c0, c1)) + (a,)
                        break
        im.save(f)


def grupos(puntos):
    puntos = set(puntos)
    while puntos:
        grupo = [puntos.pop()]
        for x, y in grupo:
            for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if q in puntos:
                    puntos.remove(q)
                    grupo.append(q)
        yield grupo


# Solo el cuerpo (la etiqueta del pie salía volando en el golpe), y las manchas de la bata, pardas: PixelLab las hizo del verde de la
# piel. Una mancha es un trozo verde rodeado de bata clara; la piel tiene casi todo su borde oscuro
def manchas(im):
    px = im.load()
    W, H = im.size
    trozos = sorted(grupos((x, y) for y in range(H) for x in range(W) if px[x, y][3]), key=len)
    for g in trozos[:-1]:
        for q in g:
            px[q] = (0, 0, 0, 0)

    def verde_(c):
        return c[3] and c[1] >= c[0] + 3 and c[1] > c[2] + 14 and c[1] > 55
    for g in grupos((x, y) for y in range(H) for x in range(W) if verde_(px[x, y])):
        dentro = set(g)
        borde = {(x + i, y + j) for x, y in g for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))} - dentro
        bata = sum(1 for q in borde if 0 <= q[0] < W and 0 <= q[1] < H and px[q][3] and min(px[q][:3]) > 88)
        if len(g) < 150 and bata > 0.6 * len(borde):
            for q in g:
                luz = max(px[q][:3])
                px[q] = (min(255, round(luz * 1.02)), round(luz * 0.93), round(luz * 0.78), px[q][3])
    return im


def animaciones():
    os.makedirs(CARPETA + "animaciones/rotaciones", exist_ok=True)
    for d in durmiente_fuego.VISTAS:
        ojos(Image.open(CARPETA + f"pixellab/rotaciones/{d}.png").convert("RGBA"), d).save(CARPETA + f"animaciones/rotaciones/{d}.png")
    for anim in sorted(os.listdir(CARPETA + "pixellab")):
        if anim == "rotaciones":
            continue
        for d in sorted(os.listdir(CARPETA + f"pixellab/{anim}")):
            os.makedirs(CARPETA + f"animaciones/{anim}/{d}", exist_ok=True)
            for n in range(len(os.listdir(CARPETA + f"pixellab/{anim}/{d}"))):
                m = REPETIR.get((anim, d, n), n)
                im = Image.open(CARPETA + f"pixellab/{anim}/{d}/frame_{m:03d}.png").convert("RGBA")
                ojos(manchas(durmiente_cientifico.limpio(im)), d).save(CARPETA + f"animaciones/{anim}/{d}/frame_{n:03d}.png")
        print(anim)


if __name__ == "__main__":
    if "animaciones" in sys.argv:
        animaciones()
    elif "borde" in sys.argv:
        durmiente_fuego.CARPETA = CARPETA
        durmiente_fuego.borde()
        huecos()
        verde()
    else:
        durmiente_cientifico.main()
