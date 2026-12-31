"""La masa de mutágeno de la Zona de residuos (scripts/zombis/zombi_masa.gd; 31 dic): de la imagen de GPT (assets/sources/masa-gpt/masa.webp),
sus cuatro tamaños y su lengua. Se reducen «como los muebles» (LANCZOS premultiplicado, borde sin medias tintas), los cuatro con el mismo
FACTOR, para que los píxeles sigan siendo iguales en todos:
  assets/sprites/masa.png         cuatro casillas de CELDA, de la grande a la pequeña, con los pies en el centro del borde de abajo
  assets/sprites/masa-lengua.png  la lengua estirada hacia la derecha, una por fila (de cada tamaño, más fina), pegada al borde derecho
Uso: py tools/masa_gpt.py"""
from PIL import Image, ImageDraw
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

FACTOR = 80 / 206            # la grande, de 80 px de alto: 160 unidades, algo más que el durmiente grande (150)
CELDA = (152, 104)
PIEZAS = [(8, 121, 296, 327), (308, 169, 512, 320), (527, 209, 672, 320), (684, 235, 792, 320)]
LENGUA = (201, 390, 588, 442)
LENGUAS = [1.0, 0.76, 0.6, 0.5]
CELDA_LENGUA = (152, 22)
BORDE = (20, 8, 34, 255)

im = Image.open("assets/sources/masa-gpt/masa.webp").convert("RGBA")
# el fondo: lo casi negro que se llega desde una esquina (webp: el negro no es del todo puro)
fondo = im.convert("RGB")
ImageDraw.floodfill(fondo, (0, 0), (0, 255, 0), thresh=24)
px, pf = im.load(), fondo.load()
for y in range(im.height):
    for x in range(im.width):
        if pf[x, y] == (0, 255, 0):
            px[x, y] = (0, 0, 0, 0)


def reducir(caja, f):
    t = im.crop(caja)
    t = t.crop(t.getbbox())
    t = t.convert("RGBa").resize((round(t.width * f), round(t.height * f)), Image.LANCZOS).convert("RGBA")
    t.putalpha(t.split()[3].point(lambda v: 255 if v > 110 else 0))
    # el contorno, por fuera y de un píxel
    m = Image.new("RGBA", (t.width + 2, t.height + 2), (0, 0, 0, 0))
    m.paste(t, (1, 1))
    a, sal = m.split()[3].load(), m.copy()
    for y in range(m.height):
        for x in range(m.width):
            if not a[x, y] and any(0 <= x + i < m.width and 0 <= y + j < m.height and a[x + i, y + j] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                sal.putpixel((x, y), BORDE)
    return sal


hoja = Image.new("RGBA", (CELDA[0] * 4, CELDA[1]), (0, 0, 0, 0))
for i, caja in enumerate(PIEZAS):
    t = reducir(caja, FACTOR)
    hoja.paste(t, (CELDA[0] * i + (CELDA[0] - t.width) // 2, CELDA[1] - t.height))
    print("masa", i, t.size)
hoja.save("assets/sprites/masa.png")
hoja = Image.new("RGBA", (CELDA_LENGUA[0], CELDA_LENGUA[1] * 4), (0, 0, 0, 0))
for i, f in enumerate(LENGUAS):
    t = reducir(LENGUA, FACTOR * f)
    t = t.crop((max(0, t.width - CELDA_LENGUA[0]), 0, t.width, t.height))
    hoja.paste(t, (CELDA_LENGUA[0] - t.width, CELDA_LENGUA[1] * i + (CELDA_LENGUA[1] - t.height) // 2))
    print("lengua", i, t.size)
hoja.save("assets/sprites/masa-lengua.png")
