# El suelo y la pared del pasillo de Torre Velaria (2 dic, el dueño, a partir de una foto suya de un pasillo de laboratorio
# farmacéutico: terrazo gris y paneles blancos de sala blanca con cristaleras), sacados de dos imágenes de GPT:
#   assets/sources/suelos/torre-pasillo-suelo-gpt.webp → assets/sprites/suelo-pasillo-torre.png  (8 × 8 baldosas de 16, 128 × 128)
#   assets/sources/suelos/torre-pasillo-pared-gpt.webp → assets/sprites/pared-pasillo-torre.png  (8 paneles de 20, 160 × 48)
#                                                       y techo-pasillo-torre.png (el remate de arriba, 6 de alto)
# Como tools/galeria_gpt.py: cada baldosa y cada panel se reduce por dentro MEZCLANDO colores con LANCZOS («como los muebles»)
# y las juntas se pintan aparte, de un píxel y con su color de la imagen: así salen rectas y la textura empalma consigo misma.
# (Con nombre propio, «pasillo-torre»: suelo-torre es la moqueta de los departamentos.)
#   py tools/pasillo_torre_gpt.py   (y luego Godot --headless --path . --import)
import json
import numpy as np
from PIL import Image

OSCURO = 0.85   # cuánto se oscurece el suelo (1 = como lo dibujó GPT), para que se distinga de la pared blanca


def guardar(im, nombre):
    im.save(f'assets/sprites/{nombre}.png')
    meta = {'cell': [im.width, im.height], 'pivot': [0, 0], 'scale': 1, 'suavizar': 0,
            'anims': {'idle': {'fps': 1, 'dirs': {'south': {'row': 0, 'frames': 1}}}}}
    with open(f'assets/sprites/{nombre}.json', 'w', encoding='utf-8') as f:
        json.dump(meta, f, indent=2)
    print(f'{nombre}: {im.width}x{im.height}')


def reducir(im, caja, ancho, alto):
    # mezclando colores con LANCZOS, de la caja (x0, y0, x1, y1, en píxeles de la imagen, con decimales)
    return np.asarray(im.resize((ancho, alto), Image.LANCZOS, box=caja)).astype(float)


def reducir_corrido(im, caja, ancho, alto):
    # lo mismo, pero con la imagen repetida a los lados: en los bordes LANCZOS mira lo que viene al repetirse y empalma
    a = np.asarray(im)
    W = im.width
    x0, y0, x1, y1 = caja
    return reducir(Image.fromarray(np.tile(a, (1, 3, 1))), (x0 + W, y0, x1 + W, y1), ancho, alto)


# --- Suelo: 1254 × 1254, 8 × 8 baldosas de 156,75 con la junta (unos 4 píxeles, oscura) centrada en cada múltiplo y media
# junta en los bordes. Cada baldosa: 15 × 15 píxeles de dentro y la junta en el último (16 × 16, una casilla)
BALDOSAS, LADO, MEDIA_JUNTA = 8, 16, 3.0
img = Image.open('assets/sources/suelos/torre-pasillo-suelo-gpt.webp').convert('RGB')
paso = img.width / BALDOSAS
m = Image.fromarray(np.tile(np.asarray(img), (3, 3, 1)))   # rodeada de copias, para coger entera la junta del borde
o = img.width
suelo = np.zeros((BALDOSAS * LADO, BALDOSAS * LADO, 3))
for by in range(BALDOSAS):
    for bx in range(BALDOSAS):
        x0, y0 = o + bx * paso, o + by * paso   # el centro de la junta de la izquierda y de la de arriba
        x1, y1 = x0 + paso, y0 + paso
        d = (x0 + MEDIA_JUNTA, y0 + MEDIA_JUNTA, x1 - MEDIA_JUNTA, y1 - MEDIA_JUNTA)
        X, Y = bx * LADO, by * LADO
        suelo[Y + 1:Y + LADO, X + 1:X + LADO] = reducir(m, d, LADO - 1, LADO - 1)
        suelo[Y:Y + 1, X + 1:X + LADO] = reducir(m, (d[0], y0 - MEDIA_JUNTA, d[2], y0 + MEDIA_JUNTA), LADO - 1, 1)
        suelo[Y + 1:Y + LADO, X:X + 1] = reducir(m, (x0 - MEDIA_JUNTA, d[1], x0 + MEDIA_JUNTA, d[3]), 1, LADO - 1)
        suelo[Y, X] = reducir(m, (x0 - MEDIA_JUNTA, y0 - MEDIA_JUNTA, x0 + MEDIA_JUNTA, y0 + MEDIA_JUNTA), 1, 1)[0, 0]
guardar(Image.fromarray(np.clip(np.round(suelo * OSCURO), 0, 255).astype(np.uint8)), 'suelo-pasillo-torre')

# --- Pared: 1536 × 1024, de arriba abajo (en píxeles de la imagen → del juego): perfil de aluminio 0-15 → 2, su raya
# oscura 15-18 → 1, paneles 18-992 → 41, canto del rodapié 992-996 → 1, rodapié 996-1022 → 2, su borde 1022-1024 → 1
# (oscurecido, como la última fila de las otras paredes). 8 paneles de 192 con la junta (unos 3 píxeles) en cada múltiplo.
# Cada panel: 19 píxeles de dentro y la junta en el último (20): 160 de ancho
img = Image.open('assets/sources/suelos/torre-pasillo-pared-gpt.webp').convert('RGB')
a = np.asarray(img)
PANEL, PANELES, ANCHO = 1536 / 8, 8, 20
W = PANELES * ANCHO
pared = np.zeros((48, W, 3))
pared[0:2] = reducir_corrido(img, (0, 0, 1536, 15), W, 2)
pared[2:3] = reducir_corrido(img, (0, 15, 1536, 18), W, 1)
junta = np.median(np.concatenate([a[300:900, int(PANEL * k):int(PANEL * k) + 2].reshape(-1, 3) for k in range(1, 8)]), axis=0)
for p in range(PANELES):
    caja = (p * PANEL + 3, 18, (p + 1) * PANEL - 1, 992)
    pared[3:44, p * ANCHO:p * ANCHO + ANCHO - 1] = reducir(img, caja, ANCHO - 1, 41)
    pared[3:44, p * ANCHO + ANCHO - 1] = junta
pared[44:45] = reducir_corrido(img, (0, 992, 1536, 996), W, 1)
pared[45:47] = reducir_corrido(img, (0, 996, 1536, 1022), W, 2)
pared[47:48] = reducir_corrido(img, (0, 1018, 1536, 1024), W, 1) * 0.68
guardar(Image.fromarray(np.clip(np.round(pared), 0, 255).astype(np.uint8)), 'pared-pasillo-torre')

# --- Techo: el remate de arriba de la pared (la cara del muro, 6 píxeles): el canto gris del panel, oscureciéndose hacia
# arriba como en la galería, y abajo el brillo del perfil de aluminio
canto = np.array([150, 152, 152], float)
techo = np.zeros((6, W, 3))
for f in range(6):
    techo[f] = canto * (0.62 + 0.07 * f)
techo[5] = reducir_corrido(img, (0, 0, 1536, 4), W, 1)[0] * 0.5 + canto * 0.4
guardar(Image.fromarray(np.clip(np.round(techo), 0, 255).astype(np.uint8)), 'techo-pasillo-torre')
