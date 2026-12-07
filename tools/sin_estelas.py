# Quita las estelas del golpe que PixelLab pinta en los zarpazos aunque se le pida que no (el engendro, 7 dic): rayas
# finas y arcos de colores vivos (cian, blanco, amarillo, rosa) alrededor del brazo. Se reconocen por dos cosas a la vez:
#   - el color: claro y que no es verde (la piel es verde; el contorno y las heridas, oscuros), o morado muy vivo y
#     oscuro (los arcos de pixminimax; las manchas moradas del cuerpo son más claras), y
#   - la forma: son finas, así que no están en el «cuerpo gordo» del dibujo (la silueta abierta: encogida y vuelta a
#     agrandar 2 píxeles, que borra todo lo que mide menos de 5 de ancho). Las manchas moradas de los hombros y las
#     manos, los ojos y los dedos se quedan: o están dentro del cuerpo gordo o no son claros.
# Y, estén donde estén, los colores que el cuerpo no tiene nunca (chillon(): morado casi sin verde y amarillo puro).
# Lo que asoma al aire se borra; lo que tapa el cuerpo se rellena con el color de al lado. Al final, los trocitos sueltos
# (menos de 40 píxeles) se van.
# Uso: py tools/sin_estelas.py [--blanco] carpeta_de_fotogramas [desde] [hasta] [x0 y0 x1 y1]   (cambia los frame_NNN.png de esa
# carpeta). Con un recuadro, dentro de él todo lo que no es piel verde ni contorno oscuro cuenta como estela (para los
# arcos gruesos que pasan por encima del cuerpo gordo; las manchas moradas de dentro del recuadro también se van).
import colorsys
import glob
import os
import sys
from collections import Counter
from PIL import Image, ImageFilter

# --blanco: también el blanco casi puro, esté donde esté (las rayas blancas del golpe que pasan por encima del cuerpo; el
# durmiente grande, 7 dic). Los ojos blancos de un fotograma tocado también se irían: usarlo solo en los fotogramas del golpe.
BLANCO = '--blanco' in sys.argv
if BLANCO:
    sys.argv.remove('--blanco')
carpeta = sys.argv[1]
desde = int(sys.argv[2]) if len(sys.argv) > 2 else 1
hasta = int(sys.argv[3]) if len(sys.argv) > 3 else 99
CAJA = [int(v) for v in sys.argv[4:8]] if len(sys.argv) > 7 else None


def en_caja(x, y, c):
    if not CAJA or not (CAJA[0] <= x < CAJA[2] and CAJA[1] <= y < CAJA[3]):
        return False
    h, l, s = colorsys.rgb_to_hls(c[0] / 255, c[1] / 255, c[2] / 255)
    return l > 0.4 and not (70 <= h * 360 <= 150 and s > 0.12)


def clara_no_verde(c):
    h, l, s = colorsys.rgb_to_hls(c[0] / 255, c[1] / 255, c[2] / 255)
    # los arcos morados chillones (pixminimax): más vivos y más oscuros que las manchas moradas del cuerpo
    if 270 <= h * 360 <= 320 and s >= 0.65 and l < 0.52:
        return True
    return l > 0.55 and not (70 <= h * 360 <= 150 and s > 0.12)


def chillon(c):
    """Colores que el cuerpo no tiene nunca, estén donde estén: el morado casi sin verde de los arcos (las manchas del
    cuerpo llevan algo de verde, 69 o más) y el amarillo puro."""
    morado = c[1] < 50 and c[0] > 100 and c[2] > 130
    amarillo = c[0] > 200 and c[1] > 200 and c[2] < 90
    blanco = BLANCO and min(c[:3]) >= 150 and max(c[:3]) - min(c[:3]) < 40
    return morado or amarillo or blanco


def limpiar(ruta):
    im = Image.open(ruta).convert('RGBA')
    px = im.load()
    W, H = im.size
    alfa = im.getchannel('A').point(lambda a: 255 if a else 0)
    gordo = alfa.filter(ImageFilter.MinFilter(5)).filter(ImageFilter.MaxFilter(5)).load()
    estela = {(x, y) for y in range(H) for x in range(W)
              if px[x, y][3] and ((not gordo[x, y] and clara_no_verde(px[x, y])) or chillon(px[x, y])
                                  or en_caja(x, y, px[x, y]))}
    n = len(estela)
    for _ in range(20):
        hecho = {}
        for (x, y) in estela:
            alrededor = [px[x + i, y + j] for i in (-1, 0, 1) for j in (-1, 0, 1)
                         if (i or j) and 0 <= x + i < W and 0 <= y + j < H and (x + i, y + j) not in estela]
            solidos = [c for c in alrededor if c[3]]
            if len(alrededor) >= 3:
                # dentro del cuerpo gordo basta con 2 vecinos (las rayas finas que lo cruzan); fuera, 6
                hecho[(x, y)] = (Counter(solidos).most_common(1)[0][0]
                                 if len(solidos) >= (2 if gordo[x, y] else 6) else (0, 0, 0, 0))
        for q, c in hecho.items():
            px[q] = c
        estela -= set(hecho)
        if not estela:
            break
    for q in estela:
        px[q] = (0, 0, 0, 0)
    op = {(x, y) for y in range(H) for x in range(W) if px[x, y][3]}
    grupos = []
    while op:
        g, pila = set(), [op.pop()]
        while pila:
            q = pila.pop()
            g.add(q)
            for v in ((q[0] + a, q[1] + b) for a in (-1, 0, 1) for b in (-1, 0, 1)):
                if v in op:
                    op.discard(v)
                    pila.append(v)
        grupos.append(g)
    grupos.sort(key=len, reverse=True)
    for g in grupos[1:]:
        if len(g) < 40:
            for q in g:
                px[q] = (0, 0, 0, 0)
    im.save(ruta)
    return n


for ruta in sorted(glob.glob(os.path.join(carpeta, 'frame_*.png'))):
    k = int(os.path.basename(ruta)[6:9])
    if desde <= k <= hasta:
        print(os.path.basename(ruta), limpiar(ruta), 'píxeles de estela')
