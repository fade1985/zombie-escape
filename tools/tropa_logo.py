"""El logo de las tropas de élite de Velaria (6 dic, el dueño): la luna y el parche de los hombros y de la espalda, con los
colores del emblema de Velaria (assets/ui/velaria-logo.png: luna morada #8a72c0, aro azul marino #1d2440, fondo claro).
PixelLab los dejó apagados (la luna gris violácea y el fondo beis), y reducidos al alto de Johnny casi no se veían.

Se pintan en los dibujos de 160 ya ordenados (assets/sources/tropa-elite-gpt/animaciones/: rotaciones, andar, descarga y
caída), antes de reducirlos con superviviente_160_montar.py, conservando las luces y sombras de cada píxel:
  - la luna: los píxeles violáceos (más azul que rojo y que verde), al morado del emblema
  - el fondo del parche: los claros y cálidos (beis), al claro del emblema (sin tocar el fogonazo, amarillo o blanco
    puro, ni el humo o la visera, grises sin color)
  - el aro: lo oscuro pegado al fondo del parche, al azul marino
Uso: py tools/tropa_logo.py   (luego py tools/superviviente_160_montar.py assets/sources/tropa-elite-gpt/)
"""
import os
from PIL import Image

CARPETA = "assets/sources/tropa-elite-gpt/animaciones"
MORADO = (138, 114, 192)    # #8a72c0
MARINO = (29, 36, 64)       # #1d2440
CLARO = (244, 238, 226)     # el fondo del emblema
LUNA_MEDIA = 88.0           # lo que luce de media la luna de PixelLab: a esa luz, el morado tal cual
FONDO_MEDIO = 185.0         # y el fondo beis


def luz(c):
    return (c[0] + c[1] + c[2]) / 3.0


def tono(base, k):
    return tuple(max(0, min(255, round(v * k))) for v in base)


def es_luna(c):
    r, g, b = c[:3]
    return 45 <= luz(c) <= 170 and b >= r + 8 and b >= g + 14


def es_fondo(c):
    r, g, b = c[:3]
    return 135 <= luz(c) <= 220 and 8 <= r - b <= 40 and 2 <= r - g <= 22


def pintar(ruta):
    im = Image.open(ruta).convert("RGBA")
    a = im.load()
    W, H = im.size
    fondo = set()
    cambiados = 0
    for y in range(H):
        for x in range(W):
            c = a[x, y]
            if not c[3]:
                continue
            if es_luna(c):
                a[x, y] = tono(MORADO, luz(c) / LUNA_MEDIA) + (c[3],)
                cambiados += 1
            elif es_fondo(c):
                a[x, y] = tono(CLARO, min(1.0, luz(c) / FONDO_MEDIO)) + (c[3],)
                fondo.add((x, y))
                cambiados += 1
    # el aro: lo oscuro (y sin color) que toca el fondo del parche
    for x, y in list(fondo):
        for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            p = (x + i, y + j)
            if 0 <= p[0] < W and 0 <= p[1] < H and p not in fondo:
                c = a[p]
                if c[3] and luz(c) < 70 and not es_luna(c):
                    a[p] = MARINO + (c[3],)
                    cambiados += 1
    im.save(ruta)
    return cambiados


total = 0
for raiz, _, archivos in os.walk(CARPETA):
    for n in sorted(archivos):
        if n.endswith(".png"):
            total += pintar(os.path.join(raiz, n))
print("píxeles pintados:", total)
