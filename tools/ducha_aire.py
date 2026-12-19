# La ducha de aire del laboratorio de la torre (19 dic, el dueño: la descontaminación de la puerta del vestuario a producción), del dibujo
# de GPT (assets/sources/laboratorio-gpt/ducha-aire-gpt.webp; el texto, en texto-gpt.txt): se reduce como los muebles (muebles_gpt.py:
# LANCZOS premultiplicado) a 44 × 52 píxeles y se parte en tres, que usa scripts/mapa/ducha_aire.gd:
#   ducha-aire.png          el marco (dintel, postes con sus boquillas y umbral), con el hueco vacío
#   ducha-aire-hoja-a.png   la hoja de cristal de la izquierda
#   ducha-aire-hoja-b.png   y la de la derecha (cada una, 15 × 43)
# Y, dibujados aquí con números, los chorros de aire mientras limpia, como en la foto de dentro (referencias/esclusa-ducha-aire-dentro.webp):
#   ducha-aire-chorros.png  8 cuadros seguidos del tamaño del marco, que se repiten: de cada boquilla, un cono de aire blanco azulado y
#                           transparente, con sus hebras corriendo, hasta pasar del medio (se probó con PixelLab: un pegote blanco opaco)
#   py tools/ducha_aire.py
import math
import os
import random

from PIL import Image

RAIZ = os.path.join(os.path.dirname(__file__), "..")
GPT = os.path.join(RAIZ, "assets", "sources", "laboratorio-gpt", "ducha-aire-gpt.webp")
SPRITES = os.path.join(RAIZ, "assets", "sprites")
TAM = (44, 52)
HUECO = (7, 7, 37, 50)   # dónde van las dos hojas, ya reducido (izquierda, arriba, derecha, abajo)

BOQUILLAS_X = (3.7, 40.3)
BOQUILLAS_Y = (14.5, 23.0, 31.6, 40.1)
CUADROS = 8
LARGO = 23.0             # hasta dónde llega cada chorro, deshaciéndose (el hueco tiene 30 de ancho: se tocan en medio, ya flojos)
VUELTA = 16.0            # cada cuántos píxeles se repiten las hebras (lo que corren en los 8 cuadros)
TONOS = [(0.07, (110, 180, 250, 38)), (0.17, (135, 200, 255, 75)), (0.30, (165, 218, 255, 115)), (0.46, (205, 236, 255, 160)), (0.66, (244, 252, 255, 215))]


# Los chorros de un cuadro: en cada píxel, lo fuerte que sopla el más fuerte de los que pasan por él, en cinco tonos planos
def chorros(cuadro):
    im = Image.new("RGBA", TAM, (0, 0, 0, 0))
    azar = random.Random(7)
    conos = []
    for lado, bx in enumerate(BOQUILLAS_X):
        for i, by in enumerate(BOQUILLAS_Y):
            conos.append((bx, by, 1 if lado == 0 else -1, [-0.05, 0.0, 0.05, 0.10][i], [azar.random() * VUELTA for _ in range(7)]))
    for y in range(TAM[1]):
        for x in range(TAM[0]):
            fuerza = 0.0
            for bx, by, hacia, cae, fases in conos:
                d = (x + 0.5 - bx) * hacia
                if d < 1.0 or d > LARGO:
                    continue
                medio = by + d * cae
                ancho = 0.7 + d * 0.2
                u = (y + 0.5 - medio) / ancho
                if abs(u) > 1.0:
                    continue
                hebra = min(6, int((u + 1.0) * 3.5))
                onda = 0.5 + 0.5 * math.sin((d - cuadro * VUELTA / CUADROS + fases[hebra]) * math.tau / VUELTA)
                raya = 1.0 if hebra % 2 == 1 else 0.62   # (unas hebras, más claras que las de al lado)
                fuerza = max(fuerza, (1.0 - d / LARGO) ** 0.9 * (1.0 - u * u * 0.55) * (0.55 + 0.45 * onda) * raya * 1.15)
            for minimo, color in TONOS:
                if fuerza >= minimo:
                    im.putpixel((x, y), color)
    return im


def main():
    im = Image.open(GPT).convert("RGB")
    caja = im.point(lambda v: 255 if v > 18 else 0).convert("L").getbbox()
    im = im.crop(caja).convert("RGBa").resize(TAM, Image.LANCZOS).convert("RGBA")
    medio = (HUECO[0] + HUECO[2]) // 2
    for letra, x0, x1 in (("a", HUECO[0], medio), ("b", medio, HUECO[2])):
        im.crop((x0, HUECO[1], x1, HUECO[3])).save(os.path.join(SPRITES, "ducha-aire-hoja-%s.png" % letra))
    im.paste((0, 0, 0, 0), HUECO)
    im.save(os.path.join(SPRITES, "ducha-aire.png"))
    tira = Image.new("RGBA", (TAM[0] * CUADROS, TAM[1]))
    for c in range(CUADROS):
        tira.paste(chorros(c), (TAM[0] * c, 0))
    tira.save(os.path.join(SPRITES, "ducha-aire-chorros.png"))
    print("ducha-aire: %dx%d, hojas de %dx%d" % (*TAM, medio - HUECO[0], HUECO[3] - HUECO[1]))


if __name__ == "__main__":
    main()
