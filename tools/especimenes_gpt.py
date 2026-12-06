# El suelo y la pared de la Sala de especímenes de Torre Velaria (6 dic, el dueño, a partir de una foto suya de un laboratorio:
# resina gris moteada sin juntas y pared blanca lisa con el zócalo de la misma resina en media caña), de dos imágenes de GPT
# (los textos, en assets/sources/sala-especimenes-gpt/texto-gpt.txt):
#   assets/sources/sala-especimenes-gpt/suelo-gpt.webp → assets/sprites/suelo-especimenes.png  (128 × 128, se repite)
#   assets/sources/sala-especimenes-gpt/pared-gpt.webp → assets/sprites/pared-especimenes.png  (192 × 48, la pared de 3 casillas)
#                                                       y techo-especimenes.png (el remate de arriba, 6 de alto)
# Reducidos «como los muebles»: mezclando colores con LANCZOS, con la imagen repetida alrededor para que empalme consigo misma.
#   py tools/especimenes_gpt.py   (y luego Godot --headless --path . --import)
import json
import numpy as np
from PIL import Image

DIR = 'assets/sources/sala-especimenes-gpt/'


def guardar(im, nombre):
    im.save(f'assets/sprites/{nombre}.png')
    meta = {'cell': [im.width, im.height], 'pivot': [0, 0], 'scale': 1, 'suavizar': 0,
            'anims': {'idle': {'fps': 1, 'dirs': {'south': {'row': 0, 'frames': 1}}}}}
    with open(f'assets/sprites/{nombre}.json', 'w', encoding='utf-8') as f:
        json.dump(meta, f, indent=2)
    print(f'{nombre}: {im.width}x{im.height}')


def reducir_corrido(im, caja, ancho, alto, vertical=False):
    # mezclando colores con LANCZOS, de la caja (x0, y0, x1, y1, en píxeles de la imagen), con la imagen repetida a los lados
    # (y arriba y abajo, con vertical): en los bordes LANCZOS mira lo que viene al repetirse y empalma
    a = np.asarray(im)
    W, H = im.width, im.height
    x0, y0, x1, y1 = caja
    m = Image.fromarray(np.tile(a, (3 if vertical else 1, 3, 1)))
    dy = H if vertical else 0
    return np.asarray(m.resize((ancho, alto), Image.LANCZOS, box=(x0 + W, y0 + dy, x1 + W, y1 + dy))).astype(float)


def a_imagen(m):
    return Image.fromarray(np.clip(np.round(m), 0, 255).astype(np.uint8))


# --- Suelo: la imagen entera, 1254 × 1254, a 128 × 128 (8 × 8 casillas)
img = Image.open(DIR + 'suelo-gpt.webp').convert('RGB')
guardar(a_imagen(reducir_corrido(img, (0, 0, img.width, img.height), 128, 128, vertical=True)), 'suelo-especimenes')

# --- Pared: 1536 × 1024, de arriba abajo (en píxeles de la imagen → del juego): perfil de aluminio 0-18 → 2, su sombra
# 18-24 → 1, pared blanca 24-928 → 38, brillo del canto del zócalo 928-937 → 1, zócalo 937-1024 → 5, y la última fila del
# zócalo, oscurecida como en las otras paredes → 1
img = Image.open(DIR + 'pared-gpt.webp').convert('RGB')
W = 192
pared = np.zeros((48, W, 3))
pared[0:2] = reducir_corrido(img, (0, 0, 1536, 18), W, 2)
pared[2:3] = reducir_corrido(img, (0, 18, 1536, 24), W, 1)
pared[3:41] = reducir_corrido(img, (0, 24, 1536, 928), W, 38)
pared[41:42] = reducir_corrido(img, (0, 928, 1536, 937), W, 1)
pared[42:47] = reducir_corrido(img, (0, 937, 1536, 1024), W, 5)
pared[47:48] = reducir_corrido(img, (0, 1010, 1536, 1024), W, 1) * 0.68
guardar(a_imagen(pared), 'pared-especimenes')

# --- Techo: el remate de arriba de la pared (6 píxeles), como el del pasillo de la torre: el canto gris, oscureciéndose
# hacia arriba, y abajo el brillo del perfil de aluminio
canto = np.array([150, 152, 152], float)
techo = np.zeros((6, W, 3))
for f in range(6):
    techo[f] = canto * (0.62 + 0.07 * f)
techo[5] = reducir_corrido(img, (0, 0, 1536, 4), W, 1)[0] * 0.5 + canto * 0.4
guardar(a_imagen(techo), 'techo-especimenes')
