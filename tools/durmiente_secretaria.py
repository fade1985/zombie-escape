"""La durmiente secretaria de Torre Velaria (22 dic, el dueño): una secretaria de Velaria, con los cascos del teléfono, la blusa
blanca de volantes y la falda de tubo, ya convertida en durmiente. Un durmiente normal, como el científico o el sujeto de pruebas.

Se hace con la misma receta que el durmiente científico (tools/durmiente_cientifico.py), sobre su carpeta:
     py tools/durmiente_secretaria.py   (el dibujo de GPT, personaje-original.webp, con el fondo negro puro: personaje.webp)
     py tools/superviviente_referencia.py assets/sources/durmiente-secretaria-gpt/ 160
     py tools/durmiente_secretaria.py borde   (a las referencias de 160: el contorno de 1 píxel, sin motas sueltas)
     py tools/durmiente_secretaria.py animaciones   (lo bajado de PixelLab, pixellab/, limpio en animaciones/)
     py tools/hoja_112.py durmiente-secretaria-gpt   (la hoja del juego, assets/sprites/zombi-secretaria; su ficha, hoja.json)
"""
import os
import shutil
import sys
from PIL import Image
import durmiente_cientifico
import durmiente_fuego

CARPETA = "assets/sources/durmiente-secretaria-gpt/"
durmiente_cientifico.CARPETA = CARPETA

# Fotogramas que se cambian por otro (animación, dirección, fotograma) -> el que se pone en su lugar:
# el golpe de espaldas abría los brazos en cruz y hundía la cabeza (como al científico y al sujeto): se queda en el 2, a medio camino
REPETIR = {("golpe", "north", n): 2 for n in (3, 4, 5, 6)}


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
