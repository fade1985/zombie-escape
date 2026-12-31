"""El dron del informático joven (scripts/supervivientes/dron.gd; 31 dic): de la imagen de GPT (assets/sources/dron-gpt/dron.webp), el
entero y el roto, reducidos mezclando colores («lo de los muebles»: LANCZOS con los bordes premultiplicados) y juntos en
assets/sprites/dron.png: dos casillas de ANCHO x ALTO, con el contorno negro puesto después. Las hélices las pinta el juego, sobre
los motores (sus sitios salen al ejecutarlo).

     py tools/dron_gpt.py"""
from collections import deque

from PIL import Image
from png import guardar_png

ANCHO, ALTO = 40, 26     # la casilla
LARGO = 34               # lo que mide el dron entero, en píxeles del juego
BORDE = (13, 14, 20, 255)

im = Image.open("assets/sources/dron-gpt/dron.webp").convert("RGBA")
W, H = im.size
px = im.load()
# el fondo: lo negro que se alcanza desde fuera
cola, visto = deque([(0, 0)]), {(0, 0)}
while cola:
    x, y = cola.popleft()
    px[x, y] = (0, 0, 0, 0)
    for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
        if 0 <= q[0] < W and 0 <= q[1] < H and q not in visto and max(px[q][:3]) < 14:
            visto.add(q)
            cola.append(q)
partes = [im.crop((0, 0, W // 2, H)), im.crop((W // 2, 0, W, H))]
cajas = [p.getbbox() for p in partes]
print("cajas:", cajas)
escala = LARGO / (cajas[0][2] - cajas[0][0])
# los dos, por el mismo sitio: el izquierdo y el de arriba del entero (el roto solo cambia por la derecha)
hoja = Image.new("RGBA", (ANCHO * 2, ALTO))
for i, (p, c) in enumerate(zip(partes, cajas)):
    lado = round((c[2] - c[0]) * escala), round((c[3] - c[1]) * escala)
    q = p.crop(c).convert("RGBa").resize(lado, Image.LANCZOS).convert("RGBA")
    d = q.load()
    for y in range(lado[1]):
        for x in range(lado[0]):
            r, g, b, a = d[x, y]
            d[x, y] = (r, g, b, 255) if a > 120 else (0, 0, 0, 0)
    casilla = Image.new("RGBA", (ANCHO, ALTO))
    casilla.paste(q, ((ANCHO - LARGO) // 2, 3))
    k = casilla.copy().load()
    d = casilla.load()
    for y in range(ALTO):
        for x in range(ANCHO):
            if not k[x, y][3] and any(0 <= x + i_ < ANCHO and 0 <= y + j < ALTO and k[x + i_, y + j][3] for i_, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                d[x, y] = BORDE
    hoja.paste(casilla, (i * ANCHO, 0))
    print(["entero", "roto"][i], lado)
guardar_png(hoja, "assets/sprites/dron.png")
