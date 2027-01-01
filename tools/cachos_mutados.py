"""Los cachos de carne del inestable (1 ene, el dueño): los de PixelLab del dinamitero (assets/sources/zombi-explosivo-gpt/carne.py), más pequeños,
con la carne verde de los durmientes y quemados por un lado (unos pocos, casi enteros). → assets/sprites/cachos-mutados.png, en fila de casillas de 16.

    py tools/cachos_mutados.py
"""
import random
import sys
from PIL import Image

sys.path.insert(0, 'assets/sources/zombi-explosivo-gpt')
from carne import BORDE, CELDA, VECINOS, manchas   # noqa: E402

REDUCIR = 0.31   # (los de antes, 0,55)
VERDE = [(0, (26, 40, 24)), (70, (54, 84, 42)), (130, (84, 122, 60)), (200, (116, 150, 80)), (255, (146, 172, 102))]
QUEMADO = [(0, (22, 17, 16)), (110, (46, 37, 33)), (200, (84, 68, 58)), (255, (112, 94, 80))]
CHAMUSCADO = (78, 66, 34)   # donde se juntan lo quemado y lo verde
QUEMA = [0.35, 0.5, 0.3, 0.85, 0.45, 0.3, 0.55, 0.9, 0.35, 0.5, 0.8, 0.4, 0.3, 1.0]   # qué parte de cada cacho está quemada


def rampa(r, v):
    for (a, ca), (b, cb) in zip(r, r[1:]):
        if v <= b:
            t = (v - a) / (b - a)
            return tuple(round(x + (y - x) * t) for x, y in zip(ca, cb))
    return r[-1][1]


random.seed(5)
im = Image.open('assets/sources/zombi-explosivo-gpt/pixellab/carne-a.png').convert('RGBA')
px = im.load()
cachos = []
for g, quema in zip(manchas(im), QUEMA):
    x0, y0 = min(p[0] for p in g), min(p[1] for p in g)
    grande = Image.new('RGBA', (max(p[0] for p in g) - x0 + 1, max(p[1] for p in g) - y0 + 1))
    for x, y in g:
        grande.putpixel((x - x0, y - y0), px[x, y][:3] + (255,))
    w, h = max(3, round(grande.width * REDUCIR)), max(3, round(grande.height * REDUCIR))
    peq = grande.convert('RGBa').resize((w, h), Image.LANCZOS).convert('RGBA')
    c = Image.new('RGBA', (w + 2, h + 2))
    pq, cp = peq.load(), c.load()
    lado = random.choice([(1, 0.5), (-1, 0.5), (0.5, 1), (-0.5, 1), (0.6, -1)])   # por dónde se ha quemado
    dentro = [(x, y) for y in range(h) for x in range(w) if pq[x, y][3] > 110]
    orden = sorted(dentro, key=lambda q: -(q[0] * lado[0] + q[1] * lado[1] + random.uniform(-0.9, 0.9)))
    corte = round(len(orden) * quema)
    for n, (x, y) in enumerate(orden):
        r, gg, b, _ = pq[x, y]
        luz = 0.5 * r + 0.35 * gg + 0.15 * b
        luz = max(0, min(255, (luz - 35) * 1.55))
        color = rampa(QUEMADO if n < corte else VERDE, luz)
        if 0 <= n - corte < max(1, len(orden) // 9) and quema < 1:
            color = CHAMUSCADO
        cp[x + 1, y + 1] = color + (255,)
    for q in [(x, y) for y in range(c.height) for x in range(c.width) if cp[x, y][3] == 0 and any(
            0 <= x + a < c.width and 0 <= y + b < c.height and cp[x + a, y + b][3] and cp[x + a, y + b] != BORDE for a, b in VECINOS)]:
        cp[q] = BORDE
    cachos.append(c)
hoja = Image.new('RGBA', (CELDA * len(cachos), CELDA))
for i, c in enumerate(cachos):
    hoja.alpha_composite(c, (i * CELDA + (CELDA - c.width) // 2, (CELDA - c.height) // 2))
hoja.save('assets/sprites/cachos-mutados.png')
print(len(cachos), 'cachos:', [c.size for c in cachos])
