"""El durmiente científico de Torre Velaria (20 dic, el dueño): el científico de la Sala de especímenes, ya convertido en durmiente.

Lee assets/sources/durmiente-cientifico-gpt/personaje-original.webp (el dibujo de GPT, tal cual) y escribe personaje.webp con el
fondo negro puro: la compresión deja alrededor motas casi negras (hasta 5 de luz) que, si no, salían pegadas a la figura. El pantalón
y los zapatos empiezan en 10, así que no se tocan.

Uso: py tools/durmiente_cientifico.py
     py tools/superviviente_referencia.py assets/sources/durmiente-cientifico-gpt/ 160
     py tools/durmiente_cientifico.py borde   (a las referencias de 160: el contorno de 1 píxel, sin motas sueltas)
     py tools/durmiente_cientifico.py animaciones   (lo bajado de PixelLab, pixellab/, limpio en animaciones/, y las poses de pie)
     py tools/hoja_112.py durmiente-cientifico-gpt   (la hoja del juego, assets/sprites/zombi-cientifico; su ficha, hoja.json)
"""
import colorsys
import os
import shutil
import sys
from collections import deque
from PIL import Image
import durmiente_fuego

CARPETA = "assets/sources/durmiente-cientifico-gpt/"
FONDO = 8
REPETIR = {("zarpazo", "south-east", 3): 4}   # (el 3 traía tres rayas negras del golpe encima: se aguanta el 4 un instante más)
# La caída de perfil empezaba con cuatro fotogramas quieto: se los salta, y al final se queda tumbado
REPETIR.update({("muerte", "east", n): min(n + 3, 12) for n in range(1, 13)})


def main():
    im = Image.open(CARPETA + "personaje-original.webp").convert("RGB")
    W, H = im.size
    px = im.load()
    cola = deque([(x, y) for x in range(W) for y in (0, H - 1)] + [(x, y) for y in range(H) for x in (0, W - 1)])
    visto = set()
    while cola:
        x, y = cola.popleft()
        if not (0 <= x < W and 0 <= y < H) or (x, y) in visto or max(px[x, y]) > FONDO:
            continue
        visto.add((x, y))
        cola.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))
    # Las motas sueltas: lo que no es fondo y no está pegado a una figura.
    resto = {(x, y) for y in range(H) for x in range(W)} - visto
    while resto:
        grupo, cola = set(), deque([resto.pop()])
        while cola:
            x, y = cola.popleft()
            grupo.add((x, y))
            for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if q in resto:
                    resto.remove(q)
                    cola.append(q)
        if len(grupo) < 60:   # (un zapato de espaldas, suelto de la pierna, tiene más)
            visto |= grupo
    for q in visto:
        px[q] = (0, 0, 0)
    im.save(CARPETA + "personaje.webp", lossless=True)
    print(f"personaje.webp: {W}x{H}")


def limpio(im):
    """Fuera las estrellas y gotas de cómic que PixelLab pinta en el golpe (rojo y amarillo puros) y todo lo suelto del cuerpo"""
    W, H = im.size
    px = im.load()

    def hay(x, y):
        return 0 <= x < W and 0 <= y < H and px[x, y][3] > 0

    pintado = [(x, y) for y in range(H) for x in range(W) if hay(x, y) and (
        px[x, y][0] > 150 and px[x, y][1] < 45 and px[x, y][2] < 45 or px[x, y][0] > 200 and px[x, y][1] > 180 and px[x, y][2] < 70)]
    for q in pintado:
        px[q] = (0, 0, 0, 0)
    for x, y in pintado:   # (la estrella que tapaba el zapato: el hueco, del negro del zapato)
        if hay(x - 1, y) and (hay(x + 1, y) or hay(x + 2, y)) or hay(x, y - 1) and hay(x, y + 1):
            px[x, y] = (22, 22, 24, 255)
    resto = {(x, y) for y in range(H) for x in range(W) if hay(x, y)}
    grupos = []
    while resto:
        grupo, cola = [], deque([resto.pop()])
        while cola:
            x, y = cola.popleft()
            grupo.append((x, y))
            for q in [(x + i, y + j) for i in (-1, 0, 1) for j in (-1, 0, 1)]:
                if q in resto:
                    resto.remove(q)
                    cola.append(q)
        grupos.append(grupo)
    for grupo in sorted(grupos, key=len)[:-1]:
        for q in grupo:
            px[q] = (0, 0, 0, 0)
    return im


# El golpe de espaldas (20 dic, el dueño): la primera toma hundía la cabeza hacia delante, al revés que las demás vistas. El bueno es
# el de pixellab/golpe-norte-b (la cabeza, hacia atrás), pero en un fotograma se agachaba 35 píxeles y parecía un salto: se queda en
# la mitad del camino, con los pasos intermedios de golpe-norte-e, y la altura cambia poco a poco, como en las demás (136, 124, 124...)
GOLPE_NORTE = ["e/1", "e/2", "e/2", "e/2", "e/1", "e/0", "b/8", "b/8"]


def golpe_norte():
    for n, de in enumerate(GOLPE_NORTE, 1):
        toma, k = de.split("/")
        im = limpio(Image.open(CARPETA + f"pixellab/golpe-norte-{toma}/frame_{int(k):03d}.png").convert("RGBA"))
        x0, y0, x1, y1 = im.crop((0, im.getbbox()[3] - 9, im.width, im.height)).getbbox()   # (los pies, siempre en el mismo sitio)
        pie = im.getbbox()[3]
        lienzo = Image.new("RGBA", (220, 220), (0, 0, 0, 0))
        lienzo.paste(im, (round(111 - (x0 + x1) / 2), 188 - pie))
        im = lienzo
        px = im.load()
        for y in range(im.height):   # (la piel, que en estas tomas salía más parda, del verde de las demás)
            for x in range(im.width):
                h, s, v = colorsys.rgb_to_hsv(*(c / 255 for c in px[x, y][:3]))
                if px[x, y][3] and 48 <= h * 360 <= 90 and s > 0.28 and v > 0.2:
                    px[x, y] = tuple(round(c * 255) for c in colorsys.hsv_to_rgb(75 / 360, max(s, 0.45), min(0.8, v * 1.3))) + (255,)
        im.save(CARPETA + f"animaciones/golpe/north/frame_{n:03d}.png")


def animaciones():
    os.makedirs(CARPETA + "animaciones/rotaciones", exist_ok=True)
    for d in durmiente_fuego.VISTAS:
        shutil.copy(CARPETA + f"pixellab/rotaciones/{d}.png", CARPETA + f"animaciones/rotaciones/{d}.png")
    for anim in sorted(os.listdir(CARPETA + "pixellab")):
        if anim == "rotaciones" or anim.startswith("golpe-norte"):
            continue
        for d in sorted(os.listdir(CARPETA + f"pixellab/{anim}")):
            os.makedirs(CARPETA + f"animaciones/{anim}/{d}", exist_ok=True)
            for n in range(len(os.listdir(CARPETA + f"pixellab/{anim}/{d}"))):
                m = REPETIR.get((anim, d, n), n)
                im = Image.open(CARPETA + f"pixellab/{anim}/{d}/frame_{m:03d}.png").convert("RGBA")
                limpio(im).save(CARPETA + f"animaciones/{anim}/{d}/frame_{n:03d}.png")
        print(anim)
    golpe_norte()


if __name__ == "__main__":
    if "animaciones" in sys.argv:
        animaciones()
    elif "borde" in sys.argv:
        durmiente_fuego.CARPETA = CARPETA
        durmiente_fuego.borde()
    else:
        main()
