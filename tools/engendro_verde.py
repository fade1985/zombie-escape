# El engendro de la Sala de especímenes (7 dic): GPT lo pintó de piel rosada/rojiza y el dueño lo quiere del verde de los durmientes
# normales (el vecino). Se cambia el tono de lo rosado y rojizo al verde del vecino (tono 82, viveza 0,37), dejando la claridad y la
# variación entre zonas; lo morado (el mutágeno) y el magenta del fondo no se tocan. Con "heridas", lo rojo más vivo y oscuro (las
# manchas del pecho y la tripa) se queda rojo, como la sangre de los demás durmientes.
#   py tools/engendro_verde.py [heridas]   → assets/sources/sala-especimenes-gpt/engendro-frente-verde(-heridas).png
import sys
import numpy as np
from PIL import Image

DIR = 'assets/sources/sala-especimenes-gpt/'
HERIDAS = 'heridas' in sys.argv
TONO, VIVEZA = 82.0, 0.37          # el verde de la piel del vecino (engendro-tamano-referencia.png)
TONO_GPT, VIVEZA_GPT = -13.0, 0.52  # lo que tiene de media la piel del engendro de GPT

im = Image.open(DIR + 'engendro-frente-gpt.webp').convert('RGB')
hsv = np.asarray(im.convert('HSV')).astype(float)
h = hsv[..., 0] * 360 / 255
h = np.where(h > 180, h - 360, h)          # (de -180 a 180: los rojos, alrededor de 0)
s = hsv[..., 1] / 255
v = hsv[..., 2] / 255
piel = (h > -45) & (h < 45) & (s > 0.08)
if HERIDAS:
    piel &= ~((s > 0.62) & (v < 0.62) & (h > -20) & (h < 15))
nuevo_h = TONO + (h - TONO_GPT) * 0.5
nuevo_s = np.clip(s * VIVEZA / VIVEZA_GPT * 1.15, 0, 1)
hsv[..., 0] = np.where(piel, (nuevo_h % 360) * 255 / 360, hsv[..., 0])
hsv[..., 1] = np.where(piel, nuevo_s * 255, hsv[..., 1])
salida = Image.fromarray(np.clip(np.round(hsv), 0, 255).astype(np.uint8), 'HSV').convert('RGB')
nombre = DIR + 'engendro-frente-verde%s.png' % ('-heridas' if HERIDAS else '')
salida.save(nombre)
print(nombre, int(piel.sum()), 'píxeles cambiados')
