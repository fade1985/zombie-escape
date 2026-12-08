# Lo que luce en la pared de la Sala de especímenes de Torre Velaria (9 dic, el dueño), aparte y sin oscuridad, como los tanques
# (mueble-<tipo>-luz.png, luz_mueble.gd, que pone mueble.gd encima del dibujo del mueble):
#  - el armario de bases de datos: sus lucecitas (azules y moradas en el dibujo de GPT, apagadas) lucen verdes y rojas, como
#    las de un servidor: las de la izquierda de cada bandeja, verdes; la columna de la derecha, rojas las moradas y verdes las
#    azules; cada una con un halo flojito de su color alrededor
#  - las tuberías de las paredes de los lados: las mirillas de mutágeno, del mismo morado que el líquido de los tanques
#  - los conectores de las mangueras de la pared de arriba (anclaje): su rayita morada
#  - el panel de mandos del científico (de frente y por detrás): lucecitas que parpadean y una pantalla con una gráfica
# Se lanza después de reducir los muebles (py tools/muebles_gpt.py armariodatos tubosala anclaje panelmandos panelmandos_detras): py tools/luces_especimenes.py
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


def panel():
    # (9 dic, el dueño: «para darle vida») el panel de mandos del científico, de frente y por detrás, con su capa en CUADROS
    # cuadros uno al lado del otro, que luz_mueble.gd va turnando: lo que ya era de color (las pantallitas azules, el botón
    # naranja, las teclas moradas) luce siempre; la pantalla oscura del centro, verde, con una gráfica que corre; y lucecitas
    # nuevas, verdes, rojas y ámbar, que se encienden y se apagan a distinto ritmo
    CUADROS = 8
    VERDE_PANTALLA = (20, 70, 35)
    AMBAR = (255, 190, 40)
    # (x, y, color, encendida en cada cuadro: '1' sí, '0' no)
    LEDS = {
        'panelmandos': [
            (7, 4, VERDE, '10010010'), (9, 4, VERDE, '01001001'), (11, 4, VERDE, '00100100'),   # (una carrerita)
            (41, 9, ROJO, '11110000'), (43, 9, AMBAR, '00001111'),
            (6, 15, VERDE, '11111110'), (6, 17, AMBAR, '10101010'), (6, 19, ROJO, '00110011'),
            (29, 19, VERDE, '11001100'), (31, 19, VERDE, '01100110'),
            (39, 18, ROJO, '10000000'), (47, 20, VERDE, '11111011')],
        'panelmandos_detras': [
            (15, 6, VERDE, '11111111'), (17, 6, ROJO, '11000000'), (19, 6, AMBAR, '00011000'),
            (34, 23, VERDE, '10101010'), (36, 23, VERDE, '01010101')]}
    for tipo in LEDS:
        ruta = f'assets/sprites/mueble-{tipo}.png'
        im = Image.open(ruta).convert('RGBA')
        a = np.asarray(im)
        alto, ancho = a.shape[:2]
        hsv = np.asarray(im.convert('RGB').convert('HSV')).astype(float)
        h, s, v = hsv[..., 0] * 360 / 255, hsv[..., 1] / 255, hsv[..., 2] / 255
        # lo de color de los mandos (no el marco azul oscuro de los lados ni la mesa): aclarado
        color = (s > 0.3) & (v > 0.35) & (a[..., 3] > 0)
        color[:, :6] = False
        color[:, ancho - 6:] = False
        color[22:, :] = False
        fijo = np.zeros((alto, ancho, 4), np.uint8)
        for y, x in zip(*np.nonzero(color)):
            r, g, b = (int(c) for c in a[y, x, :3])
            m = 255 / max(r, g, b)
            fijo[y, x] = (min(255, int(r * m)), min(255, int(g * m)), min(255, int(b * m)), 255)
        tira = np.zeros((alto, ancho * CUADROS, 4), np.uint8)
        for f in range(CUADROS):
            c = fijo.copy()
            if tipo == 'panelmandos':
                # la pantalla del centro (x 24 a 26, y 6 a 9): fondo verde oscuro y una rayita que sube y baja
                for x in range(24, 27):
                    for y in range(6, 10):
                        c[y, x] = (*VERDE_PANTALLA, 255)
                    alto_linea = [1, 0, 1, 2, 3, 2, 3, 1][(f + x) % CUADROS]
                    c[9 - alto_linea, x] = (*VERDE, 255)
            for x, y, col, patron in LEDS[tipo]:
                if patron[f] == '1':
                    for dy in (-1, 0, 1):
                        for dx in (-1, 0, 1):
                            if (dx or dy) and c[y + dy, x + dx, 3] < HALO and a[y + dy, x + dx, 3] > 0:
                                c[y + dy, x + dx] = (*col, HALO)
                    c[y, x] = (*col, 255)
            tira[:, f * ancho:(f + 1) * ancho] = c
        Image.fromarray(tira).save(ruta.replace('.png', '-luz.png'))
        print(tipo, len(LEDS[tipo]), 'lucecitas,', int(color.sum()), 'píxeles de color que lucen,', CUADROS, 'cuadros')


armario()
tuberias()
anclaje()
panel()
