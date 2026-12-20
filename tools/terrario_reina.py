"""La reina de las ratas topo mutando dentro de su terrario (20 dic; peligros/terrario_reina.gd): del dibujo del terrario
(mueble-animterrario.png) saca solo a la reina y a las dos crías, del verde de los mutados y, la reina, con las venas moradas del
mutágeno, para ponerlas encima poco a poco. El fondo (la tierra naranja) se queda transparente.
Sale en assets/sprites/terrario-reina-mutada.png (120 × 80, como el mueble).
Uso (desde la carpeta del proyecto):  py tools/terrario_reina.py
"""
import colorsys
from PIL import Image, ImageDraw

ZONAS = [(30, 27, 92, 48), (11, 20, 28, 29), (94, 51, 112, 61)]   # dónde están la reina y las dos crías
MORADO = (140, 78, 226, 255)
VENAS = [[(70, 29), (69, 33), (71, 36), (69, 40), (70, 43)], [(69, 33), (66, 35), (65, 38), (66, 41)],
         [(78, 29), (80, 33), (79, 37), (82, 40)], [(80, 33), (84, 36), (85, 39)], [(60, 32), (59, 35), (61, 38), (60, 41)], [(54, 34), (53, 37), (55, 40)]]

m = Image.open('assets/sprites/mueble-animterrario.png').convert('RGBA')
out = Image.new('RGBA', m.size, (0, 0, 0, 0))
for n, (x0, y0, x1, y1) in enumerate(ZONAS):
    # lo rosa (azul casi como el verde; en la tierra, mucho menos) y, de ahí, el trozo más grande
    rosa = set()
    for y in range(y0, y1):
        for x in range(x0, x1):
            r, g, b, a = m.getpixel((x, y))
            if a and r > 75 and b > g * 0.78 and r > g * 1.15:
                rosa.add((x, y))
    trozos = []
    quedan = set(rosa)
    while quedan:
        pila, t = [quedan.pop()], []
        while pila:
            x, y = pila.pop()
            t.append((x, y))
            for q in ((x + i, y + j) for i in (-1, 0, 1) for j in (-1, 0, 1)):
                if q in quedan:
                    quedan.discard(q)
                    pila.append(q)
        trozos.append(t)
    cuerpo = set(max(trozos, key=len))
    for x, y in cuerpo:
        r, g, b, a = m.getpixel((x, y))
        h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
        c = [round(q * 255) for q in colorsys.hsv_to_rgb(74 / 360, min(1, s * 0.95), v * 0.9)]
        out.putpixel((x, y), tuple(c) + (255,))
    if n == 0:
        # las venas, unas rayitas que bajan por el lomo, y lo rosa que queda alrededor de los dientes
        trazo = Image.new('1', m.size)
        for v in VENAS:
            ImageDraw.Draw(trazo).line(v, fill=1)
        for x, y in cuerpo:
            if trazo.getpixel((x, y)):
                out.putpixel((x, y), MORADO)
        for y in range(40, 47):
            for x in range(35, 46):
                r, g, b, a = m.getpixel((x, y))
                if not out.getpixel((x, y))[3] and r > 60 and b > g * 0.8:
                    out.putpixel((x, y), (round(g * 1.1), round(r * 0.8), round(b * 0.5), 255))
    print(n, len(cuerpo))
out.save('assets/sprites/terrario-reina-mutada.png')
