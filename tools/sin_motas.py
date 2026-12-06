"""Quita las motas sueltas que PixelLab pinta alrededor de un personaje (las de temblar del científico de Velaria al
encogerse, 6 dic: el dueño no quiere marcas de cómic): en cada fotograma se queda solo con los trozos que tocan el
cuerpo (el trozo más grande) y borra los pequeños que flotan aparte.
Uso: py tools/sin_motas.py <carpeta con frame_NNN.png> [más carpetas]   (los sobrescribe)
"""
import os, sys
from collections import deque
from PIL import Image

GRANDE = 200   # (un trozo suelto de más píxeles que esto no es una mota: se deja)

for carpeta in sys.argv[1:]:
    for nombre in sorted(os.listdir(carpeta)):
        ruta = f"{carpeta}/{nombre}"
        im = Image.open(ruta).convert("RGBA")
        W, H = im.size
        px = im.load()
        visto = bytearray(W * H)
        trozos = []
        for y in range(H):
            for x in range(W):
                if px[x, y][3] == 0 or visto[y * W + x]:
                    continue
                trozo, cola = [], deque([(x, y)])
                visto[y * W + x] = 1
                while cola:
                    cx, cy = cola.popleft()
                    trozo.append((cx, cy))
                    for i in (-1, 0, 1):
                        for j in (-1, 0, 1):
                            nx, ny = cx + i, cy + j
                            if 0 <= nx < W and 0 <= ny < H and not visto[ny * W + nx] and px[nx, ny][3]:
                                visto[ny * W + nx] = 1
                                cola.append((nx, ny))
                trozos.append(trozo)
        quitados = 0
        for t in trozos:
            if len(t) < GRANDE and len(t) < max(len(u) for u in trozos):
                for p in t:
                    px[p] = (0, 0, 0, 0)
                quitados += len(t)
        if quitados:
            im.save(ruta)
            print(f"{ruta}: {quitados} píxeles sueltos fuera")
