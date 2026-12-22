"""El durmiente forense de la morgue de Torre Velaria (23 dic, el dueño): delantal verde, mascarilla y guantes azules. Un
durmiente normal, como la secretaria.

Se hace con la misma receta que el durmiente científico (tools/durmiente_cientifico.py), sobre su carpeta:
     py tools/durmiente_forense.py   (el dibujo de GPT, personaje-original.webp, con el fondo negro puro: personaje.webp)
     py tools/superviviente_referencia.py assets/sources/durmiente-forense-gpt/ 160
     py tools/durmiente_forense.py borde   (a las referencias de 160: el contorno de 1 píxel, sin motas sueltas)
     py tools/durmiente_forense.py animaciones   (lo bajado de PixelLab, pixellab/, limpio en animaciones/)
     py tools/hoja_112.py durmiente-forense-gpt   (la hoja del juego, assets/sprites/zombi-forense; su ficha, hoja.json)
"""
import os
import sys
from PIL import Image
import durmiente_cientifico
import durmiente_fuego

CARPETA = "assets/sources/durmiente-forense-gpt/"
durmiente_cientifico.CARPETA = CARPETA

# Fotogramas que se cambian por otro: (animación, dirección, fotograma) -> el que se pone en su lugar
# el golpe de espaldas hundía la cabeza y le pintaba la cara del revés: se queda en el 1, a medio camino
REPETIR = {("golpe", "north", n): 1 for n in (2, 3, 4, 5, 6)}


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


# La mascarilla y los manguitos, blancos: la sangre que llevan, al reducir, los dejaba rosas y la mascarilla no se veía
def blancos(im):
    px = im.load()
    W, H = im.size
    es_blanco = {(x, y) for y in range(H) for x in range(W) if px[x, y][3] and min(px[x, y][:3]) > 120 and max(px[x, y][:3]) - min(px[x, y][:3]) < 60}
    for x, y in [(x, y) for y in range(H) for x in range(W) if px[x, y][3]]:
        r, g, b, a = px[x, y]
        cerca = sum((x + i, y + j) in es_blanco for i in range(-2, 3) for j in range(-2, 3))
        if (x, y) in es_blanco and cerca >= 8:
            px[x, y] = tuple(min(255, round(255 * (c / 255) ** 0.6)) for c in (r, g, b)) + (a,)
        elif r > g + 25 and r > b + 25 and cerca >= 7:
            px[x, y] = (222, 214, 208, a)
    return im


def animaciones():
    os.makedirs(CARPETA + "animaciones/rotaciones", exist_ok=True)
    for d in durmiente_fuego.VISTAS:
        blancos(Image.open(CARPETA + f"pixellab/rotaciones/{d}.png").convert("RGBA")).save(CARPETA + f"animaciones/rotaciones/{d}.png")
    for anim in sorted(os.listdir(CARPETA + "pixellab")):
        if anim == "rotaciones":
            continue
        for d in sorted(os.listdir(CARPETA + f"pixellab/{anim}")):
            os.makedirs(CARPETA + f"animaciones/{anim}/{d}", exist_ok=True)
            for n in range(len(os.listdir(CARPETA + f"pixellab/{anim}/{d}"))):
                m = REPETIR.get((anim, d, n), n)
                im = Image.open(CARPETA + f"pixellab/{anim}/{d}/frame_{m:03d}.png").convert("RGBA")
                blancos(durmiente_cientifico.limpio(im)).save(CARPETA + f"animaciones/{anim}/{d}/frame_{n:03d}.png")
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
