# La reina de espaldas (20 dic): PixelLab le pone alrededor de la cabeza las garras y los colmillos que tiene delante, y parecen
# cuernos. Aquí se borran y se le dibuja la nuca redonda, verde y con sus pliegues.
# Uso: py tools/rata_reina_nuca.py   (de pixellab/<carpeta>/north.png sale north-nuca.png)
import os
from PIL import Image
import numpy as np

C = "assets/sources/rata-reina-gpt/pixellab/"
VERDES = [(58, 52, 30), (104, 106, 52), (136, 142, 68), (166, 180, 92), (194, 210, 118)]
NEGRO = (5, 2, 2, 255)
# de cada una: el centro, dónde empieza el lomo en medio, lo que baja por píxel hacia los lados y las medidas de la cabeza
FICHAS = {"poses": (86.5, 40, 0.62, 16, 13)}

for carpeta, (cx, lomo, baja, rx, ry) in FICHAS.items():
    de = C + carpeta + "/north.png"
    if not os.path.exists(de):
        continue
    a = np.array(Image.open(de).convert("RGBA"))
    cabeza = np.zeros(a.shape[:2], bool)
    for x in range(int(cx) - 19, int(cx) + 20):
        d = abs(x - cx)
        borde = lomo + max(0, d - 5) * baja          # la primera fila del lomo en esa columna
        for y in range(0, int(round(borde))):
            a[y, x] = 0
            e = (d / rx) ** 2 + ((y - lomo - 2) / ry) ** 2
            if e > 1:
                continue
            cabeza[y, x] = True
            f = ((y - lomo + ry) - 0.03 * d * d) % 4 / 4
            t = 3.0 - 2.2 * (d / rx) ** 2 + (0.7 if f < 0.5 else -0.2 if f < 0.75 else -1.6)
            a[y, x] = (*VERDES[int(min(4, max(0, round(t))))], 255)
    for y in range(1, a.shape[0] - 1):
        for x in range(1, a.shape[1] - 1):
            if a[y, x, 3] == 0 and (cabeza[y + 1, x] or cabeza[y, x + 1] or cabeza[y, x - 1]):
                a[y, x] = NEGRO
    for x in range(a.shape[1]):                        # y la sombra donde la cabeza se mete bajo el lomo
        ys = np.where(cabeza[:, x])[0]
        if len(ys):
            a[ys[-1], x] = (40, 34, 24, 255)
    Image.fromarray(a).save(C + carpeta + "/north-nuca.png")
    print(carpeta, "hecha")
