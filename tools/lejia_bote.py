"""El bote de lejía que lanza la limpiadora de noche (scripts/supervivientes/lejia.gd; 31 dic): el que lleva en la mano en su vista de
frente de GPT (assets/sources/superviviente-limpiadora-gpt/personaje.webp), sin el guante ni el fondo, reducido como los muebles
(LANCZOS premultiplicado) y con el borde de 1 píxel de los personajes. Uso: py tools/lejia_bote.py → assets/sprites/lejia-bote.png"""
from PIL import Image

im = Image.open("assets/sources/superviviente-limpiadora-gpt/personaje.webp").convert("RGBA").crop((11, 285, 49, 351))
px = im.load()
for y in range(im.height):
    for x in range(im.width):
        r, g, b, _ = px[x, y]
        if max(r, g, b) < 60 or (g > r * 1.6 and g > b * 0.9) or (y < 12 and not 11 <= x <= 25):   # el negro, el guante y lo de al lado
            px[x, y] = (0, 0, 0, 0)
im = im.crop(im.getbbox())
k = 0.2
im = im.convert("RGBa").resize((round(im.width * k), round(im.height * k)), Image.LANCZOS).convert("RGBA")
im.putalpha(im.split()[3].point(lambda v: 255 if v > 110 else 0))
W = Image.new("RGBA", (im.width + 2, im.height + 2), (0, 0, 0, 0))
borde = Image.new("RGBA", im.size, "#050202")
for d in ((0, 1), (2, 1), (1, 0), (1, 2)):
    W.paste(borde, d, im)
W.paste(im, (1, 1), im)
W.save("assets/sprites/lejia-bote.png")
print(W.size)
