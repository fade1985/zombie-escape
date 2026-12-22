"""El nomuerto de la morgue de Torre Velaria (23 dic, el dueño): un muerto de los nichos, con bata de hospital, piel gris azulada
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
from PIL import Image
import durmiente_cientifico
import durmiente_fuego

CARPETA = "assets/sources/nomuerto-gpt/"
durmiente_cientifico.CARPETA = CARPETA

# Fotogramas que se cambian por otro: (animación, dirección, fotograma) -> el que se pone en su lugar
# el zarpazo de cara y el de tres cuartos traían rayas negras encima en un fotograma; el golpe de espaldas se agachaba demasiado; y la
# caída de cara y la de espaldas empezaban con varios fotogramas quieto: se los salta
REPETIR = {("zarpazo", "south", 5): 6, ("zarpazo", "south-east", 4): 5}
REPETIR.update({("golpe", "north", n): 2 for n in (3, 4, 5)})
REPETIR.update({("muerte", "south", n): min(n + 3, 12) for n in range(1, 13)})
REPETIR.update({("muerte", "north", n): min(n + 2, 12) for n in range(1, 13)})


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
# de una ojera casi negra (así no coge la bata, la pulsera ni la etiqueta); se queda de 4 × 3, blanca
def ojos(im):
    px = im.load()
    W, H = im.size
    claro = {(x, y) for y in range(H) for x in range(W) if px[x, y][3] and min(px[x, y][:3]) > 142}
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
        if sum(min(px[q][:3]) for q in borde) / len(borde) < 62:
            x0, y0 = min(x for x, y in grupo), min(y for x, y in grupo)
            for i in range(-1, 3):
                for j in range(-1, 2):
                    if 0 <= x0 + i < W and 0 <= y0 + j < H and px[x0 + i, y0 + j][3]:
                        px[x0 + i, y0 + j] = (255, 255, 255, 255)
    return im


def animaciones():
    os.makedirs(CARPETA + "animaciones/rotaciones", exist_ok=True)
    for d in durmiente_fuego.VISTAS:
        ojos(Image.open(CARPETA + f"pixellab/rotaciones/{d}.png").convert("RGBA")).save(CARPETA + f"animaciones/rotaciones/{d}.png")
    for anim in sorted(os.listdir(CARPETA + "pixellab")):
        if anim == "rotaciones":
            continue
        for d in sorted(os.listdir(CARPETA + f"pixellab/{anim}")):
            os.makedirs(CARPETA + f"animaciones/{anim}/{d}", exist_ok=True)
            for n in range(len(os.listdir(CARPETA + f"pixellab/{anim}/{d}"))):
                m = REPETIR.get((anim, d, n), n)
                im = Image.open(CARPETA + f"pixellab/{anim}/{d}/frame_{m:03d}.png").convert("RGBA")
                ojos(durmiente_cientifico.limpio(im)).save(CARPETA + f"animaciones/{anim}/{d}/frame_{n:03d}.png")
        print(anim)


if __name__ == "__main__":
    if "animaciones" in sys.argv:
        animaciones()
    elif "borde" in sys.argv:
        durmiente_fuego.CARPETA = CARPETA
        durmiente_fuego.borde()
        huecos()
    else:
        durmiente_cientifico.main()
