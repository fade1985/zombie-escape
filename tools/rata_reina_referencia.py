# La referencia de la reina mutada de las ratas topo para PixelLab (20 dic, como rata_topo_referencia.py): el dibujo de frente de
# GPT que eligió el dueño (assets/sources/rata-reina-gpt/reina-mutada-gpt.webp, sobre fondo cian), sin el fondo y reducido en un
# lienzo de 176 × 176, con sitio a los lados para cuando se ponga de perfil. Se le retoca: los hilos de baba fuera (bailarían al
# moverse), la piel al verde de los durmientes y las venas al morado del mutágeno (#a35cff).
# Se reduce mezclando colores, como los muebles (LANCZOS con el color premultiplicado).
# Uso: py tools/rata_reina_referencia.py   (sale referencia-176.png)
import colorsys
from PIL import Image, ImageDraw
import numpy as np

CARPETA = "assets/sources/rata-reina-gpt/"
LADO, ANCHO, PIES = 176, 110, 146
BORDE = (5, 2, 2)
BABA = [(314, 455, 352, 568), (340, 566, 362, 634), (466, 455, 494, 634)]   # dónde caen los hilos, en el dibujo de GPT
TONO = 78                                                                   # el verde de los durmientes

a = np.array(Image.open(CARPETA + "reina-mutada-gpt.webp").convert("RGB")).astype(np.int32)
alto0, ancho0 = a.shape[:2]
r, g, b = a[..., 0], a[..., 1], a[..., 2]
cuerpo = ~((g - r > 45) & (b - r > 45))             # fuera el cian, y su mezcla en el borde
# la baba: lo gris claro y sin color de dentro de los recuadros (los dientes son pajizos), tapado con lo de al lado
mx, mn = a.max(2), a.min(2)
gris = (mx > 92) & (mx - mn < 30)
sitio = np.zeros_like(gris)
for x0, y0, x1, y1 in BABA:
    sitio[y0:y1, x0:x1] = True
quedan = gris & sitio
for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)) * 3:
    quedan |= np.roll(np.roll(quedan, dy, 0), dx, 1) & sitio & (mx - mn < 45)
im = a.copy()
while quedan.any():
    suma, cuenta = np.zeros_like(im), np.zeros(quedan.shape, int)
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        ok = ~np.roll(np.roll(quedan, dy, 0), dx, 1) & np.roll(np.roll(cuerpo, dy, 0), dx, 1)
        suma += np.roll(np.roll(im, dy, 0), dx, 1) * ok[..., None]
        cuenta += ok
    hecho = quedan & (cuenta > 0)
    if not hecho.any():
        break
    im[hecho] = suma[hecho] // cuenta[hecho][:, None]
    quedan &= ~hecho

grande = Image.fromarray(np.dstack([im, cuerpo * 255]).astype(np.uint8), "RGBA")
grande = grande.crop(grande.getbbox())
alto = round(grande.height * ANCHO / grande.width)
p = np.array(grande.convert("RGBa").resize((ANCHO, alto), Image.LANCZOS).convert("RGBA"))
p[..., 3] = np.where(p[..., 3] < 110, 0, 255)
trozos = Image.fromarray(p[..., 3]).copy()
ImageDraw.floodfill(trozos, (ANCHO // 2, alto // 2), 128)
p[np.array(trozos) != 128] = 0
for y in range(alto):
    for x in range(ANCHO):
        if not p[y, x, 3]:
            continue
        h, s, v = colorsys.rgb_to_hsv(*(p[y, x, :3] / 255))
        h *= 360
        piel = min(1, max(0, (h - 44) / 8)) if h < 130 else 0  # (las placas son más pardas, de 30 a 42 grados; el vientre, a medias)
        if 255 < h < 338 and s > 0.16:                         # las venas y el brillo de entre las placas
            h, s, v = 264, min(1, s * 1.25), min(1, v * 1.12)
        elif piel and s > 0.15:
            h, s, v = h + (TONO - h) * 0.9 * piel, min(1, s * (1 + 0.08 * piel)), min(1, v * (1.08 + 0.2 * piel))
        else:
            v = min(1, v * 1.08)
        p[y, x, :3] = [round(c * 255) for c in colorsys.hsv_to_rgb(h / 360, s, v)]
lienzo = Image.new("RGBA", (LADO, LADO), (0, 0, 0, 0))
lienzo.alpha_composite(Image.fromarray(p, "RGBA"), (LADO // 2 - ANCHO // 2, PIES - alto))
q = np.array(lienzo)
dentro = q[..., 3] > 0
vecino = np.zeros_like(dentro)
for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
    vecino |= np.roll(np.roll(dentro, dy, 0), dx, 1)
q[vecino & ~dentro] = (*BORDE, 255)
lienzo = Image.fromarray(q, "RGBA")
lienzo.save(CARPETA + "referencia-176.png")
print("reina", ANCHO, "x", alto, "· caja", lienzo.getbbox())
