"""La tierra de la rata topo del animalario (20 dic): el suelo del laboratorio levantado por donde va, el surco que deja y
el agujero por el que se mete y sale. Dibujada por código (sin PixelLab), con placas de suelo gris rotas y tierra debajo.
Sale en assets/sprites/rata-topo-tierra.png, en casillas de 44 × 30 píxeles (en el juego, a escala 2):
  fila 0: el bulto (4 dibujos, las placas bailan)      fila 1: el surco levantado (4 distintos)
  fila 2: el mismo surco, ya hundido (4)               fila 3: el agujero abriéndose (4; el último, abierto)
  fila 4: el borde de delante del agujero (4, a la vez que los de la fila 3): va por encima de la rata y le tapa los pies
Y otra igual con el doble de tamaño, para la reina (assets/sprites/rata-reina-tierra.png, casillas de 88 × 60): no es la pequeña
agrandada, que se le verían los píxeles gordos, sino dibujada más grande, con más trozos.
Uso (desde la carpeta del proyecto):  py tools/rata_topo_tierra.py          y    py tools/rata_topo_tierra.py reina
"""
import math, random, sys
from PIL import Image

K = 2 if 'reina' in sys.argv else 1
W, H = 44 * K, 30 * K
CX, CY = 22 * K, 16 * K
BORDE = (13, 9, 12)
TIERRA = [(52, 36, 28), (78, 55, 40), (104, 76, 54), (130, 98, 70)]
LOSA = [(70, 74, 86), (98, 103, 116), (128, 133, 146), (160, 165, 176)]
hoja = Image.new('RGBA', (W * 4, H * 5), (0, 0, 0, 0))


def contorno(im):
    px = im.load()
    poner = [(x, y) for y in range(H) for x in range(W) if not px[x, y][3] and any(
        0 <= x + a < W and 0 <= y + b < H and px[x + a, y + b][3] for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
    for q in poner:
        px[q] = BORDE + (255,)
    return im


def monton(rx, ry, alto, trozos, semilla, baile=0, losas=0.5, cy=CY):
    """Un montón de trozos (placas y terrones): cada píxel es del trozo más cercano; entre trozos, la grieta oscura."""
    rx, ry, cy = rx * K, ry * K, cy * K
    alto = round(alto * K * 0.9) if K > 1 else alto
    trozos = round(trozos * 1.8) if K > 1 else trozos
    r = random.Random(semilla)
    ps = []
    for i in range(trozos):
        a, d = i * 2.399 + r.random() * 0.5, math.sqrt((i + 0.5) / trozos)
        ps.append([CX + math.cos(a) * d * rx, cy + math.sin(a) * d * ry, r.random() < losas, r.randint(0, 1)])
    if baile:
        q = random.Random(semilla * 31 + baile)
        for p in ps:
            p[0] += q.uniform(-1.2, 1.2)
            p[1] += q.uniform(-1, 1)
            p[3] = q.randint(0, 1)
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    px = im.load()
    filo = [r.uniform(0.82, 1.08) for _ in range(12)]
    trozo = {}                                                   # de qué trozo es cada píxel del suelo
    for y in range(H):
        for x in range(W):
            dx, dy = (x + 0.5 - CX) / rx, (y + 0.5 - cy) / ry
            if math.hypot(dx, dy) <= filo[int((math.atan2(dy, dx) + math.pi) / math.tau * 12) % 12]:
                trozo[x, y] = min(range(len(ps)), key=lambda i: math.hypot(x + 0.5 - ps[i][0], (y + 0.5 - ps[i][1]) * 1.5))
    # cada trozo sube entero, más cuanto más en medio: de atrás hacia delante, con su canto oscuro debajo
    for i in sorted(range(len(ps)), key=lambda i: ps[i][1]):
        p = ps[i]
        suyos = {q for q, t in trozo.items() if t == i}
        if not suyos:
            continue
        ex, ey = (p[0] - CX) / rx, (p[1] - cy) / ry
        sube = round(alto * max(0, 1 - ex * ex - ey * ey * 0.6)) + (p[3] if alto else 0)
        tono = max(1, min(2, round(1.7 - ey * 0.9 - ex * 0.3 + p[3] * 0.4)))
        col = LOSA if p[2] else TIERRA
        for x, y in suyos:
            for yy in range(max(0, y - sube), y + 1):
                px[x, yy] = (TIERRA[0] if y - yy > 1 and sube > 2 else BORDE if y - yy else TIERRA[0]) + (255,)
        for x, y in suyos:
            arriba, abajo = (x, y - 1) not in suyos or (x - 1, y) not in suyos, (x, y + 1) not in suyos or (x + 1, y) not in suyos
            c = col[tono + 1] if arriba and not abajo else col[tono - 1] if abajo else col[tono]
            if 0 <= y - sube:
                px[x, y - sube] = c + (255,)
    return contorno(im)


def poner(im, col, fila):
    hoja.alpha_composite(im, (col * W, fila * H))


for n in range(4):
    poner(monton(15, 8, 8, 13, 5, n + 1, 0.55, 18), n, 0)
    poner(monton(11, 6, 4, 8, 20 + n, 0, 0.5, 17), n, 1)
    # el surco hundido: grietas y tierra a ras de suelo, sin contorno
    r = random.Random(40 + n)
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    px = im.load()
    base = monton(11, 6, 0, 8, 20 + n, 0, 0.0, 17).load()
    for y in range(H):
        for x in range(W):
            c = base[x, y]
            if c[3] and c[:3] != BORDE and (c[:3] == TIERRA[0] or r.random() < 0.45):
                px[x, y] = c[:3] + (255,)
    poner(im, n, 2)
    # el agujero: el borde de tierra y placas, y dentro, negro
    k = (0.45, 0.7, 0.9, 1.0)[n]
    rx, ry = 20 * k, 10 * k
    im = monton(rx, ry, 2, 16, 77, 0, 0.45, 17)
    px = im.load()
    hx, hy = rx * K * 0.68, ry * K * 0.58
    for y in range(H):
        for x in range(W):
            d = math.hypot((x + 0.5 - CX) / hx, (y + 0.5 - CY) / hy)
            if d < 1:
                px[x, y] = ((6, 4, 7) if d < 0.8 or y > CY else (30, 20, 18)) + (255,)
    poner(im, n, 3)
    # delante: un montoncito que sube un poco por encima del canto del agujero
    f = monton(rx, ry * 0.5, 4, 14, 91, 0, 0.4, 17 + ry * 0.52)
    poner(f, n, 4)

DESTINO = 'assets/sprites/%s-tierra.png' % ('rata-reina' if K > 1 else 'rata-topo')
hoja.save(DESTINO)
print(DESTINO, hoja.size)
