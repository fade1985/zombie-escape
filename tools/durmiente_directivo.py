"""El durmiente directivo de Torre Velaria (22 dic, el dueño): un directivo de Velaria, de traje azul marino, camisa blanca,
corbata rosa y pelo blanco, ya convertido en durmiente. Un durmiente normal, como el científico, el sujeto de pruebas o la secretaria.

Se hace con la misma receta que el durmiente científico (tools/durmiente_cientifico.py), sobre su carpeta:
     py tools/durmiente_directivo.py   (el dibujo de GPT, personaje-original.webp, con el fondo negro puro: personaje.webp)
     py tools/superviviente_referencia.py assets/sources/durmiente-directivo-gpt/ 160
     py tools/durmiente_directivo.py borde   (a las referencias de 160: el contorno de 1 píxel, sin motas sueltas)
     py tools/durmiente_directivo.py animaciones   (lo bajado de PixelLab, pixellab/, limpio en animaciones/)
     py tools/hoja_112.py durmiente-directivo-gpt   (la hoja del juego, assets/sprites/zombi-directivo; su ficha, hoja.json)
"""
import os
import shutil
import sys
from PIL import Image
import durmiente_cientifico
import durmiente_fuego

CARPETA = "assets/sources/durmiente-directivo-gpt/"
durmiente_cientifico.CARPETA = CARPETA

# Fotogramas que se cambian por otro (animación, dirección, fotograma) -> el que se pone en su lugar:
# (se rellena al ver lo que traiga PixelLab; al científico, al sujeto y a la secretaria el golpe de espaldas les hundía la cabeza)
REPETIR = {}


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
                durmiente_cientifico.limpio(im).save(CARPETA + f"animaciones/{anim}/{d}/frame_{n:03d}.png")
        print(anim)


if __name__ == "__main__":
    if "animaciones" in sys.argv:
        animaciones()
    elif "borde" in sys.argv:
        durmiente_fuego.CARPETA = CARPETA
        durmiente_fuego.borde()
    else:
        durmiente_cientifico.main()
