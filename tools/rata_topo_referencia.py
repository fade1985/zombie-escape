# La referencia de la rata topo obrera para PixelLab (20 dic, como unas_referencia.py): el dibujo de frente de GPT
# (assets/sources/rata-topo-gpt/rata-verde-gpt.webp, sobre fondo negro), sin el fondo y reducido a sus píxeles de verdad
# (los de GPT miden unos 6,25 de los del dibujo) en un lienzo de 144 × 144, con sitio a los lados para cuando se ponga de perfil.
# Verde porque el mutágeno vuelve verde la piel, como a los durmientes (lo dijo el dueño; la rosa, rata-rosa-gpt.webp, es
# como eran antes). Se le retoca: los bigotes fuera (rayas de un píxel que bailarían al moverse), los ojos blancos de ciega y la
# piel del tono de los demás zombis (el de GPT es más apagado y oscuro).
# Se reduce mezclando colores, como los muebles (LANCZOS con el color premultiplicado).
# Uso: py tools/rata_topo_referencia.py   (sale referencia-144.png)
import colorsys
from PIL import Image, ImageDraw
import numpy as np

CARPETA = "assets/sources/rata-topo-gpt/"
LADO = 144
PIXEL = 6.25
PIES = 120     # la fila de las garras de delante
BORDE = (5, 2, 2)                                  # el del contorno de Johnny
CLAROS = [(375, 470, 435, 575), (100, 420, 170, 495), (625, 420, 680, 495), (100, 575, 290, 690), (490, 575, 670, 690)]   # dientes y garras
BIGOTES = [(250, 385, 352, 590), (448, 385, 560, 590), (400, 230, 420, 262)]   # dónde están los bigotes
OJOS = [(323, 427), (490, 428)]                    # en el dibujo de GPT
# los dos bultos rosas de la nuca: fuera (primero se hicieron ampollas moradas, pero de perfil parecían cuernos; el dueño, 20 dic)
BULTOS = [(321, 289, 24), (479, 296, 24)]
# y el mutágeno (#a35cff), por dentro de la piel: las grietas rojizas del dibujo pasan a ser venas moradas. Lo que no es grieta
# aunque sea rosa (en el dibujo de GPT), las patas; y la cabeza entera, que el dueño no quiere nada morado en ella
NO_VENAS = [(252, 268, 556, 600), (90, 415, 172, 500), (622, 415, 690, 500), (100, 560, 290, 690), (490, 560, 680, 690)]
TONO, SAT, SUBE = 78, 1.25, 1.3                    # la piel, al verde de los durmientes

a = np.array(Image.open(CARPETA + "rata-verde-gpt.webp").convert("RGB")).astype(np.int32)
alto0, ancho0 = a.shape[:2]
# el fondo: el negro de fuera (el de dentro, la boca y los pliegues, se queda)
negro = Image.fromarray(((a.sum(axis=2) < 40) * 255).astype(np.uint8)).copy()
for esquina in ((2, 2), (ancho0 - 3, 2), (2, alto0 - 3), (ancho0 - 3, alto0 - 3), (ancho0 // 2, alto0 - 3)):
    if negro.getpixel(esquina) == 255:
        ImageDraw.floodfill(negro, esquina, 128)
cuerpo = np.array(negro) != 128

# los bigotes: lo pajizo que no es diente ni garra. Fuera del cuerpo desaparecen; encima, se tapan con lo que tienen al lado
r, g, b = a[..., 0], a[..., 1], a[..., 2]
pajizo = (r > 120) & (r - b > 45) & (r - g > 4) & (r - g < 45)
sitio = np.zeros_like(pajizo)
for x0, y0, x1, y1 in BIGOTES:
    sitio[y0:y1, x0:x1] = True
pajizo &= sitio
gordo = pajizo.copy()
for dx in range(-5, 6):
    for dy in range(-5, 6):
        gordo |= np.roll(np.roll(pajizo, dy, 0), dx, 1)
for x0, y0, x1, y1 in CLAROS:
    gordo[y0:y1, x0:x1] = False
yy, xx = np.mgrid[0:alto0, 0:ancho0]
for bx, by, radio in BULTOS:
    gordo |= (xx - bx) ** 2 + (yy - by) ** 2 < radio ** 2
im = a.copy()
quedan = gordo.copy()
while quedan.any():
    suma, cuenta = np.zeros_like(im), np.zeros(quedan.shape, int)
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        ok = ~np.roll(np.roll(quedan, dy, 0), dx, 1)
        suma += np.roll(np.roll(im, dy, 0), dx, 1) * ok[..., None]
        cuenta += ok
    hecho = quedan & (cuenta > 0)
    im[hecho] = suma[hecho] // cuenta[hecho][:, None]
    quedan &= ~hecho
# (lo que era solo bigote, al aire, ahora es negro: fuera)
aire = gordo & (im.sum(axis=2) < 60)
cuerpo &= ~aire

rgba = np.dstack([im, cuerpo * 255]).astype(np.uint8)
grande = Image.fromarray(rgba, "RGBA")
caja = grande.getbbox()
grande = grande.crop(caja)
ancho, alto = round(grande.width / PIXEL), round(grande.height / PIXEL)
p = np.array(grande.convert("RGBa").resize((ancho, alto), Image.LANCZOS).convert("RGBA"))
p[..., 3] = np.where(p[..., 3] < 110, 0, 255)      # (pixel art: cada píxel o está o no está)

# y las motas sueltas que dejan los bigotes: solo se queda la figura
trozos = Image.fromarray(p[..., 3]).copy()
ImageDraw.floodfill(trozos, (ancho // 2, alto // 2), 128)
p[np.array(trozos) != 128] = 0

# la piel verde, al tono de los durmientes
for y in range(alto):
    for x in range(ancho):
        if p[y, x, 3] == 0:
            p[y, x] = 0
            continue
        h, s, v = colorsys.rgb_to_hsv(*(p[y, x, :3] / 255))
        if 48 < h * 360 < 130 and s > 0.15:
            p[y, x, :3] = [round(c * 255) for c in colorsys.hsv_to_rgb(TONO / 360, min(1, s * SAT), min(1, v * SUBE))]
        else:
            p[y, x, :3] = [round(c * 255) for c in colorsys.hsv_to_rgb(h, min(1, s * 1.1), min(1, v * 1.15))]
# las venas: el morado, más vivo en el centro de la grieta, y un resplandor que tiñe un poco la piel de al lado
fuerza = np.clip((im[..., 0] - im[..., 1] - 4) / 22, 0, 1) * cuerpo * (im[..., 0] > 70)
for x0, y0, x1, y1 in NO_VENAS:
    fuerza[y0:y1, x0:x1] = 0
t = np.array(Image.fromarray((fuerza * 255).astype(np.uint8)).crop(caja).resize((ancho, alto), Image.LANCZOS)) / 255
halo = np.zeros_like(t)
for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
    halo = np.maximum(halo, np.roll(np.roll(t, dy, 0), dx, 1))
for y in range(alto):
    for x in range(ancho):
        if p[y, x, 3] == 0:
            continue
        if t[y, x] > 0.3:
            c = np.array((196, 140, 255) if t[y, x] > 0.8 else (163, 92, 255) if t[y, x] > 0.45 else (112, 56, 180))
            p[y, x, :3] = c
        elif halo[y, x] > 0.6:
            p[y, x, :3] = p[y, x, :3] * 0.72 + np.array((122, 60, 204)) * 0.28
# los ojos, blancos de ciega
for ox, oy in OJOS:
    cx, cy = round((ox - caja[0]) / PIXEL), round((oy - caja[1]) / PIXEL)
    for dy, fila in enumerate(("bBb", "BWB", "bBb"), -1):
        for dx, c in enumerate(fila, -1):
            p[cy + dy, cx + dx, :3] = {"W": (250, 250, 238), "B": (222, 226, 206), "b": (160, 168, 138)}[c]
lienzo = Image.new("RGBA", (LADO, LADO), (0, 0, 0, 0))
lienzo.alpha_composite(Image.fromarray(p, "RGBA"), (LADO // 2 - ancho // 2, PIES - alto))
# el contorno oscuro de un píxel, por fuera
q = np.array(lienzo)
dentro = q[..., 3] > 0
vecino = np.zeros_like(dentro)
for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
    vecino |= np.roll(np.roll(dentro, dy, 0), dx, 1)
q[vecino & ~dentro] = (*BORDE, 255)
lienzo = Image.fromarray(q, "RGBA")
lienzo.save(CARPETA + "referencia-144.png")
print("rata", ancho, "x", alto, "· caja", lienzo.getbbox())
