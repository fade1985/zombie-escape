# La referencia del durmiente grande de la Sala de especímenes para PixelLab (6 dic, copia de unas_referencia.py): el dibujo de frente de GPT
# (assets/sources/durmiente-grande-gpt/frente.webp, sobre fondo magenta), sin el fondo y reducido a
# 112 × 112 como el de la dependienta (referencia-112.png: los pies en la fila 110, centrado en la columna 56, unos
# 106 píxeles de alto). Se reduce mezclando colores, como los muebles (LANCZOS con el color premultiplicado).
# Se hizo primero a 112 y luego, con más detalle, a 160 (lo pidió el dueño): se le pasa el lado.
# Uso: py tools/unas_referencia.py 160   (sale referencia-160.png)
# 7 dic: el dibujo nuevo, desnudo, verde y con ampollas moradas (frente-desnudo.webp):
#   py tools/durmiente_grande_referencia.py 160 desnudo   (sale referencia-desnudo-160.png)
import sys
from PIL import Image, ImageFilter
import numpy as np

CARPETA = "assets/sources/durmiente-grande-gpt/"
LADO = int(sys.argv[1]) if len(sys.argv) > 1 else 112
PIES = LADO - 2     # la fila de los pies
ALTO = round(LADO * 107 / 112)   # lo que mide de alto (a 112, 107: la dependienta, 106)
NOMBRE = sys.argv[2] if len(sys.argv) > 2 else ""   # "desnudo": el dibujo nuevo

im = Image.open(CARPETA + ("frente-%s.webp" % NOMBRE if NOMBRE else "frente.webp")).convert("RGBA")
a = np.array(im).astype(np.int32)
r, g, b = a[..., 0], a[..., 1], a[..., 2]
# el fondo: magenta (rojo y azul altos, verde bajo); también el borde que se mezcla con él
fondo = (r - g > 60) & (b - g > 60)
if NOMBRE:
    # las ampollas moradas casi son del color del fondo y algunas lo tocan: fondo es solo el magenta vivo
    # (rojo y azul muy altos, casi nada de verde) y, a 4 píxeles de él como mucho, la orilla que se mezcla con él
    vivo = (r > 225) & (b > 225) & (g < 50)
    cerca = np.array(Image.fromarray(np.where(vivo, 255, 0).astype(np.uint8), "L").filter(ImageFilter.MaxFilter(9))) > 0
    fondo = vivo | (fondo & cerca)
a[..., 3] = np.where(fondo, 0, 255)
limpio = Image.fromarray(a.astype(np.uint8), "RGBA")
caja = limpio.getbbox()
limpio = limpio.crop(caja)
escala = min(ALTO / limpio.height, (LADO - 6) / limpio.width)   # es ancho: que quepa de lado a lado
ALTO = round(limpio.height * escala)
ancho = max(1, round(limpio.width * escala))
peque = limpio.convert("RGBa").resize((ancho, ALTO), Image.LANCZOS).convert("RGBA")
# lo casi transparente, fuera; lo demás, opaco (pixel art: cada píxel o está o no está)
p = np.array(peque)
p[..., 3] = np.where(p[..., 3] < 110, 0, 255)
peque = Image.fromarray(p, "RGBA")
lienzo = Image.new("RGBA", (LADO, LADO), (0, 0, 0, 0))
lienzo.alpha_composite(peque, (LADO // 2 - ancho // 2, PIES - ALTO))
lienzo.save(CARPETA + ("referencia-%s-%d.png" % (NOMBRE, LADO) if NOMBRE else "referencia-%d.png" % LADO))
print("recortado", caja, "->", ancho, "x", ALTO, "· caja final", lienzo.getbbox())
