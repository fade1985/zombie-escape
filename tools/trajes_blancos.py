"""Los trajes del armario del vestuario (laboratorio de Torre Velaria), blancos (19 dic, el dueño): GPT los dibujó azules y
el personal del laboratorio los lleva blancos.

Lee el dibujo de GPT (armario-batas-gpt.webp) y escribe armario-batas-blancas-gpt.webp, el que reduce muebles_gpt.py: solo
cambian los píxeles azules y claros de los tres trajes colgados (la zona TRAJES), que pasan a blanco con sus mismas luces y
sombras. El fondo oscuro del armario, el cristal y la ropa doblada de abajo (gorros y paños azules) se quedan igual.

Uso: py tools/trajes_blancos.py   (luego py tools/muebles_gpt.py labvarmario)
"""
from PIL import Image

CARPETA = "assets/sources/laboratorio-gpt/"
TRAJES = (200, 300, 580, 1010)   # (dónde cuelgan los tres trajes, en el dibujo de 1024 × 1536)
SOMBRA, LUZ = (112, 122, 142), (250, 251, 253)   # de lo más oscuro del traje a lo más claro
OSCURO, CLARO = 75.0, 205.0      # lo que lucen esos dos extremos en el azul de GPT


def main():
    im = Image.open(CARPETA + "armario-batas-gpt.webp").convert("RGBA")
    px = im.load()
    cambiados = 0
    for y in range(TRAJES[1], TRAJES[3]):
        for x in range(TRAJES[0], TRAJES[2]):
            r, g, b, a = px[x, y]
            luz = (r + g + b) / 3.0
            if b - r < 35 or luz < OSCURO:   # (las perchas, grises, y el hueco, oscuro)
                continue
            k = min(1.0, max(0.0, (luz - OSCURO) / (CLARO - OSCURO))) ** 1.2
            px[x, y] = tuple(round(s + (l - s) * k) for s, l in zip(SOMBRA, LUZ)) + (a,)
            cambiados += 1
    im.save(CARPETA + "armario-batas-blancas-gpt.webp", lossless=True)
    print(f"armario-batas-blancas-gpt.webp: {cambiados} píxeles, de azul a blanco")


main()
