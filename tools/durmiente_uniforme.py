"""Los dos durmientes de uniforme de los Apartamentos (31 dic, el dueño): el policía y el militar. Dos durmientes normales, como
el vecino: andan hacia Johnny y pegan zarpazos.

Se hacen con la misma receta que el directivo (tools/durmiente_directivo.py), cada uno sobre su carpeta (<id>: policia o militar):
     py tools/durmiente_uniforme.py <id>   (el dibujo de GPT, personaje-original.webp, con el fondo negro puro: personaje.webp)
     py tools/superviviente_referencia.py assets/sources/durmiente-<id>-gpt/ 160
     py tools/durmiente_uniforme.py <id> borde   (a las referencias de 160: el contorno de 1 píxel, sin motas; una sola vez: para repetirlo, antes el paso anterior)
     py tools/durmiente_uniforme.py <id> animaciones   (lo bajado de PixelLab, pixellab/, limpio en animaciones/)
     py tools/hoja_112.py durmiente-<id>-gpt   (la hoja del juego, assets/sprites/zombi-<id>; su ficha, hoja.json)
"""
import os
import sys
import numpy as np
from PIL import Image
import durmiente_directivo as receta

# Fotogramas que se cambian por otro, de cada uno: (animación, dirección, fotograma) -> el que se pone en su lugar
# (el policía: dos fotogramas del zarpazo con una estela verde; los dos: el golpe de espaldas les hundía la cabeza, a medio camino)
REPETIR = {
    "policia": {("zarpazo", "east", 4): 5, ("zarpazo", "south", 5): 6, **{("golpe", "north", n): 2 for n in (3, 4, 5, 6)}},
    "militar": {("golpe", "north", n): 1 for n in (2, 3, 4, 5, 6)}}

def hueco_piernas(carpeta):
    """El hueco de entre las piernas, que en diagonal queda encerrado y relleno de negro: fuera, menos el contorno de 1 píxel"""
    for vista in ["south-east", "north-east"]:
        ruta = carpeta + f"referencia-160-{vista}.png"
        p = np.array(Image.open(ruta).convert("RGBA"))
        negro = (p[..., 3] > 0) & (p[..., :3].max(axis=2) < 24)
        negro[:100] = False   # (solo de las rodillas para abajo)
        dentro = negro.copy()
        for eje in (0, 1):
            for paso in (1, -1):
                dentro &= np.roll(negro, paso, axis=eje)
        p[dentro] = 0
        Image.fromarray(p, "RGBA").save(ruta)
        print(vista, "hueco:", int(dentro.sum()), "píxeles")


def venda_clara(carpeta):
    """La venda de la cabeza del militar, más blanca: es por lo que se le reconoce de lejos y al reducirla se apagaba"""
    for raiz, _, archivos in os.walk(carpeta + "animaciones"):
        for a in archivos:
            p = np.array(Image.open(os.path.join(raiz, a)).convert("RGBA"))
            c = p[..., :3].astype(float)
            alto, bajo = c.max(axis=2), c.min(axis=2)
            venda = (p[..., 3] > 0) & (alto > 95) & (alto - bajo < alto * 0.3) & (c[..., 0] >= c[..., 1]) & (c[..., 1] >= c[..., 2])
            c[venda] = np.minimum(c[venda] * 1.35 + 20, [240, 234, 216])
            p[..., :3] = c.round()
            Image.fromarray(p, "RGBA").save(os.path.join(raiz, a))


def azul_claro(carpeta):
    """El uniforme del policía, más claro y más azul (solo los píxeles azules: con el "tinte" de la ficha se le iba el verde de la
    piel): con la luz de las salas se quedaba casi negro"""
    for raiz, _, archivos in os.walk(carpeta + "animaciones"):
        for a in archivos:
            p = np.array(Image.open(os.path.join(raiz, a)).convert("RGBA"))
            c = p[..., :3].astype(float)
            azul = (p[..., 3] > 0) & (c[..., 2] > c[..., 0] * 1.12) & (c[..., 2] > c[..., 1] * 1.12) & (c[..., 2] > 24)
            v = c[azul].max(axis=1, keepdims=True)
            nuevo = 255 * (v / 255) ** 0.68
            c[azul] = c[azul] / v * nuevo * 0.65 + np.array([[62, 96, 176]]) / 176 * nuevo * 0.35
            p[..., :3] = c.round().clip(0, 255)
            Image.fromarray(p, "RGBA").save(os.path.join(raiz, a))


if __name__ == "__main__":
    quien = sys.argv[1]
    carpeta = f"assets/sources/durmiente-{quien}-gpt/"
    receta.CARPETA = carpeta
    receta.durmiente_cientifico.CARPETA = carpeta
    receta.REPETIR = REPETIR[quien]
    if "animaciones" in sys.argv:
        receta.animaciones()
        if quien == "militar":
            venda_clara(carpeta)
        else:
            azul_claro(carpeta)
    elif "borde" in sys.argv:
        receta.durmiente_fuego.CARPETA = carpeta
        receta.durmiente_fuego.borde()
        if quien == "militar":   # (el policía lleva las botas negras: ahí no se distingue)
            hueco_piernas(carpeta)
    else:
        receta.durmiente_cientifico.main()
