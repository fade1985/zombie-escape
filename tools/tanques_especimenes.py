# Los tanques de mutágeno de la Sala de especímenes de Torre Velaria (6 dic, el dueño, de su foto de unos tanques de ciencia
# ficción): GPT los dibujó con el líquido turquesa y el dueño los quiere del morado del mutágeno de la barra de Johnny
# (hud.gd, MORADOS_MUTAGENO: #52267a). Aquí se cambia el tono de todo lo turquesa (el líquido, el cristal, las luces) a ese
# morado, dejando su claridad y su viveza, y se guardan los dos (cerrado y roto) en morado:
#   assets/sources/sala-especimenes-gpt/tanque-<cerrado|roto>-gpt.webp → tanque-<cerrado|roto>-morado.png
# Luego se reducen como los muebles: py tools/muebles_gpt.py tanque tanque_roto tanque_ancho
import colorsys
import numpy as np
from PIL import Image

DIR = 'assets/sources/sala-especimenes-gpt/'
MORADO = colorsys.rgb_to_hsv(0x52 / 255, 0x26 / 255, 0x7a / 255)[0]   # el tono del mutágeno (unos 273°)

for nombre in ['cerrado', 'roto', 'ancho', 'ancho-roto']:
    im = Image.open(DIR + f'tanque-{nombre}-gpt.webp').convert('RGB')
    hsv = np.asarray(im.convert('HSV')).astype(float)
    h, s = hsv[..., 0] * 360 / 255, hsv[..., 1] / 255
    turquesa = (h > 140) & (h < 215) & (s > 0.18)
    hsv[..., 0] = np.where(turquesa, MORADO * 255, hsv[..., 0])
    salida = Image.fromarray(np.clip(np.round(hsv), 0, 255).astype(np.uint8), 'HSV').convert('RGB')
    salida.save(DIR + f'tanque-{nombre}-morado.png')
    print(nombre, int(turquesa.sum()), 'píxeles cambiados')

# Y, ya reducidos (después de py tools/muebles_gpt.py tanque tanque_roto tanque_ancho), lo que luce de cada uno, aparte y sin
# oscuridad (mueble-<tipo>-luz.png, luz_mueble.gd, como las pantallas de los puestos de juego): el líquido y las luces
# moradas claras, para que se vean brillar en la penumbra de la torre
import os
for tipo in ['tanque', 'tanque_roto', 'tanque_ancho', 'tanque_ancho_roto']:
    ruta = f'assets/sprites/mueble-{tipo}.png'
    if not os.path.exists(ruta):
        continue
    im = Image.open(ruta).convert('RGBA')
    hsv = np.asarray(im.convert('RGB').convert('HSV')).astype(float)
    a = np.asarray(im).copy()
    h, s, v = hsv[..., 0] * 360 / 255, hsv[..., 1] / 255, hsv[..., 2] / 255
    luce = (h > 240) & (h < 310) & (s > 0.3) & (v > 0.45) & (a[..., 3] > 0)
    a[..., 3] = np.where(luce, a[..., 3], 0)
    Image.fromarray(a).save(ruta.replace('.png', '-luz.png'))
    print(tipo, int(luce.sum()), 'píxeles que lucen')
