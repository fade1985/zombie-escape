"""El durmiente sujeto de pruebas de Torre Velaria (22 dic, el dueño): gente normal que Velaria encerró para probar sus medicamentos,
con el mono naranja de preso, ya convertidos en durmientes. Un durmiente normal, como el científico.

Se hace con la misma receta que el durmiente científico (tools/durmiente_cientifico.py), sobre su carpeta:
     py tools/durmiente_sujeto.py   (el dibujo de GPT, personaje-original.webp, con el fondo negro puro: personaje.webp)
     py tools/superviviente_referencia.py assets/sources/durmiente-sujeto-gpt/ 160
     py tools/durmiente_sujeto.py borde   (a las referencias de 160: el contorno de 1 píxel, sin motas sueltas)
     py tools/durmiente_sujeto.py animaciones   (lo bajado de PixelLab, pixellab/, limpio en animaciones/)
     py tools/hoja_112.py durmiente-sujeto-gpt   (la hoja del juego, assets/sprites/zombi-sujeto; su ficha, hoja.json)
"""
import os
import shutil
import sys
from PIL import Image
import durmiente_cientifico
import durmiente_fuego

CARPETA = "assets/sources/durmiente-sujeto-gpt/"
durmiente_cientifico.CARPETA = CARPETA

# Fotogramas que se cambian por otro (animación, dirección, fotograma) -> el que se pone en su lugar:
REPETIR = {
    ("zarpazo", "south", 3): 2,   # (una estela verde enorme del zarpazo tapaba medio cuerpo)
    # El golpe de espaldas se agachaba 42 píxeles y parecía un salto (como le pasó al científico): se queda en la mitad
    ("golpe", "north", 3): 2, ("golpe", "north", 4): 2, ("golpe", "north", 5): 2,
}


def sin_estela(im):
    """Fuera la raya amarilla clara que PixelLab pinta a veces detrás de la mano en el zarpazo (ni la piel ni el naranja llegan)"""
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a and r > 200 and g > 190 and b < 160 and r - b > 60:
                px[x, y] = (0, 0, 0, 0)
    return im


def animaciones():
    os.makedirs(CARPETA + "animaciones/rotaciones", exist_ok=True)
    for d in durmiente_fuego.VISTAS:
        shutil.copy(CARPETA + f"pixellab/rotaciones/{d}.png", CARPETA + f"animaciones/rotaciones/{d}.png")
    for anim in sorted(os.listdir(CARPETA + "pixellab")):
        if anim == "rotaciones":
            continue
        for d in sorted(os.listdir(CARPETA + f"pixellab/{anim}")):
            os.makedirs(CARPETA + f"animaciones/{anim}/{d}", exist_ok=True)
            for n in range(len(os.listdir(CARPETA + f"pixellab/{anim}/{d}"))):
                m = REPETIR.get((anim, d, n), n)
                im = Image.open(CARPETA + f"pixellab/{anim}/{d}/frame_{m:03d}.png").convert("RGBA")
                durmiente_cientifico.limpio(sin_estela(im)).save(CARPETA + f"animaciones/{anim}/{d}/frame_{n:03d}.png")
        print(anim)


if __name__ == "__main__":
    if "animaciones" in sys.argv:
        animaciones()
    elif "borde" in sys.argv:
        durmiente_fuego.CARPETA = CARPETA
        durmiente_fuego.borde()
    else:
        durmiente_cientifico.main()
