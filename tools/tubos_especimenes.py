# Las tuberías de mutágeno de la Sala de especímenes de Torre Velaria (6 dic, el dueño; peligros/especimenes.gd).
# De la imagen de GPT del anclaje de pared (assets/sources/sala-especimenes-gpt/anclaje-gpt.webp: placa, brida y un trozo de
# manguera corrugada que baja) salen dos dibujos:
#   - el anclaje corto (la placa con el conector y un cacho de manguera): tanque-anclaje-corto.png, que luego se reduce como los
#     muebles (py tools/muebles_gpt.py anclaje);
#   - la pieza de manguera que se repite (assets/sprites/tubo-especimenes.png): un tramo del cacho de manguera con un número
#     entero de costillas, para que al repetirse hacia abajo no se vea la junta.
# Se reducen a la misma escala (la placa, a 28 píxeles de ancho).
import numpy as np
from PIL import Image

DIR = 'assets/sources/sala-especimenes-gpt/'
im = Image.open(DIR + 'anclaje-gpt.webp').convert('RGB')
CORTE = 905   # (donde acaba el cacho de manguera que se deja pegado al anclaje)
im.crop((0, 0, im.width, CORTE)).save(DIR + 'anclaje-corto.png')

a = np.asarray(im).astype(float)
fila = a[1100]
xs = [x for x in range(im.width) if fila[x].sum() > 60]
x0, x1 = min(xs), max(xs)
perfil = a[830:, x0:x1 + 1].mean(axis=(1, 2))
p = perfil - perfil.mean()
ac = [(p[:len(p) - k] * p[k:]).sum() for k in range(20, 120)]
periodo = 20 + int(np.argmax(ac))
print('manguera de', x1 - x0 + 1, 'px de ancho, costillas cada', periodo, 'px')

# el anclaje mide 675 px de ancho en la imagen y sale de 28: la misma escala para la manguera
escala = 28 / 675
costillas = 5
y0 = 960
tramo = im.crop((x0, y0, x1 + 1, y0 + costillas * periodo))
ancho = round((x1 - x0 + 1) * escala)
alto = round(costillas * periodo * escala)
tramo.resize((ancho, alto), Image.LANCZOS).save('assets/sprites/tubo-especimenes.png')
print('tubo-especimenes.png', ancho, 'x', alto)
