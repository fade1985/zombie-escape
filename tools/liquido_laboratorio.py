# El líquido de los muebles del laboratorio de la torre, del morado del mutágeno (19 dic, el dueño: GPT lo dibujó azul y no pega con la
# fuga). Como los tanques (tools/tanques_especimenes.py), cambia el tono y deja su claridad, pero solo en las zonas con líquido (viales,
# tubos, matraces, las mangueras de la línea de envasado y lo derramado): las pantallas, los tapones, las válvulas, los cables y la
# gradilla siguen azules, y el cristal, como estaba.
#   assets/sources/laboratorio-gpt/<mueble>-gpt.webp → <mueble>-morado.png
# Luego se reducen: py tools/muebles_gpt.py lablinea lablinea_rota labcabina ... y sus luces: py tools/luces_laboratorio.py
import colorsys
import numpy as np
from PIL import Image, ImageFilter

DIR = 'assets/sources/laboratorio-gpt/'
MORADO = colorsys.rgb_to_hsv(0xa3 / 255, 0x5c / 255, 0xff / 255)[0]   # el del mutágeno claro (unos 266°)
VIVEZA = 0.78   # (el azul de GPT es más vivo que el morado del mutágeno)
# mueble: zonas con líquido [x0, y0, x1, y1] y, si hace falta, el tono más alto que se cambia (para dejar la gradilla, más azul)
ZONAS = {
    'linea-envasado': [(785, 190, 1105, 300), (80, 360, 1590, 490)],
    'cabina-robot': [(530, 505, 705, 580), (845, 505, 1015, 580), (685, 400, 730, 495)],
    'mesa-brazo': [(740, 370, 800, 450), (575, 550, 915, 650), (925, 480, 1075, 610)],
    'cabina-guantes': [(315, 605, 400, 685), (690, 595, 795, 675)],
    'linea-envasado-rota': [(30, 85, 685, 290)],
    'cabina-robot-rota': [(245, 265, 355, 385), (435, 255, 565, 370)],
    'mesa-brazo-rota': [(590, 290, 680, 380), (365, 350, 600, 545), (240, 600, 310, 650), (505, 600, 632, 632, 208)],
    'cabina-guantes-rota': [(190, 390, 312, 500), (380, 385, 505, 500)],
    'mesa-tubos': [(205, 325, 445, 520), (525, 315, 990, 490)],
    'mesa-microscopio': [(1115, 405, 1335, 540)],
    'campana': [(405, 680, 545, 825)],
}
# Lo derramado que cae por el metal, donde no hay cristal: ahí se cambia todo lo azul, hasta lo más apagado (las puntas de los goteos)
GOTEOS = {
    'mesa-brazo': [(925, 555, 1075, 625)],
    'linea-envasado-rota': [(30, 222, 250, 290), (315, 222, 365, 290), (415, 222, 470, 290), (550, 222, 660, 290)],
    'cabina-robot-rota': [(255, 345, 345, 390), (465, 345, 560, 380), (270, 298, 340, 335), (465, 300, 510, 330)],
    'mesa-brazo-rota': [(385, 425, 600, 545), (590, 345, 680, 385)],
    'cabina-guantes-rota': [(190, 420, 320, 505), (385, 420, 505, 505)],
    'mesa-tubos': [(205, 440, 445, 525), (525, 470, 990, 560)],
    'campana': [(405, 760, 545, 830)],
}

for nombre, zonas in ZONAS.items():
    im = Image.open(DIR + nombre + '-gpt.webp').convert('RGB')
    hsv = np.asarray(im.convert('HSV')).astype(float)
    h, s, v = hsv[..., 0] * 360 / 255, hsv[..., 1] / 255, hsv[..., 2] / 255
    # lo azul vivo (con sus brillos y sus sombras); el cristal es más apagado
    azul = (h > 180) & (h < 235) & (((s > 0.42) & (v > 0.72)) | ((s > 0.68) & (v > 0.3)))
    donde = np.zeros(azul.shape, bool)
    for z in zonas:
        trozo = np.zeros(azul.shape, bool)
        trozo[z[1]:z[3], z[0]:z[2]] = True
        if len(z) > 4:
            trozo &= h < z[4]
        donde |= trozo
    azul &= donde
    # y sus bordes: lo azulado pegado a lo que ya cambia
    cerca = np.asarray(Image.fromarray((azul * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(max(3, im.width // 260 * 2 + 1)))) > 0
    azul |= cerca & donde & (h > 170) & (h < 240) & (s > 0.2)
    for x0, y0, x1, y1 in GOTEOS.get(nombre, []):
        trozo = np.zeros(azul.shape, bool)
        trozo[y0:y1, x0:x1] = True
        azul |= trozo & (h > 170) & (h < 240) & (s > 0.17)
    hsv[..., 0] = np.where(azul, MORADO * 255, hsv[..., 0])
    hsv[..., 1] = np.where(azul, hsv[..., 1] * VIVEZA, hsv[..., 1])
    if nombre == 'cabina-guantes-rota':   # el hueco de entre las patas, negro del todo (que se quite con el fondo)
        hsv[600:690, 200:465][v[600:690, 200:465] < 0.12] = 0
        hsv[600:690, 530:568][v[600:690, 530:568] < 0.12] = 0
    Image.fromarray(np.clip(np.round(hsv), 0, 255).astype(np.uint8), 'HSV').convert('RGB').save(DIR + nombre + '-morado.png')
    print(nombre, int(azul.sum()), 'píxeles cambiados')
