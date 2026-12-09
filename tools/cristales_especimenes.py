# Los cristales que saltan cuando revientan los tanques de mutágeno de la Sala de especímenes (6 dic, el dueño; peligros/especimenes.gd,
# scripts/efectos/cachos.gd). De la hoja de GPT (assets/sources/sala-especimenes-gpt/cristales-gpt.webp: 8 cristales, 4 cristales con una gota
# morada y, abajo, 4 salpicones) se recorta cada cristal (cada mancha suelta, sobre el fondo negro), se reduce mezclando colores (como los
# muebles) y se le pone un borde oscuro de 1 píxel, y se ponen en fila, cada uno en el centro de una casilla de 16 × 16, en
# assets/sprites/cachos-cristal.png. Los salpicones de abajo no se recortan: el juego pinta los suyos (Mancha, morados).
#   py -I tools/cristales_especimenes.py
import os
from collections import deque
from PIL import Image

RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
ORIGEN = os.path.join(RAIZ, 'assets/sources/sala-especimenes-gpt/cristales-gpt.webp')
SALIDA = os.path.join(RAIZ, 'assets/sprites/cachos-cristal.png')
CELDA = 16
ESCALA = 0.058          # el cristal más grande (unos 205 px en la hoja) sale de unos 12 píxeles
BORDE = (4, 8, 14, 255)
FILAS_HASTA = 940       # (de ahí para abajo están los salpicones)
VECINOS = ((1, 0), (-1, 0), (0, 1), (0, -1))

im = Image.open(ORIGEN).convert('RGB')
w, h = im.size
px = im.load()
# lo que no es el fondo negro: se llega al fondo desde los bordes por lo casi negro; lo demás es cristal (también su centro oscuro)
fondo = [[False] * w for _ in range(h)]
cola = deque()
for x in range(w):
    for y in (0, h - 1):
        cola.append((x, y))
for y in range(h):
    for x in (0, w - 1):
        cola.append((x, y))
while cola:
    x, y = cola.popleft()
    if not (0 <= x < w and 0 <= y < h) or fondo[y][x] or max(px[x, y]) > 26:
        continue
    fondo[y][x] = True
    for dx, dy in VECINOS:
        cola.append((x + dx, y + dy))

visto = [[False] * w for _ in range(h)]
piezas = []
for y0 in range(min(h, FILAS_HASTA)):
    for x0 in range(w):
        if fondo[y0][x0] or visto[y0][x0]:
            continue
        grupo = []
        cola = deque([(x0, y0)])
        visto[y0][x0] = True
        while cola:
            x, y = cola.popleft()
            grupo.append((x, y))
            for dx in (-2, -1, 0, 1, 2):
                for dy in (-2, -1, 0, 1, 2):
                    q = (x + dx, y + dy)
                    if 0 <= q[0] < w and 0 <= q[1] < FILAS_HASTA and not fondo[q[1]][q[0]] and not visto[q[1]][q[0]]:
                        visto[q[1]][q[0]] = True
                        cola.append(q)
        if len(grupo) > 300:
            piezas.append(grupo)
# de izquierda a derecha y de arriba abajo
piezas.sort(key=lambda g: (round(min(p[1] for p in g) / 300), min(p[0] for p in g)))

hecho = []
for g in piezas:
    xs, ys = [p[0] for p in g], [p[1] for p in g]
    x0, y0 = min(xs), min(ys)
    grande = Image.new('RGBA', (max(xs) - x0 + 1, max(ys) - y0 + 1), (0, 0, 0, 0))
    for x, y in g:
        grande.putpixel((x - x0, y - y0), px[x, y] + (255,))
    ancho, alto = max(2, round(grande.width * ESCALA)), max(2, round(grande.height * ESCALA))
    peq = grande.convert('RGBa').resize((ancho, alto), Image.LANCZOS).convert('RGBA')
    peq.putalpha(peq.split()[3].point(lambda v: 255 if v > 110 else 0))
    c = Image.new('RGBA', (ancho + 2, alto + 2), (0, 0, 0, 0))
    c.alpha_composite(peq, (1, 1))
    cp = c.load()
    poner = [(x, y) for y in range(c.height) for x in range(c.width) if cp[x, y][3] == 0 and any(
        0 <= x + a < c.width and 0 <= y + b < c.height and cp[x + a, y + b][3] for a, b in VECINOS)]
    for q in poner:
        cp[q] = BORDE
    if c.width > CELDA or c.height > CELDA:
        print('no cabe', c.size)
        continue
    hecho.append(c)
hoja = Image.new('RGBA', (CELDA * len(hecho), CELDA), (0, 0, 0, 0))
for i, c in enumerate(hecho):
    hoja.alpha_composite(c, (i * CELDA + (CELDA - c.width) // 2, (CELDA - c.height) // 2))
hoja.save(SALIDA)
print(len(hecho), 'cristales:', [c.size for c in hecho])
