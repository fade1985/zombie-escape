# Lo que luce en la pared de la Sala de especímenes de Torre Velaria (9 dic, el dueño), aparte y sin oscuridad, como los tanques
# (mueble-<tipo>-luz.png, luz_mueble.gd, que pone mueble.gd encima del dibujo del mueble):
#  - el armario de bases de datos: sus lucecitas (azules y moradas en el dibujo de GPT, apagadas) lucen verdes y rojas, como
#    las de un servidor: las de la izquierda de cada bandeja, verdes; la columna de la derecha, rojas las moradas y verdes las
#    azules; cada una con un halo flojito de su color alrededor
#  - las tuberías de las paredes de los lados: las mirillas de mutágeno, del mismo morado que el líquido de los tanques
#  - los conectores de las mangueras de la pared de arriba (anclaje): su rayita morada
# Se lanza después de reducir los muebles (py tools/muebles_gpt.py armariodatos tubosala anclaje): py tools/luces_especimenes.py
import colorsys
import numpy as np
from PIL import Image

VERDE = (70, 255, 110)
ROJO = (255, 60, 60)
HALO = 70   # (lo opaco del halo de cada lucecita, de 255)


def armario():
    ruta = 'assets/sprites/mueble-armariodatos.png'
    im = Image.open(ruta).convert('RGBA')
    a = np.asarray(im)
    hsv = np.asarray(im.convert('RGB').convert('HSV')).astype(float)
    h, s, v = hsv[..., 0] / 255, hsv[..., 1] / 255, hsv[..., 2] / 255
    luce = (s > 0.35) & (v > 0.25) & (a[..., 3] > 0)
    alto, ancho = luce.shape
    capa = np.zeros((alto, ancho, 4), np.uint8)
    leds = []
    for y in range(alto):
        for x in range(ancho):
            if luce[y, x]:
                morada = h[y, x] >= 0.7
                color = ROJO if (morada and x >= ancho // 2) else VERDE
                leds.append((x, y, color))
    # primero el halo (los 8 de alrededor que no son lucecita ni transparentes), luego las lucecitas encima
    for x, y, color in leds:
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                xx, yy = x + dx, y + dy
                if 0 <= xx < ancho and 0 <= yy < alto and not luce[yy, xx] and a[yy, xx, 3] > 0 and capa[yy, xx, 3] < HALO:
                    capa[yy, xx] = (*color, HALO)
    for x, y, color in leds:
        capa[y, x] = (*color, 255)
    Image.fromarray(capa).save(ruta.replace('.png', '-luz.png'))
    print('armariodatos', len(leds), 'lucecitas')


def tuberias():
    # como en tools/tanques_especimenes.py: lo morado claro y vivo, tal cual
    ruta = 'assets/sprites/mueble-tubosala-lado.png'
    im = Image.open(ruta).convert('RGBA')
    hsv = np.asarray(im.convert('RGB').convert('HSV')).astype(float)
    a = np.asarray(im).copy()
    h, s, v = hsv[..., 0] * 360 / 255, hsv[..., 1] / 255, hsv[..., 2] / 255
    luce = (h > 240) & (h < 310) & (s > 0.3) & (v > 0.45) & (a[..., 3] > 0)
    a[..., 3] = np.where(luce, a[..., 3], 0)
    Image.fromarray(a).save(ruta.replace('.png', '-luz.png'))
    print('tubosala', int(luce.sum()), 'píxeles que lucen')


def anclaje():
    # (9 dic, el dueño) la rayita morada de arriba de los conectores de las mangueras: lo morado claro y vivo, tal cual, y el
    # morado más apagado de su borde, a medias, como un halo
    ruta = 'assets/sprites/mueble-anclaje.png'
    im = Image.open(ruta).convert('RGBA')
    hsv = np.asarray(im.convert('RGB').convert('HSV')).astype(float)
    a = np.asarray(im).copy()
    h, s, v = hsv[..., 0] * 360 / 255, hsv[..., 1] / 255, hsv[..., 2] / 255
    luce = (h > 240) & (h < 310) & (s > 0.3) & (v > 0.45) & (a[..., 3] > 0)
    borde = ~luce & (h > 240) & (h < 330) & (s > 0.2) & (a[..., 3] > 0)
    a[..., 3] = np.where(luce, a[..., 3], np.where(borde, 110, 0))
    Image.fromarray(a).save(ruta.replace('.png', '-luz.png'))
    print('anclaje', int(luce.sum()), 'píxeles que lucen y', int(borde.sum()), 'de halo')


armario()
tuberias()
anclaje()
