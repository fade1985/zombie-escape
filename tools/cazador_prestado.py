# El dibujo PRESTADO del cazador (docs/CAZADOR.md): el vecino con la camisa roja, hasta que tenga el suyo de PixelLab.
# py tools/cazador_prestado.py  ->  assets/sprites/zombi-cazador.png y .tres
import colorsys
from PIL import Image
D = 'assets/sprites/zombi-'
im = Image.open(D + 'vecino.png').convert('RGBA')
px = im.load()
for y in range(im.height):
    for x in range(im.width):
        r, g, b, a = px[x, y]
        if not a:
            continue
        h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
        if 0.52 < h < 0.68 and v > 0.42:   # el azul claro de la camisa (los vaqueros son más oscuros)
            r, g, b = colorsys.hsv_to_rgb(0.99, 0.78, v * 0.82)
            px[x, y] = (int(r * 255), int(g * 255), int(b * 255), a)
im.save(D + 'cazador.png')
t = open(D + 'vecino.tres', encoding='utf-8', newline='').read()
assert t.count('zombi-vecino.png') == 1
open(D + 'cazador.tres', 'w', encoding='utf-8', newline='').write(t.replace('zombi-vecino.png', 'zombi-cazador.png'))
