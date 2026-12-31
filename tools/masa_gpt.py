"""La masa de mutágeno de la Zona de residuos (scripts/zombis/zombi_masa.gd; 31 dic), primer paso: de la imagen de GPT
(assets/sources/masa-gpt/masa.webp), sus cuatro tamaños. Se reducen «como los muebles» (LANCZOS premultiplicado, borde sin medias tintas),
los cuatro con el mismo FACTOR, para que los píxeles sigan siendo iguales en todos, y se ponen en los lienzos con los que se animan en
PixelLab (assets/sources/masa-gpt/pixellab/tN.png y tN-partida.png). La lengua suelta de esa imagen no se usa: la dibuja PixelLab.
Segundo paso, con las animaciones bajadas: tools/masa_hoja.py. Uso: py tools/masa_gpt.py"""
from PIL import Image, ImageDraw

FACTOR = 80 / 206            # la grande, de 80 px de alto: 160 unidades, algo más que el durmiente grande (150)
PIEZAS = [(8, 121, 296, 327), (308, 169, 512, 320), (527, 209, 672, 320), (684, 235, 792, 320)]
A = "assets/sources/masa-gpt/pixellab"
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


# el lienzo de cada una (lado y fila donde pisa) y, de las que se dividen, cómo acaban: las dos siguientes, una al lado de la otra
LADO = [(208, 148), (160, 114), (132, 94), (132, 94)]
PARTE = [42, 31, 24]
piezas = [reducir(c, FACTOR) for c in PIEZAS]


def poner(n, cosas):
    lado, pie = LADO[n]
    lienzo = Image.new("RGBA", (lado, lado), (0, 0, 0, 0))
    for t, dx in cosas:
        lienzo.alpha_composite(t, (lado // 2 + dx - t.width // 2, pie - t.height))
    return lienzo


for n, t in enumerate(piezas):
    poner(n, [(t, 0)]).save(f"{A}/t{n}.png")
    if n < 3:
        poner(n, [(piezas[n + 1], -PARTE[n]), (piezas[n + 1], PARTE[n])]).save(f"{A}/t{n}-partida.png")
    print("masa", n, t.size)
